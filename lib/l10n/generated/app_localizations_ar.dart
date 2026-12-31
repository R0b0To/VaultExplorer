// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get usbAttachPromptTitle => 'إظهار مطالبة اتصال USB';

  @override
  String get usbAttachPromptSubtitle =>
      'إظهار مطالبة Android عند توصيل محرك USB. يبقى «تحميل محرك USB» متاحًا عند الإيقاف.';

  @override
  String get usbAttachPromptUpdateErrorMessage => 'تعذر تحديث إعداد اتصال USB.';

  @override
  String get cancel => 'إلغاء';

  @override
  String get close => 'إغلاق';

  @override
  String get search => 'بحث';

  @override
  String get goBack => 'رجوع';

  @override
  String xOfYCounter(int current, int total) {
    return '$current / $total';
  }

  @override
  String get pdfViewerGoToPageTitle => 'الانتقال إلى صفحة';

  @override
  String pdfViewerPageNumberHint(int pageCount) {
    return 'رقم الصفحة (1 - $pageCount)';
  }

  @override
  String get pdfViewerPageLabel => 'الصفحة';

  @override
  String get pdfViewerGoButton => 'انتقال';

  @override
  String get pdfViewerPrintTooltip => 'طباعة المستند';

  @override
  String get pdfViewerPrintFailed => 'تعذّرت الطباعة';

  @override
  String get pdfViewerLoadingDocument => 'جارٍ تحميل المستند…';

  @override
  String get pdfViewerCannotOpenTitle => 'تعذّر فتح ملف PDF';

  @override
  String get pdfViewerEditUnavailable => 'التعديل غير متاح لهذا المستند';

  @override
  String get paste => 'لصق';

  @override
  String get clear => 'مسح';

  @override
  String clipboardTooltipInteractive(String verb, int count) {
    return '$verb ($count) — اضغط للتفاصيل، اضغط مطولاً للصق';
  }

  @override
  String clipboardTooltipViewOnly(String verb, int count) {
    return '$verb ($count) — تفاصيل الحافظة';
  }

  @override
  String clipboardSourceLabel(String source) {
    return 'المصدر: $source';
  }

  @override
  String get clipboardDefaultSourceName => 'الخزنة';

  @override
  String clipboardHeaderCount(String verb, num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عنصر',
      many: '$count عنصرًا',
      few: '$count عناصر',
      two: 'عنصران',
      one: 'عنصر واحد',
      zero: 'لا عناصر',
    );
    return '$verb $_temp0';
  }

  @override
  String clipboardMoreItems(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count عنصر إضافي',
      many: '+$count عنصرًا إضافيًا',
      few: '+$count عناصر إضافية',
      two: '+عنصران إضافيان',
      one: '+عنصر واحد إضافي',
      zero: 'لا عناصر إضافية',
    );
    return '$_temp0';
  }

  @override
  String get advancedParametersTitle => 'المعاملات المتقدمة';

  @override
  String get encryptionAlgorithmLabel => 'خوارزمية التشفير';

  @override
  String get hashAlgorithmLabel => 'خوارزمية التجزئة';

  @override
  String get clipboardVerbCopying => 'جارٍ النسخ';

  @override
  String clipboardFromSourceSuffix(String source) {
    return ' من \"$source\"';
  }

  @override
  String get clipboardOpenContainerToPaste => 'افتح حاوية للصق';

  @override
  String get keyfilesOptionalLabel => 'ملفات المفاتيح (اختياري)';

  @override
  String get addFile => 'إضافة ملف';

  @override
  String get noKeyfilesAttached => 'لا توجد ملفات مفاتيح مرفقة';

  @override
  String multiOpLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عملية نقل',
      many: '$count عملية نقل',
      few: '$count عمليات نقل',
      two: 'عمليتا نقل',
      one: 'عملية نقل واحدة',
      zero: 'لا عمليات نقل',
    );
    return '$_temp0';
  }

  @override
  String get thumbnailSizeResolutionLabel => 'حجم الصورة المصغرة (الدقة)';

  @override
  String get jpegCompressionQualityLabel => 'جودة ضغط JPEG';

  @override
  String get done => 'تم';

  @override
  String get confirm => 'تأكيد';

  @override
  String get couldNotPickKeyfiles => 'تعذّر اختيار ملفات المفاتيح';

  @override
  String get filesystemLabelEncryptedVault => 'هذه الخزنة المشفّرة';

  @override
  String get filesystemLabelThisContainer => 'هذه الحاوية';

  @override
  String get nounFile => 'ملف';

  @override
  String get nounFolder => 'مجلد';

  @override
  String get nounFileCapitalized => 'ملف';

  @override
  String get nounFolderCapitalized => 'مجلد';

  @override
  String get unitBytes => 'بايت';

  @override
  String get unitCharacters => 'حرفًا';

  @override
  String get validationEmptyName => 'لا يمكن أن يكون الاسم فارغًا.';

  @override
  String validationReservedNavName(String name, String noun) {
    return '\"$name\" اسم محجوز ولا يمكن استخدامه كاسم $noun.';
  }

  @override
  String validationIllegalChar(String char, int position, String fsLabel) {
    return 'الحرف \"$char\" في الموضع $position غير مسموح به على $fsLabel.';
  }

  @override
  String validationControlChar(int position, String code, String fsLabel) {
    return 'الموضع $position: محرف تحكم (الرمز $code) غير مسموح به على $fsLabel.';
  }

  @override
  String validationReservedDeviceName(String name, String fsLabel) {
    return '\"$name\" اسم جهاز محجوز على $fsLabel (CON وPRN وAUX وNUL وCOM0–9 وLPT0–9)، مع امتداد أو بدونه.';
  }

  @override
  String validationTrailingSpace(String noun, String fsLabel) {
    return 'لا يمكن أن ينتهي اسم $noun بمسافة على $fsLabel';
  }

  @override
  String validationTrailingDot(String noun, String fsLabel) {
    return 'لا يمكن أن ينتهي اسم $noun بنقطة \".\" على $fsLabel';
  }

  @override
  String validationNameTooLong(
    int length,
    String unit,
    String fsLabel,
    int maxLength,
    String noun,
  ) {
    return 'طول هذا الاسم $length $unit؛ يسمح $fsLabel بحد أقصى $maxLength $unit لاسم $noun.';
  }

  @override
  String validationPathTooLong(int length, String fsLabel, int maxLength) {
    return 'طول المسار الكامل $length حرفًا؛ يسمح $fsLabel بحد أقصى $maxLength.';
  }

  @override
  String conflictSameType(String noun, String name) {
    return 'يوجد بالفعل $noun بالاسم \"$name\" هنا.';
  }

  @override
  String conflictCrossType(
    String existingNoun,
    String name,
    String candidateNoun,
  ) {
    return 'يوجد بالفعل $existingNoun بالاسم \"$name\" هنا — ولا يمكنه مشاركة الاسم مع $candidateNoun.';
  }

  @override
  String get readOnlyContainerWarning => 'تم تحميل هذه الحاوية للقراءة فقط.';

  @override
  String get protectHiddenVolumeToggleTitle => 'حماية الوحدة المخفية';

  @override
  String get protectHiddenVolumeToggleSubtitle =>
      'منع التلف الناتج عن الكتابة على الوحدة الخارجية';

  @override
  String deleteItemsTitle(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'حذف $count عنصر؟',
      many: 'حذف $count عنصرًا؟',
      few: 'حذف $count عناصر؟',
      two: 'حذف عنصرين؟',
      one: 'حذف عنصر واحد؟',
      zero: 'حذف لا عناصر؟',
    );
    return '$_temp0';
  }

  @override
  String get deleteFoldersWarning =>
      'ستُحذف هذه العناصر وكل محتويات المجلدات نهائيًا.';

  @override
  String get deleteFilesWarning =>
      'ستُحذف هذه العناصر نهائيًا من وحدة التخزين.';

  @override
  String get delete => 'حذف';

  @override
  String get remove => 'إزالة';

  @override
  String get create => 'إنشاء';

  @override
  String get rename => 'إعادة تسمية';

  @override
  String renameMultipleTitle(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'إعادة تسمية $count عنصر',
      many: 'إعادة تسمية $count عنصرًا',
      few: 'إعادة تسمية $count عناصر',
      two: 'إعادة تسمية عنصرين',
      one: 'إعادة تسمية عنصر واحد',
      zero: 'إعادة تسمية لا عناصر',
    );
    return '$_temp0';
  }

  @override
  String get newFolderTitle => 'مجلد جديد';

  @override
  String get newTextFileTitle => 'ملف نصي جديد';

  @override
  String get folderNameHint => 'اسم المجلد';

  @override
  String get filenameHint => 'اسم_الملف.txt';

  @override
  String get newNameHint => 'اسم جديد';

  @override
  String get baseNameHint => 'الاسم الأساسي';

  @override
  String couldntCreateItem(String name) {
    return 'تعذّر إنشاء \"$name\" — تحقق من أن الحاوية لا تزال مثبَّتة';
  }

  @override
  String couldntCreateItemWriteFailed(String name) {
    return 'Couldn\'t create \"$name\" — writing to the container failed';
  }

  @override
  String couldntRenameSingle(String name) {
    return 'تعذّر إعادة تسمية \"$name\" — قد يوجد بالفعل عنصر بهذا الاسم';
  }

  @override
  String couldntRenameMultiWithReason(num count, String reason) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تعذّرت إعادة تسمية $count عنصر: $reason',
      many: 'تعذّرت إعادة تسمية $count عنصرًا: $reason',
      few: 'تعذّرت إعادة تسمية $count عناصر: $reason',
      two: 'تعذّرت إعادة تسمية عنصرين: $reason',
      one: 'تعذّرت إعادة تسمية عنصر واحد: $reason',
      zero: 'تعذّرت إعادة تسمية لا عناصر: $reason',
    );
    return '$_temp0';
  }

  @override
  String couldntRenameMultiNoReason(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تعذّرت إعادة تسمية $count عنصر',
      many: 'تعذّرت إعادة تسمية $count عنصرًا',
      few: 'تعذّرت إعادة تسمية $count عناصر',
      two: 'تعذّرت إعادة تسمية عنصرين',
      one: 'تعذّرت إعادة تسمية عنصر واحد',
      zero: 'تعذّرت إعادة تسمية لا عناصر',
    );
    return '$_temp0';
  }

  @override
  String get hiddenVolumeErrorInvalidSize =>
      'أدخل حجمًا مخفيًا صالحًا أكبر من 0';

  @override
  String get hiddenVolumeErrorTooLargeVsOuter =>
      'يجب أن يكون حجم الوحدة المخفية أصغر من حجم الوحدة الخارجية';

  @override
  String get hiddenVolumeErrorTooLargeForContainer =>
      'حجم الوحدة المخفية كبير جدًا بالنسبة لحجم هذه الحاوية';

  @override
  String get hiddenVolumeErrorCredentialsRequired =>
      'تحتاج الوحدة المخفية إلى كلمة مرور أو ملف مفتاح خاص بها.';

  @override
  String get hiddenVolumeErrorCredentialsMustDiffer =>
      'يجب ألا تتطابق بيانات اعتماد الوحدة المخفية (كلمة المرور وPIM وملفات المفاتيح) مع بيانات الوحدة الخارجية.';

  @override
  String get vaultItemTypePassword => 'كلمة مرور';

  @override
  String get vaultItemTypePaymentCard => 'بطاقة دفع';

  @override
  String get vaultItemTypeIdentity => 'هوية';

  @override
  String get vaultItemTypeSecureNote => 'ملاحظة آمنة';

  @override
  String get vaultItemTypeBankAccount => 'حساب مصرفي';

  @override
  String get vaultItemTypeSoftwareLicense => 'ترخيص برمجي';

  @override
  String get fieldUsernameEmail => 'اسم المستخدم / البريد الإلكتروني';

  @override
  String get fieldPassword => 'كلمة المرور';

  @override
  String get fieldWebsiteUrl => 'رابط الموقع';

  @override
  String get fieldTotpSecret => 'سر TOTP (التحقق بخطوتين)';

  @override
  String get fieldNotes => 'ملاحظات';

  @override
  String get fieldCardholderName => 'اسم حامل البطاقة';

  @override
  String get fieldCardNumber => 'رقم البطاقة';

  @override
  String get fieldExpiryMMYY => 'تاريخ الانتهاء (شهر/سنة)';

  @override
  String get fieldCvvCvc => 'CVV / CVC';

  @override
  String get fieldPin => 'PIN';

  @override
  String get fieldIssuingBank => 'البنك المُصدر';

  @override
  String get fieldFullName => 'الاسم الكامل';

  @override
  String get fieldDateOfBirth => 'تاريخ الميلاد';

  @override
  String get fieldNationality => 'الجنسية';

  @override
  String get fieldPassportNumber => 'رقم جواز السفر';

  @override
  String get fieldPassportExpiry => 'تاريخ انتهاء جواز السفر';

  @override
  String get fieldNationalIdSsn => 'الهوية الوطنية / الرقم القومي';

  @override
  String get fieldDriversLicense => 'رخصة القيادة';

  @override
  String get fieldAddress => 'العنوان';

  @override
  String get fieldPhone => 'الهاتف';

  @override
  String get fieldEmail => 'البريد الإلكتروني';

  @override
  String get fieldNote => 'ملاحظة';

  @override
  String get fieldBankName => 'اسم البنك';

  @override
  String get fieldAccountHolder => 'صاحب الحساب';

  @override
  String get fieldAccountNumber => 'رقم الحساب';

  @override
  String get fieldRoutingSortCode => 'رمز التوجيه المصرفي / رمز الفرع';

  @override
  String get fieldIban => 'IBAN';

  @override
  String get fieldSwiftBic => 'SWIFT / BIC';

  @override
  String get fieldAccountType => 'نوع الحساب';

  @override
  String get fieldProductName => 'اسم المنتج';

  @override
  String get fieldLicenseKey => 'مفتاح الترخيص';

  @override
  String get fieldRegisteredTo => 'مسجَّل باسم';

  @override
  String get fieldPurchaseDate => 'تاريخ الشراء';

  @override
  String get fieldExpiryRenewalDate => 'تاريخ الانتهاء / التجديد';

  @override
  String get fieldDownloadUrl => 'رابط التنزيل';

  @override
  String get fieldRegistrationEmail => 'بريد التسجيل الإلكتروني';

  @override
  String get titleRequired => 'العنوان مطلوب';

  @override
  String newTypeTitle(String typeLabel) {
    return '$typeLabel جديد';
  }

  @override
  String editItemTitle(String title) {
    return 'تعديل $title';
  }

  @override
  String get save => 'حفظ';

  @override
  String typeNameHint(String typeLabel) {
    return 'اسم $typeLabel';
  }

  @override
  String get titleSectionLabel => 'العنوان';

  @override
  String get fieldsSectionLabel => 'الحقول';

  @override
  String get encryptedStorageHint =>
      'يتم تخزين جميع الحقول بشكل مشفّر داخل الحاوية.';

  @override
  String copiedSuffix(String fieldLabel) {
    return 'تم نسخ $fieldLabel';
  }

  @override
  String get copy => 'نسخ';

  @override
  String get failedToSaveCheckMounted =>
      'فشل الحفظ — تحقق من أن الحاوية لا تزال مثبَّتة';

  @override
  String get discardChangesTitle => 'تجاهل التغييرات؟';

  @override
  String get discardChangesMessage => 'ستفقد تغييراتك غير المحفوظة.';

  @override
  String get discard => 'تجاهل';

  @override
  String get keepEditing => 'متابعة التعديل';

  @override
  String get deleteItemTitle => 'حذف العنصر؟';

  @override
  String deleteItemMessage(String title) {
    return 'سيتم حذف \"$title\" نهائيًا من الخزنة.';
  }

  @override
  String get removeFromBookmarks => 'إزالة من المفضلة';

  @override
  String get edit => 'تعديل';

  @override
  String labelCopiedToClipboard(String label) {
    return 'تم نسخ $label إلى الحافظة';
  }

  @override
  String get noFieldsFilledIn =>
      'لا توجد حقول معبأة.\nاضغط على تعديل لإضافة التفاصيل.';

  @override
  String get sectionLabelDetails => 'التفاصيل';

  @override
  String get sectionLabelInfo => 'معلومات';

  @override
  String get metaLabelType => 'النوع';

  @override
  String get metaLabelCreated => 'تاريخ الإنشاء';

  @override
  String get metaLabelModified => 'تاريخ التعديل';

  @override
  String copyFieldTooltip(String fieldLabel) {
    return 'نسخ $fieldLabel';
  }

  @override
  String get readOnlyCantAddItemsTooltip => 'للقراءة فقط — لا يمكن إضافة عناصر';

  @override
  String get extractArchive => 'استخراج الأرشيف';

  @override
  String get verbArchive => 'أرشفة';

  @override
  String get verbArchived => 'تمت الأرشفة';

  @override
  String get verbExtracted => 'تم الاستخراج';

  @override
  String get verbArchiving => 'جارٍ الأرشفة';

  @override
  String get verbExtracting => 'جارٍ الاستخراج';

  @override
  String get fileOpExtractingArchive => 'جارٍ استخراج الأرشيف…';

  @override
  String fileOpExtractingArchiveName(String name) {
    return 'جارٍ استخراج $name…';
  }

  @override
  String fileOpArchivingBytes(String bytes) {
    return 'جارٍ الأرشفة… ($bytes)';
  }

  @override
  String get newItemTooltip => 'عنصر جديد';

  @override
  String get camera => 'الكاميرا';

  @override
  String get importFiles => 'استيراد ملفات';

  @override
  String get importFolder => 'استيراد مجلد';

  @override
  String get secureItem => 'عنصر آمن';

  @override
  String get appNameVaultExplorer => 'Vault Explorer';

  @override
  String get appNameZipExplorer => 'Archive Explorer';

  @override
  String get archiveExplorerPermissionTitle => 'يلزم الوصول إلى وحدة التخزين';

  @override
  String get archiveExplorerGrantAccess => 'منح الوصول';

  @override
  String get fileAssocInAppTextEditor => 'محرر النصوص المدمج';

  @override
  String get fileAssocInAppMediaViewer => 'عارض الوسائط المدمج';

  @override
  String fileAssocAppPrefix(String name) {
    return 'التطبيق: $name';
  }

  @override
  String get fileAssocExternalApp => 'تطبيق خارجي';

  @override
  String get appSettingsTitle => 'إعدادات التطبيق';

  @override
  String get sectionSecurityPrivacy => 'الأمان والخصوصية';

  @override
  String get sectionAppearanceInterface => 'المظهر والواجهة';

  @override
  String get sectionVaultFileHandling => 'الخزنة ومعالجة الملفات';

  @override
  String get masterPasswordTitle => 'كلمة المرور الرئيسية';

  @override
  String get masterPasswordActiveSubtitle =>
      'مفعّلة — اضغط على المفتاح لإزالتها';

  @override
  String get newPasswordLabel => 'كلمة مرور جديدة';

  @override
  String get masterPasswordFieldLabel => 'كلمة المرور الرئيسية';

  @override
  String get confirmPasswordLabel => 'تأكيد كلمة المرور';

  @override
  String get setPassword => 'تعيين كلمة المرور';

  @override
  String get biometricUnlockTitle => 'فتح القفل بالبصمة الحيوية';

  @override
  String get autoLockContainersTitle => 'القفل التلقائي للحاويات';

  @override
  String get autoLockContainersSubtitle =>
      'قفل الخزنات المفتوحة تلقائيًا بعد فترة من عدم النشاط';

  @override
  String get autoLockTimeoutLabel => 'مهلة القفل التلقائي';

  @override
  String get immediately => 'فورًا';

  @override
  String nMinutes(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دقيقة',
      many: '$count دقيقة',
      few: '$count دقائق',
      two: 'دقيقتان',
      one: 'دقيقة واحدة',
      zero: '0 دقيقة',
    );
    return '$_temp0';
  }

  @override
  String nHours(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ساعة',
      many: '$count ساعة',
      few: '$count ساعات',
      two: 'ساعتان',
      one: 'ساعة واحدة',
      zero: '0 ساعة',
    );
    return '$_temp0';
  }

  @override
  String get customDurationOption => 'مخصص…';

  @override
  String get customDurationDialogTitle => 'مدة مخصصة';

  @override
  String get sessionOnlyVaultsTitle => 'عدم حفظ قائمة الخزنات';

  @override
  String get sessionOnlyVaultsSubtitle =>
      'الاحتفاظ بالخزنات التي تضيفها أو تفتحها حتى إغلاق التطبيق فقط؛ لا يُكتب أي شيء يعرّف بها على القرص';

  @override
  String get closeToTrayTitle => 'الإغلاق إلى منطقة الإشعارات';

  @override
  String get closeToTraySubtitle =>
      'إغلاق النافذة يخفي التطبيق في منطقة الإشعارات بدلاً من إنهائه. استخدم قائمة الأيقونة للخروج.';

  @override
  String get trayMenuShow => 'إظهار VaultExplorer';

  @override
  String get trayMenuQuit => 'خروج';

  @override
  String get blockScreenshotsTitle => 'حظر لقطات الشاشة';

  @override
  String get blockScreenshotsSubtitle =>
      'منع لقطات الشاشة وإخفاء معاينة التطبيقات الأخيرة';

  @override
  String get blockScreenshotsSubtitleDesktop =>
      'منع لقطات الشاشة وتسجيلات الشاشة';

  @override
  String get scramblePinPadTitle => 'خلط لوحة أرقام PIN';

  @override
  String get scramblePinPadSubtitle =>
      'ترتيب الأرقام عشوائيًا عند إدخال رمز PIN لفتح القفل';

  @override
  String get hidePatternTraceTitle => 'إخفاء مسار النمط';

  @override
  String get hidePatternTraceSubtitle =>
      'عدم إظهار الخطوط أو النقاط أثناء رسم نمط فتح القفل';

  @override
  String get keepVaultsRunningInBackgroundTitle =>
      'إبقاء الخزنات نشطة في الخلفية';

  @override
  String get keepVaultsRunningInBackgroundSubtitle =>
      'تبقى المفاتيح في الذاكرة حتى القفل.';

  @override
  String get lightModeTitle => 'الوضع الخفيف (تحرير الذاكرة في الخلفية)';

  @override
  String get lightModeSubtitle =>
      'يحرر الذاكرة بإغلاق واجهة التطبيق بعد بقائه في الخلفية للمدة المحددة. تستغرق إعادة الفتح لحظة وتُفقد التعديلات غير المحفوظة.';

  @override
  String get lightModeDelayLabel => 'إغلاق الواجهة بعد';

  @override
  String get lightModeStatusReady =>
      'جاهز: ستُغلق الواجهة بعد المدة المحددة في الخلفية.';

  @override
  String get lightModeStatusScreenLock =>
      'غير نشط: توجد خزنة مفتوحة تُقفل نفسها بعد فترة من عدم النشاط، وهذا يتطلب الواجهة. اضبط الإغلاق التلقائي لها على «أبدًا» أو «قفل الشاشة فقط»، أو اضبط القفل التلقائي العام على «قفل الشاشة فقط» أو «فورًا».';

  @override
  String get lightModeStatusKeepRunning =>
      'غير نشط: فعّل «إبقاء الخزنات نشطة في الخلفية» (أو شارك خزنة مع تطبيقات أخرى) لتبقى الخزنات المفتوحة متاحة.';

  @override
  String get lightModeStatusUsb => 'غير نشط: توجد خزنة USB مفتوحة.';

  @override
  String get lightModeStatusBusy =>
      'غير نشط حاليًا: هناك عملية ملفات أو تشغيل وسائط أو تسجيل قيد التنفيذ.';

  @override
  String get memoryProfileTitle => 'استخدام الذاكرة';

  @override
  String get memoryProfileSubtitle =>
      'تحرر الإعدادات الأقل الذاكرة لكنها تعيد تحميل الصور بشكل أكثر. يختار الوضع التلقائي مستوى مناسبًا لجهازك.';

  @override
  String get memoryProfileAuto => 'تلقائي';

  @override
  String get memoryProfileLow => 'منخفض';

  @override
  String get memoryProfileBalanced => 'متوازن';

  @override
  String get memoryProfileHigh => 'مرتفع';

  @override
  String get notificationPermissionDeniedMessage =>
      'تم رفض إذن الإشعارات. ستبقى الخزنات مفتوحة، لكن لن يظهر إشعار.';

  @override
  String get discreteModeTitle => 'وضع التمويه';

  @override
  String get discreteModeActiveSubtitle =>
      'مفعّل — يظهر التطبيق حاليًا باسم \"Archive Explorer\"';

  @override
  String get discreteModeInactiveSubtitle =>
      'تمويه هذا التطبيق كمتصفح أرشيف zip على الشاشة الرئيسية';

  @override
  String get enableDiscreteModeTitle => 'تفعيل وضع التمويه؟';

  @override
  String get disableDiscreteModeTitle => 'تعطيل وضع التمويه؟';

  @override
  String get enableDiscreteModeMessage =>
      'سيتغير رمز التطبيق واسمه إلى \"Archive Explorer\"، وهو متصفح ومستخرج لملفات zip.\n\nلفتح خزنتك، اضغط مطولًا على العنوان لمدة ثانيتين.';

  @override
  String get disableDiscreteModeMessage =>
      'سيعود الرمز والاسم إلى \"Vault Explorer\".';

  @override
  String get enable => 'تفعيل';

  @override
  String get disable => 'تعطيل';

  @override
  String get discreteModeEnabledSnack =>
      'تم تفعيل وضع التمويه. سيُغلق التطبيق — أعد فتحه من الرمز الجديد.';

  @override
  String get discreteModeDisabledSnack =>
      'تم إيقاف وضع التمويه. سيُغلق التطبيق — أعد فتحه من الرمز الجديد.';

  @override
  String get failedToChangeDiscreteMode => 'فشل تغيير وضع التمويه';

  @override
  String get cacheDerivedKeysTitle => 'تخزين المفاتيح المشتقة مؤقتًا افتراضيًا';

  @override
  String get cacheDerivedKeysSubtitle =>
      'تخزين مادة المفتاح المشتق في Keystore لتسريع عمليات فتح القفل';

  @override
  String get appThemeLabel => 'سمة التطبيق';

  @override
  String get systemDefault => 'افتراضي النظام';

  @override
  String get lightTheme => 'السمة الفاتحة';

  @override
  String get darkTheme => 'السمة الداكنة';

  @override
  String get useMaterialYouTitle => 'استخدام Material You';

  @override
  String get useMaterialYouSubtitle =>
      'مطابقة ألوان التطبيق مع خلفيتك (Android 12 فأعلى)';

  @override
  String get sortContainersByLabel => 'ترتيب الحاويات حسب';

  @override
  String get autoOpenOnUnlockTitle => 'الفتح التلقائي عند فتح القفل';

  @override
  String get autoOpenOnUnlockActiveSubtitle =>
      'الفتح تلقائيًا بعد فتح قفل الخزنة';

  @override
  String get autoOpenOnUnlockInactiveSubtitle =>
      'فتح قفل الخزنة فقط والبقاء في لوحة التحكم';

  @override
  String get enableJsHtmlTitle => 'تفعيل JavaScript في عارض HTML';

  @override
  String get jsEnabledSubtitle => 'تم تفعيل JavaScript لملفات HTML المحلية';

  @override
  String get jsDisabledSubtitle => 'تم تعطيل JavaScript لملفات HTML المحلية';

  @override
  String get fastStorageAccessTitle => 'الوصول السريع لوحدة التخزين';

  @override
  String get fastStorageAccessGrantedSubtitle =>
      'تم منح الوصول إلى جميع الملفات (أقصى سرعة)';

  @override
  String get fastStorageAccessNotGrantedSubtitle =>
      'امنح إذن الوصول إلى جميع الملفات في إعدادات النظام للحصول على أفضل سرعة';

  @override
  String get showStorageLocationsTitle =>
      'إظهار مواقع التخزين في الشريط الجانبي';

  @override
  String get showStorageLocationsSubtitle =>
      'عرض التخزين المحلي والمواقع المضافة. يتطلب التخزين المحلي الوصول إلى جميع الملفات.';

  @override
  String get localStorageCardTitle => 'التخزين المحلي';

  @override
  String get enableFastStorageAccessTitle =>
      'تفعيل الوصول السريع لوحدة التخزين';

  @override
  String get enableFastStorageAccessMessage =>
      'يتيح \"الوصول إلى جميع الملفات\" عمليات ملفات مباشرة ويسرّع خزنات المجلدات.';

  @override
  String get disableStorageAccessTitle => 'تعطيل الوصول إلى وحدة التخزين';

  @override
  String get disableStorageAccessMessage =>
      'يتطلب Android إيقاف \"الوصول إلى جميع الملفات\" من إعدادات النظام. فتح الإعدادات؟';

  @override
  String get enableStoragePermissionLegacyTitle =>
      'السماح بالوصول إلى وحدة التخزين';

  @override
  String get enableStoragePermissionLegacyMessage =>
      'يتيح إذن التخزين عمليات ملفات مباشرة ويسرّع خزنات المجلدات. سيطلب Android تأكيدك.';

  @override
  String get disableStoragePermissionLegacyMessage =>
      'يتطلب Android إيقاف إذن التخزين من إعدادات النظام. فتح الإعدادات؟';

  @override
  String get openSettings => 'فتح الإعدادات';

  @override
  String get useThisPasswordButton => 'استخدام كلمة المرور هذه';

  @override
  String get quickPasswordGeneratorSheetTitle => 'مولّد كلمات المرور';

  @override
  String get androidFileProviderTitle => 'مزوّد ملفات Android';

  @override
  String get androidFileProviderSubtitle =>
      'عرض الحاويات الجديدة في منتقي ملفات Android افتراضيًا';

  @override
  String get thumbnailCachingDefaultLabel =>
      'تخزين الصور المصغّرة مؤقتًا (افتراضي)';

  @override
  String get thumbnailQualityDefaultLabel => 'جودة الصور المصغّرة (افتراضي)';

  @override
  String get fileAssociationsHeader => 'ارتباطات الملفات';

  @override
  String get noFileAssociationsYet => 'لا توجد ارتباطات ملفات محفوظة.';

  @override
  String get defaultActionsHeader =>
      'الإجراءات الافتراضية عند فتح ملفات غير قياسية:';

  @override
  String get removeAssociationTooltip => 'إزالة الارتباط';

  @override
  String get sectionBackupRestore => 'النسخ الاحتياطي';

  @override
  String get exportSettingsTitle => 'تصدير الإعدادات';

  @override
  String get exportSettingsSubtitle =>
      'حفظ إعدادات التطبيق ومدير الملفات ومشغل الوسائط ومحرر النصوص في ملف. السمات اختيارية.';

  @override
  String get importSettingsTitle => 'استيراد الإعدادات';

  @override
  String get importSettingsSubtitle =>
      'استعادة إعدادات التطبيق ومدير الملفات ومشغل الوسائط ومحرر النصوص من ملف';

  @override
  String get importSettingsConfirmTitle => 'استيراد الإعدادات؟';

  @override
  String get importSettingsConfirmMessage =>
      'سيستبدل إعدادات التطبيق الحالية. تبقى السمات والتخطيط كما هي. لا يمكن التراجع.';

  @override
  String get exportSettingsOnlyTitle => 'الإعدادات فقط';

  @override
  String get exportSettingsOnlySubtitle =>
      'إعدادات التطبيق ومدير الملفات ومشغل الوسائط ومحرر النصوص';

  @override
  String get exportSettingsWithSkinsTitle => 'الإعدادات والمظاهر';

  @override
  String get exportSettingsWithSkinsSubtitle =>
      'يحفظ أيضًا مظاهر التطبيق المخصصة الخاصة بك';

  @override
  String get importSettingsConfirmFullMessage =>
      'سيستبدل إعدادات التطبيق ومدير الملفات ومشغل الوسائط ومحرر النصوص، بما فيها التخطيط. تبقى السمات كما هي. لا يمكن التراجع.';

  @override
  String get importSettingsConfirmFullSkinsMessage =>
      'سيستبدل إعدادات التطبيق ومدير الملفات ومشغل الوسائط ومحرر النصوص، بما فيها التخطيط، ويضيف سمات هذا الملف. تُستبدل السمات الموجودة لديك. لا يمكن التراجع.';

  @override
  String get exportSettingsSuccessMessage => 'تم تصدير الإعدادات';

  @override
  String get importSettingsSuccessMessage => 'تم استيراد الإعدادات';

  @override
  String get exportSettingsErrorMessage => 'تعذّر تصدير الإعدادات';

  @override
  String get importSettingsInvalidFileMessage =>
      'هذا الملف ليس ملف تصدير إعدادات صالحًا';

  @override
  String get sectionDebug => 'تصحيح الأخطاء';

  @override
  String get debugLoggingTitle => 'تسجيل تصحيح الأخطاء';

  @override
  String get debugLoggingSubtitle => 'تسجيل سجلات تشخيص مفصّلة لعمليات الحاوية';

  @override
  String get logcatTitle => 'Logcat';

  @override
  String get logcatSubtitle => 'عرض سجلات الجهاز وحفظها';

  @override
  String logcatSavedMessage(String path) {
    return 'تم حفظ السجل في $path';
  }

  @override
  String get logcatSaveErrorMessage => 'فشل حفظ السجل';

  @override
  String get logcatCopiedMessage => 'تم نسخ السجل إلى الحافظة';

  @override
  String get logcatUnavailableMessage => 'Logcat غير متاح على هذا الجهاز';

  @override
  String get logcatEmptyMessage => 'بانتظار أسطر السجل…';

  @override
  String get logcatClearTooltip => 'مسح السجل';

  @override
  String get logcatSaveTooltip => 'حفظ السجل';

  @override
  String get logcatFilterAppOnly => 'التطبيق فقط';

  @override
  String get logcatFilterAll => 'جميع السجلات';

  @override
  String get logcatSearchHint => 'البحث في السجلات…';

  @override
  String get logcatClearedMessage => 'تم مسح السجلات';

  @override
  String get logcatCopyTooltip => 'نسخ السجل';

  @override
  String get retryButton => 'إعادة المحاولة';

  @override
  String get aboutAppTitle => 'حول VaultExplorer';

  @override
  String get failedToSaveSettings => 'فشل حفظ الإعدادات';

  @override
  String get masterPasswordSetSnack => 'تم تعيين كلمة المرور الرئيسية';

  @override
  String get passwordCannotBeEmpty => 'لا يمكن أن تكون كلمة المرور فارغة';

  @override
  String get atLeast4CharsRequired => 'يلزم 4 أحرف على الأقل';

  @override
  String get passwordsDoNotMatch => 'كلمتا المرور غير متطابقتين';

  @override
  String get failedToHashPassword =>
      'فشل تجزئة كلمة المرور — يرجى المحاولة مرة أخرى';

  @override
  String get languageLabel => 'اللغة';

  @override
  String get biometricNotAvailable => 'البصمة الحيوية غير متاحة على هذا الجهاز';

  @override
  String get biometricsChangedFallbackMessage =>
      'تغيّرت البيانات الحيوية للجهاز، لذا أُوقف فتح القفل البيومتري. استخدم كلمة المرور.';

  @override
  String get unlockVaultExplorerReason => 'فتح قفل VaultExplorer';

  @override
  String biometricErrorWithCode(String code) {
    return 'خطأ في البصمة الحيوية: $code';
  }

  @override
  String tooManyFailedAttempts(num seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds ثانية',
      many: '$seconds ثانية',
      few: '$seconds ثوانٍ',
      two: 'ثانيتين',
      one: 'ثانية واحدة',
      zero: '0 ثانية',
    );
    return 'عدد كبير جدًا من المحاولات الفاشلة. حاول مرة أخرى خلال $_temp0.';
  }

  @override
  String get enterMasterPasswordPrompt => 'أدخل كلمة المرور الرئيسية';

  @override
  String incorrectPasswordLockedFor(int seconds, num attempts) {
    String _temp0 = intl.Intl.pluralLogic(
      attempts,
      locale: localeName,
      other: '$attempts محاولة فاشلة',
      many: '$attempts محاولة فاشلة',
      few: '$attempts محاولات فاشلة',
      two: 'محاولتين فاشلتين',
      one: 'محاولة فاشلة واحدة',
      zero: 'لا محاولات فاشلة',
    );
    return 'كلمة مرور غير صحيحة. تم القفل لمدة $seconds ثانية بسبب $_temp0.';
  }

  @override
  String incorrectPasswordAttempts(num attempts) {
    String _temp0 = intl.Intl.pluralLogic(
      attempts,
      locale: localeName,
      other: '$attempts محاولة فاشلة',
      many: '$attempts محاولة فاشلة',
      few: '$attempts محاولات فاشلة',
      two: 'محاولتان فاشلتان',
      one: 'محاولة فاشلة واحدة',
      zero: 'لا محاولات فاشلة',
    );
    return 'كلمة مرور غير صحيحة ($_temp0).';
  }

  @override
  String get brandNameNoSpace => 'VaultExplorer';

  @override
  String get enterPasswordSubtitle => 'أدخل كلمة المرور الرئيسية للمتابعة';

  @override
  String get masterPasswordFieldLabelTitleCase => 'كلمة المرور الرئيسية';

  @override
  String get unlock => 'فتح القفل';

  @override
  String get connectAtLeast4Dots => 'صِل 4 نقاط على الأقل';

  @override
  String get patternsDontMatch => 'النمطان غير متطابقين — حاول مرة أخرى';

  @override
  String get drawUnlockPatternTitle => 'ارسم نمط فتح القفل';

  @override
  String get confirmPatternTitle => 'أكّد نمطك';

  @override
  String get drawSamePatternAgain => 'ارسم نفس النمط مرة أخرى';

  @override
  String get enterAtLeast4Digits => 'أدخل 4 أرقام على الأقل';

  @override
  String get pinsDontMatch => 'رمزا PIN غير متطابقين — حاول مرة أخرى';

  @override
  String get createUnlockPinTitle => 'أنشئ رمز PIN لفتح القفل';

  @override
  String get confirmPinTitle => 'أكّد رمز PIN الخاص بك';

  @override
  String get enterSamePinAgain => 'أدخل نفس رمز PIN مرة أخرى';

  @override
  String get enterUnlockPinTitle => 'أدخل رمز PIN لفتح القفل';

  @override
  String get noPinConfiguredMessage =>
      'لا يوجد رمز PIN مُعدّ. يرجى إدخال كلمة المرور يدويًا.';

  @override
  String pinLockedForSeconds(int seconds) {
    return 'عدد كبير جدًا من المحاولات الفاشلة. تم القفل لمدة $seconds ثانية.';
  }

  @override
  String get initSecureCredsPinMessage =>
      'جارٍ إعداد بيانات الاعتماد الآمنة. افتح القفل يدويًا مرة واحدة للسماح بالوصول عبر PIN.';

  @override
  String get setPinButton => 'تعيين رمز PIN';

  @override
  String get changePinButton => 'تغيير رمز PIN';

  @override
  String get pinSetupRequiredBeforeSaving => 'أعدّ رمز PIN قبل الحفظ.';

  @override
  String get pinSetupRequiredAboveBeforeSaving =>
      'أعدّ رمز PIN أعلاه قبل الحفظ.';

  @override
  String get verifyPinTitle => 'التحقق من رمز PIN';

  @override
  String get incorrectPinError => 'رمز PIN غير صحيح';

  @override
  String get moreOptionsTooltip => 'المزيد من الخيارات';

  @override
  String get containerAlreadyMounted => 'هذه الحاوية مثبَّتة بالفعل.';

  @override
  String get noVaultFolderFormatDetected =>
      'لا يوجد masterkey.cryptomator أو gocryptfs.conf أو cryfs.config في هذا المجلد.';

  @override
  String get savedContainerSettingsNotFound =>
      'تعذّر العثور على الإعدادات المحفوظة لهذه الحاوية.';

  @override
  String couldNotUpdateContainerLocation(String error) {
    return 'تعذّر تحديث موقع الحاوية: $error';
  }

  @override
  String filePickerFailed(String error) {
    return 'فشل منتقي الملفات: $error';
  }

  @override
  String get passwordOrKeyfilesRequired => 'مطلوب كلمة مرور أو ملفات مفاتيح';

  @override
  String get incorrectPasswordOrInvalidVault =>
      'كلمة مرور غير صحيحة أو خزنة غير صالحة';

  @override
  String get incorrectPasswordOrInvalidContainer =>
      'كلمة مرور غير صحيحة أو حاوية غير صالحة';

  @override
  String get decryptingLabel => 'جارٍ فك التشفير…';

  @override
  String get loadingContainerFromStorage =>
      'جارٍ تحميل الحاوية… قد تستغرق الحاويات الكبيرة أو السحابية وقتًا.';

  @override
  String luksKeyslotProgress(int attempted, int total) {
    return 'جارِ تجربة فتحة المفتاح $attempted من $total…';
  }

  @override
  String get luksKeyslotProgressUnknown => 'جارِ تجربة فتحة مفتاح…';

  @override
  String bitlockerCredentialProgress(int attempted, int total) {
    return 'جارٍ التحقق من بيانات الاعتماد $attempted من $total…';
  }

  @override
  String get bitlockerCredentialProgressUnknown =>
      'جارٍ التحقق من بيانات الاعتماد…';

  @override
  String veracryptAlgoProgress(String algo, String slotName) {
    return 'جارِ تجربة $algo ($slotName)…';
  }

  @override
  String get mountContainerTitle => 'تحميل حاوية';

  @override
  String formatContainerLabel(String format) {
    return 'حاوية $format';
  }

  @override
  String formatVaultLabel(String format) {
    return 'خزنة $format';
  }

  @override
  String get encryptedContainerLabel => 'حاوية مشفّرة';

  @override
  String get tapToSelectVaultFolder => 'اضغط لاختيار مجلد الخزنة…';

  @override
  String get tapToSelectContainerFile => 'اضغط لاختيار ملف الحاوية…';

  @override
  String get containerMissingTitle => 'الحاوية مفقودة';

  @override
  String get containerMissingExplanation =>
      'تم نقل الحاوية أو حذفها، أو أن وحدة تخزينها غير متصلة.';

  @override
  String get retryButtonLabel => 'إعادة المحاولة';

  @override
  String get locateFileButtonLabel => 'تحديد موقع الملف';

  @override
  String get usePasswordButtonLabel => 'استخدام كلمة المرور';

  @override
  String get authenticateButtonLabel => 'المصادقة';

  @override
  String get usePasswordInsteadButtonLabel =>
      'استخدام كلمة المرور بدلاً من ذلك';

  @override
  String get usingSavedPasswordTooltip => 'يتم استخدام كلمة المرور المحفوظة';

  @override
  String get luksKeyfileReplacesPasswordNote =>
      'بالنسبة لحاويات LUKS، يحل ملف المفتاح محل كلمة المرور.';

  @override
  String get readOnlyModeContainerSubtitle =>
      'التحميل دون السماح بإجراء تغييرات على هذه الحاوية';

  @override
  String get rememberContainerLabel => 'تذكّر الحاوية';

  @override
  String get rememberContainerSubtitle =>
      'تثبيت الحاوية في لوحة التحكم للوصول السريع';

  @override
  String get cancelUnlockButtonLabel => 'إلغاء فتح القفل';

  @override
  String get biometricSubjectContainer => 'الحاوية';

  @override
  String get biometricSubjectUsbDrive => 'محرك USB';

  @override
  String get usbNoSavedCredentialsMessage =>
      'لم يتم العثور على كلمة مرور محفوظة. يرجى إدخالها يدويًا.';

  @override
  String get decryptingDriveLabel => 'جارٍ فك تشفير المحرك…';

  @override
  String reconnectUsbDriveTitle(String label) {
    return 'إعادة الاتصال بـ \"$label\"';
  }

  @override
  String get unlockUsbDriveTitle => 'فتح قفل محرك USB';

  @override
  String get noUsbStorageDetectedTitle => 'لم يتم اكتشاف تخزين USB';

  @override
  String authenticateToUnlockPrompt(String subject) {
    return 'أجرِ المصادقة لفتح قفل $subject';
  }

  @override
  String get noPatternConfiguredMessage =>
      'لا يوجد نمط مُعدّ. يرجى إدخال كلمة المرور يدويًا.';

  @override
  String patternLockedForSeconds(int seconds) {
    return 'عدد كبير جدًا من المحاولات الفاشلة. تم القفل لمدة $seconds ثانية.';
  }

  @override
  String get initSecureCredsBiometricMessage =>
      'جارٍ إعداد بيانات الاعتماد الآمنة. افتح القفل يدويًا مرة واحدة للسماح بالوصول البيومتري.';

  @override
  String get initSecureCredsPatternMessage =>
      'جارٍ إعداد بيانات الاعتماد الآمنة. افتح القفل يدويًا مرة واحدة للسماح بالوصول عبر النمط.';

  @override
  String get mountExistingContainerTitle => 'تحميل حاوية موجودة';

  @override
  String get mountUsbDriveTitle => 'تحميل محرك USB';

  @override
  String get mountUsbDriveSubtitle => 'فتح قفل حاوية على محرك أقراص USB OTG';

  @override
  String get formatUsbDriveTitle => 'تهيئة محرك USB';

  @override
  String get formatUsbDriveSubtitle =>
      'مسح محرك وإنشاء حاوية مشفّرة جديدة عليه';

  @override
  String get createNewContainerTitle => 'إنشاء حاوية جديدة';

  @override
  String get lockBeforeRemovingWarning => 'اقفل الحاوية قبل إزالتها.';

  @override
  String get settingsTooltip => 'الإعدادات';

  @override
  String get addVaultFabLabel => 'إضافة خزنة';

  @override
  String removedLabelUndo(String label) {
    return 'تمت إزالة \"$label\"';
  }

  @override
  String get undo => 'تراجع';

  @override
  String get pdfViewerNoSourceProvided => 'لم يتم توفير مصدر PDF.';

  @override
  String get pdfViewerFileEmpty => 'ملف PDF فارغ أو غير قابل للقراءة.';

  @override
  String get pdfViewerNoDocumentLoaded => 'لا يوجد مستند PDF محمّل.';

  @override
  String get add => 'إضافة';

  @override
  String get reset => 'إعادة تعيين';

  @override
  String couldNotExpose(String name) {
    return 'تعذّر عرض \"$name\".';
  }

  @override
  String nowAvailableToOtherApps(String name) {
    return 'أصبح \"$name\" متاحًا الآن للتطبيقات الأخرى.';
  }

  @override
  String couldNotUnmount(String name) {
    return 'تعذّر إلغاء تحميل \"$name\".';
  }

  @override
  String pinnedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم تثبيت $count عنصر',
      many: 'تم تثبيت $count عنصرًا',
      few: 'تم تثبيت $count عناصر',
      two: 'تم تثبيت عنصرين',
      one: 'تم تثبيت عنصر واحد',
      zero: 'لم يتم تثبيت عناصر',
    );
    return '$_temp0';
  }

  @override
  String unpinnedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم إلغاء تثبيت $count عنصر',
      many: 'تم إلغاء تثبيت $count عنصرًا',
      few: 'تم إلغاء تثبيت $count عناصر',
      two: 'تم إلغاء تثبيت عنصرين',
      one: 'تم إلغاء تثبيت عنصر واحد',
      zero: 'لم يتم إلغاء تثبيت عناصر',
    );
    return '$_temp0';
  }

  @override
  String get readOnlyThumbnailWarning =>
      'تحميل للقراءة فقط — تظهر الصور المصغرة لكن لن تُحفظ في الحاوية في هذه الجلسة.';

  @override
  String failedLoadingFolder(String type) {
    return 'فشل تحميل المجلد: $type';
  }

  @override
  String failedToReadArchive(String type) {
    return 'فشل قراءة الأرشيف: $type';
  }

  @override
  String get archivePasswordPromptTitle => 'محمي بكلمة مرور';

  @override
  String get archivePasswordPromptMessage =>
      'الأرشيف محمي بكلمة مرور. أدخل كلمة المرور لعرضه.';

  @override
  String get failedToReadFileFromArchive => 'فشل قراءة الملف من الأرشيف';

  @override
  String failedToExtractFile(String type) {
    return 'فشل استخراج الملف: $type';
  }

  @override
  String get failedToReadSecureItem => 'فشل قراءة العنصر الآمن';

  @override
  String get openFileDialogTitle => 'فتح ملف';

  @override
  String chooseHowToOpen(String name) {
    return 'اختر كيفية فتح \"$name\":';
  }

  @override
  String get openAsEllipsis => 'فتح كـ…';

  @override
  String get chooseFileTypeToOpenAs => 'اختر نوع الملف للفتح كـ';

  @override
  String alwaysRememberChoiceExt(String ext) {
    return 'تذكّر الاختيار دائمًا لملفات .$ext';
  }

  @override
  String get alwaysRememberChoiceNoExt =>
      'تذكّر الاختيار دائمًا للملفات بدون امتداد';

  @override
  String get openAsDialogTitle => 'فتح كـ';

  @override
  String get mimeTypeText => 'نص';

  @override
  String get mimeTypeImage => 'صورة';

  @override
  String get mimeTypeVideo => 'فيديو';

  @override
  String get mimeTypeAudio => 'صوت';

  @override
  String get mimeTypeArchive => 'أرشيف';

  @override
  String get mimeTypeOther => 'أخرى';

  @override
  String get scanningSubfoldersForMedia =>
      'جارٍ مسح المجلدات الفرعية بحثًا عن الوسائط…';

  @override
  String get noMediaFilesFoundRecursive =>
      'لم يتم العثور على ملفات وسائط في هذا المجلد أو مجلداته الفرعية';

  @override
  String failedToScanSubfolders(String error) {
    return 'فشل مسح المجلدات الفرعية: $error';
  }

  @override
  String scanningSubfoldersForMediaProgress(int count) {
    return 'جارٍ البحث عن الوسائط في المجلدات الفرعية… تم فحص $count';
  }

  @override
  String get mediaScanCancelled => 'تم إلغاء البحث عن الوسائط';

  @override
  String get mediaScanLimitReached =>
      'توقف الفحص بعد عدد كبير من المجلدات. لم يُعثر على وسائط.';

  @override
  String get noAppFoundForFileType =>
      'لم يتم العثور على تطبيق لهذا النوع من الملفات';

  @override
  String couldNotOpenFile(String name) {
    return 'تعذّر فتح \"$name\"';
  }

  @override
  String get couldNotShareFiles => 'تعذّرت مشاركة الملفات المحددة';

  @override
  String get readOnlyCantMove => 'الحاوية للقراءة فقط — لا يمكن نقل العناصر.';

  @override
  String get readOnlyCantPaste => 'الحاوية للقراءة فقط — لا يمكن لصق العناصر.';

  @override
  String get clipboardSourceInvalid => 'مصدر الحافظة غير صالح';

  @override
  String get crossContainerPasteNotConfigured =>
      'اللصق بين الحاويات غير مُهيَّأ.';

  @override
  String get crossContainerPasteRequiresBothMounted =>
      'يجب أن تبقى الحاويتان محملتين للصق بينهما.';

  @override
  String get readOnlyCantDelete => 'الحاوية للقراءة فقط — لا يمكن حذف العناصر.';

  @override
  String exportedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم تصدير $count ملف',
      many: 'تم تصدير $count ملفًا',
      few: 'تم تصدير $count ملفات',
      two: 'تم تصدير ملفين',
      one: 'تم تصدير ملف واحد',
      zero: 'لم يتم تصدير ملفات',
    );
    return '$_temp0';
  }

  @override
  String get exportCancelledOrFailed => 'تم إلغاء التصدير أو فشل';

  @override
  String get deleteOriginalTitle => 'حذف الأصل؟';

  @override
  String get deleteOriginalFolderMessage =>
      'تم الاستيراد. حذف المجلد الأصلي من جهازك؟';

  @override
  String get deleteOriginalFilesMessage =>
      'تم الاستيراد. حذف الملفات الأصلية من جهازك؟';

  @override
  String get keepOriginal => 'الاحتفاظ بالأصل';

  @override
  String get deleteOriginalButton => 'حذف الأصل';

  @override
  String deletedOriginalCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم حذف $count عنصر أصلي',
      many: 'تم حذف $count عنصرًا أصليًا',
      few: 'تم حذف $count عناصر أصلية',
      two: 'تم حذف عنصرين أصليين',
      one: 'تم حذف عنصر أصلي واحد',
      zero: 'لم يتم حذف عناصر أصلية',
    );
    return '$_temp0';
  }

  @override
  String get couldNotDeleteOriginals => 'تعذّر حذف الملفات الأصلية بشكل آمن';

  @override
  String get videoCapturedEncrypted => 'تم حفظ الفيديو';

  @override
  String get photoCapturedEncrypted => 'تم حفظ الصورة';

  @override
  String cameraCaptureFailed(String type) {
    return 'فشل التقاط الكاميرا: $type';
  }

  @override
  String extractAllFilesToFolder(String folder) {
    return 'استخراج جميع الملفات إلى المجلد \"$folder\"؟';
  }

  @override
  String get extract => 'استخراج';

  @override
  String extractedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم استخراج $count ملف',
      many: 'تم استخراج $count ملفًا',
      few: 'تم استخراج $count ملفات',
      two: 'تم استخراج ملفين',
      one: 'تم استخراج ملف واحد',
      zero: 'لم يتم استخراج ملفات',
    );
    return '$_temp0';
  }

  @override
  String failedToExtractGeneric(String type) {
    return 'فشل الاستخراج: $type';
  }

  @override
  String get archiveSelectionAction => 'أرشفة';

  @override
  String get createArchiveTitle => 'إنشاء أرشيف';

  @override
  String failedToArchiveGeneric(String type) {
    return 'فشل إنشاء الأرشيف: $type';
  }

  @override
  String get createArchiveEncryptFilenames => 'تشفير أسماء الملفات';

  @override
  String get closeSearchTooltip => 'إغلاق البحث';

  @override
  String get searchInThisFolderTooltip => 'البحث في هذا المجلد';

  @override
  String get playMediaHereTooltip => 'تشغيل الوسائط هنا';

  @override
  String get rootFolderLabel => 'الجذر';

  @override
  String folderPickerFailed(String error) {
    return 'فشل منتقي المجلد: $error';
  }

  @override
  String get addAVaultTitle => 'إضافة خزنة';

  @override
  String get selectEmptyDestinationFolderFirst => 'اختر مجلد وجهة فارغًا أولاً';

  @override
  String get passwordRequired => 'كلمة المرور مطلوبة';

  @override
  String get vaultCreatedSuccessfully => 'تم إنشاء الخزنة بنجاح.';

  @override
  String get vaultCreationFailedEmptyFolder =>
      'فشل إنشاء الخزنة — يجب أن يكون المجلد فارغًا.';

  @override
  String get unknownErrorOccurred => 'حدث خطأ غير معروف';

  @override
  String get containerNameRequired => 'اسم الحاوية مطلوب';

  @override
  String get enterValidSizeGreaterThanZero => 'أدخل حجمًا صالحًا أكبر من 0';

  @override
  String get passwordOrKeyfileRequired =>
      'مطلوب كلمة مرور أو ملف مفتاح واحد على الأقل';

  @override
  String get standardVolumePasswordsDoNotMatch =>
      'كلمتا مرور الوحدة القياسية غير متطابقتين';

  @override
  String get hiddenVolumePasswordsDoNotMatch =>
      'كلمتا مرور الوحدة المخفية غير متطابقتين';

  @override
  String get containerFileCreatedSuccessfully => 'تم إنشاء ملف الحاوية بنجاح.';

  @override
  String get containerCreationCancelledOrFailed =>
      'تم إلغاء إنشاء الحاوية أو فشل.';

  @override
  String insufficientSpaceForContainer(String needed, String available) {
    return 'مساحة فارغة غير كافية. المطلوب $needed، المتاح $available.';
  }

  @override
  String get vaultKindContainerFile => 'ملف حاوية';

  @override
  String get vaultKindFolderVault => 'خزنة مجلد';

  @override
  String get formatFileSystemLabel => 'تهيئة نظام الملفات';

  @override
  String get containerFormatLabel => 'تنسيق الحاوية';

  @override
  String get fileNameLabel => 'اسم الملف';

  @override
  String get containerSizeLabel => 'حجم الحاوية';

  @override
  String get unitLabel => 'الوحدة';

  @override
  String get passwordFieldLabel => 'كلمة المرور';

  @override
  String get confirmPasswordFieldLabelTitleCase => 'تأكيد كلمة المرور';

  @override
  String get hiddenVolumeHeader => 'الوحدة المخفية';

  @override
  String get createHiddenVolumeToggleTitle => 'إنشاء وحدة مخفية';

  @override
  String get createInvisibleSecondaryVolume => 'إنشاء وحدة ثانوية غير مرئية';

  @override
  String get setOuterPasswordFirstToEnable =>
      'عيّن كلمة المرور أو ملفات المفاتيح الخارجية أولاً للتفعيل';

  @override
  String get hiddenPasswordLabel => 'كلمة المرور المخفية';

  @override
  String get confirmHiddenPasswordLabel => 'تأكيد كلمة المرور المخفية';

  @override
  String get hiddenSizeLabel => 'الحجم المخفي';

  @override
  String get unitMbMegabytes => 'ميغابايت (MB)';

  @override
  String get unitGbGigabytes => 'غيغابايت (GB)';

  @override
  String get hiddenFileSystemLabel => 'نظام الملفات المخفي';

  @override
  String get vaultFormatLabel => 'تنسيق الخزنة';

  @override
  String get gocryptfsCipherLabel => 'شيفرة المحتوى';

  @override
  String get gocryptfsNamesRandomIvOption => 'عشوائي لكل مجلد (افتراضي)';

  @override
  String get gocryptfsNamesDeterministicOption => 'حتمي (للمجلدات المتزامنة)';

  @override
  String get cryfsCipherLabel => 'شيفرة المحتوى';

  @override
  String get cryfsBlockSizeLabel => 'حجم الكتلة';

  @override
  String get destinationFolderLabel => 'مجلد الوجهة';

  @override
  String get selectEmptyFolderLabel => 'اختر مجلدًا فارغًا';

  @override
  String get tapToChooseVaultLocation => 'اضغط لاختيار مكان إنشاء الخزنة…';

  @override
  String get folderVaultLimitationsNote =>
      'لا تدعم خزنات المجلدات ملفات المفاتيح أو PIM أو الوحدات المخفية أو شيفرات VeraCrypt/LUKS.';

  @override
  String get createVaultButton => 'إنشاء الخزنة';

  @override
  String get createContainerButton => 'إنشاء الحاوية';

  @override
  String get vaultCreationInProgressWait => 'جارٍ إنشاء الخزنة. يرجى الانتظار.';

  @override
  String get containerCreationInProgressWait =>
      'جارٍ إنشاء الحاوية. يرجى الانتظار.';

  @override
  String get createEncryptedVaultTitle => 'إنشاء خزنة مشفّرة';

  @override
  String get createEncryptedContainerTitle => 'إنشاء حاوية مشفّرة';

  @override
  String get unitMbShort => 'MB';

  @override
  String get unitGbShort => 'GB';

  @override
  String get couldNotReadDriveCapacity =>
      'تعذّر قراءة سعة المحرك — أدخل الحجم يدويًا.';

  @override
  String get selectUsbDriveFirst => 'اختر محرك USB أولاً';

  @override
  String eraseDeviceTitle(String name) {
    return 'مسح \"$name\"؟';
  }

  @override
  String get eraseDeviceMessage =>
      'سيؤدي هذا إلى مسح كل شيء على محرك USB هذا نهائيًا واستبداله بحاوية مشفّرة جديدة. لا يمكن التراجع.';

  @override
  String get eraseAndCreateButton => 'مسح وإنشاء';

  @override
  String get usbPermissionRequiredToContinue => 'إذن USB مطلوب للمتابعة';

  @override
  String get usbContainerCreatedSnack =>
      'تم إنشاء حاوية USB. استخدم \"تحميل محرك USB\" لفتح قفلها.';

  @override
  String get usbContainerCreationFailed => 'فشل إنشاء حاوية USB.';

  @override
  String get formattingErasesEverythingWarning =>
      'ستؤدي التهيئة إلى مسح كل شيء على المحرك.';

  @override
  String get selectUsbDriveLabel => 'اختيار محرك USB';

  @override
  String get noUsbStorageDetected => 'لم يتم اكتشاف تخزين USB';

  @override
  String get connectOtgDriveToFormat => 'قم بتوصيل محرك OTG للتهيئة';

  @override
  String get refreshListButton => 'تحديث القائمة';

  @override
  String get readyToFormat => 'جاهز للتهيئة';

  @override
  String get permissionRequired => 'الإذن مطلوب';

  @override
  String get readingDriveCapacity => 'جارٍ قراءة سعة المحرك…';

  @override
  String get mustNotExceedDriveCapacity =>
      'يجب ألا يتجاوز السعة الفعلية للمحرك.';

  @override
  String get quickFormatTitle => 'تهيئة سريعة';

  @override
  String get quickFormatDescription =>
      'يتخطى التعبئة بالأصفار. أسرع، لكن البيانات القديمة لا تُمسح بشكل آمن.';

  @override
  String get eraseAndCreateContainerButton => 'مسح وإنشاء الحاوية';

  @override
  String get usbContainerCreationInProgressWait =>
      'جارٍ إنشاء الحاوية. يرجى الانتظار.';

  @override
  String get formatUsbDriveScreenTitle => 'تهيئة محرك USB';

  @override
  String get playlistTransitionAnimationLabel => 'حركة انتقال قائمة التشغيل';

  @override
  String get playlistTransitionSlideLabel => 'انزلاق (افتراضي)';

  @override
  String get playlistTransitionFadeLabel => 'تلاشٍ';

  @override
  String get playlistTransitionZoomLabel => 'تكبير وتحجيم';

  @override
  String get playlistTransitionDepthLabel => 'تكديس بالعمق';

  @override
  String get playlistTransitionCubeLabel => 'مكعب ثلاثي الأبعاد';

  @override
  String get playlistTransitionFlipLabel => 'قلب ثلاثي الأبعاد';

  @override
  String get useBackupHeaderToggleTitle => 'استخدام الرأس الاحتياطي';

  @override
  String get useBackupHeaderToggleSubtitle =>
      'استخدام رأس النسخة الاحتياطية في نهاية وحدة التخزين إذا كان الرأس الرئيسي تالفًا.';

  @override
  String get keepCurrentOption => 'الاحتفاظ بالحالي';

  @override
  String get toolExpandVolumeSubtitle =>
      'تكبير وحدة تخزين قياسية، مثل Volume Expander على سطح المكتب';

  @override
  String get luksToolsExpandNote =>
      'أنشئ نسخة احتياطية من الحاوية أولًا. يدعم LUKS1 وLUKS2. يمكن توسيع NTFS وext2/3/4 في مكانها، أما FAT وexFAT فلا. يمكن ملء المساحة المضافة بأصفار مشفّرة. يحل ملف المفتاح محل كلمة المرور.';

  @override
  String get bitlockerToolsExpandNote =>
      'أنشئ نسخة احتياطية من الحاوية أولًا. يعيد هذا كتابة بيانات BitLocker الوصفية لتغطية المساحة المضافة؛ جرّبه على نسخة أولًا. يعمل مع وحدات BitLocker المشفّرة بالكامل (Windows 7 أو أحدث)، كملف خام أو داخل VHD/VHDX ثابت أو ديناميكي. بالنسبة لصور الأقراص، أدخل الحجم الإجمالي الجديد؛ يكبر القرص الافتراضي وآخر قسم فيه (MBR أو GPT) أيضًا، لذا يجب أن يكون قسم BitLocker الأخير. لا يُدعم BitLocker To Go ولا التشفير للمساحة المستخدمة فقط. يمكن توسيع NTFS في مكانه، أما FAT وexFAT فلا. يمكن ملء المساحة المضافة بأصفار مشفّرة. افتح القفل بكلمة المرور أو مفتاح الاسترداد المكوّن من 48 رقمًا.';

  @override
  String get bitlockerToolsPasswordLabel => 'كلمة المرور أو مفتاح الاسترداد';

  @override
  String get toolHiddenInExistingTitle => 'إضافة وحدة تخزين مخفية';

  @override
  String get toolHiddenInExistingSubtitle =>
      'إنشاء وحدة تخزين مخفية داخل وحدة تخزين قياسية موجودة';

  @override
  String get vcToolsNoContainer => 'لم يتم تحديد أي حاوية';

  @override
  String get vcToolsPasswordLabel => 'كلمة مرور وحدة التخزين';

  @override
  String get vcToolsPimLabel => 'PIM (اختياري)';

  @override
  String get vcToolsInitFreeSpace => 'تهيئة المساحة الجديدة';

  @override
  String get vcToolsInitFreeSpaceHint =>
      'يملأ المساحة المضافة ببيانات مشفّرة بحيث لا يمكن تمييزها عن الباقي. أوقفه للتوسيع السريع.';

  @override
  String get vcToolsExpandAction => 'توسيع وحدة التخزين';

  @override
  String get vcToolsExpandNote =>
      'تُكبَّر الحاوية أولًا، ثم يتوسع نظام الملفات إلى المساحة الجديدة متى أمكن (NTFS وext2/3/4). لا يمكن توسيع FAT وexFAT في مكانهما؛ وتبقى مساحتهما الجديدة غير مخصصة. أنشئ نسخة احتياطية أولًا.';

  @override
  String get vcToolsExpandDone => 'تم توسيع وحدة التخزين';

  @override
  String get vcToolsGrowFsToggle => 'توسيع نظام الملفات أيضًا';

  @override
  String get vcToolsGrowFsToggleHint =>
      'يتيح لوحدات NTFS وext2/3/4 استخدام المساحة الجديدة فورًا دون إعادة التهيئة.';

  @override
  String get vcToolsGrowFsOnlyAction => 'توسيع نظام الملفات فقط';

  @override
  String get vcToolsFsGrown =>
      'تم توسيع نظام الملفات: المساحة المضافة جاهزة للاستخدام.';

  @override
  String get vcToolsFsAlreadyFills => 'نظام الملفات يملأ وحدة التخزين بالفعل.';

  @override
  String get vcToolsFsUnsupported =>
      'لا يمكن توسيع نظام الملفات هذا في مكانه (FAT وexFAT). ستبقى المساحة الجديدة غير مخصصة حتى إعادة التهيئة؛ انسخ ملفاتك احتياطيًا أولًا.';

  @override
  String get vcToolsFsBusy =>
      'لا تزال هناك ملفات مفتوحة. أغلقها، ثم اقفل وحدة التخزين، وأعد المحاولة عبر «توسيع نظام الملفات فقط».';

  @override
  String get vcToolsFsNeedsCheck =>
      'يحتاج نظام الملفات إلى فحص. شغّل «الفحص والإصلاح»، ثم استخدم «توسيع نظام الملفات فقط».';

  @override
  String get vcToolsFsFailed =>
      'تعذّر توسيع نظام الملفات. تم توسيع وحدة التخزين نفسها؛ شغّل «الفحص والإصلاح» قبل استخدامها.';

  @override
  String get vcToolsAnalyzeAction => 'التحقق من المساحة الفارغة';

  @override
  String get vcToolsMaxHidden => 'أكبر وحدة تخزين مخفية ممكنة';

  @override
  String get vcToolsNoRoom =>
      'لا توجد مساحة لوحدة مخفية: نهاية الوحدة الخارجية مستخدمة.';

  @override
  String get vcToolsHiddenSizeLabel => 'حجم وحدة التخزين المخفية (ميغابايت)';

  @override
  String get vcToolsHiddenPasswordLabel => 'كلمة مرور وحدة التخزين المخفية';

  @override
  String get vcToolsHiddenConfirmLabel =>
      'تأكيد كلمة مرور وحدة التخزين المخفية';

  @override
  String get vcToolsHiddenFsLabel => 'نظام ملفات وحدة التخزين المخفية';

  @override
  String get vcToolsQuickFormat => 'تهيئة سريعة';

  @override
  String get vcToolsCreateHiddenAction => 'إنشاء وحدة تخزين مخفية';

  @override
  String get vcToolsHiddenDone => 'تم إنشاء وحدة التخزين المخفية';

  @override
  String get vcToolsHiddenNote =>
      'تستخدم الوحدة المخفية المساحة الفارغة في نهاية الوحدة الخارجية. قم دائمًا بتحميل الوحدة الخارجية مع حماية الوحدة المخفية عند الكتابة إليها، وإلا قد تُستبدل الوحدة المخفية.';

  @override
  String get vcToolsPasswordsDiffer => 'كلمتا المرور غير متطابقتين.';

  @override
  String get vcToolsInvalidSize => 'أدخل حجمًا صالحًا.';

  @override
  String get vcToolsCredentialsRequired =>
      'أدخل كلمة مرور وحدة التخزين أو أضف ملف مفتاح.';

  @override
  String get readOnlyModeLabel => 'وضع القراءة فقط';

  @override
  String get alwaysOpenReadOnlyLabel => 'القراءة فقط دائمًا';

  @override
  String get changePasswordTitle => 'تغيير كلمة المرور';

  @override
  String get confirmNewPasswordLabel => 'تأكيد كلمة المرور الجديدة';

  @override
  String get mediaDiagnosticsTitle => 'تشخيص الوسائط';

  @override
  String get textEditorReadOnlyIndicatorLabel => 'للقراءة فقط';

  @override
  String get textEditorCaretScrubberLabel =>
      'اسحب لليسار أو لليمين لتحريك المؤشر';

  @override
  String get textEditorFindTooltip => 'البحث في الملف';

  @override
  String get textEditorFindHint => 'بحث';

  @override
  String get textEditorReplaceHint => 'استبدال';

  @override
  String get textEditorToggleReplaceTooltip => 'تبديل الاستبدال';

  @override
  String get textEditorPreviousMatchTooltip => 'المطابقة السابقة';

  @override
  String get textEditorNextMatchTooltip => 'المطابقة التالية';

  @override
  String get textEditorCaseSensitiveTooltip => 'مطابقة حالة الأحرف';

  @override
  String get textEditorRegexTooltip => 'استخدام تعبير نمطي';

  @override
  String get textEditorCloseFindTooltip => 'إغلاق البحث';

  @override
  String get textEditorNoMatches => 'لا توجد نتائج';

  @override
  String get textEditorReplaceAllButton => 'استبدال الكل';

  @override
  String get textEditorMoreActionsTooltip => 'المزيد من الإجراءات';

  @override
  String get textEditorGoToLineMenuItem => 'الانتقال إلى سطر…';

  @override
  String get textEditorGoToStartMenuItem => 'الانتقال إلى البداية';

  @override
  String get textEditorGoToEndMenuItem => 'الانتقال إلى النهاية';

  @override
  String get textEditorFormatDocumentMenuItem => 'تنسيق المستند';

  @override
  String get textEditorMinifyJsonMenuItem => 'ضغط JSON';

  @override
  String get textEditorFormatFailedMessage =>
      'تعذر تنسيق هذا الملف — تحقق من صحته أولاً';

  @override
  String get textEditorGoToLineDialogTitle => 'الانتقال إلى سطر';

  @override
  String get textEditorGoToLineFieldLabel => 'رقم السطر';

  @override
  String textEditorGoToLineHelperText(int maxLine) {
    return '1–$maxLine';
  }

  @override
  String textEditorGoToLineInvalidNumber(int maxLine) {
    return 'أدخل رقم سطر بين 1 و $maxLine';
  }

  @override
  String get goToLineButton => 'انتقال';

  @override
  String selectionBarSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم تحديد $count عنصر',
      many: 'تم تحديد $count عنصرًا',
      few: 'تم تحديد $count عناصر',
      two: 'تم تحديد عنصرين',
      one: 'تم تحديد عنصر واحد',
      zero: 'لم يتم تحديد عناصر',
    );
    return '$_temp0';
  }

  @override
  String get selectAll => 'تحديد الكل';

  @override
  String get deselectAll => 'إلغاء تحديد الكل';

  @override
  String get layoutModeMasonry => 'شبكة متدرّجة';

  @override
  String get conflictResolutionTitle => 'تعارض في الملف';

  @override
  String get replaceExistingFile => 'استبدال الملف الموجود';

  @override
  String get sortContainersModeManual => 'يدوي (اسحب لإعادة الترتيب)';

  @override
  String get sortContainersModeUnlockStatus =>
      'حالة فتح القفل (المفتوحة أولاً)';

  @override
  String get sortContainersModeNameAZ => 'الاسم (أ–ي)';

  @override
  String get sortContainersModeNameZA => 'الاسم (ي–أ)';

  @override
  String get sortContainersModeNewest => 'الأحدث أولاً';

  @override
  String get sortContainersModeOldest => 'الأقدم أولاً';

  @override
  String get thumbnailCacheAppCacheLabel => 'ذاكرة التخزين المؤقت للتطبيق';

  @override
  String get thumbnailCacheAppCacheDesc =>
      'مشفّرة في ذاكرة التطبيق المؤقتة. سريعة؛ تُمسح تلقائيًا عند انخفاض مساحة التخزين.';

  @override
  String get thumbnailCacheInContainerLabel => 'داخل الحاوية';

  @override
  String get thumbnailCacheInContainerDesc =>
      'تُخزَّن داخل الحاوية المشفّرة. محمية، لكن الكتابة أبطأ.';

  @override
  String get thumbnailCacheHiddenFolderLabel => 'مجلد مخفي';

  @override
  String get thumbnailCacheHiddenFolderDesc =>
      'تُخزَّن في مجلد .thumbcache مخفي في الجذر. لا تُمسح تلقائيًا.';

  @override
  String get thumbnailCacheDisabledLabel => 'معطّل';

  @override
  String get thumbnailCacheDisabledDesc =>
      'لا يوجد تخزين مؤقت على القرص. يُعاد إنشاء الصور المصغّرة في كل تحميل.';

  @override
  String get unlockContainerTitle => 'فتح قفل الحاوية';

  @override
  String get standardVolumeSlotName => 'الوحدة القياسية';

  @override
  String get passwordLabel => 'كلمة المرور';

  @override
  String get unlockVaultButtonLabel => 'فتح قفل الخزنة';

  @override
  String get cryfsStorageAccessWarning =>
      'يستخدم CryFS آلاف ملفات الكتل الصغيرة. بدون الوصول المباشر لوحدة التخزين يكون أبطأ بكثير.';

  @override
  String get folderVaultStorageAccessWarning =>
      'الوصول المباشر لوحدة التخزين معطّل. قد تكون خزنات المجلدات أبطأ.';

  @override
  String get unlockDriveButton => 'فتح قفل المحرك';

  @override
  String get selectAllAction => 'تحديد الكل';

  @override
  String get clearSelectionAction => 'مسح التحديد';

  @override
  String get clearSelectionTooltip => 'مسح التحديد';

  @override
  String get selectionOptionsTooltip => 'خيارات التحديد';

  @override
  String get readOnlyContainerTooltip => 'حاوية للقراءة فقط';

  @override
  String get moveAction => 'نقل';

  @override
  String get renameAction => 'إعادة تسمية';

  @override
  String get exportToDeviceAction => 'التصدير إلى الجهاز';

  @override
  String get openWithAppAction => 'الفتح باستخدام تطبيق';

  @override
  String get shareAction => 'مشاركة';

  @override
  String get pinAction => 'تثبيت';

  @override
  String get pinSelectedAction => 'تثبيت المحدد';

  @override
  String get unpinAction => 'إلغاء التثبيت';

  @override
  String get unpinSelectedAction => 'إلغاء تثبيت المحدد';

  @override
  String get documentProviderSettingsMenu => 'إعدادات مزوّد المستندات';

  @override
  String get exposeAsDocumentProviderMenu => 'العرض كمزوّد مستندات';

  @override
  String get searchInThisFolderHint => 'البحث في هذا المجلد…';

  @override
  String get clearTooltip => 'مسح';

  @override
  String get backToDashboardTooltip => 'العودة إلى لوحة التحكم';

  @override
  String get cancelPasteButton => 'إلغاء اللصق';

  @override
  String get cancelImportButton => 'إلغاء الاستيراد';

  @override
  String get continueButton => 'متابعة';

  @override
  String get skipButton => 'تخطي';

  @override
  String get keepBothButton => 'الاحتفاظ بكليهما';

  @override
  String get clearAllButton => 'مسح الكل';

  @override
  String get autoMountWhenUnlocksTitle =>
      'التحميل التلقائي عند فتح قفل الحاوية';

  @override
  String get autoMountWhenUnlocksSubtitle =>
      'عرض هذا المجلد تلقائيًا مرة أخرى في المرة القادمة';

  @override
  String get unmountButton => 'إلغاء التحميل';

  @override
  String get filtersMenuItem => 'عوامل التصفية';

  @override
  String get sortOptionsTooltip => 'خيارات الفرز';

  @override
  String get layoutOptionsTooltip => 'خيارات التخطيط';

  @override
  String get lockContainerTooltip => 'قفل الحاوية';

  @override
  String get renameTooltip => 'إعادة تسمية';

  @override
  String get cancelUpdatingPasswordTooltip => 'إلغاء تحديث كلمة المرور';

  @override
  String get unlockSettingsButton => 'إعدادات فتح القفل';

  @override
  String get updateSavedCredentialsButton => 'تحديث بيانات الاعتماد المحفوظة';

  @override
  String get verifyCredentialsTitle => 'التحقق من بيانات الاعتماد';

  @override
  String get verifyButton => 'تحقق';

  @override
  String get displayNameTitle => 'اسم العرض';

  @override
  String get containerNameHint => 'اسم الحاوية';

  @override
  String get deleteFileDialogTitle => 'حذف الملف؟';

  @override
  String get deleteFilePermanentWarning =>
      'هذا الإجراء نهائي ولا يمكن التراجع عنه.';

  @override
  String get unsavedChangesTitle => 'تغييرات غير محفوظة';

  @override
  String get unsavedChangesMessage =>
      'لديك تغييرات غير محفوظة. هل تريد الحفظ قبل الإغلاق؟';

  @override
  String get discardButton => 'تجاهل';

  @override
  String get decryptingFileContent => 'جارٍ فك تشفير محتوى الملف...';

  @override
  String get cannotOpenFile => 'لا يمكن فتح الملف';

  @override
  String get changesSavedSuccessfully => 'تم حفظ التغييرات بنجاح';

  @override
  String saveFailedWithError(String error) {
    return 'فشل الحفظ: $error';
  }

  @override
  String linesCount(int count) {
    return 'الأسطر: $count';
  }

  @override
  String charsCount(int count) {
    return 'الأحرف: $count';
  }

  @override
  String get textEditorDecryptFailedMessage => 'فشل فك تشفير الملف من الخزنة.';

  @override
  String get textEditorInvalidTextFileMessage =>
      'لا يبدو أن هذا الملف ملف نصي صالح.';

  @override
  String get textEditorWriteBackFailedMessage =>
      'فشلت إعادة كتابة الملف إلى الخزنة.';

  @override
  String get markdownViewerPreviewTooltip => 'معاينة';

  @override
  String get markdownEmptyPreviewMessage => 'لا يوجد شيء لمعاينته بعد.';

  @override
  String get backTooltip => 'رجوع';

  @override
  String get forwardTooltip => 'التالي';

  @override
  String get reloadTooltip => 'إعادة التحميل';

  @override
  String get optionsTooltip => 'خيارات';

  @override
  String get htmlViewerErrorTitle => 'تعذّر عرض هذه الصفحة';

  @override
  String get htmlViewerLoadFailedMessage => 'فشل تحميل الملف';

  @override
  String get enableJavaScriptDialogTitle => 'تفعيل JavaScript؟';

  @override
  String get enableJavaScriptDialogMessage =>
      'ستتمكن الصفحة من تشغيل نصوصها المحلية. وما زال ليس لديها وصول إلى الشبكة.';

  @override
  String get disableJavaScriptMenu => 'تعطيل JavaScript';

  @override
  String get enableJavaScriptMenu => 'تفعيل JavaScript';

  @override
  String get enterFullscreenMenu => 'الدخول إلى ملء الشاشة';

  @override
  String get thisFolderMenu => 'هذا المجلد';

  @override
  String get allInclSubfoldersMenu => 'الكل (بما في ذلك المجلدات الفرعية)';

  @override
  String get disableShuffleMenu => 'تعطيل التشغيل العشوائي';

  @override
  String get shufflePlaylistMenu => 'تشغيل قائمة التشغيل عشوائيًا';

  @override
  String get playlistOptionsTooltip => 'خيارات قائمة التشغيل';

  @override
  String get screenOrientationMenu => 'اتجاه الشاشة';

  @override
  String get playlistTransitionMenu => 'انتقال قائمة التشغيل';

  @override
  String get renameFileMenu => 'إعادة تسمية الملف';

  @override
  String get deleteFileMenu => 'حذف الملف';

  @override
  String get thumbnailCarouselTooltip => 'عرض دائري للصور المصغّرة';

  @override
  String get advancedSettingsTooltip => 'إعدادات متقدمة';

  @override
  String get previousTooltip => 'السابق';

  @override
  String get nextTooltip => 'التالي';

  @override
  String get diagnosticsCopiedToClipboard => 'تم نسخ التشخيص إلى الحافظة';

  @override
  String get diagnosticsErrorLabel => 'خطأ';

  @override
  String get diagnosticsStateBuffering => 'جارٍ التخزين المؤقت';

  @override
  String get diagnosticsStatePlaying => 'قيد التشغيل';

  @override
  String get diagnosticsStatePaused => 'متوقف مؤقتًا';

  @override
  String get rotate90Label => 'تدوير 90°';

  @override
  String get imageFitModeLabel => 'وضع ملاءمة الصورة';

  @override
  String get slideshowDelayLabel => 'مدة عرض الشرائح';

  @override
  String get playbackSpeedLabel => 'سرعة التشغيل';

  @override
  String get subtitlesLabel => 'الترجمة';

  @override
  String get playbackSettingsTitle => 'إعدادات التشغيل';

  @override
  String get imageFitContain => 'احتواء';

  @override
  String get imageFitWidth => 'ملاءمة العرض';

  @override
  String get imageFitHeight => 'ملاءمة الارتفاع';

  @override
  String nSecondsDelay(int n) {
    return '$n ثانية';
  }

  @override
  String playbackSpeedNormal(String speed) {
    return '${speed}x (عادي)';
  }

  @override
  String playbackSpeedValue(String speed) {
    return '${speed}x';
  }

  @override
  String slideshowDelaySecondsValue(int seconds) {
    return '$seconds ث';
  }

  @override
  String rotationDegreesValue(int degrees) {
    return '$degrees°';
  }

  @override
  String get sourceCodeTooltip => 'الكود المصدري';

  @override
  String get donateTooltip => 'تبرّع';

  @override
  String get shareAppTooltip => 'مشاركة التطبيق';

  @override
  String get resetToDefaultsTooltip => 'إعادة التعيين إلى الافتراضي';

  @override
  String get staticLabel => 'ثابت';

  @override
  String get unmuteTooltip => 'إلغاء كتم الصوت';

  @override
  String get muteTooltip => 'كتم الصوت';

  @override
  String get clearThumbnailCacheDialogTitle =>
      'مسح ذاكرة الصور المصغّرة المؤقتة؟';

  @override
  String get clearThumbnailCacheDialogMessage =>
      'سيحذف الصور المصغرة المخزنة مؤقتًا لهذه الخزنة. ستُعاد إنشاؤها عند تصفح الوسائط.';

  @override
  String get clearCacheButton => 'مسح ذاكرة التخزين المؤقت';

  @override
  String get appCacheClearedUnlockMessage =>
      'تم مسح ذاكرة التخزين المؤقت للتطبيق. افتح قفل الحاوية لمسح الذاكرة المؤقتة الداخلية.';

  @override
  String get allThumbnailCachesClearedMessage =>
      'تم مسح جميع ذاكرات التخزين المؤقت للصور المصغّرة بنجاح.';

  @override
  String get appCacheClearedContainerFailedMessage =>
      'تم مسح ذاكرة التخزين المؤقت للتطبيق، لكن فشل المسح داخل الحاوية.';

  @override
  String get failedToClearThumbnailCachesMessage =>
      'فشل مسح ذاكرات التخزين المؤقت للصور المصغّرة.';

  @override
  String get authenticateToModifySettingsPrompt =>
      'أجرِ المصادقة لتعديل الإعدادات';

  @override
  String get usbVaultSettingsTitle => 'إعدادات خزنة USB';

  @override
  String get vaultSettingsTitle => 'إعدادات الخزنة';

  @override
  String get generalSectionHeader => 'عام';

  @override
  String get securityCredentialsSectionHeader => 'الأمان وبيانات الاعتماد';

  @override
  String get securityOptionsLockedTitle => 'خيارات الأمان مقفلة';

  @override
  String get authenticateOriginalCredentialsMessage =>
      'صادق باستخدام بيانات الاعتماد الأصلية لتغيير إعدادات الأمان.';

  @override
  String get unlockCredentialsLabel => 'بيانات اعتماد فتح القفل';

  @override
  String get unavailableSuffixLabel => '(غير متاح)';

  @override
  String get patternSetupRequiredBeforeSaving => 'أعدّ نمطًا قبل الحفظ.';

  @override
  String get changePatternButton => 'تغيير النمط';

  @override
  String get setPatternButton => 'تعيين نمط';

  @override
  String get cacheDerivedKeyLabel => 'تخزين المفتاح المشتق مؤقتًا';

  @override
  String get cryfsSkipScryptKdfSubtitle =>
      'تخطي دالة اشتقاق المفتاح scrypt الخاصة بـ CryFS في المرة القادمة (يبقى المفتاح في Android Keystore)';

  @override
  String get reuseKeyMaterialKeystoreSubtitle =>
      'إعادة استخدام مادة المفتاح في Android Keystore';

  @override
  String nDays(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يوم',
      many: '$count يومًا',
      few: '$count أيام',
      two: 'يومان',
      one: 'يوم واحد',
      zero: '0 يوم',
    );
    return '$_temp0';
  }

  @override
  String get cacheDerivedKeyLifetimeTitle =>
      'مدة الاحتفاظ بالمفتاح المخزَّن مؤقتًا';

  @override
  String get cacheDerivedKeyLifetimeNever => 'حتى أوقفه بنفسي';

  @override
  String cacheDerivedKeyLifetimeExpiresOn(String date) {
    return 'تتم الإزالة تلقائيًا في $date';
  }

  @override
  String get pinAlgorithmSkipAutoDetectSubtitle =>
      'تثبيت الخوارزمية لتخطي الكشف التلقائي عند فتح القفل.';

  @override
  String get changeContainerPasswordTitle => 'تغيير كلمة مرور الحاوية';

  @override
  String get bitlockerCredentialsChangeNotSupportedMessage =>
      'لا يمكن تغيير بيانات اعتماد BitLocker هنا. استخدم \"Manage BitLocker\" على Windows.';

  @override
  String get systemIntegrationSectionHeader => 'النظام والتكامل';

  @override
  String get autoLockDurationLabel => 'مدة القفل التلقائي';

  @override
  String get neverAutoLockOptionSubtitle =>
      'يبقى مفتوحًا حتى عند قفل التطبيق أو إيقاف تشغيل الشاشة';

  @override
  String get defaultAutoLockOptionSubtitle =>
      'يتبع إعدادات القفل التلقائي للتطبيق وقفل الشاشة';

  @override
  String get exposeContentToFilePickerSubtitle =>
      'عرض المحتوى في منتقي ملفات النظام عند فتح القفل';

  @override
  String get thumbnailStorageSectionHeader => 'تخزين الصور المصغّرة';

  @override
  String get cacheModeLabel => 'وضع التخزين المؤقت';

  @override
  String get useGlobalDefaultSubtitle => 'استخدام الإعداد الافتراضي العام';

  @override
  String get thumbnailQualityLabel => 'جودة الصور المصغّرة';

  @override
  String get clearThumbnailCacheTitle => 'مسح ذاكرة الصور المصغّرة المؤقتة';

  @override
  String get vaultInformationSectionHeader => 'معلومات الخزنة';

  @override
  String get vaultInformationTileTitle => 'عرض تفاصيل الخزنة';

  @override
  String get vaultInfoLocationLabel => 'الموقع';

  @override
  String get vaultInfoRequiresUnlockTitle => 'يلزم فتح القفل';

  @override
  String get vaultInfoRequiresUnlockMessage =>
      'افتح قفل هذه الخزنة لعرض تفاصيلها التقنية.';

  @override
  String get vaultInfoLoadFailedTitle => 'تعذّر تحميل معلومات الخزنة';

  @override
  String get vaultInfoLoadFailedMessage =>
      'حدث خطأ ما أثناء قراءة تفاصيل هذه الخزنة.';

  @override
  String get vaultInfoVolumeSizeLabel => 'حجم الوحدة';

  @override
  String get vaultInfoFileSystemLabel => 'نظام الملفات';

  @override
  String get vaultInfoReadOnlyLabel => 'للقراءة فقط';

  @override
  String get vaultInfoLuksVersionLabel => 'إصدار LUKS';

  @override
  String get vaultInfoSectorSizeLabel => 'حجم القطاع';

  @override
  String get vaultInfoVaultFormatLabel => 'تنسيق الخزنة';

  @override
  String get vaultInfoCipherComboLabel => 'مجموعة الشيفرات';

  @override
  String get vaultInfoShorteningThresholdLabel => 'عتبة اختصار اسم الملف';

  @override
  String get vaultInfoFormatVersionLabel => 'إصدار التنسيق';

  @override
  String get vaultInfoContentCipherLabel => 'شيفرة المحتوى';

  @override
  String get vaultInfoFilenameEncryptionLabel => 'أسماء الملفات';

  @override
  String get vaultInfoPlaintextNamesValue => 'نص عادي';

  @override
  String get vaultInfoEncryptedNamesValue => 'مشفّرة';

  @override
  String get vaultInfoBlockCipherLabel => 'شيفرة الكتلة';

  @override
  String get vaultInfoCreatedWithVersionLabel => 'أُنشئت باستخدام';

  @override
  String get vaultInfoLastOpenedWithVersionLabel => 'آخر فتح باستخدام';

  @override
  String get vaultInfoYesValue => 'نعم';

  @override
  String get vaultInfoNoValue => 'لا';

  @override
  String get vaultInfoBitlockerNote =>
      'لا تُحلَّل بيانات رأس BitLocker الوصفية، لذا لا تتوفر تفاصيل الشيفرة والإصدار.';

  @override
  String get patternSetupRequiredAboveBeforeSaving =>
      'أعدّ نمطًا أعلاه قبل الحفظ.';

  @override
  String get passwordOrCacheDerivedKeyRequiredMessage =>
      'تتطلب طريقة فتح القفل هذه كلمة مرور، أو \"تخزين المفتاح المشتق مؤقتًا\" مع ملفات المفاتيح.';

  @override
  String get saveConfigurationButton => 'حفظ التكوين';

  @override
  String get incorrectPatternError => 'نمط غير صحيح';

  @override
  String get verifyPatternTitle => 'التحقق من النمط';

  @override
  String get verificationFailedError => 'فشل التحقق';

  @override
  String get incorrectCredentialsError => 'بيانات اعتماد غير صحيحة';

  @override
  String get containerPasswordOptionalLabel =>
      'كلمة مرور الحاوية (اختيارية عند استخدام ملف مفتاح فقط)';

  @override
  String get pimOptionalLabel => 'PIM (اختياري)';

  @override
  String get usbDriveLockedLabel => 'محرك USB · مقفل';

  @override
  String get lockedContainerLabel => 'حاوية مقفلة';

  @override
  String get operationInProgressWaitMessage =>
      'هناك عملية قيد التنفيذ. يرجى الانتظار قبل القفل.';

  @override
  String lockFailedMessage(String errorType) {
    return 'فشل القفل: $errorType';
  }

  @override
  String get newPasswordOrKeyfilesRequired =>
      'مطلوب كلمة مرور جديدة أو ملفات مفاتيح.';

  @override
  String get newPasswordsDoNotMatch => 'كلمتا المرور الجديدتان غير متطابقتين.';

  @override
  String get passwordChangedSuccessfullyMessage =>
      'تم تغيير كلمة المرور بنجاح.';

  @override
  String get failedToChangePasswordMessage =>
      'فشل تغيير كلمة المرور. تحقق من بيانات الاعتماد القديمة.';

  @override
  String get currentCredentialsSectionHeader => 'بيانات الاعتماد الحالية';

  @override
  String get oldPasswordLabel => 'كلمة المرور القديمة';

  @override
  String get oldPimOptionalLabel => 'PIM القديم (اختياري)';

  @override
  String get newCredentialsSectionHeader => 'بيانات الاعتماد الجديدة';

  @override
  String get newPimOptionalLabel => 'PIM الجديد (اختياري)';

  @override
  String get noContainersYetTitle => 'لا توجد حاويات بعد';

  @override
  String get dashboardEmptyStateMessage =>
      'حمّل حاوية VeraCrypt، أو وصّل محرك USB، أو أنشئ خزنة جديدة.';

  @override
  String get sortFieldName => 'الاسم';

  @override
  String get sortFieldSize => 'الحجم';

  @override
  String get sortFieldType => 'النوع';

  @override
  String get sortFieldDate => 'التاريخ';

  @override
  String get layoutModeDetailedList => 'قائمة مفصّلة';

  @override
  String get layoutModeCompactList => 'قائمة مضغوطة';

  @override
  String get layoutModeGalleryGrid => 'شبكة معرض';

  @override
  String get galleryModeAction => 'المعرض';

  @override
  String get galleryModeTooltip => 'وضع المعرض';

  @override
  String get optionsAction => 'خيارات';

  @override
  String get optionsActionTooltip => 'خيارات';

  @override
  String get dateToday => 'اليوم';

  @override
  String get dateYesterday => 'أمس';

  @override
  String get dateEarlier => 'سابقًا';

  @override
  String get readOnlyCantDeleteTooltip => 'للقراءة فقط — لا يمكن الحذف';

  @override
  String get readOnlyCantMoveTooltip => 'للقراءة فقط — لا يمكن النقل';

  @override
  String get readOnlyCantRenameTooltip => 'للقراءة فقط — لا يمكن إعادة التسمية';

  @override
  String sizeCalculatingWithBytesLabel(String bytes) {
    return '$bytes (جارٍ الحساب…)';
  }

  @override
  String get sizeCalculatingLabel => 'جارٍ الحساب…';

  @override
  String get editSecureItemsToRenameMessage =>
      'عدّل العناصر الآمنة لإعادة تسميتها';

  @override
  String get vaultItemsCannotBeOpenedExternallyMessage =>
      'لا يمكن فتح عناصر الخزنة في تطبيقات خارجية';

  @override
  String get itemsCannotBeSharedMessage =>
      'لا يمكن مشاركة هذه العناصر مع تطبيقات أخرى';

  @override
  String get mountedReadOnlyTooltip => 'مُحمَّلة للقراءة فقط';

  @override
  String get readOnlyBadgeAbbreviation => 'قراءة فقط';

  @override
  String freeSpaceLabel(String bytes) {
    return '$bytes متاحة';
  }

  @override
  String get filteredLabel => 'مُصفّى';

  @override
  String statsFolderCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مجلد',
      many: '$count مجلدًا',
      few: '$count مجلدات',
      two: 'مجلدان',
      one: 'مجلد واحد',
      zero: 'لا مجلدات',
    );
    return '$_temp0';
  }

  @override
  String statsFileCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ملف',
      many: '$count ملفًا',
      few: '$count ملفات',
      two: 'ملفان',
      one: 'ملف واحد',
      zero: 'لا ملفات',
    );
    return '$_temp0';
  }

  @override
  String get filterAllFilesOption => 'جميع الملفات';

  @override
  String get filterImagesOption => 'الصور';

  @override
  String get filterVideosOption => 'الفيديوهات';

  @override
  String get filterAudioOption => 'الصوت';

  @override
  String get filterDocumentsOption => 'المستندات';

  @override
  String get folderExposedAsStorageExplanation =>
      'هذا المجلد معروض كموقع تخزين، لذا يمكن للتطبيقات الأخرى تصفح ملفاته.';

  @override
  String conflictItemsAlreadyExistTitle(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عنصر موجود بالفعل',
      many: '$count عنصرًا موجودًا بالفعل',
      few: '$count عناصر موجودة بالفعل',
      two: 'عنصران موجودان بالفعل',
      one: 'عنصر واحد موجود بالفعل',
      zero: 'لا عناصر موجودة بالفعل',
    );
    return '$_temp0';
  }

  @override
  String get conflictResolutionSubtitle =>
      'اختر إجراءً لكل عنصر، أو طبّق إجراءً واحدًا على الجميع.';

  @override
  String get skipAllChipLabel => 'تخطي الكل';

  @override
  String get overwriteAllChipLabel => 'استبدال الكل';

  @override
  String get overwriteItemDropdownLabel => 'استبدال';

  @override
  String get overwriteFolderDropdownLabel => 'استبدال المجلد';

  @override
  String get fileOpsTransfersInProgressTitle => 'عمليات نقل جارية';

  @override
  String get fileOpsRecentTransfersTitle => 'عمليات النقل الأخيرة';

  @override
  String get fileOpsNoRecentTransfersMessage => 'لا توجد عمليات نقل حديثة';

  @override
  String get fileOpsNoRecentTransfersSubtitle =>
      'ستظهر هنا عمليات النسخ والنقل والحذف أثناء تنفيذها.';

  @override
  String fileOpsShowDetailsLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عنصر',
      many: '$count عنصرًا',
      few: '$count عناصر',
      two: 'عنصران',
      one: 'عنصر واحد',
      zero: 'لا عناصر',
    );
    return '$_temp0';
  }

  @override
  String get fileOpsDismissTooltip => 'إغلاق';

  @override
  String fileOpsItemsFailedLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'فشل $count عنصر:',
      many: 'فشل $count عنصرًا:',
      few: 'فشلت $count عناصر:',
      two: 'فشل عنصران:',
      one: 'فشل عنصر واحد:',
      zero: 'فشلت لا عناصر:',
    );
    return '$_temp0';
  }

  @override
  String fileOpsMoreItemsLabel(num count) {
    return '+ $count أخرى';
  }

  @override
  String get transferActivityTooltip => 'عمليات النقل';

  @override
  String fileOpsSpeedLabel(String speed) {
    return '$speed/ث';
  }

  @override
  String fileOpsEtaLabel(String time) {
    return '~$time متبقٍ';
  }

  @override
  String archiveErrorReadingFile(String error) {
    return 'خطأ في قراءة الملف: $error';
  }

  @override
  String get archivePreviewNotAvailableMessage =>
      'المعاينة غير متاحة لهذا النوع من الملفات.';

  @override
  String get avifFailedToRenderMessage => 'فشل عرض AVIF';

  @override
  String get encryptedImageLoadFailedMessage => 'فشل تحميل الصورة المشفّرة';

  @override
  String encryptedImageLoadFailedWithReasonMessage(String error) {
    return 'فشل تحميل الصورة المشفّرة: $error';
  }

  @override
  String get imagePreviewTooLargeMessage =>
      'هذه الصورة كبيرة جدًا بحيث يتعذر معاينتها';

  @override
  String get imagePreviewOutOfMemoryMessage =>
      'لا توجد ذاكرة كافية لمعاينة هذه الصورة. أغلق التطبيقات الأخرى وأعد المحاولة.';

  @override
  String get invalidOrCorruptedImageMessage => 'تنسيق صورة غير صالح أو تالف.';

  @override
  String mediaViewerPlaylistPositionLabel(num current, num total) {
    return '$current من $total';
  }

  @override
  String mediaViewerPlaylistPositionScanningLabel(num current, num total) {
    return '$current من $total  ·  جارٍ الفحص…';
  }

  @override
  String get mediaViewerScanningLabel => 'جارٍ الفحص…';

  @override
  String get mediaFileDeletedMessage => 'تم حذف الملف بنجاح';

  @override
  String get mediaFileDeleteFailedMessage => 'فشل حذف الملف';

  @override
  String get mediaFileRenamedMessage => 'تمت إعادة تسمية الملف بنجاح';

  @override
  String get aboutScreenTitle => 'حول';

  @override
  String get couldNotOpenLinkMessage => 'تعذّر فتح الرابط';

  @override
  String get fileManagerSettingsTitle => 'إعدادات مدير الملفات';

  @override
  String get showMediaThumbnailsLabel => 'إظهار الصور المصغّرة للوسائط';

  @override
  String get showMediaThumbnailsDesc =>
      'عرض الصور المصغرة للصور والفيديو في عرض القائمة';

  @override
  String get showFileNamesLabel => 'إظهار أسماء الملفات';

  @override
  String get showFileNamesDesc =>
      'عرض تسميات نصية أسفل العناصر في تخطيط الشبكة';

  @override
  String get showBreadcrumbBarLabel => 'إظهار شريط المسار';

  @override
  String get showBreadcrumbBarDesc => 'شريط التنقل بالمسار أعلى المتصفح';

  @override
  String get showStatsBarLabel => 'إظهار شريط الإحصاءات';

  @override
  String get showStatsBarDesc => 'شريط معلومات عدد الملفات والمساحة الحرة';

  @override
  String get autoStartPlaylistModeLabel => 'بدء وضع قائمة التشغيل تلقائيًا';

  @override
  String get autoStartPlaylistModeDesc =>
      'البدء في وضع قائمة التشغيل عند فتح عنصر وسائط';

  @override
  String get showPlaylistCarouselLabel => 'إظهار عرض قائمة التشغيل الدائري';

  @override
  String get pauseLabel => 'إيقاف مؤقت';

  @override
  String get playLabel => 'تشغيل';

  @override
  String get emptyFolderTitle => 'مجلد فارغ';

  @override
  String get emptyFolderMessage =>
      'استخدم إجراء الإضافة لإنشاء ملفات أو الاستيراد من الجهاز.';

  @override
  String get noResultsTitle => 'لا توجد نتائج';

  @override
  String noResultsForQueryMessage(String query) {
    return 'لا يوجد في هذا المجلد ما يطابق \"$query\".';
  }

  @override
  String get playlistScrollModeMenu => 'وضع تمرير قائمة التشغيل';

  @override
  String get playlistScrollHorizontalLabel => 'أفقي';

  @override
  String get playlistScrollVerticalPageLabel => 'رأسي بالصفحات';

  @override
  String get playlistScrollVerticalContinuousLabel => 'رأسي متواصل';

  @override
  String get redoTooltip => 'إعادة';

  @override
  String get autosavingLabel => 'جارٍ الحفظ التلقائي…';

  @override
  String get savingLabel => 'جارٍ الحفظ…';

  @override
  String cameraDisconnectedError(String message) {
    return 'انقطع اتصال الكاميرا: $message';
  }

  @override
  String get unknownErrorFallback => 'خطأ غير معروف';

  @override
  String get panoramaModeWide => 'عريض';

  @override
  String get panoramaStitching => 'جارٍ دمج الصور…';

  @override
  String panoramaShotCount(int count) {
    return 'اللقطات: $count';
  }

  @override
  String get panoramaWaitingForMotionSensor => 'في انتظار مستشعر الحركة…';

  @override
  String get panoramaStartSphereHint =>
      'اضغط زر الغالق، ثم وجّه الهاتف نحو كل نقطة';

  @override
  String get panoramaStartWideHint => 'اضغط زر الغالق، ثم حرّك الهاتف بسلاسة';

  @override
  String get panoramaHoldStillHint => 'اثبت…';

  @override
  String get panoramaKeepVerticallyAlignedHint => 'حافظ على المحاذاة الرأسية';

  @override
  String get panoramaKeepLevelHint => 'أبقِ الهاتف مستويًا';

  @override
  String get panoramaAimAtDotOrHoldStillHint =>
      'وجّه نحو نقطة (أو اثبت لالتقاط الصورة)';

  @override
  String get panoramaSlowDownHint => 'أبطئ الحركة';

  @override
  String get panoramaAimAtDotHint => 'وجّه نحو نقطة';

  @override
  String panoramaFollowLineHint(String done) {
    return 'اتبع الخط — اضغط $done عند الانتهاء';
  }

  @override
  String get panoramaNoMotionSensorError =>
      'لا يحتوي هذا الجهاز على مستشعر حركة لالتقاط الصور البانورامية';

  @override
  String get panoramaRearCameraRequiredError =>
      'تتطلب الصور البانورامية استخدام الكاميرا الخلفية';

  @override
  String get panoramaNotEnoughPhotosError =>
      'الصور غير كافية. واصل التحريك قليلًا.';

  @override
  String get panoramaStitchFailedError => 'تعذّر دمج الصورة البانورامية';

  @override
  String get cameraPermissionsRequiredMessage =>
      'أذونات الكاميرا والميكروفون مطلوبة.';

  @override
  String cameraErrorMessage(String error) {
    return 'خطأ في الكاميرا: $error';
  }

  @override
  String get cameraPhotoCaptureFailedMessage => 'فشل التقاط الصورة';

  @override
  String get cameraRecordingFailedMessage => 'فشل التسجيل';

  @override
  String cameraRecordingFailedWithReasonMessage(String error) {
    return 'فشل التسجيل: $error';
  }

  @override
  String get cameraRecordingTooShortMessage =>
      'كان التسجيل قصيرًا جدًا ولا يمكن حفظه';

  @override
  String get cameraCouldNotSaveRecordingMessage => 'تعذّر حفظ التسجيل';

  @override
  String get cameraCouldNotSaveCaptureMessage =>
      'تعذّر حفظ اللقطة. ما زالت متاحة لإعادة المحاولة.';

  @override
  String get cameraNotEnoughVaultSpaceMessage =>
      'مساحة الخزنة غير كافية. حرّر بعض المساحة وأعد المحاولة.';

  @override
  String cameraCouldNotSaveRecordingWithReasonMessage(String error) {
    return 'تعذّر حفظ التسجيل: $error';
  }

  @override
  String get aboutApplicationSectionHeader => 'التطبيق';

  @override
  String get aboutTagline => 'مجاني · مفتوح المصدر · خزنة مشفّرة دون اتصال';

  @override
  String get aboutVersionTitle => 'الإصدار';

  @override
  String aboutVersionSubtitle(String version) {
    return 'الإصدار $version';
  }

  @override
  String get aboutWhatsNewTitle => 'ما الجديد';

  @override
  String get aboutWhatsNewSubtitle =>
      'الاطلاع على التغييرات الأخيرة وملاحظات الإصدار';

  @override
  String get aboutPrivacySecurityTitle => 'الخصوصية والأمان';

  @override
  String get aboutPrivacySecuritySubtitleDesktop =>
      'لا قياس عن بُعد، وفك التشفير يتم داخل الذاكرة';

  @override
  String get aboutPrivacySheetSubtitleDesktop =>
      'لا قياس عن بُعد، وفك تشفير داخل الذاكرة، وما قد يظل النظام يحتفظ به';

  @override
  String get aboutPrivacySecuritySubtitle =>
      'لا وصول للشبكة، وفك التشفير يتم داخل الذاكرة';

  @override
  String get aboutSupportedFormatsSectionHeader => 'التنسيقات المدعومة';

  @override
  String get aboutVeraCryptLuksTitle => 'VeraCrypt و LUKS1/2';

  @override
  String get aboutVeraCryptLuksSubtitle =>
      'الوحدات القياسية والمخفية، PIM مخصّص، ملفات المفاتيح، xts-plain64، Argon2id/i';

  @override
  String get aboutBitLockerTitle => 'BitLocker و BitLocker To Go';

  @override
  String get aboutBitLockerSubtitle =>
      'دعم عبارات مرور المستخدم ومفتاح الاسترداد الرقمي المكوّن من 48 رقمًا';

  @override
  String get aboutDirectoryVaultsTitle => 'خزنات المجلدات';

  @override
  String get aboutDirectoryVaultsSubtitle =>
      'Cryptomator (v7/v8 SIV_GCM و SIV_CTRMAC)، gocryptfs (v2 AES-GCM و XChaCha20 و AES-SIV)، CryFS (v0.10+، 21 خوارزمية تشفير)';

  @override
  String get aboutVhdTitle => 'الأقراص الصلبة الافتراضية (VHD / VHDX)';

  @override
  String get aboutVhdSubtitle =>
      'تحويل BAT لصور الأقراص الثابتة والديناميكية القابلة للتوسيع';

  @override
  String get aboutNativeCoreEngineSectionHeader => 'المحرك الأساسي الأصلي';

  @override
  String get aboutCompiledLibrariesTitle => 'مكتبات ++C المُجمَّعة';

  @override
  String get aboutCompiledLibrariesBody =>
      '• BoringSSL (تشفير الأجهزة ARMv8 و SHA-2)\n• libavif و libgav1 (وحدة فك ترميز صور AVIF الأصلية)\n• libarchive v3.8.9 (محرك الأرشيفات ZIP و 7-Zip و RAR و TAR)\n• ChaN FatFs v4.0.4 (FAT12/16/32 و exFAT)\n• Tuxera NTFS-3G و mkntfs المدمج\n• e2fsprogs v1.47.4 libext2fs (ext2/ext3/ext4)\n• Dislocker Virtual I/O (BitLocker FVE / To Go)\n• VeraCrypt 1.26.29 (Twofish، Serpent، Camellia، Kuznyechik، Whirlpool، Streebog، BLAKE2s، Argon2id/i)\n• ZXing-C++ v3.1.1 (مسح رموز QR)\n• cJSON v1.7.18 (بيانات وصفية لـ LUKS2 و Cryptomator)';

  @override
  String get aboutCommunitySectionHeader => 'المجتمع والمصادر المفتوحة';

  @override
  String get aboutReportIssueTitle => 'الإبلاغ عن مشكلة';

  @override
  String get aboutReportIssueSubtitle => 'وجدت خطأً؟ أرسل بلاغًا على GitHub';

  @override
  String get reportIssueSheetTitle => 'الإبلاغ عن مشكلة';

  @override
  String get reportIssueSheetSubtitle =>
      'اختر الأقرب إلى مشكلتك — يفتح نموذج GitHub معبأً مسبقًا';

  @override
  String get reportIssueBugTitle => 'الإبلاغ عن خلل';

  @override
  String get reportIssueContainerTitle => 'مشكلة في الحاوية / الخزنة';

  @override
  String get reportIssueContainerSubtitle =>
      'مشكلة في فتح القفل أو التحميل أو خاصة بتنسيق معيّن';

  @override
  String get reportIssueFeatureTitle => 'طلب ميزة';

  @override
  String get reportIssueOtherTitle => 'شيء آخر';

  @override
  String get reportIssueOtherSubtitle => 'تصفح جميع القوالب على GitHub';

  @override
  String get aboutContributorsTitle => 'المساهمون';

  @override
  String get aboutContributorsSubtitle =>
      'الأشخاص الذين ساعدوا في بناء VaultExplorer';

  @override
  String get aboutLicensesTitle => 'تراخيص المصدر المفتوح';

  @override
  String get aboutLicensesSubtitle =>
      'المكتبات الخارجية المستخدَمة في هذا التطبيق';

  @override
  String get aboutFooterMadeWithLove => 'صُنع بـ ❤ من أجل الخصوصية.';

  @override
  String aboutShareText(String url) {
    return 'VaultExplorer — خزنة مجانية ومفتوحة المصدر وتعمل دون اتصال لأجهزة Android وسطح المكتب.\n\nخزّن كلمات المرور والملاحظات والملفات داخل حاوية مشفّرة (VeraCrypt وLUKS وBitLocker وCryptomator وgocryptfs وCryFS).\n\n$url';
  }

  @override
  String get aboutShareLinkCopiedMessage =>
      'تم نسخ رابط قابل للمشاركة إلى الحافظة';

  @override
  String get aboutPrivacySheetTitle => 'الخصوصية وأمان البيانات';

  @override
  String get aboutPrivacySheetSubtitle =>
      'تصميم أمني محلي 100% دون اتصال بالشبكة';

  @override
  String get privacyPointNoNetworkTitle => 'لا حاجة للوصول إلى الشبكة';

  @override
  String get privacyPointNoNetworkBody =>
      'لا يطلب VaultExplorer إذن android.permission.INTERNET، لذا لا يمكنه استخدام أي شبكة.';

  @override
  String get privacyPointNoNetworkBodyDesktop =>
      'لا يحتوي VaultExplorer على تحليلات أو قياس عن بُعد. يصل تشغيل الوسائط إلى المشغّل المدمج عبر اتصال محلي فقط على هذا الحاسوب محمي برمز عشوائي.';

  @override
  String get privacyPointNoDiskLeaksBodyDesktop =>
      'يحدث فك التشفير وإعادة التشفير في الذاكرة. تضع إجراءات قليلة بيانات مقروءة على هذا الحاسوب: التصدير، وفتح ملف في تطبيق آخر، ومعاينة ملف من داخل أرشيف. تستخدم معاينات الأرشيف مجلدًا خاصًا لا يمكن فتحه إلا لحسابك؛ ويُفرَّغ عند قفل الخزنة أو إغلاق التطبيق. تُحفظ التعديلات الكبيرة على خزنات CryFS في الذاكرة أو في ملف مؤقت مشفّر.';

  @override
  String get privacyPointSavedVaultsTitleDesktop => 'قائمة الخزنات المحفوظة';

  @override
  String get privacyPointSavedVaultsBodyDesktop =>
      'تُحفظ أسماء ومسارات وطرق فتح الخزنات التي تختار تذكّرها في ملف مشفّر داخل مجلد بيانات التطبيق المحلية الخاص بحسابك، وليس في المستندات أو أي مجلد متزامن. فعّل «عدم حفظ قائمة الخزنات» في الإعدادات لإبقائها في الذاكرة فقط. خزّنت الإصدارات الأقدم هذه القائمة دون تشفير في المستندات؛ وإذا كان ذلك المجلد متزامنًا مع السحابة، فاحذف ملف containers_v2.json القديم من هناك.';

  @override
  String get privacyPointOsLimitsTitleDesktop =>
      'ما الذي قد يظل النظام يحتفظ به';

  @override
  String get privacyPointOsLimitsBodyDesktop =>
      'أي شيء تصدّره أو تفتحه في تطبيق آخر أو توصّله أو تنسخه إلى الخارج يخرج من حماية VaultExplorer: قد يحتفظ التطبيق المستقبِل بنسخة، وقد يحتفظ نظام التشغيل بقوائم الملفات الأخيرة وتفريغات الأعطال أو الذاكرة وآثار التثبيت. استخدم هذه الإجراءات لما تحتاج إليه فقط.';

  @override
  String get privacyPointNoDiskLeaksTitle => 'فك التشفير داخل الذاكرة';

  @override
  String get privacyPointNoDiskLeaksBody =>
      'تتم عمليات فك التشفير وإعادة التشفير في الذاكرة. العمليات القليلة التي تحتاج إلى ملف مؤقت، مثل تسجيل الفيديو أو التصدير، تحتفظ به في تخزين التطبيق الخاص وتملؤه بالأصفار عند الانتهاء.';

  @override
  String get privacyPointNoAnalyticsTitle => 'لا تحليلات ولا قياس عن بُعد';

  @override
  String get privacyPointNoAnalyticsBody =>
      'لا يوجد أي تقرير أعطال أو تتبع للاستخدام أو SDK تابع لجهة خارجية يجمع بيانات عنك أو عن جهازك.';

  @override
  String get privacyPointKeystoreTitleDesktop =>
      'تبقى الأسرار في مخزن بيانات اعتماد النظام';

  @override
  String get privacyPointKeystoreBodyDesktop =>
      'تُخزَّن كلمات المرور والمفاتيح المتذكَّرة باستخدام حماية بيانات الاعتماد في نظام التشغيل (Windows DPAPI أو حلقة مفاتيح Linux)، وليس في ملفات VaultExplorer الخاصة.';

  @override
  String get privacyPointKeystoreTitle => 'تبقى الأسرار داخل Android Keystore';

  @override
  String get privacyPointKeystoreBody =>
      'تُشفَّر كلمات المرور والأنماط المحفوظة والمفاتيح المشتقة المخزنة مؤقتًا بـ AES-GCM باستخدام مفتاح في Android Keystore (مدعوم بالعتاد حيثما أمكن).';

  @override
  String get privacyPointPosixTitle => 'تسريع POSIX والوصول إلى وحدة التخزين';

  @override
  String get privacyPointPosixBody =>
      'تُقرأ ملفات خزنات المجلدات وتُكتب مباشرةً متى أمكن، متجاوزةً طبقة SAF الأبطأ في Android.';

  @override
  String get privacyPointScreenClipboardTitle => 'حماية الشاشة والحافظة';

  @override
  String get privacyPointScreenClipboardBody =>
      'حظر معاينة مبدّل المهام، وحظر اختياري للقطات الشاشة (FLAG_SECURE)، بالإضافة إلى تعقيم تلقائي للحافظة التالفة عند تركيز النافذة. تُوسَم كلمات المرور المنسوخة من خزنة العناصر كحساسة على Android 13 فأعلى وتُمسح تلقائيًا بعد 30 ثانية إذا لم تُستخدم.';

  @override
  String get privacyPointMaskModeTitle => 'وضع التمويه';

  @override
  String get privacyPointMaskModeBody =>
      'يمكنه اختياريًا تمويه التطبيق على هيئة مدير ملفات محلي يعمل، برمز واسم مختلفين. اضغط مطولًا على العنوان لمدة ثانيتين للوصول إلى خزنتك.';

  @override
  String get privacyPointExternalLinksTitle =>
      'تُفتح الروابط الخارجية في المتصفح';

  @override
  String get privacyPointExternalLinksBody =>
      'تُفتح الروابط في متصفحك الافتراضي.';

  @override
  String get truncatedListingWarning =>
      'يتم عرض أول 50,000 عنصر — يحتوي هذا المجلد على ملفات أكثر.';

  @override
  String get masonryStyleLabel => 'تخطيط الشبكة المتدرّجة';

  @override
  String get masonryStyleRows => 'صفوف متساوية العرض';

  @override
  String get masonryStyleColumns => 'أعمدة';

  @override
  String get gridCornerStyleLabel => 'زوايا الصور المصغرة';

  @override
  String get gridCornerRoundedLabel => 'مستديرة';

  @override
  String get gridCornerSquareLabel => 'مربعة';

  @override
  String get gridSpacingLabel => 'تباعد الصور المصغرة';

  @override
  String get gridSpacingNone => 'بلا';

  @override
  String gridSpacingValue(int value) {
    return '$value dp';
  }

  @override
  String get thumbnailAutoSizeLabel => 'مطابقة حجم خلية الشبكة';

  @override
  String thumbnailQualityAutoSummary(int quality) {
    return 'حجم تلقائي · جودة $quality٪';
  }

  @override
  String thumbnailQualitySummary(int size, int quality) {
    return '$size بكسل · جودة $quality%';
  }

  @override
  String get toolbarLayoutSectionHeader => 'تخطيط شريط الأدوات';

  @override
  String get listViewOptionsSectionHeader => 'خيارات عرض القائمة';

  @override
  String get detailedListViewColumnsSectionHeader =>
      'أعمدة عرض القائمة المفصّلة';

  @override
  String get galleryGridViewSectionHeader => 'عرض شبكة المعرض';

  @override
  String get browserLayoutSectionHeader => 'تخطيط المتصفح';

  @override
  String get mediaViewerSectionHeader => 'عارض الوسائط';

  @override
  String get viewModeAction => 'وضع العرض';

  @override
  String get sortAction => 'فرز';

  @override
  String get playMediaAction => 'تشغيل الوسائط';

  @override
  String get libraryTabAlbums => 'الألبومات';

  @override
  String get libraryTabArtists => 'الفنانون';

  @override
  String get libraryTabGenres => 'الأنواع';

  @override
  String get libraryTabTracks => 'المسارات';

  @override
  String get libraryTabFolders => 'المجلدات';

  @override
  String get nowPlayingQueue => 'قائمة الانتظار';

  @override
  String get nowPlayingShuffle => 'خلط';

  @override
  String get nowPlayingRepeatOff => 'إيقاف التكرار';

  @override
  String get nowPlayingRepeatAll => 'تكرار الكل';

  @override
  String get nowPlayingRepeatOne => 'تكرار هذا المسار';

  @override
  String get nowPlayingOpenViewer => 'فتح في مشغل الوسائط';

  @override
  String get nowPlayingCollapse => 'تصغير المشغل';

  @override
  String libraryFolderCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مجلدات',
      one: 'مجلد واحد',
    );
    return '$_temp0';
  }

  @override
  String get librarySearchHint => 'البحث في الموسيقى';

  @override
  String libraryScanListing(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ملفات صوتية حتى الآن',
      one: 'ملف صوتي واحد حتى الآن',
    );
    return 'جارٍ فحص المجلدات... $_temp0';
  }

  @override
  String libraryScanReading(int read, int total) {
    return 'جارٍ قراءة الوسوم... $read من $total';
  }

  @override
  String get libraryScanStop => 'إيقاف';

  @override
  String get libraryEmptyTitle => 'لم يتم العثور على موسيقى';

  @override
  String get libraryEmptyMessage =>
      'لا توجد ملفات صوتية في هذه الخزنة، أو تعذّرت قراءة مجلداتها.';

  @override
  String get libraryNoResults => 'لا توجد نتائج تطابق بحثك';

  @override
  String get libraryUnknownArtist => 'فنان غير معروف';

  @override
  String get libraryUnknownAlbum => 'ألبوم غير معروف';

  @override
  String get libraryUnknownGenre => 'نوع غير معروف';

  @override
  String get libraryVariousArtists => 'فنانون متنوعون';

  @override
  String libraryTrackCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مسارات',
      one: 'مسار واحد',
    );
    return '$_temp0';
  }

  @override
  String libraryAlbumCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ألبومات',
      one: 'ألبوم واحد',
    );
    return '$_temp0';
  }

  @override
  String get libraryPlayAll => 'تشغيل';

  @override
  String get libraryShuffleAll => 'خلط';

  @override
  String get libraryMenuRescan => 'البحث عن تغييرات';

  @override
  String get libraryMenuRebuild => 'إعادة قراءة جميع الوسوم';

  @override
  String get libraryMenuDeleteSaved => 'حذف الفهرس المحفوظ';

  @override
  String get libraryMenuDeleteSavedDone => 'تم حذف الفهرس المحفوظ';

  @override
  String get libraryIncompleteNote =>
      'تعذّرت قراءة بعض المجلدات، لذا قد تظل الملفات المحذوفة مدرجة.';

  @override
  String libraryReadFailuresNote(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تعذر قراءة $count ملفات',
      one: 'تعذر قراءة ملف واحد',
    );
    return '$_temp0';
  }

  @override
  String get librarySortTooltip => 'فرز';

  @override
  String get librarySortTitle => 'العنوان';

  @override
  String get librarySortArtist => 'الفنان';

  @override
  String get librarySortYear => 'السنة';

  @override
  String get librarySortRecentlyAdded => 'المضاف حديثاً';

  @override
  String get librarySortName => 'الاسم';

  @override
  String get librarySortTrackCount => 'عدد المسارات';

  @override
  String get librarySortLength => 'المدة';

  @override
  String get librarySortReverse => 'ترتيب عكسي';

  @override
  String get musicModeAction => 'وضع الموسيقى';

  @override
  String get musicModeMenuFolders => 'مجلدات الموسيقى';

  @override
  String get musicModeMenuTurnOff => 'إيقاف وضع الموسيقى';

  @override
  String get libraryStorageInVault => 'تم حفظ الفهرس داخل هذه الخزينة';

  @override
  String get libraryStorageThisDevice => 'تم حفظ الفهرس مشفراً على هذا الجهاز';

  @override
  String get musicScopeMessage => 'اختر ما يجب أن يتضمنه وضع الموسيقى.';

  @override
  String get musicScopeAll => 'كل شيء في هذا الموقع';

  @override
  String get musicScopeAllHint =>
      'يفحص كل المجلدات. يكون أبطأ في المواقع الكبيرة.';

  @override
  String get musicScopeChoose => 'بعض المجلدات فقط';

  @override
  String get musicScopeAddFolder => 'إضافة مجلد';

  @override
  String get musicScopeNoFolders => 'لم يتم اختيار أي مجلدات بعد';

  @override
  String get musicScopeStart => 'بدء';

  @override
  String get musicScopePickerAdd => 'إضافة هذا المجلد';

  @override
  String get musicScopePickerEmpty => 'لا توجد مجلدات فرعية هنا';

  @override
  String get musicScopePickerRoot => 'المستوى الأعلى';

  @override
  String get musicScopeRemoveFolder => 'إزالة المجلد';

  @override
  String libraryArtistCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count فنانين',
      one: 'فنان واحد',
    );
    return '$_temp0';
  }

  @override
  String libraryGenreCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count أنواع',
      one: 'نوع واحد',
    );
    return '$_temp0';
  }

  @override
  String musicPlayPartialNote(num count, String source) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مقاطع',
      one: 'مقطع واحد',
    );
    return 'يتم تشغيل $_temp0 من $source. البقية في مواقع أخرى.';
  }

  @override
  String get musicCoverChoose => 'اختيار صورة غلاف';

  @override
  String get musicCoverRemove => 'إزالة الغلاف المخصص';

  @override
  String get musicCoverFailed => 'تعذر استخدام هذه الصورة كغلاف';

  @override
  String get musicMiniPrevious => 'السابق';

  @override
  String get musicMiniNext => 'التالي';

  @override
  String get musicMiniPlay => 'تشغيل';

  @override
  String get musicMiniPause => 'إيقاف مؤقت';

  @override
  String get musicMiniStop => 'إيقاف التشغيل';

  @override
  String containerSpaceSummary(String free, String total) {
    return '$free متاح / $total';
  }

  @override
  String volMountedSummary(int volId) {
    return 'المجلد $volId · مثبَّت';
  }

  @override
  String driveUsableCapacity(int mb) {
    return 'السعة القابلة للاستخدام للمحرك: $mb ميغابايت. يجب ألا تتجاوزها.';
  }

  @override
  String get unlockMethodManualPassword => 'كلمة مرور يدوية';

  @override
  String get unlockMethodRememberPassword => 'تذكّر كلمة المرور';

  @override
  String get unlockMethodBiometrics => 'فتح القفل بالبصمة الحيوية';

  @override
  String get unlockMethodPattern => 'فتح القفل بالنمط';

  @override
  String get unlockMethodPin => 'فتح القفل برمز PIN';

  @override
  String get unlockMethodSubtitlePassword => 'اكتب كلمة المرور في كل مرة';

  @override
  String get unlockMethodSubtitleRememberPassword =>
      'مخزَّنة بأمان في Android Keystore';

  @override
  String get unlockMethodSubtitleBiometrics =>
      'استخدم بصمة الإصبع أو الوجه لفتح القفل';

  @override
  String get unlockMethodSubtitlePattern => 'ارسم نمطًا لفتح القفل';

  @override
  String get unlockMethodSubtitlePin => 'أدخل رمز PIN لفتح القفل';

  @override
  String get videoDecoderUnavailableError =>
      'وحدة فك ترميز الفيديو غير متاحة — تعارض في برنامج ترميز الأجهزة';

  @override
  String get mediaStreamInitFailedError => 'فشلت تهيئة تدفق الوسائط';

  @override
  String get invalidAvifImage => 'صورة AVIF غير صالحة';

  @override
  String get verbImport => 'استيراد';

  @override
  String get verbImported => 'مستورَد';

  @override
  String get verbExported => 'تم التصدير';

  @override
  String get verbMoved => 'منقول';

  @override
  String get verbCopied => 'منسوخ';

  @override
  String get verbDeleted => 'محذوف';

  @override
  String get verbImporting => 'جارٍ الاستيراد';

  @override
  String get verbExporting => 'جارٍ التصدير';

  @override
  String get verbMoving => 'جارٍ النقل';

  @override
  String get verbCopying => 'جارٍ النسخ';

  @override
  String get verbDeleting => 'جارٍ الحذف';

  @override
  String fileOpItemsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عنصر',
      many: '$count عنصرًا',
      few: '$count عناصر',
      two: 'عنصران',
      one: 'عنصر واحد',
      zero: 'لا عناصر',
    );
    return '$_temp0';
  }

  @override
  String fileOpSummaryCount(num count, String verb) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عنصر $verb',
      many: '$count عنصرًا $verb',
      few: '$count عناصر $verb',
      two: 'عنصران $verb',
      one: 'عنصر واحد $verb',
      zero: 'لا عناصر $verb',
    );
    return '$_temp0';
  }

  @override
  String fileOpSummarySkipped(num count) {
    return 'تم تخطي $count';
  }

  @override
  String fileOpSummaryFailed(num count) {
    return 'فشل $count';
  }

  @override
  String get statusCancelled => 'أُلغي';

  @override
  String get statusFailed => 'فشل';

  @override
  String get statusCompleted => 'اكتمل';

  @override
  String get fileOpCheckingSpace => 'جارٍ التحقق من المساحة المتاحة…';

  @override
  String get fileOpResolvingConflicts => 'جارٍ حل التعارضات…';

  @override
  String fileOpNotEnoughSpace(String required, String free) {
    return 'لا توجد مساحة كافية — مطلوب $required، والمتاح فقط $free';
  }

  @override
  String get fileOpMoveFailed => 'فشل النقل';

  @override
  String get fileOpCopyFailed => 'فشل النسخ';

  @override
  String get fileOpDeleteFailed => 'فشل الحذف';

  @override
  String get fileOpDiskFull => 'القرص ممتلئ';

  @override
  String get fileOpImporting => 'جارٍ الاستيراد…';

  @override
  String get fileOpExporting => 'جارٍ التصدير…';

  @override
  String fileOpImportingName(String name) {
    return 'جارٍ استيراد $name…';
  }

  @override
  String fileOpExportingName(String name) {
    return 'جارٍ تصدير $name…';
  }

  @override
  String fileOpMovingName(String name) {
    return 'جارٍ نقل $name…';
  }

  @override
  String fileOpCopyingName(String name) {
    return 'جارٍ نسخ $name…';
  }

  @override
  String get fileOpDeleting => 'جارٍ الحذف…';

  @override
  String fileOpDeletingName(String name) {
    return 'جارٍ حذف $name…';
  }

  @override
  String fileOpDeletedSoFar(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تمت إزالة $count عنصر',
      many: 'تمت إزالة $count عنصرًا',
      few: 'تمت إزالة $count عناصر',
      two: 'تمت إزالة عنصرين',
      one: 'تمت إزالة عنصر واحد',
      zero: 'لم تتم إزالة عناصر',
    );
    return '$_temp0';
  }

  @override
  String get searchInSubfoldersHint => 'البحث في جميع المجلدات الفرعية…';

  @override
  String get deepSearchEnabledTooltip =>
      'جارٍ البحث في المجلدات الفرعية — اضغط للبحث في المجلد الحالي فقط';

  @override
  String get deepSearchDisabledTooltip =>
      'جارٍ البحث في المجلد الحالي — اضغط للبحث في المجلدات الفرعية';

  @override
  String get filterAction => 'تصفية';

  @override
  String get bookmarkAction => 'إضافة إلى المفضلة';

  @override
  String get unbookmarkAction => 'إزالة من المفضلة';

  @override
  String get bookmarkSelectedAction => 'إضافة المحدد إلى المفضلة';

  @override
  String get unbookmarkSelectedAction => 'إزالة المحدد من المفضلة';

  @override
  String bookmarkedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تمت إضافة $count عنصر إلى المفضلة',
      many: 'تمت إضافة $count عنصرًا إلى المفضلة',
      few: 'تمت إضافة $count عناصر إلى المفضلة',
      two: 'تمت إضافة عنصرين إلى المفضلة',
      one: 'تمت إضافة عنصر واحد إلى المفضلة',
      zero: 'لم تتم إضافة عناصر إلى المفضلة',
    );
    return '$_temp0';
  }

  @override
  String unbookmarkedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تمت إزالة $count عنصر من المفضلة',
      many: 'تمت إزالة $count عنصرًا من المفضلة',
      few: 'تمت إزالة $count عناصر من المفضلة',
      two: 'تمت إزالة عنصرين من المفضلة',
      one: 'تمت إزالة عنصر واحد من المفضلة',
      zero: 'لم تتم إزالة عناصر من المفضلة',
    );
    return '$_temp0';
  }

  @override
  String get showBookmarkBarLabel => 'إظهار شريط المفضلة';

  @override
  String get showBookmarkBarDesc =>
      'عرض العناصر المفضّلة في شريط أو لوحة جانبية للمفضلة';

  @override
  String get bookmarkBarSectionHeader => 'شريط المفضلة';

  @override
  String get noBookmarksYet => 'لا توجد عناصر في المفضلة بعد';

  @override
  String get reorderBookmarksTitle => 'إعادة ترتيب المفضلة';

  @override
  String get drawerBookmarksSectionTitle => 'المفضلة';

  @override
  String get openAction => 'فتح';

  @override
  String get bookmarkTargetMissing =>
      'العنصر المضاف إلى المفضلة لم يعد موجودًا';

  @override
  String get navBarVaultsLabel => 'الخزنات';

  @override
  String get navBarToolsLabel => 'الأدوات';

  @override
  String get toolsSearchHint => 'ابحث في الأدوات…';

  @override
  String get toolsSectionContainerUtilities => 'أدوات الحاوية المساعدة';

  @override
  String get toolsSectionFileCryptography => 'تشفير الملفات';

  @override
  String get toolsSectionStorageDiagnostics => 'التخزين والتشخيص';

  @override
  String get toolContainerSplitterTitle => 'التقسيم والدمج';

  @override
  String get toolContainerSplitterSubtitle =>
      'تقسيم حاوية إلى أجزاء، أو دمجها مرة أخرى';

  @override
  String get toolContainerRepairTitle => 'الفحص والإصلاح';

  @override
  String get toolContainerRepairSubtitle =>
      'تشخيص مشكلات الرأس أو نظام الملفات';

  @override
  String get toolSingleFileCryptoTitle => 'تشفير / فك تشفير الملفات';

  @override
  String get toolSingleFileCryptoSubtitle =>
      'حماية ملف واحد أو أكثر دون حاوية كاملة';

  @override
  String get toolStorageAnalyzerTitle => 'محلل التخزين';

  @override
  String get toolStorageAnalyzerSubtitle =>
      'اعرف ما الذي يشغل مساحة في التخزين المحلي أو في خزنة مركّبة.';

  @override
  String get toolDuplicateFinderTitle => 'أداة العثور على الملفات المكررة';

  @override
  String get toolDuplicateFinderSubtitle =>
      'العثور على الملفات المكررة المطابقة بايتًا بايت وإزالتها لاستعادة المساحة';

  @override
  String get toolHashVerifierTitle =>
      'أداة التحقق من المجموع الاختباري والتجزئة للملفات';

  @override
  String get toolHashVerifierSubtitle =>
      'تحقق من أن الملفات الكبيرة لم تتلف باستخدام مجاميع MD5/SHA الاختبارية';

  @override
  String get hashVerifierModeCompute => 'حساب';

  @override
  String get hashVerifierModeVerify => 'تحقق';

  @override
  String get hashVerifierSelectSourceTitle => 'اختيار مصدر الملف';

  @override
  String get hashVerifierAlgorithmsLabel => 'الخوارزميات';

  @override
  String get hashVerifierNoAlgorithmSelected => 'اختر خوارزمية واحدة على الأقل';

  @override
  String get hashVerifierFilesLabel => 'الملفات المطلوب تجزئتها';

  @override
  String hashVerifierComputeButton(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'حساب $count تجزئة',
      one: 'حساب التجزئة',
    );
    return '$_temp0';
  }

  @override
  String hashVerifierBatchProgressLabel(Object current, Object total) {
    return 'الملف $current من $total';
  }

  @override
  String get hashVerifierCancelledMessage => 'أُلغي.';

  @override
  String hashVerifierComputeErrorsMessage(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'فشلت تجزئة $count ملف',
      many: 'فشلت تجزئة $count ملفًا',
      few: 'فشلت تجزئة $count ملفات',
      two: 'فشلت تجزئة ملفين',
      one: 'فشلت تجزئة ملف واحد',
      zero: 'لم يفشل أي ملف',
    );
    return '$_temp0';
  }

  @override
  String get hashVerifierCopiedMessage => 'تم النسخ إلى الحافظة';

  @override
  String get hashVerifierExportManifestButton => 'التصدير كقائمة بيانات';

  @override
  String get hashVerifierExportAlgorithmLabel => 'خوارزمية قائمة البيانات';

  @override
  String hashVerifierExportSuccessMessage(Object path) {
    return 'تم الحفظ في $path';
  }

  @override
  String hashVerifierExportFailedMessage(Object error) {
    return 'فشل التصدير: $error';
  }

  @override
  String get hashVerifierLoadManifestButton => 'تحميل قائمة البيانات';

  @override
  String get hashVerifierChangeManifestButton => 'تغيير';

  @override
  String get hashVerifierManifestLabel => 'ملف قائمة البيانات';

  @override
  String hashVerifierManifestEntryCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count إدخال',
      many: '$count إدخالًا',
      few: '$count إدخالات',
      two: 'إدخالان',
      one: 'إدخال واحد',
      zero: 'لا إدخالات',
    );
    return '$_temp0';
  }

  @override
  String get hashVerifierAutoAddFolderButton =>
      'إضافة جميع الملفات من هذا المجلد';

  @override
  String get hashVerifierAddFilesToVerifyButton => 'إضافة ملفات للتحقق منها';

  @override
  String get hashVerifierVerifyAllButton => 'التحقق من الكل';

  @override
  String hashVerifierVerifyProgressLabel(Object current, Object total) {
    return 'جارٍ التحقق من الملف $current من $total';
  }

  @override
  String hashVerifierSummaryMessage(
    Object ok,
    Object mismatch,
    Object missing,
  ) {
    return '$ok مطابقة، $mismatch غير مطابقة، $missing مفقودة';
  }

  @override
  String get hashVerifierStatusMatch => 'متطابق';

  @override
  String get hashVerifierStatusMismatch => 'غير متطابق';

  @override
  String get hashVerifierStatusMissing => 'الملف غير مُضاف';

  @override
  String get hashVerifierStatusPending => 'لم يتم التحقق بعد';

  @override
  String get hashVerifierExpectedLabel => 'المتوقَّع';

  @override
  String get hashVerifierActualLabel => 'الفعلي';

  @override
  String hashVerifierExtraFilesLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ملف إضافي غير مدرج في قائمة البيانات',
      many: '$count ملفًا إضافيًا غير مدرج في قائمة البيانات',
      few: '$count ملفات إضافية غير مدرجة في قائمة البيانات',
      two: 'ملفان إضافيان غير مدرجين في قائمة البيانات',
      one: 'ملف إضافي واحد غير مدرج في قائمة البيانات',
      zero: 'لا ملفات إضافية غير مدرجة في قائمة البيانات',
    );
    return '$_temp0';
  }

  @override
  String get hashVerifierNoManifestLoadedMessage =>
      'حمّل ملف قائمة بيانات للبدء';

  @override
  String get hashVerifierManifestParseEmptyMessage =>
      'لم يتم العثور على إدخالات مجموع اختباري في هذا الملف';

  @override
  String hashVerifierLoadManifestFailedMessage(Object error) {
    return 'تعذّرت قراءة قائمة البيانات: $error';
  }

  @override
  String hashVerifierAutoAddedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تمت إضافة $count ملف من مجلد الخزنة',
      many: 'تمت إضافة $count ملفًا من مجلد الخزنة',
      few: 'تمت إضافة $count ملفات من مجلد الخزنة',
      two: 'تمت إضافة ملفين من مجلد الخزنة',
      one: 'تمت إضافة ملف واحد من مجلد الخزنة',
      zero: 'لم يتم العثور على ملفات جديدة',
    );
    return '$_temp0';
  }

  @override
  String get hashVerifierModeVault => 'الخزنة';

  @override
  String get hashVerifierVaultPickerLabel => 'الخزنة';

  @override
  String get hashVerifierVaultNoVaultsMessage => 'لا توجد خزنات مثبَّتة حاليًا';

  @override
  String get hashVerifierCheckEntireVaultButton => 'فحص الخزنة بالكامل';

  @override
  String get hashVerifierVaultScanningLabel => 'جارٍ فحص الخزنة…';

  @override
  String hashVerifierVaultFilesDiscoveredLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم اكتشاف $count ملف',
      many: 'تم اكتشاف $count ملفًا',
      few: 'تم اكتشاف $count ملفات',
      two: 'تم اكتشاف ملفين',
      one: 'تم اكتشاف ملف واحد',
      zero: 'لم يتم اكتشاف ملفات بعد',
    );
    return '$_temp0';
  }

  @override
  String get hashVerifierVaultConfirmTitle => 'فحص الخزنة بالكامل؟';

  @override
  String hashVerifierVaultConfirmFilesLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ملف',
      many: '$count ملفًا',
      few: '$count ملفات',
      two: 'ملفان',
      one: 'ملف واحد',
      zero: 'لا ملفات',
    );
    return '$_temp0';
  }

  @override
  String get hashVerifierVaultStartButton => 'بدء الفحص';

  @override
  String hashVerifierVaultHashingProgressLabel(Object current, Object total) {
    return 'جارٍ الفحص $current / $total';
  }

  @override
  String get hashVerifierVaultCompleteTitle => 'اكتمل فحص الخزنة';

  @override
  String hashVerifierVaultCompleteFilesLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم فحص $count ملف',
      many: 'تم فحص $count ملفًا',
      few: 'تم فحص $count ملفات',
      two: 'تم فحص ملفين',
      one: 'تم فحص ملف واحد',
      zero: 'لم يتم فحص ملفات',
    );
    return '$_temp0';
  }

  @override
  String hashVerifierVaultCompleteBytesLabel(Object size) {
    return 'تمت معالجة $size';
  }

  @override
  String hashVerifierVaultCompleteSucceededLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count نجاح',
      many: '$count نجاحًا',
      few: '$count نجاحات',
      two: 'نجاحان',
      one: 'نجاح واحد',
      zero: 'لا نجاحات',
    );
    return '$_temp0';
  }

  @override
  String hashVerifierVaultCompleteFailedLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count فشل',
      many: '$count حالة فشل',
      few: '$count حالات فشل',
      two: 'فشلان',
      one: 'فشل واحد',
      zero: '0 فشل',
    );
    return '$_temp0';
  }

  @override
  String hashVerifierVaultElapsedLabel(Object time) {
    return 'الوقت المنقضي: $time';
  }

  @override
  String get hashVerifierVaultCancelledMessage => 'تم إلغاء فحص الخزنة.';

  @override
  String hashVerifierVaultFailedMessage(Object error) {
    return 'فشل فحص الخزنة: $error';
  }

  @override
  String get hashVerifierVaultNewCheckButton => 'فحص جديد';

  @override
  String get hashVerifierVaultActionComputeTitle => 'حساب الخزنة بالكامل';

  @override
  String get hashVerifierVaultActionVerifyTitle => 'التحقق من الخزنة بالكامل';

  @override
  String get hashVerifierVaultVerifyRequiresVaultManifestMessage =>
      'يتطلب التحقق من خزنة كاملة بيانًا (manifest) من داخل خزنة.';

  @override
  String get duplicateFinderTargetLabel => 'الخزنة المستهدفة';

  @override
  String get duplicateFinderTargetAllVaults => 'جميع الخزنات المفتوحة';

  @override
  String get duplicateFinderStartScan => 'بدء الفحص';

  @override
  String get duplicateFinderCancelScan => 'إلغاء الفحص';

  @override
  String get duplicateFinderRescan => 'إعادة الفحص';

  @override
  String get duplicateFinderScanningStage1 =>
      'المرحلة 1: الفهرسة والتجميع حسب الحجم...';

  @override
  String get duplicateFinderScanningStage2 =>
      'المرحلة 2: فحص رؤوس الملفات الجزئية...';

  @override
  String get duplicateFinderScanningStage3 =>
      'المرحلة 3: التحقق من تجزئات البايتات الكاملة...';

  @override
  String get duplicateFinderNoDuplicatesTitle =>
      'لم يتم العثور على ملفات مكررة';

  @override
  String get duplicateFinderNoDuplicatesMessage =>
      'لا توجد ملفات مكررة — جميع الملفات التي تم فحصها فريدة.';

  @override
  String get duplicateFinderSelectRedundant => 'تحديد النسخ الزائدة';

  @override
  String get duplicateFinderSelectAll => 'تحديد الكل';

  @override
  String get duplicateFinderOriginalLabel => 'الأصل';

  @override
  String get duplicateFinderDuplicateLabel => 'مكرر';

  @override
  String get duplicateFinderConfirmDeleteTitle => 'حذف الملفات المكررة؟';

  @override
  String get duplicateFinderSearchHint =>
      'البحث عن التكرارات حسب اسم الملف أو المسار...';

  @override
  String get toolNotImplementedYetMessage =>
      'غير متاح بعد — سيصل في تحديث قادم.';

  @override
  String get splitJoinModeSplit => 'تقسيم';

  @override
  String get splitJoinModeJoin => 'دمج';

  @override
  String get splitSourceFileLabel => 'الملف المصدر';

  @override
  String get splitChunkSizeLabel => 'حجم الجزء';

  @override
  String get splitChunkSizeCustomLabel => 'حجم مخصص (ميغابايت)';

  @override
  String get splitChunkSizeFourMb => '4 ميغابايت';

  @override
  String get splitChunkSizeCloud8mb => '8 ميغابايت';

  @override
  String get splitChunkSizeCloud32mb => '32 ميغابايت';

  @override
  String get splitChunkSizeCloud => '100 ميغابايت';

  @override
  String get splitChunkSizeFat32 => '2 غيغابايت';

  @override
  String get splitChunkSizeFourGb => '4 غيغابايت';

  @override
  String get splitChunkSizeCustom => 'مخصص';

  @override
  String get splitContainerButton => 'تقسيم الحاوية';

  @override
  String get joinFirstPartLabel => 'الجزء الأول';

  @override
  String get joinOutputFileNameLabel => 'اسم ملف الإخراج';

  @override
  String get joinContainerButton => 'دمج الملفات';

  @override
  String get chooseFileButton => 'اختيار ملف';

  @override
  String get chooseFolderButton => 'اختيار مجلد';

  @override
  String get noFileSelectedLabel => 'لم يتم اختيار ملف';

  @override
  String get noFolderSelectedLabel => 'لم يتم اختيار مجلد';

  @override
  String splitJoinOperationProgress(String done, String total) {
    return '$done / $total';
  }

  @override
  String get splitContainerSuccessMessage => 'تم تقسيم الحاوية بنجاح';

  @override
  String get joinContainerSuccessMessage => 'تم دمج الملفات بنجاح';

  @override
  String get cryptoDirectionEncrypt => 'تشفير';

  @override
  String get cryptoDirectionDecrypt => 'فك التشفير';

  @override
  String get singleFileCryptoInputFileLabel => 'ملفات الإدخال';

  @override
  String get singleFileCryptoCipherLabel => 'الشيفرة';

  @override
  String get singleFileCryptoDeleteOriginalLabel =>
      'حذف الملفات الأصلية بعد التشفير';

  @override
  String get agePassphraseOnly =>
      'ملفات age محمية بعبارة مرور فقط. لا يمكن استخدام ملفات المفاتيح.';

  @override
  String get ageNotPassphraseError =>
      'ملف age هذا مشفّر بمفتاح عام وليس بعبارة مرور، لذا لا يمكن فتحه هنا.';

  @override
  String get ageWorkFactorError =>
      'عامل العمل لكلمة المرور في ملف age هذا أعلى مما يدعمه هذا التطبيق.';

  @override
  String get qrBackupButton => 'نسخة ورقية (QR / PDF)';

  @override
  String get qrBackupTitle => 'نسخة ورقية';

  @override
  String get qrBackupHint =>
      'يحتوي هذا الرمز على الملف المشفّر وليس على عبارة المرور. احفظه أو اطبعه، واحتفظ بعبارة المرور في مكان آخر.';

  @override
  String get qrBackupFailedError =>
      'تعذّر إنشاء رمز QR. يتّسع الرمز لنحو 1.9 KiB كحدّ أقصى، لذا قد يكون الملف كبيرًا جدًا.';

  @override
  String get qrNotAgeError => 'رمز QR هذا لا يحتوي على ملف age.';

  @override
  String get cryptoAddTextButton => 'إضافة نص';

  @override
  String get cryptoPasteTextButton => 'لصق نص';

  @override
  String get cryptoTextFieldLabel => 'النص المراد تشفيره';

  @override
  String get cryptoPasteFieldLabel => 'النص المشفَّر';

  @override
  String get cryptoTextNameLabel => 'الاسم';

  @override
  String get cryptoRemoveTextTooltip => 'إزالة النص';

  @override
  String get cryptoTextMemoryNote =>
      'يبقى في الذاكرة. لا تُحفظ إلا النتيجة المشفَّرة.';

  @override
  String cryptoItemsSelectedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم تحديد $count عنصر',
      many: 'تم تحديد $count عنصرًا',
      few: 'تم تحديد $count عناصر',
      two: 'تم تحديد عنصرين',
      one: 'تم تحديد عنصر واحد',
    );
    return '$_temp0';
  }

  @override
  String get cryptoEncryptTextButton => 'تشفير النص';

  @override
  String get cryptoDecryptTextButton => 'فك تشفير النص';

  @override
  String cryptoEncryptItemsButton(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تشفير $count عنصر',
      many: 'تشفير $count عنصرًا',
      few: 'تشفير $count عناصر',
      two: 'تشفير عنصرين',
      one: 'تشفير عنصر واحد',
    );
    return '$_temp0';
  }

  @override
  String cryptoDecryptItemsButton(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'فك تشفير $count عنصر',
      many: 'فك تشفير $count عنصرًا',
      few: 'فك تشفير $count عناصر',
      two: 'فك تشفير عنصرين',
      one: 'فك تشفير عنصر واحد',
    );
    return '$_temp0';
  }

  @override
  String get cryptoShowOnScreenLabel => 'العرض على الشاشة دون حفظ';

  @override
  String get cryptoDecryptAndShowButton => 'فك التشفير والعرض';

  @override
  String get cryptoEmptyTextError => 'اكتب نصًا أو الصقه أولًا.';

  @override
  String get cryptoNotArmoredError =>
      'هذه ليست كتلة نص age كاملة. أدرج سطرَي BEGIN و END معًا.';

  @override
  String get cryptoViewTooLargeError =>
      'أكبر من أن يُعرض على الشاشة. أوقف «العرض على الشاشة» لحفظه كملف.';

  @override
  String get cryptoCopiedMessage => 'تم النسخ';

  @override
  String cryptoPaperSizeFits(Object size, Object max) {
    return '$size من $max بايت: يتسع في نسخة ورقية';
  }

  @override
  String cryptoPaperSizeOver(Object size, Object max) {
    return '$size من $max بايت: أطول مما تتسع له نسخة ورقية';
  }

  @override
  String get cryptoCipherNoteVxenc =>
      'يُفتح في VaultExplorer فقط. يمكن استخدام ملفات المفاتيح.';

  @override
  String get cryptoCipherNoteAesCrypt =>
      'تنسيق AES Crypt ‏(.aes). يمكن لتطبيقات AES Crypt الأخرى فتحه إذا لم تستخدم ملفات مفاتيح.';

  @override
  String get cryptoCipherNoteAge =>
      'تنسيق age القياسي: يُفتح أيضًا بأدوات age و rage وغيرها. يمكن طباعته كنسخة ورقية.';

  @override
  String get paperBackupTitleLabel => 'العنوان';

  @override
  String get paperBackupNotesLabel => 'ملاحظات';

  @override
  String get paperBackupClearTextWarning =>
      'يُطبع العنوان والملاحظات دون تشفير. لا تكتب فيهما السر أو عبارة المرور.';

  @override
  String get paperBackupDefaultTitle => 'نسخة احتياطية لنص مشفَّر';

  @override
  String get paperBackupCopyText => 'نسخ النص';

  @override
  String get paperBackupSaveImage => 'حفظ PNG';

  @override
  String get paperBackupSavePdf => 'حفظ PDF';

  @override
  String get paperBackupPdfSaved => 'تم حفظ ملف PDF';

  @override
  String get paperBackupInstructions =>
      'للاستعادة: امسح الرمز باستخدام VaultExplorer (فك التشفير ثم مسح رمز الاستجابة السريعة)، أو اكتب الكتلة أدناه في ملف نصي كما طُبعت تمامًا. افتحه بعبارة المرور في VaultExplorer أو بأداة age:‏ age -d backup.age';

  @override
  String singleFileCryptoEncryptButton(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تشفير $count ملف',
      many: 'تشفير $count ملفًا',
      few: 'تشفير $count ملفات',
      two: 'تشفير الملفين',
      one: 'تشفير الملف',
    );
    return '$_temp0';
  }

  @override
  String singleFileCryptoDecryptButton(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'فك تشفير $count ملف',
      many: 'فك تشفير $count ملفًا',
      few: 'فك تشفير $count ملفات',
      two: 'فك تشفير الملفين',
      one: 'فك تشفير الملف',
    );
    return '$_temp0';
  }

  @override
  String singleFileCryptoSuccessMessage(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم — $count ملف تمت معالجته',
      one: 'تم',
    );
    return '$_temp0';
  }

  @override
  String singleFileCryptoPartialFailureMessage(
    Object succeeded,
    Object total,
    Object failed,
  ) {
    return 'تمت معالجة $succeeded من $total ملفًا — فشل $failed';
  }

  @override
  String get singleFileCryptoAddFilesButton => 'إضافة ملفات';

  @override
  String get singleFileCryptoClearFilesButton => 'مسح';

  @override
  String singleFileCryptoFilesQueuedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم تحديد $count ملف',
      many: 'تم تحديد $count ملفًا',
      few: 'تم تحديد $count ملفات',
      two: 'تم تحديد ملفين',
      one: 'تم تحديد ملف واحد',
      zero: 'لم يتم تحديد ملفات',
    );
    return '$_temp0';
  }

  @override
  String singleFileCryptoBatchProgressLabel(Object current, Object total) {
    return 'الملف $current من $total';
  }

  @override
  String get repairTargetStepTitle => 'اختيار هدف';

  @override
  String get repairTargetUnmountedFileOption => 'ملف غير مثبَّت';

  @override
  String get repairTargetUnmountedFileSubtitle =>
      'استعادة رأس النسخة الاحتياطية على حاوية لم تفتحها';

  @override
  String get repairTargetMountedVolumeSubtitle =>
      'تشغيل فحص لنظام الملفات على خزنة مفتوحة بالفعل';

  @override
  String get repairNoMountedVolumes => 'لا توجد خزنات مثبَّتة حاليًا';

  @override
  String get repairScanButton => 'تشغيل الفحص التشخيصي';

  @override
  String get repairDiagnosisHealthy => 'لم يتم العثور على مشكلات';

  @override
  String get repairDiagnosisHeaderCorrupted => 'الرأس تالف';

  @override
  String get repairDiagnosisFilesystemDirty =>
      'نظام الملفات غير سليم / إلغاء تحميل غير نظيف';

  @override
  String get repairRestoreBackupHeaderButton => 'استعادة رأس النسخة الاحتياطية';

  @override
  String get repairRunFilesystemCheckButton => 'تشغيل فحص وإصلاح نظام الملفات';

  @override
  String get repairActionSucceededMessage => 'اكتمل الإصلاح بنجاح';

  @override
  String get repairActionFailedMessage => 'لم ينجح إجراء الإصلاح';

  @override
  String get storageAnalyzerTargetLabel => 'الوحدة';

  @override
  String get storageAnalyzerNoTargetsTitle => 'لا يوجد ما يمكن تحليله';

  @override
  String get storageAnalyzerNoTargetsMessage =>
      'افتح التخزين المحلي أو حمّل خزنة أولًا.';

  @override
  String storageAnalyzerUsedOfTotal(String used, String total) {
    return '$used من $total مستخدَمة';
  }

  @override
  String get storageAnalyzerBreakdownHeader => 'حسب نوع الملف';

  @override
  String get storageAnalyzerScanningMessage => 'جارٍ فحص الوحدة…';

  @override
  String storageAnalyzerScanTruncatedNotice(String count) {
    return 'توقف الفحص بعد $count ملف — قد تكون النتائج غير مكتملة.';
  }

  @override
  String get storageAnalyzerNoFilesFound => 'لم يتم العثور على ملفات';

  @override
  String get storageCategoryImages => 'الصور';

  @override
  String get storageCategoryVideos => 'الفيديوهات';

  @override
  String get storageCategoryAudio => 'الصوت';

  @override
  String get storageCategoryArchives => 'الأرشيفات';

  @override
  String get storageAnalyzerTabMap => 'المخطط';

  @override
  String get storageAnalyzerTabFolders => 'المجلدات';

  @override
  String get storageAnalyzerTabTypes => 'الأنواع';

  @override
  String get storageAnalyzerTabCleanup => 'تنظيف';

  @override
  String storageAnalyzerFreeSpace(String free) {
    return '$free فارغ';
  }

  @override
  String storageAnalyzerFileCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ملفات',
      one: 'ملف واحد',
    );
    return '$_temp0';
  }

  @override
  String storageAnalyzerItemCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عناصر',
      one: 'عنصر واحد',
    );
    return '$_temp0';
  }

  @override
  String storageAnalyzerContentSize(String size) {
    return 'محتوى الخزنة: $size';
  }

  @override
  String storageAnalyzerScanProgress(String files, String size) {
    return '$files ملفات · $size حتى الآن';
  }

  @override
  String get storageAnalyzerPartialNotice =>
      'تعذّرت قراءة بعض المجلدات بالكامل، لذا قد تكون الإجماليات أقل من الواقع.';

  @override
  String get storageAnalyzerStaleNotice =>
      'تم تعديل وحدة التخزين هذه منذ آخر فحص.';

  @override
  String get storageAnalyzerUpOneLevel => 'مستوى للأعلى';

  @override
  String get storageAnalyzerEmptyFolder => 'هذا المجلد فارغ.';

  @override
  String get storageAnalyzerMapHint =>
      'اضغط على مجلد لفتحه. اضغط مطولاً للتحديد.';

  @override
  String get storageAnalyzerSortFiles => 'عدد الملفات';

  @override
  String get storageAnalyzerAllTypes => 'جميع الأنواع';

  @override
  String storageAnalyzerLargestOfType(String type) {
    return 'أكبر الملفات · $type';
  }

  @override
  String get storageAnalyzerCleanupHeader => 'اقتراحات';

  @override
  String get storageAnalyzerCleanupLarge => 'ملفات كبيرة';

  @override
  String get storageAnalyzerCleanupStale => 'لم يتم تعديلها منذ أكثر من عام';

  @override
  String get storageAnalyzerCleanupTemp => 'ملفات مؤقتة وغير ضرورية';

  @override
  String get storageAnalyzerCleanupEmpty => 'مجلدات فارغة';

  @override
  String get storageAnalyzerCleanupReview => 'مراجعة';

  @override
  String get storageAnalyzerCleanupNothing =>
      'لا توجد ملفات واضحة للتنظيف. وحدة التخزين هذه مرتبة.';

  @override
  String get storageAnalyzerBiggestFiles => 'أكبر الملفات';

  @override
  String get storageAnalyzerBiggestFilesSubtitle =>
      'استعرض أكبر الملفات في وحدة التخزين هذه';

  @override
  String get storageAnalyzerAllSuggestions => 'جميع الاقتراحات';

  @override
  String storageAnalyzerSelectedSummary(int count, String size) {
    return 'تم تحديد $count · $size';
  }

  @override
  String storageAnalyzerDeleteFilesMessage(String size) {
    return 'يحذف العناصر المحددة نهائيًا ويحرر $size. لا يمكن التراجع.';
  }

  @override
  String storageAnalyzerDeleteFoldersMessage(String files, String size) {
    return 'يحذف العناصر المحددة نهائيًا ($files ملفًا، بما في ذلك محتويات المجلدات) ويحرر $size. لا يمكن التراجع.';
  }

  @override
  String storageAnalyzerDeleteDone(String size) {
    return 'تم توفير $size';
  }

  @override
  String storageAnalyzerDeletePartial(
    String deleted,
    String failed,
    String size,
  ) {
    return 'تم حذف $deleted، ولكن تعذر حذف $failed. تم توفير $size.';
  }

  @override
  String get storageAnalyzerDeleteNone => 'لم يتم حذف أي شيء.';

  @override
  String get storageAnalyzerDeleteError => 'تعذر حذف العناصر المحددة.';

  @override
  String get storageAnalyzerRescanFolder => 'إعادة فحص هذا المجلد';

  @override
  String get storageAnalyzerSelectAction => 'تحديد';

  @override
  String get storageAnalyzerSelectAllHere => 'تحديد الكل في هذا المجلد';

  @override
  String get storageAnalyzerOpenFolder => 'فتح المجلد';

  @override
  String get keyfilePassphraseGeneratorTitle =>
      'مولّد ملفات المفاتيح وعبارات المرور';

  @override
  String get keyfilePassphraseGeneratorSubtitle =>
      'توليد عبارات مرور Diceware وكلمات مرور مخصصة وملفات مفاتيح عالية العشوائية';

  @override
  String get tabPassphrase => 'عبارة المرور';

  @override
  String get tabKeyfile => 'ملف المفتاح';

  @override
  String get modeDiceware => 'عبارة مرور Diceware';

  @override
  String get modeCustomPassword => 'كلمة مرور مخصصة';

  @override
  String get keyfileTypeBinary => 'ملف مفتاح ثنائي (.key)';

  @override
  String get keyfileTypeImage => 'ملف مفتاح صورة ضوضاء (.png)';

  @override
  String get copyPassphraseSuccess => 'تم نسخ عبارة المرور إلى الحافظة الحساسة';

  @override
  String get copyFingerprintSuccess => 'تم نسخ بصمة SHA-256 إلى الحافظة';

  @override
  String get saveKeyfileToVault => 'الحفظ في خزنة مثبَّتة';

  @override
  String get exportKeyfileToStorage => 'التصدير إلى تخزين الجهاز';

  @override
  String get keyfileNoOpenVaultsMessage =>
      'لا توجد خزنات مفتوحة متاحة. يرجى تحميل خزنة أولاً.';

  @override
  String get keyfileSelectDestinationVaultTitle => 'اختيار خزنة الوجهة';

  @override
  String keyfileVolumeIdLabel(Object volId) {
    return 'معرّف الوحدة: $volId';
  }

  @override
  String keyfileExportSuccessMessage(Object path) {
    return 'تم تصدير ملف المفتاح إلى $path';
  }

  @override
  String keyfileSavedToVaultMessage(Object vaultName, Object path) {
    return 'تم حفظ ملف المفتاح في $vaultName: $path';
  }

  @override
  String get keyfileWriteFailedMessage => 'فشلت كتابة ملف المفتاح إلى الخزنة';

  @override
  String keyfileSaveErrorMessage(Object error) {
    return 'خطأ أثناء الحفظ في الخزنة: $error';
  }

  @override
  String get passphraseGeneratedSecretLabel => 'السر المُولَّد';

  @override
  String get copyToClipboardTooltip => 'نسخ إلى الحافظة';

  @override
  String get generateNewTooltip => 'توليد جديد';

  @override
  String get passphraseStrengthWeak => 'ضعيفة';

  @override
  String get passphraseStrengthGood => 'جيدة';

  @override
  String get passphraseStrengthStrong => 'قوية';

  @override
  String get passphraseStrengthUnbreakable => 'غير قابلة للكسر';

  @override
  String get passphraseCrackTimeInstant => 'أقل من ثانية واحدة';

  @override
  String get passphraseCrackTimeShort => 'بضعة أيام / أشهر';

  @override
  String get passphraseCrackTimeCenturies => 'عدة قرون';

  @override
  String get passphraseCrackTimeMillionsOfYears => 'ملايين السنين';

  @override
  String passphraseStrengthLabel(Object label) {
    return 'القوة: $label';
  }

  @override
  String passphraseEntropyBitsLabel(Object bits) {
    return 'إنتروبيا $bits بت';
  }

  @override
  String passphraseCrackTimeLabel(Object crackTime) {
    return 'الوقت المقدَّر للكسر: $crackTime';
  }

  @override
  String get dicewareOptionsTitle => 'خيارات EFF Diceware';

  @override
  String dicewareWordCountLabel(Object count) {
    return 'عدد الكلمات: $count كلمة';
  }

  @override
  String dicewareWordCountBitsLabel(Object bits) {
    return '$bits بت';
  }

  @override
  String dicewareWordCountSliderLabel(Object count) {
    return '$count كلمة';
  }

  @override
  String get dicewareWordSeparatorLabel => 'فاصل الكلمات';

  @override
  String get dicewareSeparatorHyphen => 'شرطة ( - )';

  @override
  String get dicewareSeparatorSpace => 'مسافة (   )';

  @override
  String get dicewareSeparatorUnderscore => 'شرطة سفلية ( _ )';

  @override
  String get dicewareSeparatorDot => 'نقطة ( . )';

  @override
  String get dicewareSeparatorSlash => 'شرطة مائلة ( / )';

  @override
  String get dicewareWordCasingLabel => 'حالة أحرف الكلمات';

  @override
  String get dicewareCasingLowercase => 'أحرف صغيرة';

  @override
  String get dicewareCasingTitleCase => 'حالة العنوان';

  @override
  String get dicewareCasingUppercase => 'أحرف كبيرة';

  @override
  String get dicewareAppendDigitLabel => 'إضافة رقم عشوائي (0-9)';

  @override
  String get dicewareAppendSymbolLabel => 'إضافة رمز عشوائي (!@#\$%)';

  @override
  String get customPasswordOptionsTitle => 'خيارات كلمة المرور المخصصة';

  @override
  String customPasswordLengthLabel(Object length) {
    return 'الطول: $length حرفًا';
  }

  @override
  String customPasswordLengthSliderLabel(Object length) {
    return '$length حرفًا';
  }

  @override
  String get customPasswordUppercaseLabel => 'أحرف كبيرة (A-Z)';

  @override
  String get customPasswordLowercaseLabel => 'أحرف صغيرة (a-z)';

  @override
  String get customPasswordNumbersLabel => 'أرقام (0-9)';

  @override
  String get customPasswordSymbolsLabel => 'رموز (!@#\$%^&*)';

  @override
  String get customPasswordExcludeAmbiguousLabel =>
      'استبعاد الأحرف الملتبسة (1، l، I، 0، O)';

  @override
  String get keyfileBinarySizeTitle => 'حجم ملف المفتاح الثنائي';

  @override
  String get keyfileImageResolutionTitle => 'دقة صورة الضوضاء';

  @override
  String get keyfilePresetBytes64 => '64 بايت (معيار VeraCrypt)';

  @override
  String get keyfilePresetBytes256 => '256 بايت';

  @override
  String get keyfilePresetBytes2048 => '2 كيلوبايت';

  @override
  String get keyfilePresetBytes64kb => '64 كيلوبايت';

  @override
  String get keyfilePresetBytes1mb => '1 ميغابايت (الحد الأقصى)';

  @override
  String get keyfilePresetRes64 => '64×64 بكسل (~16 كيلوبايت)';

  @override
  String get keyfilePresetRes256 => '256×256 بكسل (~256 كيلوبايت)';

  @override
  String get keyfilePresetRes512 => '512×512 بكسل (~1 ميغابايت)';

  @override
  String get keyfileGenerateNewTooltip => 'توليد ملف مفتاح جديد';

  @override
  String keyfileSizeLabel(Object size) {
    return 'الحجم: $size';
  }

  @override
  String get keyfileFingerprintLabel => 'بصمة SHA-256';

  @override
  String get keyfileCopyFingerprintTooltip => 'نسخ البصمة';

  @override
  String get duplicateFinderNoVaultsTitle => 'لا توجد خزنات مثبَّتة';

  @override
  String get duplicateFinderNoVaultsMessage =>
      'حمّل خزنة واحدة على الأقل لفحص الملفات المكررة.';

  @override
  String duplicateFinderConfirmDeleteMessage(Object count, Object size) {
    return 'حذف $count ملف(ات) مكررة ($size) نهائيًا من خزناتك؟ لا يمكن التراجع.';
  }

  @override
  String get duplicateFinderDeletePermanentlyButton => 'حذف نهائي';

  @override
  String duplicateFinderDeleteSuccessMessage(Object count) {
    return 'تم حذف $count ملف مكرر بنجاح.';
  }

  @override
  String get duplicateFinderIntroTitle =>
      'أداة عثور من 3 مراحل بمطابقة البايتات';

  @override
  String get duplicateFinderStagesDescription =>
      '• المرحلة 1: التجميع حسب الحجم (فحص فوري للبيانات الوصفية)\n• المرحلة 2: فحص الرأس الجزئي (رأس SHA-256 بحجم 16 كيلوبايت)\n• المرحلة 3: التحقق الكامل من التجزئة (مطابقة دقيقة للبايتات عبر SHA-256)';

  @override
  String get duplicateFinderScanningVaultFallback => 'جارٍ فحص الخزنة...';

  @override
  String duplicateFinderProcessingFileLabel(Object fileName) {
    return 'جارٍ المعالجة: $fileName';
  }

  @override
  String duplicateFinderScanStatsLabel(
    Object scanned,
    Object groups,
    Object saved,
  ) {
    return 'الملفات التي تم فحصها: $scanned | التكرارات الموجودة: $groups مجموعات ($saved)';
  }

  @override
  String duplicateFinderGroupsFoundLabel(Object count) {
    return 'تم العثور على $count مجموعة مكررة';
  }

  @override
  String duplicateFinderGroupsSummaryLabel(Object copies, Object saved) {
    return 'تم العثور على $copies نسخة • وفّر $saved من مساحة التخزين';
  }

  @override
  String duplicateFinderVaultsSelectedLabel(Object count) {
    return 'تم تحديد $count خزنة';
  }

  @override
  String duplicateFinderGroupTitleLabel(
    Object groupIndex,
    Object size,
    Object count,
  ) {
    return 'المجموعة $groupIndex: $size (تم العثور على $count نسخة)';
  }

  @override
  String duplicateFinderRecoverableSpaceLabel(Object size) {
    return 'المساحة القابلة للاسترداد: $size';
  }

  @override
  String get duplicateFinderPreviewFileTooltip => 'معاينة الملف';

  @override
  String duplicateFinderPreviewFailedMessage(Object fileName) {
    return 'تعذّر فتح معاينة الملف لـ $fileName';
  }

  @override
  String duplicateFinderPreviewErrorMessage(Object error) {
    return 'خطأ في معاينة الملف: $error';
  }

  @override
  String duplicateFinderFilesSelectedLabel(Object count) {
    return 'تم تحديد $count ملف';
  }

  @override
  String duplicateFinderBytesToBeFreedLabel(Object size) {
    return 'سيتم تحرير $size';
  }

  @override
  String duplicateFinderDeleteSelectedButton(Object count) {
    return 'حذف المحدد ($count)';
  }

  @override
  String get vaultBrowserRootFolderLabel => 'المجلد الجذر';

  @override
  String vaultFilePickerTitle(Object vaultName) {
    return 'اختيار ملفات ($vaultName)';
  }

  @override
  String get vaultFilePickerEmptyMessage => 'المجلد فارغ';

  @override
  String vaultFilePickerConfirmButton(Object count) {
    return 'اختيار $count ملف';
  }

  @override
  String vaultFolderPickerTitle(Object vaultName) {
    return 'اختيار مجلد ($vaultName)';
  }

  @override
  String get vaultFolderPickerEmptyMessage => 'لا توجد مجلدات فرعية هنا';

  @override
  String get vaultFolderPickerConfirmRootButton => 'اختيار المجلد الجذر';

  @override
  String vaultFolderPickerConfirmNamedButton(Object folderName) {
    return 'اختيار \"$folderName\"';
  }

  @override
  String get singleFileCryptoSelectInputTitle => 'اختيار ملفات الإدخال';

  @override
  String get singleFileCryptoFromDeviceTitle => 'من تخزين الجهاز';

  @override
  String get singleFileCryptoFromDeviceSubtitle =>
      'اختيار ملفات من الجهاز باستخدام منتقي ملفات النظام';

  @override
  String get singleFileCryptoFromVaultTitle => 'من خزنة مثبَّتة';

  @override
  String get singleFileCryptoFromVaultSubtitle =>
      'اختيار ملفات من حاوية مشفّرة مفتوحة';

  @override
  String get singleFileCryptoSelectDestinationTitle => 'اختيار مجلد الوجهة';

  @override
  String get singleFileCryptoDeviceFolderTitle => 'مجلد تخزين الجهاز';

  @override
  String get singleFileCryptoDeviceFolderSubtitle =>
      'حفظ الإخراج في مجلد على تخزين الجهاز';

  @override
  String get singleFileCryptoVaultFolderTitle => 'مجلد خزنة مثبَّتة';

  @override
  String get singleFileCryptoVaultFolderSubtitle =>
      'حفظ الإخراج داخل حاوية مشفّرة مفتوحة';

  @override
  String get toolsSectionBackupSync => 'النسخ الاحتياطي والمزامنة';

  @override
  String get toolVaultSyncTitle => 'مزامنة الخزنات';

  @override
  String get toolVaultSyncSubtitle => 'مقارنة خزنتين ونسخ ما هو مفقود أو أحدث';

  @override
  String get vaultSyncTapToSelect => 'اضغط لاختيار خزنة ومجلد';

  @override
  String get vaultSyncSwapTooltip => 'تبديل وحدتي التخزين';

  @override
  String get vaultSyncIntroTitle => 'مقارنة خزنتين';

  @override
  String get vaultSyncCompareButton => 'مقارنة';

  @override
  String get vaultSyncComparingLabel => 'جارٍ مقارنة الخزنات…';

  @override
  String get vaultSyncScanFailedTitle => 'تعذّرت قراءة مجلد';

  @override
  String get vaultSyncScanFailedMessage =>
      'تعذّرت قراءة مجلد في الخزنة، لذلك توقفت المقارنة. لم يتغير شيء. اقفل الخزنة وافتحها، ثم قارن مجددًا.';

  @override
  String vaultSyncCompareStatsLabel(Object dirs, Object entries) {
    return 'المجلدات التي تم فحصها: $dirs | الفروقات الموجودة: $entries';
  }

  @override
  String get vaultSyncInSyncTitle => 'متزامنة بالفعل';

  @override
  String vaultSyncInSyncMessage(Object count) {
    return 'جميع الملفات المتطابقة البالغ عددها $count متطابقة في كلا الجانبين.';
  }

  @override
  String get vaultSyncRecompareButton => 'مقارنة مرة أخرى';

  @override
  String vaultSyncDifferencesFoundLabel(Object count) {
    return 'تم العثور على $count فرق';
  }

  @override
  String vaultSyncInSyncCountLabel(Object count) {
    return '$count ملف متطابق بالفعل في كلا الجانبين';
  }

  @override
  String vaultSyncBadgeConflicts(Object count) {
    return '$count بحاجة إلى مراجعة';
  }

  @override
  String get vaultSyncDirectionLabel => 'اتجاه المزامنة';

  @override
  String get vaultSyncDirectionTwoWay => 'ثنائي الاتجاه';

  @override
  String get vaultSyncDirectionTwoWaySubtitle =>
      'ينسخ الملفات المفقودة أو الأحدث إلى الجانب الآخر.';

  @override
  String get vaultSyncStatusConflict => 'بحاجة إلى مراجعة';

  @override
  String get vaultSyncStatusTypeMismatch => 'عدم تطابق النوع';

  @override
  String get vaultSyncTypeMismatchTooltip =>
      'ملف في جانب ومجلد في الآخر — عالجه في متصفح الملفات';

  @override
  String get vaultSyncChangeActionTooltip => 'تغيير إجراء المزامنة';

  @override
  String vaultSyncChangesQueuedLabel(Object count) {
    return '$count تغيير في قائمة الانتظار';
  }

  @override
  String get vaultSyncSyncNowButton => 'مزامنة الآن';

  @override
  String get vaultSyncConfirmTitle => 'بدء المزامنة؟';

  @override
  String vaultSyncConfirmMessage(Object count, Object bytes) {
    return 'سيتم نسخ $count عنصرًا ($bytes) بين الجانبين. تُستبدل الملفات التي لها الاسم نفسه.';
  }

  @override
  String vaultSyncPickLocationTitle(Object side) {
    return 'اختيار خزنة ومجلد ($side)';
  }

  @override
  String get vaultSyncOverlapWarning =>
      'لا يمكن أن يكون المجلدان متطابقين أو أحدهما داخل الآخر.';

  @override
  String vaultSyncPlaintextWarning(Object targets) {
    return 'تُخزَّن الملفات المنسوخة من الخزنة إلى $targets دون تشفير.';
  }

  @override
  String get vaultSyncTargetKindVault => 'خزنة مشفّرة';

  @override
  String get vaultSyncTargetKindDevice => 'تخزين الجهاز · غير مشفّر';

  @override
  String get vaultSyncTargetKindProvider => 'موفّر مستندات · غير مشفّر';

  @override
  String get vaultSyncEnableLocalStorageTooltip =>
      'تفعيل الوصول إلى التخزين المحلي';

  @override
  String get vaultSyncNoStoragesTitle => 'لا توجد وحدة تخزين للمزامنة بعد';

  @override
  String get vaultSyncNoStoragesMessage =>
      'أضف مجلدًا أو موفّرًا بالزر +، أو حمّل خزنة.';

  @override
  String get vaultSyncReadOnlyBadge => 'للقراءة فقط';

  @override
  String get vaultSyncReadOnlyTooltip =>
      'خزنة للقراءة فقط — لا يمكن نسخ الملفات إليها';

  @override
  String get vaultSyncSyncingButton => 'جارٍ المزامنة…';

  @override
  String get vaultSyncNotEnoughSpaceTitle => 'لا توجد مساحة كافية';

  @override
  String vaultSyncNotEnoughSpaceMessage(
    Object side,
    Object required,
    Object free,
  ) {
    return 'لا توجد مساحة كافية على $side: المطلوب $required، المتاح $free.';
  }

  @override
  String get removeMasterPasswordTitle => 'إزالة كلمة المرور الرئيسية';

  @override
  String get confirmRemoveMasterPasswordMessage =>
      'أدخل كلمة المرور الرئيسية الحالية لتأكيد الإزالة:';

  @override
  String get incorrectPassword => 'كلمة مرور غير صحيحة';

  @override
  String get rememberPerFolderLayoutLabel => 'تذكر التخطيط والترتيب لكل مجلد';

  @override
  String get rememberPerFolderLayoutDesc =>
      'حفظ التخطيط (قائمة أو شبكة أو متداخل) وترتيب الفرز لكل مجلد';

  @override
  String get defaultFolderLayoutLabel => 'تخطيط المجلد الافتراضي';

  @override
  String get fileInfoAction => 'معلومات';

  @override
  String get goToLocationAction => 'الانتقال إلى الموقع';

  @override
  String get copyPathAction => 'نسخ المسار';

  @override
  String get automationTileTitle => 'الأتمتة';

  @override
  String get automationTileSubtitle =>
      'السماح للأتمتة بفتح قفل هذه الخزنة أو قفلها أو استيراد ملفات منها أو تصديرها إليها';

  @override
  String get automationScreenTitle => 'الأتمتة (Tasker / MacroDroid)';

  @override
  String get automationUsbUnsupportedMessage =>
      'الأتمتة غير متاحة بعد للخزنات المتصلة عبر USB.';

  @override
  String get automationThisVaultSectionHeader => 'هذه الخزنة';

  @override
  String get automationAccessLabel => 'الوصول إلى الأتمتة';

  @override
  String get automationPasswordSectionHeader => 'كلمة مرور الأتمتة';

  @override
  String get automationPasswordStoredHint =>
      'توجد كلمة مرور محفوظة لـ UNLOCK_VAULT دون إشراف. احفظ كلمة جديدة لاستبدالها، أو احفظ حقلًا فارغًا لمسحها. يمكن للأتمتة أيضًا إرسال كلمة مرور ضمن البث.';

  @override
  String get automationPasswordNotStoredHint =>
      'اختياري. بدونها، يجب أن ترسل الأتمتة كلمة مرور مع كل بث UNLOCK_VAULT.';

  @override
  String get automationNewPasswordFieldLabel => 'كلمة مرور جديدة';

  @override
  String get automationPasswordFieldLabel => 'كلمة المرور';

  @override
  String get automationClearPasswordButton => 'مسح كلمة المرور المحفوظة';

  @override
  String get automationSavePasswordButton => 'حفظ كلمة المرور';

  @override
  String get automationTokenSectionHeader => 'رمز API';

  @override
  String get automationTokenDescription =>
      'مشترك بين كل الخزنات التي لديها وصول للأتمتة. يُرسَل مع كل بث؛ يُتجاهل الرمز الخاطئ أو المفقود بصمت.';

  @override
  String get automationRegenerateTokenButton => 'إعادة توليد الرمز';

  @override
  String get automationRegenerateTokenDialogTitle => 'إعادة توليد الرمز؟';

  @override
  String get automationRegenerateTokenDialogMessage =>
      'ستتوقف ملفات Tasker الشخصية وماكرو MacroDroid التي تستخدم الرمز الحالي عن العمل بصمت حتى تحدّثها.';

  @override
  String get automationRegenerateConfirmLabel => 'إعادة التوليد';

  @override
  String get automationTokenRegeneratedMessage => 'تمت إعادة توليد الرمز.';

  @override
  String get automationRegenerateTokenFailedMessage =>
      'تعذّرت إعادة توليد الرمز.';

  @override
  String get automationUpdateSettingsFailedMessage =>
      'تعذّر تحديث إعدادات الأتمتة.';

  @override
  String get automationSavePasswordFailedMessage =>
      'تعذّر حفظ كلمة مرور الأتمتة.';

  @override
  String get automationPasswordClearedMessage => 'تم مسح كلمة مرور الأتمتة.';

  @override
  String get automationPasswordSavedMessage => 'تم حفظ كلمة مرور الأتمتة.';

  @override
  String get automationConfigSectionHeader => 'سلاسل التكوين';

  @override
  String get automationConfigIntro =>
      'انقر على قيمة لنسخها. في Tasker استخدم \"Send Intent\"؛ وفي MacroDroid استخدم \"Intent\" مع ضبط Intent Type على Broadcast. يفشل Activity أو Service مع الخطأ \"unable to find explicit activity class\".';

  @override
  String get automationConfigPackageLabel => 'اسم الحزمة';

  @override
  String get automationConfigClassLabel => 'فئة المستقبِل';

  @override
  String get automationConfigVaultUriLabel => 'عنوان URI لهذه الخزنة';

  @override
  String get automationConfigActionsSectionHeader => 'إجراءات البث';

  @override
  String get automationActionUnlockLabel => 'فتح قفل الخزنة';

  @override
  String get automationActionLockLabel => 'قفل الخزنة';

  @override
  String get automationActionImportLabel => 'استيراد ملف';

  @override
  String get automationActionExportLabel => 'تصدير ملف';

  @override
  String get automationActionWipeLabel => 'مسح ملف';

  @override
  String get automationActionEmergencyLockLabel => 'قفل الطوارئ (المستوى 1)';

  @override
  String get automationActionEmergencyPurgeLabel => 'تطهير الطوارئ';

  @override
  String get automationTierOffLabel => 'إيقاف';

  @override
  String get automationTierOffSubtitle =>
      'لا يمكن للأتمتة الوصول إلى هذه الخزنة';

  @override
  String get automationTierLifecycleLabel => 'فتح القفل / القفل فقط';

  @override
  String get automationTierLifecycleSubtitle =>
      'يمكن للأتمتة فتح قفل هذه الخزنة وقفلها فقط، ولا شيء غير ذلك';

  @override
  String get automationTierFullLabel =>
      'فتح القفل / القفل + استيراد وتصدير الملفات + المزامنة';

  @override
  String get automationTierFullSubtitle =>
      'يمكن للأتمتة أيضًا مزامنة المجلدات واستيراد الملفات أو تصديرها أثناء فتح قفل هذه الخزنة';

  @override
  String get automationTutorialLinkLabel =>
      'قراءة الدليل التفصيلي الكامل خطوة بخطوة';

  @override
  String get showHiddenFilesLabel => 'إظهار الملفات المخفية';

  @override
  String get showHiddenFilesDesc => 'عرض الملفات ذات النقطة ومجلدات النظام';

  @override
  String get dontAskAgain => 'عدم السؤال مرة أخرى';

  @override
  String get deleteAfterImportLabel => 'حذف الملفات بعد الاستيراد';

  @override
  String get deleteAfterImportModeAsk => 'السؤال في كل مرة';

  @override
  String get deleteAfterImportModeAskSubtitle =>
      'السؤال عمّا إذا كان يجب حذف الملفات الأصلية بعد الاستيراد';

  @override
  String get deleteAfterImportModeKeep =>
      'الاحتفاظ بالملفات الأصلية (عدم الحذف)';

  @override
  String get deleteAfterImportModeKeepSubtitle =>
      'عدم حذف الملفات الأصلية أبدًا وعدم السؤال';

  @override
  String get deleteAfterImportModeDelete => 'حذف الملفات الأصلية تلقائيًا';

  @override
  String get deleteAfterImportModeDeleteSubtitle =>
      'حذف الملفات الأصلية من الجهاز تلقائيًا بعد الاستيراد';

  @override
  String get deleteAfterImportVaultSettingLabel =>
      'تنظيف الملفات بعد الاستيراد للخزنة';

  @override
  String get deleteAfterImportInheritGlobal => 'استخدام الإعداد العام';

  @override
  String deleteAfterImportInheritGlobalSubtitle(String mode) {
    return 'يتبع الإعداد العام: $mode';
  }

  @override
  String get deleteAfterImportVaultAsk => 'السؤال في كل مرة';

  @override
  String get deleteAfterImportVaultKeep => 'الاحتفاظ دائمًا بالملفات المصدر';

  @override
  String get deleteAfterImportVaultDelete => 'حذف الملفات المصدر دائمًا';

  @override
  String get wizardBackButton => 'رجوع';

  @override
  String get wizardNextButton => 'التالي';

  @override
  String get wizardStepBasicInfoTitle => 'معلومات أساسية';

  @override
  String get wizardStepReviewTitle => 'مراجعة';

  @override
  String get wizardCreateTypePrompt => 'ماذا تريد أن تنشئ؟';

  @override
  String get wizardChooseFormatPrompt => 'اختر تنسيق حاوية';

  @override
  String get wizardEncryptionDetailsRowTitle => 'تفاصيل التشفير';

  @override
  String get wizardSummaryTitle => 'الملخص';

  @override
  String get wizardSummaryPasswordLabel => 'كلمة المرور';

  @override
  String get wizardPasswordSetValue => 'تم التعيين';

  @override
  String get wizardPasswordNotSetValue =>
      'غير معيّنة (باستخدام ملفات المفاتيح)';

  @override
  String get wizardSummaryKeyfilesLabel => 'ملفات المفاتيح';

  @override
  String get wizardSummaryPimDefaultValue => 'افتراضي';

  @override
  String get wizardSummaryPimLabel => 'PIM';

  @override
  String get wizardSummaryDriveLabel => 'محرك USB';

  @override
  String get sectionKeyStorageIntegration =>
      'تخزين المفاتيح والوصول إلى النظام';

  @override
  String get advancedOptionsTitle => 'خيارات متقدمة';

  @override
  String get audioTrackTitle => 'مسار الصوت';

  @override
  String get noAudioTracksAvailable => 'لا توجد مسارات صوتية متاحة';

  @override
  String trackNumberLabel(int number) {
    return 'المسار $number';
  }

  @override
  String subtitleTrackNumberLabel(int number) {
    return 'الترجمة $number';
  }

  @override
  String get offLabel => 'إيقاف';

  @override
  String get externalSubtitlesLabel => 'ترجمات خارجية (.srt/.vtt)';

  @override
  String get subtitleSizeSmall => 'ص';

  @override
  String get subtitleSizeMedium => 'م';

  @override
  String get subtitleSizeLarge => 'ك';

  @override
  String get subtitleSizeExtraLarge => 'ك.ج';

  @override
  String get subtitlePositionLabel => 'الموضع';

  @override
  String get subtitlePositionBottom => 'أسفل';

  @override
  String get subtitlePositionLower => 'أسفل قليلاً';

  @override
  String get subtitlePositionCenter => 'وسط';

  @override
  String get subtitlePositionTop => 'أعلى';

  @override
  String get editImageAction => 'تحرير الصورة';

  @override
  String get imageEditorUnsupportedFormatMessage =>
      'تنسيق هذه الصورة غير مدعوم للتحرير.';

  @override
  String get cropToolLabel => 'قص';

  @override
  String get drawToolLabel => 'رسم';

  @override
  String get textToolLabel => 'نص';

  @override
  String get redactToolLabel => 'تعتيم';

  @override
  String get rotateRightTooltip => 'تدوير لليمين';

  @override
  String get cropAspectFreeLabel => 'حر';

  @override
  String get cropAspectSquareLabel => 'مربع';

  @override
  String get cropAspectOriginalLabel => 'الأصلي';

  @override
  String get resetImageTooltip => 'إعادة التعيين إلى الأصل';

  @override
  String get resetImageConfirmTitle => 'إعادة تعيين الصورة؟';

  @override
  String get resetImageConfirmMessage =>
      'سيتجاهل كل تغييرات القص والرسم في هذه الجلسة.';

  @override
  String get addTextAnnotationTitle => 'إضافة نص';

  @override
  String get addTextAnnotationHint => 'اكتب شيئًا…';

  @override
  String get saveImageSheetTitle => 'حفظ التغييرات';

  @override
  String get saveAsNewFileOption => 'حفظ كملف جديد';

  @override
  String get overwriteOriginalOption => 'استبدال الأصل';

  @override
  String get newFileNameLabel => 'اسم الملف';

  @override
  String get imageEditorPngNoteMessage => 'تُحفظ الصور المعدَّلة بتنسيق PNG.';

  @override
  String get imageSavedMessage => 'تم حفظ الصورة';

  @override
  String imageSaveFailedMessage(String error) {
    return 'تعذّر حفظ الصورة: $error';
  }

  @override
  String get advancedRenameButton => 'متقدم';

  @override
  String get advancedRenameBatchTitle => 'إعادة تسمية دفعية';

  @override
  String get advancedRenameRulesTab => 'القواعد';

  @override
  String advancedRenamePreviewTab(int count) {
    return 'معاينة ($count)';
  }

  @override
  String get advancedRenameSearchReplaceTitle => 'بحث واستبدال';

  @override
  String get advancedRenameFindTextLabel => 'البحث عن نص';

  @override
  String get advancedRenameFindTextHint => 'أدخل نصًا أو نمطًا للمطابقة...';

  @override
  String get advancedRenameReplaceWithLabel => 'استبدال بـ';

  @override
  String get advancedRenameReplaceWithHint => 'نص جديد أو متغيرات...';

  @override
  String get advancedRenameInsertVariableTooltip => 'إدراج رمز متغيّر ديناميكي';

  @override
  String get advancedRenameDateTimeTokens => 'رموز التاريخ والوقت';

  @override
  String advancedRenameStandardDate(String token) {
    return 'التاريخ القياسي ($token)';
  }

  @override
  String advancedRenameYearFourDigit(String token) {
    return 'سنة من 4 أرقام ($token)';
  }

  @override
  String advancedRenameMonth(String token) {
    return 'الشهر ($token)';
  }

  @override
  String advancedRenameDayOfMonth(String token) {
    return 'يوم الشهر ($token)';
  }

  @override
  String advancedRenameTime(String token) {
    return 'الوقت ($token)';
  }

  @override
  String get advancedRenameDynamicIdentifiers => 'معرّفات ديناميكية';

  @override
  String advancedRenameUniqueUuid(String token) {
    return 'معرّف UUID v4 فريد ($token)';
  }

  @override
  String get advancedRenameRandomAlphanumeric => 'أحرف وأرقام عشوائية (8 أحرف)';

  @override
  String get advancedRenameRandomDigits => 'أرقام عشوائية (6 أرقام)';

  @override
  String get advancedRenameEmbeddedCounter => 'عدّاد مضمّن';

  @override
  String advancedRenamePaddedCounter(String token) {
    return 'عدّاد بأصفار بادئة ($token)';
  }

  @override
  String get advancedRenameRegex => 'تعبير نمطي';

  @override
  String get advancedRenameMatchCase => 'مطابقة حالة الأحرف';

  @override
  String get advancedRenameAllOccurrences => 'كل التكرارات';

  @override
  String get advancedRenameScopeFormatting => 'النطاق والتنسيق';

  @override
  String get advancedRenameApplyChangesTo => 'تطبيق التغييرات على';

  @override
  String get advancedRenameFilename => 'اسم الملف';

  @override
  String get advancedRenameExtension => 'الامتداد';

  @override
  String get advancedRenameBoth => 'كلاهما';

  @override
  String get advancedRenameCaseTransformation => 'تحويل حالة الأحرف';

  @override
  String get advancedRenameNoChange => 'بدون تغيير';

  @override
  String get advancedRenameTitleCase => 'حالة العنوان';

  @override
  String get advancedRenameCapitalize => 'بدء الجملة بحرف كبير';

  @override
  String get advancedRenameSequentialCounter => 'عدّاد تسلسلي';

  @override
  String get advancedRenameCounterDescription => 'إلحاق أو إضافة أرقام مرتّبة';

  @override
  String get advancedRenameSuffix => 'لاحقة (النهاية)';

  @override
  String get advancedRenamePrefix => 'بادئة (البداية)';

  @override
  String get advancedRenameStartAt => 'البدء من';

  @override
  String get advancedRenameDigits => 'عدد الأرقام';

  @override
  String get advancedRenameDigitsHint => 'مثال: 2 (01)';

  @override
  String get advancedRenameSeparator => 'الفاصل';

  @override
  String get advancedRenameSeparatorHint => '_ أو -';

  @override
  String get advancedRenameLivePreview => 'معاينة حيّة';

  @override
  String get advancedRenameDeselect => 'إلغاء التحديد';

  @override
  String get advancedRenameSelectAll => 'تحديد الكل';

  @override
  String get advancedRenameNoFilesSelected => 'لم يتم تحديد أي ملفات';

  @override
  String get advancedRenameNameConflictDetected => 'تم اكتشاف تعارض في الأسماء';

  @override
  String get advancedRenameCheckPreviewToFix =>
      'تحقق من علامة تبويب المعاينة للإصلاح';

  @override
  String get advancedRenameReadyToRename => 'جاهز لإعادة التسمية';

  @override
  String get advancedRenameErrorsDetected => 'تم اكتشاف أخطاء';

  @override
  String advancedRenameApply(int count) {
    return 'تطبيق ($count)';
  }

  @override
  String get advancedRenameNameCollisionWithinBatch => 'تعارض اسم ضمن الدفعة.';

  @override
  String get advancedRenameCollidesWithUnselectedFile =>
      'يتعارض مع ملف غير محدد.';

  @override
  String advancedRenameReadyCount(int valid, int total) {
    return '$valid جاهز لإعادة التسمية (من أصل $total)';
  }

  @override
  String advancedRenameReadyOfTotal(int valid, int total) {
    return '$valid من $total جاهز';
  }

  @override
  String advancedRenameRenamedItems(int succeeded, int failed) {
    return 'تمت إعادة تسمية $succeeded عنصرًا ($failed فشل).';
  }

  @override
  String advancedRenameSuccessfullyRenamed(int count) {
    return 'تمت إعادة تسمية $count عنصرًا بنجاح.';
  }

  @override
  String get advancedRenameMonthsFull =>
      'يناير|فبراير|مارس|أبريل|مايو|يونيو|يوليو|أغسطس|سبتمبر|أكتوبر|نوفمبر|ديسمبر';

  @override
  String get advancedRenameMonthsAbbr =>
      'ينا|فبر|مار|أبر|ماي|يون|يول|أغس|سبت|أكت|نوف|ديس';

  @override
  String get advancedRenameDaysFull =>
      'الاثنين|الثلاثاء|الأربعاء|الخميس|الجمعة|السبت|الأحد';

  @override
  String get advancedRenameDaysAbbr => 'إثن|ثلا|أرب|خمی|جمع|سبت|أحد';

  @override
  String get advancedRenameResolveConflicts => 'حل تعارضات الأسماء قبل التطبيق';

  @override
  String advancedRenameChangedCount(int changed, int total) {
    return '$changed من $total';
  }

  @override
  String get automationKeyfilesPimSectionHeader => 'ملفات المفاتيح و PIM';

  @override
  String get automationKeyfilesPimDescription =>
      'تُخزَّن مع كلمة مرور الأتمتة وتُستخدم بالطريقة نفسها في UNLOCK_VAULT، لخزنات VeraCrypt/LUKS التي تتطلب ملف مفتاح أو PIM غير افتراضي.';

  @override
  String get automationSavePimButton => 'حفظ PIM';

  @override
  String get automationCameraDescription =>
      'يسمح للأتمتة بتشغيل TAKE_PHOTO / START_RECORDING / STOP_RECORDING / START_AUDIO_RECORDING / STOP_AUDIO_RECORDING لهذه الخزنة. معطّل افتراضيًا حتى مع الوصول الكامل: فالصورة لا تحتاج إلى أي مؤشر على الشاشة، لذا هذا خيار منفصل.';

  @override
  String get automationOverlayPermissionTitle => 'الظهور فوق التطبيقات الأخرى';

  @override
  String get automationPimSavedMessage => 'تم حفظ PIM';

  @override
  String get automationActionImportFolderLabel => 'استيراد مجلد';

  @override
  String get automationActionExportFolderLabel => 'تصدير مجلد';

  @override
  String get automationActionTakePhotoLabel => 'التقاط صورة';

  @override
  String get automationActionStartAudioRecordingLabel => 'بدء تسجيل الصوت';

  @override
  String get automationActionStopAudioRecordingLabel => 'إيقاف تسجيل الصوت';

  @override
  String get filePropertiesSectionHeader => 'خصائص الملف';

  @override
  String get fullPathLabel => 'المسار الكامل';

  @override
  String get modifiedLabel => 'تاريخ التعديل';

  @override
  String get vaultLabel => 'الخزنة';

  @override
  String get mediaDimensionsSectionHeader => 'الوسائط والأبعاد';

  @override
  String get resolutionLabel => 'الدقة';

  @override
  String get aspectRatioLabel => 'نسبة العرض إلى الارتفاع';

  @override
  String get formatLabel => 'التنسيق';

  @override
  String get exifCameraDataSectionHeader => 'بيانات EXIF والكاميرا';

  @override
  String get cameraLabel => 'الكاميرا';

  @override
  String get lensLabel => 'العدسة';

  @override
  String get dateTakenLabel => 'تاريخ الالتقاط';

  @override
  String get shutterSpeedLabel => 'سرعة الغالق';

  @override
  String get apertureLabel => 'فتحة العدسة';

  @override
  String get isoLabel => 'ISO';

  @override
  String get focalLengthLabel => 'البعد البؤري';

  @override
  String get flashLabel => 'الفلاش';

  @override
  String get softwareLabel => 'البرنامج';

  @override
  String get gpsLocationLabel => 'موقع GPS';

  @override
  String get integrityChecksumSectionHeader => 'السلامة والمجموع الاختباري';

  @override
  String get computingHashMessage => 'جارٍ حساب التجزئة…';

  @override
  String get copyDiagnosticsButton => 'نسخ التشخيصات';

  @override
  String get hwAcceleratedBadge => 'تسريع الأجهزة';

  @override
  String get swDecoderBadge => 'فك ترميز برمجي';

  @override
  String get videoDecoderHardwareSection => 'مُفكِّك ترميز الفيديو والأجهزة';

  @override
  String get decoderNameLabel => 'اسم مُفكِّك الترميز';

  @override
  String get accelerationLabel => 'التسريع';

  @override
  String get hardwareGpuDirect => 'أجهزة (GPU مباشر)';

  @override
  String get softwareCpuFallback => 'برمجي (احتياطي CPU)';

  @override
  String get unknownValue => 'غير معروف';

  @override
  String get framerateLabel => 'معدل الإطارات';

  @override
  String get variableOrUnknown => 'متغيّر / غير معروف';

  @override
  String get videoCodecLabel => 'ترميز الفيديو';

  @override
  String get autoDetected => 'اكتشاف تلقائي';

  @override
  String get colorFormatLabel => 'تنسيق اللون';

  @override
  String get initLatencyLabel => 'زمن التهيئة';

  @override
  String get audioEngineSection => 'محرك الصوت';

  @override
  String get audioDecoderLabel => 'مُفكِّك ترميز الصوت';

  @override
  String get audioCodecLabel => 'ترميز الصوت';

  @override
  String get pipelineHealthSection => 'مسار المعالجة والحالة';

  @override
  String get playbackStateLabel => 'حالة التشغيل';

  @override
  String get decryptedBufferLabel => 'المخزن المؤقت المفكوك التشفير';

  @override
  String secondsCached(String seconds) {
    return '$seconds ثانية مخزَّنة مؤقتًا';
  }

  @override
  String get droppedFramesLabel => 'الإطارات المُسقَطة';

  @override
  String nFrames(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count إطار',
      many: '$count إطارًا',
      few: '$count إطارات',
      two: 'إطاران',
      one: 'إطار واحد',
      zero: '0 إطار',
    );
    return '$_temp0';
  }

  @override
  String get sourceStorageLabel => 'مصدر التخزين';

  @override
  String directJniStreamSource(int volId) {
    return 'دفق JNI مباشر بلغة C++‎ (volId=$volId)';
  }

  @override
  String get filesTabLabel => 'الملفات';

  @override
  String get filesPermissionMessage => 'اسمح بالوصول لتصفح الملفات على جهازك.';

  @override
  String get filesEmptyMessage => 'هذا المجلد فارغ.';

  @override
  String get filesDeleteFailed => 'تعذّر الحذف';

  @override
  String get toolHeaderBackupTitle => 'النسخ الاحتياطي للرأس';

  @override
  String get toolHeaderBackupSubtitle =>
      'نسخ احتياطي أو استعادة لرؤوس الحاويات وتكوينات الخزنات';

  @override
  String get headerBackupModeExport => 'حفظ نسخة احتياطية';

  @override
  String get headerBackupModeRestore => 'استعادة نسخة احتياطية';

  @override
  String get headerBackupPickExportTarget => 'اختر ما تريد نسخه احتياطيًا.';

  @override
  String get headerBackupPickRestoreTarget =>
      'اختر ما تريد استعادة النسخة الاحتياطية إليه.';

  @override
  String get headerBackupTargetContainerSubtitle =>
      'VeraCrypt أو LUKS1 أو LUKS2';

  @override
  String get headerBackupTargetFolderSubtitle =>
      'gocryptfs أو CryFS أو Cryptomator';

  @override
  String get headerBackupExportInfoBanner =>
      'يحتوي رأس الحاوية على مواد المفاتيح. إذا فُقد (قطاعات تالفة، فشل في الكتابة)، تصبح البيانات غير قابلة للاسترداد حتى لو كانت سليمة. تحتفظ خزنات المجلدات بذلك في ملف إعدادات صغير واحد في الجذر. احفظ النسخة الاحتياطية بعيدًا عن الحاوية.';

  @override
  String get headerBackupRestoreInfoBanner =>
      'تؤدي الاستعادة إلى استبدال رأس الهدف (أو ملف الإعدادات) بالنسخة الاحتياطية. يتم التحقق من النسخة لهذا التنسيق أولًا، لكن تأكد من اختيار الهدف الصحيح.';

  @override
  String headerBackupUnhealthyExportWarning(String diagnosis) {
    return 'هذه الحاوية غير سليمة ($diagnosis)؛ ستحمل النسخة الاحتياطية المشكلة نفسها. شغّل «الفحص والإصلاح» أولًا، أو انسخ احتياطيًا على أي حال إن كانت هذه فرصتك الوحيدة.';
  }

  @override
  String get headerBackupBackUpAnyway => 'نسخ احتياطي على أي حال';

  @override
  String get headerBackupExportHeader => 'تصدير الرأس';

  @override
  String get headerBackupSavedBanner =>
      'تم حفظ النسخة الاحتياطية. احتفظ بها بعيدًا عن الحاوية.';

  @override
  String get headerBackupSaveBackupFile => 'حفظ ملف النسخة الاحتياطية';

  @override
  String get headerBackupPickBackupFile => 'اختيار ملف النسخة الاحتياطية';

  @override
  String get headerBackupMismatchFolderVaultError =>
      'هذه النسخة الاحتياطية لخزنة مجلد، لكن الهدف ملف حاوية.';

  @override
  String get headerBackupMismatchContainerFileError =>
      'هذه النسخة الاحتياطية لملف حاوية، لكن الهدف خزنة مجلد.';

  @override
  String get headerBackupRestoredSuccess => 'تمت استعادة الرأس.';

  @override
  String get headerBackupRestore => 'استعادة';

  @override
  String headerBackupBackedUpAt(String date) {
    return 'تم النسخ الاحتياطي في $date';
  }

  @override
  String get headerBackupLogIdle => 'مخرجات سجل وحدة التحكم في وضع الخمول...';

  @override
  String get compositeCreateScreenTitle => 'إنشاء حاوية مركبة';

  @override
  String get compositeProcessingStatus => 'قيد المعالجة…';

  @override
  String compositeCarrierFilesCountHeader(int count) {
    return 'ملفات الحامل ($count)';
  }

  @override
  String get compositeAddCarrierFilesTitle => 'إضافة ملفات حاملة';

  @override
  String get compositeAddCarrierFilesSubtitle =>
      'اختر صورًا، أو مقاطع فيديو، أو ملفات صوتية، أو مستندات';

  @override
  String get compositeBrowseButtonLabel => 'استعراض';

  @override
  String compositeCarrierAllocatableSubtitle(String format, String size) {
    return '$format • قابل للتخصيص: $size';
  }

  @override
  String get compositeCarrierAnalyzingStatus => 'جارٍ التحليل…';

  @override
  String get compositeTotalUsableCapacityHeader =>
      'إجمالي السعة القابلة للاستخدام';

  @override
  String compositeCapacityDistributedSubtitle(int count) {
    return 'موزعة عبر $count ملفات (بمحاذاة قطاعات 512 بايت)';
  }

  @override
  String get compositePimFieldLabel => 'PIM (مضاعف التكرار الشخصي)';

  @override
  String get compositeRememberContainerTitle => 'تذكر هذه الحاوية';

  @override
  String get compositeRememberContainerSubtitle =>
      'ثبّتها في لوحة التحكم لتجنب إعادة اختيار هذه الملفات. تُخزَّن الملفات المرتبطة مشفّرة على هذا الجهاز.';

  @override
  String get compositeEncryptionAndFilesystemHeader => 'التشفير ونظام الملفات';

  @override
  String get compositeEncryptionAlgorithmLabel => 'خوارزمية التشفير';

  @override
  String get compositeHashAlgorithmLabel => 'خوارزمية التجزئة (KDF)';

  @override
  String get compositeFilesystemTypeLabel => 'نوع نظام الملفات';

  @override
  String get compositeQuickFormatTitle => 'تهيئة سريعة';

  @override
  String get compositeQuickFormatSubtitle =>
      'تخطي ملء المساحة المخصصة في الحامل بالأصفار';

  @override
  String get compositeCreateContainerButton => 'إنشاء الحاوية';

  @override
  String get compositeCreateSuccessMessage => 'تم إنشاء الحاوية المركبة بنجاح!';

  @override
  String compositeDefaultContainerName(int count) {
    return 'حاوية مركبة ($count ملفات)';
  }

  @override
  String get compositeAlreadyHaveUnlockPrompt =>
      'هل لديك حاوية مركبة بالفعل؟ فتح القفل والتحميل';

  @override
  String compositeBadgeMultipleCarriers(int count) {
    return 'مركب ($count حامل)';
  }

  @override
  String get compositeBadgeSingleCarrier => 'حامل مركب (تم تحديد 1)';

  @override
  String get compositeBadgeDefault => 'حاوية مركبة';

  @override
  String get compositeSingleCarrierWarningBanner =>
      'تم اكتشاف حامل مركّب. تلزم جميع ملفات الحامل لفتح القفل.';

  @override
  String get compositeCarriersMissingTitle => 'ملفات الحامل المركب مفقودة';

  @override
  String get compositeCarriersMissingExplanation =>
      'تم نقل ملف حامل واحد أو أكثر أو لا يمكن الوصول إليه.';

  @override
  String get compositeRelocateCarriersButton => 'إعادة تحديد موقع ملفات الحامل';

  @override
  String get generateStrongPasswordTooltip => 'إنشاء كلمة مرور قوية';

  @override
  String get cryfsBlockSizeDefaultLabel => '32 ك.بايت (افتراضي)';

  @override
  String get hiddenVolumeConfiguredInNextStepNotice =>
      'تُضبط معلمات الوحدة المخفية في الخطوة التالية.';

  @override
  String get hiddenVolumeExplanationBanner =>
      'توجد الوحدة المخفية في المساحة الفارغة للوحدة الخارجية. يجب أن تختلف كلمة مرورها وملفات مفاتيحها عن تلك الخاصة بالوحدة الخارجية.';

  @override
  String get hiddenVolumeCredentialsSectionHeader =>
      'بيانات اعتماد الحاوية المخفية';

  @override
  String get hiddenVolumeSizeAndFormatSectionHeader =>
      'حجم وتنسيق الحاوية المخفية';

  @override
  String get shareSheetIntegrationTitle => 'التكامل مع قائمة المشاركة';

  @override
  String get shareSheetIntegrationSubtitle =>
      'السماح للتطبيقات الأخرى بمشاركة الملفات إلى الخزنة عبر قائمة المشاركة في Android.';

  @override
  String get shareSheetIntegrationUpdateErrorMessage =>
      'تعذر تحديث التكامل مع قائمة المشاركة.';

  @override
  String get autoLockOnShareImportTitle => 'قفل تلقائي بعد استيراد المشاركة';

  @override
  String get autoLockOnShareImportSubtitle =>
      'إعادة قفل الخزنة التي فُتحت فقط لاستيراد ملف مشارَك';

  @override
  String get shareImportExpiredMessage =>
      'لا يوجد شيء لاستيراده — انتهت صلاحية طلب المشاركة.';

  @override
  String get sharedFileDefaultDisplayName => 'ملف تمت مشاركته';

  @override
  String importingSharedFilesMessage(int count, String destination) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'جارٍ استيراد $count ملف إلى $destination',
      many: 'جارٍ استيراد $count ملفًا إلى $destination',
      few: 'جارٍ استيراد $count ملفات إلى $destination',
      two: 'جارٍ استيراد ملفين إلى $destination',
      one: 'جارٍ استيراد ملف واحد إلى $destination',
      zero: 'جارٍ استيراد $count ملف إلى $destination',
    );
    return '$_temp0';
  }

  @override
  String sharedFileSavedMessage(int count, String destination) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم حفظ $count ملف في $destination',
      many: 'تم حفظ $count ملفًا في $destination',
      few: 'تم حفظ $count ملفات في $destination',
      two: 'تم حفظ ملفين في $destination',
      one: 'تم حفظ ملف واحد في $destination',
      zero: 'تم حفظ $count ملف في $destination',
    );
    return '$_temp0';
  }

  @override
  String get sharedFileSaveFailedMessage => 'تعذّر حفظ الملف الذي تمت مشاركته.';

  @override
  String get saveToVaultTitle => 'حفظ في الخزنة';

  @override
  String get noVaultsAvailableAddFromDashboardPrompt =>
      'لا توجد خزائن بعد. أضف خزنة من لوحة التحكم أولاً.';

  @override
  String get vaultStatusUnlocked => 'مفتوحة';

  @override
  String get vaultStatusLocked => 'مقفل';

  @override
  String get compositeCarrierGrowthSectionHeader => 'التخفي والسعة';

  @override
  String get compositeCarrierGrowthSliderTitle => 'زيادة حجم ملفات الحامل';

  @override
  String compositeCarrierGrowthPercentLabel(int percent) {
    return '+$percent% لكل ملف';
  }

  @override
  String get compositeCarrierGrowthUltraStealthDesc =>
      'تخفٍّ فائق (~5%): تتسع الملفات بالكاد. لا يمكن تمييزها عن التباين الطبيعي لمستشعر الكاميرا.';

  @override
  String get compositeCarrierGrowthRecommendedDesc =>
      'موصى به (~10%): توازن ممتاز بين التخفي وسعة الخزينة القابلة للاستخدام.';

  @override
  String get compositeCarrierGrowthHighCapacityDesc =>
      'سعة عالية (~20%+): أقصى مساحة للخزينة، لكن ملفات الحامل تتسع بشكل ملحوظ.';

  @override
  String get emergencyPanicTitle => 'طوارئ الذعر والإكراه';

  @override
  String get emergencyPanicSubtitle =>
      'مشغلات الذعر، مربّع الإعدادات السريعة، PanicKit، وفتح الإكراه';

  @override
  String get sectionPanicTiers => 'مستوى مسح الذعر';

  @override
  String get panicTierSessionLabel => 'المستوى 1: مسح الجلسة';

  @override
  String get panicTierSessionSubtitle =>
      'إلغاء تحميل الخزنات، وتصفير الذاكرة، ومسح كلمات المرور المحفوظة';

  @override
  String get panicTierCredentialLabel => 'المستوى 2: مسح بيانات الاعتماد';

  @override
  String get panicTierCredentialSubtitle =>
      'مسح قائمة الخزنات، وإعادة ضبط القفل الرئيسي والإعدادات، ومسح Keystore';

  @override
  String get panicTierNuclearLabel => 'المستوى 3: المسح الشامل';

  @override
  String get panicTierNuclearSubtitle =>
      'ملء كل تخزين التطبيق بالأصفار وتمزيقه، ثم طلب إلغاء التثبيت';

  @override
  String get panicQuickTileTitle => 'مربّع الإعدادات السريعة';

  @override
  String get panicQuickTileSubtitle =>
      'تجهيز مربّع الإعدادات السريعة لتشغيل مستوى الذعر المحدد فوراً';

  @override
  String get triggerPanicNowTitle => 'تشغيل الذعر الآن';

  @override
  String get triggerPanicNowSubtitle => 'تنفيذ مستوى مسح الذعر المكوّن فوراً';

  @override
  String get triggerPanicConfirmTitle => 'تشغيل طوارئ الذعر؟';

  @override
  String triggerPanicConfirmMessage(String tier) {
    return 'سيُنفَّذ $tier فورًا. ستُمسح الحاويات المفتوحة وبيانات الاعتماد وفق هذا المستوى.';
  }

  @override
  String get triggerPanicButton => 'تشغيل الذعر';

  @override
  String get sectionPanicBootTrigger => 'المسح عند إعادة التشغيل';

  @override
  String get panicBootTriggerLevelLabel =>
      'المستوى الذي سيتم تشغيله عند إعادة التشغيل';

  @override
  String get panicBootTriggerArmTitle => 'التجهيز للتشغيل القادم';

  @override
  String panicBootTriggerArmedSubtitle(Object tier) {
    return 'مفعّل — سيُنفَّذ $tier عند التشغيل التالي ثم يُعطَّل';
  }

  @override
  String get panicBootTriggerDisarmedSubtitle =>
      'متوقف — إعادة تشغيل الجهاز ستتم بشكل طبيعي';

  @override
  String get panicBootTriggerConfirmTitle => 'تجهيز المسح عند إعادة التشغيل؟';

  @override
  String panicBootTriggerConfirmMessage(Object tier) {
    return 'عند التشغيل التالي — بما في ذلك إعادة تشغيل عادية أو تحديث تلقائي — سيُنفَّذ $tier تلقائيًا قبل أن تفتح التطبيق. يعمل مرة واحدة ثم يُعطَّل.';
  }

  @override
  String get panicBootTriggerArmButton => 'تجهيز';

  @override
  String get panicBootTriggerArmedSuccessMessage => 'تم تجهيز مشغل التشغيل';

  @override
  String get panicBootTriggerDisarmedSuccessMessage => 'تم إيقاف مشغل التشغيل';

  @override
  String get sectionPanicKit => 'مستجيب PanicKit';

  @override
  String get panicKitEnableSubtitle =>
      'السماح لتطبيقات الذعر المقترنة (مثل Ripple وWasted) بتشغيل الذعر';

  @override
  String get panicKitEnforcePairingTitle => 'فرض اقتران التطبيقات';

  @override
  String get panicKitEnforcePairingSubtitle =>
      'التحقق من هوية الحزمة وبصمة الشهادة SHA-256 عند كل تشغيل';

  @override
  String get panicKitPairedAppLabel => 'تطبيق التشغيل المقترن';

  @override
  String get panicKitNoAppPaired => 'لا يوجد تطبيق تشغيل مقترن';

  @override
  String get panicKitUnpairButton => 'إلغاء الاقتران';

  @override
  String get panicKitUnpairSuccess => 'تم إلغاء اقتران مشغل PanicKit';

  @override
  String get sectionDuressUnlock => 'فتح القفل الرئيسي تحت الإكراه';

  @override
  String get duressPasswordTitle => 'كلمة مرور الإكراه';

  @override
  String get duressPasswordConfiguredSubtitle =>
      'نشط — يؤدي إدخال كلمة المرور هذه على شاشة القفل إلى تشغيل إجراء الإكراه';

  @override
  String get duressPasswordNotConfiguredSubtitle =>
      'أدخل كلمة مرور مختلفة على شاشة القفل لتشغيل إجراءات الطوارئ';

  @override
  String get removeDuressPasswordButton => 'إزالة كلمة مرور الإكراه';

  @override
  String get duressPasswordSetSuccess => 'تم تكوين كلمة مرور الإكراه';

  @override
  String get duressPasswordRemovedSuccess => 'تمت إزالة كلمة مرور الإكراه';

  @override
  String get duressPinConfiguredTitle => 'رمز PIN للإكراه';

  @override
  String get duressPinConfiguredSubtitle =>
      'نشط — يؤدي إدخال رمز PIN هذا على لوحة المفاتيح إلى تشغيل إجراء الإكراه';

  @override
  String get duressPinNotConfiguredSubtitle =>
      'أدخل رمز PIN متميزاً على لوحة المفاتيح لتشغيل إجراءات الطوارئ';

  @override
  String get removeDuressPinButton => 'إزالة رمز PIN للإكراه';

  @override
  String get duressPinSetSuccess => 'تم تكوين رمز PIN للإكراه';

  @override
  String get duressPinRemovedSuccess => 'تمت إزالة رمز PIN للإكراه';

  @override
  String get duressPatternTitle => 'نمط الإكراه';

  @override
  String get duressPatternConfiguredSubtitle =>
      'نشط — يؤدي رسم هذا النمط إلى تشغيل إجراء الإكراه';

  @override
  String get duressPatternNotConfiguredSubtitle =>
      'ارسم نمطاً متميزاً على شاشة القفل لتشغيل إجراءات الطوارئ';

  @override
  String get removeDuressPatternButton => 'إزالة نمط الإكراه';

  @override
  String get duressPatternSetSuccess => 'تم تكوين نمط الإكراه';

  @override
  String get duressPatternRemovedSuccess => 'تمت إزالة نمط الإكراه';

  @override
  String get duressMatchesMasterPasswordError =>
      'لا يمكن أن تتطابق كلمة مرور الإكراه مع كلمة المرور الرئيسية';

  @override
  String get duressMatchesMasterPinError => 'لا يمكن أن يطابق رمز PIN الرئيسي';

  @override
  String get duressMatchesMasterPatternError =>
      'لا يمكن أن يطابق نمط القفل الرئيسي';

  @override
  String get masterMatchesDuressPasswordError =>
      'لا يمكن أن تتطابق كلمة المرور الرئيسية مع كلمة مرور الإكراه';

  @override
  String get masterMatchesDuressPinError => 'لا يمكن أن يطابق رمز PIN للإكراه';

  @override
  String get masterMatchesDuressPatternError =>
      'لا يمكن أن يطابق نمط القفل للإكراه';

  @override
  String get toolCompositeContainerTitle => 'حاوية مركبة';

  @override
  String get toolCompositeContainerSubtitle =>
      'تضمين وتركيب خزينة مشفرة عبر ملفات وسائط متعددة';

  @override
  String get compositePasswordChangeNotSupportedMessage =>
      'تغيير كلمة المرور غير مدعوم للحاويات المركبة';

  @override
  String get compositeNoCarrierFilesFoundError =>
      'لم يتم العثور على ملفات حاملة للحاوية المركبة';

  @override
  String get compositeIncorrectCredentialsOrCarrierMismatchError =>
      'بيانات اعتماد غير صحيحة أو عدم تطابق في مجموعة الملفات الحاملة';

  @override
  String get incorrectCredentialsOrInvalidContainer =>
      'بيانات اعتماد غير صحيحة أو حاوية غير صالحة';

  @override
  String get repairTargetFolderVaultOption => 'خزينة مجلد';

  @override
  String get repairTargetFolderVaultSubtitle =>
      'gocryptfs أو CryFS أو Cryptomator';

  @override
  String get repairFolderVaultHealthyDeepScan =>
      'لم يتم العثور على مشاكل -- تم التحقق من محتويات كل ملف.';

  @override
  String get repairFolderVaultHealthyStructureOnly =>
      'لا توجد مشكلات في البنية. شغّل فحصًا معمّقًا بكلمة المرور للتحقق من محتويات الملفات أيضًا.';

  @override
  String repairFolderVaultIssuesCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم العثور على $count مشكلة',
      many: 'تم العثور على $count مشكلة',
      few: 'تم العثور على $count مشاكل',
      two: 'تم العثور على مشكلتين',
      one: 'تم العثور على مشكلة واحدة',
      zero: 'لم يتم العثور على مشاكل',
    );
    return '$_temp0';
  }

  @override
  String get repairFolderVaultStructureOnlySuffix =>
      ' (الهيكل فقط -- قم بإجراء فحص عميق للتحقق الكامل من المحتوى)';

  @override
  String get repairDeepScanWithPasswordButton => 'فحص عميق بكلمة المرور';

  @override
  String repairFolderVaultSummary(
    Object fixed,
    Object recovered,
    Object removed,
  ) {
    return 'ملخص الإصلاح: تم إصلاح $fixed، وتم استرداد $recovered إلى /LOST+FOUND، وتم تنظيف $removed.';
  }

  @override
  String get repairAndRecoverVaultButton => 'إصلاح واسترداد الخزينة';

  @override
  String get repairScanAgainButton => 'إعادة الفحص';

  @override
  String panicPurgeCompletedMessage(Object count) {
    return 'اكتمل التطهير الطارئ (تم قفل $count).';
  }

  @override
  String get usbPermissionRequiredError => 'إذن USB مطلوب';

  @override
  String get logcatScrollToBottomTooltip => 'التمرير إلى الأسفل';

  @override
  String logcatLinesCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count سطر',
      many: '$count سطرًا',
      few: '$count أسطر',
      two: 'سطران',
      one: 'سطر واحد',
      zero: '0 سطر',
    );
    return '$_temp0';
  }

  @override
  String get compositeSpaceTooSmallError =>
      'المساحة القابلة للتخصيص صغيرة جدًا (يلزم 300 كيلوبايت كحد أدنى)';

  @override
  String get compositeInitializingStatusMessage =>
      'جارٍ تهيئة وحدة تخزين VeraCrypt المركبة…';

  @override
  String get compositeCreationFailedError => 'فشل إنشاء الحاوية المركبة';

  @override
  String get compositeSelectCarriersFirstError =>
      'يرجى تحديد الملفات الحاملة أولاً';

  @override
  String get compositePasswordOrKeyfileRequiredError =>
      'كلمة المرور أو ملف المفتاح مطلوب';

  @override
  String get compositeMountingStatusMessage =>
      'جارٍ تركيب وحدة التخزين المركبة…';

  @override
  String get compositeAuthFailedOrCarrierMismatchError =>
      'فشلت المصادقة أو عدم تطابق في مجموعة الملفات الحاملة';

  @override
  String get layoutModeColumnedList => 'قائمة بأعمدة';

  @override
  String get longFileNameDisplayLabel => 'أسماء الملفات الطويلة';

  @override
  String get longFileNameEllipsizeStartLabel => 'اختصار من البداية';

  @override
  String get longFileNameEllipsizeStartDesc =>
      'يقتطع بداية الأسماء الطويلة؛ تبقى النهاية والامتداد ظاهرين.';

  @override
  String get longFileNameEllipsizeMiddleLabel => 'اختصار من المنتصف';

  @override
  String get longFileNameEllipsizeMiddleDesc =>
      'يقتطع منتصف الأسماء الطويلة؛ يبقى البدء والامتداد ظاهرين.';

  @override
  String get longFileNameEllipsizeEndLabel => 'اختصار من النهاية';

  @override
  String get longFileNameEllipsizeEndDesc =>
      'يقتطع نهاية الأسماء الطويلة؛ يبقى البدء ظاهرًا.';

  @override
  String get longFileNameMarqueeLabel => 'نص متحرك (تمرير)';

  @override
  String get longFileNameMarqueeDesc => 'يمرّر الاسم الكامل ذهابًا وإيابًا.';

  @override
  String get showItemActionsMenuLabel => 'إظهار قائمة الإجراءات (3 نقاط)';

  @override
  String get showItemActionsMenuDesc =>
      'عرض قائمة بثلاث نقاط على الملفات والمجلدات في عروض القائمة والشبكة والمتداخل';

  @override
  String get gridAspectRatioLabel => 'نسبة أبعاد الشبكة';

  @override
  String get gridAspectSquareLabel => '1:1 (مربع)';

  @override
  String get gridAspectLandscapeLabel => '16:9 (أفقي)';

  @override
  String get gridAspectPortraitLabel => '9:16 (عمودي)';

  @override
  String get autoHideAppBarLabel => 'إخفاء شريط التطبيق تلقائيًا عند التمرير';

  @override
  String get autoHideAppBarDesc => 'إخفاء الشريط العلوي عند التمرير لأسفل';

  @override
  String get autoHideToolbarLabel => 'إخفاء شريط الأدوات تلقائيًا عند التمرير';

  @override
  String get autoHideToolbarDesc =>
      'إخفاء شريط الأدوات السفلي عند التمرير لأسفل';

  @override
  String get autoHideBreadcrumbBarLabel =>
      'إخفاء شريط المسار تلقائيًا عند التمرير';

  @override
  String get autoHideBreadcrumbBarDesc => 'إخفاء شريط المسار عند التمرير لأسفل';

  @override
  String get useFabForToolbarLabel => 'استخدام زر عائم لشريط الأدوات';

  @override
  String get useFabForToolbarDesc => 'استبدال الشريط السفلي بزر عائم';

  @override
  String get bottomSelectionBarLabel => 'إظهار شريط التحديد في الأسفل';

  @override
  String get bottomSelectionBarDesc =>
      'عرض شريط أدوات التحديد في الأسفل بدلاً من الأعلى';

  @override
  String get clipboardFabTapToPaste => 'انقر للصق، واضغط مطولاً للتفاصيل';

  @override
  String get storageLocationsTitle => 'مواقع التخزين';

  @override
  String get addStorageLocationTitle => 'إضافة موقع تخزين';

  @override
  String get renameStorageLocationTitle => 'إعادة تسمية الموقع';

  @override
  String get removeStorageLocationTitle => 'إزالة الموقع';

  @override
  String removeStorageLocationConfirm(String name) {
    return 'هل تريد إزالة \"$name\" من مواقع التخزين؟ لن تُحذف ملفاته.';
  }

  @override
  String get storageLocationSelfReferenceError =>
      'هذا هو تخزين خزنات التطبيق نفسه ولا يمكن إضافته كموقع خارجي. افتحه من قائمة الخزنات.';

  @override
  String get internalStorageSubtitle => 'وحدة التخزين الداخلية';

  @override
  String get mediaViewerActionPlayPause => 'تشغيل / إيقاف مؤقت';

  @override
  String get mediaViewerActionPlaybackMode => 'وضع التشغيل';

  @override
  String get mediaViewerActionBookmark => 'إشارة مرجعية';

  @override
  String get mediaViewerActionDiagnostics => 'التشخيصات';

  @override
  String get mediaViewerCustomizeControls => 'تخصيص عناصر التحكم...';

  @override
  String get mediaPlayerControlsTitle => 'عناصر تحكم مشغل الوسائط';

  @override
  String get resumePlaybackTitle => 'استئناف التشغيل';

  @override
  String get resumePlaybackAskEveryTime => 'السؤال في كل مرة';

  @override
  String get resumePlaybackNever => 'أبدًا';

  @override
  String get resumePlaybackAlways => 'دائمًا';

  @override
  String get resumePlaybackPromptTitle => 'استئناف التشغيل؟';

  @override
  String resumePlaybackPromptMessage(String position) {
    return 'المتابعة من $position؟';
  }

  @override
  String get resumePlaybackStartOver => 'البدء من جديد';

  @override
  String get resumePlaybackResume => 'استئناف';

  @override
  String get pictureInPictureTitle => 'صورة داخل صورة تلقائيًا';

  @override
  String get pictureInPictureAction => 'صورة داخل صورة';

  @override
  String get mediaViewerActionLockControls => 'قفل عناصر التحكم';

  @override
  String get mediaViewerHoldToUnlock => 'اضغط مطولًا لإلغاء القفل';

  @override
  String get keepAudioPlayingTitle => 'متابعة تشغيل الصوت بعد الإغلاق';

  @override
  String get mediaControlsResetSuccess =>
      'تمت إعادة ضبط عناصر تحكم الوسائط إلى الإعدادات الافتراضية';

  @override
  String get playbackAndDisplayHeader => 'التشغيل والعرض';

  @override
  String get showProgressBarTitle => 'إظهار شريط التقدم (الممرر)';

  @override
  String get scrubPreviewStyleTitle => 'نمط المعاينة أثناء السحب';

  @override
  String get scrubPreviewMiniBoxLabel => 'مربع مصغّر';

  @override
  String get scrubPreviewMiniBoxDesc => 'صورة مصغّرة صغيرة فوق شريط التقدم';

  @override
  String get scrubPreviewFullscreenLabel => 'ملء الشاشة';

  @override
  String get scrubPreviewFullscreenDesc =>
      'إطار كبير يملأ الشاشة أثناء سحب شريط التقدم';

  @override
  String get showTransportControlsOnPhotosTitle =>
      'إظهار عناصر التحكم في العرض على الصور';

  @override
  String get statusBadgeTitle => 'شارة الحالة';

  @override
  String get statusBadgeSubtitle =>
      'يعرض العد التنازلي لعرض الشرائح أثناء تشغيله';

  @override
  String get topBarActionsHeader => 'إجراءات الشريط العلوي';

  @override
  String get topBarActionsEmptyHint =>
      'اسحب الإجراءات إلى هنا لتثبيتها في الشريط العلوي';

  @override
  String get bottomDockActionsHeader => 'إجراءات الشريط السفلي';

  @override
  String get bottomDockActionsEmptyHint =>
      'اسحب الإجراءات إلى هنا لتثبيتها في الشريط السفلي';

  @override
  String get moreMenuActionsHeader => 'إجراءات قائمة المزيد (•••)';

  @override
  String get moreMenuActionsEmptyHint =>
      'اسحب الإجراءات إلى هنا للقائمة المنسدلة للشريط العلوي';

  @override
  String get advancedSettingsActionsHeader =>
      'إجراءات الإعدادات المتقدمة (إضافي)';

  @override
  String get advancedSettingsActionsEmptyHint =>
      'اسحب الإجراءات إلى هنا لصفحة الإعدادات المتقدمة';

  @override
  String get moveToAdvancedSettingsTooltip => 'نقل إلى الإعدادات المتقدمة';

  @override
  String get vaultsSectionTitle => 'الخزائن';

  @override
  String get lockVaultTooltip => 'قفل الخزنة';

  @override
  String get lockAllVaultsTitle => 'قفل الكل';

  @override
  String get contentsLabel => 'المحتويات';

  @override
  String get totalSizeLabel => 'الحجم الإجمالي';

  @override
  String folderItemCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عنصر',
      many: '$count عنصر',
      few: '$count عناصر',
      two: 'عنصران',
      one: 'عنصر واحد',
      zero: 'فارغ',
    );
    return '$_temp0';
  }

  @override
  String get calculatingFolderStats => 'جارٍ الحساب…';

  @override
  String get videoGesturesHeader => 'إيماءات الفيديو والتكبير';

  @override
  String get swipeToSeekTitle => 'السحب للتقديم والتأخير';

  @override
  String get swipeToDismissTitle => 'السحب للإغلاق';

  @override
  String get edgeSwipeBrightnessTitle => 'إيماءة سحب السطوع';

  @override
  String get edgeSwipeBrightnessSubtitle =>
      'اسحب بالقرب من الحافة اليسرى لضبط سطوع الشاشة';

  @override
  String get edgeSwipeVolumeTitle => 'إيماءة سحب مستوى الصوت';

  @override
  String get edgeSwipeVolumeSubtitle =>
      'اسحب بالقرب من الحافة اليمنى لضبط مستوى الصوت';

  @override
  String get edgeSwipeHudTitle => 'إظهار مؤشر الإيماءة';

  @override
  String get edgeSwipeWidthTitle => 'عرض منطقة الحافة';

  @override
  String get pinchZoomOutTitle => 'السماح بالتصغير';

  @override
  String get minZoomTitle => 'الحد الأدنى لمستوى التكبير';

  @override
  String get holdSpeedMultiplierTitle => 'سرعة التقديم السريع مع الاستمرار';

  @override
  String get defaultAspectRatioTitle => 'نسبة العرض إلى الارتفاع الافتراضية';

  @override
  String get aspectRatioModeLabel => 'نسبة العرض إلى الارتفاع';

  @override
  String get aspectRatioBestFit => 'أفضل ملاءمة';

  @override
  String get aspectRatioFill => 'ملء';

  @override
  String get aspectRatio16x9 => '16:9';

  @override
  String get aspectRatio4x3 => '4:3';

  @override
  String get aspectRatioCentre => 'توسيط';

  @override
  String get autoSyncMenuAction => 'المزامنة التلقائية…';

  @override
  String get autoSyncSheetTitle => 'المزامنة التلقائية';

  @override
  String get autoSyncSheetIntro =>
      'تحافظ على تزامن هذا المجلد مع مجلد آخر. إذا تغيّر ملف على الجانبين، يُحتفظ بالنسختين ما لم تختر غير ذلك.';

  @override
  String get autoSyncTargetSection => 'المزامنة مع';

  @override
  String get autoSyncChooseFolder => 'اختر مجلدًا';

  @override
  String get autoSyncTargetNotSetHere =>
      'أُعدّت هذه القاعدة على جهاز آخر. اختر المجلد المراد استخدامه هنا.';

  @override
  String get autoSyncPickerSideLabel => 'وجهة المزامنة';

  @override
  String get autoSyncDirectionSection => 'الاتجاه';

  @override
  String get autoSyncDirectionTwoWay => 'في الاتجاهين';

  @override
  String get autoSyncDirectionTwoWayHint =>
      'تُنسخ التغييرات من أي جانب إلى الجانب الآخر.';

  @override
  String get autoSyncDirectionVaultToTarget => 'من الخزنة إلى المجلد';

  @override
  String get autoSyncDirectionVaultToTargetHint =>
      'نسخ احتياطي: يتبع المجلد الخزنة. لا تُنسخ التغييرات في المجلد إلى الخزنة.';

  @override
  String get autoSyncDirectionTargetToVault => 'من المجلد إلى الخزنة';

  @override
  String get autoSyncDirectionTargetToVaultHint =>
      'استيراد: تتبع الخزنة المجلد. لا تُنسخ التغييرات في الخزنة إلى المجلد.';

  @override
  String get autoSyncConflictSection => 'إذا تغيّر ملف في الجانبين';

  @override
  String get autoSyncConflictKeepBoth => 'الاحتفاظ بالنسختين';

  @override
  String get autoSyncConflictKeepBothHint =>
      'يُحتفَظ بالنسخة الأخرى كنسخة مُعاد تسميتها في الجانبين.';

  @override
  String get autoSyncConflictKeepNewer => 'الاحتفاظ بالأحدث';

  @override
  String get autoSyncConflictKeepNewerHint =>
      'يُحتفَظ بالنسختين إذا تعذّر معرفة الأحدث.';

  @override
  String get autoSyncConflictVaultWins => 'تُعتمد نسخة الخزنة';

  @override
  String get autoSyncConflictVaultWinsHint => 'تُستبدل نسخة المجلد.';

  @override
  String get autoSyncConflictTargetWins => 'تُعتمد نسخة المجلد';

  @override
  String get autoSyncConflictTargetWinsHint => 'تُستبدل نسخة الخزنة.';

  @override
  String get autoSyncOptionsSection => 'خيارات';

  @override
  String get autoSyncOnUnlockTitle => 'المزامنة عند فتح قفل الخزنة';

  @override
  String get autoSyncLiveTitle => 'إبقاء المزامنة أثناء فتح القفل';

  @override
  String get autoSyncLiveSubtitle =>
      'تتحقق من التغييرات بشكل دوري أثناء فتح الخزنة. لا تُرصد كل التغييرات فورًا.';

  @override
  String get autoSyncDeleteTitle => 'نسخ عمليات الحذف أيضًا';

  @override
  String get autoSyncDeleteSubtitle =>
      'حذف ملف في جانب يحذفه في الجانب الآخر. تتوقف عمليات الحذف مؤقتًا إذا بدا مجلد فارغًا على نحو غير متوقع.';

  @override
  String get autoSyncDeleteSourceAfterImportTitle =>
      'حذف الملفات المصدرية بعد الاستيراد';

  @override
  String get autoSyncDeleteSourceAfterImportSubtitle =>
      'من المجلد إلى الخزنة فقط. يُحذف الملف المصدر بعد تثبيت نسخة الخزنة وتطابق SHA-256 الخاص بها.';

  @override
  String get autoSyncIgnoreLabel => 'تخطي الملفات والمجلدات المطابقة لـ';

  @override
  String get autoSyncIgnoreHelper =>
      'نمط واحد في كل سطر: *.tmp يطابق الأسماء في أي مكان؛ node_modules يتخطى ذلك المجلد في أي مكان؛ Projects/old يتخطى ذلك المسار من جذر المزامنة.';

  @override
  String get autoSyncNeverSynced => 'لم تتم المزامنة بعد';

  @override
  String autoSyncLastSynced(String time) {
    return 'آخر مزامنة: $time';
  }

  @override
  String autoSyncReportSummary(int copied, int deleted, int kept) {
    return '$copied منسوخ · $deleted محذوف · $kept تعارضات محفوظة';
  }

  @override
  String autoSyncReportFailed(int count) {
    return 'ملفات تعذّرت مزامنتها: $count';
  }

  @override
  String get autoSyncReportDeletionsPaused =>
      'أُوقف الحذف مؤقتًا: بدا مجلد فارغًا على نحو غير متوقع أو كان سيُحذف عدد كبير جدًا من الملفات.';

  @override
  String get autoSyncReportIncomplete =>
      'تعذّرت قراءة جزء من مجلد، لذا تُركت تلك الملفات دون تغيير.';

  @override
  String get autoSyncSyncNow => 'مزامنة الآن';

  @override
  String get autoSyncRemove => 'إزالة المزامنة التلقائية';

  @override
  String get autoSyncRemoveTitle => 'إزالة المزامنة التلقائية؟';

  @override
  String get autoSyncRemoveMessage =>
      'تتوقف مزامنة هذا المجلد. تبقى الملفات في المجلدين كما هي.';

  @override
  String get autoSyncSaved => 'تم حفظ المزامنة التلقائية';

  @override
  String get autoSyncStarted => 'بدأت المزامنة';

  @override
  String get autoSyncRemoved => 'أُزيلت المزامنة التلقائية';

  @override
  String get autoSyncSaveFailed => 'تعذّر حفظ إعدادات المزامنة التلقائية';

  @override
  String get autoSyncUnavailable => 'المزامنة غير متاحة لهذه الخزنة حاليًا.';

  @override
  String get autoSyncProblemNoTarget => 'اختر مجلدًا للمزامنة معه.';

  @override
  String get autoSyncProblemOverlapsTarget =>
      'لا يمكن أن يكون مجلد المزامنة داخل هذا المجلد أو أن يحتويه.';

  @override
  String get autoSyncProblemOverlapsOtherRule =>
      'هذا المجلد، أو مجلد أعلى منه أو بداخله، لديه مزامنة تلقائية بالفعل.';

  @override
  String get autoSyncProblemTargetIsVault =>
      'يحتوي هذا المجلد على البيانات المشفّرة لخزنة. افتح قفل تلك الخزنة واخترها من قائمة الخزنات.';

  @override
  String get autoSyncReadOnlyNotice =>
      'هذه الخزنة للقراءة فقط، لذا لا يمكن حفظ المزامنة التلقائية.';

  @override
  String get autoSyncConfigUnreadable =>
      'تعذّرت قراءة إعدادات المزامنة التلقائية لهذه الخزنة.';

  @override
  String autoSyncBannerRunning(String target, int done, int total) {
    return 'جارٍ المزامنة مع $target · $done من $total';
  }

  @override
  String get autoSyncBannerAttention =>
      'لم تكتمل مزامنة بعض المجلدات. راجع إعدادات المزامنة التلقائية للمجلد للاطلاع على التفاصيل.';

  @override
  String autoSyncAttentionOne(String folder) {
    return 'لم تكتمل مزامنة $folder';
  }

  @override
  String autoSyncAttentionMany(int count) {
    return 'مجلدات لم تكتمل مزامنتها: $count';
  }

  @override
  String get autoSyncReviewAction => 'مراجعة';

  @override
  String get autoSyncNotificationTitle => 'جارٍ مزامنة المجلدات';

  @override
  String autoSyncNotificationProgress(int done, int total) {
    return '$done من $total ملفات';
  }

  @override
  String get quickCaptureSettingsTitle => 'التقاط سريع';

  @override
  String get quickCaptureSettingsSubtitle =>
      'مربّع الإعدادات السريعة واختصار الشاشة الرئيسية للالتقاط مباشرة إلى خزنة';

  @override
  String get quickCaptureTileToggleSubtitle =>
      'يفتح الكاميرا مباشرة من الإعدادات السريعة دون طلب PIN أو نمط. لا تزال بحاجة إلى اختيار خزنة وفتح قفلها قبل الحفظ.';

  @override
  String get quickCaptureAddShortcutTitle => 'إضافة إلى الشاشة الرئيسية';

  @override
  String get quickCaptureAddShortcutSubtitle =>
      'تثبيت أيقونة الالتقاط السريع في شاشتك الرئيسية، إذا كان مشغّل التطبيقات يدعم ذلك';

  @override
  String get quickCaptureShortcutRequestedMessage =>
      'تم الطلب — تحقق من شاشتك الرئيسية';

  @override
  String get quickCaptureShortcutUnsupportedMessage =>
      'مشغّل التطبيقات لديك لا يدعم تثبيت الاختصارات';

  @override
  String quickCaptureSavedToast(String name, String destination) {
    return 'تم حفظ $name في $destination';
  }

  @override
  String get appLockBehaviorTitle => 'سلوك قفل التطبيق';

  @override
  String get lockAppOnScreenOffTitle => 'قفل التطبيق عند إيقاف تشغيل الشاشة';

  @override
  String get lockAppOnScreenOffSubtitle =>
      'إظهار شاشة القفل بمجرد إيقاف تشغيل الشاشة';

  @override
  String get settingsHubStorageSubtitle =>
      'الوصول إلى التخزين، الخدمة في الخلفية والمشاركة';

  @override
  String get settingsHubFileHandlingSubtitle =>
      'الفتح التلقائي، المصغرات وارتباطات الملفات';

  @override
  String get settingsHubAdvancedSubtitle =>
      'نسخ الإعدادات احتياطيًا، سجلات التصحيح وlogcat';

  @override
  String get toolPasswordInterchangeTitle => 'استيراد / تصدير كلمات المرور';

  @override
  String get toolPasswordInterchangeSubtitle =>
      'نقل بيانات تسجيل الدخول والبطاقات والملاحظات من أو إلى KeePass وBitwarden ومديري كلمات المرور الآخرين';

  @override
  String get toolsSectionPasswordManager => 'مدير كلمات المرور';

  @override
  String get passwordInterchangeExportTab => 'تصدير';

  @override
  String get passwordInterchangeImportTab => 'استيراد';

  @override
  String get passwordInterchangeSourceHeader => 'من';

  @override
  String get passwordInterchangeChooseFolder => 'اختر مجلد خزينة';

  @override
  String get passwordInterchangeIncludeSubfolders => 'تضمين المجلدات الفرعية';

  @override
  String get passwordInterchangeFormatLabel => 'تنسيق الملف';

  @override
  String get passwordInterchangeConfirmPassword => 'تأكيد كلمة المرور';

  @override
  String get passwordInterchangePasswordsDontMatch =>
      'كلمات المرور غير متطابقة';

  @override
  String get passwordInterchangeRunExport => 'تصدير';

  @override
  String passwordInterchangeExportReady(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عنصر جاهزة للتصدير',
      one: 'عنصر واحد جاهز للتصدير',
    );
    return '$_temp0';
  }

  @override
  String get passwordInterchangeSaveToDevice => 'حفظ على الجهاز…';

  @override
  String get passwordInterchangeSaved => 'تم الحفظ.';

  @override
  String get passwordInterchangeFileHeader => 'الملف';

  @override
  String get passwordInterchangeChooseFile => 'اختر ملفًا…';

  @override
  String get passwordInterchangeReadFile => 'قراءة الملف';

  @override
  String passwordInterchangeFoundItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم العثور على $count عنصر',
      one: 'تم العثور على عنصر واحد',
    );
    return '$_temp0';
  }

  @override
  String get passwordInterchangeSelectAll => 'تحديد الكل';

  @override
  String get passwordInterchangeSelectNone => 'إلغاء تحديد الكل';

  @override
  String passwordInterchangeWarningsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تعذر قراءة $count صف',
      one: 'تعذر قراءة صف واحد',
    );
    return '$_temp0';
  }

  @override
  String get passwordInterchangeDestinationHeader => 'حفظ في';

  @override
  String get passwordInterchangeMirrorFolders => 'إعادة إنشاء المجلدات';

  @override
  String passwordInterchangeRunImport(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'استيراد $count عنصر',
      one: 'استيراد عنصر واحد',
    );
    return '$_temp0';
  }

  @override
  String passwordInterchangeImportedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم استيراد $count عنصر',
      one: 'تم استيراد عنصر واحد',
    );
    return '$_temp0';
  }

  @override
  String passwordInterchangeSkippedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم تخطي $count عنصر',
      one: 'تم تخطي عنصر واحد',
    );
    return '$_temp0';
  }

  @override
  String autoLockIndicatorLocksAfter(String duration) {
    return 'قفل عند عدم النشاط: $duration';
  }

  @override
  String autoLockIndicatorLocksAfterTooltip(String duration) {
    return 'يُقفل بعد $duration من عدم النشاط (يُعاد ضبطه أثناء الاستخدام)';
  }

  @override
  String get badgeExperimental => 'تجريبي';

  @override
  String get createCompositeHintPrompt =>
      'هل تريد إخفاء خزنة عن طريق إرفاق أجزائها بملفات عادية؟';

  @override
  String get createCompositeHintAction => 'فتح معالج وحدة التخزين المركبة';

  @override
  String get plainDiskImageNotice =>
      'صورة قرص غير مشفّرة — لا حاجة إلى كلمة مرور لتحميلها.';

  @override
  String storageLocationUnavailable(String name) {
    return 'موقع التخزين \"$name\" غير متوفر أو تم فصله.';
  }

  @override
  String get fieldIssuer => 'الجهة المصدرة';

  @override
  String get fieldAuthenticatorAccount => 'الحساب';

  @override
  String get fieldSecretKey => 'المفتاح السري';

  @override
  String get fieldTotpAlgorithm => 'الخوارزمية (الافتراضية: SHA1)';

  @override
  String get fieldTotpDigits => 'الأرقام (الافتراضية: 6)';

  @override
  String get fieldTotpPeriod => 'فاصل التحديث بالثواني (الافتراضي: 30)';

  @override
  String get authenticatorScreenTitle => 'أداة المصادقة';

  @override
  String get authenticatorEmptyStateTitle => 'لا توجد رموز مصادقة بعد';

  @override
  String get authenticatorEmptyStateMessage =>
      'أضف سر TOTP إلى عنصر كلمة مرور، أو أنشئ عنصر أداة مصادقة، في أي خزنة مفتوحة لرؤية الرموز الحية هنا.';

  @override
  String get authenticatorNoVaultsUnlockedMessage =>
      'افتح خزنة لعرض عناصرها ورموزها هنا.';

  @override
  String get authenticatorCodeLabel => 'الرمز';

  @override
  String get authenticatorInvalidSecretError => 'سر غير صالح';

  @override
  String get authenticatorAddButtonTooltip => 'إضافة أداة مصادقة';

  @override
  String get authenticatorChooseVaultTitle => 'اختر خزينة';

  @override
  String get authenticatorOpenItemTooltip => 'فتح العنصر';

  @override
  String get authenticatorNextCodeLabel => 'الرمز التالي';

  @override
  String get authenticatorNextCodePrefix => 'التالي';

  @override
  String get authenticatorCopyNextCodeTooltip => 'نسخ الرمز التالي';

  @override
  String get authenticatorSettingsTitle => 'إعدادات العناصر الآمنة';

  @override
  String get authenticatorEnableTitle => 'تفعيل العناصر الآمنة';

  @override
  String get authenticatorEnableSubtitle =>
      'فحص الخزائن المفتوحة بحثًا عن العناصر الآمنة ورموز التحقق';

  @override
  String get authenticatorShowCodesTitle => 'إظهار رموز التحقق';

  @override
  String get authenticatorShowCodesSubtitle =>
      'عرض الأرقام بدلاً من إخفائها للخصوصية';

  @override
  String get authenticatorSearchPlacementLabel => 'موضع شريط البحث';

  @override
  String get authenticatorPlacementBottom => 'أسفل';

  @override
  String get authenticatorPlacementTop => 'أعلى';

  @override
  String get authenticatorInterchangeSection => 'الاستيراد والتصدير';

  @override
  String get scanQrCodeTooltip => 'مسح رمز الاستجابة السريعة';

  @override
  String get qrScannerTitle => 'مسح رمز الاستجابة السريعة';

  @override
  String get qrScannerHint => 'قم بمحاذاة الرمز داخل الإطار';

  @override
  String get qrCodeScannedSuccess => 'تم مسح الرمز بنجاح';

  @override
  String get invalidQrCodeError => 'رمز الاستجابة السريعة للمصادقة غير صالح';

  @override
  String get immediateAutoLockOptionSubtitle =>
      'يتم القفل بمجرد إيقاف تشغيل الشاشة أو انتقال التطبيق إلى الخلفية';

  @override
  String get autoLockIndicatorLocksImmediately => 'قفل فوري';

  @override
  String get quickActionLockModeLeaveAsFoundLabel =>
      'الإبقاء على الحالة السابقة';

  @override
  String get quickActionLockModeLeaveAsFoundSubtitle =>
      'القفل فقط إذا كانت الخزنة مقفلة قبل الحفظ';

  @override
  String get quickActionLockModeAlwaysLockLabel => 'قفل دائمًا';

  @override
  String get quickActionLockModeAlwaysLockSubtitle =>
      'قفل الخزنة فورًا بعد الحفظ';

  @override
  String get quickActionLockModeLeaveOpenLabel => 'إبقاء القفل مفتوحًا';

  @override
  String get quickActionLockModeLeaveOpenSubtitle =>
      'ترك الخزنة مفتوحة واتباع مؤقتات القفل التلقائي';

  @override
  String get textEditorThemeMenuItem => 'مظهر المحرر…';

  @override
  String get textEditorThemeSheetTitle => 'مظهر المحرر';

  @override
  String get textEditorBackgroundSectionTitle => 'الخلفية';

  @override
  String get textEditorSyntaxThemeSectionTitle => 'سمة بناء الجملة';

  @override
  String get textEditorBackgroundMatchTheme => 'مطابقة السمة';

  @override
  String get textEditorBackgroundAmoledBlack => 'أسود AMOLED';

  @override
  String get textEditorBackgroundDarkSlate => 'رمادي داكن';

  @override
  String get textEditorBackgroundClassicLight => 'فاتح كلاسيكي';

  @override
  String get textEditorBackgroundSepia => 'بني داكن (Sepia)';

  @override
  String get textEditorSyntaxThemeAuto => 'تلقائي';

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
  String get textEditorRelativeLineNumbersLabel => 'أرقام الأسطر النسبية';

  @override
  String get textEditorRelativeLineNumbersDescription =>
      'إظهار مسافة كل سطر من المؤشر بدلاً من رقمه المطلق';

  @override
  String get textEditorAutoSaveLabel => 'الحفظ التلقائي';

  @override
  String get textEditorShowLineNumbersLabel => 'إظهار أرقام الأسطر';

  @override
  String get textEditorShowAccessoryBarLabel =>
      'إظهار شريط اختصارات لوحة المفاتيح';

  @override
  String textEditorFontSizeLabel(int size) {
    return 'حجم الخط: $size نقطة';
  }

  @override
  String get textEditorCustomizeKeyBarLabel => 'تخصيص رموز الاختصارات';

  @override
  String get textEditorCustomizeKeyBarDescription =>
      'تعديل وإعادة ترتيب الرموز المعروضة';

  @override
  String get textEditorCustomizeKeyBarTitle => 'تخصيص الرموز';

  @override
  String get textEditorCustomizeKeyBarHint => 'رموز مفصولة بمسافات';

  @override
  String get textEditorSaveAsMenuItem => 'حفظ باسم…';

  @override
  String get textEditorSaveAsDialogTitle => 'حفظ باسم';

  @override
  String get textEditorSaveAsButton => 'حفظ باسم';

  @override
  String get textEditorFileAlreadyExistsError =>
      'يوجد ملف بهذا الاسم بالفعل هنا';

  @override
  String get textEditorProjectFilesTitle => 'ملفات المشروع';

  @override
  String get textEditorResetToDefault =>
      'إعادة التعيين إلى الإعدادات الافتراضية';

  @override
  String get textEditorLivePreviewTitle => 'معاينة حية';

  @override
  String get textEditorReadOnly => 'للقراءة فقط';

  @override
  String get selectImageTitle => 'اختر صورة';

  @override
  String get noImagesFoundMessage => 'لم يتم العثور على صور في هذا المجلد.';

  @override
  String get textEditorShowSymbolsBarLabel => 'إظهار شريط الرموز';

  @override
  String get textEditorShowSymbolsBarDescription =>
      'إظهار اختصارات الرموز وعلامات الترقيم';

  @override
  String get textEditorShowActionsBarLabel => 'إظهار شريط الإجراءات';

  @override
  String get textEditorCustomizeActionsLabel => 'تخصيص أزرار الإجراءات';

  @override
  String get textEditorCustomizeActionsTitle => 'تخصيص الإجراءات';

  @override
  String get actionRedo => 'إعادة';

  @override
  String get actionCursorLeft => 'تحريك المؤشر يساراً';

  @override
  String get actionCursorRight => 'تحريك المؤشر يميناً';

  @override
  String get actionSelectWord => 'تحديد كلمة';

  @override
  String get actionCut => 'قص';

  @override
  String get actionFind => 'بحث واستبدال';

  @override
  String get actionWordWrap => 'التفاف النص';

  @override
  String get actionGoToLine => 'الانتقال إلى سطر';

  @override
  String get actionGoToStart => 'الانتقال للبداية';

  @override
  String get actionGoToEnd => 'الانتقال للنهاية';

  @override
  String get actionIndent => 'زيادة المسافة البادئة';

  @override
  String get actionOutdent => 'إنقاص المسافة البادئة';

  @override
  String get actionFormat => 'تنسيق الكود';

  @override
  String get actionReadOnly => 'للقراءة فقط';

  @override
  String get screenLockOnlyAutoLockOption => 'قفل الشاشة فقط';

  @override
  String get screenLockOnlyAutoLockOptionSubtitle =>
      'يُقفل فقط عند إيقاف تشغيل الشاشة — وليس عند نقل التطبيق إلى الخلفية';

  @override
  String get authenticatorScanQrSubtitle =>
      'مسح رمز فردي أو رمز QR لنقل Google Authenticator';

  @override
  String get authenticatorImportBackupsSubtitle =>
      'الاستيراد من نسخ Aegis أو 2FAS أو Bitwarden أو Ente أو Proton أو andOTP الاحتياطية';

  @override
  String authenticatorGoogleAuthImportSuccess(int count) {
    return 'تم استيراد $count حساب(حسابات) من Google Authenticator';
  }

  @override
  String get authenticatorMultiQrTitle => 'تم اكتشاف رموز QR إضافية';

  @override
  String get authenticatorMultiQrMessage =>
      'قسّم Google Authenticator هذا التصدير على عدة رموز QR. هل تريد مسح الرمز التالي؟';

  @override
  String get authenticatorScanNextQr => 'مسح التالي';

  @override
  String authenticatorGoogleAuthImportError(String error) {
    return 'فشل استيراد رمز QR لـ Google Authenticator: $error';
  }

  @override
  String get passwordInterchangeOptionalPasswordHelper =>
      'مطلوب فقط إذا كانت هذه النسخة الاحتياطية محمية بكلمة مرور';

  @override
  String authenticatorSingleAccountImportedHint(String title) {
    return 'تمت تعبئته بالحساب الأول ($title). لاستيراد الكل، امسح الرمز من شاشة العناصر الآمنة.';
  }

  @override
  String get authenticatorHotpReadOnlyError =>
      'الخزنة للقراءة فقط — لا يمكن تقدّم عدّاد HOTP.';

  @override
  String get authenticatorHotpSaveError => 'تعذر حفظ عداد HOTP الجديد.';

  @override
  String get authenticatorGenerateNextCode => 'إنشاء الرمز التالي';

  @override
  String get actionSelectAll => 'تحديد الكل';

  @override
  String get textEditorSelectAllMenuItem => 'تحديد الكل';

  @override
  String get textEditorShowCaretScrubberLabel => 'إظهار شريط تحريك المؤشر';

  @override
  String get textEditorShowCaretScrubberDescription =>
      'شريط سحب لتحريك المؤشر بدقة';

  @override
  String get textEditorShowStatusBarLabel => 'إظهار شريط الحالة';

  @override
  String textEditorCursorPosition(int line, int column) {
    return 'السطر $line، العمود $column';
  }

  @override
  String get textEditorNewFileTooltip => 'ملف جديد';

  @override
  String get textEditorCloseOtherTabs => 'إغلاق الباقي';

  @override
  String get textEditorCloseAllTabs => 'إغلاق الكل';

  @override
  String get textEditorRevertToSaved => 'العودة إلى المحفوظ';

  @override
  String get textEditorRevertDialogTitle => 'تجاهل التغييرات؟';

  @override
  String get textEditorRevertDialogMessage =>
      'هل تريد تجاهل التعديلات غير المحفوظة وإعادة تحميل الملف من الخزنة؟';

  @override
  String get revertButton => 'استعادة';

  @override
  String get textEditorNewFolderTooltip => 'مجلد جديد';

  @override
  String get textEditorNewFolderFieldLabel => 'اسم المجلد';

  @override
  String get textEditorRenameMenuItem => 'إعادة تسمية';

  @override
  String get textEditorRenameDialogTitle => 'إعادة تسمية';

  @override
  String get textEditorMoveToMenuItem => 'نقل إلى...';

  @override
  String get textEditorMoveToDialogTitle => 'نقل إلى مجلد';

  @override
  String get textEditorMoveHereButton => 'انقل هنا';

  @override
  String textEditorDeleteConfirmTitle(String name) {
    return 'حذف $name؟';
  }

  @override
  String textEditorDeleteConfirmMessage(String name) {
    return 'هل تريد حذف \"$name\"؟ لا يمكن التراجع.';
  }

  @override
  String get videoEditorEditAction => 'تعديل الفيديو';

  @override
  String get videoEditorExportAction => 'تصدير';

  @override
  String get videoEditorTimelineLabel => 'المخطط الزمني للفيديو';

  @override
  String get videoEditorSetStart => 'تعيين البداية';

  @override
  String get videoEditorSetEnd => 'تعيين النهاية';

  @override
  String get videoEditorAddSegment => 'إضافة';

  @override
  String get videoEditorSplit => 'تقسيم';

  @override
  String get videoEditorModeKeep => 'الاحتفاظ';

  @override
  String get videoEditorModeCutOut => 'قص';

  @override
  String get videoEditorNoSegments =>
      'لا توجد أجزاء بعد. حرك مؤشر التشغيل واضغط على إضافة.';

  @override
  String videoEditorOutputSummary(int count, String duration) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'الإخراج: $count مقطع · $duration',
      many: 'الإخراج: $count مقطعًا · $duration',
      few: 'الإخراج: $count مقاطع · $duration',
      two: 'الإخراج: مقطعان · $duration',
      one: 'الإخراج: مقطع واحد · $duration',
      zero: 'الإخراج: لا مقاطع · $duration',
    );
    return '$_temp0';
  }

  @override
  String get videoEditorBoundaryInvalid => 'سيجعل ذلك الجزء قصيرًا جدًا.';

  @override
  String get videoEditorNoRoom => 'لا يوجد متسع لجزء هنا.';

  @override
  String get videoEditorNothingToExport => 'لا يوجد شيء لتصديره.';

  @override
  String get videoEditorReadOnly =>
      'هذه الخزينة للقراءة فقط، لذا لا يمكن حفظ الفيديو المعدل.';

  @override
  String videoEditorLoadFailed(String message) {
    return 'تعذر فتح هذا الفيديو: $message';
  }

  @override
  String get videoEditorZoomIn => 'تكبير';

  @override
  String get videoEditorZoomOut => 'تصغير';

  @override
  String get videoEditorZoomFit => 'ملاءمة الشاشة';

  @override
  String get videoEditorPrevFrame => 'الإطار السابق';

  @override
  String get videoEditorNextFrame => 'الإطار التالي';

  @override
  String get videoEditorPrevKeyframe => 'الإطار الرئيسي السابق';

  @override
  String get videoEditorNextKeyframe => 'الإطار الرئيسي التالي';

  @override
  String get videoEditorExporting => 'جارٍ تصدير الفيديو';

  @override
  String videoEditorCutting(int current, int total) {
    return 'جارٍ قص المقطع $current من $total';
  }

  @override
  String get videoEditorCuttingOne => 'جارٍ القص…';

  @override
  String get videoEditorSaving => 'جارٍ الحفظ…';

  @override
  String videoEditorSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم حفظ $count فيديو',
      many: 'تم حفظ $count فيديو',
      few: 'تم حفظ $count فيديوهات',
      two: 'تم حفظ فيديوهين',
      one: 'تم حفظ فيديو واحد',
      zero: 'لم يتم حفظ أي فيديو',
    );
    return '$_temp0';
  }

  @override
  String get videoEditorAudioDropped => 'تعذر نسخ بعض المسارات الصوتية.';

  @override
  String videoEditorExportFailed(String message) {
    return 'فشل التصدير: $message';
  }

  @override
  String get videoEditorExportCancelled => 'تم إلغاء التصدير';

  @override
  String get videoEditorExportTitle => 'تصدير';

  @override
  String videoEditorExportSummary(int count, String duration) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مقطع · $duration',
      many: '$count مقطعًا · $duration',
      few: '$count مقاطع · $duration',
      two: 'مقطعان · $duration',
      one: 'مقطع واحد · $duration',
      zero: 'لا مقاطع · $duration',
    );
    return '$_temp0';
  }

  @override
  String get videoEditorExportMerge => 'دمج في فيديو واحد';

  @override
  String get videoEditorExportSeparate => 'حفظ كفيديوهات منفصلة';

  @override
  String get videoEditorLosslessNote =>
      'القص بلا فقدان: لا تتم إعادة ترميز أي شيء. تبدأ المقاطع عند الإطار المفتاحي السابق لنقطة البداية وتنتهي عند الإطار المفتاحي التالي لنقطة النهاية. تُظهر الأشرطة أسفل المخطط الزمني ما سيُحفظ.';

  @override
  String get videoEditorAnalyzing => 'جارٍ تحليل الفيديو…';

  @override
  String get videoEditorDiscardTitle => 'تجاهل التعديلات؟';

  @override
  String get videoEditorDiscardMessage =>
      'لديك تغييرات غير محفوظة. هل تريد تجاهلها؟';

  @override
  String get videoEditorDiscardAction => 'تجاهل';

  @override
  String get videoEditorPreviewCut => 'معاينة القص';

  @override
  String get videoEditorSegments => 'المقاطع';

  @override
  String get videoEditorReplaceOriginal => 'استبدال الفيديو الأصلي';

  @override
  String get videoEditorCustomFileName => 'اسم ملف الإخراج';

  @override
  String get videoEditorSubtitlesWarning =>
      'لا يمكن الاحتفاظ بمسارات الترجمة المضمّنة في التصدير بلا فقدان.';

  @override
  String get videoEditorRemoveSection => 'إزالة المقطع';

  @override
  String get fileSkinScreenTitle => 'مظهر مدير الملفات';

  @override
  String get fileSkinSectionHeader => 'المظهر';

  @override
  String get fileSkinEntryTitle => 'السمة';

  @override
  String get fileSkinPreviewHeader => 'معاينة';

  @override
  String get fileSkinPresetsHeader => 'السمات';

  @override
  String get fileSkinFoldersHeader => 'المجلدات';

  @override
  String get fileSkinTextHeader => 'نص';

  @override
  String get fileSkinIconStyleLabel => 'نمط الأيقونة';

  @override
  String get fileSkinContainerLabel => 'خلفية الأيقونة';

  @override
  String get fileSkinIconColorLabel => 'لون الأيقونة';

  @override
  String get fileSkinCustomIconColorLabel => 'لون أيقونة مخصص';

  @override
  String get fileSkinNameColorLabel => 'لون الاسم';

  @override
  String get fileSkinDetailsColorLabel => 'لون التفاصيل';

  @override
  String get fileSkinMonospaceLabel => 'أسماء بخط أحادي المسافة';

  @override
  String get fileSkinMonospaceDesc =>
      'استخدام خط ثابت العرض لأسماء الملفات والمجلدات';

  @override
  String get fileSkinIconFamilyDefault => 'افتراضي';

  @override
  String get fileSkinIconFamilyRounded => 'مستدير';

  @override
  String get fileSkinIconFamilySharp => 'حاد';

  @override
  String get fileSkinContainerFilled => 'ممتلئ';

  @override
  String get fileSkinContainerOutlined => 'مخطط';

  @override
  String get fileSkinContainerNone => 'لا شيء';

  @override
  String get fileSkinColorAuto => 'تلقائي';

  @override
  String get fileSkinColorAccent => 'لون التمييز للسمة';

  @override
  String get fileSkinColorNeutral => 'محايد';

  @override
  String get fileSkinColorCustom => 'مخصص';

  @override
  String get fileSkinColorDefault => 'افتراضي';

  @override
  String get fileSkinPresetClassic => 'كلاسيكي';

  @override
  String get fileSkinPresetMinimalOutline => 'مخطط بسيط';

  @override
  String get fileSkinPresetFrames => 'إطارات';

  @override
  String get fileSkinPresetVivid => 'نابض بالحياة';

  @override
  String get fileSkinPresetTerminal => 'طرفية';

  @override
  String get fileSkinPresetCustom => 'مخصص';

  @override
  String get compositeArchiveCarrierBlockingWarning =>
      'أزل الأرشيف للمتابعة. لا يمكن استخدام الأرشيفات كحوامل مركّبة لأن إضافة خزنة قد تُتلفها.';

  @override
  String get compositeArchiveCarrierRowWarning =>
      'أرشيف غير مدعوم — أزله من التحديد.';

  @override
  String get videoEditorKeepModeDescription =>
      'صدّر المقاطع المحددة واحذف كل ما عداها.';

  @override
  String get videoEditorCutOutModeDescription =>
      'أزل المقاطع المحددة وصدّر بقية الفيديو.';

  @override
  String get tapEdgesToNavigateTitle => 'انقر على الحواف للتنقل';

  @override
  String get doubleTapPlayPauseTitle => 'النقر المزدوج للتشغيل/الإيقاف المؤقت';

  @override
  String get doubleTapSkipTitle => 'النقر المزدوج للتخطي';

  @override
  String get doubleTapSkipDurationTitle => 'مدة التخطي';

  @override
  String get loopPlaylistTitle => 'تكرار قائمة التشغيل';

  @override
  String get showFileNamesInMediaNotificationTitle =>
      'إظهار أسماء الملفات في إشعارات الوسائط';

  @override
  String get showFileNamesInMediaNotificationSubtitle =>
      'يعرض أسماء الملفات التي تم فك تشفيرها في الإشعار وشاشة القفل والأجهزة المتصلة.';

  @override
  String get textEditorEncodingTooltip => 'ترميز النص';

  @override
  String get textEditorEncodingEncodeError =>
      'يتعذر حفظ بعض الأحرف باستخدام هذا الترميز.';

  @override
  String get textEditorShowTabBarLabel => 'إظهار علامات تبويب المحرر';

  @override
  String get textEditorAutoHideTabBarLabel =>
      'إخفاء علامات التبويب عند التمرير';

  @override
  String get textEditorAutoHideTabBarDescription =>
      'إخفاء شريط علامات التبويب عند التمرير لأسفل، والتمرير لأعلى لإظهاره.';

  @override
  String get lockWaitingForOperationsMessage =>
      'جارٍ انتظار انتهاء العمليات الحالية قبل القفل…';

  @override
  String get mirrorSyncActivityLabel =>
      'جارٍ حفظ تغييرات الخزنة إلى وحدة التخزين';

  @override
  String get seekGestureSensitivityTitle => 'حساسية إيماءة التقديم أو الترجيع';

  @override
  String get volumeGestureSensitivityTitle => 'حساسية إيماءة مستوى الصوت';

  @override
  String get brightnessGestureSensitivityTitle => 'حساسية إيماءة السطوع';

  @override
  String get thumbnailSettingsHeader => 'إنشاء الصور المصغّرة';

  @override
  String get thumbnailGenerationStrategyTitle =>
      'طريقة اختيار إطار الصورة المصغّرة';

  @override
  String get thumbnailFirstFrameOption => 'الإطار الأول';

  @override
  String get thumbnailPercentageFrameOption => 'إطار عند موضع محدد';

  @override
  String get thumbnailHybridOption => 'مختلط (تجاوز البداية الفارغة)';

  @override
  String get thumbnailFramePositionTitle => 'موضع الإطار المفضّل';

  @override
  String get volumeBoostHeader => 'تعزيز الصوت';

  @override
  String get volumeBoostTitle => 'تفعيل تعزيز الصوت';

  @override
  String get volumeBoostGainTitle => 'مقدار التعزيز';

  @override
  String get decoderSelectionHeader => 'اختيار وحدة فك الترميز';

  @override
  String get videoDecoderTitle => 'وحدة فك ترميز الفيديو';

  @override
  String get audioDecoderTitle => 'وحدة فك ترميز الصوت';

  @override
  String get decoderAutoOption => 'تلقائي';

  @override
  String get decoderHardwareOption => 'الأجهزة';

  @override
  String get decoderSoftwareOption => 'البرمجيات';

  @override
  String get decoderFfmpegOption => 'FFmpeg';

  @override
  String get autoSyncLocalRootDeleteWarningTitle =>
      'حذف الملفات من جذر التخزين المحلي؟';

  @override
  String get autoSyncLocalRootDeleteWarningMessage =>
      'تفحص هذه المزامنة أحادية الاتجاه جذر التخزين المحلي بالكامل. عند تفعيل «حذف الملفات المصدرية بعد الاستيراد»، تُزال من جهازك الملفات المنسوخة إلى الخزنة والمتحقق منها عبر SHA-256. تابع فقط إذا كنت تريد حذف تلك الأصول.';

  @override
  String get autoSyncLocalRootDeleteWarningConfirm => 'أفهم';

  @override
  String get autoSyncScheduledTitle => 'التشغيل يوميًا أثناء قفل الخزنة';

  @override
  String get autoSyncScheduledSubtitle =>
      'يعمل في الخلفية عند إغلاق التطبيق. قد يؤخره Android أو يوقف التشغيل الطويل. تُقفل الخزنة مجددًا عند الانتهاء.';

  @override
  String get autoSyncScheduledSetupRequired =>
      'يتطلب تفعيل الأتمتة الكاملة وحفظ كلمة مرور الخزنة.';

  @override
  String get autoSyncScheduledConfigure => 'إعداد الوصول في الخلفية';

  @override
  String get autoSyncScheduleWarningTitle => 'تفعيل المزامنة المجدولة؟';

  @override
  String get autoSyncScheduleWarningMessage =>
      'يفتح التطبيق قفل هذه الخزنة في الخلفية مرة يوميًا ويقفلها بعد المزامنة. قد يؤخر Android عمليات التشغيل. عند تفعيل الحذف بعد الاستيراد، لا يُحذف الملف المصدر إلا بعد تثبيت نسخة الخزنة وتطابق حجمها وSHA-256.';

  @override
  String get autoSyncScheduleEnable => 'تفعيل الجدولة';

  @override
  String get autoSyncScheduleNotificationRequired =>
      'اسمح بالإشعارات ليتمكن Android من عرض “Syncing vault...” أثناء المزامنة في الخلفية.';

  @override
  String get autoSyncScheduleFailed =>
      'حُفظت القاعدة، لكن تعذّر تفعيل المزامنة المجدولة.';

  @override
  String get autoSyncSavedScheduled => 'حُفظت القاعدة والجدولة اليومية.';

  @override
  String get autoSyncScheduledTimeTitle => 'وقت التشغيل اليومي';

  @override
  String get autoSyncScheduledTimeSubtitle =>
      'التوقيت المحلي للجهاز. للاختبار، اختر وقتًا بعد دقيقة أو دقيقتين؛ وقد يشغّله Android لاحقًا.';

  @override
  String get autoSyncExactAlarmAccessTitle =>
      'السماح بالتنبيهات الدقيقة للمزامنة اليومية؟';

  @override
  String get autoSyncExactAlarmAccessMessage =>
      'يتطلب Android الوصول إلى «المنبهات والتذكيرات» لبدء مزامنة يومية أثناء إغلاق التطبيق. اسمح به في الشاشة التالية، ثم عُد إلى هنا وفعّل المزامنة المجدولة مرة أخرى.';

  @override
  String get autoSyncExactAlarmAccessOpen => 'فتح الإعدادات';

  @override
  String get autoSyncExactAlarmAccessUnavailable =>
      'تعذّر فتح إعدادات المنبهات في Android. فعّل «المنبهات والتذكيرات» لـ Vault Explorer يدويًا ثم أعد المحاولة.';

  @override
  String get localStoragePermissionTitle => 'السماح بالوصول إلى التخزين المحلي';

  @override
  String get localStorageGrantAccess => 'منح الإذن';

  @override
  String get hideStorageLocationsTitle => 'إخفاء مواقع التخزين؟';

  @override
  String get hideStorageLocationsPrompt =>
      'لم يُمنح الوصول إلى جميع الملفات. هل تريد إخفاء التخزين المحلي والمواقع المضافة من الشريط الجانبي؟ يمكنك إظهارها مجددًا من الإعدادات.';

  @override
  String get hide => 'إخفاء';

  @override
  String get adjustmentsSheetTitle => 'تعديلات';

  @override
  String get adjustmentBrightness => 'السطوع';

  @override
  String get adjustmentContrast => 'التباين';

  @override
  String get adjustmentSaturation => 'التشبع';

  @override
  String get adjustmentHue => 'تدرج اللون';

  @override
  String get adjustmentGamma => 'جاما';

  @override
  String get adjustmentsApplyToAll => 'تطبيق على كل الملفات';

  @override
  String get adjustmentsCompareHold => 'اضغط مطولاً للمقارنة';

  @override
  String get adjustmentPresetVivid => 'حيوي';

  @override
  String get adjustmentPresetBlackAndWhite => 'أبيض وأسود';

  @override
  String get adjustmentPresetWarm => 'دافئ';

  @override
  String get adjustmentPresetCool => 'بارد';

  @override
  String get videoFilePropertiesSectionHeader => 'فيديو وصوت';

  @override
  String get durationLabel => 'المدة';

  @override
  String get rotationLabel => 'التدوير';

  @override
  String get videoBitrateLabel => 'معدل بت الفيديو';

  @override
  String get audioBitrateLabel => 'معدل بت الصوت';

  @override
  String get sampleRateLabel => 'معدل العينة';

  @override
  String get audioChannelsLabel => 'قنوات الصوت';

  @override
  String get subtitleTracksLabel => 'مسارات الترجمة';

  @override
  String get skinActionAccent => 'لون تمييز الإجراءات';

  @override
  String get skinEmphasisForActionIconsActiveControlsProgressAndLinks =>
      'التمييز لأيقونات الإجراءات وعناصر التحكم النشطة والتقدم والروابط.';

  @override
  String get skinTextAndIconsOnAccentButtons =>
      'النص والأيقونات على أزرار التمييز';

  @override
  String get skinForegroundForButtonsFilledWithTheActionAccentColor =>
      'اللون الأمامي للأزرار المملوءة بلون تمييز الإجراءات.';

  @override
  String get skinSelectionAndIconTileBackground =>
      'خلفية التحديد ومربعات الأيقونات';

  @override
  String get skinSelectedFilesAndVaultFormat076e52 =>
      'تستخدم الملفات المحددة ومربعات صيغة الخزينة هذا اللون. تعبئة الزر العائم لها إعداد خاص بها.';

  @override
  String get skinTextAndIconsOnSelectionColors =>
      'النص والأيقونات على ألوان التحديد';

  @override
  String get skinForegroundForIconTilesAndOtherPrimaryContainerSurfaces =>
      'اللون الأمامي لمربعات الأيقونات وأسطح الحاويات الأساسية الأخرى.';

  @override
  String get skinSteadyMainAccent => 'لون تمييز رئيسي ثابت';

  @override
  String get skinAPrimaryAccentThatStaysTheSameInLightAndDarkSurfaces =>
      'لون تمييز أساسي يظل كما هو على الأسطح الفاتحة والداكنة.';

  @override
  String get skinMutedSteadyMainAccent => 'لون تمييز رئيسي ثابت خافت';

  @override
  String get skinASofterVersionOfTheSteadyPrimaryAccent =>
      'نسخة أكثر هدوءاً من لون التمييز الأساسي الثابت.';

  @override
  String get skinTextOnSteadyMainAccent =>
      'النص على لون التمييز الرئيسي الثابت';

  @override
  String get skinForegroundForPrimaryFixedColors =>
      'اللون الأمامي للألوان الأساسية الثابتة.';

  @override
  String get skinMutedTextOnSteadyMainAccent =>
      'نص خافت على لون التمييز الرئيسي الثابت';

  @override
  String get skinSecondaryForegroundForPrimaryFixedColors =>
      'اللون الأمامي الثانوي للألوان الأساسية الثابتة.';

  @override
  String get skinSecondaryAccent => 'لون تمييز ثانوي';

  @override
  String get skinSupportingActionsAndLessProminentHighlights =>
      'إجراءات مساعدة وإبرازات أقل وضوحاً.';

  @override
  String get skinTextOnSecondaryAccent => 'النص على لون التمييز الثانوي';

  @override
  String get skinLabelsAndIconsOnSecondaryColoredAreas =>
      'التسميات والأيقونات في المناطق الملونة الثانوية.';

  @override
  String get skinSecondaryBackground => 'خلفية ثانوية';

  @override
  String get skinSoftFillForSupportingContent => 'تعبئة هادئة للمحتوى الداعم.';

  @override
  String get skinTextOnSecondaryBackgrounds => 'النص على الخلفيات الثانوية';

  @override
  String get skinForegroundForSecondaryContainers =>
      'اللون الأمامي للحاويات الثانوية.';

  @override
  String get skinSteadySecondaryAccent => 'لون تمييز ثانوي ثابت';

  @override
  String get skinASecondaryAccentThatStaysTheSameAcrossSurfaces =>
      'لون تمييز ثانوي يظل كما هو عبر مختلف الأسطح.';

  @override
  String get skinMutedSteadySecondaryAccent => 'لون تمييز ثانوي ثابت خافت';

  @override
  String get skinASofterVersionOfTheSteadySecondaryAccent =>
      'نسخة أكثر هدوءاً من لون التمييز الثانوي الثابت.';

  @override
  String get skinTextOnSteadySecondaryAccent =>
      'النص على لون التمييز الثانوي الثابت';

  @override
  String get skinForegroundForSecondaryFixedColors =>
      'اللون الأمامي للألوان الثانوية الثابتة.';

  @override
  String get skinMutedTextOnSteadySecondaryAccent =>
      'نص خافت على لون التمييز الثانوي الثابت';

  @override
  String get skinSecondaryForegroundForSecondaryFixedColors =>
      'اللون الأمامي الثانوي للألوان الثانوية الثابتة.';

  @override
  String get skinExtraAccentColor => 'لون تمييز إضافي';

  @override
  String get skinDecorativeHighlightsAndContrastingAccents =>
      'إبرازات تزيينية ولمسات تمييز متباينة.';

  @override
  String get skinTextOnExtraAccent => 'النص على لون التمييز الإضافي';

  @override
  String get skinLabelsAndIconsOnTertiaryColoredAreas =>
      'التسميات والأيقونات في المناطق الملونة الثلاثية.';

  @override
  String get skinExtraAccentBackground => 'خلفية التمييز الإضافي';

  @override
  String get skinSoftFillForTertiaryContent => 'تعبئة هادئة للمحتوى الثلاثي.';

  @override
  String get skinTextOnExtraAccentBackgrounds =>
      'النص على خلفيات التمييز الإضافية';

  @override
  String get skinForegroundForTertiaryContainers =>
      'اللون الأمامي للحاويات الثلاثية.';

  @override
  String get skinSteadyExtraAccent => 'لون تمييز إضافي ثابت';

  @override
  String get skinATertiaryAccentThatStaysTheSameAcrossSurfaces =>
      'لون تمييز ثلاثي يظل كما هو عبر مختلف الأسطح.';

  @override
  String get skinMutedSteadyExtraAccent => 'لون تمييز إضافي ثابت خافت';

  @override
  String get skinASofterVersionOfTheSteadyTertiaryAccent =>
      'نسخة أكثر هدوءاً من لون التمييز الثلاثي الثابت.';

  @override
  String get skinTextOnSteadyExtraAccent =>
      'النص على لون التمييز الإضافي الثابت';

  @override
  String get skinForegroundForTertiaryFixedColors =>
      'اللون الأمامي للألوان الثلاثية الثابتة.';

  @override
  String get skinMutedTextOnSteadyExtraAccent =>
      'نص خافت على لون التمييز الإضافي الثابت';

  @override
  String get skinSecondaryForegroundForTertiaryFixedColors =>
      'اللون الأمامي الثانوي للألوان الثلاثية الثابتة.';

  @override
  String get skinErrorColor => 'لون الخطأ';

  @override
  String get skinErrorsDestructiveActionsAndInvalidInput =>
      'الأخطاء والإجراءات الإتلافية والمدخلات غير الصالحة.';

  @override
  String get skinTextOnErrorColor => 'النص على لون الخطأ';

  @override
  String get skinLabelsAndIconsOnErrorColoredAreas =>
      'التسميات والأيقونات في المناطق الملونة بلون الخطأ.';

  @override
  String get skinErrorBackground => 'خلفية الخطأ';

  @override
  String get skinSoftFillBehindErrorMessages => 'تعبئة هادئة خلف رسائل الخطأ.';

  @override
  String get skinTextOnErrorBackgrounds => 'النص على خلفيات الخطأ';

  @override
  String get skinForegroundForErrorContainers => 'اللون الأمامي لحاويات الخطأ.';

  @override
  String get skinPageBackground => 'خلفية الصفحة';

  @override
  String get skinTheMainBackgroundBehindAppContent =>
      'الخلفية الرئيسية خلف محتوى التطبيق.';

  @override
  String get skinMainTextAndIcons => 'النص والأيقونات الرئيسية';

  @override
  String get skinPrimaryContentDrawnOnPageAndCardBackgrounds =>
      'المحتوى الأساسي المعروض على خلفيات الصفحات والبطاقات.';

  @override
  String get skinDimmedBackground => 'خلفية خافتة';

  @override
  String get skinTheDarkestNeutralSurfaceLayer =>
      'طبقة السطح المحايدة الأكثر قتامة.';

  @override
  String get skinBrightBackground => 'خلفية ساطعة';

  @override
  String get skinTheLightestNeutralSurfaceLayer =>
      'طبقة السطح المحايدة الأكثر إشراقاً.';

  @override
  String get skinDeepestCardLayer => 'أعمق طبقة للبطاقات';

  @override
  String get skinTheLowestAndQuietestSurfaceContainer =>
      'حاوية السطح الأدنى والأكثر هدوءاً.';

  @override
  String get skinLowCardLayer => 'طبقة بطاقات منخفضة';

  @override
  String get skinSubtleCardsAndRecessedAreas => 'بطاقات رقيقة ومناطق غائرة.';

  @override
  String get skinStandardCardLayer => 'طبقة بطاقات قياسية';

  @override
  String get skinCommonCardsAndGroupedContent => 'بطاقات شائعة ومحتوى مجمع.';

  @override
  String get skinRaisedCardLayer => 'طبقة بطاقات مرتفعة';

  @override
  String get skinRaisedCardsMenusAndAppBars =>
      'بطاقات مرتفعة وقوائم وأشرطة التطبيق.';

  @override
  String get skinTopCardLayer => 'طبقة البطاقات العلوية';

  @override
  String get skinProminentPanelsAndSelectedSurfaces =>
      'لوحات بارزة وأسطح محددة.';

  @override
  String get skinSecondaryTextAndIcons => 'نص وأيقونات ثانوية';

  @override
  String get skinDetailsHintsAndSupportingLabels =>
      'تفاصيل وتلميحات وتسميات مساعدة.';

  @override
  String get skinStrongBorder => 'إطار بارز';

  @override
  String get skinVisibleBordersAndSeparators => 'إطارات وفواصل مرئية.';

  @override
  String get skinSubtleBorder => 'إطار رقيق';

  @override
  String get skinQuietOutlinesAndLowEmphasisSeparators =>
      'خطوط خارجية هادئة وفواصل منخفضة التمييز.';

  @override
  String get skinShadowTint => 'صبغة الظل';

  @override
  String get skinTintUsedByElevatedSurfaces =>
      'الصبغة المستخدمة للأسطح المرتفعة.';

  @override
  String get skinModalBackdrop => 'خلفية النمط المشروط';

  @override
  String get skinTintBehindDialogsAndModalSheets =>
      'الصبغة خلف مربعات الحوار واللوحات المشروطة.';

  @override
  String get skinInvertedSurface => 'سطح معكوس';

  @override
  String get skinAContrastingSurfaceForInverseElements =>
      'سطح متباين للعناصر المعكوسة.';

  @override
  String get skinTextOnInvertedSurfaces => 'النص على الأسطح المعكوسة';

  @override
  String get skinForegroundUsedOverInverseSurfaces =>
      'اللون الأمامي المستخدم فوق الأسطح المعكوسة.';

  @override
  String get skinInvertedMainAccent => 'لون تمييز رئيسي معكوس';

  @override
  String get skinPrimaryAccentUsedOnInverseSurfaces =>
      'لون التمييز الأساسي المستخدم على الأسطح المعكوسة.';

  @override
  String get skinElevationTint => 'صبغة الارتفاع';

  @override
  String get skinTintAppliedToElevatedSurfaces =>
      'الصبغة المطبقة على الأسطح المرتفعة.';

  @override
  String get skinSuccessColor => 'لون النجاح';

  @override
  String get skinCompletedActionsAndPositiveStatus =>
      'الإجراءات المكتملة والحالة الإيجابية.';

  @override
  String get skinTextOnSuccessColor => 'النص على لون النجاح';

  @override
  String get skinForegroundForSuccessColoredContent =>
      'اللون الأمامي للمحتوى الملون بلون النجاح.';

  @override
  String get skinSuccessBackground => 'خلفية النجاح';

  @override
  String get skinSoftFillBehindPositiveStatusMessages =>
      'تعبئة هادئة خلف رسائل الحالة الإيجابية.';

  @override
  String get skinTextOnSuccessBackgrounds => 'النص على خلفيات النجاح';

  @override
  String get skinForegroundForSuccessContainers =>
      'اللون الأمامي لحاويات النجاح.';

  @override
  String get skinWarningColor => 'لون التحذير';

  @override
  String get skinCautionAttentionAndPendingStatus =>
      'تنبيه وانتباه وحالة قيد الانتظار.';

  @override
  String get skinTextOnWarningColor => 'النص على لون التحذير';

  @override
  String get skinForegroundForWarningColoredContent =>
      'اللون الأمامي للمحتوى الملون بلون التحذير.';

  @override
  String get skinWarningBackground => 'خلفية التحذير';

  @override
  String get skinSoftFillBehindWarningMessages =>
      'تعبئة هادئة خلف رسائل التحذير.';

  @override
  String get skinTextOnWarningBackgrounds => 'النص على خلفيات التحذير';

  @override
  String get skinForegroundForWarningContainers =>
      'اللون الأمامي لحاويات التحذير.';

  @override
  String get skinBookmarkColor => 'لون الإشارة المرجعية';

  @override
  String get skinSavedAndBookmarkedItems =>
      'العناصر المحفوظة والمشار إليها مرجعياً.';

  @override
  String get skinMainActions => 'الإجراءات الرئيسية';

  @override
  String get skinPrimaryButtonsSelectionsAndFixedPrimaryAccents =>
      'الأزرار الأساسية والتحديدات ولمسات التمييز الأساسية الثابتة.';

  @override
  String get skinSupportingAccents => 'لمسات تمييز مساعدة';

  @override
  String get skinSecondaryAndTertiaryHighlightsAndTheirTextColors =>
      'إبرازات ثانوية وثلاثية وألوان نصوصها.';

  @override
  String get skinErrorMessagesAndDestructiveOrInvalidStates =>
      'رسائل الخطأ والحالات الإتلافية أو غير الصالحة.';

  @override
  String get skinPagesCardsAndText => 'الصفحات والبطاقات والنص';

  @override
  String get skinAppBackgroundsCardsMenusAndForegroundText =>
      'خلفيات التطبيق والبطاقات والقوائم والنص الأمامي.';

  @override
  String get skinBordersAndOverlays => 'الإطارات والطبقات المتراكبة';

  @override
  String get skinOutlinesShadowsAndModalBackdrops =>
      'الخطوط الخارجية والظلال وخلفيات النمط المشروط.';

  @override
  String get skinCustomizeSkin => 'تخصيص المظهر';

  @override
  String get skinLight => 'فاتح';

  @override
  String get skinDark => 'داكن';

  @override
  String get skinEditor => 'المحرر';

  @override
  String get skinSkinDetails => 'تفاصيل المظهر';

  @override
  String get skinSkinName => 'اسم المظهر';

  @override
  String get skinMyCustomSkin => 'مظهري المخصص';

  @override
  String get skinLightColors => 'ألوان فاتحة';

  @override
  String get skinDarkColors => 'ألوان داكنة';

  @override
  String get skinPageAndActions => 'الصفحة والإجراءات';

  @override
  String get skinAppBar => 'شريط التطبيق';

  @override
  String get skinTitleAndIcons => 'العنوان والأيقونات';

  @override
  String get skinFloatingActionButton => 'زر الإجراء العائم';

  @override
  String get skinButtonFill => 'تعبئة الزر';

  @override
  String get skinButtonIcon => 'أيقونة الزر';

  @override
  String get skinFineTuneAppColors => 'ضبط دقيق لألوان التطبيق';

  @override
  String get skinStatusAndBookmarkColors => 'ألوان الحالة والإشارات المرجعية';

  @override
  String get skinTheCustomSkinIsActive971ce3 =>
      'يصبح المظهر المخصص نشطاً على الفور بينما تم تعيين مدير الملفات والمحرر لاتباع مظهر التطبيق.';

  @override
  String get skinEditorBackground => 'خلفية المحرر';

  @override
  String get skinEditorLineNumbers => 'أرقام أسطر المحرر';

  @override
  String get skinEditorTextColor => 'لون نص الشيفرة';

  @override
  String get skinEditorCursor => 'مؤشر المحرر';

  @override
  String get skinEditorSelectionHighlight => 'تمييز التحديد في المحرر';

  @override
  String get skinEditorKeywords => 'الكلمات المفتاحية';

  @override
  String get skinEditorTypes => 'الأنواع والفئات';

  @override
  String get skinEditorStrings => 'السلاسل النصية';

  @override
  String get skinEditorNumbers => 'الأرقام والقيم';

  @override
  String get skinEditorFunctions => 'الدوال والأساليب';

  @override
  String get skinEditorComments => 'التعليقات';

  @override
  String get textEditorColorsSectionTitle => 'ألوان وخط المحرر';

  @override
  String get textEditorSyntaxColorsSectionTitle => 'ألوان عناصر بناء الجملة';

  @override
  String get textEditorColorsCustomized => 'الألوان المخصصة نشطة';

  @override
  String get textEditorFollowAppSkinNotice =>
      'تتبع ألوان المحرر مظهر التطبيق النشط.';

  @override
  String get textEditorCustomizeColorsIndependently =>
      'تخصيص الألوان بشكل مستقل';

  @override
  String get textEditorDefaultFromTheme => 'افتراضي (من السمة)';

  @override
  String get skinFileManager => 'مدير الملفات';

  @override
  String get skinDetailsTextColor => 'لون نص التفاصيل';

  @override
  String get skinUseTheAppSSupportingTextColor =>
      'استخدام لون النص المساعد للتطبيق';

  @override
  String get skinCustomColor => 'لون مخصص';

  @override
  String get skinMonospaceFileNames => 'أسماء الملفات بخط أحادي المسافة';

  @override
  String get skinBackgroundBehindTheIcon => 'الخلفية خلف الأيقونة';

  @override
  String get skinIconColorSource => 'مصدر لون الأيقونة';

  @override
  String get skinUseTheAppSMainTextColor => 'استخدام لون النص الرئيسي للتطبيق';

  @override
  String get skinTextEditor => 'محرر النصوص';

  @override
  String get skinEditorBackgroundTemplate => 'قالب خلفية المحرر';

  @override
  String get skinSyntaxTemplate => 'قالب بناء الجملة';

  @override
  String get skinDefaultVaultExplorerIcons =>
      'أيقونات Vault Explorer الافتراضية';

  @override
  String get skinSolidIcons => 'أيقونات مصمتة';

  @override
  String get skinRoundedIcons => 'أيقونات مستديرة';

  @override
  String get skinOutlineIcons => 'أيقونات مخططة';

  @override
  String get skinSquareCornerIcons => 'أيقونات بزوايا مربعة';

  @override
  String get skinTintedTileBehindTheIcon => 'مربع ملون خلف الأيقونة';

  @override
  String get skinOutlinedTileBehindTheIcon => 'مربع محدد خلف الأيقونة';

  @override
  String get skinNoTile => 'بلا مربع';

  @override
  String get skinAutomaticFileTypeOrFolderColor =>
      'تلقائي (نوع الملف أو لون المجلد)';

  @override
  String get skinUseTheMainAppAccent => 'استخدام لون التمييز الرئيسي للتطبيق';

  @override
  String get skinUseAMutedNeutralColor => 'استخدام لون محايد خافت';

  @override
  String get skinChooseAColorBelow => 'اختر لوناً أدناه';

  @override
  String get skinUseTheSyntaxThemeBackground => 'استخدام خلفية سمة بناء الجملة';

  @override
  String get skinPureBlack => 'أسود نقي';

  @override
  String get skinDarkSlate => 'أردوازي داكن';

  @override
  String get skinCleanWhite => 'أبيض ناصع';

  @override
  String get skinWarmSepia => 'بني داكن دافئ';

  @override
  String get skinAutomaticMatchLightOrDarkMode =>
      'تلقائي (مطابقة الوضع الفاتح أو الداكن)';

  @override
  String get skinRemoveSkin => 'إزالة المظهر؟';

  @override
  String get skinAppSkin => 'مظهر التطبيق';

  @override
  String get skinImportSkins => 'استيراد المظاهر';

  @override
  String get skinExportSkins => 'تصدير المظاهر';

  @override
  String get skinChooseACoordinatedLookForTheAppFileManagerAndEditor =>
      'اختر مظهراً متناسقاً للتطبيق ومدير الملفات والمحرر. ';

  @override
  String get skinLightAndDarkSystemThemesUseMatchingPaletteVariants =>
      'تستخدم سمات النظام الفاتحة والداكنة متغيرات متناسقة من لوحة الألوان.';

  @override
  String get skinEditCurrentSkin => 'تعديل المظهر الحالي';

  @override
  String get skinCreateASkinFromThisLook => 'إنشاء مظهر من هذا النمط';

  @override
  String get skinYourSkins => 'مظاهرك';

  @override
  String get skinCustomAppFileManagerAndEditorColors =>
      'ألوان مخصصة للتطبيق ومدير الملفات والمحرر';

  @override
  String get skinMaterialColorsWithLightAndDarkVariants =>
      'ألوان Material مع خيارات فاتحة وداكنة';

  @override
  String get skinTrueBlackEditorAndDarkf97e8f =>
      'محرر أسود حقيقي وأسطح تطبيق داكنة مع لوحة تمييز OLED';

  @override
  String get skinYourEditableAppFileManagerAndEditorColors =>
      'ألوانك القابلة للتعديل للتطبيق ومدير الملفات والمحرر';

  @override
  String get skinSkinActions => 'إجراءات المظهر';

  @override
  String get skinEditSkin => 'تعديل المظهر';

  @override
  String get skinExportSkin => 'تصدير المظهر';

  @override
  String get skinRemoveSkinf09101 => 'إزالة المظهر';

  @override
  String get skinDragAroundTheRingTo868d62 =>
      'اسحب حول الحلقة لاختيار تدرج اللون، ثم تحرك للداخل لضبط الظل.';

  @override
  String get skinQuickColors => 'ألوان سريعة';

  @override
  String get skinEnterAnExactColor => 'أدخل لوناً دقيقاً';

  @override
  String get skinOptionalRGBOrARGBValue => 'قيمة RGB أو ARGB اختيارية';

  @override
  String get skinRGBARGB => 'RGB / ARGB';

  @override
  String get skinUseThisValue => 'استخدام هذه القيمة';

  @override
  String get skinDefaultLightDark => 'الافتراضي فاتح / داكن';

  @override
  String get skinOLEDPureBlack => 'OLED أسود نقي';

  @override
  String get skinCustomSkin => 'مظهر مخصص';

  @override
  String skinImportSucceeded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم استيراد # مظاهر.',
      one: 'تم استيراد مظهر واحد.',
    );
    return '$_temp0';
  }

  @override
  String skinImportFailed(String error) {
    return 'تعذر استيراد المظهر: $error';
  }

  @override
  String skinExportFailed(String error) {
    return 'تعذر تصدير المظهر: $error';
  }

  @override
  String skinRemoveConfirmation(String skin) {
    return 'سيتم حذف \"$skin\" من مظاهرك المحفوظة.';
  }

  @override
  String skinIconColorForItem(String item) {
    return 'لون أيقونة $item';
  }

  @override
  String skinNameColorForItem(String item) {
    return 'لون اسم $item';
  }

  @override
  String get skinExportedSingle => 'تم تصدير المظهر.';

  @override
  String get skinExportedMultiple => 'تم تصدير المظاهر.';

  @override
  String get skinExportSkinsOnly => 'المظاهر فقط';

  @override
  String get skinExportSkinsOnlySubtitle =>
      'الألوان وأنماط الأيقونات. آمنة للمشاركة.';

  @override
  String get skinExportSkinsAndInterface => 'المظاهر والواجهة';

  @override
  String get skinExportSkinsAndInterfaceSubtitle =>
      'يحفظ أيضًا وضع السمة وتخطيط شريط الأدوات والشبكة ومظهر المحرر وتخطيط عارض الوسائط. لنسخك الاحتياطية الخاصة.';

  @override
  String get skinAppearanceExported => 'تم تصدير المظاهر والواجهة.';

  @override
  String get skinImportInterfaceTitle => 'تطبيق إعدادات الواجهة؟';

  @override
  String get skinImportInterfaceMessage =>
      'يحتوي هذا الملف أيضًا على إعدادات الواجهة. سيؤدي تطبيقها إلى استبدال وضع السمة الحالي وتخطيط شريط الأدوات والشبكة ومظهر المحرر وتخطيط عارض الوسائط.';

  @override
  String get skinImportInterfaceApply => 'تطبيق';

  @override
  String get skinInterfaceApplied => 'تم تطبيق إعدادات الواجهة.';

  @override
  String get automationBatterySettingsOpenFailedMessage =>
      'تعذر فتح إعدادات التطبيق. افتح الإعدادات > التطبيقات > VaultExplorer > البطارية واختر \"غير مقيّد\".';

  @override
  String get apkOpenPackageInstaller => 'مُثبّت الحزم';

  @override
  String get apkOpenAsZip => 'فتح كملف ZIP';

  @override
  String get audioEditorEditAction => 'تحرير الصوت';

  @override
  String get audioEditorTimelineLabel => 'المخطط الزمني للصوت';

  @override
  String get audioEditorAnalyzing => 'جارٍ قراءة الصوت…';

  @override
  String audioEditorLoadFailed(String message) {
    return 'تعذّر فتح ملف الصوت هذا: $message';
  }

  @override
  String get audioEditorReadOnly =>
      'هذا المخزن للقراءة فقط، لذا لا يمكن حفظ الصوت المعدَّل.';

  @override
  String get audioEditorExporting => 'جارٍ تصدير الصوت';

  @override
  String audioEditorSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم حفظ $count ملفات صوتية',
      one: 'تم حفظ ملف صوتي واحد',
    );
    return '$_temp0';
  }

  @override
  String get audioEditorExportMerge => 'دمج في ملف واحد';

  @override
  String get audioEditorExportSeparate => 'حفظ كملفات منفصلة';

  @override
  String get audioEditorReplaceOriginal => 'استبدال الصوت الأصلي';

  @override
  String get audioEditorLosslessNote =>
      'القص بلا فقدان: يُنسخ الصوت دون إعادة ترميز. تقع القطع عند أقرب إطار صوتي، بفارق بضعة أجزاء من الثانية. لا تُنقل الوسوم ولا صورة الغلاف.';

  @override
  String get audioEditorCutOutModeDescription =>
      'أزل المقاطع المحددة وصدّر ما تبقّى.';

  @override
  String audioEditorUnsupportedFormat(String format) {
    return 'لا يمكن تحرير ملفات $format على هذا الجهاز. يمكنك تشغيل هذا الملف لكن لا يمكنك تصديره.';
  }

  @override
  String get audioEditorPrevCutPoint => 'نقطة القص السابقة';

  @override
  String get audioEditorNextCutPoint => 'نقطة القص التالية';

  @override
  String get audioEditorStepBack => 'خطوة للخلف';

  @override
  String get audioEditorStepForward => 'خطوة للأمام';

  @override
  String audioEditorReencodeBanner(String format) {
    return 'لا يمكن نسخ صوت $format كما هو، لذا يعيد التصدير ترميزه إلى AAC (‎.m4a).';
  }

  @override
  String get audioEditorReencodeNote =>
      'لا يمكن نسخ هذا التنسيق، لذا يُعاد ترميز الصوت المصدَّر إلى AAC. تبقى الجودة عالية لكنها ليست مطابقة بت ببت. تقع القطع تمامًا حيث حددتها. لا تُنقل الوسوم ولا صورة الغلاف.';

  @override
  String get mediaViewerActionAbLoop => 'تكرار A-B';

  @override
  String abLoopStartMarkedMessage(String time) {
    return 'تم تعيين A عند $time. اضغط مرة أخرى لتعيين B.';
  }

  @override
  String abLoopStartedMessage(String start, String end) {
    return 'تكرار $start – $end';
  }

  @override
  String get abLoopClearedMessage => 'تم إيقاف تكرار A-B';

  @override
  String get skinEditorPanelBackground => 'خلفية لوحات المحرر';

  @override
  String get skinFollowAppSkin => 'اتباع مظهر التطبيق';

  @override
  String get fileSkinManagedByAppSkinTitle => 'مدير الملفات يتبع مظهر التطبيق';

  @override
  String get fileSkinManagedByAppSkinDescription =>
      'سيؤدي تغيير إعداد مسبق أو أي نمط أدناه إلى حفظ مظهر مستقل لمدير الملفات وإيقاف اتباع مظهر التطبيق.';

  @override
  String get skinFileManagerIndependentTitle =>
      'يستخدم مدير الملفات مظهرًا مستقلًا';

  @override
  String get skinFileManagerIndependentDescription =>
      'فعّل اتباع مظهر التطبيق لتطبيق هذا المظهر عليه.';

  @override
  String get skinChooseOrCreateSkin => 'اختر مظهرًا أو أنشئه';

  @override
  String get skinSkinShortcutCustomDescription =>
      'عدّل ألوان التطبيق ورموزه المشتركة. تبقى تخصيصات المكوّنات في هذه الصفحة.';

  @override
  String get skinSkinShortcutPresetDescription =>
      'تصفّح المظاهر المضمنة أو أنشئ مظهرًا مخصصًا من هذا التصميم.';

  @override
  String get fileSkinComponentStyling => 'تنسيق المكوّنات';

  @override
  String get textEditorStyling => 'تنسيق المحرر';

  @override
  String get audioFilePropertiesSectionHeader => 'الصوت';

  @override
  String get audioTagsSectionHeader => 'معلومات المقطع';

  @override
  String get artistLabel => 'الفنان';

  @override
  String get albumLabel => 'الألبوم';

  @override
  String get yearLabel => 'السنة';

  @override
  String get genreLabel => 'النوع';

  @override
  String get audioTrackLabel => 'المقطع';

  @override
  String get bitDepthLabel => 'عمق البت';

  @override
  String get colorModeLabel => 'وضع اللون';

  @override
  String get transparencyLabel => 'الشفافية';

  @override
  String get animationLabel => 'الرسوم المتحركة';

  @override
  String get orientationLabel => 'الاتجاه';

  @override
  String get densityLabel => 'كثافة البكسل';

  @override
  String get encodingLabel => 'الترميز';

  @override
  String get skinEditorInterfaceText => 'نص واجهة المحرر';

  @override
  String get equalizerTitle => 'المعادل الصوتي';

  @override
  String get equalizerPresetCustom => 'مخصص';

  @override
  String get equalizerPreampLabel => 'التضخيم المسبق';

  @override
  String get equalizerPreventClippingTitle => 'منع التشوّه';

  @override
  String get equalizerPreventClippingSubtitle =>
      'يخفض مستوى الصوت العام بالقدر اللازم فقط حتى لا تتشوّه النطاقات المعزَّزة';

  @override
  String get equalizerPresetFlat => 'مسطّح';

  @override
  String get equalizerPresetBassBoost => 'تعزيز الجهير';

  @override
  String get equalizerPresetTrebleBoost => 'تعزيز الطبقات العالية';

  @override
  String get equalizerPresetVoice => 'الكلام';

  @override
  String get equalizerPresetRock => 'روك';

  @override
  String get equalizerPresetPop => 'بوب';

  @override
  String get equalizerPresetJazz => 'جاز';

  @override
  String get equalizerPresetClassical => 'كلاسيكي';

  @override
  String get equalizerPresetElectronic => 'إلكتروني';

  @override
  String get equalizerPresetLoudness => 'الجهارة';

  @override
  String get audioRecorder => 'مسجّل الصوت';

  @override
  String get audioCapturedEncrypted => 'تم حفظ التسجيل الصوتي';

  @override
  String get audioMicPermissionRequiredMessage =>
      'يلزم إذن الميكروفون لتسجيل الصوت.';

  @override
  String get audioRecordingAllowMicrophone => 'السماح بالميكروفون';

  @override
  String get audioRecordingStartTooltip => 'بدء التسجيل';

  @override
  String get audioRecordingStopTooltip => 'إيقاف التسجيل';

  @override
  String get audioRecordingPauseTooltip => 'إيقاف مؤقت';

  @override
  String get audioRecordingResumeTooltip => 'استئناف';

  @override
  String get audioRecordingDiscardTitle => 'تجاهل التسجيل؟';

  @override
  String get audioRecordingDiscardMessage =>
      'سيُحذف هذا التسجيل غير المحفوظ نهائيًا.';

  @override
  String get skinAreaDashboard => 'لوحة التحكم';

  @override
  String get skinAreaDrawer => 'القائمة الجانبية';

  @override
  String get skinSharedPaletteTitle => 'اللوحة المشتركة';

  @override
  String get skinPagesTitle => 'ألوان الصفحات';

  @override
  String get skinResetPageColors => 'إعادة ضبط ألوان الصفحة';

  @override
  String get inPlaceEditDone => 'تم';

  @override
  String get inPlaceEditTitle => 'ترتيب عناصر التحكم';

  @override
  String get inPlaceEditHint => 'اسحب الإجراءات بين الأشرطة أو اضغط للترتيب';

  @override
  String get inPlaceEditTopDock => 'الشريط العلوي';

  @override
  String get inPlaceEditBottomDock => 'الشريط السفلي';

  @override
  String get inPlaceEditDragToRemove => 'اسحب هنا للإزالة';

  @override
  String get inPlaceEditAddToTop => 'إضافة إلى الشريط العلوي';

  @override
  String get inPlaceEditAddToBottom => 'إضافة إلى الشريط السفلي';

  @override
  String get inPlaceEditEmptyDock => 'أفلت الإجراءات هنا';

  @override
  String get inPlaceEditPlayerSettings => 'إعدادات المشغل';

  @override
  String get inPlaceEditMoveToMore => 'نقل إلى قائمة المزيد';

  @override
  String get inPlaceEditMoveToAdvanced => 'نقل إلى الإعدادات المتقدمة';

  @override
  String get inPlaceEditHideAction => 'إخفاء الإجراء';

  @override
  String get inPlaceEditHidden => 'مخفي';

  @override
  String get textEditorAutoHideAppBarLabel => 'إخفاء شريط التطبيق تلقائيًا';

  @override
  String get textEditorCopyToMenuItem => 'نسخ إلى...';

  @override
  String get textEditorCopyToDialogTitle => 'نسخ إلى مجلد';

  @override
  String get textEditorCopyHereButton => 'نسخ هنا';

  @override
  String get textEditorDuplicateMenuItem => 'إنشاء نسخة';

  @override
  String get textEditorCopiedSuccessfully => 'تم النسخ بنجاح';

  @override
  String get textEditorSearchFilesHint => 'تصفية الملفات…';

  @override
  String get audioRecordingQualityLabel => 'جودة تسجيل الصوت';

  @override
  String get audioRecordingQualityVoice => 'كلام';

  @override
  String get audioRecordingQualityStandard => 'قياسية';

  @override
  String get audioRecordingQualityHigh => 'عالية';

  @override
  String audioRecordingQualityDetails(String bitrate, String sampleRate) {
    return 'AAC · $bitrate kbps · $sampleRate kHz · أحادي';
  }

  @override
  String get audioEditorCompressTitle => 'حجم الملف';

  @override
  String get audioEditorCompressOriginal => 'الأصلي';

  @override
  String audioEditorCompressEstimate(String size) {
    return 'الحجم المقدّر: حوالي $size';
  }

  @override
  String get audioEditorCompressNote =>
      'يعيد الترميز إلى AAC بمعدل بت أقل: ملف أصغر وجودة أقل. تقع القطع تمامًا حيث حددتها. لا تُنقل الوسوم ولا صورة الغلاف.';

  @override
  String get entropyStepTitle => 'إضافة العشوائية';

  @override
  String get entropyIntro =>
      'حرّك إصبعك على اللوحة بحركات متنوعة وغير متوقعة. تُمزج حركاتك في مفاتيح التشفير والأملاح إلى جانب مولّد الأرقام العشوائية الآمن في الجهاز، ولا تحل محله أبدًا.';

  @override
  String get entropyPadHint => 'ارسم هنا بإصبعك';

  @override
  String get entropyPadSemantics =>
      'لوحة العشوائية. مرّر إصبعك عليها لجمع حركات عشوائية.';

  @override
  String entropyProgress(int percent) {
    return 'جارٍ جمع العشوائية… $percent%';
  }

  @override
  String get entropyComplete =>
      'تم جمع عشوائية كافية. تابع التحريك لإضافة المزيد أو واصل.';

  @override
  String get entropySkippedStatus =>
      'تم التخطي. يُستخدم مولّد الأرقام العشوائية الآمن في الجهاز فقط. ارسم على اللوحة لإضافة العشوائية مجددًا.';

  @override
  String get entropyPoolLabel => 'مجمّع العشوائية';

  @override
  String get entropySkip => 'تخطَّ واستخدم مولّد الجهاز فقط';

  @override
  String get entropyReviewLabel => 'العشوائية';

  @override
  String get entropyReviewUserAdded => 'حركة اللمس + مولّد الجهاز';

  @override
  String get entropyReviewDeviceOnly => 'مولّد الجهاز فقط';

  @override
  String get automationCaptureSectionHeader => 'الكاميرا والميكروفون';

  @override
  String get automationAllowCaptureTitle =>
      'السماح بالالتقاط عبر الكاميرا والميكروفون';

  @override
  String get automationPermissionsSectionHeader => 'الأذونات';

  @override
  String get automationPermissionsIntro =>
      'هذه أذونات Android، لذا تنطبق على التطبيق كله وليس على هذه الخزنة فقط. تُدرج فقط الأذونات التي يمكن لإعداد هذه الخزنة استخدامها، مع حالة كل منها.';

  @override
  String get automationPermSetupNeededTitle => 'يلزم الإعداد';

  @override
  String get automationPermAlmostReadyTitle => 'أوشكت على الانتهاء';

  @override
  String get automationPermReadyTitle => 'جاهز';

  @override
  String get automationPermReadyMessage =>
      'كل ما تحتاجه أتمتة هذه الخزينة جاهز ومكتمل.';

  @override
  String get automationPermGrantButton => 'منح';

  @override
  String get automationPermGranted => 'تم المنح';

  @override
  String get automationPermTagRequired => 'مطلوب';

  @override
  String get automationPermTagRecommended => 'موصى به';

  @override
  String get automationPermTagOptional => 'اختياري';

  @override
  String get automationPermDeniedMessage =>
      'لم يُمنح الإذن. إذا لم يطلبه Android مرة أخرى، فعّله من إعدادات التطبيق.';

  @override
  String get automationPermSettingsOpenFailedMessage =>
      'تعذر فتح إعدادات التطبيق. انتقل إلى الإعدادات > التطبيقات > VaultExplorer > الأذونات.';

  @override
  String get automationPermBatteryTitle => 'استخدام البطارية غير المقيد';

  @override
  String get automationPermBatteryDescription =>
      'يتيح للأتمتة إلغاء قفل هذه الخزينة أثناء إغلاق VaultExplorer تمامًا. بدون ذلك، قد يحظر Android هذا الإجراء.';

  @override
  String get automationPermNotificationsTitle => 'الإشعارات';

  @override
  String get automationPermNotificationsDescription =>
      'يعرض تقدم عمليات الاستيراد والتصدير والمزامنة، والمؤشر أثناء تشغيل التسجيل.';

  @override
  String get automationPermAllFilesTitle => 'الوصول إلى جميع الملفات';

  @override
  String get automationPermAllFilesDescription =>
      'يتيح لإجراءات الاستيراد والتصدير استخدام مسارات الملفات العادية مثل /storage/emulated/0/…. لا يلزم لروابط content://.';

  @override
  String get automationPermCameraTitle => 'الكاميرا';

  @override
  String get automationPermCameraDescription =>
      'الصور ومقاطع الفيديو الملتقطة بواسطة الأتمتة.';

  @override
  String get automationPermMicrophoneTitle => 'الميكروفون';

  @override
  String get automationPermMicrophoneDescription =>
      'التسجيلات الصوتية وصوت الفيديو. ويتم التحقق منه أيضًا عند التقاط الصور والفيديو.';

  @override
  String get automationPermOverlayDescription =>
      'مطلوب فقط إذا كان تطبيق الأتمتة يبدأ التقاط الصور أو الفيديو عبر Broadcast على Android 14 وما بعده. غير مطلوب عند استهداف نشاط الالتقاط مباشرة.';

  @override
  String automationPermSetupNeededMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count إذن مطلوب مفقود. ستفشل بعض إجراءات الأتمتة حتى تُمنح.',
      many:
          '$count إذنًا مطلوبًا مفقودًا. ستفشل بعض إجراءات الأتمتة حتى تُمنح.',
      few: '$count أذونات مطلوبة مفقودة. ستفشل بعض إجراءات الأتمتة حتى تُمنح.',
      two: 'إذنان مطلوبان مفقودان. ستفشل بعض إجراءات الأتمتة حتى يُمنحا.',
      one: 'إذن مطلوب واحد مفقود. ستفشل بعض إجراءات الأتمتة حتى يُمنح.',
      zero: 'لا توجد أذونات مطلوبة مفقودة.',
    );
    return '$_temp0';
  }

  @override
  String automationPermAlmostReadyMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count إعداد موصى به متوقف. تعمل الأتمتة لكن قد تقل موثوقيتها.',
      many:
          '$count إعدادًا موصى به متوقفًا. تعمل الأتمتة لكن قد تقل موثوقيتها.',
      few: '$count إعدادات موصى بها متوقفة. تعمل الأتمتة لكن قد تقل موثوقيتها.',
      two: 'إعدادان موصى بهما متوقفان. تعمل الأتمتة لكن قد تقل موثوقيتها.',
      one: 'إعداد موصى به واحد متوقف. تعمل الأتمتة لكن قد تقل موثوقيتها.',
      zero: 'لا توجد إعدادات موصى بها متوقفة.',
    );
    return '$_temp0';
  }

  @override
  String get resetSizeOnLayoutChangeLabel =>
      'إعادة ضبط الحجم عند تغيير التخطيط';

  @override
  String get resetSizeOnLayoutChangeDesc =>
      'إعادة تكبير القائمة وأعمدة الشبكة/المتداخل إلى القيم الافتراضية عند تبديل التخطيط';

  @override
  String get resetVaultThumbnailsTitle =>
      'إعادة جميع الخزنات إلى الإعداد الافتراضي';

  @override
  String get resetVaultThumbnailsSubtitle =>
      'يجعل كل خزنة تتبع الإعدادات الافتراضية للصور المصغّرة أعلاه، بما في ذلك الخزنات ذات الإعدادات الخاصة.';

  @override
  String resetVaultThumbnailsConfirmMessage(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'لدى $count خزنة إعدادات صور مصغرة خاصة بها. هل تريد جعلها تتبع الإعداد الافتراضي؟',
      many:
          'لدى $count خزنة إعدادات صور مصغرة خاصة بها. هل تريد جعلها تتبع الإعداد الافتراضي؟',
      few:
          'لدى $count خزنات إعدادات صور مصغرة خاصة بها. هل تريد جعلها تتبع الإعداد الافتراضي؟',
      two:
          'لدى خزنتين إعدادات صور مصغرة خاصة بهما. هل تريد جعلهما تتبعان الإعداد الافتراضي؟',
      one:
          'لدى خزنة واحدة إعدادات صور مصغرة خاصة بها. هل تريد جعلها تتبع الإعداد الافتراضي؟',
    );
    return '$_temp0';
  }

  @override
  String resetVaultThumbnailsDone(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count خزنة تتبع الإعداد الافتراضي الآن',
      many: '$count خزنة تتبع الإعداد الافتراضي الآن',
      few: '$count خزنات تتبع الإعداد الافتراضي الآن',
      two: 'خزنتان تتبعان الإعداد الافتراضي الآن',
      one: 'خزنة واحدة تتبع الإعداد الافتراضي الآن',
    );
    return '$_temp0';
  }

  @override
  String get scanAdjustCornersTitle => 'ضبط الزوايا';

  @override
  String get scanResultTitle => 'الصفحة الممسوحة';

  @override
  String get scanAutoDetectButton => 'اكتشاف تلقائي';

  @override
  String get scanFullImageButton => 'الصورة كاملة';

  @override
  String get scanFilterColor => 'ملوّن';

  @override
  String get scanFilterGrayscale => 'تدرّج رمادي';

  @override
  String get scanHintSearching => 'وجّه الكاميرا نحو مستند';

  @override
  String get scanHintFound => 'تم اكتشاف مستند';

  @override
  String get scanNoDocumentFound =>
      'لم يتم اكتشاف مستند. اسحب الزوايا لتطابق الصفحة.';

  @override
  String get scanProcessingFailed => 'تعذّرت معالجة هذه الصفحة';

  @override
  String get scanDetectingEdges => 'جارٍ اكتشاف الحواف…';

  @override
  String get scanOutputPdf => 'PDF';

  @override
  String get scanOutputImages => 'صور';

  @override
  String get scanPdfFailed => 'تعذّر إنشاء ملف PDF';

  @override
  String get settingsSearchHint => 'البحث في الإعدادات';

  @override
  String get settingsSearchClear => 'مسح البحث';

  @override
  String get settingsSearchNoResults => 'لا توجد إعدادات مطابقة';

  @override
  String get settingsSearchNoResultsHint =>
      'جرّب كلمة أخرى أو تحقق من الإملاء.';

  @override
  String get settingsSearchUnavailable =>
      'يظهر هذا الخيار فقط عند تفعيل إعداد ذي صلة.';

  @override
  String createArchiveCompressingSubtitle(String count, String size) {
    return 'ضغط $count ($size)';
  }

  @override
  String createArchiveInsufficientSpace(String required, String available) {
    return 'لا توجد مساحة كافية — المطلوب $required، المتوفر $available فقط.';
  }

  @override
  String get createArchiveNameLabel => 'اسم الأرشيف';

  @override
  String get createArchiveNameHint => 'أرشيف';

  @override
  String get createArchiveSelectFormatTooltip => 'تحديد التنسيق';

  @override
  String get createArchivePasswordLabel => 'كلمة المرور (اختياري)';

  @override
  String get createArchiveConfirmPasswordLabel => 'تأكيد كلمة المرور';

  @override
  String get passphraseStrengthFair => 'مقبول';

  @override
  String get createArchiveCompressionLevel => 'مستوى الضغط';

  @override
  String get createArchiveSplitVolumes => 'تقسيم إلى أجزاء';

  @override
  String get createArchiveSplitVolumeNone => 'بلا';

  @override
  String get createArchiveCustomVolumeSizeLabel =>
      'حجم الجزء المخصص (ميجابايت)';

  @override
  String get createArchiveCustomVolumeSizeHint => 'مثال: 50';

  @override
  String get archiveCompressionStoreTitle => 'تخزين (0) — بدون ضغط';

  @override
  String get archiveCompressionFastTitle => 'سريع (1–3) — سريع';

  @override
  String get archiveCompressionNormalTitle => 'عادي (5) — متوازن';

  @override
  String get archiveCompressionUltraTitle => 'فائق (9) — أصغر حجم';

  @override
  String get fileAssocDocumentViewer => 'عارض المستندات المدمج';

  @override
  String get archiveCompressionMethodLabel => 'طريقة الضغط';

  @override
  String get browserTabsEnabledTitle => 'استخدام علامات تبويب مدير الملفات';

  @override
  String get browserTabsEnabledSubtitle =>
      'أبقِ مواقع متعددة مفتوحة وانتقل بينها.';

  @override
  String get browserTabNew => 'علامة تبويب جديدة';

  @override
  String get browserTabClose => 'إغلاق علامة التبويب';

  @override
  String get browserTabCloseOthers => 'إغلاق علامات التبويب الأخرى';

  @override
  String get browserTabDuplicate => 'تكرار علامة التبويب';

  @override
  String get browserTabMoveToOtherPane => 'نقل إلى اللوحة الأخرى';

  @override
  String get browserTabOpenInNewTab => 'فتح في علامة تبويب جديدة';

  @override
  String browserTabLimitReached(int max) {
    return 'تم بلوغ حد علامات التبويب ($max)';
  }

  @override
  String get browserTabCloseToLeft => 'إغلاق علامات التبويب إلى اليسار';

  @override
  String get browserTabCloseToRight => 'إغلاق علامات التبويب إلى اليمين';

  @override
  String get dualPaneEnabledTitle => 'استخدام لوحتين';

  @override
  String get dualPaneEnabledSubtitle =>
      'اعرض علامتي تبويب مفتوحتين جنبًا إلى جنب عندما تكون الشاشة واسعة بما يكفي. يتطلب تفعيل علامات تبويب مدير الملفات.';

  @override
  String get pressBackAgainToExit => 'اضغط رجوع مرة أخرى للخروج';

  @override
  String get tabEdgeSwipeLabel => 'إيماءة السحب بين علامات التبويب';

  @override
  String get tabSwipeBetweenTabsTitle => 'السحب بين علامات التبويب';

  @override
  String get tabSwipeBetweenTabsOnDesc =>
      'اسحب جانبيًا على مجلد للانتقال إلى علامة التبويب التالية أو السابقة.';

  @override
  String get tabSwipeBetweenTabsOffDesc =>
      'تتغير علامات التبويب من شريط علامات التبويب فقط. وتعمل الإيماءتان أدناه في أي مكان على الشاشة.';

  @override
  String get tabSwipeRightOnFirstTab => 'السحب لليمين على أول علامة تبويب';

  @override
  String get tabSwipeRightAnywhere => 'السحب لليمين في أي مكان';

  @override
  String get tabSwipeLeftOnLastTab => 'السحب لليسار على آخر علامة تبويب';

  @override
  String get tabSwipeLeftAnywhere => 'السحب لليسار في أي مكان';

  @override
  String get tabSwipeActionNewTab => 'فتح علامة تبويب جديدة';

  @override
  String get tabSwipeActionOpenDrawer => 'فتح القائمة الجانبية';

  @override
  String get hideSidebarTooltip => 'إخفاء القائمة الجانبية';

  @override
  String get showSidebarTooltip => 'إظهار القائمة الجانبية';

  @override
  String get tabSwipeActionLoopFirst => 'الانتقال دائريًا إلى أول علامة تبويب';

  @override
  String get tabSwipeActionLoopLast => 'الانتقال دائريًا إلى آخر علامة تبويب';

  @override
  String get tabSwipeActionNothing => 'عدم فعل شيء';

  @override
  String get tabSwipeRightNothingDesc =>
      'ما زالت القائمة الجانبية تُفتح من حافة الشاشة اليسرى ومن زر القائمة.';

  @override
  String get tabSwipeRightLoopDesc =>
      'تُفتح القائمة الجانبية من حافة الشاشة اليسرى أو من زر القائمة. عند وجود علامة تبويب واحدة فقط، تفتحها هذه الإيماءة بدلًا من ذلك.';

  @override
  String get tabSwipeNewTabsFromStripDesc =>
      'ما زالت علامات التبويب الجديدة تُفتح من شريط علامات التبويب.';

  @override
  String get tabSwipePreviewFirstTab => 'أول علامة تبويب';

  @override
  String get tabSwipePreviewLastTab => 'آخر علامة تبويب';

  @override
  String get appBarAtBottomLabel => 'عرض شريط التطبيق في الأسفل';

  @override
  String get appBarAtBottomDesc =>
      'ينقل شريط التطبيق من أعلى الشاشة إلى أسفلها ليسهل الوصول إليه بالإبهام.';

  @override
  String get sectionNavigation => 'التنقل';

  @override
  String get predictiveBackAnimationsLabel => 'الرسوم المتحركة للرجوع التنبؤي';

  @override
  String get predictiveBackAnimationsDesc =>
      'عرض معاينات تفاعلية ورسوم متحركة عند الرجوع للخلف.';

  @override
  String get selectByIconLabel => 'التحديد بالنقر على الأيقونة';

  @override
  String get selectByIconDesc =>
      'في عرض القائمة، يؤدي النقر على أيقونة ملف أو مجلد إلى تحديده. عند الإيقاف، لا يحدث شيء عند النقر على الأيقونة.';

  @override
  String get doubleClickToOpenLabel => 'النقر المزدوج للفتح';

  @override
  String get doubleClickToOpenDesc =>
      'النقر مرة واحدة يحدد العنصر والنقر المزدوج يفتحه، كما في مدير الملفات على سطح المكتب. عند الإيقاف، تفتحه نقرة أو لمسة واحدة.';

  @override
  String get showFileExtensionsLabel => 'إظهار امتدادات الملفات';

  @override
  String get showFileExtensionsDesc =>
      'يعرض الامتداد في نهاية أسماء الملفات. تظهر الامتدادات دائمًا أثناء البحث.';

  @override
  String get itemActionsMenuTitle => 'إجراءات العنصر';

  @override
  String get itemActionsQuickRowHeader => 'صف الإجراءات السريعة';

  @override
  String get itemActionsMenuListHeader => 'قائمة الخيارات';

  @override
  String get itemActionsMoveToQuickRow => 'نقل إلى صف الإجراءات السريعة';

  @override
  String get itemActionsMoveToMenuList => 'نقل إلى قائمة الخيارات';

  @override
  String get skinEditStarted =>
      'محرر المظهر قيد التشغيل. استخدم الأزرار العائمة في أي شاشة لاختيار لون وتغييره.';

  @override
  String get skinEditSaved => 'تم حفظ المظهر';

  @override
  String get skinEditPickTooltip => 'اختيار عنصر لتغيير لونه';

  @override
  String get skinEditPickStopTooltip =>
      'إيقاف الاختيار واستخدام التطبيق بشكل عادي';

  @override
  String get skinEditDoneTooltip => 'حفظ وإغلاق محرر المظهر';

  @override
  String get skinEditHint =>
      'المس أي عنصر لتغيير لونه. المس القطارة مرة أخرى لاستخدام التطبيق بشكل عادي.';

  @override
  String get skinEditLayersTitle => 'الألوان في هذا الموضع';

  @override
  String get skinEditAlsoUsedBy => 'اللون نفسه مستخدم أيضًا في';

  @override
  String get skinEditClosest =>
      'لا يوجد تطابق تام لهذا اللون، وهذا أقرب لون في المظهر.';

  @override
  String get skinEditNoMatch =>
      'هذا الموضع لا يستخدم لون المظهر مباشرة. اختر لونًا من القائمة.';

  @override
  String get skinEditAllColors => 'كل الألوان';

  @override
  String get skinEditBackToEditor => 'العودة إلى محرر الألوان';

  @override
  String get skinEditStatusInherited => 'موروث';

  @override
  String get skinEditReset => 'إعادة تعيين';

  @override
  String get skinEditMoreOptions => 'كل الألوان والخيارات';

  @override
  String get skinEditCollapse => 'طي اللوحة';

  @override
  String get skinEditExpand => 'توسيع اللوحة';

  @override
  String skinEditPageColors(String page) {
    return 'ألوان $page';
  }

  @override
  String get skinEditDockTop => 'نقل اللوحة إلى الأعلى';

  @override
  String get skinEditDockBottom => 'نقل اللوحة إلى الأسفل';

  @override
  String get skinEditEditorIndependent =>
      'يستخدم محرر النصوص ألوانه الخاصة، لذا لن تظهر التغييرات هنا فيه حتى يتبع المظهر التطبيق.';

  @override
  String get cameraKeepShootingTooltip => 'متابعة التصوير بعد كل لقطة';

  @override
  String get cameraSegmentLengthOff => 'إيقاف';

  @override
  String cameraSegmentLengthMinutes(int minutes) {
    return '$minutes دقيقة';
  }

  @override
  String get cameraSegmentLengthTooltip =>
      'تقسيم التسجيل إلى أجزاء تُحفظ أثناء التسجيل';

  @override
  String get cameraFrameRateAuto => 'تلقائي';

  @override
  String get cameraSegmentSpaceMessage =>
      'مساحة الخزنة غير كافية. توقف التسجيل؛ ويُحتفظ بالجزء الذي تعذّر حفظه للمراجعة.';

  @override
  String get audioSegmentedStopTitle => 'إيقاف التسجيل؟';

  @override
  String get audioSegmentedStopMessage =>
      'الأجزاء المسجّلة حتى الآن محفوظة بالفعل في الخزنة. هل تريد الإيقاف الآن وحفظ الباقي؟';

  @override
  String get audioSegmentedStopAction => 'إيقاف وحفظ';

  @override
  String get audioUnsavedPartsTitle => 'لم يتم حفظ بعض الأجزاء';

  @override
  String audioUnsavedPartsMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تعذّر حفظ $count جزء مسجّل.',
      many: 'تعذّر حفظ $count جزءًا مسجّلًا.',
      few: 'تعذّر حفظ $count أجزاء مسجّلة.',
      two: 'تعذّر حفظ جزأين مسجّلين.',
      one: 'تعذّر حفظ جزء مسجّل واحد.',
      zero: 'لم يتعذّر حفظ أي جزء مسجّل.',
    );
    return '$_temp0 حرّر مساحة وأعد المحاولة، أو تجاهلها.';
  }

  @override
  String get segmentRetrySave => 'إعادة المحاولة';

  @override
  String get imageEditorActionAuto => 'تلقائي';

  @override
  String get imageEditorActionFlip => 'قلب';

  @override
  String get imageEditorActionRotate => 'تدوير';

  @override
  String get imageEditorActionColor => 'اللون';

  @override
  String get imageEditorActionOpacity => 'الشفافية';

  @override
  String get imageEditorActionStyle => 'النمط';

  @override
  String get imageEditorExportSave => 'تصدير / حفظ';

  @override
  String get imageEditorRevertOriginal => 'الرجوع إلى الأصل';

  @override
  String get imageEditorTuneImageToolLabel => 'ضبط الصورة';

  @override
  String get imageEditorLooksToolLabel => 'المظاهر';

  @override
  String get imageEditorLookCurrent => 'الحالي';

  @override
  String get imageEditorLookPortrait => 'بورتريه';

  @override
  String get imageEditorLookDramatic => 'درامي';

  @override
  String get imageEditorLookVintage => 'عتيق';

  @override
  String get imageEditorTuneAmbiance => 'الأجواء';

  @override
  String get imageEditorTuneWarmth => 'الدفء';

  @override
  String get imageEditorTuneShadows => 'الظلال';

  @override
  String get imageEditorCropAspectDin => 'DIN';

  @override
  String get imageEditorAngle => 'الزاوية';

  @override
  String get imageEditorTextPlaceholder => 'اضغط مرتين هنا لتغيير النص';

  @override
  String imageEditorPhotoLabel(int index) {
    return 'صورة $index';
  }

  @override
  String get cameraPauseRecordingTooltip => 'إيقاف التسجيل مؤقتًا';

  @override
  String get cameraResumeRecordingTooltip => 'استئناف التسجيل';

  @override
  String get cameraSnapshotTooltip => 'التقاط صورة أثناء التسجيل';

  @override
  String get cameraPauseFailedMessage =>
      'تعذر إيقاف التسجيل مؤقتًا أو استئنافه';

  @override
  String get floatingPlayerTitle => 'مشغّل فيديو عائم';

  @override
  String get floatingPlayerSubtitle =>
      'عند إغلاق المشغّل أثناء تشغيل فيديو، يستمر التشغيل في نافذة صغيرة يمكنك تحريكها.';

  @override
  String get keepScreenOnPlaybackTitle => 'إبقاء الشاشة مضاءة أثناء التشغيل';

  @override
  String get keepScreenOnImagesTitle => 'إبقاء الشاشة مضاءة عند عرض الصور';

  @override
  String get keepScreenOnImagesIdleTitle => 'التوقف بعد هذه المدة دون لمس';

  @override
  String get keepScreenOnImagesIdleNeverSubtitle =>
      'تبقى الشاشة مضاءة ما دامت صورة مفتوحة، لذلك لن يعمل قفل ينتظر إطفاء الشاشة';

  @override
  String get floatingPlayerExpandTooltip => 'توسيع';

  @override
  String get floatingPlayerAudioOnly => 'الصوت فقط';

  @override
  String get masterLockTitle => 'القفل الرئيسي';

  @override
  String get masterLockInactiveSubtitle =>
      'طلب كلمة مرور أو رمز PIN أو نمط لفتح التطبيق';

  @override
  String get masterLockChooseTitle => 'اختر طريقة قفل التطبيق';

  @override
  String get masterLockBackupTitle => 'أضف طريقة فتح احتياطية';

  @override
  String get masterLockBackupMessage =>
      'يتطلب فتح القفل البيومتري كلمة مرور أو PIN أو نمطًا كبديل. أعدّ واحدًا منها أيضًا.';

  @override
  String get masterCredentialPassword => 'كلمة المرور';

  @override
  String get masterCredentialPattern => 'النمط';

  @override
  String get masterCredentialSet => 'تم التعيين';

  @override
  String get masterCredentialNotSet => 'غير معيّن';

  @override
  String get duressMasterLockRequired =>
      'يجب تمكين القفل الرئيسي في أمان التطبيق قبل تكوين فتح الإكراه.';

  @override
  String get skinTokenGroupSurface => 'الأسطح';

  @override
  String get skinTokenGroupContent => 'النصوص والأيقونات';

  @override
  String get skinTokenGroupBorder => 'الحدود';

  @override
  String get skinTokenGroupChrome => 'الشريط العلوي';

  @override
  String get skinTokenGroupAction => 'الأزرار';

  @override
  String get skinTokenGroupControl => 'المفاتيح وأشرطة التمرير';

  @override
  String get skinTokenGroupChoice => 'الشرائح والأقسام';

  @override
  String get skinTokenGroupSelection => 'العناصر المحددة';

  @override
  String get skinTokenGroupOverlay => 'القوائم والحوارات والصفائح';

  @override
  String get skinTokenGroupFloating => 'العناصر العائمة';

  @override
  String get skinTokenSurfacePage => 'خلفية الصفحة';

  @override
  String get skinTokenSurfaceCard => 'البطاقات والصفوف';

  @override
  String get skinTokenSurfaceCardActive => 'البطاقة النشطة';

  @override
  String get skinTokenSurfaceTile => 'المربعات والصور المصغرة';

  @override
  String get skinTokenSurfaceField => 'حقول الإدخال';

  @override
  String get skinTokenContentPrimary => 'النص الأساسي';

  @override
  String get skinTokenContentSecondary => 'النص الثانوي';

  @override
  String get skinTokenContentIcon => 'الأيقونات';

  @override
  String get skinTokenBorderDivider => 'الفواصل';

  @override
  String get skinTokenBorderOutline => 'الخطوط الخارجية';

  @override
  String get skinTokenBorderFocus => 'حلقة التركيز';

  @override
  String get skinTokenChromeOnTopBar => 'نص وأيقونات الشريط العلوي';

  @override
  String get skinTokenActionPrimary => 'الأزرار الممتلئة';

  @override
  String get skinTokenActionOnPrimary => 'تسمية الزر الممتلئ';

  @override
  String get skinTokenActionTonal => 'الأزرار البارزة';

  @override
  String get skinTokenActionOnTonal => 'تسمية الزر البارز';

  @override
  String get skinTokenActionText => 'الأزرار النصية والمحددة';

  @override
  String get skinTokenControlActive => 'حالة تشغيل عنصر التحكم';

  @override
  String get skinTokenControlOnActive => 'مقبض المفتاح وعلامة الاختيار';

  @override
  String get skinTokenControlTrack => 'مسار عنصر التحكم';

  @override
  String get skinTokenControlInactive => 'حالة إيقاف عنصر التحكم';

  @override
  String get skinTokenChoiceBackground => 'الشريحة';

  @override
  String get skinTokenChoiceSelected => 'الشريحة المحددة';

  @override
  String get skinTokenChoiceOnSelected => 'تسمية الشريحة المحددة';

  @override
  String get skinTokenChoiceBorder => 'إطار الشريحة';

  @override
  String get skinTokenSelectionFill => 'الصف المحدد';

  @override
  String get skinTokenSelectionOn => 'نص وأيقونات الصف المحدد';

  @override
  String get skinTokenOverlayMenu => 'القوائم';

  @override
  String get skinTokenOverlayOnMenu => 'نص القائمة';

  @override
  String get skinTokenOverlayDialog => 'مربعات الحوار';

  @override
  String get skinTokenOverlayOnDialog => 'عنوان مربع الحوار';

  @override
  String get skinTokenOverlaySheet => 'الصفائح السفلية';

  @override
  String get skinTokenOverlayOnSheet => 'نص الصفيحة السفلية';

  @override
  String get skinTokenOverlayScrim => 'تعتيم خلفية الحوارات';

  @override
  String get skinTokenFloatingFab => 'زر الإضافة الدائري';

  @override
  String get skinTokenFloatingOnFab => 'أيقونة زر الإضافة الدائري';

  @override
  String get skinTokenFloatingToast => 'كبسولة الرسائل';

  @override
  String get skinTokenFloatingOnToast => 'نص كبسولة الرسائل';

  @override
  String get skinTokenFloatingTooltip => 'تلميحات الأدوات';

  @override
  String get skinTokenFloatingOnTooltip => 'نص تلميح الأداة';

  @override
  String get skinTokenGroupAccent => 'ألوان التمييز';

  @override
  String get skinTokenGroupStatus => 'الحالة والأخطاء';

  @override
  String get skinTokenSurfacePanel => 'اللوحات';

  @override
  String get skinTokenChromeBar => 'الأشرطة وشرائط علامات التبويب';

  @override
  String get skinTokenAccentPrimary => 'لون التمييز';

  @override
  String get skinTokenAccentSecondary => 'لون التمييز الثانوي';

  @override
  String get skinTokenAccentTertiary => 'لون التمييز الثالثي';

  @override
  String get skinTokenAccentTertiaryContainer => 'تعبئة التمييز الثالثي';

  @override
  String get skinTokenAccentOnTertiaryContainer => 'نص تعبئة التمييز الثالثي';

  @override
  String get skinTokenStatusDanger => 'الأخطاء والحذف';

  @override
  String get skinTokenStatusOnDanger => 'النص على لون الخطأ';

  @override
  String get skinTokenStatusDangerContainer => 'تعبئة رسالة الخطأ';

  @override
  String get skinTokenStatusOnDangerContainer => 'نص رسالة الخطأ';

  @override
  String get skinTokenStatusInfo => 'تعبئة رسالة المعلومات';

  @override
  String get skinTokenStatusOnInfo => 'نص رسالة المعلومات';

  @override
  String get bookReaderOpenFailed => 'تعذّر فتح هذا الكتاب';

  @override
  String get comicNoPages => 'لم يتم العثور على صور في هذه القصة المصورة';

  @override
  String get comicPageLoadFailed => 'تعذّر تحميل هذه الصفحة';

  @override
  String get comicReadingDirectionRtl => 'القراءة من اليمين إلى اليسار';

  @override
  String get comicReadingDirectionLtr => 'القراءة من اليسار إلى اليمين';

  @override
  String get epubTextSize => 'حجم النص';

  @override
  String get epubThemeOriginal => 'الأصلي';

  @override
  String epubChapterFallbackTitle(int number) {
    return 'الفصل $number';
  }

  @override
  String get bookReaderSettingsTitle => 'إعدادات القارئ';

  @override
  String get bookReaderTextSection => 'النص';

  @override
  String get bookReaderReadingModeTitle => 'وضع القراءة';

  @override
  String get bookReaderPageFlippingLabel => 'تقليب الصفحات';

  @override
  String get bookReaderColorModeLabel => 'نمط اللون';

  @override
  String get bookReaderTextDirectionLabel => 'اتجاه النص';

  @override
  String get bookReaderTwoPageLandscapeLabel => 'صفحتان في الوضع الأفقي';

  @override
  String get bookReaderPageMarginsLabel => 'هوامش الصفحة';

  @override
  String get bookReaderFontFaceLabel => 'نوع الخط';

  @override
  String get bookReaderFontPublisherDefault => 'الافتراضي للناشر';

  @override
  String get bookReaderFontSerif => 'خط ذو زوائد';

  @override
  String get bookReaderFontSansSerif => 'خط بلا زوائد';

  @override
  String get bookReaderFontMonospace => 'أحادي المسافة';

  @override
  String get bookReaderFontWeightLabel => 'سُمك الخط';

  @override
  String get bookReaderLineSpacingLabel => 'تباعد الأسطر';

  @override
  String get bookReaderTextAlignmentLabel => 'محاذاة النص';

  @override
  String get bookReaderTextAlignLeft => 'محاذاة لليسار';

  @override
  String get bookReaderTextAlignJustified => 'ضبط';

  @override
  String get bookReaderTextAlignCenter => 'توسيط';

  @override
  String get bookReaderTextAlignRight => 'محاذاة لليمين';

  @override
  String get comicReaderModeSinglePage => 'صفحة واحدة';

  @override
  String get comicReaderModeTwoPageSpread => 'صفحتان متقابلتان';

  @override
  String get vaultSyncBrowseAllButton => 'تصفح كل العناصر';

  @override
  String get vaultSyncExplorerTitle => 'تصفح وحدتي التخزين';

  @override
  String get vaultSyncExplorerEmptyTitle => 'لا شيء للعرض';

  @override
  String get vaultSyncExplorerEmptyMessage =>
      'لا توجد عناصر في هذا المجلد تطابق هذا المرشح.';

  @override
  String get vaultSyncExplorerLoadFailedTitle => 'تعذّرت قراءة هذا المجلد';

  @override
  String get vaultSyncExplorerLoadFailedMessage =>
      'تعذّر عرض محتويات أحد التخزينين. تأكد من أن كليهما مفتوح ومتصل، ثم أعد المحاولة.';

  @override
  String get vaultSyncFilterAll => 'الكل';

  @override
  String get vaultSyncFilterDifferences => 'الاختلافات';

  @override
  String get vaultSyncFilterNewer => 'نسخة أحدث';

  @override
  String get vaultSyncFilterConflicts => 'بحاجة إلى مراجعة';

  @override
  String get vaultSyncFilterDeletions => 'عمليات الحذف';

  @override
  String get vaultSyncFilterNoMatchesMessage =>
      'لا توجد عناصر تطابق هذا المرشح.';

  @override
  String get vaultSyncSortTooltip => 'ترتيب';

  @override
  String get vaultSyncSortPath => 'المسار';

  @override
  String get vaultSyncSortSize => 'الأكبر أولًا';

  @override
  String get vaultSyncSortModified => 'الأحدث أولًا';

  @override
  String get vaultSyncSortStatus => 'الحالة';

  @override
  String get vaultSyncStatusInSync => 'متزامن';

  @override
  String get vaultSyncStatusFolder => 'مجلد';

  @override
  String vaultSyncDeletionsQueuedLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عملية حذف',
      many: '$count عملية حذف',
      few: '$count عمليات حذف',
      two: 'عمليتا حذف',
      one: 'عملية حذف واحدة',
      zero: 'لا عمليات حذف',
    );
    return '$_temp0';
  }

  @override
  String vaultSyncConfirmDeletionsMessage(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'حذف $count عنصر نهائيًا؟ لا يمكن التراجع.',
      many: 'حذف $count عنصرًا نهائيًا؟ لا يمكن التراجع.',
      few: 'حذف $count عناصر نهائيًا؟ لا يمكن التراجع.',
      two: 'حذف عنصرين نهائيًا؟ لا يمكن التراجع.',
      one: 'حذف عنصر واحد نهائيًا؟ لا يمكن التراجع.',
      zero: 'لا توجد عناصر لحذفها.',
    );
    return '$_temp0';
  }

  @override
  String get vaultSyncResultsStaleMessage =>
      'قد تكون النتائج قديمة بعد الحذف. قارن مجددًا للتحديث.';

  @override
  String vaultSyncSelectedCount(num count) {
    return 'تم تحديد $count';
  }

  @override
  String vaultSyncOpenCopyAction(String side) {
    return 'فتح النسخة في $side';
  }

  @override
  String get vaultSyncOpenFolderAction => 'فتح المجلد';

  @override
  String get vaultSyncShowInFolderAction => 'إظهار في المجلد';

  @override
  String get vaultSyncDeleteFromBothAction => 'حذف من وحدتي التخزين';

  @override
  String vaultSyncDeleteBothSidesLabel(String left, String right) {
    return '$left و$right';
  }

  @override
  String vaultSyncDeleteConfirmMessage(String where) {
    return 'سيحذف هذه العناصر نهائيًا من $where، بما في ذلك محتويات المجلدات. لا يمكن التراجع.';
  }

  @override
  String vaultSyncDeleteDoneMessage(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم حذف $count عنصر',
      many: 'تم حذف $count عنصرًا',
      few: 'تم حذف $count عناصر',
      two: 'تم حذف عنصرين',
      one: 'تم حذف عنصر واحد',
      zero: 'لم يُحذف أي عنصر',
    );
    return '$_temp0';
  }

  @override
  String vaultSyncDeletePartialMessage(int deleted, int failed) {
    return 'تم حذف $deleted، لكن تعذّر حذف $failed';
  }

  @override
  String get vaultSyncCopyDoneMessage => 'تم النسخ';

  @override
  String get vaultSyncCopyFailedMessage =>
      'تعذّر نسخ بعض العناصر. راجع قائمة النقل للتفاصيل.';

  @override
  String vaultSyncOpenFailedMessage(String name) {
    return 'تعذّر فتح $name';
  }

  @override
  String get vaultSyncDetailsNotOnThisSide => 'غير موجود في وحدة التخزين هذه';

  @override
  String get vaultSyncDetailsFolder => 'مجلد';

  @override
  String vaultSyncStatusNewerIn(String storage) {
    return 'أحدث في $storage';
  }

  @override
  String vaultSyncBadgeOnlyIn(int count, String storage) {
    return '$count في $storage فقط';
  }

  @override
  String vaultSyncBadgeNewerIn(int count, String storage) {
    return '$count أحدث في $storage';
  }

  @override
  String vaultSyncFolderOnlyInDetail(String storage) {
    return 'مجلد — في $storage فقط';
  }

  @override
  String get vaultSyncDirectionOneWay => 'نسخ أحادي الاتجاه';

  @override
  String get vaultSyncDirectionOneWaySubtitle =>
      'ينسخ الملفات الجديدة والمحدَّثة في الاتجاه الموضح؛ المصدر لا يتغير.';

  @override
  String get vaultSyncDirectionMirror => 'مزامنة مرآة';

  @override
  String get vaultSyncDirectionMirrorSubtitle =>
      'يستبدل الوجهة بنسخة مطابقة؛ تُحذف العناصر الموجودة في الوجهة فقط.';

  @override
  String vaultSyncActionCopyTo(String storage) {
    return 'نسخ ← $storage';
  }

  @override
  String vaultSyncCopyNowToAction(String storage) {
    return 'نسخ إلى $storage الآن';
  }

  @override
  String vaultSyncDeleteFromAction(String storage) {
    return 'حذف من $storage';
  }

  @override
  String vaultSyncPlanDeleteFrom(String storage) {
    return 'حذف من $storage عند المزامنة';
  }

  @override
  String vaultSyncFilterOnlyIn(String storage) {
    return 'في $storage فقط';
  }

  @override
  String get vaultSyncChooseFirstStorage => 'اختر وحدة التخزين الأولى';

  @override
  String get vaultSyncChooseSecondStorage => 'اختر وحدة التخزين الثانية';

  @override
  String get vaultSyncChangeButton => 'تغيير';

  @override
  String get vaultSyncChooseButton => 'اختيار';

  @override
  String get vaultSyncChooseStorageTitle => 'اختر وحدة تخزين';

  @override
  String get vaultSyncChooseStorageHint =>
      'اختر وحدة التخزين أولًا، ثم المجلد الذي بداخلها للمقارنة.';

  @override
  String get vaultSyncCurrentStorageBadge => 'الحالية';

  @override
  String vaultSyncPickFolderTitle(String storage) {
    return 'مجلد في $storage';
  }

  @override
  String get vaultSyncDirectionSectionTitle => 'الاتجاه';

  @override
  String get vaultSyncDirectionMirrorWarning => 'يحذف ملفات';

  @override
  String get vaultSyncDirectionSourceLabel => 'المصدر';

  @override
  String get vaultSyncDirectionTargetLabel => 'الوجهة';

  @override
  String get vaultSyncDirectionSwapButton => 'تبديل';

  @override
  String get vaultSyncDirectionRecommendedLabel => 'موصى به';

  @override
  String get categoriesSectionTitle => 'التصنيفات';

  @override
  String get categoryShortcutsTitle => 'اختصارات التصنيفات';

  @override
  String get categoryShortcutsEnable => 'إظهار اختصارات التصنيفات';

  @override
  String get categoryShortcutsEnableSubtitle =>
      'الصور ومقاطع الفيديو والملفات الصوتية والمستندات من جميع وحدات التخزين، في القائمة الجانبية';

  @override
  String get categoryShortcutsRestore => 'استعادة الاختصارات الافتراضية';

  @override
  String get categorySourceAll => 'جميع وحدات التخزين';

  @override
  String get categorySourceTooltip => 'اختيار المصدر';

  @override
  String get categoryFolderStructure => 'عرض بنية المجلدات الأصلية';

  @override
  String categoryScanning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'جارٍ الفحص… تم فحص $count مجلد',
      many: 'جارٍ الفحص… تم فحص $count مجلدًا',
      few: 'جارٍ الفحص… تم فحص $count مجلدات',
      two: 'جارٍ الفحص… تم فحص مجلدين',
      one: 'جارٍ الفحص… تم فحص مجلد واحد',
      zero: 'جارٍ الفحص… لم يُفحص أي مجلد',
    );
    return '$_temp0';
  }

  @override
  String get categoryEmpty => 'لم يتم العثور على شيء في هذا التصنيف';

  @override
  String get categoryNoVaultsUnlocked => 'لم يتم إلغاء قفل أي خزينة';

  @override
  String get categoryScanLimitReached =>
      'قد تكون النتائج غير مكتملة — توقف الفحص عند حده الأقصى.';

  @override
  String get categoryShareOneSource =>
      'اختر ملفات من وحدة تخزين واحدة في كل مرة لمشاركتها.';

  @override
  String categoryClipboardReady(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ملف جاهز للصق',
      many: '$count ملفًا جاهزًا للصق',
      few: '$count ملفات جاهزة للصق',
      two: 'ملفان جاهزان للصق',
      one: 'ملف واحد جاهز للصق',
      zero: 'لا توجد ملفات جاهزة للصق',
    );
    return '$_temp0 — افتح مجلدًا للصق';
  }

  @override
  String get categoryIndexInVaultsTitle =>
      'الاحتفاظ بفهرس التصنيفات في الخزائن';

  @override
  String get categoryIndexInVaultsSubtitle =>
      'يُحفظ مشفّرًا في مجلد إعدادات كل خزنة عند فتح فئة، لتظهر الملفات فورًا في المرة التالية. لا يُحفظ شيء على هاتفك.';

  @override
  String get categoryIndexClear => 'مسح فهارس التصنيفات';

  @override
  String get categoryIndexClearSubtitle =>
      'إزالة الفهرس من كل خزينة تم إلغاء قفلها';

  @override
  String get categoryIndexCleared => 'تم مسح فهارس التصنيفات';

  @override
  String get lockFlushRefusedTitle => 'تعذّرت الكتابة على الجهاز';

  @override
  String lockFlushRefusedMessage(String name) {
    return 'لم يتم قفل $name لأن الجهاز لم يقبل آخر التغييرات. لا تزال بانتظار الحفظ في التطبيق. تحقق من الاتصال وأعد المحاولة، أو اقفل على أي حال وتجاهل التغييرات.';
  }

  @override
  String get lockAnywayButton => 'اقفل على أي حال';

  @override
  String vaultListingHiddenEntryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# إدخال غير معروض',
      many: '# إدخالًا غير معروض',
      few: '# إدخالات غير معروضة',
      two: 'إدخالان غير معروضين',
      one: 'إدخال واحد غير معروض',
      zero: 'لا توجد إدخالات مخفية',
    );
    return '$_temp0';
  }

  @override
  String get vaultListingDetails => 'التفاصيل';

  @override
  String get vaultListingSymbolicLinksTitle => 'الاختصارات';

  @override
  String get vaultListingSymbolicLinksNote =>
      'تفتح الاختصارات أهدافها عند النقر عليها. تبقى الأهداف النسبية داخل هذه الخزنة؛ أما المطلقة أو التالفة فلا يمكن فتحها.';

  @override
  String get vaultListingHiddenEntriesTitle => 'إدخالات غير معروضة';

  @override
  String get vaultListingHiddenEntriesBody =>
      'هذه الإدخالات موجودة في الخزنة لكن تعذّر عرضها. يحدث هذا غالبًا عندما ينشئ تطبيق المزامنة نسخًا متعارضة (مثل \"name (1)\") أو عندما لا يكتمل الرفع. يمكن حل النسخ المتعارضة باستخدام Cryptomator على الكمبيوتر. لم يتم تغيير أي شيء هنا أو حذفه.';

  @override
  String get vaultListingTargetUnreadable => '(تعذّرت قراءة الوجهة)';

  @override
  String get vaultListingLinkTargetCopied => 'تم نسخ وجهة الرابط';

  @override
  String get galleryFilterTooltip => 'تصفية';

  @override
  String get galleryFilterMenuOpen => 'تصفية…';

  @override
  String get galleryFilterClearAll => 'مسح عوامل التصفية';

  @override
  String get galleryFilterClear => 'مسح';

  @override
  String get galleryFilterMatchAny => 'أي';

  @override
  String get galleryFilterMatchAll => 'الكل';

  @override
  String get galleryFoldersMenu => 'مجلدات المعرض';

  @override
  String get galleryFoldersHint =>
      'اختر المجلدات التي يفحصها المعرض (بما فيها المجلدات الفرعية). وإذا لم تختر أيًا منها، يُفحص التخزين بأكمله.';

  @override
  String galleryFilterShownOfTotal(int shown, int total) {
    return 'عرض $shown من $total';
  }

  @override
  String galleryFilterTotal(int count) {
    return 'الإجمالي: $count';
  }

  @override
  String galleryFilterIndexing(int done, int total) {
    return 'جارٍ قراءة تفاصيل الصور: $done من $total. تظهر الوسوم والأماكن والكاميرات تدريجيًا.';
  }

  @override
  String get galleryFilterSearchHint =>
      'ابحث في الوسوم والأماكن والكاميرات والمجلدات…';

  @override
  String get galleryFilterTapHint => 'انقر للعرض فقط، واضغط مطولًا للإخفاء.';

  @override
  String get galleryFilterGroupBy => 'تجميع حسب';

  @override
  String galleryFilterShowAll(int count) {
    return 'الكل ($count)';
  }

  @override
  String get galleryFilterShowFewer => 'أقل';

  @override
  String get galleryGroupNone => 'بلا';

  @override
  String get galleryGroupDay => 'يوم';

  @override
  String get galleryGroupMonth => 'شهر';

  @override
  String get galleryGroupYear => 'سنة';

  @override
  String get galleryGroupFolder => 'مجلد';

  @override
  String get galleryGroupType => 'نوع';

  @override
  String get galleryGroupPlace => 'مكان';

  @override
  String get galleryGroupCamera => 'كاميرا';

  @override
  String get galleryFilterSectionType => 'النوع';

  @override
  String get galleryFilterSectionTags => 'الوسوم';

  @override
  String get galleryFilterSectionPlaces => 'الأماكن';

  @override
  String get galleryFilterSectionCameras => 'الكاميرات';

  @override
  String get galleryFilterSectionRating => 'التقييم';

  @override
  String get galleryFilterSectionSize => 'حجم الملف';

  @override
  String get galleryFilterSectionFolders => 'المجلدات';

  @override
  String get galleryFilterSectionMissing => 'المفقودة';

  @override
  String get galleryTypePhotos => 'صور';

  @override
  String get galleryTypeVideos => 'فيديوهات';

  @override
  String get galleryTypeAnimated => 'متحركة';

  @override
  String get galleryOrientationLandscape => 'أفقي';

  @override
  String get galleryOrientationPortrait => 'عمودي';

  @override
  String get galleryOrientationSquare => 'مربع';

  @override
  String get gallerySizeSmall => 'أقل من 1 ميغابايت';

  @override
  String get gallerySizeMedium => '1 – 10 ميغابايت';

  @override
  String get gallerySizeLarge => 'أكثر من 10 ميغابايت';

  @override
  String get galleryMissingLocation => 'بدون موقع';

  @override
  String get galleryMissingTags => 'بدون وسوم';

  @override
  String get galleryMissingCamera => 'بدون معلومات الكاميرا';

  @override
  String get galleryMissingDateTaken => 'بدون تاريخ التقاط';

  @override
  String galleryPlaceHintCity(int km) {
    return 'أقرب مدينة ضمن $km كم';
  }

  @override
  String galleryPlaceHintCoordinates(int km) {
    return 'لا توجد مدينة ضمن $km كم: مجمّعة حسب الإحداثيات';
  }

  @override
  String get cryptomatorBackupKeyFilesTitle =>
      'نسخ احتياطي لملفات المفاتيح عند فتح القفل';

  @override
  String get cryptomatorBackupKeyFilesSubtitle =>
      'يحتفظ بنسخة من masterkey.cryptomator وvault.cryptomator بجوار الملفات الأصلية، كما يفعل Cryptomator على سطح المكتب. يسري من عملية الفتح التالية. جلسات القراءة فقط لا تكتب أي شيء أبدًا.';

  @override
  String get cryptomatorUpgradeTitle => 'ترقية تنسيق الخزنة';

  @override
  String get cryptomatorUpgradeSubtitle =>
      'تستخدم هذه الخزنة التنسيق 7 الأقدم.';

  @override
  String get cryptomatorUpgradeLockFirst => 'اقفل الخزنة لترقيتها';

  @override
  String get cryptomatorUpgradeWarning =>
      'تؤدي الترقية إلى تحويل هذه الخزنة إلى التنسيق 8. لا يمكن التراجع عنها، ولن تتمكن إصدارات Cryptomator الأقدم من 1.6 من فتح الخزنة بعد ذلك.\n\nيُحتفظ بنسخة من ملف المفتاح الحالي باسم masterkey.cryptomator.<id>.bkup. إذا كان تطبيق آخر يزامن هذه الخزنة، فدعه ينهي المزامنة أولًا.';

  @override
  String get cryptomatorUpgradeConfirm => 'أفهم أنه لا يمكن التراجع عن هذا';

  @override
  String get cryptomatorUpgradeAction => 'ترقية';

  @override
  String get cryptomatorUpgradedMessage => 'تمت ترقية الخزنة إلى التنسيق 8';

  @override
  String get cryptomatorUpgradeUnlockedError => 'اقفل الخزنة أولًا';

  @override
  String get cryptomatorConfigMissingWarning =>
      'ملف vault.cryptomator مفقود. إذا كان تطبيق آخر يزامن هذه الخزنة، فانتظر حتى ينتهي ثم أعد المحاولة. لا تقم بالترقية.';

  @override
  String get cryptomatorUpgradeFailedMessage => 'تعذرت ترقية الخزنة';

  @override
  String get newSymbolicLinkTitle => 'رابط رمزي جديد';

  @override
  String get symbolicLinkNameHint => 'اسم الرابط';

  @override
  String get symbolicLinkTargetHint => 'يشير إلى';

  @override
  String get symbolicLinkTargetHelper =>
      'يُخزَّن كما كُتب. تُحلّ الأهداف النسبية داخل هذه الخزنة عند الفتح؛ ولا تُتبع الأهداف المطلقة.';

  @override
  String get symbolicLinkTargetTooLong =>
      'الهدف طويل جدًا (الحد الأقصى 32,767 بايت)';

  @override
  String get symbolicLinkTargetInvalid =>
      'لا يمكن أن يحتوي الهدف على محرف فارغ (null)';

  @override
  String get symbolicLinkNameTaken =>
      'يوجد ملف أو مجلد أو رابط بهذا الاسم بالفعل';

  @override
  String get deleteSymbolicLinkTitle => 'حذف الرابط الرمزي؟';

  @override
  String deleteSymbolicLinkMessage(String name) {
    return 'هل تريد حذف الرابط \"$name\"؟ يُحذف الرابط فقط، لا ما يشير إليه.';
  }

  @override
  String get symbolicLinkRenameTitle => 'إعادة تسمية الرابط الرمزي';

  @override
  String get symbolicLinkBrowseTarget => 'استعراض الخزنة';

  @override
  String get symbolicLinkSelectTargetTitle => 'اختيار وجهة الاختصار';

  @override
  String get symbolicLinkSelectThisFolder => 'اختيار هذا المجلد';

  @override
  String get symbolicLinkPickerLoadError => 'تعذر تحميل هذا المجلد';

  @override
  String get shortcutBadge => 'اختصار';

  @override
  String get emptyFolder => 'هذا المجلد فارغ';

  @override
  String get symbolicLinkTargetHelperRelative =>
      'استخدم مسارًا نسبيًا داخل هذه الحاوية. قد يكون الهدف مفقودًا؛ ولا يغيّره تغيير اسم الرابط أو حذفه.';

  @override
  String get symbolicLinkTargetOutsideVault =>
      'يجب أن يكون الهدف مسارًا نسبيًا يبقى داخل هذا الحاوي.';

  @override
  String get symbolicLinkPickerUnresolvable =>
      'تعذّر إنشاء هدف نسبي من هنا. اكتب الهدف يدويًا.';

  @override
  String get editMetadataAction => 'تعديل البيانات الوصفية';

  @override
  String get editTagsAction => 'تعديل الوسوم';

  @override
  String get editDateTimeAction => 'تعديل التاريخ والوقت';

  @override
  String get removeMetadataAction => 'إزالة البيانات الوصفية';

  @override
  String get metadataFormatsNote =>
      'تُكتب الوسوم والتواريخ وعمليات الإزالة في صور JPEG وPNG وWebP، وتُكتب التواريخ في صور HEIC. أما الملفات الأخرى فتحصل على تاريخ تعديل جديد فقط.';

  @override
  String get metadataReadOnlyMessage => 'هذه الخزنة للقراءة فقط';

  @override
  String get tagsAddHint => 'أضف وسومًا مفصولة بفواصل';

  @override
  String get tagsNoneYet => 'لا توجد وسوم بعد';

  @override
  String get dateModeSet => 'تعيين';

  @override
  String get dateModeShift => 'إزاحة';

  @override
  String get dateModeFromModified => 'من تاريخ التعديل';

  @override
  String get dateModeFromName => 'من اسم الملف';

  @override
  String get dateShiftLater => 'لاحقًا';

  @override
  String get dateShiftEarlier => 'أبكر';

  @override
  String get dateDaysLabel => 'أيام';

  @override
  String get dateHoursLabel => 'ساعات';

  @override
  String get dateMinutesLabel => 'دقائق';

  @override
  String get dateAlsoSetModified => 'عيّن أيضًا تاريخ تعديل الملف';

  @override
  String dateFromNameMatches(int matched, int total) {
    return '$matched من $total من أسماء الملفات تحتوي على تاريخ';
  }

  @override
  String get stripExifLabel => 'Exif (الكاميرا، التاريخ، الموقع)';

  @override
  String get stripXmpLabel => 'XMP (الوسوم، التقييم، بيانات التحرير)';

  @override
  String get stripIptcLabel => 'IPTC / Photoshop (التعليقات، الاعتمادات)';

  @override
  String get stripCommentsLabel => 'التعليقات';

  @override
  String get stripIccLabel => 'ملف تعريف الألوان (قد يغيّر الألوان)';

  @override
  String get stripKeepOrientationLabel => 'الاحتفاظ بالاتجاه';

  @override
  String get stripKeepOrientationDesc =>
      'بدونه قد تظهر الصور الملتقطة بشكل جانبي مُدارة';

  @override
  String get stripWarning =>
      'يؤدي هذا إلى إعادة كتابة الملفات ولا يمكن التراجع عنه.';

  @override
  String metadataProgress(int done, int total) {
    return 'جارٍ تحديث $done من $total';
  }

  @override
  String metadataResultUpdated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم تحديث $count ملفات',
      one: 'تم تحديث ملف واحد',
    );
    return '$_temp0';
  }

  @override
  String get metadataResultUnchanged => 'لا شيء يحتاج إلى تغيير';

  @override
  String metadataResultSkipped(int count) {
    return 'تم تخطي $count (غير مدعوم)';
  }

  @override
  String metadataResultFailed(int count) {
    return 'فشل $count';
  }

  @override
  String get showNoMediaFoldersLabel => 'إظهار مجلدات .nomedia';

  @override
  String get showNoMediaFoldersDesc =>
      'تضمين المجلدات المعلَّمة بملف .nomedia، التي تتجاهلها تطبيقات المعرض عادةً';

  @override
  String get motionPhotoCopyNote =>
      'النسخة المعدّلة صورة ثابتة. يبقى الملف الأصلي وبيانات EXIF الوصفية وأي فيديو مضمّن دون تغيير.';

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
      'يحذف تفاصيل الصور المحفوظة. يُعاد بناء الفهرس أثناء التصفح.';

  @override
  String get galleryMetadataIndexClearedMessage =>
      'Gallery metadata index cleared.';

  @override
  String get musicIndexClearAction => 'Clear saved music index';

  @override
  String get musicIndexClearConfirmTitle => 'Clear saved music index?';

  @override
  String get musicIndexClearConfirmMessage =>
      'يحذف تفاصيل المقاطع المحفوظة. يعيد وضع الموسيقى بناء الفهرس عند فتحه في المرة التالية.';

  @override
  String get musicIndexClearedMessage => 'Music index cleared.';

  @override
  String get clearSavedIndexButton => 'Clear index';

  @override
  String get appIndexClearedUnlockMessage =>
      'تم مسح نسخة تخزين التطبيق. افتح الخزنة بصلاحية الكتابة لمسح نسخة الفهرس داخلها.';

  @override
  String get savedIndexClearFailedMessage =>
      'Could not clear all saved index data.';

  @override
  String get libraryStorageReadOnly =>
      'Vault is read-only; the music index is not saved.';

  @override
  String get clearLocalStorageThumbnailCacheMessage =>
      'يحذف الصور المصغرة المخزنة مؤقتًا للتخزين المحلي. تُعاد إنشاؤها أثناء تصفح الوسائط.';

  @override
  String vcToolsDetectedFormat(String format) {
    return 'تم اكتشاف: $format';
  }

  @override
  String get vcToolsUnencryptedDetected =>
      'يبدو أن الملف غير مشفر؛ تتطلب هذه الأداة حاوية مشفرة';

  @override
  String get vcToolsAssumingVeraCrypt =>
      'تعذر اكتشاف التنسيق تلقائيًا؛ سيتم افتراض VeraCrypt';

  @override
  String get vcToolsManualFormat => 'تعيين يدويًا';

  @override
  String get vcToolsExpandInsufficientSpaceForSize =>
      'لا توجد مساحة خالية كافية على الجهاز لهذا الحجم.';

  @override
  String vcToolsNewSizePreview(String size) {
    return 'الحجم الجديد: $size';
  }

  @override
  String vcToolsNewSizePreviewWithAdded(String size, String added) {
    return 'الحجم الجديد: $size (+$added)';
  }

  @override
  String get vcToolsFileSize => 'حجم الملف';

  @override
  String get vcToolsCurrentSize => 'الحجم الحالي';

  @override
  String vcToolsFreeOnDevice(String size) {
    return 'المساحة الخالية على الجهاز: $size';
  }

  @override
  String get vcToolsSetExactTotalInstead =>
      'تعيين الحجم الإجمالي المحدد بدلًا من ذلك';

  @override
  String get vcToolsBitLockerDiskImageSizeHint =>
      'لصورة قرص (VHD/VHDX)، أدخل الحجم الإجمالي الجديد للقرص الافتراضي، وليس حجم الملف.';

  @override
  String get vcToolsNewTotalSize => 'الحجم الإجمالي الجديد';

  @override
  String get vcToolsAddSize => 'إضافة';

  @override
  String vcToolsQuickAddGiB(String amount) {
    return '+$amount GiB';
  }

  @override
  String get vcToolsDoubleSize => 'مضاعفة';

  @override
  String get vcToolsSizeMustExceedCurrent =>
      'يجب أن يكون الحجم الجديد أكبر من الحجم الحالي.';

  @override
  String get vcToolsInsufficientFreeSpace =>
      'لا توجد مساحة خالية كافية على الجهاز.';

  @override
  String get vcToolsContainerSectionHeader => 'الحاوية';

  @override
  String get vcToolsCredentialsSectionHeader => 'بيانات الاعتماد';

  @override
  String get vcToolsVolumeOptionsSectionHeader => 'خيارات وحدة التخزين';

  @override
  String get vcToolsDetectingFormat => 'جارٍ الكشف…';

  @override
  String get indexesAndThumbnailsTitle => 'الفهارس والصور المصغّرة';

  @override
  String get resetFileManagerSettingsTitle =>
      'إعادة تعيين إعدادات مدير الملفات؟';

  @override
  String get resetFileManagerSettingsMessage =>
      'يعيد كل خيار في هذه الشاشة إلى قيمته الافتراضية، بما فيها إعدادات علامات التبويب والتخطيط وشريط الأدوات والشبكة والصور المصغرة والعارض والمظهر. لا تتغير الملفات ولا الإشارات المرجعية ولا اختيارات كل مجلد.';

  @override
  String get dropImportOverlayLabel => 'أفلت للاستيراد إلى هذا المجلد';

  @override
  String dropImportSkippedItems(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'لا يمكن استيراد $count عنصر تم إفلاته',
      many: 'لا يمكن استيراد $count عنصرًا تم إفلاته',
      few: 'لا يمكن استيراد $count عناصر تم إفلاتها',
      two: 'لا يمكن استيراد عنصرين تم إفلاتهما',
      one: 'لا يمكن استيراد عنصر واحد تم إفلاته',
      zero: 'لا يمكن استيراد أي عناصر تم إفلاتها',
    );
    return '$_temp0';
  }

  @override
  String get dropVaultOverlayLabel => 'أفلت حاوية أو مجلد خزنة لإضافتها';

  @override
  String get dropVaultUnsupported =>
      'أفلت ملفات حاويات، أو مجلد خزنة واحدًا فقط.';

  @override
  String get pathFieldHint => 'اكتب مسارًا';

  @override
  String get editPathTooltip => 'تعديل المسار';

  @override
  String get goToPathTooltip => 'انتقال';

  @override
  String get pathOutsideStorage => 'هذا المسار خارج وحدة التخزين هذه';

  @override
  String pathNotFound(String path) {
    return 'المسار غير موجود: $path';
  }

  @override
  String get browserTabOpenInNewWindow => 'فتح في نافذة جديدة';

  @override
  String get storageLocationLabel => 'موقع التخزين';

  @override
  String get storageLocationPicked => 'اختيار موقع';

  @override
  String get storageLocationAppStorage => 'مساحة تخزين التطبيق';

  @override
  String get appStorageCreateNote =>
      'يُحفظ في التخزين الخاص بالتطبيق، حيث لا يصل إليه سواه. يؤدي إلغاء تثبيت التطبيق أو مسح بياناته إلى حذفه، لذا انسخ احتياطيًا كل ما هو مهم.';

  @override
  String get vaultNameLabel => 'اسم الخزنة';

  @override
  String get vaultNameRequired => 'اسم الخزنة مطلوب';

  @override
  String get moveToAppStorageTile => 'نقل إلى مساحة تخزين التطبيق';

  @override
  String get moveToAppStorageSubtitle =>
      'احتفظ بهذه الخزنة داخل مساحة التخزين الخاصة بالتطبيق';

  @override
  String get moveOutOfAppStorageTile => 'نقل خارج مساحة تخزين التطبيق';

  @override
  String get moveOutOfAppStorageSubtitle => 'احفظ هذه الخزنة في موقع تختاره';

  @override
  String get relocateSaveChangesFirst =>
      'احفظ تغييراتك أو تجاهلها قبل نقل الخزنة.';

  @override
  String get relocateToAppStorageTitle => 'النقل إلى مساحة تخزين التطبيق؟';

  @override
  String get relocateToAppStorageBody =>
      'تُنسخ الخزنة إلى التخزين الخاص بالتطبيق ويُتحقق منها بايتًا ببايت أولًا. تنتقل كلمة المرور المحفوظة والإعدادات معها.';

  @override
  String get relocateFromAppStorageTitle => 'النقل خارج مساحة تخزين التطبيق؟';

  @override
  String get relocateFromAppStorageBody =>
      'أنت تختار مكان حفظ الخزنة. تُنسخ إليه ويُتحقق منها بايتًا ببايت أولًا. تنتقل كلمة المرور المحفوظة والإعدادات معها.';

  @override
  String get appStorageRiskNote =>
      'تُحذف الخزنات الموجودة في تخزين التطبيق عند إلغاء تثبيت التطبيق أو مسح بياناته أو تشغيل المسح الطارئ. انسخ احتياطيًا كل ما هو مهم.';

  @override
  String get relocateDeleteOriginal => 'حذف الأصل بعد التحقق من النسخة';

  @override
  String get relocatePhaseCopying => 'جارٍ نسخ الخزنة وفحصها…';

  @override
  String get relocatePhaseSwitching => 'جارٍ التحويل إلى الموقع الجديد…';

  @override
  String get relocatePhaseFinishing => 'جارٍ الإنهاء…';

  @override
  String get relocatedToAppStorage => 'تم نقل الخزنة إلى مساحة تخزين التطبيق.';

  @override
  String get relocatedFromAppStorage =>
      'تم نقل الخزنة خارج مساحة تخزين التطبيق.';

  @override
  String get relocateNoteBiometricsDropped =>
      'تعذّر نقل فتح القفل البيومتري. افتح القفل بكلمة المرور ثم أعدّ القياسات الحيوية مجددًا.';

  @override
  String get relocateNoteAutomationReset =>
      'أُعيد ضبط وصول الأتمتة لهذه الخزنة. فعّله مجددًا من إعدادات الأتمتة الخاصة بها.';

  @override
  String get relocateNoteOriginalLeftBehind =>
      'تعذّر حذف الأصل وهو لا يزال في موقعه القديم. يمكنك حذفه بنفسك.';

  @override
  String get relocateErrorUnlocked => 'اقفل الخزنة قبل نقلها.';

  @override
  String get relocateErrorUnsupported => 'لا يمكن نقل هذا النوع من الخزائن.';

  @override
  String get relocateErrorSplit =>
      'لا يمكن نقل الحاويات المقسّمة. ادمج الأجزاء أولاً.';

  @override
  String get relocateErrorNotVaultFolder =>
      'لا يحتوي هذا المجلد على ملف إعدادات خزنة.';

  @override
  String get relocateErrorVerifyFailed =>
      'لم تتطابق النسخة مع الأصل فتم تجاهلها. لم يتغير شيء.';

  @override
  String get relocateErrorSwitchFailed =>
      'تم إنشاء النسخة لكن التطبيق تعذّر عليه التبديل إليها، فأُزيلت. لم يتغير شيء.';

  @override
  String relocateErrorGeneric(String details) {
    return 'تعذّر نقل الخزنة. $details';
  }

  @override
  String get deleteAppStorageVaultTitle => 'حذف هذه الخزنة؟';

  @override
  String deleteAppStorageVaultBody(String name) {
    return '\"$name\" مخزّنة داخل التطبيق، لذا فإزالتها تحذفها نهائيًا. لا توجد نسخة أخرى ما لم تكن قد أنشأت نسخة احتياطية.';
  }

  @override
  String get deleteAppStorageVaultMoveOut => 'نقلها إلى الخارج بدلاً من ذلك';

  @override
  String get deleteAppStorageVaultFailed => 'تعذّر حذف الخزنة.';

  @override
  String get dateModeToModified => 'تاريخ التعديل من تاريخ الالتقاط';

  @override
  String get dateToModifiedNote =>
      'يضبط تاريخ تعديل كل ملف على تاريخ التقاطه. تُتخطى الملفات التي لا تملك تاريخ التقاط. لا تتغير الملفات نفسها.';

  @override
  String get dashboardColumnFree => 'المساحة الحرة';

  @override
  String get dashboardColumnUsage => 'المستخدم';

  @override
  String get newTabBehaviorLabel => 'عند فتح علامة تبويب جديدة';

  @override
  String get newTabBehaviorDuplicate => 'تكرار علامة التبويب الحالية';

  @override
  String get newTabBehaviorDuplicateDesc =>
      'يفتح نسخة من علامة التبويب الحالية في الموضع نفسه.';

  @override
  String get newTabBehaviorPrompt => 'السؤال عن مكان الفتح';

  @override
  String get newTabBehaviorPromptDesc =>
      'يعرض قائمة بالأماكن المتاحة لاختيار أحدها.';

  @override
  String get newTabBehaviorSpecificStorage => 'فتح موضع محدد';

  @override
  String get newTabBehaviorSpecificStorageDesc =>
      'يفتح دائمًا الموقع المختار أدناه. إذا تعذّر فتحه، يُطلب منك الاختيار بدلًا من ذلك.';

  @override
  String get newTabStorageLabel => 'الموضع للعلامات الجديدة';

  @override
  String get newTabStorageUnavailable => 'الموضع غير متاح';

  @override
  String get containerOpenedReadOnlyNoWriteAccess =>
      'تم الفتح للقراءة فقط لأن أندرويد منح صلاحية القراءة فقط لهذا الملف.';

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
      'بعض المحركات مدرجة لكن لا يمكن فتحها. تتطلب قراءة القرص مباشرةً صلاحيات الجذر أو مجموعة \"disk\" على Linux، أو صلاحيات المسؤول على Windows.';

  @override
  String get driveInUseLabel => 'Mounted by the system';

  @override
  String get driveSystemLabel => 'System drive';

  @override
  String fileOpWinPercentComplete(int percent) {
    return '$percent% مكتمل';
  }

  @override
  String fileOpWinFromTo(
    String verb,
    String items,
    String source,
    String destination,
  ) {
    return '$verb $items من $source إلى $destination';
  }

  @override
  String fileOpWinFrom(String verb, String items, String source) {
    return '$verb $items من $source';
  }

  @override
  String fileOpWinTo(String verb, String items, String destination) {
    return '$verb $items إلى $destination';
  }

  @override
  String fileOpWinSpeed(String speed) {
    return 'السرعة: $speed/ث';
  }

  @override
  String fileOpWinTimeRemaining(String time) {
    return 'الوقت المتبقي: $time';
  }

  @override
  String fileOpWinItemsRemaining(int count, String size) {
    return 'العناصر المتبقية: $count ($size)';
  }

  @override
  String fileOpWinItemsRemainingNoSize(int count) {
    return 'العناصر المتبقية: $count';
  }

  @override
  String get drawerArrangeTitle => 'ترتيب القائمة الجانبية';

  @override
  String get drawerArrangeRestore => 'استعادة الترتيب الافتراضي';

  @override
  String get drawerArrangeSettingsSubtitle =>
      'اختر ترتيب الخزائن والمفضلة والتخزين والتصنيفات';

  @override
  String get backgroundRecordingVideoLabel => 'جارٍ تسجيل الفيديو';

  @override
  String get backgroundRecordingAudioLabel => 'جارٍ تسجيل الصوت';

  @override
  String get backgroundRecordingMinimizeTooltip => 'متابعة التسجيل في الخلفية';

  @override
  String get backgroundRecordingReturnLabel => 'العودة إلى المسجّل';

  @override
  String get backgroundRecordingBusyMessage =>
      'هناك تسجيل قيد التنفيذ بالفعل. أوقفه قبل بدء تسجيل جديد.';

  @override
  String get homeTitle => 'Home';

  @override
  String get homeArrangeTitle => 'تخصيص الصفحة الرئيسية';

  @override
  String get homeArrangeSettingsSubtitle =>
      'إظهار وإخفاء وإعادة ترتيب أقسام الصفحة الرئيسية';

  @override
  String get homeArrangeRestore => 'استعادة الإعدادات الافتراضية';

  @override
  String get homeAllSectionsHiddenTitle =>
      'لا يوجد شيء معروض في الصفحة الرئيسية';

  @override
  String get homeAllSectionsHiddenMessage =>
      'جميع الأقسام مخفية. خصّص الصفحة الرئيسية من هنا أو بالضغط مطولًا على «الرئيسية» في القائمة الجانبية.';

  @override
  String get homeBookmarksEmptyMessage => 'لا توجد إشارات مرجعية بعد';

  @override
  String get pdfViewerSecureSandboxFailed =>
      'تعذّر تحميل ملف PDF في بيئة العزل الآمنة. لا يمكن عرض المستند.';

  @override
  String get pdfViewerRendererCrashed =>
      'توقّف عارض PDF بشكل غير متوقع أثناء معالجة هذا المستند. تم إغلاق المستند لحماية خزنتك.';

  @override
  String get quickCaptureSaveTargetTitle => 'أين تريد حفظ هذا؟';

  @override
  String get quickCaptureSaveTargetVaultTitle => 'الخزنة';

  @override
  String get quickCaptureSaveTargetVaultSubtitle => 'افتح قفل خزنة واحفظ فيها.';

  @override
  String get quickCaptureSaveTargetAppStorageTitle => 'مساحة التطبيق';

  @override
  String get quickCaptureSaveTargetAppStorageSubtitle =>
      'لا حاجة لفتح القفل. يبقى مشفّرًا داخل التطبيق إلى أن تنقله إلى خزنة.';

  @override
  String get quickCaptureSaveTargetDeviceTitle => 'مجلد على الجهاز';

  @override
  String quickCaptureSaveTargetDeviceSubtitle(String folder) {
    return 'يُحفظ كملف عادي غير مشفّر في $folder. يمكن للتطبيقات الأخرى ولأي شخص يحمل الهاتف رؤيته.';
  }

  @override
  String get quickCaptureSaveTargetDeviceUnusable =>
      'لم يعد بالإمكان استخدام المجلد المختار. اخترْه مجددًا من إعدادات التقاط سريع.';

  @override
  String get quickCaptureSavedToAppStorageToast =>
      'تم الحفظ في مساحة التطبيق. انقله إلى خزنة عندما يتسع وقتك.';

  @override
  String quickCaptureSavedToDeviceToast(String folder) {
    return 'تم الحفظ في $folder';
  }

  @override
  String get quickCaptureSaveWithoutUnlockSection => 'الحفظ دون فتح القفل';

  @override
  String get quickCaptureInboxToggleTitle => 'عرض مساحة التطبيق';

  @override
  String get quickCaptureInboxToggleSubtitle =>
      'أبقِ اللقطات مشفّرة داخل التطبيق إلى أن يتسع وقتك لنقلها إلى خزنة.';

  @override
  String get quickCaptureDeviceToggleTitle => 'عرض مجلد على الجهاز';

  @override
  String get quickCaptureDeviceToggleSubtitle =>
      'يحفظ ملفات غير مشفّرة يمكن للتطبيقات الأخرى رؤيتها. للقطات التي لا يضيرك تركها دون حماية فقط.';

  @override
  String get quickCaptureDeviceFolderNotChosen => 'لم يتم اختيار مجلد';

  @override
  String get quickCaptureDeviceFolderUnusable =>
      'غير متاح. اختر المجلد مجددًا.';

  @override
  String get quickCaptureInboxEntryTitle => 'اللقطات المنتظرة';

  @override
  String get quickCaptureInboxEntryEmpty => 'لا شيء في الانتظار';

  @override
  String quickCaptureInboxEntryCount(int count) {
    return 'بانتظار النقل إلى خزنة: $count';
  }

  @override
  String get captureInboxIntro =>
      'حُفظت هذه دون فتح قفل خزنة. تبقى مشفّرة داخل التطبيق إلى أن تنقلها إلى خزنة.';

  @override
  String get captureInboxEmpty => 'لا توجد لقطات منتظرة.';

  @override
  String get captureInboxMoveAll => 'نقل الكل إلى خزنة';

  @override
  String get captureInboxMoveOne => 'نقل إلى خزنة';

  @override
  String get captureInboxPhoto => 'صورة';

  @override
  String get captureInboxUnreadableTitle => 'تعذّر فتحها';

  @override
  String get captureInboxUnreadableHint =>
      'مفتاحها لم يعد موجودًا، لذا لا يمكن سوى حذفها.';

  @override
  String get captureInboxDeleteTitle => 'حذف هذه اللقطة؟';

  @override
  String get captureInboxDeleteBody =>
      'ستُمحى نهائيًا. لا يمكن التراجع عن ذلك.';

  @override
  String captureInboxMovedToast(String vault) {
    return 'تم النقل إلى $vault';
  }

  @override
  String get captureInboxMoveFailed =>
      'تعذّر نقل كل اللقطات. ما تبقّى لا يزال هنا.';

  @override
  String get animatedThumbnailsLabel => 'صور مصغّرة متحركة';

  @override
  String get animatedThumbnailsOffOption => 'إيقاف';

  @override
  String get animatedThumbnailsGifsOption => 'GIF';

  @override
  String get animatedThumbnailsGifsAndVideosOption => 'GIF والفيديو';

  @override
  String get quickCaptureDefaultTargetTitle => 'عند الحفظ';

  @override
  String get quickCaptureDefaultTargetAskTitle => 'اسأل في كل مرة';

  @override
  String get quickCaptureDefaultTargetLastTitle => 'مثل المرة السابقة';

  @override
  String get quickCaptureDefaultTargetHint =>
      'اضغط مطولًا على زر ✓ لاختيار مكان مختلف للقطة واحدة فقط.';

  @override
  String get quickCaptureStashToggleTitle =>
      'الحفظ في مساحة التطبيق فور كل لقطة';

  @override
  String get quickCaptureStashToggleSubtitle =>
      'بلا مراجعة وبلا أسئلة: تُحفظ كل صورة أو فيديو منتهٍ في مساحة التطبيق مشفّرةً فورًا، فيمكنك مواصلة التصوير. يتطلب تفعيل مساحة التطبيق.';

  @override
  String get quickCaptureStashSavedToast => 'تم الحفظ في مساحة التطبيق';

  @override
  String get actionVerifyHash => 'التحقق من التجزئة';

  @override
  String get actionAnalyzeDirectory => 'تحليل المجلد';

  @override
  String get fileOpDiskFullKept =>
      'القرص ممتلئ — تم الاحتفاظ بالملفات التي نُسخت بالفعل. أفرغ مساحة، ثم استأنف.';

  @override
  String get fileOpDestinationFailing =>
      'تستمر الوجهة في رفض عمليات الكتابة، لذا توقّف النقل. تم الاحتفاظ بالملفات التي نُسخت بالفعل.';

  @override
  String fileOpUnfinishedName(String name) {
    return '$name — غير مكتمل';
  }

  @override
  String fileOpFilesDoneOfTotal(int done, int total) {
    return 'اكتمل $done من $total من الملفات';
  }

  @override
  String get transferStopLock => 'توقّف مؤقتًا عند قفل الخزنة';

  @override
  String get transferStopProcessEnded => 'انقطع عند إغلاق التطبيق';

  @override
  String get transferResumeButton => 'استئناف';

  @override
  String get transferRetryFailedButton => 'إعادة محاولة الملفات الفاشلة';

  @override
  String transferUnlockToResume(String name) {
    return 'افتح قفل $name للاستئناف';
  }

  @override
  String transferNamesHidden(String name) {
    return 'أسماء الملفات مخفية حتى يتم فتح قفل $name';
  }

  @override
  String transferFilesSummary(int done, int failed, int pending) {
    return '$done مكتمل · $failed فشل · $pending قيد الانتظار';
  }

  @override
  String get transferFileDone => 'مكتمل';

  @override
  String get transferFileFailed => 'فشل';

  @override
  String get transferFilePending => 'قيد الانتظار';

  @override
  String get transferFileRunning => 'جارٍ النسخ';

  @override
  String get transferReasonSourceMissing => 'لم يُعثر على الملف الأصلي';

  @override
  String get transferReasonUnreadableSource => 'تعذّرت قراءة الملف الأصلي';

  @override
  String get transferReasonCopyFailed => 'تعذّر النسخ';

  @override
  String get transferReasonDestinationWrite => 'تعذّرت الكتابة في الوجهة';

  @override
  String get transferReasonDiskFull => 'لا توجد مساحة كافية';

  @override
  String get transferReasonParentFolder => 'تعذّر إنشاء المجلد الخاص به';

  @override
  String get transferReasonUnexpected => 'خطأ غير متوقّع';

  @override
  String get transferReasonMoveFailed => 'تعذّر النقل';

  @override
  String get transferOriginalNotRemoved => 'تم النسخ، ولكن تعذّرت إزالة الأصل';

  @override
  String get transferOriginalsKept =>
      'تُحفظ الملفات الأصلية حتى يتم نسخ كل ملف';

  @override
  String get transferFileIncomplete =>
      'ملف غير مكتمل في الوجهة، يُستبدل عند الاستئناف';

  @override
  String get transferDiscardTitle => 'تجاهل هذا النقل؟';

  @override
  String get transferDiscardBody =>
      'تبقى الملفات التي نُسخت بالفعل في مكانها. ولن يُنسخ أو يُزال أي شيء آخر.';

  @override
  String get transferDiscardIncompleteBody =>
      'تبقى الملفات التي نُسخت بالفعل في مكانها. بعض الملفات في الوجهة غير مكتملة ولن يتم تنظيفها بمجرد تجاهل هذا النقل. ولن يُنسخ أو يُزال أي شيء آخر.';

  @override
  String get transferDiscardConfirm => 'تجاهل';

  @override
  String get transferReasonSourceChanged => 'تم تغيير الأصل';

  @override
  String get transferReasonAccessDenied => 'مطلوب الوصول إلى التخزين';

  @override
  String transferStorageUnavailable(String name) {
    return '$name غير متاح';
  }

  @override
  String get localTransferRecordsTitle =>
      'استئناف النسخ المحلي بعد إعادة التشغيل';

  @override
  String get localTransferRecordsSubtitle =>
      'حفظ سجل مشفّر للنسخ غير المكتملة بين مجلدات الجهاز';

  @override
  String get panicLevel2ShredAppVaultsTitle =>
      'المستوى 2 يمسح أيضًا الخزنات في مساحة تخزين التطبيق';

  @override
  String get panicLevel2ShredAppVaultsSubtitle =>
      'متوقف: تبقى ملفات الخزنات على الجهاز وينساها التطبيق. مفعّل: تُملأ بالأصفار وتُحذف هي أيضًا. المستوى 3 يمسحها دائمًا.';

  @override
  String get mountAppStorageVaultTitle => 'إضافة خزنة من مساحة تخزين التطبيق';

  @override
  String get mountAppStorageVaultSubtitle =>
      'العثور على خزنة في مساحة تخزين التطبيق بواسطة كلمة مرورها';

  @override
  String get appStorageRecoverTitle => 'خزنة في مساحة تخزين التطبيق';

  @override
  String get appStorageRecoverBody =>
      'أدخل كلمة مرور. تُضاف مجددًا إلى قائمتك كل خزنة في مساحة تخزين التطبيق تُفتح بها. إذا لم تُفتح أي خزنة، فلا يحدث شيء ولا يُعرض شيء.';

  @override
  String get appStorageRecoverAction => 'البحث عن خزنة وإضافتها';

  @override
  String get appStorageRecoverSearching => 'جارٍ البحث في مساحة تخزين التطبيق…';

  @override
  String get lockAppOnSessionLockTitle => 'Lock App When the Computer Locks';

  @override
  String get lockAppOnSessionLockSubtitle =>
      'Show the lock screen as soon as you lock your computer or it goes to sleep';

  @override
  String get screenLockOnlyAutoLockOptionSubtitleDesktop =>
      'Locks only when you lock your computer or it goes to sleep — not when the app is backgrounded';

  @override
  String get transferDiscardDeleteTitle => 'تجاهل عملية الحذف هذه؟';

  @override
  String get transferDiscardDeleteBody =>
      'تبقى العناصر المحذوفة محذوفة. لن يُحذف شيء آخر.';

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
  String get transferPickFolderAgain => 'اختر المجلد مرة أخرى';

  @override
  String transferFolderAccessLost(String name) {
    return 'فُقد الوصول إلى $name. اختر المجلد مرة أخرى للمتابعة.';
  }

  @override
  String get transferFolderNotSame => 'هذا ليس المجلد الذي نُسخت إليه الملفات.';

  @override
  String get autoSyncIncludeLabel => 'مزامنة العناصر المطابقة فقط';

  @override
  String get autoSyncIncludeHelper =>
      'اتركه فارغًا لمزامنة كل شيء. نمط واحد في كل سطر: ‎*.pdf يختار هذه الملفات في أي مكان؛ Photos يختار كل ما بداخل المجلدات بهذا الاسم؛ Projects/2024 يختار هذا المسار بدءًا من جذر المزامنة. تظل قائمة التخطي أدناه ذات الأولوية.';

  @override
  String get autoSyncDeleteSourceAfterExportTitle =>
      'حذف ملفات الخزنة بعد التصدير';

  @override
  String get autoSyncDeleteSourceAfterExportSubtitle =>
      'من الخزنة إلى المجلد فقط. يُحذف ملف الخزنة بعد تثبيت نسخة المجلد وتطابق SHA-256 الخاص بها. نسخة المجلد غير مشفرة.';

  @override
  String get autoSyncDeleteAfterExportWarningTitle =>
      'إزالة الملفات من الخزنة؟';

  @override
  String get autoSyncDeleteAfterExportWarningMessage =>
      'عند التفعيل، يُحذف من الخزنة كل ملف تنسخه هذه القاعدة خارجها بعد التحقق من نسخة المجلد عبر SHA-256. تصبح نسخة المجلد عندها النسخة الوحيدة المتبقية، ولا يقوم VaultExplorer بتشفيرها. تابع فقط إذا كنت تريد إزالة نسخ الخزنة.';

  @override
  String get autoSyncDeleteUnavailableWhileMoving =>
      'لا يُستخدم أثناء حذف الملفات المصدرية بعد النسخ.';

  @override
  String get transferImportPickAgain =>
      'اختر الملفات مرة أخرى لاستيراد الباقي.';

  @override
  String get transferReasonInvalidName => 'الاسم غير مسموح به هنا';

  @override
  String get transferArchiveRestart =>
      'يبدأ من جديد من البداية. قد يتبقى أرشيف غير مكتمل.';

  @override
  String get transferExtractRestart =>
      'يبدأ من جديد من البداية. قد تكون بعض الملفات مستخرجة بالفعل.';

  @override
  String get transferArchiveRemovePartial => 'إزالة الأرشيف غير المكتمل';

  @override
  String get transferArchiveRemoveConfirm =>
      'حذف هذا الأرشيف؟ كان قيد الكتابة عند توقف التطبيق وقد يكون غير مكتمل.';

  @override
  String get dropImportCannotDropHere => 'لا يمكن إفلات الملفات هنا.';

  @override
  String get sectionMessages => 'الرسائل';

  @override
  String get toastModeLabel => 'الرسائل المنبثقة';

  @override
  String get toastModeAll => 'الكل';

  @override
  String get toastModeAllDesc => 'التأكيدات والتحذيرات والأخطاء';

  @override
  String get toastModeProblems => 'المشكلات فقط';

  @override
  String get toastModeProblemsDesc => 'التحذيرات والأخطاء';

  @override
  String get toastModeOffDesc => 'لا شيء، حتى الأخطاء';

  @override
  String get mountLocationTitle => 'موقع التركيب';

  @override
  String get mountLocationAutomatic => 'تلقائي';

  @override
  String get mountLocationAutomaticWindows =>
      'حرف محرك أقراص متاح، بدءًا من Z: تنازليًا';

  @override
  String get mountLocationAutomaticLinux => 'مجلد داخل دليل بيانات التطبيق';

  @override
  String get mountLocationDriveLetter => 'حرف محرك الأقراص';

  @override
  String get mountLocationDriveLetterHint =>
      'تحصل الخزنة الأولى على هذا الحرف، وتأخذ التالية الأحرف المتاحة بعده';

  @override
  String get mountLocationFolder => 'مجلد';

  @override
  String get mountLocationFolderHint =>
      'تُركَّب كل خزنة كمجلد فرعي خاص بها داخل المجلد الذي تختاره';

  @override
  String get mountFolderTitle => 'مجلد التركيب';

  @override
  String get desktopExposeVaultWindowsTitle => 'إظهار كمحرك أقراص أو مجلد';

  @override
  String get desktopExposeVaultLinuxTitle => 'إظهار كمجلد';

  @override
  String get desktopExposeVaultSubtitle =>
      'إتاحة الملفات المفكوكة التشفير في مدير ملفات النظام أثناء الفتح';

  @override
  String get desktopDefaultExposeTitle => 'إظهار الخزائن تلقائيًا عند الفتح';

  @override
  String get desktopDefaultExposeWindowsSubtitle =>
      'تركيب الخزائن تلقائيًا كمحرك أقراص أو مجلد ما لم يُخصّص لكل خزنة';

  @override
  String get desktopDefaultExposeLinuxSubtitle =>
      'تركيب الخزائن تلقائيًا كمجلدات ما لم يُخصّص لكل خزنة';

  @override
  String get mountLocationUseGlobalDefault => 'استخدام الإعداد العام';

  @override
  String mountLocationInheritSummary(String effective) {
    return 'يتبع الإعدادات ($effective)';
  }

  @override
  String get mountLocationEffectiveAutoWindows => 'تلقائي (من Z: تنازليًا)';

  @override
  String get mountLocationEffectiveAutoLinux => 'مجلد التطبيق الافتراضي';

  @override
  String get mountLocationChooseFolder => 'اختر مجلدًا…';

  @override
  String get desktopMountActiveAtLabel => 'مُركَّب في';

  @override
  String desktopMountUnavailableBanner(String reason) {
    return 'التركيب في النظام غير متاح: $reason';
  }

  @override
  String get desktopExposeFolderMenu => 'إظهار في مدير الملفات';

  @override
  String get desktopExposedFolderSettingsMenu => 'إعدادات التركيب في النظام';

  @override
  String get mirrorCacheSettingsTitle => 'ذاكرة التخزين المؤقت';

  @override
  String get mirrorCacheSettingsSubtitle => 'نسخ مؤقتة من الملفات الخارجية';

  @override
  String get mirrorCacheExplain =>
      'تُنسخ الملفات من المجلدات السحابية والخارجية الأخرى هنا مؤقتًا أثناء استخدامها. تُقرأ بطاقات SD ومحركات USB مباشرةً.';

  @override
  String get mirrorCacheInUseTitle => 'قيد الاستخدام';

  @override
  String mirrorCacheInUseValue(String used, String limit) {
    return '$used من $limit';
  }

  @override
  String get mirrorCacheClearTitle => 'مسح ذاكرة التخزين المؤقت';

  @override
  String get mirrorCacheClearSubtitle => 'تُجلب الملفات مجددًا عند الحاجة';

  @override
  String mirrorCacheClearedMessage(String size) {
    return 'تم تحرير $size';
  }

  @override
  String get mirrorCacheClearFailedMessage => 'تعذّر مسح ذاكرة التخزين المؤقت';

  @override
  String get mirrorCacheLimitSection => 'حد الحجم';

  @override
  String get mirrorCacheLimitAuto => 'تلقائي';

  @override
  String get mirrorCacheLimitAutoSubtitle => 'يتكيّف مع المساحة الحرة';

  @override
  String get mirrorCacheLoadFailed => 'معلومات الذاكرة المؤقتة غير متاحة';

  @override
  String get trayMenuNewWindow => 'نافذة جديدة';

  @override
  String get sectionMusicPlayer => 'مشغّل الموسيقى';

  @override
  String get useWaveformTimelineTitle => 'الشريط الزمني الموجي';

  @override
  String get useAmbientBackgroundTitle => 'الخلفية المحيطة';

  @override
  String get useAmbientBackgroundSubtitle =>
      'تلوين خلفية مشغّلات الموسيقى بألوان مستخرجة من غلاف الألبوم.';

  @override
  String get exposureLockConflictTitle =>
      'يُقفل قبل أن تتمكن التطبيقات الأخرى من استخدامه';

  @override
  String get exposureLockConflictMessage =>
      'الخزنة المضبوطة على «فورًا» تُقفل لحظة مغادرتك هذا التطبيق، ولا تستطيع التطبيقات الأخرى الوصول إلى خزنة مكشوفة إلا أثناء بقاء هذا التطبيق في الخلفية. يُبقي «قفل الشاشة فقط» الخزنة متاحة حتى تنطفئ الشاشة.';

  @override
  String get exposureLockConflictUseScreenLockOnly =>
      'استخدام «قفل الشاشة فقط»';

  @override
  String get exposureLockConflictKeepImmediately => 'الإبقاء على «فورًا»';

  @override
  String get exposureLockConflictHint =>
      'عند ضبطها على «فورًا»، تُقفل هذه الخزنة بمجرد مغادرتك التطبيق، لذا لا تستطيع التطبيقات الأخرى استخدامها. يُبقيها «قفل الشاشة فقط» متاحة حتى تنطفئ الشاشة.';

  @override
  String get immediateAutoLockOptionSubtitleDesktop =>
      'يُقفل عند قفل الكمبيوتر أو دخوله وضع السكون، وعند العودة إلى التطبيق بعد مغادرته';

  @override
  String get exposureLockConflictHintInherited =>
      'تتبع هذه الخزنة قفل «فورًا» العام للتطبيق، لذا تُقفل بمجرد مغادرتك التطبيق ولا تستطيع التطبيقات الأخرى استخدامها. يُبقيها «قفل الشاشة فقط» متاحة حتى تنطفئ الشاشة.';

  @override
  String get sectionReset => 'إعادة الضبط';

  @override
  String get eraseAppDataTitle => 'مسح كل بيانات التطبيق';

  @override
  String get eraseAppDataSubtitle =>
      'يحذف الإعدادات وكلمات المرور المحفوظة وقائمة الخزائن من هذا الحاسوب. تبقى ملفات الخزائن.';

  @override
  String get eraseAppDataConfirmBody =>
      'سيتم حذف الإعدادات وقفل التطبيق وكلمات المرور المحفوظة وقائمة الخزائن لحساب المستخدم هذا. لا تُحذف ملفات الخزائن. أغلق أولاً أي نسخة أخرى قيد التشغيل من VaultExplorer. يُغلق التطبيق عند الانتهاء. لا يمكن التراجع عن ذلك.';

  @override
  String get eraseAppDataConfirmAction => 'مسح وإغلاق';

  @override
  String get eraseAppDataLockFirst => 'اقفل كل الخزائن قبل مسح بيانات التطبيق.';

  @override
  String eraseAppDataFailed(String items) {
    return 'تعذّر مسح بعض البيانات. أغلق VaultExplorer وأزلها يدوياً:\n$items';
  }

  @override
  String get defaultFolderSetTitle => 'تعيين كمجلد وجهة افتراضي';

  @override
  String get defaultFolderSetSubtitle =>
      'سيتم تحديد هذا المجلد تلقائيًا في المرة القادمة. ما زال بإمكانك اختيار مجلد آخر لعملية واحدة.';

  @override
  String get defaultFolderBadge => 'افتراضي';

  @override
  String get chooseDifferentFolderButton => 'اختيار مجلد آخر';

  @override
  String useDefaultFolderButton(String folder) {
    return 'استخدام المجلد الافتراضي: $folder';
  }

  @override
  String get clearDefaultFolderButton => 'مسح الافتراضي';

  @override
  String get defaultFolderUnavailableMessage =>
      'لم يعد المجلد الافتراضي متاحًا. اختر مجلدًا مرة أخرى.';

  @override
  String get defaultFolderSheetTitle => 'مجلد الوجهة';

  @override
  String defaultFolderSheetUseButton(String folder) {
    return 'حفظ في $folder';
  }

  @override
  String get qrImportDialogTitle => 'استيراد رمز QR';

  @override
  String get qrImportDialogHint =>
      'اختر صورة لرمز QR، أو الصق لقطة شاشة بالضغط على Ctrl+V.';

  @override
  String get qrImportChoosePicture => 'اختيار صورة…';

  @override
  String get qrImportPasteFromClipboard => 'لصق من الحافظة';

  @override
  String get qrImportReading => 'جارٍ قراءة الصورة…';

  @override
  String get qrImportNoCodeFound =>
      'لم يُعثر على رمز QR في هذه الصورة. جرّب صورة أوضح أو أكبر.';

  @override
  String get qrImportUnsupportedPicture =>
      'لا يمكن قراءة هذا النوع من الصور. استخدم PNG أو JPEG أو WebP.';

  @override
  String get qrImportClipboardEmpty => 'الحافظة لا تحتوي على صورة.';

  @override
  String get qrImportFailed => 'تعذّرت قراءة هذه الصورة.';

  @override
  String get qrImportPictureTypes => 'الصور';

  @override
  String get authenticatorImportQrSubtitleDesktop =>
      'من صورة أو من الحافظة: رمز واحد أو رمز QR لنقل Google Authenticator';

  @override
  String get maskHideAfterTitle => 'إخفاء الخزنة بعد المغادرة';

  @override
  String get maskHideAfterConfirmTitle => 'إبقاء الخزنة مفتوحة بعد المغادرة؟';

  @override
  String get maskHideAfterConfirmMessage =>
      'يمكن لأي شخص يستخدم هاتفك المفتوح فتح الخزنة خلال هذه المدة. إيقاف تشغيل الشاشة أو الضغط مطولًا على العنوان يخفيها.';

  @override
  String get maskHideAfterConfirmButton => 'إبقاؤها مفتوحة';

  @override
  String get maskHideAfterLockConflictTitle => 'تُقفل الخزائن عند مغادرتك';

  @override
  String maskHideAfterLockConflictMessage(String time) {
    return 'تُغلق علامات تبويبها لحظة مغادرتك التطبيق، فلا يبقى معروضًا سوى التخزين المحلي. هل تريد قفل الخزائن بعد $time بدلًا من ذلك؟';
  }

  @override
  String maskHideAfterLockConflictUse(String time) {
    return 'القفل بعد $time';
  }

  @override
  String get credentialsSectionHeader => 'الملء التلقائي ومفاتيح المرور';

  @override
  String get credentialsAutofillTitle => 'الملء التلقائي';

  @override
  String get credentialsPasskeysTitle => 'مفاتيح المرور';

  @override
  String get credentialsPasskeysSubtitle => 'تُضبط في إعدادات Android';

  @override
  String get credentialsKeyboardTitle => 'لوحة مفاتيح خاصة';

  @override
  String get credentialsStatusOn => 'مفعّل';

  @override
  String get credentialsStatusOff => 'متوقف';

  @override
  String get credentialsVerifyTitle => 'التحقق قبل الملء';

  @override
  String get credentialsKeyboardLettersTitle => 'أحرف في لوحة المفاتيح الخاصة';

  @override
  String get credentialsKeyboardLettersSubtitle =>
      'يضيف مفتاح ABC للكتابة اليدوية';

  @override
  String get credentialsOpenFailed => 'تعذّر فتح الإعدادات';

  @override
  String get fieldPasskey => 'مفتاح مرور';

  @override
  String get credentialsAutoLockHint =>
      'القفل التلقائي «فورًا» يغلق الخزائن قبل الملء.';

  @override
  String get authenticatorTabCodes => 'الرموز';

  @override
  String get authenticatorTabItems => 'كل العناصر';

  @override
  String get itemsFilterAll => 'الكل';

  @override
  String get itemsAllVaults => 'كل الخزائن';

  @override
  String get itemsSortRecentlyModified => 'المعدلة مؤخرًا';

  @override
  String get itemsEmptyStateTitle => 'لا توجد عناصر بعد';

  @override
  String get itemsEmptyStateMessage =>
      'تظهر هنا بيانات تسجيل الدخول والملاحظات والبطاقات والعناصر الآمنة الأخرى من خزائنك المفتوحة.';

  @override
  String get secureItemsTitle => 'العناصر الآمنة';

  @override
  String get customFieldsSectionLabel => 'الحقول المخصصة';

  @override
  String get addCustomField => 'إضافة حقل مخصص';

  @override
  String get customFieldNameLabel => 'اسم الحقل';

  @override
  String get customFieldValueLabel => 'القيمة';

  @override
  String get customFieldHideValue => 'إخفاء القيمة';

  @override
  String get customFieldNameRequired => 'أعطِ كل حقل مخصص اسمًا.';

  @override
  String customFieldNameInUse(String name) {
    return 'يوجد بالفعل حقل باسم \"$name\".';
  }

  @override
  String get qrResultAuthenticatorCode => 'رمز المصادقة';

  @override
  String get qrResultAuthenticatorExport => 'تصدير المصادقة';

  @override
  String get qrResultAgeFile => 'ملف age';

  @override
  String get qrResultLink => 'رابط';

  @override
  String get qrResultSms => 'رسالة نصية';

  @override
  String get qrResultWifi => 'شبكة Wi-Fi';

  @override
  String get qrResultContact => 'بطاقة جهة اتصال';

  @override
  String get qrResultText => 'نص';

  @override
  String get qrActionCopyPassword => 'نسخ كلمة المرور';

  @override
  String get qrActionSaveFile => 'حفظ كملف';

  @override
  String get qrNeedsVault => 'افتح قفل خزنة أولًا';

  @override
  String get qrOpenFailed => 'لا يمكن لأي تطبيق فتحه';

  @override
  String get qrSaveFailed => 'تعذّر الحفظ';

  @override
  String qrImportAccountsTitle(int count) {
    return 'الحسابات: $count';
  }

  @override
  String qrImportAccountsMessage(String vault) {
    return 'الاستيراد إلى «$vault»؟';
  }

  @override
  String qrFileSaved(String name) {
    return 'تم حفظ $name';
  }

  @override
  String get decryptPromptTitle => 'ملف مشفَّر';

  @override
  String get decryptPromptViewOnly => 'عرض فقط';

  @override
  String get decryptPromptViewOnlyHint =>
      'يُفك التشفير في الذاكرة. لا يُنشأ أي ملف.';

  @override
  String get decryptPromptDecryptHere => 'فك التشفير هنا';

  @override
  String get decryptPromptDeleteEncrypted => 'حذف الملف المشفَّر بعد ذلك';

  @override
  String get decryptPromptTooLarge =>
      'الملف أكبر من أن يُعرض دون حفظه. استخدم «فك التشفير هنا».';

  @override
  String get decryptPromptFailed => 'تعذّر فك تشفير الملف';

  @override
  String get decryptPromptDone => 'تم فك تشفير الملف';

  @override
  String get otpQrWarning => 'أي شخص يمسحه يمكنه توليد رموزك.';

  @override
  String get otpQrShow => 'إظهار';

  @override
  String get otpQrFailed => 'تعذّر إنشاء رمز QR';

  @override
  String get additionalWebsiteLabel => 'موقع إضافي';

  @override
  String get addWebsiteButton => 'إضافة موقع';

  @override
  String get passkeysSectionLabel => 'مفاتيح المرور';

  @override
  String get passkeyRemovalHint =>
      'تُحذف مفاتيح المرور المُزالة عند الحفظ. لا يمكن التراجع عن ذلك.';

  @override
  String get attachmentsSectionLabel => 'المرفقات';

  @override
  String get attachFileButton => 'إرفاق ملف';

  @override
  String attachmentsTooLarge(int limit) {
    return 'يمكن أن يحتوي العنصر على ملفات بحجم يصل إلى $limit ميغابايت.';
  }

  @override
  String attachmentReadFailed(String name) {
    return 'تعذّرت قراءة $name.';
  }

  @override
  String get attachmentSaveCopy => 'حفظ نسخة';

  @override
  String attachmentSaved(String name) {
    return 'تم حفظ $name';
  }

  @override
  String get attachmentSaveFailed => 'تعذّر حفظ الملف.';

  @override
  String get attachmentCopyTitle => 'هل تريد حفظ نسخة غير مشفّرة؟';

  @override
  String attachmentCopyMessage(String name) {
    return 'سيُحفظ $name خارج الخزنة دون تشفير. وسيُستبدل أي ملف بالاسم نفسه في ذلك المجلد.';
  }

  @override
  String passwordInterchangeAttachmentsOmitted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'لم تُضمَّن الملفات المرفقة ($count): ملفات KeePass ‏(.kdbx) وحدها تتسع للمرفقات.',
      one:
          'لم يُضمَّن ملف مرفق واحد: ملفات KeePass ‏(.kdbx) وحدها تتسع للمرفقات.',
    );
    return '$_temp0';
  }

  @override
  String passwordInterchangePasskeysUnusable(int count) {
    return 'مفاتيح المرور التي لا يستطيع ذلك التطبيق تسجيل الدخول بها (نوع مفتاح غير مدعوم): $count. احتفظ بها في خزنتك أيضًا.';
  }

  @override
  String get passwordInterchangeExportPasswordOptional =>
      'اختياري. اتركه فارغًا للتصدير دون تشفير.';

  @override
  String passwordInterchangeCodesLeftOut(int count) {
    return 'رموز لا يقبلها هذا التطبيق ولم تُضمَّن: $count.';
  }

  @override
  String get passwordInterchangeShowQrCodes => 'عرض رموز QR';

  @override
  String get passwordInterchangeQrInstructions =>
      'في Google Authenticator، اختر «نقل الحسابات» ثم «استيراد الحسابات»، وامسح كل رمز.';

  @override
  String get passwordInterchangeQrFailed => 'تعذّر رسم رمز QR هذا.';

  @override
  String get textEditorEditSource => 'تعديل المصدر';

  @override
  String get keyboardShortcutsTitle => 'اختصارات لوحة المفاتيح';

  @override
  String get keyboardShortcutsSubtitle =>
      'عرض اختصارات لوحة المفاتيح وإعادة تعيينها';

  @override
  String get keyboardShortcutsSearchHint => 'ابحث في الاختصارات أو المفاتيح';

  @override
  String get keyboardShortcutsFilterAll => 'الكل';

  @override
  String get keyboardShortcutsResetAll => 'إعادة تعيين الكل';

  @override
  String get keyboardShortcutsResetAllTitle => 'إعادة تعيين جميع الاختصارات؟';

  @override
  String get keyboardShortcutsResetAllMessage =>
      'سيؤدي هذا إلى استعادة جميع اختصارات لوحة المفاتيح إلى تعييناتها الافتراضية.';

  @override
  String get keyboardShortcutsResetOneTooltip => 'إعادة التعيين إلى الافتراضي';

  @override
  String get keyboardShortcutsModifiedLabel => 'مُعدّل';

  @override
  String get keyboardShortcutsUnboundLabel => 'غير مُعيّن';

  @override
  String get keyboardShortcutsFixedLabel => 'ثابت';

  @override
  String get keyboardShortcutsNoResults => 'لا توجد اختصارات مطابقة';

  @override
  String keyboardShortcutsConflictBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'تم اكتشاف $count تعارض في اختصارات لوحة المفاتيح. أعد تعيين المفاتيح المميزة أو امسحها.',
      many:
          'تم اكتشاف $count تعارضًا في اختصارات لوحة المفاتيح. أعد تعيين المفاتيح المميزة أو امسحها.',
      few:
          'تم اكتشاف $count تعارضات في اختصارات لوحة المفاتيح. أعد تعيين المفاتيح المميزة أو امسحها.',
      two:
          'تم اكتشاف تعارضين في اختصارات لوحة المفاتيح. أعد تعيين المفاتيح المميزة أو امسحها.',
      one:
          'تم اكتشاف تعارض واحد في اختصارات لوحة المفاتيح. أعد تعيين المفتاح المميز أو امسحه.',
      zero: 'لا توجد تعارضات في اختصارات لوحة المفاتيح.',
    );
    return '$_temp0';
  }

  @override
  String keyboardShortcutsConflictTooltip(String other) {
    return 'يتعارض مع $other';
  }

  @override
  String get keyboardShortcutsRebindPrompt => 'اضغط على مجموعة مفاتيح';

  @override
  String get keyboardShortcutsRebindHint =>
      'اضغط على Esc للإلغاء، أو استخدم أحد الأزرار أدناه للمسح أو إعادة التعيين.';

  @override
  String keyboardShortcutsCurrentLabel(String keys) {
    return 'الحالي: $keys';
  }

  @override
  String keyboardShortcutsDefaultLabel(String keys) {
    return 'الافتراضي: $keys';
  }

  @override
  String get keyboardShortcutsClearButton => 'مسح';

  @override
  String get keyboardShortcutsUseEscapeButton => 'استخدام Esc';

  @override
  String get keyboardShortcutsReplaceButton => 'استبدال';

  @override
  String keyboardShortcutsAlreadyUsedMessage(
    String keys,
    String action,
    String group,
  ) {
    return '$keys مستخدم بالفعل من قِبل \"$action\" ($group). سيؤدي الاستبدال إلى إلغاء تعيينه هناك.';
  }

  @override
  String keyboardShortcutsAlreadyUsedMultipleMessage(
    String keys,
    String others,
  ) {
    return '$keys مستخدم بالفعل من قِبل $others. سيؤدي الاستبدال إلى إلغاء تعيينه هناك.';
  }

  @override
  String get keyboardShortcutsGroupApp => 'التطبيق وعلامات التبويب';

  @override
  String get keyboardShortcutsGroupFileBrowser => 'مدير الملفات';

  @override
  String get keyboardShortcutsGroupMediaViewer => 'عارض الوسائط';

  @override
  String get keyboardShortcutsGroupTextEditor => 'محرر النصوص';

  @override
  String get keyboardShortcutsGroupPdfViewer => 'عارض PDF';

  @override
  String get keyboardShortcutsGroupComicReader => 'قارئ القصص المصورة والكتب';

  @override
  String get keyboardShortcutsGroupImageEditor => 'محرر الصور';

  @override
  String get keyboardShortcutsGroupAuthenticator => 'المصادق';

  @override
  String get shortcutAppOpenSettings => 'فتح الإعدادات';

  @override
  String get shortcutAppShowShortcuts => 'إظهار اختصارات لوحة المفاتيح';

  @override
  String get shortcutAppNewWindow => 'نافذة جديدة';

  @override
  String get shortcutTabNew => 'علامة تبويب جديدة';

  @override
  String get shortcutTabClose => 'إغلاق علامة التبويب';

  @override
  String get shortcutTabNext => 'علامة التبويب التالية';

  @override
  String get shortcutTabPrevious => 'علامة التبويب السابقة';

  @override
  String get shortcutTabJump => 'الانتقال إلى علامة التبويب 1–8 / الأخيرة';

  @override
  String get shortcutBrowserBack => 'رجوع';

  @override
  String get shortcutBrowserForward => 'إلى الأمام';

  @override
  String get shortcutBrowserUp => 'الصعود مجلدًا واحدًا';

  @override
  String get shortcutBrowserEditPath => 'تعديل المسار';

  @override
  String get shortcutBrowserSearch => 'البحث في المجلد';

  @override
  String get shortcutBrowserRefresh => 'تحديث';

  @override
  String get shortcutBrowserNewFolder => 'مجلد جديد';

  @override
  String get shortcutBrowserSelectAll => 'تحديد الكل';

  @override
  String get shortcutBrowserCopy => 'نسخ';

  @override
  String get shortcutBrowserCut => 'قص';

  @override
  String get shortcutBrowserPaste => 'لصق';

  @override
  String get shortcutBrowserRename => 'إعادة التسمية';

  @override
  String get shortcutBrowserDelete => 'حذف';

  @override
  String get shortcutBrowserOpen => 'فتح العنصر المحدد';

  @override
  String get shortcutBrowserClearSelection => 'إلغاء التحديد';

  @override
  String get shortcutBrowserJumpFirst => 'الانتقال إلى العنصر الأول';

  @override
  String get shortcutBrowserJumpLast => 'الانتقال إلى العنصر الأخير';

  @override
  String get shortcutBrowserArrows =>
      'نقل التحديد (اضغط مطولاً على Shift للتوسيع)';

  @override
  String get shortcutBrowserTypeAhead => 'الانتقال إلى العنصر بالاسم';

  @override
  String get shortcutBrowserTypeAheadKey => 'كتابة أحرف';

  @override
  String get shortcutMediaPlayPause => 'تشغيل / إيقاف مؤقت';

  @override
  String get shortcutMediaSeekBack => 'ترجيع 5 ثوانٍ / الصورة السابقة';

  @override
  String get shortcutMediaSeekForward => 'تقديم 5 ثوانٍ / الصورة التالية';

  @override
  String get shortcutMediaSeekHint =>
      'اضغط مطولاً على Shift للانتقال 30 ثانية في الفيديو';

  @override
  String get shortcutMediaSeekBack10 => 'ترجيع 10 ثوانٍ';

  @override
  String get shortcutMediaSeekForward10 => 'تقديم 10 ثوانٍ';

  @override
  String get shortcutMediaVolumeUp => 'رفع الصوت';

  @override
  String get shortcutMediaVolumeDown => 'خفض الصوت';

  @override
  String get shortcutMediaMute => 'كتم / إلغاء كتم الصوت';

  @override
  String get shortcutMediaSpeedDown => 'إبطاء التشغيل';

  @override
  String get shortcutMediaSpeedUp => 'تسريع التشغيل';

  @override
  String get shortcutMediaJumpStart => 'الانتقال إلى البداية';

  @override
  String get shortcutMediaJumpEnd => 'الانتقال إلى النهاية';

  @override
  String get shortcutMediaSubtitles => 'تبديل الترجمة';

  @override
  String get shortcutMediaAbLoop => 'تكرار A-B';

  @override
  String get shortcutMediaNext => 'الملف التالي';

  @override
  String get shortcutMediaPrevious => 'الملف السابق';

  @override
  String get shortcutMediaCopyImage => 'نسخ الصورة إلى الحافظة';

  @override
  String get shortcutMediaRotate => 'تدوير 90°';

  @override
  String get shortcutMediaFileInfo => 'معلومات الملف';

  @override
  String get shortcutMediaBookmark => 'إشارة مرجعية';

  @override
  String get shortcutMediaThumbnails => 'شريط الصور المصغرة';

  @override
  String get shortcutMediaOpenWith => 'فتح باستخدام تطبيق';

  @override
  String get shortcutMediaRename => 'إعادة التسمية';

  @override
  String get shortcutMediaDelete => 'حذف';

  @override
  String get shortcutMediaToggleUi => 'إظهار / إخفاء عناصر التحكم';

  @override
  String get shortcutMediaFullscreen => 'تبديل ملء الشاشة';

  @override
  String get shortcutMediaClose => 'إغلاق الشريط / العارض';

  @override
  String get shortcutMediaJumpPercent => 'الانتقال إلى 0%–90% من الفيديو';

  @override
  String get shortcutEditorSave => 'حفظ';

  @override
  String get shortcutEditorFind => 'بحث';

  @override
  String get shortcutEditorFindNext => 'البحث عن التالي (نص منسق)';

  @override
  String get shortcutEditorFindPrevious => 'البحث عن السابق (نص منسق)';

  @override
  String get shortcutEditorGoToLine => 'الانتقال إلى سطر';

  @override
  String get shortcutEditorUndo => 'تراجع';

  @override
  String get shortcutEditorRedo => 'إعادة';

  @override
  String get shortcutEditorSelectAll => 'تحديد الكل';

  @override
  String get shortcutEditorToggleComment => 'تبديل التعليق';

  @override
  String get shortcutEditorWordWrap => 'تبديل التفاف النص';

  @override
  String get shortcutEditorMoveLineUp => 'تحريك السطر لأعلى';

  @override
  String get shortcutEditorMoveLineDown => 'تحريك السطر لأسفل';

  @override
  String get shortcutEditorIndent => 'زيادة المسافة البادئة';

  @override
  String get shortcutEditorOutdent => 'تقليل المسافة البادئة';

  @override
  String get shortcutEditorCloseTab => 'إغلاق علامة التبويب';

  @override
  String get shortcutEditorNextTab => 'علامة التبويب التالية';

  @override
  String get shortcutEditorPreviousTab => 'علامة التبويب السابقة';

  @override
  String get shortcutPdfFind => 'بحث';

  @override
  String get shortcutPdfFindNext => 'البحث عن التالي';

  @override
  String get shortcutPdfFindPrevious => 'البحث عن السابق';

  @override
  String get shortcutPdfPrint => 'طباعة';

  @override
  String get shortcutPdfZoomIn => 'تكبير';

  @override
  String get shortcutPdfZoomOut => 'تصغير';

  @override
  String get shortcutPdfFitZoom => 'ملاءمة للنافذة';

  @override
  String get shortcutPdfCopy => 'نسخ التحديد';

  @override
  String get shortcutPdfSelectAll => 'تحديد الكل';

  @override
  String get shortcutPdfPageNext => 'الشاشة التالية';

  @override
  String get shortcutPdfPagePrevious => 'الشاشة السابقة';

  @override
  String get shortcutPdfFirstPage => 'الصفحة الأولى';

  @override
  String get shortcutPdfLastPage => 'الصفحة الأخيرة';

  @override
  String get shortcutPdfScroll => 'التمرير عموديًا';

  @override
  String get shortcutPdfPanOrTurn => 'تحريك أو قلب الصفحة';

  @override
  String get shortcutPdfClose => 'إغلاق البحث أو العارض';

  @override
  String get shortcutComicNextPage => 'الصفحة التالية';

  @override
  String get shortcutComicPreviousPage => 'الصفحة السابقة';

  @override
  String get shortcutComicScrollDown => 'التمرير لأسفل';

  @override
  String get shortcutComicScrollUp => 'التمرير لأعلى';

  @override
  String get shortcutComicFirstPage => 'الصفحة الأولى';

  @override
  String get shortcutComicLastPage => 'الصفحة الأخيرة';

  @override
  String get shortcutComicTurnDirection => 'قلب الصفحة (حسب اتجاه القراءة)';

  @override
  String get shortcutComicClose => 'إغلاق القارئ';

  @override
  String get shortcutImageEditorUndo => 'تراجع';

  @override
  String get shortcutImageEditorSave => 'حفظ';

  @override
  String get shortcutImageEditorClose => 'إلغاء الأداة أو الإغلاق';

  @override
  String get shortcutAuthSearch => 'التركيز على البحث';

  @override
  String get shortcutAuthRefresh => 'تحديث';

  @override
  String get rootFolderFull =>
      'المجلد الرئيسي ممتلئ رغم وجود مساحة خالية. احذف بعض الملفات منه أو انقلها إلى مجلد فرعي، ثم أعد المحاولة.';

  @override
  String get externalReadCompatTitle => 'وضع التوافق مع التطبيقات الخارجية';

  @override
  String get externalReadCompatSubtitle =>
      'يعالج الشاشة السوداء أو فشل التشغيل في التطبيقات الخارجية على الأجهزة التي يفشل فيها البث. أبطأ عند الفتح: يفك تشفير الملف بالكامل أولاً، ويحتاج إلى مساحة خالية تساوي حجم الملف + 256 ميغابايت، ويكتب نسخة مؤقتة غير مرتبطة في مساحة تخزين التطبيق الخاصة (تُمسح عند قفل الخزنة).';

  @override
  String get externalReadCompatUpdateErrorMessage =>
      'تعذّر تحديث وضع التوافق مع التطبيقات الخارجية';

  @override
  String get externalReadPrepareTitle => 'جارٍ تحضير الملف…';

  @override
  String get externalReadPrepareStarting => 'جارٍ التحضير…';

  @override
  String externalReadPrepareProgress(String done, String total) {
    return '$done من $total';
  }

  @override
  String get externalReadPrepareCancelling => 'جارٍ الإلغاء…';

  @override
  String get externalReadCacheTitle => 'النسخ المؤقتة';

  @override
  String get externalReadCacheSubtitle =>
      'يمسح النسخ المخزنة مؤقتاً حتى مع بقاء الخزائن مفتوحة. التطبيقات الخارجية التي تقرأ إحدى هذه النسخ حالياً ستتوقف وستحتاج إلى إعادة فتحها.';

  @override
  String get externalReadCacheClearButton => 'مسح';

  @override
  String get externalReadCacheLoadFailed => 'تعذّر عرض الاستخدام';

  @override
  String get textEditorDefaultEncodingLabel => 'الترميز الافتراضي';

  @override
  String get textEditorDefaultEncodingDescription =>
      'يُستخدم للملفات بدون علامة BOM وغير الصالحة بترميز UTF-8';

  @override
  String textEditorDefaultEncodingUnsupported(String encoding) {
    return 'الترميز $encoding غير مدعوم على هذه المنصة؛ سيتم استخدام UTF-8';
  }

  @override
  String get textEditorEncodingSearchHint => 'ابحث عن ترميز…';
}
