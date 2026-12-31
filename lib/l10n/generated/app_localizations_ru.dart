// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get usbAttachPromptTitle => 'Показать USB соединение';

  @override
  String get usbAttachPromptSubtitle =>
      'Покажите подсказку Android, когда подключен USB-накопитель. Подключение USB-накопителя все еще работает, когда выключен.';

  @override
  String get usbAttachPromptUpdateErrorMessage =>
      'Не удалось обновить настройку USB-соединения.';

  @override
  String get cancel => 'Отмена';

  @override
  String get close => 'Закрыть';

  @override
  String get search => 'Поиск';

  @override
  String get goBack => 'Назад';

  @override
  String xOfYCounter(int current, int total) {
    return '$current / $total';
  }

  @override
  String get pdfViewerGoToPageTitle => 'Перейти на страницу';

  @override
  String pdfViewerPageNumberHint(int pageCount) {
    return 'Номер страницы (1–$pageCount)';
  }

  @override
  String get pdfViewerPageLabel => 'Страница';

  @override
  String get pdfViewerGoButton => 'Перейти';

  @override
  String get pdfViewerPrintTooltip => 'Печать документа';

  @override
  String get pdfViewerPrintFailed => 'Не удалось напечатать';

  @override
  String get pdfViewerLoadingDocument => 'Загрузка документа…';

  @override
  String get pdfViewerCannotOpenTitle => 'Не удалось открыть PDF';

  @override
  String get pdfViewerEditUnavailable =>
      'Редактирование не доступно для этого документа';

  @override
  String get paste => 'Вставить';

  @override
  String get clear => 'Очистить';

  @override
  String clipboardTooltipInteractive(String verb, int count) {
    return '$verb ($count) — нажмите для сведений, удерживайте для вставки';
  }

  @override
  String clipboardTooltipViewOnly(String verb, int count) {
    return '$verb ($count) — сведения о буфере обмена';
  }

  @override
  String clipboardSourceLabel(String source) {
    return 'Источник: $source';
  }

  @override
  String get clipboardDefaultSourceName => 'Хранилище';

  @override
  String clipboardHeaderCount(String verb, num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count элемента',
      many: '$count элементов',
      few: '$count элемента',
      one: '$count элемент',
    );
    return '$verb: $_temp0';
  }

  @override
  String clipboardMoreItems(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+ ещё $count элемента',
      many: '+ ещё $count элементов',
      few: '+ ещё $count элемента',
      one: '+ ещё $count элемент',
    );
    return '$_temp0';
  }

  @override
  String get advancedParametersTitle => 'Расширенные параметры';

  @override
  String get encryptionAlgorithmLabel => 'Алгоритм шифрования';

  @override
  String get hashAlgorithmLabel => 'Алгоритм хеширования';

  @override
  String get clipboardVerbCopying => 'Копирование';

  @override
  String clipboardFromSourceSuffix(String source) {
    return ' из «$source»';
  }

  @override
  String get clipboardOpenContainerToPaste => 'Откройте контейнер для вставки';

  @override
  String get keyfilesOptionalLabel => 'Ключевые файлы (необязательно)';

  @override
  String get addFile => 'Добавить файл';

  @override
  String get noKeyfilesAttached => 'Ключевые файлы не выбраны';

  @override
  String multiOpLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count передачи',
      many: '$count передач',
      few: '$count передачи',
      one: '$count передача',
    );
    return '$_temp0';
  }

  @override
  String get thumbnailSizeResolutionLabel => 'Размер миниатюр (разрешение)';

  @override
  String get jpegCompressionQualityLabel => 'Качество сжатия JPEG';

  @override
  String get done => 'Готово';

  @override
  String get confirm => 'Подтвердить';

  @override
  String get couldNotPickKeyfiles => 'Не удалось выбрать ключевые файлы';

  @override
  String get filesystemLabelEncryptedVault => 'это зашифрованное хранилище';

  @override
  String get filesystemLabelThisContainer => 'этот контейнер';

  @override
  String get nounFile => 'файл';

  @override
  String get nounFolder => 'папка';

  @override
  String get nounFileCapitalized => 'Файл';

  @override
  String get nounFolderCapitalized => 'папка';

  @override
  String get unitBytes => 'байт';

  @override
  String get unitCharacters => 'симв.';

  @override
  String get validationEmptyName => 'Имя не может быть пустым.';

  @override
  String validationReservedNavName(String name, String noun) {
    return 'Имя «$name» зарезервировано и не подходит ($noun).';
  }

  @override
  String validationIllegalChar(String char, int position, String fsLabel) {
    return '$fsLabel: символ «$char» в позиции $position недопустим.';
  }

  @override
  String validationControlChar(int position, String code, String fsLabel) {
    return '$fsLabel: управляющий символ (код $code) в позиции $position недопустим.';
  }

  @override
  String validationReservedDeviceName(String name, String fsLabel) {
    return '$fsLabel: «$name» — зарезервированное имя устройства (CON, PRN, AUX, NUL, COM0–9, LPT0–9), с расширением или без.';
  }

  @override
  String validationTrailingSpace(String noun, String fsLabel) {
    return '$fsLabel: имя ($noun) не может заканчиваться пробелом';
  }

  @override
  String validationTrailingDot(String noun, String fsLabel) {
    return '$fsLabel: имя ($noun) не может заканчиваться точкой';
  }

  @override
  String validationNameTooLong(
    int length,
    String unit,
    String fsLabel,
    int maxLength,
    String noun,
  ) {
    return 'Длина имени: $length $unit. $fsLabel: не более $maxLength $unit ($noun).';
  }

  @override
  String validationPathTooLong(int length, String fsLabel, int maxLength) {
    return 'Длина полного пути: $length. $fsLabel: не более $maxLength.';
  }

  @override
  String conflictSameType(String noun, String name) {
    return 'Здесь уже есть $noun «$name».';
  }

  @override
  String conflictCrossType(
    String existingNoun,
    String name,
    String candidateNoun,
  ) {
    return 'Здесь уже есть $existingNoun «$name» — то же имя нельзя использовать ($candidateNoun).';
  }

  @override
  String get readOnlyContainerWarning =>
      'Этот контейнер подключён только для чтения.';

  @override
  String get protectHiddenVolumeToggleTitle => 'Защитить скрытый том';

  @override
  String get protectHiddenVolumeToggleSubtitle =>
      'Предотвращение повреждений, вызванных записью на внешний том';

  @override
  String deleteItemsTitle(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Удалить $count элемента?',
      many: 'Удалить $count элементов?',
      few: 'Удалить $count элемента?',
      one: 'Удалить $count элемент?',
    );
    return '$_temp0';
  }

  @override
  String get deleteFoldersWarning =>
      'Эти элементы и все содержимое папок будут навсегда удалены.';

  @override
  String get deleteFilesWarning =>
      'Эти элементы будут навсегда удалены из тома.';

  @override
  String get delete => 'Удалить';

  @override
  String get remove => 'Удалить';

  @override
  String get create => 'Создать';

  @override
  String get rename => 'Переименовать';

  @override
  String renameMultipleTitle(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Переименовать $count элемента',
      many: 'Переименовать $count элементов',
      few: 'Переименовать $count элемента',
      one: 'Переименовать $count элемент',
    );
    return '$_temp0';
  }

  @override
  String get newFolderTitle => 'Новая папка';

  @override
  String get newTextFileTitle => 'Новый текстовый файл';

  @override
  String get folderNameHint => 'Имя папки';

  @override
  String get filenameHint => 'filename.txt';

  @override
  String get newNameHint => 'Новое имя';

  @override
  String get baseNameHint => 'Базовое имя';

  @override
  String couldntCreateItem(String name) {
    return 'Не удалось создать «$name» — проверьте, что контейнер смонтирован';
  }

  @override
  String couldntCreateItemWriteFailed(String name) {
    return 'Не удалось создать «$name» — ошибка записи в контейнер';
  }

  @override
  String couldntRenameSingle(String name) {
    return 'Не удалось переименовать «$name» — возможно, такое имя уже занято';
  }

  @override
  String couldntRenameMultiWithReason(num count, String reason) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Не удалось переименовать $count элемента: $reason',
      many: 'Не удалось переименовать $count элементов: $reason',
      few: 'Не удалось переименовать $count элемента: $reason',
      one: 'Не удалось переименовать $count элемент: $reason',
    );
    return '$_temp0';
  }

  @override
  String couldntRenameMultiNoReason(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Не удалось переименовать $count элемента',
      many: 'Не удалось переименовать $count элементов',
      few: 'Не удалось переименовать $count элемента',
      one: 'Не удалось переименовать $count элемент',
    );
    return '$_temp0';
  }

  @override
  String get hiddenVolumeErrorInvalidSize =>
      'Введите действительный скрытый размер больше 0';

  @override
  String get hiddenVolumeErrorTooLargeVsOuter =>
      'Скрытый том должен быть меньше внешнего тома';

  @override
  String get hiddenVolumeErrorTooLargeForContainer =>
      'Скрытый том слишком велик для такого размера контейнера.';

  @override
  String get hiddenVolumeErrorCredentialsRequired =>
      'Скрытый том нуждается в собственном пароле или ключевом файле.';

  @override
  String get hiddenVolumeErrorCredentialsMustDiffer =>
      'Данные скрытого тома (пароль, PIM, ключевые файлы) не должны совпадать с данными внешнего.';

  @override
  String get vaultItemTypePassword => 'Пароль';

  @override
  String get vaultItemTypePaymentCard => 'Платежная карта';

  @override
  String get vaultItemTypeIdentity => 'Удостоверение личности';

  @override
  String get vaultItemTypeSecureNote => 'Защищённая заметка';

  @override
  String get vaultItemTypeBankAccount => 'Банковский счет';

  @override
  String get vaultItemTypeSoftwareLicense =>
      'Лицензия на программное обеспечение';

  @override
  String get fieldUsernameEmail => 'Имя пользователя / Email';

  @override
  String get fieldPassword => 'Пароль';

  @override
  String get fieldWebsiteUrl => 'URL сайта';

  @override
  String get fieldTotpSecret => 'Секрет TOTP (2FA)';

  @override
  String get fieldNotes => 'Заметки';

  @override
  String get fieldCardholderName => 'Имя владельца карты';

  @override
  String get fieldCardNumber => 'Номер карты';

  @override
  String get fieldExpiryMMYY => 'Срок действия (ММ/ГГ)';

  @override
  String get fieldCvvCvc => 'CVV/CVC';

  @override
  String get fieldPin => 'PIN';

  @override
  String get fieldIssuingBank => 'Банк-эмитент';

  @override
  String get fieldFullName => 'Полное имя';

  @override
  String get fieldDateOfBirth => 'Дата рождения';

  @override
  String get fieldNationality => 'Национальность';

  @override
  String get fieldPassportNumber => 'Номер паспорта';

  @override
  String get fieldPassportExpiry => 'Срок действия паспорта';

  @override
  String get fieldNationalIdSsn => 'ID-номер / SSN';

  @override
  String get fieldDriversLicense => 'Водительское удостоверение';

  @override
  String get fieldAddress => 'Адрес';

  @override
  String get fieldPhone => 'Телефон';

  @override
  String get fieldEmail => 'Электронная почта';

  @override
  String get fieldNote => 'Примечание';

  @override
  String get fieldBankName => 'Название банка';

  @override
  String get fieldAccountHolder => 'Владелец счета';

  @override
  String get fieldAccountNumber => 'Номер счета';

  @override
  String get fieldRoutingSortCode => 'Код банка / Sort Code';

  @override
  String get fieldIban => 'IBAN';

  @override
  String get fieldSwiftBic => 'SWIFT / BIC';

  @override
  String get fieldAccountType => 'Тип счета';

  @override
  String get fieldProductName => 'Название продукта';

  @override
  String get fieldLicenseKey => 'Лицензионный ключ';

  @override
  String get fieldRegisteredTo => 'Зарегистрировано на';

  @override
  String get fieldPurchaseDate => 'Дата покупки';

  @override
  String get fieldExpiryRenewalDate => 'Дата окончания / продления';

  @override
  String get fieldDownloadUrl => 'URL загрузки';

  @override
  String get fieldRegistrationEmail => 'E-mail регистрации';

  @override
  String get titleRequired => 'Введите название';

  @override
  String newTypeTitle(String typeLabel) {
    return 'Новая запись: $typeLabel';
  }

  @override
  String editItemTitle(String title) {
    return 'Изменить: $title';
  }

  @override
  String get save => 'Сохранить';

  @override
  String typeNameHint(String typeLabel) {
    return 'Название ($typeLabel)';
  }

  @override
  String get titleSectionLabel => 'Название';

  @override
  String get fieldsSectionLabel => 'Поля';

  @override
  String get encryptedStorageHint =>
      'Все поля хранятся зашифрованными внутри контейнера.';

  @override
  String copiedSuffix(String fieldLabel) {
    return '$fieldLabel: скопировано';
  }

  @override
  String get copy => 'Копировать';

  @override
  String get failedToSaveCheckMounted =>
      'Не удалось сохранить — контрольный контейнер всё ещё подключён';

  @override
  String get discardChangesTitle => 'Отменить изменения?';

  @override
  String get discardChangesMessage =>
      'Ваши несохраненные изменения будут потеряны.';

  @override
  String get discard => 'Не сохранять';

  @override
  String get keepEditing => 'Продолжить редактирование';

  @override
  String get deleteItemTitle => 'Удалить запись?';

  @override
  String deleteItemMessage(String title) {
    return '«$title» будет навсегда удалено из хранилища.';
  }

  @override
  String get removeFromBookmarks => 'Удалить из закладок';

  @override
  String get edit => 'Изменить';

  @override
  String labelCopiedToClipboard(String label) {
    return '$label: скопировано в буфер обмена';
  }

  @override
  String get noFieldsFilledIn =>
      'Поле не заполнено.\nНажмите Edit, чтобы добавить детали.';

  @override
  String get sectionLabelDetails => 'Подробности';

  @override
  String get sectionLabelInfo => 'Сведения';

  @override
  String get metaLabelType => 'Тип';

  @override
  String get metaLabelCreated => 'Создано';

  @override
  String get metaLabelModified => 'Изменено';

  @override
  String copyFieldTooltip(String fieldLabel) {
    return 'Копировать: $fieldLabel';
  }

  @override
  String get readOnlyCantAddItemsTooltip =>
      'Только для чтения — нельзя добавлять элементы';

  @override
  String get extractArchive => 'Распаковать архив';

  @override
  String get verbArchive => 'Архивировать';

  @override
  String get verbArchived => 'Заархивировано';

  @override
  String get verbExtracted => 'Извлечено';

  @override
  String get verbArchiving => 'Архивация';

  @override
  String get verbExtracting => 'Извлечение';

  @override
  String get fileOpExtractingArchive => 'Извлечение архива...';

  @override
  String fileOpExtractingArchiveName(String name) {
    return 'Распаковка $name…';
  }

  @override
  String fileOpArchivingBytes(String bytes) {
    return 'Архивация… ($bytes)';
  }

  @override
  String get newItemTooltip => 'Новая запись';

  @override
  String get camera => 'Камера';

  @override
  String get importFiles => 'Импорт файлов';

  @override
  String get importFolder => 'Импорт папки';

  @override
  String get secureItem => 'Защищённая запись';

  @override
  String get appNameVaultExplorer => 'Vault Explorer';

  @override
  String get appNameZipExplorer => 'Archive Explorer';

  @override
  String get archiveExplorerPermissionTitle => 'Нужен доступ к хранилищу';

  @override
  String get archiveExplorerGrantAccess => 'Дать доступ';

  @override
  String get fileAssocInAppTextEditor => 'Встроенный текстовый редактор';

  @override
  String get fileAssocInAppMediaViewer => 'Встроенный просмотр медиа';

  @override
  String fileAssocAppPrefix(String name) {
    return 'Приложение: $name';
  }

  @override
  String get fileAssocExternalApp => 'Внешнее приложение';

  @override
  String get appSettingsTitle => 'Настройки приложения';

  @override
  String get sectionSecurityPrivacy => 'Безопасность и конфиденциальность';

  @override
  String get sectionAppearanceInterface => 'Внешний вид и интерфейс';

  @override
  String get sectionVaultFileHandling => 'Хранилища и работа с файлами';

  @override
  String get masterPasswordTitle => 'Мастер-пароль';

  @override
  String get masterPasswordActiveSubtitle =>
      'Активен — выключите переключатель, чтобы удалить';

  @override
  String get newPasswordLabel => 'Новый пароль';

  @override
  String get masterPasswordFieldLabel => 'Мастер-пароль';

  @override
  String get confirmPasswordLabel => 'Подтвердить пароль';

  @override
  String get setPassword => 'Установить пароль';

  @override
  String get biometricUnlockTitle => 'Разблокировка по биометрии';

  @override
  String get autoLockContainersTitle => 'Автоблокировка контейнеров';

  @override
  String get autoLockContainersSubtitle =>
      'Блокировать открытые хранилища при бездействии';

  @override
  String get autoLockTimeoutLabel => 'Тайм-аут автоблокировки';

  @override
  String get immediately => 'Сразу';

  @override
  String nMinutes(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count минуты',
      many: '$count минут',
      few: '$count минуты',
      one: '$count минута',
    );
    return '$_temp0';
  }

  @override
  String nHours(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count часа',
      many: '$count часов',
      few: '$count часа',
      one: '$count час',
    );
    return '$_temp0';
  }

  @override
  String get customDurationOption => 'Другое…';

  @override
  String get customDurationDialogTitle => 'Своё время';

  @override
  String get sessionOnlyVaultsTitle => 'Не сохранять список хранилищ';

  @override
  String get sessionOnlyVaultsSubtitle =>
      'Храните хранилища, которые вы добавляете или открываете, только до тех пор, пока не закроете приложение; ничего, что их идентифицирует, не записывается на диск.';

  @override
  String get closeToTrayTitle => 'Сворачивать в трей при закрытии';

  @override
  String get closeToTraySubtitle =>
      'Закрытие окна скрывает приложение в системном лотоке вместо выхода. Используйте меню, чтобы бросить.';

  @override
  String get trayMenuShow => 'Показать VaultExplorer';

  @override
  String get trayMenuQuit => 'Выйти';

  @override
  String get blockScreenshotsTitle => 'Запретить снимки экрана';

  @override
  String get blockScreenshotsSubtitle =>
      'Предотвратить скриншоты и скрывать содержимое в списке недавних приложений';

  @override
  String get blockScreenshotsSubtitleDesktop =>
      'Предотвращение скриншотов и записей экрана';

  @override
  String get scramblePinPadTitle => 'Перемешивать цифры PIN-кода';

  @override
  String get scramblePinPadSubtitle =>
      'Менять порядок цифр при вводе PIN-кода для разблокировки';

  @override
  String get hidePatternTraceTitle => 'Скрывать след графического ключа';

  @override
  String get hidePatternTraceSubtitle =>
      'Не показывать линии и точки при вводе графического ключа';

  @override
  String get keepVaultsRunningInBackgroundTitle =>
      'Поддерживать работу хранилищ в фоне';

  @override
  String get keepVaultsRunningInBackgroundSubtitle =>
      'Ключи хранятся в памяти до блокировки.';

  @override
  String get lightModeTitle => 'Облегчённый режим (освобождать память в фоне)';

  @override
  String get lightModeSubtitle =>
      'Освобождает память, закрывая интерфейс приложения, когда оно находится в фоновом режиме в течение выбранного времени. Повторное открытие занимает некоторое время, и несохраненные правки теряются.';

  @override
  String get lightModeDelayLabel => 'Закрывать интерфейс через';

  @override
  String get lightModeStatusReady =>
      'Готовы: интерфейс закроется после выбранного времени в фоновом режиме.';

  @override
  String get lightModeStatusScreenLock =>
      'Не действует: разблокированное хранилище блокируется после бездействия, а для этого нужен интерфейс. Выберите для его автозакрытия «Никогда» или «Только блокировка экрана» либо для автоблокировки приложения — «Только блокировка экрана» или «Сразу».';

  @override
  String get lightModeStatusKeepRunning =>
      'Не действует: включите «Держать хранилища в фоне» (или откройте хранилище другим приложениям), чтобы разблокированные хранилища оставались доступны.';

  @override
  String get lightModeStatusUsb =>
      'Не действует: разблокировано USB-хранилище.';

  @override
  String get lightModeStatusBusy =>
      'Не активен прямо сейчас: файловая операция, воспроизведение мультимедиа или запись в процессе.';

  @override
  String get memoryProfileTitle => 'Использование памяти';

  @override
  String get memoryProfileSubtitle =>
      'Низкие настройки освобождают память, но чаще перезагружают изображения. Авто выбирает уровень с вашего устройства.';

  @override
  String get memoryProfileAuto => 'Авто';

  @override
  String get memoryProfileLow => 'Низкое';

  @override
  String get memoryProfileBalanced => 'Среднее';

  @override
  String get memoryProfileHigh => 'Высокое';

  @override
  String get notificationPermissionDeniedMessage =>
      'Разрешение на уведомление отклонено. Хранилища остаются открытыми, но уведомление не отображается.';

  @override
  String get discreteModeTitle => 'Режим маскировки';

  @override
  String get discreteModeActiveSubtitle =>
      'Active — приложение в настоящее время выглядит как Archive Explorer';

  @override
  String get discreteModeInactiveSubtitle =>
      'Замаскировать приложение под браузер ZIP-архивов на главном экране';

  @override
  String get enableDiscreteModeTitle => 'Включить режим маскировки?';

  @override
  String get disableDiscreteModeTitle => 'Отключить режим маскировки?';

  @override
  String get enableDiscreteModeMessage =>
      'Иконка приложения и изменение имени на «Archive Explorer», браузер ZIP-архивов и экстрактор.\n\nЧтобы открыть хранилище, держите название в течение 2 секунд.';

  @override
  String get disableDiscreteModeMessage =>
      'Иконка и имя меняются на «Vault Explorer».';

  @override
  String get enable => 'Включить';

  @override
  String get disable => 'Отключить';

  @override
  String get discreteModeEnabledSnack =>
      'Режим маскировки включен. Приложение закроется — вновь откроет его с новой иконки.';

  @override
  String get discreteModeDisabledSnack =>
      'Маск-режим отключен. Приложение закроется — вновь откроет его с новой иконки.';

  @override
  String get failedToChangeDiscreteMode => 'Не удалось изменить режим маски';

  @override
  String get cacheDerivedKeysTitle => 'Кэшировать производные ключи';

  @override
  String get cacheDerivedKeysSubtitle =>
      'Хранить производный ключ в Keystore для быстрой разблокировки';

  @override
  String get appThemeLabel => 'Тема приложения';

  @override
  String get systemDefault => 'Как в системе';

  @override
  String get lightTheme => 'Светлая тема';

  @override
  String get darkTheme => 'Темная тема';

  @override
  String get useMaterialYouTitle => 'Использовать Material You';

  @override
  String get useMaterialYouSubtitle =>
      'Совместите цвета приложений с обоями (Android 12+)';

  @override
  String get sortContainersByLabel => 'Сортировка контейнеров';

  @override
  String get autoOpenOnUnlockTitle => 'Автооткрытие при разблокировке';

  @override
  String get autoOpenOnUnlockActiveSubtitle =>
      'Автоматическое открытие после разблокировки хранилища';

  @override
  String get autoOpenOnUnlockInactiveSubtitle =>
      'Только разблокировать и остаться на главном экране';

  @override
  String get enableJsHtmlTitle => 'Включить JavaScript при просмотре HTML';

  @override
  String get jsEnabledSubtitle => 'JavaScript для локальных HTML-файлов';

  @override
  String get jsDisabledSubtitle =>
      'JavaScript отключен для локальных HTML-файлов';

  @override
  String get fastStorageAccessTitle => 'Быстрый доступ к памяти';

  @override
  String get fastStorageAccessGrantedSubtitle =>
      'Доступ ко всем файлам (максимальная скорость)';

  @override
  String get fastStorageAccessNotGrantedSubtitle =>
      'Предоставление доступа ко всем файлам в настройках системы для оптимальной скорости';

  @override
  String get showStorageLocationsTitle =>
      'Показать места хранения в боковой панели';

  @override
  String get showStorageLocationsSubtitle =>
      'Покажите локальное хранилище и дополнительные места. Для доступа к локальной памяти требуется разрешение «Все файлы».';

  @override
  String get localStorageCardTitle => 'Локальное хранилище';

  @override
  String get enableFastStorageAccessTitle =>
      'Возможность быстрого доступа к хранению';

  @override
  String get enableFastStorageAccessMessage =>
      'Доступ ко всем файлам обеспечивает прямые операции с файлами и ускоряет папочные хранилища.';

  @override
  String get disableStorageAccessTitle => 'Отключить доступ к памяти';

  @override
  String get disableStorageAccessMessage =>
      'Android требует отключения доступа ко всем файлам в настройках системы. Открытые настройки?';

  @override
  String get enableStoragePermissionLegacyTitle => 'Разрешить доступ к памяти';

  @override
  String get enableStoragePermissionLegacyMessage =>
      'Разрешение на хранение позволяет выполнять прямые операции с файлами и ускоряет папочные хранилища. Android попросит вас подтвердить это.';

  @override
  String get disableStoragePermissionLegacyMessage =>
      'Android требует отключения разрешения на хранение в настройках системы. Открытые настройки?';

  @override
  String get openSettings => 'Открыть настройки';

  @override
  String get useThisPasswordButton => 'Использовать этот пароль';

  @override
  String get quickPasswordGeneratorSheetTitle => 'Генератор паролей';

  @override
  String get androidFileProviderTitle => 'Доступ из других приложений';

  @override
  String get androidFileProviderSubtitle =>
      'Показывать открытые контейнеры в стандартном выборе файлов Android';

  @override
  String get thumbnailCachingDefaultLabel =>
      'Кэширование миниатюр (по умолчанию)';

  @override
  String get thumbnailQualityDefaultLabel =>
      'Качество миниатюры (по умолчанию)';

  @override
  String get fileAssociationsHeader => 'Ассоциации файлов';

  @override
  String get noFileAssociationsYet => 'Никаких сохраненных ассоциаций файлов.';

  @override
  String get defaultActionsHeader =>
      'Действия по умолчанию при открытии нестандартных файлов:';

  @override
  String get removeAssociationTooltip => 'Удалить ассоциацию';

  @override
  String get sectionBackupRestore => 'Резервное копирование';

  @override
  String get exportSettingsTitle => 'Экспорт настроек';

  @override
  String get exportSettingsSubtitle =>
      'Сохранить приложение, файловый менеджер, медиаплеер и настройки текстового редактора в файл. Скины необязательно.';

  @override
  String get importSettingsTitle => 'Импорт настроек';

  @override
  String get importSettingsSubtitle =>
      'Восстановить приложение, файловый менеджер, медиаплеер и настройки текстового редактора из файла';

  @override
  String get importSettingsConfirmTitle => 'Импортировать настройки?';

  @override
  String get importSettingsConfirmMessage =>
      'Замените настройки вашего приложения. Скины и макет сохранены. Его нельзя отменить.';

  @override
  String get exportSettingsOnlyTitle => 'Только настройки';

  @override
  String get exportSettingsOnlySubtitle =>
      'Приложение, файловый менеджер, медиаплеер и настройки текстового редактора';

  @override
  String get exportSettingsWithSkinsTitle => 'Настройки и темы оформления';

  @override
  String get exportSettingsWithSkinsSubtitle =>
      'Также сохраняет ваши пользовательские темы оформления';

  @override
  String get importSettingsConfirmFullMessage =>
      'Заменяет ваше приложение, файловый менеджер, медиаплеер и настройки текстового редактора, включая макет. Скины хранятся. Его нельзя отменить.';

  @override
  String get importSettingsConfirmFullSkinsMessage =>
      'Заменяет ваше приложение, файловый менеджер, медиаплеер и настройки текстового редактора, включая макет, и добавляет скины этого файла. Скины, которые у вас уже есть, заменены. Его нельзя отменить.';

  @override
  String get exportSettingsSuccessMessage => 'Настройки экспортированы';

  @override
  String get importSettingsSuccessMessage => 'Настройки импортированы';

  @override
  String get exportSettingsErrorMessage =>
      'Не удалось экспортировать настройки';

  @override
  String get importSettingsInvalidFileMessage =>
      'Этот файл не является действительным экспортом настроек';

  @override
  String get sectionDebug => 'Отладка';

  @override
  String get debugLoggingTitle => 'Журналирование (логи)';

  @override
  String get debugLoggingSubtitle =>
      'Запись подробных диагностических журналов для контейнерных операций';

  @override
  String get logcatTitle => 'Журнал событий (логи)';

  @override
  String get logcatSubtitle => 'Просмотр и сохранение журналов устройств';

  @override
  String logcatSavedMessage(String path) {
    return 'Журнал сохранён: $path';
  }

  @override
  String get logcatSaveErrorMessage => 'Не удалось сохранить лог';

  @override
  String get logcatCopiedMessage => 'Лог скопирован в буфер обмена';

  @override
  String get logcatUnavailableMessage =>
      'Logcat не доступен на этом устройстве';

  @override
  String get logcatEmptyMessage => 'Ожидание записей журнала…';

  @override
  String get logcatClearTooltip => 'Очистить журнал';

  @override
  String get logcatSaveTooltip => 'Сохранить журнал';

  @override
  String get logcatFilterAppOnly => 'Только приложение';

  @override
  String get logcatFilterAll => 'Все журналы';

  @override
  String get logcatSearchHint => 'Поиск в журнале…';

  @override
  String get logcatClearedMessage => 'Журнал очищен';

  @override
  String get logcatCopyTooltip => 'Копировать журнал';

  @override
  String get retryButton => 'Повторить';

  @override
  String get aboutAppTitle => 'О VaultExplorer';

  @override
  String get failedToSaveSettings => 'Не удалось сохранить настройки';

  @override
  String get masterPasswordSetSnack => 'Мастер-пароль установлен';

  @override
  String get passwordCannotBeEmpty => 'Пароль не может быть пустым';

  @override
  String get atLeast4CharsRequired => 'Требуется не менее 4 символов';

  @override
  String get passwordsDoNotMatch => 'Пароли не совпадают';

  @override
  String get failedToHashPassword =>
      'Не удалось хешировать пароль — пожалуйста, попробуйте еще раз';

  @override
  String get languageLabel => 'Язык интерфейса';

  @override
  String get biometricNotAvailable =>
      'Биометрические данные недоступны на этом устройстве';

  @override
  String get biometricsChangedFallbackMessage =>
      'Биометрия устройства изменилась, поэтому биометрическая разблокировка была отключена. Используйте свой пароль.';

  @override
  String get unlockVaultExplorerReason => 'Разблокировать VaultExplorer';

  @override
  String biometricErrorWithCode(String code) {
    return 'Ошибка биометрии: $code';
  }

  @override
  String tooManyFailedAttempts(num seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds секунды',
      many: '$seconds секунд',
      few: '$seconds секунды',
      one: '$seconds секунду',
    );
    return 'Слишком много неудачных попыток. Повторите через $_temp0.';
  }

  @override
  String get enterMasterPasswordPrompt => 'Введите мастер-пароль';

  @override
  String incorrectPasswordLockedFor(int seconds, num attempts) {
    String _temp0 = intl.Intl.pluralLogic(
      attempts,
      locale: localeName,
      other: '$attempts неудачной попытки',
      many: '$attempts неудачных попыток',
      few: '$attempts неудачные попытки',
      one: '$attempts неудачная попытка',
    );
    return 'Неверный пароль. Блокировка на $seconds с: $_temp0.';
  }

  @override
  String incorrectPasswordAttempts(num attempts) {
    String _temp0 = intl.Intl.pluralLogic(
      attempts,
      locale: localeName,
      other: '$attempts неудачной попытки',
      many: '$attempts неудачных попыток',
      few: '$attempts неудачные попытки',
      one: '$attempts неудачная попытка',
    );
    return 'Неверный пароль ($_temp0).';
  }

  @override
  String get brandNameNoSpace => 'VaultExplorer';

  @override
  String get enterPasswordSubtitle =>
      'Введите свой мастер-пароль, чтобы продолжить';

  @override
  String get masterPasswordFieldLabelTitleCase => 'Мастер-пароль';

  @override
  String get unlock => 'Разблокировать';

  @override
  String get connectAtLeast4Dots => 'Соедините не менее 4 точек';

  @override
  String get patternsDontMatch => 'Паттерны не совпадают — попробуйте снова';

  @override
  String get drawUnlockPatternTitle => 'Нарисуйте графический ключ';

  @override
  String get confirmPatternTitle => 'Подтвердите графический ключ';

  @override
  String get drawSamePatternAgain => 'Нарисуйте тот же шаблон снова';

  @override
  String get enterAtLeast4Digits => 'Введите не менее 4 цифр';

  @override
  String get pinsDontMatch => 'PIN-коды не совпадают - попробуйте еще раз';

  @override
  String get createUnlockPinTitle => 'Создайте PIN-код разблокировки';

  @override
  String get confirmPinTitle => 'Подтвердите свой PIN';

  @override
  String get enterSamePinAgain => 'Введите тот же PIN-код снова';

  @override
  String get enterUnlockPinTitle => 'Введите PIN разблокировки';

  @override
  String get noPinConfiguredMessage =>
      'PIN-код не настроен. Пожалуйста, введите пароль вручную.';

  @override
  String pinLockedForSeconds(int seconds) {
    return 'Слишком много неудачных попыток. Блокировка на $seconds с.';
  }

  @override
  String get initSecureCredsPinMessage =>
      'Создание безопасных учетных данных. Разблокируйте вручную один раз, чтобы разрешить доступ к PIN-коду.';

  @override
  String get setPinButton => 'Установить PIN';

  @override
  String get changePinButton => 'Изменить PIN';

  @override
  String get pinSetupRequiredBeforeSaving =>
      'Настройте PIN-код перед сохранением.';

  @override
  String get pinSetupRequiredAboveBeforeSaving => 'Сначала задайте PIN выше.';

  @override
  String get verifyPinTitle => 'Проверка PIN';

  @override
  String get incorrectPinError => 'Неправильный PIN';

  @override
  String get moreOptionsTooltip => 'Ещё';

  @override
  String get containerAlreadyMounted => 'Этот контейнер уже установлен.';

  @override
  String get noVaultFolderFormatDetected =>
      'Никакого осла. Криптоматор, gocryptfs.conf или cryfs.config в этой папке.';

  @override
  String get savedContainerSettingsNotFound =>
      'Сохраненные настройки для этого контейнера найти не удалось.';

  @override
  String couldNotUpdateContainerLocation(String error) {
    return 'Не удалось обновить расположение контейнера: $error';
  }

  @override
  String filePickerFailed(String error) {
    return 'Ошибка выбора файла: $error';
  }

  @override
  String get passwordOrKeyfilesRequired =>
      'Требуется пароль или ключевые файлы';

  @override
  String get incorrectPasswordOrInvalidVault =>
      'Неверный пароль или повреждённое хранилище';

  @override
  String get incorrectPasswordOrInvalidContainer =>
      'Неверный пароль или повреждённый контейнер';

  @override
  String get decryptingLabel => 'Расшифровка...';

  @override
  String get loadingContainerFromStorage =>
      'Большие или облачные контейнеры могут занять некоторое время.';

  @override
  String luksKeyslotProgress(int attempted, int total) {
    return 'Проверка слота ключа $attempted из $total…';
  }

  @override
  String get luksKeyslotProgressUnknown => 'Проверка слота ключа…';

  @override
  String bitlockerCredentialProgress(int attempted, int total) {
    return 'Проверка учётных данных $attempted из $total…';
  }

  @override
  String get bitlockerCredentialProgressUnknown => 'Проверка учётных данных…';

  @override
  String veracryptAlgoProgress(String algo, String slotName) {
    return 'Проверка $algo ($slotName)…';
  }

  @override
  String get mountContainerTitle => 'Смонтировать контейнер';

  @override
  String formatContainerLabel(String format) {
    return 'Контейнер $format';
  }

  @override
  String formatVaultLabel(String format) {
    return 'Хранилище $format';
  }

  @override
  String get encryptedContainerLabel => 'Зашифрованный контейнер';

  @override
  String get tapToSelectVaultFolder =>
      'Нажмите, чтобы выбрать папку хранилища…';

  @override
  String get tapToSelectContainerFile =>
      'Нажмите, чтобы выбрать файл контейнера...';

  @override
  String get containerMissingTitle => 'Контейнер не найден';

  @override
  String get containerMissingExplanation =>
      'Контейнер был перемещен или удален, или его хранилище отключено.';

  @override
  String get retryButtonLabel => 'Повторить';

  @override
  String get locateFileButtonLabel => 'Указать файл';

  @override
  String get usePasswordButtonLabel => 'Ввести пароль';

  @override
  String get authenticateButtonLabel => 'Подтвердить личность';

  @override
  String get usePasswordInsteadButtonLabel => 'Ввести пароль';

  @override
  String get usingSavedPasswordTooltip => 'Используется сохранённый пароль';

  @override
  String get luksKeyfileReplacesPasswordNote =>
      'Для контейнеров LUKS ключевой файл заменяет пароль.';

  @override
  String get readOnlyModeContainerSubtitle =>
      'Монтаж без внесения изменений в этот контейнер';

  @override
  String get rememberContainerLabel => 'Запомнить контейнер';

  @override
  String get rememberContainerSubtitle =>
      'Закрепить контейнер на главном экране';

  @override
  String get cancelUnlockButtonLabel => 'Отменить разблокировку';

  @override
  String get biometricSubjectContainer => 'контейнер';

  @override
  String get biometricSubjectUsbDrive => 'USB-диск';

  @override
  String get usbNoSavedCredentialsMessage =>
      'Сохраненный пароль не найден. Пожалуйста, введите его вручную.';

  @override
  String get decryptingDriveLabel => 'Расшифровка диска...';

  @override
  String reconnectUsbDriveTitle(String label) {
    return 'Переподключите «$label»';
  }

  @override
  String get unlockUsbDriveTitle => 'Разблокировать USB-диск';

  @override
  String get noUsbStorageDetectedTitle => 'USB-накопитель не найден';

  @override
  String authenticateToUnlockPrompt(String subject) {
    return 'Подтвердите личность, чтобы разблокировать $subject';
  }

  @override
  String get noPatternConfiguredMessage =>
      'Графический ключ не задан. Введите пароль вручную.';

  @override
  String patternLockedForSeconds(int seconds) {
    return 'Слишком много неудачных попыток. Блокировка на $seconds с.';
  }

  @override
  String get initSecureCredsBiometricMessage =>
      'Настройка защищённых учётных данных. Один раз разблокируйте вручную, чтобы включить биометрию.';

  @override
  String get initSecureCredsPatternMessage =>
      'Настройка защищённых учётных данных. Один раз разблокируйте вручную, чтобы включить графический ключ.';

  @override
  String get mountExistingContainerTitle =>
      'Смонтировать существующий контейнер';

  @override
  String get mountUsbDriveTitle => 'Смонтировать USB-диск';

  @override
  String get mountUsbDriveSubtitle =>
      'Разблокируйте контейнер на флэш-накопителе OTG';

  @override
  String get formatUsbDriveTitle => 'Форматировать USB-накопитель';

  @override
  String get formatUsbDriveSubtitle =>
      'Стереть диск и создать на нем новый зашифрованный контейнер';

  @override
  String get createNewContainerTitle => 'Создать новый контейнер';

  @override
  String get lockBeforeRemovingWarning =>
      'Заблокируйте контейнер перед его удалением.';

  @override
  String get settingsTooltip => 'Настройки';

  @override
  String get addVaultFabLabel => 'Добавить хранилище';

  @override
  String removedLabelUndo(String label) {
    return '«$label» удалено';
  }

  @override
  String get undo => 'Отменить';

  @override
  String get pdfViewerNoSourceProvided => 'Источник PDF не указан.';

  @override
  String get pdfViewerFileEmpty => 'PDF файл пустой или нечитаемый.';

  @override
  String get pdfViewerNoDocumentLoaded => 'PDF-документ не загружен.';

  @override
  String get add => 'Добавить';

  @override
  String get reset => 'Сбросить';

  @override
  String couldNotExpose(String name) {
    return 'Не удалось открыть доступ к «$name».';
  }

  @override
  String nowAvailableToOtherApps(String name) {
    return '«$name» теперь доступно другим приложениям.';
  }

  @override
  String couldNotUnmount(String name) {
    return 'Не удалось размонтировать «$name».';
  }

  @override
  String pinnedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Закреплено $count элемента',
      many: 'Закреплено $count элементов',
      few: 'Закреплено $count элемента',
      one: 'Закреплён $count элемент',
    );
    return '$_temp0';
  }

  @override
  String unpinnedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Откреплено $count элемента',
      many: 'Откреплено $count элементов',
      few: 'Откреплено $count элемента',
      one: 'Откреплён $count элемент',
    );
    return '$_temp0';
  }

  @override
  String get readOnlyThumbnailWarning =>
      'Монтаж только для чтения — миниатюры показывают, но не сохраняются в контейнере на этой сессии.';

  @override
  String failedLoadingFolder(String type) {
    return 'Не удалось загрузить папку: $type';
  }

  @override
  String failedToReadArchive(String type) {
    return 'Не удалось прочитать архив: $type';
  }

  @override
  String get archivePasswordPromptTitle => 'Защищено паролем';

  @override
  String get archivePasswordPromptMessage =>
      'Защищенный паролем архив. Введите пароль, чтобы просмотреть его.';

  @override
  String get failedToReadFileFromArchive =>
      'Не удалось прочитать файл из архива';

  @override
  String failedToExtractFile(String type) {
    return 'Не удалось извлечь файл: $type';
  }

  @override
  String get failedToReadSecureItem => 'Не удалось прочитать безопасный пункт';

  @override
  String get openFileDialogTitle => 'Открыть файл';

  @override
  String chooseHowToOpen(String name) {
    return 'Как открыть «$name»:';
  }

  @override
  String get openAsEllipsis => 'Открыть как…';

  @override
  String get chooseFileTypeToOpenAs => 'Выберите тип файла для открытия как';

  @override
  String alwaysRememberChoiceExt(String ext) {
    return 'Запомнить выбор для файлов .$ext';
  }

  @override
  String get alwaysRememberChoiceNoExt =>
      'Всегда помните о выборе файлов без расширения';

  @override
  String get openAsDialogTitle => 'Открыть как';

  @override
  String get mimeTypeText => 'Текст';

  @override
  String get mimeTypeImage => 'Изображение';

  @override
  String get mimeTypeVideo => 'Видео';

  @override
  String get mimeTypeAudio => 'Аудио';

  @override
  String get mimeTypeArchive => 'архив';

  @override
  String get mimeTypeOther => 'Другое';

  @override
  String get scanningSubfoldersForMedia => 'Поиск медиа в подпапках…';

  @override
  String get noMediaFilesFoundRecursive =>
      'Никаких мультимедийных файлов, найденных в этой папке или ее подпапках';

  @override
  String failedToScanSubfolders(String error) {
    return 'Не удалось просканировать подпапки: $error';
  }

  @override
  String scanningSubfoldersForMediaProgress(int count) {
    return 'Поиск медиа в подпапках… проверено: $count';
  }

  @override
  String get mediaScanCancelled => 'Сканирование медиа отменено';

  @override
  String get mediaScanLimitReached =>
      'Сканирование остановлено после большого числа папок. Медиа не найдены.';

  @override
  String get noAppFoundForFileType =>
      'Не найдено приложение для этого типа файлов';

  @override
  String couldNotOpenFile(String name) {
    return 'Не удалось открыть «$name»';
  }

  @override
  String get couldNotShareFiles => 'Не могу поделиться выбранными файлами';

  @override
  String get readOnlyCantMove =>
      'Контейнер только для чтения - предметы не могут быть перемещены.';

  @override
  String get readOnlyCantPaste =>
      'Контейнер только для чтения — предметы не могут быть вставлены.';

  @override
  String get clipboardSourceInvalid => 'Источник Clipboard недействителен';

  @override
  String get crossContainerPasteNotConfigured =>
      'Кросс-контейнерная паста не настроена.';

  @override
  String get crossContainerPasteRequiresBothMounted =>
      'Оба контейнера должны быть установлены для вставки между ними.';

  @override
  String get readOnlyCantDelete =>
      'Контейнер только для чтения — элементы не могут быть удалены.';

  @override
  String exportedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Экспортировано $count файла',
      many: 'Экспортировано $count файлов',
      few: 'Экспортировано $count файла',
      one: 'Экспортирован $count файл',
    );
    return '$_temp0';
  }

  @override
  String get exportCancelledOrFailed => 'Экспорт отменен или провален';

  @override
  String get deleteOriginalTitle => 'Удалить оригинал?';

  @override
  String get deleteOriginalFolderMessage =>
      'Импортировано. Удалите оригинальную папку с вашего устройства?';

  @override
  String get deleteOriginalFilesMessage =>
      'Импортировано. Удалите исходные файлы с вашего устройства?';

  @override
  String get keepOriginal => 'Сохранить оригинал';

  @override
  String get deleteOriginalButton => 'Удалить оригинал';

  @override
  String deletedOriginalCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Удалено $count оригинала',
      many: 'Удалено $count оригиналов',
      few: 'Удалено $count оригинала',
      one: 'Удалён $count оригинал',
    );
    return '$_temp0';
  }

  @override
  String get couldNotDeleteOriginals =>
      'Не удалось безопасно удалить оригиналы';

  @override
  String get videoCapturedEncrypted => 'Видео сохранено';

  @override
  String get photoCapturedEncrypted => 'Фото сохранено';

  @override
  String cameraCaptureFailed(String type) {
    return 'Ошибка съёмки: $type';
  }

  @override
  String extractAllFilesToFolder(String folder) {
    return 'Извлечь все файлы в папку «$folder»?';
  }

  @override
  String get extract => 'Извлечь';

  @override
  String extractedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Извлечено $count файла',
      many: 'Извлечено $count файлов',
      few: 'Извлечено $count файла',
      one: 'Извлечён $count файл',
    );
    return '$_temp0';
  }

  @override
  String failedToExtractGeneric(String type) {
    return 'Не удалось извлечь: $type';
  }

  @override
  String get archiveSelectionAction => 'Архивировать';

  @override
  String get createArchiveTitle => 'Создать архив';

  @override
  String failedToArchiveGeneric(String type) {
    return 'Не удалось создать архив: $type';
  }

  @override
  String get createArchiveEncryptFilenames => 'Шифровать имена файлов';

  @override
  String get closeSearchTooltip => 'Закрыть поиск';

  @override
  String get searchInThisFolderTooltip => 'Поиск в этой папке';

  @override
  String get playMediaHereTooltip => 'Воспроизвести медиа отсюда';

  @override
  String get rootFolderLabel => 'Корень';

  @override
  String folderPickerFailed(String error) {
    return 'Ошибка выбора папки: $error';
  }

  @override
  String get addAVaultTitle => 'Добавить хранилище';

  @override
  String get selectEmptyDestinationFolderFirst =>
      'Сначала выберите пустую папку назначения';

  @override
  String get passwordRequired => 'Требуется пароль';

  @override
  String get vaultCreatedSuccessfully => 'Успешно созданное хранилище.';

  @override
  String get vaultCreationFailedEmptyFolder =>
      'Создание хранилища провалилось — папка должна быть пустой.';

  @override
  String get unknownErrorOccurred => 'Неизвестная ошибка';

  @override
  String get containerNameRequired => 'Требуется название контейнера';

  @override
  String get enterValidSizeGreaterThanZero =>
      'Введите действительный размер больше 0';

  @override
  String get passwordOrKeyfileRequired =>
      'Требуется пароль или хотя бы один файл ключа.';

  @override
  String get standardVolumePasswordsDoNotMatch =>
      'Пароли обычного тома не совпадают';

  @override
  String get hiddenVolumePasswordsDoNotMatch =>
      'Пароли скрытого тома не совпадают';

  @override
  String get containerFileCreatedSuccessfully =>
      'Контейнерный файл создан успешно.';

  @override
  String get containerCreationCancelledOrFailed =>
      'Создание контейнера отменено или не удалось.';

  @override
  String insufficientSpaceForContainer(String needed, String available) {
    return 'Недостаточно места. Нужно $needed, доступно $available.';
  }

  @override
  String get vaultKindContainerFile => 'Файл контейнера';

  @override
  String get vaultKindFolderVault => 'Хранилище папок';

  @override
  String get formatFileSystemLabel => 'Формат файловой системы';

  @override
  String get containerFormatLabel => 'Формат контейнера';

  @override
  String get fileNameLabel => 'Имя файла';

  @override
  String get containerSizeLabel => 'Размер контейнера';

  @override
  String get unitLabel => 'Единица';

  @override
  String get passwordFieldLabel => 'Пароль';

  @override
  String get confirmPasswordFieldLabelTitleCase => 'Подтвердите пароль';

  @override
  String get hiddenVolumeHeader => 'Скрытый том';

  @override
  String get createHiddenVolumeToggleTitle => 'Создать скрытый том';

  @override
  String get createInvisibleSecondaryVolume =>
      'Создание невидимого вторичного тома';

  @override
  String get setOuterPasswordFirstToEnable =>
      'Сначала установите внешний пароль или ключевые файлы, чтобы включить';

  @override
  String get hiddenPasswordLabel => 'Скрытый пароль';

  @override
  String get confirmHiddenPasswordLabel => 'Подтвердите скрытый пароль';

  @override
  String get hiddenSizeLabel => 'Скрытый размер';

  @override
  String get unitMbMegabytes => 'МБ (мегабайт)';

  @override
  String get unitGbGigabytes => 'GB (гигабайт)';

  @override
  String get hiddenFileSystemLabel => 'Скрытая файловая система';

  @override
  String get vaultFormatLabel => 'Формат хранилища';

  @override
  String get gocryptfsCipherLabel => 'Шифр содержимого';

  @override
  String get gocryptfsNamesRandomIvOption =>
      'Случайность в папке (по умолчанию)';

  @override
  String get gocryptfsNamesDeterministicOption =>
      'Детерминированный (для синхронизированных папок)';

  @override
  String get cryfsCipherLabel => 'Шифр содержимого';

  @override
  String get cryfsBlockSizeLabel => 'Размер блока';

  @override
  String get destinationFolderLabel => 'Папка назначения';

  @override
  String get selectEmptyFolderLabel => 'Выберите пустую папку';

  @override
  String get tapToChooseVaultLocation =>
      'Нажмите, чтобы выбрать, где будет создан сейф...';

  @override
  String get folderVaultLimitationsNote =>
      'Хранилища папок не поддерживают ключевые файлы, PIM, скрытые тома или шифры VeraCrypt/LUKS.';

  @override
  String get createVaultButton => 'Создать хранилище';

  @override
  String get createContainerButton => 'Создать контейнер';

  @override
  String get vaultCreationInProgressWait =>
      'Создание хранилища продолжается. Пожалуйста, подождите.';

  @override
  String get containerCreationInProgressWait =>
      'Создание контейнеров продолжается. Пожалуйста, подождите.';

  @override
  String get createEncryptedVaultTitle => 'Создать зашифрованное хранилище';

  @override
  String get createEncryptedContainerTitle => 'Создать зашифрованный контейнер';

  @override
  String get unitMbShort => 'МБ';

  @override
  String get unitGbShort => 'ГБ';

  @override
  String get couldNotReadDriveCapacity =>
      'Не удалось прочитать объем диска — ввести размер вручную.';

  @override
  String get selectUsbDriveFirst => 'Сначала выберите USB-накопитель';

  @override
  String eraseDeviceTitle(String name) {
    return 'Стереть «$name»?';
  }

  @override
  String get eraseDeviceMessage =>
      'Это навсегда стирает все на этом USB-накопителе и заменяет его новым зашифрованным контейнером. Его нельзя отменить.';

  @override
  String get eraseAndCreateButton => 'Стирать и создавать';

  @override
  String get usbPermissionRequiredToContinue =>
      'USB-разрешение необходимо продолжать';

  @override
  String get usbContainerCreatedSnack =>
      'USB-контейнер создан. Для разблокировки нажмите «Смонтировать USB-диск».';

  @override
  String get usbContainerCreationFailed =>
      'Создание USB-контейнера провалилось.';

  @override
  String get formattingErasesEverythingWarning =>
      'Форматирование стирает все на диске.';

  @override
  String get selectUsbDriveLabel => 'Выберите USB-накопитель';

  @override
  String get noUsbStorageDetected => 'Не обнаружено USB-хранилища';

  @override
  String get connectOtgDriveToFormat =>
      'Подключите OTG-накопитель для форматирования';

  @override
  String get refreshListButton => 'Обновить список';

  @override
  String get readyToFormat => 'Готов к форматированию';

  @override
  String get permissionRequired => 'Требуется разрешение';

  @override
  String get readingDriveCapacity => 'Чтение ёмкости диска…';

  @override
  String get mustNotExceedDriveCapacity =>
      'Не должен превышать фактическую мощность привода.';

  @override
  String get quickFormatTitle => 'Быстрое форматирование';

  @override
  String get quickFormatDescription =>
      'Пропускает нулевое наполнение. Быстрее, но старые данные надежно не стираются.';

  @override
  String get eraseAndCreateContainerButton => 'Стирать и создавать контейнеры';

  @override
  String get usbContainerCreationInProgressWait =>
      'Создание контейнеров продолжается. Пожалуйста, подождите.';

  @override
  String get formatUsbDriveScreenTitle => 'Форматировать USB-накопитель';

  @override
  String get playlistTransitionAnimationLabel =>
      'Анимация перехода в плейлисте';

  @override
  String get playlistTransitionSlideLabel => 'Слайд (по умолчанию)';

  @override
  String get playlistTransitionFadeLabel => 'Затухание';

  @override
  String get playlistTransitionZoomLabel => 'Масштабирование';

  @override
  String get playlistTransitionDepthLabel => 'Глубинный стек';

  @override
  String get playlistTransitionCubeLabel => '3D-куб';

  @override
  String get playlistTransitionFlipLabel => '3D-переворот';

  @override
  String get useBackupHeaderToggleTitle => 'Использовать резервный заголовок';

  @override
  String get useBackupHeaderToggleSubtitle =>
      'Использовать резервный заголовок в конце тома, если основной повреждён.';

  @override
  String get keepCurrentOption => 'Оставить текущий';

  @override
  String get toolExpandVolumeSubtitle =>
      'Увеличьте стандартный объем, например, рабочий стол Volume Expander';

  @override
  String get luksToolsExpandNote =>
      'Сначала сделайте резервную копию контейнера. Поддерживаются LUKS1 и LUKS2. NTFS и ext2/3/4 расширяются на месте, FAT и exFAT — нет. Новое место можно заполнить зашифрованными нулями. Ключевой файл заменяет пароль.';

  @override
  String get bitlockerToolsExpandNote =>
      'Сначала сделайте резервную копию контейнера. Метаданные BitLocker будут перезаписаны, чтобы охватить новое место; сначала проверьте на копии. Работает с полностью зашифрованными томами BitLocker (Windows 7+): обычным файлом или внутри фиксированного или динамического VHD/VHDX. Для образов дисков укажите новый общий размер; виртуальный диск и его последний раздел (MBR или GPT) тоже увеличатся, поэтому раздел BitLocker должен быть последним. BitLocker To Go и шифрование только занятого места не поддерживаются. NTFS расширяется на месте, FAT и exFAT — нет. Новое место можно заполнить зашифрованными нулями. Разблокируйте паролем или 48-значным ключом восстановления.';

  @override
  String get bitlockerToolsPasswordLabel => 'Пароль или ключ восстановления';

  @override
  String get toolHiddenInExistingTitle => 'Добавить скрытый том';

  @override
  String get toolHiddenInExistingSubtitle =>
      'Создать скрытый том внутри существующего обычного тома';

  @override
  String get vcToolsNoContainer => 'Не выбран контейнер';

  @override
  String get vcToolsPasswordLabel => 'Пароль тома';

  @override
  String get vcToolsPimLabel => 'PIM (необязательно)';

  @override
  String get vcToolsInitFreeSpace => 'Инициализировать новое пространство';

  @override
  String get vcToolsInitFreeSpaceHint =>
      'Заполняет дополнительное пространство зашифрованными данными, чтобы его нельзя было отличить от остальных. Выключите для быстрого расширения.';

  @override
  String get vcToolsExpandAction => 'Расширить том';

  @override
  String get vcToolsExpandNote =>
      'Контейнер сначала увеличивается, затем файловая система вырастает в новое пространство, где это возможно (NTFS, ext2/3/4). FAT и exFAT не могут расти на месте; их новое пространство остается нераспределенным. Сначала отойди.';

  @override
  String get vcToolsExpandDone => 'Том расширен';

  @override
  String get vcToolsGrowFsToggle => 'Растет и файловая система';

  @override
  String get vcToolsGrowFsToggleHint =>
      'Позволяет NTFS и ext2/3/4 использовать новое пространство сразу, без переформатирования.';

  @override
  String get vcToolsGrowFsOnlyAction => 'Растет только файловая система';

  @override
  String get vcToolsFsGrown =>
      'Файловая система выросла: добавленное пространство готово к использованию.';

  @override
  String get vcToolsFsAlreadyFills => 'Файловая система уже заполняет объем.';

  @override
  String get vcToolsFsUnsupported =>
      'Эту файловую систему (FAT, exFAT) нельзя расширить на месте. Новое место останется нераспределённым до переформатирования; сначала сделайте резервную копию файлов.';

  @override
  String get vcToolsFsBusy =>
      'Файлы всё ещё открыты. Закройте их, заблокируйте том и повторите «Только расширить файловую систему».';

  @override
  String get vcToolsFsNeedsCheck =>
      'Файловая система нуждается в проверке. Запустите Check & Repair, затем используйте «Только вырастить файловую систему».';

  @override
  String get vcToolsFsFailed =>
      'Файловая система не может быть выращена. Сам объем расширен; проверьте и отремонтируйте перед его использованием.';

  @override
  String get vcToolsAnalyzeAction => 'Проверьте свободное пространство';

  @override
  String get vcToolsMaxHidden => 'Максимально возможный скрытый том';

  @override
  String get vcToolsNoRoom =>
      'Нет места для скрытого тома: конец внешнего тома занят.';

  @override
  String get vcToolsHiddenSizeLabel => 'Размер скрытого тома (МиБ)';

  @override
  String get vcToolsHiddenPasswordLabel => 'Пароль скрытого тома';

  @override
  String get vcToolsHiddenConfirmLabel => 'Подтвердите пароль скрытого тома';

  @override
  String get vcToolsHiddenFsLabel => 'Файловая система скрытого тома';

  @override
  String get vcToolsQuickFormat => 'Быстрое форматирование';

  @override
  String get vcToolsCreateHiddenAction => 'Создать скрытый объем';

  @override
  String get vcToolsHiddenDone => 'Скрытый том создан';

  @override
  String get vcToolsHiddenNote =>
      'Скрытый том использует свободное пространство в конце внешнего тома. Всегда устанавливайте внешний том со скрытой защитой объема при записи на него, или скрытый том может быть перезаписан.';

  @override
  String get vcToolsPasswordsDiffer => 'Пароли не совпадают.';

  @override
  String get vcToolsInvalidSize => 'Введите корректный размер.';

  @override
  String get vcToolsCredentialsRequired =>
      'Введите пароль тома или добавьте ключевой файл.';

  @override
  String get readOnlyModeLabel => 'Режим только для чтения';

  @override
  String get alwaysOpenReadOnlyLabel => 'Всегда только для чтения';

  @override
  String get changePasswordTitle => 'Изменить пароль';

  @override
  String get confirmNewPasswordLabel => 'Подтвердите новый пароль';

  @override
  String get mediaDiagnosticsTitle => 'Диагностика медиа';

  @override
  String get textEditorReadOnlyIndicatorLabel => 'только для чтения';

  @override
  String get textEditorCaretScrubberLabel =>
      'Перетащите влево или вправо, чтобы переместить курсор';

  @override
  String get textEditorFindTooltip => 'Найти в файле';

  @override
  String get textEditorFindHint => 'Найти';

  @override
  String get textEditorReplaceHint => 'Заменить';

  @override
  String get textEditorToggleReplaceTooltip => 'Показать замену';

  @override
  String get textEditorPreviousMatchTooltip => 'Предыдущее совпадение';

  @override
  String get textEditorNextMatchTooltip => 'Следующее совпадение';

  @override
  String get textEditorCaseSensitiveTooltip => 'Учитывать регистр';

  @override
  String get textEditorRegexTooltip => 'Регулярное выражение';

  @override
  String get textEditorCloseFindTooltip => 'Закрыть поиск';

  @override
  String get textEditorNoMatches => 'Нет результатов';

  @override
  String get textEditorReplaceAllButton => 'Заменить все';

  @override
  String get textEditorMoreActionsTooltip => 'Другие действия';

  @override
  String get textEditorGoToLineMenuItem => 'Перейти к строке…';

  @override
  String get textEditorGoToStartMenuItem => 'В начало';

  @override
  String get textEditorGoToEndMenuItem => 'В конец';

  @override
  String get textEditorFormatDocumentMenuItem => 'Форматировать документ';

  @override
  String get textEditorMinifyJsonMenuItem => 'Минифицировать JSON';

  @override
  String get textEditorFormatFailedMessage =>
      'Не удалось форматировать файл — сначала проверьте его корректность';

  @override
  String get textEditorGoToLineDialogTitle => 'Перейти к строке';

  @override
  String get textEditorGoToLineFieldLabel => 'Номер строки';

  @override
  String textEditorGoToLineHelperText(int maxLine) {
    return '1–$maxLine';
  }

  @override
  String textEditorGoToLineInvalidNumber(int maxLine) {
    return 'Введите номер строки от 1 до $maxLine';
  }

  @override
  String get goToLineButton => 'Перейти';

  @override
  String selectionBarSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Выбрано $count элемента',
      many: 'Выбрано $count элементов',
      few: 'Выбрано $count элемента',
      one: 'Выбран $count элемент',
    );
    return '$_temp0';
  }

  @override
  String get selectAll => 'Выбрать всё';

  @override
  String get deselectAll => 'Снять выделение';

  @override
  String get layoutModeMasonry => 'Плиточная сетка';

  @override
  String get conflictResolutionTitle => 'Конфликт файлов';

  @override
  String get replaceExistingFile => 'Заменить существующий файл';

  @override
  String get sortContainersModeManual => 'Вручную (перетаскиванием)';

  @override
  String get sortContainersModeUnlockStatus =>
      'Статус разблокировки (сначала разблокированные)';

  @override
  String get sortContainersModeNameAZ => 'Имя (A-Z)';

  @override
  String get sortContainersModeNameZA => 'Имя (Z-A)';

  @override
  String get sortContainersModeNewest => 'Сначала новые';

  @override
  String get sortContainersModeOldest => 'Сначала старые';

  @override
  String get thumbnailCacheAppCacheLabel => 'Кэш приложения';

  @override
  String get thumbnailCacheAppCacheDesc =>
      'Зашифровано в кэше приложения. Быстро; очищается автоматически при нехватке места.';

  @override
  String get thumbnailCacheInContainerLabel => 'Внутри контейнера';

  @override
  String get thumbnailCacheInContainerDesc =>
      'Хранится внутри зашифрованного контейнера. Защищено, но запись медленнее.';

  @override
  String get thumbnailCacheHiddenFolderLabel => 'Скрытая папка';

  @override
  String get thumbnailCacheHiddenFolderDesc =>
      'Хранится в скрытой папке .thumbcache в корне. Не очищается автоматически.';

  @override
  String get thumbnailCacheDisabledLabel => 'Отключено';

  @override
  String get thumbnailCacheDisabledDesc =>
      'Без кэша диска. На каждой нагрузке регенерируются миниатюры.';

  @override
  String get unlockContainerTitle => 'Разблокировать контейнер';

  @override
  String get standardVolumeSlotName => 'Обычный том';

  @override
  String get passwordLabel => 'Пароль';

  @override
  String get unlockVaultButtonLabel => 'Разблокировать хранилище';

  @override
  String get cryfsStorageAccessWarning =>
      'CryFS использует тысячи мелких файлов-блоков. Без прямого доступа к памяти он намного медленнее.';

  @override
  String get folderVaultStorageAccessWarning =>
      'Прямой доступ к памяти отключён. Папочные хранилища могут работать медленнее.';

  @override
  String get unlockDriveButton => 'Разблокировать диск';

  @override
  String get selectAllAction => 'Выбрать всё';

  @override
  String get clearSelectionAction => 'Снять выделение';

  @override
  String get clearSelectionTooltip => 'Снять выделение';

  @override
  String get selectionOptionsTooltip => 'Параметры выделения';

  @override
  String get readOnlyContainerTooltip => 'Контейнер только для чтения';

  @override
  String get moveAction => 'Переместить';

  @override
  String get renameAction => 'Переименовать';

  @override
  String get exportToDeviceAction => 'Экспорт на устройство';

  @override
  String get openWithAppAction => 'Открыть в приложении';

  @override
  String get shareAction => 'Поделиться';

  @override
  String get pinAction => 'Закрепить';

  @override
  String get pinSelectedAction => 'Закрепить выбранное';

  @override
  String get unpinAction => 'Открепить';

  @override
  String get unpinSelectedAction => 'Открепить выбранное';

  @override
  String get documentProviderSettingsMenu => 'Настройки поставщика документов';

  @override
  String get exposeAsDocumentProviderMenu =>
      'Экспозиция как поставщик документов';

  @override
  String get searchInThisFolderHint => 'Поиск в этой папке...';

  @override
  String get clearTooltip => 'Очистить';

  @override
  String get backToDashboardTooltip => 'На главный экран';

  @override
  String get cancelPasteButton => 'Отменить вставку';

  @override
  String get cancelImportButton => 'Отменить импорт';

  @override
  String get continueButton => 'Продолжить';

  @override
  String get skipButton => 'Пропустить';

  @override
  String get keepBothButton => 'Оставить оба';

  @override
  String get clearAllButton => 'Очистить всё';

  @override
  String get autoMountWhenUnlocksTitle =>
      'Монтировать при разблокировке контейнера';

  @override
  String get autoMountWhenUnlocksSubtitle =>
      'Повторите эту папку автоматически в следующий раз.';

  @override
  String get unmountButton => 'Размонтировать';

  @override
  String get filtersMenuItem => 'Фильтры';

  @override
  String get sortOptionsTooltip => 'Варианты сортировки';

  @override
  String get layoutOptionsTooltip => 'Параметры вида';

  @override
  String get lockContainerTooltip => 'Заблокировать контейнер';

  @override
  String get renameTooltip => 'Переименовать';

  @override
  String get cancelUpdatingPasswordTooltip => 'Отменить обновление пароля';

  @override
  String get unlockSettingsButton => 'Разблокировать настройки';

  @override
  String get updateSavedCredentialsButton => 'Обновить сохранённые данные';

  @override
  String get verifyCredentialsTitle => 'Проверить учётные данные';

  @override
  String get verifyButton => 'Проверить';

  @override
  String get displayNameTitle => 'Отображаемое имя';

  @override
  String get containerNameHint => 'Название контейнера';

  @override
  String get deleteFileDialogTitle => 'Удалить файл?';

  @override
  String get deleteFilePermanentWarning =>
      'Это действие является постоянным и не может быть отменено.';

  @override
  String get unsavedChangesTitle => 'Несохранённые изменения';

  @override
  String get unsavedChangesMessage =>
      'Есть несохранённые изменения. Сохранить перед закрытием?';

  @override
  String get discardButton => 'Не сохранять';

  @override
  String get decryptingFileContent => 'Расшифровка содержимого файла...';

  @override
  String get cannotOpenFile => 'Не удалось открыть файл';

  @override
  String get changesSavedSuccessfully => 'Изменения успешно сохранены';

  @override
  String saveFailedWithError(String error) {
    return 'Не удалось сохранить: $error';
  }

  @override
  String linesCount(int count) {
    return 'Строк: $count';
  }

  @override
  String charsCount(int count) {
    return 'Символов: $count';
  }

  @override
  String get textEditorDecryptFailedMessage =>
      'Не удалось расшифровать файл из хранилища.';

  @override
  String get textEditorInvalidTextFileMessage =>
      'Файл не является действительным текстовым файлом.';

  @override
  String get textEditorWriteBackFailedMessage =>
      'Не удалось вернуть файл в хранилище.';

  @override
  String get markdownViewerPreviewTooltip => 'Предварительный просмотр';

  @override
  String get markdownEmptyPreviewMessage => 'Пока нечего показать.';

  @override
  String get backTooltip => 'Назад';

  @override
  String get forwardTooltip => 'Вперед';

  @override
  String get reloadTooltip => 'Перезагрузить';

  @override
  String get optionsTooltip => 'Параметры';

  @override
  String get htmlViewerErrorTitle => 'Не удалось отобразить страницу';

  @override
  String get htmlViewerLoadFailedMessage => 'Не удалось загрузить файл';

  @override
  String get enableJavaScriptDialogTitle => 'Включить JavaScript?';

  @override
  String get enableJavaScriptDialogMessage =>
      'Страница может запускать собственные локальные сценарии. До сих пор нет доступа к сети.';

  @override
  String get disableJavaScriptMenu => 'Отключить JavaScript';

  @override
  String get enableJavaScriptMenu => 'Включить JavaScript';

  @override
  String get enterFullscreenMenu => 'Во весь экран';

  @override
  String get thisFolderMenu => 'Эта папка';

  @override
  String get allInclSubfoldersMenu => 'Все (включая подпапки)';

  @override
  String get disableShuffleMenu => 'Отключить перемешивание';

  @override
  String get shufflePlaylistMenu => 'Перемешать плейлист';

  @override
  String get playlistOptionsTooltip => 'Параметры плейлиста';

  @override
  String get screenOrientationMenu => 'Ориентация экрана';

  @override
  String get playlistTransitionMenu => 'Переход плейлиста';

  @override
  String get renameFileMenu => 'Переименовать файл';

  @override
  String get deleteFileMenu => 'Удалить файл';

  @override
  String get thumbnailCarouselTooltip => 'Лента миниатюр';

  @override
  String get advancedSettingsTooltip => 'Расширенные настройки';

  @override
  String get previousTooltip => 'Предыдущий';

  @override
  String get nextTooltip => 'Следующий';

  @override
  String get diagnosticsCopiedToClipboard =>
      'Диагностика скопирована в буфер обмена';

  @override
  String get diagnosticsErrorLabel => 'ошибка';

  @override
  String get diagnosticsStateBuffering => 'Буферизация';

  @override
  String get diagnosticsStatePlaying => 'Воспроизведение';

  @override
  String get diagnosticsStatePaused => 'Пауза';

  @override
  String get rotate90Label => 'Повернуть на 90°';

  @override
  String get imageFitModeLabel => 'Режим вписывания';

  @override
  String get slideshowDelayLabel => 'Интервал слайд-шоу';

  @override
  String get playbackSpeedLabel => 'Скорость воспроизведения';

  @override
  String get subtitlesLabel => 'Субтитры';

  @override
  String get playbackSettingsTitle => 'Настройки воспроизведения';

  @override
  String get imageFitContain => 'Вписать';

  @override
  String get imageFitWidth => 'По ширине';

  @override
  String get imageFitHeight => 'По высоте';

  @override
  String nSecondsDelay(int n) {
    return '$n с';
  }

  @override
  String playbackSpeedNormal(String speed) {
    return '${speed}x (обычная)';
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
  String get sourceCodeTooltip => 'Исходный код';

  @override
  String get donateTooltip => 'Поддержать';

  @override
  String get shareAppTooltip => 'Поделиться приложением';

  @override
  String get resetToDefaultsTooltip => 'Сбросить настройки';

  @override
  String get staticLabel => 'Статичный';

  @override
  String get unmuteTooltip => 'Включить звук';

  @override
  String get muteTooltip => 'Выключить звук';

  @override
  String get clearThumbnailCacheDialogTitle => 'Очистить кэш миниатюр?';

  @override
  String get clearThumbnailCacheDialogMessage =>
      'Удаляет кэш миниатюр этого хранилища. Они создаются заново при просмотре медиа.';

  @override
  String get clearCacheButton => 'Очистить кэш';

  @override
  String get appCacheClearedUnlockMessage =>
      'Кэш приложения очищен. Разблокируйте контейнер, чтобы очистить внутренний кэш.';

  @override
  String get allThumbnailCachesClearedMessage =>
      'Все кэши с миниатюрами успешно очищены.';

  @override
  String get appCacheClearedContainerFailedMessage =>
      'Кэш приложения очищается, но не очищается внутри контейнера.';

  @override
  String get failedToClearThumbnailCachesMessage =>
      'Не удалось расчистить тайники для ногтей.';

  @override
  String get authenticateToModifySettingsPrompt =>
      'Аутентификация для изменения настроек';

  @override
  String get usbVaultSettingsTitle => 'Настройки USB-хранилища';

  @override
  String get vaultSettingsTitle => 'Настройки хранилища';

  @override
  String get generalSectionHeader => 'Общие';

  @override
  String get securityCredentialsSectionHeader =>
      'Безопасность и учётные данные';

  @override
  String get securityOptionsLockedTitle =>
      'Настройки безопасности заблокированы';

  @override
  String get authenticateOriginalCredentialsMessage =>
      'Аутентификация с оригинальными учетными данными для изменения настроек безопасности.';

  @override
  String get unlockCredentialsLabel => 'Разблокировать учётные данные';

  @override
  String get unavailableSuffixLabel => '(недоступно)';

  @override
  String get patternSetupRequiredBeforeSaving =>
      'Настройте шаблон перед сохранением.';

  @override
  String get changePatternButton => 'Изменить графический ключ';

  @override
  String get setPatternButton => 'Задать графический ключ';

  @override
  String get cacheDerivedKeyLabel => 'Кэшировать производный ключ';

  @override
  String get cryfsSkipScryptKdfSubtitle =>
      'Skip CryFS’s scrypt KDF в следующий раз (ключ хранится в Android Keystore)';

  @override
  String get reuseKeyMaterialKeystoreSubtitle =>
      'Повторное использование ключевого материала в Android Keystore';

  @override
  String nDays(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дня',
      many: '$count дней',
      few: '$count дня',
      one: '$count день',
    );
    return '$_temp0';
  }

  @override
  String get cacheDerivedKeyLifetimeTitle => 'Срок хранения ключа';

  @override
  String get cacheDerivedKeyLifetimeNever => 'Пока не отключу';

  @override
  String cacheDerivedKeyLifetimeExpiresOn(String date) {
    return 'Будет удалён автоматически $date';
  }

  @override
  String get pinAlgorithmSkipAutoDetectSubtitle =>
      'Закрепить алгоритм, чтобы не определять его при разблокировке.';

  @override
  String get changeContainerPasswordTitle => 'Изменить пароль контейнера';

  @override
  String get bitlockerCredentialsChangeNotSupportedMessage =>
      'Удостоверения BitLocker здесь изменить нельзя. Используйте «Управление BitLocker» в Windows.';

  @override
  String get systemIntegrationSectionHeader => 'Система и интеграция';

  @override
  String get autoLockDurationLabel => 'Время автоблокировки';

  @override
  String get neverAutoLockOptionSubtitle =>
      'Остается открытым, даже когда приложение блокируется или экран выключается';

  @override
  String get defaultAutoLockOptionSubtitle =>
      'Следует настройкам автоблокировки и блокировки экрана';

  @override
  String get exposeContentToFilePickerSubtitle =>
      'Показывать содержимое в системном выборе файлов после разблокировки';

  @override
  String get thumbnailStorageSectionHeader => 'Хранение миниатюр';

  @override
  String get cacheModeLabel => 'Режим кэша';

  @override
  String get useGlobalDefaultSubtitle => 'Общие настройки';

  @override
  String get thumbnailQualityLabel => 'Качество миниатюр';

  @override
  String get clearThumbnailCacheTitle => 'Очистить кэш миниатюр';

  @override
  String get vaultInformationSectionHeader => 'Информация о хранилище';

  @override
  String get vaultInformationTileTitle => 'Сведения о хранилище';

  @override
  String get vaultInfoLocationLabel => 'Расположение';

  @override
  String get vaultInfoRequiresUnlockTitle => 'Нужна разблокировка';

  @override
  String get vaultInfoRequiresUnlockMessage =>
      'Разблокируйте хранилище, чтобы увидеть технические сведения.';

  @override
  String get vaultInfoLoadFailedTitle =>
      'Не удалось загрузить информацию из хранилища';

  @override
  String get vaultInfoLoadFailedMessage =>
      'Что-то пошло не так, читая детали этого хранилища.';

  @override
  String get vaultInfoVolumeSizeLabel => 'Размер тома';

  @override
  String get vaultInfoFileSystemLabel => 'Файловая система';

  @override
  String get vaultInfoReadOnlyLabel => 'Только для чтения';

  @override
  String get vaultInfoLuksVersionLabel => 'Версия LUKS';

  @override
  String get vaultInfoSectorSizeLabel => 'Размер сектора';

  @override
  String get vaultInfoVaultFormatLabel => 'Формат хранилища';

  @override
  String get vaultInfoCipherComboLabel => 'Комбинация шифров';

  @override
  String get vaultInfoShorteningThresholdLabel =>
      'Оригинальное название: Shortening Threshold';

  @override
  String get vaultInfoFormatVersionLabel => 'Версия формата';

  @override
  String get vaultInfoContentCipherLabel => 'Шифр содержимого';

  @override
  String get vaultInfoFilenameEncryptionLabel => 'Имена файлов';

  @override
  String get vaultInfoPlaintextNamesValue => 'Без шифрования';

  @override
  String get vaultInfoEncryptedNamesValue => 'Зашифровано';

  @override
  String get vaultInfoBlockCipherLabel => 'Блочный шифр';

  @override
  String get vaultInfoCreatedWithVersionLabel => 'Создан с помощью';

  @override
  String get vaultInfoLastOpenedWithVersionLabel => 'В последний раз открыто в';

  @override
  String get vaultInfoYesValue => 'Да';

  @override
  String get vaultInfoNoValue => 'Нет';

  @override
  String get vaultInfoBitlockerNote =>
      'Метаданные заголовка BitLocker не анализируются, поэтому шифр и детали версии недоступны.';

  @override
  String get patternSetupRequiredAboveBeforeSaving =>
      'Настройте шаблон выше, прежде чем экономить.';

  @override
  String get passwordOrCacheDerivedKeyRequiredMessage =>
      'Этот метод разблокировки требует пароля или «Cache Derived Key» с ключевыми файлами.';

  @override
  String get saveConfigurationButton => 'Сохранить конфигурацию';

  @override
  String get incorrectPatternError => 'Неверный графический ключ';

  @override
  String get verifyPatternTitle => 'Проверка графического ключа';

  @override
  String get verificationFailedError => 'Проверка не пройдена';

  @override
  String get incorrectCredentialsError => 'Неверные учётные данные';

  @override
  String get containerPasswordOptionalLabel =>
      'Пароль контейнера (не нужен, если только ключевые файлы)';

  @override
  String get pimOptionalLabel => 'PIM (необязательно)';

  @override
  String get usbDriveLockedLabel => 'USB-диск · Заблокирован';

  @override
  String get lockedContainerLabel => 'Заблокированный контейнер';

  @override
  String get operationInProgressWaitMessage =>
      'Идёт операция. Подождите перед блокировкой.';

  @override
  String lockFailedMessage(String errorType) {
    return 'Не удалось заблокировать: $errorType';
  }

  @override
  String get newPasswordOrKeyfilesRequired =>
      'Требуется новый пароль или ключевые файлы.';

  @override
  String get newPasswordsDoNotMatch => 'Новые пароли не совпадают.';

  @override
  String get passwordChangedSuccessfullyMessage => 'Пароль изменён.';

  @override
  String get failedToChangePasswordMessage =>
      'Не удалось сменить пароль. Проверьте старые учетные данные.';

  @override
  String get currentCredentialsSectionHeader => 'Текущие учётные данные';

  @override
  String get oldPasswordLabel => 'Старый пароль';

  @override
  String get oldPimOptionalLabel => 'Старый PIM (необязательно)';

  @override
  String get newCredentialsSectionHeader => 'Новые учётные данные';

  @override
  String get newPimOptionalLabel => 'Новый PIM (необязательно)';

  @override
  String get noContainersYetTitle => 'Контейнеров пока нет';

  @override
  String get dashboardEmptyStateMessage =>
      'Соберите контейнер VeraCrypt, подключите USB-накопитель или создайте новое хранилище.';

  @override
  String get sortFieldName => 'Имя';

  @override
  String get sortFieldSize => 'Размер';

  @override
  String get sortFieldType => 'Тип';

  @override
  String get sortFieldDate => 'Дата';

  @override
  String get layoutModeDetailedList => 'Подробный список';

  @override
  String get layoutModeCompactList => 'Компактный список';

  @override
  String get layoutModeGalleryGrid => 'Сетка галереи';

  @override
  String get galleryModeAction => 'Галерея';

  @override
  String get galleryModeTooltip => 'Режим галереи';

  @override
  String get optionsAction => 'Параметры';

  @override
  String get optionsActionTooltip => 'Параметры';

  @override
  String get dateToday => 'Сегодня';

  @override
  String get dateYesterday => 'Вчера';

  @override
  String get dateEarlier => 'Ранее';

  @override
  String get readOnlyCantDeleteTooltip => 'Только чтение — удаление невозможно';

  @override
  String get readOnlyCantMoveTooltip =>
      'Только чтение — перемещение невозможно';

  @override
  String get readOnlyCantRenameTooltip =>
      'Только чтение — переименование невозможно';

  @override
  String sizeCalculatingWithBytesLabel(String bytes) {
    return '$bytes (подсчёт…)';
  }

  @override
  String get sizeCalculatingLabel => 'подсчёт…';

  @override
  String get editSecureItemsToRenameMessage =>
      'Редактировать безопасные предметы, чтобы переименовать их';

  @override
  String get vaultItemsCannotBeOpenedExternallyMessage =>
      'Предметы хранилища не могут быть открыты во внешних приложениях';

  @override
  String get itemsCannotBeSharedMessage =>
      'Этими элементами нельзя делиться с другими приложениями';

  @override
  String get mountedReadOnlyTooltip => 'Только чтение';

  @override
  String get readOnlyBadgeAbbreviation => 'RO';

  @override
  String freeSpaceLabel(String bytes) {
    return 'Свободно $bytes';
  }

  @override
  String get filteredLabel => 'отфильтровано';

  @override
  String statsFolderCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count папки',
      many: '$count папок',
      few: '$count папки',
      one: '$count папка',
    );
    return '$_temp0';
  }

  @override
  String statsFileCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count файла',
      many: '$count файлов',
      few: '$count файла',
      one: '$count файл',
    );
    return '$_temp0';
  }

  @override
  String get filterAllFilesOption => 'Все файлы';

  @override
  String get filterImagesOption => 'Изображения';

  @override
  String get filterVideosOption => 'Видео';

  @override
  String get filterAudioOption => 'Аудио';

  @override
  String get filterDocumentsOption => 'Документы';

  @override
  String get folderExposedAsStorageExplanation =>
      'Эта папка отображается как место хранения, поэтому другие приложения могут просматривать ее файлы.';

  @override
  String conflictItemsAlreadyExistTitle(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count элемента уже существуют',
      many: '$count элементов уже существуют',
      few: '$count элемента уже существуют',
      one: '$count элемент уже существует',
    );
    return '$_temp0';
  }

  @override
  String get conflictResolutionSubtitle =>
      'Выберите действие для каждого элемента или примените его ко всем.';

  @override
  String get skipAllChipLabel => 'Пропустить все';

  @override
  String get overwriteAllChipLabel => 'Переписать все';

  @override
  String get overwriteItemDropdownLabel => 'Перезаписать';

  @override
  String get overwriteFolderDropdownLabel => 'Перезапись папок';

  @override
  String get fileOpsTransfersInProgressTitle => 'Идёт передача';

  @override
  String get fileOpsRecentTransfersTitle => 'Недавние операции';

  @override
  String get fileOpsNoRecentTransfersMessage => 'Нет недавних операций';

  @override
  String get fileOpsNoRecentTransfersSubtitle =>
      'Здесь отображаются копирование, перемещение и удаление, пока они выполняются.';

  @override
  String fileOpsShowDetailsLabel(num count) {
    return 'Показать детали';
  }

  @override
  String get fileOpsDismissTooltip => 'Скрыть';

  @override
  String fileOpsItemsFailedLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count элемента с ошибками:',
      many: '$count элементов с ошибками:',
      few: '$count элемента с ошибками:',
      one: '$count элемент с ошибкой:',
    );
    return '$_temp0';
  }

  @override
  String fileOpsMoreItemsLabel(num count) {
    return '+ ещё $count';
  }

  @override
  String get transferActivityTooltip => 'Передачи';

  @override
  String fileOpsSpeedLabel(String speed) {
    return '$speed/с';
  }

  @override
  String fileOpsEtaLabel(String time) {
    return 'Осталось ~$time';
  }

  @override
  String archiveErrorReadingFile(String error) {
    return 'Ошибка чтения файла: $error';
  }

  @override
  String get archivePreviewNotAvailableMessage =>
      'Предварительный просмотр недоступен для этого типа файлов.';

  @override
  String get avifFailedToRenderMessage => 'Не удалось отобразить AVIF';

  @override
  String get encryptedImageLoadFailedMessage =>
      'Не удалось загрузить зашифрованное изображение';

  @override
  String encryptedImageLoadFailedWithReasonMessage(String error) {
    return 'Не удалось загрузить зашифрованное изображение: $error';
  }

  @override
  String get imagePreviewTooLargeMessage =>
      'Это изображение слишком большое для предварительного просмотра';

  @override
  String get imagePreviewOutOfMemoryMessage =>
      'Недостаточно памяти для предварительного просмотра этого изображения. Закройте другие приложения и повторите.';

  @override
  String get invalidOrCorruptedImageMessage =>
      'Недействительный или поврежденный формат изображения.';

  @override
  String mediaViewerPlaylistPositionLabel(num current, num total) {
    return '$current из $total';
  }

  @override
  String mediaViewerPlaylistPositionScanningLabel(num current, num total) {
    return '$current из $total  ·  сканирование…';
  }

  @override
  String get mediaViewerScanningLabel => 'Сканирование...';

  @override
  String get mediaFileDeletedMessage => 'Файл успешно удален';

  @override
  String get mediaFileDeleteFailedMessage => 'Не удалось удалить файл';

  @override
  String get mediaFileRenamedMessage => 'Файл успешно переименован';

  @override
  String get aboutScreenTitle => 'О нас';

  @override
  String get couldNotOpenLinkMessage => 'Невозможно открыть ссылку';

  @override
  String get fileManagerSettingsTitle => 'Настройки файлового менеджера';

  @override
  String get showMediaThumbnailsLabel => 'Показывать миниатюры медиа';

  @override
  String get showMediaThumbnailsDesc =>
      'Показать изображения и видео миниатюры в виде списка';

  @override
  String get showFileNamesLabel => 'Показывать имена файлов';

  @override
  String get showFileNamesDesc =>
      'Отображение текстовых меток под элементами в макете сетки';

  @override
  String get showBreadcrumbBarLabel => 'Показывать строку пути';

  @override
  String get showBreadcrumbBarDesc =>
      'Панель навигации по пути в верхней части браузера';

  @override
  String get showStatsBarLabel => 'Показывать панель статистики';

  @override
  String get showStatsBarDesc =>
      'Подсчет файлов и бесплатный информационный баннер';

  @override
  String get autoStartPlaylistModeLabel => 'Автозапуск плейлиста';

  @override
  String get autoStartPlaylistModeDesc =>
      'Начните в режиме плейлиста при открытии медиа-элемента';

  @override
  String get showPlaylistCarouselLabel => 'Показывать ленту плейлиста';

  @override
  String get pauseLabel => 'Пауза';

  @override
  String get playLabel => 'Воспроизвести';

  @override
  String get emptyFolderTitle => 'Пустая папка';

  @override
  String get emptyFolderMessage =>
      'Используйте действие Add для создания файлов или импорта с устройства.';

  @override
  String get noResultsTitle => 'Нет результатов';

  @override
  String noResultsForQueryMessage(String query) {
    return 'В этой папке ничего не найдено по запросу «$query».';
  }

  @override
  String get playlistScrollModeMenu => 'Прокрутка плейлиста';

  @override
  String get playlistScrollHorizontalLabel => 'Горизонтальная';

  @override
  String get playlistScrollVerticalPageLabel => 'Вертикальная постранично';

  @override
  String get playlistScrollVerticalContinuousLabel =>
      'Вертикальная непрерывная';

  @override
  String get redoTooltip => 'Повторить';

  @override
  String get autosavingLabel => 'Автосохранение…';

  @override
  String get savingLabel => 'Сохранение…';

  @override
  String cameraDisconnectedError(String message) {
    return 'Камера отключена: $message';
  }

  @override
  String get unknownErrorFallback => 'Неизвестная ошибка';

  @override
  String get panoramaModeWide => 'Широкий';

  @override
  String get panoramaStitching => 'Сшивание...';

  @override
  String panoramaShotCount(int count) {
    return 'Кадров: $count';
  }

  @override
  String get panoramaWaitingForMotionSensor => 'В ожидании датчика движения...';

  @override
  String get panoramaStartSphereHint =>
      'Нажмите на затвор, затем наведите на каждую точку';

  @override
  String get panoramaStartWideHint =>
      'Нажмите на затвор, затем проведите плавно';

  @override
  String get panoramaHoldStillHint => 'Не двигайтесь…';

  @override
  String get panoramaKeepVerticallyAlignedHint => 'Держите ровно по вертикали';

  @override
  String get panoramaKeepLevelHint => 'Держите телефон ровно';

  @override
  String get panoramaAimAtDotOrHoldStillHint =>
      'Цельтесь в точку (или держитесь, чтобы щелкнуть)';

  @override
  String get panoramaSlowDownHint => 'Помедленнее';

  @override
  String get panoramaAimAtDotHint => 'Наведите на точку';

  @override
  String panoramaFollowLineHint(String done) {
    return 'Ведите по линии — по окончании нажмите «$done»';
  }

  @override
  String get panoramaNoMotionSensorError =>
      'У этого устройства нет датчика движения для панорам';

  @override
  String get panoramaRearCameraRequiredError => 'Панорамам нужна задняя камера';

  @override
  String get panoramaNotEnoughPhotosError =>
      'Недостаточно фотографий. Продолжайте подметать немного дольше.';

  @override
  String get panoramaStitchFailedError => 'Не удалось сшить панораму';

  @override
  String get cameraPermissionsRequiredMessage =>
      'Требуется разрешение камеры и микрофона.';

  @override
  String cameraErrorMessage(String error) {
    return 'Ошибка камеры: $error';
  }

  @override
  String get cameraPhotoCaptureFailedMessage => 'Не удалось сделать фото';

  @override
  String get cameraRecordingFailedMessage => 'Ошибка записи';

  @override
  String cameraRecordingFailedWithReasonMessage(String error) {
    return 'Ошибка записи: $error';
  }

  @override
  String get cameraRecordingTooShortMessage =>
      'Запись была слишком короткой для сохранения';

  @override
  String get cameraCouldNotSaveRecordingMessage =>
      'Не удалось сохранить запись';

  @override
  String get cameraCouldNotSaveCaptureMessage =>
      'Не удалось сохранить снимок. Можно повторить попытку.';

  @override
  String get cameraNotEnoughVaultSpaceMessage =>
      'Недостаточно места в хранилище. Освободите немного и повторите.';

  @override
  String cameraCouldNotSaveRecordingWithReasonMessage(String error) {
    return 'Не удалось сохранить запись: $error';
  }

  @override
  String get aboutApplicationSectionHeader => 'Приложение';

  @override
  String get aboutTagline => 'Бесплатно · Открытый код · Офлайн-шифрование';

  @override
  String get aboutVersionTitle => 'Версия';

  @override
  String aboutVersionSubtitle(String version) {
    return 'v$version';
  }

  @override
  String get aboutWhatsNewTitle => 'Что нового';

  @override
  String get aboutWhatsNewSubtitle =>
      'См. последние изменения и выпуск заметок';

  @override
  String get aboutPrivacySecurityTitle => 'Приватность и безопасность';

  @override
  String get aboutPrivacySecuritySubtitleDesktop =>
      'Нет телеметрии, расшифровка происходит в памяти';

  @override
  String get aboutPrivacySheetSubtitleDesktop =>
      'Никакой телеметрии, расшифровки в памяти и того, что система все еще может сохранить.';

  @override
  String get aboutPrivacySecuritySubtitle =>
      'Нет доступа к сети, расшифровка происходит в памяти';

  @override
  String get aboutSupportedFormatsSectionHeader => 'Поддерживаемые форматы';

  @override
  String get aboutVeraCryptLuksTitle => 'VeraCrypt и LUKS1/2';

  @override
  String get aboutVeraCryptLuksSubtitle =>
      'Стандартные и скрытые тома, пользовательские PIM, ключевые файлы, xts-plain64, Argon2id/i';

  @override
  String get aboutBitLockerTitle => 'BitLocker и BitLocker To Go';

  @override
  String get aboutBitLockerSubtitle =>
      'Пассфразы пользователей и 48-значный ключ восстановления';

  @override
  String get aboutDirectoryVaultsTitle => 'Папочные хранилища';

  @override
  String get aboutDirectoryVaultsSubtitle =>
      'Cryptomator (v7/v8 SIV GCM & SIV CTRMAC), gocryptfs (v2 AES-GCM, XChaCha20 & AES-SIV), CryFS (v0.10+, 21 шифр)';

  @override
  String get aboutVhdTitle => 'Виртуальные жесткие диски (VHD / VHDX)';

  @override
  String get aboutVhdSubtitle =>
      'Перевод BAT для фиксированных и динамически расширяемых изображений диска';

  @override
  String get aboutNativeCoreEngineSectionHeader => 'Нативное ядро';

  @override
  String get aboutCompiledLibrariesTitle => 'Скомпилированные библиотеки C++';

  @override
  String get aboutCompiledLibrariesBody =>
      '• BoringSSL (аппаратная криптография ARMv8/x86 и SHA-2)\n• libavif и libgav1 (нативный декодер изображений AVIF)\n• libarchive v3.8.9 (обработка архивов ZIP, 7-Zip, RAR и TAR)\n• ChaN FatFs v4.0.4 (FAT12/16/32 и exFAT)\n• Tuxera NTFS-3G и встроенный mkntfs\n• e2fsprogs v1.47.4 libext2fs (ext2/ext3/ext4)\n• Dislocker Virtual I/O (BitLocker FVE/To Go)\n• VeraCrypt 1.26.29 (Twofish, Serpent, Camellia, Kuznyechik, Whirlpool, Streebog, BLAKE2s, Argon2id/i)\n• ZXing-C++ v3.1.1 (сканирование QR-кода)\n• cJSON v1.7.18 (метаданные LUKS2 и Cryptomator)';

  @override
  String get aboutCommunitySectionHeader => 'Сообщество и открытый код';

  @override
  String get aboutReportIssueTitle => 'Сообщить о проблеме';

  @override
  String get aboutReportIssueSubtitle =>
      'Нашёл жучок? Отправить вопрос на GitHub';

  @override
  String get reportIssueSheetTitle => 'Сообщить о проблеме';

  @override
  String get reportIssueSheetSubtitle =>
      'Выберите ближайший матч — откройте предварительно заполненную форму GitHub';

  @override
  String get reportIssueBugTitle => 'Сообщить об ошибке';

  @override
  String get reportIssueContainerTitle => 'Контейнер / Проблема с хранилищем';

  @override
  String get reportIssueContainerSubtitle =>
      'Проблема с разблокировкой, монтированием или конкретным форматом';

  @override
  String get reportIssueFeatureTitle => 'Предложить функцию';

  @override
  String get reportIssueOtherTitle => 'Что-то другое';

  @override
  String get reportIssueOtherSubtitle => 'Просмотреть все шаблоны на GitHub';

  @override
  String get aboutContributorsTitle => 'Участники';

  @override
  String get aboutContributorsSubtitle =>
      'Люди, которые помогли создать VaultExplorer';

  @override
  String get aboutLicensesTitle => 'Лицензии Open Source';

  @override
  String get aboutLicensesSubtitle =>
      'Сторонние библиотеки, используемые в этом приложении';

  @override
  String get aboutFooterMadeWithLove => 'Сделано для конфиденциальности.';

  @override
  String aboutShareText(String url) {
    return 'VaultExplorer — бесплатное офлайн-хранилище с открытым кодом для Android и компьютеров.\n\nХраните пароли, заметки и файлы в зашифрованном контейнере (VeraCrypt, LUKS, BitLocker, Cryptomator, gocryptfs, CryFS).\n\n$url';
  }

  @override
  String get aboutShareLinkCopiedMessage =>
      'Скопирована общая ссылка на ваш буфер обмена';

  @override
  String get aboutPrivacySheetTitle =>
      'Конфиденциальность и безопасность данных';

  @override
  String get aboutPrivacySheetSubtitle =>
      '100% офлайн, локальный дизайн безопасности памяти';

  @override
  String get privacyPointNoNetworkTitle => 'Нет необходимости в доступе к сети';

  @override
  String get privacyPointNoNetworkBody =>
      'VaultExplorer не запрашивает разрешение Android. Интернет-разрешение, поэтому он не может использовать любую сеть.';

  @override
  String get privacyPointNoNetworkBodyDesktop =>
      'VaultExplorer не имеет аналитики или телеметрии. Воспроизведение мультимедиа достигает встроенного плеера через локальное соединение на этом компьютере, которое защищено случайным токеном.';

  @override
  String get privacyPointNoDiskLeaksBodyDesktop =>
      'Расшифровка и повторное шифрование происходят в памяти. Некоторые действия оставляют читаемые данные на этом компьютере: экспорт, открытие файла в другом приложении и предпросмотр файла из архива. Для предпросмотра архивов используется личная папка, доступная только вашей учётной записи; она очищается при блокировке хранилища или закрытии приложения. Крупные изменения в хранилищах CryFS держатся в памяти или в зашифрованном временном файле.';

  @override
  String get privacyPointSavedVaultsTitleDesktop =>
      'Список сохраненных хранилищ';

  @override
  String get privacyPointSavedVaultsBodyDesktop =>
      'Имена, пути и методы разблокировки хранилища, которые вы решили запомнить, хранятся в зашифрованном файле в папке данных локального приложения вашей учетной записи, а не в документах или любой синхронизированной папке. Включите «Не сохраняйте список хранилища» в настройках, чтобы сохранить их только в памяти. Старые версии сохраняли этот список незашифрованным в Документах; если эта папка синхронизирована с облаком, удалите старый файл containers v2.json.';

  @override
  String get privacyPointOsLimitsTitleDesktop => 'Что система может сохранить';

  @override
  String get privacyPointOsLimitsBodyDesktop =>
      'Все, что вы экспортируете, открываете в другом приложении, монтируете или копируете, оставляет защиту VaultExplorer: принимающее приложение может хранить копию, а ваша операционная система может хранить списки последних файлов, сбои или свалки памяти и следы установки. Используйте эти действия только для того, что вам нужно.';

  @override
  String get privacyPointNoDiskLeaksTitle => 'Расшифровано в памяти';

  @override
  String get privacyPointNoDiskLeaksBody =>
      'Расшифровка и повторное шифрование происходят в памяти. Редкие операции, которым нужен временный файл (запись видео, экспорт), держат его в личной памяти приложения и затирают нулями по завершении.';

  @override
  String get privacyPointNoAnalyticsTitle => 'Нет аналитики или телеметрии';

  @override
  String get privacyPointNoAnalyticsBody =>
      'Никакая отчетность о сбоях, отслеживание использования или сторонний SDK не собирает данные о вас или вашем устройстве.';

  @override
  String get privacyPointKeystoreTitleDesktop =>
      'Секреты остаются в системном хранилище учетных данных';

  @override
  String get privacyPointKeystoreBodyDesktop =>
      'Запомненные пароли и ключи хранятся в защищённом хранилище учётных данных ОС (Windows DPAPI или связка ключей Linux), а не в файлах VaultExplorer.';

  @override
  String get privacyPointKeystoreTitle => 'Секреты остаются в Android Keystore';

  @override
  String get privacyPointKeystoreBody =>
      'Запомненные пароли, графические ключи и кэшированные производные ключи зашифрованы AES-GCM ключом из Android Keystore (аппаратная защита, где поддерживается).';

  @override
  String get privacyPointPosixTitle => 'Ускорение POSIX и доступ к хранилищам';

  @override
  String get privacyPointPosixBody =>
      'Файлы хранилища каталогов читаются и пишутся напрямую, когда это возможно, минуя более медленный слой SAF Android.';

  @override
  String get privacyPointScreenClipboardTitle => 'Защита экрана и трамплина';

  @override
  String get privacyPointScreenClipboardBody =>
      'Блокировка предпросмотра в списке задач, опциональный запрет снимков экрана (FLAG_SECURE) и автоматическая очистка повреждённого буфера обмена при фокусе окна. Пароли, скопированные из хранилища записей, на Android 13+ помечаются как конфиденциальные и удаляются через 30 секунд, если их не трогали.';

  @override
  String get privacyPointMaskModeTitle => 'Режим маскировки';

  @override
  String get privacyPointMaskModeBody =>
      'Опционально маскирует приложение как работающий локальный файловый менеджер с другим значком и именем. Держите название в течение 2 секунд, чтобы добраться до вашего хранилища.';

  @override
  String get privacyPointExternalLinksTitle =>
      'Внешние ссылки открываются в браузере';

  @override
  String get privacyPointExternalLinksBody =>
      'Ссылки открываются в вашем браузере по умолчанию.';

  @override
  String get truncatedListingWarning =>
      'Показаны первые 50 000 элементов — в этой папке больше файлов.';

  @override
  String get masonryStyleLabel => 'Плиточная сетка (Masonry)';

  @override
  String get masonryStyleRows => 'Выровненные ряды';

  @override
  String get masonryStyleColumns => 'Столбцы';

  @override
  String get gridCornerStyleLabel => 'Скругление углов плиток';

  @override
  String get gridCornerRoundedLabel => 'Округлый';

  @override
  String get gridCornerSquareLabel => 'Квадрат';

  @override
  String get gridSpacingLabel => 'Отступ между плитками';

  @override
  String get gridSpacingNone => 'Нет';

  @override
  String gridSpacingValue(int value) {
    return '$value dp';
  }

  @override
  String get thumbnailAutoSizeLabel => 'По размеру ячейки';

  @override
  String thumbnailQualityAutoSummary(int quality) {
    return 'Авторазмер · качество $quality%';
  }

  @override
  String thumbnailQualitySummary(int size, int quality) {
    return '$size px · качество $quality%';
  }

  @override
  String get toolbarLayoutSectionHeader => 'Расположение панели инструментов';

  @override
  String get listViewOptionsSectionHeader => 'Параметры списка';

  @override
  String get detailedListViewColumnsSectionHeader =>
      'Подробный список View Columns';

  @override
  String get galleryGridViewSectionHeader => 'Вид сетки галереи';

  @override
  String get browserLayoutSectionHeader => 'Макет браузера';

  @override
  String get mediaViewerSectionHeader => 'Просмотр медиа';

  @override
  String get viewModeAction => 'Режим просмотра';

  @override
  String get sortAction => 'Сортировка';

  @override
  String get playMediaAction => 'Воспроизвести медиа';

  @override
  String get libraryTabAlbums => 'Альбомы';

  @override
  String get libraryTabArtists => 'Исполнители';

  @override
  String get libraryTabGenres => 'Жанры';

  @override
  String get libraryTabTracks => 'Треки';

  @override
  String get libraryTabFolders => 'Папки';

  @override
  String get nowPlayingQueue => 'очередь';

  @override
  String get nowPlayingShuffle => 'Перемешать';

  @override
  String get nowPlayingRepeatOff => 'Без повтора';

  @override
  String get nowPlayingRepeatAll => 'Повторить все';

  @override
  String get nowPlayingRepeatOne => 'Повторять этот трек';

  @override
  String get nowPlayingOpenViewer => 'Открыть в медиаплеере';

  @override
  String get nowPlayingCollapse => 'Свернуть плеер';

  @override
  String libraryFolderCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count папки',
      many: '$count папок',
      few: '$count папки',
      one: '$count папка',
    );
    return '$_temp0';
  }

  @override
  String get librarySearchHint => 'Поиск музыки';

  @override
  String libraryScanListing(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'найдено $count аудиофайла',
      many: 'найдено $count аудиофайлов',
      few: 'найдено $count аудиофайла',
      one: 'найден $count аудиофайл',
    );
    return 'Просмотр папок… $_temp0';
  }

  @override
  String libraryScanReading(int read, int total) {
    return 'Чтение тегов… $read из $total';
  }

  @override
  String get libraryScanStop => 'Стоп';

  @override
  String get libraryEmptyTitle => 'Музыка не найдена';

  @override
  String get libraryEmptyMessage =>
      'Никаких аудиофайлов в этом хранилище, или их папки не могли быть прочитаны.';

  @override
  String get libraryNoResults => 'Ничто не соответствует вашему поиску';

  @override
  String get libraryUnknownArtist => 'Неизвестный исполнитель';

  @override
  String get libraryUnknownAlbum => 'Неизвестный альбом';

  @override
  String get libraryUnknownGenre => 'Неизвестный жанр';

  @override
  String get libraryVariousArtists => 'Разные исполнители';

  @override
  String libraryTrackCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count трека',
      many: '$count треков',
      few: '$count трека',
      one: '$count трек',
    );
    return '$_temp0';
  }

  @override
  String libraryAlbumCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count альбома',
      many: '$count альбомов',
      few: '$count альбома',
      one: '$count альбом',
    );
    return '$_temp0';
  }

  @override
  String get libraryPlayAll => 'Воспроизвести';

  @override
  String get libraryShuffleAll => 'Перемешать';

  @override
  String get libraryMenuRescan => 'Найти изменения';

  @override
  String get libraryMenuRebuild => 'Перечитать все теги';

  @override
  String get libraryMenuDeleteSaved => 'Удалить сохраненный индекс';

  @override
  String get libraryMenuDeleteSavedDone => 'Сохранённый индекс удалён';

  @override
  String get libraryIncompleteNote =>
      'Некоторые папки не могут быть прочитаны, поэтому удаленные файлы все еще могут быть перечислены.';

  @override
  String libraryReadFailuresNote(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Не удалось прочитать $count файла',
      many: 'Не удалось прочитать $count файлов',
      few: 'Не удалось прочитать $count файла',
      one: 'Не удалось прочитать $count файл',
    );
    return '$_temp0';
  }

  @override
  String get librarySortTooltip => 'Сортировка';

  @override
  String get librarySortTitle => 'Название';

  @override
  String get librarySortArtist => 'Исполнитель';

  @override
  String get librarySortYear => 'Год';

  @override
  String get librarySortRecentlyAdded => 'Недавно добавленные';

  @override
  String get librarySortName => 'Имя';

  @override
  String get librarySortTrackCount => 'Число треков';

  @override
  String get librarySortLength => 'Длительность';

  @override
  String get librarySortReverse => 'Обратный порядок';

  @override
  String get musicModeAction => 'Музыкальный режим';

  @override
  String get musicModeMenuFolders => 'Музыкальные папки';

  @override
  String get musicModeMenuTurnOff => 'Выключить музыкальный режим';

  @override
  String get libraryStorageInVault => 'Индекс сохранен внутри этого хранилища';

  @override
  String get libraryStorageThisDevice =>
      'Индекс сохранен зашифрованным на этом устройстве';

  @override
  String get musicScopeMessage =>
      'Выберите, какой музыкальный режим должен включать.';

  @override
  String get musicScopeAll => 'Все в этом месте';

  @override
  String get musicScopeAllHint =>
      'Просматривает каждую папку. Медленнее в больших местах.';

  @override
  String get musicScopeChoose => 'Только некоторые папки';

  @override
  String get musicScopeAddFolder => 'Добавить папку';

  @override
  String get musicScopeNoFolders => 'Пока не выбраны папки';

  @override
  String get musicScopeStart => 'Начать';

  @override
  String get musicScopePickerAdd => 'Добавить папку';

  @override
  String get musicScopePickerEmpty => 'Никаких подпапок здесь';

  @override
  String get musicScopePickerRoot => 'Верхний уровень';

  @override
  String get musicScopeRemoveFolder => 'Удалить папку';

  @override
  String libraryArtistCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count исполнителя',
      many: '$count исполнителей',
      few: '$count исполнителя',
      one: '$count исполнитель',
    );
    return '$_temp0';
  }

  @override
  String libraryGenreCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count жанра',
      many: '$count жанров',
      few: '$count жанра',
      one: '$count жанр',
    );
    return '$_temp0';
  }

  @override
  String musicPlayPartialNote(num count, String source) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count трека',
      many: '$count треков',
      few: '$count трека',
      one: '$count трек',
    );
    return 'Воспроизводится $_temp0 из «$source». Остальные находятся в других местах.';
  }

  @override
  String get musicCoverChoose => 'Выберите изображение обложки';

  @override
  String get musicCoverRemove => 'Удалить свою обложку';

  @override
  String get musicCoverFailed =>
      'Это изображение не может быть использовано в качестве обложки.';

  @override
  String get musicMiniPrevious => 'Предыдущий';

  @override
  String get musicMiniNext => 'Следующий';

  @override
  String get musicMiniPlay => 'Играть';

  @override
  String get musicMiniPause => 'Пауза';

  @override
  String get musicMiniStop => 'Остановить воспроизведение';

  @override
  String containerSpaceSummary(String free, String total) {
    return 'Свободно $free / $total';
  }

  @override
  String volMountedSummary(int volId) {
    return 'Том $volId · смонтирован';
  }

  @override
  String driveUsableCapacity(int mb) {
    return 'Доступная ёмкость диска: $mb МБ. Не превышайте это значение.';
  }

  @override
  String get unlockMethodManualPassword => 'Ввод пароля';

  @override
  String get unlockMethodRememberPassword => 'Запомнить пароль';

  @override
  String get unlockMethodBiometrics => 'Разблокировка по биометрии';

  @override
  String get unlockMethodPattern => 'Разблокировка графическим ключом';

  @override
  String get unlockMethodPin => 'Разблокировка по PIN';

  @override
  String get unlockMethodSubtitlePassword => 'Введите пароль каждый раз';

  @override
  String get unlockMethodSubtitleRememberPassword =>
      'Безопасно хранится в Android Keystore';

  @override
  String get unlockMethodSubtitleBiometrics =>
      'Используйте отпечаток пальца или лицо для разблокировки';

  @override
  String get unlockMethodSubtitlePattern => 'Нарисуйте графический ключ';

  @override
  String get unlockMethodSubtitlePin => 'Введите PIN, чтобы разблокировать';

  @override
  String get videoDecoderUnavailableError =>
      'Видеодекодер недоступен — аппаратный кодек';

  @override
  String get mediaStreamInitFailedError =>
      'Инициализация медиапотока провалилась';

  @override
  String get invalidAvifImage => 'Недействительное изображение AVIF';

  @override
  String get verbImport => 'Импорт';

  @override
  String get verbImported => 'Импортировано';

  @override
  String get verbExported => 'Экспортировано';

  @override
  String get verbMoved => 'Перемещено';

  @override
  String get verbCopied => 'Скопировано';

  @override
  String get verbDeleted => 'Удалено';

  @override
  String get verbImporting => 'Импорт';

  @override
  String get verbExporting => 'Экспорт';

  @override
  String get verbMoving => 'Перемещение';

  @override
  String get verbCopying => 'Копирование';

  @override
  String get verbDeleting => 'Удаление';

  @override
  String fileOpItemsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count элемента',
      many: '$count элементов',
      few: '$count элемента',
      one: '$count элемент',
    );
    return '$_temp0';
  }

  @override
  String fileOpSummaryCount(num count, String verb) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$verb: $count элемента',
      many: '$verb: $count элементов',
      few: '$verb: $count элемента',
      one: '$verb: $count элемент',
    );
    return '$_temp0';
  }

  @override
  String fileOpSummarySkipped(num count) {
    return 'пропущено: $count';
  }

  @override
  String fileOpSummaryFailed(num count) {
    return 'с ошибкой: $count';
  }

  @override
  String get statusCancelled => 'Отменено';

  @override
  String get statusFailed => 'Ошибка';

  @override
  String get statusCompleted => 'Завершено';

  @override
  String get fileOpCheckingSpace => 'Проверить доступное пространство...';

  @override
  String get fileOpResolvingConflicts => 'Разрешение конфликтов...';

  @override
  String fileOpNotEnoughSpace(String required, String free) {
    return 'Недостаточно места — нужно $required, свободно $free';
  }

  @override
  String get fileOpMoveFailed => 'Не удалось переместить';

  @override
  String get fileOpCopyFailed => 'Не удалось скопировать';

  @override
  String get fileOpDeleteFailed => 'Не удалось удалить';

  @override
  String get fileOpDiskFull => 'Диск заполнен';

  @override
  String get fileOpImporting => 'Импорт…';

  @override
  String get fileOpExporting => 'Экспорт…';

  @override
  String fileOpImportingName(String name) {
    return 'Импорт $name…';
  }

  @override
  String fileOpExportingName(String name) {
    return 'Экспорт $name…';
  }

  @override
  String fileOpMovingName(String name) {
    return 'Перемещение $name…';
  }

  @override
  String fileOpCopyingName(String name) {
    return 'Копирование $name…';
  }

  @override
  String get fileOpDeleting => 'Удаление...';

  @override
  String fileOpDeletingName(String name) {
    return 'Удаление $name…';
  }

  @override
  String fileOpDeletedSoFar(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Удалено $count элемента',
      many: 'Удалено $count элементов',
      few: 'Удалено $count элемента',
      one: 'Удалён $count элемент',
    );
    return '$_temp0';
  }

  @override
  String get searchInSubfoldersHint => 'Поиск во всех подпапках…';

  @override
  String get deepSearchEnabledTooltip =>
      'Поиск подпапок — нажмите только для текущей папки';

  @override
  String get deepSearchDisabledTooltip =>
      'Поиск текущей папки - нажмите для поиска подпапок';

  @override
  String get filterAction => 'Фильтр';

  @override
  String get bookmarkAction => 'Добавить в закладки';

  @override
  String get unbookmarkAction => 'Убрать из закладок';

  @override
  String get bookmarkSelectedAction => 'Добавить выбранное в закладки';

  @override
  String get unbookmarkSelectedAction => 'Убрать выбранное из закладок';

  @override
  String bookmarkedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Добавлено в закладки $count элемента',
      many: 'Добавлено в закладки $count элементов',
      few: 'Добавлено в закладки $count элемента',
      one: 'Добавлен в закладки $count элемент',
    );
    return '$_temp0';
  }

  @override
  String unbookmarkedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Убрано из закладок $count элемента',
      many: 'Убрано из закладок $count элементов',
      few: 'Убрано из закладок $count элемента',
      one: 'Убран из закладок $count элемент',
    );
    return '$_temp0';
  }

  @override
  String get showBookmarkBarLabel => 'Показывать панель закладок';

  @override
  String get showBookmarkBarDesc =>
      'Отображение закладок в закладке или боковой панели';

  @override
  String get bookmarkBarSectionHeader => 'Панель закладок';

  @override
  String get noBookmarksYet => 'Закладок пока нет';

  @override
  String get reorderBookmarksTitle => 'Изменить порядок закладок';

  @override
  String get drawerBookmarksSectionTitle => 'Закладки';

  @override
  String get openAction => 'Открыть';

  @override
  String get bookmarkTargetMissing => 'Закладки больше не существует';

  @override
  String get navBarVaultsLabel => 'Хранилища';

  @override
  String get navBarToolsLabel => 'Инструменты';

  @override
  String get toolsSearchHint => 'Поиск инструментов…';

  @override
  String get toolsSectionContainerUtilities => 'Инструменты контейнеров';

  @override
  String get toolsSectionFileCryptography => 'Шифрование файлов';

  @override
  String get toolsSectionStorageDiagnostics => 'Хранение и диагностика';

  @override
  String get toolContainerSplitterTitle => 'Разделить и объединить';

  @override
  String get toolContainerSplitterSubtitle =>
      'Разделите контейнер на куски или воссоедините их';

  @override
  String get toolContainerRepairTitle => 'Проверка и ремонт';

  @override
  String get toolContainerRepairSubtitle => 'Диагностика проблем с хранилищами';

  @override
  String get toolSingleFileCryptoTitle => 'Шифрование файлов';

  @override
  String get toolSingleFileCryptoSubtitle =>
      'Защита одного или нескольких файлов без полного контейнера';

  @override
  String get toolStorageAnalyzerTitle => 'Анализатор хранения';

  @override
  String get toolStorageAnalyzerSubtitle =>
      'Посмотрите, что занимает место в местном хранилище или установленном хранилище';

  @override
  String get toolDuplicateFinderTitle => 'Поиск дубликатов';

  @override
  String get toolDuplicateFinderSubtitle =>
      'Найти и удалить байт-идентичные дубликаты файлов';

  @override
  String get toolHashVerifierTitle => 'Файл Checksum & Hash Verifier';

  @override
  String get toolHashVerifierSubtitle =>
      'Проверка больших файлов не была повреждена с помощью контрольных сумм MD5 / SHA';

  @override
  String get hashVerifierModeCompute => 'Вычислить';

  @override
  String get hashVerifierModeVerify => 'Проверить';

  @override
  String get hashVerifierSelectSourceTitle => 'Выберите источник файлов';

  @override
  String get hashVerifierAlgorithmsLabel => 'Алгоритмы';

  @override
  String get hashVerifierNoAlgorithmSelected =>
      'Выберите хотя бы один алгоритм';

  @override
  String get hashVerifierFilesLabel => 'Файлы для хеширования';

  @override
  String hashVerifierComputeButton(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Вычислить $count хеша',
      many: 'Вычислить $count хешей',
      few: 'Вычислить $count хеша',
      one: 'Вычислить $count хеш',
    );
    return '$_temp0';
  }

  @override
  String hashVerifierBatchProgressLabel(Object current, Object total) {
    return 'Файл $current из $total';
  }

  @override
  String get hashVerifierCancelledMessage => 'Отменено.';

  @override
  String hashVerifierComputeErrorsMessage(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Не удалось вычислить хеш $count файла',
      many: 'Не удалось вычислить хеш $count файлов',
      few: 'Не удалось вычислить хеш $count файлов',
      one: 'Не удалось вычислить хеш $count файла',
    );
    return '$_temp0';
  }

  @override
  String get hashVerifierCopiedMessage => 'Скопировано в буфер обмена';

  @override
  String get hashVerifierExportManifestButton => 'Экспорт как манифест';

  @override
  String get hashVerifierExportAlgorithmLabel => 'Алгоритм манифеста';

  @override
  String hashVerifierExportSuccessMessage(Object path) {
    return 'Сохранено: $path';
  }

  @override
  String hashVerifierExportFailedMessage(Object error) {
    return 'Ошибка экспорта: $error';
  }

  @override
  String get hashVerifierLoadManifestButton => 'Загрузить манифест';

  @override
  String get hashVerifierChangeManifestButton => 'Изменить';

  @override
  String get hashVerifierManifestLabel => 'Файл манифеста';

  @override
  String hashVerifierManifestEntryCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count записи',
      many: '$count записей',
      few: '$count записи',
      one: '$count запись',
      zero: 'Нет записей',
    );
    return '$_temp0';
  }

  @override
  String get hashVerifierAutoAddFolderButton =>
      'Добавьте все файлы из этой папки';

  @override
  String get hashVerifierAddFilesToVerifyButton =>
      'Добавить файлы для проверки';

  @override
  String get hashVerifierVerifyAllButton => 'Проверить все';

  @override
  String hashVerifierVerifyProgressLabel(Object current, Object total) {
    return 'Проверка файла $current из $total';
  }

  @override
  String hashVerifierSummaryMessage(
    Object ok,
    Object mismatch,
    Object missing,
  ) {
    return 'Совпало: $ok, не совпало: $mismatch, отсутствует: $missing';
  }

  @override
  String get hashVerifierStatusMatch => 'Совпадает';

  @override
  String get hashVerifierStatusMismatch => 'Не совпадает';

  @override
  String get hashVerifierStatusMissing => 'Файл не добавлен';

  @override
  String get hashVerifierStatusPending => 'Еще не проверено';

  @override
  String get hashVerifierExpectedLabel => 'Ожидаемый';

  @override
  String get hashVerifierActualLabel => 'Фактический';

  @override
  String hashVerifierExtraFilesLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count лишнего файла, которых нет в манифесте',
      many: '$count лишних файлов, которых нет в манифесте',
      few: '$count лишних файла, которых нет в манифесте',
      one: '$count лишний файл, которого нет в манифесте',
    );
    return '$_temp0';
  }

  @override
  String get hashVerifierNoManifestLoadedMessage =>
      'Загрузите файл манифеста, чтобы начать';

  @override
  String get hashVerifierManifestParseEmptyMessage =>
      'Нет записей контрольной суммы, найденных в этом файле';

  @override
  String hashVerifierLoadManifestFailedMessage(Object error) {
    return 'Не удалось прочитать манифест: $error';
  }

  @override
  String hashVerifierAutoAddedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Добавлено $count файла из папки хранилища',
      many: 'Добавлено $count файлов из папки хранилища',
      few: 'Добавлено $count файла из папки хранилища',
      one: 'Добавлен $count файл из папки хранилища',
      zero: 'Новых файлов не найдено',
    );
    return '$_temp0';
  }

  @override
  String get hashVerifierModeVault => 'Хранилище';

  @override
  String get hashVerifierVaultPickerLabel => 'Хранилище';

  @override
  String get hashVerifierVaultNoVaultsMessage =>
      'В настоящее время никаких хранилищ не установлено';

  @override
  String get hashVerifierCheckEntireVaultButton => 'Проверить всё хранилище';

  @override
  String get hashVerifierVaultScanningLabel => 'Проверка хранилища…';

  @override
  String hashVerifierVaultFilesDiscoveredLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Найдено $count файла',
      many: 'Найдено $count файлов',
      few: 'Найдено $count файла',
      one: 'Найден $count файл',
      zero: 'Файлы пока не найдены',
    );
    return '$_temp0';
  }

  @override
  String get hashVerifierVaultConfirmTitle => 'Проверить всё хранилище?';

  @override
  String hashVerifierVaultConfirmFilesLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count файла',
      many: '$count файлов',
      few: '$count файла',
      one: '$count файл',
    );
    return '$_temp0';
  }

  @override
  String get hashVerifierVaultStartButton => 'Начать проверку';

  @override
  String hashVerifierVaultHashingProgressLabel(Object current, Object total) {
    return 'Проверка $current / $total';
  }

  @override
  String get hashVerifierVaultCompleteTitle => 'Проверка хранилища завершена';

  @override
  String hashVerifierVaultCompleteFilesLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Проверено $count файла',
      many: 'Проверено $count файлов',
      few: 'Проверено $count файла',
      one: 'Проверен $count файл',
    );
    return '$_temp0';
  }

  @override
  String hashVerifierVaultCompleteBytesLabel(Object size) {
    return 'Обработано $size';
  }

  @override
  String hashVerifierVaultCompleteSucceededLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count успешно',
      many: '$count успешно',
      few: '$count успешно',
      one: '$count успешно',
    );
    return '$_temp0';
  }

  @override
  String hashVerifierVaultCompleteFailedLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count с ошибкой',
      many: '$count с ошибкой',
      few: '$count с ошибкой',
      one: '$count с ошибкой',
      zero: '0 с ошибкой',
    );
    return '$_temp0';
  }

  @override
  String hashVerifierVaultElapsedLabel(Object time) {
    return 'Прошло: $time';
  }

  @override
  String get hashVerifierVaultCancelledMessage =>
      'Проверка хранилища отменена.';

  @override
  String hashVerifierVaultFailedMessage(Object error) {
    return 'Ошибка проверки хранилища: $error';
  }

  @override
  String get hashVerifierVaultNewCheckButton => 'Новая проверка';

  @override
  String get hashVerifierVaultActionComputeTitle => 'Хеши всего хранилища';

  @override
  String get hashVerifierVaultActionVerifyTitle => 'Проверить все хранилище';

  @override
  String get hashVerifierVaultVerifyRequiresVaultManifestMessage =>
      'Проверка всего хранилища требует манифеста изнутри хранилища.';

  @override
  String get duplicateFinderTargetLabel => 'Целевое хранилище';

  @override
  String get duplicateFinderTargetAllVaults => 'Все открытые хранилища';

  @override
  String get duplicateFinderStartScan => 'Начать сканирование';

  @override
  String get duplicateFinderCancelScan => 'Отменить сканирование';

  @override
  String get duplicateFinderRescan => 'Повторить';

  @override
  String get duplicateFinderScanningStage1 =>
      'Этап 1: Индексация и группирование размеров';

  @override
  String get duplicateFinderScanningStage2 =>
      'Этап 2: Проверка частичных заголовков файлов';

  @override
  String get duplicateFinderScanningStage3 =>
      'Стадия 3: Проверка полных байтовых хешей';

  @override
  String get duplicateFinderNoDuplicatesTitle => 'Дубликаты не найдены';

  @override
  String get duplicateFinderNoDuplicatesMessage =>
      'Нет дубликатов — все отсканированные файлы уникальны.';

  @override
  String get duplicateFinderSelectRedundant => 'Выбрать лишние';

  @override
  String get duplicateFinderSelectAll => 'Выбрать всё';

  @override
  String get duplicateFinderOriginalLabel => 'Оригинал';

  @override
  String get duplicateFinderDuplicateLabel => 'Дубликат';

  @override
  String get duplicateFinderConfirmDeleteTitle => 'Удалить дубликаты?';

  @override
  String get duplicateFinderSearchHint =>
      'Поиск дубликатов по имени файла или пути...';

  @override
  String get toolNotImplementedYetMessage =>
      'Пока недоступна — в будущем обновление.';

  @override
  String get splitJoinModeSplit => 'Разделить';

  @override
  String get splitJoinModeJoin => 'Объединить';

  @override
  String get splitSourceFileLabel => 'Исходный файл';

  @override
  String get splitChunkSizeLabel => 'Размер части';

  @override
  String get splitChunkSizeCustomLabel => 'Свой размер (МБ)';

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
  String get splitChunkSizeCustom => 'Другой';

  @override
  String get splitContainerButton => 'Разделить контейнер';

  @override
  String get joinFirstPartLabel => 'Первая часть';

  @override
  String get joinOutputFileNameLabel => 'Имя выходного файла';

  @override
  String get joinContainerButton => 'Объединить файлы';

  @override
  String get chooseFileButton => 'Выберите файл';

  @override
  String get chooseFolderButton => 'Выберите папку';

  @override
  String get noFileSelectedLabel => 'Файл не выбран';

  @override
  String get noFolderSelectedLabel => 'Папка не выбрана';

  @override
  String splitJoinOperationProgress(String done, String total) {
    return '$done / $total';
  }

  @override
  String get splitContainerSuccessMessage => 'Контейнер успешно расщепляется';

  @override
  String get joinContainerSuccessMessage => 'Файлы успешно объединены';

  @override
  String get cryptoDirectionEncrypt => 'Шифровать';

  @override
  String get cryptoDirectionDecrypt => 'Расшифровать';

  @override
  String get singleFileCryptoInputFileLabel => 'Исходные файлы';

  @override
  String get singleFileCryptoCipherLabel => 'Шифр';

  @override
  String get singleFileCryptoDeleteOriginalLabel =>
      'Удаление оригинальных файлов после шифрования';

  @override
  String get agePassphraseOnly =>
      'Файлы age защищаются только парольной фразой. Ключевые файлы использовать нельзя.';

  @override
  String get ageNotPassphraseError =>
      'Этот файл age зашифрован открытым ключом, а не парольной фразой, поэтому открыть его здесь нельзя.';

  @override
  String get ageWorkFactorError =>
      'Сложность подбора (work factor) пароля этого файла age выше, чем поддерживает приложение.';

  @override
  String get qrBackupButton => 'Бумажная копия (QR / PDF)';

  @override
  String get qrBackupTitle => 'Бумажная копия';

  @override
  String get qrBackupHint =>
      'В этом коде зашифрованный файл, но не парольная фраза. Сохраните или распечатайте его, а фразу держите отдельно.';

  @override
  String get qrBackupFailedError =>
      'Не удалось создать QR-код. Код вмещает не более 1,9 КиБ — возможно, файл слишком велик.';

  @override
  String get qrNotAgeError => 'В этом QR-коде нет файла age.';

  @override
  String get cryptoAddTextButton => 'Добавить текст';

  @override
  String get cryptoPasteTextButton => 'Вставить текст';

  @override
  String get cryptoTextFieldLabel => 'Текст для шифрования';

  @override
  String get cryptoPasteFieldLabel => 'Зашифрованный текст';

  @override
  String get cryptoTextNameLabel => 'Название';

  @override
  String get cryptoRemoveTextTooltip => 'Убрать текст';

  @override
  String get cryptoTextMemoryNote =>
      'Остаётся в памяти. Сохраняется только зашифрованный результат.';

  @override
  String cryptoItemsSelectedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Выбрано $count объекта',
      many: 'Выбрано $count объектов',
      few: 'Выбрано $count объекта',
      one: 'Выбран $count объект',
    );
    return '$_temp0';
  }

  @override
  String get cryptoEncryptTextButton => 'Зашифровать текст';

  @override
  String get cryptoDecryptTextButton => 'Расшифровать текст';

  @override
  String cryptoEncryptItemsButton(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Зашифровать $count объекта',
      many: 'Зашифровать $count объектов',
      few: 'Зашифровать $count объекта',
      one: 'Зашифровать $count объект',
    );
    return '$_temp0';
  }

  @override
  String cryptoDecryptItemsButton(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Расшифровать $count объекта',
      many: 'Расшифровать $count объектов',
      few: 'Расшифровать $count объекта',
      one: 'Расшифровать $count объект',
    );
    return '$_temp0';
  }

  @override
  String get cryptoShowOnScreenLabel => 'Показать на экране, не сохраняя';

  @override
  String get cryptoDecryptAndShowButton => 'Расшифровать и показать';

  @override
  String get cryptoEmptyTextError => 'Сначала введите или вставьте текст.';

  @override
  String get cryptoNotArmoredError =>
      'Это неполный текстовый блок age. Нужны обе строки: BEGIN и END.';

  @override
  String get cryptoViewTooLargeError =>
      'Слишком большой объём для показа. Отключите «Показать на экране», чтобы сохранить файл.';

  @override
  String get cryptoCopiedMessage => 'Скопировано';

  @override
  String cryptoPaperSizeFits(Object size, Object max) {
    return '$size из $max байт: помещается в бумажную копию';
  }

  @override
  String cryptoPaperSizeOver(Object size, Object max) {
    return '$size из $max байт: слишком длинно для бумажной копии';
  }

  @override
  String get cryptoCipherNoteVxenc =>
      'Открывается только в VaultExplorer. Можно использовать ключевые файлы.';

  @override
  String get cryptoCipherNoteAesCrypt =>
      'Формат AES Crypt (.aes). Другие приложения AES Crypt откроют его, если не использовать ключевые файлы.';

  @override
  String get cryptoCipherNoteAge =>
      'Стандартный формат age: открывается также в age, rage и других инструментах age. Можно напечатать как бумажную копию.';

  @override
  String get paperBackupTitleLabel => 'Заголовок';

  @override
  String get paperBackupNotesLabel => 'Заметки';

  @override
  String get paperBackupClearTextWarning =>
      'Заголовок и заметки печатаются без шифрования. Не пишите в них секрет или парольную фразу.';

  @override
  String get paperBackupDefaultTitle => 'Зашифрованная копия текста';

  @override
  String get paperBackupCopyText => 'Копировать текст';

  @override
  String get paperBackupSaveImage => 'Сохранить PNG';

  @override
  String get paperBackupSavePdf => 'Сохранить PDF';

  @override
  String get paperBackupPdfSaved => 'PDF сохранён';

  @override
  String get paperBackupInstructions =>
      'Для восстановления: отсканируйте код в VaultExplorer (Расшифровать, затем Сканировать QR-код) или перепечатайте блок ниже в текстовый файл точно как напечатано. Откройте его с парольной фразой в VaultExplorer или программой age: age -d backup.age';

  @override
  String singleFileCryptoEncryptButton(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Зашифровать $count файла',
      many: 'Зашифровать $count файлов',
      few: 'Зашифровать $count файла',
      one: 'Зашифровать $count файл',
    );
    return '$_temp0';
  }

  @override
  String singleFileCryptoDecryptButton(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Расшифровать $count файла',
      many: 'Расшифровать $count файлов',
      few: 'Расшифровать $count файла',
      one: 'Расшифровать $count файл',
    );
    return '$_temp0';
  }

  @override
  String singleFileCryptoSuccessMessage(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Готово — обработано $count файла',
      many: 'Готово — обработано $count файлов',
      few: 'Готово — обработано $count файла',
      one: 'Готово — обработан $count файл',
    );
    return '$_temp0';
  }

  @override
  String singleFileCryptoPartialFailureMessage(
    Object succeeded,
    Object total,
    Object failed,
  ) {
    return 'Обработано файлов: $succeeded из $total, с ошибкой: $failed';
  }

  @override
  String get singleFileCryptoAddFilesButton => 'Добавить файлы';

  @override
  String get singleFileCryptoClearFilesButton => 'Очистить';

  @override
  String singleFileCryptoFilesQueuedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Выбрано $count файла',
      many: 'Выбрано $count файлов',
      few: 'Выбрано $count файла',
      one: 'Выбран $count файл',
      zero: 'Файлы не выбраны',
    );
    return '$_temp0';
  }

  @override
  String singleFileCryptoBatchProgressLabel(Object current, Object total) {
    return 'Файл $current из $total';
  }

  @override
  String get repairTargetStepTitle => 'Выберите цель';

  @override
  String get repairTargetUnmountedFileOption => 'Несмонтированный файл';

  @override
  String get repairTargetUnmountedFileSubtitle =>
      'Восстановите резервный заголовок на контейнере, который вы не открыли';

  @override
  String get repairTargetMountedVolumeSubtitle =>
      'Запустите проверку файловой системы в уже открытом хранилище';

  @override
  String get repairNoMountedVolumes =>
      'В настоящее время никаких хранилищ не установлено';

  @override
  String get repairScanButton => 'Запустить диагностику';

  @override
  String get repairDiagnosisHealthy => 'Проблем не найдено';

  @override
  String get repairDiagnosisHeaderCorrupted => 'Заголовок поврежден';

  @override
  String get repairDiagnosisFilesystemDirty =>
      'Файловая система Dirty / Unclean Unmount';

  @override
  String get repairRestoreBackupHeaderButton =>
      'Восстановить резервный заголовок';

  @override
  String get repairRunFilesystemCheckButton =>
      'Запустите Filesystem Check & Fix';

  @override
  String get repairActionSucceededMessage => 'Ремонт успешно завершен';

  @override
  String get repairActionFailedMessage =>
      'Ремонтные работы не увенчались успехом';

  @override
  String get storageAnalyzerTargetLabel => 'Том';

  @override
  String get storageAnalyzerNoTargetsTitle => 'Нечего анализировать';

  @override
  String get storageAnalyzerNoTargetsMessage =>
      'Сначала откройте локальное хранилище или установите хранилище.';

  @override
  String storageAnalyzerUsedOfTotal(String used, String total) {
    return 'Занято $used из $total';
  }

  @override
  String get storageAnalyzerBreakdownHeader => 'По типам файлов';

  @override
  String get storageAnalyzerScanningMessage => 'Сканирование тома…';

  @override
  String storageAnalyzerScanTruncatedNotice(String count) {
    return 'Сканирование остановлено на $count файлах — результаты могут быть неполными.';
  }

  @override
  String get storageAnalyzerNoFilesFound => 'Файлы не найдены';

  @override
  String get storageCategoryImages => 'Изображения';

  @override
  String get storageCategoryVideos => 'Видео';

  @override
  String get storageCategoryAudio => 'Аудио';

  @override
  String get storageCategoryArchives => 'архивы';

  @override
  String get storageAnalyzerTabMap => 'Карта';

  @override
  String get storageAnalyzerTabFolders => 'Папки';

  @override
  String get storageAnalyzerTabTypes => 'Типы';

  @override
  String get storageAnalyzerTabCleanup => 'Очистка';

  @override
  String storageAnalyzerFreeSpace(String free) {
    return 'Свободно $free';
  }

  @override
  String storageAnalyzerFileCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count файла',
      many: '$count файлов',
      few: '$count файла',
      one: '$count файл',
    );
    return '$_temp0';
  }

  @override
  String storageAnalyzerItemCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count элемента',
      many: '$count элементов',
      few: '$count элемента',
      one: '$count элемент',
    );
    return '$_temp0';
  }

  @override
  String storageAnalyzerContentSize(String size) {
    return 'Содержимое хранилища: $size';
  }

  @override
  String storageAnalyzerScanProgress(String files, String size) {
    return 'Файлов: $files · найдено $size';
  }

  @override
  String get storageAnalyzerPartialNotice =>
      'Некоторые папки не могут быть полностью прочитаны, поэтому общее количество может быть слишком низким.';

  @override
  String get storageAnalyzerStaleNotice =>
      'Этот объем изменился с момента его сканирования.';

  @override
  String get storageAnalyzerUpOneLevel => 'На уровень выше';

  @override
  String get storageAnalyzerEmptyFolder => 'Эта папка пуста.';

  @override
  String get storageAnalyzerMapHint =>
      'Нажмите папку, чтобы открыть его. Нажмите и удерживайте, чтобы выбрать.';

  @override
  String get storageAnalyzerSortFiles => 'Количество файлов';

  @override
  String get storageAnalyzerAllTypes => 'Все типы';

  @override
  String storageAnalyzerLargestOfType(String type) {
    return 'Самые большие файлы · $type';
  }

  @override
  String get storageAnalyzerCleanupHeader => 'Предложения';

  @override
  String get storageAnalyzerCleanupLarge => 'Большие файлы';

  @override
  String get storageAnalyzerCleanupStale => 'Не менялся в течение года';

  @override
  String get storageAnalyzerCleanupTemp => 'Временные и нежелательные файлы';

  @override
  String get storageAnalyzerCleanupEmpty => 'Пустые папки';

  @override
  String get storageAnalyzerCleanupReview => 'Проверить';

  @override
  String get storageAnalyzerCleanupNothing =>
      'Нет ничего очевидного для уборки. Этот объем выглядит аккуратно.';

  @override
  String get storageAnalyzerBiggestFiles => 'Самые большие файлы';

  @override
  String get storageAnalyzerBiggestFilesSubtitle =>
      'Просмотрите самые большие файлы на этом томе';

  @override
  String get storageAnalyzerAllSuggestions => 'Все предложения';

  @override
  String storageAnalyzerSelectedSummary(int count, String size) {
    return 'Выбрано: $count · $size';
  }

  @override
  String storageAnalyzerDeleteFilesMessage(String size) {
    return 'Выбранные элементы будут удалены навсегда, освободится $size. Отменить нельзя.';
  }

  @override
  String storageAnalyzerDeleteFoldersMessage(String files, String size) {
    return 'Выбранные элементы (файлов: $files, включая содержимое папок) будут удалены навсегда, освободится $size. Отменить нельзя.';
  }

  @override
  String storageAnalyzerDeleteDone(String size) {
    return 'Освобождено $size';
  }

  @override
  String storageAnalyzerDeletePartial(
    String deleted,
    String failed,
    String size,
  ) {
    return 'Удалено: $deleted, не удалось удалить: $failed. Освобождено $size.';
  }

  @override
  String get storageAnalyzerDeleteNone => 'Ничего не было удалено.';

  @override
  String get storageAnalyzerDeleteError =>
      'Не удалось удалить выбранные элементы.';

  @override
  String get storageAnalyzerRescanFolder => 'Сканировать эту папку';

  @override
  String get storageAnalyzerSelectAction => 'Выбрать';

  @override
  String get storageAnalyzerSelectAllHere => 'Выберите все в этой папке';

  @override
  String get storageAnalyzerOpenFolder => 'Открыть папку';

  @override
  String get keyfilePassphraseGeneratorTitle =>
      'Генератор ключевых файлов и парольных фраз';

  @override
  String get keyfilePassphraseGeneratorSubtitle =>
      'Создание паролей и ключевых файлов';

  @override
  String get tabPassphrase => 'Парольная фраза';

  @override
  String get tabKeyfile => 'Ключевой файл';

  @override
  String get modeDiceware => 'Фраза Diceware';

  @override
  String get modeCustomPassword => 'Свой пароль';

  @override
  String get keyfileTypeBinary => 'Бинарный ключевой файл (.key)';

  @override
  String get keyfileTypeImage => 'Ключевой файл-изображение (.png)';

  @override
  String get copyPassphraseSuccess =>
      'Парольная фраза скопирована в защищённый буфер обмена';

  @override
  String get copyFingerprintSuccess =>
      'Отпечаток пальца SHA-256 скопирован в буфер обмена';

  @override
  String get saveKeyfileToVault => 'Сохранить в смонтированное хранилище';

  @override
  String get exportKeyfileToStorage => 'Экспорт в хранилище устройств';

  @override
  String get keyfileNoOpenVaultsMessage =>
      'Открытых хранилищ нет. Пожалуйста, сначала смонтируйте хранилище.';

  @override
  String get keyfileSelectDestinationVaultTitle =>
      'Выберите хранилище назначения';

  @override
  String keyfileVolumeIdLabel(Object volId) {
    return 'ID тома: $volId';
  }

  @override
  String keyfileExportSuccessMessage(Object path) {
    return 'Ключевой файл экспортирован: $path';
  }

  @override
  String keyfileSavedToVaultMessage(Object vaultName, Object path) {
    return 'Ключевой файл сохранён в $vaultName: $path';
  }

  @override
  String get keyfileWriteFailedMessage =>
      'Не удалось записать ключевой файл в хранилище';

  @override
  String keyfileSaveErrorMessage(Object error) {
    return 'Ошибка сохранения в хранилище: $error';
  }

  @override
  String get passphraseGeneratedSecretLabel => 'Созданный секрет';

  @override
  String get copyToClipboardTooltip => 'Копировать в буфер обмена';

  @override
  String get generateNewTooltip => 'Создать новый';

  @override
  String get passphraseStrengthWeak => 'слабый';

  @override
  String get passphraseStrengthGood => 'Хороший';

  @override
  String get passphraseStrengthStrong => 'Надёжный';

  @override
  String get passphraseStrengthUnbreakable => 'Невзламываемый';

  @override
  String get passphraseCrackTimeInstant => '< 1 секунды';

  @override
  String get passphraseCrackTimeShort => 'Несколько дней / месяцев';

  @override
  String get passphraseCrackTimeCenturies => 'Несколько столетий';

  @override
  String get passphraseCrackTimeMillionsOfYears => 'Миллионы лет';

  @override
  String passphraseStrengthLabel(Object label) {
    return 'Надёжность: $label';
  }

  @override
  String passphraseEntropyBitsLabel(Object bits) {
    return 'Энтропия: $bits бит';
  }

  @override
  String passphraseCrackTimeLabel(Object crackTime) {
    return 'Время взлома (оценка): $crackTime';
  }

  @override
  String get dicewareOptionsTitle => 'Параметры EFF Diceware';

  @override
  String dicewareWordCountLabel(Object count) {
    return 'Количество слов: $count';
  }

  @override
  String dicewareWordCountBitsLabel(Object bits) {
    return '$bits бит';
  }

  @override
  String dicewareWordCountSliderLabel(Object count) {
    return 'Слов: $count';
  }

  @override
  String get dicewareWordSeparatorLabel => 'Разделитель слов';

  @override
  String get dicewareSeparatorHyphen => 'Дефис ( - )';

  @override
  String get dicewareSeparatorSpace => 'Пробел (   )';

  @override
  String get dicewareSeparatorUnderscore => 'Подчёркивание ( _ )';

  @override
  String get dicewareSeparatorDot => 'Точка ( . )';

  @override
  String get dicewareSeparatorSlash => 'Косая черта ( / )';

  @override
  String get dicewareWordCasingLabel => 'Регистр слов';

  @override
  String get dicewareCasingLowercase => 'строчные';

  @override
  String get dicewareCasingTitleCase => 'Каждое С Заглавной';

  @override
  String get dicewareCasingUppercase => 'ПРОПИСНЫЕ';

  @override
  String get dicewareAppendDigitLabel => 'Добавить Random Digit (0-9)';

  @override
  String get dicewareAppendSymbolLabel => 'Добавить Случайный символ (!@#\$%)';

  @override
  String get customPasswordOptionsTitle => 'Параметры своего пароля';

  @override
  String customPasswordLengthLabel(Object length) {
    return 'Длина: $length';
  }

  @override
  String customPasswordLengthSliderLabel(Object length) {
    return '$length симв.';
  }

  @override
  String get customPasswordUppercaseLabel => 'Прописные буквы (A-Z)';

  @override
  String get customPasswordLowercaseLabel => 'Строчные буквы (a-z)';

  @override
  String get customPasswordNumbersLabel => 'Цифры (0-9)';

  @override
  String get customPasswordSymbolsLabel => 'Символы (!@#\$%^&*)';

  @override
  String get customPasswordExcludeAmbiguousLabel =>
      'Исключая двусмысленные (1, l, I, 0, O)';

  @override
  String get keyfileBinarySizeTitle => 'Размер бинарного ключевого файла';

  @override
  String get keyfileImageResolutionTitle => 'Разрешение шумового изображения';

  @override
  String get keyfilePresetBytes64 => '64 байта (стандарт VeraCrypt)';

  @override
  String get keyfilePresetBytes256 => '256 байт';

  @override
  String get keyfilePresetBytes2048 => '2 КБ';

  @override
  String get keyfilePresetBytes64kb => '64 КБ';

  @override
  String get keyfilePresetBytes1mb => '1 МБ (максимум)';

  @override
  String get keyfilePresetRes64 => '64 x 64 пикселей (~16 КБ)';

  @override
  String get keyfilePresetRes256 => '256 x 256 пикселей (~ 256 КБ)';

  @override
  String get keyfilePresetRes512 => '512 x 512 пикселей (~1 МБ)';

  @override
  String get keyfileGenerateNewTooltip => 'Создать новый ключевой файл';

  @override
  String keyfileSizeLabel(Object size) {
    return 'Размер: $size';
  }

  @override
  String get keyfileFingerprintLabel => 'Отпечаток SHA-256';

  @override
  String get keyfileCopyFingerprintTooltip => 'Копировать отпечаток';

  @override
  String get duplicateFinderNoVaultsTitle => 'Нет смонтированных хранилищ';

  @override
  String get duplicateFinderNoVaultsMessage =>
      'Установите хотя бы одно хранилище для сканирования дубликатов.';

  @override
  String duplicateFinderConfirmDeleteMessage(Object count, Object size) {
    return 'Навсегда удалить дубликаты из хранилищ (файлов: $count, $size)? Отменить нельзя.';
  }

  @override
  String get duplicateFinderDeletePermanentlyButton => 'Удалить навсегда';

  @override
  String duplicateFinderDeleteSuccessMessage(Object count) {
    return 'Удалено дубликатов: $count.';
  }

  @override
  String get duplicateFinderIntroTitle => '3-ступенчатый Byte-Equal Finder';

  @override
  String get duplicateFinderStagesDescription =>
      '• Этап 1: группировка по размеру (мгновенный обход метаданных)\n• Этап 2: частичная проверка заголовка (SHA-256 первых 16 КБ)\n• Этап 3: полная проверка хеша (точное побайтовое совпадение SHA-256)';

  @override
  String get duplicateFinderScanningVaultFallback => 'Сканирование хранилища…';

  @override
  String duplicateFinderProcessingFileLabel(Object fileName) {
    return 'Обработка: $fileName';
  }

  @override
  String duplicateFinderScanStatsLabel(
    Object scanned,
    Object groups,
    Object saved,
  ) {
    return 'Просканировано: $scanned | Групп дубликатов: $groups ($saved)';
  }

  @override
  String duplicateFinderGroupsFoundLabel(Object count) {
    return 'Найдено групп дубликатов: $count';
  }

  @override
  String duplicateFinderGroupsSummaryLabel(Object copies, Object saved) {
    return 'Найдено копий: $copies • можно освободить $saved';
  }

  @override
  String duplicateFinderVaultsSelectedLabel(Object count) {
    return 'Выбрано хранилищ: $count';
  }

  @override
  String duplicateFinderGroupTitleLabel(
    Object groupIndex,
    Object size,
    Object count,
  ) {
    return 'Группа $groupIndex: $size (копий: $count)';
  }

  @override
  String duplicateFinderRecoverableSpaceLabel(Object size) {
    return 'Можно освободить: $size';
  }

  @override
  String get duplicateFinderPreviewFileTooltip =>
      'Предварительный просмотр файла';

  @override
  String duplicateFinderPreviewFailedMessage(Object fileName) {
    return 'Не удалось открыть предпросмотр: $fileName';
  }

  @override
  String duplicateFinderPreviewErrorMessage(Object error) {
    return 'Ошибка предпросмотра: $error';
  }

  @override
  String duplicateFinderFilesSelectedLabel(Object count) {
    return 'Выбрано файлов: $count';
  }

  @override
  String duplicateFinderBytesToBeFreedLabel(Object size) {
    return 'Освободится $size';
  }

  @override
  String duplicateFinderDeleteSelectedButton(Object count) {
    return 'Удалить выбранные ($count)';
  }

  @override
  String get vaultBrowserRootFolderLabel => 'Корневая папка';

  @override
  String vaultFilePickerTitle(Object vaultName) {
    return 'Выбор файлов ($vaultName)';
  }

  @override
  String get vaultFilePickerEmptyMessage => 'Папка пуста';

  @override
  String vaultFilePickerConfirmButton(Object count) {
    return 'Выбрать файлы ($count)';
  }

  @override
  String vaultFolderPickerTitle(Object vaultName) {
    return 'Выбор папки ($vaultName)';
  }

  @override
  String get vaultFolderPickerEmptyMessage => 'Нет подпапок';

  @override
  String get vaultFolderPickerConfirmRootButton => 'Выберите корневую папку';

  @override
  String vaultFolderPickerConfirmNamedButton(Object folderName) {
    return 'Выбрать «$folderName»';
  }

  @override
  String get singleFileCryptoSelectInputTitle => 'Выберите входные файлы';

  @override
  String get singleFileCryptoFromDeviceTitle => 'Из памяти устройства';

  @override
  String get singleFileCryptoFromDeviceSubtitle =>
      'Выберите файлы с устройства, используя системный сборщик файлов';

  @override
  String get singleFileCryptoFromVaultTitle => 'Из смонтированного хранилища';

  @override
  String get singleFileCryptoFromVaultSubtitle =>
      'Выбор файлов из открытого зашифрованного контейнера';

  @override
  String get singleFileCryptoSelectDestinationTitle =>
      'Выберите папку назначения';

  @override
  String get singleFileCryptoDeviceFolderTitle => 'Папка в памяти устройства';

  @override
  String get singleFileCryptoDeviceFolderSubtitle =>
      'Сохранить выход в папку на устройстве хранения';

  @override
  String get singleFileCryptoVaultFolderTitle =>
      'Папка в смонтированном хранилище';

  @override
  String get singleFileCryptoVaultFolderSubtitle =>
      'Сохранить результат в открытый зашифрованный контейнер';

  @override
  String get toolsSectionBackupSync => 'Копии и синхронизация';

  @override
  String get toolVaultSyncTitle => 'Синхронизация';

  @override
  String get toolVaultSyncSubtitle =>
      'Сравните две папки и скопируйте то, что отсутствует или новее';

  @override
  String get vaultSyncTapToSelect => 'Нажмите, чтобы выбрать хранилище и папку';

  @override
  String get vaultSyncSwapTooltip => 'Поменять местами';

  @override
  String get vaultSyncIntroTitle => 'Сравнить две папки';

  @override
  String get vaultSyncCompareButton => 'Сравнить';

  @override
  String get vaultSyncComparingLabel => 'Сравнение папок...';

  @override
  String get vaultSyncScanFailedTitle => 'Не удалось прочитать папку';

  @override
  String get vaultSyncScanFailedMessage =>
      'Папку хранилища невозможно было прочитать, поэтому сравнение прекратилось. Ничего не изменилось. Заблокируйте и разблокируйте хранилище, затем сравните снова.';

  @override
  String vaultSyncCompareStatsLabel(Object dirs, Object entries) {
    return 'Просканировано папок: $dirs | Различий: $entries';
  }

  @override
  String get vaultSyncInSyncTitle => 'Уже синхронизировано';

  @override
  String vaultSyncInSyncMessage(Object count) {
    return 'Все совпадающие файлы ($count) идентичны с обеих сторон.';
  }

  @override
  String get vaultSyncRecompareButton => 'Сравнить снова';

  @override
  String vaultSyncDifferencesFoundLabel(Object count) {
    return 'Найдено различий: $count';
  }

  @override
  String vaultSyncInSyncCountLabel(Object count) {
    return 'Уже совпадает файлов: $count';
  }

  @override
  String vaultSyncBadgeConflicts(Object count) {
    return 'Требуют проверки: $count';
  }

  @override
  String get vaultSyncDirectionLabel => 'Направление синхронизации';

  @override
  String get vaultSyncDirectionTwoWay => 'Двусторонняя';

  @override
  String get vaultSyncDirectionTwoWaySubtitle =>
      'Копии отсутствующих файлов и новые версии на другой стороне.';

  @override
  String get vaultSyncStatusConflict => 'Требует проверки';

  @override
  String get vaultSyncStatusTypeMismatch => 'Несовпадение типов';

  @override
  String get vaultSyncTypeMismatchTooltip =>
      'Файл с одной стороны, папка с другой — решение в файловом браузере';

  @override
  String get vaultSyncChangeActionTooltip => 'Изменить действие';

  @override
  String vaultSyncChangesQueuedLabel(Object count) {
    return 'Изменений в очереди: $count';
  }

  @override
  String get vaultSyncSyncNowButton => 'Синхронизировать';

  @override
  String get vaultSyncConfirmTitle => 'Начать синхронизацию?';

  @override
  String vaultSyncConfirmMessage(Object count, Object bytes) {
    return 'Между сторонами будет скопировано элементов: $count ($bytes). Файлы с одинаковыми именами будут перезаписаны.';
  }

  @override
  String vaultSyncPickLocationTitle(Object side) {
    return 'Выберите папку ($side)';
  }

  @override
  String get vaultSyncOverlapWarning =>
      'Папки не могут быть одинаковыми или вложенными.';

  @override
  String vaultSyncPlaintextWarning(Object targets) {
    return 'Файлы, копируемые из хранилища в $targets, не шифруются.';
  }

  @override
  String get vaultSyncTargetKindVault => 'Зашифрованное хранилище';

  @override
  String get vaultSyncTargetKindDevice =>
      'Хранилище устройств · не зашифрованное';

  @override
  String get vaultSyncTargetKindProvider =>
      'Поставщик документов · не зашифрованный';

  @override
  String get vaultSyncEnableLocalStorageTooltip =>
      'Доступ к локальному хранению';

  @override
  String get vaultSyncNoStoragesTitle => 'Пока нечего синхронизировать';

  @override
  String get vaultSyncNoStoragesMessage =>
      'Добавьте папку или провайдер с + или установите хранилище.';

  @override
  String get vaultSyncReadOnlyBadge => 'Только чтение';

  @override
  String get vaultSyncReadOnlyTooltip =>
      'Хранилище только для чтения — не может копировать файлы в него';

  @override
  String get vaultSyncSyncingButton => 'Синхронизация...';

  @override
  String get vaultSyncNotEnoughSpaceTitle => 'Недостаточно пространства';

  @override
  String vaultSyncNotEnoughSpaceMessage(
    Object side,
    Object required,
    Object free,
  ) {
    return 'Недостаточно места ($side): нужно $required, свободно $free.';
  }

  @override
  String get removeMasterPasswordTitle => 'Удалить мастер-пароль';

  @override
  String get confirmRemoveMasterPasswordMessage =>
      'Введите текущий мастер-пароль, чтобы подтвердить удаление:';

  @override
  String get incorrectPassword => 'Неправильный пароль';

  @override
  String get rememberPerFolderLayoutLabel =>
      'Запоминать вид и сортировку для каждой папки';

  @override
  String get rememberPerFolderLayoutDesc =>
      'Сохранить макет (список, сетку, кладку) и сортировать заказ по папке';

  @override
  String get defaultFolderLayoutLabel => 'Вид папок по умолчанию';

  @override
  String get fileInfoAction => 'Сведения';

  @override
  String get goToLocationAction => 'Перейти к расположению';

  @override
  String get copyPathAction => 'Копировать путь';

  @override
  String get automationTileTitle => 'Автоматизация';

  @override
  String get automationTileSubtitle =>
      'Разрешить автоматизации разблокировать, блокировать, импортировать и экспортировать это хранилище';

  @override
  String get automationScreenTitle => 'Автоматизация (Tasker / MacroDroid)';

  @override
  String get automationUsbUnsupportedMessage =>
      'Автоматизация еще не доступна для хранилищ, подключенных к USB.';

  @override
  String get automationThisVaultSectionHeader => 'Это хранилище';

  @override
  String get automationAccessLabel => 'Доступ для автоматизации';

  @override
  String get automationPasswordSectionHeader => 'Пароль автоматизации';

  @override
  String get automationPasswordStoredHint =>
      'Пароль сохранён для UNLOCK_VAULT без участия пользователя. Сохраните новый, чтобы заменить его, или пустой, чтобы удалить. Автоматизация может также передавать пароль в broadcast.';

  @override
  String get automationPasswordNotStoredHint =>
      'Необязательно. Без него автоматизация должна передавать пароль в каждом broadcast UNLOCK_VAULT.';

  @override
  String get automationNewPasswordFieldLabel => 'Новый пароль';

  @override
  String get automationPasswordFieldLabel => 'Пароль';

  @override
  String get automationClearPasswordButton => 'Очистить сохраненный пароль';

  @override
  String get automationSavePasswordButton => 'Сохранить пароль';

  @override
  String get automationTokenSectionHeader => 'API-токен';

  @override
  String get automationTokenDescription =>
      'Все хранилища имеют доступ к автоматизации. Отправлено обратно на каждую передачу; неправильный или отсутствующий токен молча игнорируется.';

  @override
  String get automationRegenerateTokenButton => 'Создать новый токен';

  @override
  String get automationRegenerateTokenDialogTitle => 'Создать новый токен?';

  @override
  String get automationRegenerateTokenDialogMessage =>
      'Профили Tasker и макросы MacroDroid, использующие текущий токен, молча перестают работать, пока вы не обновите их.';

  @override
  String get automationRegenerateConfirmLabel => 'Создать заново';

  @override
  String get automationTokenRegeneratedMessage => 'Создан новый токен.';

  @override
  String get automationRegenerateTokenFailedMessage =>
      'Не удалось восстановить токен.';

  @override
  String get automationUpdateSettingsFailedMessage =>
      'Не удалось обновить настройки автоматизации.';

  @override
  String get automationSavePasswordFailedMessage =>
      'Не удалось сохранить пароль автоматизации.';

  @override
  String get automationPasswordClearedMessage => 'Пароль автоматизации удален.';

  @override
  String get automationPasswordSavedMessage => 'Пароль автоматизации сохранен.';

  @override
  String get automationConfigSectionHeader => 'Строки конфигурации';

  @override
  String get automationConfigIntro =>
      'Нажмите значение, чтобы скопировать его. В Tasker используйте «Send Intent»; в MacroDroid используйте «Intent» с набором Intent Type для Broadcast. Деятельность или услуга терпят неудачу с «невозможностью найти явный класс деятельности».';

  @override
  String get automationConfigPackageLabel => 'Имя пакета';

  @override
  String get automationConfigClassLabel => 'Класс приемника';

  @override
  String get automationConfigVaultUriLabel => 'URI этого хранилища';

  @override
  String get automationConfigActionsSectionHeader => 'Broadcast-действия';

  @override
  String get automationActionUnlockLabel => 'Разблокировать хранилище';

  @override
  String get automationActionLockLabel => 'Заблокировать хранилище';

  @override
  String get automationActionImportLabel => 'Импорт файла';

  @override
  String get automationActionExportLabel => 'Экспорт файла';

  @override
  String get automationActionWipeLabel => 'Файл Wipe';

  @override
  String get automationActionEmergencyLockLabel =>
      'Экстренная блокировка (уровень 1)';

  @override
  String get automationActionEmergencyPurgeLabel => 'Аварийная чистка';

  @override
  String get automationTierOffLabel => 'Выкл.';

  @override
  String get automationTierOffSubtitle =>
      'Автоматизация не может коснуться этого хранилища';

  @override
  String get automationTierLifecycleLabel =>
      'Только разблокировка и блокировка';

  @override
  String get automationTierLifecycleSubtitle =>
      'Автоматизация может только разблокировать и блокировать это хранилище';

  @override
  String get automationTierFullLabel =>
      'Разблокировка и блокировка + импорт, экспорт и синхронизация';

  @override
  String get automationTierFullSubtitle =>
      'Автоматизация также может синхронизировать папки и импортировать или экспортировать файлы, пока это хранилище разблокировано.';

  @override
  String get automationTutorialLinkLabel => 'Читайте полный пошаговый учебник';

  @override
  String get showHiddenFilesLabel => 'Показывать скрытые файлы';

  @override
  String get showHiddenFilesDesc => 'Отображение дотфилов и системных папок';

  @override
  String get dontAskAgain => 'Больше не спрашивать';

  @override
  String get deleteAfterImportLabel => 'Удалить файлы после импорта';

  @override
  String get deleteAfterImportModeAsk => 'Всегда спрашивать';

  @override
  String get deleteAfterImportModeAskSubtitle =>
      'Спрашивать после импорта, удалить ли оригиналы';

  @override
  String get deleteAfterImportModeKeep => 'Сохранять оригиналы (не удалять)';

  @override
  String get deleteAfterImportModeKeepSubtitle =>
      'Никогда не удалять оригиналы и не спрашивать';

  @override
  String get deleteAfterImportModeDelete => 'Удалить оригиналы автоматически';

  @override
  String get deleteAfterImportModeDeleteSubtitle =>
      'Автоматически удалять оригиналы с устройства после импорта';

  @override
  String get deleteAfterImportVaultSettingLabel =>
      'Удалить файлы после импорта для этого хранилища';

  @override
  String get deleteAfterImportInheritGlobal => 'Как в общих настройках';

  @override
  String deleteAfterImportInheritGlobalSubtitle(String mode) {
    return 'Общая настройка: $mode';
  }

  @override
  String get deleteAfterImportVaultAsk => 'Всегда спрашивать';

  @override
  String get deleteAfterImportVaultKeep => 'Всегда сохранять исходные файлы';

  @override
  String get deleteAfterImportVaultDelete => 'Всегда удалять исходные файлы';

  @override
  String get wizardBackButton => 'Назад';

  @override
  String get wizardNextButton => 'Следующий';

  @override
  String get wizardStepBasicInfoTitle => 'Основная информация';

  @override
  String get wizardStepReviewTitle => 'Проверка';

  @override
  String get wizardCreateTypePrompt => 'Что бы вы хотели создать?';

  @override
  String get wizardChooseFormatPrompt => 'Выберите формат контейнера';

  @override
  String get wizardEncryptionDetailsRowTitle => 'Параметры шифрования';

  @override
  String get wizardSummaryTitle => 'Сводка';

  @override
  String get wizardSummaryPasswordLabel => 'Пароль';

  @override
  String get wizardPasswordSetValue => 'Задан';

  @override
  String get wizardPasswordNotSetValue => 'Не задан (ключевые файлы)';

  @override
  String get wizardSummaryKeyfilesLabel => 'Ключевые файлы';

  @override
  String get wizardSummaryPimDefaultValue => 'По умолчанию';

  @override
  String get wizardSummaryPimLabel => 'PIM';

  @override
  String get wizardSummaryDriveLabel => 'USB-диск';

  @override
  String get sectionKeyStorageIntegration =>
      'Ключевое хранилище и доступ к системе';

  @override
  String get advancedOptionsTitle => 'Дополнительно';

  @override
  String get audioTrackTitle => 'Аудио трек';

  @override
  String get noAudioTracksAvailable => 'Аудио треки отсутствуют';

  @override
  String trackNumberLabel(int number) {
    return 'Дорожка $number';
  }

  @override
  String subtitleTrackNumberLabel(int number) {
    return 'Субтитры $number';
  }

  @override
  String get offLabel => 'Выкл.';

  @override
  String get externalSubtitlesLabel => 'Внешние субтитры (.srt/.vtt)';

  @override
  String get subtitleSizeSmall => 'S';

  @override
  String get subtitleSizeMedium => 'M';

  @override
  String get subtitleSizeLarge => 'L';

  @override
  String get subtitleSizeExtraLarge => 'XL';

  @override
  String get subtitlePositionLabel => 'Позиция';

  @override
  String get subtitlePositionBottom => 'Внизу';

  @override
  String get subtitlePositionLower => 'Ниже';

  @override
  String get subtitlePositionCenter => 'По центру';

  @override
  String get subtitlePositionTop => 'Вверху';

  @override
  String get editImageAction => 'Редактировать изображение';

  @override
  String get imageEditorUnsupportedFormatMessage =>
      'Этот формат изображения не поддерживается для редактирования.';

  @override
  String get cropToolLabel => 'Обрезать';

  @override
  String get drawToolLabel => 'Рисовать';

  @override
  String get textToolLabel => 'Текст';

  @override
  String get redactToolLabel => 'Скрыть';

  @override
  String get rotateRightTooltip => 'Повернуть направо';

  @override
  String get cropAspectFreeLabel => 'Свободно';

  @override
  String get cropAspectSquareLabel => 'Квадрат';

  @override
  String get cropAspectOriginalLabel => 'Оригинал';

  @override
  String get resetImageTooltip => 'Вернуть оригинал';

  @override
  String get resetImageConfirmTitle => 'Сбросить изменения?';

  @override
  String get resetImageConfirmMessage =>
      'Отбрасывает все урожаи и черпает изменения из этой сессии.';

  @override
  String get addTextAnnotationTitle => 'Добавить текст';

  @override
  String get addTextAnnotationHint => 'Введите что-нибудь...';

  @override
  String get saveImageSheetTitle => 'Сохранить изменения';

  @override
  String get saveAsNewFileOption => 'Сохранить как новый файл';

  @override
  String get overwriteOriginalOption => 'Перезаписывать оригинал';

  @override
  String get newFileNameLabel => 'Имя файла';

  @override
  String get imageEditorPngNoteMessage =>
      'Отредактированные изображения сохраняются как PNG.';

  @override
  String get imageSavedMessage => 'Изображение сохранено';

  @override
  String imageSaveFailedMessage(String error) {
    return 'Не удалось сохранить изображение: $error';
  }

  @override
  String get advancedRenameButton => 'Дополнительно';

  @override
  String get advancedRenameBatchTitle => 'Пакетное переименование';

  @override
  String get advancedRenameRulesTab => 'Правила';

  @override
  String advancedRenamePreviewTab(int count) {
    return 'Предпросмотр ($count)';
  }

  @override
  String get advancedRenameSearchReplaceTitle => 'Поиск и замена';

  @override
  String get advancedRenameFindTextLabel => 'Найти текст';

  @override
  String get advancedRenameFindTextHint =>
      'Введите текст или шаблон, чтобы соответствовать ...';

  @override
  String get advancedRenameReplaceWithLabel => 'Заменить на';

  @override
  String get advancedRenameReplaceWithHint => 'Новый текст или переменные...';

  @override
  String get advancedRenameInsertVariableTooltip =>
      'Включить динамический переменный маркер';

  @override
  String get advancedRenameDateTimeTokens => 'ДАТА И ВРЕМЯ';

  @override
  String advancedRenameStandardDate(String token) {
    return 'Дата ($token)';
  }

  @override
  String advancedRenameYearFourDigit(String token) {
    return 'Год, 4 цифры ($token)';
  }

  @override
  String advancedRenameMonth(String token) {
    return 'Месяц ($token)';
  }

  @override
  String advancedRenameDayOfMonth(String token) {
    return 'День месяца ($token)';
  }

  @override
  String advancedRenameTime(String token) {
    return 'Время ($token)';
  }

  @override
  String get advancedRenameDynamicIdentifiers => 'Динамические идентификаторы';

  @override
  String advancedRenameUniqueUuid(String token) {
    return 'Уникальный UUID v4 ($token)';
  }

  @override
  String get advancedRenameRandomAlphanumeric =>
      'Случайный Alphanumeric (8 chars)';

  @override
  String get advancedRenameRandomDigits => 'Случайные цифры (6 цифр)';

  @override
  String get advancedRenameEmbeddedCounter => 'СЧЁТЧИК';

  @override
  String advancedRenamePaddedCounter(String token) {
    return 'Счётчик с нулями ($token)';
  }

  @override
  String get advancedRenameRegex => 'Регулярные выражения';

  @override
  String get advancedRenameMatchCase => 'Учитывать регистр';

  @override
  String get advancedRenameAllOccurrences => 'Все вхождения';

  @override
  String get advancedRenameScopeFormatting => 'Область и регистр';

  @override
  String get advancedRenameApplyChangesTo => 'Внесение изменений в';

  @override
  String get advancedRenameFilename => 'Имя файла';

  @override
  String get advancedRenameExtension => 'Расширение';

  @override
  String get advancedRenameBoth => 'Оба';

  @override
  String get advancedRenameCaseTransformation => 'Изменение регистра';

  @override
  String get advancedRenameNoChange => 'Без изменений';

  @override
  String get advancedRenameTitleCase => 'Каждое С Заглавной';

  @override
  String get advancedRenameCapitalize => 'С заглавной';

  @override
  String get advancedRenameSequentialCounter => 'Последовательный счетчик';

  @override
  String get advancedRenameCounterDescription =>
      'Добавить или заранее заказать номера';

  @override
  String get advancedRenameSuffix => 'Суффикс (конец)';

  @override
  String get advancedRenamePrefix => 'Префикс (начало)';

  @override
  String get advancedRenameStartAt => 'Начать с';

  @override
  String get advancedRenameDigits => 'Цифры';

  @override
  String get advancedRenameDigitsHint => 'Например, 2 (01)';

  @override
  String get advancedRenameSeparator => 'Разделитель';

  @override
  String get advancedRenameSeparatorHint => '_ или -';

  @override
  String get advancedRenameLivePreview => 'Предпросмотр';

  @override
  String get advancedRenameDeselect => 'Снять выбор';

  @override
  String get advancedRenameSelectAll => 'Выбрать всё';

  @override
  String get advancedRenameNoFilesSelected => 'Файлы не выбраны';

  @override
  String get advancedRenameNameConflictDetected => 'Обнаружен конфликт имени';

  @override
  String get advancedRenameCheckPreviewToFix =>
      'Проверьте вкладку Preview, чтобы исправить';

  @override
  String get advancedRenameReadyToRename => 'Готово к переименованию';

  @override
  String get advancedRenameErrorsDetected => 'Найдены ошибки';

  @override
  String advancedRenameApply(int count) {
    return 'Применить ($count)';
  }

  @override
  String get advancedRenameNameCollisionWithinBatch =>
      'Столкновение имен внутри партии.';

  @override
  String get advancedRenameCollidesWithUnselectedFile =>
      'Коллиды с невыбранным файлом.';

  @override
  String advancedRenameReadyCount(int valid, int total) {
    return 'Готово к переименованию: $valid (всего: $total)';
  }

  @override
  String advancedRenameReadyOfTotal(int valid, int total) {
    return 'Готово: $valid из $total';
  }

  @override
  String advancedRenameRenamedItems(int succeeded, int failed) {
    return 'Переименовано: $succeeded (с ошибкой: $failed).';
  }

  @override
  String advancedRenameSuccessfullyRenamed(int count) {
    return 'Переименовано элементов: $count.';
  }

  @override
  String get advancedRenameMonthsFull =>
      'Январь / февраль / март / апрель / май / июнь / июль / август / сентябрь / октябрь / ноябрь / декабрь';

  @override
  String get advancedRenameMonthsAbbr =>
      'Ян | Феб | Мар | Апрель | Май | Июнь | Июль | Август | Сеп | Окт | Нов | Декларация';

  @override
  String get advancedRenameDaysFull =>
      'Понедельник | вторник | среда | четверг | пятницу | субботу | воскресенье';

  @override
  String get advancedRenameDaysAbbr => 'Пн|Вт|Ср|Чт|Пт|Сб|Вс';

  @override
  String get advancedRenameResolveConflicts =>
      'Разрешите конфликты имен перед применением';

  @override
  String advancedRenameChangedCount(int changed, int total) {
    return '$changed из $total';
  }

  @override
  String get automationKeyfilesPimSectionHeader => 'Ключевые файлы и PIM';

  @override
  String get automationKeyfilesPimDescription =>
      'Хранится вместе с паролем автоматизации и так же используется для UNLOCK_VAULT — для хранилищ VeraCrypt/LUKS, которым нужен ключевой файл или нестандартный PIM.';

  @override
  String get automationSavePimButton => 'Сохранить PIM';

  @override
  String get automationCameraDescription =>
      'Позволяет автоматизировать запуск TAKE PHOTO / START RECORDING / STOP RECORDING / START AUDIO RECORDING / STOP AUDIO RECORDING для этого хранилища. Выключен по умолчанию, даже при полном доступе: фотография не нуждается в индикаторе на экране, поэтому это отдельный вход.';

  @override
  String get automationOverlayPermissionTitle =>
      'Показ поверх других приложений';

  @override
  String get automationPimSavedMessage => 'PIM сохранён';

  @override
  String get automationActionImportFolderLabel => 'Импорт папки';

  @override
  String get automationActionExportFolderLabel => 'Экспорт папки';

  @override
  String get automationActionTakePhotoLabel => 'Сделать фото';

  @override
  String get automationActionStartAudioRecordingLabel => 'Начать аудиозапись';

  @override
  String get automationActionStopAudioRecordingLabel =>
      'Остановить аудиозапись';

  @override
  String get filePropertiesSectionHeader => 'СВОЙСТВА ФАЙЛА';

  @override
  String get fullPathLabel => 'Полный путь';

  @override
  String get modifiedLabel => 'Изменён';

  @override
  String get vaultLabel => 'Хранилище';

  @override
  String get mediaDimensionsSectionHeader => 'МЕДИА И РАЗМЕРЫ';

  @override
  String get resolutionLabel => 'Разрешение';

  @override
  String get aspectRatioLabel => 'Соотношение сторон';

  @override
  String get formatLabel => 'Формат';

  @override
  String get exifCameraDataSectionHeader => 'ДАННЫЕ EXIF И КАМЕРЫ';

  @override
  String get cameraLabel => 'Камера';

  @override
  String get lensLabel => 'Объектив';

  @override
  String get dateTakenLabel => 'Дата съёмки';

  @override
  String get shutterSpeedLabel => 'Выдержка';

  @override
  String get apertureLabel => 'Диафрагма';

  @override
  String get isoLabel => 'ISO';

  @override
  String get focalLengthLabel => 'Фокусное расстояние';

  @override
  String get flashLabel => 'Вспышка';

  @override
  String get softwareLabel => 'Программное обеспечение';

  @override
  String get gpsLocationLabel => 'GPS местоположение';

  @override
  String get integrityChecksumSectionHeader =>
      'ЦЕЛОСТНОСТЬ И КОНТРОЛЬНАЯ СУММА';

  @override
  String get computingHashMessage => 'Вычисление хеша…';

  @override
  String get copyDiagnosticsButton => 'Копировать диагностику';

  @override
  String get hwAcceleratedBadge => 'АППАРАТНОЕ УСКОРЕНИЕ';

  @override
  String get swDecoderBadge => 'SW-ДЕКОДЕР';

  @override
  String get videoDecoderHardwareSection => 'ВИДЕОДЕКОДЕР И ОБОРУДОВАНИЕ';

  @override
  String get decoderNameLabel => 'Название декодера';

  @override
  String get accelerationLabel => 'Ускорение';

  @override
  String get hardwareGpuDirect => 'Аппаратное (GPU)';

  @override
  String get softwareCpuFallback => 'Программное (CPU)';

  @override
  String get unknownValue => 'Неизвестно';

  @override
  String get framerateLabel => 'Частота кадров';

  @override
  String get variableOrUnknown => 'Переменная / Неизвестная';

  @override
  String get videoCodecLabel => 'Видеокодек';

  @override
  String get autoDetected => 'Определено автоматически';

  @override
  String get colorFormatLabel => 'Цветовой формат';

  @override
  String get initLatencyLabel => 'Задержка инициализации';

  @override
  String get audioEngineSection => 'АУДИОДВИЖОК';

  @override
  String get audioDecoderLabel => 'Аудиодекодер';

  @override
  String get audioCodecLabel => 'Аудиокодек';

  @override
  String get pipelineHealthSection => 'КОНВЕЙЕР И СОСТОЯНИЕ';

  @override
  String get playbackStateLabel => 'Состояние воспроизведения';

  @override
  String get decryptedBufferLabel => 'Расшифрованный буфер';

  @override
  String secondsCached(String seconds) {
    return '$seconds с в буфере';
  }

  @override
  String get droppedFramesLabel => 'Пропущенные кадры';

  @override
  String nFrames(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count кадра',
      many: '$count кадров',
      few: '$count кадра',
      one: '$count кадр',
    );
    return '$_temp0';
  }

  @override
  String get sourceStorageLabel => 'Источник хранения';

  @override
  String directJniStreamSource(int volId) {
    return 'Прямой поток C++ JNI (volId=$volId)';
  }

  @override
  String get filesTabLabel => 'Файлы';

  @override
  String get filesPermissionMessage =>
      'Разрешить доступ к просмотру файлов на вашем устройстве.';

  @override
  String get filesEmptyMessage => 'Эта папка пуста.';

  @override
  String get filesDeleteFailed => 'Не удалось удалить';

  @override
  String get toolHeaderBackupTitle => 'Резервная копия заголовка';

  @override
  String get toolHeaderBackupSubtitle =>
      'Резервное копирование или восстановление заголовков контейнеров и конфигураций хранилища';

  @override
  String get headerBackupModeExport => 'Сохранить';

  @override
  String get headerBackupModeRestore => 'Восстановить';

  @override
  String get headerBackupPickExportTarget =>
      'Выберите то, что вы хотите поддержать.';

  @override
  String get headerBackupPickRestoreTarget =>
      'Выберите то, на что вы хотите восстановить резервную копию.';

  @override
  String get headerBackupTargetContainerSubtitle =>
      'Веракрипт, LUKS1 или LUKS2';

  @override
  String get headerBackupTargetFolderSubtitle =>
      'Gocryptfs, CryFS или Cryptomator';

  @override
  String get headerBackupExportInfoBanner =>
      'В заголовке контейнера хранятся ключи. Если он утрачен (плохие секторы, сбой записи), данные не восстановить, даже если они целы. Папочные хранилища держат это в небольшом файле настроек в корне. Храните копию отдельно от контейнера.';

  @override
  String get headerBackupRestoreInfoBanner =>
      'Восстановление перезаписывает заголовок цели (или файл конфигурации) с резервной копией. Резервная копия сначала проверяется на этот формат, но убедитесь, что вы выбрали правильную цель.';

  @override
  String headerBackupUnhealthyExportWarning(String diagnosis) {
    return 'Контейнер повреждён ($diagnosis); копия будет с той же проблемой. Сначала выполните «Проверку и ремонт» или всё равно создайте копию, если другого шанса нет.';
  }

  @override
  String get headerBackupBackUpAnyway => 'Всё равно создать копию';

  @override
  String get headerBackupExportHeader => 'Экспорт заголовка';

  @override
  String get headerBackupSavedBanner =>
      'Копия сохранена. Храните её отдельно от контейнера.';

  @override
  String get headerBackupSaveBackupFile => 'Сохранить файл копии';

  @override
  String get headerBackupPickBackupFile => 'Выбрать файл копии';

  @override
  String get headerBackupMismatchFolderVaultError =>
      'Эта резервная копия предназначена для хранилища папок, но целью является файл контейнера.';

  @override
  String get headerBackupMismatchContainerFileError =>
      'Эта резервная копия предназначена для файла контейнера, но целью является хранилище папок.';

  @override
  String get headerBackupRestoredSuccess => 'Заголовок восстановлен.';

  @override
  String get headerBackupRestore => 'Восстановить';

  @override
  String headerBackupBackedUpAt(String date) {
    return 'копия от $date';
  }

  @override
  String get headerBackupLogIdle =>
      'Консольный выход журнала остается праздным...';

  @override
  String get compositeCreateScreenTitle => 'Создание композитного контейнера';

  @override
  String get compositeProcessingStatus => 'Обработка...';

  @override
  String compositeCarrierFilesCountHeader(int count) {
    return 'Файлы-носители ($count)';
  }

  @override
  String get compositeAddCarrierFilesTitle => 'Добавить файлы-носители';

  @override
  String get compositeAddCarrierFilesSubtitle =>
      'Выберите изображения, видео, аудио или документы';

  @override
  String get compositeBrowseButtonLabel => 'Обзор';

  @override
  String compositeCarrierAllocatableSubtitle(String format, String size) {
    return '$format • можно выделить: $size';
  }

  @override
  String get compositeCarrierAnalyzingStatus => 'Анализ…';

  @override
  String get compositeTotalUsableCapacityHeader => 'Общая полезная ёмкость';

  @override
  String compositeCapacityDistributedSubtitle(int count) {
    return 'Распределено по файлам: $count (выравнивание по секторам 512 Б)';
  }

  @override
  String get compositePimFieldLabel => 'PIM (персональный множитель итераций)';

  @override
  String get compositeRememberContainerTitle => 'Запомнить этот контейнер';

  @override
  String get compositeRememberContainerSubtitle =>
      'Закрепите на главном экране, чтобы не выбирать файлы заново. Список связанных файлов хранится на устройстве в зашифрованном виде.';

  @override
  String get compositeEncryptionAndFilesystemHeader =>
      'Шифрование и файловая система';

  @override
  String get compositeEncryptionAlgorithmLabel => 'Алгоритм шифрования';

  @override
  String get compositeHashAlgorithmLabel => 'Алгоритм хеширования (KDF)';

  @override
  String get compositeFilesystemTypeLabel => 'Тип файловой системы';

  @override
  String get compositeQuickFormatTitle => 'Быстрый формат';

  @override
  String get compositeQuickFormatSubtitle =>
      'Скипы нулевого заполнения носителя выделенного пространства';

  @override
  String get compositeCreateContainerButton => 'Создать контейнер';

  @override
  String get compositeCreateSuccessMessage =>
      'Композитный контейнер создан успешно!';

  @override
  String compositeDefaultContainerName(int count) {
    return 'Композитный контейнер (файлов: $count)';
  }

  @override
  String get compositeAlreadyHaveUnlockPrompt =>
      'Уже есть композитный контейнер? Разблокировать и смонтировать';

  @override
  String compositeBadgeMultipleCarriers(int count) {
    return 'Композитный (носителей: $count)';
  }

  @override
  String get compositeBadgeSingleCarrier =>
      'Композитный перевозчик (1 выбранный)';

  @override
  String get compositeBadgeDefault => 'Композитный контейнер';

  @override
  String get compositeSingleCarrierWarningBanner =>
      'Обнаружен композитный носитель. Для разблокировки нужны все файлы-носители.';

  @override
  String get compositeCarriersMissingTitle => 'Композитные перевозчики пропали';

  @override
  String get compositeCarriersMissingExplanation =>
      'Один или несколько файлов-носителей были перемещены или недоступны.';

  @override
  String get compositeRelocateCarriersButton => 'Указать файлы-носители заново';

  @override
  String get generateStrongPasswordTooltip => 'Создать надёжный пароль';

  @override
  String get cryfsBlockSizeDefaultLabel => '32 КиБ (по умолчанию)';

  @override
  String get hiddenVolumeConfiguredInNextStepNotice =>
      'Параметры скрытого тома задаются на следующем шаге.';

  @override
  String get hiddenVolumeExplanationBanner =>
      'Скрытый том находится в свободном месте внешнего тома. Его пароль и ключевые файлы ДОЛЖНЫ отличаться от внешних.';

  @override
  String get hiddenVolumeCredentialsSectionHeader =>
      'Учётные данные скрытого тома';

  @override
  String get hiddenVolumeSizeAndFormatSectionHeader =>
      'Размер и формат скрытого тома';

  @override
  String get shareSheetIntegrationTitle => 'Интеграция в меню «Поделиться»';

  @override
  String get shareSheetIntegrationSubtitle =>
      'Пусть другие приложения обмениваются файлами в хранилище через меню Share Android.';

  @override
  String get shareSheetIntegrationUpdateErrorMessage =>
      'Не удалось обновить Share Sheet Integration.';

  @override
  String get autoLockOnShareImportTitle =>
      'Автозакрытие после импорта через «Поделиться»';

  @override
  String get autoLockOnShareImportSubtitle =>
      'Снова блокировать хранилище, разблокированное только для импорта файла';

  @override
  String get shareImportExpiredMessage =>
      'Импортировать нечего - запрос на акции истек.';

  @override
  String get sharedFileDefaultDisplayName => 'Общий файл';

  @override
  String importingSharedFilesMessage(int count, String destination) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Импорт $count файла в «$destination»',
      many: 'Импорт $count файлов в «$destination»',
      few: 'Импорт $count файлов в «$destination»',
      one: 'Импорт $count файла в «$destination»',
    );
    return '$_temp0';
  }

  @override
  String sharedFileSavedMessage(int count, String destination) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Сохранено $count файла в «$destination»',
      many: 'Сохранено $count файлов в «$destination»',
      few: 'Сохранено $count файла в «$destination»',
      one: 'Сохранён $count файл в «$destination»',
    );
    return '$_temp0';
  }

  @override
  String get sharedFileSaveFailedMessage => 'Не удалось сохранить общий файл.';

  @override
  String get saveToVaultTitle => 'Сохранить в хранилище';

  @override
  String get noVaultsAvailableAddFromDashboardPrompt =>
      'Хранилищ пока нет. Сначала добавьте один из приборной панели.';

  @override
  String get vaultStatusUnlocked => 'Разблокирован';

  @override
  String get vaultStatusLocked => 'Заблокирован';

  @override
  String get compositeCarrierGrowthSectionHeader => 'Скрытность и ёмкость';

  @override
  String get compositeCarrierGrowthSliderTitle => 'Увеличение файлов-носителей';

  @override
  String compositeCarrierGrowthPercentLabel(int percent) {
    return '+$percent% на файл';
  }

  @override
  String get compositeCarrierGrowthUltraStealthDesc =>
      'Ultra Stealth (~5%): файлы едва расширяются. Полностью неотличима от естественной дисперсии датчика камеры.';

  @override
  String get compositeCarrierGrowthRecommendedDesc =>
      'Рекомендуемый (~ 10%): балансирует скрытность с хорошей полезной емкостью хранилища.';

  @override
  String get compositeCarrierGrowthHighCapacityDesc =>
      'Высокая пропускная способность (~20%+): Максимизирует пространство хранилища, но файлы-носители заметно расширяются.';

  @override
  String get emergencyPanicTitle => 'Экстренная блокировка и принуждение';

  @override
  String get emergencyPanicSubtitle =>
      'Панические триггеры, плитка Quick Settings, PanicKit и разблокировка duress';

  @override
  String get sectionPanicTiers => 'Уровень экстренной очистки';

  @override
  String get panicTierSessionLabel => 'Уровень 1: Сессионная чистка';

  @override
  String get panicTierSessionSubtitle =>
      'Размонтировать хранилища, очистить оперативную память, очистить запоминаемые пароли';

  @override
  String get panicTierCredentialLabel => 'Уровень 2: Полномочная чистка';

  @override
  String get panicTierCredentialSubtitle =>
      'Стереть список хранилищ, сбросить мастер-блокировку и настройки, очистить Keystore';

  @override
  String get panicTierNuclearLabel => 'Уровень 3: полное уничтожение';

  @override
  String get panicTierNuclearSubtitle =>
      'Zero-fill и shred все хранилища приложений, а затем запросить удаление';

  @override
  String get panicQuickTileTitle => 'Плитка в шторке быстрых настроек';

  @override
  String get panicQuickTileSubtitle =>
      'Вооружить систему Quick Settings плиткой, чтобы сразу запустить настроенный уровень паники';

  @override
  String get triggerPanicNowTitle => 'Активировать экстренную очистку сейчас';

  @override
  String get triggerPanicNowSubtitle =>
      'Немедленно выполните настроенный уровень очистки от паники';

  @override
  String get triggerPanicConfirmTitle => 'Неотложная паника?';

  @override
  String triggerPanicConfirmMessage(String tier) {
    return 'Немедленно запускает «$tier». Открытые контейнеры и учётные данные очищаются в соответствии с этим уровнем.';
  }

  @override
  String get triggerPanicButton => 'Паника триггера';

  @override
  String get sectionPanicBootTrigger => 'Срабатывание при перезагрузке';

  @override
  String get panicBootTriggerLevelLabel => 'Уровень очистки при перезагрузке';

  @override
  String get panicBootTriggerArmTitle => 'Активировать при следующей загрузке';

  @override
  String panicBootTriggerArmedSubtitle(Object tier) {
    return 'Активировано — «$tier» запустится при следующей загрузке, затем отключится';
  }

  @override
  String get panicBootTriggerDisarmedSubtitle =>
      'Выключено — перезагрузка этого устройства ведет себя нормально';

  @override
  String get panicBootTriggerConfirmTitle => 'Протирание руки на перезагрузке?';

  @override
  String panicBootTriggerConfirmMessage(Object tier) {
    return 'При следующей загрузке (в том числе после обычной перезагрузки или автообновления) «$tier» запустится автоматически, до открытия приложения. Сработает один раз и отключится.';
  }

  @override
  String get panicBootTriggerArmButton => 'Активировать';

  @override
  String get panicBootTriggerArmedSuccessMessage =>
      'Срабатывание при загрузке активировано';

  @override
  String get panicBootTriggerDisarmedSuccessMessage =>
      'Срабатывание при загрузке отключено';

  @override
  String get sectionPanicKit => 'Поддержка PanicKit';

  @override
  String get panicKitEnableSubtitle =>
      'Разрешить совместимым тревожным приложениям (например, Ripple, Wasted) запускать экстренную очистку';

  @override
  String get panicKitEnforcePairingTitle => 'Требовать сопряжения приложений';

  @override
  String get panicKitEnforcePairingSubtitle =>
      'Проверяйте идентификационные данные пакета и дайджест сертификата SHA-256 на каждый триггер';

  @override
  String get panicKitPairedAppLabel => 'Сопряжённое тревожное приложение';

  @override
  String get panicKitNoAppPaired => 'Нет сопряжённого приложения';

  @override
  String get panicKitUnpairButton => 'Разорвать сопряжение';

  @override
  String get panicKitUnpairSuccess => 'PanicKit запускает неспаренный';

  @override
  String get sectionDuressUnlock => 'Пароль принуждения для мастер-блокировки';

  @override
  String get duressPasswordTitle => 'Пароль принуждения';

  @override
  String get duressPasswordConfiguredSubtitle =>
      'Включено — ввод этого пароля на экране блокировки запускает режим принуждения';

  @override
  String get duressPasswordNotConfiguredSubtitle =>
      'Задайте отдельный пароль: его ввод на экране блокировки запустит экстренные действия';

  @override
  String get removeDuressPasswordButton => 'Удалить пароль принуждения';

  @override
  String get duressPasswordSetSuccess => 'Пароль принуждения задан';

  @override
  String get duressPasswordRemovedSuccess => 'Пароль принуждения удалён';

  @override
  String get duressPinConfiguredTitle => 'PIN принуждения';

  @override
  String get duressPinConfiguredSubtitle =>
      'Включено — ввод этого PIN запускает режим принуждения';

  @override
  String get duressPinNotConfiguredSubtitle =>
      'Задайте отдельный PIN: его ввод запустит экстренные действия';

  @override
  String get removeDuressPinButton => 'Удалить PIN принуждения';

  @override
  String get duressPinSetSuccess => 'PIN принуждения задан';

  @override
  String get duressPinRemovedSuccess => 'PIN принуждения удалён';

  @override
  String get duressPatternTitle => 'Графический ключ принуждения';

  @override
  String get duressPatternConfiguredSubtitle =>
      'Включено — этот графический ключ запускает режим принуждения';

  @override
  String get duressPatternNotConfiguredSubtitle =>
      'Задайте отдельный графический ключ: его ввод на экране блокировки запустит экстренные действия';

  @override
  String get removeDuressPatternButton => 'Удалить ключ принуждения';

  @override
  String get duressPatternSetSuccess => 'Графический ключ принуждения задан';

  @override
  String get duressPatternRemovedSuccess => 'Ключ принуждения удалён';

  @override
  String get duressMatchesMasterPasswordError =>
      'Пароль принуждения не должен совпадать с мастер-паролем';

  @override
  String get duressMatchesMasterPinError =>
      'Не должен совпадать с основным PIN';

  @override
  String get duressMatchesMasterPatternError =>
      'Не может сравниться с мастером';

  @override
  String get masterMatchesDuressPasswordError =>
      'Мастер-пароль не должен совпадать с паролем принуждения';

  @override
  String get masterMatchesDuressPinError =>
      'Не должен совпадать с PIN принуждения';

  @override
  String get masterMatchesDuressPatternError =>
      'Не должен совпадать с ключом принуждения';

  @override
  String get toolCompositeContainerTitle => 'Композитный контейнер';

  @override
  String get toolCompositeContainerSubtitle =>
      'Встроить и смонтировать зашифрованное хранилище в нескольких медиафайлах';

  @override
  String get compositePasswordChangeNotSupportedMessage =>
      'Изменение пароля не поддерживается для контейнеров';

  @override
  String get compositeNoCarrierFilesFoundError =>
      'Не найдено файлов-носителей для композитного контейнера';

  @override
  String get compositeIncorrectCredentialsOrCarrierMismatchError =>
      'Неправильные учетные данные или несоответствие параметров перевозчика';

  @override
  String get incorrectCredentialsOrInvalidContainer =>
      'Неправильные учетные данные или недействительный контейнер';

  @override
  String get repairTargetFolderVaultOption => 'Хранилище папок';

  @override
  String get repairTargetFolderVaultSubtitle =>
      'Gocryptfs, CryFS или Cryptomator';

  @override
  String get repairFolderVaultHealthyDeepScan =>
      'Никаких проблем не обнаружено - содержимое каждого файла проверено.';

  @override
  String get repairFolderVaultHealthyStructureOnly =>
      'Никаких структурных проблем. Запустите глубокое сканирование с паролем для проверки содержимого файла.';

  @override
  String repairFolderVaultIssuesCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Найдено $count проблемы',
      many: 'Найдено $count проблем',
      few: 'Найдено $count проблемы',
      one: 'Найдена $count проблема',
    );
    return '$_temp0';
  }

  @override
  String get repairFolderVaultStructureOnlySuffix =>
      ' (только структура — для проверки содержимого запустите глубокое сканирование)';

  @override
  String get repairDeepScanWithPasswordButton =>
      'Глубокое сканирование с паролем';

  @override
  String repairFolderVaultSummary(
    Object fixed,
    Object recovered,
    Object removed,
  ) {
    return 'Итог ремонта: исправлено $fixed, восстановлено в /LOST+FOUND $recovered, очищено $removed.';
  }

  @override
  String get repairAndRecoverVaultButton => 'Ремонт и восстановление хранилища';

  @override
  String get repairScanAgainButton => 'Сканировать снова';

  @override
  String panicPurgeCompletedMessage(Object count) {
    return 'Экстренная очистка выполнена (заблокировано: $count).';
  }

  @override
  String get usbPermissionRequiredError => 'Нужно разрешение USB';

  @override
  String get logcatScrollToBottomTooltip => 'Прокрутить вниз';

  @override
  String logcatLinesCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count строки',
      many: '$count строк',
      few: '$count строки',
      one: '$count строка',
    );
    return '$_temp0';
  }

  @override
  String get compositeSpaceTooSmallError =>
      'Распределяемое пространство слишком мало (необходимо не более 300 КБ).';

  @override
  String get compositeInitializingStatusMessage =>
      'Инициирование композитного объема VeraCrypt';

  @override
  String get compositeCreationFailedError =>
      'Не удалось создать композитный контейнер';

  @override
  String get compositeSelectCarriersFirstError =>
      'Сначала выберите файлы оператора';

  @override
  String get compositePasswordOrKeyfileRequiredError =>
      'Требуется пароль или файл ключа';

  @override
  String get compositeMountingStatusMessage => 'Монтаж композитного объема...';

  @override
  String get compositeAuthFailedOrCarrierMismatchError =>
      'Аутентификация не удалась или перевозчик установил несоответствие';

  @override
  String get layoutModeColumnedList => 'Таблица (список со столбцами)';

  @override
  String get longFileNameDisplayLabel => 'Длинные имена файлов';

  @override
  String get longFileNameEllipsizeStartLabel => 'Многоточие в начале';

  @override
  String get longFileNameEllipsizeStartDesc =>
      'Обрезает начало длинных имен; конец и расширение остаются видимыми.';

  @override
  String get longFileNameEllipsizeMiddleLabel => 'Многоточие в середине';

  @override
  String get longFileNameEllipsizeMiddleDesc =>
      'Обрезает середину длинных имен; начало и расширение остаются видимыми.';

  @override
  String get longFileNameEllipsizeEndLabel => 'Многоточие в конце';

  @override
  String get longFileNameEllipsizeEndDesc =>
      'Обрезает конец длинных имен; начало остается видимым.';

  @override
  String get longFileNameMarqueeLabel => 'Бегущая строка';

  @override
  String get longFileNameMarqueeDesc => 'Прокрутите полное имя туда и обратно.';

  @override
  String get showItemActionsMenuLabel => 'Показывать меню «три точки»';

  @override
  String get showItemActionsMenuDesc =>
      'Показать 3-точечное меню на файлах и папках в списке, сетке и видах кладки';

  @override
  String get gridAspectRatioLabel => 'Пропорции ячеек сетки';

  @override
  String get gridAspectSquareLabel => '1:1 (квадрат)';

  @override
  String get gridAspectLandscapeLabel => '16:9 (альбомный)';

  @override
  String get gridAspectPortraitLabel => '9:16 (портретный)';

  @override
  String get autoHideAppBarLabel => 'Auto-hide app bar при прокрутке';

  @override
  String get autoHideAppBarDesc => 'Спрячьте верхнюю планку при прокрутке вниз';

  @override
  String get autoHideToolbarLabel =>
      'Автозащита панели инструментов при прокрутке';

  @override
  String get autoHideToolbarDesc =>
      'Скрыть нижнюю панель инструментов при прокрутке вниз';

  @override
  String get autoHideBreadcrumbBarLabel =>
      'Авто-спрятать строку пути при прокрутке';

  @override
  String get autoHideBreadcrumbBarDesc =>
      'Скрыть полосу тропы при прокрутке вниз';

  @override
  String get useFabForToolbarLabel =>
      'Используйте плавающую кнопку для панели инструментов';

  @override
  String get useFabForToolbarDesc => 'Заменить нижнюю панель плавающей кнопкой';

  @override
  String get bottomSelectionBarLabel => 'Показать бар выбора внизу';

  @override
  String get bottomSelectionBarDesc =>
      'Отображение панели инструментов выбора внизу вместо верхней';

  @override
  String get clipboardFabTapToPaste =>
      'Нажмите, чтобы вставить, держать для деталей';

  @override
  String get storageLocationsTitle => 'Расположения';

  @override
  String get addStorageLocationTitle => 'Добавить расположение';

  @override
  String get renameStorageLocationTitle => 'Переименовать расположение';

  @override
  String get removeStorageLocationTitle => 'Удалить расположение';

  @override
  String removeStorageLocationConfirm(String name) {
    return 'Убрать «$name» из расположений? Файлы не удаляются.';
  }

  @override
  String get storageLocationSelfReferenceError =>
      'Это собственное хранилище приложения и не может быть добавлено в качестве внешнего местоположения. Откройте его из своего списка.';

  @override
  String get internalStorageSubtitle => 'Внутренняя память';

  @override
  String get mediaViewerActionPlayPause => 'Пуск / Пауза';

  @override
  String get mediaViewerActionPlaybackMode => 'Режим воспроизведения';

  @override
  String get mediaViewerActionBookmark => 'Закладка';

  @override
  String get mediaViewerActionDiagnostics => 'Диагностика';

  @override
  String get mediaViewerCustomizeControls => 'Настроить кнопки…';

  @override
  String get mediaPlayerControlsTitle => 'Кнопки медиаплеера';

  @override
  String get resumePlaybackTitle => 'Продолжение просмотра';

  @override
  String get resumePlaybackAskEveryTime => 'Спрашивайте каждый раз';

  @override
  String get resumePlaybackNever => 'Никогда';

  @override
  String get resumePlaybackAlways => 'Всегда';

  @override
  String get resumePlaybackPromptTitle => 'Продолжить воспроизведение?';

  @override
  String resumePlaybackPromptMessage(String position) {
    return 'Продолжить с $position?';
  }

  @override
  String get resumePlaybackStartOver => 'Сначала';

  @override
  String get resumePlaybackResume => 'Продолжить';

  @override
  String get pictureInPictureTitle => 'Автоматическая картинка в картинке';

  @override
  String get pictureInPictureAction => 'Картинка в картинке';

  @override
  String get mediaViewerActionLockControls => 'Заблокировать управление';

  @override
  String get mediaViewerHoldToUnlock => 'Удерживайте для разблокировки';

  @override
  String get keepAudioPlayingTitle =>
      'Продолжайте проигрывать аудио после закрытия';

  @override
  String get mediaControlsResetSuccess =>
      'Медиа-контроль сбрасывается по умолчанию';

  @override
  String get playbackAndDisplayHeader => 'Воспроизведение и экран';

  @override
  String get showProgressBarTitle => 'Шоу Прогресс Бар (Scrubber)';

  @override
  String get scrubPreviewStyleTitle => 'Стиль предпросмотра перемотки';

  @override
  String get scrubPreviewMiniBoxLabel => 'Мини-окно';

  @override
  String get scrubPreviewMiniBoxDesc => 'Маленький эскиз над панелью поиска';

  @override
  String get scrubPreviewFullscreenLabel => 'Полный экран';

  @override
  String get scrubPreviewFullscreenDesc =>
      'Большой кадр заполняет экран, пока вы перетаскиваете панель поиска';

  @override
  String get showTransportControlsOnPhotosTitle =>
      'Транспортный контроль на фотографиях';

  @override
  String get statusBadgeTitle => 'Значок состояния';

  @override
  String get statusBadgeSubtitle =>
      'Показывает обратный отсчет слайд-шоу, пока играет слайд-шоу';

  @override
  String get topBarActionsHeader => 'Кнопки верхней панели';

  @override
  String get topBarActionsEmptyHint =>
      'Перетащите действия здесь, чтобы прижать к Top Bar';

  @override
  String get bottomDockActionsHeader => 'Кнопки нижней панели';

  @override
  String get bottomDockActionsEmptyHint =>
      'Перетаскивайте действия сюда, чтобы прикрепить к нижней доке';

  @override
  String get moreMenuActionsHeader => 'Кнопки меню (•••)';

  @override
  String get moreMenuActionsEmptyHint =>
      'Перетащите действия здесь для выпадающего меню Top Bar';

  @override
  String get advancedSettingsActionsHeader =>
      'Продвинутые настройки (Overflow)';

  @override
  String get advancedSettingsActionsEmptyHint =>
      'Перетащите сюда действия для панели расширенных настроек';

  @override
  String get moveToAdvancedSettingsTooltip =>
      'Перейдите к расширенным настройкам';

  @override
  String get vaultsSectionTitle => 'Хранилища';

  @override
  String get lockVaultTooltip => 'Заблокировать хранилище';

  @override
  String get lockAllVaultsTitle => 'Заблокировать всё';

  @override
  String get contentsLabel => 'Содержание';

  @override
  String get totalSizeLabel => 'Общий размер';

  @override
  String folderItemCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count элемента',
      many: '$count элементов',
      few: '$count элемента',
      one: '$count элемент',
      zero: 'Пусто',
    );
    return '$_temp0';
  }

  @override
  String get calculatingFolderStats => 'Вычисление...';

  @override
  String get videoGesturesHeader => 'Жесты и масштаб видео';

  @override
  String get swipeToSeekTitle => 'Перемотка свайпом';

  @override
  String get swipeToDismissTitle => 'Закрытие свайпом';

  @override
  String get edgeSwipeBrightnessTitle => 'Жест яркости';

  @override
  String get edgeSwipeBrightnessSubtitle =>
      'Прокрутите около левого края, чтобы настроить яркость экрана';

  @override
  String get edgeSwipeVolumeTitle => 'Жест громкости';

  @override
  String get edgeSwipeVolumeSubtitle =>
      'Прокрутка около правого края для регулировки объема';

  @override
  String get edgeSwipeHudTitle => 'Показать индикатор жеста';

  @override
  String get edgeSwipeWidthTitle => 'Ширина краевой зоны';

  @override
  String get pinchZoomOutTitle => 'Разрешить уменьшение';

  @override
  String get minZoomTitle => 'Минимальный масштаб';

  @override
  String get holdSpeedMultiplierTitle =>
      'Скорость торможения - Fast-Forward Speed';

  @override
  String get defaultAspectRatioTitle => 'Соотношение сторон по умолчанию';

  @override
  String get aspectRatioModeLabel => 'Соотношение сторон';

  @override
  String get aspectRatioBestFit => 'Подогнать';

  @override
  String get aspectRatioFill => 'Заполнить';

  @override
  String get aspectRatio16x9 => '16:9';

  @override
  String get aspectRatio4x3 => '4:3';

  @override
  String get aspectRatioCentre => 'Центр';

  @override
  String get autoSyncMenuAction => 'Автосинхронизация...';

  @override
  String get autoSyncSheetTitle => 'Автосинхронизация';

  @override
  String get autoSyncSheetIntro =>
      'Сохраняет эту папку и другую в синхронизации. Если файл изменился с обеих сторон, обе версии сохраняются, если вы не решите иначе.';

  @override
  String get autoSyncTargetSection => 'Синхронизировать с';

  @override
  String get autoSyncChooseFolder => 'Выберите папку';

  @override
  String get autoSyncTargetNotSetHere =>
      'Это правило было установлено на другом устройстве. Выберите папку для использования здесь.';

  @override
  String get autoSyncPickerSideLabel => 'Папка назначения';

  @override
  String get autoSyncDirectionSection => 'Направление';

  @override
  String get autoSyncDirectionTwoWay => 'В обе стороны';

  @override
  String get autoSyncDirectionTwoWayHint =>
      'Изменения с обеих сторон копируются с другой стороны.';

  @override
  String get autoSyncDirectionVaultToTarget => 'Из хранилища в папку';

  @override
  String get autoSyncDirectionVaultToTargetHint =>
      'Резервная копия: папка повторяет хранилище. Изменения в папке не переносятся обратно.';

  @override
  String get autoSyncDirectionTargetToVault => 'Из папки в хранилище';

  @override
  String get autoSyncDirectionTargetToVaultHint =>
      'Импорт: хранилище следует за папкой. Изменения в хранилище не копируются.';

  @override
  String get autoSyncConflictSection => 'Если обе стороны изменили файл';

  @override
  String get autoSyncConflictKeepBoth => 'Сохранять обе версии';

  @override
  String get autoSyncConflictKeepBothHint =>
      'Другая версия хранится в виде переименованной копии с обеих сторон.';

  @override
  String get autoSyncConflictKeepNewer => 'Оставлять более новую';

  @override
  String get autoSyncConflictKeepNewerHint =>
      'Сохраняет и то, и другое, когда не может сказать, что новее.';

  @override
  String get autoSyncConflictVaultWins => 'Приоритет у хранилища';

  @override
  String get autoSyncConflictVaultWinsHint => 'Версия папки заменена.';

  @override
  String get autoSyncConflictTargetWins => 'Приоритет у папки';

  @override
  String get autoSyncConflictTargetWinsHint => 'Версия хранилища заменена.';

  @override
  String get autoSyncOptionsSection => 'Варианты';

  @override
  String get autoSyncOnUnlockTitle =>
      'Синхронизация, когда хранилище разблокировано';

  @override
  String get autoSyncLiveTitle => 'Синхронизировать, пока разблокировано';

  @override
  String get autoSyncLiveSubtitle =>
      'Периодически проверяет изменения, пока хранилище открыто. Не все изменения замечаются мгновенно.';

  @override
  String get autoSyncDeleteTitle => 'Переносить удаления';

  @override
  String get autoSyncDeleteSubtitle =>
      'Удаление файла с одной стороны удаляет его с другой. Удаления приостанавливаются, если папка выглядит неожиданно пустой.';

  @override
  String get autoSyncDeleteSourceAfterImportTitle =>
      'Удалить исходные файлы после импорта';

  @override
  String get autoSyncDeleteSourceAfterImportSubtitle =>
      'Только из папки в хранилище. Исходный файл удаляется после записи копии в хранилище и совпадения SHA-256.';

  @override
  String get autoSyncIgnoreLabel => 'Пропустить файлы и папки, соответствующие';

  @override
  String get autoSyncIgnoreHelper =>
      'Один шаблон на строку: *.tmp соответствует именам в любом месте; node modules пропускает эту папку в любом месте; Projects/old пропускает этот путь из корня синхронизации.';

  @override
  String get autoSyncNeverSynced => 'Ещё не синхронизировано';

  @override
  String autoSyncLastSynced(String time) {
    return 'Последняя синхронизация: $time';
  }

  @override
  String autoSyncReportSummary(int copied, int deleted, int kept) {
    return 'Скопировано: $copied · удалено: $deleted · конфликтов сохранено: $kept';
  }

  @override
  String autoSyncReportFailed(int count) {
    return 'Не удалось синхронизировать файлов: $count';
  }

  @override
  String get autoSyncReportDeletionsPaused =>
      'Удаления приостановлены: папка неожиданно оказалась пустой или удалить пришлось бы слишком много файлов.';

  @override
  String get autoSyncReportIncomplete =>
      'Часть папки не могла быть прочитана, поэтому эти файлы остались одни.';

  @override
  String get autoSyncSyncNow => 'Синхронизировать сейчас';

  @override
  String get autoSyncRemove => 'Удалить автосинхронизацию';

  @override
  String get autoSyncRemoveTitle => 'Удалить автосинхронизацию?';

  @override
  String get autoSyncRemoveMessage =>
      'Синхронизация прекращается для этой папки. Файлы в обеих папках остаются такими, какие они есть.';

  @override
  String get autoSyncSaved => 'Автосинхронизация сохранена';

  @override
  String get autoSyncStarted => 'Синхронизация началась';

  @override
  String get autoSyncRemoved => 'Автосинхронизация удалена';

  @override
  String get autoSyncSaveFailed =>
      'Не удалось сохранить настройки автосинхронизации';

  @override
  String get autoSyncUnavailable =>
      'Синхронизация сейчас недоступна для этого хранилища.';

  @override
  String get autoSyncProblemNoTarget => 'Выберите папку для синхронизации.';

  @override
  String get autoSyncProblemOverlapsTarget =>
      'Папка синхронизации не может быть внутри этой папки или содержать ее.';

  @override
  String get autoSyncProblemOverlapsOtherRule =>
      'Эта папка, выше или внутри нее, уже имеет автосинхронизацию.';

  @override
  String get autoSyncProblemTargetIsVault =>
      'В этой папке лежат зашифрованные данные хранилища. Разблокируйте его и выберите в списке хранилищ.';

  @override
  String get autoSyncReadOnlyNotice =>
      'Это хранилище только для чтения, поэтому автосинхронизация не может быть сохранена.';

  @override
  String get autoSyncConfigUnreadable =>
      'Настройки автосинхронизации этого хранилища не могли быть прочитаны.';

  @override
  String autoSyncBannerRunning(String target, int done, int total) {
    return 'Синхронизация с «$target» · $done из $total';
  }

  @override
  String get autoSyncBannerAttention =>
      'Некоторые папки не полностью синхронизировались. Смотрите настройки автоматической синхронизации папки для деталей.';

  @override
  String autoSyncAttentionOne(String folder) {
    return '$folder: синхронизация не завершена';
  }

  @override
  String autoSyncAttentionMany(int count) {
    return 'Не полностью синхронизированных папок: $count';
  }

  @override
  String get autoSyncReviewAction => 'Проверить';

  @override
  String get autoSyncNotificationTitle => 'Синхронизация папок';

  @override
  String autoSyncNotificationProgress(int done, int total) {
    return 'Файлов: $done из $total';
  }

  @override
  String get quickCaptureSettingsTitle => 'Быстрая съёмка';

  @override
  String get quickCaptureSettingsSubtitle =>
      'Быстрые настройки плитки и ярлык домашнего экрана для захвата прямо в хранилище';

  @override
  String get quickCaptureTileToggleSubtitle =>
      'Открывает камеру прямо из быстрых настроек без PIN и графического ключа. Хранилище всё равно нужно выбрать и разблокировать перед сохранением.';

  @override
  String get quickCaptureAddShortcutTitle => 'Добавить на домашний экран';

  @override
  String get quickCaptureAddShortcutSubtitle =>
      'Выберите значок Quick Capture на домашнем экране, если его поддерживает ваша пусковая установка';

  @override
  String get quickCaptureShortcutRequestedMessage =>
      'Запрошенный - проверьте свой домашний экран';

  @override
  String get quickCaptureShortcutUnsupportedMessage =>
      'Ваша пусковая установка не поддерживает точечные ярлыки';

  @override
  String quickCaptureSavedToast(String name, String destination) {
    return '$name сохранено в «$destination»';
  }

  @override
  String get appLockBehaviorTitle => 'Поведение блокировки приложения';

  @override
  String get lockAppOnScreenOffTitle => 'Блокировать при выключении экрана';

  @override
  String get lockAppOnScreenOffSubtitle =>
      'Показывать экран блокировки сразу после выключения экрана';

  @override
  String get settingsHubStorageSubtitle =>
      'Доступ к хранению, справочная служба и общий лист';

  @override
  String get settingsHubFileHandlingSubtitle =>
      'Автооткрытые, миниатюры и ассоциации файлов';

  @override
  String get settingsHubAdvancedSubtitle =>
      'Резервное копирование, debug logs & logcat';

  @override
  String get toolPasswordInterchangeTitle => 'Импорт / экспорт паролей';

  @override
  String get toolPasswordInterchangeSubtitle =>
      'Переместить логины и заметки из KeePass, Bitwarden и многое другое';

  @override
  String get toolsSectionPasswordManager => 'Менеджер паролей';

  @override
  String get passwordInterchangeExportTab => 'Экспорт';

  @override
  String get passwordInterchangeImportTab => 'Импорт';

  @override
  String get passwordInterchangeSourceHeader => 'Из';

  @override
  String get passwordInterchangeChooseFolder => 'Выберите папку в хранилище';

  @override
  String get passwordInterchangeIncludeSubfolders => 'Включая подпапки';

  @override
  String get passwordInterchangeFormatLabel => 'Формат файла';

  @override
  String get passwordInterchangeConfirmPassword => 'Подтвердить пароль';

  @override
  String get passwordInterchangePasswordsDontMatch => 'Пароли не совпадают';

  @override
  String get passwordInterchangeRunExport => 'Экспорт';

  @override
  String passwordInterchangeExportReady(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count записи готовы к экспорту',
      many: '$count записей готовы к экспорту',
      few: '$count записи готовы к экспорту',
      one: '$count запись готова к экспорту',
    );
    return '$_temp0';
  }

  @override
  String get passwordInterchangeSaveToDevice => 'Сохранить на устройство…';

  @override
  String get passwordInterchangeSaved => 'Сохранено.';

  @override
  String get passwordInterchangeFileHeader => 'Файл';

  @override
  String get passwordInterchangeChooseFile => 'Выберите файл...';

  @override
  String get passwordInterchangeReadFile => 'Читать файл';

  @override
  String passwordInterchangeFoundItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Найдено $count записи',
      many: 'Найдено $count записей',
      few: 'Найдено $count записи',
      one: 'Найдена $count запись',
    );
    return '$_temp0';
  }

  @override
  String get passwordInterchangeSelectAll => 'Выбрать всё';

  @override
  String get passwordInterchangeSelectNone => 'Снять выделение';

  @override
  String passwordInterchangeWarningsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Не удалось прочитать $count строки',
      many: 'Не удалось прочитать $count строк',
      few: 'Не удалось прочитать $count строки',
      one: 'Не удалось прочитать $count строку',
    );
    return '$_temp0';
  }

  @override
  String get passwordInterchangeDestinationHeader => 'Сохранить в';

  @override
  String get passwordInterchangeMirrorFolders => 'Воссоздавать папки';

  @override
  String passwordInterchangeRunImport(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Импортировать $count записи',
      many: 'Импортировать $count записей',
      few: 'Импортировать $count записи',
      one: 'Импортировать $count запись',
    );
    return '$_temp0';
  }

  @override
  String passwordInterchangeImportedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Импортировано $count записи',
      many: 'Импортировано $count записей',
      few: 'Импортировано $count записи',
      one: 'Импортирована $count запись',
    );
    return '$_temp0';
  }

  @override
  String passwordInterchangeSkippedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Пропущено $count записи',
      many: 'Пропущено $count записей',
      few: 'Пропущено $count записи',
      one: 'Пропущена $count запись',
    );
    return '$_temp0';
  }

  @override
  String autoLockIndicatorLocksAfter(String duration) {
    return 'Блокировка по бездействию: $duration';
  }

  @override
  String autoLockIndicatorLocksAfterTooltip(String duration) {
    return 'Блокируется после $duration бездействия (сбрасывается при работе с приложением)';
  }

  @override
  String get badgeExperimental => 'Экспериментально';

  @override
  String get createCompositeHintPrompt =>
      'Скрыть хранилище, прикрепив его куски к обычным файлам?';

  @override
  String get createCompositeHintAction =>
      'Открыть мастер композитного контейнера';

  @override
  String get plainDiskImageNotice =>
      'Незашифрованное изображение диска — для его установки не нужен пароль.';

  @override
  String storageLocationUnavailable(String name) {
    return 'Расположение «$name» недоступно или отключено.';
  }

  @override
  String get fieldIssuer => 'Издатель';

  @override
  String get fieldAuthenticatorAccount => 'Учётная запись';

  @override
  String get fieldSecretKey => 'Секретный ключ';

  @override
  String get fieldTotpAlgorithm => 'Алгоритм (по умолчанию: SHA1)';

  @override
  String get fieldTotpDigits => 'Цифр (по умолчанию: 6)';

  @override
  String get fieldTotpPeriod => 'Refresh Interval, секунды (по умолчанию: 30)';

  @override
  String get authenticatorScreenTitle => 'Аутентификатор';

  @override
  String get authenticatorEmptyStateTitle =>
      'Аутентификационных кодов пока нет';

  @override
  String get authenticatorEmptyStateMessage =>
      'Добавьте секрет TOTP к элементу пароля или создайте элемент Authenticator в любом разблокированном хранилище, чтобы увидеть здесь живые коды.';

  @override
  String get authenticatorNoVaultsUnlockedMessage =>
      'Разблокируйте хранилище, чтобы увидеть его записи и коды.';

  @override
  String get authenticatorCodeLabel => 'Код';

  @override
  String get authenticatorInvalidSecretError => 'Недействительный секрет';

  @override
  String get authenticatorAddButtonTooltip => 'Добавить аутентификатор';

  @override
  String get authenticatorChooseVaultTitle => 'Выберите хранилище';

  @override
  String get authenticatorOpenItemTooltip => 'Открыть запись';

  @override
  String get authenticatorNextCodeLabel => 'Следующий код';

  @override
  String get authenticatorNextCodePrefix => 'Следующий';

  @override
  String get authenticatorCopyNextCodeTooltip => 'Копировать следующий код';

  @override
  String get authenticatorSettingsTitle => 'Настройки защищённых записей';

  @override
  String get authenticatorEnableTitle => 'Включить защищённые записи';

  @override
  String get authenticatorEnableSubtitle =>
      'Искать защищённые записи и коды 2FA в разблокированных хранилищах';

  @override
  String get authenticatorShowCodesTitle => 'Показать коды проверки';

  @override
  String get authenticatorShowCodesSubtitle =>
      'Отображайте цифры открыто, а не маскируйте их для конфиденциальности';

  @override
  String get authenticatorSearchPlacementLabel => 'Положение строки поиска';

  @override
  String get authenticatorPlacementBottom => 'Внизу';

  @override
  String get authenticatorPlacementTop => 'Вверху';

  @override
  String get authenticatorInterchangeSection => 'Импорт и экспорт';

  @override
  String get scanQrCodeTooltip => 'Сканировать QR-код';

  @override
  String get qrScannerTitle => 'Сканировать QR-код';

  @override
  String get qrScannerHint => 'Выравнивание QR-кода в кадре';

  @override
  String get qrCodeScannedSuccess => 'QR-код успешно сканируется';

  @override
  String get invalidQrCodeError => 'Это не QR-код 2FA';

  @override
  String get immediateAutoLockOptionSubtitle =>
      'Блокируется при выключении экрана или сворачивании приложения';

  @override
  String get autoLockIndicatorLocksImmediately => 'Блокировать сразу';

  @override
  String get quickActionLockModeLeaveAsFoundLabel => 'Не менять состояние';

  @override
  String get quickActionLockModeLeaveAsFoundSubtitle =>
      'Блокировать, только если хранилище было заблокировано до сохранения';

  @override
  String get quickActionLockModeAlwaysLockLabel => 'Всегда блокировать';

  @override
  String get quickActionLockModeAlwaysLockSubtitle =>
      'Заблокировать хранилище сразу после сохранения';

  @override
  String get quickActionLockModeLeaveOpenLabel => 'Не блокировать';

  @override
  String get quickActionLockModeLeaveOpenSubtitle =>
      'Оставить разблокированным и следовать таймерам автоблокировки';

  @override
  String get textEditorThemeMenuItem => 'Оформление редактора…';

  @override
  String get textEditorThemeSheetTitle => 'Оформление редактора';

  @override
  String get textEditorBackgroundSectionTitle => 'Фон';

  @override
  String get textEditorSyntaxThemeSectionTitle => 'Тема подсветки синтаксиса';

  @override
  String get textEditorBackgroundMatchTheme => 'Как в теме';

  @override
  String get textEditorBackgroundAmoledBlack => 'Чёрный AMOLED';

  @override
  String get textEditorBackgroundDarkSlate => 'Тёмный сланец';

  @override
  String get textEditorBackgroundClassicLight => 'Классическая светлая';

  @override
  String get textEditorBackgroundSepia => 'Сепия';

  @override
  String get textEditorSyntaxThemeAuto => 'Автомат';

  @override
  String get textEditorSyntaxThemeOneDark => 'One Dark';

  @override
  String get textEditorSyntaxThemeDracula => 'Дракула';

  @override
  String get textEditorSyntaxThemeGithubLight => 'GitHub Light';

  @override
  String get textEditorSyntaxThemeMonokai => 'Monokai';

  @override
  String get textEditorSyntaxThemeNord => 'Nord';

  @override
  String get textEditorRelativeLineNumbersLabel => 'Относительные номера строк';

  @override
  String get textEditorRelativeLineNumbersDescription =>
      'Показать расстояние каждой строки от курсора вместо его абсолютного числа';

  @override
  String get textEditorAutoSaveLabel => 'Автосохранение';

  @override
  String get textEditorShowLineNumbersLabel => 'Номера строк';

  @override
  String get textEditorShowAccessoryBarLabel => 'Показать ярлык клавиатуры';

  @override
  String textEditorFontSizeLabel(int size) {
    return 'Размер шрифта: $size pt';
  }

  @override
  String get textEditorCustomizeKeyBarLabel => 'Настройка символов Shortcut';

  @override
  String get textEditorCustomizeKeyBarDescription =>
      'Редактировать и переупорядочивать символы, показанные выше клавиатуры';

  @override
  String get textEditorCustomizeKeyBarTitle => 'Настроить символы';

  @override
  String get textEditorCustomizeKeyBarHint => 'Символы через пробел';

  @override
  String get textEditorSaveAsMenuItem => 'Сохранить как…';

  @override
  String get textEditorSaveAsDialogTitle => 'Сохранить как';

  @override
  String get textEditorSaveAsButton => 'Сохранить как';

  @override
  String get textEditorFileAlreadyExistsError =>
      'Файл с таким именем уже существует';

  @override
  String get textEditorProjectFilesTitle => 'Файлы проекта';

  @override
  String get textEditorResetToDefault => 'Сбросить настройки';

  @override
  String get textEditorLivePreviewTitle => 'Предпросмотр';

  @override
  String get textEditorReadOnly => 'Только чтение';

  @override
  String get selectImageTitle => 'Выберите изображение';

  @override
  String get noImagesFoundMessage => 'Изображений в этой папке нет.';

  @override
  String get textEditorShowSymbolsBarLabel => 'Показывать строку символов';

  @override
  String get textEditorShowSymbolsBarDescription =>
      'Показать быструю пунктуацию и ярлыки скобки';

  @override
  String get textEditorShowActionsBarLabel => 'Показывать строку действий';

  @override
  String get textEditorCustomizeActionsLabel => 'Настроить кнопки действий';

  @override
  String get textEditorCustomizeActionsTitle => 'Настроить действия';

  @override
  String get actionRedo => 'Повторить';

  @override
  String get actionCursorLeft => 'Курсор влево';

  @override
  String get actionCursorRight => 'Курсор вправо';

  @override
  String get actionSelectWord => 'Выделить слово';

  @override
  String get actionCut => 'Вырезать';

  @override
  String get actionFind => 'Найти и заменить';

  @override
  String get actionWordWrap => 'Перенос строк';

  @override
  String get actionGoToLine => 'Перейти к строке';

  @override
  String get actionGoToStart => 'В начало';

  @override
  String get actionGoToEnd => 'В конец';

  @override
  String get actionIndent => 'Увеличить отступ';

  @override
  String get actionOutdent => 'Уменьшить отступ';

  @override
  String get actionFormat => 'Форматировать код';

  @override
  String get actionReadOnly => 'Режим «только чтение»';

  @override
  String get screenLockOnlyAutoLockOption => 'Только блокировка экрана';

  @override
  String get screenLockOnlyAutoLockOptionSubtitle =>
      'Блокируется только при выключении экрана, а не при сворачивании приложения';

  @override
  String get authenticatorScanQrSubtitle =>
      'Сканирование одного кода или передача QR-кода Google Authenticator';

  @override
  String get authenticatorImportBackupsSubtitle =>
      'Импорт из резервных копий Aegis, 2FAS, Bitwarden, Ente, Proton или и OTP';

  @override
  String authenticatorGoogleAuthImportSuccess(int count) {
    return 'Импортировано учётных записей из Google Authenticator: $count';
  }

  @override
  String get authenticatorMultiQrTitle => 'Обнаружены дополнительные QR-коды';

  @override
  String get authenticatorMultiQrMessage =>
      'Google Authenticator разделил этот экспорт на несколько QR-кодов. Сканировать следующий?';

  @override
  String get authenticatorScanNextQr => 'Сканировать дальше';

  @override
  String authenticatorGoogleAuthImportError(String error) {
    return 'Не удалось импортировать QR Google Authenticator: $error';
  }

  @override
  String get passwordInterchangeOptionalPasswordHelper =>
      'Только если эта резервная копия защищена паролем';

  @override
  String authenticatorSingleAccountImportedHint(String title) {
    return 'Заполнено по первой учётной записи ($title). Чтобы импортировать все, сканируйте на экране защищённых записей.';
  }

  @override
  String get authenticatorHotpReadOnlyError =>
      'Хранилище только для чтения - счетчик HOTP не может продвинуться.';

  @override
  String get authenticatorHotpSaveError =>
      'Не удалось сохранить новый счётчик HOTP.';

  @override
  String get authenticatorGenerateNextCode => 'Создать следующий код';

  @override
  String get actionSelectAll => 'Выбрать всё';

  @override
  String get textEditorSelectAllMenuItem => 'Выбрать всё';

  @override
  String get textEditorShowCaretScrubberLabel => 'Ползунок курсора';

  @override
  String get textEditorShowCaretScrubberDescription =>
      'Драг-полоса для точного движения курсора';

  @override
  String get textEditorShowStatusBarLabel => 'Строка состояния';

  @override
  String textEditorCursorPosition(int line, int column) {
    return 'Стр $line, стлб $column';
  }

  @override
  String get textEditorNewFileTooltip => 'Новый файл';

  @override
  String get textEditorCloseOtherTabs => 'Закрыть остальные';

  @override
  String get textEditorCloseAllTabs => 'Закрыть все';

  @override
  String get textEditorRevertToSaved => 'Вернуть сохранённое';

  @override
  String get textEditorRevertDialogTitle => 'Отменить изменения?';

  @override
  String get textEditorRevertDialogMessage =>
      'Отбросьте несохраненные правки и перезагрузите файл из хранилища?';

  @override
  String get revertButton => 'Вернуть';

  @override
  String get textEditorNewFolderTooltip => 'Новая папка';

  @override
  String get textEditorNewFolderFieldLabel => 'Имя папки';

  @override
  String get textEditorRenameMenuItem => 'Переименовать';

  @override
  String get textEditorRenameDialogTitle => 'Переименовать';

  @override
  String get textEditorMoveToMenuItem => 'Переместить в…';

  @override
  String get textEditorMoveToDialogTitle => 'Переместить в папку';

  @override
  String get textEditorMoveHereButton => 'Переместить сюда';

  @override
  String textEditorDeleteConfirmTitle(String name) {
    return 'Удалить $name?';
  }

  @override
  String textEditorDeleteConfirmMessage(String name) {
    return 'Удалить «$name»? Отменить нельзя.';
  }

  @override
  String get videoEditorEditAction => 'Редактировать видео';

  @override
  String get videoEditorExportAction => 'Экспорт';

  @override
  String get videoEditorTimelineLabel => 'Шкала времени видео';

  @override
  String get videoEditorSetStart => 'Задать начало';

  @override
  String get videoEditorSetEnd => 'Задать конец';

  @override
  String get videoEditorAddSegment => 'Добавить';

  @override
  String get videoEditorSplit => 'Разделить';

  @override
  String get videoEditorModeKeep => 'Оставить';

  @override
  String get videoEditorModeCutOut => 'Вырезать';

  @override
  String get videoEditorNoSegments =>
      'Пока нет сегментов. Переместите игровую головку и нажмите Add.';

  @override
  String videoEditorOutputSummary(int count, String duration) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Результат: $count клипа · $duration',
      many: 'Результат: $count клипов · $duration',
      few: 'Результат: $count клипа · $duration',
      one: 'Результат: $count клип · $duration',
    );
    return '$_temp0';
  }

  @override
  String get videoEditorBoundaryInvalid =>
      'Это оставит сегмент слишком коротким.';

  @override
  String get videoEditorNoRoom => 'Здесь нет места для сегмента.';

  @override
  String get videoEditorNothingToExport => 'Экспортировать нечего.';

  @override
  String get videoEditorReadOnly =>
      'Это хранилище только для чтения, поэтому отредактированное видео не может быть сохранено.';

  @override
  String videoEditorLoadFailed(String message) {
    return 'Не удалось открыть видео: $message';
  }

  @override
  String get videoEditorZoomIn => 'Увеличить';

  @override
  String get videoEditorZoomOut => 'Уменьшить';

  @override
  String get videoEditorZoomFit => 'По размеру экрана';

  @override
  String get videoEditorPrevFrame => 'Предыдущий кадр';

  @override
  String get videoEditorNextFrame => 'Следующий кадр';

  @override
  String get videoEditorPrevKeyframe => 'Предыдущий ключевой кадр';

  @override
  String get videoEditorNextKeyframe => 'Следующий ключевой кадр';

  @override
  String get videoEditorExporting => 'Экспорт видео';

  @override
  String videoEditorCutting(int current, int total) {
    return 'Обрезка клипа $current из $total';
  }

  @override
  String get videoEditorCuttingOne => 'Обрезка…';

  @override
  String get videoEditorSaving => 'Сохранение…';

  @override
  String videoEditorSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Сохранено $count видео',
      many: 'Сохранено $count видео',
      few: 'Сохранено $count видео',
      one: 'Сохранено $count видео',
    );
    return '$_temp0';
  }

  @override
  String get videoEditorAudioDropped =>
      'Некоторые звуковые дорожки невозможно скопировать.';

  @override
  String videoEditorExportFailed(String message) {
    return 'Ошибка экспорта: $message';
  }

  @override
  String get videoEditorExportCancelled => 'Экспорт отменен';

  @override
  String get videoEditorExportTitle => 'Экспорт';

  @override
  String videoEditorExportSummary(int count, String duration) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count клипа · $duration',
      many: '$count клипов · $duration',
      few: '$count клипа · $duration',
      one: '$count клип · $duration',
    );
    return '$_temp0';
  }

  @override
  String get videoEditorExportMerge => 'Объединить в одно видео';

  @override
  String get videoEditorExportSeparate => 'Сохранить как отдельные видео';

  @override
  String get videoEditorLosslessNote =>
      'Порезы без потерь: ничего не перекодируется. Клипы начинаются на клавиатуре перед вашей начальной точкой и заканчиваются на клавиатуре после вашей конечной точки. Бары под графиком показывают, что будет сохранено.';

  @override
  String get videoEditorAnalyzing => 'Анализ видео...';

  @override
  String get videoEditorDiscardTitle => 'Отменить изменения?';

  @override
  String get videoEditorDiscardMessage =>
      'Есть несохранённые изменения. Отменить их?';

  @override
  String get videoEditorDiscardAction => 'Не сохранять';

  @override
  String get videoEditorPreviewCut => 'Предварительный просмотр';

  @override
  String get videoEditorSegments => 'Сегменты';

  @override
  String get videoEditorReplaceOriginal => 'Заменить исходное видео';

  @override
  String get videoEditorCustomFileName => 'Имя выходного файла';

  @override
  String get videoEditorSubtitlesWarning =>
      'Встроенные подзаголовки не могут быть сохранены в экспорте без потерь.';

  @override
  String get videoEditorRemoveSection => 'Удалить раздел';

  @override
  String get fileSkinScreenTitle => 'Оформление файлового менеджера';

  @override
  String get fileSkinSectionHeader => 'Внешний вид';

  @override
  String get fileSkinEntryTitle => 'Тема оформления';

  @override
  String get fileSkinPreviewHeader => 'Предварительный просмотр';

  @override
  String get fileSkinPresetsHeader => 'Темы оформления';

  @override
  String get fileSkinFoldersHeader => 'Папки';

  @override
  String get fileSkinTextHeader => 'Текст';

  @override
  String get fileSkinIconStyleLabel => 'Стиль значков';

  @override
  String get fileSkinContainerLabel => 'Фон значка';

  @override
  String get fileSkinIconColorLabel => 'Цвет значка';

  @override
  String get fileSkinCustomIconColorLabel => 'Свой цвет значка';

  @override
  String get fileSkinNameColorLabel => 'Цвет имени';

  @override
  String get fileSkinDetailsColorLabel => 'Цвет сведений';

  @override
  String get fileSkinMonospaceLabel => 'Моноширинные имена';

  @override
  String get fileSkinMonospaceDesc =>
      'Используйте шрифт фиксированной ширины для имен файлов и папок';

  @override
  String get fileSkinIconFamilyDefault => 'По умолчанию';

  @override
  String get fileSkinIconFamilyRounded => 'Скруглённые';

  @override
  String get fileSkinIconFamilySharp => 'Острые';

  @override
  String get fileSkinContainerFilled => 'Заливка';

  @override
  String get fileSkinContainerOutlined => 'Контурные';

  @override
  String get fileSkinContainerNone => 'Нет';

  @override
  String get fileSkinColorAuto => 'Авто';

  @override
  String get fileSkinColorAccent => 'Акцент темы';

  @override
  String get fileSkinColorNeutral => 'нейтральный';

  @override
  String get fileSkinColorCustom => 'Свой';

  @override
  String get fileSkinColorDefault => 'По умолчанию';

  @override
  String get fileSkinPresetClassic => 'Классика';

  @override
  String get fileSkinPresetMinimalOutline => 'Минималистичный контур';

  @override
  String get fileSkinPresetFrames => 'Рамки';

  @override
  String get fileSkinPresetVivid => 'Яркая';

  @override
  String get fileSkinPresetTerminal => 'Терминал';

  @override
  String get fileSkinPresetCustom => 'Своя';

  @override
  String get compositeArchiveCarrierBlockingWarning =>
      'Удалите архив, чтобы продолжить. Архивы не могут быть составными носителями, потому что добавление хранилища может повредить их.';

  @override
  String get compositeArchiveCarrierRowWarning =>
      'Неподдерживаемый архив — удалите его из подборки.';

  @override
  String get videoEditorKeepModeDescription =>
      'Экспортируйте выбранные сегменты и откажитесь от всего остального.';

  @override
  String get videoEditorCutOutModeDescription =>
      'Удалите выбранные сегменты и экспортируйте оставшиеся кадры.';

  @override
  String get tapEdgesToNavigateTitle => 'Переход касанием краёв';

  @override
  String get doubleTapPlayPauseTitle => 'Двойное касание: пуск / пауза';

  @override
  String get doubleTapSkipTitle => 'Двойное касание: перемотка';

  @override
  String get doubleTapSkipDurationTitle => 'Шаг перемотки';

  @override
  String get loopPlaylistTitle => 'Повторять плейлист';

  @override
  String get showFileNamesInMediaNotificationTitle =>
      'Имена файлов в медиауведомлениях';

  @override
  String get showFileNamesInMediaNotificationSubtitle =>
      'Отображает расшифрованные имена файлов в уведомлении, экране блокировки и на подключенных устройствах.';

  @override
  String get textEditorEncodingTooltip => 'Кодировка текста';

  @override
  String get textEditorEncodingEncodeError =>
      'Некоторые символы не могут быть сохранены с помощью этого кодирования.';

  @override
  String get textEditorShowTabBarLabel => 'Вкладки редактора';

  @override
  String get textEditorAutoHideTabBarLabel => 'Скрыть вкладки при прокрутке';

  @override
  String get textEditorAutoHideTabBarDescription =>
      'Спрячьте панель вкладок при прокрутке вниз; прокрутите вверх, чтобы показать его снова.';

  @override
  String get lockWaitingForOperationsMessage =>
      'Ожидание завершения операций перед блокировкой…';

  @override
  String get mirrorSyncActivityLabel => 'Сохранение изменений хранилища';

  @override
  String get seekGestureSensitivityTitle => 'Чувствительность перемотки жестом';

  @override
  String get volumeGestureSensitivityTitle =>
      'Чувствительность жестов громкости';

  @override
  String get brightnessGestureSensitivityTitle =>
      'Чувствительность жеста яркости';

  @override
  String get thumbnailSettingsHeader => 'Создание миниатюр';

  @override
  String get thumbnailGenerationStrategyTitle => 'Выбор кадра для миниатюры';

  @override
  String get thumbnailFirstFrameOption => 'Первый кадр';

  @override
  String get thumbnailPercentageFrameOption => 'Кадр в заданной позиции';

  @override
  String get thumbnailHybridOption => 'Гибрид (пропустить пустое отверстие)';

  @override
  String get thumbnailFramePositionTitle => 'Позиция кадра';

  @override
  String get volumeBoostHeader => 'Усиление громкости';

  @override
  String get volumeBoostTitle => 'Включить усиление громкости';

  @override
  String get volumeBoostGainTitle => 'Уровень усиления';

  @override
  String get decoderSelectionHeader => 'Выбор декодера';

  @override
  String get videoDecoderTitle => 'Видеодекодер';

  @override
  String get audioDecoderTitle => 'Аудио-декодер';

  @override
  String get decoderAutoOption => 'автоматический';

  @override
  String get decoderHardwareOption => 'Аппаратный';

  @override
  String get decoderSoftwareOption => 'Программный';

  @override
  String get decoderFfmpegOption => 'FFmpeg';

  @override
  String get autoSyncLocalRootDeleteWarningTitle =>
      'Удалить файлы из корня локального хранилища?';

  @override
  String get autoSyncLocalRootDeleteWarningMessage =>
      'Эта односторонняя синхронизация сканирует весь корень локального хранилища. При включённом «Удалять исходные файлы после импорта» файлы, скопированные в хранилище и проверенные по SHA-256, удаляются с устройства. Продолжайте, только если хотите удалить оригиналы.';

  @override
  String get autoSyncLocalRootDeleteWarningConfirm => 'Я понимаю';

  @override
  String get autoSyncScheduledTitle =>
      'Запускать ежедневно, пока хранилище заблокировано';

  @override
  String get autoSyncScheduledSubtitle =>
      'Работает в фоне, когда приложение закрыто. Android может отложить или прервать долгий запуск. По завершении хранилище снова блокируется.';

  @override
  String get autoSyncScheduledSetupRequired =>
      'Требуется полный доступ к автоматизации и сохраненный пароль хранилища.';

  @override
  String get autoSyncScheduledConfigure => 'Настроить фоновый доступ';

  @override
  String get autoSyncScheduleWarningTitle =>
      'Включить запланированную синхронизацию?';

  @override
  String get autoSyncScheduleWarningMessage =>
      'Приложение раз в день разблокирует это хранилище в фоне и блокирует после синхронизации. Android может откладывать запуски. При удалении после импорта исходный файл удаляется только после записи копии в хранилище и совпадения размера и SHA-256.';

  @override
  String get autoSyncScheduleEnable => 'Включить расписание';

  @override
  String get autoSyncScheduleNotificationRequired =>
      'Разрешите уведомления, чтобы Android мог показывать «Syncing vault...» во время фоновой синхронизации.';

  @override
  String get autoSyncScheduleFailed =>
      'Правило сохранено, но запланированная синхронизация не может быть включена.';

  @override
  String get autoSyncSavedScheduled => 'Правила и ежедневный график сохранены.';

  @override
  String get autoSyncScheduledTimeTitle => 'Время ежедневного запуска';

  @override
  String get autoSyncScheduledTimeSubtitle =>
      'Устройство местного времени. Для тестирования выберите время на минуту или две вперед; Android может запустить его позже.';

  @override
  String get autoSyncExactAlarmAccessTitle =>
      'Разрешить точную сигнализацию для ежедневной синхронизации?';

  @override
  String get autoSyncExactAlarmAccessMessage =>
      'Android требует доступа к сигнализации и напоминаниям, чтобы начать ежедневную синхронизацию, пока приложение закрыто. Разрешите это на следующем экране, вернитесь сюда, а затем снова включите запланированную синхронизацию.';

  @override
  String get autoSyncExactAlarmAccessOpen => 'Открыть настройки';

  @override
  String get autoSyncExactAlarmAccessUnavailable =>
      'Не удалось открыть настройки будильника Android. Включите сигнализацию и напоминания для Vault Explorer вручную, а затем повторите.';

  @override
  String get localStoragePermissionTitle => 'Доступ к локальному хранению';

  @override
  String get localStorageGrantAccess => 'Дать доступ';

  @override
  String get hideStorageLocationsTitle => 'Скрыть расположения?';

  @override
  String get hideStorageLocationsPrompt =>
      'Доступ ко всем файлам не был предоставлен. Скрыть локальное хранилище и добавить места с боковой панели? Вы можете показать их снова в настройках.';

  @override
  String get hide => 'Скрыть';

  @override
  String get adjustmentsSheetTitle => 'Корректировки';

  @override
  String get adjustmentBrightness => 'Яркость';

  @override
  String get adjustmentContrast => 'контраст';

  @override
  String get adjustmentSaturation => 'насыщение';

  @override
  String get adjustmentHue => 'Оттенок';

  @override
  String get adjustmentGamma => 'гамма';

  @override
  String get adjustmentsApplyToAll => 'Применить ко всем файлам';

  @override
  String get adjustmentsCompareHold => 'Удерживайте для сравнения';

  @override
  String get adjustmentPresetVivid => 'Яркий';

  @override
  String get adjustmentPresetBlackAndWhite => 'B&W';

  @override
  String get adjustmentPresetWarm => 'Тёплый';

  @override
  String get adjustmentPresetCool => 'Холодный';

  @override
  String get videoFilePropertiesSectionHeader => 'Видео и аудио';

  @override
  String get durationLabel => 'Длительность';

  @override
  String get rotationLabel => 'Поворот';

  @override
  String get videoBitrateLabel => 'Битрейт видео';

  @override
  String get audioBitrateLabel => 'Битрейт аудио';

  @override
  String get sampleRateLabel => 'Частота дискретизации';

  @override
  String get audioChannelsLabel => 'Аудиоканалы';

  @override
  String get subtitleTracksLabel => 'Дорожки субтитров';

  @override
  String get skinActionAccent => 'Акцент на действие';

  @override
  String get skinEmphasisForActionIconsActiveControlsProgressAndLinks =>
      'Акцент на значки действий, активные элементы управления, прогресс и ссылки.';

  @override
  String get skinTextAndIconsOnAccentButtons =>
      'Текст и значки на кнопках акцента';

  @override
  String get skinForegroundForButtonsFilledWithTheActionAccentColor =>
      'Передний план для кнопок, заполненных цветом акцента Action.';

  @override
  String get skinSelectionAndIconTileBackground => 'Выбор и фон иконки';

  @override
  String get skinSelectedFilesAndVaultFormat076e52 =>
      'Выбранные файлы и иконки формата хранилища используют этот цвет. Плавающая кнопка заполнения имеет свою собственную настройку.';

  @override
  String get skinTextAndIconsOnSelectionColors =>
      'Текст и иконки на цветах выбора';

  @override
  String get skinForegroundForIconTilesAndOtherPrimaryContainerSurfaces =>
      'Передний план для иконок и других первичных контейнерных поверхностей.';

  @override
  String get skinSteadyMainAccent => 'Постоянный основной акцент';

  @override
  String get skinAPrimaryAccentThatStaysTheSameInLightAndDarkSurfaces =>
      'Основной акцент, который остается неизменным на светлых и темных поверхностях.';

  @override
  String get skinMutedSteadyMainAccent =>
      'Приглушенный устойчивый основной акцент';

  @override
  String get skinASofterVersionOfTheSteadyPrimaryAccent =>
      'Мягкая версия постоянного основного акцента.';

  @override
  String get skinTextOnSteadyMainAccent =>
      'Текст с устойчивым основным акцентом';

  @override
  String get skinForegroundForPrimaryFixedColors =>
      'Передний план для основных фиксированных цветов.';

  @override
  String get skinMutedTextOnSteadyMainAccent =>
      'Приглушенный текст с постоянным основным акцентом';

  @override
  String get skinSecondaryForegroundForPrimaryFixedColors =>
      'Вторичный передний план для основных фиксированных цветов.';

  @override
  String get skinSecondaryAccent => 'Вторичный акцент';

  @override
  String get skinSupportingActionsAndLessProminentHighlights =>
      'Поддержка действий и менее заметные моменты.';

  @override
  String get skinTextOnSecondaryAccent => 'Текст с вторичным акцентом';

  @override
  String get skinLabelsAndIconsOnSecondaryColoredAreas =>
      'Ярлыки и значки на вторичных цветных участках.';

  @override
  String get skinSecondaryBackground => 'Вторичный фон';

  @override
  String get skinSoftFillForSupportingContent =>
      'Мягкое заполнение для поддержки контента.';

  @override
  String get skinTextOnSecondaryBackgrounds => 'Текст на вторичных фонах';

  @override
  String get skinForegroundForSecondaryContainers =>
      'Передний план для вторичных контейнеров.';

  @override
  String get skinSteadySecondaryAccent => 'Постоянный вторичный акцент';

  @override
  String get skinASecondaryAccentThatStaysTheSameAcrossSurfaces =>
      'Вторичный акцент, который остается неизменным на поверхности.';

  @override
  String get skinMutedSteadySecondaryAccent =>
      'Приглушенный постоянный вторичный акцент';

  @override
  String get skinASofterVersionOfTheSteadySecondaryAccent =>
      'Мягкая версия постоянного вторичного акцента.';

  @override
  String get skinTextOnSteadySecondaryAccent =>
      'Текст с постоянным вторичным акцентом';

  @override
  String get skinForegroundForSecondaryFixedColors =>
      'Передний план для вторичных фиксированных цветов.';

  @override
  String get skinMutedTextOnSteadySecondaryAccent =>
      'Приглушенный текст с постоянным вторичным акцентом';

  @override
  String get skinSecondaryForegroundForSecondaryFixedColors =>
      'Вторичный передний план для вторичных фиксированных цветов.';

  @override
  String get skinExtraAccentColor => 'Дополнительный акцентный цвет';

  @override
  String get skinDecorativeHighlightsAndContrastingAccents =>
      'Декоративные акценты и контрастные акценты.';

  @override
  String get skinTextOnExtraAccent => 'Текст с дополнительным акцентом';

  @override
  String get skinLabelsAndIconsOnTertiaryColoredAreas =>
      'Ярлыки и иконки на третичных цветных участках.';

  @override
  String get skinExtraAccentBackground => 'Дополнительный акцентный фон';

  @override
  String get skinSoftFillForTertiaryContent =>
      'Мягкое заполнение для третичного контента.';

  @override
  String get skinTextOnExtraAccentBackgrounds =>
      'Текст на дополнительном акцентном фоне';

  @override
  String get skinForegroundForTertiaryContainers =>
      'Передний план для третичных контейнеров.';

  @override
  String get skinSteadyExtraAccent => 'Постоянный дополнительный акцент';

  @override
  String get skinATertiaryAccentThatStaysTheSameAcrossSurfaces =>
      'Третичный акцент, который остается неизменным на поверхности.';

  @override
  String get skinMutedSteadyExtraAccent =>
      'Приглушенный постоянный дополнительный акцент';

  @override
  String get skinASofterVersionOfTheSteadyTertiaryAccent =>
      'Мягкая версия устойчивого третичного акцента.';

  @override
  String get skinTextOnSteadyExtraAccent =>
      'Текст с постоянным дополнительным акцентом';

  @override
  String get skinForegroundForTertiaryFixedColors =>
      'Передний план для третичных фиксированных цветов.';

  @override
  String get skinMutedTextOnSteadyExtraAccent =>
      'Приглушенный текст с постоянным дополнительным акцентом';

  @override
  String get skinSecondaryForegroundForTertiaryFixedColors =>
      'Вторичный передний план для третичных фиксированных цветов.';

  @override
  String get skinErrorColor => 'Цвет ошибки';

  @override
  String get skinErrorsDestructiveActionsAndInvalidInput =>
      'Ошибки, деструктивные действия и недействительный вклад.';

  @override
  String get skinTextOnErrorColor => 'Текст в цвете ошибки';

  @override
  String get skinLabelsAndIconsOnErrorColoredAreas =>
      'Ярлыки и значки на областях с ошибкой.';

  @override
  String get skinErrorBackground => 'Фон ошибки';

  @override
  String get skinSoftFillBehindErrorMessages =>
      'Мягкое заполнение сообщений об ошибках.';

  @override
  String get skinTextOnErrorBackgrounds => 'Текст об ошибках';

  @override
  String get skinForegroundForErrorContainers =>
      'Передний план контейнеров ошибок.';

  @override
  String get skinPageBackground => 'Фон страницы';

  @override
  String get skinTheMainBackgroundBehindAppContent =>
      'Основной фон за контентом приложения.';

  @override
  String get skinMainTextAndIcons => 'Основной текст и иконки';

  @override
  String get skinPrimaryContentDrawnOnPageAndCardBackgrounds =>
      'Основной контент, нарисованный на странице и фонах карт.';

  @override
  String get skinDimmedBackground => 'Затуманенный фон';

  @override
  String get skinTheDarkestNeutralSurfaceLayer =>
      'Самый темный нейтральный поверхностный слой.';

  @override
  String get skinBrightBackground => 'Яркий фон';

  @override
  String get skinTheLightestNeutralSurfaceLayer =>
      'Самый легкий нейтральный поверхностный слой.';

  @override
  String get skinDeepestCardLayer => 'Глубокий слой карт';

  @override
  String get skinTheLowestAndQuietestSurfaceContainer =>
      'Самый низкий и тихий поверхностный контейнер.';

  @override
  String get skinLowCardLayer => 'Низкий уровень карт';

  @override
  String get skinSubtleCardsAndRecessedAreas =>
      'Тонкие карты и утопленные участки.';

  @override
  String get skinStandardCardLayer => 'Стандартный слой карт';

  @override
  String get skinCommonCardsAndGroupedContent =>
      'Общие карты и сгруппированный контент.';

  @override
  String get skinRaisedCardLayer => 'Повышенный слой карт';

  @override
  String get skinRaisedCardsMenusAndAppBars =>
      'Поднятые карты, меню и панели приложений.';

  @override
  String get skinTopCardLayer => 'Слой верхней карты';

  @override
  String get skinProminentPanelsAndSelectedSurfaces =>
      'Выдающиеся панели и выбранные поверхности.';

  @override
  String get skinSecondaryTextAndIcons => 'Вторичный текст и иконки';

  @override
  String get skinDetailsHintsAndSupportingLabels =>
      'Детали, подсказки и поддерживающие этикетки.';

  @override
  String get skinStrongBorder => 'Заметная граница';

  @override
  String get skinVisibleBordersAndSeparators =>
      'Видимые границы и разделители.';

  @override
  String get skinSubtleBorder => 'Тонкая граница';

  @override
  String get skinQuietOutlinesAndLowEmphasisSeparators =>
      'Тихие очертания и низкий акцент разделителей.';

  @override
  String get skinShadowTint => 'Теневой оттенок';

  @override
  String get skinTintUsedByElevatedSurfaces =>
      'Оттенок, используемый возвышенными поверхностями.';

  @override
  String get skinModalBackdrop => 'Модальный фон';

  @override
  String get skinTintBehindDialogsAndModalSheets =>
      'Отличается диалогами и модальными листами.';

  @override
  String get skinInvertedSurface => 'Инверсная поверхность';

  @override
  String get skinAContrastingSurfaceForInverseElements =>
      'Контрастная поверхность для обратных элементов.';

  @override
  String get skinTextOnInvertedSurfaces => 'Текст на перевернутых поверхностях';

  @override
  String get skinForegroundUsedOverInverseSurfaces =>
      'Передний план используется над обратными поверхностями.';

  @override
  String get skinInvertedMainAccent => 'Инверсный основной акцент';

  @override
  String get skinPrimaryAccentUsedOnInverseSurfaces =>
      'Основной акцент используется на обратных поверхностях.';

  @override
  String get skinElevationTint => 'оттенок высоты';

  @override
  String get skinTintAppliedToElevatedSurfaces =>
      'Оттенок наносится на возвышенные поверхности.';

  @override
  String get skinSuccessColor => 'Цвет успеха';

  @override
  String get skinCompletedActionsAndPositiveStatus =>
      'Завершенные действия и положительный статус.';

  @override
  String get skinTextOnSuccessColor => 'Текст на цвет успеха';

  @override
  String get skinForegroundForSuccessColoredContent =>
      'Передний план для успешного контента.';

  @override
  String get skinSuccessBackground => 'Фон успеха';

  @override
  String get skinSoftFillBehindPositiveStatusMessages =>
      'Мягкое заполнение за сообщениями о положительном статусе.';

  @override
  String get skinTextOnSuccessBackgrounds => 'Текст об успехах';

  @override
  String get skinForegroundForSuccessContainers =>
      'Передний план для успешных контейнеров.';

  @override
  String get skinWarningColor => 'Предупреждающий цвет';

  @override
  String get skinCautionAttentionAndPendingStatus =>
      'Осторожность, внимание и ожидающий статус.';

  @override
  String get skinTextOnWarningColor => 'Текст на цвете предупреждения';

  @override
  String get skinForegroundForWarningColoredContent =>
      'Передний план для контента предупреждающего цвета.';

  @override
  String get skinWarningBackground => 'Предупреждающий фон';

  @override
  String get skinSoftFillBehindWarningMessages =>
      'Мягкое заполнение за предупреждающими сообщениями.';

  @override
  String get skinTextOnWarningBackgrounds =>
      'Текст на предупредительной основе';

  @override
  String get skinForegroundForWarningContainers =>
      'Передний план для предупреждающих контейнеров.';

  @override
  String get skinBookmarkColor => 'Цвет закладки';

  @override
  String get skinSavedAndBookmarkedItems => 'Сохраненные и закладные предметы.';

  @override
  String get skinMainActions => 'Основные действия';

  @override
  String get skinPrimaryButtonsSelectionsAndFixedPrimaryAccents =>
      'Основные кнопки, выбор и фиксированные основные акценты.';

  @override
  String get skinSupportingAccents => 'Дополнительные акценты';

  @override
  String get skinSecondaryAndTertiaryHighlightsAndTheirTextColors =>
      'Вторичные и третичные выделения и их текстовые цвета.';

  @override
  String get skinErrorMessagesAndDestructiveOrInvalidStates =>
      'Ошибочные сообщения и деструктивные или недействительные состояния.';

  @override
  String get skinPagesCardsAndText => 'Страницы, карты и текст';

  @override
  String get skinAppBackgroundsCardsMenusAndForegroundText =>
      'Фоновые приложения, карты, меню и текст на переднем плане.';

  @override
  String get skinBordersAndOverlays => 'Границы и наложения';

  @override
  String get skinOutlinesShadowsAndModalBackdrops =>
      'Очертания, тени и модальные фоны.';

  @override
  String get skinCustomizeSkin => 'Настроить тему';

  @override
  String get skinLight => 'Светлая';

  @override
  String get skinDark => 'Тёмная';

  @override
  String get skinEditor => 'Редактор';

  @override
  String get skinSkinDetails => 'Сведения о теме';

  @override
  String get skinSkinName => 'Название темы';

  @override
  String get skinMyCustomSkin => 'Моя тема';

  @override
  String get skinLightColors => 'Светлые цвета';

  @override
  String get skinDarkColors => 'Темные цвета';

  @override
  String get skinPageAndActions => 'Страница и действия';

  @override
  String get skinAppBar => 'Панель приложения';

  @override
  String get skinTitleAndIcons => 'Заголовок и значки';

  @override
  String get skinFloatingActionButton => 'Плавающая кнопка действия';

  @override
  String get skinButtonFill => 'Заливка кнопки';

  @override
  String get skinButtonIcon => 'Значок кнопки';

  @override
  String get skinFineTuneAppColors => 'Точная настройка цветов';

  @override
  String get skinStatusAndBookmarkColors => 'Статус и цвета закладок';

  @override
  String get skinTheCustomSkinIsActive971ce3 =>
      'Своя тема действует сразу, пока файловый менеджер и редактор следуют теме приложения.';

  @override
  String get skinEditorBackground => 'Фон редактора';

  @override
  String get skinEditorLineNumbers => 'Номера строк редактора';

  @override
  String get skinEditorTextColor => 'Цвет текста кода';

  @override
  String get skinEditorCursor => 'Курсор редактора';

  @override
  String get skinEditorSelectionHighlight => 'Выбор редактора выделить';

  @override
  String get skinEditorKeywords => 'Ключевые слова';

  @override
  String get skinEditorTypes => 'Типы и классы';

  @override
  String get skinEditorStrings => 'Строки';

  @override
  String get skinEditorNumbers => 'Числа и ценности';

  @override
  String get skinEditorFunctions => 'Функции и методы';

  @override
  String get skinEditorComments => 'Комментарий';

  @override
  String get textEditorColorsSectionTitle => 'Редактор цветов и шрифтов';

  @override
  String get textEditorSyntaxColorsSectionTitle =>
      'Синтаксические цвета элементов';

  @override
  String get textEditorColorsCustomized => 'Свои цвета включены';

  @override
  String get textEditorFollowAppSkinNotice =>
      'Цвета редактора следуют за активной кожей приложения.';

  @override
  String get textEditorCustomizeColorsIndependently =>
      'Настройка цветов самостоятельно';

  @override
  String get textEditorDefaultFromTheme => 'По умолчанию (из темы)';

  @override
  String get skinFileManager => 'Файловый менеджер';

  @override
  String get skinDetailsTextColor => 'Цвет текста сведений';

  @override
  String get skinUseTheAppSSupportingTextColor =>
      'Используйте поддерживающий цвет текста приложения';

  @override
  String get skinCustomColor => 'Пользовательский цвет';

  @override
  String get skinMonospaceFileNames => 'Моноширинные имена файлов';

  @override
  String get skinBackgroundBehindTheIcon => 'Фон позади иконы';

  @override
  String get skinIconColorSource => 'Источник цвета значков';

  @override
  String get skinUseTheAppSMainTextColor =>
      'Используйте основной цвет текста приложения';

  @override
  String get skinTextEditor => 'Текстовый редактор';

  @override
  String get skinEditorBackgroundTemplate => 'Редактор фонового шаблона';

  @override
  String get skinSyntaxTemplate => 'Шаблон синтаксиса';

  @override
  String get skinDefaultVaultExplorerIcons => 'Иконки Default Vault Explorer';

  @override
  String get skinSolidIcons => 'Сплошные значки';

  @override
  String get skinRoundedIcons => 'Скруглённые значки';

  @override
  String get skinOutlineIcons => 'Контурные значки';

  @override
  String get skinSquareCornerIcons => 'Значки с прямыми углами';

  @override
  String get skinTintedTileBehindTheIcon => 'Оттенок плитки за иконой';

  @override
  String get skinOutlinedTileBehindTheIcon => 'Обозначенная плитка за иконой';

  @override
  String get skinNoTile => 'Без подложки';

  @override
  String get skinAutomaticFileTypeOrFolderColor =>
      'Автоматический (тип файла или цвет папки)';

  @override
  String get skinUseTheMainAppAccent =>
      'Используйте основной акцент приложения';

  @override
  String get skinUseAMutedNeutralColor =>
      'Используйте приглушенный нейтральный цвет';

  @override
  String get skinChooseAColorBelow => 'Выберите цвет ниже';

  @override
  String get skinUseTheSyntaxThemeBackground =>
      'Используйте фон темы синтаксиса';

  @override
  String get skinPureBlack => 'Чисто чёрный';

  @override
  String get skinDarkSlate => 'Тёмный сланец';

  @override
  String get skinCleanWhite => 'Чисто белый';

  @override
  String get skinWarmSepia => 'Тёплая сепия';

  @override
  String get skinAutomaticMatchLightOrDarkMode =>
      'Автоматический (совпадающий светлый или темный режим)';

  @override
  String get skinRemoveSkin => 'Удалить тему?';

  @override
  String get skinAppSkin => 'Тема оформления (скин)';

  @override
  String get skinImportSkins => 'Импорт тем';

  @override
  String get skinExportSkins => 'Экспорт тем';

  @override
  String get skinChooseACoordinatedLookForTheAppFileManagerAndEditor =>
      'Выберите единое оформление приложения, файлового менеджера и редактора. ';

  @override
  String get skinLightAndDarkSystemThemesUseMatchingPaletteVariants =>
      'Светлые и темные системные темы используют соответствующие варианты палитры.';

  @override
  String get skinEditCurrentSkin => 'Изменить текущую тему';

  @override
  String get skinCreateASkinFromThisLook => 'Создать тему из этого вида';

  @override
  String get skinYourSkins => 'Ваши темы';

  @override
  String get skinCustomAppFileManagerAndEditorColors =>
      'Пользовательское приложение, файловый менеджер и цвета редактора';

  @override
  String get skinMaterialColorsWithLightAndDarkVariants =>
      'Материальные цвета со светлыми и темными вариантами';

  @override
  String get skinTrueBlackEditorAndDarkf97e8f =>
      'Настоящий черный редактор и темные поверхности приложения с акцентной палитрой OLED';

  @override
  String get skinYourEditableAppFileManagerAndEditorColors =>
      'Ваше редактируемое приложение, файловый менеджер и цвета редактора';

  @override
  String get skinSkinActions => 'Действия с темой';

  @override
  String get skinEditSkin => 'Изменить тему';

  @override
  String get skinExportSkin => 'Экспорт темы';

  @override
  String get skinRemoveSkinf09101 => 'Удалить тему';

  @override
  String get skinDragAroundTheRingTo868d62 =>
      'Перетащите по кольцу, чтобы выбрать оттенок, затем переместите внутрь, чтобы отрегулировать оттенок.';

  @override
  String get skinQuickColors => 'Быстрые цвета';

  @override
  String get skinEnterAnExactColor => 'Введите точный цвет';

  @override
  String get skinOptionalRGBOrARGBValue => 'Опциональное значение RGB или ARGB';

  @override
  String get skinRGBARGB => 'RGB/ARGB';

  @override
  String get skinUseThisValue => 'Используйте это значение';

  @override
  String get skinDefaultLightDark => 'Светлая / Тёмная тема';

  @override
  String get skinOLEDPureBlack => 'Чистый чёрный OLED';

  @override
  String get skinCustomSkin => 'Своя тема';

  @override
  String skinImportSucceeded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Импортировано $count темы.',
      many: 'Импортировано $count тем.',
      few: 'Импортировано $count темы.',
      one: 'Импортирована $count тема.',
    );
    return '$_temp0';
  }

  @override
  String skinImportFailed(String error) {
    return 'Не удалось импортировать тему: $error';
  }

  @override
  String skinExportFailed(String error) {
    return 'Не удалось экспортировать тему: $error';
  }

  @override
  String skinRemoveConfirmation(String skin) {
    return 'Тема «$skin» будет удалена из сохранённых.';
  }

  @override
  String skinIconColorForItem(String item) {
    return 'Цвет значка: $item';
  }

  @override
  String skinNameColorForItem(String item) {
    return 'Цвет имени: $item';
  }

  @override
  String get skinExportedSingle => 'Тема экспортирована.';

  @override
  String get skinExportedMultiple => 'Темы экспортированы.';

  @override
  String get skinExportSkinsOnly => 'Только темы';

  @override
  String get skinExportSkinsOnlySubtitle =>
      'Цвета и иконные стили. Безопасно делиться.';

  @override
  String get skinExportSkinsAndInterface => 'Темы и интерфейс';

  @override
  String get skinExportSkinsAndInterfaceSubtitle =>
      'Также сохраняет режим темы, панель инструментов и макет сетки, Внешний вид редактора и макет медиа-зрителя. Для ваших собственных резервных копий.';

  @override
  String get skinAppearanceExported => 'Скины и интерфейс экспортируются.';

  @override
  String get skinImportInterfaceTitle => 'Применять настройки интерфейса?';

  @override
  String get skinImportInterfaceMessage =>
      'Этот файл также содержит настройки интерфейса. Применение их заменяет ваш текущий режим темы, панель инструментов и макет сетки, Внешний вид редактора и макет медиа-зрителя.';

  @override
  String get skinImportInterfaceApply => 'Применить';

  @override
  String get skinInterfaceApplied => 'Применяются настройки интерфейса.';

  @override
  String get automationBatterySettingsOpenFailedMessage =>
      'Не удалось открыть настройки приложения. Откройте «Настройки» > «Приложения» > VaultExplorer > «Батарея» и выберите «Без ограничений».';

  @override
  String get apkOpenPackageInstaller => 'Установщик пакетов';

  @override
  String get apkOpenAsZip => 'Открыть как ZIP';

  @override
  String get audioEditorEditAction => 'Редактировать аудио';

  @override
  String get audioEditorTimelineLabel => 'Временная шкала аудио';

  @override
  String get audioEditorAnalyzing => 'Чтение аудио...';

  @override
  String audioEditorLoadFailed(String message) {
    return 'Не удалось открыть аудиофайл: $message';
  }

  @override
  String get audioEditorReadOnly =>
      'Это хранилище только для чтения, поэтому отредактированный звук не может быть сохранен.';

  @override
  String get audioEditorExporting => 'Экспорт аудио';

  @override
  String audioEditorSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Сохранено $count аудиофайла',
      many: 'Сохранено $count аудиофайлов',
      few: 'Сохранено $count аудиофайла',
      one: 'Сохранён $count аудиофайл',
    );
    return '$_temp0';
  }

  @override
  String get audioEditorExportMerge => 'Объединить в один файл';

  @override
  String get audioEditorExportSeparate => 'Сохранить как отдельные файлы';

  @override
  String get audioEditorReplaceOriginal => 'Заменить исходное аудио';

  @override
  String get audioEditorLosslessNote =>
      'Порезы без потерь: аудио копируется, а не перекодируется. Порезы приземляются на ближайшую аудиорамку, несколько миллисекунд. Теги и обложки не переносятся.';

  @override
  String get audioEditorCutOutModeDescription =>
      'Удалите выбранные сегменты и экспортируйте то, что осталось.';

  @override
  String audioEditorUnsupportedFormat(String format) {
    return 'Файлы $format нельзя редактировать на этом устройстве. Файл можно воспроизвести, но не экспортировать.';
  }

  @override
  String get audioEditorPrevCutPoint => 'Предыдущая точка разреза';

  @override
  String get audioEditorNextCutPoint => 'Следующая точка разреза';

  @override
  String get audioEditorStepBack => 'Шаг назад';

  @override
  String get audioEditorStepForward => 'Шаг вперед';

  @override
  String audioEditorReencodeBanner(String format) {
    return 'Аудио $format нельзя скопировать как есть, поэтому при экспорте оно перекодируется в AAC (.m4a).';
  }

  @override
  String get audioEditorReencodeNote =>
      'Этот формат нельзя скопировать как есть, поэтому аудио перекодируется в AAC. Качество остаётся высоким, но не бит-в-бит. Разрезы точно там, где вы их задали. Теги и обложки не переносятся.';

  @override
  String get mediaViewerActionAbLoop => 'A-B повторение';

  @override
  String abLoopStartMarkedMessage(String time) {
    return 'A: $time. Нажмите ещё раз, чтобы задать B.';
  }

  @override
  String abLoopStartedMessage(String start, String end) {
    return 'Повтор $start – $end';
  }

  @override
  String get abLoopClearedMessage => 'Выключить повтор A-B';

  @override
  String get skinEditorPanelBackground => 'Фон панелей редактора';

  @override
  String get skinFollowAppSkin => 'Как тема приложения';

  @override
  String get fileSkinManagedByAppSkinTitle =>
      'Файловый менеджер следит за кожей приложения';

  @override
  String get fileSkinManagedByAppSkinDescription =>
      'Изменение набора или стиля ниже сохраняет отдельную тему файлового менеджера и отключает «Как тема приложения».';

  @override
  String get skinFileManagerIndependentTitle =>
      'У файлового менеджера своя тема';

  @override
  String get skinFileManagerIndependentDescription =>
      'Включите «Как тема приложения», чтобы применить там эту тему.';

  @override
  String get skinChooseOrCreateSkin => 'Выберите или создайте кожу';

  @override
  String get skinSkinShortcutCustomDescription =>
      'Редактировать общие цвета приложений и общие токены. Компоненты остаются на этой странице.';

  @override
  String get skinSkinShortcutPresetDescription =>
      'Выберите встроенную тему или создайте свою из этого вида.';

  @override
  String get fileSkinComponentStyling => 'Стиль компонентов';

  @override
  String get textEditorStyling => 'Стиль редактора';

  @override
  String get audioFilePropertiesSectionHeader => 'Аудио';

  @override
  String get audioTagsSectionHeader => 'СВЕДЕНИЯ О ТРЕКЕ';

  @override
  String get artistLabel => 'Исполнитель';

  @override
  String get albumLabel => 'Альбом';

  @override
  String get yearLabel => 'Год';

  @override
  String get genreLabel => 'Жанр';

  @override
  String get audioTrackLabel => 'Трек';

  @override
  String get bitDepthLabel => 'Разрядность';

  @override
  String get colorModeLabel => 'Цветовой режим';

  @override
  String get transparencyLabel => 'Прозрачность';

  @override
  String get animationLabel => 'Анимация';

  @override
  String get orientationLabel => 'Ориентация';

  @override
  String get densityLabel => 'Плотность пикселей';

  @override
  String get encodingLabel => 'Кодировка';

  @override
  String get skinEditorInterfaceText => 'Текст интерфейса редактора';

  @override
  String get equalizerTitle => 'Эквалайзер';

  @override
  String get equalizerPresetCustom => 'Свой';

  @override
  String get equalizerPreampLabel => 'Предусиление';

  @override
  String get equalizerPreventClippingTitle => 'Защита от клиппинга';

  @override
  String get equalizerPreventClippingSubtitle =>
      'Понижает общий объем достаточно, чтобы держать увеличенные полосы от искажения';

  @override
  String get equalizerPresetFlat => 'Ровный';

  @override
  String get equalizerPresetBassBoost => 'Усиление баса';

  @override
  String get equalizerPresetTrebleBoost => 'Усиление высоких';

  @override
  String get equalizerPresetVoice => 'Голос';

  @override
  String get equalizerPresetRock => 'рок';

  @override
  String get equalizerPresetPop => 'Поп';

  @override
  String get equalizerPresetJazz => 'джаз';

  @override
  String get equalizerPresetClassical => 'классический';

  @override
  String get equalizerPresetElectronic => 'электронный';

  @override
  String get equalizerPresetLoudness => 'громкость';

  @override
  String get audioRecorder => 'Аудиорекордер';

  @override
  String get audioCapturedEncrypted => 'Аудио сохранено';

  @override
  String get audioMicPermissionRequiredMessage =>
      'Для записи аудио требуется разрешение микрофона.';

  @override
  String get audioRecordingAllowMicrophone => 'Разрешить микрофон';

  @override
  String get audioRecordingStartTooltip => 'Начать запись';

  @override
  String get audioRecordingStopTooltip => 'Остановить запись';

  @override
  String get audioRecordingPauseTooltip => 'Пауза';

  @override
  String get audioRecordingResumeTooltip => 'Продолжить';

  @override
  String get audioRecordingDiscardTitle => 'Удалить запись?';

  @override
  String get audioRecordingDiscardMessage =>
      'Эта несохраненная запись будет навсегда удалена.';

  @override
  String get skinAreaDashboard => 'Главный экран';

  @override
  String get skinAreaDrawer => 'Боковое меню';

  @override
  String get skinSharedPaletteTitle => 'Общая палитра';

  @override
  String get skinPagesTitle => 'Цвета страницы';

  @override
  String get skinResetPageColors => 'Сбросить цвета страницы';

  @override
  String get inPlaceEditDone => 'Готово';

  @override
  String get inPlaceEditTitle => 'Расположение кнопок';

  @override
  String get inPlaceEditHint =>
      'Перетаскивайте действия между доками или краном для организации';

  @override
  String get inPlaceEditTopDock => 'Верхняя панель';

  @override
  String get inPlaceEditBottomDock => 'Нижняя панель';

  @override
  String get inPlaceEditDragToRemove => 'Перетащите сюда, чтобы удалить';

  @override
  String get inPlaceEditAddToTop => 'Добавить на верхнюю панель';

  @override
  String get inPlaceEditAddToBottom => 'Добавить на нижнюю панель';

  @override
  String get inPlaceEditEmptyDock => 'Перетащите действия сюда';

  @override
  String get inPlaceEditPlayerSettings => 'Настройки плеера';

  @override
  String get inPlaceEditMoveToMore => 'Переместить в меню «Ещё»';

  @override
  String get inPlaceEditMoveToAdvanced => 'Перейдите к расширенным настройкам';

  @override
  String get inPlaceEditHideAction => 'Скрыть действие';

  @override
  String get inPlaceEditHidden => 'Скрыто';

  @override
  String get textEditorAutoHideAppBarLabel => 'Автоскрытие верхней панели';

  @override
  String get textEditorCopyToMenuItem => 'Копировать в…';

  @override
  String get textEditorCopyToDialogTitle => 'Копировать в папку';

  @override
  String get textEditorCopyHereButton => 'Копировать здесь';

  @override
  String get textEditorDuplicateMenuItem => 'Создать копию';

  @override
  String get textEditorCopiedSuccessfully => 'Скопировано';

  @override
  String get textEditorSearchFilesHint => 'Фильтр файлов…';

  @override
  String get audioRecordingQualityLabel => 'Качество аудиозаписи';

  @override
  String get audioRecordingQualityVoice => 'Голос';

  @override
  String get audioRecordingQualityStandard => 'Стандарт';

  @override
  String get audioRecordingQualityHigh => 'Высокое';

  @override
  String audioRecordingQualityDetails(String bitrate, String sampleRate) {
    return 'AAC · $bitrate кбит/с · $sampleRate кГц · моно';
  }

  @override
  String get audioEditorCompressTitle => 'Размер файла';

  @override
  String get audioEditorCompressOriginal => 'Оригинал';

  @override
  String audioEditorCompressEstimate(String size) {
    return 'Примерный размер: $size';
  }

  @override
  String get audioEditorCompressNote =>
      'Повторно кодирует AAC с более низким битрейтом: меньший файл, более низкое качество. Срезает землю именно там, где вы их устанавливаете. Теги и обложки не переносятся.';

  @override
  String get entropyStepTitle => 'Добавить случайности';

  @override
  String get entropyIntro =>
      'Водите пальцем по полю разными, непредсказуемыми движениями. Они подмешиваются в ключи шифрования и соли вместе с защищённым генератором устройства и никогда его не заменяют.';

  @override
  String get entropyPadHint => 'Нарисуй здесь пальцем';

  @override
  String get entropyPadSemantics =>
      'Прокладка для случайности. Перетащите палец, чтобы собрать случайное движение.';

  @override
  String entropyProgress(int percent) {
    return 'Сбор случайности… $percent%';
  }

  @override
  String get entropyComplete =>
      'Собрано достаточно случайности. Продолжайте двигаться, чтобы добавить больше или продолжить.';

  @override
  String get entropySkippedStatus =>
      'Поскользнулся. Используется только безопасный случайный генератор устройства. Нарисуйте на прокладке, чтобы снова добавить случайность.';

  @override
  String get entropyPoolLabel => 'Пул случайности';

  @override
  String get entropySkip =>
      'Пропустить и использовать только генератор устройства';

  @override
  String get entropyReviewLabel => 'Случайность';

  @override
  String get entropyReviewUserAdded =>
      'Сенсорное движение + генератор устройств';

  @override
  String get entropyReviewDeviceOnly => 'Только генератор устройства';

  @override
  String get automationCaptureSectionHeader => 'Камера и микрофон';

  @override
  String get automationAllowCaptureTitle =>
      'Разрешить захват камеры и микрофона';

  @override
  String get automationPermissionsSectionHeader => 'Разрешения';

  @override
  String get automationPermissionsIntro =>
      'Это разрешения Android, поэтому они применяются ко всему приложению, а не только к этому хранилище. Только те, которые может использовать установка этого хранилища, перечислены с их статусом.';

  @override
  String get automationPermSetupNeededTitle => 'Требуется настройка';

  @override
  String get automationPermAlmostReadyTitle => 'Почти готово';

  @override
  String get automationPermReadyTitle => 'Готово';

  @override
  String get automationPermReadyMessage =>
      'Все, что нужно для автоматизации хранилища, на месте.';

  @override
  String get automationPermGrantButton => 'Разрешить';

  @override
  String get automationPermGranted => 'Разрешено';

  @override
  String get automationPermTagRequired => 'Обязательно';

  @override
  String get automationPermTagRecommended => 'Рекомендуется';

  @override
  String get automationPermTagOptional => 'Необязательно';

  @override
  String get automationPermDeniedMessage =>
      'Разрешение не предоставлено. Если Android не запрашивает снова, включите его в настройках приложения.';

  @override
  String get automationPermSettingsOpenFailedMessage =>
      'Не удалось открыть настройки приложения. Откройте «Настройки» > «Приложения» > VaultExplorer > «Разрешения».';

  @override
  String get automationPermBatteryTitle =>
      'Неограниченное использование батареи';

  @override
  String get automationPermBatteryDescription =>
      'Позволяет автоматизации разблокировать это хранилище, когда VaultExplorer полностью закрыт. Без этого Android может заблокировать действие.';

  @override
  String get automationPermNotificationsTitle => 'Уведомления';

  @override
  String get automationPermNotificationsDescription =>
      'Показан прогресс в импорте, экспорте и синхронизации, а также индикатор во время записи.';

  @override
  String get automationPermAllFilesTitle => 'Доступ ко всем файлам';

  @override
  String get automationPermAllFilesDescription =>
      'Позволяет импортировать и экспортировать действия с использованием простых файловых путей, таких как /storage/emulated/0/. Не требуется для содержания://ссылки.';

  @override
  String get automationPermCameraTitle => 'Камера';

  @override
  String get automationPermCameraDescription =>
      'Фотографии и видео, снятые автоматизацией.';

  @override
  String get automationPermMicrophoneTitle => 'Микрофон';

  @override
  String get automationPermMicrophoneDescription =>
      'Аудиозаписи и видеозвук. Фото и видео также проверяются на это.';

  @override
  String get automationPermOverlayDescription =>
      'Это необходимо только в том случае, если ваше приложение автоматизации запускает фото- или видеосъемку с помощью трансляции на Android 14+. Не требуется, когда он нацелен непосредственно на захват.';

  @override
  String automationPermSetupNeededMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Не хватает $count обязательного разрешения. Часть действий автоматизации не будет работать.',
      many:
          'Не хватает $count обязательных разрешений. Часть действий автоматизации не будет работать.',
      few:
          'Не хватает $count обязательных разрешений. Часть действий автоматизации не будет работать.',
      one:
          'Не хватает $count обязательного разрешения. Часть действий автоматизации не будет работать.',
    );
    return '$_temp0';
  }

  @override
  String automationPermAlmostReadyMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Отключено $count рекомендуемой настройки. Автоматизация работает, но может быть менее надёжной.',
      many:
          'Отключено $count рекомендуемых настроек. Автоматизация работает, но может быть менее надёжной.',
      few:
          'Отключены $count рекомендуемые настройки. Автоматизация работает, но может быть менее надёжной.',
      one:
          'Отключена $count рекомендуемая настройка. Автоматизация работает, но может быть менее надёжной.',
    );
    return '$_temp0';
  }

  @override
  String get resetSizeOnLayoutChangeLabel =>
      'Размер перезагрузки Layout Change';

  @override
  String get resetSizeOnLayoutChangeDesc =>
      'Сбросьте список зум и колонки сетки по умолчанию, когда вы меняете макеты';

  @override
  String get resetVaultThumbnailsTitle =>
      'Перезагрузите все хранилища по умолчанию';

  @override
  String get resetVaultThumbnailsSubtitle =>
      'Делает каждый хранилище следовать миниатюры по умолчанию выше, в том числе хранилища с их собственными настройками.';

  @override
  String resetVaultThumbnailsConfirmMessage(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count хранилища имеют свои настройки миниатюр. Применить к ним общие?',
      many:
          '$count хранилищ имеют свои настройки миниатюр. Применить к ним общие?',
      few:
          '$count хранилища имеют свои настройки миниатюр. Применить к ним общие?',
      one:
          '$count хранилище имеет свои настройки миниатюр. Применить к нему общие?',
    );
    return '$_temp0';
  }

  @override
  String resetVaultThumbnailsDone(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count хранилища теперь используют общие настройки',
      many: '$count хранилищ теперь используют общие настройки',
      few: '$count хранилища теперь используют общие настройки',
      one: '$count хранилище теперь использует общие настройки',
    );
    return '$_temp0';
  }

  @override
  String get scanAdjustCornersTitle => 'Подправить углы';

  @override
  String get scanResultTitle => 'Сканированная страница';

  @override
  String get scanAutoDetectButton => 'Автоопределение';

  @override
  String get scanFullImageButton => 'Полное изображение';

  @override
  String get scanFilterColor => 'Цветной';

  @override
  String get scanFilterGrayscale => 'Оттенки серого';

  @override
  String get scanHintSearching => 'Направьте камеру на документ';

  @override
  String get scanHintFound => 'Документ обнаружен';

  @override
  String get scanNoDocumentFound =>
      'Документа не обнаружено. Перетащите углы, чтобы соответствовать странице.';

  @override
  String get scanProcessingFailed => 'Не удалось обработать эту страницу';

  @override
  String get scanDetectingEdges => 'Обнаружение краев...';

  @override
  String get scanOutputPdf => 'PDF';

  @override
  String get scanOutputImages => 'Изображения';

  @override
  String get scanPdfFailed => 'Не удалось создать PDF';

  @override
  String get settingsSearchHint => 'Настройки поиска';

  @override
  String get settingsSearchClear => 'Очистить поиск';

  @override
  String get settingsSearchNoResults => 'Нет подходящих настроек';

  @override
  String get settingsSearchNoResultsHint =>
      'Попробуйте другое слово или проверьте написание.';

  @override
  String get settingsSearchUnavailable =>
      'Эта опция появляется только тогда, когда включена связанная настройка.';

  @override
  String createArchiveCompressingSubtitle(String count, String size) {
    return 'Сжатие: $count ($size)';
  }

  @override
  String createArchiveInsufficientSpace(String required, String available) {
    return 'Недостаточно места — нужно $required, доступно только $available.';
  }

  @override
  String get createArchiveNameLabel => 'Имя архива';

  @override
  String get createArchiveNameHint => 'архив';

  @override
  String get createArchiveSelectFormatTooltip => 'Выберите формат';

  @override
  String get createArchivePasswordLabel => 'Пароль (необязательно)';

  @override
  String get createArchiveConfirmPasswordLabel => 'Подтвердите пароль';

  @override
  String get passphraseStrengthFair => 'Средний';

  @override
  String get createArchiveCompressionLevel => 'Уровень сжатия';

  @override
  String get createArchiveSplitVolumes => 'Разделить на тома';

  @override
  String get createArchiveSplitVolumeNone => 'Нет';

  @override
  String get createArchiveCustomVolumeSizeLabel => 'Размер тома (МБ)';

  @override
  String get createArchiveCustomVolumeSizeHint => 'например, 50';

  @override
  String get archiveCompressionStoreTitle => 'Магазин (0) — нет сжатия';

  @override
  String get archiveCompressionFastTitle => 'Быстрый (1-3) — быстрый';

  @override
  String get archiveCompressionNormalTitle =>
      'Нормальный (5) — сбалансированный';

  @override
  String get archiveCompressionUltraTitle =>
      'Ультра (9) — самый маленький размер';

  @override
  String get fileAssocDocumentViewer => 'Встроенный просмотрщик документов';

  @override
  String get archiveCompressionMethodLabel => 'Метод сжатия';

  @override
  String get browserTabsEnabledTitle => 'Вкладки в файловом менеджере';

  @override
  String get browserTabsEnabledSubtitle =>
      'Держите несколько мест открытыми и переключайтесь между ними.';

  @override
  String get browserTabNew => 'Новая вкладка';

  @override
  String get browserTabClose => 'Закрыть вкладку';

  @override
  String get browserTabCloseOthers => 'Закрыть другие вкладки';

  @override
  String get browserTabDuplicate => 'Дублировать вкладку';

  @override
  String get browserTabMoveToOtherPane => 'Переместить на другую панель';

  @override
  String get browserTabOpenInNewTab => 'Открыть на новой вкладке';

  @override
  String browserTabLimitReached(int max) {
    return 'Достигнут лимит вкладок ($max)';
  }

  @override
  String get browserTabCloseToLeft => 'Закрыть вкладки слева';

  @override
  String get browserTabCloseToRight => 'Закрыть вкладки справа';

  @override
  String get dualPaneEnabledTitle => 'Две панели';

  @override
  String get dualPaneEnabledSubtitle =>
      'Покажите две открытые вкладки рядом, когда экран достаточно широк. Требуются вкладки файлового менеджера.';

  @override
  String get pressBackAgainToExit => 'Нажмите снова, чтобы выйти';

  @override
  String get tabEdgeSwipeLabel => 'Таб свайп жест';

  @override
  String get tabSwipeBetweenTabsTitle => 'Прокрутка между вкладками';

  @override
  String get tabSwipeBetweenTabsOnDesc =>
      'Прокрутите боком папку, чтобы перейти на следующую или предыдущую вкладку.';

  @override
  String get tabSwipeBetweenTabsOffDesc =>
      'Вкладки меняются только с полоски вкладок. Два жеста ниже работают в любом месте на экране.';

  @override
  String get tabSwipeRightOnFirstTab => 'Свайп вправо на первой вкладке';

  @override
  String get tabSwipeRightAnywhere => 'Плавать в любом месте';

  @override
  String get tabSwipeLeftOnLastTab => 'Свайп влево на последней вкладке';

  @override
  String get tabSwipeLeftAnywhere => 'Свифт оставили где угодно';

  @override
  String get tabSwipeActionNewTab => 'Откройте новую вкладку';

  @override
  String get tabSwipeActionOpenDrawer => 'Откройте боковое меню';

  @override
  String get hideSidebarTooltip => 'Скрыть боковое меню';

  @override
  String get showSidebarTooltip => 'Показать боковое меню';

  @override
  String get tabSwipeActionLoopFirst => 'Перейти к первой вкладке';

  @override
  String get tabSwipeActionLoopLast => 'Перейти к последней вкладке';

  @override
  String get tabSwipeActionNothing => 'Ничего не делать';

  @override
  String get tabSwipeRightNothingDesc =>
      'Боковое меню по-прежнему открывается с левого края экрана и кнопки меню.';

  @override
  String get tabSwipeRightLoopDesc =>
      'Боковое меню открывается с левого края экрана или кнопки меню. С помощью одной вкладки этот свайп открывает ее.';

  @override
  String get tabSwipeNewTabsFromStripDesc =>
      'Новые вкладки по-прежнему открываются с полосы вкладок.';

  @override
  String get tabSwipePreviewFirstTab => 'Первая вкладка';

  @override
  String get tabSwipePreviewLastTab => 'Последняя вкладка';

  @override
  String get appBarAtBottomLabel => 'Панель приложения внизу';

  @override
  String get appBarAtBottomDesc =>
      'Переместите панель приложения с верхней части экрана вниз, где ваш большой палец может легко добраться до нее.';

  @override
  String get sectionNavigation => 'Навигация';

  @override
  String get predictiveBackAnimationsLabel => 'Предиктивная анимация «Назад»';

  @override
  String get predictiveBackAnimationsDesc =>
      'Показать интерактивные предварительные просмотры и анимации при навигации назад.';

  @override
  String get selectByIconLabel => 'Выберите, нажав на иконку';

  @override
  String get selectByIconDesc =>
      'В представлении списка нажатие значка файла или папки выбирает его. Когда выключается, нажатие на икону ничего не делает.';

  @override
  String get doubleClickToOpenLabel => 'Открывать двойным щелчком';

  @override
  String get doubleClickToOpenDesc =>
      'Клик выбирает элемент, и двойной клик открывает его, как в настольном файловом менеджере. Когда выключен, один клик или нажатие открывает его.';

  @override
  String get showFileExtensionsLabel => 'Показывать расширения файлов';

  @override
  String get showFileExtensionsDesc =>
      'Покажите расширение в конце имен файлов. Расширения всегда отображаются при поиске.';

  @override
  String get itemActionsMenuTitle => 'Действия с элементом';

  @override
  String get itemActionsQuickRowHeader => 'Быстрые действия';

  @override
  String get itemActionsMenuListHeader => 'Список меню';

  @override
  String get itemActionsMoveToQuickRow => 'Перейдите к строке быстрых действий';

  @override
  String get itemActionsMoveToMenuList => 'Переместить в список меню';

  @override
  String get skinEditStarted =>
      'Редактор темы включён. Выбирайте и меняйте цвета плавающими кнопками на любом экране.';

  @override
  String get skinEditSaved => 'Тема сохранена';

  @override
  String get skinEditPickTooltip => 'Выберите элемент для перекраски';

  @override
  String get skinEditPickStopTooltip =>
      'Перестаньте выбирать и используйте приложение обычно';

  @override
  String get skinEditDoneTooltip => 'Сохранить и закрыть редактор темы';

  @override
  String get skinEditHint =>
      'Нажмите любой элемент, чтобы изменить его цвет. Снова нажмите на глаз, чтобы использовать приложение нормально.';

  @override
  String get skinEditLayersTitle => 'Цвета в этом месте';

  @override
  String get skinEditAlsoUsedBy => 'Такой же цвет используется';

  @override
  String get skinEditClosest =>
      'Точного совпадения нет, это ближайший цвет темы.';

  @override
  String get skinEditNoMatch =>
      'Здесь цвет темы не используется напрямую. Выберите цвет из списка.';

  @override
  String get skinEditAllColors => 'Все цвета';

  @override
  String get skinEditBackToEditor => 'К редактору цвета';

  @override
  String get skinEditStatusInherited => 'Унаследовано';

  @override
  String get skinEditReset => 'Сбросить';

  @override
  String get skinEditMoreOptions => 'Все цвета и параметры';

  @override
  String get skinEditCollapse => 'Свернуть панель';

  @override
  String get skinEditExpand => 'Развернуть панель';

  @override
  String skinEditPageColors(String page) {
    return 'Цвета: $page';
  }

  @override
  String get skinEditDockTop => 'Переместить панель вверх';

  @override
  String get skinEditDockBottom => 'Переместить панель вниз';

  @override
  String get skinEditEditorIndependent =>
      'Текстовый редактор использует свои собственные цвета, поэтому изменения здесь не будут отображаться в нем, пока он не последует за скином приложения.';

  @override
  String get cameraKeepShootingTooltip => 'Стрельба после каждого захвата';

  @override
  String get cameraSegmentLengthOff => 'Выкл.';

  @override
  String cameraSegmentLengthMinutes(int minutes) {
    return '$minutes мин';
  }

  @override
  String get cameraSegmentLengthTooltip =>
      'Разделите запись на части, которые сохраняют, когда они идут';

  @override
  String get cameraFrameRateAuto => 'Авто';

  @override
  String get cameraSegmentSpaceMessage =>
      'Недостаточно места в хранилище. Запись прекратилась; часть, которая не могла быть сохранена, хранится для просмотра.';

  @override
  String get audioSegmentedStopTitle => 'Остановить запись?';

  @override
  String get audioSegmentedStopMessage =>
      'Записанные до сих пор части уже сохранены в хранилище. Остановитесь сейчас и спасите остальных?';

  @override
  String get audioSegmentedStopAction => 'Остановить и сохранить';

  @override
  String get audioUnsavedPartsTitle => 'Некоторые части не сохранились.';

  @override
  String audioUnsavedPartsMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Не удалось сохранить $count части записи.',
      many: 'Не удалось сохранить $count частей записи.',
      few: 'Не удалось сохранить $count части записи.',
      one: 'Не удалось сохранить $count часть записи.',
    );
    return '$_temp0 Освободите место и повторите или удалите.';
  }

  @override
  String get segmentRetrySave => 'Попробуйте еще раз';

  @override
  String get imageEditorActionAuto => 'Авто';

  @override
  String get imageEditorActionFlip => 'Отразить';

  @override
  String get imageEditorActionRotate => 'Повернуть';

  @override
  String get imageEditorActionColor => 'цвет';

  @override
  String get imageEditorActionOpacity => 'Непрозрачность';

  @override
  String get imageEditorActionStyle => 'Стиль';

  @override
  String get imageEditorExportSave => 'Экспорт / сохранение';

  @override
  String get imageEditorRevertOriginal => 'Возврат к оригиналу';

  @override
  String get imageEditorTuneImageToolLabel => 'Коррекция изображения';

  @override
  String get imageEditorLooksToolLabel => 'Стили';

  @override
  String get imageEditorLookCurrent => 'Текущий';

  @override
  String get imageEditorLookPortrait => 'Портрет';

  @override
  String get imageEditorLookDramatic => 'Драматичный';

  @override
  String get imageEditorLookVintage => 'винтажный';

  @override
  String get imageEditorTuneAmbiance => 'атмосфера';

  @override
  String get imageEditorTuneWarmth => 'тепло';

  @override
  String get imageEditorTuneShadows => 'Тени';

  @override
  String get imageEditorCropAspectDin => 'DIN';

  @override
  String get imageEditorAngle => 'угол';

  @override
  String get imageEditorTextPlaceholder =>
      'Двойная траектория здесь, чтобы изменить';

  @override
  String imageEditorPhotoLabel(int index) {
    return 'Фото $index';
  }

  @override
  String get cameraPauseRecordingTooltip => 'Приостановить запись';

  @override
  String get cameraResumeRecordingTooltip => 'Возобновить запись';

  @override
  String get cameraSnapshotTooltip => 'Сфотографируйтесь во время записи';

  @override
  String get cameraPauseFailedMessage =>
      'Не удалось приостановить или возобновить запись';

  @override
  String get floatingPlayerTitle => 'Плавающий видеоплеер';

  @override
  String get floatingPlayerSubtitle =>
      'Закрытие проигрывателя во время воспроизведения видео удерживает его в небольшом окне, где вы можете перемещаться.';

  @override
  String get keepScreenOnPlaybackTitle => 'Держите экран во время игры';

  @override
  String get keepScreenOnImagesTitle => 'Держите экран на изображениях';

  @override
  String get keepScreenOnImagesIdleTitle =>
      'Остановитесь после этого долго без прикосновения';

  @override
  String get keepScreenOnImagesIdleNeverSubtitle =>
      'Экран остается включенным до тех пор, пока изображение открыто, поэтому замок, который ждет выключения экрана, не сработает.';

  @override
  String get floatingPlayerExpandTooltip => 'Развернуть';

  @override
  String get floatingPlayerAudioOnly => 'Только аудио';

  @override
  String get masterLockTitle => 'Мастер-блокировка';

  @override
  String get masterLockInactiveSubtitle =>
      'Требуйте пароль, PIN-код или шаблон для открытия приложения';

  @override
  String get masterLockChooseTitle => 'Выберите, как заблокировать приложение';

  @override
  String get masterLockBackupTitle => 'Запасной способ разблокировки';

  @override
  String get masterLockBackupMessage =>
      'Биометрическая разблокировка требует пароля, PIN-кода или шаблона в качестве запасного варианта. Настройте тоже.';

  @override
  String get masterCredentialPassword => 'Пароль';

  @override
  String get masterCredentialPattern => 'Графический ключ';

  @override
  String get masterCredentialSet => 'Задать';

  @override
  String get masterCredentialNotSet => 'Не задано';

  @override
  String get duressMasterLockRequired =>
      'Для настройки входа по коду принуждения сначала включите мастер-блокировку в разделе «Безопасность и конфиденциальность».';

  @override
  String get skinTokenGroupSurface => 'Поверхности';

  @override
  String get skinTokenGroupContent => 'Текст и иконки';

  @override
  String get skinTokenGroupBorder => 'Границы';

  @override
  String get skinTokenGroupChrome => 'Верхняя панель';

  @override
  String get skinTokenGroupAction => 'Кнопки';

  @override
  String get skinTokenGroupControl => 'Переключатели и ползунки';

  @override
  String get skinTokenGroupChoice => 'Чипы и сегменты';

  @override
  String get skinTokenGroupSelection => 'Выбранные элементы';

  @override
  String get skinTokenGroupOverlay => 'Меню, диалоги и листы';

  @override
  String get skinTokenGroupFloating => 'Плавающие элементы';

  @override
  String get skinTokenSurfacePage => 'Фон страницы';

  @override
  String get skinTokenSurfaceCard => 'Карточки и строки';

  @override
  String get skinTokenSurfaceCardActive => 'Активная карточка';

  @override
  String get skinTokenSurfaceTile => 'Плитки и миниатюры';

  @override
  String get skinTokenSurfaceField => 'Поля ввода';

  @override
  String get skinTokenContentPrimary => 'Основной текст';

  @override
  String get skinTokenContentSecondary => 'Вторичный текст';

  @override
  String get skinTokenContentIcon => 'Значки';

  @override
  String get skinTokenBorderDivider => 'Разделители';

  @override
  String get skinTokenBorderOutline => 'Контуры';

  @override
  String get skinTokenBorderFocus => 'Обводка фокуса';

  @override
  String get skinTokenChromeOnTopBar => 'Текст и значки верхней панели';

  @override
  String get skinTokenActionPrimary => 'Залитые кнопки';

  @override
  String get skinTokenActionOnPrimary => 'Текст залитой кнопки';

  @override
  String get skinTokenActionTonal => 'Приподнятые кнопки';

  @override
  String get skinTokenActionOnTonal => 'Текст приподнятой кнопки';

  @override
  String get skinTokenActionText => 'Текст и намеченные кнопки';

  @override
  String get skinTokenControlActive => 'Переключатель: вкл.';

  @override
  String get skinTokenControlOnActive => 'Переключите большой палец и галочку';

  @override
  String get skinTokenControlTrack => 'Дорожка переключателя';

  @override
  String get skinTokenControlInactive => 'Переключатель: выкл.';

  @override
  String get skinTokenChoiceBackground => 'Чип';

  @override
  String get skinTokenChoiceSelected => 'Выбранный чип';

  @override
  String get skinTokenChoiceOnSelected => 'Текст выбранного чипа';

  @override
  String get skinTokenChoiceBorder => 'Граница чипа';

  @override
  String get skinTokenSelectionFill => 'Выбранная строка';

  @override
  String get skinTokenSelectionOn => 'Выбранный текст строки и иконки';

  @override
  String get skinTokenOverlayMenu => 'Меню';

  @override
  String get skinTokenOverlayOnMenu => 'Текст меню';

  @override
  String get skinTokenOverlayDialog => 'Диалоги';

  @override
  String get skinTokenOverlayOnDialog => 'Заголовок диалога';

  @override
  String get skinTokenOverlaySheet => 'Нижние панели';

  @override
  String get skinTokenOverlayOnSheet => 'Текст нижней панели';

  @override
  String get skinTokenOverlayScrim => 'Затемнение за диалогом';

  @override
  String get skinTokenFloatingFab => 'Круглая кнопка добавления';

  @override
  String get skinTokenFloatingOnFab => 'Значок кнопки добавления';

  @override
  String get skinTokenFloatingToast => 'Всплывающее сообщение';

  @override
  String get skinTokenFloatingOnToast => 'Текст всплывающего сообщения';

  @override
  String get skinTokenFloatingTooltip => 'Подсказки';

  @override
  String get skinTokenFloatingOnTooltip => 'Текст подсказки';

  @override
  String get skinTokenGroupAccent => 'Акцентные цвета';

  @override
  String get skinTokenGroupStatus => 'Статус и ошибки';

  @override
  String get skinTokenSurfacePanel => 'Панели';

  @override
  String get skinTokenChromeBar => 'Панели и вкладки';

  @override
  String get skinTokenAccentPrimary => 'Акцент';

  @override
  String get skinTokenAccentSecondary => 'Вторичный акцент';

  @override
  String get skinTokenAccentTertiary => 'Третичный акцент';

  @override
  String get skinTokenAccentTertiaryContainer => 'Заливка третичного акцента';

  @override
  String get skinTokenAccentOnTertiaryContainer =>
      'Третичный акцент заполняет текст';

  @override
  String get skinTokenStatusDanger => 'Ошибки и удаление';

  @override
  String get skinTokenStatusOnDanger => 'Текст в цвете ошибки';

  @override
  String get skinTokenStatusDangerContainer => 'Фон сообщения об ошибке';

  @override
  String get skinTokenStatusOnDangerContainer => 'Текст сообщения об ошибке';

  @override
  String get skinTokenStatusInfo => 'Фон информационного сообщения';

  @override
  String get skinTokenStatusOnInfo => 'Текст сообщения info';

  @override
  String get bookReaderOpenFailed => 'Не удалось открыть книгу';

  @override
  String get comicNoPages => 'Фотографии, найденные в этом комиксе';

  @override
  String get comicPageLoadFailed => 'Не удалось загрузить эту страницу';

  @override
  String get comicReadingDirectionRtl => 'Читать справа налево';

  @override
  String get comicReadingDirectionLtr => 'Читать слева направо';

  @override
  String get epubTextSize => 'Размер текста';

  @override
  String get epubThemeOriginal => 'Оригинал';

  @override
  String epubChapterFallbackTitle(int number) {
    return 'Глава $number';
  }

  @override
  String get bookReaderSettingsTitle => 'Настройки чтения';

  @override
  String get bookReaderTextSection => 'Текст';

  @override
  String get bookReaderReadingModeTitle => 'Режим чтения';

  @override
  String get bookReaderPageFlippingLabel => 'Перелистывание страницы';

  @override
  String get bookReaderColorModeLabel => 'Цветовой режим';

  @override
  String get bookReaderTextDirectionLabel => 'Направление текста';

  @override
  String get bookReaderTwoPageLandscapeLabel => 'Две страницы в альбомной';

  @override
  String get bookReaderPageMarginsLabel => 'Поля страницы';

  @override
  String get bookReaderFontFaceLabel => 'Шрифт';

  @override
  String get bookReaderFontPublisherDefault => 'Как в издании';

  @override
  String get bookReaderFontSerif => 'С засечками';

  @override
  String get bookReaderFontSansSerif => 'Без засечек';

  @override
  String get bookReaderFontMonospace => 'Моноширинный';

  @override
  String get bookReaderFontWeightLabel => 'Толщина шрифта';

  @override
  String get bookReaderLineSpacingLabel => 'Межстрочный интервал';

  @override
  String get bookReaderTextAlignmentLabel => 'Выравнивание текста';

  @override
  String get bookReaderTextAlignLeft => 'По левому краю';

  @override
  String get bookReaderTextAlignJustified => 'По ширине';

  @override
  String get bookReaderTextAlignCenter => 'По центру';

  @override
  String get bookReaderTextAlignRight => 'По правому краю';

  @override
  String get comicReaderModeSinglePage => 'Одна страница';

  @override
  String get comicReaderModeTwoPageSpread => 'Разворот';

  @override
  String get vaultSyncBrowseAllButton => 'Все элементы';

  @override
  String get vaultSyncExplorerTitle => 'Обзор обоих хранилищ';

  @override
  String get vaultSyncExplorerEmptyTitle => 'Нечего показывать';

  @override
  String get vaultSyncExplorerEmptyMessage =>
      'Никакие элементы не соответствуют этому фильтру в этой папке.';

  @override
  String get vaultSyncExplorerLoadFailedTitle => 'Не смог прочитать эту папку';

  @override
  String get vaultSyncExplorerLoadFailedMessage =>
      'Не удалось получить список файлов одного из хранилищ. Убедитесь, что оба разблокированы и подключены, и повторите.';

  @override
  String get vaultSyncFilterAll => 'Все';

  @override
  String get vaultSyncFilterDifferences => 'Различия';

  @override
  String get vaultSyncFilterNewer => 'Более новая копия';

  @override
  String get vaultSyncFilterConflicts => 'Требует проверки';

  @override
  String get vaultSyncFilterDeletions => 'Удаления';

  @override
  String get vaultSyncFilterNoMatchesMessage =>
      'Никакие элементы не соответствуют этому фильтру.';

  @override
  String get vaultSyncSortTooltip => 'Сортировка';

  @override
  String get vaultSyncSortPath => 'Путь';

  @override
  String get vaultSyncSortSize => 'Сначала большие';

  @override
  String get vaultSyncSortModified => 'Сначала новые';

  @override
  String get vaultSyncSortStatus => 'Статус';

  @override
  String get vaultSyncStatusInSync => 'Синхронизировано';

  @override
  String get vaultSyncStatusFolder => 'Папка';

  @override
  String vaultSyncDeletionsQueuedLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count удаления',
      many: '$count удалений',
      few: '$count удаления',
      one: '$count удаление',
    );
    return '$_temp0';
  }

  @override
  String vaultSyncConfirmDeletionsMessage(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Навсегда удалить $count элемента? Отменить нельзя.',
      many: 'Навсегда удалить $count элементов? Отменить нельзя.',
      few: 'Навсегда удалить $count элемента? Отменить нельзя.',
      one: 'Навсегда удалить $count элемент? Отменить нельзя.',
    );
    return '$_temp0';
  }

  @override
  String get vaultSyncResultsStaleMessage =>
      'Результаты могут быть устаревшими после удаления. Сравните снова с освежением.';

  @override
  String vaultSyncSelectedCount(num count) {
    return 'Выбрано: $count';
  }

  @override
  String vaultSyncOpenCopyAction(String side) {
    return 'Открыть копию ($side)';
  }

  @override
  String get vaultSyncOpenFolderAction => 'Открыть папку';

  @override
  String get vaultSyncShowInFolderAction => 'Показать в папке';

  @override
  String get vaultSyncDeleteFromBothAction => 'Удалить из обоих хранилищ';

  @override
  String vaultSyncDeleteBothSidesLabel(String left, String right) {
    return '$left и $right';
  }

  @override
  String vaultSyncDeleteConfirmMessage(String where) {
    return 'Элементы будут навсегда удалены из $where, включая содержимое папок. Отменить нельзя.';
  }

  @override
  String vaultSyncDeleteDoneMessage(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Удалено $count элемента',
      many: 'Удалено $count элементов',
      few: 'Удалено $count элемента',
      one: 'Удалён $count элемент',
    );
    return '$_temp0';
  }

  @override
  String vaultSyncDeletePartialMessage(int deleted, int failed) {
    return 'Удалено: $deleted, не удалось удалить: $failed';
  }

  @override
  String get vaultSyncCopyDoneMessage => 'Скопировано';

  @override
  String get vaultSyncCopyFailedMessage =>
      'Некоторые предметы невозможно скопировать. Проверьте список трансферов для деталей.';

  @override
  String vaultSyncOpenFailedMessage(String name) {
    return 'Не удалось открыть $name';
  }

  @override
  String get vaultSyncDetailsNotOnThisSide => 'Не в этом хранилище';

  @override
  String get vaultSyncDetailsFolder => 'папка';

  @override
  String vaultSyncStatusNewerIn(String storage) {
    return 'Новее: $storage';
  }

  @override
  String vaultSyncBadgeOnlyIn(int count, String storage) {
    return 'Только в $storage: $count';
  }

  @override
  String vaultSyncBadgeNewerIn(int count, String storage) {
    return 'Новее в $storage: $count';
  }

  @override
  String vaultSyncFolderOnlyInDetail(String storage) {
    return 'Папка — только в $storage';
  }

  @override
  String get vaultSyncDirectionOneWay => 'Односторонняя копия';

  @override
  String get vaultSyncDirectionOneWaySubtitle =>
      'Копии новых и обновленных файлов в указанном направлении; источник не изменился.';

  @override
  String get vaultSyncDirectionMirror => 'Зеркальная синхронизация';

  @override
  String get vaultSyncDirectionMirrorSubtitle =>
      'Заменяет назначение точной копией; файлы, которые есть только в назначении, удаляются.';

  @override
  String vaultSyncActionCopyTo(String storage) {
    return 'Копия → $storage';
  }

  @override
  String vaultSyncCopyNowToAction(String storage) {
    return 'Скопировать в $storage';
  }

  @override
  String vaultSyncDeleteFromAction(String storage) {
    return 'Удалить из $storage';
  }

  @override
  String vaultSyncPlanDeleteFrom(String storage) {
    return 'Удалить из $storage при синхронизации';
  }

  @override
  String vaultSyncFilterOnlyIn(String storage) {
    return 'Только в $storage';
  }

  @override
  String get vaultSyncChooseFirstStorage => 'Выберите первое хранилище';

  @override
  String get vaultSyncChooseSecondStorage => 'Выберите второе хранилище';

  @override
  String get vaultSyncChangeButton => 'Изменить';

  @override
  String get vaultSyncChooseButton => 'Выбрать';

  @override
  String get vaultSyncChooseStorageTitle => 'Выберите хранилище';

  @override
  String get vaultSyncChooseStorageHint =>
      'Сначала выберите хранилище, а затем папку внутри него для сравнения.';

  @override
  String get vaultSyncCurrentStorageBadge => 'Текущее';

  @override
  String vaultSyncPickFolderTitle(String storage) {
    return 'Папка в $storage';
  }

  @override
  String get vaultSyncDirectionSectionTitle => 'Направление';

  @override
  String get vaultSyncDirectionMirrorWarning => 'Удаляет файлы';

  @override
  String get vaultSyncDirectionSourceLabel => 'Источник';

  @override
  String get vaultSyncDirectionTargetLabel => 'Цель';

  @override
  String get vaultSyncDirectionSwapButton => 'Поменять местами';

  @override
  String get vaultSyncDirectionRecommendedLabel => 'рекомендованный';

  @override
  String get categoriesSectionTitle => 'Категории';

  @override
  String get categoryShortcutsTitle => 'Категории быстрого доступа';

  @override
  String get categoryShortcutsEnable => 'Показывать категории';

  @override
  String get categoryShortcutsEnableSubtitle =>
      'Изображения, видео, аудио и документы со всего хранилища в боковом меню';

  @override
  String get categoryShortcutsRestore => 'Сбросить категории по умолчанию';

  @override
  String get categorySourceAll => 'Все хранилища';

  @override
  String get categorySourceTooltip => 'Выберите источник';

  @override
  String get categoryFolderStructure =>
      'Отображение оригинальной структуры папки';

  @override
  String categoryScanning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Поиск… проверено $count папки',
      many: 'Поиск… проверено $count папок',
      few: 'Поиск… проверено $count папки',
      one: 'Поиск… проверена $count папка',
    );
    return '$_temp0';
  }

  @override
  String get categoryEmpty => 'Ничего не найдено в этой категории';

  @override
  String get categoryNoVaultsUnlocked => 'Ни одно хранилище не разблокировано';

  @override
  String get categoryScanLimitReached =>
      'Результаты могут быть неполными — сканирование остановилось на пределе.';

  @override
  String get categoryShareOneSource =>
      'Выберите файлы из одного хранилища за раз, чтобы поделиться ими.';

  @override
  String categoryClipboardReady(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count файла готовы к вставке',
      many: '$count файлов готовы к вставке',
      few: '$count файла готовы к вставке',
      one: '$count файл готов к вставке',
    );
    return '$_temp0 — откройте папку, чтобы вставить';
  }

  @override
  String get categoryIndexInVaultsTitle =>
      'Сохранять индекс категорий в хранилищах';

  @override
  String get categoryIndexInVaultsSubtitle =>
      'Сохраняется зашифрованным в каждой папке конфигурации хранилища при открытии категории, поэтому файлы появляются мгновенно в следующий раз. На вашем телефоне ничего не сохраняется.';

  @override
  String get categoryIndexClear => 'Очистить индексы категорий';

  @override
  String get categoryIndexClearSubtitle =>
      'Удаляет индекс из всех разблокированных хранилищ';

  @override
  String get categoryIndexCleared => 'Индексы категорий очищены';

  @override
  String get lockFlushRefusedTitle => 'Не смог написать на устройство';

  @override
  String lockFlushRefusedMessage(String name) {
    return '$name: не заблокировано, так как устройство не приняло последние изменения. Они ещё ждут в приложении. Проверьте подключение и повторите или заблокируйте всё равно, отбросив их.';
  }

  @override
  String get lockAnywayButton => 'Всё равно заблокировать';

  @override
  String vaultListingHiddenEntryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Не показано $count записи',
      many: 'Не показано $count записей',
      few: 'Не показаны $count записи',
      one: 'Не показана $count запись',
      zero: 'Не показано записей: 0',
    );
    return '$_temp0';
  }

  @override
  String get vaultListingDetails => 'Подробности';

  @override
  String get vaultListingSymbolicLinksTitle => 'Ярлыки';

  @override
  String get vaultListingSymbolicLinksNote =>
      'Короткие пути открывают свои цели при постукивании. Относительные цели остаются внутри этого хранилища; абсолютные или сломанные не могут быть открыты.';

  @override
  String get vaultListingHiddenEntriesTitle => 'Записи, которые не показаны';

  @override
  String get vaultListingHiddenEntriesBody =>
      'Эти записи есть в хранилище, но их не удалось показать. Чаще всего так бывает, когда приложение синхронизации создаёт конфликтные копии (например, «имя (1)») или загрузка не завершена. Cryptomator на компьютере может разрешить конфликтные копии. Здесь ничего не изменено и не удалено.';

  @override
  String get vaultListingTargetUnreadable => '(цель нечитаемая)';

  @override
  String get vaultListingLinkTargetCopied => 'Цель ссылки скопирована';

  @override
  String get galleryFilterTooltip => 'Фильтр';

  @override
  String get galleryFilterMenuOpen => 'Фильтр...';

  @override
  String get galleryFilterClearAll => 'Сбросить фильтры';

  @override
  String get galleryFilterClear => 'Очистить';

  @override
  String get galleryFilterMatchAny => 'Любое совпадение';

  @override
  String get galleryFilterMatchAll => 'Все совпадения';

  @override
  String get galleryFoldersMenu => 'Галерея папок';

  @override
  String get galleryFoldersHint =>
      'Выберите, какие папки сканирует галерея (включая папки). При отсутствии выбора все хранилище сканируется.';

  @override
  String galleryFilterShownOfTotal(int shown, int total) {
    return 'Показано $shown из $total';
  }

  @override
  String galleryFilterTotal(int count) {
    return 'Всего: $count';
  }

  @override
  String galleryFilterIndexing(int done, int total) {
    return 'Чтение сведений о фото: $done из $total. Теги, места и камеры появляются по мере чтения.';
  }

  @override
  String get galleryFilterSearchHint => 'Поиск тегов, мест, камер, папок...';

  @override
  String get galleryFilterTapHint =>
      'Нажмите, чтобы показать только, длинный пресс, чтобы скрыть.';

  @override
  String get galleryFilterGroupBy => 'Группировать';

  @override
  String galleryFilterShowAll(int count) {
    return 'Все: $count';
  }

  @override
  String get galleryFilterShowFewer => 'Меньше';

  @override
  String get galleryGroupNone => 'Нет';

  @override
  String get galleryGroupDay => 'День';

  @override
  String get galleryGroupMonth => 'Месяц';

  @override
  String get galleryGroupYear => 'Год';

  @override
  String get galleryGroupFolder => 'папка';

  @override
  String get galleryGroupType => 'Тип';

  @override
  String get galleryGroupPlace => 'Место';

  @override
  String get galleryGroupCamera => 'Камера';

  @override
  String get galleryFilterSectionType => 'Тип';

  @override
  String get galleryFilterSectionTags => 'Тэги';

  @override
  String get galleryFilterSectionPlaces => 'Места';

  @override
  String get galleryFilterSectionCameras => 'Камеры';

  @override
  String get galleryFilterSectionRating => 'Рейтинг';

  @override
  String get galleryFilterSectionSize => 'Размер файла';

  @override
  String get galleryFilterSectionFolders => 'Папки';

  @override
  String get galleryFilterSectionMissing => 'Отсутствует';

  @override
  String get galleryTypePhotos => 'Фото';

  @override
  String get galleryTypeVideos => 'Видео';

  @override
  String get galleryTypeAnimated => 'Анимированные';

  @override
  String get galleryOrientationLandscape => 'Горизонтальные';

  @override
  String get galleryOrientationPortrait => 'Вертикальные';

  @override
  String get galleryOrientationSquare => 'Квадратные';

  @override
  String get gallerySizeSmall => 'Менее 1 МБ';

  @override
  String get gallerySizeMedium => '1–10 МБ';

  @override
  String get gallerySizeLarge => 'Более 10 МБ';

  @override
  String get galleryMissingLocation => 'Без геоданных';

  @override
  String get galleryMissingTags => 'Без тегов';

  @override
  String get galleryMissingCamera => 'Нет данных о камере';

  @override
  String get galleryMissingDateTaken => 'Нет даты съёмки';

  @override
  String galleryPlaceHintCity(int km) {
    return 'Ближайший город в пределах $km км';
  }

  @override
  String galleryPlaceHintCoordinates(int km) {
    return 'Нет города в пределах $km км: группировка по координатам';
  }

  @override
  String get cryptomatorBackupKeyFilesTitle =>
      'Резервное копирование ключевых файлов при разблокировке';

  @override
  String get cryptomatorBackupKeyFilesSubtitle =>
      'Сохраняет копии masterkey.cryptomator и vault.cryptomator рядом с оригиналами, как настольный Cryptomator. Действует со следующей разблокировки. В режиме «только чтение» ничего не записывается.';

  @override
  String get cryptomatorUpgradeTitle => 'Обновление формата хранилища';

  @override
  String get cryptomatorUpgradeSubtitle =>
      'В этом хранилище используется более старый формат 7.';

  @override
  String get cryptomatorUpgradeLockFirst =>
      'Заблокируйте хранилище, чтобы обновить его';

  @override
  String get cryptomatorUpgradeWarning =>
      'Модернизация изменяет это хранилище на формат 8. Он не может быть отменен, и версии Cryptomator старше 1,6 больше не смогут открывать хранилище после этого.\n\nКопия текущего ключевого файла хранится как masterkey.cryptomator.<id>.bkup. Если другое приложение синхронизирует это хранилище, пусть оно сначала завершит синхронизацию.';

  @override
  String get cryptomatorUpgradeConfirm => 'Я понимаю, что это нельзя отменить.';

  @override
  String get cryptomatorUpgradeAction => 'Обновить';

  @override
  String get cryptomatorUpgradedMessage => 'Хранилище обновлено до формата 8';

  @override
  String get cryptomatorUpgradeUnlockedError =>
      'Сначала заблокируйте хранилище';

  @override
  String get cryptomatorConfigMissingWarning =>
      'Файл vault.cryptomator отсутствует. Если это хранилище синхронизирует другое приложение, дождитесь окончания и повторите. Не обновляйте формат.';

  @override
  String get cryptomatorUpgradeFailedMessage => 'Не удалось обновить хранилище';

  @override
  String get newSymbolicLinkTitle => 'Новая символическая ссылка';

  @override
  String get symbolicLinkNameHint => 'Имя ссылки';

  @override
  String get symbolicLinkTargetHint => 'Указывает на';

  @override
  String get symbolicLinkTargetHelper =>
      'Хранится как написано. Относительные цели решаются внутри этого хранилища при открытии; абсолютные цели не выполняются.';

  @override
  String get symbolicLinkTargetTooLong =>
      'Цель слишком длинная (максимум 32 767 байт)';

  @override
  String get symbolicLinkTargetInvalid =>
      'Цель не может содержать нулевой символ';

  @override
  String get symbolicLinkNameTaken =>
      'Файл, папка или ссылка с этим именем уже существуют.';

  @override
  String get deleteSymbolicLinkTitle => 'Удалить символическую ссылку?';

  @override
  String deleteSymbolicLinkMessage(String name) {
    return 'Удалить ссылку «$name»? Удаляется только ссылка, а не то, на что она указывает.';
  }

  @override
  String get symbolicLinkRenameTitle => 'Переименовать символическую ссылку';

  @override
  String get symbolicLinkBrowseTarget => 'Просмотреть хранилище';

  @override
  String get symbolicLinkSelectTargetTitle => 'Выберите цель ярлыка';

  @override
  String get symbolicLinkSelectThisFolder => 'Выберите эту папку';

  @override
  String get symbolicLinkPickerLoadError => 'Не смог загрузить эту папку';

  @override
  String get shortcutBadge => 'Ярлык';

  @override
  String get emptyFolder => 'Эта папка пуста.';

  @override
  String get symbolicLinkTargetHelperRelative =>
      'Используйте относительный путь внутри контейнера. Цель может отсутствовать; переименование или удаление ссылки не меняет ее.';

  @override
  String get symbolicLinkTargetOutsideVault =>
      'Цель должна быть относительным путем, который остается внутри контейнера.';

  @override
  String get symbolicLinkPickerUnresolvable =>
      'Не могу построить относительную цель отсюда. Вместо этого введите цель.';

  @override
  String get editMetadataAction => 'Редактировать метаданные';

  @override
  String get editTagsAction => 'Редактировать теги';

  @override
  String get editDateTimeAction => 'Редактировать дату и время';

  @override
  String get removeMetadataAction => 'Удалить метаданные';

  @override
  String get metadataFormatsNote =>
      'Теги, даты и удаление записываются в изображения JPEG, PNG и WebP, а даты в HEIC. Другие файлы получают только новую измененную дату.';

  @override
  String get metadataReadOnlyMessage => 'Это хранилище только для чтения';

  @override
  String get tagsAddHint => 'Добавить теги, разделенные запятыми';

  @override
  String get tagsNoneYet => 'Пока нет тегов';

  @override
  String get dateModeSet => 'Задать';

  @override
  String get dateModeShift => 'Сдвинуть';

  @override
  String get dateModeFromModified => 'Из даты изменения';

  @override
  String get dateModeFromName => 'Из имени файла';

  @override
  String get dateShiftLater => 'Позже';

  @override
  String get dateShiftEarlier => 'Ранее';

  @override
  String get dateDaysLabel => 'Дни';

  @override
  String get dateHoursLabel => 'Часы';

  @override
  String get dateMinutesLabel => 'Минуты';

  @override
  String get dateAlsoSetModified => 'Установите измененную дату файла';

  @override
  String dateFromNameMatches(int matched, int total) {
    return 'Дата есть в именах файлов: $matched из $total';
  }

  @override
  String get stripExifLabel => 'Exif (камера, дата, местоположение)';

  @override
  String get stripXmpLabel => 'XMP (теги, рейтинг, данные редактирования)';

  @override
  String get stripIptcLabel => 'IPTC / Photoshop (записи, кредиты)';

  @override
  String get stripCommentsLabel => 'Комментарии';

  @override
  String get stripIccLabel => 'Цветовой профиль (может менять цвет)';

  @override
  String get stripKeepOrientationLabel => 'Сохранить ориентацию';

  @override
  String get stripKeepOrientationDesc =>
      'Без него фотографии, сделанные боком, могут показывать повернутые';

  @override
  String get stripWarning => 'Это переписывает файлы и не может быть отменено.';

  @override
  String metadataProgress(int done, int total) {
    return 'Обновление: $done из $total';
  }

  @override
  String metadataResultUpdated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Обновлено $count файла',
      many: 'Обновлено $count файлов',
      few: 'Обновлено $count файла',
      one: 'Обновлён $count файл',
    );
    return '$_temp0';
  }

  @override
  String get metadataResultUnchanged => 'Ничего не нужно менять';

  @override
  String metadataResultSkipped(int count) {
    return 'Пропущено (не поддерживаются): $count';
  }

  @override
  String metadataResultFailed(int count) {
    return 'С ошибкой: $count';
  }

  @override
  String get showNoMediaFoldersLabel => 'Показать папки .nomedia';

  @override
  String get showNoMediaFoldersDesc =>
      'Включите папки, помеченные .nomedia, которые обычно пропускают приложения галереи';

  @override
  String get motionPhotoCopyNote =>
      'Отредактированная копия является неподвижным изображением. Оригинальный файл, его метаданные EXIF и любое встроенное видео остаются неизменными.';

  @override
  String get galleryMetadataIndexStorageLabel => 'Хранение метаданных галереи';

  @override
  String get galleryMetadataAppStorageOption => 'Память приложения';

  @override
  String get galleryMetadataSectionHeader => 'Индекс метаданных галереи';

  @override
  String get galleryMetadataUseGlobalDefaultTitle =>
      'Используйте настройку индекса галереи в масштабе приложения';

  @override
  String get musicIndexSectionHeader => 'Музыкальный индекс';

  @override
  String get musicIndexStorageLabel => 'Хранение музыкального индекса';

  @override
  String get musicIndexUseGlobalDefaultTitle =>
      'Используйте настройку музыкального индекса';

  @override
  String get musicIndexAppStorageOption => 'Память приложения';

  @override
  String get musicIndexInVaultOption => 'Внутри хранилища';

  @override
  String get musicIndexHiddenFolderOption => 'Скрытая папка';

  @override
  String get libraryStorageHiddenFolder =>
      'Индекс сохранен в незашифрованной скрытой папке';

  @override
  String get libraryStorageDisabled =>
      'Сохраненный музыкальный индекс отключен; треки каждый раз пересканируются.';

  @override
  String get galleryMetadataClearAction =>
      'Очистить сохранённый индекс галереи';

  @override
  String get galleryMetadataClearConfirmTitle =>
      'Очистить индекс метаданных галереи?';

  @override
  String get galleryMetadataClearConfirmMessage =>
      'Удаляет сохранённые сведения о фото. Индекс строится заново при просмотре.';

  @override
  String get galleryMetadataIndexClearedMessage =>
      'Индекс метаданных Галереи очищен.';

  @override
  String get musicIndexClearAction => 'Удалить индекс музыки';

  @override
  String get musicIndexClearConfirmTitle => 'Удалить индекс музыки?';

  @override
  String get musicIndexClearConfirmMessage =>
      'Удаляет сохранённые сведения о треках. Музыкальный режим построит индекс заново при следующем открытии.';

  @override
  String get musicIndexClearedMessage => 'Индекс музыки удалён.';

  @override
  String get clearSavedIndexButton => 'Очистить индекс';

  @override
  String get appIndexClearedUnlockMessage =>
      'Копия хранилища приложений очищена. Откройте хранилище с доступом к записи, чтобы очистить его индексную копию.';

  @override
  String get savedIndexClearFailedMessage =>
      'Не удалось очистить все сохраненные индексные данные.';

  @override
  String get libraryStorageReadOnly =>
      'Хранилище только для чтения; музыкальный индекс не сохраняется.';

  @override
  String get clearLocalStorageThumbnailCacheMessage =>
      'Удаляет кэшированные миниатюры для локального хранения. Они регенерируются, когда вы просматриваете СМИ.';

  @override
  String vcToolsDetectedFormat(String format) {
    return 'Определён формат: $format';
  }

  @override
  String get vcToolsUnencryptedDetected =>
      'Выглядит незашифрованным; этот инструмент нуждается в зашифрованном контейнере';

  @override
  String get vcToolsAssumingVeraCrypt =>
      'Не обнаруживается автоматически; предполагается, что VeraCrypt';

  @override
  String get vcToolsManualFormat => 'Установить вручную';

  @override
  String get vcToolsExpandInsufficientSpaceForSize =>
      'Не хватает свободного места на устройстве для такого размера.';

  @override
  String vcToolsNewSizePreview(String size) {
    return 'Новый размер: $size';
  }

  @override
  String vcToolsNewSizePreviewWithAdded(String size, String added) {
    return 'Новый размер: $size (+$added)';
  }

  @override
  String get vcToolsFileSize => 'Размер файла';

  @override
  String get vcToolsCurrentSize => 'Текущий размер';

  @override
  String vcToolsFreeOnDevice(String size) {
    return 'Свободно на устройстве: $size';
  }

  @override
  String get vcToolsSetExactTotalInstead =>
      'Установите точный общий размер вместо';

  @override
  String get vcToolsBitLockerDiskImageSizeHint =>
      'Для изображения диска (VHD/VHDX) введите новый общий размер виртуального диска, а не размер файла.';

  @override
  String get vcToolsNewTotalSize => 'Новый общий размер';

  @override
  String get vcToolsAddSize => 'Добавить';

  @override
  String vcToolsQuickAddGiB(String amount) {
    return '+$amount GiB';
  }

  @override
  String get vcToolsDoubleSize => 'Удвоить';

  @override
  String get vcToolsSizeMustExceedCurrent =>
      'Новый размер должен быть больше текущего.';

  @override
  String get vcToolsInsufficientFreeSpace =>
      'Не хватает свободного места на устройстве.';

  @override
  String get vcToolsContainerSectionHeader => 'Контейнер';

  @override
  String get vcToolsCredentialsSectionHeader => 'Учётные данные';

  @override
  String get vcToolsVolumeOptionsSectionHeader => 'Параметры тома';

  @override
  String get vcToolsDetectingFormat => 'Определение…';

  @override
  String get indexesAndThumbnailsTitle => 'Индексы и миниатюры';

  @override
  String get resetFileManagerSettingsTitle =>
      'Сбросить настройки файлового менеджера?';

  @override
  String get resetFileManagerSettingsMessage =>
      'Сбрасывает все параметры этого экрана, включая вкладки, вид, панель инструментов, сетку, миниатюры, просмотрщик и тему. Файлы, закладки и настройки папок не изменятся.';

  @override
  String get dropImportOverlayLabel => 'Бросьте импорт в эту папку';

  @override
  String dropImportSkippedItems(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Не удаётся импортировать $count перетащенных элемента',
      many: 'Не удаётся импортировать $count перетащенных элементов',
      few: 'Не удаётся импортировать $count перетащенных элемента',
      one: 'Не удаётся импортировать $count перетащенный элемент',
    );
    return '$_temp0';
  }

  @override
  String get dropVaultOverlayLabel =>
      'Бросьте контейнер или папку хранилища, чтобы добавить его';

  @override
  String get dropVaultUnsupported =>
      'Бросьте файлы контейнера или одну папку хранилища.';

  @override
  String get pathFieldHint => 'Введите путь';

  @override
  String get editPathTooltip => 'Редактировать путь';

  @override
  String get goToPathTooltip => 'Перейти';

  @override
  String get pathOutsideStorage => 'Этот путь лежит за пределами хранилища.';

  @override
  String pathNotFound(String path) {
    return 'Путь не найден: $path';
  }

  @override
  String get browserTabOpenInNewWindow => 'Открыть в новом окне';

  @override
  String get storageLocationLabel => 'Расположение';

  @override
  String get storageLocationPicked => 'Выберите местоположение';

  @override
  String get storageLocationAppStorage => 'Память приложения';

  @override
  String get appStorageCreateNote =>
      'Хранится в личной памяти приложения, доступной только ему. Удаление приложения или очистка его данных удалит хранилище, поэтому делайте резервные копии важного.';

  @override
  String get vaultNameLabel => 'Имя хранилища';

  @override
  String get vaultNameRequired => 'Введите имя хранилища';

  @override
  String get moveToAppStorageTile => 'Переместить в память приложения';

  @override
  String get moveToAppStorageSubtitle =>
      'Держите это хранилище внутри частного хранилища приложения';

  @override
  String get moveOutOfAppStorageTile => 'Вынести из памяти приложения';

  @override
  String get moveOutOfAppStorageSubtitle =>
      'Сохраните это хранилище в выбранном вами месте';

  @override
  String get relocateSaveChangesFirst =>
      'Сохраните или отбросьте свои изменения перед перемещением хранилища.';

  @override
  String get relocateToAppStorageTitle => 'Переместить в память приложения?';

  @override
  String get relocateToAppStorageBody =>
      'Хранилище копируется в личное хранилище приложения и сначала проверяется байт на байт. Сохраненный пароль и настройки перемещаются вместе с ним.';

  @override
  String get relocateFromAppStorageTitle => 'Вынести из памяти приложения?';

  @override
  String get relocateFromAppStorageBody =>
      'Вы сами выбираете, где сохранить хранилище. Он скопирован и сначала проверяется байт на байт. Сохраненный пароль и настройки перемещаются вместе с ним.';

  @override
  String get appStorageRiskNote =>
      'Хранилища в памяти приложения удаляются, если удалить приложение, очистить его данные или запустить экстренное стирание. Делайте резервные копии важного.';

  @override
  String get relocateDeleteOriginal => 'Удалить оригинал после проверки копии';

  @override
  String get relocatePhaseCopying => 'Копирование и проверка хранилища...';

  @override
  String get relocatePhaseSwitching => 'Переход на новое место...';

  @override
  String get relocatePhaseFinishing => 'Завершение…';

  @override
  String get relocatedToAppStorage =>
      'Хранилище перемещено в память приложения.';

  @override
  String get relocatedFromAppStorage =>
      'Хранилище вынесено из памяти приложения.';

  @override
  String get relocateNoteBiometricsDropped =>
      'Не удалось перенести разблокировку по биометрии. Разблокируйте паролем и настройте биометрию заново.';

  @override
  String get relocateNoteAutomationReset =>
      'Автоматический доступ был сброшен для этого хранилища. Включите его снова в настройках автоматизации.';

  @override
  String get relocateNoteOriginalLeftBehind =>
      'Оригинал не может быть удален и все еще находится на своем старом месте. Вы можете удалить его самостоятельно.';

  @override
  String get relocateErrorUnlocked =>
      'Заблокируйте хранилище перед перемещением.';

  @override
  String get relocateErrorUnsupported =>
      'Этот тип хранилища не может быть перемещен.';

  @override
  String get relocateErrorSplit =>
      'Сплит-контейнеры нельзя перемещать. Присоединяйтесь к частям первыми.';

  @override
  String get relocateErrorNotVaultFolder =>
      'Эта папка не содержит файл конфигурации хранилища.';

  @override
  String get relocateErrorVerifyFailed =>
      'Копия не соответствовала оригиналу и была выброшена. Ничего не изменилось.';

  @override
  String get relocateErrorSwitchFailed =>
      'Копия была сделана, но приложение не могло переключиться на нее, поэтому оно было удалено. Ничего не изменилось.';

  @override
  String relocateErrorGeneric(String details) {
    return 'Не удалось переместить хранилище. $details';
  }

  @override
  String get deleteAppStorageVaultTitle => 'Удалить это хранилище?';

  @override
  String deleteAppStorageVaultBody(String name) {
    return '«$name» хранится внутри приложения, поэтому будет удалено навсегда. Других копий нет, если вы не делали резервную.';
  }

  @override
  String get deleteAppStorageVaultMoveOut => 'Лучше вынести';

  @override
  String get deleteAppStorageVaultFailed => 'Хранилище не удалось удалить.';

  @override
  String get dateModeToModified => 'Изменён по дате съёмки';

  @override
  String get dateToModifiedNote =>
      'Устанавливает измененную дату каждого файла на выбранную дату. Файлы без одного пропущены. Сами файлы не меняются.';

  @override
  String get dashboardColumnFree => 'Свободное пространство';

  @override
  String get dashboardColumnUsage => 'Занято';

  @override
  String get newTabBehaviorLabel => 'При открытии новой вкладки';

  @override
  String get newTabBehaviorDuplicate => 'Дублировать текущую вкладку';

  @override
  String get newTabBehaviorDuplicateDesc =>
      'Открывается копия вкладки спереди, в том же месте.';

  @override
  String get newTabBehaviorPrompt => 'Спросить, где открыть';

  @override
  String get newTabBehaviorPromptDesc =>
      'Показывает список доступных мест на выбор.';

  @override
  String get newTabBehaviorSpecificStorage => 'Открывать заданное расположение';

  @override
  String get newTabBehaviorSpecificStorageDesc =>
      'Всегда открывается место, выбранное ниже. Если его нельзя открыть, вас спрашивают.';

  @override
  String get newTabStorageLabel => 'Расположение для новых вкладок';

  @override
  String get newTabStorageUnavailable => 'Место недоступно';

  @override
  String get containerOpenedReadOnlyNoWriteAccess =>
      'Открыт только для чтения, потому что Android предоставляет доступ к этому файлу только для чтения.';

  @override
  String get mountDriveTitle => 'Подключить диск';

  @override
  String get mountDriveSubtitle =>
      'Разблокировать BitLocker, VeraCrypt или LUKS диск или раздел';

  @override
  String get unlockDriveTitle => 'Разблокировать диск';

  @override
  String reconnectDriveTitle(String label) {
    return 'Переподключите «$label»';
  }

  @override
  String get noDrivesDetectedTitle => 'Диски не найдены';

  @override
  String get drivesNeedAccessNote =>
      'Некоторые диски перечислены, но не могут быть открыты. Чтение диска напрямую требует root или «дисковой» группы на Linux, или прав администратора на Windows.';

  @override
  String get driveInUseLabel => 'Смонтировано системой';

  @override
  String get driveSystemLabel => 'Системный диск';

  @override
  String fileOpWinPercentComplete(int percent) {
    return 'Выполнено $percent%';
  }

  @override
  String fileOpWinFromTo(
    String verb,
    String items,
    String source,
    String destination,
  ) {
    return '$verb: $items из $source в $destination';
  }

  @override
  String fileOpWinFrom(String verb, String items, String source) {
    return '$verb: $items из $source';
  }

  @override
  String fileOpWinTo(String verb, String items, String destination) {
    return '$verb: $items в $destination';
  }

  @override
  String fileOpWinSpeed(String speed) {
    return 'Скорость: $speed/с';
  }

  @override
  String fileOpWinTimeRemaining(String time) {
    return 'Осталось времени: $time';
  }

  @override
  String fileOpWinItemsRemaining(int count, String size) {
    return 'Осталось элементов: $count ($size)';
  }

  @override
  String fileOpWinItemsRemainingNoSize(int count) {
    return 'Осталось элементов: $count';
  }

  @override
  String get drawerArrangeTitle => 'Настроить боковое меню';

  @override
  String get drawerArrangeRestore => 'Порядок по умолчанию';

  @override
  String get drawerArrangeSettingsSubtitle =>
      'Выберите порядок хранилищ, закладок, хранения и категории';

  @override
  String get backgroundRecordingVideoLabel => 'Запись видео';

  @override
  String get backgroundRecordingAudioLabel => 'Запись аудио';

  @override
  String get backgroundRecordingMinimizeTooltip =>
      'Ведите запись в фоновом режиме';

  @override
  String get backgroundRecordingReturnLabel => 'Назад к рекордеру';

  @override
  String get backgroundRecordingBusyMessage =>
      'Запись уже ведется. Остановите его, прежде чем начать другой.';

  @override
  String get homeTitle => 'Главный экран';

  @override
  String get homeArrangeTitle => 'Настроить главный экран';

  @override
  String get homeArrangeSettingsSubtitle =>
      'Показать, спрятать и переупорядочить разделы домашней страницы';

  @override
  String get homeArrangeRestore => 'Восстановить по умолчанию';

  @override
  String get homeAllSectionsHiddenTitle => 'На главном экране пусто';

  @override
  String get homeAllSectionsHiddenMessage =>
      'Все разделы скрыты. настраивать Домой здесь или Длинный пресс Дом в боковом меню.';

  @override
  String get homeBookmarksEmptyMessage => 'Закладок пока нет';

  @override
  String get pdfViewerSecureSandboxFailed =>
      'Не удалось загрузить PDF в защищенную песочницу. Документ не может быть выставлен.';

  @override
  String get pdfViewerRendererCrashed =>
      'Рендер PDF неожиданно остановился при обработке этого документа. Документ был закрыт, чтобы защитить ваше хранилище.';

  @override
  String get quickCaptureSaveTargetTitle => 'Где это нужно спасать?';

  @override
  String get quickCaptureSaveTargetVaultTitle => 'Хранилище';

  @override
  String get quickCaptureSaveTargetVaultSubtitle =>
      'Разблокировать хранилище и сохранить в него.';

  @override
  String get quickCaptureSaveTargetAppStorageTitle => 'Память приложения';

  @override
  String get quickCaptureSaveTargetAppStorageSubtitle =>
      'Разблокировка не нужна. Остается зашифрованным внутри приложения, пока вы не переместите его в хранилище.';

  @override
  String get quickCaptureSaveTargetDeviceTitle => 'Папка устройства';

  @override
  String quickCaptureSaveTargetDeviceSubtitle(String folder) {
    return 'Сохраняется обычным незашифрованным файлом в «$folder». Его увидят другие приложения и все, у кого в руках телефон.';
  }

  @override
  String get quickCaptureSaveTargetDeviceUnusable =>
      'Выбранная папка больше не может использоваться. Выберите его снова в настройках быстрого захвата.';

  @override
  String get quickCaptureSavedToAppStorageToast =>
      'Экономия на хранилище приложений. Переместите его в хранилище, когда у вас есть время.';

  @override
  String quickCaptureSavedToDeviceToast(String folder) {
    return 'Сохранено в «$folder»';
  }

  @override
  String get quickCaptureSaveWithoutUnlockSection =>
      'Сохранить без разблокировки';

  @override
  String get quickCaptureInboxToggleTitle => 'Предлагать хранилище приложений';

  @override
  String get quickCaptureInboxToggleSubtitle =>
      'Держите записи зашифрованными внутри приложения, пока у вас не будет времени переместить их в хранилище.';

  @override
  String get quickCaptureDeviceToggleTitle => 'Предлагать папку на устройстве';

  @override
  String get quickCaptureDeviceToggleSubtitle =>
      'Сохраняет незашифрованные файлы, которые могут видеть другие приложения. Только для снимков, которые допустимо оставить незащищёнными.';

  @override
  String get quickCaptureDeviceFolderNotChosen => 'Папка не выбрана';

  @override
  String get quickCaptureDeviceFolderUnusable =>
      'Недоступно. Выберите папку еще раз.';

  @override
  String get quickCaptureInboxEntryTitle => 'Неперемещённые снимки';

  @override
  String get quickCaptureInboxEntryEmpty => 'Ничего не ожидает';

  @override
  String quickCaptureInboxEntryCount(int count) {
    return 'Ждут перемещения в хранилище: $count';
  }

  @override
  String get captureInboxIntro =>
      'Они сохранены без разблокировки хранилища и остаются зашифрованными внутри приложения, пока вы не переместите их в хранилище.';

  @override
  String get captureInboxEmpty => 'Нет ожидающих снимков.';

  @override
  String get captureInboxMoveAll => 'Переместить все в хранилище';

  @override
  String get captureInboxMoveOne => 'Переместить в хранилище';

  @override
  String get captureInboxPhoto => 'Фото';

  @override
  String get captureInboxUnreadableTitle => 'Не удаётся открыть';

  @override
  String get captureInboxUnreadableHint =>
      'Ключ утрачен, поэтому это можно только удалить.';

  @override
  String get captureInboxDeleteTitle => 'Удалить этот снимок?';

  @override
  String get captureInboxDeleteBody =>
      'Он будет уничтожен навсегда. Это нельзя отменить.';

  @override
  String captureInboxMovedToast(String vault) {
    return 'Перемещено в «$vault»';
  }

  @override
  String get captureInboxMoveFailed =>
      'Не мог переместить каждый захват. Те, что остались, все еще здесь.';

  @override
  String get animatedThumbnailsLabel => 'Анимированные миниатюры';

  @override
  String get animatedThumbnailsOffOption => 'Выкл.';

  @override
  String get animatedThumbnailsGifsOption => 'GIF';

  @override
  String get animatedThumbnailsGifsAndVideosOption => 'GIF и видео';

  @override
  String get quickCaptureDefaultTargetTitle => 'При сохранении';

  @override
  String get quickCaptureDefaultTargetAskTitle => 'Всегда спрашивать';

  @override
  String get quickCaptureDefaultTargetLastTitle => 'Как и в прошлый раз';

  @override
  String get quickCaptureDefaultTargetHint =>
      'Нажмите и удерживайте кнопку ✓, чтобы выбрать другое место для одного захвата.';

  @override
  String get quickCaptureStashToggleTitle =>
      'Сохранять во внутреннее хранилище сразу после каждого снимка';

  @override
  String get quickCaptureStashToggleSubtitle =>
      'Никакого обзора и никаких вопросов: каждая фотография или готовое видео сразу шифруется во внутреннем хранилище, чтобы вы могли продолжать съёмку. Требуется включить внутреннее хранилище приложения.';

  @override
  String get quickCaptureStashSavedToast => 'Сохранено в памяти приложения';

  @override
  String get actionVerifyHash => 'Проверить хеш';

  @override
  String get actionAnalyzeDirectory => 'Анализ каталога';

  @override
  String get fileOpDiskFullKept =>
      'Диск заполнен — файлы, уже скопированные, сохранены. Освободите пространство, затем возобновите.';

  @override
  String get fileOpDestinationFailing =>
      'Пункт назначения продолжает отклонять записи, поэтому трансфер был остановлен. Были сохранены уже скопированные файлы.';

  @override
  String fileOpUnfinishedName(String name) {
    return '$name — не завершено';
  }

  @override
  String fileOpFilesDoneOfTotal(int done, int total) {
    return 'Готово файлов: $done из $total';
  }

  @override
  String get transferStopLock => 'Приостановился, когда хранилище было заперто';

  @override
  String get transferStopProcessEnded =>
      'прерывается, когда приложение закрывается';

  @override
  String get transferResumeButton => 'Продолжить';

  @override
  String get transferRetryFailedButton => 'Повторить неудачные';

  @override
  String transferUnlockToResume(String name) {
    return 'Разблокируйте «$name», чтобы продолжить';
  }

  @override
  String transferNamesHidden(String name) {
    return 'Имена файлов скрыты, пока «$name» не разблокировано';
  }

  @override
  String transferFilesSummary(int done, int failed, int pending) {
    return 'Готово: $done · с ошибкой: $failed · ожидает: $pending';
  }

  @override
  String get transferFileDone => 'Готово';

  @override
  String get transferFileFailed => 'Ошибка';

  @override
  String get transferFilePending => 'Ожидание';

  @override
  String get transferFileRunning => 'Копирование';

  @override
  String get transferReasonSourceMissing => 'Оригинал не найден';

  @override
  String get transferReasonUnreadableSource => 'Оригинал не читается';

  @override
  String get transferReasonCopyFailed => 'Не удалось скопировать';

  @override
  String get transferReasonDestinationWrite =>
      'Не смог написать в пункт назначения';

  @override
  String get transferReasonDiskFull => 'Недостаточно места';

  @override
  String get transferReasonParentFolder => 'Его папка не могла быть создана';

  @override
  String get transferReasonUnexpected => 'Неожиданная ошибка';

  @override
  String get transferReasonMoveFailed => 'Не удалось переместить';

  @override
  String get transferOriginalNotRemoved =>
      'Копирован, но оригинал не может быть удален.';

  @override
  String get transferOriginalsKept =>
      'Оригиналы хранятся до тех пор, пока каждый файл не будет скопирован.';

  @override
  String get transferFileIncomplete =>
      'Неполный файл в пункте назначения, заменяемый при возобновлении';

  @override
  String get transferDiscardTitle => 'Отменить эту передачу?';

  @override
  String get transferDiscardBody =>
      'Файлы, уже скопированные, остаются там, где они есть. Больше ничего не будет скопировано или удалено.';

  @override
  String get transferDiscardIncompleteBody =>
      'Файлы, уже скопированные, остаются там, где они есть. Некоторые файлы в пункте назначения являются неполными и не очищаются после того, как вы отбросите это. Больше ничего не будет скопировано или удалено.';

  @override
  String get transferDiscardConfirm => 'Удалить';

  @override
  String get transferReasonSourceChanged => 'Оригинал изменен';

  @override
  String get transferReasonAccessDenied => 'Нужен доступ к хранилищу';

  @override
  String transferStorageUnavailable(String name) {
    return '$name: недоступно';
  }

  @override
  String get localTransferRecordsTitle =>
      'Возобновлять локальное копирование после перезапуска';

  @override
  String get localTransferRecordsSubtitle =>
      'Храните зашифрованную запись незавершенных копий между папками устройства';

  @override
  String get panicLevel2ShredAppVaultsTitle =>
      'Уровень 2 также разрушает хранилища приложений';

  @override
  String get panicLevel2ShredAppVaultsSubtitle =>
      'Выключено: файлы хранилища остаются на диске, удаляются только из списка. Включено: они также перезаписываются и удаляются. 3-й уровень всегда стирает их безвозвратно.';

  @override
  String get mountAppStorageVaultTitle =>
      'Добавить хранилище из хранилища приложений';

  @override
  String get mountAppStorageVaultSubtitle =>
      'Найти хранилище в памяти приложения по паролю';

  @override
  String get appStorageRecoverTitle => 'Хранилище в памяти приложения';

  @override
  String get appStorageRecoverBody =>
      'Введите пароль. Каждое хранилище в памяти приложения, которое он открывает, вернётся в список. Если ни одно не открывается, ничего не происходит и не отображается.';

  @override
  String get appStorageRecoverAction => 'Найти и добавить хранилище';

  @override
  String get appStorageRecoverSearching => 'Поиск в памяти приложения…';

  @override
  String get lockAppOnSessionLockTitle =>
      'Блокировать приложение при блокировке компьютера';

  @override
  String get lockAppOnSessionLockSubtitle =>
      'Показывать экран блокировки, когда компьютер заблокирован или уходит в сон';

  @override
  String get screenLockOnlyAutoLockOptionSubtitleDesktop =>
      'Блокируется только при блокировке или сне компьютера, а не при сворачивании приложения';

  @override
  String get transferDiscardDeleteTitle => 'Отменить это удаление?';

  @override
  String get transferDiscardDeleteBody =>
      'Уже удалённые элементы останутся удалёнными. Больше ничего не будет удалено.';

  @override
  String get autoSyncScheduledTitleDesktop =>
      'Запускать ежедневно, пока хранилище разблокировано';

  @override
  String get autoSyncScheduledSubtitleDesktop =>
      'Запускается в указанное время, пока хранилище разблокировано и приложение открыто. Иначе запуск пропускается.';

  @override
  String get autoSyncScheduledTimeSubtitleDesktop =>
      'Ваше компьютерное время. Бег начинается через минуту.';

  @override
  String get transferPickFolderAgain => 'Снова выберите папку';

  @override
  String transferFolderAccessLost(String name) {
    return 'Доступ к «$name» потерян. Выберите папку ещё раз, чтобы продолжить.';
  }

  @override
  String get transferFolderNotSame =>
      'Это не та папка, в которую были скопированы эти файлы.';

  @override
  String get autoSyncIncludeLabel => 'Синхронизировать только';

  @override
  String get autoSyncIncludeHelper =>
      'Оставьте пустой, чтобы синхронизировать все. Один шаблон на строку: *.pdf выбирает эти файлы в любом месте; Фотографии выбирают все в папках с этим именем; Проекты / 2024 выбирает этот путь из корня синхронизации. Список ниже все еще выигрывает.';

  @override
  String get autoSyncDeleteSourceAfterExportTitle =>
      'Удалить файлы хранилища после экспорта';

  @override
  String get autoSyncDeleteSourceAfterExportSubtitle =>
      'Только хранилище. Файл хранилища удаляется после того, как копия папки выполнена и ее SHA-256 совпадает. Копия папки не зашифрована.';

  @override
  String get autoSyncDeleteAfterExportWarningTitle =>
      'Удалить файлы из хранилища?';

  @override
  String get autoSyncDeleteAfterExportWarningMessage =>
      'Каждый файл, который это правило копирует из хранилища, будет удалён из него после проверки копии в папке по SHA-256. Копия в папке останется единственной, и VaultExplorer её не шифрует. Продолжайте, только если хотите удалить копии из хранилища.';

  @override
  String get autoSyncDeleteUnavailableWhileMoving =>
      'Не используется, когда исходные файлы удаляются после копирования.';

  @override
  String get transferImportPickAgain =>
      'Выберите файлы снова, чтобы импортировать остальное.';

  @override
  String get transferReasonInvalidName => 'Такое имя здесь недопустимо';

  @override
  String get transferArchiveRestart =>
      'Начинается снова с самого начала. Частичный архив может быть оставлен.';

  @override
  String get transferExtractRestart =>
      'Начинается снова с самого начала. Некоторые файлы уже могут быть извлечены.';

  @override
  String get transferArchiveRemovePartial => 'Удалить частичный архив';

  @override
  String get transferArchiveRemoveConfirm =>
      'Удалить этот архив? Он записывался, когда приложение остановилось, и может быть неполным.';

  @override
  String get dropImportCannotDropHere => 'Файлы нельзя сбрасывать здесь.';

  @override
  String get sectionMessages => 'Сообщения';

  @override
  String get toastModeLabel => 'Всплывающие сообщения';

  @override
  String get toastModeAll => 'Все';

  @override
  String get toastModeAllDesc => 'Подтверждения, предупреждения и ошибки';

  @override
  String get toastModeProblems => 'Только проблемы';

  @override
  String get toastModeProblemsDesc => 'Предупреждения и ошибки';

  @override
  String get toastModeOffDesc => 'Ничего, даже ошибки';

  @override
  String get mountLocationTitle => 'Точка монтирования';

  @override
  String get mountLocationAutomatic => 'Авто';

  @override
  String get mountLocationAutomaticWindows => 'Бесплатное письмо от Z: вниз';

  @override
  String get mountLocationAutomaticLinux =>
      'Папка в каталоге данных приложения';

  @override
  String get mountLocationDriveLetter => 'Буква диска';

  @override
  String get mountLocationDriveLetterHint =>
      'Первый сейф получает эту букву; следующие берут свободные буквы после нее.';

  @override
  String get mountLocationFolder => 'папка';

  @override
  String get mountLocationFolderHint =>
      'Каждое хранилище монтируется как собственная подпапка выбранной вами папки.';

  @override
  String get mountFolderTitle => 'Папка монтирования';

  @override
  String get desktopExposeVaultWindowsTitle => 'Экспозиция как диск или папка';

  @override
  String get desktopExposeVaultLinuxTitle => 'Показывать как папку';

  @override
  String get desktopExposeVaultSubtitle =>
      'Сделайте расшифрованные файлы доступными в системном файловом менеджере при разблокировке';

  @override
  String get desktopDefaultExposeTitle =>
      'Показывать хранилища после разблокировки';

  @override
  String get desktopDefaultExposeWindowsSubtitle =>
      'Автоматически монтировать хранилища в виде диска или папки, если не настроены на хранилище';

  @override
  String get desktopDefaultExposeLinuxSubtitle =>
      'Автоматически монтировать хранилища как папки, если не настроены на хранилище';

  @override
  String get mountLocationUseGlobalDefault => 'Общие настройки';

  @override
  String mountLocationInheritSummary(String effective) {
    return 'Как в настройках ($effective)';
  }

  @override
  String get mountLocationEffectiveAutoWindows => 'Авто (Z: вниз)';

  @override
  String get mountLocationEffectiveAutoLinux => 'Папка приложения по умолчанию';

  @override
  String get mountLocationChooseFolder => 'Выберите папку...';

  @override
  String get desktopMountActiveAtLabel => 'Смонтировано в';

  @override
  String desktopMountUnavailableBanner(String reason) {
    return 'Системное монтирование недоступно: $reason';
  }

  @override
  String get desktopExposeFolderMenu => 'Показывать в файловом менеджере';

  @override
  String get desktopExposedFolderSettingsMenu => 'Настройки монтирования ОС';

  @override
  String get mirrorCacheSettingsTitle => 'Кэш хранилища';

  @override
  String get mirrorCacheSettingsSubtitle => 'Временные копии внешних файлов';

  @override
  String get mirrorCacheExplain =>
      'Файлы из облака и других внешних папок копируются здесь во время использования. Карты SD и USB-накопители считываются напрямую.';

  @override
  String get mirrorCacheInUseTitle => 'Используется';

  @override
  String mirrorCacheInUseValue(String used, String limit) {
    return '$used из $limit';
  }

  @override
  String get mirrorCacheClearTitle => 'Очистить кэш';

  @override
  String get mirrorCacheClearSubtitle =>
      'Файлы возвращаются, когда это необходимо';

  @override
  String mirrorCacheClearedMessage(String size) {
    return 'Освобождено $size';
  }

  @override
  String get mirrorCacheClearFailedMessage => 'Не удалось очистить кэш';

  @override
  String get mirrorCacheLimitSection => 'Лимит размера';

  @override
  String get mirrorCacheLimitAuto => 'Авто';

  @override
  String get mirrorCacheLimitAutoSubtitle =>
      'Адаптация к свободному пространству';

  @override
  String get mirrorCacheLoadFailed => 'Информация о кэше недоступна';

  @override
  String get trayMenuNewWindow => 'Новое окно';

  @override
  String get sectionMusicPlayer => 'Аудиоплеер';

  @override
  String get useWaveformTimelineTitle => 'Шкала в виде звуковой волны';

  @override
  String get useAmbientBackgroundTitle => 'Фоновое свечение (обложка)';

  @override
  String get useAmbientBackgroundSubtitle =>
      'Окрашивать фон плеера в цвета обложки альбома.';

  @override
  String get exposureLockConflictTitle =>
      'Блокируется раньше, чем другие приложения смогут им воспользоваться';

  @override
  String get exposureLockConflictMessage =>
      'Хранилище с «Сразу» блокируется, как только вы покидаете приложение, а другие приложения видят открытое хранилище, только пока это приложение в фоне. «Только блокировка экрана» сохраняет доступ до выключения экрана.';

  @override
  String get exposureLockConflictUseScreenLockOnly =>
      'Только блокировка экрана';

  @override
  String get exposureLockConflictKeepImmediately => 'Оставить «Сразу»';

  @override
  String get exposureLockConflictHint =>
      'С «Сразу» хранилище блокируется, как только вы покидаете приложение, поэтому другие приложения не могут им пользоваться. «Только блокировка экрана» сохраняет доступ до выключения экрана.';

  @override
  String get immediateAutoLockOptionSubtitleDesktop =>
      'Блокируется при блокировке или сне компьютера, а также при возвращении в приложение';

  @override
  String get exposureLockConflictHintInherited =>
      'Это хранилище следует общей настройке «Сразу»: оно блокируется, как только вы покидаете приложение, и другие приложения не могут им пользоваться. «Только блокировка экрана» сохраняет доступ до выключения экрана.';

  @override
  String get sectionReset => 'Сбросить';

  @override
  String get eraseAppDataTitle => 'Удалить все данные приложения';

  @override
  String get eraseAppDataSubtitle =>
      'Удалить настройки, сохранённые пароли и список хранилищ с этого компьютера. Файлы хранилищ сохранятся.';

  @override
  String get eraseAppDataConfirmBody =>
      'Будут удалены настройки, блокировка приложения, сохранённые пароли и список хранилищ этой учётной записи. Файлы хранилищ не удаляются. Сначала закройте все другие запущенные копии VaultExplorer. По завершении приложение закроется. Отменить нельзя.';

  @override
  String get eraseAppDataConfirmAction => 'Стирать и закрывать';

  @override
  String get eraseAppDataLockFirst =>
      'Заблокируйте все хранилища перед удалением данных приложения.';

  @override
  String eraseAppDataFailed(String items) {
    return 'Часть данных не удалось стереть. Закройте VaultExplorer и удалите вручную:\n$items';
  }

  @override
  String get defaultFolderSetTitle => 'Сделать папкой назначения по умолчанию';

  @override
  String get defaultFolderSetSubtitle =>
      'В следующий раз эта папка будет выбрана автоматически. Вы все еще можете выбрать другой для любого одного пробега.';

  @override
  String get defaultFolderBadge => 'По умолчанию';

  @override
  String get chooseDifferentFolderButton => 'Выберите другую папку';

  @override
  String useDefaultFolderButton(String folder) {
    return 'Папка по умолчанию: $folder';
  }

  @override
  String get clearDefaultFolderButton => 'Сбросить умолчание';

  @override
  String get defaultFolderUnavailableMessage =>
      'Папка по умолчанию больше не доступна. Выберите папку еще раз.';

  @override
  String get defaultFolderSheetTitle => 'Папка назначения';

  @override
  String defaultFolderSheetUseButton(String folder) {
    return 'Сохранить в «$folder»';
  }

  @override
  String get qrImportDialogTitle => 'Импорт QR-кода';

  @override
  String get qrImportDialogHint =>
      'Выберите изображение QR-кода или вставьте скриншот с помощью Ctrl+V.';

  @override
  String get qrImportChoosePicture => 'Выберите картинку...';

  @override
  String get qrImportPasteFromClipboard => 'Вставить из буфера обмена';

  @override
  String get qrImportReading => 'Чтение изображения…';

  @override
  String get qrImportNoCodeFound =>
      'На этой фотографии не было найдено QR-кода. Попробуйте более острый или более крупный.';

  @override
  String get qrImportUnsupportedPicture =>
      'Такую картину невозможно прочитать. Используйте PNG, JPEG или WebP.';

  @override
  String get qrImportClipboardEmpty => 'Клипборд не держит картинку.';

  @override
  String get qrImportFailed => 'Эту картину невозможно было прочитать.';

  @override
  String get qrImportPictureTypes => 'Фотографии';

  @override
  String get authenticatorImportQrSubtitleDesktop =>
      'Из изображения или буфера обмена: один код или Google Authenticator передает QR-код';

  @override
  String get maskHideAfterTitle => 'Скрыть хранилище после ухода';

  @override
  String get maskHideAfterConfirmTitle =>
      'Держите хранилище открытым после отъезда?';

  @override
  String get maskHideAfterConfirmMessage =>
      'Всё это время любой с вашим разблокированным телефоном сможет открыть хранилище. Выключение экрана или удержание заголовка скроет его.';

  @override
  String get maskHideAfterConfirmButton => 'Не закрывать';

  @override
  String get maskHideAfterLockConflictTitle =>
      'Хранилища блокируются, когда вы выходите';

  @override
  String maskHideAfterLockConflictMessage(String time) {
    return 'Их вкладки закрываются сразу, как вы выходите из приложения, и видно только локальное хранилище. Блокировать хранилища через $time?';
  }

  @override
  String maskHideAfterLockConflictUse(String time) {
    return 'Блокировать через $time';
  }

  @override
  String get credentialsSectionHeader => 'Автозаполнение и ключи доступа';

  @override
  String get credentialsAutofillTitle => 'Автозаполнение';

  @override
  String get credentialsPasskeysTitle => 'Ключи доступа';

  @override
  String get credentialsPasskeysSubtitle => 'Задаётся в настройках Android';

  @override
  String get credentialsKeyboardTitle => 'Приватная клавиатура';

  @override
  String get credentialsStatusOn => 'Вкл.';

  @override
  String get credentialsStatusOff => 'Выкл.';

  @override
  String get credentialsVerifyTitle => 'Подтверждать перед заполнением';

  @override
  String get credentialsKeyboardLettersTitle => 'Буквы на приватной клавиатуре';

  @override
  String get credentialsKeyboardLettersSubtitle =>
      'Добавляет клавишу ABC для ручного ввода';

  @override
  String get credentialsOpenFailed => 'Не удалось открыть настройки';

  @override
  String get fieldPasskey => 'Ключ доступа';

  @override
  String get credentialsAutoLockHint =>
      'Автоблокировка «Сразу» закрывает хранилища раньше, чем они смогут заполнить поля.';

  @override
  String get authenticatorTabCodes => 'Коды';

  @override
  String get authenticatorTabItems => 'Все записи';

  @override
  String get itemsFilterAll => 'Все';

  @override
  String get itemsAllVaults => 'Все хранилища';

  @override
  String get itemsSortRecentlyModified => 'Недавно изменённые';

  @override
  String get itemsEmptyStateTitle => 'Записей пока нет';

  @override
  String get itemsEmptyStateMessage =>
      'Здесь появятся логины, заметки, карты и другие защищённые записи из разблокированных хранилищ.';

  @override
  String get secureItemsTitle => 'Защищённые записи';

  @override
  String get customFieldsSectionLabel => 'Свои поля';

  @override
  String get addCustomField => 'Добавить поле';

  @override
  String get customFieldNameLabel => 'Название поля';

  @override
  String get customFieldValueLabel => 'Значение';

  @override
  String get customFieldHideValue => 'Скрывать значение';

  @override
  String get customFieldNameRequired => 'Дайте название каждому своему полю.';

  @override
  String customFieldNameInUse(String name) {
    return 'Поле «$name» уже есть.';
  }

  @override
  String get qrResultAuthenticatorCode => 'Код аутентификатора';

  @override
  String get qrResultAuthenticatorExport => 'Экспорт аутентификатора';

  @override
  String get qrResultAgeFile => 'Файл age';

  @override
  String get qrResultLink => 'Ссылка';

  @override
  String get qrResultSms => 'SMS';

  @override
  String get qrResultWifi => 'Сеть Wi-Fi';

  @override
  String get qrResultContact => 'Контакт';

  @override
  String get qrResultText => 'Текст';

  @override
  String get qrActionCopyPassword => 'Копировать пароль';

  @override
  String get qrActionSaveFile => 'Сохранить файл';

  @override
  String get qrNeedsVault => 'Сначала разблокируйте хранилище';

  @override
  String get qrOpenFailed => 'Нечем открыть';

  @override
  String get qrSaveFailed => 'Не удалось сохранить';

  @override
  String qrImportAccountsTitle(int count) {
    return 'Найдено учётных записей: $count';
  }

  @override
  String qrImportAccountsMessage(String vault) {
    return 'Импортировать в «$vault»?';
  }

  @override
  String qrFileSaved(String name) {
    return '$name: сохранено';
  }

  @override
  String get decryptPromptTitle => 'Зашифрованный файл';

  @override
  String get decryptPromptViewOnly => 'Только просмотр';

  @override
  String get decryptPromptViewOnlyHint =>
      'Расшифровка в памяти. Файл не создаётся.';

  @override
  String get decryptPromptDecryptHere => 'Расшифровать здесь';

  @override
  String get decryptPromptDeleteEncrypted => 'Затем удалить зашифрованный файл';

  @override
  String get decryptPromptTooLarge =>
      'Слишком большой для просмотра без сохранения. Нажмите «Расшифровать здесь».';

  @override
  String get decryptPromptFailed => 'Не удалось расшифровать файл';

  @override
  String get decryptPromptDone => 'Файл расшифрован';

  @override
  String get otpQrWarning =>
      'Любой, кто его отсканирует, сможет создавать ваши коды.';

  @override
  String get otpQrShow => 'Показать';

  @override
  String get otpQrFailed => 'Не удалось создать QR-код';

  @override
  String get additionalWebsiteLabel => 'Дополнительный сайт';

  @override
  String get addWebsiteButton => 'Добавить сайт';

  @override
  String get passkeysSectionLabel => 'Ключи доступа';

  @override
  String get passkeyRemovalHint =>
      'Убранные ключи доступа удаляются при сохранении. Отменить нельзя.';

  @override
  String get attachmentsSectionLabel => 'Вложения';

  @override
  String get attachFileButton => 'Прикрепить файл';

  @override
  String attachmentsTooLarge(int limit) {
    return 'Запись вмещает до $limit МБ файлов.';
  }

  @override
  String attachmentReadFailed(String name) {
    return 'Не удалось прочитать $name.';
  }

  @override
  String get attachmentSaveCopy => 'Сохранить копию';

  @override
  String attachmentSaved(String name) {
    return '$name: сохранено';
  }

  @override
  String get attachmentSaveFailed => 'Не удалось сохранить файл.';

  @override
  String get attachmentCopyTitle => 'Сохранить незашифрованную копию?';

  @override
  String attachmentCopyMessage(String name) {
    return '$name будет сохранён вне хранилища без шифрования. Файл с таким же именем в этой папке будет заменён.';
  }

  @override
  String passwordInterchangeAttachmentsOmitted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count вложенного файла не включены: файлы поддерживает только экспорт KeePass (.kdbx).',
      many:
          '$count вложенных файлов не включены: файлы поддерживает только экспорт KeePass (.kdbx).',
      few:
          '$count вложенных файла не включены: файлы поддерживает только экспорт KeePass (.kdbx).',
      one:
          '$count вложенный файл не включён: файлы поддерживает только экспорт KeePass (.kdbx).',
    );
    return '$_temp0';
  }

  @override
  String passwordInterchangePasskeysUnusable(int count) {
    return 'Ключей доступа, с которыми Bitwarden не сможет войти (неподдерживаемый тип ключа): $count. Сохраните их и в своём хранилище.';
  }

  @override
  String get passwordInterchangeExportPasswordOptional =>
      'Необязательно. Оставьте поле пустым для экспорта без шифрования.';

  @override
  String passwordInterchangeCodesLeftOut(int count) {
    return 'Коды, которые это приложение не может принять, пропущены: $count.';
  }

  @override
  String get passwordInterchangeShowQrCodes => 'Показать QR-коды';

  @override
  String get passwordInterchangeQrInstructions =>
      'В Google Authenticator выберите «Перенос аккаунтов», затем «Импорт аккаунтов» и отсканируйте каждый код.';

  @override
  String get passwordInterchangeQrFailed =>
      'Не удалось отрисовать этот QR-код.';

  @override
  String get textEditorEditSource => 'Редактировать исходный код';

  @override
  String get keyboardShortcutsTitle => 'Сочетания клавиш';

  @override
  String get keyboardShortcutsSubtitle =>
      'Просмотр и переназначение сочетаний клавиш';

  @override
  String get keyboardShortcutsSearchHint => 'Поиск сочетаний или клавиш';

  @override
  String get keyboardShortcutsFilterAll => 'Все';

  @override
  String get keyboardShortcutsResetAll => 'Сбросить все';

  @override
  String get keyboardShortcutsResetAllTitle => 'Сбросить все сочетания клавиш?';

  @override
  String get keyboardShortcutsResetAllMessage =>
      'Все сочетания клавиш будут возвращены к значениям по умолчанию.';

  @override
  String get keyboardShortcutsResetOneTooltip =>
      'Сбросить к значению по умолчанию';

  @override
  String get keyboardShortcutsModifiedLabel => 'Изменено';

  @override
  String get keyboardShortcutsUnboundLabel => 'Не назначено';

  @override
  String get keyboardShortcutsFixedLabel => 'Фиксировано';

  @override
  String get keyboardShortcutsNoResults => 'Подходящие сочетания не найдены';

  @override
  String keyboardShortcutsConflictBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Обнаружено $count конфликта сочетаний клавиш. Переназначьте или очистите выделенные клавиши.',
      many:
          'Обнаружено $count конфликтов сочетаний клавиш. Переназначьте или очистите выделенные клавиши.',
      few:
          'Обнаружено $count конфликта сочетаний клавиш. Переназначьте или очистите выделенные клавиши.',
      one:
          'Обнаружен $count конфликт сочетаний клавиш. Переназначьте или очистите выделенную клавишу.',
    );
    return '$_temp0';
  }

  @override
  String keyboardShortcutsConflictTooltip(String other) {
    return 'Конфликт с «$other»';
  }

  @override
  String get keyboardShortcutsRebindPrompt => 'Нажмите сочетание клавиш';

  @override
  String get keyboardShortcutsRebindHint =>
      'Нажмите Esc для отмены или используйте кнопку ниже для очистки или сброса.';

  @override
  String keyboardShortcutsCurrentLabel(String keys) {
    return 'Текущее: $keys';
  }

  @override
  String keyboardShortcutsDefaultLabel(String keys) {
    return 'По умолчанию: $keys';
  }

  @override
  String get keyboardShortcutsClearButton => 'Очистить';

  @override
  String get keyboardShortcutsUseEscapeButton => 'Использовать Esc';

  @override
  String get keyboardShortcutsReplaceButton => 'Заменить';

  @override
  String keyboardShortcutsAlreadyUsedMessage(
    String keys,
    String action,
    String group,
  ) {
    return '$keys уже используется для «$action» ($group). Замена снимет назначение там.';
  }

  @override
  String keyboardShortcutsAlreadyUsedMultipleMessage(
    String keys,
    String others,
  ) {
    return '$keys уже используется для $others. Замена снимет назначение там.';
  }

  @override
  String get keyboardShortcutsGroupApp => 'Приложение и вкладки';

  @override
  String get keyboardShortcutsGroupFileBrowser => 'Файловый менеджер';

  @override
  String get keyboardShortcutsGroupMediaViewer => 'Медиапросмотрщик';

  @override
  String get keyboardShortcutsGroupTextEditor => 'Текстовый редактор';

  @override
  String get keyboardShortcutsGroupPdfViewer => 'Просмотр PDF';

  @override
  String get keyboardShortcutsGroupComicReader => 'Чтение комиксов и книг';

  @override
  String get keyboardShortcutsGroupImageEditor => 'Редактор изображений';

  @override
  String get keyboardShortcutsGroupAuthenticator => 'Аутентификатор';

  @override
  String get shortcutAppOpenSettings => 'Открыть настройки';

  @override
  String get shortcutAppShowShortcuts => 'Показать сочетания клавиш';

  @override
  String get shortcutAppNewWindow => 'Новое окно';

  @override
  String get shortcutTabNew => 'Новая вкладка';

  @override
  String get shortcutTabClose => 'Закрыть вкладку';

  @override
  String get shortcutTabNext => 'Следующая вкладка';

  @override
  String get shortcutTabPrevious => 'Предыдущая вкладка';

  @override
  String get shortcutTabJump => 'Перейти к вкладке 1–8 / последней';

  @override
  String get shortcutBrowserBack => 'Назад';

  @override
  String get shortcutBrowserForward => 'Вперёд';

  @override
  String get shortcutBrowserUp => 'На папку вверх';

  @override
  String get shortcutBrowserEditPath => 'Изменить путь';

  @override
  String get shortcutBrowserSearch => 'Поиск в папке';

  @override
  String get shortcutBrowserRefresh => 'Обновить';

  @override
  String get shortcutBrowserNewFolder => 'Новая папка';

  @override
  String get shortcutBrowserSelectAll => 'Выбрать все';

  @override
  String get shortcutBrowserCopy => 'Копировать';

  @override
  String get shortcutBrowserCut => 'Вырезать';

  @override
  String get shortcutBrowserPaste => 'Вставить';

  @override
  String get shortcutBrowserRename => 'Переименовать';

  @override
  String get shortcutBrowserDelete => 'Удалить';

  @override
  String get shortcutBrowserOpen => 'Открыть выбранный элемент';

  @override
  String get shortcutBrowserClearSelection => 'Снять выделение';

  @override
  String get shortcutBrowserJumpFirst => 'Перейти к первому элементу';

  @override
  String get shortcutBrowserJumpLast => 'Перейти к последнему элементу';

  @override
  String get shortcutBrowserArrows =>
      'Переместить выделение (удерживайте Shift для расширения)';

  @override
  String get shortcutBrowserTypeAhead => 'Перейти к элементу по имени';

  @override
  String get shortcutBrowserTypeAheadKey => 'Ввод букв';

  @override
  String get shortcutMediaPlayPause => 'Воспроизведение / пауза';

  @override
  String get shortcutMediaSeekBack => 'Назад на 5 с / предыдущее изображение';

  @override
  String get shortcutMediaSeekForward =>
      'Вперёд на 5 с / следующее изображение';

  @override
  String get shortcutMediaSeekHint =>
      'Удерживайте Shift для перемотки видео на 30 с';

  @override
  String get shortcutMediaSeekBack10 => 'Назад на 10 с';

  @override
  String get shortcutMediaSeekForward10 => 'Вперёд на 10 с';

  @override
  String get shortcutMediaVolumeUp => 'Громче';

  @override
  String get shortcutMediaVolumeDown => 'Тише';

  @override
  String get shortcutMediaMute => 'Выключить / включить звук';

  @override
  String get shortcutMediaSpeedDown => 'Медленнее';

  @override
  String get shortcutMediaSpeedUp => 'Быстрее';

  @override
  String get shortcutMediaJumpStart => 'В начало';

  @override
  String get shortcutMediaJumpEnd => 'В конец';

  @override
  String get shortcutMediaSubtitles => 'Субтитры';

  @override
  String get shortcutMediaAbLoop => 'Повтор A-B';

  @override
  String get shortcutMediaNext => 'Следующий файл';

  @override
  String get shortcutMediaPrevious => 'Предыдущий файл';

  @override
  String get shortcutMediaCopyImage => 'Копировать изображение в буфер обмена';

  @override
  String get shortcutMediaRotate => 'Повернуть на 90°';

  @override
  String get shortcutMediaFileInfo => 'Сведения о файле';

  @override
  String get shortcutMediaBookmark => 'Закладка';

  @override
  String get shortcutMediaThumbnails => 'Лента миниатюр';

  @override
  String get shortcutMediaOpenWith => 'Открыть в приложении';

  @override
  String get shortcutMediaRename => 'Переименовать';

  @override
  String get shortcutMediaDelete => 'Удалить';

  @override
  String get shortcutMediaToggleUi => 'Показать / скрыть элементы управления';

  @override
  String get shortcutMediaFullscreen => 'Полноэкранный режим';

  @override
  String get shortcutMediaClose => 'Закрыть ленту / просмотр';

  @override
  String get shortcutMediaJumpPercent => 'Перейти к 0%–90% видео';

  @override
  String get shortcutEditorSave => 'Сохранить';

  @override
  String get shortcutEditorFind => 'Найти';

  @override
  String get shortcutEditorFindNext => 'Найти далее (форматированный текст)';

  @override
  String get shortcutEditorFindPrevious =>
      'Найти ранее (форматированный текст)';

  @override
  String get shortcutEditorGoToLine => 'Перейти к строке';

  @override
  String get shortcutEditorUndo => 'Отменить';

  @override
  String get shortcutEditorRedo => 'Повторить';

  @override
  String get shortcutEditorSelectAll => 'Выбрать все';

  @override
  String get shortcutEditorToggleComment => 'Переключить комментарий';

  @override
  String get shortcutEditorWordWrap => 'Перенос строк';

  @override
  String get shortcutEditorMoveLineUp => 'Переместить строку вверх';

  @override
  String get shortcutEditorMoveLineDown => 'Переместить строку вниз';

  @override
  String get shortcutEditorIndent => 'Увеличить отступ';

  @override
  String get shortcutEditorOutdent => 'Уменьшить отступ';

  @override
  String get shortcutEditorCloseTab => 'Закрыть вкладку';

  @override
  String get shortcutEditorNextTab => 'Следующая вкладка';

  @override
  String get shortcutEditorPreviousTab => 'Предыдущая вкладка';

  @override
  String get shortcutPdfFind => 'Найти';

  @override
  String get shortcutPdfFindNext => 'Найти далее';

  @override
  String get shortcutPdfFindPrevious => 'Найти ранее';

  @override
  String get shortcutPdfPrint => 'Печать';

  @override
  String get shortcutPdfZoomIn => 'Увеличить';

  @override
  String get shortcutPdfZoomOut => 'Уменьшить';

  @override
  String get shortcutPdfFitZoom => 'По размеру окна';

  @override
  String get shortcutPdfCopy => 'Копировать выделенное';

  @override
  String get shortcutPdfSelectAll => 'Выбрать все';

  @override
  String get shortcutPdfPageNext => 'Следующий экран';

  @override
  String get shortcutPdfPagePrevious => 'Предыдущий экран';

  @override
  String get shortcutPdfFirstPage => 'Первая страница';

  @override
  String get shortcutPdfLastPage => 'Последняя страница';

  @override
  String get shortcutPdfScroll => 'Прокрутка по вертикали';

  @override
  String get shortcutPdfPanOrTurn => 'Сдвиг или перелистывание страницы';

  @override
  String get shortcutPdfClose => 'Закрыть поиск или просмотр';

  @override
  String get shortcutComicNextPage => 'Следующая страница';

  @override
  String get shortcutComicPreviousPage => 'Предыдущая страница';

  @override
  String get shortcutComicScrollDown => 'Прокрутить вниз';

  @override
  String get shortcutComicScrollUp => 'Прокрутить вверх';

  @override
  String get shortcutComicFirstPage => 'Первая страница';

  @override
  String get shortcutComicLastPage => 'Последняя страница';

  @override
  String get shortcutComicTurnDirection =>
      'Перелистнуть страницу (по направлению чтения)';

  @override
  String get shortcutComicClose => 'Закрыть читатель';

  @override
  String get shortcutImageEditorUndo => 'Отменить';

  @override
  String get shortcutImageEditorSave => 'Сохранить';

  @override
  String get shortcutImageEditorClose => 'Отменить инструмент или закрыть';

  @override
  String get shortcutAuthSearch => 'Фокус на поиске';

  @override
  String get shortcutAuthRefresh => 'Обновить';

  @override
  String get rootFolderFull =>
      'Корневая папка заполнена, хотя свободное место есть. Удалите из неё часть файлов или переместите их в подпапку и повторите попытку.';

  @override
  String get externalReadCompatTitle =>
      'Режим совместимости с внешними приложениями';

  @override
  String get externalReadCompatSubtitle =>
      'Устраняет чёрный экран и сбои воспроизведения во внешних приложениях на устройствах с проблемами потоковой передачи. Открывается медленнее: сначала полностью расшифровывает файл, требует свободного места в размере файла + 256 МБ и записывает отвязанную временную копию во внутреннее хранилище приложения (удаляется при блокировке хранилища).';

  @override
  String get externalReadCompatUpdateErrorMessage =>
      'Не удалось обновить режим совместимости с внешними приложениями';

  @override
  String get externalReadPrepareTitle => 'Подготовка файла…';

  @override
  String get externalReadPrepareStarting => 'Подготовка…';

  @override
  String externalReadPrepareProgress(String done, String total) {
    return '$done из $total';
  }

  @override
  String get externalReadPrepareCancelling => 'Отмена…';

  @override
  String get externalReadCacheTitle => 'Временные копии';

  @override
  String get externalReadCacheSubtitle =>
      'Очищает кэшированные копии, даже пока хранилища разблокированы. Внешние приложения, читающие такую копию, остановятся и должны будут открыть файл заново.';

  @override
  String get externalReadCacheClearButton => 'Очистить';

  @override
  String get externalReadCacheLoadFailed => 'Данные недоступны';

  @override
  String get textEditorDefaultEncodingLabel => 'Кодировка по умолчанию';

  @override
  String get textEditorDefaultEncodingDescription =>
      'Используется для файлов без BOM, не являющихся корректным UTF-8';

  @override
  String textEditorDefaultEncodingUnsupported(String encoding) {
    return 'Кодировка $encoding не поддерживается на этой платформе; используется UTF-8';
  }

  @override
  String get textEditorEncodingSearchHint => 'Поиск кодировок…';
}
