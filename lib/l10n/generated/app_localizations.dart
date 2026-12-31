import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_it.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_tr.dart';
import 'app_localizations_uk.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('it'),
    Locale('ja'),
    Locale('ko'),
    Locale('pt'),
    Locale('ru'),
    Locale('tr'),
    Locale('uk'),
    Locale('zh'),
  ];

  /// Settings toggle title for enabling or disabling VaultExplorer as an Android handler when a USB mass-storage device is connected
  ///
  /// In en, this message translates to:
  /// **'Show USB connection prompt'**
  String get usbAttachPromptTitle;

  /// Explains that disabling the setting stops Android from offering VaultExplorer on USB insertion but leaves manual USB mounting available in the app
  ///
  /// In en, this message translates to:
  /// **'Show Android\'s prompt when a USB drive is connected. Mount USB Drive still works when off.'**
  String get usbAttachPromptSubtitle;

  /// Shown if Android could not change the USB attach-handler component state
  ///
  /// In en, this message translates to:
  /// **'Could not update the USB connection setting.'**
  String get usbAttachPromptUpdateErrorMessage;

  /// Generic Cancel button label
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// Generic Close action label
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// Generic Search action/tooltip label
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// Generic back navigation button label
  ///
  /// In en, this message translates to:
  /// **'Go back'**
  String get goBack;

  /// Generic X of Y counter, e.g. page 2 of 10 or search match 1 of 3
  ///
  /// In en, this message translates to:
  /// **'{current} / {total}'**
  String xOfYCounter(int current, int total);

  /// Dialog title for jumping to a specific PDF page
  ///
  /// In en, this message translates to:
  /// **'Go to page'**
  String get pdfViewerGoToPageTitle;

  /// Hint text showing the valid page range
  ///
  /// In en, this message translates to:
  /// **'Page number (1 - {pageCount})'**
  String pdfViewerPageNumberHint(int pageCount);

  /// Text field label for page number input
  ///
  /// In en, this message translates to:
  /// **'Page'**
  String get pdfViewerPageLabel;

  /// Confirm button label for the go-to-page dialog
  ///
  /// In en, this message translates to:
  /// **'Go'**
  String get pdfViewerGoButton;

  /// Tooltip for the print action
  ///
  /// In en, this message translates to:
  /// **'Print document'**
  String get pdfViewerPrintTooltip;

  /// A document could not be printed
  ///
  /// In en, this message translates to:
  /// **'Printing failed'**
  String get pdfViewerPrintFailed;

  /// Loading state message while a PDF loads
  ///
  /// In en, this message translates to:
  /// **'Loading document…'**
  String get pdfViewerLoadingDocument;

  /// Error title shown when a PDF fails to load
  ///
  /// In en, this message translates to:
  /// **'Cannot open PDF'**
  String get pdfViewerCannotOpenTitle;

  /// Snackbar message when the native PDF viewer's own edit button is tapped for a document that doesn't support in-app editing (e.g. a local/SAF file, not a vault-backed one)
  ///
  /// In en, this message translates to:
  /// **'Editing isn\'t available for this document'**
  String get pdfViewerEditUnavailable;

  /// Generic Paste action label
  ///
  /// In en, this message translates to:
  /// **'Paste'**
  String get paste;

  /// Generic Clear action label
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// Tooltip for the AppBar clipboard chip when a paste target is available
  ///
  /// In en, this message translates to:
  /// **'{verb} ({count}) — Tap details, long press to paste'**
  String clipboardTooltipInteractive(String verb, int count);

  /// Tooltip for the AppBar clipboard chip when no paste target is available
  ///
  /// In en, this message translates to:
  /// **'{verb} ({count}) — Clipboard details'**
  String clipboardTooltipViewOnly(String verb, int count);

  /// Shows which vault/container the clipboard contents came from
  ///
  /// In en, this message translates to:
  /// **'Source: {source}'**
  String clipboardSourceLabel(String source);

  /// Fallback source name shown when the clipboard source container has no display name
  ///
  /// In en, this message translates to:
  /// **'Vault'**
  String get clipboardDefaultSourceName;

  /// Header showing the clipboard verb and item count
  ///
  /// In en, this message translates to:
  /// **'{verb} {count, plural, =1{1 item} other{{count} items}}'**
  String clipboardHeaderCount(String verb, num count);

  /// Overflow indicator when more clipboard items exist than shown in the preview
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{+1 more item} other{+{count} more items}}'**
  String clipboardMoreItems(num count);

  /// Expansion tile title for PIM/cipher/hash advanced options
  ///
  /// In en, this message translates to:
  /// **'Advanced Parameters'**
  String get advancedParametersTitle;

  /// Label for the cipher/encryption algorithm picker
  ///
  /// In en, this message translates to:
  /// **'Encryption Algorithm'**
  String get encryptionAlgorithmLabel;

  /// Label for the hash algorithm picker
  ///
  /// In en, this message translates to:
  /// **'Hash Algorithm'**
  String get hashAlgorithmLabel;

  /// Progress verb shown while a copy clipboard operation is pending
  ///
  /// In en, this message translates to:
  /// **'Copying'**
  String get clipboardVerbCopying;

  /// Appended to the clipboard pill title to show the source container
  ///
  /// In en, this message translates to:
  /// **' from \"{source}\"'**
  String clipboardFromSourceSuffix(String source);

  /// Hint shown on the clipboard pill when no paste target is currently open
  ///
  /// In en, this message translates to:
  /// **'Open a container to paste'**
  String get clipboardOpenContainerToPaste;

  /// Header for the optional keyfiles section on unlock/creation forms
  ///
  /// In en, this message translates to:
  /// **'Keyfiles (optional)'**
  String get keyfilesOptionalLabel;

  /// Button label to add a keyfile
  ///
  /// In en, this message translates to:
  /// **'Add File'**
  String get addFile;

  /// Empty state text when no keyfiles have been selected
  ///
  /// In en, this message translates to:
  /// **'No keyfiles attached'**
  String get noKeyfilesAttached;

  /// Label shown when multiple file operations are running at once
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 transfer} other{{count} transfers}}'**
  String multiOpLabel(num count);

  /// Section header for the thumbnail resolution slider
  ///
  /// In en, this message translates to:
  /// **'Thumbnail Size (Resolution)'**
  String get thumbnailSizeResolutionLabel;

  /// Section header for the JPEG compression quality slider
  ///
  /// In en, this message translates to:
  /// **'JPEG Compression Quality'**
  String get jpegCompressionQualityLabel;

  /// Generic Done button label
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// Generic Confirm button label
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// Fallback error message when picking keyfiles fails without a platform-provided message
  ///
  /// In en, this message translates to:
  /// **'Could not pick keyfiles'**
  String get couldNotPickKeyfiles;

  /// Generic filesystem label used in validation messages for encrypted-vault formats (Cryptomator/gocryptfs/CryFS)
  ///
  /// In en, this message translates to:
  /// **'this encrypted vault'**
  String get filesystemLabelEncryptedVault;

  /// Generic filesystem label used in validation messages when the concrete filesystem type is unknown
  ///
  /// In en, this message translates to:
  /// **'this container'**
  String get filesystemLabelThisContainer;

  /// Lowercase noun for a file, used inside validation sentences
  ///
  /// In en, this message translates to:
  /// **'file'**
  String get nounFile;

  /// Lowercase noun for a folder, used inside validation sentences
  ///
  /// In en, this message translates to:
  /// **'folder'**
  String get nounFolder;

  /// Capitalized noun for a file, used at the start of a validation sentence
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get nounFileCapitalized;

  /// Capitalized noun for a folder, used at the start of a validation sentence
  ///
  /// In en, this message translates to:
  /// **'Folder'**
  String get nounFolderCapitalized;

  /// Unit label for byte-based length limits
  ///
  /// In en, this message translates to:
  /// **'bytes'**
  String get unitBytes;

  /// Unit label for character-based length limits
  ///
  /// In en, this message translates to:
  /// **'characters'**
  String get unitCharacters;

  /// Validation error when a file/folder name field is empty
  ///
  /// In en, this message translates to:
  /// **'The name cannot be empty.'**
  String get validationEmptyName;

  /// Validation error for names that are exactly "." or ".."
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" is reserved and can\'t be a {noun} name.'**
  String validationReservedNavName(String name, String noun);

  /// Validation error for a specific illegal character in a name
  ///
  /// In en, this message translates to:
  /// **'\"{char}\" at position {position} isn\'t allowed on {fsLabel}.'**
  String validationIllegalChar(String char, int position, String fsLabel);

  /// Validation error for a non-printable control character in a name
  ///
  /// In en, this message translates to:
  /// **'Position {position}: control character (code {code}) isn\'t allowed on {fsLabel}.'**
  String validationControlChar(int position, String code, String fsLabel);

  /// Validation error for Windows-family reserved device names
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" is a reserved device name on {fsLabel} (CON, PRN, AUX, NUL, COM0–9, LPT0–9), with or without an extension.'**
  String validationReservedDeviceName(String name, String fsLabel);

  /// Validation error for a trailing space in a name
  ///
  /// In en, this message translates to:
  /// **'{noun} names can\'t end with a space on {fsLabel}'**
  String validationTrailingSpace(String noun, String fsLabel);

  /// Validation error for a trailing dot in a name
  ///
  /// In en, this message translates to:
  /// **'{noun} names can\'t end with a \".\" on {fsLabel}'**
  String validationTrailingDot(String noun, String fsLabel);

  /// Validation error when a name exceeds the filesystem's length limit
  ///
  /// In en, this message translates to:
  /// **'This name is {length} {unit} long; {fsLabel} allows at most {maxLength} {unit} per {noun} name.'**
  String validationNameTooLong(
    int length,
    String unit,
    String fsLabel,
    int maxLength,
    String noun,
  );

  /// Validation error when the full joined path exceeds the filesystem's path length limit
  ///
  /// In en, this message translates to:
  /// **'The full path is {length} characters long; {fsLabel} allows at most {maxLength}.'**
  String validationPathTooLong(int length, String fsLabel, int maxLength);

  /// Error shown when creating/renaming to a name that collides with an existing entry of the same type
  ///
  /// In en, this message translates to:
  /// **'A {noun} named \"{name}\" already exists here.'**
  String conflictSameType(String noun, String name);

  /// Error shown when creating/renaming to a name that collides with an existing entry of the opposite type
  ///
  /// In en, this message translates to:
  /// **'A {existingNoun} named \"{name}\" already exists here — it can\'t share a name with a {candidateNoun}.'**
  String conflictCrossType(
    String existingNoun,
    String name,
    String candidateNoun,
  );

  /// Snackbar shown when trying to modify a read-only mounted container
  ///
  /// In en, this message translates to:
  /// **'This container is mounted read-only.'**
  String get readOnlyContainerWarning;

  /// Title for the "protect hidden volume" toggle in the unlock advanced options
  ///
  /// In en, this message translates to:
  /// **'Protect hidden volume'**
  String get protectHiddenVolumeToggleTitle;

  /// Subtitle explaining the "protect hidden volume" toggle
  ///
  /// In en, this message translates to:
  /// **'Prevent damage caused by writing to the outer volume'**
  String get protectHiddenVolumeToggleSubtitle;

  /// Confirmation dialog title for deleting one or more items
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Delete 1 item?} other{Delete {count} items?}}'**
  String deleteItemsTitle(num count);

  /// Delete confirmation body when the selection includes at least one folder
  ///
  /// In en, this message translates to:
  /// **'These items and all folder contents will be permanently deleted.'**
  String get deleteFoldersWarning;

  /// Delete confirmation body when the selection is files only
  ///
  /// In en, this message translates to:
  /// **'These items will be permanently deleted from the volume.'**
  String get deleteFilesWarning;

  /// Generic Delete action label
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// Generic Remove action label for removing cards/items from a list without deleting data
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// Generic Create action label
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get create;

  /// Generic Rename action label / single-item rename dialog title
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get rename;

  /// Dialog title when renaming multiple items at once
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Rename 1 item} other{Rename {count} items}}'**
  String renameMultipleTitle(num count);

  /// Create-folder dialog title
  ///
  /// In en, this message translates to:
  /// **'New Folder'**
  String get newFolderTitle;

  /// Create-file dialog title
  ///
  /// In en, this message translates to:
  /// **'New Text File'**
  String get newTextFileTitle;

  /// Hint text for the new folder name field
  ///
  /// In en, this message translates to:
  /// **'Folder name'**
  String get folderNameHint;

  /// Example hint text for the new file name field
  ///
  /// In en, this message translates to:
  /// **'filename.txt'**
  String get filenameHint;

  /// Hint text for a single-item rename field
  ///
  /// In en, this message translates to:
  /// **'New name'**
  String get newNameHint;

  /// Hint text for a multi-item rename base name field
  ///
  /// In en, this message translates to:
  /// **'Base name'**
  String get baseNameHint;

  /// Error shown when creating a folder or file fails
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t create \"{name}\" — check the container is still mounted'**
  String couldntCreateItem(String name);

  /// Error shown when creating a folder or file fails because the write to the container itself failed (the container is mounted and not read-only, but the storage refused or failed the write)
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t create \"{name}\" — writing to the container failed'**
  String couldntCreateItemWriteFailed(String name);

  /// Error shown when a single-item rename fails
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t rename \"{name}\" — an item with that name may already exist'**
  String couldntRenameSingle(String name);

  /// Error shown when one or more items fail to rename in a batch, with a specific reason
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Couldn\'t rename 1 item: {reason}} other{Couldn\'t rename {count} items: {reason}}}'**
  String couldntRenameMultiWithReason(num count, String reason);

  /// Error shown when one or more items fail to rename in a batch, without a specific reason
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Couldn\'t rename 1 item} other{Couldn\'t rename {count} items}}'**
  String couldntRenameMultiNoReason(num count);

  /// Validation error when the hidden volume size field is empty or non-positive
  ///
  /// In en, this message translates to:
  /// **'Enter a valid hidden size greater than 0'**
  String get hiddenVolumeErrorInvalidSize;

  /// Validation error when the hidden volume size is not smaller than the outer volume
  ///
  /// In en, this message translates to:
  /// **'Hidden volume size must be less than the outer volume size'**
  String get hiddenVolumeErrorTooLargeVsOuter;

  /// Validation error when the hidden volume plus header reservation exceeds the outer container size
  ///
  /// In en, this message translates to:
  /// **'Hidden volume size is too large for this container size'**
  String get hiddenVolumeErrorTooLargeForContainer;

  /// Validation error when neither a hidden password nor keyfiles were supplied
  ///
  /// In en, this message translates to:
  /// **'A hidden volume needs its own password or keyfile.'**
  String get hiddenVolumeErrorCredentialsRequired;

  /// Validation error when the hidden volume credentials exactly match the outer volume credentials
  ///
  /// In en, this message translates to:
  /// **'Hidden volume credentials (password, PIM, keyfiles) can\'t match the outer volume\'s.'**
  String get hiddenVolumeErrorCredentialsMustDiffer;

  /// Vault item type name: a saved password/login
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get vaultItemTypePassword;

  /// Vault item type name: a saved payment card
  ///
  /// In en, this message translates to:
  /// **'Payment Card'**
  String get vaultItemTypePaymentCard;

  /// Vault item type name: a saved identity document
  ///
  /// In en, this message translates to:
  /// **'Identity'**
  String get vaultItemTypeIdentity;

  /// Vault item type name: a free-text secure note
  ///
  /// In en, this message translates to:
  /// **'Secure Note'**
  String get vaultItemTypeSecureNote;

  /// Vault item type name: a saved bank account
  ///
  /// In en, this message translates to:
  /// **'Bank Account'**
  String get vaultItemTypeBankAccount;

  /// Vault item type name: a saved software license
  ///
  /// In en, this message translates to:
  /// **'Software License'**
  String get vaultItemTypeSoftwareLicense;

  /// Form field label
  ///
  /// In en, this message translates to:
  /// **'Username / Email'**
  String get fieldUsernameEmail;

  /// Form field label
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get fieldPassword;

  /// Form field label
  ///
  /// In en, this message translates to:
  /// **'Website URL'**
  String get fieldWebsiteUrl;

  /// Form field label
  ///
  /// In en, this message translates to:
  /// **'TOTP Secret (2FA)'**
  String get fieldTotpSecret;

  /// Form field label, shared across several vault item templates
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get fieldNotes;

  /// Form field label
  ///
  /// In en, this message translates to:
  /// **'Cardholder Name'**
  String get fieldCardholderName;

  /// Form field label
  ///
  /// In en, this message translates to:
  /// **'Card Number'**
  String get fieldCardNumber;

  /// Form field label
  ///
  /// In en, this message translates to:
  /// **'Expiry (MM/YY)'**
  String get fieldExpiryMMYY;

  /// Form field label
  ///
  /// In en, this message translates to:
  /// **'CVV / CVC'**
  String get fieldCvvCvc;

  /// Form field label, shared across several vault item templates
  ///
  /// In en, this message translates to:
  /// **'PIN'**
  String get fieldPin;

  /// Form field label
  ///
  /// In en, this message translates to:
  /// **'Issuing Bank'**
  String get fieldIssuingBank;

  /// Form field label
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fieldFullName;

  /// Form field label
  ///
  /// In en, this message translates to:
  /// **'Date of Birth'**
  String get fieldDateOfBirth;

  /// Form field label
  ///
  /// In en, this message translates to:
  /// **'Nationality'**
  String get fieldNationality;

  /// Form field label
  ///
  /// In en, this message translates to:
  /// **'Passport Number'**
  String get fieldPassportNumber;

  /// Form field label
  ///
  /// In en, this message translates to:
  /// **'Passport Expiry'**
  String get fieldPassportExpiry;

  /// Form field label
  ///
  /// In en, this message translates to:
  /// **'National ID / SSN'**
  String get fieldNationalIdSsn;

  /// Form field label
  ///
  /// In en, this message translates to:
  /// **'Driver\'s License'**
  String get fieldDriversLicense;

  /// Form field label
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get fieldAddress;

  /// Form field label
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get fieldPhone;

  /// Form field label, shared across several vault item templates
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get fieldEmail;

  /// Form field label for a secure note's free-text content
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get fieldNote;

  /// Form field label
  ///
  /// In en, this message translates to:
  /// **'Bank Name'**
  String get fieldBankName;

  /// Form field label
  ///
  /// In en, this message translates to:
  /// **'Account Holder'**
  String get fieldAccountHolder;

  /// Form field label
  ///
  /// In en, this message translates to:
  /// **'Account Number'**
  String get fieldAccountNumber;

  /// Form field label
  ///
  /// In en, this message translates to:
  /// **'Routing / Sort Code'**
  String get fieldRoutingSortCode;

  /// Form field label
  ///
  /// In en, this message translates to:
  /// **'IBAN'**
  String get fieldIban;

  /// Form field label
  ///
  /// In en, this message translates to:
  /// **'SWIFT / BIC'**
  String get fieldSwiftBic;

  /// Form field label
  ///
  /// In en, this message translates to:
  /// **'Account Type'**
  String get fieldAccountType;

  /// Form field label
  ///
  /// In en, this message translates to:
  /// **'Product Name'**
  String get fieldProductName;

  /// Form field label
  ///
  /// In en, this message translates to:
  /// **'License Key'**
  String get fieldLicenseKey;

  /// Form field label
  ///
  /// In en, this message translates to:
  /// **'Registered To'**
  String get fieldRegisteredTo;

  /// Form field label
  ///
  /// In en, this message translates to:
  /// **'Purchase Date'**
  String get fieldPurchaseDate;

  /// Form field label
  ///
  /// In en, this message translates to:
  /// **'Expiry / Renewal Date'**
  String get fieldExpiryRenewalDate;

  /// Form field label
  ///
  /// In en, this message translates to:
  /// **'Download URL'**
  String get fieldDownloadUrl;

  /// Form field label for the email associated with a software license registration
  ///
  /// In en, this message translates to:
  /// **'Registration Email'**
  String get fieldRegistrationEmail;

  /// Validation error when saving a vault item without a title
  ///
  /// In en, this message translates to:
  /// **'Title is required'**
  String get titleRequired;

  /// AppBar title when creating a new vault item
  ///
  /// In en, this message translates to:
  /// **'New {typeLabel}'**
  String newTypeTitle(String typeLabel);

  /// AppBar title when editing an existing vault item
  ///
  /// In en, this message translates to:
  /// **'Edit {title}'**
  String editItemTitle(String title);

  /// Generic Save action label
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// Hint text for the vault item title field, e.g. 'Password name'
  ///
  /// In en, this message translates to:
  /// **'{typeLabel} name'**
  String typeNameHint(String typeLabel);

  /// Section header above the vault item title field
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get titleSectionLabel;

  /// Section header above the vault item's dynamic fields
  ///
  /// In en, this message translates to:
  /// **'Fields'**
  String get fieldsSectionLabel;

  /// Reassurance footer text on the vault item edit screen
  ///
  /// In en, this message translates to:
  /// **'All fields are stored encrypted inside the container.'**
  String get encryptedStorageHint;

  /// Snackbar confirming a field's value was copied to the clipboard
  ///
  /// In en, this message translates to:
  /// **'{fieldLabel} copied'**
  String copiedSuffix(String fieldLabel);

  /// Generic Copy action tooltip/label
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// Error shown when saving a vault item fails
  ///
  /// In en, this message translates to:
  /// **'Failed to save — check container is still mounted'**
  String get failedToSaveCheckMounted;

  /// Confirmation dialog title when leaving a screen with unsaved edits
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get discardChangesTitle;

  /// Confirmation dialog body when leaving a screen with unsaved edits
  ///
  /// In en, this message translates to:
  /// **'Your unsaved changes will be lost.'**
  String get discardChangesMessage;

  /// Button label to confirm discarding unsaved changes
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discard;

  /// Button label to cancel discarding unsaved changes and continue editing
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get keepEditing;

  /// Confirmation dialog title when deleting a single vault item
  ///
  /// In en, this message translates to:
  /// **'Delete item?'**
  String get deleteItemTitle;

  /// Confirmation dialog body when deleting a single vault item
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" will be permanently deleted from the vault.'**
  String deleteItemMessage(String title);

  /// Tooltip for the star/bookmark toggle when the item is currently bookmarked
  ///
  /// In en, this message translates to:
  /// **'Remove from bookmarks'**
  String get removeFromBookmarks;

  /// Generic Edit action label
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// Snackbar confirming a value was copied to the clipboard
  ///
  /// In en, this message translates to:
  /// **'{label} copied to clipboard'**
  String labelCopiedToClipboard(String label);

  /// Empty state shown on the vault item detail screen when no fields have values
  ///
  /// In en, this message translates to:
  /// **'No fields filled in.\nTap Edit to add details.'**
  String get noFieldsFilledIn;

  /// Section header above a vault item's field details
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get sectionLabelDetails;

  /// Section header above a vault item's metadata (type, created, modified)
  ///
  /// In en, this message translates to:
  /// **'Info'**
  String get sectionLabelInfo;

  /// Metadata row label for the vault item's type
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get metaLabelType;

  /// Metadata row label for the vault item's creation date
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get metaLabelCreated;

  /// Metadata row label for the vault item's last-modified date
  ///
  /// In en, this message translates to:
  /// **'Modified'**
  String get metaLabelModified;

  /// Tooltip for the per-field copy button
  ///
  /// In en, this message translates to:
  /// **'Copy {fieldLabel}'**
  String copyFieldTooltip(String fieldLabel);

  /// Tooltip on the add-item button when the container is mounted read-only
  ///
  /// In en, this message translates to:
  /// **'Read-only — can\'t add items'**
  String get readOnlyCantAddItemsTooltip;

  /// Tooltip/menu label to extract the currently open archive
  ///
  /// In en, this message translates to:
  /// **'Extract Archive'**
  String get extractArchive;

  /// Verb for creating an archive or compression operation
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get verbArchive;

  /// Past tense verb for archive creation
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get verbArchived;

  /// Past tense verb for archive extraction
  ///
  /// In en, this message translates to:
  /// **'Extracted'**
  String get verbExtracted;

  /// Continuous verb for archive creation
  ///
  /// In en, this message translates to:
  /// **'Archiving'**
  String get verbArchiving;

  /// Continuous verb for archive extraction
  ///
  /// In en, this message translates to:
  /// **'Extracting'**
  String get verbExtracting;

  /// Generic status message when extracting an archive
  ///
  /// In en, this message translates to:
  /// **'Extracting archive…'**
  String get fileOpExtractingArchive;

  /// Status message showing which entry/archive is currently being extracted
  ///
  /// In en, this message translates to:
  /// **'Extracting {name}…'**
  String fileOpExtractingArchiveName(String name);

  /// Status message showing cumulative compressed bytes written so far
  ///
  /// In en, this message translates to:
  /// **'Archiving… ({bytes})'**
  String fileOpArchivingBytes(String bytes);

  /// Tooltip for the add-item button in the file browser app bar
  ///
  /// In en, this message translates to:
  /// **'New item'**
  String get newItemTooltip;

  /// Menu item label to capture a photo with the camera
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get camera;

  /// Menu item label to import files from outside the vault
  ///
  /// In en, this message translates to:
  /// **'Import Files'**
  String get importFiles;

  /// Menu item label to import a whole folder from outside the vault
  ///
  /// In en, this message translates to:
  /// **'Import Folder'**
  String get importFolder;

  /// Submenu label listing the vault item types (password, note, card, etc.) that can be created
  ///
  /// In en, this message translates to:
  /// **'Secure Item'**
  String get secureItem;

  /// The app's real (non-disguised) name, shown as the app title and Android task-switcher label
  ///
  /// In en, this message translates to:
  /// **'Vault Explorer'**
  String get appNameVaultExplorer;

  /// The decoy/disguise app name shown as the app title and Android task-switcher label when Mask Mode is active
  ///
  /// In en, this message translates to:
  /// **'Archive Explorer'**
  String get appNameZipExplorer;

  /// Title shown on the decoy Archive Explorer screen when file access hasn't been granted yet
  ///
  /// In en, this message translates to:
  /// **'Storage access needed'**
  String get archiveExplorerPermissionTitle;

  /// Button label to request all-files storage access from the decoy Archive Explorer screen
  ///
  /// In en, this message translates to:
  /// **'Grant Access'**
  String get archiveExplorerGrantAccess;

  /// File association label: files open in the built-in text editor
  ///
  /// In en, this message translates to:
  /// **'In-app Text Editor'**
  String get fileAssocInAppTextEditor;

  /// File association label: files open in the built-in media viewer
  ///
  /// In en, this message translates to:
  /// **'In-app Media Viewer'**
  String get fileAssocInAppMediaViewer;

  /// File association label naming a specific external app
  ///
  /// In en, this message translates to:
  /// **'App: {name}'**
  String fileAssocAppPrefix(String name);

  /// File association label for an unspecified external app
  ///
  /// In en, this message translates to:
  /// **'External App'**
  String get fileAssocExternalApp;

  /// App Settings screen AppBar title
  ///
  /// In en, this message translates to:
  /// **'App Settings'**
  String get appSettingsTitle;

  /// Settings section header
  ///
  /// In en, this message translates to:
  /// **'Security & Privacy'**
  String get sectionSecurityPrivacy;

  /// Settings section header
  ///
  /// In en, this message translates to:
  /// **'Appearance & Interface'**
  String get sectionAppearanceInterface;

  /// Settings section header
  ///
  /// In en, this message translates to:
  /// **'Vault & File Handling'**
  String get sectionVaultFileHandling;

  /// Settings toggle title
  ///
  /// In en, this message translates to:
  /// **'Master Password'**
  String get masterPasswordTitle;

  /// Settings toggle subtitle when a master password is set
  ///
  /// In en, this message translates to:
  /// **'Active — tap toggle to remove'**
  String get masterPasswordActiveSubtitle;

  /// Label for new password input field
  ///
  /// In en, this message translates to:
  /// **'New Password'**
  String get newPasswordLabel;

  /// Text field label when setting a master password for the first time
  ///
  /// In en, this message translates to:
  /// **'Master password'**
  String get masterPasswordFieldLabel;

  /// Text field label for the password confirmation field
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get confirmPasswordLabel;

  /// Button label to confirm setting a new master password
  ///
  /// In en, this message translates to:
  /// **'Set Password'**
  String get setPassword;

  /// Title of the biometric unlock card
  ///
  /// In en, this message translates to:
  /// **'Biometric Unlock'**
  String get biometricUnlockTitle;

  /// Settings toggle title
  ///
  /// In en, this message translates to:
  /// **'Auto-Lock Containers'**
  String get autoLockContainersTitle;

  /// Settings toggle subtitle
  ///
  /// In en, this message translates to:
  /// **'Automatically lock open vaults after inactivity'**
  String get autoLockContainersSubtitle;

  /// Settings picker label
  ///
  /// In en, this message translates to:
  /// **'Auto-Lock Timeout'**
  String get autoLockTimeoutLabel;

  /// Auto-lock timeout option meaning zero delay
  ///
  /// In en, this message translates to:
  /// **'Immediately'**
  String get immediately;

  /// Duration in minutes, used for auto-lock timeout options
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 minute} other{{count} minutes}}'**
  String nMinutes(num count);

  /// Duration in hours, used for auto-lock timeout options
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hour} other{{count} hours}}'**
  String nHours(num count);

  /// Auto-lock timeout option that opens a dialog to enter a custom duration
  ///
  /// In en, this message translates to:
  /// **'Custom…'**
  String get customDurationOption;

  /// Title of the dialog for picking a custom auto-lock duration
  ///
  /// In en, this message translates to:
  /// **'Custom Duration'**
  String get customDurationDialogTitle;

  /// Desktop security setting: keep the vault list and storage locations in memory only
  ///
  /// In en, this message translates to:
  /// **'Don\'t save vault list'**
  String get sessionOnlyVaultsTitle;

  /// Subtitle of the session-only vault list switch
  ///
  /// In en, this message translates to:
  /// **'Keep vaults you add or open only until you close the app; nothing that identifies them is written to disk'**
  String get sessionOnlyVaultsSubtitle;

  /// Desktop setting title: closing the window hides the app in the system tray
  ///
  /// In en, this message translates to:
  /// **'Close to tray'**
  String get closeToTrayTitle;

  /// Subtitle of the close-to-tray switch
  ///
  /// In en, this message translates to:
  /// **'Closing the window hides the app in the system tray instead of quitting. Use the tray menu to quit.'**
  String get closeToTraySubtitle;

  /// System tray menu entry that brings the main window back
  ///
  /// In en, this message translates to:
  /// **'Show VaultExplorer'**
  String get trayMenuShow;

  /// System tray menu entry that quits the app
  ///
  /// In en, this message translates to:
  /// **'Quit'**
  String get trayMenuQuit;

  /// Settings toggle title
  ///
  /// In en, this message translates to:
  /// **'Block Screenshots'**
  String get blockScreenshotsTitle;

  /// Settings toggle subtitle
  ///
  /// In en, this message translates to:
  /// **'Prevent screenshots and hide recent apps preview'**
  String get blockScreenshotsSubtitle;

  /// Settings toggle subtitle on desktop
  ///
  /// In en, this message translates to:
  /// **'Prevent screenshots and screen recordings'**
  String get blockScreenshotsSubtitleDesktop;

  /// Settings toggle title
  ///
  /// In en, this message translates to:
  /// **'Scramble PIN Pad'**
  String get scramblePinPadTitle;

  /// Settings toggle subtitle
  ///
  /// In en, this message translates to:
  /// **'Shuffle the digits when entering your PIN to unlock'**
  String get scramblePinPadSubtitle;

  /// Settings toggle title
  ///
  /// In en, this message translates to:
  /// **'Hide Pattern Trace'**
  String get hidePatternTraceTitle;

  /// Settings toggle subtitle
  ///
  /// In en, this message translates to:
  /// **'Don\'t show lines or dots while drawing your unlock pattern'**
  String get hidePatternTraceSubtitle;

  /// Settings toggle title
  ///
  /// In en, this message translates to:
  /// **'Keep Vaults Running in Background'**
  String get keepVaultsRunningInBackgroundTitle;

  /// Settings toggle subtitle
  ///
  /// In en, this message translates to:
  /// **'Keys stay in memory until locked.'**
  String get keepVaultsRunningInBackgroundSubtitle;

  /// Settings toggle title
  ///
  /// In en, this message translates to:
  /// **'Light Mode (Free Memory in Background)'**
  String get lightModeTitle;

  /// Settings toggle subtitle
  ///
  /// In en, this message translates to:
  /// **'Frees memory by closing the app\'s interface once it has been in the background for the chosen time. Reopening takes a moment and unsaved edits are lost.'**
  String get lightModeSubtitle;

  /// Settings picker label: how long the app stays in the background before Light mode closes its interface
  ///
  /// In en, this message translates to:
  /// **'Close interface after'**
  String get lightModeDelayLabel;

  /// Light mode status shown under the toggle when it can apply
  ///
  /// In en, this message translates to:
  /// **'Ready: the interface will close after the chosen time in the background.'**
  String get lightModeStatusReady;

  /// Light mode status: blocked because an unlocked vault is governed by the app-wide timed inactivity lock, which needs the interface; Never, Screen Lock Only and Immediately are the names of the auto-lock options
  ///
  /// In en, this message translates to:
  /// **'Not active: an unlocked vault locks itself after a period of inactivity, which needs the interface. Set its auto-close to “Never” or “Screen Lock Only”, or the app-wide auto-lock to “Screen Lock Only” or “Immediately”.'**
  String get lightModeStatusScreenLock;

  /// Light mode status: blocked until vaults are kept running in the background; the keep-running setting is replaced by the name of that setting
  ///
  /// In en, this message translates to:
  /// **'Not active: turn on “Keep Vaults Running in Background” (or share a vault with other apps) so unlocked vaults stay available.'**
  String get lightModeStatusKeepRunning;

  /// Light mode status: blocked because a USB vault is unlocked
  ///
  /// In en, this message translates to:
  /// **'Not active: a USB vault is unlocked.'**
  String get lightModeStatusUsb;

  /// Light mode status: blocked because a file operation, media playback or recording is running
  ///
  /// In en, this message translates to:
  /// **'Not active right now: a file operation, media playback or recording is in progress.'**
  String get lightModeStatusBusy;

  /// Settings picker title: how much memory the image/thumbnail caches may use
  ///
  /// In en, this message translates to:
  /// **'Memory Usage'**
  String get memoryProfileTitle;

  /// Settings picker subtitle explaining the memory profiles and their approximate cache ceilings
  ///
  /// In en, this message translates to:
  /// **'Lower settings free memory but reload images more often. Auto picks a level from your device.'**
  String get memoryProfileSubtitle;

  /// Memory profile option: pick a level from the device
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get memoryProfileAuto;

  /// Memory profile option: smallest caches
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get memoryProfileLow;

  /// Memory profile option: medium caches
  ///
  /// In en, this message translates to:
  /// **'Balanced'**
  String get memoryProfileBalanced;

  /// Memory profile option: largest caches
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get memoryProfileHigh;

  /// Warning shown when the user denies the POST_NOTIFICATIONS prompt after enabling the keep-vaults-running-in-background setting
  ///
  /// In en, this message translates to:
  /// **'Notification permission denied. Vaults stay open, but no notification is shown.'**
  String get notificationPermissionDeniedMessage;

  /// Settings toggle title
  ///
  /// In en, this message translates to:
  /// **'Mask Mode'**
  String get discreteModeTitle;

  /// Settings toggle subtitle when Discrete Mode is on
  ///
  /// In en, this message translates to:
  /// **'Active — the app currently appears as \"Archive Explorer\"'**
  String get discreteModeActiveSubtitle;

  /// Settings toggle subtitle when Discrete Mode is off
  ///
  /// In en, this message translates to:
  /// **'Disguise this app as a zip archive browser on the home screen'**
  String get discreteModeInactiveSubtitle;

  /// Confirmation dialog title when turning Discrete Mode on
  ///
  /// In en, this message translates to:
  /// **'Enable Mask Mode?'**
  String get enableDiscreteModeTitle;

  /// Confirmation dialog title when turning Discrete Mode off
  ///
  /// In en, this message translates to:
  /// **'Disable Mask Mode?'**
  String get disableDiscreteModeTitle;

  /// Confirmation dialog body when turning Discrete Mode on
  ///
  /// In en, this message translates to:
  /// **'The app icon and name change to \"Archive Explorer\", a zip browser and extractor.\n\nTo open your vault, hold the title for 2 seconds.'**
  String get enableDiscreteModeMessage;

  /// Confirmation dialog body when turning Discrete Mode off
  ///
  /// In en, this message translates to:
  /// **'The icon and name change back to \"Vault Explorer\".'**
  String get disableDiscreteModeMessage;

  /// Generic Enable action label
  ///
  /// In en, this message translates to:
  /// **'Enable'**
  String get enable;

  /// Generic Disable action label
  ///
  /// In en, this message translates to:
  /// **'Disable'**
  String get disable;

  /// Snackbar shown after turning Discrete Mode on
  ///
  /// In en, this message translates to:
  /// **'Mask Mode enabled. The app will close — reopen it from the new icon.'**
  String get discreteModeEnabledSnack;

  /// Snackbar shown after turning Discrete Mode off
  ///
  /// In en, this message translates to:
  /// **'Mask Mode disabled. The app will close — reopen it from the new icon.'**
  String get discreteModeDisabledSnack;

  /// Error snackbar when toggling Discrete Mode fails
  ///
  /// In en, this message translates to:
  /// **'Failed to change Mask Mode'**
  String get failedToChangeDiscreteMode;

  /// Settings toggle title
  ///
  /// In en, this message translates to:
  /// **'Cache Derived Keys by Default'**
  String get cacheDerivedKeysTitle;

  /// Settings toggle subtitle
  ///
  /// In en, this message translates to:
  /// **'Store derived key material in Keystore for faster unlocks'**
  String get cacheDerivedKeysSubtitle;

  /// Settings picker label
  ///
  /// In en, this message translates to:
  /// **'App Theme'**
  String get appThemeLabel;

  /// Option meaning: follow the OS-level setting rather than an explicit override
  ///
  /// In en, this message translates to:
  /// **'System Default'**
  String get systemDefault;

  /// Theme option
  ///
  /// In en, this message translates to:
  /// **'Light Theme'**
  String get lightTheme;

  /// Theme option
  ///
  /// In en, this message translates to:
  /// **'Dark Theme'**
  String get darkTheme;

  /// Settings toggle title
  ///
  /// In en, this message translates to:
  /// **'Use Material You'**
  String get useMaterialYouTitle;

  /// Settings toggle subtitle
  ///
  /// In en, this message translates to:
  /// **'Match app colors to your wallpaper (Android 12+)'**
  String get useMaterialYouSubtitle;

  /// Settings picker label
  ///
  /// In en, this message translates to:
  /// **'Sort Containers By'**
  String get sortContainersByLabel;

  /// Settings toggle title
  ///
  /// In en, this message translates to:
  /// **'Auto-Open on Unlock'**
  String get autoOpenOnUnlockTitle;

  /// Settings toggle subtitle when enabled
  ///
  /// In en, this message translates to:
  /// **'Automatically open after unlocking a vault'**
  String get autoOpenOnUnlockActiveSubtitle;

  /// Settings toggle subtitle when disabled
  ///
  /// In en, this message translates to:
  /// **'Only unlock vault and stay on dashboard'**
  String get autoOpenOnUnlockInactiveSubtitle;

  /// Settings toggle title
  ///
  /// In en, this message translates to:
  /// **'Enable JavaScript in HTML Viewer'**
  String get enableJsHtmlTitle;

  /// Settings toggle subtitle when enabled
  ///
  /// In en, this message translates to:
  /// **'JavaScript enabled for local HTML files'**
  String get jsEnabledSubtitle;

  /// Settings toggle subtitle when disabled
  ///
  /// In en, this message translates to:
  /// **'JavaScript disabled for local HTML files'**
  String get jsDisabledSubtitle;

  /// Settings toggle title
  ///
  /// In en, this message translates to:
  /// **'Fast Storage Access'**
  String get fastStorageAccessTitle;

  /// Settings toggle subtitle when permission is granted
  ///
  /// In en, this message translates to:
  /// **'All Files Access granted (maximum speed)'**
  String get fastStorageAccessGrantedSubtitle;

  /// Settings toggle subtitle when permission is not granted
  ///
  /// In en, this message translates to:
  /// **'Grant All Files Access in System Settings for optimal speed'**
  String get fastStorageAccessNotGrantedSubtitle;

  /// Settings toggle title for showing the Storage Locations section (Local Storage and added locations) in the navigation drawer
  ///
  /// In en, this message translates to:
  /// **'Show storage locations in sidebar'**
  String get showStorageLocationsTitle;

  /// Settings subtitle for the sidebar storage locations visibility option
  ///
  /// In en, this message translates to:
  /// **'Show Local Storage and added locations. Local Storage needs All files access.'**
  String get showStorageLocationsSubtitle;

  /// Title of the pinned dashboard card that opens real device storage, and the app bar title of the screen it opens
  ///
  /// In en, this message translates to:
  /// **'Local Storage'**
  String get localStorageCardTitle;

  /// Confirmation dialog title when granting All Files Access
  ///
  /// In en, this message translates to:
  /// **'Enable Fast Storage Access'**
  String get enableFastStorageAccessTitle;

  /// Confirmation dialog body when granting All Files Access
  ///
  /// In en, this message translates to:
  /// **'All Files Access enables direct file operations and speeds up folder vaults.'**
  String get enableFastStorageAccessMessage;

  /// Confirmation dialog title when revoking All Files Access
  ///
  /// In en, this message translates to:
  /// **'Disable Storage Access'**
  String get disableStorageAccessTitle;

  /// Confirmation dialog body when revoking All Files Access
  ///
  /// In en, this message translates to:
  /// **'Android requires turning off All Files Access in System Settings. Open Settings?'**
  String get disableStorageAccessMessage;

  /// Confirmation dialog title when granting storage permission on Android 8-10 (API 26-29), before All Files Access existed
  ///
  /// In en, this message translates to:
  /// **'Allow Storage Access'**
  String get enableStoragePermissionLegacyTitle;

  /// Confirmation dialog body when granting storage permission on Android 8-10 (API 26-29), before All Files Access existed
  ///
  /// In en, this message translates to:
  /// **'Storage permission enables direct file operations and speeds up folder vaults. Android will ask you to confirm.'**
  String get enableStoragePermissionLegacyMessage;

  /// Confirmation dialog body when revoking storage permission on Android 8-10 (API 26-29) -- apps can't revoke their own runtime grants, so this must go through Settings
  ///
  /// In en, this message translates to:
  /// **'Android requires turning off storage permission in System Settings. Open Settings?'**
  String get disableStoragePermissionLegacyMessage;

  /// Button label to open the system settings app
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get openSettings;

  /// Button label in the quick password generator sheet (shown when creating a container) to accept the generated password and fill it into the password field
  ///
  /// In en, this message translates to:
  /// **'Use This Password'**
  String get useThisPasswordButton;

  /// Title of the quick password generator sheet shown when creating a container
  ///
  /// In en, this message translates to:
  /// **'Password Generator'**
  String get quickPasswordGeneratorSheetTitle;

  /// Switch title for exposing container content via the Android document provider
  ///
  /// In en, this message translates to:
  /// **'Android File Provider'**
  String get androidFileProviderTitle;

  /// Settings toggle subtitle
  ///
  /// In en, this message translates to:
  /// **'Expose new containers to Android File Picker by default'**
  String get androidFileProviderSubtitle;

  /// Settings picker label
  ///
  /// In en, this message translates to:
  /// **'Thumbnail Caching (default)'**
  String get thumbnailCachingDefaultLabel;

  /// Settings picker label
  ///
  /// In en, this message translates to:
  /// **'Thumbnail Quality (default)'**
  String get thumbnailQualityDefaultLabel;

  /// Settings subsection header
  ///
  /// In en, this message translates to:
  /// **'File Associations'**
  String get fileAssociationsHeader;

  /// Empty state text for the file associations list
  ///
  /// In en, this message translates to:
  /// **'No saved file associations.'**
  String get noFileAssociationsYet;

  /// Header above the list of remembered file associations
  ///
  /// In en, this message translates to:
  /// **'Default actions when opening non-standard files:'**
  String get defaultActionsHeader;

  /// Tooltip for the button that deletes a remembered file association
  ///
  /// In en, this message translates to:
  /// **'Remove association'**
  String get removeAssociationTooltip;

  /// Settings section header for export/import of app settings
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get sectionBackupRestore;

  /// Settings row title for exporting app settings to a file
  ///
  /// In en, this message translates to:
  /// **'Export settings'**
  String get exportSettingsTitle;

  /// Settings row subtitle for exporting app settings to a file
  ///
  /// In en, this message translates to:
  /// **'Save app, file manager, media player and text editor settings to a file. Skins optional.'**
  String get exportSettingsSubtitle;

  /// Settings row title for importing app settings from a file
  ///
  /// In en, this message translates to:
  /// **'Import settings'**
  String get importSettingsTitle;

  /// Settings row subtitle for importing app settings from a file
  ///
  /// In en, this message translates to:
  /// **'Restore app, file manager, media player and text editor settings from a file'**
  String get importSettingsSubtitle;

  /// Confirmation dialog title before overwriting settings with an imported file
  ///
  /// In en, this message translates to:
  /// **'Import settings?'**
  String get importSettingsConfirmTitle;

  /// Confirmation dialog message before overwriting settings with an imported file
  ///
  /// In en, this message translates to:
  /// **'Replaces your app settings. Skins and layout are kept. Can\'t be undone.'**
  String get importSettingsConfirmMessage;

  /// Export chooser option: export settings without custom skins
  ///
  /// In en, this message translates to:
  /// **'Settings only'**
  String get exportSettingsOnlyTitle;

  /// Subtitle of the settings-only export option, naming what the file contains
  ///
  /// In en, this message translates to:
  /// **'App, file manager, media player and text editor settings'**
  String get exportSettingsOnlySubtitle;

  /// Export chooser option: export settings together with custom skins
  ///
  /// In en, this message translates to:
  /// **'Settings and skins'**
  String get exportSettingsWithSkinsTitle;

  /// Subtitle of the settings-and-skins export option
  ///
  /// In en, this message translates to:
  /// **'Also saves your custom app skins'**
  String get exportSettingsWithSkinsSubtitle;

  /// Confirmation message before importing a settings file that also restores layout and look (no skins in the file)
  ///
  /// In en, this message translates to:
  /// **'Replaces your app, file manager, media player and text editor settings, including layout. Skins are kept. Can\'t be undone.'**
  String get importSettingsConfirmFullMessage;

  /// Confirmation message before importing a settings file that also restores layout and adds its skins
  ///
  /// In en, this message translates to:
  /// **'Replaces your app, file manager, media player and text editor settings, including layout, and adds this file\'s skins. Skins you already have are replaced. Can\'t be undone.'**
  String get importSettingsConfirmFullSkinsMessage;

  /// Snackbar shown after successfully exporting settings
  ///
  /// In en, this message translates to:
  /// **'Settings exported'**
  String get exportSettingsSuccessMessage;

  /// Snackbar shown after successfully importing settings
  ///
  /// In en, this message translates to:
  /// **'Settings imported'**
  String get importSettingsSuccessMessage;

  /// Snackbar shown when exporting settings fails
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t export settings'**
  String get exportSettingsErrorMessage;

  /// Snackbar shown when the picked import file isn't a recognizable settings bundle
  ///
  /// In en, this message translates to:
  /// **'That file isn\'t a valid settings export'**
  String get importSettingsInvalidFileMessage;

  /// Settings section header for developer/debug tools
  ///
  /// In en, this message translates to:
  /// **'Debug'**
  String get sectionDebug;

  /// Settings switch title for enabling verbose debug logs
  ///
  /// In en, this message translates to:
  /// **'Debug logging'**
  String get debugLoggingTitle;

  /// Settings switch subtitle explaining that debug logs help diagnose issues
  ///
  /// In en, this message translates to:
  /// **'Record detailed diagnostic logs for container operations'**
  String get debugLoggingSubtitle;

  /// Settings row title and screen title for the logcat viewer
  ///
  /// In en, this message translates to:
  /// **'Logcat'**
  String get logcatTitle;

  /// Settings row subtitle for the logcat viewer
  ///
  /// In en, this message translates to:
  /// **'View and save device logs'**
  String get logcatSubtitle;

  /// Snackbar shown after successfully saving the logcat output to a file
  ///
  /// In en, this message translates to:
  /// **'Log saved to {path}'**
  String logcatSavedMessage(String path);

  /// Snackbar shown when saving the logcat output fails
  ///
  /// In en, this message translates to:
  /// **'Failed to save log'**
  String get logcatSaveErrorMessage;

  /// Snackbar shown after copying logcat lines to the clipboard
  ///
  /// In en, this message translates to:
  /// **'Log copied to clipboard'**
  String get logcatCopiedMessage;

  /// Message shown when logcat cannot be started (e.g. permission denied or non-Android platform)
  ///
  /// In en, this message translates to:
  /// **'Logcat is not available on this device'**
  String get logcatUnavailableMessage;

  /// Placeholder shown in the logcat view while no lines have been received yet
  ///
  /// In en, this message translates to:
  /// **'Waiting for log lines…'**
  String get logcatEmptyMessage;

  /// Tooltip for the clear-log button in the logcat screen AppBar
  ///
  /// In en, this message translates to:
  /// **'Clear log'**
  String get logcatClearTooltip;

  /// Tooltip for the save-log button in the logcat screen AppBar
  ///
  /// In en, this message translates to:
  /// **'Save log'**
  String get logcatSaveTooltip;

  /// Filter tab for displaying only VaultExplorer app logs
  ///
  /// In en, this message translates to:
  /// **'App Only'**
  String get logcatFilterAppOnly;

  /// Filter tab for displaying all device/framework logs
  ///
  /// In en, this message translates to:
  /// **'All Logs'**
  String get logcatFilterAll;

  /// Placeholder hint in the logcat search bar
  ///
  /// In en, this message translates to:
  /// **'Search logs…'**
  String get logcatSearchHint;

  /// Snackbar shown after clearing the logcat buffer
  ///
  /// In en, this message translates to:
  /// **'Logs cleared'**
  String get logcatClearedMessage;

  /// Tooltip for the copy-log button in the logcat screen AppBar
  ///
  /// In en, this message translates to:
  /// **'Copy log'**
  String get logcatCopyTooltip;

  /// Button to retry a failed operation
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retryButton;

  /// Settings row title linking to the About screen
  ///
  /// In en, this message translates to:
  /// **'About VaultExplorer'**
  String get aboutAppTitle;

  /// Error snackbar when persisting settings fails
  ///
  /// In en, this message translates to:
  /// **'Failed to save settings'**
  String get failedToSaveSettings;

  /// Success snackbar after setting the master password
  ///
  /// In en, this message translates to:
  /// **'Master password set'**
  String get masterPasswordSetSnack;

  /// Validation error for an empty password field
  ///
  /// In en, this message translates to:
  /// **'Password cannot be empty'**
  String get passwordCannotBeEmpty;

  /// Validation error for a too-short password
  ///
  /// In en, this message translates to:
  /// **'At least 4 characters required'**
  String get atLeast4CharsRequired;

  /// Validation error when password and confirmation don't match
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordsDoNotMatch;

  /// Error shown when password hashing fails
  ///
  /// In en, this message translates to:
  /// **'Failed to hash password — please try again'**
  String get failedToHashPassword;

  /// Settings picker label for the app display language
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageLabel;

  /// Error shown when biometric auth is requested but unsupported
  ///
  /// In en, this message translates to:
  /// **'Biometric not available on this device'**
  String get biometricNotAvailable;

  /// Shown when biometric unlock was switched off because the device's enrolled biometrics changed
  ///
  /// In en, this message translates to:
  /// **'Device biometrics changed, so biometric unlock was turned off. Use your password.'**
  String get biometricsChangedFallbackMessage;

  /// Reason string shown by the OS biometric prompt
  ///
  /// In en, this message translates to:
  /// **'Unlock VaultExplorer'**
  String get unlockVaultExplorerReason;

  /// Error message including the platform's biometric error code
  ///
  /// In en, this message translates to:
  /// **'Biometric error: {code}'**
  String biometricErrorWithCode(String code);

  /// Error shown when the lock screen is in a lockout cooldown
  ///
  /// In en, this message translates to:
  /// **'Too many failed attempts. Try again in {seconds, plural, =1{1 second} other{{seconds} seconds}}.'**
  String tooManyFailedAttempts(num seconds);

  /// Validation error when submitting the lock screen with an empty password field
  ///
  /// In en, this message translates to:
  /// **'Enter your master password'**
  String get enterMasterPasswordPrompt;

  /// Error shown when a failed attempt triggers a new lockout
  ///
  /// In en, this message translates to:
  /// **'Incorrect password. Locked for {seconds}s due to {attempts, plural, =1{1 failed attempt} other{{attempts} failed attempts}}.'**
  String incorrectPasswordLockedFor(int seconds, num attempts);

  /// Error shown after a failed attempt that doesn't (yet) trigger a lockout
  ///
  /// In en, this message translates to:
  /// **'Incorrect password ({attempts, plural, =1{1 failed attempt} other{{attempts} failed attempts}}).'**
  String incorrectPasswordAttempts(num attempts);

  /// The app's wordmark as displayed on the lock screen (intentionally spaceless stylization, distinct from the 'Vault Explorer' task-switcher/about-screen name)
  ///
  /// In en, this message translates to:
  /// **'VaultExplorer'**
  String get brandNameNoSpace;

  /// Subtitle shown under the app logo on the lock screen
  ///
  /// In en, this message translates to:
  /// **'Enter your master password to continue'**
  String get enterPasswordSubtitle;

  /// Title-case text field label on the lock screen (distinct from the settings screen's sentence-case 'Master password')
  ///
  /// In en, this message translates to:
  /// **'Master Password'**
  String get masterPasswordFieldLabelTitleCase;

  /// Button label to submit the master password and unlock the app
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get unlock;

  /// Instruction/error for the pattern lock setup, shown as both a hint and a validation error
  ///
  /// In en, this message translates to:
  /// **'Connect at least 4 dots'**
  String get connectAtLeast4Dots;

  /// Error shown when the confirmation pattern doesn't match the first one drawn
  ///
  /// In en, this message translates to:
  /// **'Patterns don\'t match — try again'**
  String get patternsDontMatch;

  /// Title of the pattern unlock card
  ///
  /// In en, this message translates to:
  /// **'Draw Unlock Pattern'**
  String get drawUnlockPatternTitle;

  /// Title shown during the confirmation step of pattern lock setup
  ///
  /// In en, this message translates to:
  /// **'Confirm your pattern'**
  String get confirmPatternTitle;

  /// Subtitle instructing the user to redraw their pattern to confirm it
  ///
  /// In en, this message translates to:
  /// **'Draw the same pattern again'**
  String get drawSamePatternAgain;

  /// Instruction/error for the PIN lock setup, shown as both a hint and a validation error
  ///
  /// In en, this message translates to:
  /// **'Enter at least 4 digits'**
  String get enterAtLeast4Digits;

  /// Error shown when the confirmation PIN doesn't match the first one entered
  ///
  /// In en, this message translates to:
  /// **'PINs don\'t match — try again'**
  String get pinsDontMatch;

  /// Title shown during the first step of PIN lock setup
  ///
  /// In en, this message translates to:
  /// **'Create your unlock PIN'**
  String get createUnlockPinTitle;

  /// Title shown during the confirmation step of PIN lock setup
  ///
  /// In en, this message translates to:
  /// **'Confirm your PIN'**
  String get confirmPinTitle;

  /// Subtitle instructing the user to re-enter their PIN to confirm it
  ///
  /// In en, this message translates to:
  /// **'Enter the same PIN again'**
  String get enterSamePinAgain;

  /// Card title shown above the PIN keypad when unlocking a container, both from local storage and from a USB drive
  ///
  /// In en, this message translates to:
  /// **'Enter Unlock PIN'**
  String get enterUnlockPinTitle;

  /// Shown when a container is set to PIN unlock but no PIN hash is stored
  ///
  /// In en, this message translates to:
  /// **'No PIN configured. Please enter password manually.'**
  String get noPinConfiguredMessage;

  /// Shown when PIN-unlock lockout is triggered by a failed attempt
  ///
  /// In en, this message translates to:
  /// **'Too many failed attempts. Locked for {seconds}s.'**
  String pinLockedForSeconds(int seconds);

  /// Shown when a correct PIN was entered but no cached password/keyfile exists yet to complete the unlock
  ///
  /// In en, this message translates to:
  /// **'Setting up secure credentials. Unlock manually once to allow PIN access.'**
  String get initSecureCredsPinMessage;

  /// Button label to configure a PIN unlock when none is set yet
  ///
  /// In en, this message translates to:
  /// **'Set PIN'**
  String get setPinButton;

  /// Button label to replace an already-configured PIN unlock
  ///
  /// In en, this message translates to:
  /// **'Change PIN'**
  String get changePinButton;

  /// Snackbar warning shown when trying to save container settings with PIN unlock selected but no PIN configured
  ///
  /// In en, this message translates to:
  /// **'Set up a PIN before saving.'**
  String get pinSetupRequiredBeforeSaving;

  /// Inline validation message shown above the save button when PIN unlock is selected but no PIN configured
  ///
  /// In en, this message translates to:
  /// **'Set up a PIN above before saving.'**
  String get pinSetupRequiredAboveBeforeSaving;

  /// Title of the sheet shown to re-authenticate into locked container settings via PIN
  ///
  /// In en, this message translates to:
  /// **'Verify PIN'**
  String get verifyPinTitle;

  /// Error shown when the entered PIN doesn't match while re-authenticating into locked container settings
  ///
  /// In en, this message translates to:
  /// **'Incorrect PIN'**
  String get incorrectPinError;

  /// Tooltip for an overflow/more-options menu button
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get moreOptionsTooltip;

  /// Snackbar shown when trying to unlock a container that's already open
  ///
  /// In en, this message translates to:
  /// **'This container is already mounted.'**
  String get containerAlreadyMounted;

  /// Error when a picked folder doesn't match any supported folder-vault format
  ///
  /// In en, this message translates to:
  /// **'No masterkey.cryptomator, gocryptfs.conf, or cryfs.config in this folder.'**
  String get noVaultFolderFormatDetected;

  /// Error when relocating a container whose saved record has gone missing
  ///
  /// In en, this message translates to:
  /// **'Saved settings for this container could not be found.'**
  String get savedContainerSettingsNotFound;

  /// Error when relocating a container to a new file/folder fails
  ///
  /// In en, this message translates to:
  /// **'Could not update the container location: {error}'**
  String couldNotUpdateContainerLocation(String error);

  /// Error when the system file/folder picker fails
  ///
  /// In en, this message translates to:
  /// **'File picker failed: {error}'**
  String filePickerFailed(String error);

  /// Error when neither a password nor keyfiles were provided to unlock
  ///
  /// In en, this message translates to:
  /// **'Password or keyfiles required'**
  String get passwordOrKeyfilesRequired;

  /// Error message when folder-vault unlock fails
  ///
  /// In en, this message translates to:
  /// **'Incorrect password or invalid vault'**
  String get incorrectPasswordOrInvalidVault;

  /// Error message when container unlock fails
  ///
  /// In en, this message translates to:
  /// **'Incorrect password or invalid container'**
  String get incorrectPasswordOrInvalidContainer;

  /// Generic progress label while decrypting
  ///
  /// In en, this message translates to:
  /// **'Decrypting…'**
  String get decryptingLabel;

  /// Status shown while a selected container is being checked or unlocked, especially when it is stored remotely
  ///
  /// In en, this message translates to:
  /// **'Loading container… Large or cloud containers can take a while.'**
  String get loadingContainerFromStorage;

  /// Progress label while trying successive LUKS keyslots
  ///
  /// In en, this message translates to:
  /// **'Trying keyslot {attempted} of {total}…'**
  String luksKeyslotProgress(int attempted, int total);

  /// Progress label while trying a LUKS keyslot when the total count isn't known yet
  ///
  /// In en, this message translates to:
  /// **'Trying keyslot…'**
  String get luksKeyslotProgressUnknown;

  /// Progress label while trying successive BitLocker credentials
  ///
  /// In en, this message translates to:
  /// **'Verifying credential {attempted} of {total}…'**
  String bitlockerCredentialProgress(int attempted, int total);

  /// Progress label while verifying a BitLocker credential when the total count isn't known yet
  ///
  /// In en, this message translates to:
  /// **'Verifying credential…'**
  String get bitlockerCredentialProgressUnknown;

  /// Progress label showing the hash/cipher algorithm combination currently being tried for a VeraCrypt volume
  ///
  /// In en, this message translates to:
  /// **'Trying {algo} ({slotName})…'**
  String veracryptAlgoProgress(String algo, String slotName);

  /// Title of the sheet when mounting a brand-new container (none picked yet)
  ///
  /// In en, this message translates to:
  /// **'Mount Container'**
  String get mountContainerTitle;

  /// Detected container-type label combining an untranslated format/brand name with 'Container', e.g. 'LUKS Container'
  ///
  /// In en, this message translates to:
  /// **'{format} Container'**
  String formatContainerLabel(String format);

  /// Detected container-type label combining an untranslated format/brand name with 'Vault', e.g. 'Cryptomator Vault'
  ///
  /// In en, this message translates to:
  /// **'{format} Vault'**
  String formatVaultLabel(String format);

  /// Generic label for an unidentified encrypted container
  ///
  /// In en, this message translates to:
  /// **'Encrypted Container'**
  String get encryptedContainerLabel;

  /// Placeholder hint prompting the user to pick a folder vault
  ///
  /// In en, this message translates to:
  /// **'Tap to select vault folder…'**
  String get tapToSelectVaultFolder;

  /// Placeholder hint prompting the user to pick a container file
  ///
  /// In en, this message translates to:
  /// **'Tap to select container file…'**
  String get tapToSelectContainerFile;

  /// Error card title when the container file cannot be found
  ///
  /// In en, this message translates to:
  /// **'Container Missing'**
  String get containerMissingTitle;

  /// Longer explanation shown when a saved container's file can't be found
  ///
  /// In en, this message translates to:
  /// **'The container was moved or deleted, or its storage is disconnected.'**
  String get containerMissingExplanation;

  /// Generic retry button label
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retryButtonLabel;

  /// Button to re-pick the location of a missing container's file
  ///
  /// In en, this message translates to:
  /// **'Locate File'**
  String get locateFileButtonLabel;

  /// Button to switch from biometric prompt to manual password entry
  ///
  /// In en, this message translates to:
  /// **'Use Password'**
  String get usePasswordButtonLabel;

  /// Button to trigger the biometric authentication prompt
  ///
  /// In en, this message translates to:
  /// **'Authenticate'**
  String get authenticateButtonLabel;

  /// Button to switch from pattern entry to manual password entry
  ///
  /// In en, this message translates to:
  /// **'Use Password instead'**
  String get usePasswordInsteadButtonLabel;

  /// Tooltip on the bookmark icon shown when the password field was prefilled from a saved credential
  ///
  /// In en, this message translates to:
  /// **'Using saved password'**
  String get usingSavedPasswordTooltip;

  /// Helper note shown under the keyfile picker for LUKS containers
  ///
  /// In en, this message translates to:
  /// **'For LUKS containers the keyfile replaces the password.'**
  String get luksKeyfileReplacesPasswordNote;

  /// Subtitle explaining read-only mode for a container
  ///
  /// In en, this message translates to:
  /// **'Mount without allowing changes to this container'**
  String get readOnlyModeContainerSubtitle;

  /// Toggle label to remember/pin a newly mounted container
  ///
  /// In en, this message translates to:
  /// **'Remember container'**
  String get rememberContainerLabel;

  /// Subtitle explaining the remember-container toggle
  ///
  /// In en, this message translates to:
  /// **'Pin container on dashboard for quick access'**
  String get rememberContainerSubtitle;

  /// Button to cancel an in-progress unlock operation
  ///
  /// In en, this message translates to:
  /// **'Cancel Unlock'**
  String get cancelUnlockButtonLabel;

  /// Noun substituted into the biometric prompt reason when unlocking a local container, e.g. 'Authenticate to unlock container'
  ///
  /// In en, this message translates to:
  /// **'container'**
  String get biometricSubjectContainer;

  /// Noun substituted into the biometric prompt reason when unlocking a USB drive, e.g. 'Authenticate to unlock USB drive'
  ///
  /// In en, this message translates to:
  /// **'USB drive'**
  String get biometricSubjectUsbDrive;

  /// Fallback message when no saved password exists for biometric/pattern unlock of a USB drive
  ///
  /// In en, this message translates to:
  /// **'No saved password found. Please enter it manually.'**
  String get usbNoSavedCredentialsMessage;

  /// Progress label shown while a USB drive is being decrypted
  ///
  /// In en, this message translates to:
  /// **'Decrypting drive…'**
  String get decryptingDriveLabel;

  /// AppBar title when reconnecting a previously saved USB drive
  ///
  /// In en, this message translates to:
  /// **'Reconnect \"{label}\"'**
  String reconnectUsbDriveTitle(String label);

  /// AppBar title when unlocking a new USB drive
  ///
  /// In en, this message translates to:
  /// **'Unlock USB Drive'**
  String get unlockUsbDriveTitle;

  /// Title shown when no USB storage devices are found
  ///
  /// In en, this message translates to:
  /// **'No USB Storage Detected'**
  String get noUsbStorageDetectedTitle;

  /// Reason shown by the OS biometric prompt, combined with a source-specific subject noun
  ///
  /// In en, this message translates to:
  /// **'Authenticate to unlock {subject}'**
  String authenticateToUnlockPrompt(String subject);

  /// Error shown when a pattern is submitted but none is on record
  ///
  /// In en, this message translates to:
  /// **'No pattern configured. Please enter password manually.'**
  String get noPatternConfiguredMessage;

  /// Error shown when a new pattern-unlock lockout is triggered
  ///
  /// In en, this message translates to:
  /// **'Too many failed attempts. Locked for {seconds}s.'**
  String patternLockedForSeconds(int seconds);

  /// Message shown when biometric unlock has no saved credentials to use yet, for a local container
  ///
  /// In en, this message translates to:
  /// **'Setting up secure credentials. Unlock manually once to allow biometric access.'**
  String get initSecureCredsBiometricMessage;

  /// Message shown when pattern unlock has no saved credentials to use yet, for a local container
  ///
  /// In en, this message translates to:
  /// **'Setting up secure credentials. Unlock manually once to allow pattern access.'**
  String get initSecureCredsPatternMessage;

  /// Add-vault option title
  ///
  /// In en, this message translates to:
  /// **'Mount existing container'**
  String get mountExistingContainerTitle;

  /// Title for the USB drive mount sheet
  ///
  /// In en, this message translates to:
  /// **'Mount USB Drive'**
  String get mountUsbDriveTitle;

  /// Add-vault option subtitle
  ///
  /// In en, this message translates to:
  /// **'Unlock a container on an OTG flash drive'**
  String get mountUsbDriveSubtitle;

  /// Add-vault option title
  ///
  /// In en, this message translates to:
  /// **'Format USB drive'**
  String get formatUsbDriveTitle;

  /// Add-vault option subtitle
  ///
  /// In en, this message translates to:
  /// **'Erase a drive and create a new encrypted container on it'**
  String get formatUsbDriveSubtitle;

  /// Add-vault option title
  ///
  /// In en, this message translates to:
  /// **'Create new container'**
  String get createNewContainerTitle;

  /// Warning snackbar when trying to remove a currently mounted container
  ///
  /// In en, this message translates to:
  /// **'Lock the container before removing it.'**
  String get lockBeforeRemovingWarning;

  /// Tooltip for the settings icon button
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTooltip;

  /// Floating action button label to add a new vault
  ///
  /// In en, this message translates to:
  /// **'Add vault'**
  String get addVaultFabLabel;

  /// Undo bar text after removing a container from the dashboard list
  ///
  /// In en, this message translates to:
  /// **'Removed \"{label}\"'**
  String removedLabelUndo(String label);

  /// Button label to undo the last removal
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// Error shown when the PDF viewer is opened without a file, container path, or local URI
  ///
  /// In en, this message translates to:
  /// **'No PDF source provided.'**
  String get pdfViewerNoSourceProvided;

  /// Error shown when a PDF file inside a vault container has zero or unreadable size
  ///
  /// In en, this message translates to:
  /// **'PDF file is empty or unreadable.'**
  String get pdfViewerFileEmpty;

  /// Fallback text shown when the PDF viewer has no error, isn't loading, but has no document to display
  ///
  /// In en, this message translates to:
  /// **'No PDF document loaded.'**
  String get pdfViewerNoDocumentLoaded;

  /// Generic Add action button label
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// Generic Reset action button label
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// Error when exposing a folder to the Android Document Provider fails
  ///
  /// In en, this message translates to:
  /// **'Could not expose \"{name}\".'**
  String couldNotExpose(String name);

  /// Confirmation after exposing a folder to the Android Document Provider
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" is now available to other apps.'**
  String nowAvailableToOtherApps(String name);

  /// Error when unmounting a folder from the Android Document Provider fails
  ///
  /// In en, this message translates to:
  /// **'Could not unmount \"{name}\".'**
  String couldNotUnmount(String name);

  /// Status message after pinning items
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Pinned 1 item} other{Pinned {count} items}}'**
  String pinnedCount(num count);

  /// Status message after unpinning items
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Unpinned 1 item} other{Unpinned {count} items}}'**
  String unpinnedCount(num count);

  /// Warning shown when browsing a read-only container with in-container thumbnail caching selected
  ///
  /// In en, this message translates to:
  /// **'Read-only mount — thumbnails show but aren\'t saved in the container this session.'**
  String get readOnlyThumbnailWarning;

  /// Error status when listing a directory fails
  ///
  /// In en, this message translates to:
  /// **'Failed loading folder: {type}'**
  String failedLoadingFolder(String type);

  /// Error status when opening an archive fails
  ///
  /// In en, this message translates to:
  /// **'Failed to read archive: {type}'**
  String failedToReadArchive(String type);

  /// Title of the dialog prompting for a password to open an encrypted archive
  ///
  /// In en, this message translates to:
  /// **'Password Protected'**
  String get archivePasswordPromptTitle;

  /// Explanatory message in the dialog prompting for an archive's password
  ///
  /// In en, this message translates to:
  /// **'Password-protected archive. Enter the password to view it.'**
  String get archivePasswordPromptMessage;

  /// Error status when extracting a single file from an open archive fails
  ///
  /// In en, this message translates to:
  /// **'Failed to read file from archive'**
  String get failedToReadFileFromArchive;

  /// Error status when extracting a single file from an open archive throws
  ///
  /// In en, this message translates to:
  /// **'Failed to extract file: {type}'**
  String failedToExtractFile(String type);

  /// Error status when opening a vault item (password, note, etc.) fails
  ///
  /// In en, this message translates to:
  /// **'Failed to read secure item'**
  String get failedToReadSecureItem;

  /// Dialog title for choosing how to open a file with no remembered association
  ///
  /// In en, this message translates to:
  /// **'Open File'**
  String get openFileDialogTitle;

  /// Dialog subtitle asking how to open a specific file
  ///
  /// In en, this message translates to:
  /// **'Choose how to open \"{name}\":'**
  String chooseHowToOpen(String name);

  /// Option label to choose a specific MIME type to open the file as
  ///
  /// In en, this message translates to:
  /// **'Open As…'**
  String get openAsEllipsis;

  /// Description of the open-as option
  ///
  /// In en, this message translates to:
  /// **'Choose file type to open as'**
  String get chooseFileTypeToOpenAs;

  /// Checkbox label to remember the open-with choice for a given extension
  ///
  /// In en, this message translates to:
  /// **'Always remember choice for .{ext} files'**
  String alwaysRememberChoiceExt(String ext);

  /// Checkbox label to remember the open-with choice for extensionless files
  ///
  /// In en, this message translates to:
  /// **'Always remember choice for files without extension'**
  String get alwaysRememberChoiceNoExt;

  /// Dialog title for picking a MIME type to force-open a file as
  ///
  /// In en, this message translates to:
  /// **'Open As'**
  String get openAsDialogTitle;

  /// MIME type option: plain text
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get mimeTypeText;

  /// MIME type option: image
  ///
  /// In en, this message translates to:
  /// **'Image'**
  String get mimeTypeImage;

  /// MIME type option: video
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get mimeTypeVideo;

  /// MIME type option: audio
  ///
  /// In en, this message translates to:
  /// **'Audio'**
  String get mimeTypeAudio;

  /// MIME type option: archive/zip
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get mimeTypeArchive;

  /// MIME type option: any other/unknown type
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get mimeTypeOther;

  /// Status message while recursively scanning for playable media
  ///
  /// In en, this message translates to:
  /// **'Scanning subfolders for media…'**
  String get scanningSubfoldersForMedia;

  /// Error status when a recursive media scan finds nothing
  ///
  /// In en, this message translates to:
  /// **'No media files found in this folder or its subfolders'**
  String get noMediaFilesFoundRecursive;

  /// Error status when a recursive media scan throws
  ///
  /// In en, this message translates to:
  /// **'Failed to scan subfolders: {error}'**
  String failedToScanSubfolders(String error);

  /// Live-updating status while recursively scanning for playable media, showing how many folders have been checked so far
  ///
  /// In en, this message translates to:
  /// **'Scanning subfolders for media… {count} checked'**
  String scanningSubfoldersForMediaProgress(int count);

  /// Status shown after the user cancels an in-progress recursive media scan
  ///
  /// In en, this message translates to:
  /// **'Media scan cancelled'**
  String get mediaScanCancelled;

  /// Error status when a recursive media scan hits its folder-count safety cap without finding any media
  ///
  /// In en, this message translates to:
  /// **'Scan stopped after many folders. No media found.'**
  String get mediaScanLimitReached;

  /// Error status when no external app can handle a file
  ///
  /// In en, this message translates to:
  /// **'No app found for this file type'**
  String get noAppFoundForFileType;

  /// Error status when opening a file with an external app fails
  ///
  /// In en, this message translates to:
  /// **'Could not open \"{name}\"'**
  String couldNotOpenFile(String name);

  /// Error status when sharing the selected files with another app fails
  ///
  /// In en, this message translates to:
  /// **'Could not share the selected files'**
  String get couldNotShareFiles;

  /// Error when starting a cut operation on a read-only container
  ///
  /// In en, this message translates to:
  /// **'Read-only container — items can\'t be moved.'**
  String get readOnlyCantMove;

  /// Error when pasting into a read-only container
  ///
  /// In en, this message translates to:
  /// **'Read-only container — items can\'t be pasted.'**
  String get readOnlyCantPaste;

  /// Error when the clipboard's source container can't be identified
  ///
  /// In en, this message translates to:
  /// **'Clipboard source is invalid'**
  String get clipboardSourceInvalid;

  /// Error when a cross-container paste is attempted but not supported by the current screen
  ///
  /// In en, this message translates to:
  /// **'Cross-container paste is not configured.'**
  String get crossContainerPasteNotConfigured;

  /// Error when the clipboard's source container is no longer mounted
  ///
  /// In en, this message translates to:
  /// **'Both containers must stay mounted to paste between them.'**
  String get crossContainerPasteRequiresBothMounted;

  /// Error when attempting to delete items from a read-only container
  ///
  /// In en, this message translates to:
  /// **'Read-only container — items can\'t be deleted.'**
  String get readOnlyCantDelete;

  /// Status message after exporting files to device storage
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Exported 1 file} other{Exported {count} files}}'**
  String exportedCount(num count);

  /// Status message when an export operation returns zero files
  ///
  /// In en, this message translates to:
  /// **'Export cancelled or failed'**
  String get exportCancelledOrFailed;

  /// Confirmation dialog title after an import, asking whether to delete the source
  ///
  /// In en, this message translates to:
  /// **'Delete original?'**
  String get deleteOriginalTitle;

  /// Confirmation dialog body for deleting the original imported folder
  ///
  /// In en, this message translates to:
  /// **'Imported. Delete the original folder from your device?'**
  String get deleteOriginalFolderMessage;

  /// Confirmation dialog body for deleting the original imported files
  ///
  /// In en, this message translates to:
  /// **'Imported. Delete the original files from your device?'**
  String get deleteOriginalFilesMessage;

  /// Button label to keep the original imported files/folder on-device
  ///
  /// In en, this message translates to:
  /// **'Keep original'**
  String get keepOriginal;

  /// Button label to delete the original imported files/folder from-device
  ///
  /// In en, this message translates to:
  /// **'Delete original'**
  String get deleteOriginalButton;

  /// Status message after deleting import source files
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Deleted 1 original item} other{Deleted {count} original items}}'**
  String deletedOriginalCount(num count);

  /// Error status when deleting import source files fails
  ///
  /// In en, this message translates to:
  /// **'Could not securely delete original(s)'**
  String get couldNotDeleteOriginals;

  /// Status message after successfully saving a captured video
  ///
  /// In en, this message translates to:
  /// **'Video saved'**
  String get videoCapturedEncrypted;

  /// Status message after successfully saving a captured photo
  ///
  /// In en, this message translates to:
  /// **'Photo saved'**
  String get photoCapturedEncrypted;

  /// Error status when in-app camera capture throws
  ///
  /// In en, this message translates to:
  /// **'Camera capture failed: {type}'**
  String cameraCaptureFailed(String type);

  /// Confirmation dialog body before extracting an archive
  ///
  /// In en, this message translates to:
  /// **'Extract all files to the folder \"{folder}\"?'**
  String extractAllFilesToFolder(String folder);

  /// Button label to confirm extracting an archive
  ///
  /// In en, this message translates to:
  /// **'Extract'**
  String get extract;

  /// Status message after successfully extracting an archive
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Extracted 1 file} other{Extracted {count} files}}'**
  String extractedCount(num count);

  /// Error status when extracting an archive throws
  ///
  /// In en, this message translates to:
  /// **'Failed to extract: {type}'**
  String failedToExtractGeneric(String type);

  /// Selection-menu item label to compress the current selection into a new .zip archive
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get archiveSelectionAction;

  /// Title of the dialog for naming a new archive before it's compressed
  ///
  /// In en, this message translates to:
  /// **'Create Archive'**
  String get createArchiveTitle;

  /// Error status when compressing a selection into an archive throws
  ///
  /// In en, this message translates to:
  /// **'Failed to create archive: {type}'**
  String failedToArchiveGeneric(String type);

  /// Checkbox label in the create-archive dialog (7z only): also encrypt the file names inside the archive, not just their contents
  ///
  /// In en, this message translates to:
  /// **'Encrypt file names'**
  String get createArchiveEncryptFilenames;

  /// Tooltip for closing the in-folder search bar
  ///
  /// In en, this message translates to:
  /// **'Close search'**
  String get closeSearchTooltip;

  /// Tooltip for opening the in-folder search bar
  ///
  /// In en, this message translates to:
  /// **'Search in this folder'**
  String get searchInThisFolderTooltip;

  /// Tooltip for the action bar button that plays all media in the current folder
  ///
  /// In en, this message translates to:
  /// **'Play media here'**
  String get playMediaHereTooltip;

  /// Display label for a container's top-level root folder
  ///
  /// In en, this message translates to:
  /// **'Root'**
  String get rootFolderLabel;

  /// Error when the folder-vault destination picker throws
  ///
  /// In en, this message translates to:
  /// **'Folder picker failed: {error}'**
  String folderPickerFailed(String error);

  /// Bottom sheet title for the add-vault options
  ///
  /// In en, this message translates to:
  /// **'Add a vault'**
  String get addAVaultTitle;

  /// Validation error when creating a folder vault without picking a destination
  ///
  /// In en, this message translates to:
  /// **'Select an empty destination folder first'**
  String get selectEmptyDestinationFolderFirst;

  /// Validation error when a required password field is empty
  ///
  /// In en, this message translates to:
  /// **'A password is required'**
  String get passwordRequired;

  /// Success snackbar after creating a folder vault
  ///
  /// In en, this message translates to:
  /// **'Vault created successfully.'**
  String get vaultCreatedSuccessfully;

  /// Error shown when folder vault creation returns failure
  ///
  /// In en, this message translates to:
  /// **'Vault creation failed — the folder must be empty.'**
  String get vaultCreationFailedEmptyFolder;

  /// Fallback error message when a platform exception has no message
  ///
  /// In en, this message translates to:
  /// **'Unknown error occurred'**
  String get unknownErrorOccurred;

  /// Validation error when the container file name field is empty
  ///
  /// In en, this message translates to:
  /// **'Container name is required'**
  String get containerNameRequired;

  /// Validation error for the container size field
  ///
  /// In en, this message translates to:
  /// **'Enter a valid size greater than 0'**
  String get enterValidSizeGreaterThanZero;

  /// Validation error when creating a container with neither a password nor keyfiles
  ///
  /// In en, this message translates to:
  /// **'A password or at least one keyfile is required'**
  String get passwordOrKeyfileRequired;

  /// Validation error when the outer volume password confirmation doesn't match
  ///
  /// In en, this message translates to:
  /// **'Standard volume passwords do not match'**
  String get standardVolumePasswordsDoNotMatch;

  /// Validation error when the hidden volume password confirmation doesn't match
  ///
  /// In en, this message translates to:
  /// **'Hidden volume passwords do not match'**
  String get hiddenVolumePasswordsDoNotMatch;

  /// Success snackbar after creating a container file
  ///
  /// In en, this message translates to:
  /// **'Container file created successfully.'**
  String get containerFileCreatedSuccessfully;

  /// Error shown when container creation returns failure
  ///
  /// In en, this message translates to:
  /// **'Container creation cancelled or failed.'**
  String get containerCreationCancelledOrFailed;

  /// Error shown when the chosen destination can't fit the requested container size
  ///
  /// In en, this message translates to:
  /// **'Not enough free space. Need {needed}, have {available}.'**
  String insufficientSpaceForContainer(String needed, String available);

  /// Segmented button option: create a single encrypted container file
  ///
  /// In en, this message translates to:
  /// **'Container File'**
  String get vaultKindContainerFile;

  /// Segmented button option / section header: create a folder-based encrypted vault (Cryptomator/Gocryptfs/CryFS)
  ///
  /// In en, this message translates to:
  /// **'Folder Vault'**
  String get vaultKindFolderVault;

  /// Label for the inner filesystem picker when creating a container
  ///
  /// In en, this message translates to:
  /// **'Format File System'**
  String get formatFileSystemLabel;

  /// Label above the VeraCrypt/LUKS1/LUKS2 format selector
  ///
  /// In en, this message translates to:
  /// **'Container Format'**
  String get containerFormatLabel;

  /// Text field label for the new container's file name
  ///
  /// In en, this message translates to:
  /// **'File Name'**
  String get fileNameLabel;

  /// Text field label for the new container's size
  ///
  /// In en, this message translates to:
  /// **'Container Size'**
  String get containerSizeLabel;

  /// Label for the MB/GB size unit picker
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get unitLabel;

  /// Generic title-case Password text field label
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordFieldLabel;

  /// Title-case Confirm Password text field label
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirmPasswordFieldLabelTitleCase;

  /// Section header for the hidden volume creation form
  ///
  /// In en, this message translates to:
  /// **'Hidden Volume'**
  String get hiddenVolumeHeader;

  /// Switch title to enable creating a hidden volume
  ///
  /// In en, this message translates to:
  /// **'Create Hidden Volume'**
  String get createHiddenVolumeToggleTitle;

  /// Switch subtitle explaining the hidden volume feature when enabled
  ///
  /// In en, this message translates to:
  /// **'Create an invisible secondary volume'**
  String get createInvisibleSecondaryVolume;

  /// Switch subtitle explaining why the hidden volume toggle is disabled
  ///
  /// In en, this message translates to:
  /// **'Set outer password or keyfiles first to enable'**
  String get setOuterPasswordFirstToEnable;

  /// Text field label for the hidden volume's password
  ///
  /// In en, this message translates to:
  /// **'Hidden Password'**
  String get hiddenPasswordLabel;

  /// Text field label for confirming the hidden volume's password
  ///
  /// In en, this message translates to:
  /// **'Confirm Hidden Password'**
  String get confirmHiddenPasswordLabel;

  /// Text field label for the hidden volume's size
  ///
  /// In en, this message translates to:
  /// **'Hidden Size'**
  String get hiddenSizeLabel;

  /// Size unit option with expanded unit name
  ///
  /// In en, this message translates to:
  /// **'MB (Megabytes)'**
  String get unitMbMegabytes;

  /// Size unit option with expanded unit name
  ///
  /// In en, this message translates to:
  /// **'GB (Gigabytes)'**
  String get unitGbGigabytes;

  /// Label for the hidden volume's inner filesystem picker
  ///
  /// In en, this message translates to:
  /// **'Hidden File System'**
  String get hiddenFileSystemLabel;

  /// Label above the Cryptomator/Gocryptfs/CryFS format selector
  ///
  /// In en, this message translates to:
  /// **'Vault Format'**
  String get vaultFormatLabel;

  /// Label above the AES-256-GCM/XChaCha20-Poly1305 cipher picker shown when creating a new gocryptfs vault
  ///
  /// In en, this message translates to:
  /// **'Content Cipher'**
  String get gocryptfsCipherLabel;

  /// Option in the gocryptfs filename picker when creating a vault: every folder gets its own random gocryptfs.diriv (the gocryptfs default)
  ///
  /// In en, this message translates to:
  /// **'Random per folder (default)'**
  String get gocryptfsNamesRandomIvOption;

  /// Option in the gocryptfs filename picker when creating a vault: gocryptfs -deterministic-names. No gocryptfs.diriv files, so devices that create the same folder offline produce identical ciphertext
  ///
  /// In en, this message translates to:
  /// **'Deterministic (for synced folders)'**
  String get gocryptfsNamesDeterministicOption;

  /// Label above the XChaCha20-Poly1305/AES-256-GCM cipher picker shown when creating a new CryFS vault
  ///
  /// In en, this message translates to:
  /// **'Content Cipher'**
  String get cryfsCipherLabel;

  /// Label above the on-disk block size picker shown when creating a new CryFS vault
  ///
  /// In en, this message translates to:
  /// **'Block Size'**
  String get cryfsBlockSizeLabel;

  /// Label shown once a folder vault destination has been picked
  ///
  /// In en, this message translates to:
  /// **'Destination Folder'**
  String get destinationFolderLabel;

  /// Label shown before a folder vault destination has been picked
  ///
  /// In en, this message translates to:
  /// **'Select an empty folder'**
  String get selectEmptyFolderLabel;

  /// Placeholder hint for the folder vault destination picker card
  ///
  /// In en, this message translates to:
  /// **'Tap to choose where vault will be created…'**
  String get tapToChooseVaultLocation;

  /// Informational note below the folder vault creation form
  ///
  /// In en, this message translates to:
  /// **'Folder vaults don\'t support keyfiles, PIM, hidden volumes or VeraCrypt/LUKS ciphers.'**
  String get folderVaultLimitationsNote;

  /// Button label to create a new vault
  ///
  /// In en, this message translates to:
  /// **'Create Vault'**
  String get createVaultButton;

  /// Submit button label when creating a container file
  ///
  /// In en, this message translates to:
  /// **'Create Container'**
  String get createContainerButton;

  /// Warning shown when trying to leave the screen while a folder vault is being created
  ///
  /// In en, this message translates to:
  /// **'Vault creation in progress. Please wait.'**
  String get vaultCreationInProgressWait;

  /// Warning shown when trying to leave the screen while a container file is being created
  ///
  /// In en, this message translates to:
  /// **'Container creation in progress. Please wait.'**
  String get containerCreationInProgressWait;

  /// AppBar title when creating a folder vault
  ///
  /// In en, this message translates to:
  /// **'Create Encrypted Vault'**
  String get createEncryptedVaultTitle;

  /// AppBar title when creating a container file
  ///
  /// In en, this message translates to:
  /// **'Create Encrypted Container'**
  String get createEncryptedContainerTitle;

  /// Short abbreviation for megabytes
  ///
  /// In en, this message translates to:
  /// **'MB'**
  String get unitMbShort;

  /// Short abbreviation for gigabytes
  ///
  /// In en, this message translates to:
  /// **'GB'**
  String get unitGbShort;

  /// Error when the USB drive's capacity can't be auto-detected
  ///
  /// In en, this message translates to:
  /// **'Could not read drive capacity — enter size manually.'**
  String get couldNotReadDriveCapacity;

  /// Validation error when creating a USB container without selecting a device
  ///
  /// In en, this message translates to:
  /// **'Select a USB drive first'**
  String get selectUsbDriveFirst;

  /// Confirmation dialog title before formatting a USB drive
  ///
  /// In en, this message translates to:
  /// **'Erase \"{name}\"?'**
  String eraseDeviceTitle(String name);

  /// Confirmation dialog body before formatting a USB drive
  ///
  /// In en, this message translates to:
  /// **'This permanently erases everything on this USB drive and replaces it with a new encrypted container. Can\'t be undone.'**
  String get eraseDeviceMessage;

  /// Confirmation dialog button to proceed with erasing and formatting a USB drive
  ///
  /// In en, this message translates to:
  /// **'Erase & Create'**
  String get eraseAndCreateButton;

  /// Error shown when USB device access permission is missing at creation time
  ///
  /// In en, this message translates to:
  /// **'USB permission is required to continue'**
  String get usbPermissionRequiredToContinue;

  /// Success snackbar after formatting a USB drive with a new encrypted container
  ///
  /// In en, this message translates to:
  /// **'USB container created. Use \"Mount USB drive\" to unlock it.'**
  String get usbContainerCreatedSnack;

  /// Error shown when USB container creation returns failure
  ///
  /// In en, this message translates to:
  /// **'USB container creation failed.'**
  String get usbContainerCreationFailed;

  /// Warning banner shown on the USB container creation screen
  ///
  /// In en, this message translates to:
  /// **'Formatting erases everything on the drive.'**
  String get formattingErasesEverythingWarning;

  /// Label above the USB device picker list
  ///
  /// In en, this message translates to:
  /// **'Select USB Drive'**
  String get selectUsbDriveLabel;

  /// Empty state title when no USB devices are connected
  ///
  /// In en, this message translates to:
  /// **'No USB storage detected'**
  String get noUsbStorageDetected;

  /// Empty state message when no USB devices are connected
  ///
  /// In en, this message translates to:
  /// **'Connect an OTG drive to format'**
  String get connectOtgDriveToFormat;

  /// Button label to re-scan for connected USB devices
  ///
  /// In en, this message translates to:
  /// **'Refresh list'**
  String get refreshListButton;

  /// Status label for a USB device with permission already granted
  ///
  /// In en, this message translates to:
  /// **'Ready to format'**
  String get readyToFormat;

  /// Status label for a USB device that needs an access permission grant
  ///
  /// In en, this message translates to:
  /// **'Permission required'**
  String get permissionRequired;

  /// Status message while auto-detecting a USB drive's capacity
  ///
  /// In en, this message translates to:
  /// **'Reading drive capacity…'**
  String get readingDriveCapacity;

  /// Helper text under the USB container size field
  ///
  /// In en, this message translates to:
  /// **'Must not exceed the drive\'s actual capacity.'**
  String get mustNotExceedDriveCapacity;

  /// Switch title for skipping a full zero-fill when formatting a USB drive
  ///
  /// In en, this message translates to:
  /// **'Quick Format'**
  String get quickFormatTitle;

  /// Switch subtitle explaining Quick Format's tradeoff
  ///
  /// In en, this message translates to:
  /// **'Skips zero-filling. Faster, but old data isn\'t securely erased.'**
  String get quickFormatDescription;

  /// Submit button label to format the USB drive and create the container
  ///
  /// In en, this message translates to:
  /// **'Erase & Create Container'**
  String get eraseAndCreateContainerButton;

  /// Warning shown when trying to leave the screen while a USB container is being created
  ///
  /// In en, this message translates to:
  /// **'Container creation in progress. Please wait.'**
  String get usbContainerCreationInProgressWait;

  /// AppBar title for the USB drive formatting screen
  ///
  /// In en, this message translates to:
  /// **'Format USB Drive'**
  String get formatUsbDriveScreenTitle;

  /// Label for the playlist transition effect settings option
  ///
  /// In en, this message translates to:
  /// **'Playlist Transition Animation'**
  String get playlistTransitionAnimationLabel;

  /// Playlist transition effect: default horizontal slide
  ///
  /// In en, this message translates to:
  /// **'Slide (Default)'**
  String get playlistTransitionSlideLabel;

  /// Playlist transition effect: cross-fade
  ///
  /// In en, this message translates to:
  /// **'Fade'**
  String get playlistTransitionFadeLabel;

  /// Playlist transition effect: zoom and scale
  ///
  /// In en, this message translates to:
  /// **'Zoom & Scale'**
  String get playlistTransitionZoomLabel;

  /// Playlist transition effect: 3D depth stack
  ///
  /// In en, this message translates to:
  /// **'Depth Stack'**
  String get playlistTransitionDepthLabel;

  /// Playlist transition effect: 3D cube rotation
  ///
  /// In en, this message translates to:
  /// **'3D Cube'**
  String get playlistTransitionCubeLabel;

  /// Playlist transition effect: 3D card flip
  ///
  /// In en, this message translates to:
  /// **'3D Flip'**
  String get playlistTransitionFlipLabel;

  /// Unlock option: open the volume using the backup header embedded at its end
  ///
  /// In en, this message translates to:
  /// **'Use backup header'**
  String get useBackupHeaderToggleTitle;

  /// Explains the Use backup header unlock option
  ///
  /// In en, this message translates to:
  /// **'Use the backup header at the end of the volume if the main header is damaged.'**
  String get useBackupHeaderToggleSubtitle;

  /// Picker choice that leaves a setting unchanged (e.g. keep the header PRF when changing a password)
  ///
  /// In en, this message translates to:
  /// **'Keep current'**
  String get keepCurrentOption;

  /// Tools row subtitle for volume expansion
  ///
  /// In en, this message translates to:
  /// **'Enlarge a standard volume, like the desktop Volume Expander'**
  String get toolExpandVolumeSubtitle;

  /// Explains LUKS container expansion behavior and supported in-place filesystem growth
  ///
  /// In en, this message translates to:
  /// **'Back up the container first. Supports LUKS1 and LUKS2. NTFS and ext2/3/4 can be grown in place; FAT and exFAT can\'t. Added space can be filled with encrypted zeros. A keyfile replaces the password.'**
  String get luksToolsExpandNote;

  /// Explains BitLocker container expansion: what is supported, what is rewritten, and the backup advice
  ///
  /// In en, this message translates to:
  /// **'Back up the container first. This rewrites BitLocker metadata to cover the added space; test on a copy first. Works with fully encrypted BitLocker volumes (Windows 7+), as a raw file or inside a fixed or dynamic VHD/VHDX. For disk images, enter the new total size; the virtual disk and its last partition (MBR or GPT) grow too, so the BitLocker partition must be last. BitLocker To Go and used-space-only encryption aren\'t supported. NTFS grows in place; FAT and exFAT don\'t. Added space can be filled with encrypted zeros. Unlock with the password or 48-digit recovery key.'**
  String get bitlockerToolsExpandNote;

  /// Credential field label for BitLocker tools: a password or the 48-digit recovery key
  ///
  /// In en, this message translates to:
  /// **'Password or recovery key'**
  String get bitlockerToolsPasswordLabel;

  /// Tools row: create a hidden volume inside an existing volume
  ///
  /// In en, this message translates to:
  /// **'Add Hidden Volume'**
  String get toolHiddenInExistingTitle;

  /// Tools row subtitle for direct-mode hidden volume creation
  ///
  /// In en, this message translates to:
  /// **'Create a hidden volume inside an existing standard volume'**
  String get toolHiddenInExistingSubtitle;

  /// Shown before a container is picked
  ///
  /// In en, this message translates to:
  /// **'No container selected'**
  String get vcToolsNoContainer;

  /// Password field of the existing volume
  ///
  /// In en, this message translates to:
  /// **'Volume password'**
  String get vcToolsPasswordLabel;

  /// PIM field
  ///
  /// In en, this message translates to:
  /// **'PIM (optional)'**
  String get vcToolsPimLabel;

  /// Switch: fill the added space with encrypted data
  ///
  /// In en, this message translates to:
  /// **'Initialize new space'**
  String get vcToolsInitFreeSpace;

  /// Explains the initialize new space switch
  ///
  /// In en, this message translates to:
  /// **'Fills the added space with encrypted data so it can\'t be told apart from the rest. Turn off for a quick expand.'**
  String get vcToolsInitFreeSpaceHint;

  /// Button: run the expansion
  ///
  /// In en, this message translates to:
  /// **'Expand Volume'**
  String get vcToolsExpandAction;

  /// Note about volume expansion
  ///
  /// In en, this message translates to:
  /// **'The container is enlarged first, then the file system grows into the new space where possible (NTFS, ext2/3/4). FAT and exFAT can\'t grow in place; their new space stays unallocated. Back up first.'**
  String get vcToolsExpandNote;

  /// Success message after expansion
  ///
  /// In en, this message translates to:
  /// **'Volume expanded'**
  String get vcToolsExpandDone;

  /// Switch: also grow the file system inside the volume after expanding it
  ///
  /// In en, this message translates to:
  /// **'Also grow the file system'**
  String get vcToolsGrowFsToggle;

  /// Explains the grow file system switch
  ///
  /// In en, this message translates to:
  /// **'Lets NTFS and ext2/3/4 volumes use the new space right away, without reformatting.'**
  String get vcToolsGrowFsToggleHint;

  /// Button: grow only the file system of a volume that was expanded earlier
  ///
  /// In en, this message translates to:
  /// **'Only grow the file system'**
  String get vcToolsGrowFsOnlyAction;

  /// Result: the file system was grown into the added space
  ///
  /// In en, this message translates to:
  /// **'File system grown: the added space is ready to use.'**
  String get vcToolsFsGrown;

  /// Result: the file system already fills the volume
  ///
  /// In en, this message translates to:
  /// **'The file system already fills the volume.'**
  String get vcToolsFsAlreadyFills;

  /// Result: this file system (FAT/exFAT) cannot be grown in place
  ///
  /// In en, this message translates to:
  /// **'This file system can\'t grow in place (FAT, exFAT). The new space stays unallocated until you reformat; back up your files first.'**
  String get vcToolsFsUnsupported;

  /// Result: file system growth could not run because files remain open
  ///
  /// In en, this message translates to:
  /// **'Files are still open. Close them, lock the volume, then retry “Only grow the file system”.'**
  String get vcToolsFsBusy;

  /// Result: the file system is dirty and must be checked before it can be grown
  ///
  /// In en, this message translates to:
  /// **'The file system needs a check. Run Check & Repair, then use “Only grow the file system”.'**
  String get vcToolsFsNeedsCheck;

  /// Result: growing the file system failed
  ///
  /// In en, this message translates to:
  /// **'The file system couldn\'t be grown. The volume itself is expanded; run Check & Repair before using it.'**
  String get vcToolsFsFailed;

  /// Button: analyze the outer volume for hidden volume space
  ///
  /// In en, this message translates to:
  /// **'Check free space'**
  String get vcToolsAnalyzeAction;

  /// Label before the maximum hidden volume size
  ///
  /// In en, this message translates to:
  /// **'Largest possible hidden volume'**
  String get vcToolsMaxHidden;

  /// Shown when the outer volume has no free space at its end
  ///
  /// In en, this message translates to:
  /// **'No room for a hidden volume: the end of the outer volume is in use.'**
  String get vcToolsNoRoom;

  /// Size of the hidden volume in MiB
  ///
  /// In en, this message translates to:
  /// **'Hidden volume size (MiB)'**
  String get vcToolsHiddenSizeLabel;

  /// Password for the new hidden volume
  ///
  /// In en, this message translates to:
  /// **'Hidden volume password'**
  String get vcToolsHiddenPasswordLabel;

  /// Confirmation of the hidden volume password
  ///
  /// In en, this message translates to:
  /// **'Confirm hidden volume password'**
  String get vcToolsHiddenConfirmLabel;

  /// File system of the hidden volume
  ///
  /// In en, this message translates to:
  /// **'Hidden volume file system'**
  String get vcToolsHiddenFsLabel;

  /// Switch: skip wiping the hidden volume area
  ///
  /// In en, this message translates to:
  /// **'Quick format'**
  String get vcToolsQuickFormat;

  /// Button: create the hidden volume
  ///
  /// In en, this message translates to:
  /// **'Create hidden volume'**
  String get vcToolsCreateHiddenAction;

  /// Success message after creating the hidden volume
  ///
  /// In en, this message translates to:
  /// **'Hidden volume created'**
  String get vcToolsHiddenDone;

  /// Warning about hidden volumes
  ///
  /// In en, this message translates to:
  /// **'The hidden volume uses the free space at the end of the outer volume. Always mount the outer volume with hidden volume protection when writing to it, or the hidden volume can be overwritten.'**
  String get vcToolsHiddenNote;

  /// Hidden volume password confirmation mismatch
  ///
  /// In en, this message translates to:
  /// **'The passwords do not match.'**
  String get vcToolsPasswordsDiffer;

  /// Invalid size input
  ///
  /// In en, this message translates to:
  /// **'Enter a valid size.'**
  String get vcToolsInvalidSize;

  /// No credentials given
  ///
  /// In en, this message translates to:
  /// **'Enter the volume password or add a keyfile.'**
  String get vcToolsCredentialsRequired;

  /// Checkbox label for mounting in read-only mode
  ///
  /// In en, this message translates to:
  /// **'Read-only mode'**
  String get readOnlyModeLabel;

  /// No description provided for @alwaysOpenReadOnlyLabel.
  ///
  /// In en, this message translates to:
  /// **'Always read-only'**
  String get alwaysOpenReadOnlyLabel;

  /// Title for the change password screen/button
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get changePasswordTitle;

  /// Label for confirm new password input field
  ///
  /// In en, this message translates to:
  /// **'Confirm New Password'**
  String get confirmNewPasswordLabel;

  /// Title of the media diagnostics dialog
  ///
  /// In en, this message translates to:
  /// **'Media Diagnostics'**
  String get mediaDiagnosticsTitle;

  /// Status bar label shown while the text editor is locked to read-only/inspection mode
  ///
  /// In en, this message translates to:
  /// **'Read-only'**
  String get textEditorReadOnlyIndicatorLabel;

  /// Accessibility label for the caret scrubber strip in the text editor's accessory key bar
  ///
  /// In en, this message translates to:
  /// **'Drag left or right to move the cursor'**
  String get textEditorCaretScrubberLabel;

  /// AppBar tooltip for the button that opens the text editor's find panel
  ///
  /// In en, this message translates to:
  /// **'Find in file'**
  String get textEditorFindTooltip;

  /// Placeholder text in the text editor's find query field
  ///
  /// In en, this message translates to:
  /// **'Find'**
  String get textEditorFindHint;

  /// Placeholder text in the text editor's replace field
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get textEditorReplaceHint;

  /// Tooltip for the chevron that expands/collapses the replace field in the find panel
  ///
  /// In en, this message translates to:
  /// **'Toggle replace'**
  String get textEditorToggleReplaceTooltip;

  /// Tooltip for the find panel's previous-match button
  ///
  /// In en, this message translates to:
  /// **'Previous match'**
  String get textEditorPreviousMatchTooltip;

  /// Tooltip for the find panel's next-match button
  ///
  /// In en, this message translates to:
  /// **'Next match'**
  String get textEditorNextMatchTooltip;

  /// Tooltip for the find panel's case-sensitivity toggle
  ///
  /// In en, this message translates to:
  /// **'Match case'**
  String get textEditorCaseSensitiveTooltip;

  /// Tooltip for the find panel's regex toggle
  ///
  /// In en, this message translates to:
  /// **'Use regular expression'**
  String get textEditorRegexTooltip;

  /// Tooltip for the find panel's close button
  ///
  /// In en, this message translates to:
  /// **'Close find'**
  String get textEditorCloseFindTooltip;

  /// Shown in the find panel when the current query has zero matches
  ///
  /// In en, this message translates to:
  /// **'No results'**
  String get textEditorNoMatches;

  /// Label for the button that replaces every match
  ///
  /// In en, this message translates to:
  /// **'Replace all'**
  String get textEditorReplaceAllButton;

  /// Tooltip for the text editor's overflow menu button
  ///
  /// In en, this message translates to:
  /// **'More actions'**
  String get textEditorMoreActionsTooltip;

  /// Overflow menu item that opens the go-to-line dialog
  ///
  /// In en, this message translates to:
  /// **'Go to line…'**
  String get textEditorGoToLineMenuItem;

  /// Overflow menu item that jumps the cursor to the first line of the file
  ///
  /// In en, this message translates to:
  /// **'Go to start'**
  String get textEditorGoToStartMenuItem;

  /// Overflow menu item that jumps the cursor to the last line of the file
  ///
  /// In en, this message translates to:
  /// **'Go to end'**
  String get textEditorGoToEndMenuItem;

  /// Overflow menu item that reformats/beautifies the current file
  ///
  /// In en, this message translates to:
  /// **'Format document'**
  String get textEditorFormatDocumentMenuItem;

  /// Overflow menu item that strips whitespace from a JSON file, shown only for .json files
  ///
  /// In en, this message translates to:
  /// **'Minify JSON'**
  String get textEditorMinifyJsonMenuItem;

  /// Error snackbar shown when Format document/Minify JSON fails because the file isn't well-formed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t format this file -- check it\'s valid first'**
  String get textEditorFormatFailedMessage;

  /// Title of the go-to-line dialog
  ///
  /// In en, this message translates to:
  /// **'Go to line'**
  String get textEditorGoToLineDialogTitle;

  /// Label for the line-number text field in the go-to-line dialog
  ///
  /// In en, this message translates to:
  /// **'Line number'**
  String get textEditorGoToLineFieldLabel;

  /// Helper text under the go-to-line field showing the valid line range
  ///
  /// In en, this message translates to:
  /// **'1–{maxLine}'**
  String textEditorGoToLineHelperText(int maxLine);

  /// Validation error in the go-to-line dialog when the entered number is out of range or not a number
  ///
  /// In en, this message translates to:
  /// **'Enter a line number between 1 and {maxLine}'**
  String textEditorGoToLineInvalidNumber(int maxLine);

  /// Confirm button label in the go-to-line dialog
  ///
  /// In en, this message translates to:
  /// **'Go'**
  String get goToLineButton;

  /// Plural label for selection app bar
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item selected} other{{count} items selected}}'**
  String selectionBarSelectedCount(int count);

  /// Action label to select all items in file browser
  ///
  /// In en, this message translates to:
  /// **'Select All'**
  String get selectAll;

  /// Action label to clear item selection
  ///
  /// In en, this message translates to:
  /// **'Deselect All'**
  String get deselectAll;

  /// Menu option for masonry layout mode
  ///
  /// In en, this message translates to:
  /// **'Masonry View'**
  String get layoutModeMasonry;

  /// Title for conflict resolution sheet when copying/moving files
  ///
  /// In en, this message translates to:
  /// **'File Conflict'**
  String get conflictResolutionTitle;

  /// Option to overwrite existing file in conflict resolution
  ///
  /// In en, this message translates to:
  /// **'Replace existing file'**
  String get replaceExistingFile;

  /// Sort option for manual ordering
  ///
  /// In en, this message translates to:
  /// **'Manual (drag to reorder)'**
  String get sortContainersModeManual;

  /// Sort option by unlock status
  ///
  /// In en, this message translates to:
  /// **'Unlock status (unlocked first)'**
  String get sortContainersModeUnlockStatus;

  /// Sort option A to Z
  ///
  /// In en, this message translates to:
  /// **'Name (A–Z)'**
  String get sortContainersModeNameAZ;

  /// Sort option Z to A
  ///
  /// In en, this message translates to:
  /// **'Name (Z–A)'**
  String get sortContainersModeNameZA;

  /// Sort option newest first
  ///
  /// In en, this message translates to:
  /// **'Newest first'**
  String get sortContainersModeNewest;

  /// Sort option oldest first
  ///
  /// In en, this message translates to:
  /// **'Oldest first'**
  String get sortContainersModeOldest;

  /// Label for app cache thumbnail mode
  ///
  /// In en, this message translates to:
  /// **'App cache'**
  String get thumbnailCacheAppCacheLabel;

  /// Description for app cache thumbnail mode
  ///
  /// In en, this message translates to:
  /// **'Encrypted in the app cache. Fast; cleared automatically when storage is low.'**
  String get thumbnailCacheAppCacheDesc;

  /// Label for in-container thumbnail mode
  ///
  /// In en, this message translates to:
  /// **'Inside container'**
  String get thumbnailCacheInContainerLabel;

  /// Description for in-container thumbnail mode
  ///
  /// In en, this message translates to:
  /// **'Stored inside the encrypted container. Protected, but writes are slower.'**
  String get thumbnailCacheInContainerDesc;

  /// Local-storage label (decoy's explorer, or the real app's Local Storage card) for the in-container thumbnail mode, shown instead of thumbnailCacheInContainerLabel since there's no container to name in real device storage
  ///
  /// In en, this message translates to:
  /// **'Hidden folder'**
  String get thumbnailCacheHiddenFolderLabel;

  /// Local-storage description (decoy's explorer, or the real app's Local Storage card) for the in-container thumbnail mode, shown instead of thumbnailCacheInContainerDesc since there's no container to name in real device storage
  ///
  /// In en, this message translates to:
  /// **'Stored in a hidden .thumbcache folder in the root. Not cleared automatically.'**
  String get thumbnailCacheHiddenFolderDesc;

  /// Label for disabled thumbnail mode
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get thumbnailCacheDisabledLabel;

  /// Description for disabled thumbnail mode
  ///
  /// In en, this message translates to:
  /// **'No disk cache. Thumbnails are re-generated on every load.'**
  String get thumbnailCacheDisabledDesc;

  /// AppBar title when unlocking a known container
  ///
  /// In en, this message translates to:
  /// **'Unlock Container'**
  String get unlockContainerTitle;

  /// Slot name for VeraCrypt standard volume during unlock
  ///
  /// In en, this message translates to:
  /// **'Standard Volume'**
  String get standardVolumeSlotName;

  /// Label for password text field
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// Button label to unlock a folder vault
  ///
  /// In en, this message translates to:
  /// **'Unlock Vault'**
  String get unlockVaultButtonLabel;

  /// Warning message about CryFS performance without direct storage access
  ///
  /// In en, this message translates to:
  /// **'CryFS uses thousands of small block files. Without Direct Storage Access it\'s much slower.'**
  String get cryfsStorageAccessWarning;

  /// Warning message about folder vault performance without direct storage access
  ///
  /// In en, this message translates to:
  /// **'Direct Storage Access is off. Folder vaults may be slower.'**
  String get folderVaultStorageAccessWarning;

  /// Button label to unlock a USB drive
  ///
  /// In en, this message translates to:
  /// **'Unlock Drive'**
  String get unlockDriveButton;

  /// Menu item to select all items
  ///
  /// In en, this message translates to:
  /// **'Select All'**
  String get selectAllAction;

  /// Menu item to clear the selection
  ///
  /// In en, this message translates to:
  /// **'Clear Selection'**
  String get clearSelectionAction;

  /// Tooltip for close/clear selection button
  ///
  /// In en, this message translates to:
  /// **'Clear selection'**
  String get clearSelectionTooltip;

  /// Tooltip for the selection dropdown menu
  ///
  /// In en, this message translates to:
  /// **'Selection options'**
  String get selectionOptionsTooltip;

  /// Tooltip shown when an action is disabled due to read-only
  ///
  /// In en, this message translates to:
  /// **'Read-only container'**
  String get readOnlyContainerTooltip;

  /// Action label to move/cut items
  ///
  /// In en, this message translates to:
  /// **'Move'**
  String get moveAction;

  /// Action label to rename items
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get renameAction;

  /// Menu item to export items to the device
  ///
  /// In en, this message translates to:
  /// **'Export to device'**
  String get exportToDeviceAction;

  /// Menu item to open a file with an external app
  ///
  /// In en, this message translates to:
  /// **'Open with App'**
  String get openWithAppAction;

  /// Menu item to share the selected files with another app
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get shareAction;

  /// Menu item to pin item
  ///
  /// In en, this message translates to:
  /// **'Pin'**
  String get pinAction;

  /// Menu item to pin multiple items
  ///
  /// In en, this message translates to:
  /// **'Pin selected'**
  String get pinSelectedAction;

  /// Menu item to unpin item
  ///
  /// In en, this message translates to:
  /// **'Unpin'**
  String get unpinAction;

  /// Menu item to unpin multiple items
  ///
  /// In en, this message translates to:
  /// **'Unpin selected'**
  String get unpinSelectedAction;

  /// Menu item for document provider settings on a folder
  ///
  /// In en, this message translates to:
  /// **'Document Provider Settings'**
  String get documentProviderSettingsMenu;

  /// Menu item to expose a folder as a document provider
  ///
  /// In en, this message translates to:
  /// **'Expose as Document Provider'**
  String get exposeAsDocumentProviderMenu;

  /// Hint text for the bottom search bar
  ///
  /// In en, this message translates to:
  /// **'Search in this folder…'**
  String get searchInThisFolderHint;

  /// Tooltip for clear text button
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clearTooltip;

  /// Tooltip for the back button in browser app bar
  ///
  /// In en, this message translates to:
  /// **'Back to dashboard'**
  String get backToDashboardTooltip;

  /// Button to cancel a paste operation
  ///
  /// In en, this message translates to:
  /// **'Cancel paste'**
  String get cancelPasteButton;

  /// Button to cancel an import operation, shown on the same conflict-resolution sheet as cancelPasteButton when it's resolving conflicts for an import instead of a paste
  ///
  /// In en, this message translates to:
  /// **'Cancel import'**
  String get cancelImportButton;

  /// Button to continue a conflict resolution
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueButton;

  /// Button to skip a conflicting file
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skipButton;

  /// Button to keep both files in conflict resolution
  ///
  /// In en, this message translates to:
  /// **'Keep both'**
  String get keepBothButton;

  /// Button to clear all file operations
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get clearAllButton;

  /// Toggle title for auto-mounting a document provider folder
  ///
  /// In en, this message translates to:
  /// **'Auto-mount when container unlocks'**
  String get autoMountWhenUnlocksTitle;

  /// Toggle subtitle for auto-mounting a document provider folder
  ///
  /// In en, this message translates to:
  /// **'Expose this folder again automatically next time'**
  String get autoMountWhenUnlocksSubtitle;

  /// Button to unmount a document provider folder
  ///
  /// In en, this message translates to:
  /// **'Unmount'**
  String get unmountButton;

  /// Menu item for filters
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filtersMenuItem;

  /// Tooltip for sort options menu button
  ///
  /// In en, this message translates to:
  /// **'Sort options'**
  String get sortOptionsTooltip;

  /// Tooltip for layout mode menu button
  ///
  /// In en, this message translates to:
  /// **'Layout options'**
  String get layoutOptionsTooltip;

  /// Tooltip for the lock container action button
  ///
  /// In en, this message translates to:
  /// **'Lock container'**
  String get lockContainerTooltip;

  /// Tooltip for the rename action button
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get renameTooltip;

  /// Tooltip for cancelling password update
  ///
  /// In en, this message translates to:
  /// **'Cancel updating password'**
  String get cancelUpdatingPasswordTooltip;

  /// Button to open unlock method settings
  ///
  /// In en, this message translates to:
  /// **'Unlock Settings'**
  String get unlockSettingsButton;

  /// Button to update saved credentials for a container
  ///
  /// In en, this message translates to:
  /// **'Update Saved Credentials'**
  String get updateSavedCredentialsButton;

  /// Dialog title for verifying credentials before update
  ///
  /// In en, this message translates to:
  /// **'Verify Credentials'**
  String get verifyCredentialsTitle;

  /// Button label to verify credentials
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get verifyButton;

  /// Dialog title for editing a container display name
  ///
  /// In en, this message translates to:
  /// **'Display Name'**
  String get displayNameTitle;

  /// Hint text for the container name input field
  ///
  /// In en, this message translates to:
  /// **'Container name'**
  String get containerNameHint;

  /// Confirmation dialog title for deleting a single file
  ///
  /// In en, this message translates to:
  /// **'Delete file?'**
  String get deleteFileDialogTitle;

  /// Warning text in the delete file confirmation dialog
  ///
  /// In en, this message translates to:
  /// **'This action is permanent and cannot be undone.'**
  String get deleteFilePermanentWarning;

  /// Dialog title when closing text editor with unsaved changes
  ///
  /// In en, this message translates to:
  /// **'Unsaved Changes'**
  String get unsavedChangesTitle;

  /// Dialog message when closing text editor with unsaved changes
  ///
  /// In en, this message translates to:
  /// **'Unsaved changes. Save before closing?'**
  String get unsavedChangesMessage;

  /// Button label to discard changes
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discardButton;

  /// Loading message while decrypting a file for the text editor
  ///
  /// In en, this message translates to:
  /// **'Decrypting file content...'**
  String get decryptingFileContent;

  /// Error title when a file cannot be opened in the text editor
  ///
  /// In en, this message translates to:
  /// **'Cannot open file'**
  String get cannotOpenFile;

  /// Snackbar message after successfully saving a text file
  ///
  /// In en, this message translates to:
  /// **'Changes saved successfully'**
  String get changesSavedSuccessfully;

  /// Snackbar message when saving a text file fails
  ///
  /// In en, this message translates to:
  /// **'Save failed: {error}'**
  String saveFailedWithError(String error);

  /// Bottom bar line count in text editor
  ///
  /// In en, this message translates to:
  /// **'Lines: {count}'**
  String linesCount(int count);

  /// Bottom bar character count in text editor
  ///
  /// In en, this message translates to:
  /// **'Chars: {count}'**
  String charsCount(int count);

  /// Exception message when the text editor fails to decrypt a file from the vault for editing
  ///
  /// In en, this message translates to:
  /// **'Failed to decrypt file from vault.'**
  String get textEditorDecryptFailedMessage;

  /// Exception message when a file's bytes cannot be decoded as UTF-8 text in the text editor
  ///
  /// In en, this message translates to:
  /// **'The file does not appear to be a valid text file.'**
  String get textEditorInvalidTextFileMessage;

  /// Exception message when the text editor fails to write edited content back into the vault
  ///
  /// In en, this message translates to:
  /// **'Failed to write file back to vault.'**
  String get textEditorWriteBackFailedMessage;

  /// Tooltip on the Markdown viewer's mode toggle button when currently showing raw source; tapping switches to the rendered preview
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get markdownViewerPreviewTooltip;

  /// Shown in the Markdown viewer's Preview mode when the file has no content to render
  ///
  /// In en, this message translates to:
  /// **'Nothing to preview yet.'**
  String get markdownEmptyPreviewMessage;

  /// Generic back navigation tooltip
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get backTooltip;

  /// Forward navigation tooltip for HTML viewer
  ///
  /// In en, this message translates to:
  /// **'Forward'**
  String get forwardTooltip;

  /// Reload tooltip for HTML viewer
  ///
  /// In en, this message translates to:
  /// **'Reload'**
  String get reloadTooltip;

  /// Options menu tooltip
  ///
  /// In en, this message translates to:
  /// **'Options'**
  String get optionsTooltip;

  /// Error state title shown when the HTML viewer fails to render a page
  ///
  /// In en, this message translates to:
  /// **'Cannot display this page'**
  String get htmlViewerErrorTitle;

  /// Fallback error message shown in the HTML viewer when a page fails to load and the platform side did not supply a more specific message
  ///
  /// In en, this message translates to:
  /// **'Failed to load file'**
  String get htmlViewerLoadFailedMessage;

  /// Confirmation dialog title shown before enabling JavaScript in the HTML viewer
  ///
  /// In en, this message translates to:
  /// **'Enable JavaScript?'**
  String get enableJavaScriptDialogTitle;

  /// Confirmation dialog message explaining the effect of enabling JavaScript in the HTML viewer
  ///
  /// In en, this message translates to:
  /// **'The page can run its own local scripts. It still has no network access.'**
  String get enableJavaScriptDialogMessage;

  /// Menu item to disable JavaScript in HTML viewer
  ///
  /// In en, this message translates to:
  /// **'Disable JavaScript'**
  String get disableJavaScriptMenu;

  /// Menu item to enable JavaScript in HTML viewer
  ///
  /// In en, this message translates to:
  /// **'Enable JavaScript'**
  String get enableJavaScriptMenu;

  /// Menu item to enter fullscreen mode
  ///
  /// In en, this message translates to:
  /// **'Enter Fullscreen'**
  String get enterFullscreenMenu;

  /// Menu item for current-folder-only playlist scope
  ///
  /// In en, this message translates to:
  /// **'This Folder'**
  String get thisFolderMenu;

  /// Menu item for all-including-subfolders playlist scope
  ///
  /// In en, this message translates to:
  /// **'All (Incl. Subfolders)'**
  String get allInclSubfoldersMenu;

  /// Menu item to disable playlist shuffle
  ///
  /// In en, this message translates to:
  /// **'Disable Shuffle'**
  String get disableShuffleMenu;

  /// Menu item to enable playlist shuffle
  ///
  /// In en, this message translates to:
  /// **'Shuffle Playlist'**
  String get shufflePlaylistMenu;

  /// Tooltip when playlist is active
  ///
  /// In en, this message translates to:
  /// **'Playlist Options'**
  String get playlistOptionsTooltip;

  /// Submenu title for screen orientation options
  ///
  /// In en, this message translates to:
  /// **'Screen Orientation'**
  String get screenOrientationMenu;

  /// Submenu title for playlist transition effect options
  ///
  /// In en, this message translates to:
  /// **'Playlist Transition'**
  String get playlistTransitionMenu;

  /// Menu item to rename the current file
  ///
  /// In en, this message translates to:
  /// **'Rename File'**
  String get renameFileMenu;

  /// Menu item to delete the current file
  ///
  /// In en, this message translates to:
  /// **'Delete File'**
  String get deleteFileMenu;

  /// Tooltip for toggle thumbnail carousel button
  ///
  /// In en, this message translates to:
  /// **'Thumbnail Carousel'**
  String get thumbnailCarouselTooltip;

  /// Tooltip for advanced settings button
  ///
  /// In en, this message translates to:
  /// **'Advanced Settings'**
  String get advancedSettingsTooltip;

  /// Tooltip for previous media button
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get previousTooltip;

  /// Tooltip for next media button
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get nextTooltip;

  /// Snackbar message when diagnostics are copied
  ///
  /// In en, this message translates to:
  /// **'Diagnostics copied to clipboard'**
  String get diagnosticsCopiedToClipboard;

  /// Stat row label and playback state value for an error condition in the diagnostics sheet
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get diagnosticsErrorLabel;

  /// Playback state value shown in the diagnostics sheet while the player is buffering
  ///
  /// In en, this message translates to:
  /// **'Buffering'**
  String get diagnosticsStateBuffering;

  /// Playback state value shown in the diagnostics sheet while media is playing
  ///
  /// In en, this message translates to:
  /// **'Playing'**
  String get diagnosticsStatePlaying;

  /// Playback state value shown in the diagnostics sheet while media is paused
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get diagnosticsStatePaused;

  /// Label for rotate 90 degrees action
  ///
  /// In en, this message translates to:
  /// **'Rotate 90°'**
  String get rotate90Label;

  /// Label for image fit mode option
  ///
  /// In en, this message translates to:
  /// **'Image Fit Mode'**
  String get imageFitModeLabel;

  /// Label for slideshow delay option
  ///
  /// In en, this message translates to:
  /// **'Slideshow Delay'**
  String get slideshowDelayLabel;

  /// Label for playback speed option
  ///
  /// In en, this message translates to:
  /// **'Playback Speed'**
  String get playbackSpeedLabel;

  /// Label for subtitles toggle
  ///
  /// In en, this message translates to:
  /// **'Subtitles'**
  String get subtitlesLabel;

  /// Sheet title for playback/video settings
  ///
  /// In en, this message translates to:
  /// **'Playback Settings'**
  String get playbackSettingsTitle;

  /// Image fit mode: contain
  ///
  /// In en, this message translates to:
  /// **'Contain'**
  String get imageFitContain;

  /// Image fit mode: fit width
  ///
  /// In en, this message translates to:
  /// **'Fit Width'**
  String get imageFitWidth;

  /// Image fit mode: fit height
  ///
  /// In en, this message translates to:
  /// **'Fit Height'**
  String get imageFitHeight;

  /// Slideshow delay option label
  ///
  /// In en, this message translates to:
  /// **'{n} seconds'**
  String nSecondsDelay(int n);

  /// Playback speed label with Normal tag
  ///
  /// In en, this message translates to:
  /// **'{speed}x (Normal)'**
  String playbackSpeedNormal(String speed);

  /// Plain playback speed multiplier trailing badge (non-default speeds)
  ///
  /// In en, this message translates to:
  /// **'{speed}x'**
  String playbackSpeedValue(String speed);

  /// Compact trailing badge showing the current slideshow delay in seconds
  ///
  /// In en, this message translates to:
  /// **'{seconds}s'**
  String slideshowDelaySecondsValue(int seconds);

  /// Trailing badge showing the current rotation in degrees
  ///
  /// In en, this message translates to:
  /// **'{degrees}°'**
  String rotationDegreesValue(int degrees);

  /// Tooltip for source code link on about screen
  ///
  /// In en, this message translates to:
  /// **'Source Code'**
  String get sourceCodeTooltip;

  /// Tooltip for donate link on about screen
  ///
  /// In en, this message translates to:
  /// **'Donate'**
  String get donateTooltip;

  /// Tooltip for share app button on about screen
  ///
  /// In en, this message translates to:
  /// **'Share App'**
  String get shareAppTooltip;

  /// Tooltip for reset to defaults button on toolbar settings
  ///
  /// In en, this message translates to:
  /// **'Reset to defaults'**
  String get resetToDefaultsTooltip;

  /// Label when slideshow auto-advance is off
  ///
  /// In en, this message translates to:
  /// **'Static'**
  String get staticLabel;

  /// Tooltip for unmute button
  ///
  /// In en, this message translates to:
  /// **'Unmute'**
  String get unmuteTooltip;

  /// Tooltip for mute button
  ///
  /// In en, this message translates to:
  /// **'Mute'**
  String get muteTooltip;

  /// Confirmation dialog title for clearing a vault's thumbnail cache
  ///
  /// In en, this message translates to:
  /// **'Clear Thumbnail Cache?'**
  String get clearThumbnailCacheDialogTitle;

  /// Confirmation dialog message for clearing a vault's thumbnail cache
  ///
  /// In en, this message translates to:
  /// **'Deletes cached thumbnails for this vault. They\'re rebuilt when you browse media.'**
  String get clearThumbnailCacheDialogMessage;

  /// Confirm button label for clearing thumbnail cache
  ///
  /// In en, this message translates to:
  /// **'Clear Cache'**
  String get clearCacheButton;

  /// Snackbar shown when app-level cache is cleared but the container is locked
  ///
  /// In en, this message translates to:
  /// **'App cache cleared. Unlock container to clear inside cache.'**
  String get appCacheClearedUnlockMessage;

  /// Snackbar shown when both app and in-container thumbnail caches are cleared
  ///
  /// In en, this message translates to:
  /// **'All thumbnail caches cleared successfully.'**
  String get allThumbnailCachesClearedMessage;

  /// Snackbar shown when app cache clears but the in-container cache fails to clear
  ///
  /// In en, this message translates to:
  /// **'App cache cleared, but failed to clear inside container.'**
  String get appCacheClearedContainerFailedMessage;

  /// Snackbar shown when clearing thumbnail caches fails entirely
  ///
  /// In en, this message translates to:
  /// **'Failed to clear thumbnail caches.'**
  String get failedToClearThumbnailCachesMessage;

  /// Biometric prompt reason shown when unlocking container settings for editing
  ///
  /// In en, this message translates to:
  /// **'Authenticate to modify settings'**
  String get authenticateToModifySettingsPrompt;

  /// AppBar title for the settings screen of a USB-backed vault
  ///
  /// In en, this message translates to:
  /// **'USB Vault Settings'**
  String get usbVaultSettingsTitle;

  /// AppBar title for the settings screen of a regular container vault
  ///
  /// In en, this message translates to:
  /// **'Vault Settings'**
  String get vaultSettingsTitle;

  /// Section header for general container settings
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get generalSectionHeader;

  /// Section header for security and credential settings
  ///
  /// In en, this message translates to:
  /// **'Security & Credentials'**
  String get securityCredentialsSectionHeader;

  /// Title shown when security settings are locked pending authentication
  ///
  /// In en, this message translates to:
  /// **'Security Options Locked'**
  String get securityOptionsLockedTitle;

  /// Explanation shown while security settings are locked
  ///
  /// In en, this message translates to:
  /// **'Authenticate with the original credentials to change security settings.'**
  String get authenticateOriginalCredentialsMessage;

  /// Label for the option picker choosing the container's unlock method
  ///
  /// In en, this message translates to:
  /// **'Unlock Credentials'**
  String get unlockCredentialsLabel;

  /// Suffix appended to an unlock method label when it is currently unavailable, e.g. 'Biometric Unlock (Unavailable)'
  ///
  /// In en, this message translates to:
  /// **'(Unavailable)'**
  String get unavailableSuffixLabel;

  /// Warning shown when trying to save container settings without setting up a pattern
  ///
  /// In en, this message translates to:
  /// **'Set up a pattern before saving.'**
  String get patternSetupRequiredBeforeSaving;

  /// Button label to change an already-configured unlock pattern
  ///
  /// In en, this message translates to:
  /// **'Change Pattern'**
  String get changePatternButton;

  /// Button label to configure an unlock pattern for the first time
  ///
  /// In en, this message translates to:
  /// **'Set Pattern'**
  String get setPatternButton;

  /// Switch title for caching the derived encryption key for this container
  ///
  /// In en, this message translates to:
  /// **'Cache Derived Key'**
  String get cacheDerivedKeyLabel;

  /// Subtitle for the cache-derived-key switch when the container is a CryFS vault
  ///
  /// In en, this message translates to:
  /// **'Skip CryFS\'s scrypt KDF next time (key kept in Android Keystore)'**
  String get cryfsSkipScryptKdfSubtitle;

  /// Subtitle for the cache-derived-key switch for non-CryFS containers
  ///
  /// In en, this message translates to:
  /// **'Reuse key material in Android Keystore'**
  String get reuseKeyMaterialKeystoreSubtitle;

  /// Duration in days, used for the cached derived key lifetime options
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String nDays(num count);

  /// Label of the picker that sets how long a container's cached derived key is kept before it is removed automatically
  ///
  /// In en, this message translates to:
  /// **'Cached key lifetime'**
  String get cacheDerivedKeyLifetimeTitle;

  /// Cached key lifetime option: no expiry, the key stays until derived key caching is turned off
  ///
  /// In en, this message translates to:
  /// **'Until I turn it off'**
  String get cacheDerivedKeyLifetimeNever;

  /// Shows the date on which the cached derived key will be removed automatically; {date} is a formatted calendar date
  ///
  /// In en, this message translates to:
  /// **'Removed automatically on {date}'**
  String cacheDerivedKeyLifetimeExpiresOn(String date);

  /// Subtitle explaining the advanced cipher/hash pinning option
  ///
  /// In en, this message translates to:
  /// **'Pin algorithm to skip auto-detection on unlock.'**
  String get pinAlgorithmSkipAutoDetectSubtitle;

  /// List tile title to change a container's password
  ///
  /// In en, this message translates to:
  /// **'Change Container Password'**
  String get changeContainerPasswordTitle;

  /// Warning shown when attempting to change the credentials of a BitLocker drive
  ///
  /// In en, this message translates to:
  /// **'BitLocker credentials can\'t be changed here. Use \"Manage BitLocker\" on Windows.'**
  String get bitlockerCredentialsChangeNotSupportedMessage;

  /// Section header for system/OS integration settings
  ///
  /// In en, this message translates to:
  /// **'System & Integration'**
  String get systemIntegrationSectionHeader;

  /// Label for the per-container auto-lock duration option picker
  ///
  /// In en, this message translates to:
  /// **'Auto-Lock Duration'**
  String get autoLockDurationLabel;

  /// Subtitle clarifying that Never exempts this container from the app-wide lock, shown under the Never option in the per-container auto-lock picker dialog
  ///
  /// In en, this message translates to:
  /// **'Stays open even when the app locks or the screen turns off'**
  String get neverAutoLockOptionSubtitle;

  /// Subtitle explaining the "use global default" option, shown under it in the per-container auto-lock picker dialog
  ///
  /// In en, this message translates to:
  /// **'Follows the app\'s Auto-Lock and screen-lock settings'**
  String get defaultAutoLockOptionSubtitle;

  /// Subtitle explaining the Android File Provider switch
  ///
  /// In en, this message translates to:
  /// **'Expose content to System File Picker when unlocked'**
  String get exposeContentToFilePickerSubtitle;

  /// Section header for per-container thumbnail cache settings
  ///
  /// In en, this message translates to:
  /// **'Thumbnail Storage'**
  String get thumbnailStorageSectionHeader;

  /// Label for the thumbnail cache mode option picker
  ///
  /// In en, this message translates to:
  /// **'Cache Mode'**
  String get cacheModeLabel;

  /// Subtitle shown when a container uses the app's global default thumbnail cache mode
  ///
  /// In en, this message translates to:
  /// **'Use global default'**
  String get useGlobalDefaultSubtitle;

  /// Label for the thumbnail quality tile
  ///
  /// In en, this message translates to:
  /// **'Thumbnail Quality'**
  String get thumbnailQualityLabel;

  /// List tile title for the clear-thumbnail-cache action
  ///
  /// In en, this message translates to:
  /// **'Clear Thumbnail Cache'**
  String get clearThumbnailCacheTitle;

  /// Section header in Vault Settings for the new read-only vault-info section
  ///
  /// In en, this message translates to:
  /// **'Vault Information'**
  String get vaultInformationSectionHeader;

  /// List tile title that opens the Vault Information screen
  ///
  /// In en, this message translates to:
  /// **'View Vault Details'**
  String get vaultInformationTileTitle;

  /// Row label on the Vault Information screen for the vault's file/folder location (its URI, decoded for readability)
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get vaultInfoLocationLabel;

  /// Empty-state title on the Vault Information screen when the vault isn't currently unlocked
  ///
  /// In en, this message translates to:
  /// **'Unlock Required'**
  String get vaultInfoRequiresUnlockTitle;

  /// Empty-state message on the Vault Information screen when the vault isn't currently unlocked
  ///
  /// In en, this message translates to:
  /// **'Unlock this vault to view its technical details.'**
  String get vaultInfoRequiresUnlockMessage;

  /// Empty-state title on the Vault Information screen when fetching details failed unexpectedly
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t Load Vault Information'**
  String get vaultInfoLoadFailedTitle;

  /// Empty-state message on the Vault Information screen when fetching details failed unexpectedly
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while reading this vault\'s details.'**
  String get vaultInfoLoadFailedMessage;

  /// Row label on the Vault Information screen for the container's total size
  ///
  /// In en, this message translates to:
  /// **'Volume Size'**
  String get vaultInfoVolumeSizeLabel;

  /// Row label on the Vault Information screen (VeraCrypt/LUKS/BitLocker) for the container's inner filesystem, e.g. FAT32, exFAT, NTFS, ext4
  ///
  /// In en, this message translates to:
  /// **'File System'**
  String get vaultInfoFileSystemLabel;

  /// Row label on the Vault Information screen for whether the current session is read-only
  ///
  /// In en, this message translates to:
  /// **'Read-Only'**
  String get vaultInfoReadOnlyLabel;

  /// Row label on the Vault Information screen (LUKS) for the on-disk header version
  ///
  /// In en, this message translates to:
  /// **'LUKS Version'**
  String get vaultInfoLuksVersionLabel;

  /// Row label on the Vault Information screen (LUKS) for the volume's sector size
  ///
  /// In en, this message translates to:
  /// **'Sector Size'**
  String get vaultInfoSectorSizeLabel;

  /// Row label on the Vault Information screen (Cryptomator) for the vault.cryptomator format number
  ///
  /// In en, this message translates to:
  /// **'Vault Format'**
  String get vaultInfoVaultFormatLabel;

  /// Row label on the Vault Information screen (Cryptomator) for the content/filename cipher combo
  ///
  /// In en, this message translates to:
  /// **'Cipher Combination'**
  String get vaultInfoCipherComboLabel;

  /// Row label on the Vault Information screen (Cryptomator) for the shortening threshold
  ///
  /// In en, this message translates to:
  /// **'Filename Shortening Threshold'**
  String get vaultInfoShorteningThresholdLabel;

  /// Row label on the Vault Information screen (gocryptfs/CryFS) for the on-disk config format version
  ///
  /// In en, this message translates to:
  /// **'Format Version'**
  String get vaultInfoFormatVersionLabel;

  /// Row label on the Vault Information screen (gocryptfs) for the file-content cipher
  ///
  /// In en, this message translates to:
  /// **'Content Cipher'**
  String get vaultInfoContentCipherLabel;

  /// Row label on the Vault Information screen (gocryptfs) for whether filenames are encrypted
  ///
  /// In en, this message translates to:
  /// **'Filenames'**
  String get vaultInfoFilenameEncryptionLabel;

  /// Value shown next to vaultInfoFilenameEncryptionLabel when filenames aren't encrypted
  ///
  /// In en, this message translates to:
  /// **'Plaintext'**
  String get vaultInfoPlaintextNamesValue;

  /// Value shown next to vaultInfoFilenameEncryptionLabel when filenames are encrypted
  ///
  /// In en, this message translates to:
  /// **'Encrypted'**
  String get vaultInfoEncryptedNamesValue;

  /// Row label on the Vault Information screen (CryFS) for the block cipher
  ///
  /// In en, this message translates to:
  /// **'Block Cipher'**
  String get vaultInfoBlockCipherLabel;

  /// Row label on the Vault Information screen (CryFS) for the CryFS version that created the vault
  ///
  /// In en, this message translates to:
  /// **'Created With'**
  String get vaultInfoCreatedWithVersionLabel;

  /// Row label on the Vault Information screen (CryFS) for the CryFS version that last opened the vault
  ///
  /// In en, this message translates to:
  /// **'Last Opened With'**
  String get vaultInfoLastOpenedWithVersionLabel;

  /// Generic boolean value shown on the Vault Information screen
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get vaultInfoYesValue;

  /// Generic boolean value shown on the Vault Information screen
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get vaultInfoNoValue;

  /// Explanatory note on the Vault Information screen (BitLocker) about limited field availability
  ///
  /// In en, this message translates to:
  /// **'BitLocker header metadata isn\'t parsed, so cipher and version details aren\'t available.'**
  String get vaultInfoBitlockerNote;

  /// Inline validation error shown near the save button when a pattern hasn't been set up
  ///
  /// In en, this message translates to:
  /// **'Set up a pattern above before saving.'**
  String get patternSetupRequiredAboveBeforeSaving;

  /// Inline validation error shown near the save button when neither a password nor cached derived key with keyfiles is provided
  ///
  /// In en, this message translates to:
  /// **'This unlock method needs a password, or \"Cache Derived Key\" with keyfiles.'**
  String get passwordOrCacheDerivedKeyRequiredMessage;

  /// Primary button label to save container configuration changes
  ///
  /// In en, this message translates to:
  /// **'Save Configuration'**
  String get saveConfigurationButton;

  /// Error shown when a pattern verification attempt fails
  ///
  /// In en, this message translates to:
  /// **'Incorrect pattern'**
  String get incorrectPatternError;

  /// Title for the pattern verification bottom sheet
  ///
  /// In en, this message translates to:
  /// **'Verify Pattern'**
  String get verifyPatternTitle;

  /// Generic error shown when credential verification fails unexpectedly
  ///
  /// In en, this message translates to:
  /// **'Verification failed'**
  String get verificationFailedError;

  /// Error shown when a container password/keyfile verification attempt fails
  ///
  /// In en, this message translates to:
  /// **'Incorrect credentials'**
  String get incorrectCredentialsError;

  /// Label for the password field when keyfiles alone may be sufficient
  ///
  /// In en, this message translates to:
  /// **'Container password (optional for keyfile-only)'**
  String get containerPasswordOptionalLabel;

  /// Label for the optional VeraCrypt PIM field
  ///
  /// In en, this message translates to:
  /// **'PIM (optional)'**
  String get pimOptionalLabel;

  /// Subtitle shown on a dashboard card for a locked USB drive
  ///
  /// In en, this message translates to:
  /// **'USB Drive · Locked'**
  String get usbDriveLockedLabel;

  /// Subtitle shown on a dashboard card for a locked container
  ///
  /// In en, this message translates to:
  /// **'Locked container'**
  String get lockedContainerLabel;

  /// Message shown when trying to lock a container while another operation is running
  ///
  /// In en, this message translates to:
  /// **'An operation is in progress. Please wait before locking.'**
  String get operationInProgressWaitMessage;

  /// Snackbar shown when locking a container throws an unexpected error
  ///
  /// In en, this message translates to:
  /// **'Lock failed: {errorType}'**
  String lockFailedMessage(String errorType);

  /// Validation error when changing a container password without a new password or keyfiles
  ///
  /// In en, this message translates to:
  /// **'New password or keyfiles are required.'**
  String get newPasswordOrKeyfilesRequired;

  /// Validation error when the new password and confirmation don't match
  ///
  /// In en, this message translates to:
  /// **'New passwords do not match.'**
  String get newPasswordsDoNotMatch;

  /// Snackbar shown after a container password change succeeds
  ///
  /// In en, this message translates to:
  /// **'Password changed successfully.'**
  String get passwordChangedSuccessfullyMessage;

  /// Error shown when a container password change fails
  ///
  /// In en, this message translates to:
  /// **'Failed to change password. Check old credentials.'**
  String get failedToChangePasswordMessage;

  /// Section header for the current/old credentials on the change password screen
  ///
  /// In en, this message translates to:
  /// **'Current Credentials'**
  String get currentCredentialsSectionHeader;

  /// Label for the old/current password field
  ///
  /// In en, this message translates to:
  /// **'Old Password'**
  String get oldPasswordLabel;

  /// Label for the old/current VeraCrypt PIM field
  ///
  /// In en, this message translates to:
  /// **'Old PIM (Optional)'**
  String get oldPimOptionalLabel;

  /// Section header for the new credentials on the change password screen
  ///
  /// In en, this message translates to:
  /// **'New Credentials'**
  String get newCredentialsSectionHeader;

  /// Label for the new VeraCrypt PIM field
  ///
  /// In en, this message translates to:
  /// **'New PIM (Optional)'**
  String get newPimOptionalLabel;

  /// Title for the dashboard's empty state when no vaults exist
  ///
  /// In en, this message translates to:
  /// **'No containers yet'**
  String get noContainersYetTitle;

  /// Message for the dashboard's empty state when no vaults exist
  ///
  /// In en, this message translates to:
  /// **'Mount a VeraCrypt container, connect a USB drive, or create a new vault.'**
  String get dashboardEmptyStateMessage;

  /// Sort menu option: sort by file/folder name
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get sortFieldName;

  /// Sort menu option: sort by file size
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get sortFieldSize;

  /// Sort menu option: sort by file type/extension
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get sortFieldType;

  /// Sort menu option: sort by modification date
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get sortFieldDate;

  /// Layout mode option: detailed list view
  ///
  /// In en, this message translates to:
  /// **'Detailed List'**
  String get layoutModeDetailedList;

  /// Layout mode option: compact list view
  ///
  /// In en, this message translates to:
  /// **'Compact List'**
  String get layoutModeCompactList;

  /// Layout mode option: gallery grid view
  ///
  /// In en, this message translates to:
  /// **'Gallery Grid'**
  String get layoutModeGalleryGrid;

  /// Label for gallery mode toolbar action
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get galleryModeAction;

  /// Tooltip for gallery mode toolbar action
  ///
  /// In en, this message translates to:
  /// **'Gallery mode'**
  String get galleryModeTooltip;

  /// Label for options overflow toolbar action
  ///
  /// In en, this message translates to:
  /// **'Options'**
  String get optionsAction;

  /// Tooltip for options overflow toolbar action
  ///
  /// In en, this message translates to:
  /// **'Options'**
  String get optionsActionTooltip;

  /// Section header for files modified today
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get dateToday;

  /// Section header for files modified yesterday
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get dateYesterday;

  /// Section header for files modified earlier or with unknown date
  ///
  /// In en, this message translates to:
  /// **'Earlier'**
  String get dateEarlier;

  /// Tooltip for the delete action when the container is read-only
  ///
  /// In en, this message translates to:
  /// **'Read-only — can\'t delete'**
  String get readOnlyCantDeleteTooltip;

  /// Tooltip for the move action when the container is read-only
  ///
  /// In en, this message translates to:
  /// **'Read-only — can\'t move'**
  String get readOnlyCantMoveTooltip;

  /// Tooltip for the rename action when the container is read-only
  ///
  /// In en, this message translates to:
  /// **'Read-only — can\'t rename'**
  String get readOnlyCantRenameTooltip;

  /// Selected-items size label while a folder size total is still being calculated, showing a running partial total
  ///
  /// In en, this message translates to:
  /// **'{bytes} (calculating…)'**
  String sizeCalculatingWithBytesLabel(String bytes);

  /// Selected-items size label while a folder size total is still being calculated and no partial total is available yet
  ///
  /// In en, this message translates to:
  /// **'calculating…'**
  String get sizeCalculatingLabel;

  /// Status message shown when trying to rename a vault item directly instead of editing it
  ///
  /// In en, this message translates to:
  /// **'Edit secure items to rename them'**
  String get editSecureItemsToRenameMessage;

  /// Status message shown when trying to open a vault item with an external app
  ///
  /// In en, this message translates to:
  /// **'Vault items cannot be opened in external apps'**
  String get vaultItemsCannotBeOpenedExternallyMessage;

  /// Status message shown when none of the selected items can be shared with an external app
  ///
  /// In en, this message translates to:
  /// **'These items can\'t be shared with other apps'**
  String get itemsCannotBeSharedMessage;

  /// Tooltip/badge shown next to the container name when it's mounted read-only
  ///
  /// In en, this message translates to:
  /// **'Mounted read-only'**
  String get mountedReadOnlyTooltip;

  /// Short abbreviation shown inside the read-only badge next to the container name (paired with mountedReadOnlyTooltip)
  ///
  /// In en, this message translates to:
  /// **'RO'**
  String get readOnlyBadgeAbbreviation;

  /// Label showing free storage space remaining
  ///
  /// In en, this message translates to:
  /// **'{bytes} free'**
  String freeSpaceLabel(String bytes);

  /// Label indicating the current file list is filtered
  ///
  /// In en, this message translates to:
  /// **'filtered'**
  String get filteredLabel;

  /// Count of folders shown in the stats bar
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 folder} other{{count} folders}}'**
  String statsFolderCount(num count);

  /// Count of files shown in the stats bar
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 file} other{{count} files}}'**
  String statsFileCount(num count);

  /// Browser file-type filter menu option: show all files
  ///
  /// In en, this message translates to:
  /// **'All Files'**
  String get filterAllFilesOption;

  /// Browser file-type filter menu option: images only
  ///
  /// In en, this message translates to:
  /// **'Images'**
  String get filterImagesOption;

  /// Browser file-type filter menu option: videos only
  ///
  /// In en, this message translates to:
  /// **'Videos'**
  String get filterVideosOption;

  /// Browser file-type filter menu option: audio only
  ///
  /// In en, this message translates to:
  /// **'Audio'**
  String get filterAudioOption;

  /// Browser file-type filter menu option: documents only
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get filterDocumentsOption;

  /// Explanation body text in the folder document provider sheet
  ///
  /// In en, this message translates to:
  /// **'This folder is exposed as a storage location, so other apps can browse its files.'**
  String get folderExposedAsStorageExplanation;

  /// Header title in the conflict resolution sheet showing how many items collided
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item already exists} other{{count} items already exist}}'**
  String conflictItemsAlreadyExistTitle(num count);

  /// Subtitle in the conflict resolution sheet
  ///
  /// In en, this message translates to:
  /// **'Choose an action for each item, or apply one to all.'**
  String get conflictResolutionSubtitle;

  /// Apply-to-all chip: skip every conflicting item
  ///
  /// In en, this message translates to:
  /// **'Skip all'**
  String get skipAllChipLabel;

  /// Apply-to-all chip: overwrite every conflicting item
  ///
  /// In en, this message translates to:
  /// **'Overwrite all'**
  String get overwriteAllChipLabel;

  /// Per-item conflict resolution dropdown option: overwrite a file
  ///
  /// In en, this message translates to:
  /// **'Overwrite'**
  String get overwriteItemDropdownLabel;

  /// Per-item conflict resolution dropdown option: overwrite a folder
  ///
  /// In en, this message translates to:
  /// **'Overwrite folder'**
  String get overwriteFolderDropdownLabel;

  /// File operations sheet header title while at least one transfer is active
  ///
  /// In en, this message translates to:
  /// **'Transfers in progress'**
  String get fileOpsTransfersInProgressTitle;

  /// File operations sheet header title when no transfer is currently active
  ///
  /// In en, this message translates to:
  /// **'Recent transfers'**
  String get fileOpsRecentTransfersTitle;

  /// Empty state message in the file operations sheet
  ///
  /// In en, this message translates to:
  /// **'No recent transfers'**
  String get fileOpsNoRecentTransfersMessage;

  /// Empty state subtitle/body in the file operations sheet, shown under fileOpsNoRecentTransfersMessage
  ///
  /// In en, this message translates to:
  /// **'Copies, moves, and deletes will show up here while they run.'**
  String get fileOpsNoRecentTransfersSubtitle;

  /// Collapsed summary label for the expandable per-item detail list in a file operation row, shown when every item succeeded. Kept generic (no count) because the row's title above it already states how many items were affected.
  ///
  /// In en, this message translates to:
  /// **'Show details'**
  String fileOpsShowDetailsLabel(num count);

  /// Tooltip for the button that removes a single finished operation from the file operations history
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get fileOpsDismissTooltip;

  /// Label introducing the list of failed items in a batch file operation
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item failed:} other{{count} items failed:}}'**
  String fileOpsItemsFailedLabel(num count);

  /// Label indicating additional items beyond the displayed limit in a batch file operation
  ///
  /// In en, this message translates to:
  /// **'+ {count} more'**
  String fileOpsMoreItemsLabel(num count);

  /// Tooltip for the top app bar transfer activity button
  ///
  /// In en, this message translates to:
  /// **'Transfers'**
  String get transferActivityTooltip;

  /// Label showing file transfer speed
  ///
  /// In en, this message translates to:
  /// **'{speed}/s'**
  String fileOpsSpeedLabel(String speed);

  /// Label showing estimated time remaining for a file operation
  ///
  /// In en, this message translates to:
  /// **'~{time} remaining'**
  String fileOpsEtaLabel(String time);

  /// Error message shown when reading a text file inside the archive viewer fails
  ///
  /// In en, this message translates to:
  /// **'Error reading file: {error}'**
  String archiveErrorReadingFile(String error);

  /// Fallback message in the archive file viewer when no preview can be shown
  ///
  /// In en, this message translates to:
  /// **'Preview not available for this file type.'**
  String get archivePreviewNotAvailableMessage;

  /// Fallback error message when an AVIF image fails to decode/render
  ///
  /// In en, this message translates to:
  /// **'Failed to render AVIF'**
  String get avifFailedToRenderMessage;

  /// Error message when decrypting/loading an image fails with no further detail
  ///
  /// In en, this message translates to:
  /// **'Failed to load encrypted image'**
  String get encryptedImageLoadFailedMessage;

  /// Error message when decrypting/loading an image fails with an underlying error
  ///
  /// In en, this message translates to:
  /// **'Failed to load encrypted image: {error}'**
  String encryptedImageLoadFailedWithReasonMessage(String error);

  /// Shown in the media viewer when an image has too many pixels to decode for a preview
  ///
  /// In en, this message translates to:
  /// **'This image is too large to preview'**
  String get imagePreviewTooLargeMessage;

  /// Shown in the media viewer when there isn't enough free memory to decode a very large image right now
  ///
  /// In en, this message translates to:
  /// **'Not enough memory to preview this image. Close other apps and retry.'**
  String get imagePreviewOutOfMemoryMessage;

  /// Error message shown when an image fails to decode/render
  ///
  /// In en, this message translates to:
  /// **'Invalid or corrupted image format.'**
  String get invalidOrCorruptedImageMessage;

  /// Current position within the media viewer playlist
  ///
  /// In en, this message translates to:
  /// **'{current} of {total}'**
  String mediaViewerPlaylistPositionLabel(num current, num total);

  /// Current position within the media viewer playlist while subfolders are still being scanned
  ///
  /// In en, this message translates to:
  /// **'{current} of {total}  ·  scanning…'**
  String mediaViewerPlaylistPositionScanningLabel(num current, num total);

  /// Subtitle shown in the media viewer top bar while subfolders are being scanned and no playlist is active yet
  ///
  /// In en, this message translates to:
  /// **'Scanning…'**
  String get mediaViewerScanningLabel;

  /// Snackbar message after successfully deleting the currently viewed file in the media viewer
  ///
  /// In en, this message translates to:
  /// **'File deleted successfully'**
  String get mediaFileDeletedMessage;

  /// Snackbar message when deleting the currently viewed file in the media viewer fails
  ///
  /// In en, this message translates to:
  /// **'Failed to delete file'**
  String get mediaFileDeleteFailedMessage;

  /// Snackbar message after successfully renaming the currently viewed file in the media viewer
  ///
  /// In en, this message translates to:
  /// **'File renamed successfully'**
  String get mediaFileRenamedMessage;

  /// AppBar title for the About screen
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutScreenTitle;

  /// Snackbar error shown when an external link fails to open from the About screen
  ///
  /// In en, this message translates to:
  /// **'Could not open link'**
  String get couldNotOpenLinkMessage;

  /// AppBar title for the file manager toolbar settings screen
  ///
  /// In en, this message translates to:
  /// **'File Manager Settings'**
  String get fileManagerSettingsTitle;

  /// Toggle label for showing media thumbnails in list view
  ///
  /// In en, this message translates to:
  /// **'Show Media Thumbnails'**
  String get showMediaThumbnailsLabel;

  /// Toggle description for showing media thumbnails in list view
  ///
  /// In en, this message translates to:
  /// **'Show image and video thumbnails in list view'**
  String get showMediaThumbnailsDesc;

  /// Toggle label for showing file names in grid view
  ///
  /// In en, this message translates to:
  /// **'Show File Names'**
  String get showFileNamesLabel;

  /// Toggle description for showing file names in grid view
  ///
  /// In en, this message translates to:
  /// **'Display text labels under items in grid layout'**
  String get showFileNamesDesc;

  /// Toggle label for showing the breadcrumb navigation bar
  ///
  /// In en, this message translates to:
  /// **'Show Breadcrumb Bar'**
  String get showBreadcrumbBarLabel;

  /// Toggle description for showing the breadcrumb navigation bar
  ///
  /// In en, this message translates to:
  /// **'Path navigation bar at top of browser'**
  String get showBreadcrumbBarDesc;

  /// Toggle label for showing the file stats bar
  ///
  /// In en, this message translates to:
  /// **'Show Stats Bar'**
  String get showStatsBarLabel;

  /// Toggle description for showing the file stats bar
  ///
  /// In en, this message translates to:
  /// **'File count and free space info banner'**
  String get showStatsBarDesc;

  /// Toggle label for automatically starting playlist mode
  ///
  /// In en, this message translates to:
  /// **'Auto-start Playlist Mode'**
  String get autoStartPlaylistModeLabel;

  /// Toggle description for automatically starting playlist mode
  ///
  /// In en, this message translates to:
  /// **'Start in playlist mode when opening a media item'**
  String get autoStartPlaylistModeDesc;

  /// Toggle label for showing the playlist thumbnail carousel
  ///
  /// In en, this message translates to:
  /// **'Show Playlist Carousel'**
  String get showPlaylistCarouselLabel;

  /// Accessibility label for the pause playback button in the media viewer
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pauseLabel;

  /// Accessibility label for the play playback button in the media viewer
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get playLabel;

  /// Empty state title shown when the current folder has no items
  ///
  /// In en, this message translates to:
  /// **'Empty Folder'**
  String get emptyFolderTitle;

  /// Empty state message shown when the current folder has no items
  ///
  /// In en, this message translates to:
  /// **'Use the Add action to create files or import from device.'**
  String get emptyFolderMessage;

  /// Empty state title shown when a search finds no matches
  ///
  /// In en, this message translates to:
  /// **'No results'**
  String get noResultsTitle;

  /// Empty state message shown when a search finds no matches
  ///
  /// In en, this message translates to:
  /// **'Nothing in this folder matches \"{query}\".'**
  String noResultsForQueryMessage(String query);

  /// Submenu title for playlist scroll mode options in media viewer
  ///
  /// In en, this message translates to:
  /// **'Playlist Scroll Mode'**
  String get playlistScrollModeMenu;

  /// Playlist scroll mode: horizontal pagination
  ///
  /// In en, this message translates to:
  /// **'Horizontal'**
  String get playlistScrollHorizontalLabel;

  /// Playlist scroll mode: vertical pagination
  ///
  /// In en, this message translates to:
  /// **'Vertical Paged'**
  String get playlistScrollVerticalPageLabel;

  /// Playlist scroll mode: continuous vertical scrolling
  ///
  /// In en, this message translates to:
  /// **'Vertical Continuous'**
  String get playlistScrollVerticalContinuousLabel;

  /// Tooltip for the redo button in the text editor
  ///
  /// In en, this message translates to:
  /// **'Redo'**
  String get redoTooltip;

  /// Status label shown while the text editor is autosaving
  ///
  /// In en, this message translates to:
  /// **'Autosaving…'**
  String get autosavingLabel;

  /// Neutral status label shown while something is being saved (text editor, captured photos, videos and audio); must not mention vaults so it also fits the disguised mode
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get savingLabel;

  /// Error message shown when the camera device drops out unexpectedly
  ///
  /// In en, this message translates to:
  /// **'Camera disconnected: {message}'**
  String cameraDisconnectedError(String message);

  /// Generic fallback text used when no specific error detail is available
  ///
  /// In en, this message translates to:
  /// **'unknown error'**
  String get unknownErrorFallback;

  /// Label for the wide panorama capture mode
  ///
  /// In en, this message translates to:
  /// **'Wide'**
  String get panoramaModeWide;

  /// Progress label while panorama photos are being stitched
  ///
  /// In en, this message translates to:
  /// **'Stitching…'**
  String get panoramaStitching;

  /// Count label for photos captured in a wide panorama
  ///
  /// In en, this message translates to:
  /// **'Shots: {count}'**
  String panoramaShotCount(int count);

  /// Hint shown while waiting for motion sensor data
  ///
  /// In en, this message translates to:
  /// **'Waiting for the motion sensor…'**
  String get panoramaWaitingForMotionSensor;

  /// Starting instruction for photo-sphere capture
  ///
  /// In en, this message translates to:
  /// **'Tap the shutter, then aim at each dot'**
  String get panoramaStartSphereHint;

  /// Starting instruction for wide panorama capture
  ///
  /// In en, this message translates to:
  /// **'Tap the shutter, then sweep smoothly'**
  String get panoramaStartWideHint;

  /// Capture guidance asking the user to hold still
  ///
  /// In en, this message translates to:
  /// **'Hold still…'**
  String get panoramaHoldStillHint;

  /// Capture guidance to keep the phone vertically aligned
  ///
  /// In en, this message translates to:
  /// **'Keep aligned vertically'**
  String get panoramaKeepVerticallyAlignedHint;

  /// Capture guidance to keep the phone level
  ///
  /// In en, this message translates to:
  /// **'Keep the phone level'**
  String get panoramaKeepLevelHint;

  /// Photo-sphere guidance to aim at a target dot or hold still
  ///
  /// In en, this message translates to:
  /// **'Aim at a dot (or hold still to snap)'**
  String get panoramaAimAtDotOrHoldStillHint;

  /// Capture guidance to slow down the phone movement
  ///
  /// In en, this message translates to:
  /// **'Slow down'**
  String get panoramaSlowDownHint;

  /// Photo-sphere guidance to aim at a target dot
  ///
  /// In en, this message translates to:
  /// **'Aim at a dot'**
  String get panoramaAimAtDotHint;

  /// Wide panorama guidance to follow the line and finish
  ///
  /// In en, this message translates to:
  /// **'Follow the line — tap {done} when finished'**
  String panoramaFollowLineHint(String done);

  /// Error shown when the device has no motion sensor for panorama capture
  ///
  /// In en, this message translates to:
  /// **'This device has no motion sensor for panoramas'**
  String get panoramaNoMotionSensorError;

  /// Error shown when panorama capture requires the rear camera
  ///
  /// In en, this message translates to:
  /// **'Panoramas need the rear camera'**
  String get panoramaRearCameraRequiredError;

  /// Error shown when too few photos were captured for a panorama
  ///
  /// In en, this message translates to:
  /// **'Not enough photos. Keep sweeping a little longer.'**
  String get panoramaNotEnoughPhotosError;

  /// Error shown when panorama stitching fails
  ///
  /// In en, this message translates to:
  /// **'Could not stitch the panorama'**
  String get panoramaStitchFailedError;

  /// Error message shown when camera/microphone permissions are denied
  ///
  /// In en, this message translates to:
  /// **'Camera and microphone permissions required.'**
  String get cameraPermissionsRequiredMessage;

  /// Generic camera initialization error message
  ///
  /// In en, this message translates to:
  /// **'Camera error: {error}'**
  String cameraErrorMessage(String error);

  /// Error toast when taking a photo fails with no further detail
  ///
  /// In en, this message translates to:
  /// **'Photo capture failed'**
  String get cameraPhotoCaptureFailedMessage;

  /// Error toast when starting a video recording fails with no further detail
  ///
  /// In en, this message translates to:
  /// **'Recording failed'**
  String get cameraRecordingFailedMessage;

  /// Error toast when starting a video recording throws an exception
  ///
  /// In en, this message translates to:
  /// **'Recording failed: {error}'**
  String cameraRecordingFailedWithReasonMessage(String error);

  /// Error toast when a video recording is discarded for being too short
  ///
  /// In en, this message translates to:
  /// **'Recording was too short to save'**
  String get cameraRecordingTooShortMessage;

  /// Error toast when saving a finished video recording fails with no further detail
  ///
  /// In en, this message translates to:
  /// **'Could not save recording'**
  String get cameraCouldNotSaveRecordingMessage;

  /// Error toast shown when saving a captured photo or video fails; the capture remains available for retry
  ///
  /// In en, this message translates to:
  /// **'Could not save capture. It is still available to retry.'**
  String get cameraCouldNotSaveCaptureMessage;

  /// Error toast shown when a camera capture is larger than the vault's currently available space
  ///
  /// In en, this message translates to:
  /// **'Not enough vault space. Free some up and retry.'**
  String get cameraNotEnoughVaultSpaceMessage;

  /// Error toast when saving a finished video recording throws an exception
  ///
  /// In en, this message translates to:
  /// **'Could not save recording: {error}'**
  String cameraCouldNotSaveRecordingWithReasonMessage(String error);

  /// Section header on the about screen for the application info section
  ///
  /// In en, this message translates to:
  /// **'Application'**
  String get aboutApplicationSectionHeader;

  /// Tagline shown under the app name on the about screen
  ///
  /// In en, this message translates to:
  /// **'Free · Open Source · Offline Encrypted Vault'**
  String get aboutTagline;

  /// List tile title on the about screen for the app version entry
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get aboutVersionTitle;

  /// List tile subtitle on the about screen showing the app version
  ///
  /// In en, this message translates to:
  /// **'v{version}'**
  String aboutVersionSubtitle(String version);

  /// List tile title on the about screen linking to release notes
  ///
  /// In en, this message translates to:
  /// **'What\'s New'**
  String get aboutWhatsNewTitle;

  /// List tile subtitle on the about screen for the release notes entry
  ///
  /// In en, this message translates to:
  /// **'See recent changes and release notes'**
  String get aboutWhatsNewSubtitle;

  /// List tile title on the about screen opening the privacy details sheet
  ///
  /// In en, this message translates to:
  /// **'Privacy & Security'**
  String get aboutPrivacySecurityTitle;

  /// About screen tile subtitle on desktop
  ///
  /// In en, this message translates to:
  /// **'No telemetry, decryption happens in memory'**
  String get aboutPrivacySecuritySubtitleDesktop;

  /// Subtitle of the privacy details sheet on desktop
  ///
  /// In en, this message translates to:
  /// **'No telemetry, in-memory decryption, and what the system can still keep'**
  String get aboutPrivacySheetSubtitleDesktop;

  /// List tile subtitle on the about screen for the privacy & security entry
  ///
  /// In en, this message translates to:
  /// **'No network access, decryption happens in memory'**
  String get aboutPrivacySecuritySubtitle;

  /// Section header on the about screen listing supported container formats
  ///
  /// In en, this message translates to:
  /// **'Supported Formats'**
  String get aboutSupportedFormatsSectionHeader;

  /// List tile title on the about screen for the VeraCrypt/LUKS format entry
  ///
  /// In en, this message translates to:
  /// **'VeraCrypt & LUKS1/2'**
  String get aboutVeraCryptLuksTitle;

  /// List tile subtitle on the about screen describing VeraCrypt/LUKS capabilities
  ///
  /// In en, this message translates to:
  /// **'Standard & hidden volumes, custom PIM, keyfiles, xts-plain64, Argon2id/i'**
  String get aboutVeraCryptLuksSubtitle;

  /// List tile title on the about screen for the BitLocker format entry
  ///
  /// In en, this message translates to:
  /// **'BitLocker & BitLocker To Go'**
  String get aboutBitLockerTitle;

  /// List tile subtitle on the about screen describing BitLocker capabilities
  ///
  /// In en, this message translates to:
  /// **'User passphrases and 48-digit numerical recovery key support'**
  String get aboutBitLockerSubtitle;

  /// List tile title on the about screen for the directory vault formats entry
  ///
  /// In en, this message translates to:
  /// **'Directory Vaults'**
  String get aboutDirectoryVaultsTitle;

  /// List tile subtitle on the about screen describing directory vault format support
  ///
  /// In en, this message translates to:
  /// **'Cryptomator (v7/v8 SIV_GCM & SIV_CTRMAC), gocryptfs (v2 AES-GCM, XChaCha20 & AES-SIV), CryFS (v0.10+, 21 ciphers)'**
  String get aboutDirectoryVaultsSubtitle;

  /// List tile title on the about screen for the VHD/VHDX format entry
  ///
  /// In en, this message translates to:
  /// **'Virtual Hard Disks (VHD / VHDX)'**
  String get aboutVhdTitle;

  /// List tile subtitle on the about screen describing VHD/VHDX format support
  ///
  /// In en, this message translates to:
  /// **'BAT translation for fixed and dynamic expandable disk images'**
  String get aboutVhdSubtitle;

  /// Section header on the about screen for the native engine details
  ///
  /// In en, this message translates to:
  /// **'Native Core Engine'**
  String get aboutNativeCoreEngineSectionHeader;

  /// Title above the list of compiled native libraries on the about screen
  ///
  /// In en, this message translates to:
  /// **'Compiled C++ Libraries'**
  String get aboutCompiledLibrariesTitle;

  /// Bulleted list of compiled native libraries and versions used by the app
  ///
  /// In en, this message translates to:
  /// **'• BoringSSL (ARMv8/x86 Hardware Crypto & SHA-2)\n• libavif & libgav1 (Native AVIF Image Decoder)\n• libarchive v3.8.9 (ZIP, 7-Zip, RAR & TAR Archive Engine)\n• ChaN FatFs v4.0.4 (FAT12/16/32 & exFAT)\n• Tuxera NTFS-3G & embedded mkntfs\n• e2fsprogs v1.47.4 libext2fs (ext2/ext3/ext4)\n• Dislocker Virtual I/O (BitLocker FVE / To Go)\n• VeraCrypt 1.26.29 (Twofish, Serpent, Camellia, Kuznyechik, Whirlpool, Streebog, BLAKE2s, Argon2id/i)\n• ZXing-C++ v3.1.1 (QR code scanning)\n• cJSON v1.7.18 (LUKS2 & Cryptomator metadata)'**
  String get aboutCompiledLibrariesBody;

  /// Section header on the about screen for community/legal links
  ///
  /// In en, this message translates to:
  /// **'Community & Open Source'**
  String get aboutCommunitySectionHeader;

  /// List tile title on the about screen linking to the GitHub issue tracker
  ///
  /// In en, this message translates to:
  /// **'Report an Issue'**
  String get aboutReportIssueTitle;

  /// List tile subtitle on the about screen for the report-an-issue entry
  ///
  /// In en, this message translates to:
  /// **'Found a bug? Submit an issue on GitHub'**
  String get aboutReportIssueSubtitle;

  /// Title of the bottom sheet shown when tapping Report an Issue on the about screen
  ///
  /// In en, this message translates to:
  /// **'Report an Issue'**
  String get reportIssueSheetTitle;

  /// Subtitle of the report-an-issue bottom sheet
  ///
  /// In en, this message translates to:
  /// **'Pick the closest match — opens a pre-filled GitHub form'**
  String get reportIssueSheetSubtitle;

  /// Option in the report-an-issue sheet for a general app bug
  ///
  /// In en, this message translates to:
  /// **'Bug Report'**
  String get reportIssueBugTitle;

  /// Option in the report-an-issue sheet for a container/vault-specific problem
  ///
  /// In en, this message translates to:
  /// **'Container / Vault Problem'**
  String get reportIssueContainerTitle;

  /// Subtitle for the container/vault problem option in the report-an-issue sheet
  ///
  /// In en, this message translates to:
  /// **'Unlock, mount, or format-specific issue'**
  String get reportIssueContainerSubtitle;

  /// Option in the report-an-issue sheet for suggesting a feature
  ///
  /// In en, this message translates to:
  /// **'Feature Request'**
  String get reportIssueFeatureTitle;

  /// Option in the report-an-issue sheet linking to the full GitHub issue template chooser
  ///
  /// In en, this message translates to:
  /// **'Something Else'**
  String get reportIssueOtherTitle;

  /// Subtitle for the 'something else' option in the report-an-issue sheet
  ///
  /// In en, this message translates to:
  /// **'Browse all templates on GitHub'**
  String get reportIssueOtherSubtitle;

  /// List tile title on the about screen linking to the contributors list
  ///
  /// In en, this message translates to:
  /// **'Contributors'**
  String get aboutContributorsTitle;

  /// List tile subtitle on the about screen for the contributors entry
  ///
  /// In en, this message translates to:
  /// **'People who helped build VaultExplorer'**
  String get aboutContributorsSubtitle;

  /// List tile title on the about screen opening the OSS license page
  ///
  /// In en, this message translates to:
  /// **'Open Source Licenses'**
  String get aboutLicensesTitle;

  /// List tile subtitle on the about screen for the licenses entry
  ///
  /// In en, this message translates to:
  /// **'Third-party libraries used in this app'**
  String get aboutLicensesSubtitle;

  /// Footer text at the bottom of the about screen
  ///
  /// In en, this message translates to:
  /// **'Made with ❤ for privacy.'**
  String get aboutFooterMadeWithLove;

  /// Shareable promotional text copied to the clipboard when the user taps share
  ///
  /// In en, this message translates to:
  /// **'VaultExplorer — a free, open-source, offline vault for Android and desktop.\n\nStore passwords, notes, and files inside an encrypted container (VeraCrypt, LUKS, BitLocker, Cryptomator, gocryptfs, CryFS).\n\n{url}'**
  String aboutShareText(String url);

  /// Snackbar message shown after copying the shareable app link to the clipboard
  ///
  /// In en, this message translates to:
  /// **'Copied a shareable link to your clipboard'**
  String get aboutShareLinkCopiedMessage;

  /// Title of the privacy details bottom sheet on the about screen
  ///
  /// In en, this message translates to:
  /// **'Privacy & Data Security'**
  String get aboutPrivacySheetTitle;

  /// Subtitle of the privacy details bottom sheet on the about screen
  ///
  /// In en, this message translates to:
  /// **'100% offline, local memory security design'**
  String get aboutPrivacySheetSubtitle;

  /// Privacy sheet point title: no network access
  ///
  /// In en, this message translates to:
  /// **'No network access required'**
  String get privacyPointNoNetworkTitle;

  /// Privacy sheet point body: no network access
  ///
  /// In en, this message translates to:
  /// **'VaultExplorer doesn\'t request the android.permission.INTERNET permission, so it can\'t use any network.'**
  String get privacyPointNoNetworkBody;

  /// Privacy sheet point body on desktop: no network use of its own
  ///
  /// In en, this message translates to:
  /// **'VaultExplorer has no analytics or telemetry. Media playback reaches the built-in player over a local-only connection on this computer that is protected by a random token.'**
  String get privacyPointNoNetworkBodyDesktop;

  /// Privacy sheet point body on desktop: where readable data can end up
  ///
  /// In en, this message translates to:
  /// **'Decryption and re-encryption happen in memory. A few actions put readable data on this computer: exporting, opening a file in another app, and previewing a file from inside an archive. Archive previews use a private folder that only your account can open; it is emptied when you lock the vault or close the app. Large edits to CryFS vaults are held in memory or in an encrypted scratch file.'**
  String get privacyPointNoDiskLeaksBodyDesktop;

  /// Privacy sheet point title on desktop: where the list of saved vaults is kept
  ///
  /// In en, this message translates to:
  /// **'Saved vault list'**
  String get privacyPointSavedVaultsTitleDesktop;

  /// Privacy sheet point body on desktop: encrypted private saved vault list
  ///
  /// In en, this message translates to:
  /// **'The names, paths and unlock methods of vaults you choose to remember are kept in an encrypted file in your account\'s local application data folder, not in Documents or any synced folder. Turn on \"Don\'t save vault list\" in Settings to keep them in memory only. Older versions stored this list unencrypted in Documents; if that folder is synced to the cloud, delete the old containers_v2.json file there.'**
  String get privacyPointSavedVaultsBodyDesktop;

  /// Privacy sheet point title on desktop: limits of the app's protection
  ///
  /// In en, this message translates to:
  /// **'What the system can still keep'**
  String get privacyPointOsLimitsTitleDesktop;

  /// Privacy sheet point body on desktop: what the OS and other apps may retain
  ///
  /// In en, this message translates to:
  /// **'Anything you export, open in another app, mount or copy out leaves VaultExplorer\'s protection: the receiving app can keep a copy, and your operating system may keep recent-file lists, crash or memory dumps and installation traces. Use those actions only for what you need.'**
  String get privacyPointOsLimitsBodyDesktop;

  /// Privacy sheet point title: no unencrypted disk leaks
  ///
  /// In en, this message translates to:
  /// **'Decrypted in memory'**
  String get privacyPointNoDiskLeaksTitle;

  /// Privacy sheet point body: no unencrypted disk leaks
  ///
  /// In en, this message translates to:
  /// **'Decryption and re-encryption happen in memory. The few operations that need a scratch file, such as recording video or exporting, keep it in private app storage and zero it when done.'**
  String get privacyPointNoDiskLeaksBody;

  /// Privacy sheet point title: no analytics or telemetry
  ///
  /// In en, this message translates to:
  /// **'No analytics or telemetry'**
  String get privacyPointNoAnalyticsTitle;

  /// Privacy sheet point body: no analytics or telemetry
  ///
  /// In en, this message translates to:
  /// **'No crash reporting, usage tracking or third-party SDK collects data about you or your device.'**
  String get privacyPointNoAnalyticsBody;

  /// Privacy sheet point title on desktop: secrets are kept in the OS credential store
  ///
  /// In en, this message translates to:
  /// **'Secrets stay in the system credential store'**
  String get privacyPointKeystoreTitleDesktop;

  /// Privacy sheet point body on desktop: secrets are kept in the OS credential store
  ///
  /// In en, this message translates to:
  /// **'Remembered passwords and keys are stored with your operating system\'s credential protection (Windows DPAPI, or the Linux keyring), not in VaultExplorer\'s own files.'**
  String get privacyPointKeystoreBodyDesktop;

  /// Privacy sheet point title: secrets stay in Android Keystore
  ///
  /// In en, this message translates to:
  /// **'Secrets stay in Android Keystore'**
  String get privacyPointKeystoreTitle;

  /// Privacy sheet point body: secrets stay in Android Keystore
  ///
  /// In en, this message translates to:
  /// **'Remembered passwords, patterns and cached derived keys are AES-GCM encrypted with a key in the Android Keystore (hardware-backed where supported).'**
  String get privacyPointKeystoreBody;

  /// Privacy sheet point title: POSIX acceleration and storage access
  ///
  /// In en, this message translates to:
  /// **'POSIX Acceleration & Storage Access'**
  String get privacyPointPosixTitle;

  /// Privacy sheet point body: POSIX acceleration and storage access
  ///
  /// In en, this message translates to:
  /// **'Directory vault files are read and written directly when possible, bypassing Android\'s slower SAF layer.'**
  String get privacyPointPosixBody;

  /// Privacy sheet point title: screen and clipboard protection
  ///
  /// In en, this message translates to:
  /// **'Screen & Clipboard Protection'**
  String get privacyPointScreenClipboardTitle;

  /// Privacy sheet point body: screen and clipboard protection
  ///
  /// In en, this message translates to:
  /// **'Task-switcher preview blocking, optional screenshot blocking (FLAG_SECURE), plus automatic corrupt clipboard sanitization upon window focus. Passwords copied from the Item Vault are marked sensitive on Android 13+ and auto-cleared 30 seconds later if untouched.'**
  String get privacyPointScreenClipboardBody;

  /// Privacy sheet point title: Mask Mode disguise
  ///
  /// In en, this message translates to:
  /// **'Mask Mode'**
  String get privacyPointMaskModeTitle;

  /// Privacy sheet point body: Mask Mode disguise
  ///
  /// In en, this message translates to:
  /// **'Optionally disguises the app as a working local file manager with a different icon and name. Hold the title for 2 seconds to reach your vault.'**
  String get privacyPointMaskModeBody;

  /// Privacy sheet point title: external links open in browser
  ///
  /// In en, this message translates to:
  /// **'External links open in browser'**
  String get privacyPointExternalLinksTitle;

  /// Privacy sheet point body: external links open in browser
  ///
  /// In en, this message translates to:
  /// **'Links open in your default browser.'**
  String get privacyPointExternalLinksBody;

  /// Warning banner shown above the file list when a folder's listing was capped at the max item count
  ///
  /// In en, this message translates to:
  /// **'Showing first 50,000 items — this folder has more files.'**
  String get truncatedListingWarning;

  /// Settings label for how the masonry view arranges tiles
  ///
  /// In en, this message translates to:
  /// **'Masonry Layout'**
  String get masonryStyleLabel;

  /// Option: masonry tiles in full-width rows
  ///
  /// In en, this message translates to:
  /// **'Justified rows'**
  String get masonryStyleRows;

  /// Option: masonry tiles in equal-width columns
  ///
  /// In en, this message translates to:
  /// **'Columns'**
  String get masonryStyleColumns;

  /// Settings row label for choosing rounded or square corners on grid and masonry thumbnails
  ///
  /// In en, this message translates to:
  /// **'Thumbnail Corners'**
  String get gridCornerStyleLabel;

  /// Option: grid and masonry thumbnails have rounded corners
  ///
  /// In en, this message translates to:
  /// **'Rounded'**
  String get gridCornerRoundedLabel;

  /// Option: grid and masonry thumbnails have square corners
  ///
  /// In en, this message translates to:
  /// **'Square'**
  String get gridCornerSquareLabel;

  /// Settings slider label for the gap between thumbnails in the grid and masonry views
  ///
  /// In en, this message translates to:
  /// **'Thumbnail Spacing'**
  String get gridSpacingLabel;

  /// Slider value shown when there is no gap between grid and masonry thumbnails
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get gridSpacingNone;

  /// Slider value showing the gap between grid and masonry thumbnails in density-independent pixels
  ///
  /// In en, this message translates to:
  /// **'{value} dp'**
  String gridSpacingValue(int value);

  /// Switch title: generate grid and masonry thumbnails at the on-screen pixel size of each cell
  ///
  /// In en, this message translates to:
  /// **'Match grid cell size'**
  String get thumbnailAutoSizeLabel;

  /// Summary line when thumbnail size follows the grid cell size instead of a fixed value
  ///
  /// In en, this message translates to:
  /// **'Auto size · {quality}% quality'**
  String thumbnailQualityAutoSummary(int quality);

  /// Summary line showing the configured thumbnail size and JPEG compression quality
  ///
  /// In en, this message translates to:
  /// **'{size} px · {quality}% quality'**
  String thumbnailQualitySummary(int size, int quality);

  /// Section header on toolbar settings screen
  ///
  /// In en, this message translates to:
  /// **'Toolbar Layout'**
  String get toolbarLayoutSectionHeader;

  /// Section header on toolbar settings screen
  ///
  /// In en, this message translates to:
  /// **'List View Options'**
  String get listViewOptionsSectionHeader;

  /// Section header on toolbar settings screen
  ///
  /// In en, this message translates to:
  /// **'Detailed List View Columns'**
  String get detailedListViewColumnsSectionHeader;

  /// Section header on toolbar settings screen
  ///
  /// In en, this message translates to:
  /// **'Gallery Grid View'**
  String get galleryGridViewSectionHeader;

  /// Section header on toolbar settings screen
  ///
  /// In en, this message translates to:
  /// **'Browser Layout'**
  String get browserLayoutSectionHeader;

  /// Section header on toolbar settings screen
  ///
  /// In en, this message translates to:
  /// **'Media Viewer'**
  String get mediaViewerSectionHeader;

  /// Label for view mode toolbar action
  ///
  /// In en, this message translates to:
  /// **'View mode'**
  String get viewModeAction;

  /// Label for sort toolbar action
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get sortAction;

  /// Label for play media toolbar action
  ///
  /// In en, this message translates to:
  /// **'Play media'**
  String get playMediaAction;

  /// Music library tab label
  ///
  /// In en, this message translates to:
  /// **'Albums'**
  String get libraryTabAlbums;

  /// Music library tab label
  ///
  /// In en, this message translates to:
  /// **'Artists'**
  String get libraryTabArtists;

  /// Music library tab label
  ///
  /// In en, this message translates to:
  /// **'Genres'**
  String get libraryTabGenres;

  /// Music library tab label
  ///
  /// In en, this message translates to:
  /// **'Tracks'**
  String get libraryTabTracks;

  /// Music library tab label
  ///
  /// In en, this message translates to:
  /// **'Folders'**
  String get libraryTabFolders;

  /// Tooltip and title of the music player's play queue
  ///
  /// In en, this message translates to:
  /// **'Queue'**
  String get nowPlayingQueue;

  /// Tooltip of the shuffle toggle in the music player
  ///
  /// In en, this message translates to:
  /// **'Shuffle'**
  String get nowPlayingShuffle;

  /// Tooltip of the repeat button when repeat is off
  ///
  /// In en, this message translates to:
  /// **'Repeat off'**
  String get nowPlayingRepeatOff;

  /// Tooltip of the repeat button when the whole queue repeats
  ///
  /// In en, this message translates to:
  /// **'Repeat all'**
  String get nowPlayingRepeatAll;

  /// Tooltip of the repeat button when the current track repeats
  ///
  /// In en, this message translates to:
  /// **'Repeat this track'**
  String get nowPlayingRepeatOne;

  /// Menu entry of the music player that opens the full media player (equalizer, A-B loop, more)
  ///
  /// In en, this message translates to:
  /// **'Open in media player'**
  String get nowPlayingOpenViewer;

  /// Tooltip of the button that collapses the music player to the mini player
  ///
  /// In en, this message translates to:
  /// **'Minimize player'**
  String get nowPlayingCollapse;

  /// Number of folders that contain music
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 folder} other{{count} folders}}'**
  String libraryFolderCount(num count);

  /// Hint text of the music library search field
  ///
  /// In en, this message translates to:
  /// **'Search music'**
  String get librarySearchHint;

  /// Progress text while the music library walks the vault folders; count is audio files found so far
  ///
  /// In en, this message translates to:
  /// **'Looking through folders... {count, plural, =1{1 audio file so far} other{{count} audio files so far}}'**
  String libraryScanListing(num count);

  /// Progress text while the music library reads audio tags; read and total are file counts
  ///
  /// In en, this message translates to:
  /// **'Reading tags... {read} of {total}'**
  String libraryScanReading(int read, int total);

  /// Button that stops the music library scan
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get libraryScanStop;

  /// Music library empty state title when the vault has no audio files
  ///
  /// In en, this message translates to:
  /// **'No music found'**
  String get libraryEmptyTitle;

  /// Music library empty state message when the vault has no audio files
  ///
  /// In en, this message translates to:
  /// **'No audio files in this vault, or their folders couldn\'t be read.'**
  String get libraryEmptyMessage;

  /// Music library message when a search has no matches
  ///
  /// In en, this message translates to:
  /// **'Nothing matches your search'**
  String get libraryNoResults;

  /// Label for tracks with no artist tag
  ///
  /// In en, this message translates to:
  /// **'Unknown artist'**
  String get libraryUnknownArtist;

  /// Label for tracks with no album tag or folder name
  ///
  /// In en, this message translates to:
  /// **'Unknown album'**
  String get libraryUnknownAlbum;

  /// Label for tracks with no genre tag
  ///
  /// In en, this message translates to:
  /// **'Unknown genre'**
  String get libraryUnknownGenre;

  /// Label for an album whose tracks are by different artists
  ///
  /// In en, this message translates to:
  /// **'Various artists'**
  String get libraryVariousArtists;

  /// Number of tracks
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 track} other{{count} tracks}}'**
  String libraryTrackCount(num count);

  /// Number of albums
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 album} other{{count} albums}}'**
  String libraryAlbumCount(num count);

  /// Music library button that plays a list from the start
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get libraryPlayAll;

  /// Music library button that plays a list in random order
  ///
  /// In en, this message translates to:
  /// **'Shuffle'**
  String get libraryShuffleAll;

  /// Music library menu item that looks for new, changed and deleted files
  ///
  /// In en, this message translates to:
  /// **'Scan for changes'**
  String get libraryMenuRescan;

  /// Music library menu item that re-reads the tags of every file
  ///
  /// In en, this message translates to:
  /// **'Re-read all tags'**
  String get libraryMenuRebuild;

  /// Music library menu item that deletes the saved index
  ///
  /// In en, this message translates to:
  /// **'Delete saved index'**
  String get libraryMenuDeleteSaved;

  /// Snackbar after the saved music library index was deleted
  ///
  /// In en, this message translates to:
  /// **'Saved index deleted'**
  String get libraryMenuDeleteSavedDone;

  /// Music library note shown when the last scan could not read every folder
  ///
  /// In en, this message translates to:
  /// **'Some folders couldn\'t be read, so removed files may still be listed.'**
  String get libraryIncompleteNote;

  /// Music library note: number of files whose tags could not be read
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 file could not be read} other{{count} files could not be read}}'**
  String libraryReadFailuresNote(num count);

  /// Tooltip of the music library sort button
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get librarySortTooltip;

  /// Music library sort option
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get librarySortTitle;

  /// Music library sort option
  ///
  /// In en, this message translates to:
  /// **'Artist'**
  String get librarySortArtist;

  /// Music library sort option
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get librarySortYear;

  /// Music library sort option: newest files first
  ///
  /// In en, this message translates to:
  /// **'Recently added'**
  String get librarySortRecentlyAdded;

  /// Music library sort option for artists
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get librarySortName;

  /// Music library sort option for artists
  ///
  /// In en, this message translates to:
  /// **'Number of tracks'**
  String get librarySortTrackCount;

  /// Music library sort option: track duration
  ///
  /// In en, this message translates to:
  /// **'Length'**
  String get librarySortLength;

  /// Music library sort option that reverses the current order
  ///
  /// In en, this message translates to:
  /// **'Reverse order'**
  String get librarySortReverse;

  /// File manager toolbar action that turns music mode on or off for this location
  ///
  /// In en, this message translates to:
  /// **'Music mode'**
  String get musicModeAction;

  /// Music mode menu item that changes which folders are included
  ///
  /// In en, this message translates to:
  /// **'Music folders'**
  String get musicModeMenuFolders;

  /// Music mode menu item that turns the mode off
  ///
  /// In en, this message translates to:
  /// **'Turn off music mode'**
  String get musicModeMenuTurnOff;

  /// Music mode note: the index is stored in the vault itself
  ///
  /// In en, this message translates to:
  /// **'Index saved inside this vault'**
  String get libraryStorageInVault;

  /// Music mode note: the index is stored encrypted in app storage
  ///
  /// In en, this message translates to:
  /// **'Index saved encrypted on this device'**
  String get libraryStorageThisDevice;

  /// Message in the music mode folders sheet
  ///
  /// In en, this message translates to:
  /// **'Choose what music mode should include.'**
  String get musicScopeMessage;

  /// Option: index the whole location
  ///
  /// In en, this message translates to:
  /// **'Everything in this location'**
  String get musicScopeAll;

  /// Hint under the whole-location option
  ///
  /// In en, this message translates to:
  /// **'Looks through every folder. Slower on large locations.'**
  String get musicScopeAllHint;

  /// Option: index only chosen folders
  ///
  /// In en, this message translates to:
  /// **'Only some folders'**
  String get musicScopeChoose;

  /// Button that opens the folder picker
  ///
  /// In en, this message translates to:
  /// **'Add a folder'**
  String get musicScopeAddFolder;

  /// Shown when only-some-folders is selected but none are chosen
  ///
  /// In en, this message translates to:
  /// **'No folders chosen yet'**
  String get musicScopeNoFolders;

  /// Button that turns music mode on with the chosen folders
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get musicScopeStart;

  /// Button that adds the folder being viewed
  ///
  /// In en, this message translates to:
  /// **'Add this folder'**
  String get musicScopePickerAdd;

  /// Folder picker empty state
  ///
  /// In en, this message translates to:
  /// **'No subfolders here'**
  String get musicScopePickerEmpty;

  /// Folder picker name for the root of a location
  ///
  /// In en, this message translates to:
  /// **'Top level'**
  String get musicScopePickerRoot;

  /// Tooltip of the button that removes a chosen folder
  ///
  /// In en, this message translates to:
  /// **'Remove folder'**
  String get musicScopeRemoveFolder;

  /// Number of artists
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 artist} other{{count} artists}}'**
  String libraryArtistCount(num count);

  /// Number of genres
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 genre} other{{count} genres}}'**
  String libraryGenreCount(num count);

  /// Shown when a mixed list is played: only the tracks in one location can play together
  ///
  /// In en, this message translates to:
  /// **'Playing {count, plural, =1{1 track} other{{count} tracks}} from {source}. The rest are in other locations.'**
  String musicPlayPartialNote(num count, String source);

  /// Menu item that picks an image from the location's files as an album or artist cover
  ///
  /// In en, this message translates to:
  /// **'Choose a cover image'**
  String get musicCoverChoose;

  /// Menu item that removes a cover chosen by hand
  ///
  /// In en, this message translates to:
  /// **'Remove custom cover'**
  String get musicCoverRemove;

  /// Snackbar when the chosen image could not be read or decoded
  ///
  /// In en, this message translates to:
  /// **'That image could not be used as a cover'**
  String get musicCoverFailed;

  /// Tooltip of the mini player previous-track button
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get musicMiniPrevious;

  /// Tooltip of the mini player next-track button
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get musicMiniNext;

  /// Tooltip of the mini player play button
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get musicMiniPlay;

  /// Tooltip of the mini player pause button
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get musicMiniPause;

  /// Tooltip of the mini player button that stops the music
  ///
  /// In en, this message translates to:
  /// **'Stop playback'**
  String get musicMiniStop;

  /// Storage space summary shown on mounted container card
  ///
  /// In en, this message translates to:
  /// **'{free} free / {total}'**
  String containerSpaceSummary(String free, String total);

  /// Fallback summary shown on mounted container card when total space is unknown
  ///
  /// In en, this message translates to:
  /// **'Vol {volId} · Mounted'**
  String volMountedSummary(int volId);

  /// Helper text showing detected USB drive usable capacity
  ///
  /// In en, this message translates to:
  /// **'Drive usable capacity: {mb} MB. Must not exceed this.'**
  String driveUsableCapacity(int mb);

  /// Container unlock method label
  ///
  /// In en, this message translates to:
  /// **'Manual Password'**
  String get unlockMethodManualPassword;

  /// Container unlock method label
  ///
  /// In en, this message translates to:
  /// **'Remember Password'**
  String get unlockMethodRememberPassword;

  /// Container unlock method label
  ///
  /// In en, this message translates to:
  /// **'Biometric Unlock'**
  String get unlockMethodBiometrics;

  /// Container unlock method label
  ///
  /// In en, this message translates to:
  /// **'Pattern Unlock'**
  String get unlockMethodPattern;

  /// Container unlock method label
  ///
  /// In en, this message translates to:
  /// **'PIN Unlock'**
  String get unlockMethodPin;

  /// Subtitle explaining manual password unlock method
  ///
  /// In en, this message translates to:
  /// **'Type the password every time'**
  String get unlockMethodSubtitlePassword;

  /// Subtitle explaining stored password unlock method
  ///
  /// In en, this message translates to:
  /// **'Stored securely in Android Keystore'**
  String get unlockMethodSubtitleRememberPassword;

  /// Subtitle explaining biometric unlock method
  ///
  /// In en, this message translates to:
  /// **'Use fingerprint or face to unlock'**
  String get unlockMethodSubtitleBiometrics;

  /// Subtitle explaining pattern unlock method
  ///
  /// In en, this message translates to:
  /// **'Draw a pattern to unlock'**
  String get unlockMethodSubtitlePattern;

  /// Subtitle explaining PIN unlock method
  ///
  /// In en, this message translates to:
  /// **'Enter a PIN to unlock'**
  String get unlockMethodSubtitlePin;

  /// Error description when video player initialization fails
  ///
  /// In en, this message translates to:
  /// **'Video decoder unavailable — hardware codec contention'**
  String get videoDecoderUnavailableError;

  /// Fallback error description for video playback failure
  ///
  /// In en, this message translates to:
  /// **'Media stream initialization failed'**
  String get mediaStreamInitFailedError;

  /// Error message when an AVIF image is corrupt or invalid
  ///
  /// In en, this message translates to:
  /// **'Invalid AVIF image'**
  String get invalidAvifImage;

  /// Verb: Import
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get verbImport;

  /// Past-tense verb: Imported
  ///
  /// In en, this message translates to:
  /// **'Imported'**
  String get verbImported;

  /// Past-tense verb: Exported
  ///
  /// In en, this message translates to:
  /// **'Exported'**
  String get verbExported;

  /// Past-tense verb: Moved
  ///
  /// In en, this message translates to:
  /// **'Moved'**
  String get verbMoved;

  /// Past-tense verb: Copied
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get verbCopied;

  /// Past-tense verb: Deleted
  ///
  /// In en, this message translates to:
  /// **'Deleted'**
  String get verbDeleted;

  /// Present-continuous verb: Importing
  ///
  /// In en, this message translates to:
  /// **'Importing'**
  String get verbImporting;

  /// Present-continuous verb: Exporting
  ///
  /// In en, this message translates to:
  /// **'Exporting'**
  String get verbExporting;

  /// Present-continuous verb: Moving
  ///
  /// In en, this message translates to:
  /// **'Moving'**
  String get verbMoving;

  /// Present-continuous verb: Copying
  ///
  /// In en, this message translates to:
  /// **'Copying'**
  String get verbCopying;

  /// Present-continuous verb: Deleting
  ///
  /// In en, this message translates to:
  /// **'Deleting'**
  String get verbDeleting;

  /// Pluralized count of items in a file operation
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}}'**
  String fileOpItemsCount(num count);

  /// Completion summary count of items processed
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item {verb}} other{{count} items {verb}}}'**
  String fileOpSummaryCount(num count, String verb);

  /// Completion summary count of skipped items
  ///
  /// In en, this message translates to:
  /// **'{count} skipped'**
  String fileOpSummarySkipped(num count);

  /// Completion summary count of failed items
  ///
  /// In en, this message translates to:
  /// **'{count} failed'**
  String fileOpSummaryFailed(num count);

  /// Status label for cancelled operations
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get statusCancelled;

  /// Status label for failed operations
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get statusFailed;

  /// Status label for completed operations
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get statusCompleted;

  /// Status message while checking available space before a file operation
  ///
  /// In en, this message translates to:
  /// **'Checking available space…'**
  String get fileOpCheckingSpace;

  /// Status message while resolving file name conflicts before a file operation
  ///
  /// In en, this message translates to:
  /// **'Resolving conflicts…'**
  String get fileOpResolvingConflicts;

  /// Error message when storage space is insufficient for a file operation
  ///
  /// In en, this message translates to:
  /// **'Not enough space — need {required}, only {free} free'**
  String fileOpNotEnoughSpace(String required, String free);

  /// Error message when moving a file fails
  ///
  /// In en, this message translates to:
  /// **'Move failed'**
  String get fileOpMoveFailed;

  /// Error message when copying a file fails
  ///
  /// In en, this message translates to:
  /// **'Copy failed'**
  String get fileOpCopyFailed;

  /// Error message when deleting a file or folder fails
  ///
  /// In en, this message translates to:
  /// **'Delete failed'**
  String get fileOpDeleteFailed;

  /// Error message when disk becomes full
  ///
  /// In en, this message translates to:
  /// **'Disk full'**
  String get fileOpDiskFull;

  /// Status message while importing
  ///
  /// In en, this message translates to:
  /// **'Importing…'**
  String get fileOpImporting;

  /// Status message while exporting
  ///
  /// In en, this message translates to:
  /// **'Exporting…'**
  String get fileOpExporting;

  /// Status message while importing a specific item
  ///
  /// In en, this message translates to:
  /// **'Importing {name}…'**
  String fileOpImportingName(String name);

  /// Status message while exporting a specific item
  ///
  /// In en, this message translates to:
  /// **'Exporting {name}…'**
  String fileOpExportingName(String name);

  /// Status message while moving a specific item
  ///
  /// In en, this message translates to:
  /// **'Moving {name}…'**
  String fileOpMovingName(String name);

  /// Status message while copying a specific item
  ///
  /// In en, this message translates to:
  /// **'Copying {name}…'**
  String fileOpCopyingName(String name);

  /// Status message while a delete operation is starting, before the first item has been processed
  ///
  /// In en, this message translates to:
  /// **'Deleting…'**
  String get fileOpDeleting;

  /// Status message showing the specific file or folder currently being removed during a delete operation
  ///
  /// In en, this message translates to:
  /// **'Deleting {name}…'**
  String fileOpDeletingName(String name);

  /// Live running count of files/folders removed so far, shown while a delete operation is in progress — especially useful for slow backends (e.g. cryFS) where the operation can otherwise look stalled
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item removed} other{{count} items removed}}'**
  String fileOpDeletedSoFar(num count);

  /// Hint text for searching recursively across subfolders
  ///
  /// In en, this message translates to:
  /// **'Search all subfolders…'**
  String get searchInSubfoldersHint;

  /// Tooltip when recursive subfolder search is active
  ///
  /// In en, this message translates to:
  /// **'Searching subfolders — tap for current folder only'**
  String get deepSearchEnabledTooltip;

  /// Tooltip when local folder search is active
  ///
  /// In en, this message translates to:
  /// **'Searching current folder — tap to search subfolders'**
  String get deepSearchDisabledTooltip;

  /// Label for filter toolbar action
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get filterAction;

  /// No description provided for @bookmarkAction.
  ///
  /// In en, this message translates to:
  /// **'Bookmark'**
  String get bookmarkAction;

  /// No description provided for @unbookmarkAction.
  ///
  /// In en, this message translates to:
  /// **'Unbookmark'**
  String get unbookmarkAction;

  /// No description provided for @bookmarkSelectedAction.
  ///
  /// In en, this message translates to:
  /// **'Bookmark selected'**
  String get bookmarkSelectedAction;

  /// No description provided for @unbookmarkSelectedAction.
  ///
  /// In en, this message translates to:
  /// **'Unbookmark selected'**
  String get unbookmarkSelectedAction;

  /// Confirmation message showing how many items were bookmarked
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Bookmarked 1 item} other{Bookmarked {count} items}}'**
  String bookmarkedCount(num count);

  /// Confirmation message showing how many items were unbookmarked
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Unbookmarked 1 item} other{Unbookmarked {count} items}}'**
  String unbookmarkedCount(num count);

  /// Label for the setting that shows the bookmark bar
  ///
  /// In en, this message translates to:
  /// **'Show Bookmark Bar'**
  String get showBookmarkBarLabel;

  /// Description for the setting that shows the bookmark bar
  ///
  /// In en, this message translates to:
  /// **'Display bookmarked items in a bookmark bar or sidebar'**
  String get showBookmarkBarDesc;

  /// Heading of the bookmark bar section
  ///
  /// In en, this message translates to:
  /// **'Bookmark Bar'**
  String get bookmarkBarSectionHeader;

  /// No description provided for @noBookmarksYet.
  ///
  /// In en, this message translates to:
  /// **'No items bookmarked yet'**
  String get noBookmarksYet;

  /// No description provided for @reorderBookmarksTitle.
  ///
  /// In en, this message translates to:
  /// **'Rearrange Bookmarks'**
  String get reorderBookmarksTitle;

  /// Heading of the navigation drawer section that lists bookmarks of unlocked vaults
  ///
  /// In en, this message translates to:
  /// **'Bookmarks'**
  String get drawerBookmarksSectionTitle;

  /// Button label that opens an item
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get openAction;

  /// Shown when a bookmark is tapped but the file or folder it pointed to was renamed or deleted
  ///
  /// In en, this message translates to:
  /// **'The bookmarked item no longer exists'**
  String get bookmarkTargetMissing;

  /// Bottom navigation bar label for the Vaults dashboard tab
  ///
  /// In en, this message translates to:
  /// **'Vaults'**
  String get navBarVaultsLabel;

  /// Bottom navigation bar label for the Tools tab
  ///
  /// In en, this message translates to:
  /// **'Tools'**
  String get navBarToolsLabel;

  /// Hint text of the search field on the Tools screen
  ///
  /// In en, this message translates to:
  /// **'Search tools…'**
  String get toolsSearchHint;

  /// Section header on the Tools tab, above Split/Repair
  ///
  /// In en, this message translates to:
  /// **'Container Utilities'**
  String get toolsSectionContainerUtilities;

  /// Section header on the Tools tab, above Single-File Encrypt/Decrypt
  ///
  /// In en, this message translates to:
  /// **'File Cryptography'**
  String get toolsSectionFileCryptography;

  /// Section header on the Tools tab, above Storage Analyzer
  ///
  /// In en, this message translates to:
  /// **'Storage & Diagnostics'**
  String get toolsSectionStorageDiagnostics;

  /// Tool card title for the Container Splitter/Joiner
  ///
  /// In en, this message translates to:
  /// **'Split & Join'**
  String get toolContainerSplitterTitle;

  /// Tool card subtitle for the Container Splitter/Joiner
  ///
  /// In en, this message translates to:
  /// **'Split a container into chunks, or rejoin them'**
  String get toolContainerSplitterSubtitle;

  /// Tool card title for Container Check & Repair
  ///
  /// In en, this message translates to:
  /// **'Check & Repair'**
  String get toolContainerRepairTitle;

  /// Tool card subtitle for Container Check & Repair
  ///
  /// In en, this message translates to:
  /// **'Diagnose vault issues'**
  String get toolContainerRepairSubtitle;

  /// Tool card title for Single-File Encrypt/Decrypt
  ///
  /// In en, this message translates to:
  /// **'Encrypt / Decrypt Files'**
  String get toolSingleFileCryptoTitle;

  /// Tool card subtitle for Single-File Encrypt/Decrypt
  ///
  /// In en, this message translates to:
  /// **'Protect one or more files without a full container'**
  String get toolSingleFileCryptoSubtitle;

  /// Tool card title for the Storage Analyzer
  ///
  /// In en, this message translates to:
  /// **'Storage Analyzer'**
  String get toolStorageAnalyzerTitle;

  /// Tool card subtitle for the Storage Analyzer
  ///
  /// In en, this message translates to:
  /// **'See what\'s taking up space in Local Storage or a mounted vault'**
  String get toolStorageAnalyzerSubtitle;

  /// Tool card title for Duplicate File Finder
  ///
  /// In en, this message translates to:
  /// **'Duplicate File Finder'**
  String get toolDuplicateFinderTitle;

  /// Tool card subtitle for Duplicate File Finder
  ///
  /// In en, this message translates to:
  /// **'Find & remove byte-identical duplicate files'**
  String get toolDuplicateFinderSubtitle;

  /// Tool card title for the File Checksum & Hash Verifier
  ///
  /// In en, this message translates to:
  /// **'File Checksum & Hash Verifier'**
  String get toolHashVerifierTitle;

  /// Tool card subtitle for the File Checksum & Hash Verifier
  ///
  /// In en, this message translates to:
  /// **'Verify large files weren\'t corrupted using MD5/SHA checksums'**
  String get toolHashVerifierSubtitle;

  /// Segmented-button label for the Hash Verifier's compute-a-hash mode
  ///
  /// In en, this message translates to:
  /// **'Compute'**
  String get hashVerifierModeCompute;

  /// Segmented-button label for the Hash Verifier's verify-against-manifest mode
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get hashVerifierModeVerify;

  /// Bottom sheet title when picking device vs. vault as a file source in the Hash Verifier
  ///
  /// In en, this message translates to:
  /// **'Select File Source'**
  String get hashVerifierSelectSourceTitle;

  /// Label above the hash-algorithm selector chips on the Hash Verifier's Compute tab
  ///
  /// In en, this message translates to:
  /// **'Algorithms'**
  String get hashVerifierAlgorithmsLabel;

  /// Error shown when Compute is pressed with no algorithm chip selected
  ///
  /// In en, this message translates to:
  /// **'Select at least one algorithm'**
  String get hashVerifierNoAlgorithmSelected;

  /// Label above the file list on the Hash Verifier's Compute tab
  ///
  /// In en, this message translates to:
  /// **'Files to Hash'**
  String get hashVerifierFilesLabel;

  /// Primary button on the Hash Verifier's Compute tab
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Compute Hash} other{Compute {count} Hashes}}'**
  String hashVerifierComputeButton(num count);

  /// Progress readout while a multi-file Compute run is in flight
  ///
  /// In en, this message translates to:
  /// **'File {current} of {total}'**
  String hashVerifierBatchProgressLabel(Object current, Object total);

  /// Shown after the user cancels an in-flight hash computation or verification run
  ///
  /// In en, this message translates to:
  /// **'Cancelled.'**
  String get hashVerifierCancelledMessage;

  /// Error banner shown when one or more files failed to hash during a Compute run
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 file failed to hash} other{{count} files failed to hash}}'**
  String hashVerifierComputeErrorsMessage(num count);

  /// Snackbar shown after copying a hex digest to the clipboard
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get hashVerifierCopiedMessage;

  /// Button to write computed hashes out as a checksum manifest file
  ///
  /// In en, this message translates to:
  /// **'Export as Manifest'**
  String get hashVerifierExportManifestButton;

  /// Label next to the algorithm dropdown used when exporting a checksum manifest
  ///
  /// In en, this message translates to:
  /// **'Manifest algorithm'**
  String get hashVerifierExportAlgorithmLabel;

  /// Snackbar shown after a checksum manifest is exported
  ///
  /// In en, this message translates to:
  /// **'Saved to {path}'**
  String hashVerifierExportSuccessMessage(Object path);

  /// Snackbar shown when exporting a checksum manifest fails
  ///
  /// In en, this message translates to:
  /// **'Export failed: {error}'**
  String hashVerifierExportFailedMessage(Object error);

  /// Button to pick a checksum manifest file on the Hash Verifier's Verify tab
  ///
  /// In en, this message translates to:
  /// **'Load Manifest'**
  String get hashVerifierLoadManifestButton;

  /// Button to swap out the currently-loaded checksum manifest for a different one
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get hashVerifierChangeManifestButton;

  /// Label above the loaded manifest's filename on the Verify tab
  ///
  /// In en, this message translates to:
  /// **'Manifest File'**
  String get hashVerifierManifestLabel;

  /// Entry-count readout under the loaded manifest's filename
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No entries} =1{1 entry} other{{count} entries}}'**
  String hashVerifierManifestEntryCount(num count);

  /// Button that auto-adds every file in the vault folder containing the loaded manifest as verify candidates
  ///
  /// In en, this message translates to:
  /// **'Add All Files From This Folder'**
  String get hashVerifierAutoAddFolderButton;

  /// Button to manually add candidate files to match against manifest entries
  ///
  /// In en, this message translates to:
  /// **'Add Files to Verify'**
  String get hashVerifierAddFilesToVerifyButton;

  /// Primary button on the Hash Verifier's Verify tab
  ///
  /// In en, this message translates to:
  /// **'Verify All'**
  String get hashVerifierVerifyAllButton;

  /// Progress readout while a multi-file Verify run is in flight
  ///
  /// In en, this message translates to:
  /// **'Verifying file {current} of {total}'**
  String hashVerifierVerifyProgressLabel(Object current, Object total);

  /// Summary banner above the Verify tab's results list
  ///
  /// In en, this message translates to:
  /// **'{ok} matched, {mismatch} mismatched, {missing} missing'**
  String hashVerifierSummaryMessage(Object ok, Object mismatch, Object missing);

  /// Status label for a verify row whose computed hash matches the manifest
  ///
  /// In en, this message translates to:
  /// **'Match'**
  String get hashVerifierStatusMatch;

  /// Status label for a verify row whose computed hash doesn't match the manifest
  ///
  /// In en, this message translates to:
  /// **'Mismatch'**
  String get hashVerifierStatusMismatch;

  /// Status label for a manifest entry with no matching candidate file added yet
  ///
  /// In en, this message translates to:
  /// **'File not added'**
  String get hashVerifierStatusMissing;

  /// Status label for a matched verify row that hasn't been hashed yet
  ///
  /// In en, this message translates to:
  /// **'Not yet verified'**
  String get hashVerifierStatusPending;

  /// Label before the manifest's expected hex digest on a mismatched verify row
  ///
  /// In en, this message translates to:
  /// **'Expected'**
  String get hashVerifierExpectedLabel;

  /// Label before the freshly-computed hex digest on a mismatched verify row
  ///
  /// In en, this message translates to:
  /// **'Actual'**
  String get hashVerifierActualLabel;

  /// Note listing candidate files that were added but aren't referenced by any manifest entry
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 extra file not listed in the manifest} other{{count} extra files not listed in the manifest}}'**
  String hashVerifierExtraFilesLabel(num count);

  /// Placeholder banner on the Verify tab before any manifest has been loaded
  ///
  /// In en, this message translates to:
  /// **'Load a manifest file to begin'**
  String get hashVerifierNoManifestLoadedMessage;

  /// Error shown when a loaded manifest file contains no recognizable checksum lines
  ///
  /// In en, this message translates to:
  /// **'No checksum entries found in this file'**
  String get hashVerifierManifestParseEmptyMessage;

  /// Error shown when reading the picked manifest file fails
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read manifest: {error}'**
  String hashVerifierLoadManifestFailedMessage(Object error);

  /// Snackbar shown after auto-adding every file from the manifest's vault folder
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No new files found} =1{Added 1 file from the vault folder} other{Added {count} files from the vault folder}}'**
  String hashVerifierAutoAddedCount(num count);

  /// Segmented-button label for the 'Check entire vault' tab
  ///
  /// In en, this message translates to:
  /// **'Vault'**
  String get hashVerifierModeVault;

  /// Label on the picker tile used to choose which mounted vault to check
  ///
  /// In en, this message translates to:
  /// **'Vault'**
  String get hashVerifierVaultPickerLabel;

  /// Placeholder shown on the Vault tab when there are no mounted vaults to check
  ///
  /// In en, this message translates to:
  /// **'No vaults are currently mounted'**
  String get hashVerifierVaultNoVaultsMessage;

  /// Button that starts scanning the selected vault
  ///
  /// In en, this message translates to:
  /// **'Check Entire Vault'**
  String get hashVerifierCheckEntireVaultButton;

  /// Status label shown while the vault scanner is discovering files
  ///
  /// In en, this message translates to:
  /// **'Scanning vault…'**
  String get hashVerifierVaultScanningLabel;

  /// Live count shown under the scanning progress indicator
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No files discovered yet} =1{1 file discovered} other{{count} files discovered}}'**
  String hashVerifierVaultFilesDiscoveredLabel(num count);

  /// Heading on the confirmation step shown after a vault scan completes
  ///
  /// In en, this message translates to:
  /// **'Check entire vault?'**
  String get hashVerifierVaultConfirmTitle;

  /// File count line on the vault confirmation step
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 file} other{{count} files}}'**
  String hashVerifierVaultConfirmFilesLabel(num count);

  /// Button on the vault confirmation step that begins hashing every discovered file
  ///
  /// In en, this message translates to:
  /// **'Start Check'**
  String get hashVerifierVaultStartButton;

  /// Progress label shown while hashing discovered vault files
  ///
  /// In en, this message translates to:
  /// **'Checking {current} / {total}'**
  String hashVerifierVaultHashingProgressLabel(Object current, Object total);

  /// Heading on the aggregate summary shown after a vault check finishes
  ///
  /// In en, this message translates to:
  /// **'Vault Check Complete'**
  String get hashVerifierVaultCompleteTitle;

  /// Total files checked line in the vault completion summary
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 file checked} other{{count} files checked}}'**
  String hashVerifierVaultCompleteFilesLabel(num count);

  /// Total bytes processed line in the vault completion summary
  ///
  /// In en, this message translates to:
  /// **'{size} processed'**
  String hashVerifierVaultCompleteBytesLabel(Object size);

  /// Successful-files line in the vault completion summary
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 successful} other{{count} successful}}'**
  String hashVerifierVaultCompleteSucceededLabel(num count);

  /// Failed-files line in the vault completion summary
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{0 failed} =1{1 failed} other{{count} failed}}'**
  String hashVerifierVaultCompleteFailedLabel(num count);

  /// Elapsed-time line in the vault completion summary
  ///
  /// In en, this message translates to:
  /// **'Elapsed: {time}'**
  String hashVerifierVaultElapsedLabel(Object time);

  /// Message shown when a vault scan or check is cancelled
  ///
  /// In en, this message translates to:
  /// **'Vault check cancelled.'**
  String get hashVerifierVaultCancelledMessage;

  /// Error banner shown when a vault operation fails at the operation level (not a single file)
  ///
  /// In en, this message translates to:
  /// **'Vault check failed: {error}'**
  String hashVerifierVaultFailedMessage(Object error);

  /// Button that resets the Vault tab after a check completes, to start another one
  ///
  /// In en, this message translates to:
  /// **'New Check'**
  String get hashVerifierVaultNewCheckButton;

  /// Title of the 'hash every file in a vault' option on the Vault tab's action chooser
  ///
  /// In en, this message translates to:
  /// **'Compute Entire Vault'**
  String get hashVerifierVaultActionComputeTitle;

  /// Title of the 'check every file in a vault against a manifest' option on the Vault tab's action chooser
  ///
  /// In en, this message translates to:
  /// **'Verify Entire Vault'**
  String get hashVerifierVaultActionVerifyTitle;

  /// Warning shown on Vault > Verify Entire Vault when the loaded manifest is an external/on-device file rather than a vault file
  ///
  /// In en, this message translates to:
  /// **'Verifying a whole vault needs a manifest from inside a vault.'**
  String get hashVerifierVaultVerifyRequiresVaultManifestMessage;

  /// Label for target vault selector in Duplicate File Finder
  ///
  /// In en, this message translates to:
  /// **'Target Vault'**
  String get duplicateFinderTargetLabel;

  /// Option for scanning all open vaults in Duplicate File Finder
  ///
  /// In en, this message translates to:
  /// **'All Open Vaults'**
  String get duplicateFinderTargetAllVaults;

  /// Button label to start duplicate scan
  ///
  /// In en, this message translates to:
  /// **'Start Scan'**
  String get duplicateFinderStartScan;

  /// Button label to cancel duplicate scan
  ///
  /// In en, this message translates to:
  /// **'Cancel Scan'**
  String get duplicateFinderCancelScan;

  /// Button label to rescan for duplicates
  ///
  /// In en, this message translates to:
  /// **'Rescan'**
  String get duplicateFinderRescan;

  /// Stage 1 scanning status
  ///
  /// In en, this message translates to:
  /// **'Stage 1: Indexing & size grouping...'**
  String get duplicateFinderScanningStage1;

  /// Stage 2 scanning status
  ///
  /// In en, this message translates to:
  /// **'Stage 2: Checking partial file headers...'**
  String get duplicateFinderScanningStage2;

  /// Stage 3 scanning status
  ///
  /// In en, this message translates to:
  /// **'Stage 3: Verifying full byte hashes...'**
  String get duplicateFinderScanningStage3;

  /// Title when no duplicate files are found
  ///
  /// In en, this message translates to:
  /// **'No Duplicate Files Found'**
  String get duplicateFinderNoDuplicatesTitle;

  /// Message when no duplicate files are found
  ///
  /// In en, this message translates to:
  /// **'No duplicates — all scanned files are unique.'**
  String get duplicateFinderNoDuplicatesMessage;

  /// Action to select redundant copies
  ///
  /// In en, this message translates to:
  /// **'Select Redundant'**
  String get duplicateFinderSelectRedundant;

  /// Action to select all files
  ///
  /// In en, this message translates to:
  /// **'Select All'**
  String get duplicateFinderSelectAll;

  /// Badge for original/keep copy
  ///
  /// In en, this message translates to:
  /// **'Original'**
  String get duplicateFinderOriginalLabel;

  /// Badge for redundant duplicate copy
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get duplicateFinderDuplicateLabel;

  /// Dialog title for deleting duplicates
  ///
  /// In en, this message translates to:
  /// **'Delete Duplicate Files?'**
  String get duplicateFinderConfirmDeleteTitle;

  /// Search field hint text in Duplicate Finder
  ///
  /// In en, this message translates to:
  /// **'Search duplicates by filename or path...'**
  String get duplicateFinderSearchHint;

  /// Shown when a Tools-tab action calls into a ContainerToolService method that still throws UnimplementedError
  ///
  /// In en, this message translates to:
  /// **'Not available yet — coming in a future update.'**
  String get toolNotImplementedYetMessage;

  /// Segmented button option: split mode
  ///
  /// In en, this message translates to:
  /// **'Split'**
  String get splitJoinModeSplit;

  /// Segmented button option: join mode
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get splitJoinModeJoin;

  /// Label for the container file being split
  ///
  /// In en, this message translates to:
  /// **'Source File'**
  String get splitSourceFileLabel;

  /// Label for the chunk-size preset selector
  ///
  /// In en, this message translates to:
  /// **'Chunk Size'**
  String get splitChunkSizeLabel;

  /// Text field label for a custom chunk size in megabytes
  ///
  /// In en, this message translates to:
  /// **'Custom size (MB)'**
  String get splitChunkSizeCustomLabel;

  /// Chunk size preset label: 4 MB
  ///
  /// In en, this message translates to:
  /// **'4 MB'**
  String get splitChunkSizeFourMb;

  /// Chunk size preset label: 8 MB
  ///
  /// In en, this message translates to:
  /// **'8 MB'**
  String get splitChunkSizeCloud8mb;

  /// Chunk size preset label: 32 MB
  ///
  /// In en, this message translates to:
  /// **'32 MB'**
  String get splitChunkSizeCloud32mb;

  /// Chunk size preset label: 100 MB
  ///
  /// In en, this message translates to:
  /// **'100 MB'**
  String get splitChunkSizeCloud;

  /// Chunk size preset label: 2 GB
  ///
  /// In en, this message translates to:
  /// **'2 GB'**
  String get splitChunkSizeFat32;

  /// Chunk size preset label: 4 GB
  ///
  /// In en, this message translates to:
  /// **'4 GB'**
  String get splitChunkSizeFourGb;

  /// Chunk size preset label: user-entered custom size
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get splitChunkSizeCustom;

  /// Primary action button label for the Split flow
  ///
  /// In en, this message translates to:
  /// **'Split Container'**
  String get splitContainerButton;

  /// Label for the first chunk file (e.g. .001) when joining
  ///
  /// In en, this message translates to:
  /// **'First Part'**
  String get joinFirstPartLabel;

  /// Text field label for the joined output file's name
  ///
  /// In en, this message translates to:
  /// **'Output File Name'**
  String get joinOutputFileNameLabel;

  /// Primary action button label for the Join flow
  ///
  /// In en, this message translates to:
  /// **'Join Files'**
  String get joinContainerButton;

  /// Generic button label to open a file picker
  ///
  /// In en, this message translates to:
  /// **'Choose File'**
  String get chooseFileButton;

  /// Generic button label to open a folder picker
  ///
  /// In en, this message translates to:
  /// **'Choose Folder'**
  String get chooseFolderButton;

  /// Placeholder shown before a file has been picked
  ///
  /// In en, this message translates to:
  /// **'No file selected'**
  String get noFileSelectedLabel;

  /// Placeholder shown before a destination folder has been picked
  ///
  /// In en, this message translates to:
  /// **'No folder selected'**
  String get noFolderSelectedLabel;

  /// Byte progress readout for split/join/encrypt/decrypt operations
  ///
  /// In en, this message translates to:
  /// **'{done} / {total}'**
  String splitJoinOperationProgress(String done, String total);

  /// Snackbar shown after a successful split
  ///
  /// In en, this message translates to:
  /// **'Container split successfully'**
  String get splitContainerSuccessMessage;

  /// Snackbar shown after a successful join
  ///
  /// In en, this message translates to:
  /// **'Files joined successfully'**
  String get joinContainerSuccessMessage;

  /// Segmented button option: encrypt mode
  ///
  /// In en, this message translates to:
  /// **'Encrypt'**
  String get cryptoDirectionEncrypt;

  /// Segmented button option: decrypt mode
  ///
  /// In en, this message translates to:
  /// **'Decrypt'**
  String get cryptoDirectionDecrypt;

  /// Label for the file(s) being encrypted/decrypted
  ///
  /// In en, this message translates to:
  /// **'Input Files'**
  String get singleFileCryptoInputFileLabel;

  /// Label for the standalone AEAD cipher selector
  ///
  /// In en, this message translates to:
  /// **'Cipher'**
  String get singleFileCryptoCipherLabel;

  /// Switch label to delete the plaintext source(s) after encrypting
  ///
  /// In en, this message translates to:
  /// **'Delete original files after encryption'**
  String get singleFileCryptoDeleteOriginalLabel;

  /// Note shown in place of the keyfile picker when an age format is chosen
  ///
  /// In en, this message translates to:
  /// **'age files are protected by a passphrase only. Keyfiles can’t be used.'**
  String get agePassphraseOnly;

  /// Error when an age file to decrypt uses a public-key recipient
  ///
  /// In en, this message translates to:
  /// **'This age file is encrypted to a public key, not a passphrase, so it can’t be opened here.'**
  String get ageNotPassphraseError;

  /// Error when an age file to decrypt has a scrypt work factor above the supported maximum
  ///
  /// In en, this message translates to:
  /// **'This age file’s password work factor is higher than this app supports.'**
  String get ageWorkFactorError;

  /// Button that shows an age-encrypted file as a QR code
  ///
  /// In en, this message translates to:
  /// **'Paper backup (QR / PDF)'**
  String get qrBackupButton;

  /// Title of the dialog showing the QR code
  ///
  /// In en, this message translates to:
  /// **'Paper backup'**
  String get qrBackupTitle;

  /// Explanation under the QR code
  ///
  /// In en, this message translates to:
  /// **'This code holds the encrypted file, not the passphrase. Save or print it, and keep the passphrase somewhere else.'**
  String get qrBackupHint;

  /// Error when a QR code could not be made
  ///
  /// In en, this message translates to:
  /// **'Couldn’t make a QR code. A code holds about 1.9 KiB at most, so the file may be too large.'**
  String get qrBackupFailedError;

  /// Error when a scanned QR code is not an age file
  ///
  /// In en, this message translates to:
  /// **'That QR code doesn’t hold an age file.'**
  String get qrNotAgeError;

  /// Button that opens a text box for text to encrypt
  ///
  /// In en, this message translates to:
  /// **'Add Text'**
  String get cryptoAddTextButton;

  /// Button that opens a text box for pasting encrypted text to decrypt
  ///
  /// In en, this message translates to:
  /// **'Paste Text'**
  String get cryptoPasteTextButton;

  /// Heading of the text box for text to encrypt
  ///
  /// In en, this message translates to:
  /// **'Text to encrypt'**
  String get cryptoTextFieldLabel;

  /// Heading of the text box for pasted encrypted text
  ///
  /// In en, this message translates to:
  /// **'Encrypted text'**
  String get cryptoPasteFieldLabel;

  /// Label of the file name field for typed text
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get cryptoTextNameLabel;

  /// Button that closes the text box and discards its text
  ///
  /// In en, this message translates to:
  /// **'Remove text'**
  String get cryptoRemoveTextTooltip;

  /// Note under the text box for text to encrypt
  ///
  /// In en, this message translates to:
  /// **'Kept in memory. Only the encrypted result is saved.'**
  String get cryptoTextMemoryNote;

  /// Count readout when typed text is among the inputs
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item selected} other{{count} items selected}}'**
  String cryptoItemsSelectedCount(num count);

  /// Primary button when only typed text will be encrypted
  ///
  /// In en, this message translates to:
  /// **'Encrypt Text'**
  String get cryptoEncryptTextButton;

  /// Primary button when only pasted text will be decrypted
  ///
  /// In en, this message translates to:
  /// **'Decrypt Text'**
  String get cryptoDecryptTextButton;

  /// Primary button when encrypting typed text together with files
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Encrypt 1 Item} other{Encrypt {count} Items}}'**
  String cryptoEncryptItemsButton(num count);

  /// Primary button when decrypting pasted text together with files
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Decrypt 1 Item} other{Decrypt {count} Items}}'**
  String cryptoDecryptItemsButton(num count);

  /// Switch to show the decrypted content instead of saving it
  ///
  /// In en, this message translates to:
  /// **'Show on screen, don’t save'**
  String get cryptoShowOnScreenLabel;

  /// Primary button when the result will be shown on screen
  ///
  /// In en, this message translates to:
  /// **'Decrypt and Show'**
  String get cryptoDecryptAndShowButton;

  /// Error when the text box is empty and there are no files
  ///
  /// In en, this message translates to:
  /// **'Type or paste some text first.'**
  String get cryptoEmptyTextError;

  /// Error when pasted text holds no complete armored age block
  ///
  /// In en, this message translates to:
  /// **'That isn’t a whole age text block. Include both the BEGIN and END lines.'**
  String get cryptoNotArmoredError;

  /// Error when the decrypted content is too large to show
  ///
  /// In en, this message translates to:
  /// **'Too large to show on screen. Turn off “Show on screen” to save it as a file.'**
  String get cryptoViewTooLargeError;

  /// Confirmation after copying to the clipboard
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get cryptoCopiedMessage;

  /// Size of typed text against the paper backup limit, when it fits
  ///
  /// In en, this message translates to:
  /// **'{size} of {max} bytes: fits a paper backup'**
  String cryptoPaperSizeFits(Object size, Object max);

  /// Size of typed text against the paper backup limit, when too long
  ///
  /// In en, this message translates to:
  /// **'{size} of {max} bytes: too long for a paper backup'**
  String cryptoPaperSizeOver(Object size, Object max);

  /// What a file in the app own format can be opened with
  ///
  /// In en, this message translates to:
  /// **'Opens in VaultExplorer only. Keyfiles can be used.'**
  String get cryptoCipherNoteVxenc;

  /// What an AES Crypt file can be opened with
  ///
  /// In en, this message translates to:
  /// **'AES Crypt format (.aes). Other AES Crypt apps can open it if you use no keyfiles.'**
  String get cryptoCipherNoteAesCrypt;

  /// What an age file can be opened with
  ///
  /// In en, this message translates to:
  /// **'Standard age format: also opens with age, rage and other age tools. Can be printed as a paper backup.'**
  String get cryptoCipherNoteAge;

  /// Label of the printed title field
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get paperBackupTitleLabel;

  /// Label of the printed notes field
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get paperBackupNotesLabel;

  /// Warning that the title and notes are not encrypted
  ///
  /// In en, this message translates to:
  /// **'Title and notes are printed unencrypted. Don’t put the secret or the passphrase there.'**
  String get paperBackupClearTextWarning;

  /// Printed heading when typed text has no name
  ///
  /// In en, this message translates to:
  /// **'Encrypted text backup'**
  String get paperBackupDefaultTitle;

  /// Button that copies the armored encrypted text
  ///
  /// In en, this message translates to:
  /// **'Copy Text'**
  String get paperBackupCopyText;

  /// Button that saves the QR code as a PNG
  ///
  /// In en, this message translates to:
  /// **'Save PNG'**
  String get paperBackupSaveImage;

  /// Button that saves the printable PDF
  ///
  /// In en, this message translates to:
  /// **'Save PDF'**
  String get paperBackupSavePdf;

  /// Confirmation after saving the PDF
  ///
  /// In en, this message translates to:
  /// **'PDF saved'**
  String get paperBackupPdfSaved;

  /// Recovery instructions printed on the PDF; keep the command as is
  ///
  /// In en, this message translates to:
  /// **'To recover: scan the code with VaultExplorer (Decrypt, then Scan QR code), or type the block below into a text file exactly as printed. Open it with your passphrase in VaultExplorer, or with the age tool: age -d backup.age'**
  String get paperBackupInstructions;

  /// Primary action button label when encrypting, given how many files are queued
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Encrypt File} other{Encrypt {count} Files}}'**
  String singleFileCryptoEncryptButton(num count);

  /// Primary action button label when decrypting, given how many files are queued
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Decrypt File} other{Decrypt {count} Files}}'**
  String singleFileCryptoDecryptButton(num count);

  /// Snackbar shown after a fully successful encrypt/decrypt run
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Done} other{Done — {count} files processed}}'**
  String singleFileCryptoSuccessMessage(num count);

  /// Snackbar shown when a batch encrypt/decrypt run finishes with some files failing
  ///
  /// In en, this message translates to:
  /// **'{succeeded} of {total} files processed — {failed} failed'**
  String singleFileCryptoPartialFailureMessage(
    Object succeeded,
    Object total,
    Object failed,
  );

  /// Button to open the multi-select file picker, adding to the current batch
  ///
  /// In en, this message translates to:
  /// **'Add Files'**
  String get singleFileCryptoAddFilesButton;

  /// Button to clear every file currently queued for encrypt/decrypt
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get singleFileCryptoClearFilesButton;

  /// Count readout under the input-files picker row
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No files selected} =1{1 file selected} other{{count} files selected}}'**
  String singleFileCryptoFilesQueuedCount(num count);

  /// Progress readout while a batch encrypt/decrypt run is in flight
  ///
  /// In en, this message translates to:
  /// **'File {current} of {total}'**
  String singleFileCryptoBatchProgressLabel(Object current, Object total);

  /// Step title: pick an unmounted file or mounted volume to repair
  ///
  /// In en, this message translates to:
  /// **'Choose a Target'**
  String get repairTargetStepTitle;

  /// Repair wizard option: pick a container file that isn't currently mounted
  ///
  /// In en, this message translates to:
  /// **'Unmounted File'**
  String get repairTargetUnmountedFileOption;

  /// Subtitle for the unmounted-file repair target option
  ///
  /// In en, this message translates to:
  /// **'Restore a backup header on a container you haven\'t opened'**
  String get repairTargetUnmountedFileSubtitle;

  /// Subtitle shown above the list of currently mounted volumes in the repair wizard
  ///
  /// In en, this message translates to:
  /// **'Run a filesystem check on an already-open vault'**
  String get repairTargetMountedVolumeSubtitle;

  /// Empty state when no mounted volume is available to repair
  ///
  /// In en, this message translates to:
  /// **'No vaults are currently mounted'**
  String get repairNoMountedVolumes;

  /// Button label to start the repair wizard's diagnostic step
  ///
  /// In en, this message translates to:
  /// **'Run Diagnostic Scan'**
  String get repairScanButton;

  /// Repair diagnosis result: everything looks fine
  ///
  /// In en, this message translates to:
  /// **'No issues found'**
  String get repairDiagnosisHealthy;

  /// Repair diagnosis result: container header signature/backup mismatch
  ///
  /// In en, this message translates to:
  /// **'Header Corrupted'**
  String get repairDiagnosisHeaderCorrupted;

  /// Repair diagnosis result: filesystem wasn't cleanly unmounted
  ///
  /// In en, this message translates to:
  /// **'Filesystem Dirty / Unclean Unmount'**
  String get repairDiagnosisFilesystemDirty;

  /// Action button for a header-corrupted diagnosis
  ///
  /// In en, this message translates to:
  /// **'Restore Backup Header'**
  String get repairRestoreBackupHeaderButton;

  /// Action button for a filesystem-dirty diagnosis
  ///
  /// In en, this message translates to:
  /// **'Run Filesystem Check & Fix'**
  String get repairRunFilesystemCheckButton;

  /// Shown after a repair action reports success
  ///
  /// In en, this message translates to:
  /// **'Repair completed successfully'**
  String get repairActionSucceededMessage;

  /// Shown after a repair action reports failure
  ///
  /// In en, this message translates to:
  /// **'Repair action did not succeed'**
  String get repairActionFailedMessage;

  /// Label for the mounted-volume picker in Storage Analyzer
  ///
  /// In en, this message translates to:
  /// **'Volume'**
  String get storageAnalyzerTargetLabel;

  /// Empty state title when no volumes are mounted
  ///
  /// In en, this message translates to:
  /// **'Nothing to Analyze'**
  String get storageAnalyzerNoTargetsTitle;

  /// Empty state message when no volumes are mounted
  ///
  /// In en, this message translates to:
  /// **'Open Local Storage or mount a vault first.'**
  String get storageAnalyzerNoTargetsMessage;

  /// Capacity gauge caption
  ///
  /// In en, this message translates to:
  /// **'{used} of {total} used'**
  String storageAnalyzerUsedOfTotal(String used, String total);

  /// Section header for the file-type breakdown bar
  ///
  /// In en, this message translates to:
  /// **'By File Type'**
  String get storageAnalyzerBreakdownHeader;

  /// Shown while the recursive directory walk is in progress
  ///
  /// In en, this message translates to:
  /// **'Scanning volume…'**
  String get storageAnalyzerScanningMessage;

  /// Notice shown when the directory walk hit its entry cap
  ///
  /// In en, this message translates to:
  /// **'Scan stopped after {count} files — results may be incomplete.'**
  String storageAnalyzerScanTruncatedNotice(String count);

  /// Shown when a mounted volume's directory walk found no files
  ///
  /// In en, this message translates to:
  /// **'No files found'**
  String get storageAnalyzerNoFilesFound;

  /// Storage Analyzer file-type category
  ///
  /// In en, this message translates to:
  /// **'Images'**
  String get storageCategoryImages;

  /// Storage Analyzer file-type category
  ///
  /// In en, this message translates to:
  /// **'Videos'**
  String get storageCategoryVideos;

  /// Storage Analyzer file-type category
  ///
  /// In en, this message translates to:
  /// **'Audio'**
  String get storageCategoryAudio;

  /// Storage Analyzer file-type category
  ///
  /// In en, this message translates to:
  /// **'Archives'**
  String get storageCategoryArchives;

  /// Storage Analyzer tab: treemap of the current folder
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get storageAnalyzerTabMap;

  /// Storage Analyzer tab: sortable list of the current folder
  ///
  /// In en, this message translates to:
  /// **'Folders'**
  String get storageAnalyzerTabFolders;

  /// Storage Analyzer tab: usage grouped by file type
  ///
  /// In en, this message translates to:
  /// **'Types'**
  String get storageAnalyzerTabTypes;

  /// Storage Analyzer tab: suggestions for freeing space
  ///
  /// In en, this message translates to:
  /// **'Cleanup'**
  String get storageAnalyzerTabCleanup;

  /// Free space on the volume, shown beside the capacity gauge
  ///
  /// In en, this message translates to:
  /// **'{free} free'**
  String storageAnalyzerFreeSpace(String free);

  /// Number of files in a folder or selection
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 file} other{{count} files}}'**
  String storageAnalyzerFileCount(num count);

  /// Number of items in a cleanup suggestion
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}}'**
  String storageAnalyzerItemCount(num count);

  /// Total size of the files found, shown when the volume capacity is unknown
  ///
  /// In en, this message translates to:
  /// **'Vault content: {size}'**
  String storageAnalyzerContentSize(String size);

  /// Live tally while the volume is being scanned
  ///
  /// In en, this message translates to:
  /// **'{files} files · {size} so far'**
  String storageAnalyzerScanProgress(String files, String size);

  /// Banner shown when some folders could not be listed completely during a scan
  ///
  /// In en, this message translates to:
  /// **'Some folders couldn\'t be fully read, so totals may be too low.'**
  String get storageAnalyzerPartialNotice;

  /// Banner shown when the volume was modified elsewhere after the scan
  ///
  /// In en, this message translates to:
  /// **'This volume has changed since it was scanned.'**
  String get storageAnalyzerStaleNotice;

  /// Tooltip for the button that goes to the parent folder
  ///
  /// In en, this message translates to:
  /// **'Up one level'**
  String get storageAnalyzerUpOneLevel;

  /// Shown when the folder being viewed has no content
  ///
  /// In en, this message translates to:
  /// **'This folder is empty.'**
  String get storageAnalyzerEmptyFolder;

  /// Hint below the storage treemap
  ///
  /// In en, this message translates to:
  /// **'Tap a folder to open it. Press and hold to select.'**
  String get storageAnalyzerMapHint;

  /// Sort option: folders with the most files first
  ///
  /// In en, this message translates to:
  /// **'File count'**
  String get storageAnalyzerSortFiles;

  /// Button that clears the file-type filter
  ///
  /// In en, this message translates to:
  /// **'All types'**
  String get storageAnalyzerAllTypes;

  /// Header above the biggest files of one file type
  ///
  /// In en, this message translates to:
  /// **'Largest files · {type}'**
  String storageAnalyzerLargestOfType(String type);

  /// Section header for cleanup suggestions
  ///
  /// In en, this message translates to:
  /// **'Suggestions'**
  String get storageAnalyzerCleanupHeader;

  /// Cleanup suggestion title: the biggest files
  ///
  /// In en, this message translates to:
  /// **'Large files'**
  String get storageAnalyzerCleanupLarge;

  /// Cleanup suggestion title: files nobody has touched for a year
  ///
  /// In en, this message translates to:
  /// **'Not modified in over a year'**
  String get storageAnalyzerCleanupStale;

  /// Cleanup suggestion title: leftover download, backup and cache files
  ///
  /// In en, this message translates to:
  /// **'Temporary and junk files'**
  String get storageAnalyzerCleanupTemp;

  /// Cleanup suggestion title: folders with nothing in them
  ///
  /// In en, this message translates to:
  /// **'Empty folders'**
  String get storageAnalyzerCleanupEmpty;

  /// Button that opens a cleanup suggestion for review
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get storageAnalyzerCleanupReview;

  /// Shown when there are no cleanup suggestions
  ///
  /// In en, this message translates to:
  /// **'Nothing obvious to clean up. This volume looks tidy.'**
  String get storageAnalyzerCleanupNothing;

  /// Card title that opens a list of the largest files
  ///
  /// In en, this message translates to:
  /// **'Biggest files'**
  String get storageAnalyzerBiggestFiles;

  /// Card subtitle for the biggest-files list
  ///
  /// In en, this message translates to:
  /// **'Browse the largest files on this volume'**
  String get storageAnalyzerBiggestFilesSubtitle;

  /// Button that returns from a reviewed suggestion to the list of suggestions
  ///
  /// In en, this message translates to:
  /// **'All suggestions'**
  String get storageAnalyzerAllSuggestions;

  /// Selection bar: how many items are selected and how much space they use
  ///
  /// In en, this message translates to:
  /// **'{count} selected · {size}'**
  String storageAnalyzerSelectedSummary(int count, String size);

  /// Confirmation text for deleting files from the Storage Analyzer
  ///
  /// In en, this message translates to:
  /// **'Permanently deletes the selected items and frees {size}. Can\'t be undone.'**
  String storageAnalyzerDeleteFilesMessage(String size);

  /// Confirmation text for deleting a selection that includes folders
  ///
  /// In en, this message translates to:
  /// **'Permanently deletes the selected items ({files} files, including folder contents) and frees {size}. Can\'t be undone.'**
  String storageAnalyzerDeleteFoldersMessage(String files, String size);

  /// Snackbar after a successful delete from the Storage Analyzer
  ///
  /// In en, this message translates to:
  /// **'Freed {size}'**
  String storageAnalyzerDeleteDone(String size);

  /// Snackbar when only some of the selected items could be deleted
  ///
  /// In en, this message translates to:
  /// **'Deleted {deleted}, but {failed} couldn\'t be deleted. Freed {size}.'**
  String storageAnalyzerDeletePartial(
    String deleted,
    String failed,
    String size,
  );

  /// Snackbar when none of the selected items could be deleted
  ///
  /// In en, this message translates to:
  /// **'Nothing was deleted.'**
  String get storageAnalyzerDeleteNone;

  /// Snackbar when a delete from the Storage Analyzer failed unexpectedly
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t delete the selected items.'**
  String get storageAnalyzerDeleteError;

  /// Action: rescan only the folder being acted on
  ///
  /// In en, this message translates to:
  /// **'Rescan this folder'**
  String get storageAnalyzerRescanFolder;

  /// Action that starts selecting items in the Storage Analyzer
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get storageAnalyzerSelectAction;

  /// Action: tick every item in the folder being viewed
  ///
  /// In en, this message translates to:
  /// **'Select all in this folder'**
  String get storageAnalyzerSelectAllHere;

  /// Action: drill into a folder in the Storage Analyzer
  ///
  /// In en, this message translates to:
  /// **'Open folder'**
  String get storageAnalyzerOpenFolder;

  /// Title for Keyfile & Passphrase Generator tool
  ///
  /// In en, this message translates to:
  /// **'Keyfile & Passphrase Generator'**
  String get keyfilePassphraseGeneratorTitle;

  /// Subtitle for Keyfile & Passphrase Generator tool
  ///
  /// In en, this message translates to:
  /// **'Generate passwords, and keyfiles'**
  String get keyfilePassphraseGeneratorSubtitle;

  /// Tab title for Passphrase Generator
  ///
  /// In en, this message translates to:
  /// **'Passphrase'**
  String get tabPassphrase;

  /// Tab title for Keyfile Generator
  ///
  /// In en, this message translates to:
  /// **'Keyfile'**
  String get tabKeyfile;

  /// Generator mode for Diceware word-based passphrases
  ///
  /// In en, this message translates to:
  /// **'Diceware Passphrase'**
  String get modeDiceware;

  /// Generator mode for custom character passwords
  ///
  /// In en, this message translates to:
  /// **'Custom Password'**
  String get modeCustomPassword;

  /// Keyfile format option for binary random bytes
  ///
  /// In en, this message translates to:
  /// **'Binary Keyfile (.key)'**
  String get keyfileTypeBinary;

  /// Keyfile format option for high-entropy PNG image noise
  ///
  /// In en, this message translates to:
  /// **'Noise Image Keyfile (.png)'**
  String get keyfileTypeImage;

  /// Snackbar message when passphrase is copied
  ///
  /// In en, this message translates to:
  /// **'Passphrase copied to sensitive clipboard'**
  String get copyPassphraseSuccess;

  /// Snackbar message when keyfile fingerprint is copied
  ///
  /// In en, this message translates to:
  /// **'SHA-256 fingerprint copied to clipboard'**
  String get copyFingerprintSuccess;

  /// Button to save keyfile into a mounted vault
  ///
  /// In en, this message translates to:
  /// **'Save to Mounted Vault'**
  String get saveKeyfileToVault;

  /// Button to export keyfile to external device storage
  ///
  /// In en, this message translates to:
  /// **'Export to Device Storage'**
  String get exportKeyfileToStorage;

  /// Warning shown when trying to save a keyfile to a vault but none are mounted
  ///
  /// In en, this message translates to:
  /// **'No open vaults available. Please mount a vault first.'**
  String get keyfileNoOpenVaultsMessage;

  /// Bottom sheet title for choosing which mounted vault to save a keyfile into
  ///
  /// In en, this message translates to:
  /// **'Select Destination Vault'**
  String get keyfileSelectDestinationVaultTitle;

  /// Subtitle showing a mounted vault's volume id in the destination picker
  ///
  /// In en, this message translates to:
  /// **'Volume ID: {volId}'**
  String keyfileVolumeIdLabel(Object volId);

  /// Snackbar shown after a keyfile is exported to device storage
  ///
  /// In en, this message translates to:
  /// **'Keyfile exported to {path}'**
  String keyfileExportSuccessMessage(Object path);

  /// Snackbar shown after a keyfile is written into a mounted vault
  ///
  /// In en, this message translates to:
  /// **'Keyfile saved to {vaultName}: {path}'**
  String keyfileSavedToVaultMessage(Object vaultName, Object path);

  /// Snackbar shown when writing a keyfile into a mounted vault fails
  ///
  /// In en, this message translates to:
  /// **'Failed to write keyfile to vault'**
  String get keyfileWriteFailedMessage;

  /// Snackbar shown when an exception is thrown while saving a keyfile to a vault
  ///
  /// In en, this message translates to:
  /// **'Error saving to vault: {error}'**
  String keyfileSaveErrorMessage(Object error);

  /// Label above the generated passphrase/password output
  ///
  /// In en, this message translates to:
  /// **'Generated Secret'**
  String get passphraseGeneratedSecretLabel;

  /// Tooltip for the icon button that copies the generated secret to the clipboard
  ///
  /// In en, this message translates to:
  /// **'Copy to Clipboard'**
  String get copyToClipboardTooltip;

  /// Tooltip for the icon button that regenerates the passphrase/password
  ///
  /// In en, this message translates to:
  /// **'Generate New'**
  String get generateNewTooltip;

  /// Weakest qualitative password/passphrase strength rating
  ///
  /// In en, this message translates to:
  /// **'Weak'**
  String get passphraseStrengthWeak;

  /// Second-lowest qualitative password/passphrase strength rating
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get passphraseStrengthGood;

  /// Second-highest qualitative password/passphrase strength rating
  ///
  /// In en, this message translates to:
  /// **'Strong'**
  String get passphraseStrengthStrong;

  /// Highest qualitative password/passphrase strength rating
  ///
  /// In en, this message translates to:
  /// **'Unbreakable'**
  String get passphraseStrengthUnbreakable;

  /// Estimated brute-force crack time for a weak password/passphrase
  ///
  /// In en, this message translates to:
  /// **'< 1 second'**
  String get passphraseCrackTimeInstant;

  /// Estimated brute-force crack time for a good password/passphrase
  ///
  /// In en, this message translates to:
  /// **'A few days / months'**
  String get passphraseCrackTimeShort;

  /// Estimated brute-force crack time for a strong password/passphrase
  ///
  /// In en, this message translates to:
  /// **'Several centuries'**
  String get passphraseCrackTimeCenturies;

  /// Estimated brute-force crack time for an unbreakable password/passphrase
  ///
  /// In en, this message translates to:
  /// **'Millions of years'**
  String get passphraseCrackTimeMillionsOfYears;

  /// Label showing the qualitative strength rating of the generated passphrase
  ///
  /// In en, this message translates to:
  /// **'Strength: {label}'**
  String passphraseStrengthLabel(Object label);

  /// Label showing the entropy in bits of the generated passphrase
  ///
  /// In en, this message translates to:
  /// **'{bits} bits entropy'**
  String passphraseEntropyBitsLabel(Object bits);

  /// Label showing the estimated brute-force crack time of the generated passphrase
  ///
  /// In en, this message translates to:
  /// **'Estimated crack time: {crackTime}'**
  String passphraseCrackTimeLabel(Object crackTime);

  /// Section title for the EFF Diceware passphrase configuration card
  ///
  /// In en, this message translates to:
  /// **'EFF Diceware Options'**
  String get dicewareOptionsTitle;

  /// Label showing how many diceware words are currently configured
  ///
  /// In en, this message translates to:
  /// **'Word Count: {count} words'**
  String dicewareWordCountLabel(Object count);

  /// Label showing the approximate entropy in bits contributed by the diceware word count
  ///
  /// In en, this message translates to:
  /// **'{bits} bits'**
  String dicewareWordCountBitsLabel(Object bits);

  /// Compact slider thumb label for the diceware word count
  ///
  /// In en, this message translates to:
  /// **'{count} words'**
  String dicewareWordCountSliderLabel(Object count);

  /// Label for the diceware word separator dropdown
  ///
  /// In en, this message translates to:
  /// **'Word Separator'**
  String get dicewareWordSeparatorLabel;

  /// Diceware word separator option: a hyphen character
  ///
  /// In en, this message translates to:
  /// **'Hyphen ( - )'**
  String get dicewareSeparatorHyphen;

  /// Diceware word separator option: a space character
  ///
  /// In en, this message translates to:
  /// **'Space (   )'**
  String get dicewareSeparatorSpace;

  /// Diceware word separator option: an underscore character
  ///
  /// In en, this message translates to:
  /// **'Underscore ( _ )'**
  String get dicewareSeparatorUnderscore;

  /// Diceware word separator option: a dot character
  ///
  /// In en, this message translates to:
  /// **'Dot ( . )'**
  String get dicewareSeparatorDot;

  /// Diceware word separator option: a slash character
  ///
  /// In en, this message translates to:
  /// **'Slash ( / )'**
  String get dicewareSeparatorSlash;

  /// Label for the diceware word casing dropdown
  ///
  /// In en, this message translates to:
  /// **'Word Casing'**
  String get dicewareWordCasingLabel;

  /// Diceware word casing option: all lowercase
  ///
  /// In en, this message translates to:
  /// **'lowercase'**
  String get dicewareCasingLowercase;

  /// Diceware word casing option: Title Case
  ///
  /// In en, this message translates to:
  /// **'Title Case'**
  String get dicewareCasingTitleCase;

  /// Diceware word casing option: ALL UPPERCASE
  ///
  /// In en, this message translates to:
  /// **'UPPERCASE'**
  String get dicewareCasingUppercase;

  /// Switch label to append a random digit to the diceware passphrase
  ///
  /// In en, this message translates to:
  /// **'Append Random Digit (0-9)'**
  String get dicewareAppendDigitLabel;

  /// Switch label to append a random symbol to the diceware passphrase
  ///
  /// In en, this message translates to:
  /// **'Append Random Symbol (!@#\$%)'**
  String get dicewareAppendSymbolLabel;

  /// Section title for the custom random password configuration card
  ///
  /// In en, this message translates to:
  /// **'Custom Password Options'**
  String get customPasswordOptionsTitle;

  /// Label showing the configured length of the custom password
  ///
  /// In en, this message translates to:
  /// **'Length: {length} characters'**
  String customPasswordLengthLabel(Object length);

  /// Compact slider thumb label for the custom password length
  ///
  /// In en, this message translates to:
  /// **'{length} chars'**
  String customPasswordLengthSliderLabel(Object length);

  /// Switch label to include uppercase letters in the custom password
  ///
  /// In en, this message translates to:
  /// **'Uppercase Letters (A-Z)'**
  String get customPasswordUppercaseLabel;

  /// Switch label to include lowercase letters in the custom password
  ///
  /// In en, this message translates to:
  /// **'Lowercase Letters (a-z)'**
  String get customPasswordLowercaseLabel;

  /// Switch label to include numbers in the custom password
  ///
  /// In en, this message translates to:
  /// **'Numbers (0-9)'**
  String get customPasswordNumbersLabel;

  /// Switch label to include symbols in the custom password
  ///
  /// In en, this message translates to:
  /// **'Symbols (!@#\$%^&*)'**
  String get customPasswordSymbolsLabel;

  /// Switch label to exclude visually ambiguous characters from the custom password
  ///
  /// In en, this message translates to:
  /// **'Exclude Ambiguous (1, l, I, 0, O)'**
  String get customPasswordExcludeAmbiguousLabel;

  /// Section title for the binary keyfile size preset picker
  ///
  /// In en, this message translates to:
  /// **'Binary Keyfile Size'**
  String get keyfileBinarySizeTitle;

  /// Section title for the noise image keyfile resolution preset picker
  ///
  /// In en, this message translates to:
  /// **'Noise Image Resolution'**
  String get keyfileImageResolutionTitle;

  /// Binary keyfile size preset choice chip label
  ///
  /// In en, this message translates to:
  /// **'64 Bytes (VeraCrypt Standard)'**
  String get keyfilePresetBytes64;

  /// Binary keyfile size preset choice chip label
  ///
  /// In en, this message translates to:
  /// **'256 Bytes'**
  String get keyfilePresetBytes256;

  /// Binary keyfile size preset choice chip label
  ///
  /// In en, this message translates to:
  /// **'2 KB'**
  String get keyfilePresetBytes2048;

  /// Binary keyfile size preset choice chip label
  ///
  /// In en, this message translates to:
  /// **'64 KB'**
  String get keyfilePresetBytes64kb;

  /// Binary keyfile size preset choice chip label
  ///
  /// In en, this message translates to:
  /// **'1 MB (Max Boundary)'**
  String get keyfilePresetBytes1mb;

  /// Noise image keyfile resolution preset choice chip label
  ///
  /// In en, this message translates to:
  /// **'64 x 64 pixels (~16 KB)'**
  String get keyfilePresetRes64;

  /// Noise image keyfile resolution preset choice chip label
  ///
  /// In en, this message translates to:
  /// **'256 x 256 pixels (~256 KB)'**
  String get keyfilePresetRes256;

  /// Noise image keyfile resolution preset choice chip label
  ///
  /// In en, this message translates to:
  /// **'512 x 512 pixels (~1 MB)'**
  String get keyfilePresetRes512;

  /// Tooltip for the icon button that regenerates the keyfile
  ///
  /// In en, this message translates to:
  /// **'Generate New Keyfile'**
  String get keyfileGenerateNewTooltip;

  /// Label showing the size of the generated keyfile
  ///
  /// In en, this message translates to:
  /// **'Size: {size}'**
  String keyfileSizeLabel(Object size);

  /// Label above the generated keyfile's SHA-256 fingerprint
  ///
  /// In en, this message translates to:
  /// **'SHA-256 Fingerprint'**
  String get keyfileFingerprintLabel;

  /// Tooltip for the icon button that copies the keyfile fingerprint to the clipboard
  ///
  /// In en, this message translates to:
  /// **'Copy Fingerprint'**
  String get keyfileCopyFingerprintTooltip;

  /// Empty-state title when no vaults are mounted, shown on the Duplicate Finder screen
  ///
  /// In en, this message translates to:
  /// **'No Mounted Vaults'**
  String get duplicateFinderNoVaultsTitle;

  /// Empty-state message when no vaults are mounted, shown on the Duplicate Finder screen
  ///
  /// In en, this message translates to:
  /// **'Mount at least one vault to scan for duplicates.'**
  String get duplicateFinderNoVaultsMessage;

  /// Confirmation dialog body before permanently deleting selected duplicate files
  ///
  /// In en, this message translates to:
  /// **'Permanently delete {count} duplicate file(s) ({size}) from your vault(s)? Can\'t be undone.'**
  String duplicateFinderConfirmDeleteMessage(Object count, Object size);

  /// Destructive confirm button label in the delete-duplicates dialog
  ///
  /// In en, this message translates to:
  /// **'Delete Permanently'**
  String get duplicateFinderDeletePermanentlyButton;

  /// Snackbar shown after duplicate files are successfully deleted
  ///
  /// In en, this message translates to:
  /// **'Successfully deleted {count} duplicate file(s).'**
  String duplicateFinderDeleteSuccessMessage(Object count);

  /// Title of the idle-state intro card explaining how the duplicate finder works
  ///
  /// In en, this message translates to:
  /// **'3-Stage Byte-Equal Finder'**
  String get duplicateFinderIntroTitle;

  /// Bulleted description of the 3 scan stages shown on the idle card
  ///
  /// In en, this message translates to:
  /// **'• Stage 1: Size Grouping (Instant metadata walk)\n• Stage 2: Partial Header Check (16 KB SHA-256 header)\n• Stage 3: Full Hash Verification (Exact SHA-256 byte match)'**
  String get duplicateFinderStagesDescription;

  /// Fallback stage label shown while scanning if no more specific stage label applies
  ///
  /// In en, this message translates to:
  /// **'Scanning vault...'**
  String get duplicateFinderScanningVaultFallback;

  /// Label showing the name of the file currently being processed during a scan
  ///
  /// In en, this message translates to:
  /// **'Processing: {fileName}'**
  String duplicateFinderProcessingFileLabel(Object fileName);

  /// Label showing running scan statistics: files scanned, duplicate groups found, and space that could be saved
  ///
  /// In en, this message translates to:
  /// **'Files scanned: {scanned} | Duplicates found: {groups} groups ({saved})'**
  String duplicateFinderScanStatsLabel(
    Object scanned,
    Object groups,
    Object saved,
  );

  /// Summary card title showing how many duplicate groups were found
  ///
  /// In en, this message translates to:
  /// **'{count} Duplicate Groups Found'**
  String duplicateFinderGroupsFoundLabel(Object count);

  /// Summary card subtitle showing total duplicate copies and space that could be saved
  ///
  /// In en, this message translates to:
  /// **'{copies} copies found • Save {saved} storage space'**
  String duplicateFinderGroupsSummaryLabel(Object copies, Object saved);

  /// Subtitle on the target picker showing how many vaults are currently selected
  ///
  /// In en, this message translates to:
  /// **'{count} vaults selected'**
  String duplicateFinderVaultsSelectedLabel(Object count);

  /// Title of a single duplicate group's expansion tile: group number, size, and copy count
  ///
  /// In en, this message translates to:
  /// **'Group {groupIndex}: {size} ({count} copies found)'**
  String duplicateFinderGroupTitleLabel(
    Object groupIndex,
    Object size,
    Object count,
  );

  /// Subtitle of a duplicate group's expansion tile showing recoverable disk space
  ///
  /// In en, this message translates to:
  /// **'Recoverable space: {size}'**
  String duplicateFinderRecoverableSpaceLabel(Object size);

  /// Tooltip for the icon button that opens a file preview from a duplicate group listing
  ///
  /// In en, this message translates to:
  /// **'Preview File'**
  String get duplicateFinderPreviewFileTooltip;

  /// Snackbar shown when no viewer is available to preview the selected duplicate file
  ///
  /// In en, this message translates to:
  /// **'Could not open file preview for {fileName}'**
  String duplicateFinderPreviewFailedMessage(Object fileName);

  /// Snackbar shown when an exception is thrown while opening a duplicate file preview
  ///
  /// In en, this message translates to:
  /// **'Error previewing file: {error}'**
  String duplicateFinderPreviewErrorMessage(Object error);

  /// Bottom action bar label showing how many duplicate files are currently selected for deletion
  ///
  /// In en, this message translates to:
  /// **'{count} files selected'**
  String duplicateFinderFilesSelectedLabel(Object count);

  /// Bottom action bar label showing how much space will be freed by the current selection
  ///
  /// In en, this message translates to:
  /// **'{size} to be freed'**
  String duplicateFinderBytesToBeFreedLabel(Object size);

  /// Bottom action bar button to delete the currently selected duplicate files, with a count
  ///
  /// In en, this message translates to:
  /// **'Delete Selected ({count})'**
  String duplicateFinderDeleteSelectedButton(Object count);

  /// Breadcrumb label shown when browsing a vault's root folder
  ///
  /// In en, this message translates to:
  /// **'Root Folder'**
  String get vaultBrowserRootFolderLabel;

  /// App bar title for the vault file picker, showing which vault is being browsed
  ///
  /// In en, this message translates to:
  /// **'Select Files ({vaultName})'**
  String vaultFilePickerTitle(Object vaultName);

  /// Message shown when the current vault folder has no files or subfolders
  ///
  /// In en, this message translates to:
  /// **'Folder is empty'**
  String get vaultFilePickerEmptyMessage;

  /// Confirm button label showing how many files are currently selected in the vault file picker
  ///
  /// In en, this message translates to:
  /// **'Select {count} File(s)'**
  String vaultFilePickerConfirmButton(Object count);

  /// App bar title for the vault folder picker, showing which vault is being browsed
  ///
  /// In en, this message translates to:
  /// **'Select Folder ({vaultName})'**
  String vaultFolderPickerTitle(Object vaultName);

  /// Message shown when the current vault folder has no subfolders
  ///
  /// In en, this message translates to:
  /// **'No subfolders here'**
  String get vaultFolderPickerEmptyMessage;

  /// Confirm button label when the vault's root folder is the selected destination
  ///
  /// In en, this message translates to:
  /// **'Select Root Folder'**
  String get vaultFolderPickerConfirmRootButton;

  /// Confirm button label showing the name of the selected destination subfolder
  ///
  /// In en, this message translates to:
  /// **'Select \"{folderName}\"'**
  String vaultFolderPickerConfirmNamedButton(Object folderName);

  /// Bottom sheet title for choosing where to add Single File Crypto input files from
  ///
  /// In en, this message translates to:
  /// **'Select Input Files'**
  String get singleFileCryptoSelectInputTitle;

  /// Option to add Single File Crypto input files from device storage
  ///
  /// In en, this message translates to:
  /// **'From Device Storage'**
  String get singleFileCryptoFromDeviceTitle;

  /// Subtitle explaining the device-storage input option
  ///
  /// In en, this message translates to:
  /// **'Pick files from device using system file picker'**
  String get singleFileCryptoFromDeviceSubtitle;

  /// Option to add Single File Crypto input files from a mounted vault
  ///
  /// In en, this message translates to:
  /// **'From Mounted Vault'**
  String get singleFileCryptoFromVaultTitle;

  /// Subtitle explaining the mounted-vault input option
  ///
  /// In en, this message translates to:
  /// **'Pick files from an open encrypted container'**
  String get singleFileCryptoFromVaultSubtitle;

  /// Bottom sheet title for choosing the Single File Crypto output destination
  ///
  /// In en, this message translates to:
  /// **'Select Destination Folder'**
  String get singleFileCryptoSelectDestinationTitle;

  /// Option to save Single File Crypto output to device storage
  ///
  /// In en, this message translates to:
  /// **'Device Storage Folder'**
  String get singleFileCryptoDeviceFolderTitle;

  /// Subtitle explaining the device-storage destination option
  ///
  /// In en, this message translates to:
  /// **'Save output to a folder on device storage'**
  String get singleFileCryptoDeviceFolderSubtitle;

  /// Option to save Single File Crypto output inside a mounted vault
  ///
  /// In en, this message translates to:
  /// **'Mounted Vault Folder'**
  String get singleFileCryptoVaultFolderTitle;

  /// Subtitle explaining the mounted-vault destination option
  ///
  /// In en, this message translates to:
  /// **'Save output inside an open encrypted container'**
  String get singleFileCryptoVaultFolderSubtitle;

  /// Section header on the Tools screen grouping backup/sync tools
  ///
  /// In en, this message translates to:
  /// **'Backup & Sync'**
  String get toolsSectionBackupSync;

  /// Tool card title for the Vault-to-Vault Synchronizer / Diff tool
  ///
  /// In en, this message translates to:
  /// **'Vault Sync'**
  String get toolVaultSyncTitle;

  /// Tool card subtitle for the Vault-to-Vault Synchronizer / Diff tool
  ///
  /// In en, this message translates to:
  /// **'Compare two folders and copy over what\'s missing or newer'**
  String get toolVaultSyncSubtitle;

  /// Placeholder subtitle shown on a Vault Sync side picker before a location is chosen
  ///
  /// In en, this message translates to:
  /// **'Tap to select a storage & folder'**
  String get vaultSyncTapToSelect;

  /// Tooltip of the swap button in Vault Sync
  ///
  /// In en, this message translates to:
  /// **'Swap the two storages'**
  String get vaultSyncSwapTooltip;

  /// Title of the idle-state intro card in Vault Sync before a comparison has run
  ///
  /// In en, this message translates to:
  /// **'Compare Two Folders'**
  String get vaultSyncIntroTitle;

  /// Button label to start comparing the two selected vault locations
  ///
  /// In en, this message translates to:
  /// **'Compare'**
  String get vaultSyncCompareButton;

  /// Progress label shown while Vault Sync is walking both sides
  ///
  /// In en, this message translates to:
  /// **'Comparing folders…'**
  String get vaultSyncComparingLabel;

  /// Title shown when Vault Sync stops because a folder in a vault could not be read
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t Read a Folder'**
  String get vaultSyncScanFailedTitle;

  /// Explains that the comparison was stopped without changing anything because a vault folder was unreadable, and suggests locking and unlocking the vault
  ///
  /// In en, this message translates to:
  /// **'A vault folder couldn\'t be read, so the comparison stopped. Nothing was changed. Lock and unlock the vault, then compare again.'**
  String get vaultSyncScanFailedMessage;

  /// Live stats shown under the progress bar while comparing
  ///
  /// In en, this message translates to:
  /// **'Folders scanned: {dirs} | Differences found: {entries}'**
  String vaultSyncCompareStatsLabel(Object dirs, Object entries);

  /// Empty state title shown when a comparison finds no differences
  ///
  /// In en, this message translates to:
  /// **'Already in Sync'**
  String get vaultSyncInSyncTitle;

  /// Empty state message shown when a comparison finds no differences
  ///
  /// In en, this message translates to:
  /// **'All {count} matching files are identical on both sides.'**
  String vaultSyncInSyncMessage(Object count);

  /// Button to re-run a Vault Sync comparison
  ///
  /// In en, this message translates to:
  /// **'Compare Again'**
  String get vaultSyncRecompareButton;

  /// Summary card title showing how many differing paths were found
  ///
  /// In en, this message translates to:
  /// **'{count} Differences Found'**
  String vaultSyncDifferencesFoundLabel(Object count);

  /// Summary card subtitle showing how many files were already identical
  ///
  /// In en, this message translates to:
  /// **'{count} files already match on both sides'**
  String vaultSyncInSyncCountLabel(Object count);

  /// Summary badge counting entries that can't be resolved automatically
  ///
  /// In en, this message translates to:
  /// **'{count} need review'**
  String vaultSyncBadgeConflicts(Object count);

  /// Label for the sync direction option picker
  ///
  /// In en, this message translates to:
  /// **'Sync Direction'**
  String get vaultSyncDirectionLabel;

  /// Sync direction option: copy newer/missing files in both directions
  ///
  /// In en, this message translates to:
  /// **'Two-way'**
  String get vaultSyncDirectionTwoWay;

  /// Explanation of the two-way sync direction option
  ///
  /// In en, this message translates to:
  /// **'Copies missing files and newer versions to the other side.'**
  String get vaultSyncDirectionTwoWaySubtitle;

  /// Status badge for an entry with ambiguous same-time, different-size copies
  ///
  /// In en, this message translates to:
  /// **'Needs Review'**
  String get vaultSyncStatusConflict;

  /// Status badge for an entry that's a file on one side and a folder on the other
  ///
  /// In en, this message translates to:
  /// **'Type Mismatch'**
  String get vaultSyncStatusTypeMismatch;

  /// Tooltip explaining why a type-mismatch entry can't be synced automatically
  ///
  /// In en, this message translates to:
  /// **'File on one side, folder on the other — resolve in the file browser'**
  String get vaultSyncTypeMismatchTooltip;

  /// Tooltip on the per-entry action button in the Vault Sync diff list
  ///
  /// In en, this message translates to:
  /// **'Change sync action'**
  String get vaultSyncChangeActionTooltip;

  /// Bottom action bar label showing how many changes are queued to sync
  ///
  /// In en, this message translates to:
  /// **'{count} changes queued'**
  String vaultSyncChangesQueuedLabel(Object count);

  /// Button to start applying the current Vault Sync plan
  ///
  /// In en, this message translates to:
  /// **'Sync Now'**
  String get vaultSyncSyncNowButton;

  /// Confirmation dialog title before starting a Vault Sync run
  ///
  /// In en, this message translates to:
  /// **'Start Sync?'**
  String get vaultSyncConfirmTitle;

  /// Confirmation dialog message before starting a Vault Sync run
  ///
  /// In en, this message translates to:
  /// **'Copies {count} items ({bytes}) between the two sides. Files with the same name are overwritten.'**
  String vaultSyncConfirmMessage(Object count, Object bytes);

  /// App bar title on the Vault Sync location picker sheet, naming which side is being picked
  ///
  /// In en, this message translates to:
  /// **'Select {side} Folder'**
  String vaultSyncPickLocationTitle(Object side);

  /// Warning in Vault Sync when the two folders overlap
  ///
  /// In en, this message translates to:
  /// **'The folders can\'t be the same or nested.'**
  String get vaultSyncOverlapWarning;

  /// Extra line in the Vault Sync confirmation when files will flow from an encrypted vault to plain device storage or a document provider. {targets} is a comma-separated list of destination names
  ///
  /// In en, this message translates to:
  /// **'Files copied out of a vault to {targets} are stored unencrypted.'**
  String vaultSyncPlaintextWarning(Object targets);

  /// Subtitle under a vault in the Vault Sync storage selector
  ///
  /// In en, this message translates to:
  /// **'Encrypted vault'**
  String get vaultSyncTargetKindVault;

  /// Subtitle under device storage in the Vault Sync storage selector
  ///
  /// In en, this message translates to:
  /// **'Device storage · not encrypted'**
  String get vaultSyncTargetKindDevice;

  /// Subtitle under a document-provider folder (SD card, cloud drive) in the Vault Sync storage selector
  ///
  /// In en, this message translates to:
  /// **'Document provider · not encrypted'**
  String get vaultSyncTargetKindProvider;

  /// Tooltip for the app bar button on the Vault Sync location picker that requests all-files access so device storage can be used
  ///
  /// In en, this message translates to:
  /// **'Enable Local Storage access'**
  String get vaultSyncEnableLocalStorageTooltip;

  /// Empty-state title on the Vault Sync location picker when no vault, device storage or saved location is available
  ///
  /// In en, this message translates to:
  /// **'No storage to sync yet'**
  String get vaultSyncNoStoragesTitle;

  /// Empty-state message on the Vault Sync location picker when no storage is available
  ///
  /// In en, this message translates to:
  /// **'Add a folder or provider with +, or mount a vault.'**
  String get vaultSyncNoStoragesMessage;

  /// Short badge shown next to a Vault Sync side that's mounted read-only
  ///
  /// In en, this message translates to:
  /// **'Read-only'**
  String get vaultSyncReadOnlyBadge;

  /// Tooltip explaining the read-only badge on a Vault Sync side
  ///
  /// In en, this message translates to:
  /// **'Read-only vault — can\'t copy files into it'**
  String get vaultSyncReadOnlyTooltip;

  /// Sync Now button label while a sync run is in progress
  ///
  /// In en, this message translates to:
  /// **'Syncing…'**
  String get vaultSyncSyncingButton;

  /// Title of the blocking dialog shown when a Vault Sync destination doesn't have enough free space
  ///
  /// In en, this message translates to:
  /// **'Not Enough Space'**
  String get vaultSyncNotEnoughSpaceTitle;

  /// Message shown per side when a Vault Sync destination doesn't have enough free space
  ///
  /// In en, this message translates to:
  /// **'Not enough space on {side}: need {required}, {free} free.'**
  String vaultSyncNotEnoughSpaceMessage(
    Object side,
    Object required,
    Object free,
  );

  /// Title of the dialog shown when removing the master password
  ///
  /// In en, this message translates to:
  /// **'Remove Master Password'**
  String get removeMasterPasswordTitle;

  /// Prompt message when removing master password
  ///
  /// In en, this message translates to:
  /// **'Enter your current Master Password to confirm removal:'**
  String get confirmRemoveMasterPasswordMessage;

  /// Error message when entering an incorrect password
  ///
  /// In en, this message translates to:
  /// **'Incorrect password'**
  String get incorrectPassword;

  /// Toggle label for remembering layout mode and sort order per folder
  ///
  /// In en, this message translates to:
  /// **'Remember Per-Folder Layout & Sort'**
  String get rememberPerFolderLayoutLabel;

  /// Toggle description for remembering layout mode and sort order per folder
  ///
  /// In en, this message translates to:
  /// **'Save layout (list, grid, masonry) and sort order per folder'**
  String get rememberPerFolderLayoutDesc;

  /// Settings row label for the app-wide fallback folder layout
  ///
  /// In en, this message translates to:
  /// **'Default Folder Layout'**
  String get defaultFolderLayoutLabel;

  /// Menu item label to view metadata, EXIF, and details of the selected file
  ///
  /// In en, this message translates to:
  /// **'Info'**
  String get fileInfoAction;

  /// Menu item label, shown for an item opened from search results, that leaves the search and shows the item in the folder it lives in
  ///
  /// In en, this message translates to:
  /// **'Go to location'**
  String get goToLocationAction;

  /// Menu item label that copies the path of the selected file or folder to the clipboard
  ///
  /// In en, this message translates to:
  /// **'Copy path'**
  String get copyPathAction;

  /// Title for the automation tile in vault configuration screen
  ///
  /// In en, this message translates to:
  /// **'Automation'**
  String get automationTileTitle;

  /// Subtitle explaining automation options for the vault
  ///
  /// In en, this message translates to:
  /// **'Let automation unlock, lock, import, or export this vault'**
  String get automationTileSubtitle;

  /// App bar title for the per-vault automation settings screen
  ///
  /// In en, this message translates to:
  /// **'Automation (Tasker / MacroDroid)'**
  String get automationScreenTitle;

  /// Shown instead of automation settings when the vault is USB-attached
  ///
  /// In en, this message translates to:
  /// **'Automation isn\'t available yet for USB-attached vaults.'**
  String get automationUsbUnsupportedMessage;

  /// Section header above the automation access picker for the current vault
  ///
  /// In en, this message translates to:
  /// **'This vault'**
  String get automationThisVaultSectionHeader;

  /// Label for the picker choosing this vault's automation tier (none/lifecycle/full)
  ///
  /// In en, this message translates to:
  /// **'Automation access'**
  String get automationAccessLabel;

  /// Section header above the stored automation password field
  ///
  /// In en, this message translates to:
  /// **'Automation password'**
  String get automationPasswordSectionHeader;

  /// Explanation shown when a stored automation password already exists
  ///
  /// In en, this message translates to:
  /// **'A password is stored for unattended UNLOCK_VAULT. Save a new one to replace it, or save empty to clear it. Automation can also send a password in the broadcast.'**
  String get automationPasswordStoredHint;

  /// Explanation shown when no automation password is stored yet
  ///
  /// In en, this message translates to:
  /// **'Optional. Without one, automation must send a password with every UNLOCK_VAULT broadcast.'**
  String get automationPasswordNotStoredHint;

  /// Text field label when replacing an already-stored automation password
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get automationNewPasswordFieldLabel;

  /// Text field label when no automation password is stored yet
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get automationPasswordFieldLabel;

  /// Button that clears the stored automation password by saving an empty value
  ///
  /// In en, this message translates to:
  /// **'Clear stored password'**
  String get automationClearPasswordButton;

  /// Button that saves the entered automation password
  ///
  /// In en, this message translates to:
  /// **'Save password'**
  String get automationSavePasswordButton;

  /// Section header above the shared automation API token
  ///
  /// In en, this message translates to:
  /// **'API token'**
  String get automationTokenSectionHeader;

  /// Explanation of how the shared automation API token is used
  ///
  /// In en, this message translates to:
  /// **'Shared by all vaults with automation access. Sent back on every broadcast; a wrong or missing token is silently ignored.'**
  String get automationTokenDescription;

  /// Button that regenerates the automation API token
  ///
  /// In en, this message translates to:
  /// **'Regenerate token'**
  String get automationRegenerateTokenButton;

  /// Confirmation dialog title before regenerating the automation API token
  ///
  /// In en, this message translates to:
  /// **'Regenerate token?'**
  String get automationRegenerateTokenDialogTitle;

  /// Confirmation dialog message before regenerating the automation API token
  ///
  /// In en, this message translates to:
  /// **'Tasker profiles and MacroDroid macros using the current token silently stop working until you update them.'**
  String get automationRegenerateTokenDialogMessage;

  /// Confirm button label on the regenerate-token dialog
  ///
  /// In en, this message translates to:
  /// **'Regenerate'**
  String get automationRegenerateConfirmLabel;

  /// Snackbar shown after the automation API token is regenerated
  ///
  /// In en, this message translates to:
  /// **'Token regenerated.'**
  String get automationTokenRegeneratedMessage;

  /// Snackbar shown when regenerating the automation API token fails
  ///
  /// In en, this message translates to:
  /// **'Could not regenerate the token.'**
  String get automationRegenerateTokenFailedMessage;

  /// Snackbar shown when changing this vault's automation tier fails
  ///
  /// In en, this message translates to:
  /// **'Could not update automation settings.'**
  String get automationUpdateSettingsFailedMessage;

  /// Snackbar shown when saving the automation password fails
  ///
  /// In en, this message translates to:
  /// **'Could not save the automation password.'**
  String get automationSavePasswordFailedMessage;

  /// Snackbar shown after clearing the stored automation password
  ///
  /// In en, this message translates to:
  /// **'Automation password cleared.'**
  String get automationPasswordClearedMessage;

  /// Snackbar shown after saving a new automation password
  ///
  /// In en, this message translates to:
  /// **'Automation password saved.'**
  String get automationPasswordSavedMessage;

  /// Section header above the copyable Tasker/MacroDroid configuration values
  ///
  /// In en, this message translates to:
  /// **'Configuration strings'**
  String get automationConfigSectionHeader;

  /// Explanatory note above the copyable automation configuration strings, including the Broadcast-vs-Activity troubleshooting tip
  ///
  /// In en, this message translates to:
  /// **'Tap a value to copy it. In Tasker, use \"Send Intent\"; in MacroDroid, use \"Intent\" with Intent Type set to Broadcast. Activity or Service fail with \"unable to find explicit activity class\".'**
  String get automationConfigIntro;

  /// Row label for the copyable app package name
  ///
  /// In en, this message translates to:
  /// **'Package name'**
  String get automationConfigPackageLabel;

  /// Row label for the copyable fully-qualified receiver class name
  ///
  /// In en, this message translates to:
  /// **'Receiver class'**
  String get automationConfigClassLabel;

  /// Row label for the copyable vault_uri extra value for this specific vault
  ///
  /// In en, this message translates to:
  /// **'This vault\'s URI'**
  String get automationConfigVaultUriLabel;

  /// Section header above the list of copyable automation broadcast action strings
  ///
  /// In en, this message translates to:
  /// **'Broadcast actions'**
  String get automationConfigActionsSectionHeader;

  /// Row label for the copyable UNLOCK_VAULT action string
  ///
  /// In en, this message translates to:
  /// **'Unlock vault'**
  String get automationActionUnlockLabel;

  /// Row label for the copyable LOCK_VAULT action string
  ///
  /// In en, this message translates to:
  /// **'Lock vault'**
  String get automationActionLockLabel;

  /// Row label for the copyable IMPORT_FILE action string
  ///
  /// In en, this message translates to:
  /// **'Import file'**
  String get automationActionImportLabel;

  /// Row label for the copyable EXPORT_FILE action string
  ///
  /// In en, this message translates to:
  /// **'Export file'**
  String get automationActionExportLabel;

  /// Row label for the copyable WIPE_FILE action string
  ///
  /// In en, this message translates to:
  /// **'Wipe file'**
  String get automationActionWipeLabel;

  /// Row label for the copyable EMERGENCY_LOCK action string
  ///
  /// In en, this message translates to:
  /// **'Emergency lock (Tier 1)'**
  String get automationActionEmergencyLockLabel;

  /// Row label for the copyable EMERGENCY_PURGE action string
  ///
  /// In en, this message translates to:
  /// **'Emergency purge'**
  String get automationActionEmergencyPurgeLabel;

  /// Automation tier picker option: automation disabled for this vault
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get automationTierOffLabel;

  /// Subtitle for the Off automation tier option
  ///
  /// In en, this message translates to:
  /// **'Automation cannot touch this vault'**
  String get automationTierOffSubtitle;

  /// Automation tier picker option: unlock/lock only
  ///
  /// In en, this message translates to:
  /// **'Unlock / lock only'**
  String get automationTierLifecycleLabel;

  /// Subtitle for the lifecycle-only automation tier option
  ///
  /// In en, this message translates to:
  /// **'Automation may unlock and lock this vault, nothing else'**
  String get automationTierLifecycleSubtitle;

  /// Automation tier picker option: unlock/lock plus file import-export and sync
  ///
  /// In en, this message translates to:
  /// **'Unlock / lock + file import-export + sync'**
  String get automationTierFullLabel;

  /// Subtitle for the full automation tier option
  ///
  /// In en, this message translates to:
  /// **'Automation can also sync folders and import or export files while this vault is unlocked'**
  String get automationTierFullSubtitle;

  /// Tappable link on the Automation settings screen that opens the in-app automation tutorial
  ///
  /// In en, this message translates to:
  /// **'Read the full step-by-step tutorial'**
  String get automationTutorialLinkLabel;

  /// Toggle label for showing hidden files and folders
  ///
  /// In en, this message translates to:
  /// **'Show Hidden Files'**
  String get showHiddenFilesLabel;

  /// Toggle description for showing hidden files and folders
  ///
  /// In en, this message translates to:
  /// **'Display dotfiles and system folders'**
  String get showHiddenFilesDesc;

  /// Checkbox label to remember choice and not prompt again
  ///
  /// In en, this message translates to:
  /// **'Don\'t ask again'**
  String get dontAskAgain;

  /// Settings picker label for deleting original files after import
  ///
  /// In en, this message translates to:
  /// **'Delete files after import'**
  String get deleteAfterImportLabel;

  /// Delete after import mode: prompt the user each time
  ///
  /// In en, this message translates to:
  /// **'Ask every time'**
  String get deleteAfterImportModeAsk;

  /// Subtitle for the 'Ask every time' delete after import mode
  ///
  /// In en, this message translates to:
  /// **'Prompt whether to delete original files after importing'**
  String get deleteAfterImportModeAskSubtitle;

  /// Delete after import mode: always keep original files and never delete
  ///
  /// In en, this message translates to:
  /// **'Keep originals (do not delete)'**
  String get deleteAfterImportModeKeep;

  /// Subtitle for the 'Keep originals' delete after import mode
  ///
  /// In en, this message translates to:
  /// **'Never delete original files and do not ask'**
  String get deleteAfterImportModeKeepSubtitle;

  /// Delete after import mode: automatically delete original files without asking
  ///
  /// In en, this message translates to:
  /// **'Delete originals automatically'**
  String get deleteAfterImportModeDelete;

  /// Subtitle for the 'Delete originals automatically' delete after import mode
  ///
  /// In en, this message translates to:
  /// **'Automatically delete original files from device after import'**
  String get deleteAfterImportModeDeleteSubtitle;

  /// No description provided for @deleteAfterImportVaultSettingLabel.
  ///
  /// In en, this message translates to:
  /// **'Delete files after import for this vault'**
  String get deleteAfterImportVaultSettingLabel;

  /// No description provided for @deleteAfterImportInheritGlobal.
  ///
  /// In en, this message translates to:
  /// **'Inherit global default'**
  String get deleteAfterImportInheritGlobal;

  /// Shows which global delete-after-import mode a vault inherits
  ///
  /// In en, this message translates to:
  /// **'Using global default: {mode}'**
  String deleteAfterImportInheritGlobalSubtitle(String mode);

  /// No description provided for @deleteAfterImportVaultAsk.
  ///
  /// In en, this message translates to:
  /// **'Ask every time'**
  String get deleteAfterImportVaultAsk;

  /// No description provided for @deleteAfterImportVaultKeep.
  ///
  /// In en, this message translates to:
  /// **'Always keep source files'**
  String get deleteAfterImportVaultKeep;

  /// No description provided for @deleteAfterImportVaultDelete.
  ///
  /// In en, this message translates to:
  /// **'Always delete source files'**
  String get deleteAfterImportVaultDelete;

  /// Bottom navigation bar button in a creation wizard: step back to the previous step
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get wizardBackButton;

  /// Bottom navigation bar button in a creation wizard: advance to the next step
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get wizardNextButton;

  /// Short step title/progress-indicator label for a creation wizard's Basic Configuration step
  ///
  /// In en, this message translates to:
  /// **'Basic Info'**
  String get wizardStepBasicInfoTitle;

  /// Short step title/progress-indicator label for a creation wizard's Review & Confirm step
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get wizardStepReviewTitle;

  /// Prompt above the visual selection cards on the container/vault creation wizard's first step
  ///
  /// In en, this message translates to:
  /// **'What would you like to create?'**
  String get wizardCreateTypePrompt;

  /// Prompt above the visual format selection cards on the USB formatting wizard's first step
  ///
  /// In en, this message translates to:
  /// **'Choose a container format'**
  String get wizardChooseFormatPrompt;

  /// Row title for the tile that opens the Advanced Parameters / cipher settings modal bottom sheet on a creation wizard's Advanced step
  ///
  /// In en, this message translates to:
  /// **'Encryption Details'**
  String get wizardEncryptionDetailsRowTitle;

  /// Heading above the summary card on a creation wizard's Review & Confirm step
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get wizardSummaryTitle;

  /// Row label for the password row in a creation wizard's Review & Confirm summary card
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get wizardSummaryPasswordLabel;

  /// Value shown in the Review summary card's password row when a password was entered
  ///
  /// In en, this message translates to:
  /// **'Set'**
  String get wizardPasswordSetValue;

  /// Value shown in the Review summary card's password row when no password was entered (keyfiles only)
  ///
  /// In en, this message translates to:
  /// **'Not set (using keyfiles)'**
  String get wizardPasswordNotSetValue;

  /// Row label for the keyfiles row in a creation wizard's Review & Confirm summary card
  ///
  /// In en, this message translates to:
  /// **'Keyfiles'**
  String get wizardSummaryKeyfilesLabel;

  /// Value shown in the Review summary card's PIM row when the field was left blank
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get wizardSummaryPimDefaultValue;

  /// Row label for the PIM row in a creation wizard's Review & Confirm summary card
  ///
  /// In en, this message translates to:
  /// **'PIM'**
  String get wizardSummaryPimLabel;

  /// Row label for the selected USB drive in the USB formatting wizard's Review & Confirm summary card
  ///
  /// In en, this message translates to:
  /// **'USB Drive'**
  String get wizardSummaryDriveLabel;

  /// Settings section header for background services, keystore caching, fast storage, and file provider
  ///
  /// In en, this message translates to:
  /// **'Key Storage & System Access'**
  String get sectionKeyStorageIntegration;

  /// Title for the collapsible advanced options card in the unlock sheet
  ///
  /// In en, this message translates to:
  /// **'Advanced Options'**
  String get advancedOptionsTitle;

  /// Title for audio track settings and headers
  ///
  /// In en, this message translates to:
  /// **'Audio Track'**
  String get audioTrackTitle;

  /// Message displayed when no audio tracks are found
  ///
  /// In en, this message translates to:
  /// **'No audio tracks available'**
  String get noAudioTracksAvailable;

  /// Fallback label for audio track with track number
  ///
  /// In en, this message translates to:
  /// **'Track {number}'**
  String trackNumberLabel(int number);

  /// Fallback label for subtitle track with track number
  ///
  /// In en, this message translates to:
  /// **'Subtitle {number}'**
  String subtitleTrackNumberLabel(int number);

  /// Label indicating a feature or track is turned off
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get offLabel;

  /// Label for external subtitle files
  ///
  /// In en, this message translates to:
  /// **'External Subtitles (.srt/.vtt)'**
  String get externalSubtitlesLabel;

  /// Small subtitle size label
  ///
  /// In en, this message translates to:
  /// **'S'**
  String get subtitleSizeSmall;

  /// Medium subtitle size label
  ///
  /// In en, this message translates to:
  /// **'M'**
  String get subtitleSizeMedium;

  /// Large subtitle size label
  ///
  /// In en, this message translates to:
  /// **'L'**
  String get subtitleSizeLarge;

  /// Extra large subtitle size label
  ///
  /// In en, this message translates to:
  /// **'XL'**
  String get subtitleSizeExtraLarge;

  /// Label for subtitle vertical position selector
  ///
  /// In en, this message translates to:
  /// **'Position'**
  String get subtitlePositionLabel;

  /// Bottom position preset for subtitles
  ///
  /// In en, this message translates to:
  /// **'Bottom'**
  String get subtitlePositionBottom;

  /// Lower-third position preset for subtitles
  ///
  /// In en, this message translates to:
  /// **'Lower'**
  String get subtitlePositionLower;

  /// Center position preset for subtitles
  ///
  /// In en, this message translates to:
  /// **'Center'**
  String get subtitlePositionCenter;

  /// Top position preset for subtitles
  ///
  /// In en, this message translates to:
  /// **'Top'**
  String get subtitlePositionTop;

  /// Menu action to open the in-app image editor for the selected image
  ///
  /// In en, this message translates to:
  /// **'Edit Image'**
  String get editImageAction;

  /// Shown in the image editor when the source image can't be decoded for editing
  ///
  /// In en, this message translates to:
  /// **'This image format isn\'t supported for editing.'**
  String get imageEditorUnsupportedFormatMessage;

  /// Image editor toolbar button: crop tool
  ///
  /// In en, this message translates to:
  /// **'Crop'**
  String get cropToolLabel;

  /// Image editor toolbar button: freehand drawing tool
  ///
  /// In en, this message translates to:
  /// **'Draw'**
  String get drawToolLabel;

  /// Image editor toolbar button: add text annotation tool
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get textToolLabel;

  /// Image editor toolbar button: blackout/redaction box tool, for hiding sensitive info
  ///
  /// In en, this message translates to:
  /// **'Redact'**
  String get redactToolLabel;

  /// Image editor tooltip: rotate the working image 90 degrees clockwise
  ///
  /// In en, this message translates to:
  /// **'Rotate right'**
  String get rotateRightTooltip;

  /// Crop aspect-ratio preset: unconstrained/free-form crop
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get cropAspectFreeLabel;

  /// Crop aspect-ratio preset: 1:1 square crop
  ///
  /// In en, this message translates to:
  /// **'Square'**
  String get cropAspectSquareLabel;

  /// Crop aspect-ratio preset: matches the current working image's own aspect ratio
  ///
  /// In en, this message translates to:
  /// **'Original'**
  String get cropAspectOriginalLabel;

  /// Image editor tooltip: discard every edit and reload the original image
  ///
  /// In en, this message translates to:
  /// **'Reset to original'**
  String get resetImageTooltip;

  /// Confirmation dialog title before discarding all image editor changes
  ///
  /// In en, this message translates to:
  /// **'Reset image?'**
  String get resetImageConfirmTitle;

  /// Confirmation dialog message before discarding all image editor changes
  ///
  /// In en, this message translates to:
  /// **'Discards all crop and drawing changes from this session.'**
  String get resetImageConfirmMessage;

  /// Dialog title when placing a text annotation on the image
  ///
  /// In en, this message translates to:
  /// **'Add text'**
  String get addTextAnnotationTitle;

  /// Placeholder hint text in the add-text-annotation input field
  ///
  /// In en, this message translates to:
  /// **'Type something…'**
  String get addTextAnnotationHint;

  /// Title of the bottom sheet offering how to save image editor changes
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saveImageSheetTitle;

  /// Save-sheet option: write the edited image to a new file, keeping the original
  ///
  /// In en, this message translates to:
  /// **'Save as new file'**
  String get saveAsNewFileOption;

  /// Save-sheet option: replace the original file's bytes with the edited image
  ///
  /// In en, this message translates to:
  /// **'Overwrite original'**
  String get overwriteOriginalOption;

  /// Text field label for the new file name when saving an edited image as a copy
  ///
  /// In en, this message translates to:
  /// **'File name'**
  String get newFileNameLabel;

  /// Note shown in the save sheet explaining the output format, since there's no in-app JPEG encoder
  ///
  /// In en, this message translates to:
  /// **'Edited images are saved as PNG.'**
  String get imageEditorPngNoteMessage;

  /// Snackbar message after successfully saving an edited image
  ///
  /// In en, this message translates to:
  /// **'Image saved'**
  String get imageSavedMessage;

  /// Snackbar message when saving an edited image fails
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save image: {error}'**
  String imageSaveFailedMessage(String error);

  /// Button label to open the advanced rename screen from the rename dialog
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get advancedRenameButton;

  /// App bar title for the advanced batch rename screen
  ///
  /// In en, this message translates to:
  /// **'Batch Rename'**
  String get advancedRenameBatchTitle;

  /// Tab label for rename rules
  ///
  /// In en, this message translates to:
  /// **'Rules'**
  String get advancedRenameRulesTab;

  /// Tab label for rename preview
  ///
  /// In en, this message translates to:
  /// **'Preview ({count})'**
  String advancedRenamePreviewTab(int count);

  /// Section header for search and replace controls
  ///
  /// In en, this message translates to:
  /// **'Search & Replace'**
  String get advancedRenameSearchReplaceTitle;

  /// Label for the text or pattern to find
  ///
  /// In en, this message translates to:
  /// **'Find text'**
  String get advancedRenameFindTextLabel;

  /// Hint for the find text field
  ///
  /// In en, this message translates to:
  /// **'Enter text or pattern to match...'**
  String get advancedRenameFindTextHint;

  /// Label for replacement text
  ///
  /// In en, this message translates to:
  /// **'Replace with'**
  String get advancedRenameReplaceWithLabel;

  /// Hint for the replacement text field
  ///
  /// In en, this message translates to:
  /// **'New text or variables...'**
  String get advancedRenameReplaceWithHint;

  /// Tooltip for inserting a dynamic rename variable
  ///
  /// In en, this message translates to:
  /// **'Insert dynamic variable token'**
  String get advancedRenameInsertVariableTooltip;

  /// Menu section header for date and time rename tokens
  ///
  /// In en, this message translates to:
  /// **'DATE & TIME TOKENS'**
  String get advancedRenameDateTimeTokens;

  /// Label for the standard date dynamic token
  ///
  /// In en, this message translates to:
  /// **'Standard Date ({token})'**
  String advancedRenameStandardDate(String token);

  /// Label for the four-digit year dynamic token
  ///
  /// In en, this message translates to:
  /// **'Year 4-digit ({token})'**
  String advancedRenameYearFourDigit(String token);

  /// Label for the month dynamic token
  ///
  /// In en, this message translates to:
  /// **'Month ({token})'**
  String advancedRenameMonth(String token);

  /// Label for the day-of-month dynamic token
  ///
  /// In en, this message translates to:
  /// **'Day of month ({token})'**
  String advancedRenameDayOfMonth(String token);

  /// Label for the time dynamic token
  ///
  /// In en, this message translates to:
  /// **'Time ({token})'**
  String advancedRenameTime(String token);

  /// Menu section header for dynamic identifiers
  ///
  /// In en, this message translates to:
  /// **'DYNAMIC IDENTIFIERS'**
  String get advancedRenameDynamicIdentifiers;

  /// Label for the UUID dynamic token
  ///
  /// In en, this message translates to:
  /// **'Unique UUID v4 ({token})'**
  String advancedRenameUniqueUuid(String token);

  /// Label for the random alphanumeric dynamic token
  ///
  /// In en, this message translates to:
  /// **'Random Alphanumeric (8 chars)'**
  String get advancedRenameRandomAlphanumeric;

  /// Label for the random digits dynamic token
  ///
  /// In en, this message translates to:
  /// **'Random Digits (6 digits)'**
  String get advancedRenameRandomDigits;

  /// Menu section header for embedded counter tokens
  ///
  /// In en, this message translates to:
  /// **'EMBEDDED COUNTER'**
  String get advancedRenameEmbeddedCounter;

  /// Label for the padded counter dynamic token
  ///
  /// In en, this message translates to:
  /// **'Padded Counter ({token})'**
  String advancedRenamePaddedCounter(String token);

  /// Regex filter chip label
  ///
  /// In en, this message translates to:
  /// **'Regex'**
  String get advancedRenameRegex;

  /// Match-case filter chip label
  ///
  /// In en, this message translates to:
  /// **'Match Case'**
  String get advancedRenameMatchCase;

  /// All-occurrences filter chip label
  ///
  /// In en, this message translates to:
  /// **'All Occurrences'**
  String get advancedRenameAllOccurrences;

  /// Section header for scope and case formatting
  ///
  /// In en, this message translates to:
  /// **'Scope & Formatting'**
  String get advancedRenameScopeFormatting;

  /// Label above the rename target selector
  ///
  /// In en, this message translates to:
  /// **'Apply changes to'**
  String get advancedRenameApplyChangesTo;

  /// Rename target: filename
  ///
  /// In en, this message translates to:
  /// **'Filename'**
  String get advancedRenameFilename;

  /// Rename target: extension
  ///
  /// In en, this message translates to:
  /// **'Extension'**
  String get advancedRenameExtension;

  /// Rename target: filename and extension
  ///
  /// In en, this message translates to:
  /// **'Both'**
  String get advancedRenameBoth;

  /// Case transformation label
  ///
  /// In en, this message translates to:
  /// **'Case transformation'**
  String get advancedRenameCaseTransformation;

  /// Case transformation option for no change
  ///
  /// In en, this message translates to:
  /// **'No change'**
  String get advancedRenameNoChange;

  /// Case transformation option for title case
  ///
  /// In en, this message translates to:
  /// **'Title Case'**
  String get advancedRenameTitleCase;

  /// Case transformation option for capitalization
  ///
  /// In en, this message translates to:
  /// **'Capitalize'**
  String get advancedRenameCapitalize;

  /// Section header for sequential counter
  ///
  /// In en, this message translates to:
  /// **'Sequential Counter'**
  String get advancedRenameSequentialCounter;

  /// Description of the sequential counter feature
  ///
  /// In en, this message translates to:
  /// **'Append or prepend ordered numbers'**
  String get advancedRenameCounterDescription;

  /// Counter position: suffix
  ///
  /// In en, this message translates to:
  /// **'Suffix (end)'**
  String get advancedRenameSuffix;

  /// Counter position: prefix
  ///
  /// In en, this message translates to:
  /// **'Prefix (start)'**
  String get advancedRenamePrefix;

  /// Label for counter starting value
  ///
  /// In en, this message translates to:
  /// **'Start at'**
  String get advancedRenameStartAt;

  /// Label for counter digit padding
  ///
  /// In en, this message translates to:
  /// **'Digits'**
  String get advancedRenameDigits;

  /// Hint showing an example of digit padding
  ///
  /// In en, this message translates to:
  /// **'e.g. 2 (01)'**
  String get advancedRenameDigitsHint;

  /// Label for counter separator
  ///
  /// In en, this message translates to:
  /// **'Separator'**
  String get advancedRenameSeparator;

  /// Hint showing separator examples
  ///
  /// In en, this message translates to:
  /// **'_ or -'**
  String get advancedRenameSeparatorHint;

  /// Header for the live rename preview
  ///
  /// In en, this message translates to:
  /// **'Live Preview'**
  String get advancedRenameLivePreview;

  /// Action to deselect all preview entries
  ///
  /// In en, this message translates to:
  /// **'Deselect'**
  String get advancedRenameDeselect;

  /// Action to select all preview entries
  ///
  /// In en, this message translates to:
  /// **'Select All'**
  String get advancedRenameSelectAll;

  /// Empty state when no files are selected
  ///
  /// In en, this message translates to:
  /// **'No files selected'**
  String get advancedRenameNoFilesSelected;

  /// Status shown when a rename name conflict exists
  ///
  /// In en, this message translates to:
  /// **'Name conflict detected'**
  String get advancedRenameNameConflictDetected;

  /// Instruction to fix rename errors in the preview
  ///
  /// In en, this message translates to:
  /// **'Check the Preview tab to fix'**
  String get advancedRenameCheckPreviewToFix;

  /// Status shown when the selection is ready to rename
  ///
  /// In en, this message translates to:
  /// **'Ready to rename'**
  String get advancedRenameReadyToRename;

  /// Status label for detected rename errors
  ///
  /// In en, this message translates to:
  /// **'Errors Detected'**
  String get advancedRenameErrorsDetected;

  /// Apply button label for batch rename
  ///
  /// In en, this message translates to:
  /// **'Apply ({count})'**
  String advancedRenameApply(int count);

  /// Validation message for duplicate names within the batch
  ///
  /// In en, this message translates to:
  /// **'Name collision within batch.'**
  String get advancedRenameNameCollisionWithinBatch;

  /// Validation message for a name colliding with an unselected file
  ///
  /// In en, this message translates to:
  /// **'Collides with unselected file.'**
  String get advancedRenameCollidesWithUnselectedFile;

  /// Status showing how many entries are ready to rename
  ///
  /// In en, this message translates to:
  /// **'{valid} ready to rename ({total} total)'**
  String advancedRenameReadyCount(int valid, int total);

  /// Preview status showing ready entries out of total entries
  ///
  /// In en, this message translates to:
  /// **'{valid} of {total} ready'**
  String advancedRenameReadyOfTotal(int valid, int total);

  /// Warning message showing renamed and failed item counts
  ///
  /// In en, this message translates to:
  /// **'Renamed {succeeded} items ({failed} failed).'**
  String advancedRenameRenamedItems(int succeeded, int failed);

  /// Success message showing the number of renamed items
  ///
  /// In en, this message translates to:
  /// **'Successfully renamed {count} items.'**
  String advancedRenameSuccessfullyRenamed(int count);

  /// Pipe-separated full month names used by date rename tokens
  ///
  /// In en, this message translates to:
  /// **'January|February|March|April|May|June|July|August|September|October|November|December'**
  String get advancedRenameMonthsFull;

  /// Pipe-separated abbreviated month names used by date rename tokens
  ///
  /// In en, this message translates to:
  /// **'Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec'**
  String get advancedRenameMonthsAbbr;

  /// Pipe-separated full weekday names used by date rename tokens
  ///
  /// In en, this message translates to:
  /// **'Monday|Tuesday|Wednesday|Thursday|Friday|Saturday|Sunday'**
  String get advancedRenameDaysFull;

  /// Pipe-separated abbreviated weekday names used by date rename tokens
  ///
  /// In en, this message translates to:
  /// **'Mon|Tue|Wed|Thu|Fri|Sat|Sun'**
  String get advancedRenameDaysAbbr;

  /// Status instruction to resolve rename conflicts before applying
  ///
  /// In en, this message translates to:
  /// **'Resolve name conflicts before applying'**
  String get advancedRenameResolveConflicts;

  /// Preview counter showing changed entries out of total
  ///
  /// In en, this message translates to:
  /// **'{changed} of {total}'**
  String advancedRenameChangedCount(int changed, int total);

  /// Section header for automation keyfiles and PIM settings
  ///
  /// In en, this message translates to:
  /// **'Keyfiles & PIM'**
  String get automationKeyfilesPimSectionHeader;

  /// Description of how automation keyfiles and PIM are used for vault unlock
  ///
  /// In en, this message translates to:
  /// **'Stored with the automation password and used the same way for UNLOCK_VAULT, for VeraCrypt/LUKS vaults that need a keyfile or non-default PIM.'**
  String get automationKeyfilesPimDescription;

  /// Button label for saving automation PIM
  ///
  /// In en, this message translates to:
  /// **'Save PIM'**
  String get automationSavePimButton;

  /// Description of the camera automation opt-in
  ///
  /// In en, this message translates to:
  /// **'Lets automation trigger TAKE_PHOTO / START_RECORDING / STOP_RECORDING / START_AUDIO_RECORDING / STOP_AUDIO_RECORDING for this vault. Off by default, even at Full access: a photo needs no on-screen indicator, so this is a separate opt-in.'**
  String get automationCameraDescription;

  /// Dialog title requesting display over other apps permission for camera automation
  ///
  /// In en, this message translates to:
  /// **'Display over other apps'**
  String get automationOverlayPermissionTitle;

  /// Success message shown after saving PIM
  ///
  /// In en, this message translates to:
  /// **'PIM saved'**
  String get automationPimSavedMessage;

  /// Automation action label for importing a folder
  ///
  /// In en, this message translates to:
  /// **'Import folder'**
  String get automationActionImportFolderLabel;

  /// Automation action label for exporting a folder
  ///
  /// In en, this message translates to:
  /// **'Export folder'**
  String get automationActionExportFolderLabel;

  /// Automation action label for taking a photo
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get automationActionTakePhotoLabel;

  /// Automation action label for starting an audio-only recording
  ///
  /// In en, this message translates to:
  /// **'Start audio recording'**
  String get automationActionStartAudioRecordingLabel;

  /// Automation action label for stopping an audio-only recording
  ///
  /// In en, this message translates to:
  /// **'Stop audio recording'**
  String get automationActionStopAudioRecordingLabel;

  /// Section header for basic file properties in the file info sheet
  ///
  /// In en, this message translates to:
  /// **'FILE PROPERTIES'**
  String get filePropertiesSectionHeader;

  /// Label for the full path of a file in the file info sheet
  ///
  /// In en, this message translates to:
  /// **'Full Path'**
  String get fullPathLabel;

  /// Label for the file modification timestamp in the file info sheet
  ///
  /// In en, this message translates to:
  /// **'Modified'**
  String get modifiedLabel;

  /// Label for the parent vault name in the file info sheet
  ///
  /// In en, this message translates to:
  /// **'Vault'**
  String get vaultLabel;

  /// Section header for media dimensions and resolution in the file info sheet
  ///
  /// In en, this message translates to:
  /// **'MEDIA & DIMENSIONS'**
  String get mediaDimensionsSectionHeader;

  /// Label for image/video resolution in the file info sheet
  ///
  /// In en, this message translates to:
  /// **'Resolution'**
  String get resolutionLabel;

  /// Label for media aspect ratio in the file info sheet
  ///
  /// In en, this message translates to:
  /// **'Aspect Ratio'**
  String get aspectRatioLabel;

  /// Label for the media format or MIME type in the file info sheet
  ///
  /// In en, this message translates to:
  /// **'Format'**
  String get formatLabel;

  /// Section header for EXIF and camera metadata in the file info sheet
  ///
  /// In en, this message translates to:
  /// **'EXIF & CAMERA DATA'**
  String get exifCameraDataSectionHeader;

  /// Label for camera model in EXIF metadata
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get cameraLabel;

  /// Label for lens model in EXIF metadata
  ///
  /// In en, this message translates to:
  /// **'Lens'**
  String get lensLabel;

  /// Label for photo date taken in EXIF metadata
  ///
  /// In en, this message translates to:
  /// **'Date Taken'**
  String get dateTakenLabel;

  /// Label for shutter speed / exposure time in EXIF metadata
  ///
  /// In en, this message translates to:
  /// **'Shutter Speed'**
  String get shutterSpeedLabel;

  /// Label for lens aperture in EXIF metadata
  ///
  /// In en, this message translates to:
  /// **'Aperture'**
  String get apertureLabel;

  /// Label for camera ISO sensitivity in EXIF metadata
  ///
  /// In en, this message translates to:
  /// **'ISO'**
  String get isoLabel;

  /// Label for lens focal length in EXIF metadata
  ///
  /// In en, this message translates to:
  /// **'Focal Length'**
  String get focalLengthLabel;

  /// Label for camera flash setting in EXIF metadata
  ///
  /// In en, this message translates to:
  /// **'Flash'**
  String get flashLabel;

  /// Label for editing software in EXIF metadata
  ///
  /// In en, this message translates to:
  /// **'Software'**
  String get softwareLabel;

  /// Label for GPS coordinates in EXIF metadata
  ///
  /// In en, this message translates to:
  /// **'GPS Location'**
  String get gpsLocationLabel;

  /// Section header for file checksum and integrity in the file info sheet
  ///
  /// In en, this message translates to:
  /// **'INTEGRITY & CHECKSUM'**
  String get integrityChecksumSectionHeader;

  /// Progress text shown while calculating file SHA-256 hash
  ///
  /// In en, this message translates to:
  /// **'Computing hash…'**
  String get computingHashMessage;

  /// Button to copy the diagnostics report to clipboard
  ///
  /// In en, this message translates to:
  /// **'Copy Diagnostics'**
  String get copyDiagnosticsButton;

  /// Badge label indicating hardware acceleration is active
  ///
  /// In en, this message translates to:
  /// **'HW ACCELERATED'**
  String get hwAcceleratedBadge;

  /// Badge label indicating software decoder is active
  ///
  /// In en, this message translates to:
  /// **'SW DECODER'**
  String get swDecoderBadge;

  /// Section header for video decoder and hardware info
  ///
  /// In en, this message translates to:
  /// **'VIDEO DECODER & HARDWARE'**
  String get videoDecoderHardwareSection;

  /// Label for decoder name
  ///
  /// In en, this message translates to:
  /// **'Decoder Name'**
  String get decoderNameLabel;

  /// Label for acceleration type
  ///
  /// In en, this message translates to:
  /// **'Acceleration'**
  String get accelerationLabel;

  /// Status text for direct GPU hardware acceleration
  ///
  /// In en, this message translates to:
  /// **'Hardware (GPU Direct)'**
  String get hardwareGpuDirect;

  /// Status text for CPU software decoder fallback
  ///
  /// In en, this message translates to:
  /// **'Software (CPU Fallback)'**
  String get softwareCpuFallback;

  /// Generic unknown indicator
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get unknownValue;

  /// Label for video framerate
  ///
  /// In en, this message translates to:
  /// **'Framerate'**
  String get framerateLabel;

  /// Status when framerate is variable or unknown
  ///
  /// In en, this message translates to:
  /// **'Variable / Unknown'**
  String get variableOrUnknown;

  /// Label for video codec / MIME
  ///
  /// In en, this message translates to:
  /// **'Video Codec'**
  String get videoCodecLabel;

  /// Status text when format is auto-detected
  ///
  /// In en, this message translates to:
  /// **'Auto-detected'**
  String get autoDetected;

  /// Label for video color format
  ///
  /// In en, this message translates to:
  /// **'Color Format'**
  String get colorFormatLabel;

  /// Label for decoder initialization latency
  ///
  /// In en, this message translates to:
  /// **'Init Latency'**
  String get initLatencyLabel;

  /// Section header for audio decoder and engine
  ///
  /// In en, this message translates to:
  /// **'AUDIO ENGINE'**
  String get audioEngineSection;

  /// Label for audio decoder
  ///
  /// In en, this message translates to:
  /// **'Audio Decoder'**
  String get audioDecoderLabel;

  /// Label for audio codec
  ///
  /// In en, this message translates to:
  /// **'Audio Codec'**
  String get audioCodecLabel;

  /// Section header for playback pipeline and buffer health
  ///
  /// In en, this message translates to:
  /// **'PIPELINE & HEALTH'**
  String get pipelineHealthSection;

  /// Label for playback state
  ///
  /// In en, this message translates to:
  /// **'Playback State'**
  String get playbackStateLabel;

  /// Label for decrypted buffer duration
  ///
  /// In en, this message translates to:
  /// **'Decrypted Buffer'**
  String get decryptedBufferLabel;

  /// Duration of buffer cached in seconds
  ///
  /// In en, this message translates to:
  /// **'{seconds} s cached'**
  String secondsCached(String seconds);

  /// Label for dropped video frames count
  ///
  /// In en, this message translates to:
  /// **'Dropped Frames'**
  String get droppedFramesLabel;

  /// Count of frames
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 frame} other{{count} frames}}'**
  String nFrames(num count);

  /// Label for source storage pipeline
  ///
  /// In en, this message translates to:
  /// **'Source Storage'**
  String get sourceStorageLabel;

  /// Source storage detail showing JNI stream and volume id
  ///
  /// In en, this message translates to:
  /// **'Direct C++ JNI Stream (volId={volId})'**
  String directJniStreamSource(int volId);

  /// Bottom nav label for the local storage browsing tab
  ///
  /// In en, this message translates to:
  /// **'Files'**
  String get filesTabLabel;

  /// Body text asking for storage permission in the local files tab
  ///
  /// In en, this message translates to:
  /// **'Allow access to browse files on your device.'**
  String get filesPermissionMessage;

  /// Empty state message for an empty folder
  ///
  /// In en, this message translates to:
  /// **'This folder is empty.'**
  String get filesEmptyMessage;

  /// Snackbar after a failed delete
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t delete'**
  String get filesDeleteFailed;

  /// AppBar title for the Header Backup & Restore utility
  ///
  /// In en, this message translates to:
  /// **'Header Backup'**
  String get toolHeaderBackupTitle;

  /// Tool card subtitle for the Header Backup & Restore utility
  ///
  /// In en, this message translates to:
  /// **'Back up or restore container headers & vault configs'**
  String get toolHeaderBackupSubtitle;

  /// Segment button label to select export/backup mode
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get headerBackupModeExport;

  /// Segment button label to select restore mode
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get headerBackupModeRestore;

  /// Prompt when selecting a container or folder vault to back up
  ///
  /// In en, this message translates to:
  /// **'Pick what you want to back up.'**
  String get headerBackupPickExportTarget;

  /// Prompt when selecting a target container or folder vault to restore onto
  ///
  /// In en, this message translates to:
  /// **'Pick what you want to restore a backup onto.'**
  String get headerBackupPickRestoreTarget;

  /// Option tile subtitle listing supported container formats
  ///
  /// In en, this message translates to:
  /// **'VeraCrypt, LUKS1, or LUKS2'**
  String get headerBackupTargetContainerSubtitle;

  /// Option tile subtitle listing supported folder vault formats
  ///
  /// In en, this message translates to:
  /// **'gocryptfs, CryFS, or Cryptomator'**
  String get headerBackupTargetFolderSubtitle;

  /// Informational banner on why backing up header/config is critical
  ///
  /// In en, this message translates to:
  /// **'A container\'s header holds its key material. If it\'s lost (bad sectors, failed write), the data is unrecoverable even if intact. Folder vaults keep this in one small config file in the root. Store the backup separately from the container.'**
  String get headerBackupExportInfoBanner;

  /// Warning informational banner about overwriting headers during restore
  ///
  /// In en, this message translates to:
  /// **'Restoring overwrites the target\'s header (or config file) with the backup. The backup is verified for this format first, but check you\'ve picked the right target.'**
  String get headerBackupRestoreInfoBanner;

  /// Warning shown when attempting to export the header of an unhealthy container
  ///
  /// In en, this message translates to:
  /// **'This container isn\'t healthy ({diagnosis}); the backup will carry the same problem. Run Check & Repair first, or back up anyway if this is your only chance.'**
  String headerBackupUnhealthyExportWarning(String diagnosis);

  /// Button label to force a backup despite container issues
  ///
  /// In en, this message translates to:
  /// **'Back up anyway'**
  String get headerBackupBackUpAnyway;

  /// Button label to initiate container header export
  ///
  /// In en, this message translates to:
  /// **'Export header'**
  String get headerBackupExportHeader;

  /// Success banner shown after the backup file has been saved
  ///
  /// In en, this message translates to:
  /// **'Backup saved. Store it separately from the container.'**
  String get headerBackupSavedBanner;

  /// Button label to pick destination and save the generated backup
  ///
  /// In en, this message translates to:
  /// **'Save backup file'**
  String get headerBackupSaveBackupFile;

  /// Button label to open file picker for a backup file to restore
  ///
  /// In en, this message translates to:
  /// **'Pick backup file'**
  String get headerBackupPickBackupFile;

  /// Error when restoring a folder vault backup to a container target
  ///
  /// In en, this message translates to:
  /// **'This backup is for a folder vault, but the target is a container file.'**
  String get headerBackupMismatchFolderVaultError;

  /// Error when restoring a container file backup to a folder vault target
  ///
  /// In en, this message translates to:
  /// **'This backup is for a container file, but the target is a folder vault.'**
  String get headerBackupMismatchContainerFileError;

  /// Success banner shown after successfully restoring a header
  ///
  /// In en, this message translates to:
  /// **'Header restored.'**
  String get headerBackupRestoredSuccess;

  /// Button label to apply/write the restored backup
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get headerBackupRestore;

  /// Timestamp label in backup summary
  ///
  /// In en, this message translates to:
  /// **'backed up {date}'**
  String headerBackupBackedUpAt(String date);

  /// Placeholder text shown when log panel has no output
  ///
  /// In en, this message translates to:
  /// **'Console log output remains idle...'**
  String get headerBackupLogIdle;

  /// App bar title for the composite container creation screen
  ///
  /// In en, this message translates to:
  /// **'Create Composite Container'**
  String get compositeCreateScreenTitle;

  /// Fallback progress text when processing an operation
  ///
  /// In en, this message translates to:
  /// **'Processing…'**
  String get compositeProcessingStatus;

  /// Header title displaying the number of selected carrier files
  ///
  /// In en, this message translates to:
  /// **'Carrier Files ({count})'**
  String compositeCarrierFilesCountHeader(int count);

  /// Title for the file picker action list tile
  ///
  /// In en, this message translates to:
  /// **'Add Carrier Files'**
  String get compositeAddCarrierFilesTitle;

  /// Subtitle describing allowed carrier file types
  ///
  /// In en, this message translates to:
  /// **'Pick images, videos, audio, or documents'**
  String get compositeAddCarrierFilesSubtitle;

  /// Button label to launch file picker
  ///
  /// In en, this message translates to:
  /// **'Browse'**
  String get compositeBrowseButtonLabel;

  /// Subtitle for a carrier showing detected format and allocatable bytes
  ///
  /// In en, this message translates to:
  /// **'{format} • Allocatable: {size}'**
  String compositeCarrierAllocatableSubtitle(String format, String size);

  /// Subtitle when a carrier file is still being profiled
  ///
  /// In en, this message translates to:
  /// **'Analyzing…'**
  String get compositeCarrierAnalyzingStatus;

  /// Section header for composite capacity metrics
  ///
  /// In en, this message translates to:
  /// **'Total Usable Capacity'**
  String get compositeTotalUsableCapacityHeader;

  /// Subtitle describing distributed capacity alignment
  ///
  /// In en, this message translates to:
  /// **'Distributed across {count} files (aligned to 512B sectors)'**
  String compositeCapacityDistributedSubtitle(int count);

  /// Label for the PIM text input field
  ///
  /// In en, this message translates to:
  /// **'PIM (Personal Iteration Multiplier)'**
  String get compositePimFieldLabel;

  /// Title for switch to remember composite container
  ///
  /// In en, this message translates to:
  /// **'Remember this container'**
  String get compositeRememberContainerTitle;

  /// Subtitle explaining what remembering the container does
  ///
  /// In en, this message translates to:
  /// **'Pin it to the dashboard to skip re-picking these files. Which files are linked is stored encrypted on this device.'**
  String get compositeRememberContainerSubtitle;

  /// Section header for encryption and filesystem options
  ///
  /// In en, this message translates to:
  /// **'Encryption & Filesystem'**
  String get compositeEncryptionAndFilesystemHeader;

  /// Label for the encryption algorithm selector
  ///
  /// In en, this message translates to:
  /// **'Encryption Algorithm'**
  String get compositeEncryptionAlgorithmLabel;

  /// Label for the hash algorithm selector
  ///
  /// In en, this message translates to:
  /// **'Hash Algorithm (KDF)'**
  String get compositeHashAlgorithmLabel;

  /// Label for the filesystem type dropdown
  ///
  /// In en, this message translates to:
  /// **'Filesystem Type'**
  String get compositeFilesystemTypeLabel;

  /// Title for quick format switch
  ///
  /// In en, this message translates to:
  /// **'Quick Format'**
  String get compositeQuickFormatTitle;

  /// Subtitle explaining quick format
  ///
  /// In en, this message translates to:
  /// **'Skips zero-filling carrier allocated space'**
  String get compositeQuickFormatSubtitle;

  /// Button label to start composite container creation
  ///
  /// In en, this message translates to:
  /// **'Create Container'**
  String get compositeCreateContainerButton;

  /// Snackbar message shown on container creation success
  ///
  /// In en, this message translates to:
  /// **'Composite Container Created Successfully!'**
  String get compositeCreateSuccessMessage;

  /// Default display name when mounting an existing composite container
  ///
  /// In en, this message translates to:
  /// **'Composite Container ({count} files)'**
  String compositeDefaultContainerName(int count);

  /// Bottom button prompt to switch to unlock flow
  ///
  /// In en, this message translates to:
  /// **'Already have a composite container? Unlock & Mount'**
  String get compositeAlreadyHaveUnlockPrompt;

  /// Badge text for a composite container with multiple carrier files
  ///
  /// In en, this message translates to:
  /// **'Composite ({count} carriers)'**
  String compositeBadgeMultipleCarriers(int count);

  /// Badge text when only one composite carrier has been selected
  ///
  /// In en, this message translates to:
  /// **'Composite Carrier (1 selected)'**
  String get compositeBadgeSingleCarrier;

  /// Badge text for composite container format
  ///
  /// In en, this message translates to:
  /// **'Composite Container'**
  String get compositeBadgeDefault;

  /// Banner message when only 1 carrier of a composite container was picked
  ///
  /// In en, this message translates to:
  /// **'Composite carrier detected. All carrier files are needed to unlock.'**
  String get compositeSingleCarrierWarningBanner;

  /// Title shown when one or more carrier files can no longer be accessed
  ///
  /// In en, this message translates to:
  /// **'Composite Carriers Missing'**
  String get compositeCarriersMissingTitle;

  /// Explanation text when carrier files are missing
  ///
  /// In en, this message translates to:
  /// **'One or more carrier files were moved or are inaccessible.'**
  String get compositeCarriersMissingExplanation;

  /// Button to relocate or reselect missing carrier files
  ///
  /// In en, this message translates to:
  /// **'Relocate Carrier Files'**
  String get compositeRelocateCarriersButton;

  /// Tooltip for the quick password generator icon button
  ///
  /// In en, this message translates to:
  /// **'Generate strong password'**
  String get generateStrongPasswordTooltip;

  /// Label for the default 32 KiB block size option in CryFS
  ///
  /// In en, this message translates to:
  /// **'32 KiB (default)'**
  String get cryfsBlockSizeDefaultLabel;

  /// Subtitle on the hidden volume switch informing that setup is in the following step
  ///
  /// In en, this message translates to:
  /// **'Hidden volume parameters are set in the next step.'**
  String get hiddenVolumeConfiguredInNextStepNotice;

  /// Informational banner on the hidden volume wizard step
  ///
  /// In en, this message translates to:
  /// **'A hidden volume lives in the outer volume\'s free space. Its password and keyfiles MUST differ from the outer volume\'s.'**
  String get hiddenVolumeExplanationBanner;

  /// Section header for hidden volume passwords and keyfiles
  ///
  /// In en, this message translates to:
  /// **'Hidden Volume Credentials'**
  String get hiddenVolumeCredentialsSectionHeader;

  /// Section header for hidden volume capacity, cipher, and filesystem
  ///
  /// In en, this message translates to:
  /// **'Hidden Volume Size & Format'**
  String get hiddenVolumeSizeAndFormatSectionHeader;

  /// Title for the setting that enables Android share sheet integration
  ///
  /// In en, this message translates to:
  /// **'Share Sheet Integration'**
  String get shareSheetIntegrationTitle;

  /// Subtitle describing the share sheet integration toggle
  ///
  /// In en, this message translates to:
  /// **'Let other apps share files into a vault via Android\'s Share menu.'**
  String get shareSheetIntegrationSubtitle;

  /// Snackbar error shown when toggling share sheet integration fails
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t update Share Sheet Integration.'**
  String get shareSheetIntegrationUpdateErrorMessage;

  /// Settings switch title for automatically re-locking a vault after importing shared files
  ///
  /// In en, this message translates to:
  /// **'Auto-Lock After Share Import'**
  String get autoLockOnShareImportTitle;

  /// Settings switch subtitle explaining that vaults unlocked for a share import will be locked again once the import finishes
  ///
  /// In en, this message translates to:
  /// **'Re-lock a vault that was unlocked only to import a shared file'**
  String get autoLockOnShareImportSubtitle;

  /// Warning shown when a pending share intent has expired
  ///
  /// In en, this message translates to:
  /// **'Nothing to import -- the share request expired.'**
  String get shareImportExpiredMessage;

  /// Default source display name for file import operations originating from the share sheet
  ///
  /// In en, this message translates to:
  /// **'Shared file'**
  String get sharedFileDefaultDisplayName;

  /// Notification snackbar indicating shared files are being imported into a vault
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Importing 1 file into {destination}} other{Importing {count} files into {destination}}}'**
  String importingSharedFilesMessage(int count, String destination);

  /// Notification snackbar shown after a file shared in from another app was saved to local device storage (Mask Mode decoy identity, not a vault)
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Saved 1 file to {destination}} other{Saved {count} files to {destination}}}'**
  String sharedFileSavedMessage(int count, String destination);

  /// Notification snackbar shown when a file shared in from another app could not be saved to local device storage
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the shared file.'**
  String get sharedFileSaveFailedMessage;

  /// App bar title on the share destination selection sheet
  ///
  /// In en, this message translates to:
  /// **'Save to Vault'**
  String get saveToVaultTitle;

  /// Empty state prompt when no vaults exist to receive shared files
  ///
  /// In en, this message translates to:
  /// **'No vaults yet. Add one from the dashboard first.'**
  String get noVaultsAvailableAddFromDashboardPrompt;

  /// Status subtitle for an unlocked/mounted vault
  ///
  /// In en, this message translates to:
  /// **'Unlocked'**
  String get vaultStatusUnlocked;

  /// Status subtitle indicating a vault is locked
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get vaultStatusLocked;

  /// Section header for adjusting carrier file growth ratio
  ///
  /// In en, this message translates to:
  /// **'Stealth & Capacity'**
  String get compositeCarrierGrowthSectionHeader;

  /// Label for the slider controlling how much carrier files expand
  ///
  /// In en, this message translates to:
  /// **'Carrier File Growth'**
  String get compositeCarrierGrowthSliderTitle;

  /// Percentage badge showing growth per carrier file
  ///
  /// In en, this message translates to:
  /// **'+{percent}% per file'**
  String compositeCarrierGrowthPercentLabel(int percent);

  /// Help text explaining ultra stealth setting
  ///
  /// In en, this message translates to:
  /// **'Ultra Stealth (~5%): Files barely expand. Completely indistinguishable from natural camera sensor variance.'**
  String get compositeCarrierGrowthUltraStealthDesc;

  /// Help text explaining recommended setting
  ///
  /// In en, this message translates to:
  /// **'Recommended (~10%): Balances stealth with good usable vault capacity.'**
  String get compositeCarrierGrowthRecommendedDesc;

  /// Help text explaining high capacity setting
  ///
  /// In en, this message translates to:
  /// **'High Capacity (~20%+): Maximizes vault space, but carrier files expand noticeably.'**
  String get compositeCarrierGrowthHighCapacityDesc;

  /// Title for the Emergency Panic & Duress settings screen and entry tile
  ///
  /// In en, this message translates to:
  /// **'Emergency Panic & Duress'**
  String get emergencyPanicTitle;

  /// Subtitle for the Emergency Panic & Duress entry tile in Security settings
  ///
  /// In en, this message translates to:
  /// **'Panic triggers, Quick Settings tile, PanicKit, and duress unlock'**
  String get emergencyPanicSubtitle;

  /// Section header for panic purge severity tiers
  ///
  /// In en, this message translates to:
  /// **'Panic Purge Level'**
  String get sectionPanicTiers;

  /// Label for Tier 1 panic purge
  ///
  /// In en, this message translates to:
  /// **'Level 1: Session Purge'**
  String get panicTierSessionLabel;

  /// Subtitle describing Level 1 panic purge
  ///
  /// In en, this message translates to:
  /// **'Unmount vaults, zero memory, purge remembered passwords'**
  String get panicTierSessionSubtitle;

  /// Label for Tier 2 panic purge
  ///
  /// In en, this message translates to:
  /// **'Level 2: Credential Purge'**
  String get panicTierCredentialLabel;

  /// Subtitle describing Level 2 panic purge
  ///
  /// In en, this message translates to:
  /// **'Wipe vault list, reset master lock and settings, purge Keystore'**
  String get panicTierCredentialSubtitle;

  /// Label for Tier 3 panic purge
  ///
  /// In en, this message translates to:
  /// **'Level 3: Nuclear Wipe'**
  String get panicTierNuclearLabel;

  /// Subtitle describing Level 3 panic purge
  ///
  /// In en, this message translates to:
  /// **'Zero-fill and shred all app storage, then request uninstall'**
  String get panicTierNuclearSubtitle;

  /// Switch title for enabling the Quick Settings emergency panic tile
  ///
  /// In en, this message translates to:
  /// **'Quick Settings Tile'**
  String get panicQuickTileTitle;

  /// Switch subtitle for the Quick Settings emergency panic tile
  ///
  /// In en, this message translates to:
  /// **'Arm the system Quick Settings tile to immediately trigger the configured panic level'**
  String get panicQuickTileSubtitle;

  /// Title of the manual panic purge trigger action
  ///
  /// In en, this message translates to:
  /// **'Trigger Panic Now'**
  String get triggerPanicNowTitle;

  /// Subtitle of the manual panic purge trigger action
  ///
  /// In en, this message translates to:
  /// **'Immediately execute the configured panic purge level'**
  String get triggerPanicNowSubtitle;

  /// Confirmation dialog title before manually executing emergency panic
  ///
  /// In en, this message translates to:
  /// **'Trigger Emergency Panic?'**
  String get triggerPanicConfirmTitle;

  /// Confirmation dialog body before manually executing emergency panic
  ///
  /// In en, this message translates to:
  /// **'Runs {tier} immediately. Open containers and credentials are purged per this level.'**
  String triggerPanicConfirmMessage(String tier);

  /// Confirmation button label to execute emergency panic
  ///
  /// In en, this message translates to:
  /// **'Trigger Panic'**
  String get triggerPanicButton;

  /// Section header for the boot-triggered panic wipe setting
  ///
  /// In en, this message translates to:
  /// **'Wipe on Reboot'**
  String get sectionPanicBootTrigger;

  /// Label for selecting which security tier/level triggers on device boot.
  ///
  /// In en, this message translates to:
  /// **'Level to Run on Reboot'**
  String get panicBootTriggerLevelLabel;

  /// Title for the toggle to enable the boot trigger.
  ///
  /// In en, this message translates to:
  /// **'Arm for Next Boot'**
  String get panicBootTriggerArmTitle;

  /// Subtitle when the boot trigger is active.
  ///
  /// In en, this message translates to:
  /// **'Armed — {tier} runs on the next boot, then disarms'**
  String panicBootTriggerArmedSubtitle(Object tier);

  /// Subtitle when the boot trigger is disabled.
  ///
  /// In en, this message translates to:
  /// **'Off — rebooting this device behaves normally'**
  String get panicBootTriggerDisarmedSubtitle;

  /// Confirmation dialog title.
  ///
  /// In en, this message translates to:
  /// **'Arm Wipe on Reboot?'**
  String get panicBootTriggerConfirmTitle;

  /// Confirmation dialog body explaining how the boot trigger works.
  ///
  /// In en, this message translates to:
  /// **'On the next boot — including a normal restart or automatic update — {tier} runs automatically before you open the app. It fires once, then disarms.'**
  String panicBootTriggerConfirmMessage(Object tier);

  /// Action button to confirm arming the trigger.
  ///
  /// In en, this message translates to:
  /// **'Arm'**
  String get panicBootTriggerArmButton;

  /// Snackbar message after successfully arming.
  ///
  /// In en, this message translates to:
  /// **'Boot trigger armed'**
  String get panicBootTriggerArmedSuccessMessage;

  /// Snackbar message after successfully disarming.
  ///
  /// In en, this message translates to:
  /// **'Boot trigger disarmed'**
  String get panicBootTriggerDisarmedSuccessMessage;

  /// Section header for PanicKit external trigger app settings
  ///
  /// In en, this message translates to:
  /// **'PanicKit Responder'**
  String get sectionPanicKit;

  /// Switch subtitle for PanicKit responder
  ///
  /// In en, this message translates to:
  /// **'Let paired panic apps (e.g. Ripple, Wasted) trigger panic'**
  String get panicKitEnableSubtitle;

  /// Switch title to enforce sender package and certificate signature verification
  ///
  /// In en, this message translates to:
  /// **'Enforce App Pairing'**
  String get panicKitEnforcePairingTitle;

  /// Switch subtitle for PanicKit pairing enforcement
  ///
  /// In en, this message translates to:
  /// **'Verify package identity and SHA-256 certificate digest on every trigger'**
  String get panicKitEnforcePairingSubtitle;

  /// Label for the paired PanicKit trigger app package
  ///
  /// In en, this message translates to:
  /// **'Paired Trigger App'**
  String get panicKitPairedAppLabel;

  /// Status text when no external PanicKit trigger app has been paired
  ///
  /// In en, this message translates to:
  /// **'No trigger app paired'**
  String get panicKitNoAppPaired;

  /// Button label to disconnect the currently paired PanicKit trigger
  ///
  /// In en, this message translates to:
  /// **'Unpair'**
  String get panicKitUnpairButton;

  /// Snackbar confirming the PanicKit trigger was unpaired
  ///
  /// In en, this message translates to:
  /// **'PanicKit trigger unpaired'**
  String get panicKitUnpairSuccess;

  /// Section header for master lock screen duress settings
  ///
  /// In en, this message translates to:
  /// **'Master Lock Duress'**
  String get sectionDuressUnlock;

  /// List tile title for the duress password setup
  ///
  /// In en, this message translates to:
  /// **'Duress Password'**
  String get duressPasswordTitle;

  /// Subtitle when a duress password is set
  ///
  /// In en, this message translates to:
  /// **'Active — entering this password on the lock screen triggers duress'**
  String get duressPasswordConfiguredSubtitle;

  /// Subtitle when no duress password is configured
  ///
  /// In en, this message translates to:
  /// **'Enter a distinct password on the lock screen to trigger emergency actions'**
  String get duressPasswordNotConfiguredSubtitle;

  /// Button to remove the configured duress password
  ///
  /// In en, this message translates to:
  /// **'Remove Duress Password'**
  String get removeDuressPasswordButton;

  /// Snackbar confirming duress password setup
  ///
  /// In en, this message translates to:
  /// **'Duress password configured'**
  String get duressPasswordSetSuccess;

  /// Snackbar confirming duress password removal
  ///
  /// In en, this message translates to:
  /// **'Duress password removed'**
  String get duressPasswordRemovedSuccess;

  /// List tile title for the duress PIN setup
  ///
  /// In en, this message translates to:
  /// **'Duress PIN'**
  String get duressPinConfiguredTitle;

  /// Subtitle when a duress PIN is set
  ///
  /// In en, this message translates to:
  /// **'Active — entering this PIN on the keypad triggers duress'**
  String get duressPinConfiguredSubtitle;

  /// Subtitle when no duress PIN is configured
  ///
  /// In en, this message translates to:
  /// **'Enter a distinct PIN on the keypad to trigger emergency actions'**
  String get duressPinNotConfiguredSubtitle;

  /// Button to remove the configured duress PIN
  ///
  /// In en, this message translates to:
  /// **'Remove Duress PIN'**
  String get removeDuressPinButton;

  /// Snackbar confirming duress PIN setup
  ///
  /// In en, this message translates to:
  /// **'Duress PIN configured'**
  String get duressPinSetSuccess;

  /// Snackbar confirming duress PIN removal
  ///
  /// In en, this message translates to:
  /// **'Duress PIN removed'**
  String get duressPinRemovedSuccess;

  /// List tile title for the duress pattern setup
  ///
  /// In en, this message translates to:
  /// **'Duress Pattern'**
  String get duressPatternTitle;

  /// Subtitle when a duress pattern is set
  ///
  /// In en, this message translates to:
  /// **'Active — drawing this pattern triggers duress'**
  String get duressPatternConfiguredSubtitle;

  /// Subtitle when no duress pattern is configured
  ///
  /// In en, this message translates to:
  /// **'Draw a distinct pattern on the lock screen to trigger emergency actions'**
  String get duressPatternNotConfiguredSubtitle;

  /// Button to remove the configured duress pattern
  ///
  /// In en, this message translates to:
  /// **'Remove Duress Pattern'**
  String get removeDuressPatternButton;

  /// Snackbar confirming duress pattern setup
  ///
  /// In en, this message translates to:
  /// **'Duress pattern configured'**
  String get duressPatternSetSuccess;

  /// Snackbar confirming duress pattern removal
  ///
  /// In en, this message translates to:
  /// **'Duress pattern removed'**
  String get duressPatternRemovedSuccess;

  /// Error shown when setting a duress password identical to master password
  ///
  /// In en, this message translates to:
  /// **'Duress password cannot match master password'**
  String get duressMatchesMasterPasswordError;

  /// Inline error on the PIN dialpad when duress PIN matches master PIN
  ///
  /// In en, this message translates to:
  /// **'Cannot match master PIN'**
  String get duressMatchesMasterPinError;

  /// Inline error on the pattern grid when duress pattern matches master pattern
  ///
  /// In en, this message translates to:
  /// **'Cannot match master pattern'**
  String get duressMatchesMasterPatternError;

  /// Error shown when setting a master password identical to duress password
  ///
  /// In en, this message translates to:
  /// **'Master password cannot match duress password'**
  String get masterMatchesDuressPasswordError;

  /// Inline error on the PIN dialpad when master PIN matches duress PIN
  ///
  /// In en, this message translates to:
  /// **'Cannot match duress PIN'**
  String get masterMatchesDuressPinError;

  /// Inline error on the pattern grid when master pattern matches duress pattern
  ///
  /// In en, this message translates to:
  /// **'Cannot match duress pattern'**
  String get masterMatchesDuressPatternError;

  /// Tool card title for creating or opening composite containers
  ///
  /// In en, this message translates to:
  /// **'Composite Container'**
  String get toolCompositeContainerTitle;

  /// Tool card subtitle for composite containers
  ///
  /// In en, this message translates to:
  /// **'Embed and mount an encrypted vault across multiple media files'**
  String get toolCompositeContainerSubtitle;

  /// Snackbar warning when trying to change password of a composite container
  ///
  /// In en, this message translates to:
  /// **'Password change is not supported for composite containers'**
  String get compositePasswordChangeNotSupportedMessage;

  /// Error when unlocking a composite container with no carrier files
  ///
  /// In en, this message translates to:
  /// **'No carrier files found for composite container'**
  String get compositeNoCarrierFilesFoundError;

  /// Error when unlocking composite container fails
  ///
  /// In en, this message translates to:
  /// **'Incorrect credentials or carrier set mismatch'**
  String get compositeIncorrectCredentialsOrCarrierMismatchError;

  /// Error message when unlocking container fails
  ///
  /// In en, this message translates to:
  /// **'Incorrect credentials or invalid container'**
  String get incorrectCredentialsOrInvalidContainer;

  /// Option title for repairing a directory-based vault
  ///
  /// In en, this message translates to:
  /// **'Folder Vault'**
  String get repairTargetFolderVaultOption;

  /// Subtitle listing supported folder vault formats
  ///
  /// In en, this message translates to:
  /// **'gocryptfs, CryFS, or Cryptomator'**
  String get repairTargetFolderVaultSubtitle;

  /// Status when folder vault deep scan verifies successfully
  ///
  /// In en, this message translates to:
  /// **'No problems found -- every file\'s contents verified.'**
  String get repairFolderVaultHealthyDeepScan;

  /// Status when structure is healthy but content has not been checked
  ///
  /// In en, this message translates to:
  /// **'No structural problems. Run a deep scan with the password to verify file contents too.'**
  String get repairFolderVaultHealthyStructureOnly;

  /// Pluralized issue count in folder vault report
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 issue found} other{{count} issues found}}'**
  String repairFolderVaultIssuesCount(num count);

  /// Appended when issues were checked on structure only
  ///
  /// In en, this message translates to:
  /// **' (structure only -- run a deep scan for a full content check)'**
  String get repairFolderVaultStructureOnlySuffix;

  /// Button label to run a full content verification scan
  ///
  /// In en, this message translates to:
  /// **'Deep scan with password'**
  String get repairDeepScanWithPasswordButton;

  /// Summary of repairs performed on a folder vault
  ///
  /// In en, this message translates to:
  /// **'Repair summary: {fixed} fixed, {recovered} recovered to /LOST+FOUND, {removed} cleaned up.'**
  String repairFolderVaultSummary(
    Object fixed,
    Object recovered,
    Object removed,
  );

  /// Button to trigger repair actions on an unhealthy folder vault
  ///
  /// In en, this message translates to:
  /// **'Repair & Recover Vault'**
  String get repairAndRecoverVaultButton;

  /// Button to re-run repair diagnostics
  ///
  /// In en, this message translates to:
  /// **'Scan again'**
  String get repairScanAgainButton;

  /// Snackbar shown after panic purge finishes
  ///
  /// In en, this message translates to:
  /// **'Panic purge completed ({count} locked).'**
  String panicPurgeCompletedMessage(Object count);

  /// Error when USB permission request is denied
  ///
  /// In en, this message translates to:
  /// **'USB permission required'**
  String get usbPermissionRequiredError;

  /// Tooltip for floating action button to scroll logcat to bottom
  ///
  /// In en, this message translates to:
  /// **'Scroll to bottom'**
  String get logcatScrollToBottomTooltip;

  /// Line counter badge in logcat screen
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 line} other{{count} lines}}'**
  String logcatLinesCount(num count);

  /// Error when carrier files do not have enough allocatable space
  ///
  /// In en, this message translates to:
  /// **'Allocatable space is too small (minimum 300 KB required)'**
  String get compositeSpaceTooSmallError;

  /// Status message while creating a composite container
  ///
  /// In en, this message translates to:
  /// **'Initializing composite VeraCrypt volume…'**
  String get compositeInitializingStatusMessage;

  /// Error when creating composite container fails
  ///
  /// In en, this message translates to:
  /// **'Failed creating composite container'**
  String get compositeCreationFailedError;

  /// Error when attempting to unlock with no carriers selected
  ///
  /// In en, this message translates to:
  /// **'Please select carrier files first'**
  String get compositeSelectCarriersFirstError;

  /// Error when neither password nor keyfile was provided
  ///
  /// In en, this message translates to:
  /// **'Password or keyfile is required'**
  String get compositePasswordOrKeyfileRequiredError;

  /// Status message while mounting composite container
  ///
  /// In en, this message translates to:
  /// **'Mounting composite volume…'**
  String get compositeMountingStatusMessage;

  /// Error when unlocking composite container fails
  ///
  /// In en, this message translates to:
  /// **'Authentication failed or carrier set mismatch'**
  String get compositeAuthFailedOrCarrierMismatchError;

  /// Menu option for columned list layout mode
  ///
  /// In en, this message translates to:
  /// **'Columned List'**
  String get layoutModeColumnedList;

  /// Settings option label for choosing how long file names are displayed
  ///
  /// In en, this message translates to:
  /// **'Long File Names'**
  String get longFileNameDisplayLabel;

  /// Option label: ellipsize the beginning of long file names
  ///
  /// In en, this message translates to:
  /// **'Ellipsize start'**
  String get longFileNameEllipsizeStartLabel;

  /// Option description: ellipsize the beginning of long file names
  ///
  /// In en, this message translates to:
  /// **'Trims the start of long names; the end and extension stay visible.'**
  String get longFileNameEllipsizeStartDesc;

  /// Option label: ellipsize the middle of long file names
  ///
  /// In en, this message translates to:
  /// **'Ellipsize middle'**
  String get longFileNameEllipsizeMiddleLabel;

  /// Option description: ellipsize the middle of long file names
  ///
  /// In en, this message translates to:
  /// **'Trims the middle of long names; the start and extension stay visible.'**
  String get longFileNameEllipsizeMiddleDesc;

  /// Option label: ellipsize the end of long file names
  ///
  /// In en, this message translates to:
  /// **'Ellipsize end'**
  String get longFileNameEllipsizeEndLabel;

  /// Option description: ellipsize the end of long file names
  ///
  /// In en, this message translates to:
  /// **'Trims the end of long names; the start stays visible.'**
  String get longFileNameEllipsizeEndDesc;

  /// Option label: scroll long file names horizontally
  ///
  /// In en, this message translates to:
  /// **'Scroll (marquee)'**
  String get longFileNameMarqueeLabel;

  /// Option description: scroll long file names horizontally
  ///
  /// In en, this message translates to:
  /// **'Scrolls the full name back and forth.'**
  String get longFileNameMarqueeDesc;

  /// Setting label to show 3-dot action buttons on items in list, grid and masonry views
  ///
  /// In en, this message translates to:
  /// **'Show 3-Dot Item Menus'**
  String get showItemActionsMenuLabel;

  /// Setting description to show 3-dot action buttons on items in list, grid and masonry views
  ///
  /// In en, this message translates to:
  /// **'Show a 3-dot menu on files and folders in list, grid and masonry views'**
  String get showItemActionsMenuDesc;

  /// Label for the gallery grid card aspect ratio picker
  ///
  /// In en, this message translates to:
  /// **'Grid Aspect Ratio'**
  String get gridAspectRatioLabel;

  /// Grid aspect ratio option: 1:1 square
  ///
  /// In en, this message translates to:
  /// **'1:1 (Square)'**
  String get gridAspectSquareLabel;

  /// Grid aspect ratio option: 16:9 landscape
  ///
  /// In en, this message translates to:
  /// **'16:9 (Landscape)'**
  String get gridAspectLandscapeLabel;

  /// Grid aspect ratio option: 9:16 portrait
  ///
  /// In en, this message translates to:
  /// **'9:16 (Portrait)'**
  String get gridAspectPortraitLabel;

  /// Label for toggle option to auto-hide the top app bar when scrolling down
  ///
  /// In en, this message translates to:
  /// **'Auto-hide app bar on scroll'**
  String get autoHideAppBarLabel;

  /// Description explaining that the top app bar hides when scrolling down
  ///
  /// In en, this message translates to:
  /// **'Hide the top bar when scrolling down'**
  String get autoHideAppBarDesc;

  /// Label for toggle option to auto-hide the bottom toolbar when scrolling down
  ///
  /// In en, this message translates to:
  /// **'Auto-hide toolbar on scroll'**
  String get autoHideToolbarLabel;

  /// Description explaining that the bottom toolbar hides when scrolling down
  ///
  /// In en, this message translates to:
  /// **'Hide the bottom toolbar when scrolling down'**
  String get autoHideToolbarDesc;

  /// Label for toggle option to auto-hide the path navigation bar when scrolling down
  ///
  /// In en, this message translates to:
  /// **'Auto-hide breadcrumb bar on scroll'**
  String get autoHideBreadcrumbBarLabel;

  /// Description explaining that the breadcrumb bar hides when scrolling down
  ///
  /// In en, this message translates to:
  /// **'Hide the path bar when scrolling down'**
  String get autoHideBreadcrumbBarDesc;

  /// Label for option to collapse bottom toolbar actions into a floating action button
  ///
  /// In en, this message translates to:
  /// **'Use floating button for toolbar'**
  String get useFabForToolbarLabel;

  /// Description explaining that the bottom bar will be replaced by a floating button
  ///
  /// In en, this message translates to:
  /// **'Replace the bottom bar with a floating button'**
  String get useFabForToolbarDesc;

  /// Label for toggle option to show the selection action bar at the bottom of the screen
  ///
  /// In en, this message translates to:
  /// **'Show selection bar at bottom'**
  String get bottomSelectionBarLabel;

  /// Description explaining that the selection toolbar will be displayed at the bottom of the screen
  ///
  /// In en, this message translates to:
  /// **'Display the selection toolbar at the bottom instead of the top'**
  String get bottomSelectionBarDesc;

  /// Tooltip suffix for the clipboard floating action button when a paste target is available
  ///
  /// In en, this message translates to:
  /// **'Tap to paste, hold for details'**
  String get clipboardFabTapToPaste;

  /// Title for storage locations selector sheet
  ///
  /// In en, this message translates to:
  /// **'Storage Locations'**
  String get storageLocationsTitle;

  /// Action to pick and add an external storage location
  ///
  /// In en, this message translates to:
  /// **'Add Storage Location'**
  String get addStorageLocationTitle;

  /// Dialog title for renaming a storage location
  ///
  /// In en, this message translates to:
  /// **'Rename Location'**
  String get renameStorageLocationTitle;

  /// Dialog/menu title for removing a storage location
  ///
  /// In en, this message translates to:
  /// **'Remove Location'**
  String get removeStorageLocationTitle;

  /// Confirmation message when removing a storage location
  ///
  /// In en, this message translates to:
  /// **'Remove \"{name}\" from storage locations? Its files aren\'t deleted.'**
  String removeStorageLocationConfirm(String name);

  /// Error shown when the user picks a folder or vault that this app itself exposed via Storage Access Framework (e.g. its document-provider or an exposed subfolder), which would be a redundant self-reference
  ///
  /// In en, this message translates to:
  /// **'This is the app\'s own vault storage and can\'t be added as an external location. Open it from your vault list.'**
  String get storageLocationSelfReferenceError;

  /// Subtitle shown under primary internal phone storage
  ///
  /// In en, this message translates to:
  /// **'Internal Storage'**
  String get internalStorageSubtitle;

  /// Action label for play/pause
  ///
  /// In en, this message translates to:
  /// **'Play / Pause'**
  String get mediaViewerActionPlayPause;

  /// Action label for playback mode
  ///
  /// In en, this message translates to:
  /// **'Playback Mode'**
  String get mediaViewerActionPlaybackMode;

  /// Action label for bookmarking
  ///
  /// In en, this message translates to:
  /// **'Bookmark'**
  String get mediaViewerActionBookmark;

  /// Action label for diagnostics
  ///
  /// In en, this message translates to:
  /// **'Diagnostics'**
  String get mediaViewerActionDiagnostics;

  /// Button to customize media viewer controls
  ///
  /// In en, this message translates to:
  /// **'Customize Controls...'**
  String get mediaViewerCustomizeControls;

  /// Title for media player toolbar customization screen
  ///
  /// In en, this message translates to:
  /// **'Media Player Controls'**
  String get mediaPlayerControlsTitle;

  /// Title for the resume playback settings section
  ///
  /// In en, this message translates to:
  /// **'Resume playback'**
  String get resumePlaybackTitle;

  /// Option to prompt the user every time whether to resume playback
  ///
  /// In en, this message translates to:
  /// **'Ask every time'**
  String get resumePlaybackAskEveryTime;

  /// Option to never resume playback (always start from the beginning)
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get resumePlaybackNever;

  /// Option to always resume playback automatically
  ///
  /// In en, this message translates to:
  /// **'Always'**
  String get resumePlaybackAlways;

  /// Title of the confirmation dialog asking if playback should resume
  ///
  /// In en, this message translates to:
  /// **'Resume playback?'**
  String get resumePlaybackPromptTitle;

  /// Prompt asking user to continue playback from a specific timestamp
  ///
  /// In en, this message translates to:
  /// **'Continue from {position}?'**
  String resumePlaybackPromptMessage(String position);

  /// Action button to start playback from the beginning
  ///
  /// In en, this message translates to:
  /// **'Start over'**
  String get resumePlaybackStartOver;

  /// Action button to resume playback from the saved position
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resumePlaybackResume;

  /// Title of the setting that makes a playing video enter Android picture-in-picture by itself when the app is left
  ///
  /// In en, this message translates to:
  /// **'Automatic picture-in-picture'**
  String get pictureInPictureTitle;

  /// Label and tooltip of the media viewer button that puts the video in a picture-in-picture window
  ///
  /// In en, this message translates to:
  /// **'Picture-in-picture'**
  String get pictureInPictureAction;

  /// Label and tooltip of the media viewer button that locks the touch controls against accidental taps and gestures
  ///
  /// In en, this message translates to:
  /// **'Lock controls'**
  String get mediaViewerActionLockControls;

  /// Hint shown on the media viewer's control lock overlay, telling the person to press and hold the lock button to unlock
  ///
  /// In en, this message translates to:
  /// **'Hold to unlock'**
  String get mediaViewerHoldToUnlock;

  /// Title of the setting that keeps audio playing in the background after the media viewer is closed
  ///
  /// In en, this message translates to:
  /// **'Keep audio playing after closing'**
  String get keepAudioPlayingTitle;

  /// Snackbar message when media controls are reset to defaults
  ///
  /// In en, this message translates to:
  /// **'Media controls reset to defaults'**
  String get mediaControlsResetSuccess;

  /// Section header for playback and display toggles
  ///
  /// In en, this message translates to:
  /// **'Playback & Display'**
  String get playbackAndDisplayHeader;

  /// Switch title to toggle seekbar/scrubber visibility
  ///
  /// In en, this message translates to:
  /// **'Show Progress Bar (Scrubber)'**
  String get showProgressBarTitle;

  /// Setting title for how the video seekbar previews the frame while it is being dragged
  ///
  /// In en, this message translates to:
  /// **'Scrub Preview Style'**
  String get scrubPreviewStyleTitle;

  /// Scrub preview style: small thumbnail floating above the seekbar
  ///
  /// In en, this message translates to:
  /// **'Mini box'**
  String get scrubPreviewMiniBoxLabel;

  /// Description of the mini box scrub preview style
  ///
  /// In en, this message translates to:
  /// **'Small thumbnail above the seekbar'**
  String get scrubPreviewMiniBoxDesc;

  /// Scrub preview style: the frame fills the screen while dragging the seekbar
  ///
  /// In en, this message translates to:
  /// **'Fullscreen'**
  String get scrubPreviewFullscreenLabel;

  /// Description of the fullscreen scrub preview style
  ///
  /// In en, this message translates to:
  /// **'Large frame fills the screen while you drag the seekbar'**
  String get scrubPreviewFullscreenDesc;

  /// Switch title to toggle transport controls on photos
  ///
  /// In en, this message translates to:
  /// **'Show Transport Controls on Photos'**
  String get showTransportControlsOnPhotosTitle;

  /// Switch title for status badge visibility
  ///
  /// In en, this message translates to:
  /// **'Status Badge'**
  String get statusBadgeTitle;

  /// Subtitle explaining status badge details
  ///
  /// In en, this message translates to:
  /// **'Shows the slideshow countdown while a slideshow is playing'**
  String get statusBadgeSubtitle;

  /// Section header for top bar actions
  ///
  /// In en, this message translates to:
  /// **'Top Bar Actions'**
  String get topBarActionsHeader;

  /// Hint shown when top bar actions list is empty
  ///
  /// In en, this message translates to:
  /// **'Drag actions here to pin to Top Bar'**
  String get topBarActionsEmptyHint;

  /// Section header for bottom dock actions
  ///
  /// In en, this message translates to:
  /// **'Bottom Dock Actions'**
  String get bottomDockActionsHeader;

  /// Hint shown when bottom dock actions list is empty
  ///
  /// In en, this message translates to:
  /// **'Drag actions here to pin to Bottom Dock'**
  String get bottomDockActionsEmptyHint;

  /// Section header for dropdown more menu actions
  ///
  /// In en, this message translates to:
  /// **'More Menu (•••) Actions'**
  String get moreMenuActionsHeader;

  /// Hint shown when more menu actions list is empty
  ///
  /// In en, this message translates to:
  /// **'Drag actions here for Top Bar dropdown menu'**
  String get moreMenuActionsEmptyHint;

  /// Section header for advanced settings overflow actions
  ///
  /// In en, this message translates to:
  /// **'Advanced Settings Actions (Overflow)'**
  String get advancedSettingsActionsHeader;

  /// Hint shown when advanced settings actions list is empty
  ///
  /// In en, this message translates to:
  /// **'Drag actions here for Advanced Settings sheet'**
  String get advancedSettingsActionsEmptyHint;

  /// Tooltip for button moving an action to the advanced settings section
  ///
  /// In en, this message translates to:
  /// **'Move to Advanced Settings'**
  String get moveToAdvancedSettingsTooltip;

  /// Section header in the drawer for the list of encrypted vaults
  ///
  /// In en, this message translates to:
  /// **'Vaults'**
  String get vaultsSectionTitle;

  /// Tooltip for the lock button on an active vault row in the drawer
  ///
  /// In en, this message translates to:
  /// **'Lock vault'**
  String get lockVaultTooltip;

  /// Quick action in the drawer to lock all mounted vaults at once
  ///
  /// In en, this message translates to:
  /// **'Lock all'**
  String get lockAllVaultsTitle;

  /// Label for item count row in folder info sheet
  ///
  /// In en, this message translates to:
  /// **'Contents'**
  String get contentsLabel;

  /// Label for total size row in folder info sheet
  ///
  /// In en, this message translates to:
  /// **'Total Size'**
  String get totalSizeLabel;

  /// Formatted item count for folder contents
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Empty} =1{1 item} other{{count} items}}'**
  String folderItemCount(num count);

  /// Placeholder text while scanning folder contents
  ///
  /// In en, this message translates to:
  /// **'Calculating…'**
  String get calculatingFolderStats;

  /// Header for video playback gestures and zoom controls section
  ///
  /// In en, this message translates to:
  /// **'Video Gestures & Zoom'**
  String get videoGesturesHeader;

  /// Title for swipe across screen to seek gesture setting
  ///
  /// In en, this message translates to:
  /// **'Swipe to Seek'**
  String get swipeToSeekTitle;

  /// Title for the swipe-to-dismiss gesture setting in the media viewer
  ///
  /// In en, this message translates to:
  /// **'Swipe to Dismiss'**
  String get swipeToDismissTitle;

  /// Title for brightness swipe gesture setting
  ///
  /// In en, this message translates to:
  /// **'Brightness Swipe Gesture'**
  String get edgeSwipeBrightnessTitle;

  /// Description for brightness swipe gesture setting
  ///
  /// In en, this message translates to:
  /// **'Swipe near the left edge to adjust screen brightness'**
  String get edgeSwipeBrightnessSubtitle;

  /// Title for volume swipe gesture setting
  ///
  /// In en, this message translates to:
  /// **'Volume Swipe Gesture'**
  String get edgeSwipeVolumeTitle;

  /// Description for volume swipe gesture setting
  ///
  /// In en, this message translates to:
  /// **'Swipe near the right edge to adjust volume'**
  String get edgeSwipeVolumeSubtitle;

  /// Title for gesture indicator overlay toggle
  ///
  /// In en, this message translates to:
  /// **'Show Gesture Indicator'**
  String get edgeSwipeHudTitle;

  /// Title for edge detection zone width setting
  ///
  /// In en, this message translates to:
  /// **'Edge Zone Width'**
  String get edgeSwipeWidthTitle;

  /// Title for setting allowing zoom out below normal size
  ///
  /// In en, this message translates to:
  /// **'Allow Zoom Out'**
  String get pinchZoomOutTitle;

  /// Title for minimum zoom level setting
  ///
  /// In en, this message translates to:
  /// **'Minimum Zoom Level'**
  String get minZoomTitle;

  /// Title for hold-to-fast-forward playback speed multiplier
  ///
  /// In en, this message translates to:
  /// **'Hold-to-Fast-Forward Speed'**
  String get holdSpeedMultiplierTitle;

  /// Title for default aspect ratio setting
  ///
  /// In en, this message translates to:
  /// **'Default Aspect Ratio'**
  String get defaultAspectRatioTitle;

  /// Label for aspect ratio selection
  ///
  /// In en, this message translates to:
  /// **'Aspect Ratio'**
  String get aspectRatioModeLabel;

  /// Label for best fit aspect ratio option
  ///
  /// In en, this message translates to:
  /// **'Best Fit'**
  String get aspectRatioBestFit;

  /// Label for fill aspect ratio option
  ///
  /// In en, this message translates to:
  /// **'Fill'**
  String get aspectRatioFill;

  /// Label for 16:9 aspect ratio option
  ///
  /// In en, this message translates to:
  /// **'16:9'**
  String get aspectRatio16x9;

  /// Label for 4:3 aspect ratio option
  ///
  /// In en, this message translates to:
  /// **'4:3'**
  String get aspectRatio4x3;

  /// Label for centre aspect ratio option
  ///
  /// In en, this message translates to:
  /// **'Centre'**
  String get aspectRatioCentre;

  /// Folder actions menu entry that opens the auto-sync settings for that folder
  ///
  /// In en, this message translates to:
  /// **'Auto-sync…'**
  String get autoSyncMenuAction;

  /// Title of the auto-sync settings sheet for a folder
  ///
  /// In en, this message translates to:
  /// **'Auto-sync'**
  String get autoSyncSheetTitle;

  /// Introductory text at the top of the auto-sync settings sheet
  ///
  /// In en, this message translates to:
  /// **'Keeps this folder and another in sync. If a file changed on both sides, both versions are kept unless you choose otherwise.'**
  String get autoSyncSheetIntro;

  /// Section label above the folder an auto-sync rule syncs with
  ///
  /// In en, this message translates to:
  /// **'Sync with'**
  String get autoSyncTargetSection;

  /// Placeholder on the target tile before a folder has been chosen
  ///
  /// In en, this message translates to:
  /// **'Choose a folder'**
  String get autoSyncChooseFolder;

  /// Hint shown when a sync rule came from another device and has no folder chosen on this device
  ///
  /// In en, this message translates to:
  /// **'This rule was set up on another device. Choose the folder to use here.'**
  String get autoSyncTargetNotSetHere;

  /// Label passed to the folder picker title ('Select {side} Folder') when choosing the sync target
  ///
  /// In en, this message translates to:
  /// **'Sync Target'**
  String get autoSyncPickerSideLabel;

  /// Section label for the sync direction choice
  ///
  /// In en, this message translates to:
  /// **'Direction'**
  String get autoSyncDirectionSection;

  /// Sync direction option: changes flow both ways
  ///
  /// In en, this message translates to:
  /// **'Both ways'**
  String get autoSyncDirectionTwoWay;

  /// Explanation of the two-way sync direction
  ///
  /// In en, this message translates to:
  /// **'Changes on either side are copied to the other.'**
  String get autoSyncDirectionTwoWayHint;

  /// Sync direction option: the vault is the source and the folder is a backup
  ///
  /// In en, this message translates to:
  /// **'Vault to folder'**
  String get autoSyncDirectionVaultToTarget;

  /// Explanation of the vault-to-folder sync direction
  ///
  /// In en, this message translates to:
  /// **'Backup: the folder follows the vault. Changes in the folder aren\'t copied back.'**
  String get autoSyncDirectionVaultToTargetHint;

  /// Sync direction option: the folder is the source and the vault imports from it
  ///
  /// In en, this message translates to:
  /// **'Folder to vault'**
  String get autoSyncDirectionTargetToVault;

  /// Explanation of the folder-to-vault sync direction
  ///
  /// In en, this message translates to:
  /// **'Import: the vault follows the folder. Changes in the vault aren\'t copied back.'**
  String get autoSyncDirectionTargetToVaultHint;

  /// Section label for what to do when both sides changed the same file
  ///
  /// In en, this message translates to:
  /// **'If both sides changed a file'**
  String get autoSyncConflictSection;

  /// Conflict option: keep both versions of the file
  ///
  /// In en, this message translates to:
  /// **'Keep both versions'**
  String get autoSyncConflictKeepBoth;

  /// Explanation of the keep-both conflict option
  ///
  /// In en, this message translates to:
  /// **'The other version is kept as a renamed copy on both sides.'**
  String get autoSyncConflictKeepBothHint;

  /// Conflict option: keep whichever version is newer
  ///
  /// In en, this message translates to:
  /// **'Keep the newer one'**
  String get autoSyncConflictKeepNewer;

  /// Explanation of the keep-newer conflict option
  ///
  /// In en, this message translates to:
  /// **'Keeps both when it can\'t tell which is newer.'**
  String get autoSyncConflictKeepNewerHint;

  /// Conflict option: the vault's version replaces the folder's
  ///
  /// In en, this message translates to:
  /// **'Vault version wins'**
  String get autoSyncConflictVaultWins;

  /// Explanation of the vault-wins conflict option
  ///
  /// In en, this message translates to:
  /// **'The folder\'s version is replaced.'**
  String get autoSyncConflictVaultWinsHint;

  /// Conflict option: the folder's version replaces the vault's
  ///
  /// In en, this message translates to:
  /// **'Folder version wins'**
  String get autoSyncConflictTargetWins;

  /// Explanation of the folder-wins conflict option
  ///
  /// In en, this message translates to:
  /// **'The vault\'s version is replaced.'**
  String get autoSyncConflictTargetWinsHint;

  /// Section label for the auto-sync options switches
  ///
  /// In en, this message translates to:
  /// **'Options'**
  String get autoSyncOptionsSection;

  /// Switch: run this sync every time the vault is unlocked
  ///
  /// In en, this message translates to:
  /// **'Sync when the vault is unlocked'**
  String get autoSyncOnUnlockTitle;

  /// Switch: keep syncing while the vault stays unlocked
  ///
  /// In en, this message translates to:
  /// **'Keep in sync while unlocked'**
  String get autoSyncLiveTitle;

  /// Explanation of the keep-in-sync-while-unlocked switch, including its limits
  ///
  /// In en, this message translates to:
  /// **'Checks for changes periodically while the vault is open. Not every change is noticed instantly.'**
  String get autoSyncLiveSubtitle;

  /// Switch: also propagate deletions to the other side
  ///
  /// In en, this message translates to:
  /// **'Copy deletions too'**
  String get autoSyncDeleteTitle;

  /// Explanation of the copy-deletions switch, including the safety pause
  ///
  /// In en, this message translates to:
  /// **'Deleting a file on one side deletes it on the other. Deletions pause if a folder looks unexpectedly empty.'**
  String get autoSyncDeleteSubtitle;

  /// Switch: delete imported source files after a verified folder-to-vault sync
  ///
  /// In en, this message translates to:
  /// **'Delete source files after import'**
  String get autoSyncDeleteSourceAfterImportTitle;

  /// Explains that source cleanup is available only for imports and happens after a committed checksum-verified copy
  ///
  /// In en, this message translates to:
  /// **'Folder-to-vault only. A source file is deleted after the vault copy is committed and its SHA-256 matches.'**
  String get autoSyncDeleteSourceAfterImportSubtitle;

  /// Label of the text field listing file, folder, and path patterns that auto-sync skips
  ///
  /// In en, this message translates to:
  /// **'Skip files and folders matching'**
  String get autoSyncIgnoreLabel;

  /// Explains that name patterns match folders and contents anywhere, while slash-separated patterns are relative to the sync root
  ///
  /// In en, this message translates to:
  /// **'One pattern per line: *.tmp matches names anywhere; node_modules skips that folder anywhere; Projects/old skips that path from the sync root.'**
  String get autoSyncIgnoreHelper;

  /// Status text when a sync rule has not completed a sync yet
  ///
  /// In en, this message translates to:
  /// **'Not synced yet'**
  String get autoSyncNeverSynced;

  /// Status text with the date and time of the last completed sync
  ///
  /// In en, this message translates to:
  /// **'Last synced: {time}'**
  String autoSyncLastSynced(String time);

  /// Summary of the latest sync run: counts of copied files, deleted files and conflicts that kept both versions
  ///
  /// In en, this message translates to:
  /// **'{copied} copied · {deleted} deleted · {kept} conflicts kept'**
  String autoSyncReportSummary(int copied, int deleted, int kept);

  /// Note on the latest sync run: how many files could not be synced
  ///
  /// In en, this message translates to:
  /// **'Files that couldn\'t be synced: {count}'**
  String autoSyncReportFailed(int count);

  /// Note on the latest sync run: deletions were held back as a safety measure
  ///
  /// In en, this message translates to:
  /// **'Deletions paused: a folder looked unexpectedly empty or too many files would be deleted.'**
  String get autoSyncReportDeletionsPaused;

  /// Note on the latest sync run: part of a folder could not be read
  ///
  /// In en, this message translates to:
  /// **'Part of a folder couldn\'t be read, so those files were left alone.'**
  String get autoSyncReportIncomplete;

  /// Button that starts a sync of this folder immediately
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get autoSyncSyncNow;

  /// Button that removes auto-sync from a folder
  ///
  /// In en, this message translates to:
  /// **'Remove auto-sync'**
  String get autoSyncRemove;

  /// Title of the confirmation dialog for removing auto-sync
  ///
  /// In en, this message translates to:
  /// **'Remove auto-sync?'**
  String get autoSyncRemoveTitle;

  /// Body of the confirmation dialog for removing auto-sync
  ///
  /// In en, this message translates to:
  /// **'Syncing stops for this folder. The files in both folders stay as they are.'**
  String get autoSyncRemoveMessage;

  /// Snackbar shown after the auto-sync settings were saved
  ///
  /// In en, this message translates to:
  /// **'Auto-sync saved'**
  String get autoSyncSaved;

  /// Snackbar shown after a sync was started from the settings sheet
  ///
  /// In en, this message translates to:
  /// **'Sync started'**
  String get autoSyncStarted;

  /// Snackbar shown after auto-sync was removed from a folder
  ///
  /// In en, this message translates to:
  /// **'Auto-sync removed'**
  String get autoSyncRemoved;

  /// Snackbar shown when the auto-sync settings could not be saved
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the auto-sync settings'**
  String get autoSyncSaveFailed;

  /// Snackbar shown when a sync can't be started because the vault has no active sync session
  ///
  /// In en, this message translates to:
  /// **'Sync isn\'t available for this vault right now.'**
  String get autoSyncUnavailable;

  /// Validation message: no folder to sync with was chosen
  ///
  /// In en, this message translates to:
  /// **'Choose a folder to sync with.'**
  String get autoSyncProblemNoTarget;

  /// Validation message: the chosen folder is inside the synced folder or contains it
  ///
  /// In en, this message translates to:
  /// **'The sync folder can\'t be inside this folder or contain it.'**
  String get autoSyncProblemOverlapsTarget;

  /// Validation message: another auto-sync rule already covers this folder or a folder above/inside it
  ///
  /// In en, this message translates to:
  /// **'This folder, or one above or inside it, already has auto-sync.'**
  String get autoSyncProblemOverlapsOtherRule;

  /// Validation message: the chosen folder is the encrypted storage of a vault; a vault must be picked from the unlocked vaults instead
  ///
  /// In en, this message translates to:
  /// **'This folder holds a vault\'s encrypted data. Unlock that vault and pick it from the vault list.'**
  String get autoSyncProblemTargetIsVault;

  /// Notice shown when the vault is read-only so auto-sync settings can't be saved
  ///
  /// In en, this message translates to:
  /// **'This vault is read-only, so auto-sync can\'t be saved.'**
  String get autoSyncReadOnlyNotice;

  /// Error shown when the saved auto-sync settings of a vault could not be read
  ///
  /// In en, this message translates to:
  /// **'This vault\'s auto-sync settings couldn\'t be read.'**
  String get autoSyncConfigUnreadable;

  /// Dashboard banner shown while a sync is transferring files: the folder name and progress
  ///
  /// In en, this message translates to:
  /// **'Syncing with {target} · {done} of {total}'**
  String autoSyncBannerRunning(String target, int done, int total);

  /// Dashboard banner shown when the latest sync of some folder needs the user's attention
  ///
  /// In en, this message translates to:
  /// **'Some folders didn\'t fully sync. See a folder\'s Auto-sync settings for details.'**
  String get autoSyncBannerAttention;

  /// Dashboard and file manager banner when the latest sync of one folder needs attention; the folder (with its vault on the dashboard) is named
  ///
  /// In en, this message translates to:
  /// **'{folder} didn\'t fully sync'**
  String autoSyncAttentionOne(String folder);

  /// Dashboard and file manager banner when the latest sync of several folders needs attention; how many
  ///
  /// In en, this message translates to:
  /// **'Folders not fully synced: {count}'**
  String autoSyncAttentionMany(int count);

  /// Banner button that opens the Auto-sync settings of the folder whose sync needs attention
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get autoSyncReviewAction;

  /// Title of the background notification while folders are being synced (keep generic: no names)
  ///
  /// In en, this message translates to:
  /// **'Syncing folders'**
  String get autoSyncNotificationTitle;

  /// Text of the background notification while folders are being synced: files done out of total
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} files'**
  String autoSyncNotificationProgress(int done, int total);

  /// List tile title on the main settings screen that opens Quick Capture settings
  ///
  /// In en, this message translates to:
  /// **'Quick Capture'**
  String get quickCaptureSettingsTitle;

  /// List tile subtitle on the main settings screen describing Quick Capture
  ///
  /// In en, this message translates to:
  /// **'Quick Settings tile and home screen shortcut for capturing straight to a vault'**
  String get quickCaptureSettingsSubtitle;

  /// Explains what the Quick Capture Quick Settings tile does and its no-unlock-prompt behavior
  ///
  /// In en, this message translates to:
  /// **'Opens the camera straight from Quick Settings, with no PIN or pattern prompt. You still choose and unlock a vault before saving.'**
  String get quickCaptureTileToggleSubtitle;

  /// Button that requests pinning the Quick Capture shortcut to the home screen
  ///
  /// In en, this message translates to:
  /// **'Add to Home Screen'**
  String get quickCaptureAddShortcutTitle;

  /// Subtitle for the Add to Home Screen button
  ///
  /// In en, this message translates to:
  /// **'Pin a Quick Capture icon to your home screen, if your launcher supports it'**
  String get quickCaptureAddShortcutSubtitle;

  /// Snackbar shown after successfully requesting the pinned shortcut
  ///
  /// In en, this message translates to:
  /// **'Requested — check your home screen'**
  String get quickCaptureShortcutRequestedMessage;

  /// Snackbar shown when the launcher does not support requestPinShortcut
  ///
  /// In en, this message translates to:
  /// **'Your launcher doesn\'t support pinning shortcuts'**
  String get quickCaptureShortcutUnsupportedMessage;

  /// Toast message shown after a photo or video is saved from quick capture
  ///
  /// In en, this message translates to:
  /// **'Saved {name} to {destination}'**
  String quickCaptureSavedToast(String name, String destination);

  /// Settings section or option title for configuring how the app locks
  ///
  /// In en, this message translates to:
  /// **'App Lock Behavior'**
  String get appLockBehaviorTitle;

  /// Settings toggle title to immediately lock the app when the device screen turns off
  ///
  /// In en, this message translates to:
  /// **'Lock App on Screen Off'**
  String get lockAppOnScreenOffTitle;

  /// Settings toggle subtitle explaining that the lock screen appears immediately when the screen is turned off
  ///
  /// In en, this message translates to:
  /// **'Show the lock screen as soon as the screen turns off'**
  String get lockAppOnScreenOffSubtitle;

  /// Concise sub-description for the Key Storage & System Access settings hub card
  ///
  /// In en, this message translates to:
  /// **'Storage access, background service & share sheet'**
  String get settingsHubStorageSubtitle;

  /// Concise sub-description for the Vault & File Handling settings hub card
  ///
  /// In en, this message translates to:
  /// **'Auto-open, thumbnails & file associations'**
  String get settingsHubFileHandlingSubtitle;

  /// Concise sub-description for the Backup & Debug settings hub card
  ///
  /// In en, this message translates to:
  /// **'Settings backup, debug logs & logcat'**
  String get settingsHubAdvancedSubtitle;

  /// Tools screen row title and screen app bar title for the password-manager interchange tool
  ///
  /// In en, this message translates to:
  /// **'Import / Export Passwords'**
  String get toolPasswordInterchangeTitle;

  /// Tools screen row subtitle for the password-manager interchange tool
  ///
  /// In en, this message translates to:
  /// **'Move logins and notes to or from KeePass, Bitwarden & more'**
  String get toolPasswordInterchangeSubtitle;

  /// Tools screen section header grouping the password-manager interchange tool
  ///
  /// In en, this message translates to:
  /// **'Password Manager'**
  String get toolsSectionPasswordManager;

  /// Segmented-button label choosing the export direction on the password interchange screen
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get passwordInterchangeExportTab;

  /// Segmented-button label choosing the import direction on the password interchange screen
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get passwordInterchangeImportTab;

  /// Section header above the vault folder picker on the export screen
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get passwordInterchangeSourceHeader;

  /// Placeholder list tile title before a vault folder has been picked
  ///
  /// In en, this message translates to:
  /// **'Choose a vault folder'**
  String get passwordInterchangeChooseFolder;

  /// Switch label: whether export should recurse into subfolders of the chosen vault folder
  ///
  /// In en, this message translates to:
  /// **'Include subfolders'**
  String get passwordInterchangeIncludeSubfolders;

  /// Dropdown field label for choosing the interchange file format
  ///
  /// In en, this message translates to:
  /// **'File format'**
  String get passwordInterchangeFormatLabel;

  /// Text field label confirming the master password when creating a new encrypted export
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get passwordInterchangeConfirmPassword;

  /// Inline validation error when the password and confirm-password fields differ
  ///
  /// In en, this message translates to:
  /// **'Passwords don\'t match'**
  String get passwordInterchangePasswordsDontMatch;

  /// Button label that starts the export
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get passwordInterchangeRunExport;

  /// Confirmation shown once an export file has been generated and is ready to save
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item ready to export} other{{count} items ready to export}}'**
  String passwordInterchangeExportReady(int count);

  /// Button/list tile label to pick a destination folder and save the generated export file
  ///
  /// In en, this message translates to:
  /// **'Save to device…'**
  String get passwordInterchangeSaveToDevice;

  /// Confirmation shown once the export file has been written to the chosen destination
  ///
  /// In en, this message translates to:
  /// **'Saved.'**
  String get passwordInterchangeSaved;

  /// Section header above the source-file picker on the import screen
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get passwordInterchangeFileHeader;

  /// Placeholder list tile title before a file has been picked for import
  ///
  /// In en, this message translates to:
  /// **'Choose a file…'**
  String get passwordInterchangeChooseFile;

  /// Button label that decodes the picked import file using the chosen format
  ///
  /// In en, this message translates to:
  /// **'Read file'**
  String get passwordInterchangeReadFile;

  /// Heading showing how many items were decoded from the picked import file
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Found 1 item} other{Found {count} items}}'**
  String passwordInterchangeFoundItems(int count);

  /// Button that selects every decoded item in the import preview list
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get passwordInterchangeSelectAll;

  /// Button that clears the selection in the import preview list
  ///
  /// In en, this message translates to:
  /// **'Select none'**
  String get passwordInterchangeSelectNone;

  /// Warning shown when some rows/entries in the import file were skipped during decoding
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 row could not be read} other{{count} rows could not be read}}'**
  String passwordInterchangeWarningsCount(int count);

  /// Section header above the destination vault folder picker on the import screen
  ///
  /// In en, this message translates to:
  /// **'Save into'**
  String get passwordInterchangeDestinationHeader;

  /// Switch label: whether each item's original folder/group is recreated under the chosen destination folder
  ///
  /// In en, this message translates to:
  /// **'Recreate folders'**
  String get passwordInterchangeMirrorFolders;

  /// Button label that writes the selected decoded items into the Item Vault
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Import 1 item} other{Import {count} items}}'**
  String passwordInterchangeRunImport(int count);

  /// Result screen heading showing how many items were successfully imported
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Imported 1 item} other{Imported {count} items}}'**
  String passwordInterchangeImportedCount(int count);

  /// Result screen line showing how many items could not be imported
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item was skipped} other{{count} items were skipped}}'**
  String passwordInterchangeSkippedCount(int count);

  /// Concise auto-lock label indicating lock on inactivity; {duration} is a duration like '5 minutes'
  ///
  /// In en, this message translates to:
  /// **'Inactivity lock: {duration}'**
  String autoLockIndicatorLocksAfter(String duration);

  /// Tooltip explaining that the auto-lock timer resets on interaction; {duration} is a duration like '5 minutes'
  ///
  /// In en, this message translates to:
  /// **'Locks after {duration} of inactivity (resets while using the app)'**
  String autoLockIndicatorLocksAfterTooltip(String duration);

  /// Badge label indicating an experimental feature
  ///
  /// In en, this message translates to:
  /// **'Experimental'**
  String get badgeExperimental;

  /// Prompt on container create screen suggesting composite container creation
  ///
  /// In en, this message translates to:
  /// **'Hide a vault by attaching its chunks to ordinary files?'**
  String get createCompositeHintPrompt;

  /// Action label to open the composite container wizard
  ///
  /// In en, this message translates to:
  /// **'Open Composite Wizard'**
  String get createCompositeHintAction;

  /// Notice shown when an unencrypted plain disk image is selected in the unlock screen
  ///
  /// In en, this message translates to:
  /// **'Unencrypted disk image — no password needed to mount it.'**
  String get plainDiskImageNotice;

  /// Error message shown when a selected external storage location cannot be accessed or is disconnected
  ///
  /// In en, this message translates to:
  /// **'Storage location \"{name}\" is unavailable or disconnected.'**
  String storageLocationUnavailable(String name);

  /// Authenticator item field: the service or organization name, e.g. GitHub
  ///
  /// In en, this message translates to:
  /// **'Issuer'**
  String get fieldIssuer;

  /// Authenticator item field: the account name or email the code belongs to
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get fieldAuthenticatorAccount;

  /// Authenticator item field: the base32 TOTP secret
  ///
  /// In en, this message translates to:
  /// **'Secret Key'**
  String get fieldSecretKey;

  /// Authenticator item field: HMAC algorithm used to generate codes, e.g. SHA1/SHA256/SHA512
  ///
  /// In en, this message translates to:
  /// **'Algorithm (default: SHA1)'**
  String get fieldTotpAlgorithm;

  /// Authenticator item field: number of digits in the generated code
  ///
  /// In en, this message translates to:
  /// **'Digits (default: 6)'**
  String get fieldTotpDigits;

  /// Authenticator item field: how often the code refreshes, in seconds
  ///
  /// In en, this message translates to:
  /// **'Refresh Interval, seconds (default: 30)'**
  String get fieldTotpPeriod;

  /// AppBar title for the Authenticator screen listing live TOTP codes
  ///
  /// In en, this message translates to:
  /// **'Authenticator'**
  String get authenticatorScreenTitle;

  /// Empty state title on the Authenticator screen when no TOTP-capable items exist
  ///
  /// In en, this message translates to:
  /// **'No authenticator codes yet'**
  String get authenticatorEmptyStateTitle;

  /// Empty state message on the Authenticator screen
  ///
  /// In en, this message translates to:
  /// **'Add a TOTP secret to a password item, or create an Authenticator item, in any unlocked vault to see live codes here.'**
  String get authenticatorEmptyStateMessage;

  /// Shown on the Authenticator screen when no vault is currently unlocked
  ///
  /// In en, this message translates to:
  /// **'Unlock a vault to see its items and codes here.'**
  String get authenticatorNoVaultsUnlockedMessage;

  /// Generic label for a TOTP code, e.g. in the "Code copied" confirmation
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get authenticatorCodeLabel;

  /// Shown in place of a TOTP code when the stored secret isn't valid base32
  ///
  /// In en, this message translates to:
  /// **'Invalid secret'**
  String get authenticatorInvalidSecretError;

  /// Tooltip for the button that creates a new Authenticator item
  ///
  /// In en, this message translates to:
  /// **'Add authenticator'**
  String get authenticatorAddButtonTooltip;

  /// Title of the sheet letting the user pick which unlocked vault to save a new Authenticator item into
  ///
  /// In en, this message translates to:
  /// **'Choose a vault'**
  String get authenticatorChooseVaultTitle;

  /// Tooltip for the chevron button on an Authenticator list row that opens the underlying item's detail screen
  ///
  /// In en, this message translates to:
  /// **'Open item'**
  String get authenticatorOpenItemTooltip;

  /// Clipboard label for the upcoming TOTP code preview
  ///
  /// In en, this message translates to:
  /// **'Next code'**
  String get authenticatorNextCodeLabel;

  /// Prefix label shown before the upcoming TOTP code preview
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get authenticatorNextCodePrefix;

  /// Tooltip for the next TOTP code preview button
  ///
  /// In en, this message translates to:
  /// **'Copy next code'**
  String get authenticatorCopyNextCodeTooltip;

  /// AppBar title for the authenticator settings screen
  ///
  /// In en, this message translates to:
  /// **'Secure items settings'**
  String get authenticatorSettingsTitle;

  /// Title for switch enabling TOTP authenticator
  ///
  /// In en, this message translates to:
  /// **'Enable secure items'**
  String get authenticatorEnableTitle;

  /// Subtitle explaining background vault scanning for authenticator items
  ///
  /// In en, this message translates to:
  /// **'Scan unlocked vaults for secure items and 2FA codes'**
  String get authenticatorEnableSubtitle;

  /// Title for switch toggling code visibility
  ///
  /// In en, this message translates to:
  /// **'Show Verification Codes'**
  String get authenticatorShowCodesTitle;

  /// Subtitle explaining masked code visibility
  ///
  /// In en, this message translates to:
  /// **'Display digits openly instead of masking them for privacy'**
  String get authenticatorShowCodesSubtitle;

  /// Label for search bar placement picker
  ///
  /// In en, this message translates to:
  /// **'Search Bar Placement'**
  String get authenticatorSearchPlacementLabel;

  /// Bottom placement option
  ///
  /// In en, this message translates to:
  /// **'Bottom'**
  String get authenticatorPlacementBottom;

  /// Top placement option
  ///
  /// In en, this message translates to:
  /// **'Top'**
  String get authenticatorPlacementTop;

  /// Section header for password and 2FA import/export in authenticator settings
  ///
  /// In en, this message translates to:
  /// **'Import & Export'**
  String get authenticatorInterchangeSection;

  /// Tooltip for button that opens the QR code scanner
  ///
  /// In en, this message translates to:
  /// **'Scan QR code'**
  String get scanQrCodeTooltip;

  /// AppBar title for the QR code scanner screen
  ///
  /// In en, this message translates to:
  /// **'Scan QR Code'**
  String get qrScannerTitle;

  /// On-screen hint inside the camera viewfinder
  ///
  /// In en, this message translates to:
  /// **'Align QR code within the frame'**
  String get qrScannerHint;

  /// Snackbar confirming QR code was read
  ///
  /// In en, this message translates to:
  /// **'QR code scanned successfully'**
  String get qrCodeScannedSuccess;

  /// Error shown when a scanned QR code is not an otpauth URI
  ///
  /// In en, this message translates to:
  /// **'Not a valid 2FA QR code'**
  String get invalidQrCodeError;

  /// Subtitle explaining the "Immediately" option, shown under it in the per-container auto-lock picker dialog
  ///
  /// In en, this message translates to:
  /// **'Locks as soon as the screen turns off or the app is backgrounded'**
  String get immediateAutoLockOptionSubtitle;

  /// Concise auto-lock label when this container is configured to lock as soon as the screen turns off or the app is backgrounded
  ///
  /// In en, this message translates to:
  /// **'Immediate lock'**
  String get autoLockIndicatorLocksImmediately;

  /// Label for leave as you found it lock mode
  ///
  /// In en, this message translates to:
  /// **'Leave as you found it'**
  String get quickActionLockModeLeaveAsFoundLabel;

  /// Subtitle for leave as you found it lock mode
  ///
  /// In en, this message translates to:
  /// **'Lock only if the vault was locked before saving'**
  String get quickActionLockModeLeaveAsFoundSubtitle;

  /// Label for always lock mode
  ///
  /// In en, this message translates to:
  /// **'Always lock'**
  String get quickActionLockModeAlwaysLockLabel;

  /// Subtitle for always lock mode
  ///
  /// In en, this message translates to:
  /// **'Lock the vault immediately after saving'**
  String get quickActionLockModeAlwaysLockSubtitle;

  /// Label for leave open mode
  ///
  /// In en, this message translates to:
  /// **'Keep unlocked'**
  String get quickActionLockModeLeaveOpenLabel;

  /// Subtitle for leave open mode
  ///
  /// In en, this message translates to:
  /// **'Leave vault unlocked and follow auto-lock timers'**
  String get quickActionLockModeLeaveOpenSubtitle;

  /// Overflow menu item that opens the editor appearance (background/syntax theme) picker sheet
  ///
  /// In en, this message translates to:
  /// **'Editor appearance…'**
  String get textEditorThemeMenuItem;

  /// Title of the editor appearance picker sheet
  ///
  /// In en, this message translates to:
  /// **'Editor appearance'**
  String get textEditorThemeSheetTitle;

  /// Section header for the background color choices in the editor appearance sheet
  ///
  /// In en, this message translates to:
  /// **'Background'**
  String get textEditorBackgroundSectionTitle;

  /// Section header for the syntax theme choices in the editor appearance sheet
  ///
  /// In en, this message translates to:
  /// **'Syntax theme'**
  String get textEditorSyntaxThemeSectionTitle;

  /// Background option: use the syntax theme's own background rather than overriding it
  ///
  /// In en, this message translates to:
  /// **'Match theme'**
  String get textEditorBackgroundMatchTheme;

  /// Background option: pure black, for AMOLED screens
  ///
  /// In en, this message translates to:
  /// **'AMOLED Black'**
  String get textEditorBackgroundAmoledBlack;

  /// Background option: dark slate blue-grey
  ///
  /// In en, this message translates to:
  /// **'Dark Slate'**
  String get textEditorBackgroundDarkSlate;

  /// Background option: plain white
  ///
  /// In en, this message translates to:
  /// **'Classic Light'**
  String get textEditorBackgroundClassicLight;

  /// Background option: warm cream/tan reading tone
  ///
  /// In en, this message translates to:
  /// **'Sepia'**
  String get textEditorBackgroundSepia;

  /// Syntax theme option: follow the app's own light/dark setting
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get textEditorSyntaxThemeAuto;

  /// Syntax theme option: Atom's One Dark color scheme
  ///
  /// In en, this message translates to:
  /// **'One Dark'**
  String get textEditorSyntaxThemeOneDark;

  /// Syntax theme option: the Dracula color scheme
  ///
  /// In en, this message translates to:
  /// **'Dracula'**
  String get textEditorSyntaxThemeDracula;

  /// Syntax theme option: GitHub's light color scheme
  ///
  /// In en, this message translates to:
  /// **'GitHub Light'**
  String get textEditorSyntaxThemeGithubLight;

  /// Syntax theme option: the Monokai color scheme
  ///
  /// In en, this message translates to:
  /// **'Monokai'**
  String get textEditorSyntaxThemeMonokai;

  /// Syntax theme option: the Nord color scheme
  ///
  /// In en, this message translates to:
  /// **'Nord'**
  String get textEditorSyntaxThemeNord;

  /// Toggle label for relative (Vim-style) line numbers
  ///
  /// In en, this message translates to:
  /// **'Relative line numbers'**
  String get textEditorRelativeLineNumbersLabel;

  /// Description under the relative line numbers toggle
  ///
  /// In en, this message translates to:
  /// **'Show each line\'s distance from the cursor instead of its absolute number'**
  String get textEditorRelativeLineNumbersDescription;

  /// Toggle label for enabling automatic saving in the text editor
  ///
  /// In en, this message translates to:
  /// **'Auto-save'**
  String get textEditorAutoSaveLabel;

  /// Toggle label for displaying line numbers in the gutter
  ///
  /// In en, this message translates to:
  /// **'Show line numbers'**
  String get textEditorShowLineNumbersLabel;

  /// Toggle label for displaying the accessory shortcut bar above the keyboard
  ///
  /// In en, this message translates to:
  /// **'Show keyboard shortcut bar'**
  String get textEditorShowAccessoryBarLabel;

  /// Label for font size slider in editor appearance settings
  ///
  /// In en, this message translates to:
  /// **'Font size: {size} pt'**
  String textEditorFontSizeLabel(int size);

  /// List tile title to customize symbols in the accessory bar
  ///
  /// In en, this message translates to:
  /// **'Customize shortcut symbols'**
  String get textEditorCustomizeKeyBarLabel;

  /// Description for customizing shortcut symbols
  ///
  /// In en, this message translates to:
  /// **'Edit and reorder the symbols shown above keyboard'**
  String get textEditorCustomizeKeyBarDescription;

  /// Dialog title for customizing key bar symbols
  ///
  /// In en, this message translates to:
  /// **'Customize Symbols'**
  String get textEditorCustomizeKeyBarTitle;

  /// Hint text for editing key bar symbols
  ///
  /// In en, this message translates to:
  /// **'Space-separated symbols'**
  String get textEditorCustomizeKeyBarHint;

  /// Menu item label to save file with a new name
  ///
  /// In en, this message translates to:
  /// **'Save as…'**
  String get textEditorSaveAsMenuItem;

  /// Dialog title for Save As
  ///
  /// In en, this message translates to:
  /// **'Save As'**
  String get textEditorSaveAsDialogTitle;

  /// Confirm button label for Save As
  ///
  /// In en, this message translates to:
  /// **'Save As'**
  String get textEditorSaveAsButton;

  /// Validation error when Save As filename already exists
  ///
  /// In en, this message translates to:
  /// **'A file with this name already exists here'**
  String get textEditorFileAlreadyExistsError;

  /// Drawer title for project files
  ///
  /// In en, this message translates to:
  /// **'Project Files'**
  String get textEditorProjectFilesTitle;

  /// Button label to reset symbols or settings to defaults
  ///
  /// In en, this message translates to:
  /// **'Reset to defaults'**
  String get textEditorResetToDefault;

  /// Section title for the live code editor preview box in appearance settings
  ///
  /// In en, this message translates to:
  /// **'Live preview'**
  String get textEditorLivePreviewTitle;

  /// Label for read only option in text editor
  ///
  /// In en, this message translates to:
  /// **'Read Only'**
  String get textEditorReadOnly;

  /// Title for image selection dialog in Markdown editor
  ///
  /// In en, this message translates to:
  /// **'Select Image'**
  String get selectImageTitle;

  /// Message shown when no images are found in the current folder
  ///
  /// In en, this message translates to:
  /// **'No images found in this folder.'**
  String get noImagesFoundMessage;

  /// Label for showing symbols row in accessory bar
  ///
  /// In en, this message translates to:
  /// **'Show Symbols Row'**
  String get textEditorShowSymbolsBarLabel;

  /// Description for showing symbols row in accessory bar
  ///
  /// In en, this message translates to:
  /// **'Show quick punctuation and bracket shortcuts'**
  String get textEditorShowSymbolsBarDescription;

  /// Label for showing actions row in accessory bar
  ///
  /// In en, this message translates to:
  /// **'Show Actions Row'**
  String get textEditorShowActionsBarLabel;

  /// Label for customizing action buttons in accessory bar
  ///
  /// In en, this message translates to:
  /// **'Customize Action Buttons'**
  String get textEditorCustomizeActionsLabel;

  /// Title for action customizer dialog
  ///
  /// In en, this message translates to:
  /// **'Customize Actions'**
  String get textEditorCustomizeActionsTitle;

  /// Label for the editor redo action
  ///
  /// In en, this message translates to:
  /// **'Redo'**
  String get actionRedo;

  /// Label for moving the text cursor left in the editor
  ///
  /// In en, this message translates to:
  /// **'Move Cursor Left'**
  String get actionCursorLeft;

  /// Label for moving the text cursor right in the editor
  ///
  /// In en, this message translates to:
  /// **'Move Cursor Right'**
  String get actionCursorRight;

  /// Label for selecting the current word in the editor
  ///
  /// In en, this message translates to:
  /// **'Select Word'**
  String get actionSelectWord;

  /// Label for cutting the selection in the editor
  ///
  /// In en, this message translates to:
  /// **'Cut'**
  String get actionCut;

  /// Label for opening find and replace in the editor
  ///
  /// In en, this message translates to:
  /// **'Find & Replace'**
  String get actionFind;

  /// Label for toggling word wrap in the editor
  ///
  /// In en, this message translates to:
  /// **'Word Wrap'**
  String get actionWordWrap;

  /// Label for jumping to a specific line in the editor
  ///
  /// In en, this message translates to:
  /// **'Go to Line'**
  String get actionGoToLine;

  /// Label for moving the cursor to the start of the document
  ///
  /// In en, this message translates to:
  /// **'Go to Start'**
  String get actionGoToStart;

  /// Label for moving the cursor to the end of the document
  ///
  /// In en, this message translates to:
  /// **'Go to End'**
  String get actionGoToEnd;

  /// Label for indenting the selected code or text
  ///
  /// In en, this message translates to:
  /// **'Indent'**
  String get actionIndent;

  /// Label for outdenting the selected code or text
  ///
  /// In en, this message translates to:
  /// **'Outdent'**
  String get actionOutdent;

  /// Label for formatting the code in the editor
  ///
  /// In en, this message translates to:
  /// **'Format Code'**
  String get actionFormat;

  /// Label for toggling read-only mode in the editor
  ///
  /// In en, this message translates to:
  /// **'Toggle Read-Only'**
  String get actionReadOnly;

  /// Option meaning auto-lock reacts only to the screen turning off, not to plain app backgrounding; also reused as the dashboard auto-lock badge label for this mode
  ///
  /// In en, this message translates to:
  /// **'Screen Lock Only'**
  String get screenLockOnlyAutoLockOption;

  /// Subtitle explaining the "Screen Lock Only" option, shown under it in the auto-lock picker dialog and reused as the dashboard auto-lock badge tooltip
  ///
  /// In en, this message translates to:
  /// **'Locks only when the screen turns off — not when the app is backgrounded'**
  String get screenLockOnlyAutoLockOptionSubtitle;

  /// Subtitle in authenticator add sheet for scan option
  ///
  /// In en, this message translates to:
  /// **'Scan a single code or a Google Authenticator transfer QR code'**
  String get authenticatorScanQrSubtitle;

  /// Subtitle in authenticator add sheet for backup file import option
  ///
  /// In en, this message translates to:
  /// **'Import from Aegis, 2FAS, Bitwarden, Ente, Proton, or andOTP backups'**
  String get authenticatorImportBackupsSubtitle;

  /// Success snackbar message after importing Google Authenticator codes
  ///
  /// In en, this message translates to:
  /// **'Imported {count} account(s) from Google Authenticator'**
  String authenticatorGoogleAuthImportSuccess(int count);

  /// Dialog title when Google Authenticator export is split across multiple QR codes
  ///
  /// In en, this message translates to:
  /// **'Additional QR Codes Detected'**
  String get authenticatorMultiQrTitle;

  /// Dialog prompt asking to scan the next QR code in a multi-part export
  ///
  /// In en, this message translates to:
  /// **'Google Authenticator split this export across several QR codes. Scan the next one?'**
  String get authenticatorMultiQrMessage;

  /// Confirmation button label to scan the next QR code in a multi-part export
  ///
  /// In en, this message translates to:
  /// **'Scan Next'**
  String get authenticatorScanNextQr;

  /// Error message when importing Google Authenticator QR code fails
  ///
  /// In en, this message translates to:
  /// **'Failed to import Google Authenticator QR: {error}'**
  String authenticatorGoogleAuthImportError(String error);

  /// Helper text for the password field when importing an optionally encrypted backup
  ///
  /// In en, this message translates to:
  /// **'Only needed if this backup is password-protected'**
  String get passwordInterchangeOptionalPasswordHelper;

  /// Hint when a multi-account QR code was scanned in the single item edit screen
  ///
  /// In en, this message translates to:
  /// **'Filled with the first account ({title}). To import all, scan in the Secure items screen.'**
  String authenticatorSingleAccountImportedHint(String title);

  /// Error message when attempting to advance HOTP in a read-only vault
  ///
  /// In en, this message translates to:
  /// **'Read-only vault — the HOTP counter can\'t advance.'**
  String get authenticatorHotpReadOnlyError;

  /// Error message when saving updated HOTP counter fails
  ///
  /// In en, this message translates to:
  /// **'Could not save the new HOTP counter.'**
  String get authenticatorHotpSaveError;

  /// Tooltip on the HOTP tile advance button
  ///
  /// In en, this message translates to:
  /// **'Generate next code'**
  String get authenticatorGenerateNextCode;

  /// Tooltip and label for the select-all action button in the editor accessory bar
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get actionSelectAll;

  /// Menu item label for select all in the text editor app bar menu
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get textEditorSelectAllMenuItem;

  /// Label for the switch enabling/disabling the caret scrubber in the editor
  ///
  /// In en, this message translates to:
  /// **'Show caret scrubber'**
  String get textEditorShowCaretScrubberLabel;

  /// Description for the caret scrubber switch in editor appearance settings
  ///
  /// In en, this message translates to:
  /// **'Drag strip for precise cursor movement'**
  String get textEditorShowCaretScrubberDescription;

  /// Label for the switch toggling the bottom status bar in the text editor
  ///
  /// In en, this message translates to:
  /// **'Show status bar'**
  String get textEditorShowStatusBarLabel;

  /// Cursor line and column position in text editor status bar
  ///
  /// In en, this message translates to:
  /// **'Ln {line}, Col {column}'**
  String textEditorCursorPosition(int line, int column);

  /// Tooltip for the new file button in the text editor tab bar
  ///
  /// In en, this message translates to:
  /// **'New file'**
  String get textEditorNewFileTooltip;

  /// Menu item to close all tabs except the selected one
  ///
  /// In en, this message translates to:
  /// **'Close others'**
  String get textEditorCloseOtherTabs;

  /// Menu item to close all open tabs
  ///
  /// In en, this message translates to:
  /// **'Close all'**
  String get textEditorCloseAllTabs;

  /// Menu item in text editor to discard changes and reload from vault
  ///
  /// In en, this message translates to:
  /// **'Revert to saved'**
  String get textEditorRevertToSaved;

  /// Title of confirmation dialog when reverting file to saved state
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get textEditorRevertDialogTitle;

  /// Body message of confirmation dialog when reverting file
  ///
  /// In en, this message translates to:
  /// **'Discard unsaved edits and reload the file from the vault?'**
  String get textEditorRevertDialogMessage;

  /// Action button to confirm reverting file changes
  ///
  /// In en, this message translates to:
  /// **'Revert'**
  String get revertButton;

  /// Tooltip for new folder button in text editor drawer
  ///
  /// In en, this message translates to:
  /// **'New folder'**
  String get textEditorNewFolderTooltip;

  /// Field label for folder name
  ///
  /// In en, this message translates to:
  /// **'Folder name'**
  String get textEditorNewFolderFieldLabel;

  /// Context menu item to rename a file or folder
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get textEditorRenameMenuItem;

  /// Dialog title for renaming a file or folder
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get textEditorRenameDialogTitle;

  /// Context menu item to move a file or folder
  ///
  /// In en, this message translates to:
  /// **'Move to...'**
  String get textEditorMoveToMenuItem;

  /// Dialog title for choosing destination directory to move item
  ///
  /// In en, this message translates to:
  /// **'Move to folder'**
  String get textEditorMoveToDialogTitle;

  /// Button in folder picker dialog to confirm destination directory
  ///
  /// In en, this message translates to:
  /// **'Move here'**
  String get textEditorMoveHereButton;

  /// Confirmation dialog title before deleting file or folder
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String textEditorDeleteConfirmTitle(String name);

  /// Confirmation dialog message before deleting file or folder
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\"? Can\'t be undone.'**
  String textEditorDeleteConfirmMessage(String name);

  /// Menu item that opens the video editor for a video file
  ///
  /// In en, this message translates to:
  /// **'Edit video'**
  String get videoEditorEditAction;

  /// App bar button in the video editor that exports the edited video
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get videoEditorExportAction;

  /// Accessibility label for the video editor timeline
  ///
  /// In en, this message translates to:
  /// **'Video timeline'**
  String get videoEditorTimelineLabel;

  /// Video editor button: set the selected segment start to the playhead
  ///
  /// In en, this message translates to:
  /// **'Set start'**
  String get videoEditorSetStart;

  /// Video editor button: set the selected segment end to the playhead
  ///
  /// In en, this message translates to:
  /// **'Set end'**
  String get videoEditorSetEnd;

  /// Video editor button: add a new segment at the playhead
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get videoEditorAddSegment;

  /// Video editor button: split the segment under the playhead in two
  ///
  /// In en, this message translates to:
  /// **'Split'**
  String get videoEditorSplit;

  /// Video editor mode: the marked segments are the parts to keep
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get videoEditorModeKeep;

  /// Video editor mode: the marked segments are the parts to remove
  ///
  /// In en, this message translates to:
  /// **'Cut out'**
  String get videoEditorModeCutOut;

  /// Hint shown in the video editor when there are no segments
  ///
  /// In en, this message translates to:
  /// **'No segments yet. Move the playhead and tap Add.'**
  String get videoEditorNoSegments;

  /// Video editor summary of what will be exported: number of clips and total length
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Output: 1 clip · {duration}} other{Output: {count} clips · {duration}}}'**
  String videoEditorOutputSummary(int count, String duration);

  /// Snackbar when setting a segment start or end would make the segment too short
  ///
  /// In en, this message translates to:
  /// **'That would leave the segment too short.'**
  String get videoEditorBoundaryInvalid;

  /// Snackbar when a segment cannot be added or split at the playhead
  ///
  /// In en, this message translates to:
  /// **'There is no room for a segment here.'**
  String get videoEditorNoRoom;

  /// Snackbar when Export is tapped with no segments to export
  ///
  /// In en, this message translates to:
  /// **'Nothing to export.'**
  String get videoEditorNothingToExport;

  /// Snackbar when exporting from the video editor in a read-only vault
  ///
  /// In en, this message translates to:
  /// **'This vault is read-only, so the edited video can\'t be saved.'**
  String get videoEditorReadOnly;

  /// Error shown when the video editor cannot read the video
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open this video: {message}'**
  String videoEditorLoadFailed(String message);

  /// Tooltip for the video editor timeline zoom-in button
  ///
  /// In en, this message translates to:
  /// **'Zoom in'**
  String get videoEditorZoomIn;

  /// Tooltip for the video editor timeline zoom-out button
  ///
  /// In en, this message translates to:
  /// **'Zoom out'**
  String get videoEditorZoomOut;

  /// Tooltip for the video editor button that shows the whole timeline
  ///
  /// In en, this message translates to:
  /// **'Fit to screen'**
  String get videoEditorZoomFit;

  /// Tooltip for stepping back one video frame in the video editor
  ///
  /// In en, this message translates to:
  /// **'Previous frame'**
  String get videoEditorPrevFrame;

  /// Tooltip for stepping forward one video frame in the video editor
  ///
  /// In en, this message translates to:
  /// **'Next frame'**
  String get videoEditorNextFrame;

  /// Tooltip for the video editor button that jumps to the previous keyframe
  ///
  /// In en, this message translates to:
  /// **'Previous keyframe'**
  String get videoEditorPrevKeyframe;

  /// Tooltip for the video editor button that jumps to the next keyframe
  ///
  /// In en, this message translates to:
  /// **'Next keyframe'**
  String get videoEditorNextKeyframe;

  /// Title of the progress dialog while the video editor exports
  ///
  /// In en, this message translates to:
  /// **'Exporting video'**
  String get videoEditorExporting;

  /// Progress label while exporting several clips
  ///
  /// In en, this message translates to:
  /// **'Cutting clip {current} of {total}'**
  String videoEditorCutting(int current, int total);

  /// Progress label while exporting a single clip
  ///
  /// In en, this message translates to:
  /// **'Cutting…'**
  String get videoEditorCuttingOne;

  /// Progress label while the exported video is being saved into the vault
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get videoEditorSaving;

  /// Snackbar after the video editor finished exporting
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Saved 1 video} other{Saved {count} videos}}'**
  String videoEditorSaved(int count);

  /// Warning appended to the export success message when an audio track was left out
  ///
  /// In en, this message translates to:
  /// **'Some audio tracks couldn\'t be copied.'**
  String get videoEditorAudioDropped;

  /// Snackbar when the video editor export fails
  ///
  /// In en, this message translates to:
  /// **'Export failed: {message}'**
  String videoEditorExportFailed(String message);

  /// Snackbar after the user cancels a video export
  ///
  /// In en, this message translates to:
  /// **'Export cancelled'**
  String get videoEditorExportCancelled;

  /// Title of the video editor export sheet
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get videoEditorExportTitle;

  /// Export sheet summary: number of clips and total length
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 clip · {duration}} other{{count} clips · {duration}}}'**
  String videoEditorExportSummary(int count, String duration);

  /// Export sheet option that joins all clips into a single video
  ///
  /// In en, this message translates to:
  /// **'Merge into one video'**
  String get videoEditorExportMerge;

  /// Export sheet option that writes one file per clip
  ///
  /// In en, this message translates to:
  /// **'Save as separate videos'**
  String get videoEditorExportSeparate;

  /// Explanation in the export sheet of why cut points snap to keyframes
  ///
  /// In en, this message translates to:
  /// **'Cuts are lossless: nothing is re-encoded. Clips start at the keyframe before your start point and end at the keyframe after your end point. The bars under the timeline show what will be saved.'**
  String get videoEditorLosslessNote;

  /// Progress message shown while probing video and keyframes
  ///
  /// In en, this message translates to:
  /// **'Analyzing video…'**
  String get videoEditorAnalyzing;

  /// Title of confirmation dialog when exiting with unsaved edits
  ///
  /// In en, this message translates to:
  /// **'Discard edits?'**
  String get videoEditorDiscardTitle;

  /// Message of confirmation dialog when exiting with unsaved edits
  ///
  /// In en, this message translates to:
  /// **'Unsaved changes. Discard them?'**
  String get videoEditorDiscardMessage;

  /// Button to confirm discarding unsaved edits
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get videoEditorDiscardAction;

  /// Tooltip and label for toggle that previews the cut without gaps
  ///
  /// In en, this message translates to:
  /// **'Preview cut'**
  String get videoEditorPreviewCut;

  /// Title of segments bottom sheet
  ///
  /// In en, this message translates to:
  /// **'Segments'**
  String get videoEditorSegments;

  /// Checkbox or option to overwrite the source file with the edited result
  ///
  /// In en, this message translates to:
  /// **'Replace original video'**
  String get videoEditorReplaceOriginal;

  /// Field label for entering a custom file name during export
  ///
  /// In en, this message translates to:
  /// **'Output file name'**
  String get videoEditorCustomFileName;

  /// Warning shown in export sheet when the source video has subtitle tracks
  ///
  /// In en, this message translates to:
  /// **'Embedded subtitle tracks can\'t be kept in a lossless export.'**
  String get videoEditorSubtitlesWarning;

  /// Button to remove / delete the selected segment
  ///
  /// In en, this message translates to:
  /// **'Remove section'**
  String get videoEditorRemoveSection;

  /// AppBar title of the screen where the file manager skin is chosen
  ///
  /// In en, this message translates to:
  /// **'File Manager Skin'**
  String get fileSkinScreenTitle;

  /// Section header in File Manager Settings above the skin entry
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get fileSkinSectionHeader;

  /// Title of the File Manager Settings row that opens the skin screen
  ///
  /// In en, this message translates to:
  /// **'Skin'**
  String get fileSkinEntryTitle;

  /// Header above the live sample of the file manager on the skin screen
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get fileSkinPreviewHeader;

  /// Header above the list of built-in skins on the skin screen
  ///
  /// In en, this message translates to:
  /// **'Skins'**
  String get fileSkinPresetsHeader;

  /// Header of the skin options that apply to folders
  ///
  /// In en, this message translates to:
  /// **'Folders'**
  String get fileSkinFoldersHeader;

  /// Header of the skin options that apply to text
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get fileSkinTextHeader;

  /// Label of the option that picks which icon set is used
  ///
  /// In en, this message translates to:
  /// **'Icon style'**
  String get fileSkinIconStyleLabel;

  /// Label of the option that picks the box drawn behind an icon (filled, outlined or none)
  ///
  /// In en, this message translates to:
  /// **'Icon background'**
  String get fileSkinContainerLabel;

  /// Label of the option that picks how icons are colored
  ///
  /// In en, this message translates to:
  /// **'Icon color'**
  String get fileSkinIconColorLabel;

  /// Label of the row that picks the custom icon color, shown when icon color is set to custom
  ///
  /// In en, this message translates to:
  /// **'Custom icon color'**
  String get fileSkinCustomIconColorLabel;

  /// Label of the option that picks the color of file or folder names
  ///
  /// In en, this message translates to:
  /// **'Name color'**
  String get fileSkinNameColorLabel;

  /// Label of the option that picks the color of the secondary text such as date and size
  ///
  /// In en, this message translates to:
  /// **'Details color'**
  String get fileSkinDetailsColorLabel;

  /// Title of the switch that draws file and folder names in a monospace font
  ///
  /// In en, this message translates to:
  /// **'Monospace names'**
  String get fileSkinMonospaceLabel;

  /// Subtitle of the monospace names switch
  ///
  /// In en, this message translates to:
  /// **'Use a fixed-width font for file and folder names'**
  String get fileSkinMonospaceDesc;

  /// Icon style choice: the app's original mix of icons
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get fileSkinIconFamilyDefault;

  /// Icon style choice: icons with rounded corners
  ///
  /// In en, this message translates to:
  /// **'Rounded'**
  String get fileSkinIconFamilyRounded;

  /// Icon style choice: icons with sharp corners
  ///
  /// In en, this message translates to:
  /// **'Sharp'**
  String get fileSkinIconFamilySharp;

  /// Icon background choice: a tinted filled box behind the icon
  ///
  /// In en, this message translates to:
  /// **'Filled'**
  String get fileSkinContainerFilled;

  /// Icon background choice: a thin outlined box behind the icon
  ///
  /// In en, this message translates to:
  /// **'Outlined'**
  String get fileSkinContainerOutlined;

  /// Icon background choice: no box, just the icon
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get fileSkinContainerNone;

  /// Icon color choice: files are colored by type, folders use the theme color
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get fileSkinColorAuto;

  /// Icon color choice: use the theme's accent color
  ///
  /// In en, this message translates to:
  /// **'Theme accent'**
  String get fileSkinColorAccent;

  /// Icon color choice: a muted neutral color
  ///
  /// In en, this message translates to:
  /// **'Neutral'**
  String get fileSkinColorNeutral;

  /// Icon color choice: a color picked by the user
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get fileSkinColorCustom;

  /// Value shown, and button label, meaning a color option follows the theme instead of a chosen color
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get fileSkinColorDefault;

  /// Name of the built-in skin that matches the original look
  ///
  /// In en, this message translates to:
  /// **'Classic'**
  String get fileSkinPresetClassic;

  /// Name of the built-in skin with bare outlined icons and no boxes
  ///
  /// In en, this message translates to:
  /// **'Minimal outline'**
  String get fileSkinPresetMinimalOutline;

  /// Name of the built-in skin with outlined icons inside thin frames
  ///
  /// In en, this message translates to:
  /// **'Frames'**
  String get fileSkinPresetFrames;

  /// Name of the built-in skin with solid colorful icons and no boxes
  ///
  /// In en, this message translates to:
  /// **'Vivid'**
  String get fileSkinPresetVivid;

  /// Name of the built-in skin with sharp icons and monospaced names
  ///
  /// In en, this message translates to:
  /// **'Terminal'**
  String get fileSkinPresetTerminal;

  /// Label shown when the skin is a custom mix that matches no built-in skin
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get fileSkinPresetCustom;

  /// Persistent warning above the carrier list explaining why selected archives block composite vault creation and must be removed.
  ///
  /// In en, this message translates to:
  /// **'Remove the archive to continue. Archives can\'t be composite carriers because adding a vault can corrupt them.'**
  String get compositeArchiveCarrierBlockingWarning;

  /// Short warning shown beside an archive in the composite carrier list.
  ///
  /// In en, this message translates to:
  /// **'Unsupported archive — remove it from the selection.'**
  String get compositeArchiveCarrierRowWarning;

  /// Explains that Keep mode exports selected video segments and excludes other footage.
  ///
  /// In en, this message translates to:
  /// **'Export the selected segments and discard everything else.'**
  String get videoEditorKeepModeDescription;

  /// Explains that Cut Out mode removes selected video segments and keeps the rest.
  ///
  /// In en, this message translates to:
  /// **'Remove the selected segments and export the remaining footage.'**
  String get videoEditorCutOutModeDescription;

  /// Setting label for tapping the left or right screen edge to change media items.
  ///
  /// In en, this message translates to:
  /// **'Tap edges to navigate'**
  String get tapEdgesToNavigateTitle;

  /// Setting label for double-tapping the video or audio screen to play or pause instead of zooming.
  ///
  /// In en, this message translates to:
  /// **'Double-tap to play/pause'**
  String get doubleTapPlayPauseTitle;

  /// Setting label for double-tapping the left or right side of a video to skip backward or forward.
  ///
  /// In en, this message translates to:
  /// **'Double-tap to skip'**
  String get doubleTapSkipTitle;

  /// Label of the slider that sets how many seconds one double-tap skips.
  ///
  /// In en, this message translates to:
  /// **'Skip time'**
  String get doubleTapSkipDurationTitle;

  /// Setting label for wrapping playlist navigation from the last item to the first.
  ///
  /// In en, this message translates to:
  /// **'Loop playlist'**
  String get loopPlaylistTitle;

  /// Settings toggle for showing decrypted file names in the media notification and connected media controls
  ///
  /// In en, this message translates to:
  /// **'Show file names in media notifications'**
  String get showFileNamesInMediaNotificationTitle;

  /// Explains that enabling this may expose decrypted file names on the notification, lock screen, and connected devices
  ///
  /// In en, this message translates to:
  /// **'Displays decrypted file names in the notification, lock screen, and on connected devices.'**
  String get showFileNamesInMediaNotificationSubtitle;

  /// Tooltip for choosing the text file encoding in the editor.
  ///
  /// In en, this message translates to:
  /// **'Text encoding'**
  String get textEditorEncodingTooltip;

  /// Shown when the selected encoding cannot represent edited text.
  ///
  /// In en, this message translates to:
  /// **'Some characters cannot be saved using this encoding.'**
  String get textEditorEncodingEncodeError;

  /// Setting for showing or hiding the open-file tab row in the editor.
  ///
  /// In en, this message translates to:
  /// **'Show editor tabs'**
  String get textEditorShowTabBarLabel;

  /// Setting for automatically hiding the editor tab row while scrolling down.
  ///
  /// In en, this message translates to:
  /// **'Hide tabs on scroll'**
  String get textEditorAutoHideTabBarLabel;

  /// Explains how scrolling down hides the editor tabs and scrolling up reveals them.
  ///
  /// In en, this message translates to:
  /// **'Hide the tab bar when scrolling down; scroll up to show it again.'**
  String get textEditorAutoHideTabBarDescription;

  /// Snackbar shown when locking a container takes longer because active operations must finish first
  ///
  /// In en, this message translates to:
  /// **'Waiting for current operations to finish before locking…'**
  String get lockWaitingForOperationsMessage;

  /// Status shown while a mirror proxy is still writing vault changes to its storage provider.
  ///
  /// In en, this message translates to:
  /// **'Saving vault changes to storage'**
  String get mirrorSyncActivityLabel;

  /// No description provided for @seekGestureSensitivityTitle.
  ///
  /// In en, this message translates to:
  /// **'Seek gesture sensitivity'**
  String get seekGestureSensitivityTitle;

  /// No description provided for @volumeGestureSensitivityTitle.
  ///
  /// In en, this message translates to:
  /// **'Volume gesture sensitivity'**
  String get volumeGestureSensitivityTitle;

  /// No description provided for @brightnessGestureSensitivityTitle.
  ///
  /// In en, this message translates to:
  /// **'Brightness gesture sensitivity'**
  String get brightnessGestureSensitivityTitle;

  /// No description provided for @thumbnailSettingsHeader.
  ///
  /// In en, this message translates to:
  /// **'Thumbnail Generation'**
  String get thumbnailSettingsHeader;

  /// No description provided for @thumbnailGenerationStrategyTitle.
  ///
  /// In en, this message translates to:
  /// **'Thumbnail frame strategy'**
  String get thumbnailGenerationStrategyTitle;

  /// No description provided for @thumbnailFirstFrameOption.
  ///
  /// In en, this message translates to:
  /// **'First frame'**
  String get thumbnailFirstFrameOption;

  /// No description provided for @thumbnailPercentageFrameOption.
  ///
  /// In en, this message translates to:
  /// **'Frame at position'**
  String get thumbnailPercentageFrameOption;

  /// No description provided for @thumbnailHybridOption.
  ///
  /// In en, this message translates to:
  /// **'Hybrid (skip blank opening)'**
  String get thumbnailHybridOption;

  /// No description provided for @thumbnailFramePositionTitle.
  ///
  /// In en, this message translates to:
  /// **'Preferred frame position'**
  String get thumbnailFramePositionTitle;

  /// No description provided for @volumeBoostHeader.
  ///
  /// In en, this message translates to:
  /// **'Volume Boost'**
  String get volumeBoostHeader;

  /// No description provided for @volumeBoostTitle.
  ///
  /// In en, this message translates to:
  /// **'Enable volume boost'**
  String get volumeBoostTitle;

  /// No description provided for @volumeBoostGainTitle.
  ///
  /// In en, this message translates to:
  /// **'Boost amount'**
  String get volumeBoostGainTitle;

  /// No description provided for @decoderSelectionHeader.
  ///
  /// In en, this message translates to:
  /// **'Decoder Selection'**
  String get decoderSelectionHeader;

  /// No description provided for @videoDecoderTitle.
  ///
  /// In en, this message translates to:
  /// **'Video decoder'**
  String get videoDecoderTitle;

  /// No description provided for @audioDecoderTitle.
  ///
  /// In en, this message translates to:
  /// **'Audio decoder'**
  String get audioDecoderTitle;

  /// No description provided for @decoderAutoOption.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get decoderAutoOption;

  /// No description provided for @decoderHardwareOption.
  ///
  /// In en, this message translates to:
  /// **'Hardware'**
  String get decoderHardwareOption;

  /// No description provided for @decoderSoftwareOption.
  ///
  /// In en, this message translates to:
  /// **'Software'**
  String get decoderSoftwareOption;

  /// No description provided for @decoderFfmpegOption.
  ///
  /// In en, this message translates to:
  /// **'FFmpeg'**
  String get decoderFfmpegOption;

  /// Warning title shown when deleting imported files from the entire Local Storage root
  ///
  /// In en, this message translates to:
  /// **'Delete files from the Local Storage root?'**
  String get autoSyncLocalRootDeleteWarningTitle;

  /// Explains the consequences of deleting imported files when syncing the entire Local Storage root into a vault
  ///
  /// In en, this message translates to:
  /// **'This one-way sync scans the entire Local Storage root. With Delete source files after import on, files copied into the vault and verified by SHA-256 are removed from your device. Continue only if you want those originals deleted.'**
  String get autoSyncLocalRootDeleteWarningMessage;

  /// Explicit confirmation button for the Local Storage root deletion warning
  ///
  /// In en, this message translates to:
  /// **'I understand'**
  String get autoSyncLocalRootDeleteWarningConfirm;

  /// No description provided for @autoSyncScheduledTitle.
  ///
  /// In en, this message translates to:
  /// **'Run daily while the vault is locked'**
  String get autoSyncScheduledTitle;

  /// No description provided for @autoSyncScheduledSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Runs in the background when the app is closed. Android may delay it or stop a long run. The vault re-locks when done.'**
  String get autoSyncScheduledSubtitle;

  /// No description provided for @autoSyncScheduledSetupRequired.
  ///
  /// In en, this message translates to:
  /// **'Requires Full automation access and a saved vault password.'**
  String get autoSyncScheduledSetupRequired;

  /// No description provided for @autoSyncScheduledConfigure.
  ///
  /// In en, this message translates to:
  /// **'Set up background access'**
  String get autoSyncScheduledConfigure;

  /// No description provided for @autoSyncScheduleWarningTitle.
  ///
  /// In en, this message translates to:
  /// **'Enable scheduled sync?'**
  String get autoSyncScheduleWarningTitle;

  /// No description provided for @autoSyncScheduleWarningMessage.
  ///
  /// In en, this message translates to:
  /// **'The app unlocks this vault in the background once a day and locks it after syncing. Android may delay runs. With delete-after-import on, a source file is removed only after the vault copy is committed and its size and SHA-256 match.'**
  String get autoSyncScheduleWarningMessage;

  /// No description provided for @autoSyncScheduleEnable.
  ///
  /// In en, this message translates to:
  /// **'Enable schedule'**
  String get autoSyncScheduleEnable;

  /// No description provided for @autoSyncScheduleNotificationRequired.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications so Android can show “Syncing vault...” during background sync.'**
  String get autoSyncScheduleNotificationRequired;

  /// No description provided for @autoSyncScheduleFailed.
  ///
  /// In en, this message translates to:
  /// **'Rule saved, but the scheduled sync could not be enabled.'**
  String get autoSyncScheduleFailed;

  /// No description provided for @autoSyncSavedScheduled.
  ///
  /// In en, this message translates to:
  /// **'Rule and daily schedule saved.'**
  String get autoSyncSavedScheduled;

  /// Label for selecting the local time of a scheduled daily vault sync.
  ///
  /// In en, this message translates to:
  /// **'Daily run time'**
  String get autoSyncScheduledTimeTitle;

  /// Explains that the schedule uses local time and suggests how to test it soon.
  ///
  /// In en, this message translates to:
  /// **'Device local time. To test, pick a time a minute or two ahead; Android may run it later.'**
  String get autoSyncScheduledTimeSubtitle;

  /// No description provided for @autoSyncExactAlarmAccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Allow exact alarms for daily sync?'**
  String get autoSyncExactAlarmAccessTitle;

  /// No description provided for @autoSyncExactAlarmAccessMessage.
  ///
  /// In en, this message translates to:
  /// **'Android requires Alarms & reminders access to start a daily sync while the app is closed. Allow it on the next screen, return here, then turn Scheduled sync on again.'**
  String get autoSyncExactAlarmAccessMessage;

  /// No description provided for @autoSyncExactAlarmAccessOpen.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get autoSyncExactAlarmAccessOpen;

  /// No description provided for @autoSyncExactAlarmAccessUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open Android alarm settings. Enable Alarms & reminders for Vault Explorer manually, then retry.'**
  String get autoSyncExactAlarmAccessUnavailable;

  /// Title of the permission prompt shown when opening Local Storage without All files access
  ///
  /// In en, this message translates to:
  /// **'Allow access to Local Storage'**
  String get localStoragePermissionTitle;

  /// Button label to grant the permission needed to browse Local Storage
  ///
  /// In en, this message translates to:
  /// **'Grant Access'**
  String get localStorageGrantAccess;

  /// Title of the prompt asking whether to hide storage locations after access is declined
  ///
  /// In en, this message translates to:
  /// **'Hide storage locations?'**
  String get hideStorageLocationsTitle;

  /// Prompt asking whether to hide Local Storage and other storage locations after permission is declined
  ///
  /// In en, this message translates to:
  /// **'All files access wasn\'t granted. Hide Local Storage and added locations from the sidebar? You can show them again in Settings.'**
  String get hideStorageLocationsPrompt;

  /// Button label for hiding a storage location section from the sidebar
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get hide;

  /// Title of the bottom sheet with picture adjustment sliders in the media viewer
  ///
  /// In en, this message translates to:
  /// **'Adjustments'**
  String get adjustmentsSheetTitle;

  /// Slider label: brightness of the displayed image/video (not the device screen brightness)
  ///
  /// In en, this message translates to:
  /// **'Brightness'**
  String get adjustmentBrightness;

  /// Slider label: contrast of the displayed image/video
  ///
  /// In en, this message translates to:
  /// **'Contrast'**
  String get adjustmentContrast;

  /// Slider label: color saturation of the displayed image/video
  ///
  /// In en, this message translates to:
  /// **'Saturation'**
  String get adjustmentSaturation;

  /// Slider label: hue rotation of the displayed image/video
  ///
  /// In en, this message translates to:
  /// **'Hue'**
  String get adjustmentHue;

  /// Slider label: gamma (midtone brightness curve) of the displayed image/video
  ///
  /// In en, this message translates to:
  /// **'Gamma'**
  String get adjustmentGamma;

  /// Switch: use the current adjustments for every file in the playlist
  ///
  /// In en, this message translates to:
  /// **'Apply to all files'**
  String get adjustmentsApplyToAll;

  /// Button: while held, shows the original image/video without adjustments
  ///
  /// In en, this message translates to:
  /// **'Hold to compare'**
  String get adjustmentsCompareHold;

  /// Picture adjustment preset: boosted contrast and saturation (not the file skin preset)
  ///
  /// In en, this message translates to:
  /// **'Vivid'**
  String get adjustmentPresetVivid;

  /// Picture adjustment preset: black and white, short label for a chip
  ///
  /// In en, this message translates to:
  /// **'B&W'**
  String get adjustmentPresetBlackAndWhite;

  /// Picture adjustment preset with warmer colors
  ///
  /// In en, this message translates to:
  /// **'Warm'**
  String get adjustmentPresetWarm;

  /// Picture adjustment preset with cooler colors
  ///
  /// In en, this message translates to:
  /// **'Cool'**
  String get adjustmentPresetCool;

  /// Section header for technical properties of a video file
  ///
  /// In en, this message translates to:
  /// **'VIDEO & AUDIO'**
  String get videoFilePropertiesSectionHeader;

  /// Media file duration property label
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get durationLabel;

  /// Video display rotation property label
  ///
  /// In en, this message translates to:
  /// **'Rotation'**
  String get rotationLabel;

  /// Video stream bitrate property label
  ///
  /// In en, this message translates to:
  /// **'Video Bitrate'**
  String get videoBitrateLabel;

  /// Audio stream bitrate property label
  ///
  /// In en, this message translates to:
  /// **'Audio Bitrate'**
  String get audioBitrateLabel;

  /// Audio sample rate property label
  ///
  /// In en, this message translates to:
  /// **'Sample Rate'**
  String get sampleRateLabel;

  /// Number of channels in the audio stream
  ///
  /// In en, this message translates to:
  /// **'Audio Channels'**
  String get audioChannelsLabel;

  /// Number of subtitle tracks in the media file
  ///
  /// In en, this message translates to:
  /// **'Subtitle Tracks'**
  String get subtitleTracksLabel;

  /// No description provided for @skinActionAccent.
  ///
  /// In en, this message translates to:
  /// **'Action accent'**
  String get skinActionAccent;

  /// No description provided for @skinEmphasisForActionIconsActiveControlsProgressAndLinks.
  ///
  /// In en, this message translates to:
  /// **'Emphasis for action icons, active controls, progress, and links.'**
  String get skinEmphasisForActionIconsActiveControlsProgressAndLinks;

  /// No description provided for @skinTextAndIconsOnAccentButtons.
  ///
  /// In en, this message translates to:
  /// **'Text and icons on accent buttons'**
  String get skinTextAndIconsOnAccentButtons;

  /// No description provided for @skinForegroundForButtonsFilledWithTheActionAccentColor.
  ///
  /// In en, this message translates to:
  /// **'Foreground for buttons filled with the Action accent color.'**
  String get skinForegroundForButtonsFilledWithTheActionAccentColor;

  /// No description provided for @skinSelectionAndIconTileBackground.
  ///
  /// In en, this message translates to:
  /// **'Selection and icon tile background'**
  String get skinSelectionAndIconTileBackground;

  /// No description provided for @skinSelectedFilesAndVaultFormat076e52.
  ///
  /// In en, this message translates to:
  /// **'Selected files and vault format icon tiles use this color. Floating button fill has its own setting.'**
  String get skinSelectedFilesAndVaultFormat076e52;

  /// No description provided for @skinTextAndIconsOnSelectionColors.
  ///
  /// In en, this message translates to:
  /// **'Text and icons on selection colors'**
  String get skinTextAndIconsOnSelectionColors;

  /// No description provided for @skinForegroundForIconTilesAndOtherPrimaryContainerSurfaces.
  ///
  /// In en, this message translates to:
  /// **'Foreground for icon tiles and other primary-container surfaces.'**
  String get skinForegroundForIconTilesAndOtherPrimaryContainerSurfaces;

  /// No description provided for @skinSteadyMainAccent.
  ///
  /// In en, this message translates to:
  /// **'Steady main accent'**
  String get skinSteadyMainAccent;

  /// No description provided for @skinAPrimaryAccentThatStaysTheSameInLightAndDarkSurfaces.
  ///
  /// In en, this message translates to:
  /// **'A primary accent that stays the same in light and dark surfaces.'**
  String get skinAPrimaryAccentThatStaysTheSameInLightAndDarkSurfaces;

  /// No description provided for @skinMutedSteadyMainAccent.
  ///
  /// In en, this message translates to:
  /// **'Muted steady main accent'**
  String get skinMutedSteadyMainAccent;

  /// No description provided for @skinASofterVersionOfTheSteadyPrimaryAccent.
  ///
  /// In en, this message translates to:
  /// **'A softer version of the steady primary accent.'**
  String get skinASofterVersionOfTheSteadyPrimaryAccent;

  /// No description provided for @skinTextOnSteadyMainAccent.
  ///
  /// In en, this message translates to:
  /// **'Text on steady main accent'**
  String get skinTextOnSteadyMainAccent;

  /// No description provided for @skinForegroundForPrimaryFixedColors.
  ///
  /// In en, this message translates to:
  /// **'Foreground for primary fixed colors.'**
  String get skinForegroundForPrimaryFixedColors;

  /// No description provided for @skinMutedTextOnSteadyMainAccent.
  ///
  /// In en, this message translates to:
  /// **'Muted text on steady main accent'**
  String get skinMutedTextOnSteadyMainAccent;

  /// No description provided for @skinSecondaryForegroundForPrimaryFixedColors.
  ///
  /// In en, this message translates to:
  /// **'Secondary foreground for primary fixed colors.'**
  String get skinSecondaryForegroundForPrimaryFixedColors;

  /// No description provided for @skinSecondaryAccent.
  ///
  /// In en, this message translates to:
  /// **'Secondary accent'**
  String get skinSecondaryAccent;

  /// No description provided for @skinSupportingActionsAndLessProminentHighlights.
  ///
  /// In en, this message translates to:
  /// **'Supporting actions and less prominent highlights.'**
  String get skinSupportingActionsAndLessProminentHighlights;

  /// No description provided for @skinTextOnSecondaryAccent.
  ///
  /// In en, this message translates to:
  /// **'Text on secondary accent'**
  String get skinTextOnSecondaryAccent;

  /// No description provided for @skinLabelsAndIconsOnSecondaryColoredAreas.
  ///
  /// In en, this message translates to:
  /// **'Labels and icons on secondary colored areas.'**
  String get skinLabelsAndIconsOnSecondaryColoredAreas;

  /// No description provided for @skinSecondaryBackground.
  ///
  /// In en, this message translates to:
  /// **'Secondary background'**
  String get skinSecondaryBackground;

  /// No description provided for @skinSoftFillForSupportingContent.
  ///
  /// In en, this message translates to:
  /// **'Soft fill for supporting content.'**
  String get skinSoftFillForSupportingContent;

  /// No description provided for @skinTextOnSecondaryBackgrounds.
  ///
  /// In en, this message translates to:
  /// **'Text on secondary backgrounds'**
  String get skinTextOnSecondaryBackgrounds;

  /// No description provided for @skinForegroundForSecondaryContainers.
  ///
  /// In en, this message translates to:
  /// **'Foreground for secondary containers.'**
  String get skinForegroundForSecondaryContainers;

  /// No description provided for @skinSteadySecondaryAccent.
  ///
  /// In en, this message translates to:
  /// **'Steady secondary accent'**
  String get skinSteadySecondaryAccent;

  /// No description provided for @skinASecondaryAccentThatStaysTheSameAcrossSurfaces.
  ///
  /// In en, this message translates to:
  /// **'A secondary accent that stays the same across surfaces.'**
  String get skinASecondaryAccentThatStaysTheSameAcrossSurfaces;

  /// No description provided for @skinMutedSteadySecondaryAccent.
  ///
  /// In en, this message translates to:
  /// **'Muted steady secondary accent'**
  String get skinMutedSteadySecondaryAccent;

  /// No description provided for @skinASofterVersionOfTheSteadySecondaryAccent.
  ///
  /// In en, this message translates to:
  /// **'A softer version of the steady secondary accent.'**
  String get skinASofterVersionOfTheSteadySecondaryAccent;

  /// No description provided for @skinTextOnSteadySecondaryAccent.
  ///
  /// In en, this message translates to:
  /// **'Text on steady secondary accent'**
  String get skinTextOnSteadySecondaryAccent;

  /// No description provided for @skinForegroundForSecondaryFixedColors.
  ///
  /// In en, this message translates to:
  /// **'Foreground for secondary fixed colors.'**
  String get skinForegroundForSecondaryFixedColors;

  /// No description provided for @skinMutedTextOnSteadySecondaryAccent.
  ///
  /// In en, this message translates to:
  /// **'Muted text on steady secondary accent'**
  String get skinMutedTextOnSteadySecondaryAccent;

  /// No description provided for @skinSecondaryForegroundForSecondaryFixedColors.
  ///
  /// In en, this message translates to:
  /// **'Secondary foreground for secondary fixed colors.'**
  String get skinSecondaryForegroundForSecondaryFixedColors;

  /// No description provided for @skinExtraAccentColor.
  ///
  /// In en, this message translates to:
  /// **'Extra accent color'**
  String get skinExtraAccentColor;

  /// No description provided for @skinDecorativeHighlightsAndContrastingAccents.
  ///
  /// In en, this message translates to:
  /// **'Decorative highlights and contrasting accents.'**
  String get skinDecorativeHighlightsAndContrastingAccents;

  /// No description provided for @skinTextOnExtraAccent.
  ///
  /// In en, this message translates to:
  /// **'Text on extra accent'**
  String get skinTextOnExtraAccent;

  /// No description provided for @skinLabelsAndIconsOnTertiaryColoredAreas.
  ///
  /// In en, this message translates to:
  /// **'Labels and icons on tertiary colored areas.'**
  String get skinLabelsAndIconsOnTertiaryColoredAreas;

  /// No description provided for @skinExtraAccentBackground.
  ///
  /// In en, this message translates to:
  /// **'Extra accent background'**
  String get skinExtraAccentBackground;

  /// No description provided for @skinSoftFillForTertiaryContent.
  ///
  /// In en, this message translates to:
  /// **'Soft fill for tertiary content.'**
  String get skinSoftFillForTertiaryContent;

  /// No description provided for @skinTextOnExtraAccentBackgrounds.
  ///
  /// In en, this message translates to:
  /// **'Text on extra accent backgrounds'**
  String get skinTextOnExtraAccentBackgrounds;

  /// No description provided for @skinForegroundForTertiaryContainers.
  ///
  /// In en, this message translates to:
  /// **'Foreground for tertiary containers.'**
  String get skinForegroundForTertiaryContainers;

  /// No description provided for @skinSteadyExtraAccent.
  ///
  /// In en, this message translates to:
  /// **'Steady extra accent'**
  String get skinSteadyExtraAccent;

  /// No description provided for @skinATertiaryAccentThatStaysTheSameAcrossSurfaces.
  ///
  /// In en, this message translates to:
  /// **'A tertiary accent that stays the same across surfaces.'**
  String get skinATertiaryAccentThatStaysTheSameAcrossSurfaces;

  /// No description provided for @skinMutedSteadyExtraAccent.
  ///
  /// In en, this message translates to:
  /// **'Muted steady extra accent'**
  String get skinMutedSteadyExtraAccent;

  /// No description provided for @skinASofterVersionOfTheSteadyTertiaryAccent.
  ///
  /// In en, this message translates to:
  /// **'A softer version of the steady tertiary accent.'**
  String get skinASofterVersionOfTheSteadyTertiaryAccent;

  /// No description provided for @skinTextOnSteadyExtraAccent.
  ///
  /// In en, this message translates to:
  /// **'Text on steady extra accent'**
  String get skinTextOnSteadyExtraAccent;

  /// No description provided for @skinForegroundForTertiaryFixedColors.
  ///
  /// In en, this message translates to:
  /// **'Foreground for tertiary fixed colors.'**
  String get skinForegroundForTertiaryFixedColors;

  /// No description provided for @skinMutedTextOnSteadyExtraAccent.
  ///
  /// In en, this message translates to:
  /// **'Muted text on steady extra accent'**
  String get skinMutedTextOnSteadyExtraAccent;

  /// No description provided for @skinSecondaryForegroundForTertiaryFixedColors.
  ///
  /// In en, this message translates to:
  /// **'Secondary foreground for tertiary fixed colors.'**
  String get skinSecondaryForegroundForTertiaryFixedColors;

  /// No description provided for @skinErrorColor.
  ///
  /// In en, this message translates to:
  /// **'Error color'**
  String get skinErrorColor;

  /// No description provided for @skinErrorsDestructiveActionsAndInvalidInput.
  ///
  /// In en, this message translates to:
  /// **'Errors, destructive actions, and invalid input.'**
  String get skinErrorsDestructiveActionsAndInvalidInput;

  /// No description provided for @skinTextOnErrorColor.
  ///
  /// In en, this message translates to:
  /// **'Text on error color'**
  String get skinTextOnErrorColor;

  /// No description provided for @skinLabelsAndIconsOnErrorColoredAreas.
  ///
  /// In en, this message translates to:
  /// **'Labels and icons on error-colored areas.'**
  String get skinLabelsAndIconsOnErrorColoredAreas;

  /// No description provided for @skinErrorBackground.
  ///
  /// In en, this message translates to:
  /// **'Error background'**
  String get skinErrorBackground;

  /// No description provided for @skinSoftFillBehindErrorMessages.
  ///
  /// In en, this message translates to:
  /// **'Soft fill behind error messages.'**
  String get skinSoftFillBehindErrorMessages;

  /// No description provided for @skinTextOnErrorBackgrounds.
  ///
  /// In en, this message translates to:
  /// **'Text on error backgrounds'**
  String get skinTextOnErrorBackgrounds;

  /// No description provided for @skinForegroundForErrorContainers.
  ///
  /// In en, this message translates to:
  /// **'Foreground for error containers.'**
  String get skinForegroundForErrorContainers;

  /// No description provided for @skinPageBackground.
  ///
  /// In en, this message translates to:
  /// **'Page background'**
  String get skinPageBackground;

  /// No description provided for @skinTheMainBackgroundBehindAppContent.
  ///
  /// In en, this message translates to:
  /// **'The main background behind app content.'**
  String get skinTheMainBackgroundBehindAppContent;

  /// No description provided for @skinMainTextAndIcons.
  ///
  /// In en, this message translates to:
  /// **'Main text and icons'**
  String get skinMainTextAndIcons;

  /// No description provided for @skinPrimaryContentDrawnOnPageAndCardBackgrounds.
  ///
  /// In en, this message translates to:
  /// **'Primary content drawn on page and card backgrounds.'**
  String get skinPrimaryContentDrawnOnPageAndCardBackgrounds;

  /// No description provided for @skinDimmedBackground.
  ///
  /// In en, this message translates to:
  /// **'Dimmed background'**
  String get skinDimmedBackground;

  /// No description provided for @skinTheDarkestNeutralSurfaceLayer.
  ///
  /// In en, this message translates to:
  /// **'The darkest neutral surface layer.'**
  String get skinTheDarkestNeutralSurfaceLayer;

  /// No description provided for @skinBrightBackground.
  ///
  /// In en, this message translates to:
  /// **'Bright background'**
  String get skinBrightBackground;

  /// No description provided for @skinTheLightestNeutralSurfaceLayer.
  ///
  /// In en, this message translates to:
  /// **'The lightest neutral surface layer.'**
  String get skinTheLightestNeutralSurfaceLayer;

  /// No description provided for @skinDeepestCardLayer.
  ///
  /// In en, this message translates to:
  /// **'Deepest card layer'**
  String get skinDeepestCardLayer;

  /// No description provided for @skinTheLowestAndQuietestSurfaceContainer.
  ///
  /// In en, this message translates to:
  /// **'The lowest and quietest surface container.'**
  String get skinTheLowestAndQuietestSurfaceContainer;

  /// No description provided for @skinLowCardLayer.
  ///
  /// In en, this message translates to:
  /// **'Low card layer'**
  String get skinLowCardLayer;

  /// No description provided for @skinSubtleCardsAndRecessedAreas.
  ///
  /// In en, this message translates to:
  /// **'Subtle cards and recessed areas.'**
  String get skinSubtleCardsAndRecessedAreas;

  /// No description provided for @skinStandardCardLayer.
  ///
  /// In en, this message translates to:
  /// **'Standard card layer'**
  String get skinStandardCardLayer;

  /// No description provided for @skinCommonCardsAndGroupedContent.
  ///
  /// In en, this message translates to:
  /// **'Common cards and grouped content.'**
  String get skinCommonCardsAndGroupedContent;

  /// No description provided for @skinRaisedCardLayer.
  ///
  /// In en, this message translates to:
  /// **'Raised card layer'**
  String get skinRaisedCardLayer;

  /// No description provided for @skinRaisedCardsMenusAndAppBars.
  ///
  /// In en, this message translates to:
  /// **'Raised cards, menus, and app bars.'**
  String get skinRaisedCardsMenusAndAppBars;

  /// No description provided for @skinTopCardLayer.
  ///
  /// In en, this message translates to:
  /// **'Top card layer'**
  String get skinTopCardLayer;

  /// No description provided for @skinProminentPanelsAndSelectedSurfaces.
  ///
  /// In en, this message translates to:
  /// **'Prominent panels and selected surfaces.'**
  String get skinProminentPanelsAndSelectedSurfaces;

  /// No description provided for @skinSecondaryTextAndIcons.
  ///
  /// In en, this message translates to:
  /// **'Secondary text and icons'**
  String get skinSecondaryTextAndIcons;

  /// No description provided for @skinDetailsHintsAndSupportingLabels.
  ///
  /// In en, this message translates to:
  /// **'Details, hints, and supporting labels.'**
  String get skinDetailsHintsAndSupportingLabels;

  /// No description provided for @skinStrongBorder.
  ///
  /// In en, this message translates to:
  /// **'Strong border'**
  String get skinStrongBorder;

  /// No description provided for @skinVisibleBordersAndSeparators.
  ///
  /// In en, this message translates to:
  /// **'Visible borders and separators.'**
  String get skinVisibleBordersAndSeparators;

  /// No description provided for @skinSubtleBorder.
  ///
  /// In en, this message translates to:
  /// **'Subtle border'**
  String get skinSubtleBorder;

  /// No description provided for @skinQuietOutlinesAndLowEmphasisSeparators.
  ///
  /// In en, this message translates to:
  /// **'Quiet outlines and low emphasis separators.'**
  String get skinQuietOutlinesAndLowEmphasisSeparators;

  /// No description provided for @skinShadowTint.
  ///
  /// In en, this message translates to:
  /// **'Shadow tint'**
  String get skinShadowTint;

  /// No description provided for @skinTintUsedByElevatedSurfaces.
  ///
  /// In en, this message translates to:
  /// **'Tint used by elevated surfaces.'**
  String get skinTintUsedByElevatedSurfaces;

  /// No description provided for @skinModalBackdrop.
  ///
  /// In en, this message translates to:
  /// **'Modal backdrop'**
  String get skinModalBackdrop;

  /// No description provided for @skinTintBehindDialogsAndModalSheets.
  ///
  /// In en, this message translates to:
  /// **'Tint behind dialogs and modal sheets.'**
  String get skinTintBehindDialogsAndModalSheets;

  /// No description provided for @skinInvertedSurface.
  ///
  /// In en, this message translates to:
  /// **'Inverted surface'**
  String get skinInvertedSurface;

  /// No description provided for @skinAContrastingSurfaceForInverseElements.
  ///
  /// In en, this message translates to:
  /// **'A contrasting surface for inverse elements.'**
  String get skinAContrastingSurfaceForInverseElements;

  /// No description provided for @skinTextOnInvertedSurfaces.
  ///
  /// In en, this message translates to:
  /// **'Text on inverted surfaces'**
  String get skinTextOnInvertedSurfaces;

  /// No description provided for @skinForegroundUsedOverInverseSurfaces.
  ///
  /// In en, this message translates to:
  /// **'Foreground used over inverse surfaces.'**
  String get skinForegroundUsedOverInverseSurfaces;

  /// No description provided for @skinInvertedMainAccent.
  ///
  /// In en, this message translates to:
  /// **'Inverted main accent'**
  String get skinInvertedMainAccent;

  /// No description provided for @skinPrimaryAccentUsedOnInverseSurfaces.
  ///
  /// In en, this message translates to:
  /// **'Primary accent used on inverse surfaces.'**
  String get skinPrimaryAccentUsedOnInverseSurfaces;

  /// No description provided for @skinElevationTint.
  ///
  /// In en, this message translates to:
  /// **'Elevation tint'**
  String get skinElevationTint;

  /// No description provided for @skinTintAppliedToElevatedSurfaces.
  ///
  /// In en, this message translates to:
  /// **'Tint applied to elevated surfaces.'**
  String get skinTintAppliedToElevatedSurfaces;

  /// No description provided for @skinSuccessColor.
  ///
  /// In en, this message translates to:
  /// **'Success color'**
  String get skinSuccessColor;

  /// No description provided for @skinCompletedActionsAndPositiveStatus.
  ///
  /// In en, this message translates to:
  /// **'Completed actions and positive status.'**
  String get skinCompletedActionsAndPositiveStatus;

  /// No description provided for @skinTextOnSuccessColor.
  ///
  /// In en, this message translates to:
  /// **'Text on success color'**
  String get skinTextOnSuccessColor;

  /// No description provided for @skinForegroundForSuccessColoredContent.
  ///
  /// In en, this message translates to:
  /// **'Foreground for success-colored content.'**
  String get skinForegroundForSuccessColoredContent;

  /// No description provided for @skinSuccessBackground.
  ///
  /// In en, this message translates to:
  /// **'Success background'**
  String get skinSuccessBackground;

  /// No description provided for @skinSoftFillBehindPositiveStatusMessages.
  ///
  /// In en, this message translates to:
  /// **'Soft fill behind positive status messages.'**
  String get skinSoftFillBehindPositiveStatusMessages;

  /// No description provided for @skinTextOnSuccessBackgrounds.
  ///
  /// In en, this message translates to:
  /// **'Text on success backgrounds'**
  String get skinTextOnSuccessBackgrounds;

  /// No description provided for @skinForegroundForSuccessContainers.
  ///
  /// In en, this message translates to:
  /// **'Foreground for success containers.'**
  String get skinForegroundForSuccessContainers;

  /// No description provided for @skinWarningColor.
  ///
  /// In en, this message translates to:
  /// **'Warning color'**
  String get skinWarningColor;

  /// No description provided for @skinCautionAttentionAndPendingStatus.
  ///
  /// In en, this message translates to:
  /// **'Caution, attention, and pending status.'**
  String get skinCautionAttentionAndPendingStatus;

  /// No description provided for @skinTextOnWarningColor.
  ///
  /// In en, this message translates to:
  /// **'Text on warning color'**
  String get skinTextOnWarningColor;

  /// No description provided for @skinForegroundForWarningColoredContent.
  ///
  /// In en, this message translates to:
  /// **'Foreground for warning-colored content.'**
  String get skinForegroundForWarningColoredContent;

  /// No description provided for @skinWarningBackground.
  ///
  /// In en, this message translates to:
  /// **'Warning background'**
  String get skinWarningBackground;

  /// No description provided for @skinSoftFillBehindWarningMessages.
  ///
  /// In en, this message translates to:
  /// **'Soft fill behind warning messages.'**
  String get skinSoftFillBehindWarningMessages;

  /// No description provided for @skinTextOnWarningBackgrounds.
  ///
  /// In en, this message translates to:
  /// **'Text on warning backgrounds'**
  String get skinTextOnWarningBackgrounds;

  /// No description provided for @skinForegroundForWarningContainers.
  ///
  /// In en, this message translates to:
  /// **'Foreground for warning containers.'**
  String get skinForegroundForWarningContainers;

  /// No description provided for @skinBookmarkColor.
  ///
  /// In en, this message translates to:
  /// **'Bookmark color'**
  String get skinBookmarkColor;

  /// No description provided for @skinSavedAndBookmarkedItems.
  ///
  /// In en, this message translates to:
  /// **'Saved and bookmarked items.'**
  String get skinSavedAndBookmarkedItems;

  /// No description provided for @skinMainActions.
  ///
  /// In en, this message translates to:
  /// **'Main actions'**
  String get skinMainActions;

  /// No description provided for @skinPrimaryButtonsSelectionsAndFixedPrimaryAccents.
  ///
  /// In en, this message translates to:
  /// **'Primary buttons, selections, and fixed primary accents.'**
  String get skinPrimaryButtonsSelectionsAndFixedPrimaryAccents;

  /// No description provided for @skinSupportingAccents.
  ///
  /// In en, this message translates to:
  /// **'Supporting accents'**
  String get skinSupportingAccents;

  /// No description provided for @skinSecondaryAndTertiaryHighlightsAndTheirTextColors.
  ///
  /// In en, this message translates to:
  /// **'Secondary and tertiary highlights and their text colors.'**
  String get skinSecondaryAndTertiaryHighlightsAndTheirTextColors;

  /// No description provided for @skinErrorMessagesAndDestructiveOrInvalidStates.
  ///
  /// In en, this message translates to:
  /// **'Error messages and destructive or invalid states.'**
  String get skinErrorMessagesAndDestructiveOrInvalidStates;

  /// No description provided for @skinPagesCardsAndText.
  ///
  /// In en, this message translates to:
  /// **'Pages, cards, and text'**
  String get skinPagesCardsAndText;

  /// No description provided for @skinAppBackgroundsCardsMenusAndForegroundText.
  ///
  /// In en, this message translates to:
  /// **'App backgrounds, cards, menus, and foreground text.'**
  String get skinAppBackgroundsCardsMenusAndForegroundText;

  /// No description provided for @skinBordersAndOverlays.
  ///
  /// In en, this message translates to:
  /// **'Borders and overlays'**
  String get skinBordersAndOverlays;

  /// No description provided for @skinOutlinesShadowsAndModalBackdrops.
  ///
  /// In en, this message translates to:
  /// **'Outlines, shadows, and modal backdrops.'**
  String get skinOutlinesShadowsAndModalBackdrops;

  /// No description provided for @skinCustomizeSkin.
  ///
  /// In en, this message translates to:
  /// **'Customize skin'**
  String get skinCustomizeSkin;

  /// No description provided for @skinLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get skinLight;

  /// No description provided for @skinDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get skinDark;

  /// No description provided for @skinEditor.
  ///
  /// In en, this message translates to:
  /// **'Editor'**
  String get skinEditor;

  /// No description provided for @skinSkinDetails.
  ///
  /// In en, this message translates to:
  /// **'Skin details'**
  String get skinSkinDetails;

  /// No description provided for @skinSkinName.
  ///
  /// In en, this message translates to:
  /// **'Skin name'**
  String get skinSkinName;

  /// No description provided for @skinMyCustomSkin.
  ///
  /// In en, this message translates to:
  /// **'My Custom Skin'**
  String get skinMyCustomSkin;

  /// No description provided for @skinLightColors.
  ///
  /// In en, this message translates to:
  /// **'Light colors'**
  String get skinLightColors;

  /// No description provided for @skinDarkColors.
  ///
  /// In en, this message translates to:
  /// **'Dark colors'**
  String get skinDarkColors;

  /// No description provided for @skinPageAndActions.
  ///
  /// In en, this message translates to:
  /// **'Page and actions'**
  String get skinPageAndActions;

  /// No description provided for @skinAppBar.
  ///
  /// In en, this message translates to:
  /// **'App bar'**
  String get skinAppBar;

  /// No description provided for @skinTitleAndIcons.
  ///
  /// In en, this message translates to:
  /// **'Title and icons'**
  String get skinTitleAndIcons;

  /// No description provided for @skinFloatingActionButton.
  ///
  /// In en, this message translates to:
  /// **'Floating action button'**
  String get skinFloatingActionButton;

  /// No description provided for @skinButtonFill.
  ///
  /// In en, this message translates to:
  /// **'Button fill'**
  String get skinButtonFill;

  /// No description provided for @skinButtonIcon.
  ///
  /// In en, this message translates to:
  /// **'Button icon'**
  String get skinButtonIcon;

  /// No description provided for @skinFineTuneAppColors.
  ///
  /// In en, this message translates to:
  /// **'Fine tune app colors'**
  String get skinFineTuneAppColors;

  /// No description provided for @skinStatusAndBookmarkColors.
  ///
  /// In en, this message translates to:
  /// **'Status and bookmark colors'**
  String get skinStatusAndBookmarkColors;

  /// No description provided for @skinTheCustomSkinIsActive971ce3.
  ///
  /// In en, this message translates to:
  /// **'The custom skin is active immediately while File Manager and Editor are set to follow the app skin.'**
  String get skinTheCustomSkinIsActive971ce3;

  /// No description provided for @skinEditorBackground.
  ///
  /// In en, this message translates to:
  /// **'Editor background'**
  String get skinEditorBackground;

  /// No description provided for @skinEditorLineNumbers.
  ///
  /// In en, this message translates to:
  /// **'Editor line numbers'**
  String get skinEditorLineNumbers;

  /// No description provided for @skinEditorTextColor.
  ///
  /// In en, this message translates to:
  /// **'Code text color'**
  String get skinEditorTextColor;

  /// No description provided for @skinEditorCursor.
  ///
  /// In en, this message translates to:
  /// **'Editor cursor'**
  String get skinEditorCursor;

  /// No description provided for @skinEditorSelectionHighlight.
  ///
  /// In en, this message translates to:
  /// **'Editor selection highlight'**
  String get skinEditorSelectionHighlight;

  /// Label for language keywords syntax element
  ///
  /// In en, this message translates to:
  /// **'Keywords'**
  String get skinEditorKeywords;

  /// Label for types and classes syntax element
  ///
  /// In en, this message translates to:
  /// **'Types & classes'**
  String get skinEditorTypes;

  /// Label for string literals syntax element
  ///
  /// In en, this message translates to:
  /// **'Strings'**
  String get skinEditorStrings;

  /// Label for numeric literals and values syntax element
  ///
  /// In en, this message translates to:
  /// **'Numbers & values'**
  String get skinEditorNumbers;

  /// Label for functions and methods syntax element
  ///
  /// In en, this message translates to:
  /// **'Functions & methods'**
  String get skinEditorFunctions;

  /// Label for comments syntax element
  ///
  /// In en, this message translates to:
  /// **'Comments'**
  String get skinEditorComments;

  /// Section title for editor colors and font settings
  ///
  /// In en, this message translates to:
  /// **'Editor colors & font'**
  String get textEditorColorsSectionTitle;

  /// Section title for syntax element colors
  ///
  /// In en, this message translates to:
  /// **'Syntax element colors'**
  String get textEditorSyntaxColorsSectionTitle;

  /// Indicator showing custom editor colors are currently active
  ///
  /// In en, this message translates to:
  /// **'Custom colors active'**
  String get textEditorColorsCustomized;

  /// Notice explaining editor colors match the active app skin
  ///
  /// In en, this message translates to:
  /// **'Editor colors follow the active app skin.'**
  String get textEditorFollowAppSkinNotice;

  /// Option to customize editor colors independently from the app skin
  ///
  /// In en, this message translates to:
  /// **'Customize colors independently'**
  String get textEditorCustomizeColorsIndependently;

  /// Label indicating a color uses the default from the active theme
  ///
  /// In en, this message translates to:
  /// **'Default (from theme)'**
  String get textEditorDefaultFromTheme;

  /// No description provided for @skinFileManager.
  ///
  /// In en, this message translates to:
  /// **'File manager'**
  String get skinFileManager;

  /// No description provided for @skinDetailsTextColor.
  ///
  /// In en, this message translates to:
  /// **'Details text color'**
  String get skinDetailsTextColor;

  /// No description provided for @skinUseTheAppSSupportingTextColor.
  ///
  /// In en, this message translates to:
  /// **'Use the app’s supporting text color'**
  String get skinUseTheAppSSupportingTextColor;

  /// No description provided for @skinCustomColor.
  ///
  /// In en, this message translates to:
  /// **'Custom color'**
  String get skinCustomColor;

  /// No description provided for @skinMonospaceFileNames.
  ///
  /// In en, this message translates to:
  /// **'Monospace file names'**
  String get skinMonospaceFileNames;

  /// No description provided for @skinBackgroundBehindTheIcon.
  ///
  /// In en, this message translates to:
  /// **'Background behind the icon'**
  String get skinBackgroundBehindTheIcon;

  /// No description provided for @skinIconColorSource.
  ///
  /// In en, this message translates to:
  /// **'Icon color source'**
  String get skinIconColorSource;

  /// No description provided for @skinUseTheAppSMainTextColor.
  ///
  /// In en, this message translates to:
  /// **'Use the app’s main text color'**
  String get skinUseTheAppSMainTextColor;

  /// No description provided for @skinTextEditor.
  ///
  /// In en, this message translates to:
  /// **'Text editor'**
  String get skinTextEditor;

  /// No description provided for @skinEditorBackgroundTemplate.
  ///
  /// In en, this message translates to:
  /// **'Editor background template'**
  String get skinEditorBackgroundTemplate;

  /// No description provided for @skinSyntaxTemplate.
  ///
  /// In en, this message translates to:
  /// **'Syntax template'**
  String get skinSyntaxTemplate;

  /// No description provided for @skinDefaultVaultExplorerIcons.
  ///
  /// In en, this message translates to:
  /// **'Default Vault Explorer icons'**
  String get skinDefaultVaultExplorerIcons;

  /// No description provided for @skinSolidIcons.
  ///
  /// In en, this message translates to:
  /// **'Solid icons'**
  String get skinSolidIcons;

  /// No description provided for @skinRoundedIcons.
  ///
  /// In en, this message translates to:
  /// **'Rounded icons'**
  String get skinRoundedIcons;

  /// No description provided for @skinOutlineIcons.
  ///
  /// In en, this message translates to:
  /// **'Outline icons'**
  String get skinOutlineIcons;

  /// No description provided for @skinSquareCornerIcons.
  ///
  /// In en, this message translates to:
  /// **'Square-corner icons'**
  String get skinSquareCornerIcons;

  /// No description provided for @skinTintedTileBehindTheIcon.
  ///
  /// In en, this message translates to:
  /// **'Tinted tile behind the icon'**
  String get skinTintedTileBehindTheIcon;

  /// No description provided for @skinOutlinedTileBehindTheIcon.
  ///
  /// In en, this message translates to:
  /// **'Outlined tile behind the icon'**
  String get skinOutlinedTileBehindTheIcon;

  /// No description provided for @skinNoTile.
  ///
  /// In en, this message translates to:
  /// **'No tile'**
  String get skinNoTile;

  /// No description provided for @skinAutomaticFileTypeOrFolderColor.
  ///
  /// In en, this message translates to:
  /// **'Automatic (file type or folder color)'**
  String get skinAutomaticFileTypeOrFolderColor;

  /// No description provided for @skinUseTheMainAppAccent.
  ///
  /// In en, this message translates to:
  /// **'Use the main app accent'**
  String get skinUseTheMainAppAccent;

  /// No description provided for @skinUseAMutedNeutralColor.
  ///
  /// In en, this message translates to:
  /// **'Use a muted neutral color'**
  String get skinUseAMutedNeutralColor;

  /// No description provided for @skinChooseAColorBelow.
  ///
  /// In en, this message translates to:
  /// **'Choose a color below'**
  String get skinChooseAColorBelow;

  /// No description provided for @skinUseTheSyntaxThemeBackground.
  ///
  /// In en, this message translates to:
  /// **'Use the syntax theme background'**
  String get skinUseTheSyntaxThemeBackground;

  /// No description provided for @skinPureBlack.
  ///
  /// In en, this message translates to:
  /// **'Pure black'**
  String get skinPureBlack;

  /// No description provided for @skinDarkSlate.
  ///
  /// In en, this message translates to:
  /// **'Dark slate'**
  String get skinDarkSlate;

  /// No description provided for @skinCleanWhite.
  ///
  /// In en, this message translates to:
  /// **'Clean white'**
  String get skinCleanWhite;

  /// No description provided for @skinWarmSepia.
  ///
  /// In en, this message translates to:
  /// **'Warm sepia'**
  String get skinWarmSepia;

  /// No description provided for @skinAutomaticMatchLightOrDarkMode.
  ///
  /// In en, this message translates to:
  /// **'Automatic (match light or dark mode)'**
  String get skinAutomaticMatchLightOrDarkMode;

  /// No description provided for @skinRemoveSkin.
  ///
  /// In en, this message translates to:
  /// **'Remove skin?'**
  String get skinRemoveSkin;

  /// No description provided for @skinAppSkin.
  ///
  /// In en, this message translates to:
  /// **'App skin'**
  String get skinAppSkin;

  /// No description provided for @skinImportSkins.
  ///
  /// In en, this message translates to:
  /// **'Import skins'**
  String get skinImportSkins;

  /// No description provided for @skinExportSkins.
  ///
  /// In en, this message translates to:
  /// **'Export skins'**
  String get skinExportSkins;

  /// No description provided for @skinChooseACoordinatedLookForTheAppFileManagerAndEditor.
  ///
  /// In en, this message translates to:
  /// **'Choose a coordinated look for the app, file manager, and editor. '**
  String get skinChooseACoordinatedLookForTheAppFileManagerAndEditor;

  /// No description provided for @skinLightAndDarkSystemThemesUseMatchingPaletteVariants.
  ///
  /// In en, this message translates to:
  /// **'Light and dark system themes use matching palette variants.'**
  String get skinLightAndDarkSystemThemesUseMatchingPaletteVariants;

  /// No description provided for @skinEditCurrentSkin.
  ///
  /// In en, this message translates to:
  /// **'Edit current skin'**
  String get skinEditCurrentSkin;

  /// No description provided for @skinCreateASkinFromThisLook.
  ///
  /// In en, this message translates to:
  /// **'Create a skin from this look'**
  String get skinCreateASkinFromThisLook;

  /// No description provided for @skinYourSkins.
  ///
  /// In en, this message translates to:
  /// **'Your skins'**
  String get skinYourSkins;

  /// No description provided for @skinCustomAppFileManagerAndEditorColors.
  ///
  /// In en, this message translates to:
  /// **'Custom app, file manager, and editor colors'**
  String get skinCustomAppFileManagerAndEditorColors;

  /// No description provided for @skinMaterialColorsWithLightAndDarkVariants.
  ///
  /// In en, this message translates to:
  /// **'Material colors with light and dark variants'**
  String get skinMaterialColorsWithLightAndDarkVariants;

  /// No description provided for @skinTrueBlackEditorAndDarkf97e8f.
  ///
  /// In en, this message translates to:
  /// **'True black editor and dark app surfaces with the OLED accent palette'**
  String get skinTrueBlackEditorAndDarkf97e8f;

  /// No description provided for @skinYourEditableAppFileManagerAndEditorColors.
  ///
  /// In en, this message translates to:
  /// **'Your editable app, file manager, and editor colors'**
  String get skinYourEditableAppFileManagerAndEditorColors;

  /// No description provided for @skinSkinActions.
  ///
  /// In en, this message translates to:
  /// **'Skin actions'**
  String get skinSkinActions;

  /// No description provided for @skinEditSkin.
  ///
  /// In en, this message translates to:
  /// **'Edit skin'**
  String get skinEditSkin;

  /// No description provided for @skinExportSkin.
  ///
  /// In en, this message translates to:
  /// **'Export skin'**
  String get skinExportSkin;

  /// No description provided for @skinRemoveSkinf09101.
  ///
  /// In en, this message translates to:
  /// **'Remove skin'**
  String get skinRemoveSkinf09101;

  /// No description provided for @skinDragAroundTheRingTo868d62.
  ///
  /// In en, this message translates to:
  /// **'Drag around the ring to choose a hue, then move inside to adjust the shade.'**
  String get skinDragAroundTheRingTo868d62;

  /// No description provided for @skinQuickColors.
  ///
  /// In en, this message translates to:
  /// **'Quick colors'**
  String get skinQuickColors;

  /// No description provided for @skinEnterAnExactColor.
  ///
  /// In en, this message translates to:
  /// **'Enter an exact color'**
  String get skinEnterAnExactColor;

  /// No description provided for @skinOptionalRGBOrARGBValue.
  ///
  /// In en, this message translates to:
  /// **'Optional RGB or ARGB value'**
  String get skinOptionalRGBOrARGBValue;

  /// No description provided for @skinRGBARGB.
  ///
  /// In en, this message translates to:
  /// **'RGB / ARGB'**
  String get skinRGBARGB;

  /// No description provided for @skinUseThisValue.
  ///
  /// In en, this message translates to:
  /// **'Use this value'**
  String get skinUseThisValue;

  /// No description provided for @skinDefaultLightDark.
  ///
  /// In en, this message translates to:
  /// **'Default Light / Dark'**
  String get skinDefaultLightDark;

  /// No description provided for @skinOLEDPureBlack.
  ///
  /// In en, this message translates to:
  /// **'OLED Pure Black'**
  String get skinOLEDPureBlack;

  /// No description provided for @skinCustomSkin.
  ///
  /// In en, this message translates to:
  /// **'Custom skin'**
  String get skinCustomSkin;

  /// Confirmation shown after importing one or more app skins.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Imported one skin.} other{Imported # skins.}}'**
  String skinImportSucceeded(int count);

  /// Error shown when importing an app skin fails.
  ///
  /// In en, this message translates to:
  /// **'Could not import skin: {error}'**
  String skinImportFailed(String error);

  /// Error shown when exporting app skins fails.
  ///
  /// In en, this message translates to:
  /// **'Could not export skin: {error}'**
  String skinExportFailed(String error);

  /// Confirmation text shown before deleting a saved app skin.
  ///
  /// In en, this message translates to:
  /// **'“{skin}” will be removed from your saved skins.'**
  String skinRemoveConfirmation(String skin);

  /// Color picker title for a file manager item icon.
  ///
  /// In en, this message translates to:
  /// **'{item} icon color'**
  String skinIconColorForItem(String item);

  /// Color picker title for a file manager item name.
  ///
  /// In en, this message translates to:
  /// **'{item} name color'**
  String skinNameColorForItem(String item);

  /// Confirmation shown after exporting a single skin.
  ///
  /// In en, this message translates to:
  /// **'Skin exported.'**
  String get skinExportedSingle;

  /// Confirmation shown after exporting multiple skins.
  ///
  /// In en, this message translates to:
  /// **'Skins exported.'**
  String get skinExportedMultiple;

  /// Option to export only skins, without interface settings.
  ///
  /// In en, this message translates to:
  /// **'Skins only'**
  String get skinExportSkinsOnly;

  /// Subtitle describing the shareable skins-only export.
  ///
  /// In en, this message translates to:
  /// **'Colors and icon styles. Safe to share.'**
  String get skinExportSkinsOnlySubtitle;

  /// Option to export skins together with interface settings.
  ///
  /// In en, this message translates to:
  /// **'Skins and interface'**
  String get skinExportSkinsAndInterface;

  /// Subtitle describing the interface settings included in a personal backup export.
  ///
  /// In en, this message translates to:
  /// **'Also saves theme mode, toolbar and grid layout, editor appearance and media viewer layout. For your own backups.'**
  String get skinExportSkinsAndInterfaceSubtitle;

  /// Confirmation shown after exporting skins and interface settings.
  ///
  /// In en, this message translates to:
  /// **'Skins and interface exported.'**
  String get skinAppearanceExported;

  /// Title of the prompt asking whether to apply imported interface settings.
  ///
  /// In en, this message translates to:
  /// **'Apply interface settings?'**
  String get skinImportInterfaceTitle;

  /// Prompt explaining which current interface settings will be replaced by an import.
  ///
  /// In en, this message translates to:
  /// **'This file also contains interface settings. Applying them replaces your current theme mode, toolbar and grid layout, editor appearance and media viewer layout.'**
  String get skinImportInterfaceMessage;

  /// Button to apply interface settings included in an imported file.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get skinImportInterfaceApply;

  /// Confirmation shown after applying imported interface settings.
  ///
  /// In en, this message translates to:
  /// **'Interface settings applied.'**
  String get skinInterfaceApplied;

  /// Snackbar shown when the system app settings page could not be opened from the automation battery hint card
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the app settings. Open Settings > Apps > VaultExplorer > Battery and choose Unrestricted.'**
  String get automationBatterySettingsOpenFailedMessage;

  /// Choice label in the APK open dialog (and the file-associations list in settings): hand the .apk to the Android package installer
  ///
  /// In en, this message translates to:
  /// **'Package installer'**
  String get apkOpenPackageInstaller;

  /// Choice label in the APK open dialog (and the file-associations list in settings): browse the .apk as a ZIP archive
  ///
  /// In en, this message translates to:
  /// **'Open as ZIP'**
  String get apkOpenAsZip;

  /// Menu item that opens the audio editor for an audio file
  ///
  /// In en, this message translates to:
  /// **'Edit audio'**
  String get audioEditorEditAction;

  /// Accessibility label of the waveform timeline in the audio editor
  ///
  /// In en, this message translates to:
  /// **'Audio timeline'**
  String get audioEditorTimelineLabel;

  /// Shown while the audio editor opens a file and reads its length and format
  ///
  /// In en, this message translates to:
  /// **'Reading audio…'**
  String get audioEditorAnalyzing;

  /// Error shown when the audio editor can't open a file. {message} is the technical reason
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open this audio file: {message}'**
  String audioEditorLoadFailed(String message);

  /// Snackbar shown when exporting from the audio editor in a read-only vault
  ///
  /// In en, this message translates to:
  /// **'This vault is read-only, so the edited audio can\'t be saved.'**
  String get audioEditorReadOnly;

  /// Title of the progress dialog while the audio editor exports
  ///
  /// In en, this message translates to:
  /// **'Exporting audio'**
  String get audioEditorExporting;

  /// Snackbar after the audio editor saved its output file(s)
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Saved 1 audio file} other{Saved {count} audio files}}'**
  String audioEditorSaved(int count);

  /// Export option in the audio editor: join all clips into a single audio file
  ///
  /// In en, this message translates to:
  /// **'Merge into one file'**
  String get audioEditorExportMerge;

  /// Export option in the audio editor: write each clip as its own audio file
  ///
  /// In en, this message translates to:
  /// **'Save as separate files'**
  String get audioEditorExportSeparate;

  /// Switch title (and button label) in the audio editor's export sheet to overwrite the source file
  ///
  /// In en, this message translates to:
  /// **'Replace original audio'**
  String get audioEditorReplaceOriginal;

  /// Explanation at the bottom of the audio editor's export sheet
  ///
  /// In en, this message translates to:
  /// **'Cuts are lossless: audio is copied, not re-encoded. Cuts land on the nearest audio frame, a few milliseconds off. Tags and cover art aren\'t carried over.'**
  String get audioEditorLosslessNote;

  /// Explains the 'Cut out' mode in the audio editor's segments sheet
  ///
  /// In en, this message translates to:
  /// **'Remove the selected segments and export what\'s left.'**
  String get audioEditorCutOutModeDescription;

  /// Banner in the audio editor for a format this device can't decode (or encode), so it can be played but not exported. {format} is the file extension in capitals, e.g. WMA
  ///
  /// In en, this message translates to:
  /// **'{format} files can\'t be edited on this device. You can play this file but not export it.'**
  String audioEditorUnsupportedFormat(String format);

  /// Tooltip of the button that jumps the audio editor playhead to the previous segment edge
  ///
  /// In en, this message translates to:
  /// **'Previous cut point'**
  String get audioEditorPrevCutPoint;

  /// Tooltip of the button that jumps the audio editor playhead to the next segment edge
  ///
  /// In en, this message translates to:
  /// **'Next cut point'**
  String get audioEditorNextCutPoint;

  /// Tooltip of the button that moves the audio editor playhead back by one small fixed step (0.1 s), the audio counterpart of stepping back one video frame
  ///
  /// In en, this message translates to:
  /// **'Step back'**
  String get audioEditorStepBack;

  /// Tooltip of the button that moves the audio editor playhead forward by one small fixed step (0.1 s), the audio counterpart of stepping forward one video frame
  ///
  /// In en, this message translates to:
  /// **'Step forward'**
  String get audioEditorStepForward;

  /// Info banner in the audio editor for a format that can't be copied and will be re-encoded to AAC on export. {format} is the file extension in capitals, e.g. FLAC
  ///
  /// In en, this message translates to:
  /// **'{format} audio can\'t be copied as is, so export re-encodes it to AAC (.m4a).'**
  String audioEditorReencodeBanner(String format);

  /// Explanation at the bottom of the audio editor's export sheet when the output is re-encoded rather than copied
  ///
  /// In en, this message translates to:
  /// **'This format can\'t be copied, so exported audio is re-encoded to AAC. Quality stays high but isn\'t bit-identical. Cuts land exactly where you set them. Tags and cover art aren\'t carried over.'**
  String get audioEditorReencodeNote;

  /// Label of the media viewer action that repeats a chosen section of a video or audio file
  ///
  /// In en, this message translates to:
  /// **'A-B repeat'**
  String get mediaViewerActionAbLoop;

  /// Shown after the start (A) of an A-B repeat section is marked; time is the position of A, e.g. 01:23
  ///
  /// In en, this message translates to:
  /// **'A set at {time}. Tap again to set B.'**
  String abLoopStartMarkedMessage(String time);

  /// Shown when an A-B repeat section starts looping; start and end are the positions of A and B, e.g. 01:23
  ///
  /// In en, this message translates to:
  /// **'Repeating {start} – {end}'**
  String abLoopStartedMessage(String start, String end);

  /// Shown when an A-B repeat section is removed
  ///
  /// In en, this message translates to:
  /// **'A-B repeat off'**
  String get abLoopClearedMessage;

  /// Custom skin color used behind the text editor sidebar and More Actions menu
  ///
  /// In en, this message translates to:
  /// **'Editor panel background'**
  String get skinEditorPanelBackground;

  /// Setting that makes the file manager follow the selected app skin
  ///
  /// In en, this message translates to:
  /// **'Follow app skin'**
  String get skinFollowAppSkin;

  /// Title shown when the file manager follows the app skin
  ///
  /// In en, this message translates to:
  /// **'File manager is following the app skin'**
  String get fileSkinManagedByAppSkinTitle;

  /// Explains that the preview follows the active app skin and how changing styles creates an independent file manager skin
  ///
  /// In en, this message translates to:
  /// **'Changing a preset or style below saves an independent file manager skin and turns off Follow app skin.'**
  String get fileSkinManagedByAppSkinDescription;

  /// Title shown when the file manager uses an independent skin
  ///
  /// In en, this message translates to:
  /// **'File manager uses an independent skin'**
  String get skinFileManagerIndependentTitle;

  /// Explains that app skin changes do not affect the file manager while it uses an independent skin
  ///
  /// In en, this message translates to:
  /// **'Turn on Follow app skin to apply this App Skin there.'**
  String get skinFileManagerIndependentDescription;

  /// Action to select an existing skin or create a new one
  ///
  /// In en, this message translates to:
  /// **'Choose or create a skin'**
  String get skinChooseOrCreateSkin;

  /// Explains the scope of editing app-wide colors and shared tokens
  ///
  /// In en, this message translates to:
  /// **'Edit app-wide colors and shared tokens. Component overrides stay on this page.'**
  String get skinSkinShortcutCustomDescription;

  /// Explains the option to browse built-in skins or create a custom skin
  ///
  /// In en, this message translates to:
  /// **'Browse built-in skins or create a custom skin from this look.'**
  String get skinSkinShortcutPresetDescription;

  /// Heading for file manager component styling options
  ///
  /// In en, this message translates to:
  /// **'Component styling'**
  String get fileSkinComponentStyling;

  /// Heading for text editor styling options
  ///
  /// In en, this message translates to:
  /// **'Editor styling'**
  String get textEditorStyling;

  /// Section header for technical properties of an audio file
  ///
  /// In en, this message translates to:
  /// **'AUDIO'**
  String get audioFilePropertiesSectionHeader;

  /// Section header for embedded tags of an audio file (title, artist, album)
  ///
  /// In en, this message translates to:
  /// **'TRACK INFO'**
  String get audioTagsSectionHeader;

  /// Audio tag label for the performing artist
  ///
  /// In en, this message translates to:
  /// **'Artist'**
  String get artistLabel;

  /// Audio tag label for the album name
  ///
  /// In en, this message translates to:
  /// **'Album'**
  String get albumLabel;

  /// Audio tag label for the release year
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get yearLabel;

  /// Audio tag label for the music genre
  ///
  /// In en, this message translates to:
  /// **'Genre'**
  String get genreLabel;

  /// Audio tag label for the track number within an album, shown as a value such as 3/12
  ///
  /// In en, this message translates to:
  /// **'Track'**
  String get audioTrackLabel;

  /// Bits per sample (audio) or bits per channel (image) property label
  ///
  /// In en, this message translates to:
  /// **'Bit Depth'**
  String get bitDepthLabel;

  /// Image color model property label, such as RGB or Grayscale
  ///
  /// In en, this message translates to:
  /// **'Color Mode'**
  String get colorModeLabel;

  /// Whether an image has an alpha/transparency channel
  ///
  /// In en, this message translates to:
  /// **'Transparency'**
  String get transparencyLabel;

  /// Whether an image contains multiple animation frames
  ///
  /// In en, this message translates to:
  /// **'Animation'**
  String get animationLabel;

  /// Image EXIF orientation property label
  ///
  /// In en, this message translates to:
  /// **'Orientation'**
  String get orientationLabel;

  /// Image print density (dots per inch) property label
  ///
  /// In en, this message translates to:
  /// **'Pixel Density'**
  String get densityLabel;

  /// How an image's pixel data is stored, such as progressive or lossless
  ///
  /// In en, this message translates to:
  /// **'Encoding'**
  String get encodingLabel;

  /// Color role for non-code text and icons in the text editor interface
  ///
  /// In en, this message translates to:
  /// **'Editor interface text'**
  String get skinEditorInterfaceText;

  /// Title of the media player equalizer (sheet header, toolbar action and Advanced settings entry)
  ///
  /// In en, this message translates to:
  /// **'Equalizer'**
  String get equalizerTitle;

  /// Chip shown in the equalizer when the band sliders no longer match any built-in preset
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get equalizerPresetCustom;

  /// Label of the equalizer slider that raises or lowers the overall level before the bands (preamplifier)
  ///
  /// In en, this message translates to:
  /// **'Preamp'**
  String get equalizerPreampLabel;

  /// Equalizer switch: automatically lower the volume so boosted bands cannot distort (clip)
  ///
  /// In en, this message translates to:
  /// **'Prevent clipping'**
  String get equalizerPreventClippingTitle;

  /// Subtitle under the "Prevent clipping" equalizer switch
  ///
  /// In en, this message translates to:
  /// **'Lowers the overall volume just enough to keep boosted bands from distorting'**
  String get equalizerPreventClippingSubtitle;

  /// Equalizer preset with every band at 0 dB (no change to the sound)
  ///
  /// In en, this message translates to:
  /// **'Flat'**
  String get equalizerPresetFlat;

  /// Equalizer preset that raises the low frequencies
  ///
  /// In en, this message translates to:
  /// **'Bass boost'**
  String get equalizerPresetBassBoost;

  /// Equalizer preset that raises the high frequencies
  ///
  /// In en, this message translates to:
  /// **'Treble boost'**
  String get equalizerPresetTrebleBoost;

  /// Equalizer preset that makes speech and vocals clearer
  ///
  /// In en, this message translates to:
  /// **'Voice'**
  String get equalizerPresetVoice;

  /// Equalizer preset tuned for rock music
  ///
  /// In en, this message translates to:
  /// **'Rock'**
  String get equalizerPresetRock;

  /// Equalizer preset tuned for pop music
  ///
  /// In en, this message translates to:
  /// **'Pop'**
  String get equalizerPresetPop;

  /// Equalizer preset tuned for jazz
  ///
  /// In en, this message translates to:
  /// **'Jazz'**
  String get equalizerPresetJazz;

  /// Equalizer preset tuned for classical music
  ///
  /// In en, this message translates to:
  /// **'Classical'**
  String get equalizerPresetClassical;

  /// Equalizer preset tuned for electronic music
  ///
  /// In en, this message translates to:
  /// **'Electronic'**
  String get equalizerPresetElectronic;

  /// Equalizer preset that boosts lows and highs to keep quiet playback sounding full
  ///
  /// In en, this message translates to:
  /// **'Loudness'**
  String get equalizerPresetLoudness;

  /// Title of the audio recorder screen and its entry in the Add menu
  ///
  /// In en, this message translates to:
  /// **'Audio recorder'**
  String get audioRecorder;

  /// Status message after successfully saving a recorded audio file
  ///
  /// In en, this message translates to:
  /// **'Audio saved'**
  String get audioCapturedEncrypted;

  /// Shown on the audio recorder when the microphone permission has not been granted
  ///
  /// In en, this message translates to:
  /// **'Microphone permission is required to record audio.'**
  String get audioMicPermissionRequiredMessage;

  /// Button on the audio recorder that asks for the microphone permission
  ///
  /// In en, this message translates to:
  /// **'Allow microphone'**
  String get audioRecordingAllowMicrophone;

  /// Tooltip of the record button on the audio recorder
  ///
  /// In en, this message translates to:
  /// **'Start recording'**
  String get audioRecordingStartTooltip;

  /// Tooltip of the stop button on the audio recorder while recording
  ///
  /// In en, this message translates to:
  /// **'Stop recording'**
  String get audioRecordingStopTooltip;

  /// Tooltip of the pause button on the audio recorder while recording
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get audioRecordingPauseTooltip;

  /// Tooltip of the resume button on the audio recorder while paused
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get audioRecordingResumeTooltip;

  /// Title of the dialog confirming that an unsaved audio recording will be deleted
  ///
  /// In en, this message translates to:
  /// **'Discard recording?'**
  String get audioRecordingDiscardTitle;

  /// Body of the dialog confirming that an unsaved audio recording will be deleted
  ///
  /// In en, this message translates to:
  /// **'This unsaved recording will be permanently deleted.'**
  String get audioRecordingDiscardMessage;

  /// No description provided for @skinAreaDashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get skinAreaDashboard;

  /// No description provided for @skinAreaDrawer.
  ///
  /// In en, this message translates to:
  /// **'Side menu'**
  String get skinAreaDrawer;

  /// No description provided for @skinSharedPaletteTitle.
  ///
  /// In en, this message translates to:
  /// **'Shared palette'**
  String get skinSharedPaletteTitle;

  /// No description provided for @skinPagesTitle.
  ///
  /// In en, this message translates to:
  /// **'Page colors'**
  String get skinPagesTitle;

  /// No description provided for @skinResetPageColors.
  ///
  /// In en, this message translates to:
  /// **'Reset page colors'**
  String get skinResetPageColors;

  /// Done button label for the in-place media viewer control layout editor
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get inPlaceEditDone;

  /// Title for the in-place media viewer control layout editor
  ///
  /// In en, this message translates to:
  /// **'Arrange Controls'**
  String get inPlaceEditTitle;

  /// Hint explaining how to arrange actions in the in-place editor
  ///
  /// In en, this message translates to:
  /// **'Drag actions between docks or tap to organize'**
  String get inPlaceEditHint;

  /// Label for the top bar dock in the in-place layout editor
  ///
  /// In en, this message translates to:
  /// **'Top Bar'**
  String get inPlaceEditTopDock;

  /// Label for the bottom dock in the in-place layout editor
  ///
  /// In en, this message translates to:
  /// **'Bottom Dock'**
  String get inPlaceEditBottomDock;

  /// Hint showing that dropping an action in center removes it from dock
  ///
  /// In en, this message translates to:
  /// **'Drag here to remove'**
  String get inPlaceEditDragToRemove;

  /// Option to add an action to the top bar dock
  ///
  /// In en, this message translates to:
  /// **'Add to Top Bar'**
  String get inPlaceEditAddToTop;

  /// Option to add an action to the bottom dock
  ///
  /// In en, this message translates to:
  /// **'Add to Bottom Dock'**
  String get inPlaceEditAddToBottom;

  /// Placeholder text shown inside an empty dock in in-place editor
  ///
  /// In en, this message translates to:
  /// **'Drop actions here'**
  String get inPlaceEditEmptyDock;

  /// Tooltip for button opening playback and advanced player settings
  ///
  /// In en, this message translates to:
  /// **'Player Settings'**
  String get inPlaceEditPlayerSettings;

  /// Option to move an action into the More overflow menu
  ///
  /// In en, this message translates to:
  /// **'Move to More Menu'**
  String get inPlaceEditMoveToMore;

  /// Option to move an action into the Advanced Settings sheet
  ///
  /// In en, this message translates to:
  /// **'Move to Advanced Settings'**
  String get inPlaceEditMoveToAdvanced;

  /// Option to completely hide an action from all menus
  ///
  /// In en, this message translates to:
  /// **'Hide Action'**
  String get inPlaceEditHideAction;

  /// Header and label for hidden / unused actions
  ///
  /// In en, this message translates to:
  /// **'Hidden'**
  String get inPlaceEditHidden;

  /// Label for toggle in editor appearance settings to hide the app bar while typing
  ///
  /// In en, this message translates to:
  /// **'Auto-hide app bar'**
  String get textEditorAutoHideAppBarLabel;

  /// Context menu item to copy a file or folder
  ///
  /// In en, this message translates to:
  /// **'Copy to...'**
  String get textEditorCopyToMenuItem;

  /// Dialog title for choosing destination directory to copy item
  ///
  /// In en, this message translates to:
  /// **'Copy to folder'**
  String get textEditorCopyToDialogTitle;

  /// Button in folder picker dialog to confirm destination directory for copy
  ///
  /// In en, this message translates to:
  /// **'Copy here'**
  String get textEditorCopyHereButton;

  /// Context menu item to duplicate a file in the current folder
  ///
  /// In en, this message translates to:
  /// **'Make a copy'**
  String get textEditorDuplicateMenuItem;

  /// Snackbar message after successfully copying a file
  ///
  /// In en, this message translates to:
  /// **'Copied successfully'**
  String get textEditorCopiedSuccessfully;

  /// Hint text for filtering files in the project drawer
  ///
  /// In en, this message translates to:
  /// **'Filter files…'**
  String get textEditorSearchFilesHint;

  /// Settings label for the picker that chooses how audio recordings made in a vault are encoded (bitrate / file size)
  ///
  /// In en, this message translates to:
  /// **'Audio recording quality'**
  String get audioRecordingQualityLabel;

  /// Audio recording quality preset: lowest bitrate, smallest files, meant for speech
  ///
  /// In en, this message translates to:
  /// **'Voice'**
  String get audioRecordingQualityVoice;

  /// Audio recording quality preset: medium bitrate, the default
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get audioRecordingQualityStandard;

  /// Audio recording quality preset: highest bitrate, for music and ambient sound
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get audioRecordingQualityHigh;

  /// Technical description of an audio recording quality preset in the picker: codec, bitrate in kbps, sample rate in kHz and channel layout (always mono). Keep the unit symbols; translate only "mono".
  ///
  /// In en, this message translates to:
  /// **'AAC · {bitrate} kbps · {sampleRate} kHz · mono'**
  String audioRecordingQualityDetails(String bitrate, String sampleRate);

  /// Heading above the file-size choices in the audio editor's export sheet
  ///
  /// In en, this message translates to:
  /// **'File size'**
  String get audioEditorCompressTitle;

  /// Export-sheet choice meaning keep the original audio data (no re-encoding, no size reduction)
  ///
  /// In en, this message translates to:
  /// **'Original'**
  String get audioEditorCompressOriginal;

  /// Estimated size of the exported audio shown under the file-size choices in the audio editor's export sheet
  ///
  /// In en, this message translates to:
  /// **'Estimated size: about {size}'**
  String audioEditorCompressEstimate(String size);

  /// Explanation at the bottom of the audio editor's export sheet when a lower bitrate is chosen and the audio will be re-encoded to AAC
  ///
  /// In en, this message translates to:
  /// **'Re-encodes to AAC at a lower bitrate: smaller file, lower quality. Cuts land exactly where you set them. Tags and cover art aren\'t carried over.'**
  String get audioEditorCompressNote;

  /// Title of the wizard step where the user moves a finger over a pad to add randomness to the new volume's keys
  ///
  /// In en, this message translates to:
  /// **'Add randomness'**
  String get entropyStepTitle;

  /// Explanation at the top of the randomness step: finger movement is mixed into the keys and salts in addition to (never instead of) the device's secure random generator
  ///
  /// In en, this message translates to:
  /// **'Drag your finger around the pad in varied, unpredictable strokes. Your movements are mixed into the encryption keys and salts alongside the device\'s secure random generator, never replacing it.'**
  String get entropyIntro;

  /// Hint shown inside the empty touch pad of the randomness step
  ///
  /// In en, this message translates to:
  /// **'Draw here with your finger'**
  String get entropyPadHint;

  /// Accessibility label of the touch pad of the randomness step
  ///
  /// In en, this message translates to:
  /// **'Randomness pad. Drag your finger over it to collect random movement.'**
  String get entropyPadSemantics;

  /// Progress text of the randomness step while movement is being collected
  ///
  /// In en, this message translates to:
  /// **'Collecting randomness… {percent}%'**
  String entropyProgress(int percent);

  /// Status text of the randomness step once enough movement was collected
  ///
  /// In en, this message translates to:
  /// **'Enough randomness collected. Keep moving to add more, or continue.'**
  String get entropyComplete;

  /// Status text of the randomness step after the user skipped it
  ///
  /// In en, this message translates to:
  /// **'Skipped. Only the device\'s secure random generator is used. Draw on the pad to add randomness again.'**
  String get entropySkippedStatus;

  /// Caption above the live hex display of the random pool in the randomness step
  ///
  /// In en, this message translates to:
  /// **'Random pool'**
  String get entropyPoolLabel;

  /// Button that skips the randomness step and uses only the device's secure random generator
  ///
  /// In en, this message translates to:
  /// **'Skip and use the device generator only'**
  String get entropySkip;

  /// Row label in the wizard review summary for the randomness setting
  ///
  /// In en, this message translates to:
  /// **'Randomness'**
  String get entropyReviewLabel;

  /// Review summary value: finger movement was mixed in on top of the device's generator
  ///
  /// In en, this message translates to:
  /// **'Touch movement + device generator'**
  String get entropyReviewUserAdded;

  /// Review summary value: only the device's secure random generator is used
  ///
  /// In en, this message translates to:
  /// **'Device generator only'**
  String get entropyReviewDeviceOnly;

  /// Section header above the per-vault switch that lets automation capture photos, video and audio
  ///
  /// In en, this message translates to:
  /// **'Camera and microphone'**
  String get automationCaptureSectionHeader;

  /// Switch label: lets automation take photos and record video or audio into this vault
  ///
  /// In en, this message translates to:
  /// **'Allow camera and microphone capture'**
  String get automationAllowCaptureTitle;

  /// Section header above the checklist of Android permissions automation needs
  ///
  /// In en, this message translates to:
  /// **'Permissions'**
  String get automationPermissionsSectionHeader;

  /// Intro under the Permissions header on the vault Automation screen
  ///
  /// In en, this message translates to:
  /// **'These are Android permissions, so they apply to the whole app, not just this vault. Only those this vault\'s setup can use are listed, with their status.'**
  String get automationPermissionsIntro;

  /// Title of the red summary banner when a required permission is missing
  ///
  /// In en, this message translates to:
  /// **'Setup needed'**
  String get automationPermSetupNeededTitle;

  /// Title of the amber summary banner when only recommended settings are missing
  ///
  /// In en, this message translates to:
  /// **'Almost ready'**
  String get automationPermAlmostReadyTitle;

  /// Title of the green summary banner when all needed permissions are granted
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get automationPermReadyTitle;

  /// Message of the green summary banner when all needed permissions are granted
  ///
  /// In en, this message translates to:
  /// **'Everything this vault\'s automation needs is in place.'**
  String get automationPermReadyMessage;

  /// Button on a permission row that asks Android for that permission
  ///
  /// In en, this message translates to:
  /// **'Grant'**
  String get automationPermGrantButton;

  /// Small status tag on a permission row that is already granted
  ///
  /// In en, this message translates to:
  /// **'Granted'**
  String get automationPermGranted;

  /// Small tag on a missing permission that automation cannot work without
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get automationPermTagRequired;

  /// Small tag on a missing permission that makes automation more reliable
  ///
  /// In en, this message translates to:
  /// **'Recommended'**
  String get automationPermTagRecommended;

  /// Small tag on a missing permission that only matters for one way of triggering automation
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get automationPermTagOptional;

  /// Snackbar after the person refuses a permission prompt; the button then opens settings
  ///
  /// In en, this message translates to:
  /// **'Permission not granted. If Android doesn\'t ask again, enable it in app settings.'**
  String get automationPermDeniedMessage;

  /// Snackbar when the app's system settings page could not be opened
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the app settings. Open Settings > Apps > VaultExplorer > Permissions.'**
  String get automationPermSettingsOpenFailedMessage;

  /// Permission row title for Android's Unrestricted battery setting
  ///
  /// In en, this message translates to:
  /// **'Unrestricted battery usage'**
  String get automationPermBatteryTitle;

  /// Permission row description for Unrestricted battery usage
  ///
  /// In en, this message translates to:
  /// **'Lets automation unlock this vault while VaultExplorer is fully closed. Without it, Android can block the action.'**
  String get automationPermBatteryDescription;

  /// Permission row title for notifications
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get automationPermNotificationsTitle;

  /// Permission row description for notifications
  ///
  /// In en, this message translates to:
  /// **'Shows progress for imports, exports and sync, and the indicator while a recording is running.'**
  String get automationPermNotificationsDescription;

  /// Permission row title for Android's All files access
  ///
  /// In en, this message translates to:
  /// **'All files access'**
  String get automationPermAllFilesTitle;

  /// Permission row description for All files access
  ///
  /// In en, this message translates to:
  /// **'Lets import and export actions use plain file paths such as /storage/emulated/0/…. Not needed for content:// links.'**
  String get automationPermAllFilesDescription;

  /// Permission row title for the camera
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get automationPermCameraTitle;

  /// Permission row description for the camera
  ///
  /// In en, this message translates to:
  /// **'Photos and video captured by automation.'**
  String get automationPermCameraDescription;

  /// Permission row title for the microphone
  ///
  /// In en, this message translates to:
  /// **'Microphone'**
  String get automationPermMicrophoneTitle;

  /// Permission row description for the microphone
  ///
  /// In en, this message translates to:
  /// **'Audio recordings and video sound. Photo and video capture check for it too.'**
  String get automationPermMicrophoneDescription;

  /// Permission row description for Display over other apps
  ///
  /// In en, this message translates to:
  /// **'Only needed if your automation app starts photo or video capture with a Broadcast on Android 14+. Not needed when it targets the capture activity directly.'**
  String get automationPermOverlayDescription;

  /// Message of the red summary banner: how many required permissions are missing
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 required permission missing. Some automation actions fail until it\'s granted.} other{{count} required permissions missing. Some automation actions fail until they\'re granted.}}'**
  String automationPermSetupNeededMessage(int count);

  /// Message of the amber summary banner: how many recommended settings are still off
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 recommended setting is off. Automation works but may be less reliable.} other{{count} recommended settings are off. Automation works but may be less reliable.}}'**
  String automationPermAlmostReadyMessage(int count);

  /// Toggle label: reset list zoom and grid/masonry column count to their defaults when the layout mode changes
  ///
  /// In en, this message translates to:
  /// **'Reset Size on Layout Change'**
  String get resetSizeOnLayoutChangeLabel;

  /// Toggle description: reset list zoom and grid/masonry column count to their defaults when the layout mode changes
  ///
  /// In en, this message translates to:
  /// **'Reset list zoom and grid/masonry columns to their defaults when you switch layouts'**
  String get resetSizeOnLayoutChangeDesc;

  /// Title of the action that makes every vault follow the app-wide thumbnail default
  ///
  /// In en, this message translates to:
  /// **'Reset all vaults to the default'**
  String get resetVaultThumbnailsTitle;

  /// Subtitle of the reset-all-vaults thumbnail action
  ///
  /// In en, this message translates to:
  /// **'Makes every vault follow the thumbnail defaults above, including vaults with their own settings.'**
  String get resetVaultThumbnailsSubtitle;

  /// Confirmation shown before resetting the thumbnail settings of vaults that have their own; count is how many
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 vault has its own thumbnail settings. Make it follow the default?} other{{count} vaults have their own thumbnail settings. Make them follow the default?}}'**
  String resetVaultThumbnailsConfirmMessage(num count);

  /// Snackbar shown after resetting vault thumbnail settings; count is how many vaults changed
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 vault now follows the default} other{{count} vaults now follow the default}}'**
  String resetVaultThumbnailsDone(num count);

  /// Title of the document scanner step where the user drags the four corners to fit the page
  ///
  /// In en, this message translates to:
  /// **'Adjust corners'**
  String get scanAdjustCornersTitle;

  /// Title of the document scanner step that previews the finished page with filters
  ///
  /// In en, this message translates to:
  /// **'Scanned page'**
  String get scanResultTitle;

  /// Button in the document scanner that re-applies the automatically detected page corners
  ///
  /// In en, this message translates to:
  /// **'Auto-detect'**
  String get scanAutoDetectButton;

  /// Button in the document scanner that sets the crop corners to the whole photo
  ///
  /// In en, this message translates to:
  /// **'Full image'**
  String get scanFullImageButton;

  /// Document scanner filter chip: colour page with shadows removed and the paper whitened
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get scanFilterColor;

  /// Document scanner filter chip: monochrome page with shadows removed
  ///
  /// In en, this message translates to:
  /// **'Grayscale'**
  String get scanFilterGrayscale;

  /// Hint over the camera preview in document scan mode while no page is detected
  ///
  /// In en, this message translates to:
  /// **'Point the camera at a document'**
  String get scanHintSearching;

  /// Hint over the camera preview in document scan mode once a page outline is detected
  ///
  /// In en, this message translates to:
  /// **'Document detected'**
  String get scanHintFound;

  /// Snackbar shown when automatic page detection failed and the user has to place the corners manually
  ///
  /// In en, this message translates to:
  /// **'No document detected. Drag the corners to fit the page.'**
  String get scanNoDocumentFound;

  /// Error snackbar when straightening or filtering a scanned page fails
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t process this page'**
  String get scanProcessingFailed;

  /// Progress label shown after pressing the shutter in document scan mode while the page edges are detected
  ///
  /// In en, this message translates to:
  /// **'Detecting edges…'**
  String get scanDetectingEdges;

  /// Toggle label in document scan mode: save the scanned pages together as one PDF file
  ///
  /// In en, this message translates to:
  /// **'PDF'**
  String get scanOutputPdf;

  /// Toggle label in document scan mode: save each scanned page as a separate image file
  ///
  /// In en, this message translates to:
  /// **'Images'**
  String get scanOutputImages;

  /// Error snackbar when combining scanned pages into a PDF or saving it fails
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t create the PDF'**
  String get scanPdfFailed;

  /// Hint text of the search field at the top of the App settings screen
  ///
  /// In en, this message translates to:
  /// **'Search settings'**
  String get settingsSearchHint;

  /// Tooltip of the button that clears the settings search field
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get settingsSearchClear;

  /// Title shown when a settings search query matches no setting
  ///
  /// In en, this message translates to:
  /// **'No matching settings'**
  String get settingsSearchNoResults;

  /// Suggestion shown below the "no matching settings" title
  ///
  /// In en, this message translates to:
  /// **'Try a different word, or check the spelling.'**
  String get settingsSearchNoResultsHint;

  /// Snackbar shown when a settings search result opens a screen but the setting itself is currently hidden because a related setting is off
  ///
  /// In en, this message translates to:
  /// **'That option only appears when a related setting is turned on.'**
  String get settingsSearchUnavailable;

  /// Subtitle in the create archive sheet showing items count and total size
  ///
  /// In en, this message translates to:
  /// **'Compressing {count} ({size})'**
  String createArchiveCompressingSubtitle(String count, String size);

  /// Warning message when there is not enough free space to create the archive
  ///
  /// In en, this message translates to:
  /// **'Not enough free space — need {required}, only {available} free.'**
  String createArchiveInsufficientSpace(String required, String available);

  /// Label above the archive filename field in the create archive sheet
  ///
  /// In en, this message translates to:
  /// **'Archive Name'**
  String get createArchiveNameLabel;

  /// Placeholder hint text inside the archive filename field
  ///
  /// In en, this message translates to:
  /// **'archive'**
  String get createArchiveNameHint;

  /// Tooltip for the archive format dropdown pill
  ///
  /// In en, this message translates to:
  /// **'Select format'**
  String get createArchiveSelectFormatTooltip;

  /// Label for optional password field when creating an archive
  ///
  /// In en, this message translates to:
  /// **'Password (Optional)'**
  String get createArchivePasswordLabel;

  /// Label for the confirm password field when creating an archive
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get createArchiveConfirmPasswordLabel;

  /// Medium-low qualitative password strength rating
  ///
  /// In en, this message translates to:
  /// **'Fair'**
  String get passphraseStrengthFair;

  /// Label for the compression level dropdown
  ///
  /// In en, this message translates to:
  /// **'Compression Level'**
  String get createArchiveCompressionLevel;

  /// Label for splitting archive into volume chunks
  ///
  /// In en, this message translates to:
  /// **'Split into volumes'**
  String get createArchiveSplitVolumes;

  /// Option to not split archive into volumes
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get createArchiveSplitVolumeNone;

  /// Label for custom archive volume split size in MB
  ///
  /// In en, this message translates to:
  /// **'Custom volume size (MB)'**
  String get createArchiveCustomVolumeSizeLabel;

  /// Hint for custom archive volume split size in MB
  ///
  /// In en, this message translates to:
  /// **'e.g. 50'**
  String get createArchiveCustomVolumeSizeHint;

  /// Title for store/uncompressed archive compression preset
  ///
  /// In en, this message translates to:
  /// **'Store (0) — No compression'**
  String get archiveCompressionStoreTitle;

  /// Title for fast archive compression preset
  ///
  /// In en, this message translates to:
  /// **'Fast (1–3) — Quick'**
  String get archiveCompressionFastTitle;

  /// Title for normal/balanced archive compression preset
  ///
  /// In en, this message translates to:
  /// **'Normal (5) — Balanced'**
  String get archiveCompressionNormalTitle;

  /// Title for ultra/maximum archive compression preset
  ///
  /// In en, this message translates to:
  /// **'Ultra (9) — Smallest size'**
  String get archiveCompressionUltraTitle;

  /// File association label: files open in the built-in document viewer (Word, Excel, PowerPoint, OpenDocument)
  ///
  /// In en, this message translates to:
  /// **'In-app Document Viewer'**
  String get fileAssocDocumentViewer;

  /// Label for the compression method dropdown in the create archive sheet (7-Zip only)
  ///
  /// In en, this message translates to:
  /// **'Compression method'**
  String get archiveCompressionMethodLabel;

  /// Setting that enables or disables tabs in the file manager
  ///
  /// In en, this message translates to:
  /// **'Use file manager tabs'**
  String get browserTabsEnabledTitle;

  /// Explains the effect of enabling file manager tabs
  ///
  /// In en, this message translates to:
  /// **'Keep multiple locations open and switch between them.'**
  String get browserTabsEnabledSubtitle;

  /// Tooltip/title for the file manager's new-tab button and the sheet that lets the user pick where a new tab opens
  ///
  /// In en, this message translates to:
  /// **'New tab'**
  String get browserTabNew;

  /// Action that closes one file manager tab
  ///
  /// In en, this message translates to:
  /// **'Close tab'**
  String get browserTabClose;

  /// Action that closes every file manager tab except the selected one
  ///
  /// In en, this message translates to:
  /// **'Close other tabs'**
  String get browserTabCloseOthers;

  /// Action that opens a copy of a file manager tab at the same location in a new tab
  ///
  /// In en, this message translates to:
  /// **'Duplicate tab'**
  String get browserTabDuplicate;

  /// File manager tab menu action that moves the tab to the other pane of the landscape dual-pane layout
  ///
  /// In en, this message translates to:
  /// **'Move to other pane'**
  String get browserTabMoveToOtherPane;

  /// Item action that opens the selected folder in a new file manager tab
  ///
  /// In en, this message translates to:
  /// **'Open in new tab'**
  String get browserTabOpenInNewTab;

  /// Message shown when the maximum number of file manager tabs is already open
  ///
  /// In en, this message translates to:
  /// **'Tab limit reached ({max})'**
  String browserTabLimitReached(int max);

  /// Action that closes file manager tabs to the left of the selected tab
  ///
  /// In en, this message translates to:
  /// **'Close tabs to the left'**
  String get browserTabCloseToLeft;

  /// Action that closes file manager tabs to the right of the selected tab
  ///
  /// In en, this message translates to:
  /// **'Close tabs to the right'**
  String get browserTabCloseToRight;

  /// Setting that shows two file manager tabs side by side.
  ///
  /// In en, this message translates to:
  /// **'Use dual pane'**
  String get dualPaneEnabledTitle;

  /// Explains the dual pane file manager setting.
  ///
  /// In en, this message translates to:
  /// **'Show two open tabs side by side when the screen is wide enough. Requires file manager tabs.'**
  String get dualPaneEnabledSubtitle;

  /// Hint shown on the first back press on Home. A second press within a couple of seconds exits the app
  ///
  /// In en, this message translates to:
  /// **'Press back again to exit'**
  String get pressBackAgainToExit;

  /// Setting title for how swiping sideways between file manager tabs behaves, and what swiping past the first or last tab does.
  ///
  /// In en, this message translates to:
  /// **'Tab swipe gesture'**
  String get tabEdgeSwipeLabel;

  /// Switch title: whether swiping sideways moves between file manager tabs.
  ///
  /// In en, this message translates to:
  /// **'Swipe between tabs'**
  String get tabSwipeBetweenTabsTitle;

  /// Subtitle of the switch while swiping between tabs is on.
  ///
  /// In en, this message translates to:
  /// **'Swipe sideways on a folder to move to the next or previous tab.'**
  String get tabSwipeBetweenTabsOnDesc;

  /// Subtitle of the switch while swiping between tabs is off. The right and left swipe settings then apply anywhere on the screen.
  ///
  /// In en, this message translates to:
  /// **'Tabs only change from the tab strip. The two gestures below then work anywhere on the screen.'**
  String get tabSwipeBetweenTabsOffDesc;

  /// Setting title: what swiping right on the first tab does.
  ///
  /// In en, this message translates to:
  /// **'Swipe right on the first tab'**
  String get tabSwipeRightOnFirstTab;

  /// Setting title shown while tab swiping is off: what swiping right anywhere does.
  ///
  /// In en, this message translates to:
  /// **'Swipe right anywhere'**
  String get tabSwipeRightAnywhere;

  /// Setting title: what swiping left on the last tab does.
  ///
  /// In en, this message translates to:
  /// **'Swipe left on the last tab'**
  String get tabSwipeLeftOnLastTab;

  /// Setting title shown while tab swiping is off: what swiping left anywhere does.
  ///
  /// In en, this message translates to:
  /// **'Swipe left anywhere'**
  String get tabSwipeLeftAnywhere;

  /// Option for the left swipe: offers a new tab.
  ///
  /// In en, this message translates to:
  /// **'Open a new tab'**
  String get tabSwipeActionNewTab;

  /// Option for the right swipe: opens the side menu (drawer).
  ///
  /// In en, this message translates to:
  /// **'Open the side menu'**
  String get tabSwipeActionOpenDrawer;

  /// Tooltip of the button that hides the docked navigation sidebar (tablet landscape, desktop).
  ///
  /// In en, this message translates to:
  /// **'Hide side menu'**
  String get hideSidebarTooltip;

  /// Tooltip of the menu button that brings back the hidden docked navigation sidebar.
  ///
  /// In en, this message translates to:
  /// **'Show side menu'**
  String get showSidebarTooltip;

  /// Option for the left swipe on the last tab: wraps around to the first tab.
  ///
  /// In en, this message translates to:
  /// **'Loop to the first tab'**
  String get tabSwipeActionLoopFirst;

  /// Option for the right swipe on the first tab: wraps around to the last tab.
  ///
  /// In en, this message translates to:
  /// **'Loop to the last tab'**
  String get tabSwipeActionLoopLast;

  /// Option for either swipe: nothing happens.
  ///
  /// In en, this message translates to:
  /// **'Do nothing'**
  String get tabSwipeActionNothing;

  /// Explains that choosing nothing for the right swipe leaves the side menu available from the left screen edge and the menu button.
  ///
  /// In en, this message translates to:
  /// **'The side menu still opens from the left screen edge and the menu button.'**
  String get tabSwipeRightNothingDesc;

  /// Explains the right-swipe loop option: the side menu then opens from the screen edge or menu button, except with a single tab where there is nothing to loop to.
  ///
  /// In en, this message translates to:
  /// **'The side menu opens from the left screen edge or the menu button. With a single tab, this swipe opens it instead.'**
  String get tabSwipeRightLoopDesc;

  /// Explains that new tabs can still be opened from the tab strip when the left swipe does not open one.
  ///
  /// In en, this message translates to:
  /// **'New tabs still open from the tab strip.'**
  String get tabSwipeNewTabsFromStripDesc;

  /// Short caption in the swipe preview: the left swipe wraps to the first tab.
  ///
  /// In en, this message translates to:
  /// **'First tab'**
  String get tabSwipePreviewFirstTab;

  /// Short caption in the swipe preview: the right swipe wraps to the last tab.
  ///
  /// In en, this message translates to:
  /// **'Last tab'**
  String get tabSwipePreviewLastTab;

  /// Setting title for showing the app bar at the bottom of the screen instead of the top.
  ///
  /// In en, this message translates to:
  /// **'Show app bar at bottom'**
  String get appBarAtBottomLabel;

  /// Explains the setting that moves the app bar to the bottom of the screen.
  ///
  /// In en, this message translates to:
  /// **'Move the app bar from the top of the screen to the bottom, where your thumb can reach it more easily.'**
  String get appBarAtBottomDesc;

  /// Settings section header on the Appearance & Interface page that groups navigation-related options.
  ///
  /// In en, this message translates to:
  /// **'Navigation'**
  String get sectionNavigation;

  /// Setting title for the switch that turns the in-app predictive back animations on or off.
  ///
  /// In en, this message translates to:
  /// **'Predictive back animations'**
  String get predictiveBackAnimationsLabel;

  /// Explains the predictive back animations setting. It only affects the in-app transitions, not the Android system back animations.
  ///
  /// In en, this message translates to:
  /// **'Show interactive previews and animations when navigating backwards.'**
  String get predictiveBackAnimationsDesc;

  /// Setting title for selecting files and folders by tapping their icon in list view.
  ///
  /// In en, this message translates to:
  /// **'Select by tapping the icon'**
  String get selectByIconLabel;

  /// Explains the select-by-icon setting.
  ///
  /// In en, this message translates to:
  /// **'In list view, tapping the icon of a file or folder selects it. When off, tapping the icon does nothing.'**
  String get selectByIconDesc;

  /// Setting title for opening files and folders with a double-click instead of a single one.
  ///
  /// In en, this message translates to:
  /// **'Double-click to open'**
  String get doubleClickToOpenLabel;

  /// Explains the double-click-to-open setting.
  ///
  /// In en, this message translates to:
  /// **'A click selects an item and a double-click opens it, as in a desktop file manager. When off, a single tap or click opens it.'**
  String get doubleClickToOpenDesc;

  /// Setting title for showing file extensions at the end of file names.
  ///
  /// In en, this message translates to:
  /// **'Show file extensions'**
  String get showFileExtensionsLabel;

  /// Explains the show file extensions setting. Extensions are always shown while searching.
  ///
  /// In en, this message translates to:
  /// **'Show the extension at the end of file names. Extensions are always shown while searching.'**
  String get showFileExtensionsDesc;

  /// Title of the settings screen, and of the entry that opens it, for choosing which item actions are shown and their order
  ///
  /// In en, this message translates to:
  /// **'Item actions'**
  String get itemActionsMenuTitle;

  /// Header of the list of quick actions, which the item actions sheet shows as a horizontal row of icon buttons
  ///
  /// In en, this message translates to:
  /// **'Quick actions row'**
  String get itemActionsQuickRowHeader;

  /// Header of the list of the remaining item actions, which the item actions sheet shows as a vertical list
  ///
  /// In en, this message translates to:
  /// **'Menu list'**
  String get itemActionsMenuListHeader;

  /// Tooltip of the button that moves an item action from the menu list into the item sheet quick actions row
  ///
  /// In en, this message translates to:
  /// **'Move to quick actions row'**
  String get itemActionsMoveToQuickRow;

  /// Tooltip of the button that moves an item action from the quick actions row into the item sheet menu list
  ///
  /// In en, this message translates to:
  /// **'Move to menu list'**
  String get itemActionsMoveToMenuList;

  /// Snackbar shown when the floating skin editor starts.
  ///
  /// In en, this message translates to:
  /// **'Skin editor is on. Use the floating buttons on any screen to pick a color and change it.'**
  String get skinEditStarted;

  /// Snackbar shown after the floating skin editor is closed and the skin was saved.
  ///
  /// In en, this message translates to:
  /// **'Skin saved'**
  String get skinEditSaved;

  /// Tooltip of the floating button that turns element picking on.
  ///
  /// In en, this message translates to:
  /// **'Pick an element to recolor'**
  String get skinEditPickTooltip;

  /// Tooltip of the floating button that turns element picking off again.
  ///
  /// In en, this message translates to:
  /// **'Stop picking and use the app normally'**
  String get skinEditPickStopTooltip;

  /// Tooltip of the floating button that saves the skin and closes the editor.
  ///
  /// In en, this message translates to:
  /// **'Save and close the skin editor'**
  String get skinEditDoneTooltip;

  /// Hint in the skin editor panel before an element was picked.
  ///
  /// In en, this message translates to:
  /// **'Tap any element to change its color. Tap the eyedropper again to use the app normally.'**
  String get skinEditHint;

  /// Heading above the list of colors painted where the user tapped.
  ///
  /// In en, this message translates to:
  /// **'Colors at this spot'**
  String get skinEditLayersTitle;

  /// Heading above other skin colors that currently have the same value as the picked one.
  ///
  /// In en, this message translates to:
  /// **'The same color is also used by'**
  String get skinEditAlsoUsedBy;

  /// Note shown when the tapped color only approximately matches a skin color.
  ///
  /// In en, this message translates to:
  /// **'No exact match for this paint, so this is the closest skin color.'**
  String get skinEditClosest;

  /// Message shown when the tapped spot matches no skin color.
  ///
  /// In en, this message translates to:
  /// **'This spot doesn\'t use a skin color directly. Choose a color from the list.'**
  String get skinEditNoMatch;

  /// Button that shows every editable color of the current page.
  ///
  /// In en, this message translates to:
  /// **'All colors'**
  String get skinEditAllColors;

  /// Button that returns from the list of all colors to the color editor.
  ///
  /// In en, this message translates to:
  /// **'Back to the color editor'**
  String get skinEditBackToEditor;

  /// Status of a skin color that has no custom value and follows the shared palette or default.
  ///
  /// In en, this message translates to:
  /// **'Inherited'**
  String get skinEditStatusInherited;

  /// Button that clears a custom skin color back to its default.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get skinEditReset;

  /// Tooltip of the button that opens the full skin customization page.
  ///
  /// In en, this message translates to:
  /// **'All colors and options'**
  String get skinEditMoreOptions;

  /// Tooltip of the button that collapses the floating skin editor panel.
  ///
  /// In en, this message translates to:
  /// **'Collapse panel'**
  String get skinEditCollapse;

  /// Tooltip of the button that expands the floating skin editor panel.
  ///
  /// In en, this message translates to:
  /// **'Expand panel'**
  String get skinEditExpand;

  /// Heading above the editable colors of one page, for example Colors on Files.
  ///
  /// In en, this message translates to:
  /// **'Colors on {page}'**
  String skinEditPageColors(String page);

  /// Tooltip of the button that docks the floating skin editor panel to the top of the screen.
  ///
  /// In en, this message translates to:
  /// **'Move panel to the top'**
  String get skinEditDockTop;

  /// Tooltip of the button that docks the floating skin editor panel to the bottom of the screen.
  ///
  /// In en, this message translates to:
  /// **'Move panel to the bottom'**
  String get skinEditDockBottom;

  /// Note shown when a text editor color is picked while the editor does not follow the app skin.
  ///
  /// In en, this message translates to:
  /// **'The text editor uses its own colors, so changes here will not show in it until it follows the app skin.'**
  String get skinEditEditorIndependent;

  /// Tooltip of the camera button that keeps the camera open after a photo or video instead of opening the review screen.
  ///
  /// In en, this message translates to:
  /// **'Keep shooting after each capture'**
  String get cameraKeepShootingTooltip;

  /// Label of the segmented-recording menu entry that records one normal file.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get cameraSegmentLengthOff;

  /// Length of one part of a segmented recording, for example 10 min.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String cameraSegmentLengthMinutes(int minutes);

  /// Tooltip of the menu that picks how long each part of a segmented video or audio recording is.
  ///
  /// In en, this message translates to:
  /// **'Split recording into parts that save as they go'**
  String get cameraSegmentLengthTooltip;

  /// Label of the video frame-rate menu entry that lets the camera lower the frame rate in dim light for a brighter picture.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get cameraFrameRateAuto;

  /// Error shown when a segmented video recording runs out of vault space.
  ///
  /// In en, this message translates to:
  /// **'Not enough vault space. Recording stopped; the part that couldn\'t be saved is kept for review.'**
  String get cameraSegmentSpaceMessage;

  /// Title of the dialog shown when leaving the audio recorder during a segmented recording.
  ///
  /// In en, this message translates to:
  /// **'Stop recording?'**
  String get audioSegmentedStopTitle;

  /// Body of the dialog shown when leaving the audio recorder during a segmented recording.
  ///
  /// In en, this message translates to:
  /// **'Parts recorded so far are already saved in the vault. Stop now and save the rest?'**
  String get audioSegmentedStopMessage;

  /// Confirm button that stops a segmented audio recording and saves its last part.
  ///
  /// In en, this message translates to:
  /// **'Stop and save'**
  String get audioSegmentedStopAction;

  /// Title of the dialog shown when parts of a segmented audio recording could not be saved to the vault.
  ///
  /// In en, this message translates to:
  /// **'Some parts were not saved'**
  String get audioUnsavedPartsTitle;

  /// Body of the dialog shown when parts of a segmented audio recording could not be saved to the vault.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 recorded part couldn\'t be saved.} other{{count} recorded parts couldn\'t be saved.}} Free up space and retry, or discard them.'**
  String audioUnsavedPartsMessage(int count);

  /// Button that retries saving recorded parts that could not be written to the vault.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get segmentRetrySave;

  /// Image editor action button: automatic adjustment or enhancement
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get imageEditorActionAuto;

  /// Image editor action button: mirror/flip image horizontally
  ///
  /// In en, this message translates to:
  /// **'Flip'**
  String get imageEditorActionFlip;

  /// Image editor action button: rotate image 90 degrees
  ///
  /// In en, this message translates to:
  /// **'Rotate'**
  String get imageEditorActionRotate;

  /// Image editor action button: select drawing or text color
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get imageEditorActionColor;

  /// Image editor action button: select stroke or text opacity
  ///
  /// In en, this message translates to:
  /// **'Opacity'**
  String get imageEditorActionOpacity;

  /// Image editor action button: select text style preset
  ///
  /// In en, this message translates to:
  /// **'Style'**
  String get imageEditorActionStyle;

  /// Image editor menu item: export or save the edited image
  ///
  /// In en, this message translates to:
  /// **'Export / Save'**
  String get imageEditorExportSave;

  /// Image editor menu item: revert all edits back to the original image
  ///
  /// In en, this message translates to:
  /// **'Revert to Original'**
  String get imageEditorRevertOriginal;

  /// Image editor toolbar button: tune image adjustments (brightness, contrast, etc.)
  ///
  /// In en, this message translates to:
  /// **'Tune Image'**
  String get imageEditorTuneImageToolLabel;

  /// Image editor toolbar button: preset look filters
  ///
  /// In en, this message translates to:
  /// **'Looks'**
  String get imageEditorLooksToolLabel;

  /// Image editor preset filter: current working image look
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get imageEditorLookCurrent;

  /// Image editor preset filter: portrait tone
  ///
  /// In en, this message translates to:
  /// **'Portrait'**
  String get imageEditorLookPortrait;

  /// Image editor preset filter: high contrast dramatic look
  ///
  /// In en, this message translates to:
  /// **'Dramatic'**
  String get imageEditorLookDramatic;

  /// Image editor preset filter: warm vintage film look
  ///
  /// In en, this message translates to:
  /// **'Vintage'**
  String get imageEditorLookVintage;

  /// Image editor tune parameter: ambiance adjustment
  ///
  /// In en, this message translates to:
  /// **'Ambiance'**
  String get imageEditorTuneAmbiance;

  /// Image editor tune parameter: color temperature warmth adjustment
  ///
  /// In en, this message translates to:
  /// **'Warmth'**
  String get imageEditorTuneWarmth;

  /// Image editor tune parameter: shadow recovery adjustment
  ///
  /// In en, this message translates to:
  /// **'Shadows'**
  String get imageEditorTuneShadows;

  /// Crop aspect-ratio preset: DIN standard (A4, etc.)
  ///
  /// In en, this message translates to:
  /// **'DIN'**
  String get imageEditorCropAspectDin;

  /// Image editor crop shelf label for rotation angle
  ///
  /// In en, this message translates to:
  /// **'Angle'**
  String get imageEditorAngle;

  /// Default placeholder text shown on a newly added text annotation in the image editor
  ///
  /// In en, this message translates to:
  /// **'DOUBLE TAP HERE TO CHANGE TEXT'**
  String get imageEditorTextPlaceholder;

  /// Default file name for a photo captured from camera in the image editor
  ///
  /// In en, this message translates to:
  /// **'Photo {index}'**
  String imageEditorPhotoLabel(int index);

  /// Tooltip of the button beside the shutter that pauses a video recording in progress without stopping it.
  ///
  /// In en, this message translates to:
  /// **'Pause recording'**
  String get cameraPauseRecordingTooltip;

  /// Tooltip of the button beside the shutter that continues a paused video recording.
  ///
  /// In en, this message translates to:
  /// **'Resume recording'**
  String get cameraResumeRecordingTooltip;

  /// Tooltip of the button beside the shutter that takes a photo without interrupting the video recording in progress.
  ///
  /// In en, this message translates to:
  /// **'Take a photo while recording'**
  String get cameraSnapshotTooltip;

  /// Error shown when the camera could not pause or resume the video recording in progress.
  ///
  /// In en, this message translates to:
  /// **'Could not pause or resume the recording'**
  String get cameraPauseFailedMessage;

  /// Title of the setting that keeps a playing video going in a small floating window inside the app when the media viewer is closed
  ///
  /// In en, this message translates to:
  /// **'Floating video player'**
  String get floatingPlayerTitle;

  /// Subtitle of the floating video player setting: closing the viewer keeps the video in a movable window, and leaving the app turns it into picture-in-picture with an audio-only button
  ///
  /// In en, this message translates to:
  /// **'Closing the player while a video plays keeps it in a small window you can move around.'**
  String get floatingPlayerSubtitle;

  /// Title of the media player setting that keeps the screen on while a video or audio file is playing
  ///
  /// In en, this message translates to:
  /// **'Keep screen on while playing'**
  String get keepScreenOnPlaybackTitle;

  /// Title of the media player setting that keeps the screen on while an image is open
  ///
  /// In en, this message translates to:
  /// **'Keep screen on for images'**
  String get keepScreenOnImagesTitle;

  /// Title of the picker that sets how long an open image keeps the screen on without a touch; the chosen time (for example 5 minutes) is shown under it
  ///
  /// In en, this message translates to:
  /// **'Stop after this long without a touch'**
  String get keepScreenOnImagesIdleTitle;

  /// Explanation under the Never choice of the image idle time picker: with no limit, a lock that waits for the screen to turn off cannot trigger
  ///
  /// In en, this message translates to:
  /// **'The screen stays on for as long as an image is open, so a lock that waits for the screen to turn off will not trigger'**
  String get keepScreenOnImagesIdleNeverSubtitle;

  /// Label of the button on the floating video window that reopens the video full screen
  ///
  /// In en, this message translates to:
  /// **'Expand'**
  String get floatingPlayerExpandTooltip;

  /// Label of the button on the floating video window that stops showing the video and carries on with just the sound
  ///
  /// In en, this message translates to:
  /// **'Audio only'**
  String get floatingPlayerAudioOnly;

  /// Settings section and toggle title for the app-wide lock (password, PIN or pattern)
  ///
  /// In en, this message translates to:
  /// **'Master Lock'**
  String get masterLockTitle;

  /// Settings toggle subtitle when the master lock is off
  ///
  /// In en, this message translates to:
  /// **'Require a password, PIN, or pattern to open the app'**
  String get masterLockInactiveSubtitle;

  /// Title of the sheet shown when turning the master lock on
  ///
  /// In en, this message translates to:
  /// **'Choose how to lock the app'**
  String get masterLockChooseTitle;

  /// Title of the sheet asking for a fallback credential when biometric unlock is chosen
  ///
  /// In en, this message translates to:
  /// **'Add a backup unlock'**
  String get masterLockBackupTitle;

  /// Explanation shown when biometric unlock is chosen without any other credential set
  ///
  /// In en, this message translates to:
  /// **'Biometric unlock needs a password, PIN or pattern as a fallback. Set one up too.'**
  String get masterLockBackupMessage;

  /// Name of the password credential in the master lock settings
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get masterCredentialPassword;

  /// Name of the pattern credential in the master lock settings
  ///
  /// In en, this message translates to:
  /// **'Pattern'**
  String get masterCredentialPattern;

  /// Status of a master lock credential that has been set up
  ///
  /// In en, this message translates to:
  /// **'Set'**
  String get masterCredentialSet;

  /// Status of a master lock credential that has not been set up
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get masterCredentialNotSet;

  /// Notice shown when no master lock is set
  ///
  /// In en, this message translates to:
  /// **'A master lock must be enabled in App Security before configuring duress unlock.'**
  String get duressMasterLockRequired;

  /// No description provided for @skinTokenGroupSurface.
  ///
  /// In en, this message translates to:
  /// **'Surfaces'**
  String get skinTokenGroupSurface;

  /// No description provided for @skinTokenGroupContent.
  ///
  /// In en, this message translates to:
  /// **'Text and icons'**
  String get skinTokenGroupContent;

  /// No description provided for @skinTokenGroupBorder.
  ///
  /// In en, this message translates to:
  /// **'Borders'**
  String get skinTokenGroupBorder;

  /// No description provided for @skinTokenGroupChrome.
  ///
  /// In en, this message translates to:
  /// **'Top bar'**
  String get skinTokenGroupChrome;

  /// No description provided for @skinTokenGroupAction.
  ///
  /// In en, this message translates to:
  /// **'Buttons'**
  String get skinTokenGroupAction;

  /// No description provided for @skinTokenGroupControl.
  ///
  /// In en, this message translates to:
  /// **'Switches and sliders'**
  String get skinTokenGroupControl;

  /// No description provided for @skinTokenGroupChoice.
  ///
  /// In en, this message translates to:
  /// **'Chips and segments'**
  String get skinTokenGroupChoice;

  /// No description provided for @skinTokenGroupSelection.
  ///
  /// In en, this message translates to:
  /// **'Selected items'**
  String get skinTokenGroupSelection;

  /// No description provided for @skinTokenGroupOverlay.
  ///
  /// In en, this message translates to:
  /// **'Menus, dialogs and sheets'**
  String get skinTokenGroupOverlay;

  /// No description provided for @skinTokenGroupFloating.
  ///
  /// In en, this message translates to:
  /// **'Floating elements'**
  String get skinTokenGroupFloating;

  /// No description provided for @skinTokenSurfacePage.
  ///
  /// In en, this message translates to:
  /// **'Page background'**
  String get skinTokenSurfacePage;

  /// No description provided for @skinTokenSurfaceCard.
  ///
  /// In en, this message translates to:
  /// **'Cards and rows'**
  String get skinTokenSurfaceCard;

  /// No description provided for @skinTokenSurfaceCardActive.
  ///
  /// In en, this message translates to:
  /// **'Active card'**
  String get skinTokenSurfaceCardActive;

  /// No description provided for @skinTokenSurfaceTile.
  ///
  /// In en, this message translates to:
  /// **'Tiles and thumbnails'**
  String get skinTokenSurfaceTile;

  /// No description provided for @skinTokenSurfaceField.
  ///
  /// In en, this message translates to:
  /// **'Input fields'**
  String get skinTokenSurfaceField;

  /// No description provided for @skinTokenContentPrimary.
  ///
  /// In en, this message translates to:
  /// **'Main text'**
  String get skinTokenContentPrimary;

  /// No description provided for @skinTokenContentSecondary.
  ///
  /// In en, this message translates to:
  /// **'Secondary text'**
  String get skinTokenContentSecondary;

  /// No description provided for @skinTokenContentIcon.
  ///
  /// In en, this message translates to:
  /// **'Icons'**
  String get skinTokenContentIcon;

  /// No description provided for @skinTokenBorderDivider.
  ///
  /// In en, this message translates to:
  /// **'Dividers'**
  String get skinTokenBorderDivider;

  /// No description provided for @skinTokenBorderOutline.
  ///
  /// In en, this message translates to:
  /// **'Outlines'**
  String get skinTokenBorderOutline;

  /// No description provided for @skinTokenBorderFocus.
  ///
  /// In en, this message translates to:
  /// **'Focus ring'**
  String get skinTokenBorderFocus;

  /// No description provided for @skinTokenChromeOnTopBar.
  ///
  /// In en, this message translates to:
  /// **'Top bar text and icons'**
  String get skinTokenChromeOnTopBar;

  /// No description provided for @skinTokenActionPrimary.
  ///
  /// In en, this message translates to:
  /// **'Filled buttons'**
  String get skinTokenActionPrimary;

  /// No description provided for @skinTokenActionOnPrimary.
  ///
  /// In en, this message translates to:
  /// **'Filled button label'**
  String get skinTokenActionOnPrimary;

  /// No description provided for @skinTokenActionTonal.
  ///
  /// In en, this message translates to:
  /// **'Raised buttons'**
  String get skinTokenActionTonal;

  /// No description provided for @skinTokenActionOnTonal.
  ///
  /// In en, this message translates to:
  /// **'Raised button label'**
  String get skinTokenActionOnTonal;

  /// No description provided for @skinTokenActionText.
  ///
  /// In en, this message translates to:
  /// **'Text and outlined buttons'**
  String get skinTokenActionText;

  /// No description provided for @skinTokenControlActive.
  ///
  /// In en, this message translates to:
  /// **'Control on state'**
  String get skinTokenControlActive;

  /// No description provided for @skinTokenControlOnActive.
  ///
  /// In en, this message translates to:
  /// **'Switch thumb and checkmark'**
  String get skinTokenControlOnActive;

  /// No description provided for @skinTokenControlTrack.
  ///
  /// In en, this message translates to:
  /// **'Control track'**
  String get skinTokenControlTrack;

  /// No description provided for @skinTokenControlInactive.
  ///
  /// In en, this message translates to:
  /// **'Control off state'**
  String get skinTokenControlInactive;

  /// No description provided for @skinTokenChoiceBackground.
  ///
  /// In en, this message translates to:
  /// **'Chip'**
  String get skinTokenChoiceBackground;

  /// No description provided for @skinTokenChoiceSelected.
  ///
  /// In en, this message translates to:
  /// **'Selected chip'**
  String get skinTokenChoiceSelected;

  /// No description provided for @skinTokenChoiceOnSelected.
  ///
  /// In en, this message translates to:
  /// **'Selected chip label'**
  String get skinTokenChoiceOnSelected;

  /// No description provided for @skinTokenChoiceBorder.
  ///
  /// In en, this message translates to:
  /// **'Chip border'**
  String get skinTokenChoiceBorder;

  /// No description provided for @skinTokenSelectionFill.
  ///
  /// In en, this message translates to:
  /// **'Selected row'**
  String get skinTokenSelectionFill;

  /// No description provided for @skinTokenSelectionOn.
  ///
  /// In en, this message translates to:
  /// **'Selected row text and icons'**
  String get skinTokenSelectionOn;

  /// No description provided for @skinTokenOverlayMenu.
  ///
  /// In en, this message translates to:
  /// **'Menus'**
  String get skinTokenOverlayMenu;

  /// No description provided for @skinTokenOverlayOnMenu.
  ///
  /// In en, this message translates to:
  /// **'Menu text'**
  String get skinTokenOverlayOnMenu;

  /// No description provided for @skinTokenOverlayDialog.
  ///
  /// In en, this message translates to:
  /// **'Dialogs'**
  String get skinTokenOverlayDialog;

  /// No description provided for @skinTokenOverlayOnDialog.
  ///
  /// In en, this message translates to:
  /// **'Dialog title'**
  String get skinTokenOverlayOnDialog;

  /// No description provided for @skinTokenOverlaySheet.
  ///
  /// In en, this message translates to:
  /// **'Bottom sheets'**
  String get skinTokenOverlaySheet;

  /// No description provided for @skinTokenOverlayOnSheet.
  ///
  /// In en, this message translates to:
  /// **'Bottom sheet text'**
  String get skinTokenOverlayOnSheet;

  /// No description provided for @skinTokenOverlayScrim.
  ///
  /// In en, this message translates to:
  /// **'Dim behind dialogs'**
  String get skinTokenOverlayScrim;

  /// No description provided for @skinTokenFloatingFab.
  ///
  /// In en, this message translates to:
  /// **'Round add button'**
  String get skinTokenFloatingFab;

  /// No description provided for @skinTokenFloatingOnFab.
  ///
  /// In en, this message translates to:
  /// **'Round add button icon'**
  String get skinTokenFloatingOnFab;

  /// No description provided for @skinTokenFloatingToast.
  ///
  /// In en, this message translates to:
  /// **'Message pill'**
  String get skinTokenFloatingToast;

  /// No description provided for @skinTokenFloatingOnToast.
  ///
  /// In en, this message translates to:
  /// **'Message pill text'**
  String get skinTokenFloatingOnToast;

  /// No description provided for @skinTokenFloatingTooltip.
  ///
  /// In en, this message translates to:
  /// **'Tooltips'**
  String get skinTokenFloatingTooltip;

  /// No description provided for @skinTokenFloatingOnTooltip.
  ///
  /// In en, this message translates to:
  /// **'Tooltip text'**
  String get skinTokenFloatingOnTooltip;

  /// No description provided for @skinTokenGroupAccent.
  ///
  /// In en, this message translates to:
  /// **'Accent colors'**
  String get skinTokenGroupAccent;

  /// No description provided for @skinTokenGroupStatus.
  ///
  /// In en, this message translates to:
  /// **'Status and errors'**
  String get skinTokenGroupStatus;

  /// No description provided for @skinTokenSurfacePanel.
  ///
  /// In en, this message translates to:
  /// **'Panels'**
  String get skinTokenSurfacePanel;

  /// No description provided for @skinTokenChromeBar.
  ///
  /// In en, this message translates to:
  /// **'Bars and tab strips'**
  String get skinTokenChromeBar;

  /// No description provided for @skinTokenAccentPrimary.
  ///
  /// In en, this message translates to:
  /// **'Accent'**
  String get skinTokenAccentPrimary;

  /// No description provided for @skinTokenAccentSecondary.
  ///
  /// In en, this message translates to:
  /// **'Secondary accent'**
  String get skinTokenAccentSecondary;

  /// No description provided for @skinTokenAccentTertiary.
  ///
  /// In en, this message translates to:
  /// **'Tertiary accent'**
  String get skinTokenAccentTertiary;

  /// No description provided for @skinTokenAccentTertiaryContainer.
  ///
  /// In en, this message translates to:
  /// **'Tertiary accent fill'**
  String get skinTokenAccentTertiaryContainer;

  /// No description provided for @skinTokenAccentOnTertiaryContainer.
  ///
  /// In en, this message translates to:
  /// **'Tertiary accent fill text'**
  String get skinTokenAccentOnTertiaryContainer;

  /// No description provided for @skinTokenStatusDanger.
  ///
  /// In en, this message translates to:
  /// **'Errors and delete'**
  String get skinTokenStatusDanger;

  /// No description provided for @skinTokenStatusOnDanger.
  ///
  /// In en, this message translates to:
  /// **'Text on error color'**
  String get skinTokenStatusOnDanger;

  /// No description provided for @skinTokenStatusDangerContainer.
  ///
  /// In en, this message translates to:
  /// **'Error message fill'**
  String get skinTokenStatusDangerContainer;

  /// No description provided for @skinTokenStatusOnDangerContainer.
  ///
  /// In en, this message translates to:
  /// **'Error message text'**
  String get skinTokenStatusOnDangerContainer;

  /// No description provided for @skinTokenStatusInfo.
  ///
  /// In en, this message translates to:
  /// **'Info message fill'**
  String get skinTokenStatusInfo;

  /// No description provided for @skinTokenStatusOnInfo.
  ///
  /// In en, this message translates to:
  /// **'Info message text'**
  String get skinTokenStatusOnInfo;

  /// Error shown when a comic or e-book file cannot be opened
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open this book'**
  String get bookReaderOpenFailed;

  /// Error shown when a comic archive contains no images
  ///
  /// In en, this message translates to:
  /// **'No images found in this comic'**
  String get comicNoPages;

  /// Shown in place of a comic page that could not be read from the archive
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this page'**
  String get comicPageLoadFailed;

  /// Tooltip of the comic reader's reading-direction button while reading right to left (manga)
  ///
  /// In en, this message translates to:
  /// **'Reading right to left'**
  String get comicReadingDirectionRtl;

  /// Tooltip of the comic reader's reading-direction button while reading left to right
  ///
  /// In en, this message translates to:
  /// **'Reading left to right'**
  String get comicReadingDirectionLtr;

  /// Label and tooltip for the e-book reader's text size and theme settings
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get epubTextSize;

  /// E-book reading theme that keeps the book's own colours
  ///
  /// In en, this message translates to:
  /// **'Original'**
  String get epubThemeOriginal;

  /// Contents entry for a chapter when the book has no table of contents
  ///
  /// In en, this message translates to:
  /// **'Chapter {number}'**
  String epubChapterFallbackTitle(int number);

  /// Title of the EPUB reader appearance and reading settings sheet
  ///
  /// In en, this message translates to:
  /// **'Reader settings'**
  String get bookReaderSettingsTitle;

  /// Section heading for text appearance options in the EPUB reader settings
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get bookReaderTextSection;

  /// Label for the comic reader setting that selects single, spread, or continuous pages
  ///
  /// In en, this message translates to:
  /// **'Reading mode'**
  String get bookReaderReadingModeTitle;

  /// Label for the EPUB page flipping direction or scrolling mode setting
  ///
  /// In en, this message translates to:
  /// **'Page flipping'**
  String get bookReaderPageFlippingLabel;

  /// Label for choosing the EPUB reader color theme
  ///
  /// In en, this message translates to:
  /// **'Color mode'**
  String get bookReaderColorModeLabel;

  /// Label for choosing left-to-right or right-to-left reading direction in book readers
  ///
  /// In en, this message translates to:
  /// **'Text direction'**
  String get bookReaderTextDirectionLabel;

  /// Switch label to show two book pages side by side in landscape orientation
  ///
  /// In en, this message translates to:
  /// **'Two pages in landscape'**
  String get bookReaderTwoPageLandscapeLabel;

  /// Switch label for enabling margins around reflowable EPUB pages
  ///
  /// In en, this message translates to:
  /// **'Page margins'**
  String get bookReaderPageMarginsLabel;

  /// Label for the font family selector in EPUB reader settings
  ///
  /// In en, this message translates to:
  /// **'Font face'**
  String get bookReaderFontFaceLabel;

  /// Font and alignment option that preserves the publisher setting
  ///
  /// In en, this message translates to:
  /// **'Publisher default'**
  String get bookReaderFontPublisherDefault;

  /// Font family option with serifs in EPUB reader settings
  ///
  /// In en, this message translates to:
  /// **'Serif'**
  String get bookReaderFontSerif;

  /// Font family option without serifs in EPUB reader settings
  ///
  /// In en, this message translates to:
  /// **'Sans serif'**
  String get bookReaderFontSansSerif;

  /// Fixed-width font family option in EPUB reader settings
  ///
  /// In en, this message translates to:
  /// **'Monospace'**
  String get bookReaderFontMonospace;

  /// Label for the font weight slider in EPUB reader settings
  ///
  /// In en, this message translates to:
  /// **'Font thickness'**
  String get bookReaderFontWeightLabel;

  /// Label for the line spacing slider in EPUB reader settings
  ///
  /// In en, this message translates to:
  /// **'Line spacing'**
  String get bookReaderLineSpacingLabel;

  /// Label for the text alignment selector in EPUB reader settings
  ///
  /// In en, this message translates to:
  /// **'Text alignment'**
  String get bookReaderTextAlignmentLabel;

  /// Text alignment option aligned to the left
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get bookReaderTextAlignLeft;

  /// Text alignment option that aligns text to both edges
  ///
  /// In en, this message translates to:
  /// **'Justified'**
  String get bookReaderTextAlignJustified;

  /// Text alignment option centered on the page
  ///
  /// In en, this message translates to:
  /// **'Center'**
  String get bookReaderTextAlignCenter;

  /// Text alignment option aligned to the right
  ///
  /// In en, this message translates to:
  /// **'Right'**
  String get bookReaderTextAlignRight;

  /// Comic reading mode showing one page at a time
  ///
  /// In en, this message translates to:
  /// **'Single page'**
  String get comicReaderModeSinglePage;

  /// Comic reading mode showing two pages side by side
  ///
  /// In en, this message translates to:
  /// **'Two-page spread'**
  String get comicReaderModeTwoPageSpread;

  /// Button in Vault Sync that opens the folder explorer showing every item in both storages
  ///
  /// In en, this message translates to:
  /// **'Browse all items'**
  String get vaultSyncBrowseAllButton;

  /// Title of the Vault Sync folder explorer screen
  ///
  /// In en, this message translates to:
  /// **'Browse both storages'**
  String get vaultSyncExplorerTitle;

  /// Empty state title in the Vault Sync folder explorer
  ///
  /// In en, this message translates to:
  /// **'Nothing to show'**
  String get vaultSyncExplorerEmptyTitle;

  /// Empty state message in the Vault Sync folder explorer
  ///
  /// In en, this message translates to:
  /// **'No items match this filter in this folder.'**
  String get vaultSyncExplorerEmptyMessage;

  /// Error title when the Vault Sync folder explorer cannot list a folder
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read this folder'**
  String get vaultSyncExplorerLoadFailedTitle;

  /// Error message when the Vault Sync folder explorer cannot list a folder
  ///
  /// In en, this message translates to:
  /// **'One of the two storages couldn\'t be listed. Make sure both are unlocked and connected, then retry.'**
  String get vaultSyncExplorerLoadFailedMessage;

  /// Vault Sync filter chip: show every difference
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get vaultSyncFilterAll;

  /// Vault Sync folder explorer filter chip: hide items that are already in sync
  ///
  /// In en, this message translates to:
  /// **'Differences'**
  String get vaultSyncFilterDifferences;

  /// Vault Sync filter chip: files present in both storages where one copy is newer
  ///
  /// In en, this message translates to:
  /// **'Newer copy'**
  String get vaultSyncFilterNewer;

  /// Vault Sync filter chip: conflicting items that need a decision
  ///
  /// In en, this message translates to:
  /// **'Needs review'**
  String get vaultSyncFilterConflicts;

  /// Vault Sync filter chip: items the current plan will delete
  ///
  /// In en, this message translates to:
  /// **'Deletions'**
  String get vaultSyncFilterDeletions;

  /// Empty state message when a Vault Sync filter hides every result
  ///
  /// In en, this message translates to:
  /// **'No items match this filter.'**
  String get vaultSyncFilterNoMatchesMessage;

  /// Tooltip of the Vault Sync sort button
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get vaultSyncSortTooltip;

  /// Vault Sync sort option: by path
  ///
  /// In en, this message translates to:
  /// **'Path'**
  String get vaultSyncSortPath;

  /// Vault Sync sort option: by size, largest first
  ///
  /// In en, this message translates to:
  /// **'Largest first'**
  String get vaultSyncSortSize;

  /// Vault Sync sort option: by modified time, newest first
  ///
  /// In en, this message translates to:
  /// **'Newest first'**
  String get vaultSyncSortModified;

  /// Vault Sync sort option: grouped by status
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get vaultSyncSortStatus;

  /// Badge for a file that is identical in both storages in the Vault Sync folder explorer
  ///
  /// In en, this message translates to:
  /// **'In sync'**
  String get vaultSyncStatusInSync;

  /// Badge for a folder present in both storages in the Vault Sync folder explorer
  ///
  /// In en, this message translates to:
  /// **'Folder'**
  String get vaultSyncStatusFolder;

  /// Bottom bar line in Vault Sync showing how many items the sync will delete
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 deletion} other{{count} deletions}}'**
  String vaultSyncDeletionsQueuedLabel(num count);

  /// Extra paragraph in the Vault Sync confirmation dialog when the sync deletes items
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Permanently delete 1 item? Can\'t be undone.} other{Permanently delete {count} items? Can\'t be undone.}}'**
  String vaultSyncConfirmDeletionsMessage(num count);

  /// Banner in Vault Sync shown after a delete that the comparison cannot account for
  ///
  /// In en, this message translates to:
  /// **'Results may be out of date after deleting. Compare again to refresh.'**
  String get vaultSyncResultsStaleMessage;

  /// App bar title in Vault Sync selection mode
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String vaultSyncSelectedCount(num count);

  /// Entry sheet action in Vault Sync: open the copy that lives in one storage. {side} is the storage name
  ///
  /// In en, this message translates to:
  /// **'Open copy in {side}'**
  String vaultSyncOpenCopyAction(String side);

  /// Entry sheet action in Vault Sync: browse inside the folder
  ///
  /// In en, this message translates to:
  /// **'Open folder'**
  String get vaultSyncOpenFolderAction;

  /// Entry sheet action in Vault Sync: open the folder that contains the item
  ///
  /// In en, this message translates to:
  /// **'Show in folder'**
  String get vaultSyncShowInFolderAction;

  /// Delete the item from both compared storages immediately
  ///
  /// In en, this message translates to:
  /// **'Delete from both storages'**
  String get vaultSyncDeleteFromBothAction;

  /// Names both compared storages in the Vault Sync delete confirmation
  ///
  /// In en, this message translates to:
  /// **'{left} and {right}'**
  String vaultSyncDeleteBothSidesLabel(String left, String right);

  /// Body of the Vault Sync delete confirmation dialog. {where} is one or two storage names
  ///
  /// In en, this message translates to:
  /// **'Permanently deletes these items from {where}, including folder contents. Can\'t be undone.'**
  String vaultSyncDeleteConfirmMessage(String where);

  /// Snackbar after a successful delete in Vault Sync
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Deleted 1 item} other{Deleted {count} items}}'**
  String vaultSyncDeleteDoneMessage(num count);

  /// Snackbar after a delete in Vault Sync where some items failed
  ///
  /// In en, this message translates to:
  /// **'Deleted {deleted}, but {failed} couldn\'t be deleted'**
  String vaultSyncDeletePartialMessage(int deleted, int failed);

  /// Snackbar after an immediate copy in Vault Sync succeeded
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get vaultSyncCopyDoneMessage;

  /// Snackbar after an immediate copy in Vault Sync failed
  ///
  /// In en, this message translates to:
  /// **'Some items couldn\'t be copied. Check the transfer list for details.'**
  String get vaultSyncCopyFailedMessage;

  /// Snackbar when a file cannot be opened from Vault Sync
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open {name}'**
  String vaultSyncOpenFailedMessage(String name);

  /// Entry sheet detail in Vault Sync for a storage that does not hold the item
  ///
  /// In en, this message translates to:
  /// **'Not in this storage'**
  String get vaultSyncDetailsNotOnThisSide;

  /// Entry sheet detail in Vault Sync for a folder (no size)
  ///
  /// In en, this message translates to:
  /// **'Folder'**
  String get vaultSyncDetailsFolder;

  /// Status badge: the copy in the named storage is newer
  ///
  /// In en, this message translates to:
  /// **'Newer in {storage}'**
  String vaultSyncStatusNewerIn(String storage);

  /// Summary badge: how many items exist only in the named storage
  ///
  /// In en, this message translates to:
  /// **'{count} only in {storage}'**
  String vaultSyncBadgeOnlyIn(int count, String storage);

  /// Summary badge: how many items are newer in the named storage
  ///
  /// In en, this message translates to:
  /// **'{count} newer in {storage}'**
  String vaultSyncBadgeNewerIn(int count, String storage);

  /// Detail line for a folder that exists only in the named storage
  ///
  /// In en, this message translates to:
  /// **'Folder — only in {storage}'**
  String vaultSyncFolderOnlyInDetail(String storage);

  /// One-way copy mode label; the user chooses the source and destination separately.
  ///
  /// In en, this message translates to:
  /// **'One-way copy'**
  String get vaultSyncDirectionOneWay;

  /// Concise explanation of one-way sync; the option title names both storages.
  ///
  /// In en, this message translates to:
  /// **'Copies new and updated files in the direction shown; the source is unchanged.'**
  String get vaultSyncDirectionOneWaySubtitle;

  /// Mirror sync mode label; the user chooses the source and destination separately.
  ///
  /// In en, this message translates to:
  /// **'Mirror sync'**
  String get vaultSyncDirectionMirror;

  /// Concise explanation of mirror sync and its deletion behavior; the option title names both storages.
  ///
  /// In en, this message translates to:
  /// **'Replaces the destination with an exact copy; destination-only items are deleted.'**
  String get vaultSyncDirectionMirrorSubtitle;

  /// Plan menu item and button: copy the item into the named storage
  ///
  /// In en, this message translates to:
  /// **'Copy → {storage}'**
  String vaultSyncActionCopyTo(String storage);

  /// Entry sheet action in Vault Sync: copy the item into the named storage immediately
  ///
  /// In en, this message translates to:
  /// **'Copy to {storage} now'**
  String vaultSyncCopyNowToAction(String storage);

  /// Delete the item from the named storage immediately
  ///
  /// In en, this message translates to:
  /// **'Delete from {storage}'**
  String vaultSyncDeleteFromAction(String storage);

  /// Plan menu item: delete the item from the named storage during the next sync
  ///
  /// In en, this message translates to:
  /// **'Delete from {storage} when syncing'**
  String vaultSyncPlanDeleteFrom(String storage);

  /// Vault Sync filter chip: items present only in the named storage
  ///
  /// In en, this message translates to:
  /// **'Only in {storage}'**
  String vaultSyncFilterOnlyIn(String storage);

  /// Title of the first storage card before a storage has been picked
  ///
  /// In en, this message translates to:
  /// **'Choose the first storage'**
  String get vaultSyncChooseFirstStorage;

  /// Title of the second storage card before a storage has been picked
  ///
  /// In en, this message translates to:
  /// **'Choose the second storage'**
  String get vaultSyncChooseSecondStorage;

  /// Button on a storage card in Vault Sync that changes the chosen storage
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get vaultSyncChangeButton;

  /// Button on an empty storage card in Vault Sync that picks a storage
  ///
  /// In en, this message translates to:
  /// **'Choose'**
  String get vaultSyncChooseButton;

  /// Title of the screen listing the storages that can be compared
  ///
  /// In en, this message translates to:
  /// **'Choose a storage'**
  String get vaultSyncChooseStorageTitle;

  /// Hint above the list of storages in the Vault Sync storage chooser
  ///
  /// In en, this message translates to:
  /// **'Pick a storage first, then the folder inside it to compare.'**
  String get vaultSyncChooseStorageHint;

  /// Badge marking the storage that is already in use in the Vault Sync storage chooser
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get vaultSyncCurrentStorageBadge;

  /// Title of the Vault Sync folder picker. {storage} is the storage name
  ///
  /// In en, this message translates to:
  /// **'Folder in {storage}'**
  String vaultSyncPickFolderTitle(String storage);

  /// Heading above the source and destination choices in the sync direction dialog.
  ///
  /// In en, this message translates to:
  /// **'Direction'**
  String get vaultSyncDirectionSectionTitle;

  /// Warning badge on mirror mode because extra destination files are deleted.
  ///
  /// In en, this message translates to:
  /// **'Deletes files'**
  String get vaultSyncDirectionMirrorWarning;

  /// Label for the storage that is copied from in one-way or mirror sync.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get vaultSyncDirectionSourceLabel;

  /// Label for the storage that receives changes in one-way or mirror sync.
  ///
  /// In en, this message translates to:
  /// **'Target'**
  String get vaultSyncDirectionTargetLabel;

  /// Button label for reversing source and target in the direction selector.
  ///
  /// In en, this message translates to:
  /// **'Swap'**
  String get vaultSyncDirectionSwapButton;

  /// Badge that marks two-way sync as the recommended mode.
  ///
  /// In en, this message translates to:
  /// **'Recommended'**
  String get vaultSyncDirectionRecommendedLabel;

  /// Navigation drawer section title for the Images / Videos / Audio / Documents shortcuts
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categoriesSectionTitle;

  /// Settings section title and sheet title for choosing which category shortcuts the drawer shows
  ///
  /// In en, this message translates to:
  /// **'Category shortcuts'**
  String get categoryShortcutsTitle;

  /// Settings switch: show the category shortcuts in the navigation drawer
  ///
  /// In en, this message translates to:
  /// **'Show category shortcuts'**
  String get categoryShortcutsEnable;

  /// Subtitle of the switch that shows the category shortcuts in the drawer
  ///
  /// In en, this message translates to:
  /// **'Images, videos, audio and documents from all your storage, in the drawer'**
  String get categoryShortcutsEnableSubtitle;

  /// Settings action: show all four category shortcuts again in their default order
  ///
  /// In en, this message translates to:
  /// **'Restore default shortcuts'**
  String get categoryShortcutsRestore;

  /// Category browser source choice: local storage, storage locations and unlocked vaults together
  ///
  /// In en, this message translates to:
  /// **'All storage'**
  String get categorySourceAll;

  /// Tooltip of the category browser's source selector button
  ///
  /// In en, this message translates to:
  /// **'Choose source'**
  String get categorySourceTooltip;

  /// Category browser menu switch: browse the matching files grouped in their original folders instead of one flat list
  ///
  /// In en, this message translates to:
  /// **'Display original folder structure'**
  String get categoryFolderStructure;

  /// Category browser progress line while it looks through folders for matching files
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Scanning… 1 folder checked} other{Scanning… {count} folders checked}}'**
  String categoryScanning(int count);

  /// Category browser empty state when no matching file was found
  ///
  /// In en, this message translates to:
  /// **'Nothing found in this category'**
  String get categoryEmpty;

  /// Category browser empty state when only vaults are selected but none is unlocked
  ///
  /// In en, this message translates to:
  /// **'No vault is unlocked'**
  String get categoryNoVaultsUnlocked;

  /// Notice in the category browser when the scan stopped at its folder or file limit
  ///
  /// In en, this message translates to:
  /// **'Results may be incomplete — the scan stopped at its limit.'**
  String get categoryScanLimitReached;

  /// Message when sharing selected category files that live in more than one storage
  ///
  /// In en, this message translates to:
  /// **'Choose files from one storage at a time to share them.'**
  String get categoryShareOneSource;

  /// Message after copying or cutting files in the category browser
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 file ready to paste} other{{count} files ready to paste}} — open a folder to paste'**
  String categoryClipboardReady(int count);

  /// Settings switch: keep an index of category files inside each vault
  ///
  /// In en, this message translates to:
  /// **'Keep category index in vaults'**
  String get categoryIndexInVaultsTitle;

  /// Subtitle of the switch that keeps the category index inside vaults
  ///
  /// In en, this message translates to:
  /// **'Saved encrypted in each vault\'s configuration folder when you open a category, so files appear instantly next time. Nothing is saved on your phone.'**
  String get categoryIndexInVaultsSubtitle;

  /// Settings action that removes the category index from the unlocked vaults
  ///
  /// In en, this message translates to:
  /// **'Clear category indexes'**
  String get categoryIndexClear;

  /// Subtitle of the action that clears the category indexes
  ///
  /// In en, this message translates to:
  /// **'Removes the index from every unlocked vault'**
  String get categoryIndexClearSubtitle;

  /// Snackbar shown after the category indexes were cleared
  ///
  /// In en, this message translates to:
  /// **'Category indexes cleared'**
  String get categoryIndexCleared;

  /// Dialog title shown when locking a container is refused because a USB device did not accept the last buffered changes
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t write to the device'**
  String get lockFlushRefusedTitle;

  /// Dialog body explaining that the container was left open; offers retry or lock anyway (which discards the unwritten changes)
  ///
  /// In en, this message translates to:
  /// **'{name} wasn\'t locked because the device didn\'t accept the latest changes. They\'re still waiting in the app. Check the connection and retry, or lock anyway and discard them.'**
  String lockFlushRefusedMessage(String name);

  /// Destructive dialog button that locks a container even though the device refused the last changes, discarding them
  ///
  /// In en, this message translates to:
  /// **'Lock anyway'**
  String get lockAnywayButton;

  /// Count of vault entries that could not be listed in the current folder
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0 {0 entries are not shown} one {1 entry is not shown} other {{count} entries are not shown}}'**
  String vaultListingHiddenEntryCount(int count);

  /// Action label that opens details about symbolic links and hidden entries
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get vaultListingDetails;

  /// Heading for the symbolic links section in vault listing details
  ///
  /// In en, this message translates to:
  /// **'Shortcuts'**
  String get vaultListingSymbolicLinksTitle;

  /// Explains that shortcut entries open relative targets within the vault and reject absolute or broken targets
  ///
  /// In en, this message translates to:
  /// **'Shortcuts open their targets when tapped. Relative targets stay inside this vault; absolute or broken ones can\'t be opened.'**
  String get vaultListingSymbolicLinksNote;

  /// Heading for vault entries that could not be listed in the current folder
  ///
  /// In en, this message translates to:
  /// **'Entries that are not shown'**
  String get vaultListingHiddenEntriesTitle;

  /// Explains common reasons entries are not listed and how conflict copies can be resolved
  ///
  /// In en, this message translates to:
  /// **'These entries exist in the vault but could not be listed. This most often happens when a sync app creates conflict copies (for example, \"name (1)\") or an upload has not finished. Cryptomator on a computer can resolve conflict copies. Nothing here has been changed or deleted.'**
  String get vaultListingHiddenEntriesBody;

  /// Placeholder shown when a symbolic link target cannot be read
  ///
  /// In en, this message translates to:
  /// **'(target unreadable)'**
  String get vaultListingTargetUnreadable;

  /// Confirmation shown after copying a symbolic link target
  ///
  /// In en, this message translates to:
  /// **'Link target copied'**
  String get vaultListingLinkTargetCopied;

  /// Tooltip of the gallery filter button in the app bar
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get galleryFilterTooltip;

  /// Menu entry that opens the gallery filter sheet
  ///
  /// In en, this message translates to:
  /// **'Filter…'**
  String get galleryFilterMenuOpen;

  /// Menu entry that removes every gallery filter
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get galleryFilterClearAll;

  /// Button that removes every gallery filter (filter sheet and filter bar)
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get galleryFilterClear;

  /// Segment under the gallery filter's Tags header: a photo needs at least one of the selected tags
  ///
  /// In en, this message translates to:
  /// **'Match any'**
  String get galleryFilterMatchAny;

  /// Segment under the gallery filter's Tags header: a photo needs every selected tag
  ///
  /// In en, this message translates to:
  /// **'Match all'**
  String get galleryFilterMatchAll;

  /// Options-menu entry and title of the sheet where the gallery's folders are chosen
  ///
  /// In en, this message translates to:
  /// **'Gallery folders'**
  String get galleryFoldersMenu;

  /// Explains the gallery folder picker: subfolders are included and choosing none scans the whole storage
  ///
  /// In en, this message translates to:
  /// **'Choose which folders the gallery scans (subfolders included). With none chosen, the whole storage is scanned.'**
  String get galleryFoldersHint;

  /// Header of the gallery filter sheet when filters are applied: how many items are left out of the total
  ///
  /// In en, this message translates to:
  /// **'{shown} of {total} shown'**
  String galleryFilterShownOfTotal(int shown, int total);

  /// Header of the gallery filter sheet when no filter is applied: number of items
  ///
  /// In en, this message translates to:
  /// **'Total: {count}'**
  String galleryFilterTotal(int count);

  /// Progress note in the gallery filter sheet while photo metadata (EXIF, tags, GPS) is read in the background
  ///
  /// In en, this message translates to:
  /// **'Reading photo details: {done} of {total}. Tags, places and cameras appear as it goes.'**
  String galleryFilterIndexing(int done, int total);

  /// Hint of the search field in the gallery filter sheet
  ///
  /// In en, this message translates to:
  /// **'Search tags, places, cameras, folders…'**
  String get galleryFilterSearchHint;

  /// Usage hint in the gallery filter sheet: tapping a chip shows only matching items, long-pressing excludes them
  ///
  /// In en, this message translates to:
  /// **'Tap to show only, long-press to hide.'**
  String get galleryFilterTapHint;

  /// Title of the section choosing how the gallery is divided into sections
  ///
  /// In en, this message translates to:
  /// **'Group by'**
  String get galleryFilterGroupBy;

  /// Chip that expands a long list of filter chips; count is the total number of chips
  ///
  /// In en, this message translates to:
  /// **'All {count}'**
  String galleryFilterShowAll(int count);

  /// Chip that collapses an expanded list of filter chips
  ///
  /// In en, this message translates to:
  /// **'Fewer'**
  String get galleryFilterShowFewer;

  /// Gallery grouping option: no sections
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get galleryGroupNone;

  /// Gallery grouping option: one section per day
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get galleryGroupDay;

  /// Gallery grouping option: one section per month
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get galleryGroupMonth;

  /// Gallery grouping option: one section per year
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get galleryGroupYear;

  /// Gallery grouping option: one section per folder
  ///
  /// In en, this message translates to:
  /// **'Folder'**
  String get galleryGroupFolder;

  /// Gallery grouping option: one section per media type (photos, videos...)
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get galleryGroupType;

  /// Gallery grouping option: one section per place (city)
  ///
  /// In en, this message translates to:
  /// **'Place'**
  String get galleryGroupPlace;

  /// Gallery grouping option: one section per camera model
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get galleryGroupCamera;

  /// Gallery filter sheet section title: media type
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get galleryFilterSectionType;

  /// Gallery filter sheet section title: photo tags (keywords)
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get galleryFilterSectionTags;

  /// Gallery filter sheet section title: places (cities) photos were taken in
  ///
  /// In en, this message translates to:
  /// **'Places'**
  String get galleryFilterSectionPlaces;

  /// Gallery filter sheet section title: camera models
  ///
  /// In en, this message translates to:
  /// **'Cameras'**
  String get galleryFilterSectionCameras;

  /// Gallery filter sheet section title: star rating
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get galleryFilterSectionRating;

  /// Gallery filter sheet section title: file size ranges
  ///
  /// In en, this message translates to:
  /// **'File size'**
  String get galleryFilterSectionSize;

  /// Gallery filter sheet section title: folders
  ///
  /// In en, this message translates to:
  /// **'Folders'**
  String get galleryFilterSectionFolders;

  /// Gallery filter sheet section title: items that lack some information (no location, no tags...)
  ///
  /// In en, this message translates to:
  /// **'Missing'**
  String get galleryFilterSectionMissing;

  /// Gallery filter: still images
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get galleryTypePhotos;

  /// Gallery filter: videos
  ///
  /// In en, this message translates to:
  /// **'Videos'**
  String get galleryTypeVideos;

  /// Gallery filter: animated images such as GIF
  ///
  /// In en, this message translates to:
  /// **'Animated'**
  String get galleryTypeAnimated;

  /// Gallery filter: images wider than tall
  ///
  /// In en, this message translates to:
  /// **'Landscape'**
  String get galleryOrientationLandscape;

  /// Gallery filter: images taller than wide
  ///
  /// In en, this message translates to:
  /// **'Portrait'**
  String get galleryOrientationPortrait;

  /// Gallery filter: images as wide as tall
  ///
  /// In en, this message translates to:
  /// **'Square'**
  String get galleryOrientationSquare;

  /// Gallery filter: files smaller than one megabyte
  ///
  /// In en, this message translates to:
  /// **'Under 1 MB'**
  String get gallerySizeSmall;

  /// Gallery filter: files between one and ten megabytes
  ///
  /// In en, this message translates to:
  /// **'1 – 10 MB'**
  String get gallerySizeMedium;

  /// Gallery filter: files larger than ten megabytes
  ///
  /// In en, this message translates to:
  /// **'Over 10 MB'**
  String get gallerySizeLarge;

  /// Gallery filter and group name: photos without a GPS position
  ///
  /// In en, this message translates to:
  /// **'No location'**
  String get galleryMissingLocation;

  /// Gallery filter: photos without tags
  ///
  /// In en, this message translates to:
  /// **'No tags'**
  String get galleryMissingTags;

  /// Gallery filter and group name: photos without camera information
  ///
  /// In en, this message translates to:
  /// **'No camera info'**
  String get galleryMissingCamera;

  /// Gallery filter: photos without a capture date in their metadata
  ///
  /// In en, this message translates to:
  /// **'No date taken'**
  String get galleryMissingDateTaken;

  /// Tooltip of a place chip that is a city; km is the search radius
  ///
  /// In en, this message translates to:
  /// **'Nearest city, within {km} km'**
  String galleryPlaceHintCity(int km);

  /// Tooltip of a place chip that is raw coordinates because no city is close; km is the search radius
  ///
  /// In en, this message translates to:
  /// **'No city within {km} km: grouped by coordinates'**
  String galleryPlaceHintCoordinates(int km);

  /// Title of the switch in a Cryptomator vault's settings that controls whether key-file backups are written when the vault is unlocked
  ///
  /// In en, this message translates to:
  /// **'Back up key files when unlocking'**
  String get cryptomatorBackupKeyFilesTitle;

  /// Subtitle of the Cryptomator key-file backup switch: what is copied, that it applies from the next unlock, and that read-only sessions never write
  ///
  /// In en, this message translates to:
  /// **'Keeps a copy of masterkey.cryptomator and vault.cryptomator next to the originals, like Cryptomator on desktop. Applies from the next unlock. Read-only sessions never write.'**
  String get cryptomatorBackupKeyFilesSubtitle;

  /// Title of the settings row (and screen) that upgrades a Cryptomator vault from the older format 7 to format 8
  ///
  /// In en, this message translates to:
  /// **'Upgrade vault format'**
  String get cryptomatorUpgradeTitle;

  /// Subtitle of the upgrade row for a vault that is still Cryptomator format 7
  ///
  /// In en, this message translates to:
  /// **'This vault uses the older format 7.'**
  String get cryptomatorUpgradeSubtitle;

  /// Subtitle of the disabled upgrade row while the vault is unlocked
  ///
  /// In en, this message translates to:
  /// **'Lock the vault to upgrade it'**
  String get cryptomatorUpgradeLockFirst;

  /// Warning on the Cryptomator format upgrade screen: what changes, that it is one-way, that older Cryptomator cannot open the vault, where the key-file copy goes, and that sync must finish first
  ///
  /// In en, this message translates to:
  /// **'Upgrading changes this vault to format 8. It cannot be undone, and Cryptomator versions older than 1.6 will no longer be able to open the vault afterwards.\n\nA copy of the current key file is kept as masterkey.cryptomator.<id>.bkup. If another app syncs this vault, let it finish syncing first.'**
  String get cryptomatorUpgradeWarning;

  /// Checkbox on the Cryptomator upgrade screen the user must tick before the upgrade button works
  ///
  /// In en, this message translates to:
  /// **'I understand this can\'t be undone'**
  String get cryptomatorUpgradeConfirm;

  /// Button that runs the Cryptomator vault format upgrade
  ///
  /// In en, this message translates to:
  /// **'Upgrade'**
  String get cryptomatorUpgradeAction;

  /// Snackbar shown after a Cryptomator vault was upgraded to format 8
  ///
  /// In en, this message translates to:
  /// **'Vault upgraded to format 8'**
  String get cryptomatorUpgradedMessage;

  /// Error shown when the format upgrade is refused because the vault is unlocked
  ///
  /// In en, this message translates to:
  /// **'Lock the vault first'**
  String get cryptomatorUpgradeUnlockedError;

  /// Warning row for a Cryptomator vault whose vault.cryptomator is missing (usually not synced yet); the user must wait and must not upgrade
  ///
  /// In en, this message translates to:
  /// **'vault.cryptomator is missing. If another app syncs this vault, wait for it to finish, then retry. Don\'t upgrade.'**
  String get cryptomatorConfigMissingWarning;

  /// Generic error when the Cryptomator format upgrade fails without a more specific message
  ///
  /// In en, this message translates to:
  /// **'Could not upgrade the vault'**
  String get cryptomatorUpgradeFailedMessage;

  /// Menu entry and dialog title for creating a symbolic link in a Cryptomator vault
  ///
  /// In en, this message translates to:
  /// **'New symbolic link'**
  String get newSymbolicLinkTitle;

  /// Hint of the name field when creating or renaming a symbolic link
  ///
  /// In en, this message translates to:
  /// **'Link name'**
  String get symbolicLinkNameHint;

  /// Hint of the field where the user types what a new symbolic link points to
  ///
  /// In en, this message translates to:
  /// **'Points to'**
  String get symbolicLinkTargetHint;

  /// Helper text under the symbolic link target field: relative targets are resolved within the vault; absolute targets are not followed
  ///
  /// In en, this message translates to:
  /// **'Stored as written. Relative targets resolve inside this vault when opened; absolute targets aren\'t followed.'**
  String get symbolicLinkTargetHelper;

  /// Error under the symbolic link target field when it exceeds the 32,767-byte limit
  ///
  /// In en, this message translates to:
  /// **'Target is too long (maximum 32,767 bytes)'**
  String get symbolicLinkTargetTooLong;

  /// Error under the symbolic link target field when it contains a null character
  ///
  /// In en, this message translates to:
  /// **'Target can\'t contain a null character'**
  String get symbolicLinkTargetInvalid;

  /// Error when the chosen symbolic link name is already used by a file, folder or another link
  ///
  /// In en, this message translates to:
  /// **'A file, folder or link with this name already exists'**
  String get symbolicLinkNameTaken;

  /// Title of the confirmation dialog for deleting a symbolic link
  ///
  /// In en, this message translates to:
  /// **'Delete symbolic link?'**
  String get deleteSymbolicLinkTitle;

  /// Body of the confirmation dialog for deleting a symbolic link; says only the link is removed, not what it points to
  ///
  /// In en, this message translates to:
  /// **'Delete the link \"{name}\"? Only the link is removed, not what it points to.'**
  String deleteSymbolicLinkMessage(String name);

  /// Title of the dialog for renaming a symbolic link
  ///
  /// In en, this message translates to:
  /// **'Rename symbolic link'**
  String get symbolicLinkRenameTitle;

  /// Tooltip for the button that opens the vault target picker when creating a symbolic link
  ///
  /// In en, this message translates to:
  /// **'Browse vault'**
  String get symbolicLinkBrowseTarget;

  /// Title of the in-vault file and folder picker for a symbolic link target
  ///
  /// In en, this message translates to:
  /// **'Choose shortcut target'**
  String get symbolicLinkSelectTargetTitle;

  /// Button to choose the currently displayed folder as a symbolic link target
  ///
  /// In en, this message translates to:
  /// **'Select this folder'**
  String get symbolicLinkSelectThisFolder;

  /// Message shown when the symbolic-link target picker cannot load a folder
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this folder'**
  String get symbolicLinkPickerLoadError;

  /// Label identifying a symbolic link as a shortcut in the target picker
  ///
  /// In en, this message translates to:
  /// **'Shortcut'**
  String get shortcutBadge;

  /// Message shown when the current folder has no entries
  ///
  /// In en, this message translates to:
  /// **'This folder is empty'**
  String get emptyFolder;

  /// Helper text under the symbolic link target field for native LUKS/VeraCrypt filesystems
  ///
  /// In en, this message translates to:
  /// **'Use a relative path inside this container. The target may be missing; renaming or deleting the link doesn\'t change it.'**
  String get symbolicLinkTargetHelperRelative;

  /// Error under the symbolic link target field when a native target is absolute or escapes the container root
  ///
  /// In en, this message translates to:
  /// **'Target must be a relative path that stays inside this container.'**
  String get symbolicLinkTargetOutsideVault;

  /// Shown when the symbolic link target picker cannot build a relative target, e.g. because a folder link on the way cannot be followed safely; the user types the target instead
  ///
  /// In en, this message translates to:
  /// **'Can\'t build a relative target from here. Type the target instead.'**
  String get symbolicLinkPickerUnresolvable;

  /// Action to edit a file's metadata
  ///
  /// In en, this message translates to:
  /// **'Edit metadata'**
  String get editMetadataAction;

  /// Action to edit a file's tags
  ///
  /// In en, this message translates to:
  /// **'Edit tags'**
  String get editTagsAction;

  /// Action to edit a file's date and time metadata
  ///
  /// In en, this message translates to:
  /// **'Edit date & time'**
  String get editDateTimeAction;

  /// Action to remove metadata from files
  ///
  /// In en, this message translates to:
  /// **'Remove metadata'**
  String get removeMetadataAction;

  /// Note explaining which file formats support metadata changes
  ///
  /// In en, this message translates to:
  /// **'Tags, dates and removal are written into JPEG, PNG and WebP images, and dates into HEIC. Other files only get a new modified date.'**
  String get metadataFormatsNote;

  /// Message shown when metadata cannot be changed because the vault is read-only
  ///
  /// In en, this message translates to:
  /// **'This vault is read-only'**
  String get metadataReadOnlyMessage;

  /// Hint in the tag editor explaining how to enter tags
  ///
  /// In en, this message translates to:
  /// **'Add tags, separated by commas'**
  String get tagsAddHint;

  /// Message shown when a file has no tags
  ///
  /// In en, this message translates to:
  /// **'No tags yet'**
  String get tagsNoneYet;

  /// Option to set a file's date and time to a specific value
  ///
  /// In en, this message translates to:
  /// **'Set'**
  String get dateModeSet;

  /// Option to shift a file's date and time earlier or later
  ///
  /// In en, this message translates to:
  /// **'Shift'**
  String get dateModeShift;

  /// Option to use a file's modified date as its date and time
  ///
  /// In en, this message translates to:
  /// **'From modified date'**
  String get dateModeFromModified;

  /// Option to extract a date and time from the file name
  ///
  /// In en, this message translates to:
  /// **'From file name'**
  String get dateModeFromName;

  /// Direction option for shifting a file's date and time later
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get dateShiftLater;

  /// Direction option for shifting a file's date and time earlier
  ///
  /// In en, this message translates to:
  /// **'Earlier'**
  String get dateShiftEarlier;

  /// Label for the number of days in a date and time shift
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get dateDaysLabel;

  /// Label for the number of hours in a date and time shift
  ///
  /// In en, this message translates to:
  /// **'Hours'**
  String get dateHoursLabel;

  /// Label for the number of minutes in a date and time shift
  ///
  /// In en, this message translates to:
  /// **'Minutes'**
  String get dateMinutesLabel;

  /// Option to also update the file's modified date when changing its date and time metadata
  ///
  /// In en, this message translates to:
  /// **'Also set the file\'s modified date'**
  String get dateAlsoSetModified;

  /// No description provided for @dateFromNameMatches.
  ///
  /// In en, this message translates to:
  /// **'{matched} of {total} file names contain a date'**
  String dateFromNameMatches(int matched, int total);

  /// Label for the option to strip EXIF image metadata
  ///
  /// In en, this message translates to:
  /// **'Exif (camera, date, location)'**
  String get stripExifLabel;

  /// Label for the option to strip XMP image metadata
  ///
  /// In en, this message translates to:
  /// **'XMP (tags, rating, edit data)'**
  String get stripXmpLabel;

  /// Label for the option to strip IPTC / Photoshop image metadata
  ///
  /// In en, this message translates to:
  /// **'IPTC / Photoshop (captions, credits)'**
  String get stripIptcLabel;

  /// Label for the option to strip image comments metadata
  ///
  /// In en, this message translates to:
  /// **'Comments'**
  String get stripCommentsLabel;

  /// Label for the option to strip ICC colour profile metadata
  ///
  /// In en, this message translates to:
  /// **'Colour profile (may change colours)'**
  String get stripIccLabel;

  /// Label for the option to preserve image orientation when stripping metadata
  ///
  /// In en, this message translates to:
  /// **'Keep orientation'**
  String get stripKeepOrientationLabel;

  /// Description for the option to preserve image orientation when stripping metadata
  ///
  /// In en, this message translates to:
  /// **'Without it, photos taken sideways may show rotated'**
  String get stripKeepOrientationDesc;

  /// Warning shown before rewriting files while stripping metadata
  ///
  /// In en, this message translates to:
  /// **'This rewrites the files and cannot be undone.'**
  String get stripWarning;

  /// No description provided for @metadataProgress.
  ///
  /// In en, this message translates to:
  /// **'Updating {done} of {total}'**
  String metadataProgress(int done, int total);

  /// No description provided for @metadataResultUpdated.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 file updated} other{{count} files updated}}'**
  String metadataResultUpdated(int count);

  /// Message shown when metadata cleanup found no files needing changes
  ///
  /// In en, this message translates to:
  /// **'Nothing needed changing'**
  String get metadataResultUnchanged;

  /// No description provided for @metadataResultSkipped.
  ///
  /// In en, this message translates to:
  /// **'{count} skipped (not supported)'**
  String metadataResultSkipped(int count);

  /// No description provided for @metadataResultFailed.
  ///
  /// In en, this message translates to:
  /// **'{count} failed'**
  String metadataResultFailed(int count);

  /// Label for the option to show folders marked with a .nomedia file
  ///
  /// In en, this message translates to:
  /// **'Show .nomedia folders'**
  String get showNoMediaFoldersLabel;

  /// Description for the option to include folders marked with a .nomedia file
  ///
  /// In en, this message translates to:
  /// **'Include folders marked with .nomedia, which gallery apps normally skip'**
  String get showNoMediaFoldersDesc;

  /// Notice shown when an image with protected metadata is edited: only a still-image copy can be saved; the original file and embedded content are protected.
  ///
  /// In en, this message translates to:
  /// **'The edited copy is a still image. The original file, its EXIF metadata and any embedded video are unchanged.'**
  String get motionPhotoCopyNote;

  /// Label for the independent storage location of the gallery metadata index.
  ///
  /// In en, this message translates to:
  /// **'Gallery metadata index storage'**
  String get galleryMetadataIndexStorageLabel;

  /// No description provided for @galleryMetadataAppStorageOption.
  ///
  /// In en, this message translates to:
  /// **'App storage'**
  String get galleryMetadataAppStorageOption;

  /// No description provided for @galleryMetadataSectionHeader.
  ///
  /// In en, this message translates to:
  /// **'Gallery Metadata Index'**
  String get galleryMetadataSectionHeader;

  /// No description provided for @galleryMetadataUseGlobalDefaultTitle.
  ///
  /// In en, this message translates to:
  /// **'Use app-wide gallery index setting'**
  String get galleryMetadataUseGlobalDefaultTitle;

  /// No description provided for @musicIndexSectionHeader.
  ///
  /// In en, this message translates to:
  /// **'Music Index'**
  String get musicIndexSectionHeader;

  /// No description provided for @musicIndexStorageLabel.
  ///
  /// In en, this message translates to:
  /// **'Music index storage'**
  String get musicIndexStorageLabel;

  /// No description provided for @musicIndexUseGlobalDefaultTitle.
  ///
  /// In en, this message translates to:
  /// **'Use app-wide music index setting'**
  String get musicIndexUseGlobalDefaultTitle;

  /// No description provided for @musicIndexAppStorageOption.
  ///
  /// In en, this message translates to:
  /// **'App storage'**
  String get musicIndexAppStorageOption;

  /// No description provided for @musicIndexInVaultOption.
  ///
  /// In en, this message translates to:
  /// **'Inside vault'**
  String get musicIndexInVaultOption;

  /// No description provided for @musicIndexHiddenFolderOption.
  ///
  /// In en, this message translates to:
  /// **'Hidden folder'**
  String get musicIndexHiddenFolderOption;

  /// No description provided for @libraryStorageHiddenFolder.
  ///
  /// In en, this message translates to:
  /// **'Index saved in an unencrypted hidden folder'**
  String get libraryStorageHiddenFolder;

  /// No description provided for @libraryStorageDisabled.
  ///
  /// In en, this message translates to:
  /// **'Saved music index is disabled; tracks are rescanned each time.'**
  String get libraryStorageDisabled;

  /// No description provided for @galleryMetadataClearAction.
  ///
  /// In en, this message translates to:
  /// **'Clear saved gallery index'**
  String get galleryMetadataClearAction;

  /// No description provided for @galleryMetadataClearConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear gallery metadata index?'**
  String get galleryMetadataClearConfirmTitle;

  /// No description provided for @galleryMetadataClearConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Deletes saved photo details. The index is rebuilt as you browse.'**
  String get galleryMetadataClearConfirmMessage;

  /// No description provided for @galleryMetadataIndexClearedMessage.
  ///
  /// In en, this message translates to:
  /// **'Gallery metadata index cleared.'**
  String get galleryMetadataIndexClearedMessage;

  /// No description provided for @musicIndexClearAction.
  ///
  /// In en, this message translates to:
  /// **'Clear saved music index'**
  String get musicIndexClearAction;

  /// No description provided for @musicIndexClearConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear saved music index?'**
  String get musicIndexClearConfirmTitle;

  /// No description provided for @musicIndexClearConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Deletes saved track details. Music Mode rebuilds the index next time it opens.'**
  String get musicIndexClearConfirmMessage;

  /// No description provided for @musicIndexClearedMessage.
  ///
  /// In en, this message translates to:
  /// **'Music index cleared.'**
  String get musicIndexClearedMessage;

  /// No description provided for @clearSavedIndexButton.
  ///
  /// In en, this message translates to:
  /// **'Clear index'**
  String get clearSavedIndexButton;

  /// No description provided for @appIndexClearedUnlockMessage.
  ///
  /// In en, this message translates to:
  /// **'App-storage copy cleared. Open the vault with write access to clear its in-vault index copy.'**
  String get appIndexClearedUnlockMessage;

  /// No description provided for @savedIndexClearFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'Could not clear all saved index data.'**
  String get savedIndexClearFailedMessage;

  /// No description provided for @libraryStorageReadOnly.
  ///
  /// In en, this message translates to:
  /// **'Vault is read-only; the music index is not saved.'**
  String get libraryStorageReadOnly;

  /// No description provided for @clearLocalStorageThumbnailCacheMessage.
  ///
  /// In en, this message translates to:
  /// **'Deletes cached thumbnails for Local Storage. They\'re regenerated as you browse media.'**
  String get clearLocalStorageThumbnailCacheMessage;

  /// Format name identified while probing the selected container.
  ///
  /// In en, this message translates to:
  /// **'Detected: {format}'**
  String vcToolsDetectedFormat(String format);

  /// Shown when the selected file appears to be an unencrypted disk image.
  ///
  /// In en, this message translates to:
  /// **'Looks unencrypted; this tool needs an encrypted container'**
  String get vcToolsUnencryptedDetected;

  /// Shown when the selected encrypted file format cannot be identified and VeraCrypt is assumed.
  ///
  /// In en, this message translates to:
  /// **'Not detected automatically; assuming VeraCrypt'**
  String get vcToolsAssumingVeraCrypt;

  /// Format picker subtitle after the user selects a format manually.
  ///
  /// In en, this message translates to:
  /// **'Set manually'**
  String get vcToolsManualFormat;

  /// Error shown when the requested container size exceeds the device free space.
  ///
  /// In en, this message translates to:
  /// **'Not enough free space on the device for this size.'**
  String get vcToolsExpandInsufficientSpaceForSize;

  /// Live preview of the resulting container size.
  ///
  /// In en, this message translates to:
  /// **'New size: {size}'**
  String vcToolsNewSizePreview(String size);

  /// Live preview of resulting container size and the amount being added.
  ///
  /// In en, this message translates to:
  /// **'New size: {size} (+{added})'**
  String vcToolsNewSizePreviewWithAdded(String size, String added);

  /// Size label for BitLocker disk image/container files.
  ///
  /// In en, this message translates to:
  /// **'File size'**
  String get vcToolsFileSize;

  /// Size label for the selected encrypted volume before expansion.
  ///
  /// In en, this message translates to:
  /// **'Current size'**
  String get vcToolsCurrentSize;

  /// Shows free storage space on the device containing the selected file.
  ///
  /// In en, this message translates to:
  /// **'Free on device: {size}'**
  String vcToolsFreeOnDevice(String size);

  /// Switch label to enter the final total size instead of an amount to add.
  ///
  /// In en, this message translates to:
  /// **'Set exact total size instead'**
  String get vcToolsSetExactTotalInstead;

  /// Guidance for entering a BitLocker disk image size.
  ///
  /// In en, this message translates to:
  /// **'For a disk image (VHD/VHDX), enter the new total virtual disk size, not the file size.'**
  String get vcToolsBitLockerDiskImageSizeHint;

  /// Input label for the target total size after expansion.
  ///
  /// In en, this message translates to:
  /// **'New total size'**
  String get vcToolsNewTotalSize;

  /// Input label for the amount of space to add to a volume.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get vcToolsAddSize;

  /// Quick action for adding a preset amount of space.
  ///
  /// In en, this message translates to:
  /// **'+{amount} GiB'**
  String vcToolsQuickAddGiB(String amount);

  /// Quick action to double the current volume size.
  ///
  /// In en, this message translates to:
  /// **'Double'**
  String get vcToolsDoubleSize;

  /// Validation message when the requested total size does not exceed the current size.
  ///
  /// In en, this message translates to:
  /// **'The new size must be larger than the current size.'**
  String get vcToolsSizeMustExceedCurrent;

  /// Shown under the size preview when the requested expansion exceeds device free space.
  ///
  /// In en, this message translates to:
  /// **'Not enough free space on the device.'**
  String get vcToolsInsufficientFreeSpace;

  /// Section heading for selecting a container file.
  ///
  /// In en, this message translates to:
  /// **'Container'**
  String get vcToolsContainerSectionHeader;

  /// Section heading for the selected volume credentials.
  ///
  /// In en, this message translates to:
  /// **'Credentials'**
  String get vcToolsCredentialsSectionHeader;

  /// Section heading for container expansion settings.
  ///
  /// In en, this message translates to:
  /// **'Volume options'**
  String get vcToolsVolumeOptionsSectionHeader;

  /// Format picker subtitle while the selected file format is being identified.
  ///
  /// In en, this message translates to:
  /// **'Detecting…'**
  String get vcToolsDetectingFormat;

  /// Settings page title and vault settings entry for thumbnail and index preferences.
  ///
  /// In en, this message translates to:
  /// **'Indexes & thumbnails'**
  String get indexesAndThumbnailsTitle;

  /// Title of the confirmation dialog for resetting file manager settings
  ///
  /// In en, this message translates to:
  /// **'Reset file manager settings?'**
  String get resetFileManagerSettingsTitle;

  /// Body of the confirmation dialog for resetting file manager settings
  ///
  /// In en, this message translates to:
  /// **'Resets every option on this screen to its default, including tabs, layout, toolbar, grid, thumbnail, viewer and skin settings. Files, bookmarks and per-folder choices are unchanged.'**
  String get resetFileManagerSettingsMessage;

  /// Desktop: text over the file browser while files are dragged in from the operating system's file manager and held over it
  ///
  /// In en, this message translates to:
  /// **'Drop to import into this folder'**
  String get dropImportOverlayLabel;

  /// Desktop: shown after files from the operating system were dropped on the file browser and some of them were left out (no longer there, not a file or folder, or the vault itself)
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 dropped item can’t be imported} other{{count} dropped items can’t be imported}}'**
  String dropImportSkippedItems(num count);

  /// Desktop: text over the vault dashboard while a container file or vault folder is dragged in from the operating system's file manager
  ///
  /// In en, this message translates to:
  /// **'Drop a container or vault folder to add it'**
  String get dropVaultOverlayLabel;

  /// Desktop: shown in the add-a-vault sheet when the dropped items are not one vault folder or a set of container files (several folders, or files and a folder together)
  ///
  /// In en, this message translates to:
  /// **'Drop container files, or a single vault folder.'**
  String get dropVaultUnsupported;

  /// Hint in the breadcrumb bar's editable path field
  ///
  /// In en, this message translates to:
  /// **'Type a path'**
  String get pathFieldHint;

  /// Accessibility label for tapping the breadcrumb bar to type a path
  ///
  /// In en, this message translates to:
  /// **'Edit path'**
  String get editPathTooltip;

  /// Tooltip of the button that goes to the path typed in the breadcrumb bar
  ///
  /// In en, this message translates to:
  /// **'Go'**
  String get goToPathTooltip;

  /// Shown when a path typed in the breadcrumb bar leads outside the storage being browsed (another drive, above the root)
  ///
  /// In en, this message translates to:
  /// **'That path is outside this storage'**
  String get pathOutsideStorage;

  /// Shown when a path typed in the breadcrumb bar does not exist; {path} is what was typed
  ///
  /// In en, this message translates to:
  /// **'Path not found: {path}'**
  String pathNotFound(String path);

  /// Desktop: menu entry that opens a folder, a tab's location or a vault in a new window of its own
  ///
  /// In en, this message translates to:
  /// **'Open in new window'**
  String get browserTabOpenInNewWindow;

  /// Heading above the choice of where a new vault is kept (a location the user picks, or the app's private storage)
  ///
  /// In en, this message translates to:
  /// **'Storage location'**
  String get storageLocationLabel;

  /// Option: keep the new vault at a location the user chooses
  ///
  /// In en, this message translates to:
  /// **'Choose location'**
  String get storageLocationPicked;

  /// Name of the app's private storage; also shown as a marker on vaults kept there
  ///
  /// In en, this message translates to:
  /// **'App storage'**
  String get storageLocationAppStorage;

  /// Note shown when creating a vault in app storage: only this app can see it, and it is deleted with the app or its data
  ///
  /// In en, this message translates to:
  /// **'Kept in the app\'s private storage, where only this app can reach it. Uninstalling the app or clearing its data deletes it, so back up anything important.'**
  String get appStorageCreateNote;

  /// Text field label for the name of a new vault kept in app storage
  ///
  /// In en, this message translates to:
  /// **'Vault name'**
  String get vaultNameLabel;

  /// Error shown when the vault name field is empty
  ///
  /// In en, this message translates to:
  /// **'Vault name is required'**
  String get vaultNameRequired;

  /// Vault settings row title: move this vault into the app's private storage
  ///
  /// In en, this message translates to:
  /// **'Move to app storage'**
  String get moveToAppStorageTile;

  /// Vault settings row subtitle for moving a vault into app storage
  ///
  /// In en, this message translates to:
  /// **'Keep this vault inside the app\'s private storage'**
  String get moveToAppStorageSubtitle;

  /// Vault settings row title: move this vault out of the app's private storage
  ///
  /// In en, this message translates to:
  /// **'Move out of app storage'**
  String get moveOutOfAppStorageTile;

  /// Vault settings row subtitle for moving a vault out of app storage
  ///
  /// In en, this message translates to:
  /// **'Save this vault to a location you choose'**
  String get moveOutOfAppStorageSubtitle;

  /// Shown when the user tries to move a vault while the settings screen has unsaved changes
  ///
  /// In en, this message translates to:
  /// **'Save or discard your changes before moving the vault.'**
  String get relocateSaveChangesFirst;

  /// Title of the confirmation dialog for moving a vault into app storage
  ///
  /// In en, this message translates to:
  /// **'Move to app storage?'**
  String get relocateToAppStorageTitle;

  /// Body of the confirmation dialog for moving a vault into app storage; explains the copy is verified first
  ///
  /// In en, this message translates to:
  /// **'The vault is copied into the app\'s private storage and verified byte for byte first. Your saved password and settings move with it.'**
  String get relocateToAppStorageBody;

  /// Title of the confirmation dialog for moving a vault out of app storage
  ///
  /// In en, this message translates to:
  /// **'Move out of app storage?'**
  String get relocateFromAppStorageTitle;

  /// Body of the confirmation dialog for moving a vault out of app storage; explains the user picks the destination
  ///
  /// In en, this message translates to:
  /// **'You choose where to save the vault. It\'s copied there and verified byte for byte first. Your saved password and settings move with it.'**
  String get relocateFromAppStorageBody;

  /// Warning that vaults in app storage are deleted by uninstalling, clearing app data, or the emergency wipe
  ///
  /// In en, this message translates to:
  /// **'Vaults in app storage are deleted if you uninstall the app, clear its data or run the emergency wipe. Back up anything important.'**
  String get appStorageRiskNote;

  /// Checkbox label: delete the original vault once the copy has been verified
  ///
  /// In en, this message translates to:
  /// **'Delete the original once the copy is verified'**
  String get relocateDeleteOriginal;

  /// Progress dialog text while the vault is being copied and verified
  ///
  /// In en, this message translates to:
  /// **'Copying and checking the vault…'**
  String get relocatePhaseCopying;

  /// Progress dialog text while the app switches the vault over to its new location
  ///
  /// In en, this message translates to:
  /// **'Switching to the new location…'**
  String get relocatePhaseSwitching;

  /// Progress dialog text while the original is being deleted and cleanup is done
  ///
  /// In en, this message translates to:
  /// **'Finishing up…'**
  String get relocatePhaseFinishing;

  /// Snackbar/dialog title after a vault was moved into app storage
  ///
  /// In en, this message translates to:
  /// **'Vault moved to app storage.'**
  String get relocatedToAppStorage;

  /// Snackbar/dialog title after a vault was moved out of app storage
  ///
  /// In en, this message translates to:
  /// **'Vault moved out of app storage.'**
  String get relocatedFromAppStorage;

  /// Note after a move: biometric unlock could not be carried over and the password is needed again
  ///
  /// In en, this message translates to:
  /// **'Biometric unlock couldn\'t be carried over. Unlock with the password and set up biometrics again.'**
  String get relocateNoteBiometricsDropped;

  /// Note after a move: automation access was reset and must be turned on again
  ///
  /// In en, this message translates to:
  /// **'Automation access was reset for this vault. Turn it on again in its automation settings.'**
  String get relocateNoteAutomationReset;

  /// Note after a move: the original could not be deleted and is still at its old location
  ///
  /// In en, this message translates to:
  /// **'The original could not be deleted and is still at its old location. You can delete it yourself.'**
  String get relocateNoteOriginalLeftBehind;

  /// Error: the vault must be locked before it can be moved
  ///
  /// In en, this message translates to:
  /// **'Lock the vault before moving it.'**
  String get relocateErrorUnlocked;

  /// Error: this kind of vault (USB drive or composite) cannot be moved
  ///
  /// In en, this message translates to:
  /// **'This kind of vault cannot be moved.'**
  String get relocateErrorUnsupported;

  /// Error: split containers cannot be moved until their parts are joined
  ///
  /// In en, this message translates to:
  /// **'Split containers cannot be moved. Join the parts first.'**
  String get relocateErrorSplit;

  /// Error: the folder does not contain a vault configuration file
  ///
  /// In en, this message translates to:
  /// **'This folder does not contain a vault\'s configuration file.'**
  String get relocateErrorNotVaultFolder;

  /// Error: the copy did not match the original and was discarded
  ///
  /// In en, this message translates to:
  /// **'The copy didn\'t match the original and was discarded. Nothing changed.'**
  String get relocateErrorVerifyFailed;

  /// Error: the copy was made but the app could not switch to it, so it was removed
  ///
  /// In en, this message translates to:
  /// **'The copy was made but the app couldn\'t switch to it, so it was removed. Nothing changed.'**
  String get relocateErrorSwitchFailed;

  /// Generic error for a failed vault move; details is the technical reason and may be empty
  ///
  /// In en, this message translates to:
  /// **'Could not move the vault. {details}'**
  String relocateErrorGeneric(String details);

  /// Title of the dialog confirming deletion of a vault stored in app storage
  ///
  /// In en, this message translates to:
  /// **'Delete this vault?'**
  String get deleteAppStorageVaultTitle;

  /// Body of the dialog confirming deletion of a vault stored in app storage; name is the vault's name
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" is stored inside the app, so removing it deletes it permanently. No other copy exists unless you made a backup.'**
  String deleteAppStorageVaultBody(String name);

  /// Dialog button: move the vault out of app storage instead of deleting it
  ///
  /// In en, this message translates to:
  /// **'Move out instead'**
  String get deleteAppStorageVaultMoveOut;

  /// Error shown when a vault in app storage could not be deleted
  ///
  /// In en, this message translates to:
  /// **'The vault could not be deleted.'**
  String get deleteAppStorageVaultFailed;

  /// Option in Edit date & time to set each file's modified date from the date taken stored inside the file
  ///
  /// In en, this message translates to:
  /// **'Modified from date taken'**
  String get dateModeToModified;

  /// Explains the 'Modified from date taken' option: only the modified date changes, files without a date taken are skipped, file contents are untouched
  ///
  /// In en, this message translates to:
  /// **'Sets each file\'s modified date to its date taken. Files without one are skipped. The files themselves aren\'t changed.'**
  String get dateToModifiedNote;

  /// Column header of the Vaults details table: free space of an unlocked vault
  ///
  /// In en, this message translates to:
  /// **'Free space'**
  String get dashboardColumnFree;

  /// Column header of the Vaults details table: usage bar and percentage of space used
  ///
  /// In en, this message translates to:
  /// **'Used'**
  String get dashboardColumnUsage;

  /// Label of the setting that decides what opening a new tab does
  ///
  /// In en, this message translates to:
  /// **'When opening a new tab'**
  String get newTabBehaviorLabel;

  /// New tab behavior: open a copy of the current tab
  ///
  /// In en, this message translates to:
  /// **'Duplicate the current tab'**
  String get newTabBehaviorDuplicate;

  /// Description of the duplicate option of the new tab setting
  ///
  /// In en, this message translates to:
  /// **'Opens a copy of the tab in front, in the same place.'**
  String get newTabBehaviorDuplicateDesc;

  /// New tab behavior: ask where the new tab should open
  ///
  /// In en, this message translates to:
  /// **'Ask where to open'**
  String get newTabBehaviorPrompt;

  /// Description of the ask option of the new tab setting
  ///
  /// In en, this message translates to:
  /// **'Shows a list of available places to choose from.'**
  String get newTabBehaviorPromptDesc;

  /// New tab behavior: always open one chosen storage
  ///
  /// In en, this message translates to:
  /// **'Open a specific location'**
  String get newTabBehaviorSpecificStorage;

  /// Description of the specific storage option of the new tab setting
  ///
  /// In en, this message translates to:
  /// **'Always opens the location chosen below. If it can\'t be opened, you\'re asked instead.'**
  String get newTabBehaviorSpecificStorageDesc;

  /// Label of the picker that chooses the storage new tabs open
  ///
  /// In en, this message translates to:
  /// **'Location for new tabs'**
  String get newTabStorageLabel;

  /// Shown in the new tab storage picker when the chosen storage no longer exists
  ///
  /// In en, this message translates to:
  /// **'Location not available'**
  String get newTabStorageUnavailable;

  /// Snackbar shown after unlocking a container when read-write was requested but the storage provider only granted read access, so the container was mounted read-only
  ///
  /// In en, this message translates to:
  /// **'Opened read-only because Android only granted read access to this file.'**
  String get containerOpenedReadOnlyNoWriteAccess;

  /// Desktop add-vault option title: unlock an encrypted disk or partition picked from the drives of this computer
  ///
  /// In en, this message translates to:
  /// **'Mount drive'**
  String get mountDriveTitle;

  /// Desktop add-vault option subtitle under "Mount drive"
  ///
  /// In en, this message translates to:
  /// **'Unlock a BitLocker, VeraCrypt or LUKS disk or partition'**
  String get mountDriveSubtitle;

  /// Desktop AppBar title of the sheet that unlocks an encrypted disk or partition
  ///
  /// In en, this message translates to:
  /// **'Unlock Drive'**
  String get unlockDriveTitle;

  /// Desktop AppBar title when reconnecting a previously saved drive
  ///
  /// In en, this message translates to:
  /// **'Reconnect \"{label}\"'**
  String reconnectDriveTitle(String label);

  /// Desktop empty state of the drive list: the operating system lists no disk
  ///
  /// In en, this message translates to:
  /// **'No drives found'**
  String get noDrivesDetectedTitle;

  /// Desktop note under the drive list when at least one disk cannot be opened by this app
  ///
  /// In en, this message translates to:
  /// **'Some drives are listed but can\'t be opened. Reading a disk directly needs root or the \"disk\" group on Linux, or administrator rights on Windows.'**
  String get drivesNeedAccessNote;

  /// Tag on a drive in the desktop drive list: a file system on it is mounted by the operating system
  ///
  /// In en, this message translates to:
  /// **'Mounted by the system'**
  String get driveInUseLabel;

  /// Tag on the drive in the desktop drive list that carries the running operating system
  ///
  /// In en, this message translates to:
  /// **'System drive'**
  String get driveSystemLabel;

  /// Progress of a file operation in its own window, and that window's title. Example: "4% complete".
  ///
  /// In en, this message translates to:
  /// **'{percent}% complete'**
  String fileOpWinPercentComplete(int percent);

  /// Summary line of the file operation window for a copy or move. verb is the in-progress verb (Copying, Moving), items is a count of items (1 item), source and destination are the names of the places. Example: "Copying 1 item from Documents to Backup".
  ///
  /// In en, this message translates to:
  /// **'{verb} {items} from {source} to {destination}'**
  String fileOpWinFromTo(
    String verb,
    String items,
    String source,
    String destination,
  );

  /// Summary line of the file operation window for an operation that has a source only (delete, export, extract). Example: "Deleting 3 items from Documents".
  ///
  /// In en, this message translates to:
  /// **'{verb} {items} from {source}'**
  String fileOpWinFrom(String verb, String items, String source);

  /// Summary line of the file operation window for an operation that has a destination only (import). Example: "Importing 3 items to Documents".
  ///
  /// In en, this message translates to:
  /// **'{verb} {items} to {destination}'**
  String fileOpWinTo(String verb, String items, String destination);

  /// Current transfer speed in the file operation window. speed is a size such as "37.9 MB". Example: "Speed: 37.9 MB/s".
  ///
  /// In en, this message translates to:
  /// **'Speed: {speed}/s'**
  String fileOpWinSpeed(String speed);

  /// Estimated time left in the file operation window. time is a duration such as "2m 15s". Example: "Time remaining: 2m 15s".
  ///
  /// In en, this message translates to:
  /// **'Time remaining: {time}'**
  String fileOpWinTimeRemaining(String time);

  /// Items left in the file operation window, with the size still to go. Example: "Items remaining: 1 (1.93 GB)".
  ///
  /// In en, this message translates to:
  /// **'Items remaining: {count} ({size})'**
  String fileOpWinItemsRemaining(int count, String size);

  /// Items left in the file operation window when the total size is not known. Example: "Items remaining: 3".
  ///
  /// In en, this message translates to:
  /// **'Items remaining: {count}'**
  String fileOpWinItemsRemainingNoSize(int count);

  /// Title of the sheet (and of the Settings row that opens it) where the side menu blocks are put in the order the user wants
  ///
  /// In en, this message translates to:
  /// **'Arrange side menu'**
  String get drawerArrangeTitle;

  /// Button in the Arrange side menu sheet that puts the side menu blocks back in their original order
  ///
  /// In en, this message translates to:
  /// **'Restore default order'**
  String get drawerArrangeRestore;

  /// Subtitle of the Settings row that opens the Arrange side menu sheet
  ///
  /// In en, this message translates to:
  /// **'Choose the order of vaults, bookmarks, storage and categories'**
  String get drawerArrangeSettingsSubtitle;

  /// Label of the floating recording bar while a video recording carries on in the background
  ///
  /// In en, this message translates to:
  /// **'Recording video'**
  String get backgroundRecordingVideoLabel;

  /// Label of the floating recording bar while an audio recording carries on in the background
  ///
  /// In en, this message translates to:
  /// **'Recording audio'**
  String get backgroundRecordingAudioLabel;

  /// Tooltip of the button that sends a running recording to the background so the rest of the app can be used
  ///
  /// In en, this message translates to:
  /// **'Keep recording in the background'**
  String get backgroundRecordingMinimizeTooltip;

  /// Screen reader label of the floating recording bar: tapping it returns to the recorder
  ///
  /// In en, this message translates to:
  /// **'Back to the recorder'**
  String get backgroundRecordingReturnLabel;

  /// Shown when a new recording is started while another one is still running in the background
  ///
  /// In en, this message translates to:
  /// **'A recording is already in progress. Stop it before starting another.'**
  String get backgroundRecordingBusyMessage;

  /// Name of the Home page: the screen the app opens on, listing vaults, storage and categories. Shown as the side menu entry, the tab title, the new-tab choice and the file manager window title.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get homeTitle;

  /// Title for the sheet and setting that controls which sections appear on the Home page and their order
  ///
  /// In en, this message translates to:
  /// **'Customize Home'**
  String get homeArrangeTitle;

  /// Subtitle for the Customize Home entry in Appearance settings
  ///
  /// In en, this message translates to:
  /// **'Show, hide, and reorder Home page sections'**
  String get homeArrangeSettingsSubtitle;

  /// Action in the Home customization sheet to restore default section visibility and order
  ///
  /// In en, this message translates to:
  /// **'Restore defaults'**
  String get homeArrangeRestore;

  /// Title shown on the Home page when all sections are hidden
  ///
  /// In en, this message translates to:
  /// **'Nothing shown on Home'**
  String get homeAllSectionsHiddenTitle;

  /// Message shown on the Home page when all sections are hidden
  ///
  /// In en, this message translates to:
  /// **'All sections are hidden. Customize Home here or long-press Home in the side menu.'**
  String get homeAllSectionsHiddenMessage;

  /// Message shown when only the Bookmarks section is enabled on Home and there are no bookmarks
  ///
  /// In en, this message translates to:
  /// **'No bookmarks yet'**
  String get homeBookmarksEmptyMessage;

  /// Error shown in the PDF viewer when the sandboxed PDF viewer fails on a document (the app never retries with a weaker renderer)
  ///
  /// In en, this message translates to:
  /// **'Failed to load PDF in secure sandbox. Document cannot be displayed.'**
  String get pdfViewerSecureSandboxFailed;

  /// Error shown in the legacy PDF viewer when its isolated renderer process crashes or hangs while processing a document
  ///
  /// In en, this message translates to:
  /// **'The PDF renderer stopped unexpectedly while processing this document. The document was closed to protect your vault.'**
  String get pdfViewerRendererCrashed;

  /// Heading of the sheet shown after a Quick Capture, offering where to save it
  ///
  /// In en, this message translates to:
  /// **'Where should this be saved?'**
  String get quickCaptureSaveTargetTitle;

  /// Save-target option: save into a vault (the existing flow, needs unlocking)
  ///
  /// In en, this message translates to:
  /// **'Vault'**
  String get quickCaptureSaveTargetVaultTitle;

  /// Subtitle of the vault save-target option
  ///
  /// In en, this message translates to:
  /// **'Unlock a vault and save into it.'**
  String get quickCaptureSaveTargetVaultSubtitle;

  /// Save-target option: keep the capture encrypted in the app's private storage
  ///
  /// In en, this message translates to:
  /// **'App storage'**
  String get quickCaptureSaveTargetAppStorageTitle;

  /// Subtitle of the app-storage save-target option; explains it needs no unlock and stays encrypted
  ///
  /// In en, this message translates to:
  /// **'No unlock needed. Stays encrypted inside the app until you move it to a vault.'**
  String get quickCaptureSaveTargetAppStorageSubtitle;

  /// Save-target option and settings row: a folder on the device (plain files)
  ///
  /// In en, this message translates to:
  /// **'Device folder'**
  String get quickCaptureSaveTargetDeviceTitle;

  /// Subtitle of the device-folder save-target option; warns the file is not encrypted. {folder} is the folder's display name
  ///
  /// In en, this message translates to:
  /// **'Saved as a normal, unencrypted file in {folder}. Other apps and anyone holding the phone can see it.'**
  String quickCaptureSaveTargetDeviceSubtitle(String folder);

  /// Shown when the chosen device folder was deleted or its access was revoked
  ///
  /// In en, this message translates to:
  /// **'The chosen folder can\'t be used any more. Choose it again in Quick Capture settings.'**
  String get quickCaptureSaveTargetDeviceUnusable;

  /// Toast after a Quick Capture was saved to the encrypted app-storage inbox
  ///
  /// In en, this message translates to:
  /// **'Saved to app storage. Move it to a vault when you have time.'**
  String get quickCaptureSavedToAppStorageToast;

  /// Toast after a Quick Capture was saved to the device folder. {folder} is the folder's display name
  ///
  /// In en, this message translates to:
  /// **'Saved to {folder}'**
  String quickCaptureSavedToDeviceToast(String folder);

  /// Section header in Quick Capture settings for the save targets that need no vault unlock
  ///
  /// In en, this message translates to:
  /// **'Save without unlocking'**
  String get quickCaptureSaveWithoutUnlockSection;

  /// Switch title: offer the encrypted app-storage option when saving a Quick Capture
  ///
  /// In en, this message translates to:
  /// **'Offer app storage'**
  String get quickCaptureInboxToggleTitle;

  /// Switch subtitle for the app-storage option
  ///
  /// In en, this message translates to:
  /// **'Keep captures encrypted inside the app until you have time to move them to a vault.'**
  String get quickCaptureInboxToggleSubtitle;

  /// Switch title: offer the plain device-folder option when saving a Quick Capture
  ///
  /// In en, this message translates to:
  /// **'Offer a device folder'**
  String get quickCaptureDeviceToggleTitle;

  /// Switch subtitle for the device-folder option; warns the files are not encrypted
  ///
  /// In en, this message translates to:
  /// **'Saves unencrypted files that other apps can see. Only for captures you are fine leaving unprotected.'**
  String get quickCaptureDeviceToggleSubtitle;

  /// Settings row subtitle when no device folder has been picked yet
  ///
  /// In en, this message translates to:
  /// **'No folder chosen'**
  String get quickCaptureDeviceFolderNotChosen;

  /// Settings row subtitle when the picked device folder can no longer be written to
  ///
  /// In en, this message translates to:
  /// **'Unavailable. Choose the folder again.'**
  String get quickCaptureDeviceFolderUnusable;

  /// Settings row title and screen title for Quick Captures saved to app storage that wait to be moved into a vault
  ///
  /// In en, this message translates to:
  /// **'Waiting captures'**
  String get quickCaptureInboxEntryTitle;

  /// Settings row subtitle when no capture is waiting in the inbox
  ///
  /// In en, this message translates to:
  /// **'Nothing is waiting'**
  String get quickCaptureInboxEntryEmpty;

  /// Settings row subtitle with the number of captures waiting in the inbox. {count} is a number
  ///
  /// In en, this message translates to:
  /// **'Waiting to move to a vault: {count}'**
  String quickCaptureInboxEntryCount(int count);

  /// Explanation at the top of the waiting-captures screen
  ///
  /// In en, this message translates to:
  /// **'These were saved without unlocking a vault. They stay encrypted inside the app until you move them to a vault.'**
  String get captureInboxIntro;

  /// Empty state of the waiting-captures screen
  ///
  /// In en, this message translates to:
  /// **'No captures are waiting.'**
  String get captureInboxEmpty;

  /// Button on the waiting-captures screen: move every waiting capture into a vault
  ///
  /// In en, this message translates to:
  /// **'Move all to a vault'**
  String get captureInboxMoveAll;

  /// Menu action on one waiting capture: move it into a vault
  ///
  /// In en, this message translates to:
  /// **'Move to a vault'**
  String get captureInboxMoveOne;

  /// Title of a waiting capture that is a photo
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get captureInboxPhoto;

  /// Title of a waiting capture whose key is gone
  ///
  /// In en, this message translates to:
  /// **'Can\'t be opened'**
  String get captureInboxUnreadableTitle;

  /// Explains that a waiting capture whose key is gone can only be deleted
  ///
  /// In en, this message translates to:
  /// **'Its key is gone, so it can only be deleted.'**
  String get captureInboxUnreadableHint;

  /// Confirmation dialog title for deleting one waiting capture
  ///
  /// In en, this message translates to:
  /// **'Delete this capture?'**
  String get captureInboxDeleteTitle;

  /// Confirmation dialog text for deleting one waiting capture
  ///
  /// In en, this message translates to:
  /// **'It will be wiped permanently. This can\'t be undone.'**
  String get captureInboxDeleteBody;

  /// Toast after waiting captures were moved into a vault. {vault} is the vault's display name
  ///
  /// In en, this message translates to:
  /// **'Moved to {vault}'**
  String captureInboxMovedToast(String vault);

  /// Error shown when some waiting captures could not be moved; those that failed are kept
  ///
  /// In en, this message translates to:
  /// **'Could not move every capture. The ones left are still here.'**
  String get captureInboxMoveFailed;

  /// Setting title: whether gallery thumbnails of GIFs (and optionally videos) play on their own
  ///
  /// In en, this message translates to:
  /// **'Animated thumbnails'**
  String get animatedThumbnailsLabel;

  /// Animated thumbnails choice: thumbnails stay still images
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get animatedThumbnailsOffOption;

  /// Animated thumbnails choice: GIF thumbnails play on their own
  ///
  /// In en, this message translates to:
  /// **'GIFs'**
  String get animatedThumbnailsGifsOption;

  /// Animated thumbnails choice: GIF thumbnails play and one video thumbnail at a time plays a muted preview of the clip
  ///
  /// In en, this message translates to:
  /// **'GIFs and videos'**
  String get animatedThumbnailsGifsAndVideosOption;

  /// Settings row title and dialog title: what the Save button of a Quick Capture does without asking
  ///
  /// In en, this message translates to:
  /// **'When saving'**
  String get quickCaptureDefaultTargetTitle;

  /// Option: show the save-target sheet every time
  ///
  /// In en, this message translates to:
  /// **'Ask each time'**
  String get quickCaptureDefaultTargetAskTitle;

  /// Option: reuse the save target picked the last time
  ///
  /// In en, this message translates to:
  /// **'Same as last time'**
  String get quickCaptureDefaultTargetLastTitle;

  /// Hint under the default save-target setting; the button is the check-mark confirm button in the review screen
  ///
  /// In en, this message translates to:
  /// **'Press and hold the ✓ button to choose a different place for just one capture.'**
  String get quickCaptureDefaultTargetHint;

  /// Switch title: seal every photo and finished video into app storage right after capture, skipping the review
  ///
  /// In en, this message translates to:
  /// **'Save to app storage right after each shot'**
  String get quickCaptureStashToggleTitle;

  /// Switch subtitle explaining capture-and-stash, undo, and that it needs app storage enabled
  ///
  /// In en, this message translates to:
  /// **'No review and no questions: each photo or finished video is sealed into app storage at once, so you can keep shooting. Needs app storage turned on.'**
  String get quickCaptureStashToggleSubtitle;

  /// Short confirmation after a capture was stashed in app storage right after the shot; shown with an Undo action
  ///
  /// In en, this message translates to:
  /// **'Saved to app storage'**
  String get quickCaptureStashSavedToast;

  /// Context menu action to open a file in the Hash Verifier tool
  ///
  /// In en, this message translates to:
  /// **'Verify Hash'**
  String get actionVerifyHash;

  /// Context menu action to inspect a directory in the Storage Analyzer tool
  ///
  /// In en, this message translates to:
  /// **'Analyze Directory'**
  String get actionAnalyzeDirectory;

  /// Error shown when a copy or move stopped because the destination ran out of space; copied files are kept and the transfer can be resumed
  ///
  /// In en, this message translates to:
  /// **'Disk full — the files already copied were kept. Free up space, then resume.'**
  String get fileOpDiskFullKept;

  /// Error shown when several writes in a row failed although the destination still has free space
  ///
  /// In en, this message translates to:
  /// **'The destination keeps rejecting writes, so the transfer was stopped. Files already copied were kept.'**
  String get fileOpDestinationFailing;

  /// Title of a transfer that stopped before every file was copied; name is the item or item count
  ///
  /// In en, this message translates to:
  /// **'{name} — not finished'**
  String fileOpUnfinishedName(String name);

  /// Progress summary of a transfer that did not finish
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} files done'**
  String fileOpFilesDoneOfTotal(int done, int total);

  /// Why a transfer stopped: the person locked a vault it was using
  ///
  /// In en, this message translates to:
  /// **'Paused when the vault was locked'**
  String get transferStopLock;

  /// Why a transfer stopped: the app was closed or stopped while it was running
  ///
  /// In en, this message translates to:
  /// **'Interrupted when the app was closed'**
  String get transferStopProcessEnded;

  /// Button that continues an interrupted transfer; files already copied are not copied again
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get transferResumeButton;

  /// Button that tries the files that failed in a transfer again, from the beginning of each file
  ///
  /// In en, this message translates to:
  /// **'Retry failed files'**
  String get transferRetryFailedButton;

  /// Hint shown instead of the resume button while a vault the transfer needs is locked
  ///
  /// In en, this message translates to:
  /// **'Unlock {name} to resume'**
  String transferUnlockToResume(String name);

  /// Shown in place of the file list of an interrupted transfer while its vault is locked, so names do not show outside the vault
  ///
  /// In en, this message translates to:
  /// **'File names are hidden until {name} is unlocked'**
  String transferNamesHidden(String name);

  /// Counts of files per state in a copy or move
  ///
  /// In en, this message translates to:
  /// **'{done} done · {failed} failed · {pending} waiting'**
  String transferFilesSummary(int done, int failed, int pending);

  /// State of a file in a transfer: copied completely
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get transferFileDone;

  /// State of a file in a transfer: could not be copied
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get transferFileFailed;

  /// State of a file in a transfer: not copied yet
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get transferFilePending;

  /// State of a file in a transfer: being copied now
  ///
  /// In en, this message translates to:
  /// **'Copying'**
  String get transferFileRunning;

  /// Why a file failed to copy: the original no longer exists
  ///
  /// In en, this message translates to:
  /// **'Original not found'**
  String get transferReasonSourceMissing;

  /// Why a file failed to copy: the original cannot be read
  ///
  /// In en, this message translates to:
  /// **'Original could not be read'**
  String get transferReasonUnreadableSource;

  /// Why a file failed to copy: generic copy error
  ///
  /// In en, this message translates to:
  /// **'Could not copy'**
  String get transferReasonCopyFailed;

  /// Why a file failed to copy: writing at the destination failed
  ///
  /// In en, this message translates to:
  /// **'Could not write to the destination'**
  String get transferReasonDestinationWrite;

  /// Why a file failed to copy: the destination is full
  ///
  /// In en, this message translates to:
  /// **'Not enough space'**
  String get transferReasonDiskFull;

  /// Why a file failed to copy: the folder it belongs to could not be created at the destination
  ///
  /// In en, this message translates to:
  /// **'Its folder could not be created'**
  String get transferReasonParentFolder;

  /// Why a file failed to copy: unknown error
  ///
  /// In en, this message translates to:
  /// **'Unexpected error'**
  String get transferReasonUnexpected;

  /// Why a file failed to move
  ///
  /// In en, this message translates to:
  /// **'Could not move'**
  String get transferReasonMoveFailed;

  /// A file or folder was copied to the destination but the original could not be deleted after a move
  ///
  /// In en, this message translates to:
  /// **'Copied, but the original could not be removed'**
  String get transferOriginalNotRemoved;

  /// Reassurance shown on a move that did not finish: nothing was deleted from the source that has not been copied
  ///
  /// In en, this message translates to:
  /// **'Originals are kept until every file has been copied'**
  String get transferOriginalsKept;

  /// Shown next to a file whose copy was cut short: a partly written file may still be at the destination and is replaced when the transfer is resumed
  ///
  /// In en, this message translates to:
  /// **'Incomplete file at the destination, replaced when you resume'**
  String get transferFileIncomplete;

  /// Title of the confirmation shown before an unfinished transfer is removed from the list
  ///
  /// In en, this message translates to:
  /// **'Discard this transfer?'**
  String get transferDiscardTitle;

  /// Explains what discarding an unfinished copy or move does
  ///
  /// In en, this message translates to:
  /// **'Files already copied stay where they are. Nothing more will be copied or removed.'**
  String get transferDiscardBody;

  /// Explains what discarding an unfinished copy or move does when partly written files may remain at the destination
  ///
  /// In en, this message translates to:
  /// **'Files already copied stay where they are. Some files at the destination are incomplete and are not cleaned up once you discard this. Nothing more will be copied or removed.'**
  String get transferDiscardIncompleteBody;

  /// Button that confirms removing an unfinished transfer from the list
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get transferDiscardConfirm;

  /// Why a file was not copied: the original changed after the transfer was planned; retrying copies it as it is now
  ///
  /// In en, this message translates to:
  /// **'Original changed'**
  String get transferReasonSourceChanged;

  /// Why a file failed: the app no longer has permission to read or write the folder
  ///
  /// In en, this message translates to:
  /// **'Storage access needed'**
  String get transferReasonAccessDenied;

  /// Hint shown instead of the resume button while a storage the transfer needs (SD card, USB drive) is not available; name is the storage
  ///
  /// In en, this message translates to:
  /// **'{name} is not available'**
  String transferStorageUnavailable(String name);

  /// Settings switch: keep a record of unfinished copies and moves between plain device folders so they can be finished after the app restarts
  ///
  /// In en, this message translates to:
  /// **'Resume local copies after restart'**
  String get localTransferRecordsTitle;

  /// Explains the switch; the record is encrypted and holds no file contents
  ///
  /// In en, this message translates to:
  /// **'Keep an encrypted record of unfinished copies between device folders'**
  String get localTransferRecordsSubtitle;

  /// Switch title: Level 2 panic purge also destroys vaults kept in app storage
  ///
  /// In en, this message translates to:
  /// **'Level 2 also shreds app-storage vaults'**
  String get panicLevel2ShredAppVaultsTitle;

  /// Subtitle explaining the Level 2 app-storage shred switch
  ///
  /// In en, this message translates to:
  /// **'Off: the vault files stay on disk, forgotten by the app. On: they are zero-filled and deleted too. Level 3 always shreds them.'**
  String get panicLevel2ShredAppVaultsSubtitle;

  /// Add-vault option title for re-adding a vault kept in app storage by its password
  ///
  /// In en, this message translates to:
  /// **'Add vault from app storage'**
  String get mountAppStorageVaultTitle;

  /// Add-vault option subtitle for the app-storage password search
  ///
  /// In en, this message translates to:
  /// **'Find a vault in app storage by its password'**
  String get mountAppStorageVaultSubtitle;

  /// Title of the screen that re-adds a vault from app storage by password
  ///
  /// In en, this message translates to:
  /// **'App storage vault'**
  String get appStorageRecoverTitle;

  /// Explains the app-storage password search: every vault the password opens is re-added, otherwise nothing happens or is shown
  ///
  /// In en, this message translates to:
  /// **'Enter a password. Every vault in app storage that it opens is added back to your list. If none opens, nothing happens and nothing is shown.'**
  String get appStorageRecoverBody;

  /// Button that searches app storage with the typed password
  ///
  /// In en, this message translates to:
  /// **'Find and add vault'**
  String get appStorageRecoverAction;

  /// Snackbar shown after a password is submitted to the app-storage search; identical whatever app storage holds
  ///
  /// In en, this message translates to:
  /// **'Searching app storage…'**
  String get appStorageRecoverSearching;

  /// Desktop settings toggle title: lock the app as soon as the user locks the computer or it goes to sleep
  ///
  /// In en, this message translates to:
  /// **'Lock App When the Computer Locks'**
  String get lockAppOnSessionLockTitle;

  /// Desktop settings toggle subtitle: the lock screen appears as soon as the computer is locked or goes to sleep
  ///
  /// In en, this message translates to:
  /// **'Show the lock screen as soon as you lock your computer or it goes to sleep'**
  String get lockAppOnSessionLockSubtitle;

  /// Desktop subtitle of the 'Screen Lock Only' auto-lock option: locks only when the computer is locked or goes to sleep
  ///
  /// In en, this message translates to:
  /// **'Locks only when you lock your computer or it goes to sleep — not when the app is backgrounded'**
  String get screenLockOnlyAutoLockOptionSubtitleDesktop;

  /// Title of the confirmation shown before an unfinished delete is discarded
  ///
  /// In en, this message translates to:
  /// **'Discard this delete?'**
  String get transferDiscardDeleteTitle;

  /// Body of the confirmation shown before an unfinished delete is discarded
  ///
  /// In en, this message translates to:
  /// **'Items already deleted stay deleted. Nothing more will be deleted.'**
  String get transferDiscardDeleteBody;

  /// Desktop title of the switch that runs a sync rule every day at a set time while its vault is unlocked
  ///
  /// In en, this message translates to:
  /// **'Run daily while the vault is unlocked'**
  String get autoSyncScheduledTitleDesktop;

  /// Desktop subtitle of the daily scheduled sync switch: it only runs while the vault is unlocked and the app is open
  ///
  /// In en, this message translates to:
  /// **'Runs at the time below while this vault is unlocked and the app is open. If it is locked or the app is closed at that time, the run is skipped.'**
  String get autoSyncScheduledSubtitleDesktop;

  /// Desktop subtitle of the daily scheduled sync time row
  ///
  /// In en, this message translates to:
  /// **'Your computer\'s local time. The run starts within a minute of it.'**
  String get autoSyncScheduledTimeSubtitleDesktop;

  /// Title of the dialog shown when the destination folder of an unfinished export can no longer be opened
  ///
  /// In en, this message translates to:
  /// **'Pick the folder again'**
  String get transferPickFolderAgain;

  /// Body of that dialog; name is the folder that was lost
  ///
  /// In en, this message translates to:
  /// **'Access to {name} was lost. Choose the folder again to continue.'**
  String transferFolderAccessLost(String name);

  /// Shown when the folder picked again does not hold the files already copied, so the export is not resumed there
  ///
  /// In en, this message translates to:
  /// **'That is not the folder these files were copied to.'**
  String get transferFolderNotSame;

  /// Label of the auto-sync rule's include-filter text field
  ///
  /// In en, this message translates to:
  /// **'Only sync items matching'**
  String get autoSyncIncludeLabel;

  /// Helper text under the include-filter field of an auto-sync rule; same pattern syntax as the skip list
  ///
  /// In en, this message translates to:
  /// **'Leave empty to sync everything. One pattern per line: *.pdf picks those files anywhere; Photos picks everything inside folders with that name; Projects/2024 picks that path from the sync root. The skip list below still wins.'**
  String get autoSyncIncludeHelper;

  /// Switch title on a vault-to-folder auto-sync rule: move files out of the vault
  ///
  /// In en, this message translates to:
  /// **'Delete vault files after export'**
  String get autoSyncDeleteSourceAfterExportTitle;

  /// Switch subtitle for deleting vault files after they are exported to the folder
  ///
  /// In en, this message translates to:
  /// **'Vault-to-folder only. A vault file is deleted after the folder copy is committed and its SHA-256 matches. The folder copy is not encrypted.'**
  String get autoSyncDeleteSourceAfterExportSubtitle;

  /// Confirmation dialog title shown when enabling delete-after-export
  ///
  /// In en, this message translates to:
  /// **'Remove files from the vault?'**
  String get autoSyncDeleteAfterExportWarningTitle;

  /// Confirmation dialog message shown when enabling delete-after-export
  ///
  /// In en, this message translates to:
  /// **'With this on, every file this rule copies out of the vault is deleted from the vault once the copy in the folder is verified by SHA-256. The folder copy is then the only one left, and VaultExplorer does not encrypt it. Continue only if you want the vault copies removed.'**
  String get autoSyncDeleteAfterExportWarningMessage;

  /// Subtitle of the disabled Copy deletions switch while a delete-source-after-copy option is on
  ///
  /// In en, this message translates to:
  /// **'Not used while source files are deleted after copying.'**
  String get autoSyncDeleteUnavailableWhileMoving;

  /// Hint under an import that stopped before every file was imported: it cannot be resumed, the files are picked again
  ///
  /// In en, this message translates to:
  /// **'Pick the files again to import the rest.'**
  String get transferImportPickAgain;

  /// Why a file was left out of an import: its name cannot be used in the vault
  ///
  /// In en, this message translates to:
  /// **'Name not allowed here'**
  String get transferReasonInvalidName;

  /// Note under an archive that was being created when the app stopped: it cannot be continued, only run again
  ///
  /// In en, this message translates to:
  /// **'Starts again from the beginning. A partial archive may be left behind.'**
  String get transferArchiveRestart;

  /// Note under an extraction that was interrupted: it cannot be continued, only run again
  ///
  /// In en, this message translates to:
  /// **'Starts again from the beginning. Some files may already be extracted.'**
  String get transferExtractRestart;

  /// Button and dialog title: delete the archive an interrupted run may have left half-written
  ///
  /// In en, this message translates to:
  /// **'Remove partial archive'**
  String get transferArchiveRemovePartial;

  /// Body of that dialog
  ///
  /// In en, this message translates to:
  /// **'Delete this archive? It was being written when the app stopped and may be incomplete.'**
  String get transferArchiveRemoveConfirm;

  /// Desktop: shown when files from the operating system are dropped on a place that cannot receive them (an archive being browsed)
  ///
  /// In en, this message translates to:
  /// **'Files can’t be dropped here.'**
  String get dropImportCannotDropHere;

  /// Settings section header on the Appearance & Interface page for the pop-up messages (toasts) option
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get sectionMessages;

  /// Setting title and dialog title: which short pop-up messages (toasts) the app shows
  ///
  /// In en, this message translates to:
  /// **'Pop-up messages'**
  String get toastModeLabel;

  /// Pop-up messages option: show every message
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get toastModeAll;

  /// Description of the option that shows every pop-up message
  ///
  /// In en, this message translates to:
  /// **'Confirmations, warnings and errors'**
  String get toastModeAllDesc;

  /// Pop-up messages option: show only warnings and errors
  ///
  /// In en, this message translates to:
  /// **'Problems only'**
  String get toastModeProblems;

  /// Description of the option that shows only warnings and errors as pop-up messages
  ///
  /// In en, this message translates to:
  /// **'Warnings and errors'**
  String get toastModeProblemsDesc;

  /// Description of the option that hides every pop-up message, errors included
  ///
  /// In en, this message translates to:
  /// **'Nothing, not even errors'**
  String get toastModeOffDesc;

  /// Desktop settings row: where unlocked vaults are mounted as folders or drives
  ///
  /// In en, this message translates to:
  /// **'Mount location'**
  String get mountLocationTitle;

  /// Mount location choice: let the app pick
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get mountLocationAutomatic;

  /// Explains the automatic mount location on Windows
  ///
  /// In en, this message translates to:
  /// **'A free drive letter, from Z: downwards'**
  String get mountLocationAutomaticWindows;

  /// Explains the automatic mount location on Linux
  ///
  /// In en, this message translates to:
  /// **'A folder in the app\'s data directory'**
  String get mountLocationAutomaticLinux;

  /// Mount location choice and row title (Windows): mount vaults as a drive letter
  ///
  /// In en, this message translates to:
  /// **'Drive letter'**
  String get mountLocationDriveLetter;

  /// Explains how the chosen drive letter is used when several vaults are mounted
  ///
  /// In en, this message translates to:
  /// **'The first vault gets this letter; the next ones take the free letters after it'**
  String get mountLocationDriveLetterHint;

  /// Mount location choice: mount vaults as sub-folders of a folder the user picks
  ///
  /// In en, this message translates to:
  /// **'Folder'**
  String get mountLocationFolder;

  /// Explains the folder mount location
  ///
  /// In en, this message translates to:
  /// **'Each vault is mounted as its own sub-folder of the folder you choose'**
  String get mountLocationFolderHint;

  /// Settings row title: the folder vaults are mounted in; its subtitle is the folder path
  ///
  /// In en, this message translates to:
  /// **'Mount folder'**
  String get mountFolderTitle;

  /// Windows per-vault and unlock toggle to mount decrypted contents as a drive letter or folder
  ///
  /// In en, this message translates to:
  /// **'Expose as drive or folder'**
  String get desktopExposeVaultWindowsTitle;

  /// Linux per-vault and unlock toggle to mount decrypted contents as a FUSE folder
  ///
  /// In en, this message translates to:
  /// **'Expose as folder'**
  String get desktopExposeVaultLinuxTitle;

  /// Explains exposing a vault in the desktop operating system file manager
  ///
  /// In en, this message translates to:
  /// **'Make decrypted files available in the system file manager while unlocked'**
  String get desktopExposeVaultSubtitle;

  /// Global desktop settings toggle to expose newly opened or unconfigured vaults by default
  ///
  /// In en, this message translates to:
  /// **'Expose vaults when unlocked'**
  String get desktopDefaultExposeTitle;

  /// Explains the global default desktop expose toggle on Windows
  ///
  /// In en, this message translates to:
  /// **'Automatically mount vaults as a drive or folder unless customized per vault'**
  String get desktopDefaultExposeWindowsSubtitle;

  /// Explains the global default desktop expose toggle on Linux
  ///
  /// In en, this message translates to:
  /// **'Automatically mount vaults as folders unless customized per vault'**
  String get desktopDefaultExposeLinuxSubtitle;

  /// Per-vault mount location choice: follow whatever Settings configures
  ///
  /// In en, this message translates to:
  /// **'Use global default'**
  String get mountLocationUseGlobalDefault;

  /// Subtitle showing which global mount location is currently active for Use global default
  ///
  /// In en, this message translates to:
  /// **'Follows Settings ({effective})'**
  String mountLocationInheritSummary(String effective);

  /// Short label summarizing automatic drive letter selection on Windows
  ///
  /// In en, this message translates to:
  /// **'Auto (Z: downwards)'**
  String get mountLocationEffectiveAutoWindows;

  /// Short label summarizing automatic mount directory selection on Linux
  ///
  /// In en, this message translates to:
  /// **'Default app folder'**
  String get mountLocationEffectiveAutoLinux;

  /// Placeholder subtitle when folder mount mode is selected and no folder is chosen yet
  ///
  /// In en, this message translates to:
  /// **'Choose folder…'**
  String get mountLocationChooseFolder;

  /// Label showing the active OS mount point of a currently unlocked vault
  ///
  /// In en, this message translates to:
  /// **'Mounted at'**
  String get desktopMountActiveAtLabel;

  /// Warning shown on desktop when WinFsp or FUSE 3 is not installed or usable
  ///
  /// In en, this message translates to:
  /// **'System mounting unavailable: {reason}'**
  String desktopMountUnavailableBanner(String reason);

  /// Desktop vault browser action to mount a subfolder in the system file manager
  ///
  /// In en, this message translates to:
  /// **'Expose in file manager'**
  String get desktopExposeFolderMenu;

  /// Desktop vault browser action to manage an already-mounted subfolder
  ///
  /// In en, this message translates to:
  /// **'OS mount settings'**
  String get desktopExposedFolderSettingsMenu;

  /// Settings section/tile title for the storage cache (temporary local copies of files from external storage)
  ///
  /// In en, this message translates to:
  /// **'Storage cache'**
  String get mirrorCacheSettingsTitle;

  /// List tile subtitle on the main settings screen describing the storage cache
  ///
  /// In en, this message translates to:
  /// **'Temporary copies of external files'**
  String get mirrorCacheSettingsSubtitle;

  /// Explains what the storage cache is and that SD cards and USB drives do not use it
  ///
  /// In en, this message translates to:
  /// **'Files from cloud and other external folders are copied here while in use. SD cards and USB drives are read directly.'**
  String get mirrorCacheExplain;

  /// Row title showing how much cache is currently held
  ///
  /// In en, this message translates to:
  /// **'In use'**
  String get mirrorCacheInUseTitle;

  /// Row value: cache currently used out of the allowed size; both are formatted sizes such as 120 MB
  ///
  /// In en, this message translates to:
  /// **'{used} of {limit}'**
  String mirrorCacheInUseValue(String used, String limit);

  /// Row title/button that deletes the cached copies
  ///
  /// In en, this message translates to:
  /// **'Clear cache'**
  String get mirrorCacheClearTitle;

  /// Subtitle of the clear-cache row: nothing is lost, files are re-fetched on demand
  ///
  /// In en, this message translates to:
  /// **'Files are fetched again when needed'**
  String get mirrorCacheClearSubtitle;

  /// Snackbar after clearing the cache; size is a formatted size such as 120 MB
  ///
  /// In en, this message translates to:
  /// **'Freed {size}'**
  String mirrorCacheClearedMessage(String size);

  /// Snackbar when clearing the cache failed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t clear the cache'**
  String get mirrorCacheClearFailedMessage;

  /// Section header above the list of cache size limits
  ///
  /// In en, this message translates to:
  /// **'Size limit'**
  String get mirrorCacheLimitSection;

  /// Cache size limit option: the app decides
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get mirrorCacheLimitAuto;

  /// Subtitle of the automatic cache size option
  ///
  /// In en, this message translates to:
  /// **'Adapts to free space'**
  String get mirrorCacheLimitAutoSubtitle;

  /// Shown when the cache information could not be read
  ///
  /// In en, this message translates to:
  /// **'Cache info unavailable'**
  String get mirrorCacheLoadFailed;

  /// System tray menu entry that opens another file manager window on the Home page
  ///
  /// In en, this message translates to:
  /// **'New window'**
  String get trayMenuNewWindow;

  /// Settings section header on the Appearance & Interface page for the music player options
  ///
  /// In en, this message translates to:
  /// **'Music player'**
  String get sectionMusicPlayer;

  /// Settings switch title: draw the track's waveform as the seek bar in the music players
  ///
  /// In en, this message translates to:
  /// **'Waveform timeline'**
  String get useWaveformTimelineTitle;

  /// Settings switch title: tint the music players' background with colors picked from the cover art
  ///
  /// In en, this message translates to:
  /// **'Ambient background'**
  String get useAmbientBackgroundTitle;

  /// Settings switch subtitle for the ambient background
  ///
  /// In en, this message translates to:
  /// **'Tint the music players\' background with colors from the cover art.'**
  String get useAmbientBackgroundSubtitle;

  /// Dialog title: a vault set to Immediately is being exposed to other apps (or a vault that is exposed is being set to Immediately), but it locks before they can use it
  ///
  /// In en, this message translates to:
  /// **'Locks before other apps can use it'**
  String get exposureLockConflictTitle;

  /// Dialog body explaining why Immediately auto-lock and exposing a vault to other apps (document provider) do not work together, and what Screen Lock Only does instead
  ///
  /// In en, this message translates to:
  /// **'A vault set to “Immediately” locks the moment you leave this app, and other apps can only reach an exposed vault while this app is in the background. “Screen Lock Only” keeps it available until the screen turns off.'**
  String get exposureLockConflictMessage;

  /// Dialog button: switch the vault's auto-lock to Screen Lock Only so the exposed vault stays available until the screen turns off
  ///
  /// In en, this message translates to:
  /// **'Use Screen Lock Only'**
  String get exposureLockConflictUseScreenLockOnly;

  /// Dialog button: keep the Immediately auto-lock even though other apps will not be able to use the exposed vault
  ///
  /// In en, this message translates to:
  /// **'Keep Immediately'**
  String get exposureLockConflictKeepImmediately;

  /// Hint shown under the document provider switch in the vault settings when the vault is exposed to other apps and its auto-lock is Immediately
  ///
  /// In en, this message translates to:
  /// **'Set to “Immediately”, this vault locks as soon as you leave the app, so other apps can’t use it. “Screen Lock Only” keeps it available until the screen turns off.'**
  String get exposureLockConflictHint;

  /// Subtitle explaining the Immediately option in the per-container auto-lock picker on desktop
  ///
  /// In en, this message translates to:
  /// **'Locks when you lock your computer or it goes to sleep, and when you return to the app after leaving it'**
  String get immediateAutoLockOptionSubtitleDesktop;

  /// Hint shown under the document provider switch in the vault settings when the vault is exposed to other apps and follows the app default, which is Immediately: it locks the moment the app is left
  ///
  /// In en, this message translates to:
  /// **'This vault follows the app-wide “Immediately” lock, so it locks as soon as you leave the app and other apps can’t use it. “Screen Lock Only” keeps it available until the screen turns off.'**
  String get exposureLockConflictHintInherited;

  /// Desktop setting that erases all of the app's data
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get sectionReset;

  /// Desktop setting that erases all of the app's data
  ///
  /// In en, this message translates to:
  /// **'Erase all app data'**
  String get eraseAppDataTitle;

  /// Desktop setting that erases all of the app's data
  ///
  /// In en, this message translates to:
  /// **'Delete settings, saved passwords and the vault list from this computer. Vault files are kept.'**
  String get eraseAppDataSubtitle;

  /// Desktop setting that erases all of the app's data
  ///
  /// In en, this message translates to:
  /// **'This deletes your settings, app lock, saved passwords and vault list for this user account. Vault files are not deleted. Close any other running copy of VaultExplorer first. The app closes when it is done. This cannot be undone.'**
  String get eraseAppDataConfirmBody;

  /// Desktop setting that erases all of the app's data
  ///
  /// In en, this message translates to:
  /// **'Erase and close'**
  String get eraseAppDataConfirmAction;

  /// Desktop setting that erases all of the app's data
  ///
  /// In en, this message translates to:
  /// **'Lock all vaults before erasing app data.'**
  String get eraseAppDataLockFirst;

  /// Desktop setting that erases all of the app's data
  ///
  /// In en, this message translates to:
  /// **'Some data could not be erased. Close VaultExplorer and remove it by hand:\n{items}'**
  String eraseAppDataFailed(String items);

  /// Switch/checkbox that saves the selected destination folder as the tool's default
  ///
  /// In en, this message translates to:
  /// **'Set as default destination folder'**
  String get defaultFolderSetTitle;

  /// Explains what saving a default destination folder does
  ///
  /// In en, this message translates to:
  /// **'This folder is selected automatically next time. You can still pick a different one for any single run.'**
  String get defaultFolderSetSubtitle;

  /// Small badge on a destination folder that is the saved default
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get defaultFolderBadge;

  /// Button to pick another folder for a single run while a default folder is saved
  ///
  /// In en, this message translates to:
  /// **'Choose a different folder'**
  String get chooseDifferentFolderButton;

  /// Button that switches the destination back to the saved default folder
  ///
  /// In en, this message translates to:
  /// **'Use default folder: {folder}'**
  String useDefaultFolderButton(String folder);

  /// Button that forgets the saved default destination folder
  ///
  /// In en, this message translates to:
  /// **'Clear default'**
  String get clearDefaultFolderButton;

  /// Shown when the saved default destination folder can no longer be used
  ///
  /// In en, this message translates to:
  /// **'The default folder is no longer available. Choose a folder again.'**
  String get defaultFolderUnavailableMessage;

  /// Title of the sheet that asks where an export should be saved
  ///
  /// In en, this message translates to:
  /// **'Destination folder'**
  String get defaultFolderSheetTitle;

  /// Option that saves the export to the default folder
  ///
  /// In en, this message translates to:
  /// **'Save to {folder}'**
  String defaultFolderSheetUseButton(String folder);

  /// Desktop: title of the dialog (and of the Authenticator add-menu entry) for getting a 2FA QR code out of a picture instead of scanning it with a camera
  ///
  /// In en, this message translates to:
  /// **'Import QR code'**
  String get qrImportDialogTitle;

  /// Desktop: explains the QR import dialog; the picture can be a file or a screenshot on the clipboard (Ctrl+V pastes it)
  ///
  /// In en, this message translates to:
  /// **'Choose a picture of the QR code, or paste a screenshot with Ctrl+V.'**
  String get qrImportDialogHint;

  /// Desktop: button in the QR import dialog that opens a file picker for a picture of the QR code
  ///
  /// In en, this message translates to:
  /// **'Choose picture…'**
  String get qrImportChoosePicture;

  /// Desktop: button in the QR import dialog that reads a picture (a screenshot, or a picture file copied in the file manager) from the clipboard
  ///
  /// In en, this message translates to:
  /// **'Paste from clipboard'**
  String get qrImportPasteFromClipboard;

  /// Desktop: shown while the QR import dialog decodes the picture
  ///
  /// In en, this message translates to:
  /// **'Reading the picture…'**
  String get qrImportReading;

  /// Desktop: error in the QR import dialog when the picture was read but holds no QR code
  ///
  /// In en, this message translates to:
  /// **'No QR code was found in that picture. Try a sharper or larger one.'**
  String get qrImportNoCodeFound;

  /// Desktop: error in the QR import dialog when the picture is not a PNG, JPEG or WebP
  ///
  /// In en, this message translates to:
  /// **'That kind of picture can’t be read. Use a PNG, JPEG or WebP.'**
  String get qrImportUnsupportedPicture;

  /// Desktop: error in the QR import dialog when the clipboard has no picture to read
  ///
  /// In en, this message translates to:
  /// **'The clipboard doesn’t hold a picture.'**
  String get qrImportClipboardEmpty;

  /// Desktop: error in the QR import dialog when the picture is damaged or unreadable
  ///
  /// In en, this message translates to:
  /// **'That picture couldn’t be read.'**
  String get qrImportFailed;

  /// Desktop: name of the file-type filter (PNG, JPEG, WebP) in the QR import file picker
  ///
  /// In en, this message translates to:
  /// **'Pictures'**
  String get qrImportPictureTypes;

  /// Desktop: subtitle of the Authenticator add-menu entry that imports a QR code from a picture or the clipboard
  ///
  /// In en, this message translates to:
  /// **'From a picture or the clipboard: a single code or a Google Authenticator transfer QR code'**
  String get authenticatorImportQrSubtitleDesktop;

  /// Settings row (Mask Mode): how long the vault view stays in front after the app is left before it goes back to the disguise. The options are Immediately or a number of minutes
  ///
  /// In en, this message translates to:
  /// **'Hide vault after leaving'**
  String get maskHideAfterTitle;

  /// Dialog title when Mask Mode's hide-after time is changed from Immediately to a time
  ///
  /// In en, this message translates to:
  /// **'Keep the vault open after leaving?'**
  String get maskHideAfterConfirmTitle;

  /// Dialog body: warns that the vault stays reachable for the chosen time and says how to hide it sooner
  ///
  /// In en, this message translates to:
  /// **'Anyone using your unlocked phone can open the vault during this time. Turning the screen off, or holding the title, hides it.'**
  String get maskHideAfterConfirmMessage;

  /// Dialog button: confirm keeping the vault view open for the chosen time after leaving the app
  ///
  /// In en, this message translates to:
  /// **'Keep open'**
  String get maskHideAfterConfirmButton;

  /// Dialog title: vaults follow the app-wide Immediately auto-lock, so they lock as soon as the app is left
  ///
  /// In en, this message translates to:
  /// **'Vaults lock when you leave'**
  String get maskHideAfterLockConflictTitle;

  /// Dialog body: explains that Immediately closes vault tabs on leaving and offers the matching timeout. {time} is a duration such as '5 minutes'
  ///
  /// In en, this message translates to:
  /// **'Their tabs close the moment you leave the app, so only local storage stays in view. Lock vaults after {time} instead?'**
  String maskHideAfterLockConflictMessage(String time);

  /// Dialog button: set the app-wide vault auto-lock to the chosen hide-after time. {time} is a duration such as '5 minutes'
  ///
  /// In en, this message translates to:
  /// **'Lock after {time}'**
  String maskHideAfterLockConflictUse(String time);

  /// No description provided for @credentialsSectionHeader.
  ///
  /// In en, this message translates to:
  /// **'Autofill & passkeys'**
  String get credentialsSectionHeader;

  /// No description provided for @credentialsAutofillTitle.
  ///
  /// In en, this message translates to:
  /// **'Autofill'**
  String get credentialsAutofillTitle;

  /// No description provided for @credentialsPasskeysTitle.
  ///
  /// In en, this message translates to:
  /// **'Passkeys'**
  String get credentialsPasskeysTitle;

  /// No description provided for @credentialsPasskeysSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Set in Android settings'**
  String get credentialsPasskeysSubtitle;

  /// No description provided for @credentialsKeyboardTitle.
  ///
  /// In en, this message translates to:
  /// **'Private keyboard'**
  String get credentialsKeyboardTitle;

  /// No description provided for @credentialsStatusOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get credentialsStatusOn;

  /// No description provided for @credentialsStatusOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get credentialsStatusOff;

  /// No description provided for @credentialsVerifyTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify before filling'**
  String get credentialsVerifyTitle;

  /// No description provided for @credentialsKeyboardLettersTitle.
  ///
  /// In en, this message translates to:
  /// **'Letters on private keyboard'**
  String get credentialsKeyboardLettersTitle;

  /// No description provided for @credentialsKeyboardLettersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Adds an ABC key for typing by hand'**
  String get credentialsKeyboardLettersSubtitle;

  /// No description provided for @credentialsOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t open settings'**
  String get credentialsOpenFailed;

  /// No description provided for @fieldPasskey.
  ///
  /// In en, this message translates to:
  /// **'Passkey'**
  String get fieldPasskey;

  /// No description provided for @credentialsAutoLockHint.
  ///
  /// In en, this message translates to:
  /// **'Auto-lock “Immediately” closes vaults before they can fill.'**
  String get credentialsAutoLockHint;

  /// Authenticator screen: Codes / Items tabs
  ///
  /// In en, this message translates to:
  /// **'Codes'**
  String get authenticatorTabCodes;

  /// Authenticator screen: Codes / Items tabs
  ///
  /// In en, this message translates to:
  /// **'All items'**
  String get authenticatorTabItems;

  /// Authenticator screen: Codes / Items tabs
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get itemsFilterAll;

  /// Authenticator screen: Codes / Items tabs
  ///
  /// In en, this message translates to:
  /// **'All vaults'**
  String get itemsAllVaults;

  /// Authenticator screen: Codes / Items tabs
  ///
  /// In en, this message translates to:
  /// **'Recently modified'**
  String get itemsSortRecentlyModified;

  /// Authenticator screen: Codes / Items tabs
  ///
  /// In en, this message translates to:
  /// **'No items yet'**
  String get itemsEmptyStateTitle;

  /// Authenticator screen: Codes / Items tabs
  ///
  /// In en, this message translates to:
  /// **'Logins, notes, cards and other secure items from your unlocked vaults appear here.'**
  String get itemsEmptyStateMessage;

  /// Title of the screen listing secure items and one-time codes, and of its shortcuts
  ///
  /// In en, this message translates to:
  /// **'Secure items'**
  String get secureItemsTitle;

  /// Header above the user's own fields on an item
  ///
  /// In en, this message translates to:
  /// **'Custom fields'**
  String get customFieldsSectionLabel;

  /// Button that adds a custom field to an item
  ///
  /// In en, this message translates to:
  /// **'Add custom field'**
  String get addCustomField;

  /// Label of the input for a custom field's name
  ///
  /// In en, this message translates to:
  /// **'Field name'**
  String get customFieldNameLabel;

  /// Label of the input for a custom field's value
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get customFieldValueLabel;

  /// Switch that keeps a custom field's value masked
  ///
  /// In en, this message translates to:
  /// **'Hide value'**
  String get customFieldHideValue;

  /// Error when saving a custom field that has a value but no name
  ///
  /// In en, this message translates to:
  /// **'Give every custom field a name.'**
  String get customFieldNameRequired;

  /// Error when saving a custom field whose name is already taken
  ///
  /// In en, this message translates to:
  /// **'There is already a field called \"{name}\".'**
  String customFieldNameInUse(String name);

  /// QR banner title: a single authenticator (OTP) code
  ///
  /// In en, this message translates to:
  /// **'Authenticator code'**
  String get qrResultAuthenticatorCode;

  /// QR banner title: a Google Authenticator export
  ///
  /// In en, this message translates to:
  /// **'Authenticator export'**
  String get qrResultAuthenticatorExport;

  /// QR banner title: an age-encrypted file
  ///
  /// In en, this message translates to:
  /// **'Age file'**
  String get qrResultAgeFile;

  /// QR banner title: a web link
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get qrResultLink;

  /// QR banner title: an SMS
  ///
  /// In en, this message translates to:
  /// **'Text message'**
  String get qrResultSms;

  /// QR banner title: Wi-Fi details
  ///
  /// In en, this message translates to:
  /// **'Wi-Fi network'**
  String get qrResultWifi;

  /// QR banner title: a contact card
  ///
  /// In en, this message translates to:
  /// **'Contact card'**
  String get qrResultContact;

  /// QR banner title: plain text
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get qrResultText;

  /// QR button: copy the Wi-Fi password
  ///
  /// In en, this message translates to:
  /// **'Copy password'**
  String get qrActionCopyPassword;

  /// QR button: save the contents as a file in the current folder
  ///
  /// In en, this message translates to:
  /// **'Save file'**
  String get qrActionSaveFile;

  /// QR message: no unlocked vault to put a secret in
  ///
  /// In en, this message translates to:
  /// **'Unlock a vault first'**
  String get qrNeedsVault;

  /// QR message: no app can open the link
  ///
  /// In en, this message translates to:
  /// **'Nothing can open this'**
  String get qrOpenFailed;

  /// QR message: writing the file failed
  ///
  /// In en, this message translates to:
  /// **'Couldn’t save'**
  String get qrSaveFailed;

  /// QR dialog title before importing authenticator accounts
  ///
  /// In en, this message translates to:
  /// **'Accounts found: {count}'**
  String qrImportAccountsTitle(int count);

  /// QR dialog body naming the destination vault
  ///
  /// In en, this message translates to:
  /// **'Import into “{vault}”?'**
  String qrImportAccountsMessage(String vault);

  /// QR message: file written
  ///
  /// In en, this message translates to:
  /// **'Saved {name}'**
  String qrFileSaved(String name);

  /// No description provided for @decryptPromptTitle.
  ///
  /// In en, this message translates to:
  /// **'Encrypted file'**
  String get decryptPromptTitle;

  /// No description provided for @decryptPromptViewOnly.
  ///
  /// In en, this message translates to:
  /// **'View only'**
  String get decryptPromptViewOnly;

  /// No description provided for @decryptPromptViewOnlyHint.
  ///
  /// In en, this message translates to:
  /// **'Decrypted in memory. No file is created.'**
  String get decryptPromptViewOnlyHint;

  /// No description provided for @decryptPromptDecryptHere.
  ///
  /// In en, this message translates to:
  /// **'Decrypt here'**
  String get decryptPromptDecryptHere;

  /// No description provided for @decryptPromptDeleteEncrypted.
  ///
  /// In en, this message translates to:
  /// **'Delete the encrypted file afterwards'**
  String get decryptPromptDeleteEncrypted;

  /// No description provided for @decryptPromptTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Too large to view without saving. Use “Decrypt here”.'**
  String get decryptPromptTooLarge;

  /// No description provided for @decryptPromptFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t decrypt the file'**
  String get decryptPromptFailed;

  /// No description provided for @decryptPromptDone.
  ///
  /// In en, this message translates to:
  /// **'File decrypted'**
  String get decryptPromptDone;

  /// Confirmation before showing an OTP secret as a QR code
  ///
  /// In en, this message translates to:
  /// **'Anyone who scans it can generate your codes.'**
  String get otpQrWarning;

  /// Button confirming that the QR code should be shown
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get otpQrShow;

  /// Message: the QR code could not be made
  ///
  /// In en, this message translates to:
  /// **'Couldn’t make a QR code'**
  String get otpQrFailed;

  /// Label of a second or later website on a login
  ///
  /// In en, this message translates to:
  /// **'Additional website'**
  String get additionalWebsiteLabel;

  /// Button that adds another website field to a login
  ///
  /// In en, this message translates to:
  /// **'Add website'**
  String get addWebsiteButton;

  /// Header above the passkeys stored in a login
  ///
  /// In en, this message translates to:
  /// **'Passkeys'**
  String get passkeysSectionLabel;

  /// Warning shown after a passkey was removed in the editor, before saving
  ///
  /// In en, this message translates to:
  /// **'Removed passkeys are deleted when you save. This can\'t be undone.'**
  String get passkeyRemovalHint;

  /// Header above the files attached to a login
  ///
  /// In en, this message translates to:
  /// **'Attachments'**
  String get attachmentsSectionLabel;

  /// Button that picks files to attach to a login
  ///
  /// In en, this message translates to:
  /// **'Attach file'**
  String get attachFileButton;

  /// Shown when a file would exceed the size limit
  ///
  /// In en, this message translates to:
  /// **'An item can hold up to {limit} MB of files.'**
  String attachmentsTooLarge(int limit);

  /// A picked file could not be read
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read {name}.'**
  String attachmentReadFailed(String name);

  /// Saves an attached file to device storage
  ///
  /// In en, this message translates to:
  /// **'Save a copy'**
  String get attachmentSaveCopy;

  /// An attached file was saved to device storage
  ///
  /// In en, this message translates to:
  /// **'Saved {name}'**
  String attachmentSaved(String name);

  /// An attached file could not be saved
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the file.'**
  String get attachmentSaveFailed;

  /// Title of the confirmation before saving an attachment outside the vault
  ///
  /// In en, this message translates to:
  /// **'Save an unencrypted copy?'**
  String get attachmentCopyTitle;

  /// Body of that confirmation
  ///
  /// In en, this message translates to:
  /// **'{name} will be saved outside the vault, where it isn\'t encrypted. A file with the same name in that folder is replaced.'**
  String attachmentCopyMessage(String name);

  /// Warns that the chosen export format leaves attached files out
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 attached file isn\'t included: only KeePass (.kdbx) exports can hold files.} other{{count} attached files aren\'t included: only KeePass (.kdbx) exports can hold files.}}'**
  String passwordInterchangeAttachmentsOmitted(int count);

  /// Warns that some passkeys in an export won't work in the app it is for
  ///
  /// In en, this message translates to:
  /// **'Passkeys that app can\'t sign in with (unsupported key type): {count}. Keep them in your vault too.'**
  String passwordInterchangePasskeysUnusable(int count);

  /// Warns under the export password field that the password can be left empty
  ///
  /// In en, this message translates to:
  /// **'Optional. Leave empty to export without encryption.'**
  String get passwordInterchangeExportPasswordOptional;

  /// Warns that some one-time codes could not be written for the chosen app
  ///
  /// In en, this message translates to:
  /// **'Codes this app can\'t take, left out: {count}.'**
  String passwordInterchangeCodesLeftOut(int count);

  /// Button that shows the export as QR codes
  ///
  /// In en, this message translates to:
  /// **'Show QR codes'**
  String get passwordInterchangeShowQrCodes;

  /// How to scan the export QR codes with Google Authenticator
  ///
  /// In en, this message translates to:
  /// **'In Google Authenticator, choose Transfer accounts, then Import accounts, and scan each code.'**
  String get passwordInterchangeQrInstructions;

  /// Shown in place of a QR code the engine could not draw
  ///
  /// In en, this message translates to:
  /// **'This QR code couldn\'t be drawn.'**
  String get passwordInterchangeQrFailed;

  /// Menu item: edit the raw markup of a rich text file
  ///
  /// In en, this message translates to:
  /// **'Edit source'**
  String get textEditorEditSource;

  /// Title of the keyboard shortcut map and keybinding settings screen
  ///
  /// In en, this message translates to:
  /// **'Keyboard shortcuts'**
  String get keyboardShortcutsTitle;

  /// Subtitle on the Keyboard shortcuts hub tile in Settings
  ///
  /// In en, this message translates to:
  /// **'View and rebind keyboard shortcuts'**
  String get keyboardShortcutsSubtitle;

  /// Placeholder text in the keyboard shortcuts search field
  ///
  /// In en, this message translates to:
  /// **'Search shortcuts or keys'**
  String get keyboardShortcutsSearchHint;

  /// Filter chip showing all keyboard shortcut groups
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get keyboardShortcutsFilterAll;

  /// Button that resets all custom keyboard shortcuts to defaults
  ///
  /// In en, this message translates to:
  /// **'Reset all'**
  String get keyboardShortcutsResetAll;

  /// Confirmation dialog title before resetting all keyboard shortcuts
  ///
  /// In en, this message translates to:
  /// **'Reset all shortcuts?'**
  String get keyboardShortcutsResetAllTitle;

  /// Confirmation dialog message before resetting all keyboard shortcuts
  ///
  /// In en, this message translates to:
  /// **'This restores every keyboard shortcut back to its default key binding.'**
  String get keyboardShortcutsResetAllMessage;

  /// Tooltip on the per-row button that restores one shortcut to its default
  ///
  /// In en, this message translates to:
  /// **'Reset to default'**
  String get keyboardShortcutsResetOneTooltip;

  /// Badge shown on shortcuts whose binding differs from the default
  ///
  /// In en, this message translates to:
  /// **'Modified'**
  String get keyboardShortcutsModifiedLabel;

  /// Label shown when a shortcut has been cleared so no key triggers it
  ///
  /// In en, this message translates to:
  /// **'Unbound'**
  String get keyboardShortcutsUnboundLabel;

  /// Label shown on non-rebindable reference shortcuts
  ///
  /// In en, this message translates to:
  /// **'Fixed'**
  String get keyboardShortcutsFixedLabel;

  /// Empty state shown when a search matches no keyboard shortcuts
  ///
  /// In en, this message translates to:
  /// **'No matching shortcuts'**
  String get keyboardShortcutsNoResults;

  /// Warning banner when duplicate key bindings exist in the same scope
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 shortcut conflict detected. Rebind or clear the highlighted key.} other{{count} shortcut conflicts detected. Rebind or clear the highlighted keys.}}'**
  String keyboardShortcutsConflictBanner(int count);

  /// Tooltip on a shortcut row warning that it conflicts with another action
  ///
  /// In en, this message translates to:
  /// **'Conflicts with {other}'**
  String keyboardShortcutsConflictTooltip(String other);

  /// Prompt shown inside the key capture dialog while waiting for input
  ///
  /// In en, this message translates to:
  /// **'Press a key combination'**
  String get keyboardShortcutsRebindPrompt;

  /// Helper text inside the key capture dialog
  ///
  /// In en, this message translates to:
  /// **'Press Esc to cancel, or use a button below to clear or reset.'**
  String get keyboardShortcutsRebindHint;

  /// Shows the currently assigned key combination inside the rebind dialog
  ///
  /// In en, this message translates to:
  /// **'Current: {keys}'**
  String keyboardShortcutsCurrentLabel(String keys);

  /// Shows the default key combination inside the rebind dialog
  ///
  /// In en, this message translates to:
  /// **'Default: {keys}'**
  String keyboardShortcutsDefaultLabel(String keys);

  /// Button in the rebind dialog that removes the shortcut binding
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get keyboardShortcutsClearButton;

  /// Button in the rebind dialog that binds the Escape key directly
  ///
  /// In en, this message translates to:
  /// **'Use Esc'**
  String get keyboardShortcutsUseEscapeButton;

  /// Button in the rebind conflict prompt that reassigns the key and unbinds the conflicting action
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get keyboardShortcutsReplaceButton;

  /// Warning shown inside the rebind dialog when a pressed key conflicts with another shortcut
  ///
  /// In en, this message translates to:
  /// **'{keys} is already used by \"{action}\" ({group}). Replacing will unbind it there.'**
  String keyboardShortcutsAlreadyUsedMessage(
    String keys,
    String action,
    String group,
  );

  /// Warning shown inside the rebind dialog when a pressed key conflicts with multiple shortcuts
  ///
  /// In en, this message translates to:
  /// **'{keys} is already used by {others}. Replacing will unbind it there.'**
  String keyboardShortcutsAlreadyUsedMultipleMessage(
    String keys,
    String others,
  );

  /// Keyboard shortcut group for global app and browser tab actions
  ///
  /// In en, this message translates to:
  /// **'App & Tabs'**
  String get keyboardShortcutsGroupApp;

  /// Keyboard shortcut group for file browser actions
  ///
  /// In en, this message translates to:
  /// **'File Manager'**
  String get keyboardShortcutsGroupFileBrowser;

  /// Keyboard shortcut group for image, video, and audio viewer actions
  ///
  /// In en, this message translates to:
  /// **'Media Viewer'**
  String get keyboardShortcutsGroupMediaViewer;

  /// Keyboard shortcut group for text and rich text editor actions
  ///
  /// In en, this message translates to:
  /// **'Text Editor'**
  String get keyboardShortcutsGroupTextEditor;

  /// Keyboard shortcut group for the desktop PDF viewer
  ///
  /// In en, this message translates to:
  /// **'PDF Viewer'**
  String get keyboardShortcutsGroupPdfViewer;

  /// Keyboard shortcut group for the comic/book reader
  ///
  /// In en, this message translates to:
  /// **'Comic & Book Reader'**
  String get keyboardShortcutsGroupComicReader;

  /// Keyboard shortcut group for the image editor
  ///
  /// In en, this message translates to:
  /// **'Image Editor'**
  String get keyboardShortcutsGroupImageEditor;

  /// Keyboard shortcut group for the authenticator tab
  ///
  /// In en, this message translates to:
  /// **'Authenticator'**
  String get keyboardShortcutsGroupAuthenticator;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get shortcutAppOpenSettings;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Show keyboard shortcuts'**
  String get shortcutAppShowShortcuts;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'New window'**
  String get shortcutAppNewWindow;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'New tab'**
  String get shortcutTabNew;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Close tab'**
  String get shortcutTabClose;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Next tab'**
  String get shortcutTabNext;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Previous tab'**
  String get shortcutTabPrevious;

  /// Fixed keyboard shortcut reference label
  ///
  /// In en, this message translates to:
  /// **'Jump to tab 1–8 / last tab'**
  String get shortcutTabJump;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get shortcutBrowserBack;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Forward'**
  String get shortcutBrowserForward;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Up one folder'**
  String get shortcutBrowserUp;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Edit path'**
  String get shortcutBrowserEditPath;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Search in folder'**
  String get shortcutBrowserSearch;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get shortcutBrowserRefresh;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'New folder'**
  String get shortcutBrowserNewFolder;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get shortcutBrowserSelectAll;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get shortcutBrowserCopy;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Cut'**
  String get shortcutBrowserCut;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Paste'**
  String get shortcutBrowserPaste;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get shortcutBrowserRename;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get shortcutBrowserDelete;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Open selected item'**
  String get shortcutBrowserOpen;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Clear selection'**
  String get shortcutBrowserClearSelection;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Jump to first item'**
  String get shortcutBrowserJumpFirst;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Jump to last item'**
  String get shortcutBrowserJumpLast;

  /// Fixed keyboard shortcut reference label
  ///
  /// In en, this message translates to:
  /// **'Move selection (hold Shift to extend)'**
  String get shortcutBrowserArrows;

  /// Fixed keyboard shortcut reference label
  ///
  /// In en, this message translates to:
  /// **'Jump to item by name'**
  String get shortcutBrowserTypeAhead;

  /// Key description for type-to-select in the file manager
  ///
  /// In en, this message translates to:
  /// **'Type letters'**
  String get shortcutBrowserTypeAheadKey;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Play / pause'**
  String get shortcutMediaPlayPause;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Seek back 5s / previous image'**
  String get shortcutMediaSeekBack;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Seek forward 5s / next image'**
  String get shortcutMediaSeekForward;

  /// Subtitle on media seek shortcuts
  ///
  /// In en, this message translates to:
  /// **'Hold Shift to seek 30s in video'**
  String get shortcutMediaSeekHint;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Seek back 10s'**
  String get shortcutMediaSeekBack10;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Seek forward 10s'**
  String get shortcutMediaSeekForward10;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Volume up'**
  String get shortcutMediaVolumeUp;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Volume down'**
  String get shortcutMediaVolumeDown;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Mute / unmute'**
  String get shortcutMediaMute;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Slower playback'**
  String get shortcutMediaSpeedDown;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Faster playback'**
  String get shortcutMediaSpeedUp;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Jump to start'**
  String get shortcutMediaJumpStart;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Jump to end'**
  String get shortcutMediaJumpEnd;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Toggle subtitles'**
  String get shortcutMediaSubtitles;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'A-B loop'**
  String get shortcutMediaAbLoop;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Next file'**
  String get shortcutMediaNext;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Previous file'**
  String get shortcutMediaPrevious;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Copy image to clipboard'**
  String get shortcutMediaCopyImage;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Rotate 90°'**
  String get shortcutMediaRotate;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'File info'**
  String get shortcutMediaFileInfo;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Bookmark'**
  String get shortcutMediaBookmark;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Thumbnail carousel'**
  String get shortcutMediaThumbnails;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Open with app'**
  String get shortcutMediaOpenWith;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get shortcutMediaRename;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get shortcutMediaDelete;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Show / hide controls'**
  String get shortcutMediaToggleUi;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Toggle fullscreen'**
  String get shortcutMediaFullscreen;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Close carousel / viewer'**
  String get shortcutMediaClose;

  /// Fixed keyboard shortcut reference label
  ///
  /// In en, this message translates to:
  /// **'Jump to 0%–90% of video'**
  String get shortcutMediaJumpPercent;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get shortcutEditorSave;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Find'**
  String get shortcutEditorFind;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Find next (rich text)'**
  String get shortcutEditorFindNext;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Find previous (rich text)'**
  String get shortcutEditorFindPrevious;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Go to line'**
  String get shortcutEditorGoToLine;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get shortcutEditorUndo;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Redo'**
  String get shortcutEditorRedo;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get shortcutEditorSelectAll;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Toggle comment'**
  String get shortcutEditorToggleComment;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Toggle word wrap'**
  String get shortcutEditorWordWrap;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Move line up'**
  String get shortcutEditorMoveLineUp;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Move line down'**
  String get shortcutEditorMoveLineDown;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Indent'**
  String get shortcutEditorIndent;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Outdent'**
  String get shortcutEditorOutdent;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Close tab'**
  String get shortcutEditorCloseTab;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Next tab'**
  String get shortcutEditorNextTab;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Previous tab'**
  String get shortcutEditorPreviousTab;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Find'**
  String get shortcutPdfFind;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Find next'**
  String get shortcutPdfFindNext;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Find previous'**
  String get shortcutPdfFindPrevious;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Print'**
  String get shortcutPdfPrint;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Zoom in'**
  String get shortcutPdfZoomIn;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Zoom out'**
  String get shortcutPdfZoomOut;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Fit to window'**
  String get shortcutPdfFitZoom;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Copy selection'**
  String get shortcutPdfCopy;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get shortcutPdfSelectAll;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Next screen'**
  String get shortcutPdfPageNext;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Previous screen'**
  String get shortcutPdfPagePrevious;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'First page'**
  String get shortcutPdfFirstPage;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Last page'**
  String get shortcutPdfLastPage;

  /// Fixed keyboard shortcut reference label
  ///
  /// In en, this message translates to:
  /// **'Scroll vertically'**
  String get shortcutPdfScroll;

  /// Fixed keyboard shortcut reference label
  ///
  /// In en, this message translates to:
  /// **'Pan or turn page'**
  String get shortcutPdfPanOrTurn;

  /// Fixed keyboard shortcut reference label
  ///
  /// In en, this message translates to:
  /// **'Close find or viewer'**
  String get shortcutPdfClose;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Next page'**
  String get shortcutComicNextPage;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Previous page'**
  String get shortcutComicPreviousPage;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Scroll down'**
  String get shortcutComicScrollDown;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Scroll up'**
  String get shortcutComicScrollUp;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'First page'**
  String get shortcutComicFirstPage;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Last page'**
  String get shortcutComicLastPage;

  /// Fixed keyboard shortcut reference label
  ///
  /// In en, this message translates to:
  /// **'Turn page (follows reading direction)'**
  String get shortcutComicTurnDirection;

  /// Fixed keyboard shortcut reference label
  ///
  /// In en, this message translates to:
  /// **'Close reader'**
  String get shortcutComicClose;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get shortcutImageEditorUndo;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get shortcutImageEditorSave;

  /// Fixed keyboard shortcut reference label
  ///
  /// In en, this message translates to:
  /// **'Cancel tool or close'**
  String get shortcutImageEditorClose;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Focus search'**
  String get shortcutAuthSearch;

  /// Keyboard shortcut action label
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get shortcutAuthRefresh;

  /// No description provided for @rootFolderFull.
  ///
  /// In en, this message translates to:
  /// **'The top folder is full, even though there is free space. Delete some files there or move them into a subfolder, then try again.'**
  String get rootFolderFull;

  /// Settings switch title for Android workaround that serves external apps an unlinked decrypted copy instead of streaming through AppFuse
  ///
  /// In en, this message translates to:
  /// **'External app compatibility mode'**
  String get externalReadCompatTitle;

  /// Settings switch subtitle explaining what external app compatibility mode fixes and its speed, storage, and privacy trade-offs
  ///
  /// In en, this message translates to:
  /// **'Fixes black screens or playback failures in external apps on devices where streaming fails. Slower to open: decrypts the whole file first, needs free space equal to file size + 256 MB, and writes an unlinked temporary copy to app-private storage (wiped when the vault locks).'**
  String get externalReadCompatSubtitle;

  /// Warning snackbar when toggling external app compatibility mode fails
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t update external app compatibility mode'**
  String get externalReadCompatUpdateErrorMessage;

  /// Progress dialog title shown while decrypting a file ahead of opening it in an external app in compatibility mode
  ///
  /// In en, this message translates to:
  /// **'Preparing file…'**
  String get externalReadPrepareTitle;

  /// Status line shown in the compatibility mode preparation dialog before the first progress update arrives
  ///
  /// In en, this message translates to:
  /// **'Preparing…'**
  String get externalReadPrepareStarting;

  /// Bytes decrypted out of total file size while preparing a file for an external app
  ///
  /// In en, this message translates to:
  /// **'{done} of {total}'**
  String externalReadPrepareProgress(String done, String total);

  /// Disabled cancel button label after the user cancels preparing a file for an external app
  ///
  /// In en, this message translates to:
  /// **'Cancelling…'**
  String get externalReadPrepareCancelling;

  /// Row title under external app compatibility mode showing cached unlinked copy usage
  ///
  /// In en, this message translates to:
  /// **'Temporary copies'**
  String get externalReadCacheTitle;

  /// Subtitle explaining that clearing compatibility-mode copies immediately interrupts active external readers
  ///
  /// In en, this message translates to:
  /// **'Clears cached copies even while vaults stay unlocked. External apps currently reading one will stop and need to reopen it.'**
  String get externalReadCacheSubtitle;

  /// Button label that immediately clears compatibility-mode cached copies
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get externalReadCacheClearButton;

  /// Shown when compatibility-mode temporary copy usage could not be read
  ///
  /// In en, this message translates to:
  /// **'Usage unavailable'**
  String get externalReadCacheLoadFailed;

  /// Settings row label for the text editor fallback encoding
  ///
  /// In en, this message translates to:
  /// **'Default encoding'**
  String get textEditorDefaultEncodingLabel;

  /// Subtitle explaining when the default text editor encoding is used
  ///
  /// In en, this message translates to:
  /// **'Used for files without a BOM that are not valid UTF-8'**
  String get textEditorDefaultEncodingDescription;

  /// Subtitle shown when the saved default encoding cannot be converted on the current platform
  ///
  /// In en, this message translates to:
  /// **'{encoding} is not supported on this platform; using UTF-8'**
  String textEditorDefaultEncodingUnsupported(String encoding);

  /// Hint text in the text encoding picker search field
  ///
  /// In en, this message translates to:
  /// **'Search encodings…'**
  String get textEditorEncodingSearchHint;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'ar',
    'de',
    'en',
    'es',
    'fr',
    'it',
    'ja',
    'ko',
    'pt',
    'ru',
    'tr',
    'uk',
    'zh',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'it':
      return AppLocalizationsIt();
    case 'ja':
      return AppLocalizationsJa();
    case 'ko':
      return AppLocalizationsKo();
    case 'pt':
      return AppLocalizationsPt();
    case 'ru':
      return AppLocalizationsRu();
    case 'tr':
      return AppLocalizationsTr();
    case 'uk':
      return AppLocalizationsUk();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
