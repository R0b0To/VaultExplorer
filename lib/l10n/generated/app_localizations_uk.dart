// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Ukrainian (`uk`).
class AppLocalizationsUk extends AppLocalizations {
  AppLocalizationsUk([String locale = 'uk']) : super(locale);

  @override
  String get usbAttachPromptTitle => 'Показувати запит під час підключення USB';

  @override
  String get usbAttachPromptSubtitle =>
      'Показувати запит Android під час підключення USB-диска. «Змонтувати USB-диск» працює і за вимкненого параметра.';

  @override
  String get usbAttachPromptUpdateErrorMessage =>
      'Не вдалося змінити налаштування підключення USB.';

  @override
  String get cancel => 'Скасувати';

  @override
  String get close => 'Закрити';

  @override
  String get search => 'Пошук';

  @override
  String get goBack => 'Назад';

  @override
  String xOfYCounter(int current, int total) {
    return '$current / $total';
  }

  @override
  String get pdfViewerGoToPageTitle => 'Перейти до сторінки';

  @override
  String pdfViewerPageNumberHint(int pageCount) {
    return 'Номер сторінки (1 - $pageCount)';
  }

  @override
  String get pdfViewerPageLabel => 'Сторінка';

  @override
  String get pdfViewerGoButton => 'Перейти';

  @override
  String get pdfViewerPrintTooltip => 'Друкувати документ';

  @override
  String get pdfViewerPrintFailed => 'Не вдалося надрукувати';

  @override
  String get pdfViewerLoadingDocument => 'Завантаження документа…';

  @override
  String get pdfViewerCannotOpenTitle => 'Не вдалося відкрити PDF';

  @override
  String get pdfViewerEditUnavailable =>
      'Редагування недоступне для цього документа';

  @override
  String get paste => 'Вставити';

  @override
  String get clear => 'Очистити';

  @override
  String clipboardTooltipInteractive(String verb, int count) {
    return '$verb ($count) — торкніться для деталей, затисніть для вставки';
  }

  @override
  String clipboardTooltipViewOnly(String verb, int count) {
    return '$verb ($count) — деталі буфера обміну';
  }

  @override
  String clipboardSourceLabel(String source) {
    return 'Джерело: $source';
  }

  @override
  String get clipboardDefaultSourceName => 'Сховище';

  @override
  String clipboardHeaderCount(String verb, num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count елементів',
      many: '$count елементів',
      few: '$count елементи',
      one: '1 елемент',
    );
    return '$verb $_temp0';
  }

  @override
  String clipboardMoreItems(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+ще $count елементів',
      many: '+ще $count елементів',
      few: '+ще $count елементи',
      one: '+1 елемент',
    );
    return '$_temp0';
  }

  @override
  String get advancedParametersTitle => 'Розширені параметри';

  @override
  String get encryptionAlgorithmLabel => 'Алгоритм шифрування';

  @override
  String get hashAlgorithmLabel => 'Хеш-алгоритм';

  @override
  String get clipboardVerbCopying => 'Копіювання';

  @override
  String clipboardFromSourceSuffix(String source) {
    return ' із \"$source\"';
  }

  @override
  String get clipboardOpenContainerToPaste => 'Відкрийте сховище для вставки';

  @override
  String get keyfilesOptionalLabel => 'Ключ. файли (необов\'язково)';

  @override
  String get addFile => 'Додати';

  @override
  String get noKeyfilesAttached => 'Ключ. файли не прикріплено';

  @override
  String multiOpLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count операцій',
      many: '$count операцій',
      few: '$count операції',
      one: '1 операція',
    );
    return '$_temp0';
  }

  @override
  String get thumbnailSizeResolutionLabel => 'Розмір мініатюри (Роздільність)';

  @override
  String get jpegCompressionQualityLabel => 'Якість стиснення JPEG';

  @override
  String get done => 'Готово';

  @override
  String get confirm => 'Підтвердити';

  @override
  String get couldNotPickKeyfiles => 'Не вдалося вибрати ключові файли';

  @override
  String get filesystemLabelEncryptedVault => 'цьому зашифрованому сховищі';

  @override
  String get filesystemLabelThisContainer => 'цьому контейнері';

  @override
  String get nounFile => 'файл';

  @override
  String get nounFolder => 'папку';

  @override
  String get nounFileCapitalized => 'Файл';

  @override
  String get nounFolderCapitalized => 'Папка';

  @override
  String get unitBytes => 'байт';

  @override
  String get unitCharacters => 'символів';

  @override
  String get validationEmptyName => 'Назва не може бути порожньою.';

  @override
  String validationReservedNavName(String name, String noun) {
    return '«$name» зарезервовано, його не можна використовувати як назву $noun.';
  }

  @override
  String validationIllegalChar(String char, int position, String fsLabel) {
    return '«$char» на позиції $position не дозволено в $fsLabel.';
  }

  @override
  String validationControlChar(int position, String code, String fsLabel) {
    return 'Позиція $position: керувальний символ (код $code) не дозволено в $fsLabel.';
  }

  @override
  String validationReservedDeviceName(String name, String fsLabel) {
    return '«$name» — зарезервована назва пристрою в $fsLabel (CON, PRN, AUX, NUL, COM0–9, LPT0–9), з розширенням чи без нього.';
  }

  @override
  String validationTrailingSpace(String noun, String fsLabel) {
    return 'Назва $noun не може закінчуватися пробілом у $fsLabel';
  }

  @override
  String validationTrailingDot(String noun, String fsLabel) {
    return 'Назва $noun не може закінчуватися крапкою у $fsLabel';
  }

  @override
  String validationNameTooLong(
    int length,
    String unit,
    String fsLabel,
    int maxLength,
    String noun,
  ) {
    return 'Довжина цієї назви $length $unit; $fsLabel дозволяє щонайбільше $maxLength $unit для назви $noun.';
  }

  @override
  String validationPathTooLong(int length, String fsLabel, int maxLength) {
    return 'Повний шлях містить $length символів; $fsLabel дозволяє щонайбільше $maxLength.';
  }

  @override
  String conflictSameType(String noun, String name) {
    return '$noun з назвою \"$name\" вже існує тут.';
  }

  @override
  String conflictCrossType(
    String existingNoun,
    String name,
    String candidateNoun,
  ) {
    return '$existingNoun з назвою \"$name\" вже існує тут — не може мати однакову назву з $candidateNoun.';
  }

  @override
  String get readOnlyContainerWarning =>
      'Цей контейнер змонтовано лише для читання.';

  @override
  String get protectHiddenVolumeToggleTitle => 'Захистити прихований том';

  @override
  String get protectHiddenVolumeToggleSubtitle =>
      'Запобігати пошкодженню при записі в зовнішній том';

  @override
  String deleteItemsTitle(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Видалити $count елементів?',
      many: 'Видалити $count елементів?',
      few: 'Видалити $count елементи?',
      one: 'Видалити 1 елемент?',
    );
    return '$_temp0';
  }

  @override
  String get deleteFoldersWarning =>
      'Ці елементи та весь вміст папок буде назавжди видалено.';

  @override
  String get deleteFilesWarning => 'Ці елементи буде назавжди видалено з тому.';

  @override
  String get delete => 'Видалити';

  @override
  String get remove => 'Вилучити';

  @override
  String get create => 'Створити';

  @override
  String get rename => 'Перейменувати';

  @override
  String renameMultipleTitle(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Перейменувати $count елементів',
      many: 'Перейменувати $count елементів',
      few: 'Перейменувати $count елементи',
      one: 'Перейменувати 1 елемент',
    );
    return '$_temp0';
  }

  @override
  String get newFolderTitle => 'Нова папка';

  @override
  String get newTextFileTitle => 'Новий текстовий файл';

  @override
  String get folderNameHint => 'Назва папки';

  @override
  String get filenameHint => 'назва_файлу.txt';

  @override
  String get newNameHint => 'Нова назва';

  @override
  String get baseNameHint => 'Базова назва';

  @override
  String couldntCreateItem(String name) {
    return 'Не вдалося створити \"$name\" — перевірте, чи контейнер змонтовано';
  }

  @override
  String couldntCreateItemWriteFailed(String name) {
    return 'Couldn\'t create \"$name\" — writing to the container failed';
  }

  @override
  String couldntRenameSingle(String name) {
    return 'Не вдалося перейменувати \"$name\" — можливо, елемент із такою назвою вже існує';
  }

  @override
  String couldntRenameMultiWithReason(num count, String reason) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Не вдалося перейменувати $count елементів: $reason',
      many: 'Не вдалося перейменувати $count елементів: $reason',
      few: 'Не вдалося перейменувати $count елементи: $reason',
      one: 'Не вдалося перейменувати 1 елемент: $reason',
    );
    return '$_temp0';
  }

  @override
  String couldntRenameMultiNoReason(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Не вдалося перейменувати $count елементів',
      many: 'Не вдалося перейменувати $count елементів',
      few: 'Не вдалося перейменувати $count елементи',
      one: 'Не вдалося перейменувати 1 елемент',
    );
    return '$_temp0';
  }

  @override
  String get hiddenVolumeErrorInvalidSize =>
      'Введіть коректний розмір прихованого тома більше 0';

  @override
  String get hiddenVolumeErrorTooLargeVsOuter =>
      'Розмір прихованого тома має бути меншим за розмір зовнішнього тома';

  @override
  String get hiddenVolumeErrorTooLargeForContainer =>
      'Розмір прихованого тома завеликий для цього контейнера';

  @override
  String get hiddenVolumeErrorCredentialsRequired =>
      'Прихованому тому потрібен власний пароль або ключовий файл.';

  @override
  String get hiddenVolumeErrorCredentialsMustDiffer =>
      'Облікові дані прихованого тому (пароль, PIM, ключові файли) не можуть збігатися з даними зовнішнього тому.';

  @override
  String get vaultItemTypePassword => 'Пароль';

  @override
  String get vaultItemTypePaymentCard => 'Платіжна картка';

  @override
  String get vaultItemTypeIdentity => 'Особисті дані';

  @override
  String get vaultItemTypeSecureNote => 'Захищена нотатка';

  @override
  String get vaultItemTypeBankAccount => 'Банківський рахунок';

  @override
  String get vaultItemTypeSoftwareLicense => 'Ліцензія на ПЗ';

  @override
  String get fieldUsernameEmail => 'Ім\'я користувача / Email';

  @override
  String get fieldPassword => 'Пароль';

  @override
  String get fieldWebsiteUrl => 'Веб-сайт / URL';

  @override
  String get fieldTotpSecret => 'Секретний ключ TOTP';

  @override
  String get fieldNotes => 'Нотатки';

  @override
  String get fieldCardholderName => 'Власник картки';

  @override
  String get fieldCardNumber => 'Номер картки';

  @override
  String get fieldExpiryMMYY => 'Термін дії (ММ/РР)';

  @override
  String get fieldCvvCvc => 'CVV / CVC';

  @override
  String get fieldPin => 'PIN-код';

  @override
  String get fieldIssuingBank => 'Банк-емітент';

  @override
  String get fieldFullName => 'Повне ім\'я';

  @override
  String get fieldDateOfBirth => 'Дата народження';

  @override
  String get fieldNationality => 'Громадянство';

  @override
  String get fieldPassportNumber => 'Номер паспорта';

  @override
  String get fieldPassportExpiry => 'Термін дії паспорта';

  @override
  String get fieldNationalIdSsn => 'ІПН / Номер посвідчення';

  @override
  String get fieldDriversLicense => 'Водійське посвідчення';

  @override
  String get fieldAddress => 'Адреса';

  @override
  String get fieldPhone => 'Телефон';

  @override
  String get fieldEmail => 'Електронна пошта';

  @override
  String get fieldNote => 'Нотатка';

  @override
  String get fieldBankName => 'Назва банку';

  @override
  String get fieldAccountHolder => 'Власник рахунку';

  @override
  String get fieldAccountNumber => 'Номер рахунку';

  @override
  String get fieldRoutingSortCode => 'МФО / Код банку';

  @override
  String get fieldIban => 'IBAN';

  @override
  String get fieldSwiftBic => 'SWIFT / BIC';

  @override
  String get fieldAccountType => 'Тип рахунку';

  @override
  String get fieldProductName => 'Назва продукту';

  @override
  String get fieldLicenseKey => 'Ліцензійний ключ';

  @override
  String get fieldRegisteredTo => 'Зареєстровано на';

  @override
  String get fieldPurchaseDate => 'Дата придбання';

  @override
  String get fieldExpiryRenewalDate => 'Дата завершення / продовження';

  @override
  String get fieldDownloadUrl => 'Посилання для завантаження';

  @override
  String get fieldRegistrationEmail => 'Email реєстрації';

  @override
  String get titleRequired => 'Необхідно вказати заголовок';

  @override
  String newTypeTitle(String typeLabel) {
    return 'Новий $typeLabel';
  }

  @override
  String editItemTitle(String title) {
    return 'Редагувати $title';
  }

  @override
  String get save => 'Зберегти';

  @override
  String typeNameHint(String typeLabel) {
    return 'Назва $typeLabel';
  }

  @override
  String get titleSectionLabel => 'Заголовок';

  @override
  String get fieldsSectionLabel => 'Поля';

  @override
  String get encryptedStorageHint =>
      'Зберігається в зашифрованому вигляді всередині сховища';

  @override
  String copiedSuffix(String fieldLabel) {
    return '$fieldLabel скопійовано';
  }

  @override
  String get copy => 'Копіювати';

  @override
  String get failedToSaveCheckMounted =>
      'Не вдалося зберегти — перевірте, чи контейнер змонтовано';

  @override
  String get discardChangesTitle => 'Відкинути зміни?';

  @override
  String get discardChangesMessage => 'Усі незбережені зміни буде втрачено.';

  @override
  String get discard => 'Відкинути';

  @override
  String get keepEditing => 'Продовжити редагування';

  @override
  String get deleteItemTitle => 'Видалити запис?';

  @override
  String deleteItemMessage(String title) {
    return '\"$title\" буде безповоротно видалено зі сховища.';
  }

  @override
  String get removeFromBookmarks => 'Вилучити із закладок';

  @override
  String get edit => 'Редагувати';

  @override
  String labelCopiedToClipboard(String label) {
    return '$label скопійовано в буфер';
  }

  @override
  String get noFieldsFilledIn => 'Жодного поля не заповнено';

  @override
  String get sectionLabelDetails => 'Деталі';

  @override
  String get sectionLabelInfo => 'Інформація';

  @override
  String get metaLabelType => 'Тип';

  @override
  String get metaLabelCreated => 'Створено';

  @override
  String get metaLabelModified => 'Змінено';

  @override
  String copyFieldTooltip(String fieldLabel) {
    return 'Скопіювати $fieldLabel';
  }

  @override
  String get readOnlyCantAddItemsTooltip =>
      'Лише читання — додавання неможливе';

  @override
  String get extractArchive => 'Видобути архів';

  @override
  String get verbArchive => 'Архівувати';

  @override
  String get verbArchived => 'Заархівовано';

  @override
  String get verbExtracted => 'Видобуто';

  @override
  String get verbArchiving => 'Архівування';

  @override
  String get verbExtracting => 'Видобування';

  @override
  String get fileOpExtractingArchive => 'Видобування архіву…';

  @override
  String fileOpExtractingArchiveName(String name) {
    return 'Видобування $name…';
  }

  @override
  String fileOpArchivingBytes(String bytes) {
    return 'Архівування… ($bytes)';
  }

  @override
  String get newItemTooltip => 'Створити запис';

  @override
  String get camera => 'Камера';

  @override
  String get importFiles => 'Імпортувати файли';

  @override
  String get importFolder => 'Імпортувати папку';

  @override
  String get secureItem => 'Захищений запис';

  @override
  String get appNameVaultExplorer => 'Vault Explorer';

  @override
  String get appNameZipExplorer => 'Archive Explorer';

  @override
  String get archiveExplorerPermissionTitle => 'Потрібен доступ до файлів';

  @override
  String get archiveExplorerGrantAccess => 'Надати доступ';

  @override
  String get fileAssocInAppTextEditor => 'Вбудований текстовий редактор';

  @override
  String get fileAssocInAppMediaViewer => 'Вбудований переглядач медіа';

  @override
  String fileAssocAppPrefix(String name) {
    return 'Програма: $name';
  }

  @override
  String get fileAssocExternalApp => 'Зовнішня програма';

  @override
  String get appSettingsTitle => 'Налаштування програми';

  @override
  String get sectionSecurityPrivacy => 'Безпека та конфіденційність';

  @override
  String get sectionAppearanceInterface => 'Вигляд та інтерфейс';

  @override
  String get sectionVaultFileHandling => 'Сховища та робота з файлами';

  @override
  String get masterPasswordTitle => 'Головний пароль';

  @override
  String get masterPasswordActiveSubtitle =>
      'Активний · торкніться перемикача для видалення';

  @override
  String get newPasswordLabel => 'Новий пароль';

  @override
  String get masterPasswordFieldLabel => 'Головний пароль';

  @override
  String get confirmPasswordLabel => 'Підтвердження пароля';

  @override
  String get setPassword => 'Встановити пароль';

  @override
  String get biometricUnlockTitle => 'Біометричне розблокування';

  @override
  String get autoLockContainersTitle => 'Автоматичне блокування сховища';

  @override
  String get autoLockContainersSubtitle =>
      'Автоматично блокувати відкриті сховища після періоду бездіяльності';

  @override
  String get autoLockTimeoutLabel => 'Час автоблокування';

  @override
  String get immediately => 'Одразу';

  @override
  String nMinutes(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count хвилин',
      many: '$count хвилин',
      few: '$count хвилини',
      one: '1 хвилина',
    );
    return '$_temp0';
  }

  @override
  String nHours(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count годин',
      many: '$count годин',
      few: '$count години',
      one: '1 година',
    );
    return '$_temp0';
  }

  @override
  String get customDurationOption => 'Власна тривалість…';

  @override
  String get customDurationDialogTitle => 'Власна тривалість';

  @override
  String get sessionOnlyVaultsTitle => 'Не зберігати список сховищ';

  @override
  String get sessionOnlyVaultsSubtitle =>
      'Зберігати додані або відкриті сховища лише до закриття застосунку; на диск не записується нічого, що могло б їх ідентифікувати';

  @override
  String get closeToTrayTitle => 'Закривати в трей';

  @override
  String get closeToTraySubtitle =>
      'Закриття вікна ховає застосунок у системному треї замість виходу. Для виходу скористайтеся меню значка.';

  @override
  String get trayMenuShow => 'Показати VaultExplorer';

  @override
  String get trayMenuQuit => 'Вийти';

  @override
  String get blockScreenshotsTitle => 'Блокувати знімки екрана';

  @override
  String get blockScreenshotsSubtitle =>
      'Забороняти створення скриншотів та приховувати програму в списку нещодавніх';

  @override
  String get blockScreenshotsSubtitleDesktop =>
      'Забороняти створення знімків і запис екрана';

  @override
  String get scramblePinPadTitle => 'Перемішувати клавіші PIN-коду';

  @override
  String get scramblePinPadSubtitle =>
      'Випадковий порядок цифр під час введення PIN-коду для розблокування';

  @override
  String get hidePatternTraceTitle => 'Приховувати слід графічного ключа';

  @override
  String get hidePatternTraceSubtitle =>
      'Не показувати лінії та точки під час малювання графічного ключа';

  @override
  String get keepVaultsRunningInBackgroundTitle =>
      'Тримати сховища відкритими у фоні';

  @override
  String get keepVaultsRunningInBackgroundSubtitle =>
      'Ключі залишаються в пам\'яті до блокування.';

  @override
  String get lightModeTitle => 'Полегшений режим (звільняти пам\'ять у фоні)';

  @override
  String get lightModeSubtitle =>
      'Звільняє пам\'ять, закриваючи інтерфейс програми після того, як вона пробула у фоні вибраний час. Повторне відкриття займає мить, а незбережені зміни буде втрачено.';

  @override
  String get lightModeDelayLabel => 'Закривати інтерфейс через';

  @override
  String get lightModeStatusReady =>
      'Готово: інтерфейс закриється після вибраного часу у фоні.';

  @override
  String get lightModeStatusScreenLock =>
      'Неактивно: розблоковане сховище блокується після періоду бездіяльності, для чого потрібен інтерфейс. Встановіть для нього автозакриття «Ніколи» або «Лише блокування екрана», або загальне автоблокування «Лише блокування екрана» чи «Одразу».';

  @override
  String get lightModeStatusKeepRunning =>
      'Неактивно: увімкніть «Тримати сховища відкритими у фоні» (або надайте сховище іншим програмам), щоб розблоковані сховища залишалися доступними.';

  @override
  String get lightModeStatusUsb => 'Неактивно: розблоковано USB-сховище.';

  @override
  String get lightModeStatusBusy =>
      'Наразі неактивно: триває файлова операція, відтворення медіа або запис.';

  @override
  String get memoryProfileTitle => 'Використання пам\'яті';

  @override
  String get memoryProfileSubtitle =>
      'Нижчі значення звільняють пам\'ять, але частіше перезавантажують зображення. «Авто» обирає рівень залежно від пристрою.';

  @override
  String get memoryProfileAuto => 'Авто';

  @override
  String get memoryProfileLow => 'Низький';

  @override
  String get memoryProfileBalanced => 'Збалансований';

  @override
  String get memoryProfileHigh => 'Високий';

  @override
  String get notificationPermissionDeniedMessage =>
      'Дозвіл на сповіщення відхилено. Сховища залишаться відкритими, але без сповіщення.';

  @override
  String get discreteModeTitle => 'Режим маскування';

  @override
  String get discreteModeActiveSubtitle =>
      'Активний · програма маскується під \"Archive Explorer\"';

  @override
  String get discreteModeInactiveSubtitle =>
      'Маскувати цю програму під провідник zip-архівів на домашньому екрані';

  @override
  String get enableDiscreteModeTitle => 'Увімкнути режим маскування?';

  @override
  String get disableDiscreteModeTitle => 'Вимкнути режим маскування?';

  @override
  String get enableDiscreteModeMessage =>
      'Значок і назва застосунку зміняться на \"Archive Explorer\" — переглядач і розпакувальник zip.\n\nЩоб відкрити сховище, утримуйте заголовок 2 секунди.';

  @override
  String get disableDiscreteModeMessage =>
      'Значок і назва повернуться до \"Vault Explorer\".';

  @override
  String get enable => 'Увімкнути';

  @override
  String get disable => 'Вимкнути';

  @override
  String get discreteModeEnabledSnack =>
      'Режим маскування увімкнено. Застосунок закриється — відкрийте його знову через новий значок.';

  @override
  String get discreteModeDisabledSnack =>
      'Режим маскування вимкнено. Застосунок закриється — відкрийте його знову через новий значок.';

  @override
  String get failedToChangeDiscreteMode =>
      'Не вдалося змінити режим маскування';

  @override
  String get cacheDerivedKeysTitle =>
      'Використовувати кеш ключа для швидшого розблокування';

  @override
  String get cacheDerivedKeysSubtitle =>
      'Зберігати ключ, отриманий із пароля, у Keystore для швидшого відкриття сховища';

  @override
  String get appThemeLabel => 'Тема програми';

  @override
  String get systemDefault => 'Системна';

  @override
  String get lightTheme => 'Світла';

  @override
  String get darkTheme => 'Темна';

  @override
  String get useMaterialYouTitle => 'Кольори Material You';

  @override
  String get useMaterialYouSubtitle =>
      'Адаптувати кольори програми до шпалер (Android 12+)';

  @override
  String get sortContainersByLabel => 'Сортувати сховища за';

  @override
  String get autoOpenOnUnlockTitle => 'Автоматично переходити до файлів';

  @override
  String get autoOpenOnUnlockActiveSubtitle =>
      'Одразу відкривати файловий менеджер після розблокування сховища';

  @override
  String get autoOpenOnUnlockInactiveSubtitle =>
      'Лише розблокувати сховище і залишатися на головному екрані';

  @override
  String get enableJsHtmlTitle => 'Увімкнути JavaScript у переглядачі HTML';

  @override
  String get jsEnabledSubtitle =>
      'JavaScript увімкнено для локальних HTML-файлів';

  @override
  String get jsDisabledSubtitle =>
      'JavaScript вимкнено для локальних HTML-файлів';

  @override
  String get fastStorageAccessTitle => 'Швидкий доступ до сховища';

  @override
  String get fastStorageAccessGrantedSubtitle =>
      'Надано доступ до всіх файлів (максимальна швидкість)';

  @override
  String get fastStorageAccessNotGrantedSubtitle =>
      'Надайте доступ до всіх файлів у налаштуваннях для максимальної швидкості';

  @override
  String get showStorageLocationsTitle =>
      'Показувати місця зберігання в бічній панелі';

  @override
  String get showStorageLocationsSubtitle =>
      'Показує локальне сховище та додані місця. Для локального сховища потрібен доступ до всіх файлів.';

  @override
  String get localStorageCardTitle => 'Локальне сховище';

  @override
  String get enableFastStorageAccessTitle => 'Увімкнути швидкий доступ';

  @override
  String get enableFastStorageAccessMessage =>
      '«Доступ до всіх файлів» вмикає прямі файлові операції та пришвидшує папкові сховища.';

  @override
  String get disableStorageAccessTitle => 'Вимкнути доступ до сховища';

  @override
  String get disableStorageAccessMessage =>
      'Android вимагає вимкнути «Доступ до всіх файлів» у системних налаштуваннях. Відкрити налаштування?';

  @override
  String get enableStoragePermissionLegacyTitle =>
      'Дозволити доступ до пам\'яті';

  @override
  String get enableStoragePermissionLegacyMessage =>
      'Дозвіл на сховище вмикає прямі файлові операції та пришвидшує папкові сховища. Android попросить підтвердження.';

  @override
  String get disableStoragePermissionLegacyMessage =>
      'Android вимагає вимкнути дозвіл на сховище в системних налаштуваннях. Відкрити налаштування?';

  @override
  String get openSettings => 'Відкрити налаштування';

  @override
  String get useThisPasswordButton => 'Використати цей пароль';

  @override
  String get quickPasswordGeneratorSheetTitle => 'Генератор паролів';

  @override
  String get androidFileProviderTitle => 'Провайдер файлів Android';

  @override
  String get androidFileProviderSubtitle =>
      'Відкривати доступ до нових сховищ через системний вибір файлів Android за замовчуванням';

  @override
  String get thumbnailCachingDefaultLabel =>
      'Кешування мініатюр (за замовчуванням)';

  @override
  String get thumbnailQualityDefaultLabel =>
      'Якість мініатюр (за замовчуванням)';

  @override
  String get fileAssociationsHeader => 'Асоціації файлів';

  @override
  String get noFileAssociationsYet => 'Збережених прив\'язок файлів немає.';

  @override
  String get defaultActionsHeader =>
      'Дії за замовчуванням для нестандартних файлів:';

  @override
  String get removeAssociationTooltip => 'Видалити асоціацію';

  @override
  String get sectionBackupRestore => 'Резервне копіювання';

  @override
  String get exportSettingsTitle => 'Експорт налаштувань';

  @override
  String get exportSettingsSubtitle =>
      'Зберегти налаштування застосунку, менеджера файлів, медіаплеєра й текстового редактора у файл. Теми — за бажанням.';

  @override
  String get importSettingsTitle => 'Імпорт налаштувань';

  @override
  String get importSettingsSubtitle =>
      'Відновити з файлу налаштування програми, менеджера файлів, медіаплеєра та текстового редактора';

  @override
  String get importSettingsConfirmTitle => 'Імпортувати налаштування?';

  @override
  String get importSettingsConfirmMessage =>
      'Замінює налаштування застосунку. Теми та розташування елементів не змінюються. Це неможливо скасувати.';

  @override
  String get exportSettingsOnlyTitle => 'Лише налаштування';

  @override
  String get exportSettingsOnlySubtitle =>
      'Налаштування програми, менеджера файлів, медіаплеєра та текстового редактора';

  @override
  String get exportSettingsWithSkinsTitle => 'Налаштування та теми';

  @override
  String get exportSettingsWithSkinsSubtitle =>
      'Також зберігає ваші власні теми оформлення програми';

  @override
  String get importSettingsConfirmFullMessage =>
      'Замінює налаштування застосунку, менеджера файлів, медіаплеєра й текстового редактора, зокрема розташування елементів. Теми не змінюються. Це неможливо скасувати.';

  @override
  String get importSettingsConfirmFullSkinsMessage =>
      'Замінює налаштування застосунку, менеджера файлів, медіаплеєра й текстового редактора, зокрема розташування елементів, і додає теми з цього файлу. Наявні теми замінюються. Це неможливо скасувати.';

  @override
  String get exportSettingsSuccessMessage => 'Налаштування експортовано';

  @override
  String get importSettingsSuccessMessage => 'Налаштування імпортовано';

  @override
  String get exportSettingsErrorMessage =>
      'Не вдалося експортувати налаштування';

  @override
  String get importSettingsInvalidFileMessage =>
      'Цей файл не є коректним файлом налаштувань';

  @override
  String get sectionDebug => 'Налагодження';

  @override
  String get debugLoggingTitle => 'Журнал налагодження';

  @override
  String get debugLoggingSubtitle =>
      'Записувати детальні діагностичні логи операцій із контейнерами';

  @override
  String get logcatTitle => 'Системний журнал (Logcat)';

  @override
  String get logcatSubtitle =>
      'Перегляд та збереження системних логів пристрою';

  @override
  String logcatSavedMessage(String path) {
    return 'Журнал збережено до $path';
  }

  @override
  String get logcatSaveErrorMessage => 'Не вдалося зберегти журнал';

  @override
  String get logcatCopiedMessage => 'Журнал скопійовано в буфер обміну';

  @override
  String get logcatUnavailableMessage => 'Logcat недоступний на цьому пристрої';

  @override
  String get logcatEmptyMessage => 'Очікування записів журналу…';

  @override
  String get logcatClearTooltip => 'Очистити журнал';

  @override
  String get logcatSaveTooltip => 'Зберегти журнал';

  @override
  String get logcatFilterAppOnly => 'Лише програма';

  @override
  String get logcatFilterAll => 'Усі логи';

  @override
  String get logcatSearchHint => 'Пошук у журналі…';

  @override
  String get logcatClearedMessage => 'Журнал очищено';

  @override
  String get logcatCopyTooltip => 'Скопіювати журнал';

  @override
  String get retryButton => 'Повторити';

  @override
  String get aboutAppTitle => 'Про VaultExplorer';

  @override
  String get failedToSaveSettings => 'Не вдалося зберегти налаштування';

  @override
  String get masterPasswordSetSnack => 'Головний пароль встановлено';

  @override
  String get passwordCannotBeEmpty => 'Пароль не може бути порожнім';

  @override
  String get atLeast4CharsRequired => 'Потрібно щонайменше 4 символи';

  @override
  String get passwordsDoNotMatch => 'Паролі не збігаються';

  @override
  String get failedToHashPassword =>
      'Не вдалося створити хеш пароля — спробуйте знову';

  @override
  String get languageLabel => 'Мова';

  @override
  String get biometricNotAvailable => 'Біометрія недоступна на цьому пристрої';

  @override
  String get biometricsChangedFallbackMessage =>
      'Біометричні дані пристрою змінилися, тож біометричне розблокування вимкнено. Використайте пароль.';

  @override
  String get unlockVaultExplorerReason => 'Розблокувати VaultExplorer';

  @override
  String biometricErrorWithCode(String code) {
    return 'Помилка біометрії: $code';
  }

  @override
  String tooManyFailedAttempts(num seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds секунд',
      many: '$seconds секунд',
      few: '$seconds секунди',
      one: '1 секунду',
    );
    return 'Забагато невдалих спроб. Спробуйте знову через $_temp0.';
  }

  @override
  String get enterMasterPasswordPrompt => 'Введіть ваш головний пароль';

  @override
  String incorrectPasswordLockedFor(int seconds, num attempts) {
    String _temp0 = intl.Intl.pluralLogic(
      attempts,
      locale: localeName,
      other: '$attempts невдалих спроб',
      many: '$attempts невдалих спроб',
      few: '$attempts невдалі спроби',
      one: '1 невдалу спробу',
    );
    return 'Неправильний пароль. Заблоковано на $seconds с через $_temp0.';
  }

  @override
  String incorrectPasswordAttempts(num attempts) {
    String _temp0 = intl.Intl.pluralLogic(
      attempts,
      locale: localeName,
      other: '$attempts невдалих спроб',
      many: '$attempts невдалих спроб',
      few: '$attempts невдалі спроби',
      one: '1 невдала спроба',
    );
    return 'Неправильний пароль ($_temp0).';
  }

  @override
  String get brandNameNoSpace => 'VaultExplorer';

  @override
  String get enterPasswordSubtitle =>
      'Введіть ваш головний пароль для продовження';

  @override
  String get masterPasswordFieldLabelTitleCase => 'Головний пароль';

  @override
  String get unlock => 'Розблокувати';

  @override
  String get connectAtLeast4Dots => 'З\'єднайте щонайменше 4 точки';

  @override
  String get patternsDontMatch =>
      'Графічні ключі не збігаються — спробуйте знову';

  @override
  String get drawUnlockPatternTitle => 'Намалюйте графічний ключ';

  @override
  String get confirmPatternTitle => 'Підтвердьте ваш ключ';

  @override
  String get drawSamePatternAgain => 'Намалюйте той самий ключ знову';

  @override
  String get enterAtLeast4Digits => 'Введіть щонайменше 4 цифри';

  @override
  String get pinsDontMatch => 'PIN-коди не збігаються — спробуйте знову';

  @override
  String get createUnlockPinTitle => 'Створіть PIN-код розблокування';

  @override
  String get confirmPinTitle => 'Підтвердьте ваш PIN-код';

  @override
  String get enterSamePinAgain => 'Введіть той самий PIN-код знову';

  @override
  String get enterUnlockPinTitle => 'Введіть PIN-код розблокування';

  @override
  String get noPinConfiguredMessage =>
      'PIN-код не налаштовано. Введіть пароль вручну.';

  @override
  String pinLockedForSeconds(int seconds) {
    return 'Забагато невдалих спроб. Заблоковано на $seconds с.';
  }

  @override
  String get initSecureCredsPinMessage =>
      'Налаштування захищених облікових даних. Розблокуйте вручну один раз, щоб дозволити доступ за PIN-кодом.';

  @override
  String get setPinButton => 'Встановити PIN-код';

  @override
  String get changePinButton => 'Змінити PIN-код';

  @override
  String get pinSetupRequiredBeforeSaving =>
      'Налаштуйте PIN-код перед збереженням.';

  @override
  String get pinSetupRequiredAboveBeforeSaving =>
      'Налаштуйте PIN-код вище перед збереженням.';

  @override
  String get verifyPinTitle => 'Перевірка PIN-коду';

  @override
  String get incorrectPinError => 'Неправильний PIN-код';

  @override
  String get moreOptionsTooltip => 'Інші параметри';

  @override
  String get containerAlreadyMounted => 'Цей контейнер уже змонтовано.';

  @override
  String get noVaultFolderFormatDetected =>
      'У цій папці немає masterkey.cryptomator, gocryptfs.conf чи cryfs.config.';

  @override
  String get savedContainerSettingsNotFound =>
      'Збережені налаштування для цього контейнера не знайдено.';

  @override
  String couldNotUpdateContainerLocation(String error) {
    return 'Не вдалося оновити розташування контейнера: $error';
  }

  @override
  String filePickerFailed(String error) {
    return 'Помилка вибору файлу: $error';
  }

  @override
  String get passwordOrKeyfilesRequired => 'Потрібен пароль або ключові файли';

  @override
  String get incorrectPasswordOrInvalidVault =>
      'Неправильний пароль або пошкоджене сховище';

  @override
  String get incorrectPasswordOrInvalidContainer =>
      'Неправильний пароль або пошкоджений контейнер';

  @override
  String get decryptingLabel => 'Розшифрування…';

  @override
  String get loadingContainerFromStorage =>
      'Завантаження контейнера… Великі контейнери або контейнери в хмарі можуть завантажуватися довго.';

  @override
  String luksKeyslotProgress(int attempted, int total) {
    return 'Перевірка ключового слота $attempted з $total…';
  }

  @override
  String get luksKeyslotProgressUnknown => 'Перевірка ключового слота…';

  @override
  String bitlockerCredentialProgress(int attempted, int total) {
    return 'Перевірка облікових даних $attempted з $total…';
  }

  @override
  String get bitlockerCredentialProgressUnknown => 'Перевірка облікових даних…';

  @override
  String veracryptAlgoProgress(String algo, String slotName) {
    return 'Спроба $algo ($slotName)…';
  }

  @override
  String get mountContainerTitle => 'Змонтувати контейнер';

  @override
  String formatContainerLabel(String format) {
    return 'Контейнер $format';
  }

  @override
  String formatVaultLabel(String format) {
    return 'Сховище $format';
  }

  @override
  String get encryptedContainerLabel => 'Зашифрований контейнер';

  @override
  String get tapToSelectVaultFolder => 'Торкніться, щоб вибрати папку сховища…';

  @override
  String get tapToSelectContainerFile =>
      'Торкніться, щоб вибрати файл контейнера…';

  @override
  String get containerMissingTitle => 'Контейнер відсутній';

  @override
  String get containerMissingExplanation =>
      'Контейнер переміщено чи видалено, або його сховище відключено.';

  @override
  String get retryButtonLabel => 'Повторити';

  @override
  String get locateFileButtonLabel => 'Знайти файл';

  @override
  String get usePasswordButtonLabel => 'Використати пароль';

  @override
  String get authenticateButtonLabel => 'Підтвердити';

  @override
  String get usePasswordInsteadButtonLabel => 'Використати пароль';

  @override
  String get usingSavedPasswordTooltip => 'Використовується збережений пароль';

  @override
  String get luksKeyfileReplacesPasswordNote =>
      'Для контейнерів LUKS ключовий файл замінює пароль.';

  @override
  String get readOnlyModeContainerSubtitle =>
      'Відкрити без можливості внесення змін до контейнера';

  @override
  String get rememberContainerLabel => 'Запам\'ятати контейнер';

  @override
  String get rememberContainerSubtitle =>
      'Закріпити на головному екрані для швидкого доступу';

  @override
  String get cancelUnlockButtonLabel => 'Скасувати відкриття';

  @override
  String get biometricSubjectContainer => 'контейнера';

  @override
  String get biometricSubjectUsbDrive => 'USB-накопичувача';

  @override
  String get usbNoSavedCredentialsMessage =>
      'Збережений пароль не знайдено. Введіть його вручну.';

  @override
  String get decryptingDriveLabel => 'Розшифрування диска…';

  @override
  String reconnectUsbDriveTitle(String label) {
    return 'Перепідключити \"$label\"';
  }

  @override
  String get unlockUsbDriveTitle => 'Розблокувати USB-диск';

  @override
  String get noUsbStorageDetectedTitle => 'USB-накопичувачів не виявлено';

  @override
  String authenticateToUnlockPrompt(String subject) {
    return 'Підтвердьте особу для розблокування ($subject)';
  }

  @override
  String get noPatternConfiguredMessage =>
      'Графічний ключ не налаштовано. Введіть пароль вручну.';

  @override
  String patternLockedForSeconds(int seconds) {
    return 'Забагато спроб. Заблоковано на $seconds с.';
  }

  @override
  String get initSecureCredsBiometricMessage =>
      'Налаштування захищених облікових даних. Розблокуйте вручну один раз, щоб дозволити біометричний доступ.';

  @override
  String get initSecureCredsPatternMessage =>
      'Налаштування захищених облікових даних. Розблокуйте вручну один раз, щоб дозволити доступ за графічним ключем.';

  @override
  String get mountExistingContainerTitle => 'Змонтувати наявний контейнер';

  @override
  String get mountUsbDriveTitle => 'Змонтувати USB-диск';

  @override
  String get mountUsbDriveSubtitle =>
      'Відкрити контейнер на флеш-накопичувачі OTG';

  @override
  String get formatUsbDriveTitle => 'Форматувати USB-диск';

  @override
  String get formatUsbDriveSubtitle =>
      'Стерти диск і створити на ньому новий зашифрований том';

  @override
  String get createNewContainerTitle => 'Створити новий контейнер';

  @override
  String get lockBeforeRemovingWarning =>
      'Заблокуйте контейнер перед його видаленням.';

  @override
  String get settingsTooltip => 'Налаштування';

  @override
  String get addVaultFabLabel => 'Додати сховище';

  @override
  String removedLabelUndo(String label) {
    return 'Вилучено \"$label\"';
  }

  @override
  String get undo => 'Скасувати';

  @override
  String get pdfViewerNoSourceProvided => 'Джерело PDF не вказано.';

  @override
  String get pdfViewerFileEmpty => 'Файл PDF порожній або пошкоджений.';

  @override
  String get pdfViewerNoDocumentLoaded => 'Документ PDF не завантажено.';

  @override
  String get add => 'Додати';

  @override
  String get reset => 'Скинути';

  @override
  String couldNotExpose(String name) {
    return 'Не вдалося надати доступ до \"$name\".';
  }

  @override
  String nowAvailableToOtherApps(String name) {
    return '\"$name\" тепер доступний іншим програмам.';
  }

  @override
  String couldNotUnmount(String name) {
    return 'Не вдалося розмонтувати \"$name\".';
  }

  @override
  String pinnedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Закріплено $count елементів',
      many: 'Закріплено $count елементів',
      few: 'Закріплено $count елементи',
      one: 'Закріплено 1 елемент',
    );
    return '$_temp0';
  }

  @override
  String unpinnedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Відкріплено $count елементів',
      many: 'Відкріплено $count елементів',
      few: 'Відкріплено $count елементи',
      one: 'Відкріплено 1 елемент',
    );
    return '$_temp0';
  }

  @override
  String get readOnlyThumbnailWarning =>
      'Монтування лише для читання — мініатюри показуються, але в цьому сеансі не зберігаються в контейнері.';

  @override
  String failedLoadingFolder(String type) {
    return 'Не вдалося завантажити папку: $type';
  }

  @override
  String failedToReadArchive(String type) {
    return 'Не вдалося прочитати архів: $type';
  }

  @override
  String get archivePasswordPromptTitle => 'Захищено паролем';

  @override
  String get archivePasswordPromptMessage =>
      'Архів захищено паролем. Введіть пароль, щоб переглянути його.';

  @override
  String get failedToReadFileFromArchive =>
      'Не вдалося прочитати файл з архіву';

  @override
  String failedToExtractFile(String type) {
    return 'Не вдалося видобути файл: $type';
  }

  @override
  String get failedToReadSecureItem => 'Не вдалося прочитати захищений запис';

  @override
  String get openFileDialogTitle => 'Відкрити файл';

  @override
  String chooseHowToOpen(String name) {
    return 'Виберіть спосіб відкриття \"$name\":';
  }

  @override
  String get openAsEllipsis => 'Відкрити як…';

  @override
  String get chooseFileTypeToOpenAs => 'Виберіть тип файлу для відкриття';

  @override
  String alwaysRememberChoiceExt(String ext) {
    return 'Завжди вибирати для файлів .$ext';
  }

  @override
  String get alwaysRememberChoiceNoExt =>
      'Завжди вибирати для файлів без розширення';

  @override
  String get openAsDialogTitle => 'Відкрити як';

  @override
  String get mimeTypeText => 'Текст';

  @override
  String get mimeTypeImage => 'Зображення';

  @override
  String get mimeTypeVideo => 'Відео';

  @override
  String get mimeTypeAudio => 'Аудіо';

  @override
  String get mimeTypeArchive => 'Архів';

  @override
  String get mimeTypeOther => 'Інше';

  @override
  String get scanningSubfoldersForMedia =>
      'Сканування папок на наявність медіа…';

  @override
  String get noMediaFilesFoundRecursive =>
      'Медіафайлів у цій папці та підпапках не знайдено';

  @override
  String failedToScanSubfolders(String error) {
    return 'Не вдалося просканувати підпапки: $error';
  }

  @override
  String scanningSubfoldersForMediaProgress(int count) {
    return 'Сканування підпапок на наявність медіа… перевірено: $count';
  }

  @override
  String get mediaScanCancelled => 'Сканування медіа скасовано';

  @override
  String get mediaScanLimitReached =>
      'Сканування зупинено після багатьох папок. Медіа не знайдено.';

  @override
  String get noAppFoundForFileType =>
      'Не знайдено програми для цього типу файлу';

  @override
  String couldNotOpenFile(String name) {
    return 'Не вдалося відкрити \"$name\"';
  }

  @override
  String get couldNotShareFiles => 'Не вдалося поділитися вибраними файлами';

  @override
  String get readOnlyCantMove =>
      'Контейнер лише для читання — елементи не можна перемістити.';

  @override
  String get readOnlyCantPaste =>
      'Контейнер лише для читання — елементи не можна вставити.';

  @override
  String get clipboardSourceInvalid => 'Джерело буфера обміну недійсне';

  @override
  String get crossContainerPasteNotConfigured =>
      'Вставка між різними сховищами не налаштована.';

  @override
  String get crossContainerPasteRequiresBothMounted =>
      'Обидва контейнери мають залишатися змонтованими, щоб вставляти між ними.';

  @override
  String get readOnlyCantDelete =>
      'Контейнер лише для читання — елементи не можна видалити.';

  @override
  String exportedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Експортовано $count файлів',
      many: 'Експортовано $count файлів',
      few: 'Експортовано $count файли',
      one: 'Експортовано 1 файл',
    );
    return '$_temp0';
  }

  @override
  String get exportCancelledOrFailed =>
      'Експорт скасовано або завершено з помилкою';

  @override
  String get deleteOriginalTitle => 'Видалити оригінал?';

  @override
  String get deleteOriginalFolderMessage =>
      'Імпортовано. Видалити оригінальну папку з пристрою?';

  @override
  String get deleteOriginalFilesMessage =>
      'Імпортовано. Видалити оригінальні файли з пристрою?';

  @override
  String get keepOriginal => 'Залишити оригінал';

  @override
  String get deleteOriginalButton => 'Видалити оригінал';

  @override
  String deletedOriginalCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Видалено $count оригінальних елементів',
      many: 'Видалено $count оригінальних елементів',
      few: 'Видалено $count оригінальні елементи',
      one: 'Видалено 1 оригінальний елемент',
    );
    return '$_temp0';
  }

  @override
  String get couldNotDeleteOriginals =>
      'Не вдалося безпечно видалити оригінал(и)';

  @override
  String get videoCapturedEncrypted => 'Відео збережено';

  @override
  String get photoCapturedEncrypted => 'Фото збережено';

  @override
  String cameraCaptureFailed(String type) {
    return 'Помилка камери: $type';
  }

  @override
  String extractAllFilesToFolder(String folder) {
    return 'Видобути всі файли до папки \"$folder\"?';
  }

  @override
  String get extract => 'Видобути';

  @override
  String extractedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Видобуто $count файлів',
      many: 'Видобуто $count файлів',
      few: 'Видобуто $count файли',
      one: 'Видобуто 1 файл',
    );
    return '$_temp0';
  }

  @override
  String failedToExtractGeneric(String type) {
    return 'Помилка видобування: $type';
  }

  @override
  String get archiveSelectionAction => 'Архівувати';

  @override
  String get createArchiveTitle => 'Створити архів';

  @override
  String failedToArchiveGeneric(String type) {
    return 'Не вдалося створити архів: $type';
  }

  @override
  String get createArchiveEncryptFilenames => 'Шифрувати імена файлів';

  @override
  String get closeSearchTooltip => 'Закрити пошук';

  @override
  String get searchInThisFolderTooltip => 'Шукати в цій папці';

  @override
  String get playMediaHereTooltip => 'Відтворити медіа тут';

  @override
  String get rootFolderLabel => 'Корінь';

  @override
  String folderPickerFailed(String error) {
    return 'Помилка вибору папки: $error';
  }

  @override
  String get addAVaultTitle => 'Додати сховище';

  @override
  String get selectEmptyDestinationFolderFirst =>
      'Спочатку виберіть порожню папку призначення';

  @override
  String get passwordRequired => 'Необхідно ввести пароль';

  @override
  String get vaultCreatedSuccessfully => 'Сховище успішно створено.';

  @override
  String get vaultCreationFailedEmptyFolder =>
      'Не вдалося створити сховище — папка має бути порожньою.';

  @override
  String get unknownErrorOccurred => 'Виникла невідома помилка';

  @override
  String get containerNameRequired => 'Необхідно вказати назву контейнера';

  @override
  String get enterValidSizeGreaterThanZero => 'Введіть розмір більше 0';

  @override
  String get passwordOrKeyfileRequired =>
      'Потрібен пароль або принаймні один ключовий файл';

  @override
  String get standardVolumePasswordsDoNotMatch =>
      'Паролі стандартного тома не збігаються';

  @override
  String get hiddenVolumePasswordsDoNotMatch =>
      'Паролі прихованого тома не збігаються';

  @override
  String get containerFileCreatedSuccessfully =>
      'Файл контейнера успішно створено.';

  @override
  String get containerCreationCancelledOrFailed =>
      'Створення контейнера скасовано або завершилося помилкою.';

  @override
  String insufficientSpaceForContainer(String needed, String available) {
    return 'Недостатньо вільного місця. Потрібно $needed, доступно $available.';
  }

  @override
  String get vaultKindContainerFile => 'Файл контейнера';

  @override
  String get vaultKindFolderVault => 'Захищена папка';

  @override
  String get formatFileSystemLabel => 'Файлова система тома';

  @override
  String get containerFormatLabel => 'Формат контейнера';

  @override
  String get fileNameLabel => 'Ім\'я файлу';

  @override
  String get containerSizeLabel => 'Розмір контейнера';

  @override
  String get unitLabel => 'Одиниця';

  @override
  String get passwordFieldLabel => 'Пароль';

  @override
  String get confirmPasswordFieldLabelTitleCase => 'Підтвердження пароля';

  @override
  String get hiddenVolumeHeader => 'Прихований том';

  @override
  String get createHiddenVolumeToggleTitle => 'Створити прихований том';

  @override
  String get createInvisibleSecondaryVolume =>
      'Створити невидимий вторинний том';

  @override
  String get setOuterPasswordFirstToEnable =>
      'Спочатку вкажіть пароль зовнішнього тома';

  @override
  String get hiddenPasswordLabel => 'Пароль прихованого тома';

  @override
  String get confirmHiddenPasswordLabel =>
      'Підтвердження пароля прихованого тома';

  @override
  String get hiddenSizeLabel => 'Розмір прихованого тома';

  @override
  String get unitMbMegabytes => 'МБ (Мегабайти)';

  @override
  String get unitGbGigabytes => 'ГБ (Гігабайти)';

  @override
  String get hiddenFileSystemLabel => 'Файлова система прихованого тома';

  @override
  String get vaultFormatLabel => 'Формат сховища';

  @override
  String get gocryptfsCipherLabel => 'Шифр вмісту';

  @override
  String get gocryptfsNamesRandomIvOption =>
      'Випадковий для кожної папки (за замовчуванням)';

  @override
  String get gocryptfsNamesDeterministicOption =>
      'Детермінований (для синхронізованих папок)';

  @override
  String get cryfsCipherLabel => 'Шифр вмісту';

  @override
  String get cryfsBlockSizeLabel => 'Розмір блоку';

  @override
  String get destinationFolderLabel => 'Папка призначення';

  @override
  String get selectEmptyFolderLabel => 'Виберіть порожню папку';

  @override
  String get tapToChooseVaultLocation =>
      'Торкніться для вибору місця створення сховища…';

  @override
  String get folderVaultLimitationsNote =>
      'Папкові сховища не підтримують ключові файли, PIM, приховані томи та шифри VeraCrypt/LUKS.';

  @override
  String get createVaultButton => 'Створити сховище';

  @override
  String get createContainerButton => 'Створити контейнер';

  @override
  String get vaultCreationInProgressWait =>
      'Триває створення сховища. Зачекайте, будь ласка.';

  @override
  String get containerCreationInProgressWait =>
      'Триває створення контейнера. Зачекайте, будь ласка.';

  @override
  String get createEncryptedVaultTitle => 'Створити зашифроване сховище';

  @override
  String get createEncryptedContainerTitle => 'Створити зашифрований контейнер';

  @override
  String get unitMbShort => 'МБ';

  @override
  String get unitGbShort => 'ГБ';

  @override
  String get couldNotReadDriveCapacity =>
      'Не вдалося визначити розмір накопичувача — введіть вручну.';

  @override
  String get selectUsbDriveFirst => 'Спочатку виберіть USB-накопичувач';

  @override
  String eraseDeviceTitle(String name) {
    return 'Стерти \"$name\"?';
  }

  @override
  String get eraseDeviceMessage =>
      'Назавжди стирає все на цьому USB-диску й замінює його новим зашифрованим контейнером. Це неможливо скасувати.';

  @override
  String get eraseAndCreateButton => 'Стерти та створити';

  @override
  String get usbPermissionRequiredToContinue =>
      'Для продовження потрібен дозвіл на доступ до USB';

  @override
  String get usbContainerCreatedSnack =>
      'USB-контейнер створено. Використовуйте \"Змонтувати USB-диск\" для відкриття.';

  @override
  String get usbContainerCreationFailed => 'Не вдалося створити USB-контейнер.';

  @override
  String get formattingErasesEverythingWarning =>
      'Форматування стирає все на диску.';

  @override
  String get selectUsbDriveLabel => 'Виберіть USB-диск';

  @override
  String get noUsbStorageDetected => 'USB-накопичувачів не виявлено';

  @override
  String get connectOtgDriveToFormat =>
      'Підключіть OTG-накопичувач для форматування';

  @override
  String get refreshListButton => 'Оновити список';

  @override
  String get readyToFormat => 'Готовий до форматування';

  @override
  String get permissionRequired => 'Потрібен дозвіл';

  @override
  String get readingDriveCapacity => 'Визначення місткості диска…';

  @override
  String get mustNotExceedDriveCapacity =>
      'Не повинен перевищувати реальну місткість накопичувача.';

  @override
  String get quickFormatTitle => 'Швидке форматування';

  @override
  String get quickFormatDescription =>
      'Пропускає заповнення нулями. Швидше, але старі дані не стираються безпечно.';

  @override
  String get eraseAndCreateContainerButton => 'Стерти та створити контейнер';

  @override
  String get usbContainerCreationInProgressWait =>
      'Створення контейнера триває. Зачекайте, будь ласка.';

  @override
  String get formatUsbDriveScreenTitle => 'Форматувати USB-диск';

  @override
  String get playlistTransitionAnimationLabel => 'Анімація переходів списку';

  @override
  String get playlistTransitionSlideLabel => 'Зсув (за замовчуванням)';

  @override
  String get playlistTransitionFadeLabel => 'Згасання';

  @override
  String get playlistTransitionZoomLabel => 'Масштабування';

  @override
  String get playlistTransitionDepthLabel => 'Глибина';

  @override
  String get playlistTransitionCubeLabel => '3D Куб';

  @override
  String get playlistTransitionFlipLabel => '3D Перегортання';

  @override
  String get useBackupHeaderToggleTitle =>
      'Використовувати резервний заголовок';

  @override
  String get useBackupHeaderToggleSubtitle =>
      'Використати резервний заголовок у кінці тому, якщо основний пошкоджено.';

  @override
  String get keepCurrentOption => 'Зберегти поточний';

  @override
  String get toolExpandVolumeSubtitle =>
      'Збільшити стандартний том, як Volume Expander на комп\'ютері';

  @override
  String get luksToolsExpandNote =>
      'Спершу створіть резервну копію контейнера. Підтримуються LUKS1 і LUKS2. NTFS та ext2/3/4 можна розширити на місці, FAT і exFAT — ні. Додане місце можна заповнити зашифрованими нулями. Ключовий файл замінює пароль.';

  @override
  String get bitlockerToolsExpandNote =>
      'Спершу створіть резервну копію контейнера. Це переписує метадані BitLocker, щоб охопити додане місце; спершу перевірте на копії. Працює з повністю зашифрованими томами BitLocker (Windows 7 і новіші) як необроблений файл або всередині фіксованого чи динамічного VHD/VHDX. Для образів дисків введіть новий загальний розмір; віртуальний диск і його останній розділ (MBR або GPT) теж збільшуються, тож розділ BitLocker має бути останнім. BitLocker To Go і шифрування лише використаного місця не підтримуються. NTFS можна розширити на місці, FAT і exFAT — ні. Додане місце можна заповнити зашифрованими нулями. Розблокуйте паролем або 48-цифровим ключем відновлення.';

  @override
  String get bitlockerToolsPasswordLabel => 'Пароль або ключ відновлення';

  @override
  String get toolHiddenInExistingTitle => 'Додати прихований том';

  @override
  String get toolHiddenInExistingSubtitle =>
      'Створити прихований том усередині наявного стандартного тому';

  @override
  String get vcToolsNoContainer => 'Контейнер не вибрано';

  @override
  String get vcToolsPasswordLabel => 'Пароль тому';

  @override
  String get vcToolsPimLabel => 'PIM (необов’язково)';

  @override
  String get vcToolsInitFreeSpace => 'Ініціалізувати новий простір';

  @override
  String get vcToolsInitFreeSpaceHint =>
      'Заповнює додане місце зашифрованими даними, щоб його не можна було відрізнити від решти. Вимкніть для швидкого розширення.';

  @override
  String get vcToolsExpandAction => 'Розширити том';

  @override
  String get vcToolsExpandNote =>
      'Спершу збільшується контейнер, потім файлова система займає нове місце, якщо це можливо (NTFS, ext2/3/4). FAT і exFAT не можна розширити на місці; нове місце залишається нерозподіленим. Спершу створіть резервну копію.';

  @override
  String get vcToolsExpandDone => 'Том розширено';

  @override
  String get vcToolsGrowFsToggle => 'Також розширити файлову систему';

  @override
  String get vcToolsGrowFsToggleHint =>
      'Дозволяє томам NTFS та ext2/3/4 одразу використовувати нове місце без переформатування.';

  @override
  String get vcToolsGrowFsOnlyAction => 'Лише розширити файлову систему';

  @override
  String get vcToolsFsGrown =>
      'Файлову систему розширено: додатковий простір готовий до використання.';

  @override
  String get vcToolsFsAlreadyFills => 'Файлова система вже займає весь том.';

  @override
  String get vcToolsFsUnsupported =>
      'Цю файлову систему не можна розширити на місці (FAT, exFAT). Нове місце залишається нерозподіленим до переформатування; спершу створіть резервну копію файлів.';

  @override
  String get vcToolsFsBusy =>
      'Деякі файли ще відкриті. Закрийте їх, заблокуйте том і повторіть «Лише розширити файлову систему».';

  @override
  String get vcToolsFsNeedsCheck =>
      'Файлову систему потрібно перевірити. Запустіть «Перевірка та відновлення», потім скористайтеся «Лише розширити файлову систему».';

  @override
  String get vcToolsFsFailed =>
      'Не вдалося розширити файлову систему. Сам том розширено; перед використанням запустіть «Перевірка та відновлення».';

  @override
  String get vcToolsAnalyzeAction => 'Перевірити вільне місце';

  @override
  String get vcToolsMaxHidden => 'Максимально можливий прихований том';

  @override
  String get vcToolsNoRoom =>
      'Немає місця для прихованого тому: кінець зовнішнього тому зайнятий.';

  @override
  String get vcToolsHiddenSizeLabel => 'Розмір прихованого тому (МіБ)';

  @override
  String get vcToolsHiddenPasswordLabel => 'Пароль прихованого тому';

  @override
  String get vcToolsHiddenConfirmLabel => 'Підтвердьте пароль прихованого тому';

  @override
  String get vcToolsHiddenFsLabel => 'Файлова система прихованого тому';

  @override
  String get vcToolsQuickFormat => 'Швидке форматування';

  @override
  String get vcToolsCreateHiddenAction => 'Створити прихований том';

  @override
  String get vcToolsHiddenDone => 'Прихований том створено';

  @override
  String get vcToolsHiddenNote =>
      'Прихований том використовує вільне місце наприкінці зовнішнього тому. Під час запису у зовнішній том завжди монтуйте його із захистом прихованого тому, інакше прихований том може бути перезаписано.';

  @override
  String get vcToolsPasswordsDiffer => 'Паролі не збігаються.';

  @override
  String get vcToolsInvalidSize => 'Введіть коректний розмір.';

  @override
  String get vcToolsCredentialsRequired =>
      'Введіть пароль тому або додайте файл ключа.';

  @override
  String get readOnlyModeLabel => 'Режим лише для читання';

  @override
  String get alwaysOpenReadOnlyLabel => 'Завжди лише для читання';

  @override
  String get changePasswordTitle => 'Змінити пароль';

  @override
  String get confirmNewPasswordLabel => 'Підтвердьте новий пароль';

  @override
  String get mediaDiagnosticsTitle => 'Діагностика медіа';

  @override
  String get textEditorReadOnlyIndicatorLabel => 'Лише читання';

  @override
  String get textEditorCaretScrubberLabel =>
      'Перетягніть ліворуч або праворуч, щоб перемістити курсор';

  @override
  String get textEditorFindTooltip => 'Знайти у файлі';

  @override
  String get textEditorFindHint => 'Знайти';

  @override
  String get textEditorReplaceHint => 'Замінити';

  @override
  String get textEditorToggleReplaceTooltip => 'Перемкнути заміну';

  @override
  String get textEditorPreviousMatchTooltip => 'Попередній збіг';

  @override
  String get textEditorNextMatchTooltip => 'Наступний збіг';

  @override
  String get textEditorCaseSensitiveTooltip => 'Враховувати регістр';

  @override
  String get textEditorRegexTooltip => 'Використовувати регулярний вираз';

  @override
  String get textEditorCloseFindTooltip => 'Закрити пошук';

  @override
  String get textEditorNoMatches => 'Немає результатів';

  @override
  String get textEditorReplaceAllButton => 'Замінити все';

  @override
  String get textEditorMoreActionsTooltip => 'Більше дій';

  @override
  String get textEditorGoToLineMenuItem => 'Перейти до рядка…';

  @override
  String get textEditorGoToStartMenuItem => 'Перейти на початок';

  @override
  String get textEditorGoToEndMenuItem => 'Перейти в кінець';

  @override
  String get textEditorFormatDocumentMenuItem => 'Форматувати документ';

  @override
  String get textEditorMinifyJsonMenuItem => 'Мініфікувати JSON';

  @override
  String get textEditorFormatFailedMessage =>
      'Не вдалося відформатувати цей файл — спочатку перевірте його коректність';

  @override
  String get textEditorGoToLineDialogTitle => 'Перейти до рядка';

  @override
  String get textEditorGoToLineFieldLabel => 'Номер рядка';

  @override
  String textEditorGoToLineHelperText(int maxLine) {
    return '1–$maxLine';
  }

  @override
  String textEditorGoToLineInvalidNumber(int maxLine) {
    return 'Введіть номер рядка від 1 до $maxLine';
  }

  @override
  String get goToLineButton => 'Перейти';

  @override
  String selectionBarSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Вибрано $count елементів',
      many: 'Вибрано $count елементів',
      few: 'Вибрано $count елементи',
      one: 'Вибрано 1 елемент',
    );
    return '$_temp0';
  }

  @override
  String get selectAll => 'Вибрати все';

  @override
  String get deselectAll => 'Зняти виділення';

  @override
  String get layoutModeMasonry => 'Мозаїка';

  @override
  String get conflictResolutionTitle => 'Конфлікт імен файлів';

  @override
  String get replaceExistingFile => 'Замінити наявний файл';

  @override
  String get sortContainersModeManual => 'Вручну (перетягування)';

  @override
  String get sortContainersModeUnlockStatus => 'За станом розблокування';

  @override
  String get sortContainersModeNameAZ => 'За назвою (А–Я)';

  @override
  String get sortContainersModeNameZA => 'За назвою (Я–А)';

  @override
  String get sortContainersModeNewest => 'Спочатку нові';

  @override
  String get sortContainersModeOldest => 'Спочатку старі';

  @override
  String get thumbnailCacheAppCacheLabel => 'Кеш програми';

  @override
  String get thumbnailCacheAppCacheDesc =>
      'Зашифровано в кеші застосунку. Швидко; автоматично очищається, коли бракує місця.';

  @override
  String get thumbnailCacheInContainerLabel => 'Всередині контейнера';

  @override
  String get thumbnailCacheInContainerDesc =>
      'Зберігаються всередині зашифрованого контейнера. Захищено, але запис повільніший.';

  @override
  String get thumbnailCacheHiddenFolderLabel => 'Прихована папка';

  @override
  String get thumbnailCacheHiddenFolderDesc =>
      'Зберігаються у прихованій папці .thumbcache в корені. Автоматично не очищається.';

  @override
  String get thumbnailCacheDisabledLabel => 'Вимкнено';

  @override
  String get thumbnailCacheDisabledDesc =>
      'Без дискового кешу. Мініатюри генеруються щоразу наново.';

  @override
  String get unlockContainerTitle => 'Розблокувати контейнер';

  @override
  String get standardVolumeSlotName => 'Стандартний том';

  @override
  String get passwordLabel => 'Пароль';

  @override
  String get unlockVaultButtonLabel => 'Розблокувати сховище';

  @override
  String get cryfsStorageAccessWarning =>
      'CryFS використовує тисячі невеликих блокових файлів. Без прямого доступу до сховища він значно повільніший.';

  @override
  String get folderVaultStorageAccessWarning =>
      'Прямий доступ до сховища вимкнено. Папкові сховища можуть працювати повільніше.';

  @override
  String get unlockDriveButton => 'Розблокувати диск';

  @override
  String get selectAllAction => 'Вибрати все';

  @override
  String get clearSelectionAction => 'Зняти виділення';

  @override
  String get clearSelectionTooltip => 'Зняти виділення';

  @override
  String get selectionOptionsTooltip => 'Параметри виділення';

  @override
  String get readOnlyContainerTooltip => 'Сховище лише для читання';

  @override
  String get moveAction => 'Перемістити';

  @override
  String get renameAction => 'Перейменувати';

  @override
  String get exportToDeviceAction => 'Експортувати на пристрій';

  @override
  String get openWithAppAction => 'Відкрити через…';

  @override
  String get shareAction => 'Поділитися';

  @override
  String get pinAction => 'Закріпити';

  @override
  String get pinSelectedAction => 'Закріпити вибране';

  @override
  String get unpinAction => 'Відкріпити';

  @override
  String get unpinSelectedAction => 'Відкріпити вибране';

  @override
  String get documentProviderSettingsMenu => 'Налаштування Document Provider';

  @override
  String get exposeAsDocumentProviderMenu => 'Надати доступ до папки';

  @override
  String get searchInThisFolderHint => 'Пошук у цій папці…';

  @override
  String get clearTooltip => 'Очистити';

  @override
  String get backToDashboardTooltip => 'Повернутися до сховищ';

  @override
  String get cancelPasteButton => 'Скасувати вставку';

  @override
  String get cancelImportButton => 'Скасувати імпорт';

  @override
  String get continueButton => 'Продовжити';

  @override
  String get skipButton => 'Пропустити';

  @override
  String get keepBothButton => 'Зберегти обидва';

  @override
  String get clearAllButton => 'Очистити все';

  @override
  String get autoMountWhenUnlocksTitle =>
      'Автомонтування під час відкриття сховища';

  @override
  String get autoMountWhenUnlocksSubtitle =>
      'Автоматично відкривати доступ до цієї папки наступного разу';

  @override
  String get unmountButton => 'Розмонтувати';

  @override
  String get filtersMenuItem => 'Фільтри';

  @override
  String get sortOptionsTooltip => 'Параметри сортування';

  @override
  String get layoutOptionsTooltip => 'Параметри вигляду';

  @override
  String get lockContainerTooltip => 'Заблокувати сховище';

  @override
  String get renameTooltip => 'Перейменувати';

  @override
  String get cancelUpdatingPasswordTooltip => 'Скасувати зміну пароля';

  @override
  String get unlockSettingsButton => 'Розблокувати налаштування';

  @override
  String get updateSavedCredentialsButton => 'Оновити збережені дані';

  @override
  String get verifyCredentialsTitle => 'Перевірка облікових даних';

  @override
  String get verifyButton => 'Перевірити';

  @override
  String get displayNameTitle => 'Назва для відображення';

  @override
  String get containerNameHint => 'Назва контейнера';

  @override
  String get deleteFileDialogTitle => 'Видалити файл?';

  @override
  String get deleteFilePermanentWarning =>
      'Ця дія є остаточною і не може бути скасована.';

  @override
  String get unsavedChangesTitle => 'Незбережені зміни';

  @override
  String get unsavedChangesMessage =>
      'Є незбережені зміни. Зберегти перед закриттям?';

  @override
  String get discardButton => 'Відкинути';

  @override
  String get decryptingFileContent => 'Розшифрування вмісту файлу...';

  @override
  String get cannotOpenFile => 'Не вдалося відкрити файл';

  @override
  String get changesSavedSuccessfully => 'Зміни успішно збережено';

  @override
  String saveFailedWithError(String error) {
    return 'Помилка збереження: $error';
  }

  @override
  String linesCount(int count) {
    return 'Рядків: $count';
  }

  @override
  String charsCount(int count) {
    return 'Символів: $count';
  }

  @override
  String get textEditorDecryptFailedMessage =>
      'Не вдалося розшифрувати файл зі сховища.';

  @override
  String get textEditorInvalidTextFileMessage =>
      'Цей файл не є коректним текстовим документом.';

  @override
  String get textEditorWriteBackFailedMessage =>
      'Не вдалося записати файл назад у сховище.';

  @override
  String get markdownViewerPreviewTooltip => 'Попередній перегляд';

  @override
  String get markdownEmptyPreviewMessage =>
      'Поки що немає вмісту для попереднього перегляду.';

  @override
  String get backTooltip => 'Назад';

  @override
  String get forwardTooltip => 'Вперед';

  @override
  String get reloadTooltip => 'Перезавантажити';

  @override
  String get optionsTooltip => 'Опції';

  @override
  String get htmlViewerErrorTitle => 'Неможливо відобразити сторінку';

  @override
  String get htmlViewerLoadFailedMessage => 'Не вдалося завантажити файл';

  @override
  String get enableJavaScriptDialogTitle => 'Увімкнути JavaScript?';

  @override
  String get enableJavaScriptDialogMessage =>
      'Сторінка зможе виконувати власні локальні скрипти. Доступу до мережі вона, як і раніше, не матиме.';

  @override
  String get disableJavaScriptMenu => 'Вимкнути JavaScript';

  @override
  String get enableJavaScriptMenu => 'Увімкнути JavaScript';

  @override
  String get enterFullscreenMenu => 'На весь екран';

  @override
  String get thisFolderMenu => 'Ця папка';

  @override
  String get allInclSubfoldersMenu => 'Усе (разом із підпапками)';

  @override
  String get disableShuffleMenu => 'Вимкнути перемішування';

  @override
  String get shufflePlaylistMenu => 'Перемішати список';

  @override
  String get playlistOptionsTooltip => 'Параметри списку';

  @override
  String get screenOrientationMenu => 'Орієнтація екрана';

  @override
  String get playlistTransitionMenu => 'Перехід списку';

  @override
  String get renameFileMenu => 'Перейменувати файл';

  @override
  String get deleteFileMenu => 'Видалити файл';

  @override
  String get thumbnailCarouselTooltip => 'Карусель мініатюр';

  @override
  String get advancedSettingsTooltip => 'Розширені налаштування';

  @override
  String get previousTooltip => 'Попередній';

  @override
  String get nextTooltip => 'Наступний';

  @override
  String get diagnosticsCopiedToClipboard => 'Діагностику скопійовано в буфер';

  @override
  String get diagnosticsErrorLabel => 'Помилка';

  @override
  String get diagnosticsStateBuffering => 'Буферизація';

  @override
  String get diagnosticsStatePlaying => 'Відтворення';

  @override
  String get diagnosticsStatePaused => 'Пауза';

  @override
  String get rotate90Label => 'Повернути на 90°';

  @override
  String get imageFitModeLabel => 'Режим масштабування';

  @override
  String get slideshowDelayLabel => 'Затримка слайд-шоу';

  @override
  String get playbackSpeedLabel => 'Швидкість відтворення';

  @override
  String get subtitlesLabel => 'Субтитри';

  @override
  String get playbackSettingsTitle => 'Налаштування відтворення';

  @override
  String get imageFitContain => 'Вписати';

  @override
  String get imageFitWidth => 'За шириною';

  @override
  String get imageFitHeight => 'За висотою';

  @override
  String nSecondsDelay(int n) {
    return '$n секунд';
  }

  @override
  String playbackSpeedNormal(String speed) {
    return '${speed}x (Звичайна)';
  }

  @override
  String playbackSpeedValue(String speed) {
    return '${speed}x';
  }

  @override
  String slideshowDelaySecondsValue(int seconds) {
    return '$seconds с';
  }

  @override
  String rotationDegreesValue(int degrees) {
    return '$degrees°';
  }

  @override
  String get sourceCodeTooltip => 'Вихідний код';

  @override
  String get donateTooltip => 'Підтримати проект';

  @override
  String get shareAppTooltip => 'Поділитися програмою';

  @override
  String get resetToDefaultsTooltip => 'Скинути до початкових';

  @override
  String get staticLabel => 'Статично';

  @override
  String get unmuteTooltip => 'Увімкнути звук';

  @override
  String get muteTooltip => 'Вимкнути звук';

  @override
  String get clearThumbnailCacheDialogTitle => 'Очистити кеш мініатюр?';

  @override
  String get clearThumbnailCacheDialogMessage =>
      'Видаляє кешовані мініатюри цього сховища. Вони створюються знову під час перегляду медіа.';

  @override
  String get clearCacheButton => 'Очистити кеш';

  @override
  String get appCacheClearedUnlockMessage =>
      'Кеш програми очищено. Відкрийте контейнер для очищення внутрішнього кешу.';

  @override
  String get allThumbnailCachesClearedMessage =>
      'Усі кеші мініатюр успішно очищено.';

  @override
  String get appCacheClearedContainerFailedMessage =>
      'Кеш програми очищено, але не вдалося очистити кеш усередині контейнера.';

  @override
  String get failedToClearThumbnailCachesMessage =>
      'Не вдалося очистити кеші мініатюр.';

  @override
  String get authenticateToModifySettingsPrompt =>
      'Підтвердьте особу для зміни налаштувань';

  @override
  String get usbVaultSettingsTitle => 'Налаштування USB-сховища';

  @override
  String get vaultSettingsTitle => 'Налаштування сховища';

  @override
  String get generalSectionHeader => 'Загальні';

  @override
  String get securityCredentialsSectionHeader => 'Безпека та облікові дані';

  @override
  String get securityOptionsLockedTitle => 'Параметри безпеки заблоковано';

  @override
  String get authenticateOriginalCredentialsMessage =>
      'Щоб змінити налаштування безпеки, автентифікуйтеся за допомогою початкових облікових даних.';

  @override
  String get unlockCredentialsLabel => 'Спосіб розблокування';

  @override
  String get unavailableSuffixLabel => '(Недоступно)';

  @override
  String get patternSetupRequiredBeforeSaving =>
      'Встановіть графічний ключ перед збереженням.';

  @override
  String get changePatternButton => 'Змінити ключ';

  @override
  String get setPatternButton => 'Встановити ключ';

  @override
  String get cacheDerivedKeyLabel => 'Кешувати похідний ключ';

  @override
  String get cryfsSkipScryptKdfSubtitle =>
      'Пропускати scrypt KDF наступного разу (ключ у Keystore)';

  @override
  String get reuseKeyMaterialKeystoreSubtitle =>
      'Повторно використовувати ключ із Android Keystore';

  @override
  String nDays(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count днів',
      many: '$count днів',
      few: '$count дні',
      one: '1 день',
    );
    return '$_temp0';
  }

  @override
  String get cacheDerivedKeyLifetimeTitle =>
      'Тривалість зберігання ключа в кеші';

  @override
  String get cacheDerivedKeyLifetimeNever => 'До вимкнення вручну';

  @override
  String cacheDerivedKeyLifetimeExpiresOn(String date) {
    return 'Буде автоматично видалено $date';
  }

  @override
  String get pinAlgorithmSkipAutoDetectSubtitle =>
      'Закріпити алгоритм для пропуску автовизначення під час відкриття.';

  @override
  String get changeContainerPasswordTitle => 'Змінити пароль контейнера';

  @override
  String get bitlockerCredentialsChangeNotSupportedMessage =>
      'Облікові дані BitLocker тут змінити не можна. Скористайтеся «Керування BitLocker» у Windows.';

  @override
  String get systemIntegrationSectionHeader => 'Система та інтеграція';

  @override
  String get autoLockDurationLabel => 'Час автоблокування';

  @override
  String get neverAutoLockOptionSubtitle =>
      'Залишається відкритим, навіть коли програма блокується або вимикається екран';

  @override
  String get defaultAutoLockOptionSubtitle =>
      'Використовує налаштування автоблокування програми та блокування екрана';

  @override
  String get exposeContentToFilePickerSubtitle =>
      'Надавати доступ системному провіднику під час розблокування';

  @override
  String get thumbnailStorageSectionHeader => 'Зберігання мініатюр';

  @override
  String get cacheModeLabel => 'Режим кешування';

  @override
  String get useGlobalDefaultSubtitle =>
      'Використовувати загальне налаштування';

  @override
  String get thumbnailQualityLabel => 'Якість мініатюр';

  @override
  String get clearThumbnailCacheTitle => 'Очистити кеш мініатюр';

  @override
  String get vaultInformationSectionHeader => 'Інформація про сховище';

  @override
  String get vaultInformationTileTitle => 'Відомості про сховище';

  @override
  String get vaultInfoLocationLabel => 'Розташування';

  @override
  String get vaultInfoRequiresUnlockTitle => 'Потрібне розблокування';

  @override
  String get vaultInfoRequiresUnlockMessage =>
      'Розблокуйте це сховище, щоб переглянути технічні відомості.';

  @override
  String get vaultInfoLoadFailedTitle =>
      'Не вдалося завантажити інформацію про сховище';

  @override
  String get vaultInfoLoadFailedMessage =>
      'Сталася помилка під час зчитування відомостей сховища.';

  @override
  String get vaultInfoVolumeSizeLabel => 'Розмір тому';

  @override
  String get vaultInfoFileSystemLabel => 'Файлова система';

  @override
  String get vaultInfoReadOnlyLabel => 'Лише для читання';

  @override
  String get vaultInfoLuksVersionLabel => 'Версія LUKS';

  @override
  String get vaultInfoSectorSizeLabel => 'Розмір сектора';

  @override
  String get vaultInfoVaultFormatLabel => 'Формат сховища';

  @override
  String get vaultInfoCipherComboLabel => 'Комбінація шифрів';

  @override
  String get vaultInfoShorteningThresholdLabel =>
      'Поріг скорочення імен файлів';

  @override
  String get vaultInfoFormatVersionLabel => 'Версія формату';

  @override
  String get vaultInfoContentCipherLabel => 'Шифр вмісту';

  @override
  String get vaultInfoFilenameEncryptionLabel => 'Імена файлів';

  @override
  String get vaultInfoPlaintextNamesValue => 'Відкритий текст';

  @override
  String get vaultInfoEncryptedNamesValue => 'Зашифровані';

  @override
  String get vaultInfoBlockCipherLabel => 'Блочний шифр';

  @override
  String get vaultInfoCreatedWithVersionLabel => 'Створено у версії';

  @override
  String get vaultInfoLastOpenedWithVersionLabel =>
      'Востаннє відкрито у версії';

  @override
  String get vaultInfoYesValue => 'Так';

  @override
  String get vaultInfoNoValue => 'Ні';

  @override
  String get vaultInfoBitlockerNote =>
      'Метадані заголовка BitLocker не аналізуються, тому відомості про шифр і версію недоступні.';

  @override
  String get patternSetupRequiredAboveBeforeSaving =>
      'Налаштуйте графічний ключ вище перед збереженням.';

  @override
  String get passwordOrCacheDerivedKeyRequiredMessage =>
      'Цей спосіб розблокування потребує пароля або «Кешувати похідний ключ» разом із ключовими файлами.';

  @override
  String get saveConfigurationButton => 'Зберегти конфігурацію';

  @override
  String get incorrectPatternError => 'Неправильний графічний ключ';

  @override
  String get verifyPatternTitle => 'Перевірка графічного ключа';

  @override
  String get verificationFailedError => 'Помилка перевірки';

  @override
  String get incorrectCredentialsError => 'Неправильні облікові дані';

  @override
  String get containerPasswordOptionalLabel =>
      'Пароль контейнера (необов\'язково при наявності keyfile)';

  @override
  String get pimOptionalLabel => 'PIM (необов\'язково)';

  @override
  String get usbDriveLockedLabel => 'USB-диск · Заблоковано';

  @override
  String get lockedContainerLabel => 'Заблокований контейнер';

  @override
  String get operationInProgressWaitMessage =>
      'Операція триває. Будь ласка, зачекайте перед блокуванням.';

  @override
  String lockFailedMessage(String errorType) {
    return 'Помилка блокування: $errorType';
  }

  @override
  String get newPasswordOrKeyfilesRequired =>
      'Потрібен новий пароль або ключ. файли.';

  @override
  String get newPasswordsDoNotMatch => 'Нові паролі не збігаються.';

  @override
  String get passwordChangedSuccessfullyMessage => 'Пароль успішно змінено.';

  @override
  String get failedToChangePasswordMessage =>
      'Не вдалося змінити пароль. Перевірте старі дані.';

  @override
  String get currentCredentialsSectionHeader => 'Поточні облікові дані';

  @override
  String get oldPasswordLabel => 'Старий пароль';

  @override
  String get oldPimOptionalLabel => 'Старий PIM (необов\'язково)';

  @override
  String get newCredentialsSectionHeader => 'Нові облікові дані';

  @override
  String get newPimOptionalLabel => 'Новий PIM (необов\'язково)';

  @override
  String get noContainersYetTitle => 'Сховищ ще немає';

  @override
  String get dashboardEmptyStateMessage =>
      'Змонтуйте контейнер VeraCrypt, підключіть USB-диск або створіть нове сховище.';

  @override
  String get sortFieldName => 'Назва';

  @override
  String get sortFieldSize => 'Розмір';

  @override
  String get sortFieldType => 'Тип';

  @override
  String get sortFieldDate => 'Дата';

  @override
  String get layoutModeDetailedList => 'Детальний список';

  @override
  String get layoutModeCompactList => 'Компактний список';

  @override
  String get layoutModeGalleryGrid => 'Галерея (сітка)';

  @override
  String get galleryModeAction => 'Галерея';

  @override
  String get galleryModeTooltip => 'Режим галереї';

  @override
  String get optionsAction => 'Параметри';

  @override
  String get optionsActionTooltip => 'Параметри';

  @override
  String get dateToday => 'Сьогодні';

  @override
  String get dateYesterday => 'Вчора';

  @override
  String get dateEarlier => 'Раніше';

  @override
  String get readOnlyCantDeleteTooltip => 'Лише читання — видалення неможливе';

  @override
  String get readOnlyCantMoveTooltip => 'Лише читання — переміщення неможливе';

  @override
  String get readOnlyCantRenameTooltip =>
      'Лише читання — перейменування неможливе';

  @override
  String sizeCalculatingWithBytesLabel(String bytes) {
    return '$bytes (обчислення…)';
  }

  @override
  String get sizeCalculatingLabel => 'обчислення…';

  @override
  String get editSecureItemsToRenameMessage =>
      'Редагуйте захищені записи для їх перейменування';

  @override
  String get vaultItemsCannotBeOpenedExternallyMessage =>
      'Елементи сховища не можна відкривати у сторонніх програмах';

  @override
  String get itemsCannotBeSharedMessage =>
      'Цими елементами не можна поділитися з іншими програмами';

  @override
  String get mountedReadOnlyTooltip => 'Змонтовано лише для читання';

  @override
  String get readOnlyBadgeAbbreviation => 'RO';

  @override
  String freeSpaceLabel(String bytes) {
    return 'вільно $bytes';
  }

  @override
  String get filteredLabel => 'відфільтровано';

  @override
  String statsFolderCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count папок',
      many: '$count папок',
      few: '$count папки',
      one: '1 папка',
    );
    return '$_temp0';
  }

  @override
  String statsFileCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count файлів',
      many: '$count файлів',
      few: '$count файли',
      one: '1 файл',
    );
    return '$_temp0';
  }

  @override
  String get filterAllFilesOption => 'Усі файли';

  @override
  String get filterImagesOption => 'Зображення';

  @override
  String get filterVideosOption => 'Відео';

  @override
  String get filterAudioOption => 'Аудіо';

  @override
  String get filterDocumentsOption => 'Документи';

  @override
  String get folderExposedAsStorageExplanation =>
      'Цю папку відкрито як місце зберігання, тож інші застосунки можуть переглядати її файли.';

  @override
  String conflictItemsAlreadyExistTitle(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count елементів уже існують',
      many: '$count елементів уже існують',
      few: '$count елементи вже існують',
      one: '1 елемент уже існує',
    );
    return '$_temp0';
  }

  @override
  String get conflictResolutionSubtitle =>
      'Виберіть дію для кожного елемента або застосуйте одну до всіх.';

  @override
  String get skipAllChipLabel => 'Пропустити всі';

  @override
  String get overwriteAllChipLabel => 'Перезаписати всі';

  @override
  String get overwriteItemDropdownLabel => 'Перезаписати';

  @override
  String get overwriteFolderDropdownLabel => 'Перезаписати папку';

  @override
  String get fileOpsTransfersInProgressTitle => 'Операції передачі';

  @override
  String get fileOpsRecentTransfersTitle => 'Останні передачі';

  @override
  String get fileOpsNoRecentTransfersMessage => 'Немає недавніх передач';

  @override
  String get fileOpsNoRecentTransfersSubtitle =>
      'Операції копіювання, переміщення та видалення відображатимуться тут під час виконання.';

  @override
  String fileOpsShowDetailsLabel(num count) {
    return 'Показати деталі';
  }

  @override
  String get fileOpsDismissTooltip => 'Закрити';

  @override
  String fileOpsItemsFailedLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Не вдалося обробити $count елементів:',
      many: 'Не вдалося обробити $count елементів:',
      few: 'Не вдалося обробити $count елементи:',
      one: 'Не вдалося обробити 1 елемент:',
    );
    return '$_temp0';
  }

  @override
  String fileOpsMoreItemsLabel(num count) {
    return '+ ще $count';
  }

  @override
  String get transferActivityTooltip => 'Передавання файлів';

  @override
  String fileOpsSpeedLabel(String speed) {
    return '$speed/с';
  }

  @override
  String fileOpsEtaLabel(String time) {
    return 'Залишилося ~$time';
  }

  @override
  String archiveErrorReadingFile(String error) {
    return 'Помилка читання файлу: $error';
  }

  @override
  String get archivePreviewNotAvailableMessage =>
      'Попередній перегляд недоступний для цього типу файлу.';

  @override
  String get avifFailedToRenderMessage => 'Не вдалося відтворити AVIF';

  @override
  String get encryptedImageLoadFailedMessage =>
      'Не вдалося завантажити зашифроване зображення';

  @override
  String encryptedImageLoadFailedWithReasonMessage(String error) {
    return 'Не вдалося завантажити зображення: $error';
  }

  @override
  String get imagePreviewTooLargeMessage =>
      'Це зображення завелике для попереднього перегляду';

  @override
  String get imagePreviewOutOfMemoryMessage =>
      'Недостатньо пам\'яті для перегляду цього зображення. Закрийте інші застосунки й повторіть спробу.';

  @override
  String get invalidOrCorruptedImageMessage =>
      'Недійсний або пошкоджений формат зображення.';

  @override
  String mediaViewerPlaylistPositionLabel(num current, num total) {
    return '$current з $total';
  }

  @override
  String mediaViewerPlaylistPositionScanningLabel(num current, num total) {
    return '$current з $total · сканування…';
  }

  @override
  String get mediaViewerScanningLabel => 'Сканування…';

  @override
  String get mediaFileDeletedMessage => 'Файл успішно видалено';

  @override
  String get mediaFileDeleteFailedMessage => 'Не вдалося видалити файл';

  @override
  String get mediaFileRenamedMessage => 'Файл успішно перейменовано';

  @override
  String get aboutScreenTitle => 'Про програму';

  @override
  String get couldNotOpenLinkMessage => 'Не вдалося відкрити посилання';

  @override
  String get fileManagerSettingsTitle => 'Налаштування файлового менеджера';

  @override
  String get showMediaThumbnailsLabel => 'Показувати мініатюри медіа';

  @override
  String get showMediaThumbnailsDesc =>
      'Показувати мініатюри зображень і відео в режимі списку';

  @override
  String get showFileNamesLabel => 'Показувати назви файлів';

  @override
  String get showFileNamesDesc =>
      'Відображати текстові підписи під елементами в сітці';

  @override
  String get showBreadcrumbBarLabel => 'Показувати рядок шляху';

  @override
  String get showBreadcrumbBarDesc => 'Панель навігації по папках угорі';

  @override
  String get showStatsBarLabel => 'Показувати рядок статистики';

  @override
  String get showStatsBarDesc =>
      'Інформація про кількість файлів та вільне місце';

  @override
  String get autoStartPlaylistModeLabel => 'Автозапуск режиму списку';

  @override
  String get autoStartPlaylistModeDesc =>
      'Починати в режимі плейлиста під час відкриття медіафайлу';

  @override
  String get showPlaylistCarouselLabel => 'Показувати карусель списку';

  @override
  String get pauseLabel => 'Пауза';

  @override
  String get playLabel => 'Відтворити';

  @override
  String get emptyFolderTitle => 'Порожня папка';

  @override
  String get emptyFolderMessage =>
      'Використовуйте дію \"Додати\" для створення файлів або імпорту з пристрою.';

  @override
  String get noResultsTitle => 'Нічого не знайдено';

  @override
  String noResultsForQueryMessage(String query) {
    return 'У цій папці немає збігів за запитом \"$query\".';
  }

  @override
  String get playlistScrollModeMenu => 'Режим прокручування списку';

  @override
  String get playlistScrollHorizontalLabel => 'Горизонтальний';

  @override
  String get playlistScrollVerticalPageLabel => 'Вертикальний (посторінково)';

  @override
  String get playlistScrollVerticalContinuousLabel =>
      'Вертикальний (безперервно)';

  @override
  String get redoTooltip => 'Повторити';

  @override
  String get autosavingLabel => 'Автозбереження…';

  @override
  String get savingLabel => 'Збереження…';

  @override
  String cameraDisconnectedError(String message) {
    return 'Камеру відключено: $message';
  }

  @override
  String get unknownErrorFallback => 'невідома помилка';

  @override
  String get panoramaModeWide => 'Широкий';

  @override
  String get panoramaStitching => 'Об’єднання панорами…';

  @override
  String panoramaShotCount(int count) {
    return 'Знімки: $count';
  }

  @override
  String get panoramaWaitingForMotionSensor => 'Очікування датчика руху…';

  @override
  String get panoramaStartSphereHint =>
      'Натисніть кнопку затвора, потім наведіть її на кожну точку';

  @override
  String get panoramaStartWideHint =>
      'Натисніть кнопку затвора, потім плавно повертайте телефон';

  @override
  String get panoramaHoldStillHint => 'Не рухайтеся…';

  @override
  String get panoramaKeepVerticallyAlignedHint =>
      'Тримайте вертикальне вирівнювання';

  @override
  String get panoramaKeepLevelHint => 'Тримайте телефон рівно';

  @override
  String get panoramaAimAtDotOrHoldStillHint =>
      'Наведіть на точку (або не рухайтеся для зйомки)';

  @override
  String get panoramaSlowDownHint => 'Рухайтеся повільніше';

  @override
  String get panoramaAimAtDotHint => 'Наведіть на точку';

  @override
  String panoramaFollowLineHint(String done) {
    return 'Дотримуйтеся лінії — натисніть «$done», щоб завершити';
  }

  @override
  String get panoramaNoMotionSensorError =>
      'На цьому пристрої немає датчика руху для панорамної зйомки';

  @override
  String get panoramaRearCameraRequiredError =>
      'Для панорам потрібна задня камера';

  @override
  String get panoramaNotEnoughPhotosError =>
      'Недостатньо фото. Продовжуйте рух ще трохи.';

  @override
  String get panoramaStitchFailedError => 'Не вдалося об’єднати панораму';

  @override
  String get cameraPermissionsRequiredMessage =>
      'Потрібні дозволи на камеру та мікрофон.';

  @override
  String cameraErrorMessage(String error) {
    return 'Помилка камери: $error';
  }

  @override
  String get cameraPhotoCaptureFailedMessage => 'Не вдалося зробити фото';

  @override
  String get cameraRecordingFailedMessage => 'Помилка запису відео';

  @override
  String cameraRecordingFailedWithReasonMessage(String error) {
    return 'Помилка запису: $error';
  }

  @override
  String get cameraRecordingTooShortMessage =>
      'Запис занадто короткий для збереження';

  @override
  String get cameraCouldNotSaveRecordingMessage => 'Не вдалося зберегти запис';

  @override
  String get cameraCouldNotSaveCaptureMessage =>
      'Не вдалося зберегти знімок. Він залишився доступним для повторної спроби.';

  @override
  String get cameraNotEnoughVaultSpaceMessage =>
      'Недостатньо місця у сховищі. Звільніть місце й повторіть спробу.';

  @override
  String cameraCouldNotSaveRecordingWithReasonMessage(String error) {
    return 'Не вдалося зберегти запис: $error';
  }

  @override
  String get aboutApplicationSectionHeader => 'Програма';

  @override
  String get aboutTagline =>
      'Вільне · Відкрите · Автономне зашифроване сховище';

  @override
  String get aboutVersionTitle => 'Версія';

  @override
  String aboutVersionSubtitle(String version) {
    return 'v$version · Торкніться, щоб скопіювати версію для звіту';
  }

  @override
  String get aboutWhatsNewTitle => 'Що нового';

  @override
  String get aboutWhatsNewSubtitle => 'Останні зміни та примітки до випуску';

  @override
  String get aboutPrivacySecurityTitle => 'Конфіденційність і безпека';

  @override
  String get aboutPrivacySecuritySubtitleDesktop =>
      'Без телеметрії, дешифрування відбувається в пам\'яті';

  @override
  String get aboutPrivacySheetSubtitleDesktop =>
      'Без телеметрії, дешифрування в пам\'яті та що система все ж може зберігати';

  @override
  String get aboutPrivacySecuritySubtitle =>
      'Без доступу до мережі, дешифрування відбувається в пам\'яті';

  @override
  String get aboutSupportedFormatsSectionHeader => 'Підтримувані формати';

  @override
  String get aboutVeraCryptLuksTitle => 'VeraCrypt та LUKS1/2';

  @override
  String get aboutVeraCryptLuksSubtitle =>
      'Стандартні та приховані томи, власний PIM, keyfiles, xts-plain64, Argon2id/i';

  @override
  String get aboutBitLockerTitle => 'BitLocker та BitLocker To Go';

  @override
  String get aboutBitLockerSubtitle =>
      'Паролі користувача та 48-значні цифрові ключі відновлення';

  @override
  String get aboutDirectoryVaultsTitle => 'Сховища папок';

  @override
  String get aboutDirectoryVaultsSubtitle =>
      'Cryptomator (v7/v8 SIV_GCM & SIV_CTRMAC), gocryptfs (v2 AES-GCM, XChaCha20 & AES-SIV), CryFS (v0.10+, 21 шифр)';

  @override
  String get aboutVhdTitle => 'Віртуальні диски (VHD / VHDX)';

  @override
  String get aboutVhdSubtitle =>
      'Трансляція BAT для фіксованих та динамічних образів дисків';

  @override
  String get aboutNativeCoreEngineSectionHeader => 'Вбудований рушій (C++)';

  @override
  String get aboutCompiledLibrariesTitle => 'Скомпільовані бібліотеки C++';

  @override
  String get aboutCompiledLibrariesBody =>
      '• BoringSSL (Апаратне шифрування ARMv8 та SHA-2)\n• libavif & libgav1 (Нативний декодер AVIF)\n• libarchive v3.8.9 (Рушій архівів ZIP, 7-Zip, RAR та TAR)\n• ChaN FatFs v4.0.4 (FAT12/16/32 та exFAT)\n• Tuxera NTFS-3G & вбудований mkntfs\n• e2fsprogs v1.47.4 libext2fs (ext2/ext3/ext4)\n• Dislocker Virtual I/O (BitLocker FVE / To Go)\n• VeraCrypt 1.26.29 (Twofish, Serpent, Camellia, Kuznyechik, Whirlpool, Streebog, BLAKE2s, Argon2id/i)\n• ZXing-C++ v3.1.1 (сканування QR-кодів)\n• cJSON v1.7.18 (метадані LUKS2 та Cryptomator)';

  @override
  String get aboutCommunitySectionHeader => 'Спільнота та відкритий код';

  @override
  String get aboutReportIssueTitle => 'Повідомити про помилку';

  @override
  String get aboutReportIssueSubtitle =>
      'Знайшли баг? Створіть issue на GitHub';

  @override
  String get reportIssueSheetTitle => 'Повідомити про проблему';

  @override
  String get reportIssueSheetSubtitle =>
      'Виберіть найближчий варіант — відкриється попередньо заповнена форма GitHub';

  @override
  String get reportIssueBugTitle => 'Повідомлення про помилку';

  @override
  String get reportIssueContainerTitle => 'Проблема зі сховищем / контейнером';

  @override
  String get reportIssueContainerSubtitle =>
      'Помилка розблокування, монтування або специфіка формату';

  @override
  String get reportIssueFeatureTitle => 'Пропозиція функції';

  @override
  String get reportIssueOtherTitle => 'Інше';

  @override
  String get reportIssueOtherSubtitle => 'Переглянути всі шаблони на GitHub';

  @override
  String get aboutContributorsTitle => 'Співавтори';

  @override
  String get aboutContributorsSubtitle =>
      'Люди, які допомагали у створенні VaultExplorer';

  @override
  String get aboutLicensesTitle => 'Ліцензії відкритого коду';

  @override
  String get aboutLicensesSubtitle =>
      'Сторонні бібліотеки, використані у програмі';

  @override
  String get aboutFooterMadeWithLove => 'Створено з ❤ для приватності.';

  @override
  String aboutShareText(String url) {
    return 'VaultExplorer — безкоштовне, відкрите та автономне зашифроване сховище для Android і ПК.\n\nЗберігайте паролі, нотатки та файли всередині зашифрованих контейнерів (VeraCrypt, LUKS, BitLocker, Cryptomator, gocryptfs, CryFS).\n\n$url';
  }

  @override
  String get aboutShareLinkCopiedMessage =>
      'Посилання для поширення скопійовано в буфер';

  @override
  String get aboutPrivacySheetTitle => 'Конфіденційність і безпека даних';

  @override
  String get aboutPrivacySheetSubtitle =>
      '100% офлайн, безпечна архітектура без доступу до мережі';

  @override
  String get privacyPointNoNetworkTitle => 'Доступ до інтернету не потрібен';

  @override
  String get privacyPointNoNetworkBody =>
      'VaultExplorer не запитує дозвіл android.permission.INTERNET, тому не може користуватися жодною мережею.';

  @override
  String get privacyPointNoNetworkBodyDesktop =>
      'У VaultExplorer немає аналітики чи телеметрії. Відтворення медіа надходить до вбудованого програвача через суто локальне з\'єднання на цьому комп\'ютері, захищене випадковим токеном.';

  @override
  String get privacyPointNoDiskLeaksBodyDesktop =>
      'Розшифрування та повторне шифрування відбуваються в пам\'яті. Лише кілька дій залишають читабельні дані на цьому комп\'ютері: експорт, відкриття файлу в іншому застосунку та попередній перегляд файлу з архіву. Для попереднього перегляду архівів використовується приватна папка, яку може відкрити лише ваш обліковий запис; вона очищається, коли ви блокуєте сховище або закриваєте застосунок. Великі зміни у сховищах CryFS утримуються в пам\'яті або в зашифрованому тимчасовому файлі.';

  @override
  String get privacyPointSavedVaultsTitleDesktop => 'Список збережених сховищ';

  @override
  String get privacyPointSavedVaultsBodyDesktop =>
      'Назви, шляхи та способи розблокування сховищ, які ви вирішили запам\'ятати, зберігаються в зашифрованому файлі в локальній папці даних застосунків вашого облікового запису, а не в Документах чи будь-якій синхронізованій папці. Увімкніть «Не зберігати список сховищ» у Налаштуваннях, щоб тримати їх лише в пам\'яті. Старіші версії зберігали цей список незашифрованим у Документах; якщо ця папка синхронізується з хмарою, видаліть звідти старий файл containers_v2.json.';

  @override
  String get privacyPointOsLimitsTitleDesktop =>
      'Що система все ж може зберігати';

  @override
  String get privacyPointOsLimitsBodyDesktop =>
      'Усе, що ви експортуєте, відкриваєте в іншому застосунку, монтуєте або копіюєте назовні, виходить з-під захисту VaultExplorer: застосунок-отримувач може зберегти копію, а ваша операційна система може зберігати списки недавніх файлів, дампи збоїв або пам\'яті та сліди встановлення. Користуйтеся цими діями лише тоді, коли це справді потрібно.';

  @override
  String get privacyPointNoDiskLeaksTitle => 'Дешифрування в пам\'яті';

  @override
  String get privacyPointNoDiskLeaksBody =>
      'Розшифрування й повторне шифрування відбуваються в пам\'яті. Кілька операцій, яким потрібен тимчасовий файл (наприклад, запис відео чи експорт), зберігають його в приватному сховищі застосунку й після завершення затирають нулями.';

  @override
  String get privacyPointNoAnalyticsTitle => 'Без аналітики та телеметрії';

  @override
  String get privacyPointNoAnalyticsBody =>
      'Жодні звіти про збої, відстеження використання чи сторонні SDK не збирають дані про вас або ваш пристрій.';

  @override
  String get privacyPointKeystoreTitleDesktop =>
      'Секрети залишаються в системному сховищі облікових даних';

  @override
  String get privacyPointKeystoreBodyDesktop =>
      'Запам\'ятані паролі й ключі зберігаються за допомогою засобів захисту облікових даних вашої операційної системи (Windows DPAPI або зв\'язки ключів Linux), а не у власних файлах VaultExplorer.';

  @override
  String get privacyPointKeystoreTitle => 'Секрети захищені в Android Keystore';

  @override
  String get privacyPointKeystoreBody =>
      'Запам\'ятовані паролі, графічні ключі та кешовані похідні ключі шифруються AES-GCM за допомогою ключа в Android Keystore (апаратного, якщо підтримується).';

  @override
  String get privacyPointPosixTitle => 'Прискорення POSIX та прямий доступ';

  @override
  String get privacyPointPosixBody =>
      'Файли папкових сховищ за можливості читаються й записуються напряму, в обхід повільнішого рівня SAF в Android.';

  @override
  String get privacyPointScreenClipboardTitle =>
      'Захист екрана та буфера обміну';

  @override
  String get privacyPointScreenClipboardBody =>
      'Блокування мініатюр у списку нещодавніх програм, необов\'язкове блокування знімків екрана (FLAG_SECURE), а також автоматичне очищення пошкодженого буфера обміну під час фокусування вікна. Паролі, скопійовані з елементів сховища, позначаються як конфіденційні в Android 13+ і автоматично очищаються через 30 секунд, якщо ними не скористалися.';

  @override
  String get privacyPointMaskModeTitle => 'Режим маскування';

  @override
  String get privacyPointMaskModeBody =>
      'За бажанням маскує застосунок під робочий локальний файловий менеджер з іншими значком і назвою. Утримуйте заголовок 2 секунди, щоб потрапити до сховища.';

  @override
  String get privacyPointExternalLinksTitle =>
      'Зовнішні посилання відкриваються у браузері';

  @override
  String get privacyPointExternalLinksBody =>
      'Посилання відкриваються у браузері за умовчанням.';

  @override
  String get truncatedListingWarning =>
      'Показано перші 50 000 елементів — у цій папці більше файлів.';

  @override
  String get masonryStyleLabel => 'Розташування мозаїки';

  @override
  String get masonryStyleRows => 'Вирівняні рядки';

  @override
  String get masonryStyleColumns => 'Стовпці';

  @override
  String get gridCornerStyleLabel => 'Кути мініатюр';

  @override
  String get gridCornerRoundedLabel => 'Заокруглені';

  @override
  String get gridCornerSquareLabel => 'Прямі';

  @override
  String get gridSpacingLabel => 'Відстань між мініатюрами';

  @override
  String get gridSpacingNone => 'Немає';

  @override
  String gridSpacingValue(int value) {
    return '$value dp';
  }

  @override
  String get thumbnailAutoSizeLabel => 'Підлаштовувати під розмір клітинки';

  @override
  String thumbnailQualityAutoSummary(int quality) {
    return 'Авторозмір · якість $quality%';
  }

  @override
  String thumbnailQualitySummary(int size, int quality) {
    return '$size пкс · $quality% якості';
  }

  @override
  String get toolbarLayoutSectionHeader => 'Панель інструментів';

  @override
  String get listViewOptionsSectionHeader => 'Параметри списку';

  @override
  String get detailedListViewColumnsSectionHeader =>
      'Стовпці детального списку';

  @override
  String get galleryGridViewSectionHeader => 'Сітка галереї';

  @override
  String get browserLayoutSectionHeader => 'Макет файлового браузера';

  @override
  String get mediaViewerSectionHeader => 'Переглядач медіа';

  @override
  String get viewModeAction => 'Вигляд';

  @override
  String get sortAction => 'Сортування';

  @override
  String get playMediaAction => 'Відтворити';

  @override
  String get libraryTabAlbums => 'Альбоми';

  @override
  String get libraryTabArtists => 'Виконавці';

  @override
  String get libraryTabGenres => 'Жанри';

  @override
  String get libraryTabTracks => 'Треки';

  @override
  String get libraryTabFolders => 'Папки';

  @override
  String get nowPlayingQueue => 'Черга відтворення';

  @override
  String get nowPlayingShuffle => 'Перемішати';

  @override
  String get nowPlayingRepeatOff => 'Повторення вимкнено';

  @override
  String get nowPlayingRepeatAll => 'Повторювати все';

  @override
  String get nowPlayingRepeatOne => 'Повторювати цей трек';

  @override
  String get nowPlayingOpenViewer => 'Відкрити в медіаплеєрі';

  @override
  String get nowPlayingCollapse => 'Згорнути плеєр';

  @override
  String libraryFolderCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count папок',
      one: '1 папка',
    );
    return '$_temp0';
  }

  @override
  String get librarySearchHint => 'Пошук музики';

  @override
  String libraryScanListing(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'наразі $count аудіофайлів',
      one: 'наразі 1 аудіофайл',
    );
    return 'Перегляд папок... $_temp0';
  }

  @override
  String libraryScanReading(int read, int total) {
    return 'Зчитування тегів... $read із $total';
  }

  @override
  String get libraryScanStop => 'Зупинити';

  @override
  String get libraryEmptyTitle => 'Музику не знайдено';

  @override
  String get libraryEmptyMessage =>
      'У цьому сховищі немає аудіофайлів, або їхні папки не вдалося прочитати.';

  @override
  String get libraryNoResults => 'Нічого не відповідає вашому запиту';

  @override
  String get libraryUnknownArtist => 'Невідомий виконавець';

  @override
  String get libraryUnknownAlbum => 'Невідомий альбом';

  @override
  String get libraryUnknownGenre => 'Невідомий жанр';

  @override
  String get libraryVariousArtists => 'Різні виконавці';

  @override
  String libraryTrackCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count треків',
      one: '1 трек',
    );
    return '$_temp0';
  }

  @override
  String libraryAlbumCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count альбомів',
      one: '1 альбом',
    );
    return '$_temp0';
  }

  @override
  String get libraryPlayAll => 'Відтворити';

  @override
  String get libraryShuffleAll => 'Перемішати';

  @override
  String get libraryMenuRescan => 'Перевірити зміни';

  @override
  String get libraryMenuRebuild => 'Перечитати всі теги';

  @override
  String get libraryMenuDeleteSaved => 'Видалити збережений індекс';

  @override
  String get libraryMenuDeleteSavedDone => 'Збережений індекс видалено';

  @override
  String get libraryIncompleteNote =>
      'Деякі папки не вдалося прочитати, тому видалені файли можуть усе ще відображатися.';

  @override
  String libraryReadFailuresNote(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count файлів не вдалося прочитати',
      one: '1 файл не вдалося прочитати',
    );
    return '$_temp0';
  }

  @override
  String get librarySortTooltip => 'Сортування';

  @override
  String get librarySortTitle => 'Назва';

  @override
  String get librarySortArtist => 'Виконавець';

  @override
  String get librarySortYear => 'Рік';

  @override
  String get librarySortRecentlyAdded => 'Нещодавно додані';

  @override
  String get librarySortName => 'Ім\'я';

  @override
  String get librarySortTrackCount => 'Кількість треків';

  @override
  String get librarySortLength => 'Тривалість';

  @override
  String get librarySortReverse => 'Зворотний порядок';

  @override
  String get musicModeAction => 'Музичний режим';

  @override
  String get musicModeMenuFolders => 'Музичні папки';

  @override
  String get musicModeMenuTurnOff => 'Вимкнути музичний режим';

  @override
  String get libraryStorageInVault =>
      'Індекс збережено всередині цього сховища';

  @override
  String get libraryStorageThisDevice =>
      'Індекс збережено в зашифрованому вигляді на цьому пристрої';

  @override
  String get musicScopeMessage => 'Виберіть, що має включати музичний режим.';

  @override
  String get musicScopeAll => 'Усе в цьому розташуванні';

  @override
  String get musicScopeAllHint =>
      'Перевіряє кожну папку. Працює повільніше у великих каталогах.';

  @override
  String get musicScopeChoose => 'Лише деякі папки';

  @override
  String get musicScopeAddFolder => 'Додати папку';

  @override
  String get musicScopeNoFolders => 'Папки ще не вибрано';

  @override
  String get musicScopeStart => 'Почати';

  @override
  String get musicScopePickerAdd => 'Додати цю папку';

  @override
  String get musicScopePickerEmpty => 'Тут немає підпапок';

  @override
  String get musicScopePickerRoot => 'Верхній рівень';

  @override
  String get musicScopeRemoveFolder => 'Видалити папку';

  @override
  String libraryArtistCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count виконавців',
      one: '1 виконавець',
    );
    return '$_temp0';
  }

  @override
  String libraryGenreCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count жанрів',
      one: '1 жанр',
    );
    return '$_temp0';
  }

  @override
  String musicPlayPartialNote(num count, String source) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count треків',
      one: '1 трек',
    );
    return 'Відтворюється $_temp0 з $source. Решта — в інших місцях.';
  }

  @override
  String get musicCoverChoose => 'Вибрати обкладинку';

  @override
  String get musicCoverRemove => 'Видалити власну обкладинку';

  @override
  String get musicCoverFailed =>
      'Не вдалося використати це зображення як обкладинку';

  @override
  String get musicMiniPrevious => 'Попередній';

  @override
  String get musicMiniNext => 'Наступний';

  @override
  String get musicMiniPlay => 'Відтворити';

  @override
  String get musicMiniPause => 'Пауза';

  @override
  String get musicMiniStop => 'Зупинити відтворення';

  @override
  String containerSpaceSummary(String free, String total) {
    return '$free вільно / $total';
  }

  @override
  String volMountedSummary(int volId) {
    return 'Том $volId · Змонтовано';
  }

  @override
  String driveUsableCapacity(int mb) {
    return 'Корисна місткість диска: $mb МБ. Розмір не повинен перевищувати це значення.';
  }

  @override
  String get unlockMethodManualPassword => 'Пароль вручну';

  @override
  String get unlockMethodRememberPassword => 'Збережений пароль';

  @override
  String get unlockMethodBiometrics => 'Біометричне розблокування';

  @override
  String get unlockMethodPattern => 'Графічний ключ';

  @override
  String get unlockMethodPin => 'Розблокування PIN-кодом';

  @override
  String get unlockMethodSubtitlePassword => 'Вводити пароль щоразу';

  @override
  String get unlockMethodSubtitleRememberPassword =>
      'Надійно збережено в Android Keystore';

  @override
  String get unlockMethodSubtitleBiometrics =>
      'Використовувати відбиток пальця або обличчя';

  @override
  String get unlockMethodSubtitlePattern => 'Намалювати графічний ключ';

  @override
  String get unlockMethodSubtitlePin => 'Введіть PIN-код для розблокування';

  @override
  String get videoDecoderUnavailableError =>
      'Відеодекодер недоступний — конфлікт апаратних кодеків';

  @override
  String get mediaStreamInitFailedError => 'Помилка ініціалізації медіапотоку';

  @override
  String get invalidAvifImage => 'Недійсне або пошкоджене зображення AVIF';

  @override
  String get verbImport => 'Імпортувати';

  @override
  String get verbImported => 'Імпортовано';

  @override
  String get verbExported => 'Експортовано';

  @override
  String get verbMoved => 'Переміщено';

  @override
  String get verbCopied => 'Скопійовано';

  @override
  String get verbDeleted => 'Видалено';

  @override
  String get verbImporting => 'Імпортування';

  @override
  String get verbExporting => 'Експортування';

  @override
  String get verbMoving => 'Переміщення';

  @override
  String get verbCopying => 'Копіювання';

  @override
  String get verbDeleting => 'Видалення';

  @override
  String fileOpItemsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count елементів',
      many: '$count елементів',
      few: '$count елементи',
      one: '1 елемент',
    );
    return '$_temp0';
  }

  @override
  String fileOpSummaryCount(num count, String verb) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count елементів $verb',
      many: '$count елементів $verb',
      few: '$count елементи $verb',
      one: '1 елемент $verb',
    );
    return '$_temp0';
  }

  @override
  String fileOpSummarySkipped(num count) {
    return 'пропущено: $count';
  }

  @override
  String fileOpSummaryFailed(num count) {
    return 'помилок: $count';
  }

  @override
  String get statusCancelled => 'Скасовано';

  @override
  String get statusFailed => 'Помилка';

  @override
  String get statusCompleted => 'Завершено';

  @override
  String get fileOpCheckingSpace => 'Перевірка вільного місця…';

  @override
  String get fileOpResolvingConflicts => 'Вирішення конфліктів…';

  @override
  String fileOpNotEnoughSpace(String required, String free) {
    return 'Недостатньо місця — потрібно $required, вільно лише $free';
  }

  @override
  String get fileOpMoveFailed => 'Помилка переміщення';

  @override
  String get fileOpCopyFailed => 'Помилка копіювання';

  @override
  String get fileOpDeleteFailed => 'Не вдалося видалити';

  @override
  String get fileOpDiskFull => 'Диск заповнено';

  @override
  String get fileOpImporting => 'Імпортування…';

  @override
  String get fileOpExporting => 'Експортування…';

  @override
  String fileOpImportingName(String name) {
    return 'Імпортування $name…';
  }

  @override
  String fileOpExportingName(String name) {
    return 'Експортування $name…';
  }

  @override
  String fileOpMovingName(String name) {
    return 'Переміщення $name…';
  }

  @override
  String fileOpCopyingName(String name) {
    return 'Копіювання $name…';
  }

  @override
  String get fileOpDeleting => 'Видалення…';

  @override
  String fileOpDeletingName(String name) {
    return 'Видалення $name…';
  }

  @override
  String fileOpDeletedSoFar(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Видалено $count елементів',
      many: 'Видалено $count елементів',
      few: 'Видалено $count елементи',
      one: 'Видалено 1 елемент',
    );
    return '$_temp0';
  }

  @override
  String get searchInSubfoldersHint => 'Шукати в усіх підпапках…';

  @override
  String get deepSearchEnabledTooltip =>
      'Пошук у підпапках — торкніться для пошуку лише в поточній папці';

  @override
  String get deepSearchDisabledTooltip =>
      'Пошук у поточній папці — торкніться для пошуку у підпапках';

  @override
  String get filterAction => 'Фільтр';

  @override
  String get bookmarkAction => 'Додати до закладок';

  @override
  String get unbookmarkAction => 'Вилучити із закладок';

  @override
  String get bookmarkSelectedAction => 'Додати вибране до закладок';

  @override
  String get unbookmarkSelectedAction => 'Вилучити вибране із закладок';

  @override
  String bookmarkedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Додано до закладок $count елементів',
      many: 'Додано до закладок $count елементів',
      few: 'Додано до закладок $count елементи',
      one: 'Додано до закладок 1 елемент',
    );
    return '$_temp0';
  }

  @override
  String unbookmarkedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Вилучено із закладок $count елементів',
      many: 'Вилучено із закладок $count елементів',
      few: 'Вилучено із закладок $count елементи',
      one: 'Вилучено із закладок 1 елемент',
    );
    return '$_temp0';
  }

  @override
  String get showBookmarkBarLabel => 'Показувати панель закладок';

  @override
  String get showBookmarkBarDesc =>
      'Відображати обрані папки на панелі закладок';

  @override
  String get bookmarkBarSectionHeader => 'Панель закладок та обране';

  @override
  String get noBookmarksYet => 'Обраних папок ще немає';

  @override
  String get reorderBookmarksTitle => 'Впорядкувати закладки';

  @override
  String get drawerBookmarksSectionTitle => 'Закладки';

  @override
  String get openAction => 'Відкрити';

  @override
  String get bookmarkTargetMissing => 'Елемент із закладки більше не існує';

  @override
  String get navBarVaultsLabel => 'Сховища';

  @override
  String get navBarToolsLabel => 'Інструменти';

  @override
  String get toolsSearchHint => 'Пошук інструментів…';

  @override
  String get toolsSectionContainerUtilities => 'Утиліти контейнерів';

  @override
  String get toolsSectionFileCryptography => 'Криптографія файлів';

  @override
  String get toolsSectionStorageDiagnostics => 'Пам\'ять та діагностика';

  @override
  String get toolContainerSplitterTitle => 'Розділення та об\'єднання';

  @override
  String get toolContainerSplitterSubtitle =>
      'Розділити контейнер на частини або з\'єднати їх знову';

  @override
  String get toolContainerRepairTitle => 'Перевірка та відновлення';

  @override
  String get toolContainerRepairSubtitle =>
      'Діагностика заголовка або файлової системи';

  @override
  String get toolSingleFileCryptoTitle => 'Шифрування файлів';

  @override
  String get toolSingleFileCryptoSubtitle =>
      'Захист окремих файлів без створення повного сховища';

  @override
  String get toolStorageAnalyzerTitle => 'Аналізатор пам\'яті';

  @override
  String get toolStorageAnalyzerSubtitle =>
      'Перегляньте, що займає місце в локальному сховищі або відкритому сховищі.';

  @override
  String get toolDuplicateFinderTitle => 'Пошук дублікатів файлів';

  @override
  String get toolDuplicateFinderSubtitle =>
      'Пошук та видалення байт-у-байт однакових файлів для звільнення місця';

  @override
  String get toolHashVerifierTitle => 'Перевірка контрольних сум і хешів';

  @override
  String get toolHashVerifierSubtitle =>
      'Перевірка цілісності великих файлів за допомогою контрольних сум MD5/SHA';

  @override
  String get hashVerifierModeCompute => 'Обчислення';

  @override
  String get hashVerifierModeVerify => 'Перевірка';

  @override
  String get hashVerifierSelectSourceTitle => 'Вибір джерела файлів';

  @override
  String get hashVerifierAlgorithmsLabel => 'Алгоритми';

  @override
  String get hashVerifierNoAlgorithmSelected =>
      'Виберіть щонайменше один алгоритм';

  @override
  String get hashVerifierFilesLabel => 'Файли для хешування';

  @override
  String hashVerifierComputeButton(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Обчислити $count хешів',
      many: 'Обчислити $count хешів',
      few: 'Обчислити $count хеші',
      one: 'Обчислити хеш',
    );
    return '$_temp0';
  }

  @override
  String hashVerifierBatchProgressLabel(Object current, Object total) {
    return 'Файл $current із $total';
  }

  @override
  String get hashVerifierCancelledMessage => 'Скасовано.';

  @override
  String hashVerifierComputeErrorsMessage(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Не вдалося обчислити хеш для $count файлів',
      many: 'Не вдалося обчислити хеш для $count файлів',
      few: 'Не вдалося обчислити хеш для $count файлів',
      one: 'Не вдалося обчислити хеш для 1 файлу',
    );
    return '$_temp0';
  }

  @override
  String get hashVerifierCopiedMessage => 'Скопійовано в буфер обміну';

  @override
  String get hashVerifierExportManifestButton => 'Експортувати як маніфест';

  @override
  String get hashVerifierExportAlgorithmLabel => 'Алгоритм маніфесту';

  @override
  String hashVerifierExportSuccessMessage(Object path) {
    return 'Збережено до $path';
  }

  @override
  String hashVerifierExportFailedMessage(Object error) {
    return 'Помилка експорту: $error';
  }

  @override
  String get hashVerifierLoadManifestButton => 'Завантажити маніфест';

  @override
  String get hashVerifierChangeManifestButton => 'Змінити';

  @override
  String get hashVerifierManifestLabel => 'Файл маніфесту';

  @override
  String hashVerifierManifestEntryCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count записів',
      many: '$count записів',
      few: '$count записи',
      one: '1 запис',
      zero: 'Немає записів',
    );
    return '$_temp0';
  }

  @override
  String get hashVerifierAutoAddFolderButton => 'Додати всі файли з цієї папки';

  @override
  String get hashVerifierAddFilesToVerifyButton => 'Додати файли для перевірки';

  @override
  String get hashVerifierVerifyAllButton => 'Перевірити все';

  @override
  String hashVerifierVerifyProgressLabel(Object current, Object total) {
    return 'Перевірка файлу $current із $total';
  }

  @override
  String hashVerifierSummaryMessage(
    Object ok,
    Object mismatch,
    Object missing,
  ) {
    return '$ok збігається, $mismatch не збігається, $missing відсутньо';
  }

  @override
  String get hashVerifierStatusMatch => 'Збігається';

  @override
  String get hashVerifierStatusMismatch => 'Незбіг';

  @override
  String get hashVerifierStatusMissing => 'Файл не додано';

  @override
  String get hashVerifierStatusPending => 'Ще не перевірено';

  @override
  String get hashVerifierExpectedLabel => 'Очікуваний';

  @override
  String get hashVerifierActualLabel => 'Фактичний';

  @override
  String hashVerifierExtraFilesLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count додаткових файлів, яких немає в маніфесті',
      many: '$count додаткових файлів, яких немає в маніфесті',
      few: '$count додаткові файли, яких немає в маніфесті',
      one: '1 додатковий файл, якого немає в маніфесті',
    );
    return '$_temp0';
  }

  @override
  String get hashVerifierNoManifestLoadedMessage =>
      'Завантажте файл маніфесту, щоб почати';

  @override
  String get hashVerifierManifestParseEmptyMessage =>
      'У цьому файлі не знайдено записів контрольних сум';

  @override
  String hashVerifierLoadManifestFailedMessage(Object error) {
    return 'Не вдалося прочитати маніфест: $error';
  }

  @override
  String hashVerifierAutoAddedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Додано $count файлів із папки сховища',
      many: 'Додано $count файлів із папки сховища',
      few: 'Додано $count файли з папки сховища',
      one: 'Додано 1 файл із папки сховища',
      zero: 'Нових файлів не знайдено',
    );
    return '$_temp0';
  }

  @override
  String get hashVerifierModeVault => 'Сховище';

  @override
  String get hashVerifierVaultPickerLabel => 'Сховище';

  @override
  String get hashVerifierVaultNoVaultsMessage =>
      'Наразі немає змонтованих сховищ';

  @override
  String get hashVerifierCheckEntireVaultButton => 'Перевірити все сховище';

  @override
  String get hashVerifierVaultScanningLabel => 'Сканування сховища…';

  @override
  String hashVerifierVaultFilesDiscoveredLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Виявлено $count файлів',
      many: 'Виявлено $count файлів',
      few: 'Виявлено $count файли',
      one: 'Виявлено 1 файл',
      zero: 'Файлів ще не виявлено',
    );
    return '$_temp0';
  }

  @override
  String get hashVerifierVaultConfirmTitle => 'Перевірити все сховище?';

  @override
  String hashVerifierVaultConfirmFilesLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count файлів',
      many: '$count файлів',
      few: '$count файли',
      one: '1 файл',
    );
    return '$_temp0';
  }

  @override
  String get hashVerifierVaultStartButton => 'Почати перевірку';

  @override
  String hashVerifierVaultHashingProgressLabel(Object current, Object total) {
    return 'Перевірка $current / $total';
  }

  @override
  String get hashVerifierVaultCompleteTitle => 'Перевірку сховища завершено';

  @override
  String hashVerifierVaultCompleteFilesLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Перевірено $count файлів',
      many: 'Перевірено $count файлів',
      few: 'Перевірено $count файли',
      one: 'Перевірено 1 файл',
    );
    return '$_temp0';
  }

  @override
  String hashVerifierVaultCompleteBytesLabel(Object size) {
    return 'Оброблено $size';
  }

  @override
  String hashVerifierVaultCompleteSucceededLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count успішно',
      many: '$count успішно',
      few: '$count успішно',
      one: '1 успішно',
    );
    return '$_temp0';
  }

  @override
  String hashVerifierVaultCompleteFailedLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count з помилками',
      many: '$count з помилками',
      few: '$count з помилками',
      one: '1 з помилкою',
      zero: '0 з помилкою',
    );
    return '$_temp0';
  }

  @override
  String hashVerifierVaultElapsedLabel(Object time) {
    return 'Витрачено часу: $time';
  }

  @override
  String get hashVerifierVaultCancelledMessage =>
      'Перевірку сховища скасовано.';

  @override
  String hashVerifierVaultFailedMessage(Object error) {
    return 'Помилка перевірки сховища: $error';
  }

  @override
  String get hashVerifierVaultNewCheckButton => 'Нова перевірка';

  @override
  String get hashVerifierVaultActionComputeTitle =>
      'Обчислити для всього сховища';

  @override
  String get hashVerifierVaultActionVerifyTitle => 'Перевірити все сховище';

  @override
  String get hashVerifierVaultVerifyRequiresVaultManifestMessage =>
      'Для перевірки всього сховища потрібен маніфест із сховища.';

  @override
  String get duplicateFinderTargetLabel => 'Цільове сховище';

  @override
  String get duplicateFinderTargetAllVaults => 'Усі відкриті сховища';

  @override
  String get duplicateFinderStartScan => 'Почати сканування';

  @override
  String get duplicateFinderCancelScan => 'Скасувати';

  @override
  String get duplicateFinderRescan => 'Повторити';

  @override
  String get duplicateFinderScanningStage1 =>
      'Етап 1: Індексація та групування за розміром...';

  @override
  String get duplicateFinderScanningStage2 =>
      'Етап 2: Перевірка заголовків файлів...';

  @override
  String get duplicateFinderScanningStage3 =>
      'Етап 3: Повна перевірка хешів SHA-256...';

  @override
  String get duplicateFinderNoDuplicatesTitle => 'Дублікатів не знайдено';

  @override
  String get duplicateFinderNoDuplicatesMessage =>
      'Дублікатів немає — усі проскановані файли унікальні.';

  @override
  String get duplicateFinderSelectRedundant => 'Вибрати зайві копії';

  @override
  String get duplicateFinderSelectAll => 'Вибрати все';

  @override
  String get duplicateFinderOriginalLabel => 'Оригінал';

  @override
  String get duplicateFinderDuplicateLabel => 'Дублікат';

  @override
  String get duplicateFinderConfirmDeleteTitle => 'Видалити дублікати файлів?';

  @override
  String get duplicateFinderSearchHint =>
      'Пошук дублікатів за назвою або шляхом...';

  @override
  String get toolNotImplementedYetMessage =>
      'Поки що недоступно — з\'явиться в одному з майбутніх оновлень.';

  @override
  String get splitJoinModeSplit => 'Розділити';

  @override
  String get splitJoinModeJoin => 'Об\'єднати';

  @override
  String get splitSourceFileLabel => 'Вхідний файл';

  @override
  String get splitChunkSizeLabel => 'Розмір частини';

  @override
  String get splitChunkSizeCustomLabel => 'Власний розмір (МБ)';

  @override
  String get splitChunkSizeFourMb => '4 МБ';

  @override
  String get splitChunkSizeCloud8mb => '8 МБ';

  @override
  String get splitChunkSizeCloud32mb => '32 МБ';

  @override
  String get splitChunkSizeCloud => '100 МБ';

  @override
  String get splitChunkSizeFat32 => '2 ГБ';

  @override
  String get splitChunkSizeFourGb => '4 ГБ';

  @override
  String get splitChunkSizeCustom => 'Власний розмір';

  @override
  String get splitContainerButton => 'Розділити контейнер';

  @override
  String get joinFirstPartLabel => 'Перша частина (.001)';

  @override
  String get joinOutputFileNameLabel => 'Назва вихідного файлу';

  @override
  String get joinContainerButton => 'Об\'єднати файли';

  @override
  String get chooseFileButton => 'Вибрати файл';

  @override
  String get chooseFolderButton => 'Вибрати папку';

  @override
  String get noFileSelectedLabel => 'Файл не вибрано';

  @override
  String get noFolderSelectedLabel => 'Папку не вибрано';

  @override
  String splitJoinOperationProgress(String done, String total) {
    return '$done / $total';
  }

  @override
  String get splitContainerSuccessMessage =>
      'Контейнер успішно розділено на частини';

  @override
  String get joinContainerSuccessMessage => 'Файли успішно об\'єднано';

  @override
  String get cryptoDirectionEncrypt => 'Зашифрувати';

  @override
  String get cryptoDirectionDecrypt => 'Розшифрувати';

  @override
  String get singleFileCryptoInputFileLabel => 'Вхідні файли';

  @override
  String get singleFileCryptoCipherLabel => 'Шифр';

  @override
  String get singleFileCryptoDeleteOriginalLabel =>
      'Видалити оригінальні файли після шифрування';

  @override
  String get agePassphraseOnly =>
      'Файли age захищаються лише парольною фразою. Ключові файли використати не можна.';

  @override
  String get ageNotPassphraseError =>
      'Цей файл age зашифровано відкритим ключем, а не парольною фразою, тому тут його не відкрити.';

  @override
  String get ageWorkFactorError =>
      'Фактор складності пароля цього файлу age вищий, ніж підтримує цей застосунок.';

  @override
  String get qrBackupButton => 'Паперова копія (QR / PDF)';

  @override
  String get qrBackupTitle => 'Паперова копія';

  @override
  String get qrBackupHint =>
      'Цей код містить зашифрований файл, а не парольну фразу. Збережіть або роздрукуйте його, а парольну фразу тримайте окремо.';

  @override
  String get qrBackupFailedError =>
      'Не вдалося створити QR-код. Код вміщує щонайбільше близько 1,9 КіБ, тож файл може бути завеликим.';

  @override
  String get qrNotAgeError => 'Цей QR-код не містить файлу age.';

  @override
  String get cryptoAddTextButton => 'Додати текст';

  @override
  String get cryptoPasteTextButton => 'Вставити текст';

  @override
  String get cryptoTextFieldLabel => 'Текст для шифрування';

  @override
  String get cryptoPasteFieldLabel => 'Зашифрований текст';

  @override
  String get cryptoTextNameLabel => 'Назва';

  @override
  String get cryptoRemoveTextTooltip => 'Прибрати текст';

  @override
  String get cryptoTextMemoryNote =>
      'Залишається в пам’яті. Зберігається лише зашифрований результат.';

  @override
  String cryptoItemsSelectedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Вибрано $count об’єкта',
      many: 'Вибрано $count об’єктів',
      few: 'Вибрано $count об’єкти',
      one: 'Вибрано $count об’єкт',
    );
    return '$_temp0';
  }

  @override
  String get cryptoEncryptTextButton => 'Зашифрувати текст';

  @override
  String get cryptoDecryptTextButton => 'Розшифрувати текст';

  @override
  String cryptoEncryptItemsButton(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Зашифрувати $count об’єкта',
      many: 'Зашифрувати $count об’єктів',
      few: 'Зашифрувати $count об’єкти',
      one: 'Зашифрувати $count об’єкт',
    );
    return '$_temp0';
  }

  @override
  String cryptoDecryptItemsButton(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Розшифрувати $count об’єкта',
      many: 'Розшифрувати $count об’єктів',
      few: 'Розшифрувати $count об’єкти',
      one: 'Розшифрувати $count об’єкт',
    );
    return '$_temp0';
  }

  @override
  String get cryptoShowOnScreenLabel => 'Показати на екрані без збереження';

  @override
  String get cryptoDecryptAndShowButton => 'Розшифрувати й показати';

  @override
  String get cryptoEmptyTextError => 'Спочатку введіть або вставте текст.';

  @override
  String get cryptoNotArmoredError =>
      'Це неповний текстовий блок age. Потрібні обидва рядки: BEGIN і END.';

  @override
  String get cryptoViewTooLargeError =>
      'Завеликий обсяг для показу. Вимкніть «Показати на екрані», щоб зберегти файл.';

  @override
  String get cryptoCopiedMessage => 'Скопійовано';

  @override
  String cryptoPaperSizeFits(Object size, Object max) {
    return '$size з $max байтів: вміщується в паперову копію';
  }

  @override
  String cryptoPaperSizeOver(Object size, Object max) {
    return '$size з $max байтів: задовго для паперової копії';
  }

  @override
  String get cryptoCipherNoteVxenc =>
      'Відкривається лише у VaultExplorer. Можна використовувати ключові файли.';

  @override
  String get cryptoCipherNoteAesCrypt =>
      'Формат AES Crypt (.aes). Інші застосунки AES Crypt відкриють його, якщо не використовувати ключові файли.';

  @override
  String get cryptoCipherNoteAge =>
      'Стандартний формат age: відкривається також у age, rage та інших інструментах age. Можна надрукувати як паперову копію.';

  @override
  String get paperBackupTitleLabel => 'Заголовок';

  @override
  String get paperBackupNotesLabel => 'Нотатки';

  @override
  String get paperBackupClearTextWarning =>
      'Заголовок і нотатки друкуються без шифрування. Не пишіть у них секрет чи парольну фразу.';

  @override
  String get paperBackupDefaultTitle => 'Зашифрована копія тексту';

  @override
  String get paperBackupCopyText => 'Копіювати текст';

  @override
  String get paperBackupSaveImage => 'Зберегти PNG';

  @override
  String get paperBackupSavePdf => 'Зберегти PDF';

  @override
  String get paperBackupPdfSaved => 'PDF збережено';

  @override
  String get paperBackupInstructions =>
      'Щоб відновити: відскануйте код у VaultExplorer (Розшифрувати, потім Сканувати QR-код) або передрукуйте блок нижче в текстовий файл точно як надруковано. Відкрийте його з парольною фразою у VaultExplorer або програмою age: age -d backup.age';

  @override
  String singleFileCryptoEncryptButton(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Зашифрувати $count файлів',
      many: 'Зашифрувати $count файлів',
      few: 'Зашифрувати $count файли',
      one: 'Зашифрувати файл',
    );
    return '$_temp0';
  }

  @override
  String singleFileCryptoDecryptButton(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Розшифрувати $count файлів',
      many: 'Розшифрувати $count файлів',
      few: 'Розшифрувати $count файли',
      one: 'Розшифрувати файл',
    );
    return '$_temp0';
  }

  @override
  String singleFileCryptoSuccessMessage(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Готово — $count файлів оброблено',
      many: 'Готово — $count файлів оброблено',
      few: 'Готово — $count файли оброблено',
      one: 'Готово',
    );
    return '$_temp0';
  }

  @override
  String singleFileCryptoPartialFailureMessage(
    Object succeeded,
    Object total,
    Object failed,
  ) {
    return 'Оброблено $succeeded з $total файлів — $failed з помилкою';
  }

  @override
  String get singleFileCryptoAddFilesButton => 'Додати файли';

  @override
  String get singleFileCryptoClearFilesButton => 'Очистити';

  @override
  String singleFileCryptoFilesQueuedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Вибрано $count файлів',
      many: 'Вибрано $count файлів',
      few: 'Вибрано $count файли',
      one: 'Вибрано 1 файл',
      zero: 'Файли не вибрано',
    );
    return '$_temp0';
  }

  @override
  String singleFileCryptoBatchProgressLabel(Object current, Object total) {
    return 'Файл $current з $total';
  }

  @override
  String get repairTargetStepTitle => 'Виберіть ціль';

  @override
  String get repairTargetUnmountedFileOption => 'Незмонтований файл контейнера';

  @override
  String get repairTargetUnmountedFileSubtitle =>
      'Відновити заголовок з резервної копії для закритого контейнера';

  @override
  String get repairTargetMountedVolumeSubtitle =>
      'Перевірити файлову систему відкритого сховища';

  @override
  String get repairNoMountedVolumes => 'Наразі немає відкритих сховищ';

  @override
  String get repairScanButton => 'Запустити діагностику';

  @override
  String get repairDiagnosisHealthy => 'Проблем не виявлено';

  @override
  String get repairDiagnosisHeaderCorrupted => 'Заголовок пошкоджено';

  @override
  String get repairDiagnosisFilesystemDirty =>
      'Файлова система містить помилки / некоректне закриття';

  @override
  String get repairRestoreBackupHeaderButton =>
      'Відновити заголовок з резервної копії';

  @override
  String get repairRunFilesystemCheckButton =>
      'Перевірити та виправити файлову систему';

  @override
  String get repairActionSucceededMessage => 'Відновлення успішно завершено';

  @override
  String get repairActionFailedMessage => 'Не вдалося виконати відновлення';

  @override
  String get storageAnalyzerTargetLabel => 'Том';

  @override
  String get storageAnalyzerNoTargetsTitle => 'Нічого аналізувати';

  @override
  String get storageAnalyzerNoTargetsMessage =>
      'Спершу відкрийте локальне сховище або змонтуйте сховище.';

  @override
  String storageAnalyzerUsedOfTotal(String used, String total) {
    return 'використано $used з $total';
  }

  @override
  String get storageAnalyzerBreakdownHeader => 'За типами файлів';

  @override
  String get storageAnalyzerScanningMessage => 'Сканування тома…';

  @override
  String storageAnalyzerScanTruncatedNotice(String count) {
    return 'Сканування зупинено після $count файлів — результати можуть бути неповними.';
  }

  @override
  String get storageAnalyzerNoFilesFound => 'Файлів не знайдено';

  @override
  String get storageCategoryImages => 'Зображення';

  @override
  String get storageCategoryVideos => 'Відео';

  @override
  String get storageCategoryAudio => 'Аудіо';

  @override
  String get storageCategoryArchives => 'Архіви';

  @override
  String get storageAnalyzerTabMap => 'Карта';

  @override
  String get storageAnalyzerTabFolders => 'Папки';

  @override
  String get storageAnalyzerTabTypes => 'Типи';

  @override
  String get storageAnalyzerTabCleanup => 'Очищення';

  @override
  String storageAnalyzerFreeSpace(String free) {
    return '$free вільно';
  }

  @override
  String storageAnalyzerFileCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count файлів',
      few: '$count файли',
      one: '1 файл',
    );
    return '$_temp0';
  }

  @override
  String storageAnalyzerItemCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count елементів',
      few: '$count елементи',
      one: '1 елемент',
    );
    return '$_temp0';
  }

  @override
  String storageAnalyzerContentSize(String size) {
    return 'Вміст сховища: $size';
  }

  @override
  String storageAnalyzerScanProgress(String files, String size) {
    return 'Файлів: $files · $size на цей час';
  }

  @override
  String get storageAnalyzerPartialNotice =>
      'Деякі папки не вдалося прочитати повністю, тому підсумки можуть бути занижені.';

  @override
  String get storageAnalyzerStaleNotice =>
      'Цей том було змінено після сканування.';

  @override
  String get storageAnalyzerUpOneLevel => 'На один рівень вгору';

  @override
  String get storageAnalyzerEmptyFolder => 'Ця папка порожня.';

  @override
  String get storageAnalyzerMapHint =>
      'Торкніться папки, щоб відкрити її. Натисніть і утримуйте для вибору.';

  @override
  String get storageAnalyzerSortFiles => 'Кількість файлів';

  @override
  String get storageAnalyzerAllTypes => 'Усі типи';

  @override
  String storageAnalyzerLargestOfType(String type) {
    return 'Найбільші файли · $type';
  }

  @override
  String get storageAnalyzerCleanupHeader => 'Пропозиції';

  @override
  String get storageAnalyzerCleanupLarge => 'Великі файли';

  @override
  String get storageAnalyzerCleanupStale => 'Не змінювалися понад рік';

  @override
  String get storageAnalyzerCleanupTemp => 'Тимчасові та непотрібні файли';

  @override
  String get storageAnalyzerCleanupEmpty => 'Порожні папки';

  @override
  String get storageAnalyzerCleanupReview => 'Переглянути';

  @override
  String get storageAnalyzerCleanupNothing =>
      'Немає очевидних елементів для очищення. Цей том виглядає охайним.';

  @override
  String get storageAnalyzerBiggestFiles => 'Найбільші файли';

  @override
  String get storageAnalyzerBiggestFilesSubtitle =>
      'Переглянути найбільші файли на цьому томі';

  @override
  String get storageAnalyzerAllSuggestions => 'Усі пропозиції';

  @override
  String storageAnalyzerSelectedSummary(int count, String size) {
    return 'Вибрано $count · $size';
  }

  @override
  String storageAnalyzerDeleteFilesMessage(String size) {
    return 'Назавжди видаляє вибрані елементи й звільняє $size. Це неможливо скасувати.';
  }

  @override
  String storageAnalyzerDeleteFoldersMessage(String files, String size) {
    return 'Назавжди видаляє вибрані елементи ($files файлів, разом із вмістом папок) і звільняє $size. Це неможливо скасувати.';
  }

  @override
  String storageAnalyzerDeleteDone(String size) {
    return 'Звільнено $size';
  }

  @override
  String storageAnalyzerDeletePartial(
    String deleted,
    String failed,
    String size,
  ) {
    return 'Видалено $deleted, але не вдалося видалити $failed. Звільнено $size.';
  }

  @override
  String get storageAnalyzerDeleteNone => 'Нічого не було видалено.';

  @override
  String get storageAnalyzerDeleteError =>
      'Не вдалося видалити вибрані елементи.';

  @override
  String get storageAnalyzerRescanFolder => 'Повторно сканувати цю папку';

  @override
  String get storageAnalyzerSelectAction => 'Вибрати';

  @override
  String get storageAnalyzerSelectAllHere => 'Вибрати все в цій папці';

  @override
  String get storageAnalyzerOpenFolder => 'Відкрити папку';

  @override
  String get keyfilePassphraseGeneratorTitle =>
      'Генератор паролів і ключових файлів';

  @override
  String get keyfilePassphraseGeneratorSubtitle =>
      'Генерація фраз Diceware, надійних паролів та високоентропійних файлів ключів';

  @override
  String get tabPassphrase => 'Ключова фраза';

  @override
  String get tabKeyfile => 'Ключовий файл';

  @override
  String get modeDiceware => 'Фраза Diceware';

  @override
  String get modeCustomPassword => 'Власний пароль';

  @override
  String get keyfileTypeBinary => 'Бінарний файл ключа (.key)';

  @override
  String get keyfileTypeImage => 'Шумовий графічний ключ (.png)';

  @override
  String get copyPassphraseSuccess =>
      'Ключову фразу скопійовано в захищений буфер';

  @override
  String get copyFingerprintSuccess => 'Відбиток SHA-256 скопійовано в буфер';

  @override
  String get saveKeyfileToVault => 'Зберегти у змонтоване сховище';

  @override
  String get exportKeyfileToStorage => 'Експортувати в пам\'ять пристрою';

  @override
  String get keyfileNoOpenVaultsMessage =>
      'Немає відкритих сховищ. Спочатку змонтуйте том.';

  @override
  String get keyfileSelectDestinationVaultTitle =>
      'Виберіть сховище призначення';

  @override
  String keyfileVolumeIdLabel(Object volId) {
    return 'ID тома: $volId';
  }

  @override
  String keyfileExportSuccessMessage(Object path) {
    return 'Ключовий файл експортовано до $path';
  }

  @override
  String keyfileSavedToVaultMessage(Object vaultName, Object path) {
    return 'Ключовий файл збережено в $vaultName: $path';
  }

  @override
  String get keyfileWriteFailedMessage =>
      'Не вдалося записати файл ключа у сховище';

  @override
  String keyfileSaveErrorMessage(Object error) {
    return 'Помилка збереження у сховище: $error';
  }

  @override
  String get passphraseGeneratedSecretLabel => 'Згенерований секрет';

  @override
  String get copyToClipboardTooltip => 'Скопіювати в буфер';

  @override
  String get generateNewTooltip => 'Згенерувати новий';

  @override
  String get passphraseStrengthWeak => 'Слабкий';

  @override
  String get passphraseStrengthGood => 'Добрий';

  @override
  String get passphraseStrengthStrong => 'Надійний';

  @override
  String get passphraseStrengthUnbreakable => 'Незламний';

  @override
  String get passphraseCrackTimeInstant => '< 1 секунди';

  @override
  String get passphraseCrackTimeShort => 'Кілька днів / місяців';

  @override
  String get passphraseCrackTimeCenturies => 'Кілька століть';

  @override
  String get passphraseCrackTimeMillionsOfYears => 'Мільйони років';

  @override
  String passphraseStrengthLabel(Object label) {
    return 'Надійність: $label';
  }

  @override
  String passphraseEntropyBitsLabel(Object bits) {
    return '$bits біт ентропії';
  }

  @override
  String passphraseCrackTimeLabel(Object crackTime) {
    return 'Оціночний час підбору: $crackTime';
  }

  @override
  String get dicewareOptionsTitle => 'Параметри EFF Diceware';

  @override
  String dicewareWordCountLabel(Object count) {
    return 'Кількість слів: $count';
  }

  @override
  String dicewareWordCountBitsLabel(Object bits) {
    return '$bits біт';
  }

  @override
  String dicewareWordCountSliderLabel(Object count) {
    return '$count слів';
  }

  @override
  String get dicewareWordSeparatorLabel => 'Розділювач слів';

  @override
  String get dicewareSeparatorHyphen => 'Дефіс ( - )';

  @override
  String get dicewareSeparatorSpace => 'Пробіл (   )';

  @override
  String get dicewareSeparatorUnderscore => 'Підкреслення ( _ )';

  @override
  String get dicewareSeparatorDot => 'Крапка ( . )';

  @override
  String get dicewareSeparatorSlash => 'Скісна риска ( / )';

  @override
  String get dicewareWordCasingLabel => 'Регістр слів';

  @override
  String get dicewareCasingLowercase => 'малі літери';

  @override
  String get dicewareCasingTitleCase => 'З Великої Літери';

  @override
  String get dicewareCasingUppercase => 'ВЕЛИКІ ЛІТЕРИ';

  @override
  String get dicewareAppendDigitLabel => 'Додати випадкову цифру (0-9)';

  @override
  String get dicewareAppendSymbolLabel => 'Додати спецсимвол (!@#\$%)';

  @override
  String get customPasswordOptionsTitle => 'Параметри пароля';

  @override
  String customPasswordLengthLabel(Object length) {
    return 'Довжина: $length символів';
  }

  @override
  String customPasswordLengthSliderLabel(Object length) {
    return '$length симв.';
  }

  @override
  String get customPasswordUppercaseLabel => 'Великі літери (A-Z)';

  @override
  String get customPasswordLowercaseLabel => 'Малі літери (a-z)';

  @override
  String get customPasswordNumbersLabel => 'Цифри (0-9)';

  @override
  String get customPasswordSymbolsLabel => 'Символи (!@#\$%^&*)';

  @override
  String get customPasswordExcludeAmbiguousLabel =>
      'Виключити схожі символи (1, l, I, 0, O)';

  @override
  String get keyfileBinarySizeTitle => 'Розмір бінарного ключа';

  @override
  String get keyfileImageResolutionTitle => 'Роздільність графічного ключа';

  @override
  String get keyfilePresetBytes64 => '64 байти (стандарт VeraCrypt)';

  @override
  String get keyfilePresetBytes256 => '256 байтів';

  @override
  String get keyfilePresetBytes2048 => '2 КБ';

  @override
  String get keyfilePresetBytes64kb => '64 КБ';

  @override
  String get keyfilePresetBytes1mb => '1 МБ (максимальна межа)';

  @override
  String get keyfilePresetRes64 => '64 x 64 пікселів (~16 КБ)';

  @override
  String get keyfilePresetRes256 => '256 x 256 пікселів (~256 КБ)';

  @override
  String get keyfilePresetRes512 => '512 x 512 пікселів (~1 МБ)';

  @override
  String get keyfileGenerateNewTooltip => 'Згенерувати новий ключ';

  @override
  String keyfileSizeLabel(Object size) {
    return 'Розмір: $size';
  }

  @override
  String get keyfileFingerprintLabel => 'Відбиток SHA-256';

  @override
  String get keyfileCopyFingerprintTooltip => 'Скопіювати відбиток';

  @override
  String get duplicateFinderNoVaultsTitle => 'Немає відкритих сховищ';

  @override
  String get duplicateFinderNoVaultsMessage =>
      'Змонтуйте принаймні одне сховище, щоб шукати дублікати.';

  @override
  String duplicateFinderConfirmDeleteMessage(Object count, Object size) {
    return 'Назавжди видалити $count дублікат(ів) файлів ($size) зі сховищ? Це неможливо скасувати.';
  }

  @override
  String get duplicateFinderDeletePermanentlyButton => 'Видалити безповоротно';

  @override
  String duplicateFinderDeleteSuccessMessage(Object count) {
    return 'Успішно видалено $count дублікатів файлів.';
  }

  @override
  String get duplicateFinderIntroTitle => '3-етапний точний пошук дублікатів';

  @override
  String get duplicateFinderStagesDescription =>
      '• Етап 1: Групування за розміром (миттєвий аналіз метаданих)\n• Етап 2: Перевірка заголовків (16 КБ SHA-256)\n• Етап 3: Повна звірка хешів SHA-256 (100% збіг байтів)';

  @override
  String get duplicateFinderScanningVaultFallback => 'Сканування сховища...';

  @override
  String duplicateFinderProcessingFileLabel(Object fileName) {
    return 'Обробка: $fileName';
  }

  @override
  String duplicateFinderScanStatsLabel(
    Object scanned,
    Object groups,
    Object saved,
  ) {
    return 'Перевірено файлів: $scanned | Знайдено груп дублікатів: $groups ($saved)';
  }

  @override
  String duplicateFinderGroupsFoundLabel(Object count) {
    return 'Знайдено груп дублікатів: $count';
  }

  @override
  String duplicateFinderGroupsSummaryLabel(Object copies, Object saved) {
    return 'Знайдено $copies копій • Можна звільнити $saved';
  }

  @override
  String duplicateFinderVaultsSelectedLabel(Object count) {
    return 'Вибрано сховищ: $count';
  }

  @override
  String duplicateFinderGroupTitleLabel(
    Object groupIndex,
    Object size,
    Object count,
  ) {
    return 'Група $groupIndex: $size (знайдено копій: $count)';
  }

  @override
  String duplicateFinderRecoverableSpaceLabel(Object size) {
    return 'Можна звільнити: $size';
  }

  @override
  String get duplicateFinderPreviewFileTooltip => 'Переглянути файл';

  @override
  String duplicateFinderPreviewFailedMessage(Object fileName) {
    return 'Не вдалося відкрити перегляд для $fileName';
  }

  @override
  String duplicateFinderPreviewErrorMessage(Object error) {
    return 'Помилка перегляду файлу: $error';
  }

  @override
  String duplicateFinderFilesSelectedLabel(Object count) {
    return 'Вибрано файлів: $count';
  }

  @override
  String duplicateFinderBytesToBeFreedLabel(Object size) {
    return 'Буде звільнено: $size';
  }

  @override
  String duplicateFinderDeleteSelectedButton(Object count) {
    return 'Видалити вибране ($count)';
  }

  @override
  String get vaultBrowserRootFolderLabel => 'Коренева папка';

  @override
  String vaultFilePickerTitle(Object vaultName) {
    return 'Вибір файлів ($vaultName)';
  }

  @override
  String get vaultFilePickerEmptyMessage => 'Папка порожня';

  @override
  String vaultFilePickerConfirmButton(Object count) {
    return 'Вибрати файли ($count)';
  }

  @override
  String vaultFolderPickerTitle(Object vaultName) {
    return 'Вибір папки ($vaultName)';
  }

  @override
  String get vaultFolderPickerEmptyMessage => 'Тут немає підпапок';

  @override
  String get vaultFolderPickerConfirmRootButton => 'Вибрати кореневу папку';

  @override
  String vaultFolderPickerConfirmNamedButton(Object folderName) {
    return 'Вибрати \"$folderName\"';
  }

  @override
  String get singleFileCryptoSelectInputTitle => 'Вибір вхідних файлів';

  @override
  String get singleFileCryptoFromDeviceTitle => 'З пам\'яті пристрою';

  @override
  String get singleFileCryptoFromDeviceSubtitle =>
      'Вибрати файли за допомогою системного провідника';

  @override
  String get singleFileCryptoFromVaultTitle => 'З відкритого сховища';

  @override
  String get singleFileCryptoFromVaultSubtitle =>
      'Вибрати файли з відкритого зашифрованого контейнера';

  @override
  String get singleFileCryptoSelectDestinationTitle =>
      'Вибір папки призначення';

  @override
  String get singleFileCryptoDeviceFolderTitle => 'Папка в пам\'яті пристрою';

  @override
  String get singleFileCryptoDeviceFolderSubtitle =>
      'Зберегти результат у пам\'ять пристрою';

  @override
  String get singleFileCryptoVaultFolderTitle => 'Папка у відкритому сховищі';

  @override
  String get singleFileCryptoVaultFolderSubtitle =>
      'Зберегти результат всередині зашифрованого сховища';

  @override
  String get toolsSectionBackupSync => 'Резервне копіювання та синхронізація';

  @override
  String get toolVaultSyncTitle => 'Синхронізація сховищ';

  @override
  String get toolVaultSyncSubtitle =>
      'Порівняння двох сховищ і копіювання відсутніх або новіших файлів';

  @override
  String get vaultSyncTapToSelect => 'Торкніться, щоб вибрати сховище та папку';

  @override
  String get vaultSyncSwapTooltip => 'Поміняти місцями два сховища';

  @override
  String get vaultSyncIntroTitle => 'Порівняння двох сховищ';

  @override
  String get vaultSyncCompareButton => 'Порівняти';

  @override
  String get vaultSyncComparingLabel => 'Порівняння сховищ…';

  @override
  String get vaultSyncScanFailedTitle => 'Не вдалося прочитати папку';

  @override
  String get vaultSyncScanFailedMessage =>
      'Не вдалося прочитати папку у сховищі, тому порівняння зупинено. Нічого не змінено. Заблокуйте й розблокуйте сховище, потім порівняйте знову.';

  @override
  String vaultSyncCompareStatsLabel(Object dirs, Object entries) {
    return 'Відскановано папок: $dirs | Знайдено відмінностей: $entries';
  }

  @override
  String get vaultSyncInSyncTitle => 'Уже синхронізовано';

  @override
  String vaultSyncInSyncMessage(Object count) {
    return 'Усі $count відповідних файлів ідентичні з обох боків.';
  }

  @override
  String get vaultSyncRecompareButton => 'Порівняти знову';

  @override
  String vaultSyncDifferencesFoundLabel(Object count) {
    return 'Знайдено відмінностей: $count';
  }

  @override
  String vaultSyncInSyncCountLabel(Object count) {
    return '$count файлів уже збігаються з обох боків';
  }

  @override
  String vaultSyncBadgeConflicts(Object count) {
    return '$count потребують перегляду';
  }

  @override
  String get vaultSyncDirectionLabel => 'Напрямок синхронізації';

  @override
  String get vaultSyncDirectionTwoWay => 'Двосторонній';

  @override
  String get vaultSyncDirectionTwoWaySubtitle =>
      'Копіює відсутні файли й новіші версії на інший бік.';

  @override
  String get vaultSyncStatusConflict => 'Потребує перегляду';

  @override
  String get vaultSyncStatusTypeMismatch => 'Невідповідність типу';

  @override
  String get vaultSyncTypeMismatchTooltip =>
      'З одного боку файл, з іншого папка — вирішіть у файловому браузері';

  @override
  String get vaultSyncChangeActionTooltip => 'Змінити дію синхронізації';

  @override
  String vaultSyncChangesQueuedLabel(Object count) {
    return 'У черзі змін: $count';
  }

  @override
  String get vaultSyncSyncNowButton => 'Синхронізувати зараз';

  @override
  String get vaultSyncConfirmTitle => 'Почати синхронізацію?';

  @override
  String vaultSyncConfirmMessage(Object count, Object bytes) {
    return 'Копіює $count елементів ($bytes) між двома сторонами. Файли з однаковими іменами буде перезаписано.';
  }

  @override
  String vaultSyncPickLocationTitle(Object side) {
    return 'Виберіть сховище та папку ($side)';
  }

  @override
  String get vaultSyncOverlapWarning =>
      'Папки не можуть збігатися чи бути вкладеними одна в одну.';

  @override
  String vaultSyncPlaintextWarning(Object targets) {
    return 'Файли, скопійовані зі сховища до $targets, зберігаються без шифрування.';
  }

  @override
  String get vaultSyncTargetKindVault => 'Зашифроване сховище';

  @override
  String get vaultSyncTargetKindDevice => 'Пам\'ять пристрою · незашифровано';

  @override
  String get vaultSyncTargetKindProvider =>
      'Провайдер документів · незашифровано';

  @override
  String get vaultSyncEnableLocalStorageTooltip =>
      'Увімкнути доступ до локального сховища';

  @override
  String get vaultSyncNoStoragesTitle => 'Немає сховищ для синхронізації';

  @override
  String get vaultSyncNoStoragesMessage =>
      'Додайте папку чи постачальника кнопкою + або змонтуйте сховище.';

  @override
  String get vaultSyncReadOnlyBadge => 'Лише для читання';

  @override
  String get vaultSyncReadOnlyTooltip =>
      'Сховище лише для читання — копіювати до нього файли не можна';

  @override
  String get vaultSyncSyncingButton => 'Синхронізація…';

  @override
  String get vaultSyncNotEnoughSpaceTitle => 'Недостатньо місця';

  @override
  String vaultSyncNotEnoughSpaceMessage(
    Object side,
    Object required,
    Object free,
  ) {
    return 'Недостатньо місця на $side: потрібно $required, вільно $free.';
  }

  @override
  String get removeMasterPasswordTitle => 'Видалити головний пароль';

  @override
  String get confirmRemoveMasterPasswordMessage =>
      'Введіть поточний головний пароль для підтвердження видалення:';

  @override
  String get incorrectPassword => 'Неправильний пароль';

  @override
  String get rememberPerFolderLayoutLabel =>
      'Пам\'ятати вигляд і сортування для кожної папки';

  @override
  String get rememberPerFolderLayoutDesc =>
      'Зберігати вигляд (список, сітка, мозаїка) і порядок сортування для кожної папки';

  @override
  String get defaultFolderLayoutLabel => 'Стандартний вигляд папки';

  @override
  String get fileInfoAction => 'Інформація';

  @override
  String get goToLocationAction => 'Перейти до розташування';

  @override
  String get copyPathAction => 'Копіювати шлях';

  @override
  String get automationTileTitle => 'Автоматизація';

  @override
  String get automationTileSubtitle =>
      'Дозволити автоматизації розблоковувати, блокувати, імпортувати або експортувати файли цього сховища';

  @override
  String get automationScreenTitle => 'Автоматизація';

  @override
  String get automationUsbUnsupportedMessage =>
      'Автоматизація наразі недоступна для сховищ на USB-накопичувачах.';

  @override
  String get automationThisVaultSectionHeader => 'Це сховище';

  @override
  String get automationAccessLabel => 'Доступ для автоматизації';

  @override
  String get automationPasswordSectionHeader => 'Пароль для автоматизації';

  @override
  String get automationPasswordStoredHint =>
      'Для UNLOCK_VAULT без нагляду збережено пароль. Збережіть новий, щоб замінити його, або порожній, щоб видалити. Автоматизація також може надсилати пароль у broadcast.';

  @override
  String get automationPasswordNotStoredHint =>
      'Необов\'язково. Без нього автоматизація має надсилати пароль у кожному broadcast UNLOCK_VAULT.';

  @override
  String get automationNewPasswordFieldLabel => 'Новий пароль';

  @override
  String get automationPasswordFieldLabel => 'Пароль';

  @override
  String get automationClearPasswordButton => 'Очистити збережений пароль';

  @override
  String get automationSavePasswordButton => 'Зберегти пароль';

  @override
  String get automationTokenSectionHeader => 'Токен API';

  @override
  String get automationTokenDescription =>
      'Спільний для всіх сховищ із доступом автоматизації. Надсилається в кожному broadcast; хибний або відсутній токен мовчки ігнорується.';

  @override
  String get automationRegenerateTokenButton => 'Згенерувати новий токен';

  @override
  String get automationRegenerateTokenDialogTitle => 'Згенерувати новий токен?';

  @override
  String get automationRegenerateTokenDialogMessage =>
      'Профілі Tasker і макроси MacroDroid, що використовують поточний токен, мовчки перестануть працювати, доки ви їх не оновите.';

  @override
  String get automationRegenerateConfirmLabel => 'Згенерувати';

  @override
  String get automationTokenRegeneratedMessage => 'Токен оновлено.';

  @override
  String get automationRegenerateTokenFailedMessage =>
      'Не вдалося згенерувати новий токен.';

  @override
  String get automationUpdateSettingsFailedMessage =>
      'Не вдалося оновити налаштування автоматизації.';

  @override
  String get automationSavePasswordFailedMessage =>
      'Не вдалося зберегти пароль автоматизації.';

  @override
  String get automationPasswordClearedMessage =>
      'Пароль автоматизації очищено.';

  @override
  String get automationPasswordSavedMessage =>
      'Пароль автоматизації збережено.';

  @override
  String get automationConfigSectionHeader => 'Параметри конфігурації';

  @override
  String get automationConfigIntro =>
      'Торкніться значення, щоб скопіювати. У Tasker використовуйте «Send Intent», у MacroDroid — «Intent» з Intent Type, встановленим на Broadcast. Activity або Service завершуються помилкою «unable to find explicit activity class».';

  @override
  String get automationConfigPackageLabel => 'Ім\'я пакета';

  @override
  String get automationConfigClassLabel => 'Клас ресивера';

  @override
  String get automationConfigVaultUriLabel => 'URI цього сховища';

  @override
  String get automationConfigActionsSectionHeader => 'Дії broadcast';

  @override
  String get automationActionUnlockLabel => 'Розблокувати сховище';

  @override
  String get automationActionLockLabel => 'Заблокувати сховище';

  @override
  String get automationActionImportLabel => 'Імпортувати файл';

  @override
  String get automationActionExportLabel => 'Експортувати файл';

  @override
  String get automationActionWipeLabel => 'Безповоротно стерти файл';

  @override
  String get automationActionEmergencyLockLabel =>
      'Екстрене блокування (Рівень 1)';

  @override
  String get automationActionEmergencyPurgeLabel => 'Екстрене очищення';

  @override
  String get automationTierOffLabel => 'Вимкнено';

  @override
  String get automationTierOffSubtitle =>
      'Автоматизація не має доступу до цього сховища';

  @override
  String get automationTierLifecycleLabel => 'Лише розблокування / блокування';

  @override
  String get automationTierLifecycleSubtitle =>
      'Автоматизація може лише розблоковувати та блокувати це сховище';

  @override
  String get automationTierFullLabel =>
      'Розблокування / блокування + імпорт/експорт файлів + синхронізація';

  @override
  String get automationTierFullSubtitle =>
      'Автоматизація також може синхронізувати папки та імпортувати чи експортувати файли, поки це сховище розблоковано';

  @override
  String get automationTutorialLinkLabel => 'Читати повну покрокову інструкцію';

  @override
  String get showHiddenFilesLabel => 'Показувати приховані файли';

  @override
  String get showHiddenFilesDesc =>
      'Відображати файли з крапкою на початку та системні папки';

  @override
  String get dontAskAgain => 'Більше не запитувати';

  @override
  String get deleteAfterImportLabel => 'Видалення файлів після імпорту';

  @override
  String get deleteAfterImportModeAsk => 'Запитувати щоразу';

  @override
  String get deleteAfterImportModeAskSubtitle =>
      'Запитувати, чи видаляти оригінальні файли після завершення імпорту';

  @override
  String get deleteAfterImportModeKeep => 'Залишати оригінали (не видаляти)';

  @override
  String get deleteAfterImportModeKeepSubtitle =>
      'Ніколи не видаляти оригінальні файли та не запитувати';

  @override
  String get deleteAfterImportModeDelete => 'Видаляти оригінали автоматично';

  @override
  String get deleteAfterImportModeDeleteSubtitle =>
      'Автоматично видаляти оригінали з пристрою після імпорту';

  @override
  String get deleteAfterImportVaultSettingLabel =>
      'Видалення файлів після імпорту для цього сховища';

  @override
  String get deleteAfterImportInheritGlobal => 'Успадкувати глобальне значення';

  @override
  String deleteAfterImportInheritGlobalSubtitle(String mode) {
    return 'Використовується глобальне значення: $mode';
  }

  @override
  String get deleteAfterImportVaultAsk => 'Запитувати щоразу';

  @override
  String get deleteAfterImportVaultKeep => 'Завжди зберігати вихідні файли';

  @override
  String get deleteAfterImportVaultDelete => 'Завжди видаляти вихідні файли';

  @override
  String get wizardBackButton => 'Назад';

  @override
  String get wizardNextButton => 'Далі';

  @override
  String get wizardStepBasicInfoTitle => 'Основні дані';

  @override
  String get wizardStepReviewTitle => 'Огляд';

  @override
  String get wizardCreateTypePrompt => 'Що ви хочете створити?';

  @override
  String get wizardChooseFormatPrompt => 'Виберіть формат контейнера';

  @override
  String get wizardEncryptionDetailsRowTitle => 'Параметри шифрування';

  @override
  String get wizardSummaryTitle => 'Підсумок';

  @override
  String get wizardSummaryPasswordLabel => 'Пароль';

  @override
  String get wizardPasswordSetValue => 'Встановлено';

  @override
  String get wizardPasswordNotSetValue =>
      'Не встановлено (використовуються ключ. файли)';

  @override
  String get wizardSummaryKeyfilesLabel => 'Ключ. файли';

  @override
  String get wizardSummaryPimDefaultValue => 'За замовчуванням';

  @override
  String get wizardSummaryPimLabel => 'PIM';

  @override
  String get wizardSummaryDriveLabel => 'USB-диск';

  @override
  String get sectionKeyStorageIntegration =>
      'Зберігання ключів та системний доступ';

  @override
  String get advancedOptionsTitle => 'Розширені параметри';

  @override
  String get audioTrackTitle => 'Аудіодоріжка';

  @override
  String get noAudioTracksAvailable => 'Немає доступних аудіодоріжок';

  @override
  String trackNumberLabel(int number) {
    return 'Доріжка $number';
  }

  @override
  String subtitleTrackNumberLabel(int number) {
    return 'Субтитри $number';
  }

  @override
  String get offLabel => 'Вимкнено';

  @override
  String get externalSubtitlesLabel => 'Зовнішні субтитри (.srt/.vtt)';

  @override
  String get subtitleSizeSmall => 'S';

  @override
  String get subtitleSizeMedium => 'M';

  @override
  String get subtitleSizeLarge => 'L';

  @override
  String get subtitleSizeExtraLarge => 'XL';

  @override
  String get subtitlePositionLabel => 'Позиція';

  @override
  String get subtitlePositionBottom => 'Внизу';

  @override
  String get subtitlePositionLower => 'Нижче центру';

  @override
  String get subtitlePositionCenter => 'По центру';

  @override
  String get subtitlePositionTop => 'Вгорі';

  @override
  String get editImageAction => 'Редагувати зображення';

  @override
  String get imageEditorUnsupportedFormatMessage =>
      'Цей формат зображення не підтримується для редагування.';

  @override
  String get cropToolLabel => 'Обрізати';

  @override
  String get drawToolLabel => 'Малювати';

  @override
  String get textToolLabel => 'Текст';

  @override
  String get redactToolLabel => 'Приховати';

  @override
  String get rotateRightTooltip => 'Повернути праворуч';

  @override
  String get cropAspectFreeLabel => 'Довільно';

  @override
  String get cropAspectSquareLabel => 'Квадрат';

  @override
  String get cropAspectOriginalLabel => 'Оригінал';

  @override
  String get resetImageTooltip => 'Скинути до оригіналу';

  @override
  String get resetImageConfirmTitle => 'Скинути зображення?';

  @override
  String get resetImageConfirmMessage =>
      'Скасовує всі зміни обрізання й малювання в цьому сеансі.';

  @override
  String get addTextAnnotationTitle => 'Додати текст';

  @override
  String get addTextAnnotationHint => 'Введіть текст…';

  @override
  String get saveImageSheetTitle => 'Зберегти зміни';

  @override
  String get saveAsNewFileOption => 'Зберегти як новий файл';

  @override
  String get overwriteOriginalOption => 'Перезаписати оригінал';

  @override
  String get newFileNameLabel => 'Назва файлу';

  @override
  String get imageEditorPngNoteMessage =>
      'Відредаговані зображення зберігаються у форматі PNG.';

  @override
  String get imageSavedMessage => 'Зображення збережено';

  @override
  String imageSaveFailedMessage(String error) {
    return 'Не вдалося зберегти зображення: $error';
  }

  @override
  String get advancedRenameButton => 'Розширено';

  @override
  String get advancedRenameBatchTitle => 'Пакетне перейменування';

  @override
  String get advancedRenameRulesTab => 'Правила';

  @override
  String advancedRenamePreviewTab(int count) {
    return 'Перегляд ($count)';
  }

  @override
  String get advancedRenameSearchReplaceTitle => 'Пошук і заміна';

  @override
  String get advancedRenameFindTextLabel => 'Знайти текст';

  @override
  String get advancedRenameFindTextHint =>
      'Введіть текст або шаблон для пошуку...';

  @override
  String get advancedRenameReplaceWithLabel => 'Замінити на';

  @override
  String get advancedRenameReplaceWithHint => 'Новий текст або змінні...';

  @override
  String get advancedRenameInsertVariableTooltip =>
      'Вставити токен динамічної змінної';

  @override
  String get advancedRenameDateTimeTokens => 'ТОКЕНИ ДАТИ ТА ЧАСУ';

  @override
  String advancedRenameStandardDate(String token) {
    return 'Стандартна дата ($token)';
  }

  @override
  String advancedRenameYearFourDigit(String token) {
    return 'Рік (4 цифри) ($token)';
  }

  @override
  String advancedRenameMonth(String token) {
    return 'Місяць ($token)';
  }

  @override
  String advancedRenameDayOfMonth(String token) {
    return 'День місяця ($token)';
  }

  @override
  String advancedRenameTime(String token) {
    return 'Час ($token)';
  }

  @override
  String get advancedRenameDynamicIdentifiers => 'ДИНАМІЧНІ ІДЕНТИФІКАТОРИ';

  @override
  String advancedRenameUniqueUuid(String token) {
    return 'Унікальний UUID v4 ($token)';
  }

  @override
  String get advancedRenameRandomAlphanumeric =>
      'Випадкові букви та цифри (8 симв.)';

  @override
  String get advancedRenameRandomDigits => 'Випадкові цифри (6 цифр)';

  @override
  String get advancedRenameEmbeddedCounter => 'ВБУДОВАНИЙ ЛІЧИЛЬНИК';

  @override
  String advancedRenamePaddedCounter(String token) {
    return 'Лічильник із доповненням ($token)';
  }

  @override
  String get advancedRenameRegex => 'Регулярний вираз';

  @override
  String get advancedRenameMatchCase => 'Враховувати регістр';

  @override
  String get advancedRenameAllOccurrences => 'Усі входження';

  @override
  String get advancedRenameScopeFormatting => 'Область дії та форматування';

  @override
  String get advancedRenameApplyChangesTo => 'Застосувати зміни до';

  @override
  String get advancedRenameFilename => 'Назва файлу';

  @override
  String get advancedRenameExtension => 'Розширення';

  @override
  String get advancedRenameBoth => 'Назва та розширення';

  @override
  String get advancedRenameCaseTransformation => 'Зміна регістру';

  @override
  String get advancedRenameNoChange => 'Без змін';

  @override
  String get advancedRenameTitleCase => 'Кожне З Великої';

  @override
  String get advancedRenameCapitalize => 'Перша велика';

  @override
  String get advancedRenameSequentialCounter => 'Послідовний лічильник';

  @override
  String get advancedRenameCounterDescription =>
      'Додавати порядкові номери на початку або в кінці';

  @override
  String get advancedRenameSuffix => 'Суфікс (у кінці)';

  @override
  String get advancedRenamePrefix => 'Префікс (на початку)';

  @override
  String get advancedRenameStartAt => 'Починати з';

  @override
  String get advancedRenameDigits => 'Кількість цифр';

  @override
  String get advancedRenameDigitsHint => 'наприклад 2 (01)';

  @override
  String get advancedRenameSeparator => 'Розділювач';

  @override
  String get advancedRenameSeparatorHint => '_ або -';

  @override
  String get advancedRenameLivePreview => 'Попередній перегляд';

  @override
  String get advancedRenameDeselect => 'Зняти вибір';

  @override
  String get advancedRenameSelectAll => 'Вибрати все';

  @override
  String get advancedRenameNoFilesSelected => 'Файли не вибрано';

  @override
  String get advancedRenameNameConflictDetected => 'Виявлено конфлікт імен';

  @override
  String get advancedRenameCheckPreviewToFix =>
      'Перейдіть на вкладку «Перегляд», щоб виправити';

  @override
  String get advancedRenameReadyToRename => 'Готово до перейменування';

  @override
  String get advancedRenameErrorsDetected => 'Виявлено помилки';

  @override
  String advancedRenameApply(int count) {
    return 'Застосувати ($count)';
  }

  @override
  String get advancedRenameNameCollisionWithinBatch =>
      'Конфлікт імен у межах пакету.';

  @override
  String get advancedRenameCollidesWithUnselectedFile =>
      'Конфліктує з невибраним файлом.';

  @override
  String advancedRenameReadyCount(int valid, int total) {
    return '$valid готово до перейменування (загалом $total)';
  }

  @override
  String advancedRenameReadyOfTotal(int valid, int total) {
    return '$valid з $total готово';
  }

  @override
  String advancedRenameRenamedItems(int succeeded, int failed) {
    return 'Перейменовано елементів: $succeeded (помилок: $failed).';
  }

  @override
  String advancedRenameSuccessfullyRenamed(int count) {
    return 'Успішно перейменовано елементів: $count.';
  }

  @override
  String get advancedRenameMonthsFull =>
      'Січень|Лютий|Березень|Квітень|Травень|Червень|Липень|Серпень|Вересень|Жовтень|Листопад|Грудень';

  @override
  String get advancedRenameMonthsAbbr =>
      'Січ|Лют|Бер|Кві|Тра|Чер|Лип|Сер|Вер|Жов|Лис|Гру';

  @override
  String get advancedRenameDaysFull =>
      'Понеділок|Вівторок|Середа|Четвер|П\'ятниця|Субота|Неділя';

  @override
  String get advancedRenameDaysAbbr => 'Пн|Вт|Ср|Чт|Пт|Сб|Нд';

  @override
  String get advancedRenameResolveConflicts =>
      'Вирішіть конфлікти імен перед застосуванням';

  @override
  String advancedRenameChangedCount(int changed, int total) {
    return '$changed з $total';
  }

  @override
  String get automationKeyfilesPimSectionHeader => 'Ключ. файли та PIM';

  @override
  String get automationKeyfilesPimDescription =>
      'Зберігається разом із паролем автоматизації та використовується так само в UNLOCK_VAULT — для сховищ VeraCrypt/LUKS, яким потрібен ключовий файл або нестандартний PIM.';

  @override
  String get automationSavePimButton => 'Зберегти PIM';

  @override
  String get automationCameraDescription =>
      'Дозволяє автоматизації запускати TAKE_PHOTO / START_RECORDING / STOP_RECORDING / START_AUDIO_RECORDING / STOP_AUDIO_RECORDING для цього сховища. За умовчанням вимкнено навіть за повного доступу: для фото не потрібен індикатор на екрані, тож це окремий дозвіл.';

  @override
  String get automationOverlayPermissionTitle => 'Показ поверх інших програм';

  @override
  String get automationPimSavedMessage => 'PIM збережено';

  @override
  String get automationActionImportFolderLabel => 'Імпортувати папку';

  @override
  String get automationActionExportFolderLabel => 'Експортувати папку';

  @override
  String get automationActionTakePhotoLabel => 'Зробити фото';

  @override
  String get automationActionStartAudioRecordingLabel => 'Почати запис аудіо';

  @override
  String get automationActionStopAudioRecordingLabel => 'Зупинити запис аудіо';

  @override
  String get filePropertiesSectionHeader => 'ВЛАСТИВОСТІ ФАЙЛУ';

  @override
  String get fullPathLabel => 'Повний шлях';

  @override
  String get modifiedLabel => 'Змінено';

  @override
  String get vaultLabel => 'Сховище';

  @override
  String get mediaDimensionsSectionHeader => 'МЕДІА ТА РОЗМІРИ';

  @override
  String get resolutionLabel => 'Роздільна здатність';

  @override
  String get aspectRatioLabel => 'Співвідношення сторін';

  @override
  String get formatLabel => 'Формат';

  @override
  String get exifCameraDataSectionHeader => 'ДАНІ EXIF ТА КАМЕРИ';

  @override
  String get cameraLabel => 'Камера';

  @override
  String get lensLabel => 'Об\'єктив';

  @override
  String get dateTakenLabel => 'Дата знімання';

  @override
  String get shutterSpeedLabel => 'Витримка';

  @override
  String get apertureLabel => 'Діафрагма';

  @override
  String get isoLabel => 'ISO';

  @override
  String get focalLengthLabel => 'Фокусна відстань';

  @override
  String get flashLabel => 'Спалах';

  @override
  String get softwareLabel => 'Програмне забезпечення';

  @override
  String get gpsLocationLabel => 'Місцезнаходження GPS';

  @override
  String get integrityChecksumSectionHeader => 'ЦІЛІСНІСТЬ І КОНТРОЛЬНА СУМА';

  @override
  String get computingHashMessage => 'Обчислення хешу…';

  @override
  String get copyDiagnosticsButton => 'Копіювати діагностику';

  @override
  String get hwAcceleratedBadge => 'АПАРАТНЕ ПРИСКОРЕННЯ';

  @override
  String get swDecoderBadge => 'ПРОГРАМНИЙ ДЕКОДЕР';

  @override
  String get videoDecoderHardwareSection =>
      'ВІДЕОДЕКОДЕР ТА АПАРАТНЕ ЗАБЕЗПЕЧЕННЯ';

  @override
  String get decoderNameLabel => 'Назва декодера';

  @override
  String get accelerationLabel => 'Прискорення';

  @override
  String get hardwareGpuDirect => 'Апаратне (GPU Direct)';

  @override
  String get softwareCpuFallback => 'Програмне (резервний CPU)';

  @override
  String get unknownValue => 'Невідомо';

  @override
  String get framerateLabel => 'Частота кадрів';

  @override
  String get variableOrUnknown => 'Змінна / Невідомо';

  @override
  String get videoCodecLabel => 'Відеокодек';

  @override
  String get autoDetected => 'Автовизначено';

  @override
  String get colorFormatLabel => 'Формат кольору';

  @override
  String get initLatencyLabel => 'Затримка ініціалізації';

  @override
  String get audioEngineSection => 'АУДІОДВИГУН';

  @override
  String get audioDecoderLabel => 'Аудіодекодер';

  @override
  String get audioCodecLabel => 'Аудіокодек';

  @override
  String get pipelineHealthSection => 'КОНВЕЄР ТА СТАН';

  @override
  String get playbackStateLabel => 'Стан відтворення';

  @override
  String get decryptedBufferLabel => 'Розшифрований буфер';

  @override
  String secondsCached(String seconds) {
    return '$seconds с кешовано';
  }

  @override
  String get droppedFramesLabel => 'Втрачені кадри';

  @override
  String nFrames(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count кадрів',
      many: '$count кадрів',
      few: '$count кадри',
      one: '1 кадр',
    );
    return '$_temp0';
  }

  @override
  String get sourceStorageLabel => 'Джерело сховища';

  @override
  String directJniStreamSource(int volId) {
    return 'Прямий потік C++ JNI (volId=$volId)';
  }

  @override
  String get filesTabLabel => 'Файли';

  @override
  String get filesPermissionMessage =>
      'Надайте доступ для перегляду файлів на вашому пристрої.';

  @override
  String get filesEmptyMessage => 'Ця папка порожня.';

  @override
  String get filesDeleteFailed => 'Не вдалося видалити';

  @override
  String get toolHeaderBackupTitle => 'Резервна копія заголовка';

  @override
  String get toolHeaderBackupSubtitle =>
      'Резервне копіювання та відновлення заголовків контейнерів і конфігурацій сховищ';

  @override
  String get headerBackupModeExport => 'Зберегти';

  @override
  String get headerBackupModeRestore => 'Відновити';

  @override
  String get headerBackupPickExportTarget =>
      'Виберіть, для чого створити резервну копію.';

  @override
  String get headerBackupPickRestoreTarget =>
      'Виберіть, куди відновити резервну копію.';

  @override
  String get headerBackupTargetContainerSubtitle =>
      'VeraCrypt, LUKS1 або LUKS2';

  @override
  String get headerBackupTargetFolderSubtitle =>
      'gocryptfs, CryFS або Cryptomator';

  @override
  String get headerBackupExportInfoBanner =>
      'Заголовок контейнера містить ключовий матеріал. Якщо його втрачено (пошкоджені сектори, невдалий запис), дані неможливо відновити, навіть якщо вони цілі. Папкові сховища зберігають це в одному невеликому файлі конфігурації в корені. Зберігайте резервну копію окремо від контейнера.';

  @override
  String get headerBackupRestoreInfoBanner =>
      'Відновлення перезаписує заголовок (або файл конфігурації) цілі резервною копією. Копію спершу перевіряють на відповідність цьому формату, але переконайтеся, що вибрано правильну ціль.';

  @override
  String headerBackupUnhealthyExportWarning(String diagnosis) {
    return 'Цей контейнер у несправному стані ($diagnosis); резервна копія матиме ту саму проблему. Спершу запустіть «Перевірка та відновлення» або все одно створіть копію, якщо це ваш єдиний шанс.';
  }

  @override
  String get headerBackupBackUpAnyway => 'Все одно створити копію';

  @override
  String get headerBackupExportHeader => 'Експортувати заголовок';

  @override
  String get headerBackupSavedBanner =>
      'Резервну копію збережено. Зберігайте її окремо від контейнера.';

  @override
  String get headerBackupSaveBackupFile => 'Зберегти файл резервної копії';

  @override
  String get headerBackupPickBackupFile => 'Вибрати файл резервної копії';

  @override
  String get headerBackupMismatchFolderVaultError =>
      'Ця резервна копія для папкового сховища, але ціль — файл контейнера.';

  @override
  String get headerBackupMismatchContainerFileError =>
      'Ця резервна копія для файлу контейнера, але ціль — папкове сховище.';

  @override
  String get headerBackupRestoredSuccess => 'Заголовок відновлено.';

  @override
  String get headerBackupRestore => 'Відновити';

  @override
  String headerBackupBackedUpAt(String date) {
    return 'створено $date';
  }

  @override
  String get headerBackupLogIdle => 'Журнал консолі очікує дій...';

  @override
  String get compositeCreateScreenTitle => 'Створити композитний контейнер';

  @override
  String get compositeProcessingStatus => 'Обробка…';

  @override
  String compositeCarrierFilesCountHeader(int count) {
    return 'Файли-носії ($count)';
  }

  @override
  String get compositeAddCarrierFilesTitle => 'Додати файли-носії';

  @override
  String get compositeAddCarrierFilesSubtitle =>
      'Виберіть зображення, відео, аудіо або документи';

  @override
  String get compositeBrowseButtonLabel => 'Огляд';

  @override
  String compositeCarrierAllocatableSubtitle(String format, String size) {
    return '$format • Доступно: $size';
  }

  @override
  String get compositeCarrierAnalyzingStatus => 'Аналіз…';

  @override
  String get compositeTotalUsableCapacityHeader => 'Загальна корисна місткість';

  @override
  String compositeCapacityDistributedSubtitle(int count) {
    return 'Розподілено між $count файлами (вирівняно за секторами 512 Б)';
  }

  @override
  String get compositePimFieldLabel => 'PIM (Персональний множник ітерацій)';

  @override
  String get compositeRememberContainerTitle => 'Запам\'ятати цей контейнер';

  @override
  String get compositeRememberContainerSubtitle =>
      'Закріпіть на панелі, щоб не вибирати ці файли знову. Відомості про пов\'язані файли зберігаються зашифрованими на цьому пристрої.';

  @override
  String get compositeEncryptionAndFilesystemHeader =>
      'Шифрування та файлова система';

  @override
  String get compositeEncryptionAlgorithmLabel => 'Алгоритм шифрування';

  @override
  String get compositeHashAlgorithmLabel => 'Хеш-алгоритм (KDF)';

  @override
  String get compositeFilesystemTypeLabel => 'Тип файлової системи';

  @override
  String get compositeQuickFormatTitle => 'Швидке форматування';

  @override
  String get compositeQuickFormatSubtitle =>
      'Пропускає заповнення нулями виділеного простору носія';

  @override
  String get compositeCreateContainerButton => 'Створити контейнер';

  @override
  String get compositeCreateSuccessMessage =>
      'Композитний контейнер успішно створено!';

  @override
  String compositeDefaultContainerName(int count) {
    return 'Композитний контейнер (файлів: $count)';
  }

  @override
  String get compositeAlreadyHaveUnlockPrompt =>
      'Вже маєте композитний контейнер? Розблокувати та змонтувати';

  @override
  String compositeBadgeMultipleCarriers(int count) {
    return 'Композитний (носіїв: $count)';
  }

  @override
  String get compositeBadgeSingleCarrier => 'Композитний носій (вибрано 1)';

  @override
  String get compositeBadgeDefault => 'Композитний контейнер';

  @override
  String get compositeSingleCarrierWarningBanner =>
      'Виявлено складений носій. Для розблокування потрібні всі файли-носії.';

  @override
  String get compositeCarriersMissingTitle => 'Відсутні композитні носії';

  @override
  String get compositeCarriersMissingExplanation =>
      'Один або кілька файлів-носіїв переміщено чи вони недоступні.';

  @override
  String get compositeRelocateCarriersButton => 'Вказати розташування носіїв';

  @override
  String get generateStrongPasswordTooltip => 'Згенерувати надійний пароль';

  @override
  String get cryfsBlockSizeDefaultLabel => '32 КіБ (за замовчуванням)';

  @override
  String get hiddenVolumeConfiguredInNextStepNotice =>
      'Параметри прихованого тому задаються на наступному кроці.';

  @override
  String get hiddenVolumeExplanationBanner =>
      'Прихований том розміщується у вільному місці зовнішнього тому. Його пароль і ключові файли МАЮТЬ відрізнятися від пароля й ключових файлів зовнішнього тому.';

  @override
  String get hiddenVolumeCredentialsSectionHeader =>
      'Облікові дані прихованого тому';

  @override
  String get hiddenVolumeSizeAndFormatSectionHeader =>
      'Розмір і формат прихованого тому';

  @override
  String get shareSheetIntegrationTitle =>
      'Інтеграція з меню спільного доступу';

  @override
  String get shareSheetIntegrationSubtitle =>
      'Дозволити іншим застосункам надсилати файли до сховища через меню «Поділитися» в Android.';

  @override
  String get shareSheetIntegrationUpdateErrorMessage =>
      'Не вдалося оновити інтеграцію з меню спільного доступу.';

  @override
  String get autoLockOnShareImportTitle => 'Автоблокування після імпорту';

  @override
  String get autoLockOnShareImportSubtitle =>
      'Повторно блокувати сховище, розблоковане лише для імпорту надісланого файлу';

  @override
  String get shareImportExpiredMessage =>
      'Нічого імпортувати — термін дії запиту на спільний доступ закінчився.';

  @override
  String get sharedFileDefaultDisplayName => 'Отриманий файл';

  @override
  String importingSharedFilesMessage(int count, String destination) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Імпортування $count файлів до $destination',
      many: 'Імпортування $count файлів до $destination',
      few: 'Імпортування $count файлів до $destination',
      one: 'Імпортування 1 файлу до $destination',
    );
    return '$_temp0';
  }

  @override
  String sharedFileSavedMessage(int count, String destination) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Збережено $count файлів у $destination',
      many: 'Збережено $count файлів у $destination',
      few: 'Збережено $count файли у $destination',
      one: 'Збережено 1 файл у $destination',
    );
    return '$_temp0';
  }

  @override
  String get sharedFileSaveFailedMessage =>
      'Не вдалося зберегти отриманий файл.';

  @override
  String get saveToVaultTitle => 'Зберегти у сховищі';

  @override
  String get noVaultsAvailableAddFromDashboardPrompt =>
      'Сховищ поки немає. Спочатку додайте сховище на панелі керування.';

  @override
  String get vaultStatusUnlocked => 'Розблоковано';

  @override
  String get vaultStatusLocked => 'Заблоковано';

  @override
  String get compositeCarrierGrowthSectionHeader => 'Маскування та місткість';

  @override
  String get compositeCarrierGrowthSliderTitle => 'Збільшення файлів-носіїв';

  @override
  String compositeCarrierGrowthPercentLabel(int percent) {
    return '+$percent% на файл';
  }

  @override
  String get compositeCarrierGrowthUltraStealthDesc =>
      'Ультрамаскування (~5%): Розмір файлів майже не змінюється. Абсолютно не відрізняється від природних відхилень сенсора камери.';

  @override
  String get compositeCarrierGrowthRecommendedDesc =>
      'Рекомендовано (~10%): Баланс між маскуванням і достатньою місткістю сховища.';

  @override
  String get compositeCarrierGrowthHighCapacityDesc =>
      'Висока місткість (~20%+): Максимізує простір сховища, проте файли-носії відчутно збільшуються.';

  @override
  String get emergencyPanicTitle => 'Екстрене очищення та захист від примусу';

  @override
  String get emergencyPanicSubtitle =>
      'Екстрені тригери, плитка швидких налаштувань, PanicKit і розблокування під примусом';

  @override
  String get sectionPanicTiers => 'Рівень екстреного очищення';

  @override
  String get panicTierSessionLabel => 'Рівень 1: Очищення сеансу';

  @override
  String get panicTierSessionSubtitle =>
      'Розмонтувати сховища, обнулити пам\'ять, видалити збережені паролі';

  @override
  String get panicTierCredentialLabel => 'Рівень 2: Очищення облікових даних';

  @override
  String get panicTierCredentialSubtitle =>
      'Стерти список сховищ, скинути головне блокування й налаштування, очистити Keystore';

  @override
  String get panicTierNuclearLabel => 'Рівень 3: Повне знищення (Nuclear Wipe)';

  @override
  String get panicTierNuclearSubtitle =>
      'Заповнити нулями й знищити все сховище застосунку, потім запросити видалення';

  @override
  String get panicQuickTileTitle => 'Плитка швидких налаштувань';

  @override
  String get panicQuickTileSubtitle =>
      'Увімкнути плитку швидких налаштувань для миттєвого запуску налаштованого рівня очищення';

  @override
  String get triggerPanicNowTitle => 'Запустити екстрене очищення';

  @override
  String get triggerPanicNowSubtitle =>
      'Негайно виконати налаштований рівень екстреного очищення';

  @override
  String get triggerPanicConfirmTitle => 'Виконати екстрене очищення?';

  @override
  String triggerPanicConfirmMessage(String tier) {
    return 'Негайно виконує $tier. Відкриті контейнери та облікові дані очищаються відповідно до цього рівня.';
  }

  @override
  String get triggerPanicButton => 'Очистити зараз';

  @override
  String get sectionPanicBootTrigger => 'Очищення під час перезавантаження';

  @override
  String get panicBootTriggerLevelLabel =>
      'Рівень для запуску під час перезавантаження';

  @override
  String get panicBootTriggerArmTitle =>
      'Активувати для наступного перезавантаження';

  @override
  String panicBootTriggerArmedSubtitle(Object tier) {
    return 'Активовано — $tier виконається під час наступного завантаження, після чого знімається';
  }

  @override
  String get panicBootTriggerDisarmedSubtitle =>
      'Вимкнено — під час перезавантаження пристрій працюватиме у звичайному режимі';

  @override
  String get panicBootTriggerConfirmTitle =>
      'Активувати очищення під час перезавантаження?';

  @override
  String panicBootTriggerConfirmMessage(Object tier) {
    return 'Під час наступного завантаження (зокрема звичайного перезапуску чи автоматичного оновлення) $tier виконається автоматично ще до відкриття застосунку. Спрацьовує один раз, після чого знімається з охорони.';
  }

  @override
  String get panicBootTriggerArmButton => 'Активувати';

  @override
  String get panicBootTriggerArmedSuccessMessage =>
      'Тригер під час перезавантаження активовано';

  @override
  String get panicBootTriggerDisarmedSuccessMessage =>
      'Тригер під час перезавантаження вимкнено';

  @override
  String get sectionPanicKit => 'Служба реагування PanicKit';

  @override
  String get panicKitEnableSubtitle =>
      'Дозволити спареним застосункам паніки (напр., Ripple, Wasted) запускати паніку';

  @override
  String get panicKitEnforcePairingTitle => 'Вимагати сполучення програм';

  @override
  String get panicKitEnforcePairingSubtitle =>
      'Перевіряти ідентичність пакета й SHA-256-відбиток сертифіката під час кожного запуску';

  @override
  String get panicKitPairedAppLabel => 'Підключена програма запуску';

  @override
  String get panicKitNoAppPaired => 'Немає підключених програм';

  @override
  String get panicKitUnpairButton => 'Скасувати сполучення';

  @override
  String get panicKitUnpairSuccess => 'Сполучення з тригером скасовано';

  @override
  String get sectionDuressUnlock => 'Розблокування під примусом';

  @override
  String get duressPasswordTitle => 'Пароль під примусом';

  @override
  String get duressPasswordConfiguredSubtitle =>
      'Активно — введення цього пароля на екрані блокування запускає дію під примусом';

  @override
  String get duressPasswordNotConfiguredSubtitle =>
      'Введіть окремий пароль на екрані блокування для запуску екстрених дій';

  @override
  String get removeDuressPasswordButton => 'Видалити пароль під примусом';

  @override
  String get duressPasswordSetSuccess => 'Пароль під примусом налаштовано';

  @override
  String get duressPasswordRemovedSuccess => 'Пароль під примусом видалено';

  @override
  String get duressPinConfiguredTitle => 'PIN-код під примусом';

  @override
  String get duressPinConfiguredSubtitle =>
      'Активно — введення цього PIN-коду на клавіатурі запускає дію під примусом';

  @override
  String get duressPinNotConfiguredSubtitle =>
      'Введіть окремий PIN-код на клавіатурі для запуску екстрених дій';

  @override
  String get removeDuressPinButton => 'Видалити PIN-код під примусом';

  @override
  String get duressPinSetSuccess => 'PIN-код під примусом налаштовано';

  @override
  String get duressPinRemovedSuccess => 'PIN-код під примусом видалено';

  @override
  String get duressPatternTitle => 'Графічний ключ під примусом';

  @override
  String get duressPatternConfiguredSubtitle =>
      'Активно — введення цього ключа запускає дію під примусом';

  @override
  String get duressPatternNotConfiguredSubtitle =>
      'Намалюйте окремий ключ на екрані блокування для запуску екстрених дій';

  @override
  String get removeDuressPatternButton => 'Видалити ключ під примусом';

  @override
  String get duressPatternSetSuccess =>
      'Графічний ключ під примусом налаштовано';

  @override
  String get duressPatternRemovedSuccess =>
      'Графічний ключ під примусом видалено';

  @override
  String get duressMatchesMasterPasswordError =>
      'Пароль під примусом не може збігатися з головним паролем';

  @override
  String get duressMatchesMasterPinError =>
      'Не може збігатися з головним PIN-кодом';

  @override
  String get duressMatchesMasterPatternError =>
      'Не може збігатися з головним графічним ключем';

  @override
  String get masterMatchesDuressPasswordError =>
      'Головний пароль не може збігатися з паролем під примусом';

  @override
  String get masterMatchesDuressPinError =>
      'Не може збігатися з PIN-кодом під примусом';

  @override
  String get masterMatchesDuressPatternError =>
      'Не може збігатися з графічним ключем під примусом';

  @override
  String get toolCompositeContainerTitle => 'Композитний контейнер';

  @override
  String get toolCompositeContainerSubtitle =>
      'Вбудовуйте та монтуйте зашифроване сховище у кількох медіафайлах';

  @override
  String get compositePasswordChangeNotSupportedMessage =>
      'Зміна пароля не підтримується для композитних контейнерів';

  @override
  String get compositeNoCarrierFilesFoundError =>
      'Не знайдено файлів-носіїв для композитного контейнера';

  @override
  String get compositeIncorrectCredentialsOrCarrierMismatchError =>
      'Неправильні облікові дані або невідповідність набору носіїв';

  @override
  String get incorrectCredentialsOrInvalidContainer =>
      'Неправильні облікові дані або пошкоджений контейнер';

  @override
  String get repairTargetFolderVaultOption => 'Сховище в папці';

  @override
  String get repairTargetFolderVaultSubtitle =>
      'gocryptfs, CryFS або Cryptomator';

  @override
  String get repairFolderVaultHealthyDeepScan =>
      'Проблем не виявлено — вміст усіх файлів перевірено.';

  @override
  String get repairFolderVaultHealthyStructureOnly =>
      'Структурних проблем немає. Запустіть глибоке сканування з паролем, щоб перевірити й вміст файлів.';

  @override
  String repairFolderVaultIssuesCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Виявлено $count проблем',
      many: 'Виявлено $count проблем',
      few: 'Виявлено $count проблеми',
      one: 'Виявлено 1 проблему',
    );
    return '$_temp0';
  }

  @override
  String get repairFolderVaultStructureOnlySuffix =>
      ' (лише структура — запустіть глибоке сканування для повної перевірки вмісту)';

  @override
  String get repairDeepScanWithPasswordButton => 'Глибоке сканування з паролем';

  @override
  String repairFolderVaultSummary(
    Object fixed,
    Object recovered,
    Object removed,
  ) {
    return 'Підсумок відновлення: $fixed виправлено, $recovered відновлено до /LOST+FOUND, $removed видалено.';
  }

  @override
  String get repairAndRecoverVaultButton => 'Відновити сховище';

  @override
  String get repairScanAgainButton => 'Сканувати знову';

  @override
  String panicPurgeCompletedMessage(Object count) {
    return 'Екстрене очищення завершено ($count заблоковано).';
  }

  @override
  String get usbPermissionRequiredError => 'Потрібен дозвіл на доступ до USB';

  @override
  String get logcatScrollToBottomTooltip => 'Прокрутити до кінця';

  @override
  String logcatLinesCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count рядків',
      many: '$count рядків',
      few: '$count рядки',
      one: '$count рядок',
    );
    return '$_temp0';
  }

  @override
  String get compositeSpaceTooSmallError =>
      'Замало доступного місця (потрібно щонайменше 300 КБ)';

  @override
  String get compositeInitializingStatusMessage =>
      'Ініціалізація композитного тому VeraCrypt…';

  @override
  String get compositeCreationFailedError =>
      'Не вдалося створити композитний контейнер';

  @override
  String get compositeSelectCarriersFirstError =>
      'Спочатку виберіть файли-носії';

  @override
  String get compositePasswordOrKeyfileRequiredError =>
      'Потрібен пароль або ключ. файл';

  @override
  String get compositeMountingStatusMessage => 'Монтування композитного тому…';

  @override
  String get compositeAuthFailedOrCarrierMismatchError =>
      'Помилка автентифікації або невідповідність набору файлів-носіїв';

  @override
  String get layoutModeColumnedList => 'Список зі стовпцями';

  @override
  String get longFileNameDisplayLabel => 'Довгі імена файлів';

  @override
  String get longFileNameEllipsizeStartLabel => 'Скорочувати на початку';

  @override
  String get longFileNameEllipsizeStartDesc =>
      'Скорочує початок довгих назв; кінець і розширення залишаються видимими.';

  @override
  String get longFileNameEllipsizeMiddleLabel => 'Скорочувати посередині';

  @override
  String get longFileNameEllipsizeMiddleDesc =>
      'Скорочує середину довгих назв; початок і розширення залишаються видимими.';

  @override
  String get longFileNameEllipsizeEndLabel => 'Скорочувати в кінці';

  @override
  String get longFileNameEllipsizeEndDesc =>
      'Скорочує кінець довгих назв; початок залишається видимим.';

  @override
  String get longFileNameMarqueeLabel => 'Рухомий рядок';

  @override
  String get longFileNameMarqueeDesc => 'Прокручує повну назву вперед і назад.';

  @override
  String get showItemActionsMenuLabel =>
      'Показувати меню з 3 крапками для елементів';

  @override
  String get showItemActionsMenuDesc =>
      'Показувати меню з трьома крапками для файлів і папок у режимах списку, сітки та мозаїки';

  @override
  String get gridAspectRatioLabel => 'Співвідношення сторін сітки';

  @override
  String get gridAspectSquareLabel => '1:1 (Квадрат)';

  @override
  String get gridAspectLandscapeLabel => '16:9 (Альбомна)';

  @override
  String get gridAspectPortraitLabel => '9:16 (Портретна)';

  @override
  String get autoHideAppBarLabel =>
      'Автоматично приховувати панель під час прокручування';

  @override
  String get autoHideAppBarDesc =>
      'Приховувати верхню панель під час прокручування вниз';

  @override
  String get autoHideToolbarLabel =>
      'Автоматично ховати панель інструментів під час прокручування';

  @override
  String get autoHideToolbarDesc =>
      'Приховувати нижню панель інструментів під час прокручування вниз';

  @override
  String get autoHideBreadcrumbBarLabel =>
      'Автоматично ховати панель шляху під час прокручування';

  @override
  String get autoHideBreadcrumbBarDesc =>
      'Приховувати рядок шляху під час прокручування вниз';

  @override
  String get useFabForToolbarLabel => 'Плавуча кнопка для панелі інструментів';

  @override
  String get useFabForToolbarDesc => 'Замінити нижню панель плаваючою кнопкою';

  @override
  String get bottomSelectionBarLabel => 'Панель вибору внизу';

  @override
  String get bottomSelectionBarDesc =>
      'Відображати панель вибору внизу замість верхньої частини екрана';

  @override
  String get clipboardFabTapToPaste =>
      'Торкніться, щоб вставити, утримуйте для деталей';

  @override
  String get storageLocationsTitle => 'Місця зберігання';

  @override
  String get addStorageLocationTitle => 'Додати місце зберігання';

  @override
  String get renameStorageLocationTitle => 'Перейменувати місце';

  @override
  String get removeStorageLocationTitle => 'Вилучити місце';

  @override
  String removeStorageLocationConfirm(String name) {
    return 'Вилучити «$name» з місць зберігання? Його файли не буде видалено.';
  }

  @override
  String get storageLocationSelfReferenceError =>
      'Це власне сховище застосунку для сховищ, його не можна додати як зовнішнє місце. Відкрийте його зі списку сховищ.';

  @override
  String get internalStorageSubtitle => 'Внутрішня пам\'ять';

  @override
  String get mediaViewerActionPlayPause => 'Відтворити / Пауза';

  @override
  String get mediaViewerActionPlaybackMode => 'Режим відтворення';

  @override
  String get mediaViewerActionBookmark => 'Закладка';

  @override
  String get mediaViewerActionDiagnostics => 'Діагностика';

  @override
  String get mediaViewerCustomizeControls => 'Налаштувати керування';

  @override
  String get mediaPlayerControlsTitle => 'Керування плеєром';

  @override
  String get resumePlaybackTitle => 'Відновити відтворення';

  @override
  String get resumePlaybackAskEveryTime => 'Запитувати щоразу';

  @override
  String get resumePlaybackNever => 'Ніколи';

  @override
  String get resumePlaybackAlways => 'Завжди';

  @override
  String get resumePlaybackPromptTitle => 'Відновити відтворення?';

  @override
  String resumePlaybackPromptMessage(String position) {
    return 'Продовжити з $position?';
  }

  @override
  String get resumePlaybackStartOver => 'Спочатку';

  @override
  String get resumePlaybackResume => 'Відновити';

  @override
  String get pictureInPictureTitle => 'Автоматична картинка в картинці';

  @override
  String get pictureInPictureAction => 'Картинка в картинці';

  @override
  String get mediaViewerActionLockControls => 'Заблокувати керування';

  @override
  String get mediaViewerHoldToUnlock => 'Утримуйте, щоб розблокувати';

  @override
  String get keepAudioPlayingTitle =>
      'Продовжувати відтворення аудіо після закриття';

  @override
  String get mediaControlsResetSuccess =>
      'Елементи керування мультимедіа скинуто до стандартних';

  @override
  String get playbackAndDisplayHeader => 'Відтворення та відображення';

  @override
  String get showProgressBarTitle => 'Показувати шкалу прогресу (скрубер)';

  @override
  String get scrubPreviewStyleTitle =>
      'Стиль попереднього перегляду під час перемотування';

  @override
  String get scrubPreviewMiniBoxLabel => 'Міні-вікно';

  @override
  String get scrubPreviewMiniBoxDesc =>
      'Невелика мініатюра над шкалою прогресу';

  @override
  String get scrubPreviewFullscreenLabel => 'Повноекранний';

  @override
  String get scrubPreviewFullscreenDesc =>
      'Великий кадр займає весь екран під час перемотування';

  @override
  String get showTransportControlsOnPhotosTitle =>
      'Показувати кнопки відтворення для фотографій';

  @override
  String get statusBadgeTitle => 'Значок стану';

  @override
  String get statusBadgeSubtitle =>
      'Показує зворотний відлік слайд-шоу під час його відтворення';

  @override
  String get topBarActionsHeader => 'Дії верхньої панелі';

  @override
  String get topBarActionsEmptyHint =>
      'Перетягніть дії сюди, щоб закріпити на верхній панелі';

  @override
  String get bottomDockActionsHeader => 'Дії нижньої панелі';

  @override
  String get bottomDockActionsEmptyHint =>
      'Перетягніть дії сюди, щоб закріпити на нижній панелі';

  @override
  String get moreMenuActionsHeader => 'Дії меню «Більше» (•••)';

  @override
  String get moreMenuActionsEmptyHint =>
      'Перетягніть дії сюди для випадного меню верхньої панелі';

  @override
  String get advancedSettingsActionsHeader =>
      'Дії розширених налаштувань (додатково)';

  @override
  String get advancedSettingsActionsEmptyHint =>
      'Перетягніть дії сюди для вікна розширених налаштувань';

  @override
  String get moveToAdvancedSettingsTooltip =>
      'Перемістити до розширених налаштувань';

  @override
  String get vaultsSectionTitle => 'Сховища';

  @override
  String get lockVaultTooltip => 'Заблокувати сховище';

  @override
  String get lockAllVaultsTitle => 'Заблокувати всі сховища';

  @override
  String get contentsLabel => 'Вміст';

  @override
  String get totalSizeLabel => 'Загальний розмір';

  @override
  String folderItemCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count елементів',
      many: '$count елементів',
      few: '$count елементи',
      one: '1 елемент',
      zero: 'Порожньо',
    );
    return '$_temp0';
  }

  @override
  String get calculatingFolderStats => 'Обчислення…';

  @override
  String get videoGesturesHeader => 'Жести відео та масштабування';

  @override
  String get swipeToSeekTitle => 'Проведення для перемотування';

  @override
  String get swipeToDismissTitle => 'Свайп для закриття';

  @override
  String get edgeSwipeBrightnessTitle => 'Свайп для регулювання яскравості';

  @override
  String get edgeSwipeBrightnessSubtitle =>
      'Проведіть уздовж лівого краю для налаштування яскравості екрана';

  @override
  String get edgeSwipeVolumeTitle => 'Свайп для регулювання гучності';

  @override
  String get edgeSwipeVolumeSubtitle =>
      'Проведіть уздовж правого краю для налаштування гучності';

  @override
  String get edgeSwipeHudTitle => 'Показувати індикатор жесту';

  @override
  String get edgeSwipeWidthTitle => 'Ширина крайової зони';

  @override
  String get pinchZoomOutTitle => 'Дозволити зменшення масштабу';

  @override
  String get minZoomTitle => 'Мінімальний рівень масштабу';

  @override
  String get holdSpeedMultiplierTitle => 'Швидкість прискорення утриманням';

  @override
  String get defaultAspectRatioTitle =>
      'Співвідношення сторін за замовчуванням';

  @override
  String get aspectRatioModeLabel => 'Співвідношення сторін';

  @override
  String get aspectRatioBestFit => 'Найкраще припасування';

  @override
  String get aspectRatioFill => 'Заповнення';

  @override
  String get aspectRatio16x9 => '16:9';

  @override
  String get aspectRatio4x3 => '4:3';

  @override
  String get aspectRatioCentre => 'По центру';

  @override
  String get autoSyncMenuAction => 'Автосинхронізація';

  @override
  String get autoSyncSheetTitle => 'Автосинхронізація';

  @override
  String get autoSyncSheetIntro =>
      'Підтримує синхронність цієї та іншої папки. Якщо файл змінено з обох боків, зберігаються обидві версії, якщо ви не виберете інше.';

  @override
  String get autoSyncTargetSection => 'Синхронізувати з';

  @override
  String get autoSyncChooseFolder => 'Виберіть папку';

  @override
  String get autoSyncTargetNotSetHere =>
      'Це правило налаштовано на іншому пристрої. Виберіть папку, яку використовувати тут.';

  @override
  String get autoSyncPickerSideLabel => 'Ціль синхронізації';

  @override
  String get autoSyncDirectionSection => 'Напрямок';

  @override
  String get autoSyncDirectionTwoWay => 'В обидва боки';

  @override
  String get autoSyncDirectionTwoWayHint =>
      'Зміни з будь-якого боку копіюються на інший.';

  @override
  String get autoSyncDirectionVaultToTarget => 'Зі сховища в папку';

  @override
  String get autoSyncDirectionVaultToTargetHint =>
      'Резервне копіювання: папка повторює сховище. Зміни в папці назад не копіюються.';

  @override
  String get autoSyncDirectionTargetToVault => 'З папки у сховище';

  @override
  String get autoSyncDirectionTargetToVaultHint =>
      'Імпорт: сховище повторює папку. Зміни у сховищі назад не копіюються.';

  @override
  String get autoSyncConflictSection => 'Якщо файл змінено з обох боків';

  @override
  String get autoSyncConflictKeepBoth => 'Зберегти обидві версії';

  @override
  String get autoSyncConflictKeepBothHint =>
      'Інша версія зберігається як перейменована копія з обох боків.';

  @override
  String get autoSyncConflictKeepNewer => 'Залишати новішу версію';

  @override
  String get autoSyncConflictKeepNewerHint =>
      'Якщо неможливо визначити, яка новіша, зберігає обидві.';

  @override
  String get autoSyncConflictVaultWins => 'Залишати версію зі сховища';

  @override
  String get autoSyncConflictVaultWinsHint => 'Версію в папці буде замінено.';

  @override
  String get autoSyncConflictTargetWins => 'Залишати версію з папки';

  @override
  String get autoSyncConflictTargetWinsHint =>
      'Версію у сховищі буде замінено.';

  @override
  String get autoSyncOptionsSection => 'Параметри';

  @override
  String get autoSyncOnUnlockTitle =>
      'Синхронізувати під час розблокування сховища';

  @override
  String get autoSyncLiveTitle =>
      'Підтримувати синхронізацію, поки розблоковано';

  @override
  String get autoSyncLiveSubtitle =>
      'Періодично перевіряє зміни, поки сховище відкрите. Не кожну зміну буде помічено одразу.';

  @override
  String get autoSyncDeleteTitle => 'Синхронізувати також видалення';

  @override
  String get autoSyncDeleteSubtitle =>
      'Видалення файлу з одного боку видаляє його й з іншого. Видалення призупиняється, якщо папка раптом виглядає порожньою.';

  @override
  String get autoSyncDeleteSourceAfterImportTitle =>
      'Видаляти вихідні файли після імпорту';

  @override
  String get autoSyncDeleteSourceAfterImportSubtitle =>
      'Лише для папка → сховище. Вихідний файл видаляється після фіксації копії у сховищі та збігу SHA-256.';

  @override
  String get autoSyncIgnoreLabel => 'Пропускати файли й папки за шаблоном';

  @override
  String get autoSyncIgnoreHelper =>
      'Один шаблон на рядок: *.tmp збігається з іменами будь-де; node_modules пропускає цю папку будь-де; Projects/old пропускає цей шлях від кореня синхронізації.';

  @override
  String get autoSyncNeverSynced => 'Ще не синхронізовано';

  @override
  String autoSyncLastSynced(String time) {
    return 'Остання синхронізація: $time';
  }

  @override
  String autoSyncReportSummary(int copied, int deleted, int kept) {
    return '$copied скопійовано · $deleted видалено · $kept конфліктів збережено';
  }

  @override
  String autoSyncReportFailed(int count) {
    return 'Файли, які не вдалося синхронізувати: $count';
  }

  @override
  String get autoSyncReportDeletionsPaused =>
      'Видалення призупинено: папка виглядала несподівано порожньою або було б видалено забагато файлів.';

  @override
  String get autoSyncReportIncomplete =>
      'Не вдалося прочитати частину папки, тому ці файли залишено без змін.';

  @override
  String get autoSyncSyncNow => 'Синхронізувати зараз';

  @override
  String get autoSyncRemove => 'Вилучити автосинхронізацію';

  @override
  String get autoSyncRemoveTitle => 'Вилучити автосинхронізацію?';

  @override
  String get autoSyncRemoveMessage =>
      'Синхронізацію цієї папки буде зупинено. Файли в обох папках залишаться без змін.';

  @override
  String get autoSyncSaved => 'Автосинхронізацію збережено';

  @override
  String get autoSyncStarted => 'Синхронізацію розпочато';

  @override
  String get autoSyncRemoved => 'Автосинхронізацію вилучено';

  @override
  String get autoSyncSaveFailed =>
      'Не вдалося зберегти налаштування автосинхронізації';

  @override
  String get autoSyncUnavailable =>
      'Синхронізація для цього сховища зараз недоступна.';

  @override
  String get autoSyncProblemNoTarget => 'Виберіть папку для синхронізації.';

  @override
  String get autoSyncProblemOverlapsTarget =>
      'Папка синхронізації не може бути всередині цієї папки чи містити її.';

  @override
  String get autoSyncProblemOverlapsOtherRule =>
      'Для цієї папки або батьківської чи вкладеної в неї вже налаштовано автосинхронізацію.';

  @override
  String get autoSyncProblemTargetIsVault =>
      'У цій папці зберігаються зашифровані дані сховища. Розблокуйте це сховище й виберіть його зі списку сховищ.';

  @override
  String get autoSyncReadOnlyNotice =>
      'Це сховище доступне лише для читання, тому автосинхронізацію не можна зберегти.';

  @override
  String get autoSyncConfigUnreadable =>
      'Не вдалося прочитати налаштування автосинхронізації цього сховища.';

  @override
  String autoSyncBannerRunning(String target, int done, int total) {
    return 'Синхронізація з $target · $done з $total';
  }

  @override
  String get autoSyncBannerAttention =>
      'Деякі папки синхронізовано не повністю. Подробиці — у налаштуваннях автосинхронізації папки.';

  @override
  String autoSyncAttentionOne(String folder) {
    return '$folder синхронізовано не повністю';
  }

  @override
  String autoSyncAttentionMany(int count) {
    return 'Папки, синхронізовані не повністю: $count';
  }

  @override
  String get autoSyncReviewAction => 'Переглянути';

  @override
  String get autoSyncNotificationTitle => 'Синхронізація папок';

  @override
  String autoSyncNotificationProgress(int done, int total) {
    return '$done з $total файлів';
  }

  @override
  String get quickCaptureSettingsTitle => 'Швидке захоплення';

  @override
  String get quickCaptureSettingsSubtitle =>
      'Плитка швидких налаштувань і ярлик на головному екрані для захоплення одразу у сховище';

  @override
  String get quickCaptureTileToggleSubtitle =>
      'Відкриває камеру прямо зі швидких налаштувань без запиту PIN-коду чи графічного ключа. Перед збереженням усе одно потрібно вибрати й розблокувати сховище.';

  @override
  String get quickCaptureAddShortcutTitle => 'Додати на головний екран';

  @override
  String get quickCaptureAddShortcutSubtitle =>
      'Закріпити значок швидкого захоплення на головному екрані, якщо це підтримує ваш лаунчер';

  @override
  String get quickCaptureShortcutRequestedMessage =>
      'Запит надіслано — перевірте головний екран';

  @override
  String get quickCaptureShortcutUnsupportedMessage =>
      'Ваш лаунчер не підтримує закріплення ярликів';

  @override
  String quickCaptureSavedToast(String name, String destination) {
    return '$name збережено у $destination';
  }

  @override
  String get appLockBehaviorTitle => 'Поведінка блокування програми';

  @override
  String get lockAppOnScreenOffTitle =>
      'Блокувати програму під час вимкнення екрана';

  @override
  String get lockAppOnScreenOffSubtitle =>
      'Показувати екран блокування, щойно вимикається екран';

  @override
  String get settingsHubStorageSubtitle =>
      'Доступ до сховища, фонова служба та меню поширення';

  @override
  String get settingsHubFileHandlingSubtitle =>
      'Автоматичне відкриття, мініатюри та асоціації файлів';

  @override
  String get settingsHubAdvancedSubtitle =>
      'Резервна копія налаштувань та системний журнал';

  @override
  String get toolPasswordInterchangeTitle => 'Імпорт та експорт паролів';

  @override
  String get toolPasswordInterchangeSubtitle =>
      'Переносьте логіни, картки та нотатки між іншими менеджерами паролів';

  @override
  String get toolsSectionPasswordManager => 'Менеджер паролів';

  @override
  String get passwordInterchangeExportTab => 'Експорт';

  @override
  String get passwordInterchangeImportTab => 'Імпорт';

  @override
  String get passwordInterchangeSourceHeader => 'Звідки';

  @override
  String get passwordInterchangeChooseFolder => 'Виберіть папку сховища';

  @override
  String get passwordInterchangeIncludeSubfolders => 'Включно з підпапками';

  @override
  String get passwordInterchangeFormatLabel => 'Формат файлу';

  @override
  String get passwordInterchangeConfirmPassword => 'Підтвердьте пароль';

  @override
  String get passwordInterchangePasswordsDontMatch => 'Паролі не збігаються';

  @override
  String get passwordInterchangeRunExport => 'Експортувати';

  @override
  String passwordInterchangeExportReady(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count елементів готово до експорту',
      many: '$count елементів готово до експорту',
      few: '$count елементи готові до експорту',
      one: '1 елемент готовий до експорту',
    );
    return '$_temp0';
  }

  @override
  String get passwordInterchangeSaveToDevice => 'Зберегти на пристрій…';

  @override
  String get passwordInterchangeSaved => 'Збережено.';

  @override
  String get passwordInterchangeFileHeader => 'Файл';

  @override
  String get passwordInterchangeChooseFile => 'Виберіть файл…';

  @override
  String get passwordInterchangeReadFile => 'Прочитати файл';

  @override
  String passwordInterchangeFoundItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Знайдено $count елементів',
      many: 'Знайдено $count елементів',
      few: 'Знайдено $count елементи',
      one: 'Знайдено 1 елемент',
    );
    return '$_temp0';
  }

  @override
  String get passwordInterchangeSelectAll => 'Вибрати все';

  @override
  String get passwordInterchangeSelectNone => 'Зняти виділення';

  @override
  String passwordInterchangeWarningsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Не вдалося прочитати $count рядків',
      many: 'Не вдалося прочитати $count рядків',
      few: 'Не вдалося прочитати $count рядки',
      one: 'Не вдалося прочитати 1 рядок',
    );
    return '$_temp0';
  }

  @override
  String get passwordInterchangeDestinationHeader => 'Зберегти до';

  @override
  String get passwordInterchangeMirrorFolders => 'Відтворити папки';

  @override
  String passwordInterchangeRunImport(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Імпортувати $count елементів',
      many: 'Імпортувати $count елементів',
      few: 'Імпортувати $count елементи',
      one: 'Імпортувати 1 елемент',
    );
    return '$_temp0';
  }

  @override
  String passwordInterchangeImportedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Імпортовано $count елементів',
      many: 'Імпортовано $count елементів',
      few: 'Імпортовано $count елементи',
      one: 'Імпортовано 1 елемент',
    );
    return '$_temp0';
  }

  @override
  String passwordInterchangeSkippedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count елементів пропущено',
      many: '$count елементів пропущено',
      few: '$count елементи пропущено',
      one: '1 елемент пропущено',
    );
    return '$_temp0';
  }

  @override
  String autoLockIndicatorLocksAfter(String duration) {
    return 'Блокування за бездіяльністю: $duration';
  }

  @override
  String autoLockIndicatorLocksAfterTooltip(String duration) {
    return 'Блокується після $duration бездіяльності (скидається під час використання програми)';
  }

  @override
  String get badgeExperimental => 'Експериментальний';

  @override
  String get createCompositeHintPrompt =>
      'Сховати сховище, прикріпивши його частини до звичайних файлів?';

  @override
  String get createCompositeHintAction => 'Відкрити майстер композитного тому';

  @override
  String get plainDiskImageNotice =>
      'Незашифрований образ диска — для монтування пароль не потрібен.';

  @override
  String storageLocationUnavailable(String name) {
    return 'Місце зберігання \"$name\" недоступне або відключено.';
  }

  @override
  String get fieldIssuer => 'Сервіс';

  @override
  String get fieldAuthenticatorAccount => 'Обліковий запис';

  @override
  String get fieldSecretKey => 'Секретний ключ';

  @override
  String get fieldTotpAlgorithm => 'Алгоритм (за замовчуванням: SHA1)';

  @override
  String get fieldTotpDigits => 'Кількість цифр (за замовчуванням: 6)';

  @override
  String get fieldTotpPeriod =>
      'Інтервал оновлення, секунди (за замовчуванням: 30)';

  @override
  String get authenticatorScreenTitle => 'Автентифікатор';

  @override
  String get authenticatorEmptyStateTitle => 'Кодів автентифікатора ще немає';

  @override
  String get authenticatorEmptyStateMessage =>
      'Додайте секрет TOTP до елемента пароля або створіть елемент Автентифікатора в будь-якому розблокованому сховищі, щоб бачити тут актуальні коди.';

  @override
  String get authenticatorNoVaultsUnlockedMessage =>
      'Розблокуйте сховище, щоб побачити тут його записи та коди.';

  @override
  String get authenticatorCodeLabel => 'Код';

  @override
  String get authenticatorInvalidSecretError => 'Недійсний секретний ключ';

  @override
  String get authenticatorAddButtonTooltip => 'Додати автентифікатор';

  @override
  String get authenticatorChooseVaultTitle => 'Виберіть сховище';

  @override
  String get authenticatorOpenItemTooltip => 'Відкрити запис';

  @override
  String get authenticatorNextCodeLabel => 'Наступний код';

  @override
  String get authenticatorNextCodePrefix => 'Наступний';

  @override
  String get authenticatorCopyNextCodeTooltip => 'Скопіювати наступний код';

  @override
  String get authenticatorSettingsTitle => 'Налаштування захищених записів';

  @override
  String get authenticatorEnableTitle => 'Увімкнути захищені записи';

  @override
  String get authenticatorEnableSubtitle =>
      'Сканувати відкриті сховища на захищені записи та 2FA-коди';

  @override
  String get authenticatorShowCodesTitle => 'Показувати коди підтвердження';

  @override
  String get authenticatorShowCodesSubtitle =>
      'Показувати цифри відкрито замість маскування для конфіденційності';

  @override
  String get authenticatorSearchPlacementLabel => 'Розташування панелі пошуку';

  @override
  String get authenticatorPlacementBottom => 'Знизу';

  @override
  String get authenticatorPlacementTop => 'Згори';

  @override
  String get authenticatorInterchangeSection => 'Імпорт та експорт';

  @override
  String get scanQrCodeTooltip => 'Сканувати QR-код';

  @override
  String get qrScannerTitle => 'Сканувати QR-код';

  @override
  String get qrScannerHint => 'Вирівняйте QR-код у рамці';

  @override
  String get qrCodeScannedSuccess => 'QR-код успішно відскановано';

  @override
  String get invalidQrCodeError => 'Недійсний 2FA QR-код';

  @override
  String get immediateAutoLockOptionSubtitle =>
      'Блокується, щойно екран вимикається або програма переходить у фоновий режим';

  @override
  String get autoLockIndicatorLocksImmediately => 'Миттєве блокування';

  @override
  String get quickActionLockModeLeaveAsFoundLabel => 'Залишати як було';

  @override
  String get quickActionLockModeLeaveAsFoundSubtitle =>
      'Блокувати, лише якщо сховище було заблоковано перед збереженням';

  @override
  String get quickActionLockModeAlwaysLockLabel => 'Завжди блокувати';

  @override
  String get quickActionLockModeAlwaysLockSubtitle =>
      'Блокувати сховище негайно після збереження';

  @override
  String get quickActionLockModeLeaveOpenLabel => 'Залишати розблокованим';

  @override
  String get quickActionLockModeLeaveOpenSubtitle =>
      'Залишати сховище відкритим відповідно до таймерів автоблокування';

  @override
  String get textEditorThemeMenuItem => 'Вигляд редактора…';

  @override
  String get textEditorThemeSheetTitle => 'Вигляд редактора';

  @override
  String get textEditorBackgroundSectionTitle => 'Фон';

  @override
  String get textEditorSyntaxThemeSectionTitle => 'Тема синтаксису';

  @override
  String get textEditorBackgroundMatchTheme => 'Як у темі';

  @override
  String get textEditorBackgroundAmoledBlack => 'Чорний AMOLED';

  @override
  String get textEditorBackgroundDarkSlate => 'Темний грифельний';

  @override
  String get textEditorBackgroundClassicLight => 'Класичний світлий';

  @override
  String get textEditorBackgroundSepia => 'Сепія';

  @override
  String get textEditorSyntaxThemeAuto => 'Авто';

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
  String get textEditorRelativeLineNumbersLabel => 'Відносні номери рядків';

  @override
  String get textEditorRelativeLineNumbersDescription =>
      'Показувати відстань кожного рядка від курсора замість його абсолютного номера';

  @override
  String get textEditorAutoSaveLabel => 'Автозбереження';

  @override
  String get textEditorShowLineNumbersLabel => 'Показувати номери рядків';

  @override
  String get textEditorShowAccessoryBarLabel =>
      'Показувати панель швидких клавіш';

  @override
  String textEditorFontSizeLabel(int size) {
    return 'Розмір шрифту: $size пт';
  }

  @override
  String get textEditorCustomizeKeyBarLabel => 'Налаштувати символи';

  @override
  String get textEditorCustomizeKeyBarDescription =>
      'Редагувати та впорядковувати символи панелі';

  @override
  String get textEditorCustomizeKeyBarTitle => 'Налаштувати символи';

  @override
  String get textEditorCustomizeKeyBarHint => 'Символи, розділені пробілом';

  @override
  String get textEditorSaveAsMenuItem => 'Зберегти як…';

  @override
  String get textEditorSaveAsDialogTitle => 'Зберегти як';

  @override
  String get textEditorSaveAsButton => 'Зберегти як';

  @override
  String get textEditorFileAlreadyExistsError =>
      'Файл із такою назвою вже існує';

  @override
  String get textEditorProjectFilesTitle => 'Файли проєкту';

  @override
  String get textEditorResetToDefault => 'Скинути до початкових';

  @override
  String get textEditorLivePreviewTitle => 'Попередній перегляд';

  @override
  String get textEditorReadOnly => 'Тільки для читання';

  @override
  String get selectImageTitle => 'Вибрати зображення';

  @override
  String get noImagesFoundMessage => 'У цій папці не знайдено зображень.';

  @override
  String get textEditorShowSymbolsBarLabel => 'Показувати рядок символів';

  @override
  String get textEditorShowSymbolsBarDescription =>
      'Показувати панель швидких символів і розділових знаків';

  @override
  String get textEditorShowActionsBarLabel => 'Показувати рядок дій';

  @override
  String get textEditorCustomizeActionsLabel => 'Налаштувати кнопки дій';

  @override
  String get textEditorCustomizeActionsTitle => 'Налаштування дій';

  @override
  String get actionRedo => 'Повторити';

  @override
  String get actionCursorLeft => 'Курсор вліво';

  @override
  String get actionCursorRight => 'Курсор вправо';

  @override
  String get actionSelectWord => 'Виділити слово';

  @override
  String get actionCut => 'Вирізати';

  @override
  String get actionFind => 'Знайти та замінити';

  @override
  String get actionWordWrap => 'Перенесення слів';

  @override
  String get actionGoToLine => 'Перейти до рядка';

  @override
  String get actionGoToStart => 'На початок';

  @override
  String get actionGoToEnd => 'В кінець';

  @override
  String get actionIndent => 'Збільшити відступ';

  @override
  String get actionOutdent => 'Зменшити відступ';

  @override
  String get actionFormat => 'Форматувати код';

  @override
  String get actionReadOnly => 'Тільки для читання';

  @override
  String get screenLockOnlyAutoLockOption => 'Лише блокування екрана';

  @override
  String get screenLockOnlyAutoLockOptionSubtitle =>
      'Блокується лише під час вимкнення екрана — а не коли програма переходить у фоновий режим';

  @override
  String get authenticatorScanQrSubtitle =>
      'Сканувати окремий код або QR-код перенесення Google Authenticator';

  @override
  String get authenticatorImportBackupsSubtitle =>
      'Імпорт із резервних копій Aegis, 2FAS, Bitwarden, Ente, Proton або andOTP';

  @override
  String authenticatorGoogleAuthImportSuccess(int count) {
    return 'Імпортовано $count обліковий(их) запис(ів) із Google Authenticator';
  }

  @override
  String get authenticatorMultiQrTitle => 'Виявлено додаткові QR-коди';

  @override
  String get authenticatorMultiQrMessage =>
      'Google Authenticator розділив цей експорт на кілька QR-кодів. Сканувати наступний?';

  @override
  String get authenticatorScanNextQr => 'Сканувати наступний';

  @override
  String authenticatorGoogleAuthImportError(String error) {
    return 'Не вдалося імпортувати QR-код Google Authenticator: $error';
  }

  @override
  String get passwordInterchangeOptionalPasswordHelper =>
      'Потрібно, лише якщо ця резервна копія захищена паролем';

  @override
  String authenticatorSingleAccountImportedHint(String title) {
    return 'Заповнено першим обліковим записом ($title). Щоб імпортувати всі, скануйте на екрані захищених записів.';
  }

  @override
  String get authenticatorHotpReadOnlyError =>
      'Сховище лише для читання — лічильник HOTP не можна збільшити.';

  @override
  String get authenticatorHotpSaveError =>
      'Не вдалося зберегти новий лічильник HOTP.';

  @override
  String get authenticatorGenerateNextCode => 'Згенерувати наступний код';

  @override
  String get actionSelectAll => 'Вибрати все';

  @override
  String get textEditorSelectAllMenuItem => 'Вибрати все';

  @override
  String get textEditorShowCaretScrubberLabel => 'Показувати повзунок курсора';

  @override
  String get textEditorShowCaretScrubberDescription =>
      'Смуга перетягування для точного переміщення курсора';

  @override
  String get textEditorShowStatusBarLabel => 'Показувати рядок стану';

  @override
  String textEditorCursorPosition(int line, int column) {
    return 'Ряд $line, Кол $column';
  }

  @override
  String get textEditorNewFileTooltip => 'Новий файл';

  @override
  String get textEditorCloseOtherTabs => 'Закрити інші';

  @override
  String get textEditorCloseAllTabs => 'Закрити всі';

  @override
  String get textEditorRevertToSaved => 'Повернути до збереженого';

  @override
  String get textEditorRevertDialogTitle => 'Скасувати зміни?';

  @override
  String get textEditorRevertDialogMessage =>
      'Скасувати незбережені зміни й перезавантажити файл зі сховища?';

  @override
  String get revertButton => 'Повернути';

  @override
  String get textEditorNewFolderTooltip => 'Нова папка';

  @override
  String get textEditorNewFolderFieldLabel => 'Назва папки';

  @override
  String get textEditorRenameMenuItem => 'Перейменувати';

  @override
  String get textEditorRenameDialogTitle => 'Перейменувати';

  @override
  String get textEditorMoveToMenuItem => 'Перемістити до...';

  @override
  String get textEditorMoveToDialogTitle => 'Перемістити до папки';

  @override
  String get textEditorMoveHereButton => 'Перемістити сюди';

  @override
  String textEditorDeleteConfirmTitle(String name) {
    return 'Видалити $name?';
  }

  @override
  String textEditorDeleteConfirmMessage(String name) {
    return 'Видалити «$name»? Це неможливо скасувати.';
  }

  @override
  String get videoEditorEditAction => 'Редагувати відео';

  @override
  String get videoEditorExportAction => 'Експорт';

  @override
  String get videoEditorTimelineLabel => 'Часова шкала відео';

  @override
  String get videoEditorSetStart => 'Встановити початок';

  @override
  String get videoEditorSetEnd => 'Встановити кінець';

  @override
  String get videoEditorAddSegment => 'Додати';

  @override
  String get videoEditorSplit => 'Розділити';

  @override
  String get videoEditorModeKeep => 'Залишити';

  @override
  String get videoEditorModeCutOut => 'Вирізати';

  @override
  String get videoEditorNoSegments =>
      'Сегментів ще немає. Перемістіть повзунок і натисніть «Додати».';

  @override
  String videoEditorOutputSummary(int count, String duration) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Результат: $count фрагментів · $duration',
      many: 'Результат: $count фрагментів · $duration',
      few: 'Результат: $count фрагменти · $duration',
      one: 'Результат: 1 фрагмент · $duration',
    );
    return '$_temp0';
  }

  @override
  String get videoEditorBoundaryInvalid => 'Сегмент вийде занадто коротким.';

  @override
  String get videoEditorNoRoom => 'Тут немає місця для сегмента.';

  @override
  String get videoEditorNothingToExport => 'Немає що експортувати.';

  @override
  String get videoEditorReadOnly =>
      'Це сховище доступне лише для читання, тому відредаговане відео не можна зберегти.';

  @override
  String videoEditorLoadFailed(String message) {
    return 'Не вдалося відкрити відео: $message';
  }

  @override
  String get videoEditorZoomIn => 'Збільшити';

  @override
  String get videoEditorZoomOut => 'Зменшити';

  @override
  String get videoEditorZoomFit => 'Вписати в екран';

  @override
  String get videoEditorPrevFrame => 'Попередній кадр';

  @override
  String get videoEditorNextFrame => 'Наступний кадр';

  @override
  String get videoEditorPrevKeyframe => 'Попередній ключовий кадр';

  @override
  String get videoEditorNextKeyframe => 'Наступний ключовий кадр';

  @override
  String get videoEditorExporting => 'Експорт відео';

  @override
  String videoEditorCutting(int current, int total) {
    return 'Обрізання фрагмента $current з $total';
  }

  @override
  String get videoEditorCuttingOne => 'Обрізання…';

  @override
  String get videoEditorSaving => 'Збереження…';

  @override
  String videoEditorSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Збережено $count відео',
      many: 'Збережено $count відео',
      few: 'Збережено $count відео',
      one: 'Збережено 1 відео',
    );
    return '$_temp0';
  }

  @override
  String get videoEditorAudioDropped =>
      'Деякі аудіодоріжки не вдалося скопіювати.';

  @override
  String videoEditorExportFailed(String message) {
    return 'Помилка експорту: $message';
  }

  @override
  String get videoEditorExportCancelled => 'Експорт скасовано';

  @override
  String get videoEditorExportTitle => 'Експорт';

  @override
  String videoEditorExportSummary(int count, String duration) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count фрагментів · $duration',
      many: '$count фрагментів · $duration',
      few: '$count фрагменти · $duration',
      one: '1 фрагмент · $duration',
    );
    return '$_temp0';
  }

  @override
  String get videoEditorExportMerge => 'Об\'єднати в одне відео';

  @override
  String get videoEditorExportSeparate => 'Зберегти окремими відео';

  @override
  String get videoEditorLosslessNote =>
      'Обрізання без втрат: нічого не перекодовується. Кліпи починаються з ключового кадру перед початковою точкою й закінчуються ключовим кадром після кінцевої. Смуги під часовою шкалою показують, що буде збережено.';

  @override
  String get videoEditorAnalyzing => 'Аналіз відео…';

  @override
  String get videoEditorDiscardTitle => 'Скасувати зміни?';

  @override
  String get videoEditorDiscardMessage => 'Є незбережені зміни. Скасувати їх?';

  @override
  String get videoEditorDiscardAction => 'Скасувати';

  @override
  String get videoEditorPreviewCut => 'Попередній перегляд обрізки';

  @override
  String get videoEditorSegments => 'Сегменти';

  @override
  String get videoEditorReplaceOriginal => 'Замінити оригінальне відео';

  @override
  String get videoEditorCustomFileName => 'Назва вихідного файлу';

  @override
  String get videoEditorSubtitlesWarning =>
      'Вбудовані доріжки субтитрів не можна зберегти в експорті без втрат.';

  @override
  String get videoEditorRemoveSection => 'Видалити розділ';

  @override
  String get fileSkinScreenTitle => 'Тема оформлення файлового менеджера';

  @override
  String get fileSkinSectionHeader => 'Вигляд';

  @override
  String get fileSkinEntryTitle => 'Тема оформлення';

  @override
  String get fileSkinPreviewHeader => 'Попередній перегляд';

  @override
  String get fileSkinPresetsHeader => 'Теми';

  @override
  String get fileSkinFoldersHeader => 'Папки';

  @override
  String get fileSkinTextHeader => 'Текст';

  @override
  String get fileSkinIconStyleLabel => 'Стиль піктограм';

  @override
  String get fileSkinContainerLabel => 'Фон піктограми';

  @override
  String get fileSkinIconColorLabel => 'Колір піктограми';

  @override
  String get fileSkinCustomIconColorLabel => 'Власний колір піктограми';

  @override
  String get fileSkinNameColorLabel => 'Колір назви';

  @override
  String get fileSkinDetailsColorLabel => 'Колір відомостей';

  @override
  String get fileSkinMonospaceLabel => 'Назви моноширинним шрифтом';

  @override
  String get fileSkinMonospaceDesc =>
      'Використовувати шрифт фіксованої ширини для назв файлів і папок';

  @override
  String get fileSkinIconFamilyDefault => 'Типовий';

  @override
  String get fileSkinIconFamilyRounded => 'Округлий';

  @override
  String get fileSkinIconFamilySharp => 'Гострий';

  @override
  String get fileSkinContainerFilled => 'Заповнений';

  @override
  String get fileSkinContainerOutlined => 'Контурний';

  @override
  String get fileSkinContainerNone => 'Немає';

  @override
  String get fileSkinColorAuto => 'Автоматично';

  @override
  String get fileSkinColorAccent => 'Акцент теми';

  @override
  String get fileSkinColorNeutral => 'Нейтральний';

  @override
  String get fileSkinColorCustom => 'Власний';

  @override
  String get fileSkinColorDefault => 'Типовий';

  @override
  String get fileSkinPresetClassic => 'Класична';

  @override
  String get fileSkinPresetMinimalOutline => 'Контур';

  @override
  String get fileSkinPresetFrames => 'Рамки';

  @override
  String get fileSkinPresetVivid => 'Яскрава';

  @override
  String get fileSkinPresetTerminal => 'Термінал';

  @override
  String get fileSkinPresetCustom => 'Власна';

  @override
  String get compositeArchiveCarrierBlockingWarning =>
      'Приберіть архів, щоб продовжити. Архіви не можна використовувати як складені носії, бо додавання сховища може їх пошкодити.';

  @override
  String get compositeArchiveCarrierRowWarning =>
      'Непідтримуваний архів — вилучіть його з набору.';

  @override
  String get videoEditorKeepModeDescription =>
      'Експортувати вибрані сегменти, відкинувши решту.';

  @override
  String get videoEditorCutOutModeDescription =>
      'Вилучити вибрані сегменти й експортувати решту відео.';

  @override
  String get tapEdgesToNavigateTitle => 'Торкання країв для навігації';

  @override
  String get doubleTapPlayPauseTitle => 'Подвійний дотик для відтворення/паузи';

  @override
  String get doubleTapSkipTitle => 'Подвійний дотик для перемотування';

  @override
  String get doubleTapSkipDurationTitle => 'Тривалість перемотування';

  @override
  String get loopPlaylistTitle => 'Повторювати список відтворення';

  @override
  String get showFileNamesInMediaNotificationTitle =>
      'Показувати назви файлів у медіасповіщеннях';

  @override
  String get showFileNamesInMediaNotificationSubtitle =>
      'Показує розшифровані назви файлів у сповіщенні, на заблокованому екрані та підключених пристроях.';

  @override
  String get textEditorEncodingTooltip => 'Кодування тексту';

  @override
  String get textEditorEncodingEncodeError =>
      'Деякі символи не можна зберегти в цьому кодуванні.';

  @override
  String get textEditorShowTabBarLabel => 'Показувати вкладки редактора';

  @override
  String get textEditorAutoHideTabBarLabel =>
      'Приховувати вкладки під час прокручування';

  @override
  String get textEditorAutoHideTabBarDescription =>
      'Приховувати панель вкладок під час прокручування вниз і показувати її знову під час прокручування вгору.';

  @override
  String get lockWaitingForOperationsMessage =>
      'Очікування завершення поточних операцій перед блокуванням…';

  @override
  String get mirrorSyncActivityLabel => 'Збереження змін сховища у сховище';

  @override
  String get seekGestureSensitivityTitle => 'Чутливість жесту перемотування';

  @override
  String get volumeGestureSensitivityTitle => 'Чутливість жесту гучності';

  @override
  String get brightnessGestureSensitivityTitle => 'Чутливість жесту яскравості';

  @override
  String get thumbnailSettingsHeader => 'Створення мініатюр';

  @override
  String get thumbnailGenerationStrategyTitle => 'Стратегія кадру мініатюри';

  @override
  String get thumbnailFirstFrameOption => 'Перший кадр';

  @override
  String get thumbnailPercentageFrameOption => 'Кадр у вибраній позиції';

  @override
  String get thumbnailHybridOption => 'Гібрид (пропускати порожній початок)';

  @override
  String get thumbnailFramePositionTitle => 'Бажана позиція кадру';

  @override
  String get volumeBoostHeader => 'Підсилення гучності';

  @override
  String get volumeBoostTitle => 'Увімкнути підсилення гучності';

  @override
  String get volumeBoostGainTitle => 'Рівень підсилення';

  @override
  String get decoderSelectionHeader => 'Вибір декодера';

  @override
  String get videoDecoderTitle => 'Відеодекодер';

  @override
  String get audioDecoderTitle => 'Аудіодекодер';

  @override
  String get decoderAutoOption => 'Автоматично';

  @override
  String get decoderHardwareOption => 'Апаратний';

  @override
  String get decoderSoftwareOption => 'Програмний';

  @override
  String get decoderFfmpegOption => 'FFmpeg';

  @override
  String get autoSyncLocalRootDeleteWarningTitle =>
      'Видалити файли з кореня локального сховища?';

  @override
  String get autoSyncLocalRootDeleteWarningMessage =>
      'Ця одностороння синхронізація сканує весь корінь локального сховища. Якщо ввімкнено «Видаляти вихідні файли після імпорту», файли, скопійовані до сховища та перевірені за SHA-256, видаляються з пристрою. Продовжуйте, лише якщо хочете видалити ці оригінали.';

  @override
  String get autoSyncLocalRootDeleteWarningConfirm => 'Зрозуміло';

  @override
  String get autoSyncScheduledTitle =>
      'Запускати щодня, коли сховище заблоковане';

  @override
  String get autoSyncScheduledSubtitle =>
      'Працює у фоні, коли застосунок закрито. Android може затримати її або зупинити тривале виконання. Після завершення сховище знову блокується.';

  @override
  String get autoSyncScheduledSetupRequired =>
      'Потрібен повний доступ автоматизації та збережений пароль сховища.';

  @override
  String get autoSyncScheduledConfigure => 'Налаштувати фоновий доступ';

  @override
  String get autoSyncScheduleWarningTitle =>
      'Увімкнути заплановану синхронізацію?';

  @override
  String get autoSyncScheduleWarningMessage =>
      'Застосунок розблоковує це сховище у фоні раз на день і блокує після синхронізації. Android може затримувати запуски. Якщо ввімкнено видалення після імпорту, вихідний файл видаляється лише після фіксації копії у сховищі та збігу розміру й SHA-256.';

  @override
  String get autoSyncScheduleEnable => 'Увімкнути розклад';

  @override
  String get autoSyncScheduleNotificationRequired =>
      'Дозвольте сповіщення, щоб Android міг показувати «Syncing vault...» під час фонової синхронізації.';

  @override
  String get autoSyncScheduleFailed =>
      'Правило збережено, але не вдалося ввімкнути заплановану синхронізацію.';

  @override
  String get autoSyncSavedScheduled => 'Правило та щоденний розклад збережено.';

  @override
  String get autoSyncScheduledTimeTitle => 'Час щоденного запуску';

  @override
  String get autoSyncScheduledTimeSubtitle =>
      'Місцевий час пристрою. Для перевірки виберіть час за хвилину-дві; Android може запустити пізніше.';

  @override
  String get autoSyncExactAlarmAccessTitle =>
      'Дозволити точні будильники для щоденної синхронізації?';

  @override
  String get autoSyncExactAlarmAccessMessage =>
      'Android вимагає доступу до «Будильників і нагадувань», щоб запускати щоденну синхронізацію за закритого застосунку. Дозвольте його на наступному екрані, поверніться сюди й знову ввімкніть заплановану синхронізацію.';

  @override
  String get autoSyncExactAlarmAccessOpen => 'Відкрити налаштування';

  @override
  String get autoSyncExactAlarmAccessUnavailable =>
      'Не вдалося відкрити налаштування будильників Android. Увімкніть «Будильники й нагадування» для Vault Explorer вручну й повторіть спробу.';

  @override
  String get localStoragePermissionTitle =>
      'Надати доступ до локального сховища';

  @override
  String get localStorageGrantAccess => 'Надати доступ';

  @override
  String get hideStorageLocationsTitle => 'Приховати сховища?';

  @override
  String get hideStorageLocationsPrompt =>
      'Доступ до всіх файлів не надано. Приховати локальне сховище та додані місця з бічної панелі? Їх можна знову показати в налаштуваннях.';

  @override
  String get hide => 'Приховати';

  @override
  String get adjustmentsSheetTitle => 'Коригування';

  @override
  String get adjustmentBrightness => 'Яскравість';

  @override
  String get adjustmentContrast => 'Контрастність';

  @override
  String get adjustmentSaturation => 'Насиченість';

  @override
  String get adjustmentHue => 'Відтінок';

  @override
  String get adjustmentGamma => 'Гама';

  @override
  String get adjustmentsApplyToAll => 'Застосувати до всіх файлів';

  @override
  String get adjustmentsCompareHold => 'Утримуйте для порівняння';

  @override
  String get adjustmentPresetVivid => 'Яскравий';

  @override
  String get adjustmentPresetBlackAndWhite => 'Ч/Б';

  @override
  String get adjustmentPresetWarm => 'Теплий';

  @override
  String get adjustmentPresetCool => 'Холодний';

  @override
  String get videoFilePropertiesSectionHeader => 'ВІДЕО ТА АУДІО';

  @override
  String get durationLabel => 'Тривалість';

  @override
  String get rotationLabel => 'Поворот';

  @override
  String get videoBitrateLabel => 'Бітрейт відео';

  @override
  String get audioBitrateLabel => 'Бітрейт аудіо';

  @override
  String get sampleRateLabel => 'Частота дискретизації';

  @override
  String get audioChannelsLabel => 'Аудіоканали';

  @override
  String get subtitleTracksLabel => 'Доріжки субтитрів';

  @override
  String get skinActionAccent => 'Акцент дій';

  @override
  String get skinEmphasisForActionIconsActiveControlsProgressAndLinks =>
      'Виділення для піктограм дій, активних елементів керування, перебігу та посилань.';

  @override
  String get skinTextAndIconsOnAccentButtons =>
      'Текст і піктограми на акцентних кнопках';

  @override
  String get skinForegroundForButtonsFilledWithTheActionAccentColor =>
      'Колір переднього плану для кнопок із заливкою акцентним кольором дій.';

  @override
  String get skinSelectionAndIconTileBackground =>
      'Фон виділення та плиток піктограм';

  @override
  String get skinSelectedFilesAndVaultFormat076e52 =>
      'Вибрані файли та плитки формату сховища використовують цей колір. Заливка плаваючої кнопки має окреме налаштування.';

  @override
  String get skinTextAndIconsOnSelectionColors =>
      'Текст і піктограми на кольорах виділення';

  @override
  String get skinForegroundForIconTilesAndOtherPrimaryContainerSurfaces =>
      'Передній план для плиток піктограм та інших поверхонь основного контейнера.';

  @override
  String get skinSteadyMainAccent => 'Постійний головний акцент';

  @override
  String get skinAPrimaryAccentThatStaysTheSameInLightAndDarkSurfaces =>
      'Основний акцент, який залишається незмінним на світлих і темних поверхнях.';

  @override
  String get skinMutedSteadyMainAccent =>
      'Приглушений постійний головний акцент';

  @override
  String get skinASofterVersionOfTheSteadyPrimaryAccent =>
      'М\'якша версія постійного основного акценту.';

  @override
  String get skinTextOnSteadyMainAccent =>
      'Текст на постійному головному акценті';

  @override
  String get skinForegroundForPrimaryFixedColors =>
      'Передній план для фіксованих основних кольорів.';

  @override
  String get skinMutedTextOnSteadyMainAccent =>
      'Приглушений текст на постійному головному акценті';

  @override
  String get skinSecondaryForegroundForPrimaryFixedColors =>
      'Вторинний передній план для фіксованих основних кольорів.';

  @override
  String get skinSecondaryAccent => 'Вторинний акцент';

  @override
  String get skinSupportingActionsAndLessProminentHighlights =>
      'Допоміжні дії та менш помітні виділення.';

  @override
  String get skinTextOnSecondaryAccent => 'Текст на вторинному акценті';

  @override
  String get skinLabelsAndIconsOnSecondaryColoredAreas =>
      'Мітки та піктограми на вторинних кольорових областях.';

  @override
  String get skinSecondaryBackground => 'Вторинний фон';

  @override
  String get skinSoftFillForSupportingContent =>
      'М\'яка заливка для допоміжного вмісту.';

  @override
  String get skinTextOnSecondaryBackgrounds => 'Текст на вторинному фоні';

  @override
  String get skinForegroundForSecondaryContainers =>
      'Передній план для вторинних контейнерів.';

  @override
  String get skinSteadySecondaryAccent => 'Постійний вторинний акцент';

  @override
  String get skinASecondaryAccentThatStaysTheSameAcrossSurfaces =>
      'Вторинний акцент, який залишається незмінним на різних поверхнях.';

  @override
  String get skinMutedSteadySecondaryAccent =>
      'Приглушений постійний вторинний акцент';

  @override
  String get skinASofterVersionOfTheSteadySecondaryAccent =>
      'М\'якша версія постійного вторинного акценту.';

  @override
  String get skinTextOnSteadySecondaryAccent =>
      'Текст на постійному вторинному акценті';

  @override
  String get skinForegroundForSecondaryFixedColors =>
      'Передній план для фіксованих вторинних кольорів.';

  @override
  String get skinMutedTextOnSteadySecondaryAccent =>
      'Приглушений текст на постійному вторинному акценті';

  @override
  String get skinSecondaryForegroundForSecondaryFixedColors =>
      'Вторинний передній план для фіксованих вторинних кольорів.';

  @override
  String get skinExtraAccentColor => 'Додатковий акцентний колір';

  @override
  String get skinDecorativeHighlightsAndContrastingAccents =>
      'Декоративні виділення та контрастні акценти.';

  @override
  String get skinTextOnExtraAccent => 'Текст на додатковому акценті';

  @override
  String get skinLabelsAndIconsOnTertiaryColoredAreas =>
      'Мітки та піктограми на третинних кольорових областях.';

  @override
  String get skinExtraAccentBackground => 'Фон додаткового акценту';

  @override
  String get skinSoftFillForTertiaryContent =>
      'М\'яка заливка для третинного вмісту.';

  @override
  String get skinTextOnExtraAccentBackgrounds =>
      'Текст на фоні додаткового акценту';

  @override
  String get skinForegroundForTertiaryContainers =>
      'Передній план для третинних контейнерів.';

  @override
  String get skinSteadyExtraAccent => 'Постійний додатковий акцент';

  @override
  String get skinATertiaryAccentThatStaysTheSameAcrossSurfaces =>
      'Третинний акцент, який залишається незмінним на різних поверхнях.';

  @override
  String get skinMutedSteadyExtraAccent =>
      'Приглушений постійний додатковий акцент';

  @override
  String get skinASofterVersionOfTheSteadyTertiaryAccent =>
      'М\'якша версія постійного третинного акценту.';

  @override
  String get skinTextOnSteadyExtraAccent =>
      'Текст на постійному додатковому акценті';

  @override
  String get skinForegroundForTertiaryFixedColors =>
      'Передній план для фіксованих третинних кольорів.';

  @override
  String get skinMutedTextOnSteadyExtraAccent =>
      'Приглушений текст на постійному додатковому акценті';

  @override
  String get skinSecondaryForegroundForTertiaryFixedColors =>
      'Вторинний передній план для фіксованих третинних кольорів.';

  @override
  String get skinErrorColor => 'Колір помилки';

  @override
  String get skinErrorsDestructiveActionsAndInvalidInput =>
      'Помилки, деструктивні дії та недійсні дані.';

  @override
  String get skinTextOnErrorColor => 'Текст на кольорі помилки';

  @override
  String get skinLabelsAndIconsOnErrorColoredAreas =>
      'Мітки та піктограми на областях кольору помилки.';

  @override
  String get skinErrorBackground => 'Фон помилки';

  @override
  String get skinSoftFillBehindErrorMessages =>
      'М\'яка заливка під повідомленнями про помилки.';

  @override
  String get skinTextOnErrorBackgrounds => 'Текст на фоні помилки';

  @override
  String get skinForegroundForErrorContainers =>
      'Передній план для контейнерів помилки.';

  @override
  String get skinPageBackground => 'Фон сторінки';

  @override
  String get skinTheMainBackgroundBehindAppContent =>
      'Основний фон позаду вмісту програми.';

  @override
  String get skinMainTextAndIcons => 'Основний текст і піктограми';

  @override
  String get skinPrimaryContentDrawnOnPageAndCardBackgrounds =>
      'Основний вміст на фоні сторінок і карток.';

  @override
  String get skinDimmedBackground => 'Затемнений фон';

  @override
  String get skinTheDarkestNeutralSurfaceLayer =>
      'Найтемніший нейтральний шар поверхні.';

  @override
  String get skinBrightBackground => 'Яскравий фон';

  @override
  String get skinTheLightestNeutralSurfaceLayer =>
      'Найсвітліший нейтральний шар поверхні.';

  @override
  String get skinDeepestCardLayer => 'Найглибший шар карток';

  @override
  String get skinTheLowestAndQuietestSurfaceContainer =>
      'Найнижчий і найстриманіший контейнер поверхні.';

  @override
  String get skinLowCardLayer => 'Низький шар карток';

  @override
  String get skinSubtleCardsAndRecessedAreas =>
      'Непомітні картки та заглиблені області.';

  @override
  String get skinStandardCardLayer => 'Стандартний шар карток';

  @override
  String get skinCommonCardsAndGroupedContent =>
      'Звичайні картки та згрупований вміст.';

  @override
  String get skinRaisedCardLayer => 'Піднятий шар карток';

  @override
  String get skinRaisedCardsMenusAndAppBars =>
      'Підняті картки, меню та панелі програми.';

  @override
  String get skinTopCardLayer => 'Верхній шар карток';

  @override
  String get skinProminentPanelsAndSelectedSurfaces =>
      'Виразні панелі та вибрані поверхні.';

  @override
  String get skinSecondaryTextAndIcons => 'Вторинний текст і піктограми';

  @override
  String get skinDetailsHintsAndSupportingLabels =>
      'Деталі, підказки та допоміжні мітки.';

  @override
  String get skinStrongBorder => 'Виразна межа';

  @override
  String get skinVisibleBordersAndSeparators => 'Помітні межі та роздільники.';

  @override
  String get skinSubtleBorder => 'Тонка межа';

  @override
  String get skinQuietOutlinesAndLowEmphasisSeparators =>
      'Непомітні контури та роздільники з низьким акцентом.';

  @override
  String get skinShadowTint => 'Відтінок тіні';

  @override
  String get skinTintUsedByElevatedSurfaces =>
      'Відтінок для піднятих поверхонь.';

  @override
  String get skinModalBackdrop => 'Модальний фон';

  @override
  String get skinTintBehindDialogsAndModalSheets =>
      'Відтінок позаду діалогових вікон і модальних панелей.';

  @override
  String get skinInvertedSurface => 'Інвертована поверхня';

  @override
  String get skinAContrastingSurfaceForInverseElements =>
      'Контрастна поверхня для інвертованих елементів.';

  @override
  String get skinTextOnInvertedSurfaces => 'Текст на інвертованих поверхнях';

  @override
  String get skinForegroundUsedOverInverseSurfaces =>
      'Передній план для інвертованих поверхонь.';

  @override
  String get skinInvertedMainAccent => 'Інвертований головний акцент';

  @override
  String get skinPrimaryAccentUsedOnInverseSurfaces =>
      'Основний акцент для інвертованих поверхонь.';

  @override
  String get skinElevationTint => 'Відтінок підвищення';

  @override
  String get skinTintAppliedToElevatedSurfaces =>
      'Відтінок, застосований до піднятих поверхонь.';

  @override
  String get skinSuccessColor => 'Колір успіху';

  @override
  String get skinCompletedActionsAndPositiveStatus =>
      'Завершені дії та позитивний статус.';

  @override
  String get skinTextOnSuccessColor => 'Текст на кольорі успіху';

  @override
  String get skinForegroundForSuccessColoredContent =>
      'Передній план для вмісту з кольором успіху.';

  @override
  String get skinSuccessBackground => 'Фон успіху';

  @override
  String get skinSoftFillBehindPositiveStatusMessages =>
      'М\'яка заливка під повідомленнями позитивного статусу.';

  @override
  String get skinTextOnSuccessBackgrounds => 'Текст на фоні успіху';

  @override
  String get skinForegroundForSuccessContainers =>
      'Передній план для контейнерів успіху.';

  @override
  String get skinWarningColor => 'Колір попередження';

  @override
  String get skinCautionAttentionAndPendingStatus =>
      'Обережно, увага та статус очікування.';

  @override
  String get skinTextOnWarningColor => 'Текст на кольорі попередження';

  @override
  String get skinForegroundForWarningColoredContent =>
      'Передній план для вмісту з кольором попередження.';

  @override
  String get skinWarningBackground => 'Фон попередження';

  @override
  String get skinSoftFillBehindWarningMessages =>
      'М\'яка заливка під повідомленнями з попередженням.';

  @override
  String get skinTextOnWarningBackgrounds => 'Текст на фоні попередження';

  @override
  String get skinForegroundForWarningContainers =>
      'Передній план для контейнерів попередження.';

  @override
  String get skinBookmarkColor => 'Колір закладки';

  @override
  String get skinSavedAndBookmarkedItems => 'Збережені елементи та закладки.';

  @override
  String get skinMainActions => 'Основні дії';

  @override
  String get skinPrimaryButtonsSelectionsAndFixedPrimaryAccents =>
      'Основні кнопки, виділення та фіксовані основні акценти.';

  @override
  String get skinSupportingAccents => 'Допоміжні акценти';

  @override
  String get skinSecondaryAndTertiaryHighlightsAndTheirTextColors =>
      'Вторинні й третинні виділення та їхні кольори тексту.';

  @override
  String get skinErrorMessagesAndDestructiveOrInvalidStates =>
      'Повідомлення про помилки та деструктивні чи недійсні стани.';

  @override
  String get skinPagesCardsAndText => 'Сторінки, картки та текст';

  @override
  String get skinAppBackgroundsCardsMenusAndForegroundText =>
      'Фон програми, картки, меню та текст переднього плану.';

  @override
  String get skinBordersAndOverlays => 'Межі та накладання';

  @override
  String get skinOutlinesShadowsAndModalBackdrops =>
      'Контури, тіні та модальні підкладки.';

  @override
  String get skinCustomizeSkin => 'Налаштувати тему оформлення';

  @override
  String get skinLight => 'Світла';

  @override
  String get skinDark => 'Темна';

  @override
  String get skinEditor => 'Редактор';

  @override
  String get skinSkinDetails => 'Параметри теми';

  @override
  String get skinSkinName => 'Назва теми';

  @override
  String get skinMyCustomSkin => 'Моя власна тема оформлення';

  @override
  String get skinLightColors => 'Світлі кольори';

  @override
  String get skinDarkColors => 'Темні кольори';

  @override
  String get skinPageAndActions => 'Сторінка та дії';

  @override
  String get skinAppBar => 'Панель програми';

  @override
  String get skinTitleAndIcons => 'Заголовок і піктограми';

  @override
  String get skinFloatingActionButton => 'Плаваюча кнопка дії';

  @override
  String get skinButtonFill => 'Заливка кнопки';

  @override
  String get skinButtonIcon => 'Піктограма кнопки';

  @override
  String get skinFineTuneAppColors => 'Тонке налаштування кольорів програми';

  @override
  String get skinStatusAndBookmarkColors => 'Кольори статусу та закладок';

  @override
  String get skinTheCustomSkinIsActive971ce3 =>
      'Власна тема оформлення застосовується негайно, доки Файловий менеджер і Редактор налаштовані наслідувати тему програми.';

  @override
  String get skinEditorBackground => 'Фон редактора';

  @override
  String get skinEditorLineNumbers => 'Номери рядків редактора';

  @override
  String get skinEditorTextColor => 'Колір тексту коду';

  @override
  String get skinEditorCursor => 'Курсор редактора';

  @override
  String get skinEditorSelectionHighlight => 'Виділення вибраного в редакторі';

  @override
  String get skinEditorKeywords => 'Ключові слова';

  @override
  String get skinEditorTypes => 'Типи та класи';

  @override
  String get skinEditorStrings => 'Рядки';

  @override
  String get skinEditorNumbers => 'Числа та значення';

  @override
  String get skinEditorFunctions => 'Функції та методи';

  @override
  String get skinEditorComments => 'Коментарі';

  @override
  String get textEditorColorsSectionTitle => 'Кольори та шрифт редактора';

  @override
  String get textEditorSyntaxColorsSectionTitle =>
      'Кольори елементів синтаксису';

  @override
  String get textEditorColorsCustomized => 'Користувацькі кольори активні';

  @override
  String get textEditorFollowAppSkinNotice =>
      'Кольори редактора відповідають активній темі програми.';

  @override
  String get textEditorCustomizeColorsIndependently =>
      'Налаштувати кольори окремо';

  @override
  String get textEditorDefaultFromTheme => 'За замовчуванням (з теми)';

  @override
  String get skinFileManager => 'Менеджер файлів';

  @override
  String get skinDetailsTextColor => 'Колір тексту деталей';

  @override
  String get skinUseTheAppSSupportingTextColor =>
      'Використовувати колір допоміжного тексту програми';

  @override
  String get skinCustomColor => 'Власний колір';

  @override
  String get skinMonospaceFileNames => 'Моноширинні назви файлів';

  @override
  String get skinBackgroundBehindTheIcon => 'Фон позаду піктограми';

  @override
  String get skinIconColorSource => 'Джерело кольору піктограми';

  @override
  String get skinUseTheAppSMainTextColor =>
      'Використовувати основний колір тексту програми';

  @override
  String get skinTextEditor => 'Текстовий редактор';

  @override
  String get skinEditorBackgroundTemplate => 'Шаблон фону редактора';

  @override
  String get skinSyntaxTemplate => 'Шаблон синтаксису';

  @override
  String get skinDefaultVaultExplorerIcons =>
      'Стандартні піктограми Vault Explorer';

  @override
  String get skinSolidIcons => 'Суцільні піктограми';

  @override
  String get skinRoundedIcons => 'Закруглені піктограми';

  @override
  String get skinOutlineIcons => 'Контурні піктограми';

  @override
  String get skinSquareCornerIcons => 'Прямокутні піктограми';

  @override
  String get skinTintedTileBehindTheIcon => 'Тонована плитка позаду піктограми';

  @override
  String get skinOutlinedTileBehindTheIcon =>
      'Контурна плитка позаду піктограми';

  @override
  String get skinNoTile => 'Без плитки';

  @override
  String get skinAutomaticFileTypeOrFolderColor =>
      'Автоматично (колір типу файлу чи папки)';

  @override
  String get skinUseTheMainAppAccent =>
      'Використовувати основний акцент програми';

  @override
  String get skinUseAMutedNeutralColor =>
      'Використовувати приглушений нейтральний колір';

  @override
  String get skinChooseAColorBelow => 'Виберіть колір нижче';

  @override
  String get skinUseTheSyntaxThemeBackground =>
      'Використовувати фон теми синтаксису';

  @override
  String get skinPureBlack => 'Чистий чорний';

  @override
  String get skinDarkSlate => 'Темний сланцевий';

  @override
  String get skinCleanWhite => 'Чистий білий';

  @override
  String get skinWarmSepia => 'Тепла сепія';

  @override
  String get skinAutomaticMatchLightOrDarkMode =>
      'Автоматично (відповідно до світлого чи темного режиму)';

  @override
  String get skinRemoveSkin => 'Видалити тему?';

  @override
  String get skinAppSkin => 'Тема оформлення програми';

  @override
  String get skinImportSkins => 'Імпортувати теми';

  @override
  String get skinExportSkins => 'Експортувати теми';

  @override
  String get skinChooseACoordinatedLookForTheAppFileManagerAndEditor =>
      'Виберіть узгоджений вигляд для програми, менеджера файлів і редактора. ';

  @override
  String get skinLightAndDarkSystemThemesUseMatchingPaletteVariants =>
      'Світла й темна системні теми використовують відповідні варіанти палітри.';

  @override
  String get skinEditCurrentSkin => 'Редагувати поточну тему';

  @override
  String get skinCreateASkinFromThisLook =>
      'Створити тему на основі цього вигляду';

  @override
  String get skinYourSkins => 'Ваші теми оформлення';

  @override
  String get skinCustomAppFileManagerAndEditorColors =>
      'Власні кольори програми, менеджера файлів і редактора';

  @override
  String get skinMaterialColorsWithLightAndDarkVariants =>
      'Кольори Material зі світлими та темними варіантами';

  @override
  String get skinTrueBlackEditorAndDarkf97e8f =>
      'Справжній чорний редактор і темні поверхні програми з палітрою акцентів OLED';

  @override
  String get skinYourEditableAppFileManagerAndEditorColors =>
      'Ваші кольори для редагування в програмі, менеджері файлів і редакторі';

  @override
  String get skinSkinActions => 'Дії з темою';

  @override
  String get skinEditSkin => 'Редагувати тему';

  @override
  String get skinExportSkin => 'Експортувати тему';

  @override
  String get skinRemoveSkinf09101 => 'Видалити тему';

  @override
  String get skinDragAroundTheRingTo868d62 =>
      'Перетягуйте по колу, щоб вибрати відтінок, потім перемістіться всередину для налаштування тону.';

  @override
  String get skinQuickColors => 'Швидкі кольори';

  @override
  String get skinEnterAnExactColor => 'Введіть точний колір';

  @override
  String get skinOptionalRGBOrARGBValue =>
      'Необов\'язкове значення RGB або ARGB';

  @override
  String get skinRGBARGB => 'RGB / ARGB';

  @override
  String get skinUseThisValue => 'Використати це значення';

  @override
  String get skinDefaultLightDark => 'За замовчуванням Світлий / Темний';

  @override
  String get skinOLEDPureBlack => 'OLED Чистий чорний';

  @override
  String get skinCustomSkin => 'Власна тема оформлення';

  @override
  String skinImportSucceeded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Імпортовано $count тем.',
      many: 'Імпортовано $count тем.',
      few: 'Імпортовано $count теми.',
      one: 'Імпортовано 1 тему.',
    );
    return '$_temp0';
  }

  @override
  String skinImportFailed(String error) {
    return 'Не вдалося імпортувати тему: $error';
  }

  @override
  String skinExportFailed(String error) {
    return 'Не вдалося експортувати тему: $error';
  }

  @override
  String skinRemoveConfirmation(String skin) {
    return '«$skin» буде видалено зі збережених тем оформлення.';
  }

  @override
  String skinIconColorForItem(String item) {
    return 'Колір піктограми $item';
  }

  @override
  String skinNameColorForItem(String item) {
    return 'Колір назви $item';
  }

  @override
  String get skinExportedSingle => 'Тему експортовано.';

  @override
  String get skinExportedMultiple => 'Теми експортовано.';

  @override
  String get skinExportSkinsOnly => 'Лише теми';

  @override
  String get skinExportSkinsOnlySubtitle =>
      'Кольори та стилі піктограм. Безпечно ділитися.';

  @override
  String get skinExportSkinsAndInterface => 'Теми та інтерфейс';

  @override
  String get skinExportSkinsAndInterfaceSubtitle =>
      'Також зберігає режим теми, розташування панелі інструментів і сітки, вигляд редактора та розташування медіаплеєра. Для ваших власних резервних копій.';

  @override
  String get skinAppearanceExported => 'Теми та інтерфейс експортовано.';

  @override
  String get skinImportInterfaceTitle => 'Застосувати налаштування інтерфейсу?';

  @override
  String get skinImportInterfaceMessage =>
      'Цей файл також містить налаштування інтерфейсу. Їх застосування замінить ваші поточні режим теми, розташування панелі інструментів і сітки, вигляд редактора та розташування медіаплеєра.';

  @override
  String get skinImportInterfaceApply => 'Застосувати';

  @override
  String get skinInterfaceApplied => 'Налаштування інтерфейсу застосовано.';

  @override
  String get automationBatterySettingsOpenFailedMessage =>
      'Не вдалося відкрити налаштування програми. Відкрийте Налаштування > Програми > VaultExplorer > Батарея та виберіть «Без обмежень».';

  @override
  String get apkOpenPackageInstaller => 'Інсталятор пакетів';

  @override
  String get apkOpenAsZip => 'Відкрити як ZIP';

  @override
  String get audioEditorEditAction => 'Редагувати аудіо';

  @override
  String get audioEditorTimelineLabel => 'Часова шкала аудіо';

  @override
  String get audioEditorAnalyzing => 'Читання аудіо…';

  @override
  String audioEditorLoadFailed(String message) {
    return 'Не вдалося відкрити цей аудіофайл: $message';
  }

  @override
  String get audioEditorReadOnly =>
      'Це сховище доступне лише для читання, тому відредаговане аудіо не можна зберегти.';

  @override
  String get audioEditorExporting => 'Експорт аудіо';

  @override
  String audioEditorSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Збережено $count аудіофайлів',
      many: 'Збережено $count аудіофайлів',
      few: 'Збережено $count аудіофайли',
      one: 'Збережено $count аудіофайл',
    );
    return '$_temp0';
  }

  @override
  String get audioEditorExportMerge => 'Об\'єднати в один файл';

  @override
  String get audioEditorExportSeparate => 'Зберегти як окремі файли';

  @override
  String get audioEditorReplaceOriginal => 'Замінити оригінальне аудіо';

  @override
  String get audioEditorLosslessNote =>
      'Обрізання без втрат: аудіо копіюється, а не перекодовується. Розрізи припадають на найближчий аудіокадр, із відхиленням у кілька мілісекунд. Теги й обкладинка не переносяться.';

  @override
  String get audioEditorCutOutModeDescription =>
      'Вилучити вибрані сегменти й експортувати решту.';

  @override
  String audioEditorUnsupportedFormat(String format) {
    return 'Файли $format не можна редагувати на цьому пристрої. Цей файл можна відтворювати, але не експортувати.';
  }

  @override
  String get audioEditorPrevCutPoint => 'Попередня точка розрізу';

  @override
  String get audioEditorNextCutPoint => 'Наступна точка розрізу';

  @override
  String get audioEditorStepBack => 'Крок назад';

  @override
  String get audioEditorStepForward => 'Крок уперед';

  @override
  String audioEditorReencodeBanner(String format) {
    return 'Аудіо $format не можна скопіювати як є, тому під час експорту його буде перекодовано в AAC (.m4a).';
  }

  @override
  String get audioEditorReencodeNote =>
      'Цей формат не можна скопіювати, тому експортоване аудіо перекодовується в AAC. Якість залишається високою, але не ідентична побітово. Розрізи припадають точно на задані місця. Теги й обкладинка не переносяться.';

  @override
  String get mediaViewerActionAbLoop => 'Повторення A-B';

  @override
  String abLoopStartMarkedMessage(String time) {
    return 'A встановлено на $time. Торкніться знову, щоб встановити B.';
  }

  @override
  String abLoopStartedMessage(String start, String end) {
    return 'Повторення $start – $end';
  }

  @override
  String get abLoopClearedMessage => 'Повторення A-B вимкнено';

  @override
  String get skinEditorPanelBackground => 'Фон панелей редактора';

  @override
  String get skinFollowAppSkin => 'Використовувати тему програми';

  @override
  String get fileSkinManagedByAppSkinTitle =>
      'Файловий менеджер використовує тему програми';

  @override
  String get fileSkinManagedByAppSkinDescription =>
      'Зміна набору або стилю нижче збереже окрему тему файлового менеджера й вимкне режим наслідування теми програми.';

  @override
  String get skinFileManagerIndependentTitle =>
      'Файловий менеджер використовує окрему тему';

  @override
  String get skinFileManagerIndependentDescription =>
      'Увімкніть наслідування теми програми, щоб застосувати тему програми й тут.';

  @override
  String get skinChooseOrCreateSkin => 'Вибрати або створити тему';

  @override
  String get skinSkinShortcutCustomDescription =>
      'Змініть спільні кольори й токени програми. Перевизначення компонентів залишаються на цій сторінці.';

  @override
  String get skinSkinShortcutPresetDescription =>
      'Перегляньте вбудовані теми або створіть власну на основі цього вигляду.';

  @override
  String get fileSkinComponentStyling => 'Стиль компонентів';

  @override
  String get textEditorStyling => 'Стиль редактора';

  @override
  String get audioFilePropertiesSectionHeader => 'АУДІО';

  @override
  String get audioTagsSectionHeader => 'ІНФОРМАЦІЯ ПРО ТРЕК';

  @override
  String get artistLabel => 'Виконавець';

  @override
  String get albumLabel => 'Альбом';

  @override
  String get yearLabel => 'Рік';

  @override
  String get genreLabel => 'Жанр';

  @override
  String get audioTrackLabel => 'Трек';

  @override
  String get bitDepthLabel => 'Бітова глибина';

  @override
  String get colorModeLabel => 'Колірний режим';

  @override
  String get transparencyLabel => 'Прозорість';

  @override
  String get animationLabel => 'Анімація';

  @override
  String get orientationLabel => 'Орієнтація';

  @override
  String get densityLabel => 'Щільність пікселів';

  @override
  String get encodingLabel => 'Кодування';

  @override
  String get skinEditorInterfaceText => 'Текст інтерфейсу редактора';

  @override
  String get equalizerTitle => 'Еквалайзер';

  @override
  String get equalizerPresetCustom => 'Власний';

  @override
  String get equalizerPreampLabel => 'Попереднє підсилення';

  @override
  String get equalizerPreventClippingTitle => 'Запобігати спотворенням';

  @override
  String get equalizerPreventClippingSubtitle =>
      'Знижує загальну гучність рівно настільки, щоб підсилені смуги не спотворювалися';

  @override
  String get equalizerPresetFlat => 'Рівний';

  @override
  String get equalizerPresetBassBoost => 'Підсилення басів';

  @override
  String get equalizerPresetTrebleBoost => 'Підсилення високих частот';

  @override
  String get equalizerPresetVoice => 'Голос';

  @override
  String get equalizerPresetRock => 'Рок';

  @override
  String get equalizerPresetPop => 'Поп';

  @override
  String get equalizerPresetJazz => 'Джаз';

  @override
  String get equalizerPresetClassical => 'Класика';

  @override
  String get equalizerPresetElectronic => 'Електроніка';

  @override
  String get equalizerPresetLoudness => 'Тонкомпенсація';

  @override
  String get audioRecorder => 'Диктофон';

  @override
  String get audioCapturedEncrypted => 'Аудіо збережено';

  @override
  String get audioMicPermissionRequiredMessage =>
      'Для запису аудіо потрібен дозвіл на мікрофон.';

  @override
  String get audioRecordingAllowMicrophone => 'Дозволити мікрофон';

  @override
  String get audioRecordingStartTooltip => 'Почати запис';

  @override
  String get audioRecordingStopTooltip => 'Зупинити запис';

  @override
  String get audioRecordingPauseTooltip => 'Пауза';

  @override
  String get audioRecordingResumeTooltip => 'Відновити';

  @override
  String get audioRecordingDiscardTitle => 'Відкинути запис?';

  @override
  String get audioRecordingDiscardMessage =>
      'Цей незбережений запис буде назавжди видалено.';

  @override
  String get skinAreaDashboard => 'Панель керування';

  @override
  String get skinAreaDrawer => 'Бічне меню';

  @override
  String get skinSharedPaletteTitle => 'Спільна палітра';

  @override
  String get skinPagesTitle => 'Кольори сторінок';

  @override
  String get skinResetPageColors => 'Скинути кольори сторінки';

  @override
  String get inPlaceEditDone => 'Готово';

  @override
  String get inPlaceEditTitle => 'Розташування елементів керування';

  @override
  String get inPlaceEditHint =>
      'Перетягуйте дії між панелями або торкніться для налаштування';

  @override
  String get inPlaceEditTopDock => 'Верхня панель';

  @override
  String get inPlaceEditBottomDock => 'Нижня панель';

  @override
  String get inPlaceEditDragToRemove => 'Перетягніть сюди, щоб вилучити';

  @override
  String get inPlaceEditAddToTop => 'Додати на верхню панель';

  @override
  String get inPlaceEditAddToBottom => 'Додати на нижню панель';

  @override
  String get inPlaceEditEmptyDock => 'Перетягніть дії сюди';

  @override
  String get inPlaceEditPlayerSettings => 'Налаштування програвача';

  @override
  String get inPlaceEditMoveToMore => 'Перемістити до меню «Більше»';

  @override
  String get inPlaceEditMoveToAdvanced =>
      'Перемістити до розширених налаштувань';

  @override
  String get inPlaceEditHideAction => 'Приховати дію';

  @override
  String get inPlaceEditHidden => 'Приховано';

  @override
  String get textEditorAutoHideAppBarLabel =>
      'Автоматично приховувати панель програми';

  @override
  String get textEditorCopyToMenuItem => 'Копіювати до…';

  @override
  String get textEditorCopyToDialogTitle => 'Копіювати в папку';

  @override
  String get textEditorCopyHereButton => 'Копіювати сюди';

  @override
  String get textEditorDuplicateMenuItem => 'Створити копію';

  @override
  String get textEditorCopiedSuccessfully => 'Успішно скопійовано';

  @override
  String get textEditorSearchFilesHint => 'Фільтрувати файли…';

  @override
  String get audioRecordingQualityLabel => 'Якість запису аудіо';

  @override
  String get audioRecordingQualityVoice => 'Голос';

  @override
  String get audioRecordingQualityStandard => 'Стандартна';

  @override
  String get audioRecordingQualityHigh => 'Висока';

  @override
  String audioRecordingQualityDetails(String bitrate, String sampleRate) {
    return 'AAC · $bitrate kbps · $sampleRate kHz · моно';
  }

  @override
  String get audioEditorCompressTitle => 'Розмір файлу';

  @override
  String get audioEditorCompressOriginal => 'Оригінал';

  @override
  String audioEditorCompressEstimate(String size) {
    return 'Орієнтовний розмір: приблизно $size';
  }

  @override
  String get audioEditorCompressNote =>
      'Перекодовує в AAC із нижчим бітрейтом: менший файл, нижча якість. Розрізи припадають точно на задані місця. Теги й обкладинка не переносяться.';

  @override
  String get entropyStepTitle => 'Додати випадковість';

  @override
  String get entropyIntro =>
      'Проводьте пальцем по панелі різноманітними, непередбачуваними рухами. Ваші рухи домішуються до ключів шифрування й солей разом із захищеним генератором випадкових чисел пристрою, але ніколи не замінюють його.';

  @override
  String get entropyPadHint => 'Малюйте тут пальцем';

  @override
  String get entropyPadSemantics =>
      'Поле випадковості. Водіть по ньому пальцем, щоб зібрати випадкові рухи.';

  @override
  String entropyProgress(int percent) {
    return 'Збираємо випадковість… $percent%';
  }

  @override
  String get entropyComplete =>
      'Випадковості достатньо. Продовжуйте рухатися, щоб додати більше, або переходьте далі.';

  @override
  String get entropySkippedStatus =>
      'Пропущено. Використовується лише захищений генератор випадкових чисел пристрою. Малюйте на панелі, щоб знову додати випадковості.';

  @override
  String get entropyPoolLabel => 'Пул випадковості';

  @override
  String get entropySkip => 'Пропустити й використати лише генератор пристрою';

  @override
  String get entropyReviewLabel => 'Випадковість';

  @override
  String get entropyReviewUserAdded => 'Рух пальця + генератор пристрою';

  @override
  String get entropyReviewDeviceOnly => 'Лише генератор пристрою';

  @override
  String get automationCaptureSectionHeader => 'Камера та мікрофон';

  @override
  String get automationAllowCaptureTitle =>
      'Дозволити зйомку камерою та мікрофоном';

  @override
  String get automationPermissionsSectionHeader => 'Дозволи';

  @override
  String get automationPermissionsIntro =>
      'Це дозволи Android, тож вони стосуються всього застосунку, а не лише цього сховища. Показано лише ті, які може використовувати налаштування цього сховища, з їхнім станом.';

  @override
  String get automationPermSetupNeededTitle => 'Потрібне налаштування';

  @override
  String get automationPermAlmostReadyTitle => 'Майже готово';

  @override
  String get automationPermReadyTitle => 'Готово';

  @override
  String get automationPermReadyMessage =>
      'Усе необхідне для автоматизації цього сховища налаштовано.';

  @override
  String get automationPermGrantButton => 'Надати';

  @override
  String get automationPermGranted => 'Надано';

  @override
  String get automationPermTagRequired => 'Обов\'язково';

  @override
  String get automationPermTagRecommended => 'Рекомендовано';

  @override
  String get automationPermTagOptional => 'Необов\'язково';

  @override
  String get automationPermDeniedMessage =>
      'Дозвіл не надано. Якщо Android більше не запитує, увімкніть його в налаштуваннях застосунку.';

  @override
  String get automationPermSettingsOpenFailedMessage =>
      'Не вдалося відкрити налаштування програми. Перейдіть у Налаштування > Програми > VaultExplorer > Дозволи.';

  @override
  String get automationPermBatteryTitle => 'Необмежене використання батареї';

  @override
  String get automationPermBatteryDescription =>
      'Дозволяє автоматизації розблокувати це сховище, навіть коли VaultExplorer повністю закрито. Без цього Android може заблокувати дію.';

  @override
  String get automationPermNotificationsTitle => 'Сповіщення';

  @override
  String get automationPermNotificationsDescription =>
      'Показує перебіг імпорту, експорту та синхронізації, а також індикатор під час виконання запису.';

  @override
  String get automationPermAllFilesTitle => 'Доступ до всіх файлів';

  @override
  String get automationPermAllFilesDescription =>
      'Дозволяє діям імпорту та експорту використовувати звичайні шляхи до файлів, такі як /storage/emulated/0/…. Не потрібно для посилань content://.';

  @override
  String get automationPermCameraTitle => 'Камера';

  @override
  String get automationPermCameraDescription =>
      'Фото та відео, зняті засобами автоматизації.';

  @override
  String get automationPermMicrophoneTitle => 'Мікрофон';

  @override
  String get automationPermMicrophoneDescription =>
      'Аудіозаписи та звук відео. Також перевіряється під час зйомки фото та відео.';

  @override
  String get automationPermOverlayDescription =>
      'Потрібно лише якщо ваша програма автоматизації запускає зйомку фото чи відео через Broadcast на Android 14+. Не потрібно в разі прямого виклику активності зйомки.';

  @override
  String automationPermSetupNeededMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Не вистачає $count потрібного дозволу. Деякі дії автоматизації не працюватимуть, доки його не надано.',
      many:
          'Не вистачає $count потрібних дозволів. Деякі дії автоматизації не працюватимуть, доки їх не надано.',
      few:
          'Не вистачає $count потрібних дозволів. Деякі дії автоматизації не працюватимуть, доки їх не надано.',
      one:
          'Не вистачає $count потрібного дозволу. Деякі дії автоматизації не працюватимуть, доки його не надано.',
    );
    return '$_temp0';
  }

  @override
  String automationPermAlmostReadyMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count рекомендованого параметра вимкнено. Автоматизація працює, але може бути менш надійною.',
      many:
          '$count рекомендованих параметрів вимкнено. Автоматизація працює, але може бути менш надійною.',
      few:
          '$count рекомендовані параметри вимкнено. Автоматизація працює, але може бути менш надійною.',
      one:
          '$count рекомендований параметр вимкнено. Автоматизація працює, але може бути менш надійною.',
    );
    return '$_temp0';
  }

  @override
  String get resetSizeOnLayoutChangeLabel =>
      'Скидати розмір під час зміни вигляду';

  @override
  String get resetSizeOnLayoutChangeDesc =>
      'Скидати масштаб списку й кількість стовпців сітки/мозаїки до типових значень під час зміни вигляду';

  @override
  String get resetVaultThumbnailsTitle =>
      'Скинути всі сховища до налаштувань за замовчуванням';

  @override
  String get resetVaultThumbnailsSubtitle =>
      'Змушує кожне сховище дотримуватися наведених вище налаштувань мініатюр за замовчуванням, зокрема сховища з власними налаштуваннями.';

  @override
  String resetVaultThumbnailsConfirmMessage(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count сховища мають власні налаштування мініатюр. Застосувати типові?',
      many:
          '$count сховищ мають власні налаштування мініатюр. Застосувати типові?',
      few:
          '$count сховища мають власні налаштування мініатюр. Застосувати типові?',
      one:
          '$count сховище має власні налаштування мініатюр. Застосувати типові?',
    );
    return '$_temp0';
  }

  @override
  String resetVaultThumbnailsDone(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count сховищ тепер дотримуються налаштувань за замовчуванням',
      many: '$count сховищ тепер дотримуються налаштувань за замовчуванням',
      few: '$count сховища тепер дотримуються налаштувань за замовчуванням',
      one: '$count сховище тепер дотримується налаштувань за замовчуванням',
    );
    return '$_temp0';
  }

  @override
  String get scanAdjustCornersTitle => 'Налаштування кутів';

  @override
  String get scanResultTitle => 'Відсканована сторінка';

  @override
  String get scanAutoDetectButton => 'Автовизначення';

  @override
  String get scanFullImageButton => 'Усе зображення';

  @override
  String get scanFilterColor => 'Колір';

  @override
  String get scanFilterGrayscale => 'Відтінки сірого';

  @override
  String get scanHintSearching => 'Наведіть камеру на документ';

  @override
  String get scanHintFound => 'Документ виявлено';

  @override
  String get scanNoDocumentFound =>
      'Документ не виявлено. Перетягніть кути, щоб вони збігалися зі сторінкою.';

  @override
  String get scanProcessingFailed => 'Не вдалося обробити цю сторінку';

  @override
  String get scanDetectingEdges => 'Виявлення країв…';

  @override
  String get scanOutputPdf => 'PDF';

  @override
  String get scanOutputImages => 'Зображення';

  @override
  String get scanPdfFailed => 'Не вдалося створити PDF';

  @override
  String get settingsSearchHint => 'Пошук у налаштуваннях';

  @override
  String get settingsSearchClear => 'Очистити пошук';

  @override
  String get settingsSearchNoResults => 'Відповідних налаштувань не знайдено';

  @override
  String get settingsSearchNoResultsHint =>
      'Спробуйте інше слово або перевірте написання.';

  @override
  String get settingsSearchUnavailable =>
      'Цей параметр відображається лише тоді, коли увімкнено пов\'язане налаштування.';

  @override
  String createArchiveCompressingSubtitle(String count, String size) {
    return 'Стиснення $count ($size)';
  }

  @override
  String createArchiveInsufficientSpace(String required, String available) {
    return 'Недостатньо вільного місця — потрібно $required, доступно лише $available.';
  }

  @override
  String get createArchiveNameLabel => 'Назва архіву';

  @override
  String get createArchiveNameHint => 'архів';

  @override
  String get createArchiveSelectFormatTooltip => 'Вибрати формат';

  @override
  String get createArchivePasswordLabel => 'Пароль (необов\'язково)';

  @override
  String get createArchiveConfirmPasswordLabel => 'Підтвердіть пароль';

  @override
  String get passphraseStrengthFair => 'Задовільний';

  @override
  String get createArchiveCompressionLevel => 'Рівень стиснення';

  @override
  String get createArchiveSplitVolumes => 'Розділити на томи';

  @override
  String get createArchiveSplitVolumeNone => 'Немає';

  @override
  String get createArchiveCustomVolumeSizeLabel => 'Власний розмір тому (МБ)';

  @override
  String get createArchiveCustomVolumeSizeHint => 'напр., 50';

  @override
  String get archiveCompressionStoreTitle =>
      'Без стиснення (0) — Тільки пакування';

  @override
  String get archiveCompressionFastTitle => 'Швидке (1–3) — Прискорене';

  @override
  String get archiveCompressionNormalTitle => 'Звичайне (5) — Збалансовано';

  @override
  String get archiveCompressionUltraTitle => 'Ультра (9) — Найменший розмір';

  @override
  String get fileAssocDocumentViewer => 'Вбудований переглядач документів';

  @override
  String get archiveCompressionMethodLabel => 'Метод стиснення';

  @override
  String get browserTabsEnabledTitle =>
      'Використовувати вкладки файлового менеджера';

  @override
  String get browserTabsEnabledSubtitle =>
      'Залишайте відкритими кілька розташувань і перемикайтеся між ними.';

  @override
  String get browserTabNew => 'Нова вкладка';

  @override
  String get browserTabClose => 'Закрити вкладку';

  @override
  String get browserTabCloseOthers => 'Закрити інші вкладки';

  @override
  String get browserTabDuplicate => 'Дублювати вкладку';

  @override
  String get browserTabMoveToOtherPane => 'Перемістити в іншу панель';

  @override
  String get browserTabOpenInNewTab => 'Відкрити в новій вкладці';

  @override
  String browserTabLimitReached(int max) {
    return 'Досягнуто ліміту вкладок ($max)';
  }

  @override
  String get browserTabCloseToLeft => 'Закрити вкладки ліворуч';

  @override
  String get browserTabCloseToRight => 'Закрити вкладки праворуч';

  @override
  String get dualPaneEnabledTitle => 'Використовувати дві панелі';

  @override
  String get dualPaneEnabledSubtitle =>
      'Показувати дві відкриті вкладки поруч, якщо екран достатньо широкий. Потрібно ввімкнути вкладки файлового менеджера.';

  @override
  String get pressBackAgainToExit => 'Натисніть «назад» ще раз, щоб вийти';

  @override
  String get tabEdgeSwipeLabel => 'Жест свайпу між вкладками';

  @override
  String get tabSwipeBetweenTabsTitle => 'Свайп між вкладками';

  @override
  String get tabSwipeBetweenTabsOnDesc =>
      'Проведіть убік по папці, щоб перейти до наступної або попередньої вкладки.';

  @override
  String get tabSwipeBetweenTabsOffDesc =>
      'Вкладки перемикаються лише зі смуги вкладок. Два жести нижче тоді працюють будь-де на екрані.';

  @override
  String get tabSwipeRightOnFirstTab => 'Свайп праворуч на першій вкладці';

  @override
  String get tabSwipeRightAnywhere => 'Свайп праворуч будь-де';

  @override
  String get tabSwipeLeftOnLastTab => 'Свайп ліворуч на останній вкладці';

  @override
  String get tabSwipeLeftAnywhere => 'Свайп ліворуч будь-де';

  @override
  String get tabSwipeActionNewTab => 'Відкрити нову вкладку';

  @override
  String get tabSwipeActionOpenDrawer => 'Відкрити бічне меню';

  @override
  String get hideSidebarTooltip => 'Приховати бічне меню';

  @override
  String get showSidebarTooltip => 'Показати бічне меню';

  @override
  String get tabSwipeActionLoopFirst => 'По колу до першої вкладки';

  @override
  String get tabSwipeActionLoopLast => 'По колу до останньої вкладки';

  @override
  String get tabSwipeActionNothing => 'Нічого не робити';

  @override
  String get tabSwipeRightNothingDesc =>
      'Бічне меню, як і раніше, відкривається від лівого краю екрана та кнопкою меню.';

  @override
  String get tabSwipeRightLoopDesc =>
      'Бічне меню відкривається від лівого краю екрана або кнопкою меню. Якщо вкладка одна, цей свайп відкриває його.';

  @override
  String get tabSwipeNewTabsFromStripDesc =>
      'Нові вкладки, як і раніше, відкриваються зі смуги вкладок.';

  @override
  String get tabSwipePreviewFirstTab => 'Перша вкладка';

  @override
  String get tabSwipePreviewLastTab => 'Остання вкладка';

  @override
  String get appBarAtBottomLabel => 'Показувати панель унизу';

  @override
  String get appBarAtBottomDesc =>
      'Переміщує панель програми з верхньої частини екрана донизу, щоб її було легше діставати великим пальцем.';

  @override
  String get sectionNavigation => 'Навігація';

  @override
  String get predictiveBackAnimationsLabel =>
      'Анімації прогнозованого жесту «Назад»';

  @override
  String get predictiveBackAnimationsDesc =>
      'Показувати інтерактивні попередні перегляди й анімації під час переходу назад.';

  @override
  String get selectByIconLabel => 'Вибір дотиком до значка';

  @override
  String get selectByIconDesc =>
      'У поданні списком дотик до значка файлу або папки вибирає його. Якщо вимкнено, дотик до значка нічого не робить.';

  @override
  String get doubleClickToOpenLabel => 'Подвійний клік для відкриття';

  @override
  String get doubleClickToOpenDesc =>
      'Клік вибирає елемент, а подвійний клік відкриває його, як у файловому менеджері на комп’ютері. Якщо вимкнено, елемент відкривається одним дотиком або кліком.';

  @override
  String get showFileExtensionsLabel => 'Показувати розширення файлів';

  @override
  String get showFileExtensionsDesc =>
      'Показує розширення наприкінці назв файлів. Під час пошуку розширення завжди показуються.';

  @override
  String get itemActionsMenuTitle => 'Дії з елементом';

  @override
  String get itemActionsQuickRowHeader => 'Рядок швидких дій';

  @override
  String get itemActionsMenuListHeader => 'Список меню';

  @override
  String get itemActionsMoveToQuickRow => 'Перемістити до рядка швидких дій';

  @override
  String get itemActionsMoveToMenuList => 'Перемістити до списку меню';

  @override
  String get skinEditStarted =>
      'Редактор тем увімкнено. Використовуйте плаваючі кнопки на будь-якому екрані, щоб вибрати колір і змінити його.';

  @override
  String get skinEditSaved => 'Тему збережено';

  @override
  String get skinEditPickTooltip => 'Вибрати елемент для перефарбування';

  @override
  String get skinEditPickStopTooltip =>
      'Припинити вибір і користуватися застосунком як зазвичай';

  @override
  String get skinEditDoneTooltip => 'Зберегти й закрити редактор тем';

  @override
  String get skinEditHint =>
      'Торкніться будь-якого елемента, щоб змінити його колір. Торкніться піпетки ще раз, щоб користуватися застосунком як зазвичай.';

  @override
  String get skinEditLayersTitle => 'Кольори в цьому місці';

  @override
  String get skinEditAlsoUsedBy => 'Цей самий колір також використовують';

  @override
  String get skinEditClosest =>
      'Точного збігу для цього кольору немає; це найближчий колір теми.';

  @override
  String get skinEditNoMatch =>
      'У цьому місці не використовується колір теми напряму. Виберіть колір зі списку.';

  @override
  String get skinEditAllColors => 'Усі кольори';

  @override
  String get skinEditBackToEditor => 'Назад до редактора кольору';

  @override
  String get skinEditStatusInherited => 'Успадкований';

  @override
  String get skinEditReset => 'Скинути';

  @override
  String get skinEditMoreOptions => 'Усі кольори та параметри';

  @override
  String get skinEditCollapse => 'Згорнути панель';

  @override
  String get skinEditExpand => 'Розгорнути панель';

  @override
  String skinEditPageColors(String page) {
    return 'Кольори: $page';
  }

  @override
  String get skinEditDockTop => 'Перемістити панель угору';

  @override
  String get skinEditDockBottom => 'Перемістити панель униз';

  @override
  String get skinEditEditorIndependent =>
      'Текстовий редактор використовує власні кольори, тож зміни тут не з’являться в ньому, доки він не почне наслідувати тему застосунку.';

  @override
  String get cameraKeepShootingTooltip =>
      'Продовжувати зйомку після кожного кадру';

  @override
  String get cameraSegmentLengthOff => 'Вимкнено';

  @override
  String cameraSegmentLengthMinutes(int minutes) {
    return '$minutes хв';
  }

  @override
  String get cameraSegmentLengthTooltip =>
      'Розбивати запис на частини, які зберігаються під час зйомки';

  @override
  String get cameraFrameRateAuto => 'Авто';

  @override
  String get cameraSegmentSpaceMessage =>
      'Недостатньо місця у сховищі. Запис зупинено; частина, яку не вдалося зберегти, залишена для перегляду.';

  @override
  String get audioSegmentedStopTitle => 'Зупинити запис?';

  @override
  String get audioSegmentedStopMessage =>
      'Записані досі частини вже збережено у сховищі. Зупинити зараз і зберегти решту?';

  @override
  String get audioSegmentedStopAction => 'Зупинити та зберегти';

  @override
  String get audioUnsavedPartsTitle => 'Деякі частини не вдалося зберегти';

  @override
  String audioUnsavedPartsMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Не вдалося зберегти $count записаної частини.',
      many: 'Не вдалося зберегти $count записаних частин.',
      few: 'Не вдалося зберегти $count записані частини.',
      one: 'Не вдалося зберегти $count записану частину.',
    );
    return '$_temp0 Звільніть місце й повторіть спробу або видаліть їх.';
  }

  @override
  String get segmentRetrySave => 'Спробувати знову';

  @override
  String get imageEditorActionAuto => 'Авто';

  @override
  String get imageEditorActionFlip => 'Віддзеркалити';

  @override
  String get imageEditorActionRotate => 'Обертати';

  @override
  String get imageEditorActionColor => 'Колір';

  @override
  String get imageEditorActionOpacity => 'Непрозорість';

  @override
  String get imageEditorActionStyle => 'Стиль';

  @override
  String get imageEditorExportSave => 'Експорт / Зберегти';

  @override
  String get imageEditorRevertOriginal => 'Повернути до оригіналу';

  @override
  String get imageEditorTuneImageToolLabel => 'Корекція зображення';

  @override
  String get imageEditorLooksToolLabel => 'Стилі';

  @override
  String get imageEditorLookCurrent => 'Поточний';

  @override
  String get imageEditorLookPortrait => 'Портрет';

  @override
  String get imageEditorLookDramatic => 'Драматичний';

  @override
  String get imageEditorLookVintage => 'Вінтаж';

  @override
  String get imageEditorTuneAmbiance => 'Атмосфера';

  @override
  String get imageEditorTuneWarmth => 'Теплота';

  @override
  String get imageEditorTuneShadows => 'Тіні';

  @override
  String get imageEditorCropAspectDin => 'DIN';

  @override
  String get imageEditorAngle => 'Кут';

  @override
  String get imageEditorTextPlaceholder =>
      'ДВІЧІ ТОРКНІТЬСЯ, ЩОБ ЗМІНИТИ ТЕКСТ';

  @override
  String imageEditorPhotoLabel(int index) {
    return 'Фото $index';
  }

  @override
  String get cameraPauseRecordingTooltip => 'Призупинити запис';

  @override
  String get cameraResumeRecordingTooltip => 'Відновити запис';

  @override
  String get cameraSnapshotTooltip => 'Зробити фото під час запису';

  @override
  String get cameraPauseFailedMessage =>
      'Не вдалося призупинити або відновити запис';

  @override
  String get floatingPlayerTitle => 'Плаваючий відеоплеєр';

  @override
  String get floatingPlayerSubtitle =>
      'Якщо закрити плеєр під час відтворення відео, воно продовжиться в невеликому вікні, яке можна переміщувати.';

  @override
  String get keepScreenOnPlaybackTitle =>
      'Не вимикати екран під час відтворення';

  @override
  String get keepScreenOnImagesTitle => 'Не вимикати екран для зображень';

  @override
  String get keepScreenOnImagesIdleTitle =>
      'Зупинити, якщо стільки часу немає дотиків';

  @override
  String get keepScreenOnImagesIdleNeverSubtitle =>
      'Екран лишається увімкненим, поки відкрито зображення, тому блокування, яке чекає вимкнення екрана, не спрацює';

  @override
  String get floatingPlayerExpandTooltip => 'Розгорнути';

  @override
  String get floatingPlayerAudioOnly => 'Лише аудіо';

  @override
  String get masterLockTitle => 'Головне блокування';

  @override
  String get masterLockInactiveSubtitle =>
      'Вимагати пароль, PIN-код або графічний ключ для відкриття програми';

  @override
  String get masterLockChooseTitle => 'Виберіть, як блокувати програму';

  @override
  String get masterLockBackupTitle => 'Додайте резервний спосіб розблокування';

  @override
  String get masterLockBackupMessage =>
      'Біометричне розблокування потребує пароля, PIN-коду або графічного ключа як запасного варіанту. Налаштуйте один із них також.';

  @override
  String get masterCredentialPassword => 'Пароль';

  @override
  String get masterCredentialPattern => 'Графічний ключ';

  @override
  String get masterCredentialSet => 'Встановлено';

  @override
  String get masterCredentialNotSet => 'Не встановлено';

  @override
  String get duressMasterLockRequired =>
      'Перед налаштуванням розблокування під примусом необхідно увімкнути головне блокування у розділі безпеки.';

  @override
  String get skinTokenGroupSurface => 'Поверхні';

  @override
  String get skinTokenGroupContent => 'Текст та іконки';

  @override
  String get skinTokenGroupBorder => 'Межі';

  @override
  String get skinTokenGroupChrome => 'Верхня панель';

  @override
  String get skinTokenGroupAction => 'Кнопки';

  @override
  String get skinTokenGroupControl => 'Перемикачі та повзунки';

  @override
  String get skinTokenGroupChoice => 'Чіпи та сегменти';

  @override
  String get skinTokenGroupSelection => 'Вибрані елементи';

  @override
  String get skinTokenGroupOverlay => 'Меню, діалоги та панелі';

  @override
  String get skinTokenGroupFloating => 'Плаваючі елементи';

  @override
  String get skinTokenSurfacePage => 'Фон сторінки';

  @override
  String get skinTokenSurfaceCard => 'Картки та рядки';

  @override
  String get skinTokenSurfaceCardActive => 'Активна картка';

  @override
  String get skinTokenSurfaceTile => 'Плитки та мініатюри';

  @override
  String get skinTokenSurfaceField => 'Поля вводу';

  @override
  String get skinTokenContentPrimary => 'Основний текст';

  @override
  String get skinTokenContentSecondary => 'Вторинний текст';

  @override
  String get skinTokenContentIcon => 'Іконки';

  @override
  String get skinTokenBorderDivider => 'Розділювачі';

  @override
  String get skinTokenBorderOutline => 'Контури';

  @override
  String get skinTokenBorderFocus => 'Кільце фокусу';

  @override
  String get skinTokenChromeOnTopBar => 'Текст та іконки верхньої панелі';

  @override
  String get skinTokenActionPrimary => 'Заповнені кнопки';

  @override
  String get skinTokenActionOnPrimary => 'Підпис заповненої кнопки';

  @override
  String get skinTokenActionTonal => 'Підняті кнопки';

  @override
  String get skinTokenActionOnTonal => 'Підпис піднятої кнопки';

  @override
  String get skinTokenActionText => 'Текстові та контурні кнопки';

  @override
  String get skinTokenControlActive => 'Елемент увімкнено';

  @override
  String get skinTokenControlOnActive => 'Повзунок перемикача та галочка';

  @override
  String get skinTokenControlTrack => 'Доріжка елемента керування';

  @override
  String get skinTokenControlInactive => 'Елемент вимкнено';

  @override
  String get skinTokenChoiceBackground => 'Чіп';

  @override
  String get skinTokenChoiceSelected => 'Вибраний чіп';

  @override
  String get skinTokenChoiceOnSelected => 'Підпис вибраного чіпа';

  @override
  String get skinTokenChoiceBorder => 'Межа чіпа';

  @override
  String get skinTokenSelectionFill => 'Вибраний рядок';

  @override
  String get skinTokenSelectionOn => 'Текст та іконки вибраного рядка';

  @override
  String get skinTokenOverlayMenu => 'Меню';

  @override
  String get skinTokenOverlayOnMenu => 'Текст меню';

  @override
  String get skinTokenOverlayDialog => 'Діалоги';

  @override
  String get skinTokenOverlayOnDialog => 'Заголовок діалогу';

  @override
  String get skinTokenOverlaySheet => 'Нижні панелі';

  @override
  String get skinTokenOverlayOnSheet => 'Текст нижньої панелі';

  @override
  String get skinTokenOverlayScrim => 'Затемнення за діалогами';

  @override
  String get skinTokenFloatingFab => 'Кругла кнопка додавання';

  @override
  String get skinTokenFloatingOnFab => 'Іконка круглої кнопки додавання';

  @override
  String get skinTokenFloatingToast => 'Плашка сповіщення';

  @override
  String get skinTokenFloatingOnToast => 'Текст плашки сповіщення';

  @override
  String get skinTokenFloatingTooltip => 'Підказки';

  @override
  String get skinTokenFloatingOnTooltip => 'Текст підказки';

  @override
  String get skinTokenGroupAccent => 'Акцентні кольори';

  @override
  String get skinTokenGroupStatus => 'Стан та помилки';

  @override
  String get skinTokenSurfacePanel => 'Панелі';

  @override
  String get skinTokenChromeBar => 'Панелі та смуги вкладок';

  @override
  String get skinTokenAccentPrimary => 'Акцент';

  @override
  String get skinTokenAccentSecondary => 'Вторинний акцент';

  @override
  String get skinTokenAccentTertiary => 'Третинний акцент';

  @override
  String get skinTokenAccentTertiaryContainer => 'Заливка третинного акценту';

  @override
  String get skinTokenAccentOnTertiaryContainer =>
      'Текст заливки третинного акценту';

  @override
  String get skinTokenStatusDanger => 'Помилки та видалення';

  @override
  String get skinTokenStatusOnDanger => 'Текст на кольорі помилки';

  @override
  String get skinTokenStatusDangerContainer =>
      'Заливка повідомлення про помилку';

  @override
  String get skinTokenStatusOnDangerContainer =>
      'Текст повідомлення про помилку';

  @override
  String get skinTokenStatusInfo => 'Заливка інформаційного повідомлення';

  @override
  String get skinTokenStatusOnInfo => 'Текст інформаційного повідомлення';

  @override
  String get bookReaderOpenFailed => 'Не вдалося відкрити цю книгу';

  @override
  String get comicNoPages => 'У цьому коміксі не знайдено зображень';

  @override
  String get comicPageLoadFailed => 'Не вдалося завантажити цю сторінку';

  @override
  String get comicReadingDirectionRtl => 'Читання справа наліво';

  @override
  String get comicReadingDirectionLtr => 'Читання зліва направо';

  @override
  String get epubTextSize => 'Розмір тексту';

  @override
  String get epubThemeOriginal => 'Оригінал';

  @override
  String epubChapterFallbackTitle(int number) {
    return 'Розділ $number';
  }

  @override
  String get bookReaderSettingsTitle => 'Налаштування читача';

  @override
  String get bookReaderTextSection => 'Текст';

  @override
  String get bookReaderReadingModeTitle => 'Режим читання';

  @override
  String get bookReaderPageFlippingLabel => 'Перегортання сторінок';

  @override
  String get bookReaderColorModeLabel => 'Режим кольору';

  @override
  String get bookReaderTextDirectionLabel => 'Напрямок тексту';

  @override
  String get bookReaderTwoPageLandscapeLabel =>
      'Дві сторінки в альбомній орієнтації';

  @override
  String get bookReaderPageMarginsLabel => 'Поля сторінки';

  @override
  String get bookReaderFontFaceLabel => 'Шрифт';

  @override
  String get bookReaderFontPublisherDefault => 'За замовчуванням видавця';

  @override
  String get bookReaderFontSerif => 'З засічками';

  @override
  String get bookReaderFontSansSerif => 'Без засічок';

  @override
  String get bookReaderFontMonospace => 'Моноширинний';

  @override
  String get bookReaderFontWeightLabel => 'Товщина шрифту';

  @override
  String get bookReaderLineSpacingLabel => 'Міжрядковий інтервал';

  @override
  String get bookReaderTextAlignmentLabel => 'Вирівнювання тексту';

  @override
  String get bookReaderTextAlignLeft => 'Ліворуч';

  @override
  String get bookReaderTextAlignJustified => 'За шириною';

  @override
  String get bookReaderTextAlignCenter => 'По центру';

  @override
  String get bookReaderTextAlignRight => 'Праворуч';

  @override
  String get comicReaderModeSinglePage => 'Одна сторінка';

  @override
  String get comicReaderModeTwoPageSpread => 'Розворот на дві сторінки';

  @override
  String get vaultSyncBrowseAllButton => 'Переглянути всі елементи';

  @override
  String get vaultSyncExplorerTitle => 'Переглянути обидва сховища';

  @override
  String get vaultSyncExplorerEmptyTitle => 'Нічого показувати';

  @override
  String get vaultSyncExplorerEmptyMessage =>
      'У цій папці немає елементів, що відповідають фільтру.';

  @override
  String get vaultSyncExplorerLoadFailedTitle =>
      'Не вдалося прочитати цю папку';

  @override
  String get vaultSyncExplorerLoadFailedMessage =>
      'Не вдалося переглянути вміст одного з двох сховищ. Переконайтеся, що обидва розблоковано й підключено, і повторіть спробу.';

  @override
  String get vaultSyncFilterAll => 'Усі';

  @override
  String get vaultSyncFilterDifferences => 'Відмінності';

  @override
  String get vaultSyncFilterNewer => 'Новіша копія';

  @override
  String get vaultSyncFilterConflicts => 'Потребує перегляду';

  @override
  String get vaultSyncFilterDeletions => 'Видалення';

  @override
  String get vaultSyncFilterNoMatchesMessage =>
      'Жоден елемент не відповідає фільтру.';

  @override
  String get vaultSyncSortTooltip => 'Сортувати';

  @override
  String get vaultSyncSortPath => 'Шлях';

  @override
  String get vaultSyncSortSize => 'Найбільші першими';

  @override
  String get vaultSyncSortModified => 'Найновіші першими';

  @override
  String get vaultSyncSortStatus => 'Статус';

  @override
  String get vaultSyncStatusInSync => 'Синхронізовано';

  @override
  String get vaultSyncStatusFolder => 'Папка';

  @override
  String vaultSyncDeletionsQueuedLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count видалення',
      many: '$count видалень',
      few: '$count видалення',
      one: '$count видалення',
    );
    return '$_temp0';
  }

  @override
  String vaultSyncConfirmDeletionsMessage(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Назавжди видалити $count елемента? Це неможливо скасувати.',
      many: 'Назавжди видалити $count елементів? Це неможливо скасувати.',
      few: 'Назавжди видалити $count елементи? Це неможливо скасувати.',
      one: 'Назавжди видалити $count елемент? Це неможливо скасувати.',
    );
    return '$_temp0';
  }

  @override
  String get vaultSyncResultsStaleMessage =>
      'Після видалення результати можуть бути застарілими. Порівняйте знову, щоб оновити.';

  @override
  String vaultSyncSelectedCount(num count) {
    return 'Вибрано: $count';
  }

  @override
  String vaultSyncOpenCopyAction(String side) {
    return 'Відкрити копію в $side';
  }

  @override
  String get vaultSyncOpenFolderAction => 'Відкрити папку';

  @override
  String get vaultSyncShowInFolderAction => 'Показати в папці';

  @override
  String get vaultSyncDeleteFromBothAction => 'Видалити з обох сховищ';

  @override
  String vaultSyncDeleteBothSidesLabel(String left, String right) {
    return '$left і $right';
  }

  @override
  String vaultSyncDeleteConfirmMessage(String where) {
    return 'Назавжди видаляє ці елементи з $where, разом із вмістом папок. Це неможливо скасувати.';
  }

  @override
  String vaultSyncDeleteDoneMessage(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Видалено $count елемента',
      many: 'Видалено $count елементів',
      few: 'Видалено $count елементи',
      one: 'Видалено $count елемент',
    );
    return '$_temp0';
  }

  @override
  String vaultSyncDeletePartialMessage(int deleted, int failed) {
    return 'Видалено: $deleted, але не вдалося видалити: $failed';
  }

  @override
  String get vaultSyncCopyDoneMessage => 'Скопійовано';

  @override
  String get vaultSyncCopyFailedMessage =>
      'Деякі елементи не вдалося скопіювати. Подробиці дивіться у списку передавань.';

  @override
  String vaultSyncOpenFailedMessage(String name) {
    return 'Не вдалося відкрити $name';
  }

  @override
  String get vaultSyncDetailsNotOnThisSide => 'Немає в цьому сховищі';

  @override
  String get vaultSyncDetailsFolder => 'Папка';

  @override
  String vaultSyncStatusNewerIn(String storage) {
    return 'Новіше в $storage';
  }

  @override
  String vaultSyncBadgeOnlyIn(int count, String storage) {
    return '$count лише в $storage';
  }

  @override
  String vaultSyncBadgeNewerIn(int count, String storage) {
    return '$count новіших в $storage';
  }

  @override
  String vaultSyncFolderOnlyInDetail(String storage) {
    return 'Папка — лише в $storage';
  }

  @override
  String get vaultSyncDirectionOneWay => 'Одностороннє копіювання';

  @override
  String get vaultSyncDirectionOneWaySubtitle =>
      'Копіює нові й оновлені файли у вказаному напрямку; джерело не змінюється.';

  @override
  String get vaultSyncDirectionMirror => 'Дзеркальна синхронізація';

  @override
  String get vaultSyncDirectionMirrorSubtitle =>
      'Замінює ціль точною копією; елементи, що є лише в цілі, видаляються.';

  @override
  String vaultSyncActionCopyTo(String storage) {
    return 'Копіювати → $storage';
  }

  @override
  String vaultSyncCopyNowToAction(String storage) {
    return 'Скопіювати в $storage зараз';
  }

  @override
  String vaultSyncDeleteFromAction(String storage) {
    return 'Видалити з $storage';
  }

  @override
  String vaultSyncPlanDeleteFrom(String storage) {
    return 'Видалити з $storage під час синхронізації';
  }

  @override
  String vaultSyncFilterOnlyIn(String storage) {
    return 'Лише в $storage';
  }

  @override
  String get vaultSyncChooseFirstStorage => 'Виберіть перше сховище';

  @override
  String get vaultSyncChooseSecondStorage => 'Виберіть друге сховище';

  @override
  String get vaultSyncChangeButton => 'Змінити';

  @override
  String get vaultSyncChooseButton => 'Вибрати';

  @override
  String get vaultSyncChooseStorageTitle => 'Виберіть сховище';

  @override
  String get vaultSyncChooseStorageHint =>
      'Спершу виберіть сховище, а потім папку в ньому для порівняння.';

  @override
  String get vaultSyncCurrentStorageBadge => 'Поточне';

  @override
  String vaultSyncPickFolderTitle(String storage) {
    return 'Папка в $storage';
  }

  @override
  String get vaultSyncDirectionSectionTitle => 'Напрямок';

  @override
  String get vaultSyncDirectionMirrorWarning => 'Видаляє файли';

  @override
  String get vaultSyncDirectionSourceLabel => 'Джерело';

  @override
  String get vaultSyncDirectionTargetLabel => 'Ціль';

  @override
  String get vaultSyncDirectionSwapButton => 'Поміняти місцями';

  @override
  String get vaultSyncDirectionRecommendedLabel => 'Рекомендовано';

  @override
  String get categoriesSectionTitle => 'Категорії';

  @override
  String get categoryShortcutsTitle => 'Ярлики категорій';

  @override
  String get categoryShortcutsEnable => 'Показувати ярлики категорій';

  @override
  String get categoryShortcutsEnableSubtitle =>
      'Зображення, відео, аудіо та документи з усіх ваших сховищ у бічному меню';

  @override
  String get categoryShortcutsRestore => 'Відновити типові ярлики';

  @override
  String get categorySourceAll => 'Усі сховища';

  @override
  String get categorySourceTooltip => 'Вибрати джерело';

  @override
  String get categoryFolderStructure => 'Показувати вихідну структуру папок';

  @override
  String categoryScanning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Сканування… перевірено $count папки',
      many: 'Сканування… перевірено $count папок',
      few: 'Сканування… перевірено $count папки',
      one: 'Сканування… перевірено $count папку',
    );
    return '$_temp0';
  }

  @override
  String get categoryEmpty => 'У цій категорії нічого не знайдено';

  @override
  String get categoryNoVaultsUnlocked => 'Жоден сейф не розблоковано';

  @override
  String get categoryScanLimitReached =>
      'Результати можуть бути неповними — сканування досягло ліміту.';

  @override
  String get categoryShareOneSource =>
      'Щоб поділитися файлами, вибирайте їх лише з одного сховища за раз.';

  @override
  String categoryClipboardReady(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count файлу готово до вставлення',
      many: '$count файлів готові до вставлення',
      few: '$count файли готові до вставлення',
      one: '$count файл готовий до вставлення',
    );
    return '$_temp0 — відкрийте папку, щоб вставити';
  }

  @override
  String get categoryIndexInVaultsTitle =>
      'Зберігати індекс категорій у сейфах';

  @override
  String get categoryIndexInVaultsSubtitle =>
      'Зберігається зашифрованим у папці конфігурації кожного сховища, коли ви відкриваєте категорію, тож файли з\'являються миттєво наступного разу. На телефоні нічого не зберігається.';

  @override
  String get categoryIndexClear => 'Очистити індекси категорій';

  @override
  String get categoryIndexClearSubtitle =>
      'Видаляє індекс із кожного розблокованого сейфа';

  @override
  String get categoryIndexCleared => 'Індекси категорій очищено';

  @override
  String get lockFlushRefusedTitle => 'Не вдалося записати на пристрій';

  @override
  String lockFlushRefusedMessage(String name) {
    return 'Контейнер $name не заблоковано, бо пристрій не прийняв останні зміни. Вони й досі очікують у застосунку. Перевірте з’єднання й повторіть спробу або заблокуйте все одно та відкиньте зміни.';
  }

  @override
  String get lockAnywayButton => 'Усе одно заблокувати';

  @override
  String vaultListingHiddenEntryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# запису не показано',
      many: '# записів не показано',
      few: '# записи не показано',
      one: '# запис не показано',
      zero: 'Немає прихованих записів',
    );
    return '$_temp0';
  }

  @override
  String get vaultListingDetails => 'Деталі';

  @override
  String get vaultListingSymbolicLinksTitle => 'Ярлики';

  @override
  String get vaultListingSymbolicLinksNote =>
      'Ярлики відкривають свої цілі після дотику. Відносні цілі залишаються в межах цього сховища; абсолютні чи пошкоджені відкрити не можна.';

  @override
  String get vaultListingHiddenEntriesTitle => 'Записи, які не показано';

  @override
  String get vaultListingHiddenEntriesBody =>
      'Ці записи є у сховищі, але їх не вдалося показати у списку. Найчастіше це стається, коли застосунок синхронізації створює конфліктні копії (наприклад, \"name (1)\") або передавання ще не завершилося. Конфліктні копії можна вирішити за допомогою Cryptomator на комп’ютері. Тут нічого не змінено й не видалено.';

  @override
  String get vaultListingTargetUnreadable => '(не вдалося прочитати ціль)';

  @override
  String get vaultListingLinkTargetCopied => 'Ціль посилання скопійовано';

  @override
  String get galleryFilterTooltip => 'Фільтр';

  @override
  String get galleryFilterMenuOpen => 'Фільтр…';

  @override
  String get galleryFilterClearAll => 'Скинути фільтри';

  @override
  String get galleryFilterClear => 'Скинути';

  @override
  String get galleryFilterMatchAny => 'Будь-який';

  @override
  String get galleryFilterMatchAll => 'Усі';

  @override
  String get galleryFoldersMenu => 'Папки галереї';

  @override
  String get galleryFoldersHint =>
      'Виберіть, які папки сканує галерея (разом із підпапками). Якщо нічого не вибрано, сканується все сховище.';

  @override
  String galleryFilterShownOfTotal(int shown, int total) {
    return 'Показано $shown із $total';
  }

  @override
  String galleryFilterTotal(int count) {
    return 'Усього: $count';
  }

  @override
  String galleryFilterIndexing(int done, int total) {
    return 'Читання відомостей про фото: $done із $total. Теги, місця й камери з’являються поступово.';
  }

  @override
  String get galleryFilterSearchHint => 'Шукати теги, місця, камери, теки…';

  @override
  String get galleryFilterTapHint =>
      'Торкніться, щоб показати лише це; утримуйте, щоб приховати.';

  @override
  String get galleryFilterGroupBy => 'Групувати за';

  @override
  String galleryFilterShowAll(int count) {
    return 'Усі ($count)';
  }

  @override
  String get galleryFilterShowFewer => 'Менше';

  @override
  String get galleryGroupNone => 'Немає';

  @override
  String get galleryGroupDay => 'День';

  @override
  String get galleryGroupMonth => 'Місяць';

  @override
  String get galleryGroupYear => 'Рік';

  @override
  String get galleryGroupFolder => 'Тека';

  @override
  String get galleryGroupType => 'Тип';

  @override
  String get galleryGroupPlace => 'Місце';

  @override
  String get galleryGroupCamera => 'Камера';

  @override
  String get galleryFilterSectionType => 'Тип';

  @override
  String get galleryFilterSectionTags => 'Теги';

  @override
  String get galleryFilterSectionPlaces => 'Місця';

  @override
  String get galleryFilterSectionCameras => 'Камери';

  @override
  String get galleryFilterSectionRating => 'Оцінка';

  @override
  String get galleryFilterSectionSize => 'Розмір файлу';

  @override
  String get galleryFilterSectionFolders => 'Теки';

  @override
  String get galleryFilterSectionMissing => 'Відсутнє';

  @override
  String get galleryTypePhotos => 'Фото';

  @override
  String get galleryTypeVideos => 'Відео';

  @override
  String get galleryTypeAnimated => 'Анімовані';

  @override
  String get galleryOrientationLandscape => 'Альбомна';

  @override
  String get galleryOrientationPortrait => 'Портретна';

  @override
  String get galleryOrientationSquare => 'Квадратна';

  @override
  String get gallerySizeSmall => 'Менше ніж 1 МБ';

  @override
  String get gallerySizeMedium => '1 – 10 МБ';

  @override
  String get gallerySizeLarge => 'Понад 10 МБ';

  @override
  String get galleryMissingLocation => 'Без місця';

  @override
  String get galleryMissingTags => 'Без тегів';

  @override
  String get galleryMissingCamera => 'Без даних про камеру';

  @override
  String get galleryMissingDateTaken => 'Без дати зйомки';

  @override
  String galleryPlaceHintCity(int km) {
    return 'Найближче місто в межах $km км';
  }

  @override
  String galleryPlaceHintCoordinates(int km) {
    return 'Немає міст у межах $km км: згруповано за координатами';
  }

  @override
  String get cryptomatorBackupKeyFilesTitle =>
      'Резервне копіювання файлів ключів під час розблокування';

  @override
  String get cryptomatorBackupKeyFilesSubtitle =>
      'Зберігає копію masterkey.cryptomator і vault.cryptomator поруч з оригіналами, як Cryptomator на комп’ютері. Діє з наступного розблокування. Сеанси лише для читання нічого не записують.';

  @override
  String get cryptomatorUpgradeTitle => 'Оновити формат сховища';

  @override
  String get cryptomatorUpgradeSubtitle =>
      'Це сховище використовує старіший формат 7.';

  @override
  String get cryptomatorUpgradeLockFirst =>
      'Заблокуйте сховище, щоб оновити його';

  @override
  String get cryptomatorUpgradeWarning =>
      'Оновлення змінює формат цього сховища на 8. Це не можна скасувати, і версії Cryptomator, старіші за 1.6, більше не зможуть відкрити це сховище.\n\nКопія поточного файлу ключа зберігається як masterkey.cryptomator.<id>.bkup. Якщо інший застосунок синхронізує це сховище, спершу дочекайтеся завершення синхронізації.';

  @override
  String get cryptomatorUpgradeConfirm => 'Я розумію, що це не можна скасувати';

  @override
  String get cryptomatorUpgradeAction => 'Оновити';

  @override
  String get cryptomatorUpgradedMessage => 'Сховище оновлено до формату 8';

  @override
  String get cryptomatorUpgradeUnlockedError => 'Спершу заблокуйте сховище';

  @override
  String get cryptomatorConfigMissingWarning =>
      'vault.cryptomator відсутній. Якщо інший застосунок синхронізує це сховище, дочекайтеся завершення й повторіть спробу. Не оновлюйте формат.';

  @override
  String get cryptomatorUpgradeFailedMessage => 'Не вдалося оновити сховище';

  @override
  String get newSymbolicLinkTitle => 'Нове символічне посилання';

  @override
  String get symbolicLinkNameHint => 'Назва посилання';

  @override
  String get symbolicLinkTargetHint => 'Вказує на';

  @override
  String get symbolicLinkTargetHelper =>
      'Зберігається як є. Відносні цілі розв\'язуються в межах цього сховища під час відкриття; абсолютні не відстежуються.';

  @override
  String get symbolicLinkTargetTooLong =>
      'Ціль задовга (максимум 32 767 байтів)';

  @override
  String get symbolicLinkTargetInvalid =>
      'Ціль не може містити нульовий символ';

  @override
  String get symbolicLinkNameTaken =>
      'Файл, папка або посилання з такою назвою вже існує';

  @override
  String get deleteSymbolicLinkTitle => 'Видалити символічне посилання?';

  @override
  String deleteSymbolicLinkMessage(String name) {
    return 'Видалити посилання «$name»? Видаляється лише посилання, а не те, на що воно вказує.';
  }

  @override
  String get symbolicLinkRenameTitle => 'Перейменувати символічне посилання';

  @override
  String get symbolicLinkBrowseTarget => 'Переглянути сховище';

  @override
  String get symbolicLinkSelectTargetTitle => 'Вибрати ціль ярлика';

  @override
  String get symbolicLinkSelectThisFolder => 'Вибрати цю папку';

  @override
  String get symbolicLinkPickerLoadError => 'Не вдалося завантажити цю папку';

  @override
  String get shortcutBadge => 'Ярлик';

  @override
  String get emptyFolder => 'Ця папка порожня';

  @override
  String get symbolicLinkTargetHelperRelative =>
      'Використовуйте відносний шлях усередині цього контейнера. Ціль може бути відсутньою; перейменування чи видалення посилання її не змінює.';

  @override
  String get symbolicLinkTargetOutsideVault =>
      'Ціль має бути відносним шляхом у межах цього контейнера.';

  @override
  String get symbolicLinkPickerUnresolvable =>
      'Звідси не вдається створити відносну ціль. Введіть ціль вручну.';

  @override
  String get editMetadataAction => 'Редагувати метадані';

  @override
  String get editTagsAction => 'Редагувати теги';

  @override
  String get editDateTimeAction => 'Редагувати дату й час';

  @override
  String get removeMetadataAction => 'Видалити метадані';

  @override
  String get metadataFormatsNote =>
      'Теги, дати й видалення записуються в зображення JPEG, PNG і WebP, а дати — також у HEIC. Інші файли отримують лише нову дату зміни.';

  @override
  String get metadataReadOnlyMessage => 'Це сховище лише для читання';

  @override
  String get tagsAddHint => 'Додайте теги, розділені комами';

  @override
  String get tagsNoneYet => 'Тегів ще немає';

  @override
  String get dateModeSet => 'Встановити';

  @override
  String get dateModeShift => 'Зсунути';

  @override
  String get dateModeFromModified => 'З дати змінення';

  @override
  String get dateModeFromName => 'З імені файлу';

  @override
  String get dateShiftLater => 'Пізніше';

  @override
  String get dateShiftEarlier => 'Раніше';

  @override
  String get dateDaysLabel => 'Дні';

  @override
  String get dateHoursLabel => 'Години';

  @override
  String get dateMinutesLabel => 'Хвилини';

  @override
  String get dateAlsoSetModified => 'Також встановити дату змінення файлу';

  @override
  String dateFromNameMatches(int matched, int total) {
    return '$matched із $total імен файлів містять дату';
  }

  @override
  String get stripExifLabel => 'Exif (камера, дата, місце)';

  @override
  String get stripXmpLabel => 'XMP (теги, оцінка, дані редагування)';

  @override
  String get stripIptcLabel => 'IPTC / Photoshop (підписи, авторство)';

  @override
  String get stripCommentsLabel => 'Коментарі';

  @override
  String get stripIccLabel => 'Профіль кольору (може змінити кольори)';

  @override
  String get stripKeepOrientationLabel => 'Зберегти орієнтацію';

  @override
  String get stripKeepOrientationDesc =>
      'Без цього фото, зняті боком, можуть відображатися повернутими';

  @override
  String get stripWarning => 'Це перезаписує файли й не може бути скасоване.';

  @override
  String metadataProgress(int done, int total) {
    return 'Оновлення $done з $total';
  }

  @override
  String metadataResultUpdated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Оновлено файлів: $count',
      one: 'Оновлено 1 файл',
    );
    return '$_temp0';
  }

  @override
  String get metadataResultUnchanged => 'Нічого змінювати';

  @override
  String metadataResultSkipped(int count) {
    return 'Пропущено: $count (не підтримується)';
  }

  @override
  String metadataResultFailed(int count) {
    return 'Не вдалося: $count';
  }

  @override
  String get showNoMediaFoldersLabel => 'Показувати папки .nomedia';

  @override
  String get showNoMediaFoldersDesc =>
      'Включати папки з позначкою .nomedia, які застосунки галереї зазвичай пропускають';

  @override
  String get motionPhotoCopyNote =>
      'Відредагована копія — це нерухоме зображення. Оригінальний файл, його метадані EXIF і вбудоване відео не змінюються.';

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
      'Видаляє збережені відомості про фото. Індекс відновлюється під час перегляду.';

  @override
  String get galleryMetadataIndexClearedMessage =>
      'Gallery metadata index cleared.';

  @override
  String get musicIndexClearAction => 'Clear saved music index';

  @override
  String get musicIndexClearConfirmTitle => 'Clear saved music index?';

  @override
  String get musicIndexClearConfirmMessage =>
      'Видаляє збережені відомості про треки. Музичний режим відновить індекс під час наступного відкриття.';

  @override
  String get musicIndexClearedMessage => 'Music index cleared.';

  @override
  String get clearSavedIndexButton => 'Clear index';

  @override
  String get appIndexClearedUnlockMessage =>
      'Копію у сховищі застосунку очищено. Відкрийте сховище з доступом на запис, щоб очистити копію індексу всередині нього.';

  @override
  String get savedIndexClearFailedMessage =>
      'Could not clear all saved index data.';

  @override
  String get libraryStorageReadOnly =>
      'Vault is read-only; the music index is not saved.';

  @override
  String get clearLocalStorageThumbnailCacheMessage =>
      'Видаляє кешовані мініатюри локального сховища. Вони створюються знову під час перегляду медіа.';

  @override
  String vcToolsDetectedFormat(String format) {
    return 'Виявлено: $format';
  }

  @override
  String get vcToolsUnencryptedDetected =>
      'Схоже, файл не зашифровано; для цього інструмента потрібен зашифрований контейнер';

  @override
  String get vcToolsAssumingVeraCrypt =>
      'Формат не визначено автоматично; припускаємо VeraCrypt';

  @override
  String get vcToolsManualFormat => 'Установити вручну';

  @override
  String get vcToolsExpandInsufficientSpaceForSize =>
      'На пристрої недостатньо вільного місця для такого розміру.';

  @override
  String vcToolsNewSizePreview(String size) {
    return 'Новий розмір: $size';
  }

  @override
  String vcToolsNewSizePreviewWithAdded(String size, String added) {
    return 'Новий розмір: $size (+$added)';
  }

  @override
  String get vcToolsFileSize => 'Розмір файла';

  @override
  String get vcToolsCurrentSize => 'Поточний розмір';

  @override
  String vcToolsFreeOnDevice(String size) {
    return 'Вільне місце на пристрої: $size';
  }

  @override
  String get vcToolsSetExactTotalInstead =>
      'Натомість указати точний загальний розмір';

  @override
  String get vcToolsBitLockerDiskImageSizeHint =>
      'Для образу диска (VHD/VHDX) введіть новий загальний розмір віртуального диска, а не розмір файла.';

  @override
  String get vcToolsNewTotalSize => 'Новий загальний розмір';

  @override
  String get vcToolsAddSize => 'Додати';

  @override
  String vcToolsQuickAddGiB(String amount) {
    return '+$amount GiB';
  }

  @override
  String get vcToolsDoubleSize => 'Подвоїти';

  @override
  String get vcToolsSizeMustExceedCurrent =>
      'Новий розмір має бути більшим за поточний.';

  @override
  String get vcToolsInsufficientFreeSpace =>
      'На пристрої недостатньо вільного місця.';

  @override
  String get vcToolsContainerSectionHeader => 'Контейнер';

  @override
  String get vcToolsCredentialsSectionHeader => 'Облікові дані';

  @override
  String get vcToolsVolumeOptionsSectionHeader => 'Параметри тому';

  @override
  String get vcToolsDetectingFormat => 'Визначення…';

  @override
  String get indexesAndThumbnailsTitle => 'Індекси й мініатюри';

  @override
  String get resetFileManagerSettingsTitle =>
      'Скинути налаштування файлового менеджера?';

  @override
  String get resetFileManagerSettingsMessage =>
      'Скидає всі параметри на цьому екрані до типових, зокрема вкладки, вигляд, панель інструментів, сітку, мініатюри, переглядач і тему. Файли, закладки й налаштування окремих папок не змінюються.';

  @override
  String get dropImportOverlayLabel => 'Відпустіть, щоб імпортувати в цю папку';

  @override
  String dropImportSkippedItems(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count перетягнутих елементів не можна імпортувати',
      many: '$count перетягнутих елементів не можна імпортувати',
      few: '$count перетягнуті елементи не можна імпортувати',
      one: '$count перетягнутий елемент не можна імпортувати',
    );
    return '$_temp0';
  }

  @override
  String get dropVaultOverlayLabel =>
      'Відпустіть контейнер або папку сховища, щоб додати';

  @override
  String get dropVaultUnsupported =>
      'Перетягніть файли контейнерів або лише одну папку сховища.';

  @override
  String get pathFieldHint => 'Введіть шлях';

  @override
  String get editPathTooltip => 'Редагувати шлях';

  @override
  String get goToPathTooltip => 'Перейти';

  @override
  String get pathOutsideStorage => 'Цей шлях поза цим сховищем';

  @override
  String pathNotFound(String path) {
    return 'Шлях не знайдено: $path';
  }

  @override
  String get browserTabOpenInNewWindow => 'Відкрити в новому вікні';

  @override
  String get storageLocationLabel => 'Місце зберігання';

  @override
  String get storageLocationPicked => 'Вибрати місце';

  @override
  String get storageLocationAppStorage => 'Пам\'ять застосунку';

  @override
  String get appStorageCreateNote =>
      'Зберігається в приватному сховищі застосунку, доступному лише йому. Видалення застосунку чи очищення його даних видаляє його, тому робіть резервні копії важливого.';

  @override
  String get vaultNameLabel => 'Назва сховища';

  @override
  String get vaultNameRequired => 'Потрібна назва сховища';

  @override
  String get moveToAppStorageTile => 'Перемістити в пам\'ять застосунку';

  @override
  String get moveToAppStorageSubtitle =>
      'Зберігайте це сховище в приватній пам\'яті застосунку';

  @override
  String get moveOutOfAppStorageTile => 'Перемістити з пам\'яті застосунку';

  @override
  String get moveOutOfAppStorageSubtitle =>
      'Збережіть це сховище в обраному місці';

  @override
  String get relocateSaveChangesFirst =>
      'Збережіть або скасуйте зміни, перш ніж переміщувати сховище.';

  @override
  String get relocateToAppStorageTitle => 'Перемістити в пам\'ять застосунку?';

  @override
  String get relocateToAppStorageBody =>
      'Сховище копіюється в приватне сховище застосунку й спершу перевіряється побайтово. Збережений пароль і налаштування переносяться разом із ним.';

  @override
  String get relocateFromAppStorageTitle =>
      'Перемістити з пам\'яті застосунку?';

  @override
  String get relocateFromAppStorageBody =>
      'Ви самі вибираєте, де зберегти сховище. Його копіюють туди й спершу перевіряють побайтово. Збережений пароль і налаштування переносяться разом із ним.';

  @override
  String get appStorageRiskNote =>
      'Сховища у пам\'яті застосунку видаляються, якщо видалити застосунок, очистити його дані або запустити екстрене стирання. Робіть резервні копії важливого.';

  @override
  String get relocateDeleteOriginal =>
      'Видалити оригінал після перевірки копії';

  @override
  String get relocatePhaseCopying => 'Копіювання та перевірка сховища…';

  @override
  String get relocatePhaseSwitching => 'Перехід на нове місце…';

  @override
  String get relocatePhaseFinishing => 'Завершення…';

  @override
  String get relocatedToAppStorage =>
      'Сховище переміщено в пам\'ять застосунку.';

  @override
  String get relocatedFromAppStorage =>
      'Сховище переміщено з пам\'яті застосунку.';

  @override
  String get relocateNoteBiometricsDropped =>
      'Біометричне розблокування не вдалося перенести. Розблокуйте паролем і налаштуйте біометрію заново.';

  @override
  String get relocateNoteAutomationReset =>
      'Доступ автоматизації для цього сховища скинуто. Увімкніть його знову в налаштуваннях автоматизації сховища.';

  @override
  String get relocateNoteOriginalLeftBehind =>
      'Не вдалося видалити оригінал, він досі на старому місці. Ви можете видалити його самостійно.';

  @override
  String get relocateErrorUnlocked =>
      'Заблокуйте сховище, перш ніж переміщувати його.';

  @override
  String get relocateErrorUnsupported =>
      'Цей тип сховища не можна перемістити.';

  @override
  String get relocateErrorSplit =>
      'Розділені контейнери не можна переміщувати. Спершу об\'єднайте частини.';

  @override
  String get relocateErrorNotVaultFolder =>
      'У цій папці немає файлу конфігурації сховища.';

  @override
  String get relocateErrorVerifyFailed =>
      'Копія не збіглася з оригіналом і була відхилена. Нічого не змінено.';

  @override
  String get relocateErrorSwitchFailed =>
      'Копію створено, але застосунок не зміг на неї перейти, тому її видалено. Нічого не змінено.';

  @override
  String relocateErrorGeneric(String details) {
    return 'Не вдалося перемістити сховище. $details';
  }

  @override
  String get deleteAppStorageVaultTitle => 'Видалити це сховище?';

  @override
  String deleteAppStorageVaultBody(String name) {
    return '«$name» зберігається всередині застосунку, тому його вилучення призведе до остаточного видалення. Іншої копії немає, якщо ви не робили резервну.';
  }

  @override
  String get deleteAppStorageVaultMoveOut => 'Перемістити назовні';

  @override
  String get deleteAppStorageVaultFailed => 'Не вдалося видалити сховище.';

  @override
  String get dateModeToModified => 'Дата змінення з дати знімання';

  @override
  String get dateToModifiedNote =>
      'Встановлює дату зміни кожного файлу відповідно до дати зйомки. Файли без дати зйомки пропускаються. Самі файли не змінюються.';

  @override
  String get dashboardColumnFree => 'Вільне місце';

  @override
  String get dashboardColumnUsage => 'Використання';

  @override
  String get newTabBehaviorLabel => 'Під час відкриття нової вкладки';

  @override
  String get newTabBehaviorDuplicate => 'Дублювати поточну вкладку';

  @override
  String get newTabBehaviorDuplicateDesc =>
      'Відкриває копію активної вкладки в тому самому місці.';

  @override
  String get newTabBehaviorPrompt => 'Запитувати, де відкрити';

  @override
  String get newTabBehaviorPromptDesc =>
      'Показує список доступних місць на вибір.';

  @override
  String get newTabBehaviorSpecificStorage => 'Відкривати певне місце';

  @override
  String get newTabBehaviorSpecificStorageDesc =>
      'Завжди відкриває вибране нижче місце. Якщо його не вдається відкрити, програма запитає вас.';

  @override
  String get newTabStorageLabel => 'Місце для нових вкладок';

  @override
  String get newTabStorageUnavailable => 'Місце недоступне';

  @override
  String get containerOpenedReadOnlyNoWriteAccess =>
      'Відкрито лише для читання, оскільки Android надав для цього файлу тільки доступ на читання.';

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
      'Деякі диски є в списку, але їх не можна відкрити. Для прямого читання диска потрібні root або група «disk» у Linux чи права адміністратора у Windows.';

  @override
  String get driveInUseLabel => 'Mounted by the system';

  @override
  String get driveSystemLabel => 'System drive';

  @override
  String fileOpWinPercentComplete(int percent) {
    return 'Виконано $percent%';
  }

  @override
  String fileOpWinFromTo(
    String verb,
    String items,
    String source,
    String destination,
  ) {
    return '$verb: $items ($source → $destination)';
  }

  @override
  String fileOpWinFrom(String verb, String items, String source) {
    return '$verb: $items ($source)';
  }

  @override
  String fileOpWinTo(String verb, String items, String destination) {
    return '$verb: $items → $destination';
  }

  @override
  String fileOpWinSpeed(String speed) {
    return 'Швидкість: $speed/с';
  }

  @override
  String fileOpWinTimeRemaining(String time) {
    return 'Залишилося часу: $time';
  }

  @override
  String fileOpWinItemsRemaining(int count, String size) {
    return 'Залишилося елементів: $count ($size)';
  }

  @override
  String fileOpWinItemsRemainingNoSize(int count) {
    return 'Залишилося елементів: $count';
  }

  @override
  String get drawerArrangeTitle => 'Упорядкувати бічне меню';

  @override
  String get drawerArrangeRestore => 'Відновити типовий порядок';

  @override
  String get drawerArrangeSettingsSubtitle =>
      'Виберіть порядок сховищ, закладок, місць зберігання та категорій';

  @override
  String get backgroundRecordingVideoLabel => 'Триває запис відео';

  @override
  String get backgroundRecordingAudioLabel => 'Триває запис аудіо';

  @override
  String get backgroundRecordingMinimizeTooltip =>
      'Продовжити запис у фоновому режимі';

  @override
  String get backgroundRecordingReturnLabel => 'Повернутися до запису';

  @override
  String get backgroundRecordingBusyMessage =>
      'Запис уже триває. Зупиніть його, перш ніж почати новий.';

  @override
  String get homeTitle => 'Home';

  @override
  String get homeArrangeTitle => 'Налаштувати головну';

  @override
  String get homeArrangeSettingsSubtitle =>
      'Показувати, приховувати та змінювати порядок розділів головної сторінки';

  @override
  String get homeArrangeRestore => 'Відновити типові налаштування';

  @override
  String get homeAllSectionsHiddenTitle =>
      'На головній сторінці нічого не відображається';

  @override
  String get homeAllSectionsHiddenMessage =>
      'Усі розділи приховані. Налаштуйте головну тут або довгим натисканням на «Головна» в бічному меню.';

  @override
  String get homeBookmarksEmptyMessage => 'Закладок ще немає';

  @override
  String get pdfViewerSecureSandboxFailed =>
      'Не вдалося завантажити PDF у безпечному пісочному середовищі. Документ неможливо відобразити.';

  @override
  String get pdfViewerRendererCrashed =>
      'Засіб відображення PDF несподівано зупинився під час обробки цього документа. Документ закрито, щоб захистити ваше сховище.';

  @override
  String get quickCaptureSaveTargetTitle => 'Куди зберегти це?';

  @override
  String get quickCaptureSaveTargetVaultTitle => 'Сховище';

  @override
  String get quickCaptureSaveTargetVaultSubtitle =>
      'Розблокуйте сховище й збережіть у ньому.';

  @override
  String get quickCaptureSaveTargetAppStorageTitle => 'Пам\'ять застосунку';

  @override
  String get quickCaptureSaveTargetAppStorageSubtitle =>
      'Розблокування не потрібне. Залишається зашифрованим у застосунку, доки ви не перенесете його до сховища.';

  @override
  String get quickCaptureSaveTargetDeviceTitle => 'Папка на пристрої';

  @override
  String quickCaptureSaveTargetDeviceSubtitle(String folder) {
    return 'Зберігається як звичайний незашифрований файл у $folder. Його можуть побачити інші застосунки та будь-хто, хто тримає телефон.';
  }

  @override
  String get quickCaptureSaveTargetDeviceUnusable =>
      'Вибрану папку більше не можна використовувати. Виберіть її знову в налаштуваннях швидкого захоплення.';

  @override
  String get quickCaptureSavedToAppStorageToast =>
      'Збережено в пам\'яті застосунку. Перенесіть до сховища, коли матимете час.';

  @override
  String quickCaptureSavedToDeviceToast(String folder) {
    return 'Збережено в $folder';
  }

  @override
  String get quickCaptureSaveWithoutUnlockSection =>
      'Зберігати без розблокування';

  @override
  String get quickCaptureInboxToggleTitle => 'Пропонувати пам\'ять застосунку';

  @override
  String get quickCaptureInboxToggleSubtitle =>
      'Зберігає захоплення зашифрованими в застосунку, доки ви не матимете часу перенести їх до сховища.';

  @override
  String get quickCaptureDeviceToggleTitle => 'Пропонувати папку на пристрої';

  @override
  String get quickCaptureDeviceToggleSubtitle =>
      'Зберігає незашифровані файли, які можуть бачити інші застосунки. Лише для захоплень, які можна залишити без захисту.';

  @override
  String get quickCaptureDeviceFolderNotChosen => 'Папку не вибрано';

  @override
  String get quickCaptureDeviceFolderUnusable =>
      'Недоступно. Виберіть папку знову.';

  @override
  String get quickCaptureInboxEntryTitle => 'Захоплення в очікуванні';

  @override
  String get quickCaptureInboxEntryEmpty => 'Нічого не очікує';

  @override
  String quickCaptureInboxEntryCount(int count) {
    return 'Очікують перенесення до сховища: $count';
  }

  @override
  String get captureInboxIntro =>
      'Їх збережено без розблокування сховища. Вони залишаються зашифрованими в застосунку, доки ви не перенесете їх до сховища.';

  @override
  String get captureInboxEmpty => 'Немає захоплень в очікуванні.';

  @override
  String get captureInboxMoveAll => 'Перенести все до сховища';

  @override
  String get captureInboxMoveOne => 'Перенести до сховища';

  @override
  String get captureInboxPhoto => 'Фото';

  @override
  String get captureInboxUnreadableTitle => 'Не вдається відкрити';

  @override
  String get captureInboxUnreadableHint =>
      'Його ключ втрачено, тому його можна лише видалити.';

  @override
  String get captureInboxDeleteTitle => 'Видалити це захоплення?';

  @override
  String get captureInboxDeleteBody =>
      'Воно буде стерте назавжди. Це неможливо скасувати.';

  @override
  String captureInboxMovedToast(String vault) {
    return 'Перенесено до $vault';
  }

  @override
  String get captureInboxMoveFailed =>
      'Не вдалося перенести всі захоплення. Решта досі тут.';

  @override
  String get animatedThumbnailsLabel => 'Анімовані мініатюри';

  @override
  String get animatedThumbnailsOffOption => 'Вимкнено';

  @override
  String get animatedThumbnailsGifsOption => 'GIF';

  @override
  String get animatedThumbnailsGifsAndVideosOption => 'GIF і відео';

  @override
  String get quickCaptureDefaultTargetTitle => 'Під час збереження';

  @override
  String get quickCaptureDefaultTargetAskTitle => 'Запитувати щоразу';

  @override
  String get quickCaptureDefaultTargetLastTitle => 'Як минулого разу';

  @override
  String get quickCaptureDefaultTargetHint =>
      'Утримуйте кнопку ✓, щоб вибрати інше місце лише для одного захоплення.';

  @override
  String get quickCaptureStashToggleTitle =>
      'Зберігати в пам\'яті застосунку одразу після кожного знімка';

  @override
  String get quickCaptureStashToggleSubtitle =>
      'Без перегляду й запитань: кожне фото чи завершене відео одразу шифрується й зберігається в пам\'яті застосунку, тож можна знімати далі. Потрібна увімкнена пам\'ять застосунку.';

  @override
  String get quickCaptureStashSavedToast => 'Збережено в пам\'яті застосунку';

  @override
  String get actionVerifyHash => 'Перевірити хеш';

  @override
  String get actionAnalyzeDirectory => 'Аналізувати папку';

  @override
  String get fileOpDiskFullKept =>
      'Диск заповнено — уже скопійовані файли збережено. Звільніть місце, а потім продовжте.';

  @override
  String get fileOpDestinationFailing =>
      'Призначення постійно відхиляє запис, тому передавання зупинено. Уже скопійовані файли збережено.';

  @override
  String fileOpUnfinishedName(String name) {
    return '$name — не завершено';
  }

  @override
  String fileOpFilesDoneOfTotal(int done, int total) {
    return 'Виконано файлів: $done з $total';
  }

  @override
  String get transferStopLock => 'Призупинено під час блокування сховища';

  @override
  String get transferStopProcessEnded =>
      'Перервано під час закриття застосунку';

  @override
  String get transferResumeButton => 'Продовжити';

  @override
  String get transferRetryFailedButton => 'Повторити невдалі файли';

  @override
  String transferUnlockToResume(String name) {
    return 'Розблокуйте $name, щоб продовжити';
  }

  @override
  String transferNamesHidden(String name) {
    return 'Імена файлів приховано, доки $name не розблоковано';
  }

  @override
  String transferFilesSummary(int done, int failed, int pending) {
    return 'Виконано: $done · Не вдалося: $failed · Очікує: $pending';
  }

  @override
  String get transferFileDone => 'Виконано';

  @override
  String get transferFileFailed => 'Не вдалося';

  @override
  String get transferFilePending => 'Очікує';

  @override
  String get transferFileRunning => 'Копіюється';

  @override
  String get transferReasonSourceMissing => 'Оригінал не знайдено';

  @override
  String get transferReasonUnreadableSource => 'Не вдалося прочитати оригінал';

  @override
  String get transferReasonCopyFailed => 'Не вдалося скопіювати';

  @override
  String get transferReasonDestinationWrite =>
      'Не вдалося записати в місце призначення';

  @override
  String get transferReasonDiskFull => 'Недостатньо місця';

  @override
  String get transferReasonParentFolder => 'Не вдалося створити його папку';

  @override
  String get transferReasonUnexpected => 'Неочікувана помилка';

  @override
  String get transferReasonMoveFailed => 'Не вдалося перемістити';

  @override
  String get transferOriginalNotRemoved =>
      'Скопійовано, але не вдалося видалити оригінал';

  @override
  String get transferOriginalsKept =>
      'Оригінали зберігаються, доки не буде скопійовано кожен файл';

  @override
  String get transferFileIncomplete =>
      'Неповний файл у місці призначення; його буде замінено, коли ви продовжите';

  @override
  String get transferDiscardTitle => 'Прибрати це передавання?';

  @override
  String get transferDiscardBody =>
      'Уже скопійовані файли залишаться на місці. Більше нічого не копіюватиметься й не видалятиметься.';

  @override
  String get transferDiscardIncompleteBody =>
      'Уже скопійовані файли залишаться на місці. Деякі файли в місці призначення є неповними та не будуть очищені після того, як ви приберете це передавання. Більше нічого не копіюватиметься й не видалятиметься.';

  @override
  String get transferDiscardConfirm => 'Прибрати';

  @override
  String get transferReasonSourceChanged => 'Оригінал змінено';

  @override
  String get transferReasonAccessDenied => 'Потрібен доступ до сховища';

  @override
  String transferStorageUnavailable(String name) {
    return 'Недоступно: $name';
  }

  @override
  String get localTransferRecordsTitle =>
      'Продовжувати локальне копіювання після перезапуску';

  @override
  String get localTransferRecordsSubtitle =>
      'Зберігати зашифрований запис незавершених копіювань між папками пристрою';

  @override
  String get panicLevel2ShredAppVaultsTitle =>
      'Рівень 2 також знищує сховища в пам\'яті застосунку';

  @override
  String get panicLevel2ShredAppVaultsSubtitle =>
      'Вимкнено: файли сховищ залишаються на пристрої, але застосунок про них забуває. Увімкнено: їх також перезаписують нулями та видаляють. Рівень 3 завжди їх знищує.';

  @override
  String get mountAppStorageVaultTitle =>
      'Додати сховище з пам\'яті застосунку';

  @override
  String get mountAppStorageVaultSubtitle =>
      'Знайти сховище в пам\'яті застосунку за його паролем';

  @override
  String get appStorageRecoverTitle => 'Сховище в пам\'яті застосунку';

  @override
  String get appStorageRecoverBody =>
      'Введіть пароль. Кожне сховище в пам\'яті застосунку, яке він відкриє, повернеться до вашого списку. Якщо жодне не відкриється, нічого не станеться й нічого не буде показано.';

  @override
  String get appStorageRecoverAction => 'Знайти й додати сховище';

  @override
  String get appStorageRecoverSearching => 'Пошук у пам\'яті застосунку…';

  @override
  String get lockAppOnSessionLockTitle => 'Lock App When the Computer Locks';

  @override
  String get lockAppOnSessionLockSubtitle =>
      'Show the lock screen as soon as you lock your computer or it goes to sleep';

  @override
  String get screenLockOnlyAutoLockOptionSubtitleDesktop =>
      'Locks only when you lock your computer or it goes to sleep — not when the app is backgrounded';

  @override
  String get transferDiscardDeleteTitle => 'Скасувати це видалення?';

  @override
  String get transferDiscardDeleteBody =>
      'Уже видалені елементи залишаються видаленими. Більше нічого не буде видалено.';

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
  String get transferPickFolderAgain => 'Виберіть папку ще раз';

  @override
  String transferFolderAccessLost(String name) {
    return 'Доступ до $name втрачено. Виберіть папку ще раз, щоб продовжити.';
  }

  @override
  String get transferFolderNotSame =>
      'Це не та папка, до якої скопіювали файли.';

  @override
  String get autoSyncIncludeLabel => 'Синхронізувати лише відповідні елементи';

  @override
  String get autoSyncIncludeHelper =>
      'Залиште порожнім, щоб синхронізувати все. Один шаблон на рядок: *.pdf вибирає такі файли будь-де; Photos вибирає все всередині папок із такою назвою; Projects/2024 вибирає цей шлях від кореня синхронізації. Список пропуску нижче все одно має пріоритет.';

  @override
  String get autoSyncDeleteSourceAfterExportTitle =>
      'Видаляти файли зі сховища після експорту';

  @override
  String get autoSyncDeleteSourceAfterExportSubtitle =>
      'Лише для сховище → папка. Файл у сховищі видаляється після фіксації копії в папці та збігу SHA-256. Копія в папці не зашифрована.';

  @override
  String get autoSyncDeleteAfterExportWarningTitle =>
      'Видалити файли зі сховища?';

  @override
  String get autoSyncDeleteAfterExportWarningMessage =>
      'Якщо ввімкнено, кожен файл, який це правило копіює зі сховища, видаляється зі сховища після перевірки копії в папці за SHA-256. Тоді копія в папці залишається єдиною, і VaultExplorer її не шифрує. Продовжуйте, лише якщо хочете видалити копії зі сховища.';

  @override
  String get autoSyncDeleteUnavailableWhileMoving =>
      'Не використовується, поки вихідні файли видаляються після копіювання.';

  @override
  String get transferImportPickAgain =>
      'Виберіть файли ще раз, щоб імпортувати решту.';

  @override
  String get transferReasonInvalidName => 'Назва тут не допускається';

  @override
  String get transferArchiveRestart =>
      'Почнеться спочатку. Може залишитися неповний архів.';

  @override
  String get transferExtractRestart =>
      'Почнеться спочатку. Деякі файли могли вже бути розпаковані.';

  @override
  String get transferArchiveRemovePartial => 'Видалити неповний архів';

  @override
  String get transferArchiveRemoveConfirm =>
      'Видалити цей архів? Його записували, коли застосунок зупинився, тож він може бути неповним.';

  @override
  String get dropImportCannotDropHere => 'Сюди не можна перетягувати файли.';

  @override
  String get sectionMessages => 'Повідомлення';

  @override
  String get toastModeLabel => 'Спливні повідомлення';

  @override
  String get toastModeAll => 'Усі';

  @override
  String get toastModeAllDesc => 'Підтвердження, попередження й помилки';

  @override
  String get toastModeProblems => 'Лише проблеми';

  @override
  String get toastModeProblemsDesc => 'Попередження й помилки';

  @override
  String get toastModeOffDesc => 'Жодних, навіть помилок';

  @override
  String get mountLocationTitle => 'Розташування монтування';

  @override
  String get mountLocationAutomatic => 'Автоматично';

  @override
  String get mountLocationAutomaticWindows =>
      'Вільна літера диска, від Z: вниз';

  @override
  String get mountLocationAutomaticLinux => 'Тека в каталозі даних застосунку';

  @override
  String get mountLocationDriveLetter => 'Літера диска';

  @override
  String get mountLocationDriveLetterHint =>
      'Перше сховище отримує цю літеру, наступні — вільні літери після неї';

  @override
  String get mountLocationFolder => 'Тека';

  @override
  String get mountLocationFolderHint =>
      'Кожне сховище монтується як окрема підтека обраної теки';

  @override
  String get mountFolderTitle => 'Тека монтування';

  @override
  String get desktopExposeVaultWindowsTitle => 'Показувати як диск або теку';

  @override
  String get desktopExposeVaultLinuxTitle => 'Показувати як теку';

  @override
  String get desktopExposeVaultSubtitle =>
      'Надати доступ до розшифрованих файлів у файловому менеджері системи, доки сховище розблоковане';

  @override
  String get desktopDefaultExposeTitle =>
      'Показувати сховища після розблокування';

  @override
  String get desktopDefaultExposeWindowsSubtitle =>
      'Автоматично монтувати сховища як диск або теку, якщо не змінено для окремого сховища';

  @override
  String get desktopDefaultExposeLinuxSubtitle =>
      'Автоматично монтувати сховища як теки, якщо не змінено для окремого сховища';

  @override
  String get mountLocationUseGlobalDefault =>
      'Глобальний параметр за замовчуванням';

  @override
  String mountLocationInheritSummary(String effective) {
    return 'З налаштувань ($effective)';
  }

  @override
  String get mountLocationEffectiveAutoWindows => 'Авто (від Z: донизу)';

  @override
  String get mountLocationEffectiveAutoLinux => 'Стандартна тека застосунку';

  @override
  String get mountLocationChooseFolder => 'Вибрати теку…';

  @override
  String get desktopMountActiveAtLabel => 'Змонтовано в';

  @override
  String desktopMountUnavailableBanner(String reason) {
    return 'Системне монтування недоступне: $reason';
  }

  @override
  String get desktopExposeFolderMenu => 'Показати у файловому менеджері';

  @override
  String get desktopExposedFolderSettingsMenu => 'Параметри монтування';

  @override
  String get mirrorCacheSettingsTitle => 'Кеш сховища';

  @override
  String get mirrorCacheSettingsSubtitle => 'Тимчасові копії зовнішніх файлів';

  @override
  String get mirrorCacheExplain =>
      'Файли з хмарних та інших зовнішніх тек тимчасово копіюються сюди під час використання. SD-карти та USB-накопичувачі читаються напряму.';

  @override
  String get mirrorCacheInUseTitle => 'Використовується';

  @override
  String mirrorCacheInUseValue(String used, String limit) {
    return '$used з $limit';
  }

  @override
  String get mirrorCacheClearTitle => 'Очистити кеш';

  @override
  String get mirrorCacheClearSubtitle =>
      'Файли завантажуються знову, коли потрібно';

  @override
  String mirrorCacheClearedMessage(String size) {
    return 'Звільнено $size';
  }

  @override
  String get mirrorCacheClearFailedMessage => 'Не вдалося очистити кеш';

  @override
  String get mirrorCacheLimitSection => 'Ліміт розміру';

  @override
  String get mirrorCacheLimitAuto => 'Автоматично';

  @override
  String get mirrorCacheLimitAutoSubtitle => 'Підлаштовується під вільне місце';

  @override
  String get mirrorCacheLoadFailed => 'Інформація про кеш недоступна';

  @override
  String get trayMenuNewWindow => 'Нове вікно';

  @override
  String get sectionMusicPlayer => 'Музичний плеєр';

  @override
  String get useWaveformTimelineTitle => 'Часова шкала у вигляді хвилі';

  @override
  String get useAmbientBackgroundTitle => 'Атмосферний фон';

  @override
  String get useAmbientBackgroundSubtitle =>
      'Підфарбовує фон музичних плеєрів кольорами з обкладинки.';

  @override
  String get exposureLockConflictTitle =>
      'Блокується, перш ніж інші застосунки зможуть його використати';

  @override
  String get exposureLockConflictMessage =>
      'Сховище з налаштуванням «Одразу» блокується в ту мить, коли ви виходите із застосунку, а інші застосунки можуть дістатися відкритого сховища, лише поки цей застосунок у фоновому режимі. «Лише блокування екрана» залишає його доступним, доки екран не вимкнеться.';

  @override
  String get exposureLockConflictUseScreenLockOnly =>
      'Використати «Лише блокування екрана»';

  @override
  String get exposureLockConflictKeepImmediately => 'Залишити «Одразу»';

  @override
  String get exposureLockConflictHint =>
      'З налаштуванням «Одразу» це сховище блокується, щойно ви виходите із застосунку, тож інші застосунки не можуть його використовувати. «Лише блокування екрана» залишає його доступним, доки екран не вимкнеться.';

  @override
  String get immediateAutoLockOptionSubtitleDesktop =>
      'Блокується, коли ви блокуєте комп\'ютер або він переходить у режим сну, а також коли ви повертаєтеся до застосунку після виходу з нього';

  @override
  String get exposureLockConflictHintInherited =>
      'Це сховище дотримується загального блокування застосунку «Одразу», тож блокується, щойно ви виходите із застосунку, і інші застосунки не можуть його використовувати. «Лише блокування екрана» залишає його доступним, доки екран не вимкнеться.';

  @override
  String get sectionReset => 'Скидання';

  @override
  String get eraseAppDataTitle => 'Стерти всі дані застосунку';

  @override
  String get eraseAppDataSubtitle =>
      'Видаляє з цього комп’ютера налаштування, збережені паролі та список сховищ. Файли сховищ залишаються.';

  @override
  String get eraseAppDataConfirmBody =>
      'Буде видалено налаштування, блокування застосунку, збережені паролі та список сховищ цього облікового запису. Файли сховищ не видаляються. Спершу закрийте всі інші запущені копії VaultExplorer. Після завершення застосунок закриється. Цю дію не можна скасувати.';

  @override
  String get eraseAppDataConfirmAction => 'Стерти й закрити';

  @override
  String get eraseAppDataLockFirst =>
      'Заблокуйте всі сховища, перш ніж стирати дані застосунку.';

  @override
  String eraseAppDataFailed(String items) {
    return 'Деякі дані не вдалося стерти. Закрийте VaultExplorer і видаліть їх вручну:\n$items';
  }

  @override
  String get defaultFolderSetTitle => 'Встановити як типову папку призначення';

  @override
  String get defaultFolderSetSubtitle =>
      'Цю папку буде вибрано автоматично наступного разу. Для окремої операції все одно можна вибрати іншу.';

  @override
  String get defaultFolderBadge => 'Типова';

  @override
  String get chooseDifferentFolderButton => 'Вибрати іншу папку';

  @override
  String useDefaultFolderButton(String folder) {
    return 'Використати типову папку: $folder';
  }

  @override
  String get clearDefaultFolderButton => 'Скинути типову';

  @override
  String get defaultFolderUnavailableMessage =>
      'Типова папка більше недоступна. Виберіть папку знову.';

  @override
  String get defaultFolderSheetTitle => 'Папка призначення';

  @override
  String defaultFolderSheetUseButton(String folder) {
    return 'Зберегти в $folder';
  }

  @override
  String get qrImportDialogTitle => 'Імпорт QR-коду';

  @override
  String get qrImportDialogHint =>
      'Виберіть зображення QR-коду або вставте знімок екрана за допомогою Ctrl+V.';

  @override
  String get qrImportChoosePicture => 'Вибрати зображення…';

  @override
  String get qrImportPasteFromClipboard => 'Вставити з буфера обміну';

  @override
  String get qrImportReading => 'Читання зображення…';

  @override
  String get qrImportNoCodeFound =>
      'На цьому зображенні не знайдено QR-коду. Спробуйте чіткіше або більше зображення.';

  @override
  String get qrImportUnsupportedPicture =>
      'Цей тип зображення неможливо прочитати. Використовуйте PNG, JPEG або WebP.';

  @override
  String get qrImportClipboardEmpty => 'У буфері обміну немає зображення.';

  @override
  String get qrImportFailed => 'Не вдалося прочитати це зображення.';

  @override
  String get qrImportPictureTypes => 'Зображення';

  @override
  String get authenticatorImportQrSubtitleDesktop =>
      'З зображення або буфера обміну: окремий код або QR-код перенесення Google Authenticator';

  @override
  String get maskHideAfterTitle => 'Ховати сховище після виходу';

  @override
  String get maskHideAfterConfirmTitle =>
      'Залишити сховище відкритим після виходу?';

  @override
  String get maskHideAfterConfirmMessage =>
      'Будь-хто, хто користується вашим розблокованим телефоном, може відкрити сховище впродовж цього часу. Вимкнення екрана або утримання заголовка приховує його.';

  @override
  String get maskHideAfterConfirmButton => 'Залишити відкритим';

  @override
  String get maskHideAfterLockConflictTitle =>
      'Сховища блокуються, коли ви виходите';

  @override
  String maskHideAfterLockConflictMessage(String time) {
    return 'Їхні вкладки закриваються, щойно ви виходите із застосунку, тому на екрані залишається лише локальна пам’ять. Блокувати сховища через $time?';
  }

  @override
  String maskHideAfterLockConflictUse(String time) {
    return 'Блокувати через $time';
  }

  @override
  String get credentialsSectionHeader => 'Автозаповнення й ключі доступу';

  @override
  String get credentialsAutofillTitle => 'Автозаповнення';

  @override
  String get credentialsPasskeysTitle => 'Ключі доступу';

  @override
  String get credentialsPasskeysSubtitle => 'Налаштовується в Android';

  @override
  String get credentialsKeyboardTitle => 'Приватна клавіатура';

  @override
  String get credentialsStatusOn => 'Увімкнено';

  @override
  String get credentialsStatusOff => 'Вимкнено';

  @override
  String get credentialsVerifyTitle => 'Перевіряти перед заповненням';

  @override
  String get credentialsKeyboardLettersTitle =>
      'Літери на приватній клавіатурі';

  @override
  String get credentialsKeyboardLettersSubtitle =>
      'Додає клавішу ABC для введення вручну';

  @override
  String get credentialsOpenFailed => 'Не вдалося відкрити';

  @override
  String get fieldPasskey => 'Ключ доступу';

  @override
  String get credentialsAutoLockHint =>
      'Автоблокування «Одразу» закриває сховища до заповнення.';

  @override
  String get authenticatorTabCodes => 'Коди';

  @override
  String get authenticatorTabItems => 'Усі записи';

  @override
  String get itemsFilterAll => 'Усі';

  @override
  String get itemsAllVaults => 'Усі сховища';

  @override
  String get itemsSortRecentlyModified => 'Нещодавно змінені';

  @override
  String get itemsEmptyStateTitle => 'Ще немає записів';

  @override
  String get itemsEmptyStateMessage =>
      'Тут з’являються логіни, нотатки, картки та інші захищені записи з відкритих сховищ.';

  @override
  String get secureItemsTitle => 'Захищені записи';

  @override
  String get customFieldsSectionLabel => 'Власні поля';

  @override
  String get addCustomField => 'Додати власне поле';

  @override
  String get customFieldNameLabel => 'Назва поля';

  @override
  String get customFieldValueLabel => 'Значення';

  @override
  String get customFieldHideValue => 'Приховати значення';

  @override
  String get customFieldNameRequired => 'Дайте назву кожному власному полю.';

  @override
  String customFieldNameInUse(String name) {
    return 'Поле з назвою «$name» вже є.';
  }

  @override
  String get qrResultAuthenticatorCode => 'Код автентифікації';

  @override
  String get qrResultAuthenticatorExport => 'Експорт автентифікатора';

  @override
  String get qrResultAgeFile => 'Файл age';

  @override
  String get qrResultLink => 'Посилання';

  @override
  String get qrResultSms => 'SMS';

  @override
  String get qrResultWifi => 'Мережа Wi-Fi';

  @override
  String get qrResultContact => 'Картка контакту';

  @override
  String get qrResultText => 'Текст';

  @override
  String get qrActionCopyPassword => 'Копіювати пароль';

  @override
  String get qrActionSaveFile => 'Зберегти файл';

  @override
  String get qrNeedsVault => 'Спочатку розблокуйте сховище';

  @override
  String get qrOpenFailed => 'Жоден застосунок не може це відкрити';

  @override
  String get qrSaveFailed => 'Не вдалося зберегти';

  @override
  String qrImportAccountsTitle(int count) {
    return 'Знайдено облікових записів: $count';
  }

  @override
  String qrImportAccountsMessage(String vault) {
    return 'Імпортувати в «$vault»?';
  }

  @override
  String qrFileSaved(String name) {
    return '$name збережено';
  }

  @override
  String get decryptPromptTitle => 'Зашифрований файл';

  @override
  String get decryptPromptViewOnly => 'Лише переглянути';

  @override
  String get decryptPromptViewOnlyHint =>
      'Розшифровується в пам’яті. Жоден файл не створюється.';

  @override
  String get decryptPromptDecryptHere => 'Розшифрувати тут';

  @override
  String get decryptPromptDeleteEncrypted => 'Потім видалити зашифрований файл';

  @override
  String get decryptPromptTooLarge =>
      'Завеликий для перегляду без збереження. Скористайтеся «Розшифрувати тут».';

  @override
  String get decryptPromptFailed => 'Не вдалося розшифрувати файл';

  @override
  String get decryptPromptDone => 'Файл розшифровано';

  @override
  String get otpQrWarning =>
      'Кожен, хто його відсканує, зможе генерувати ваші коди.';

  @override
  String get otpQrShow => 'Показати';

  @override
  String get otpQrFailed => 'Не вдалося створити QR-код';

  @override
  String get additionalWebsiteLabel => 'Додатковий вебсайт';

  @override
  String get addWebsiteButton => 'Додати вебсайт';

  @override
  String get passkeysSectionLabel => 'Ключі доступу';

  @override
  String get passkeyRemovalHint =>
      'Вилучені ключі доступу буде видалено під час збереження. Це не можна скасувати.';

  @override
  String get attachmentsSectionLabel => 'Вкладення';

  @override
  String get attachFileButton => 'Прикріпити файл';

  @override
  String attachmentsTooLarge(int limit) {
    return 'Запис може вміщувати до $limit МБ файлів.';
  }

  @override
  String attachmentReadFailed(String name) {
    return 'Не вдалося прочитати $name.';
  }

  @override
  String get attachmentSaveCopy => 'Зберегти копію';

  @override
  String attachmentSaved(String name) {
    return '$name збережено';
  }

  @override
  String get attachmentSaveFailed => 'Не вдалося зберегти файл.';

  @override
  String get attachmentCopyTitle => 'Зберегти незашифровану копію?';

  @override
  String attachmentCopyMessage(String name) {
    return '$name буде збережено поза сховищем без шифрування. Файл із такою самою назвою в тій папці буде замінено.';
  }

  @override
  String passwordInterchangeAttachmentsOmitted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count вкладених файлів не включено: файли вміщує лише експорт KeePass (.kdbx).',
      many:
          '$count вкладених файлів не включено: файли вміщує лише експорт KeePass (.kdbx).',
      few:
          '$count вкладені файли не включено: файли вміщує лише експорт KeePass (.kdbx).',
      one:
          '$count вкладений файл не включено: файли вміщує лише експорт KeePass (.kdbx).',
    );
    return '$_temp0';
  }

  @override
  String passwordInterchangePasskeysUnusable(int count) {
    return 'Ключі доступу, з якими той застосунок не зможе увійти (непідтримуваний тип ключа): $count. Залиште їх також у своєму сховищі.';
  }

  @override
  String get passwordInterchangeExportPasswordOptional =>
      'Необов’язково. Залиште порожнім, щоб експортувати без шифрування.';

  @override
  String passwordInterchangeCodesLeftOut(int count) {
    return 'Пропущені коди, які цей застосунок не підтримує: $count.';
  }

  @override
  String get passwordInterchangeShowQrCodes => 'Показати QR-коди';

  @override
  String get passwordInterchangeQrInstructions =>
      'У Google Authenticator виберіть «Перенести облікові записи», потім «Імпортувати облікові записи» і відскануйте кожен код.';

  @override
  String get passwordInterchangeQrFailed => 'Не вдалося намалювати цей QR-код.';

  @override
  String get textEditorEditSource => 'Редагувати джерело';

  @override
  String get keyboardShortcutsTitle => 'Комбінації клавіш';

  @override
  String get keyboardShortcutsSubtitle =>
      'Перегляд і перепризначення комбінацій клавіш';

  @override
  String get keyboardShortcutsSearchHint => 'Пошук комбінацій або клавіш';

  @override
  String get keyboardShortcutsFilterAll => 'Усі';

  @override
  String get keyboardShortcutsResetAll => 'Скинути все';

  @override
  String get keyboardShortcutsResetAllTitle => 'Скинути всі комбінації клавіш?';

  @override
  String get keyboardShortcutsResetAllMessage =>
      'Усі комбінації клавіш буде повернуто до стандартних значень.';

  @override
  String get keyboardShortcutsResetOneTooltip => 'Скинути до стандартного';

  @override
  String get keyboardShortcutsModifiedLabel => 'Змінено';

  @override
  String get keyboardShortcutsUnboundLabel => 'Не призначено';

  @override
  String get keyboardShortcutsFixedLabel => 'Фіксовано';

  @override
  String get keyboardShortcutsNoResults => 'Відповідних комбінацій не знайдено';

  @override
  String keyboardShortcutsConflictBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Виявлено $count конфлікту комбінацій клавіш. Перепризначте або очистьте виділені клавіші.',
      many:
          'Виявлено $count конфліктів комбінацій клавіш. Перепризначте або очистьте виділені клавіші.',
      few:
          'Виявлено $count конфлікти комбінацій клавіш. Перепризначте або очистьте виділені клавіші.',
      one:
          'Виявлено $count конфлікт комбінацій клавіш. Перепризначте або очистьте виділену клавішу.',
    );
    return '$_temp0';
  }

  @override
  String keyboardShortcutsConflictTooltip(String other) {
    return 'Конфлікт із «$other»';
  }

  @override
  String get keyboardShortcutsRebindPrompt => 'Натисніть комбінацію клавіш';

  @override
  String get keyboardShortcutsRebindHint =>
      'Натисніть Esc для скасування або скористайтеся кнопкою нижче, щоб очистити чи скинути.';

  @override
  String keyboardShortcutsCurrentLabel(String keys) {
    return 'Поточне: $keys';
  }

  @override
  String keyboardShortcutsDefaultLabel(String keys) {
    return 'Стандартне: $keys';
  }

  @override
  String get keyboardShortcutsClearButton => 'Очистити';

  @override
  String get keyboardShortcutsUseEscapeButton => 'Використати Esc';

  @override
  String get keyboardShortcutsReplaceButton => 'Замінити';

  @override
  String keyboardShortcutsAlreadyUsedMessage(
    String keys,
    String action,
    String group,
  ) {
    return '$keys уже використовується для «$action» ($group). Заміна зніме призначення там.';
  }

  @override
  String keyboardShortcutsAlreadyUsedMultipleMessage(
    String keys,
    String others,
  ) {
    return '$keys уже використовується для $others. Заміна зніме призначення там.';
  }

  @override
  String get keyboardShortcutsGroupApp => 'Застосунок і вкладки';

  @override
  String get keyboardShortcutsGroupFileBrowser => 'Файловий менеджер';

  @override
  String get keyboardShortcutsGroupMediaViewer => 'Медіапереглядач';

  @override
  String get keyboardShortcutsGroupTextEditor => 'Текстовий редактор';

  @override
  String get keyboardShortcutsGroupPdfViewer => 'Переглядач PDF';

  @override
  String get keyboardShortcutsGroupComicReader => 'Читання коміксів і книг';

  @override
  String get keyboardShortcutsGroupImageEditor => 'Редактор зображень';

  @override
  String get keyboardShortcutsGroupAuthenticator => 'Автентифікатор';

  @override
  String get shortcutAppOpenSettings => 'Відкрити налаштування';

  @override
  String get shortcutAppShowShortcuts => 'Показати комбінації клавіш';

  @override
  String get shortcutAppNewWindow => 'Нове вікно';

  @override
  String get shortcutTabNew => 'Нова вкладка';

  @override
  String get shortcutTabClose => 'Закрити вкладку';

  @override
  String get shortcutTabNext => 'Наступна вкладка';

  @override
  String get shortcutTabPrevious => 'Попередня вкладка';

  @override
  String get shortcutTabJump => 'Перейти до вкладки 1–8 / останньої';

  @override
  String get shortcutBrowserBack => 'Назад';

  @override
  String get shortcutBrowserForward => 'Вперед';

  @override
  String get shortcutBrowserUp => 'На теку вгору';

  @override
  String get shortcutBrowserEditPath => 'Змінити шлях';

  @override
  String get shortcutBrowserSearch => 'Пошук у теці';

  @override
  String get shortcutBrowserRefresh => 'Оновити';

  @override
  String get shortcutBrowserNewFolder => 'Нова тека';

  @override
  String get shortcutBrowserSelectAll => 'Вибрати все';

  @override
  String get shortcutBrowserCopy => 'Копіювати';

  @override
  String get shortcutBrowserCut => 'Вирізати';

  @override
  String get shortcutBrowserPaste => 'Вставити';

  @override
  String get shortcutBrowserRename => 'Перейменувати';

  @override
  String get shortcutBrowserDelete => 'Видалити';

  @override
  String get shortcutBrowserOpen => 'Відкрити вибраний елемент';

  @override
  String get shortcutBrowserClearSelection => 'Зняти виділення';

  @override
  String get shortcutBrowserJumpFirst => 'Перейти до першого елемента';

  @override
  String get shortcutBrowserJumpLast => 'Перейти до останнього елемента';

  @override
  String get shortcutBrowserArrows =>
      'Перемістити виділення (утримуйте Shift для розширення)';

  @override
  String get shortcutBrowserTypeAhead => 'Перейти до елемента за назвою';

  @override
  String get shortcutBrowserTypeAheadKey => 'Введення літер';

  @override
  String get shortcutMediaPlayPause => 'Відтворення / пауза';

  @override
  String get shortcutMediaSeekBack => 'Назад на 5 с / попереднє зображення';

  @override
  String get shortcutMediaSeekForward => 'Вперед на 5 с / наступне зображення';

  @override
  String get shortcutMediaSeekHint =>
      'Утримуйте Shift для перемотування відео на 30 с';

  @override
  String get shortcutMediaSeekBack10 => 'Назад на 10 с';

  @override
  String get shortcutMediaSeekForward10 => 'Вперед на 10 с';

  @override
  String get shortcutMediaVolumeUp => 'Гучніше';

  @override
  String get shortcutMediaVolumeDown => 'Тихіше';

  @override
  String get shortcutMediaMute => 'Вимкнути / увімкнути звук';

  @override
  String get shortcutMediaSpeedDown => 'Повільніше';

  @override
  String get shortcutMediaSpeedUp => 'Швидше';

  @override
  String get shortcutMediaJumpStart => 'На початок';

  @override
  String get shortcutMediaJumpEnd => 'У кінець';

  @override
  String get shortcutMediaSubtitles => 'Субтитри';

  @override
  String get shortcutMediaAbLoop => 'Повтор A-B';

  @override
  String get shortcutMediaNext => 'Наступний файл';

  @override
  String get shortcutMediaPrevious => 'Попередній файл';

  @override
  String get shortcutMediaCopyImage => 'Копіювати зображення в буфер обміну';

  @override
  String get shortcutMediaRotate => 'Повернути на 90°';

  @override
  String get shortcutMediaFileInfo => 'Інформація про файл';

  @override
  String get shortcutMediaBookmark => 'Закладка';

  @override
  String get shortcutMediaThumbnails => 'Стрічка мініатюр';

  @override
  String get shortcutMediaOpenWith => 'Відкрити в застосунку';

  @override
  String get shortcutMediaRename => 'Перейменувати';

  @override
  String get shortcutMediaDelete => 'Видалити';

  @override
  String get shortcutMediaToggleUi => 'Показати / сховати елементи керування';

  @override
  String get shortcutMediaFullscreen => 'Повноекранний режим';

  @override
  String get shortcutMediaClose => 'Закрити стрічку / переглядач';

  @override
  String get shortcutMediaJumpPercent => 'Перейти до 0%–90% відео';

  @override
  String get shortcutEditorSave => 'Зберегти';

  @override
  String get shortcutEditorFind => 'Знайти';

  @override
  String get shortcutEditorFindNext => 'Знайти далі (форматований текст)';

  @override
  String get shortcutEditorFindPrevious => 'Знайти раніше (форматований текст)';

  @override
  String get shortcutEditorGoToLine => 'Перейти до рядка';

  @override
  String get shortcutEditorUndo => 'Скасувати';

  @override
  String get shortcutEditorRedo => 'Повторити';

  @override
  String get shortcutEditorSelectAll => 'Вибрати все';

  @override
  String get shortcutEditorToggleComment => 'Перемкнути коментар';

  @override
  String get shortcutEditorWordWrap => 'Перенесення рядків';

  @override
  String get shortcutEditorMoveLineUp => 'Перемістити рядок угору';

  @override
  String get shortcutEditorMoveLineDown => 'Перемістити рядок униз';

  @override
  String get shortcutEditorIndent => 'Збільшити відступ';

  @override
  String get shortcutEditorOutdent => 'Зменшити відступ';

  @override
  String get shortcutEditorCloseTab => 'Закрити вкладку';

  @override
  String get shortcutEditorNextTab => 'Наступна вкладка';

  @override
  String get shortcutEditorPreviousTab => 'Попередня вкладка';

  @override
  String get shortcutPdfFind => 'Знайти';

  @override
  String get shortcutPdfFindNext => 'Знайти далі';

  @override
  String get shortcutPdfFindPrevious => 'Знайти раніше';

  @override
  String get shortcutPdfPrint => 'Друк';

  @override
  String get shortcutPdfZoomIn => 'Збільшити';

  @override
  String get shortcutPdfZoomOut => 'Зменшити';

  @override
  String get shortcutPdfFitZoom => 'За розміром вікна';

  @override
  String get shortcutPdfCopy => 'Копіювати виділене';

  @override
  String get shortcutPdfSelectAll => 'Вибрати все';

  @override
  String get shortcutPdfPageNext => 'Наступний екран';

  @override
  String get shortcutPdfPagePrevious => 'Попередній екран';

  @override
  String get shortcutPdfFirstPage => 'Перша сторінка';

  @override
  String get shortcutPdfLastPage => 'Остання сторінка';

  @override
  String get shortcutPdfScroll => 'Прокручувати вертикально';

  @override
  String get shortcutPdfPanOrTurn => 'Зсув або гортання сторінки';

  @override
  String get shortcutPdfClose => 'Закрити пошук або переглядач';

  @override
  String get shortcutComicNextPage => 'Наступна сторінка';

  @override
  String get shortcutComicPreviousPage => 'Попередня сторінка';

  @override
  String get shortcutComicScrollDown => 'Прокрутити вниз';

  @override
  String get shortcutComicScrollUp => 'Прокрутити вгору';

  @override
  String get shortcutComicFirstPage => 'Перша сторінка';

  @override
  String get shortcutComicLastPage => 'Остання сторінка';

  @override
  String get shortcutComicTurnDirection =>
      'Гортати сторінку (за напрямком читання)';

  @override
  String get shortcutComicClose => 'Закрити читач';

  @override
  String get shortcutImageEditorUndo => 'Скасувати';

  @override
  String get shortcutImageEditorSave => 'Зберегти';

  @override
  String get shortcutImageEditorClose => 'Скасувати інструмент або закрити';

  @override
  String get shortcutAuthSearch => 'Фокус на пошуку';

  @override
  String get shortcutAuthRefresh => 'Оновити';

  @override
  String get rootFolderFull =>
      'Коренева папка заповнена, хоча вільне місце є. Видаліть із неї частину файлів або перемістіть їх у вкладену папку та спробуйте ще раз.';

  @override
  String get externalReadCompatTitle =>
      'Режим сумісності із зовнішніми програмами';

  @override
  String get externalReadCompatSubtitle =>
      'Усуває чорний екран і збої відтворення в зовнішніх програмах на пристроях із проблемами потокової передачі. Відкривається повільніше: спочатку повністю розшифровує файл, потребує вільного місця в розмірі файлу + 256 МБ і записує відв’язану тимчасову копію в приватне сховище програми (стирається під час блокування сховища).';

  @override
  String get externalReadCompatUpdateErrorMessage =>
      'Не вдалося оновити режим сумісності із зовнішніми програмами';

  @override
  String get externalReadPrepareTitle => 'Підготовка файлу…';

  @override
  String get externalReadPrepareStarting => 'Підготовка…';

  @override
  String externalReadPrepareProgress(String done, String total) {
    return '$done із $total';
  }

  @override
  String get externalReadPrepareCancelling => 'Скасування…';

  @override
  String get externalReadCacheTitle => 'Тимчасові копії';

  @override
  String get externalReadCacheSubtitle =>
      'Очищає кешовані копії, навіть коли сховища розблоковано. Зовнішні програми, які зараз читають таку копію, зупиняться й муситимуть відкрити файл знову.';

  @override
  String get externalReadCacheClearButton => 'Очистити';

  @override
  String get externalReadCacheLoadFailed => 'Дані недоступні';

  @override
  String get textEditorDefaultEncodingLabel => 'Кодування за замовчуванням';

  @override
  String get textEditorDefaultEncodingDescription =>
      'Використовується для файлів без BOM, що не є коректним UTF-8';

  @override
  String textEditorDefaultEncodingUnsupported(String encoding) {
    return 'Кодування $encoding не підтримується на цій платформі; використовується UTF-8';
  }

  @override
  String get textEditorEncodingSearchHint => 'Пошук кодувань…';
}
