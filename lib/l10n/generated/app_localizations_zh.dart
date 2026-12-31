// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get usbAttachPromptTitle => '显示 USB 连接提示';

  @override
  String get usbAttachPromptSubtitle =>
      '连接USB驱动器时显示Android提示。关闭后仍可使用“挂载USB驱动器”。';

  @override
  String get usbAttachPromptUpdateErrorMessage => '无法更新 USB 连接设置。';

  @override
  String get cancel => '取消';

  @override
  String get close => '关闭';

  @override
  String get search => '搜索';

  @override
  String get goBack => '返回';

  @override
  String xOfYCounter(int current, int total) {
    return '$current / $total';
  }

  @override
  String get pdfViewerGoToPageTitle => '跳转到页面';

  @override
  String pdfViewerPageNumberHint(int pageCount) {
    return '页码（1-$pageCount）';
  }

  @override
  String get pdfViewerPageLabel => '页面';

  @override
  String get pdfViewerGoButton => '跳转';

  @override
  String get pdfViewerPrintTooltip => '打印文档';

  @override
  String get pdfViewerPrintFailed => '打印失败';

  @override
  String get pdfViewerLoadingDocument => '正在加载文档…';

  @override
  String get pdfViewerCannotOpenTitle => '无法打开PDF';

  @override
  String get pdfViewerEditUnavailable => '此文档不支持编辑';

  @override
  String get paste => '粘贴';

  @override
  String get clear => '清除';

  @override
  String clipboardTooltipInteractive(String verb, int count) {
    return '$verb（$count）— 点击查看详情，长按粘贴';
  }

  @override
  String clipboardTooltipViewOnly(String verb, int count) {
    return '$verb（$count）— 剪贴板详情';
  }

  @override
  String clipboardSourceLabel(String source) {
    return '来源：$source';
  }

  @override
  String get clipboardDefaultSourceName => '保险库';

  @override
  String clipboardHeaderCount(String verb, num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count个项目',
    );
    return '$verb $_temp0';
  }

  @override
  String clipboardMoreItems(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '还有$count个',
    );
    return '$_temp0';
  }

  @override
  String get advancedParametersTitle => '高级参数';

  @override
  String get encryptionAlgorithmLabel => '加密算法';

  @override
  String get hashAlgorithmLabel => '哈希算法';

  @override
  String get clipboardVerbCopying => '正在复制';

  @override
  String clipboardFromSourceSuffix(String source) {
    return '，来自“$source”';
  }

  @override
  String get clipboardOpenContainerToPaste => '打开一个容器以粘贴';

  @override
  String get keyfilesOptionalLabel => '密钥文件（可选）';

  @override
  String get addFile => '添加文件';

  @override
  String get noKeyfilesAttached => '未附加密钥文件';

  @override
  String multiOpLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count个传输任务',
    );
    return '$_temp0';
  }

  @override
  String get thumbnailSizeResolutionLabel => '缩略图大小（分辨率）';

  @override
  String get jpegCompressionQualityLabel => 'JPEG压缩质量';

  @override
  String get done => '完成';

  @override
  String get confirm => '确认';

  @override
  String get couldNotPickKeyfiles => '无法选择密钥文件';

  @override
  String get filesystemLabelEncryptedVault => '这个加密保险库';

  @override
  String get filesystemLabelThisContainer => '这个容器';

  @override
  String get nounFile => '文件';

  @override
  String get nounFolder => '文件夹';

  @override
  String get nounFileCapitalized => '文件';

  @override
  String get nounFolderCapitalized => '文件夹';

  @override
  String get unitBytes => '字节';

  @override
  String get unitCharacters => '个字符';

  @override
  String get validationEmptyName => '名称不能为空。';

  @override
  String validationReservedNavName(String name, String noun) {
    return '“$name”为保留名称，不能用作$noun名称。';
  }

  @override
  String validationIllegalChar(String char, int position, String fsLabel) {
    return '$fsLabel不允许在第$position位使用“$char”。';
  }

  @override
  String validationControlChar(int position, String code, String fsLabel) {
    return '第$position位：$fsLabel不允许使用控制字符（代码 $code）。';
  }

  @override
  String validationReservedDeviceName(String name, String fsLabel) {
    return '“$name”是$fsLabel上的保留设备名（CON、PRN、AUX、NUL、COM0–9、LPT0–9），无论有无扩展名都不能使用。';
  }

  @override
  String validationTrailingSpace(String noun, String fsLabel) {
    return '在$fsLabel上，$noun名称不能以空格结尾';
  }

  @override
  String validationTrailingDot(String noun, String fsLabel) {
    return '在$fsLabel上，$noun名称不能以“.”结尾';
  }

  @override
  String validationNameTooLong(
    int length,
    String unit,
    String fsLabel,
    int maxLength,
    String noun,
  ) {
    return '此名称长度为$length$unit；$fsLabel允许每个$noun名称最多$maxLength$unit。';
  }

  @override
  String validationPathTooLong(int length, String fsLabel, int maxLength) {
    return '完整路径长度为$length个字符；$fsLabel最多允许$maxLength个字符。';
  }

  @override
  String conflictSameType(String noun, String name) {
    return '此处已存在名为“$name”的$noun。';
  }

  @override
  String conflictCrossType(
    String existingNoun,
    String name,
    String candidateNoun,
  ) {
    return '此处已存在名为“$name”的$existingNoun——它不能与$candidateNoun共用同一个名称。';
  }

  @override
  String get readOnlyContainerWarning => '此容器已以只读方式挂载。';

  @override
  String get protectHiddenVolumeToggleTitle => '保护隐藏卷';

  @override
  String get protectHiddenVolumeToggleSubtitle => '防止因写入外部卷而造成的损坏';

  @override
  String deleteItemsTitle(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '删除$count个项目？',
    );
    return '$_temp0';
  }

  @override
  String get deleteFoldersWarning => '这些项目及文件夹的全部内容将被永久删除。';

  @override
  String get deleteFilesWarning => '这些项目将从卷中永久删除。';

  @override
  String get delete => '删除';

  @override
  String get remove => '移除';

  @override
  String get create => '创建';

  @override
  String get rename => '重命名';

  @override
  String renameMultipleTitle(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '重命名$count个项目',
    );
    return '$_temp0';
  }

  @override
  String get newFolderTitle => '新建文件夹';

  @override
  String get newTextFileTitle => '新建文本文件';

  @override
  String get folderNameHint => '文件夹名称';

  @override
  String get filenameHint => '文件名.txt';

  @override
  String get newNameHint => '新名称';

  @override
  String get baseNameHint => '基础名称';

  @override
  String couldntCreateItem(String name) {
    return '无法创建“$name”——请检查容器是否仍处于挂载状态';
  }

  @override
  String couldntCreateItemWriteFailed(String name) {
    return '无法创建“$name”——写入容器失败';
  }

  @override
  String couldntRenameSingle(String name) {
    return '无法重命名“$name”——可能已存在同名项目';
  }

  @override
  String couldntRenameMultiWithReason(num count, String reason) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '无法重命名$count个项目：$reason',
    );
    return '$_temp0';
  }

  @override
  String couldntRenameMultiNoReason(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '无法重命名$count个项目',
    );
    return '$_temp0';
  }

  @override
  String get hiddenVolumeErrorInvalidSize => '请输入大于0的有效隐藏卷大小';

  @override
  String get hiddenVolumeErrorTooLargeVsOuter => '隐藏卷大小必须小于外部卷大小';

  @override
  String get hiddenVolumeErrorTooLargeForContainer => '隐藏卷大小对此容器大小来说过大';

  @override
  String get hiddenVolumeErrorCredentialsRequired => '隐藏卷需要自己的密码或密钥文件。';

  @override
  String get hiddenVolumeErrorCredentialsMustDiffer =>
      '隐藏卷的凭据（密码、PIM、密钥文件）不能与外部卷相同。';

  @override
  String get vaultItemTypePassword => '密码';

  @override
  String get vaultItemTypePaymentCard => '支付卡';

  @override
  String get vaultItemTypeIdentity => '身份证件';

  @override
  String get vaultItemTypeSecureNote => '安全笔记';

  @override
  String get vaultItemTypeBankAccount => '银行账户';

  @override
  String get vaultItemTypeSoftwareLicense => '软件许可证';

  @override
  String get fieldUsernameEmail => '用户名 / 邮箱';

  @override
  String get fieldPassword => '密码';

  @override
  String get fieldWebsiteUrl => '网站URL';

  @override
  String get fieldTotpSecret => 'TOTP密钥（双重验证）';

  @override
  String get fieldNotes => '备注';

  @override
  String get fieldCardholderName => '持卡人姓名';

  @override
  String get fieldCardNumber => '卡号';

  @override
  String get fieldExpiryMMYY => '有效期（MM/YY）';

  @override
  String get fieldCvvCvc => 'CVV / CVC';

  @override
  String get fieldPin => 'PIN';

  @override
  String get fieldIssuingBank => '发卡银行';

  @override
  String get fieldFullName => '全名';

  @override
  String get fieldDateOfBirth => '出生日期';

  @override
  String get fieldNationality => '国籍';

  @override
  String get fieldPassportNumber => '护照号码';

  @override
  String get fieldPassportExpiry => '护照有效期';

  @override
  String get fieldNationalIdSsn => '身份证号 / 社会保障号';

  @override
  String get fieldDriversLicense => '驾照';

  @override
  String get fieldAddress => '地址';

  @override
  String get fieldPhone => '电话';

  @override
  String get fieldEmail => '邮箱';

  @override
  String get fieldNote => '备注';

  @override
  String get fieldBankName => '银行名称';

  @override
  String get fieldAccountHolder => '账户持有人';

  @override
  String get fieldAccountNumber => '账号';

  @override
  String get fieldRoutingSortCode => '银行代码 / 分行代码';

  @override
  String get fieldIban => 'IBAN';

  @override
  String get fieldSwiftBic => 'SWIFT / BIC';

  @override
  String get fieldAccountType => '账户类型';

  @override
  String get fieldProductName => '产品名称';

  @override
  String get fieldLicenseKey => '许可证密钥';

  @override
  String get fieldRegisteredTo => '注册人';

  @override
  String get fieldPurchaseDate => '购买日期';

  @override
  String get fieldExpiryRenewalDate => '到期 / 续订日期';

  @override
  String get fieldDownloadUrl => '下载链接';

  @override
  String get fieldRegistrationEmail => '注册邮箱';

  @override
  String get titleRequired => '标题为必填项';

  @override
  String newTypeTitle(String typeLabel) {
    return '新建$typeLabel';
  }

  @override
  String editItemTitle(String title) {
    return '编辑$title';
  }

  @override
  String get save => '保存';

  @override
  String typeNameHint(String typeLabel) {
    return '$typeLabel名称';
  }

  @override
  String get titleSectionLabel => '标题';

  @override
  String get fieldsSectionLabel => '字段';

  @override
  String get encryptedStorageHint => '所有字段均以加密方式存储在容器内。';

  @override
  String copiedSuffix(String fieldLabel) {
    return '已复制$fieldLabel';
  }

  @override
  String get copy => '复制';

  @override
  String get failedToSaveCheckMounted => '保存失败——请检查容器是否仍处于挂载状态';

  @override
  String get discardChangesTitle => '放弃更改？';

  @override
  String get discardChangesMessage => '未保存的更改将会丢失。';

  @override
  String get discard => '放弃';

  @override
  String get keepEditing => '继续编辑';

  @override
  String get deleteItemTitle => '删除项目？';

  @override
  String deleteItemMessage(String title) {
    return '“$title”将从保险库中永久删除。';
  }

  @override
  String get removeFromBookmarks => '从收藏中移除';

  @override
  String get edit => '编辑';

  @override
  String labelCopiedToClipboard(String label) {
    return '$label已复制到剪贴板';
  }

  @override
  String get noFieldsFilledIn => '尚未填写任何字段。\n点击编辑以添加详细信息。';

  @override
  String get sectionLabelDetails => '详细信息';

  @override
  String get sectionLabelInfo => '信息';

  @override
  String get metaLabelType => '类型';

  @override
  String get metaLabelCreated => '创建时间';

  @override
  String get metaLabelModified => '修改时间';

  @override
  String copyFieldTooltip(String fieldLabel) {
    return '复制$fieldLabel';
  }

  @override
  String get readOnlyCantAddItemsTooltip => '只读——无法添加项目';

  @override
  String get extractArchive => '解压压缩包';

  @override
  String get verbArchive => '压缩';

  @override
  String get verbArchived => '已压缩';

  @override
  String get verbExtracted => '已解压';

  @override
  String get verbArchiving => '正在压缩';

  @override
  String get verbExtracting => '正在解压';

  @override
  String get fileOpExtractingArchive => '正在解压压缩包…';

  @override
  String fileOpExtractingArchiveName(String name) {
    return '正在解压 $name…';
  }

  @override
  String fileOpArchivingBytes(String bytes) {
    return '正在压缩…（$bytes）';
  }

  @override
  String get newItemTooltip => '新建项目';

  @override
  String get camera => '相机';

  @override
  String get importFiles => '导入文件';

  @override
  String get importFolder => '导入文件夹';

  @override
  String get secureItem => '安全项目';

  @override
  String get appNameVaultExplorer => 'Vault Explorer';

  @override
  String get appNameZipExplorer => 'Archive Explorer';

  @override
  String get archiveExplorerPermissionTitle => '需要存储访问权限';

  @override
  String get archiveExplorerGrantAccess => '授予访问权限';

  @override
  String get fileAssocInAppTextEditor => '应用内文本编辑器';

  @override
  String get fileAssocInAppMediaViewer => '应用内媒体查看器';

  @override
  String fileAssocAppPrefix(String name) {
    return '应用：$name';
  }

  @override
  String get fileAssocExternalApp => '外部应用';

  @override
  String get appSettingsTitle => '应用设置';

  @override
  String get sectionSecurityPrivacy => '安全与隐私';

  @override
  String get sectionAppearanceInterface => '外观与界面';

  @override
  String get sectionVaultFileHandling => '保险库与文件处理';

  @override
  String get masterPasswordTitle => '主密码';

  @override
  String get masterPasswordActiveSubtitle => '已启用——点击开关即可移除';

  @override
  String get newPasswordLabel => '新密码';

  @override
  String get masterPasswordFieldLabel => '主密码';

  @override
  String get confirmPasswordLabel => '确认密码';

  @override
  String get setPassword => '设置密码';

  @override
  String get biometricUnlockTitle => '生物识别解锁';

  @override
  String get autoLockContainersTitle => '自动锁定容器';

  @override
  String get autoLockContainersSubtitle => '闲置一段时间后自动锁定已打开的保险库';

  @override
  String get autoLockTimeoutLabel => '自动锁定超时时间';

  @override
  String get immediately => '立即';

  @override
  String nMinutes(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count分钟',
    );
    return '$_temp0';
  }

  @override
  String nHours(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count小时',
    );
    return '$_temp0';
  }

  @override
  String get customDurationOption => '自定义…';

  @override
  String get customDurationDialogTitle => '自定义时长';

  @override
  String get sessionOnlyVaultsTitle => '不保存保险库列表';

  @override
  String get sessionOnlyVaultsSubtitle =>
      '仅在关闭应用前保留您添加或打开的保险库；不会将任何可识别它们的信息写入磁盘';

  @override
  String get closeToTrayTitle => '关闭到托盘';

  @override
  String get closeToTraySubtitle => '关闭窗口时应用会隐藏到系统托盘而不是退出。请通过托盘菜单退出。';

  @override
  String get trayMenuShow => '显示 VaultExplorer';

  @override
  String get trayMenuQuit => '退出';

  @override
  String get blockScreenshotsTitle => '阻止截屏';

  @override
  String get blockScreenshotsSubtitle => '阻止截屏并在最近任务中隐藏预览';

  @override
  String get blockScreenshotsSubtitleDesktop => '阻止截屏和屏幕录制';

  @override
  String get scramblePinPadTitle => '打乱PIN键盘';

  @override
  String get scramblePinPadSubtitle => '输入PIN解锁时随机排列数字';

  @override
  String get hidePatternTraceTitle => '隐藏图案轨迹';

  @override
  String get hidePatternTraceSubtitle => '绘制解锁图案时不显示线条和圆点';

  @override
  String get keepVaultsRunningInBackgroundTitle => '在后台保持保险库运行';

  @override
  String get keepVaultsRunningInBackgroundSubtitle => '密钥会留在内存中，直到锁定。';

  @override
  String get lightModeTitle => '轻量模式（后台释放内存）';

  @override
  String get lightModeSubtitle =>
      '应用在后台停留达到所选时间后，关闭应用界面以释放内存。重新打开需要片刻，未保存的编辑内容将丢失。';

  @override
  String get lightModeDelayLabel => '在此时间后关闭界面';

  @override
  String get lightModeStatusReady => '就绪：应用在后台停留达到所选时间后将关闭界面。';

  @override
  String get lightModeStatusScreenLock =>
      '未生效：有已解锁的保险库会在一段时间无操作后自动锁定，这需要界面。请将其自动关闭设置为“从不”或“仅屏幕锁定”，或将应用全局自动锁定设置为“仅屏幕锁定”或“立即”。';

  @override
  String get lightModeStatusKeepRunning =>
      '未生效：请开启“在后台保持保险库运行”（或将保险库与其他应用共享），以便已解锁的保险库保持可用。';

  @override
  String get lightModeStatusUsb => '未生效：有 USB 保险库处于解锁状态。';

  @override
  String get lightModeStatusBusy => '当前未生效：正在进行文件操作、媒体播放或录制。';

  @override
  String get memoryProfileTitle => '内存使用';

  @override
  String get memoryProfileSubtitle => '较低的设置可释放内存，但会更频繁地重新加载图片。自动会根据设备选择档位。';

  @override
  String get memoryProfileAuto => '自动';

  @override
  String get memoryProfileLow => '低';

  @override
  String get memoryProfileBalanced => '均衡';

  @override
  String get memoryProfileHigh => '高';

  @override
  String get notificationPermissionDeniedMessage => '通知权限被拒绝。保险库仍保持打开，但不会显示通知。';

  @override
  String get discreteModeTitle => '伪装模式';

  @override
  String get discreteModeActiveSubtitle => '已启用——应用当前显示为“Archive Explorer”';

  @override
  String get discreteModeInactiveSubtitle => '在主屏幕上将此应用伪装成zip压缩包浏览器';

  @override
  String get enableDiscreteModeTitle => '启用伪装模式？';

  @override
  String get disableDiscreteModeTitle => '关闭伪装模式？';

  @override
  String get enableDiscreteModeMessage =>
      '应用图标和名称将变为“Archive Explorer”（zip浏览与解压工具）。\n\n要打开保险库，请长按标题2秒。';

  @override
  String get disableDiscreteModeMessage => '图标和名称将恢复为“Vault Explorer”。';

  @override
  String get enable => '启用';

  @override
  String get disable => '禁用';

  @override
  String get discreteModeEnabledSnack => '伪装模式已开启。应用将关闭——请从新图标重新打开。';

  @override
  String get discreteModeDisabledSnack => '伪装模式已关闭。应用将关闭——请从新图标重新打开。';

  @override
  String get failedToChangeDiscreteMode => '更改伪装模式失败';

  @override
  String get cacheDerivedKeysTitle => '默认缓存派生密钥';

  @override
  String get cacheDerivedKeysSubtitle => '将派生密钥材料存储在Keystore中以加快解锁速度';

  @override
  String get appThemeLabel => '应用主题';

  @override
  String get systemDefault => '系统默认';

  @override
  String get lightTheme => '浅色主题';

  @override
  String get darkTheme => '深色主题';

  @override
  String get useMaterialYouTitle => '使用Material You';

  @override
  String get useMaterialYouSubtitle => '使应用颜色与壁纸相匹配（Android 12+）';

  @override
  String get sortContainersByLabel => '容器排序方式';

  @override
  String get autoOpenOnUnlockTitle => '解锁后自动打开';

  @override
  String get autoOpenOnUnlockActiveSubtitle => '解锁保险库后自动打开';

  @override
  String get autoOpenOnUnlockInactiveSubtitle => '仅解锁保险库并停留在仪表盘';

  @override
  String get enableJsHtmlTitle => '在HTML查看器中启用JavaScript';

  @override
  String get jsEnabledSubtitle => '已为本地HTML文件启用JavaScript';

  @override
  String get jsDisabledSubtitle => '已为本地HTML文件禁用JavaScript';

  @override
  String get fastStorageAccessTitle => '快速存储访问';

  @override
  String get fastStorageAccessGrantedSubtitle => '已授予所有文件访问权限（最高速度）';

  @override
  String get fastStorageAccessNotGrantedSubtitle => '在系统设置中授予所有文件访问权限以获得最佳速度';

  @override
  String get showStorageLocationsTitle => '在侧边栏显示存储位置';

  @override
  String get showStorageLocationsSubtitle => '显示本地存储和已添加的位置。本地存储需要所有文件访问权限。';

  @override
  String get localStorageCardTitle => '本地存储';

  @override
  String get enableFastStorageAccessTitle => '启用快速存储访问';

  @override
  String get enableFastStorageAccessMessage =>
      '“所有文件访问权限”可启用直接文件操作，加快文件夹保险库的速度。';

  @override
  String get disableStorageAccessTitle => '关闭存储访问权限';

  @override
  String get disableStorageAccessMessage =>
      'Android要求在系统设置中关闭“所有文件访问权限”。是否打开设置？';

  @override
  String get enableStoragePermissionLegacyTitle => '允许存储访问';

  @override
  String get enableStoragePermissionLegacyMessage =>
      '存储权限可启用直接文件操作，加快文件夹保险库的速度。Android会请求您确认。';

  @override
  String get disableStoragePermissionLegacyMessage =>
      'Android要求在系统设置中关闭存储权限。是否打开设置？';

  @override
  String get openSettings => '打开设置';

  @override
  String get useThisPasswordButton => '使用此密码';

  @override
  String get quickPasswordGeneratorSheetTitle => '密码生成器';

  @override
  String get androidFileProviderTitle => 'Android文件提供程序';

  @override
  String get androidFileProviderSubtitle => '默认将新容器公开给Android文件选择器';

  @override
  String get thumbnailCachingDefaultLabel => '缩略图缓存（默认）';

  @override
  String get thumbnailQualityDefaultLabel => '缩略图质量（默认）';

  @override
  String get fileAssociationsHeader => '文件关联';

  @override
  String get noFileAssociationsYet => '没有已保存的文件关联。';

  @override
  String get defaultActionsHeader => '打开非标准文件时的默认操作：';

  @override
  String get removeAssociationTooltip => '移除关联';

  @override
  String get sectionBackupRestore => '备份';

  @override
  String get exportSettingsTitle => '导出设置';

  @override
  String get exportSettingsSubtitle => '将应用、文件管理器、媒体播放器和文本编辑器设置保存到文件。皮肤可选。';

  @override
  String get importSettingsTitle => '导入设置';

  @override
  String get importSettingsSubtitle => '从文件恢复应用、文件管理器、媒体播放器和文本编辑器的设置';

  @override
  String get importSettingsConfirmTitle => '导入设置？';

  @override
  String get importSettingsConfirmMessage => '将替换应用设置。皮肤和布局不受影响。无法撤销。';

  @override
  String get exportSettingsOnlyTitle => '仅设置';

  @override
  String get exportSettingsOnlySubtitle => '应用、文件管理器、媒体播放器和文本编辑器的设置';

  @override
  String get exportSettingsWithSkinsTitle => '设置和皮肤';

  @override
  String get exportSettingsWithSkinsSubtitle => '同时保存您的自定义应用皮肤';

  @override
  String get importSettingsConfirmFullMessage =>
      '将替换应用、文件管理器、媒体播放器和文本编辑器的设置（含布局）。皮肤不受影响。无法撤销。';

  @override
  String get importSettingsConfirmFullSkinsMessage =>
      '将替换应用、文件管理器、媒体播放器和文本编辑器的设置（含布局），并添加此文件中的皮肤。已有的同名皮肤会被替换。无法撤销。';

  @override
  String get exportSettingsSuccessMessage => '设置已导出';

  @override
  String get importSettingsSuccessMessage => '设置已导入';

  @override
  String get exportSettingsErrorMessage => '无法导出设置';

  @override
  String get importSettingsInvalidFileMessage => '该文件不是有效的设置导出文件';

  @override
  String get sectionDebug => '调试';

  @override
  String get debugLoggingTitle => '调试日志';

  @override
  String get debugLoggingSubtitle => '记录容器操作的详细诊断日志';

  @override
  String get logcatTitle => 'Logcat';

  @override
  String get logcatSubtitle => '查看并保存设备日志';

  @override
  String logcatSavedMessage(String path) {
    return '日志已保存到$path';
  }

  @override
  String get logcatSaveErrorMessage => '保存日志失败';

  @override
  String get logcatCopiedMessage => '日志已复制到剪贴板';

  @override
  String get logcatUnavailableMessage => '此设备不支持Logcat';

  @override
  String get logcatEmptyMessage => '正在等待日志行…';

  @override
  String get logcatClearTooltip => '清除日志';

  @override
  String get logcatSaveTooltip => '保存日志';

  @override
  String get logcatFilterAppOnly => '仅应用';

  @override
  String get logcatFilterAll => '所有日志';

  @override
  String get logcatSearchHint => '搜索日志…';

  @override
  String get logcatClearedMessage => '日志已清除';

  @override
  String get logcatCopyTooltip => '复制日志';

  @override
  String get retryButton => '重试';

  @override
  String get aboutAppTitle => '关于VaultExplorer';

  @override
  String get failedToSaveSettings => '保存设置失败';

  @override
  String get masterPasswordSetSnack => '主密码已设置';

  @override
  String get passwordCannotBeEmpty => '密码不能为空';

  @override
  String get atLeast4CharsRequired => '至少需要4个字符';

  @override
  String get passwordsDoNotMatch => '两次输入的密码不一致';

  @override
  String get failedToHashPassword => '密码哈希处理失败——请重试';

  @override
  String get languageLabel => '语言';

  @override
  String get biometricNotAvailable => '此设备不支持生物识别';

  @override
  String get biometricsChangedFallbackMessage => '设备生物识别信息已更改，生物识别解锁已关闭。请使用密码。';

  @override
  String get unlockVaultExplorerReason => '解锁VaultExplorer';

  @override
  String biometricErrorWithCode(String code) {
    return '生物识别错误：$code';
  }

  @override
  String tooManyFailedAttempts(num seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds秒',
    );
    return '失败次数过多。请在$_temp0后重试。';
  }

  @override
  String get enterMasterPasswordPrompt => '请输入主密码';

  @override
  String incorrectPasswordLockedFor(int seconds, num attempts) {
    String _temp0 = intl.Intl.pluralLogic(
      attempts,
      locale: localeName,
      other: '$attempts次',
    );
    return '密码错误。由于$_temp0失败尝试，已锁定$seconds秒。';
  }

  @override
  String incorrectPasswordAttempts(num attempts) {
    String _temp0 = intl.Intl.pluralLogic(
      attempts,
      locale: localeName,
      other: '失败$attempts次',
    );
    return '密码错误（$_temp0）。';
  }

  @override
  String get brandNameNoSpace => 'VaultExplorer';

  @override
  String get enterPasswordSubtitle => '请输入主密码以继续';

  @override
  String get masterPasswordFieldLabelTitleCase => '主密码';

  @override
  String get unlock => '解锁';

  @override
  String get connectAtLeast4Dots => '至少连接4个点';

  @override
  String get patternsDontMatch => '图案不匹配——请重试';

  @override
  String get drawUnlockPatternTitle => '绘制解锁图案';

  @override
  String get confirmPatternTitle => '确认您的图案';

  @override
  String get drawSamePatternAgain => '再次绘制相同的图案';

  @override
  String get enterAtLeast4Digits => '请输入至少4位数字';

  @override
  String get pinsDontMatch => 'PIN不匹配——请重试';

  @override
  String get createUnlockPinTitle => '创建解锁PIN';

  @override
  String get confirmPinTitle => '确认您的PIN';

  @override
  String get enterSamePinAgain => '再次输入相同的PIN';

  @override
  String get enterUnlockPinTitle => '输入解锁PIN';

  @override
  String get noPinConfiguredMessage => '尚未配置PIN。请手动输入密码。';

  @override
  String pinLockedForSeconds(int seconds) {
    return '失败次数过多。已锁定$seconds秒。';
  }

  @override
  String get initSecureCredsPinMessage => '正在设置安全凭据。请手动解锁一次以允许PIN访问。';

  @override
  String get setPinButton => '设置PIN';

  @override
  String get changePinButton => '更改PIN';

  @override
  String get pinSetupRequiredBeforeSaving => '保存前请先设置PIN。';

  @override
  String get pinSetupRequiredAboveBeforeSaving => '保存前请在上方设置PIN。';

  @override
  String get verifyPinTitle => '验证PIN';

  @override
  String get incorrectPinError => 'PIN不正确';

  @override
  String get moreOptionsTooltip => '更多选项';

  @override
  String get containerAlreadyMounted => '此容器已挂载。';

  @override
  String get noVaultFolderFormatDetected =>
      '此文件夹中没有masterkey.cryptomator、gocryptfs.conf或cryfs.config。';

  @override
  String get savedContainerSettingsNotFound => '找不到此容器的已保存设置。';

  @override
  String couldNotUpdateContainerLocation(String error) {
    return '无法更新容器位置：$error';
  }

  @override
  String filePickerFailed(String error) {
    return '文件选择器失败：$error';
  }

  @override
  String get passwordOrKeyfilesRequired => '需要密码或密钥文件';

  @override
  String get incorrectPasswordOrInvalidVault => '密码错误或保险库无效';

  @override
  String get incorrectPasswordOrInvalidContainer => '密码错误或容器无效';

  @override
  String get decryptingLabel => '正在解密…';

  @override
  String get loadingContainerFromStorage => '正在加载容器… 大型或云端容器可能需要较长时间。';

  @override
  String luksKeyslotProgress(int attempted, int total) {
    return '正在尝试密钥槽 $attempted/$total…';
  }

  @override
  String get luksKeyslotProgressUnknown => '正在尝试密钥槽…';

  @override
  String bitlockerCredentialProgress(int attempted, int total) {
    return '正在验证凭据 $attempted/$total…';
  }

  @override
  String get bitlockerCredentialProgressUnknown => '正在验证凭据…';

  @override
  String veracryptAlgoProgress(String algo, String slotName) {
    return '正在尝试$algo（$slotName）…';
  }

  @override
  String get mountContainerTitle => '挂载容器';

  @override
  String formatContainerLabel(String format) {
    return '$format容器';
  }

  @override
  String formatVaultLabel(String format) {
    return '$format保险库';
  }

  @override
  String get encryptedContainerLabel => '加密容器';

  @override
  String get tapToSelectVaultFolder => '点击选择保险库文件夹…';

  @override
  String get tapToSelectContainerFile => '点击选择容器文件…';

  @override
  String get containerMissingTitle => '容器缺失';

  @override
  String get containerMissingExplanation => '容器已被移动或删除，或其存储已断开连接。';

  @override
  String get retryButtonLabel => '重试';

  @override
  String get locateFileButtonLabel => '定位文件';

  @override
  String get usePasswordButtonLabel => '使用密码';

  @override
  String get authenticateButtonLabel => '进行身份验证';

  @override
  String get usePasswordInsteadButtonLabel => '改用密码';

  @override
  String get usingSavedPasswordTooltip => '正在使用已保存的密码';

  @override
  String get luksKeyfileReplacesPasswordNote => '对于LUKS容器，密钥文件将取代密码。';

  @override
  String get readOnlyModeContainerSubtitle => '挂载时不允许更改此容器';

  @override
  String get rememberContainerLabel => '记住容器';

  @override
  String get rememberContainerSubtitle => '将容器固定在仪表盘上以便快速访问';

  @override
  String get cancelUnlockButtonLabel => '取消解锁';

  @override
  String get biometricSubjectContainer => '容器';

  @override
  String get biometricSubjectUsbDrive => 'USB驱动器';

  @override
  String get usbNoSavedCredentialsMessage => '未找到已保存的密码。请手动输入。';

  @override
  String get decryptingDriveLabel => '正在解密驱动器…';

  @override
  String reconnectUsbDriveTitle(String label) {
    return '重新连接“$label”';
  }

  @override
  String get unlockUsbDriveTitle => '解锁USB驱动器';

  @override
  String get noUsbStorageDetectedTitle => '未检测到USB存储设备';

  @override
  String authenticateToUnlockPrompt(String subject) {
    return '进行身份验证以解锁$subject';
  }

  @override
  String get noPatternConfiguredMessage => '未配置图案。请手动输入密码。';

  @override
  String patternLockedForSeconds(int seconds) {
    return '失败次数过多。已锁定$seconds秒。';
  }

  @override
  String get initSecureCredsBiometricMessage => '正在设置安全凭据。请手动解锁一次以允许生物识别访问。';

  @override
  String get initSecureCredsPatternMessage => '正在设置安全凭据。请手动解锁一次以允许图案访问。';

  @override
  String get mountExistingContainerTitle => '挂载现有容器';

  @override
  String get mountUsbDriveTitle => '挂载USB驱动器';

  @override
  String get mountUsbDriveSubtitle => '解锁OTG闪存驱动器上的容器';

  @override
  String get formatUsbDriveTitle => '格式化USB驱动器';

  @override
  String get formatUsbDriveSubtitle => '清除驱动器并在其上创建一个新的加密容器';

  @override
  String get createNewContainerTitle => '创建新容器';

  @override
  String get lockBeforeRemovingWarning => '移除容器前请先将其锁定。';

  @override
  String get settingsTooltip => '设置';

  @override
  String get addVaultFabLabel => '添加保险库';

  @override
  String removedLabelUndo(String label) {
    return '已移除“$label”';
  }

  @override
  String get undo => '撤销';

  @override
  String get pdfViewerNoSourceProvided => '未提供PDF来源。';

  @override
  String get pdfViewerFileEmpty => 'PDF文件为空或无法读取。';

  @override
  String get pdfViewerNoDocumentLoaded => '未加载PDF文档。';

  @override
  String get add => '添加';

  @override
  String get reset => '重置';

  @override
  String couldNotExpose(String name) {
    return '无法公开“$name”。';
  }

  @override
  String nowAvailableToOtherApps(String name) {
    return '“$name”现已可供其他应用使用。';
  }

  @override
  String couldNotUnmount(String name) {
    return '无法卸载“$name”。';
  }

  @override
  String pinnedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已固定$count个项目',
    );
    return '$_temp0';
  }

  @override
  String unpinnedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已取消固定$count个项目',
    );
    return '$_temp0';
  }

  @override
  String get readOnlyThumbnailWarning => '只读挂载——缩略图会显示，但本次会话不会保存到容器中。';

  @override
  String failedLoadingFolder(String type) {
    return '加载文件夹失败：$type';
  }

  @override
  String failedToReadArchive(String type) {
    return '读取压缩包失败：$type';
  }

  @override
  String get archivePasswordPromptTitle => '受密码保护';

  @override
  String get archivePasswordPromptMessage => '此压缩包受密码保护。输入密码即可查看。';

  @override
  String get failedToReadFileFromArchive => '从压缩包读取文件失败';

  @override
  String failedToExtractFile(String type) {
    return '解压文件失败：$type';
  }

  @override
  String get failedToReadSecureItem => '读取安全项目失败';

  @override
  String get openFileDialogTitle => '打开文件';

  @override
  String chooseHowToOpen(String name) {
    return '选择打开“$name”的方式：';
  }

  @override
  String get openAsEllipsis => '打开方式…';

  @override
  String get chooseFileTypeToOpenAs => '选择要以哪种文件类型打开';

  @override
  String alwaysRememberChoiceExt(String ext) {
    return '始终记住.$ext文件的选择';
  }

  @override
  String get alwaysRememberChoiceNoExt => '始终记住无扩展名文件的选择';

  @override
  String get openAsDialogTitle => '打开方式';

  @override
  String get mimeTypeText => '文本';

  @override
  String get mimeTypeImage => '图片';

  @override
  String get mimeTypeVideo => '视频';

  @override
  String get mimeTypeAudio => '音频';

  @override
  String get mimeTypeArchive => '压缩包';

  @override
  String get mimeTypeOther => '其他';

  @override
  String get scanningSubfoldersForMedia => '正在扫描子文件夹中的媒体…';

  @override
  String get noMediaFilesFoundRecursive => '在此文件夹及其子文件夹中未找到媒体文件';

  @override
  String failedToScanSubfolders(String error) {
    return '扫描子文件夹失败：$error';
  }

  @override
  String scanningSubfoldersForMediaProgress(int count) {
    return '正在扫描子文件夹中的媒体…已检查 $count 个';
  }

  @override
  String get mediaScanCancelled => '媒体扫描已取消';

  @override
  String get mediaScanLimitReached => '已检查大量文件夹，扫描已停止。未找到媒体。';

  @override
  String get noAppFoundForFileType => '未找到可处理此文件类型的应用';

  @override
  String couldNotOpenFile(String name) {
    return '无法打开“$name”';
  }

  @override
  String get couldNotShareFiles => '无法分享所选文件';

  @override
  String get readOnlyCantMove => '容器为只读——无法移动项目。';

  @override
  String get readOnlyCantPaste => '容器为只读——无法粘贴项目。';

  @override
  String get clipboardSourceInvalid => '剪贴板来源无效';

  @override
  String get crossContainerPasteNotConfigured => '尚未配置跨容器粘贴。';

  @override
  String get crossContainerPasteRequiresBothMounted => '要在容器之间粘贴，两个容器都必须保持挂载。';

  @override
  String get readOnlyCantDelete => '容器为只读——无法删除项目。';

  @override
  String exportedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已导出$count个文件',
    );
    return '$_temp0';
  }

  @override
  String get exportCancelledOrFailed => '导出已取消或失败';

  @override
  String get deleteOriginalTitle => '删除原始文件？';

  @override
  String get deleteOriginalFolderMessage => '已导入。是否从设备删除原文件夹？';

  @override
  String get deleteOriginalFilesMessage => '已导入。是否从设备删除原文件？';

  @override
  String get keepOriginal => '保留原始文件';

  @override
  String get deleteOriginalButton => '删除原始文件';

  @override
  String deletedOriginalCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已删除$count个原始项目',
    );
    return '$_temp0';
  }

  @override
  String get couldNotDeleteOriginals => '无法安全删除原始文件';

  @override
  String get videoCapturedEncrypted => '视频已保存';

  @override
  String get photoCapturedEncrypted => '照片已保存';

  @override
  String cameraCaptureFailed(String type) {
    return '相机拍摄失败：$type';
  }

  @override
  String extractAllFilesToFolder(String folder) {
    return '将所有文件解压到文件夹“$folder”？';
  }

  @override
  String get extract => '解压';

  @override
  String extractedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已解压$count个文件',
    );
    return '$_temp0';
  }

  @override
  String failedToExtractGeneric(String type) {
    return '解压失败：$type';
  }

  @override
  String get archiveSelectionAction => '压缩';

  @override
  String get createArchiveTitle => '创建压缩包';

  @override
  String failedToArchiveGeneric(String type) {
    return '压缩失败：$type';
  }

  @override
  String get createArchiveEncryptFilenames => '加密文件名';

  @override
  String get closeSearchTooltip => '关闭搜索';

  @override
  String get searchInThisFolderTooltip => '在此文件夹中搜索';

  @override
  String get playMediaHereTooltip => '在此播放媒体';

  @override
  String get rootFolderLabel => '根目录';

  @override
  String folderPickerFailed(String error) {
    return '文件夹选择器失败：$error';
  }

  @override
  String get addAVaultTitle => '添加保险库';

  @override
  String get selectEmptyDestinationFolderFirst => '请先选择一个空的目标文件夹';

  @override
  String get passwordRequired => '需要密码';

  @override
  String get vaultCreatedSuccessfully => '保险库创建成功。';

  @override
  String get vaultCreationFailedEmptyFolder => '保险库创建失败——文件夹必须为空。';

  @override
  String get unknownErrorOccurred => '发生未知错误';

  @override
  String get containerNameRequired => '需要容器名称';

  @override
  String get enterValidSizeGreaterThanZero => '请输入大于0的有效大小';

  @override
  String get passwordOrKeyfileRequired => '需要密码或至少一个密钥文件';

  @override
  String get standardVolumePasswordsDoNotMatch => '标准卷密码不匹配';

  @override
  String get hiddenVolumePasswordsDoNotMatch => '隐藏卷密码不匹配';

  @override
  String get containerFileCreatedSuccessfully => '容器文件创建成功。';

  @override
  String get containerCreationCancelledOrFailed => '容器创建已取消或失败。';

  @override
  String insufficientSpaceForContainer(String needed, String available) {
    return '可用空间不足。需要 $needed，可用 $available。';
  }

  @override
  String get vaultKindContainerFile => '容器文件';

  @override
  String get vaultKindFolderVault => '文件夹保险库';

  @override
  String get formatFileSystemLabel => '格式化文件系统';

  @override
  String get containerFormatLabel => '容器格式';

  @override
  String get fileNameLabel => '文件名';

  @override
  String get containerSizeLabel => '容器大小';

  @override
  String get unitLabel => '单位';

  @override
  String get passwordFieldLabel => '密码';

  @override
  String get confirmPasswordFieldLabelTitleCase => '确认密码';

  @override
  String get hiddenVolumeHeader => '隐藏卷';

  @override
  String get createHiddenVolumeToggleTitle => '创建隐藏卷';

  @override
  String get createInvisibleSecondaryVolume => '创建一个不可见的次级卷';

  @override
  String get setOuterPasswordFirstToEnable => '请先设置外部密码或密钥文件以启用';

  @override
  String get hiddenPasswordLabel => '隐藏密码';

  @override
  String get confirmHiddenPasswordLabel => '确认隐藏密码';

  @override
  String get hiddenSizeLabel => '隐藏大小';

  @override
  String get unitMbMegabytes => 'MB（兆字节）';

  @override
  String get unitGbGigabytes => 'GB（吉字节）';

  @override
  String get hiddenFileSystemLabel => '隐藏文件系统';

  @override
  String get vaultFormatLabel => '保险库格式';

  @override
  String get gocryptfsCipherLabel => '内容加密算法';

  @override
  String get gocryptfsNamesRandomIvOption => '按文件夹随机（默认）';

  @override
  String get gocryptfsNamesDeterministicOption => '确定性（适用于同步文件夹）';

  @override
  String get cryfsCipherLabel => '内容加密算法';

  @override
  String get cryfsBlockSizeLabel => '块大小';

  @override
  String get destinationFolderLabel => '目标文件夹';

  @override
  String get selectEmptyFolderLabel => '选择一个空文件夹';

  @override
  String get tapToChooseVaultLocation => '点击选择保险库的创建位置…';

  @override
  String get folderVaultLimitationsNote =>
      '文件夹保险库不支持密钥文件、PIM、隐藏卷以及VeraCrypt/LUKS加密算法。';

  @override
  String get createVaultButton => '创建保险库';

  @override
  String get createContainerButton => '创建容器';

  @override
  String get vaultCreationInProgressWait => '正在创建保险库，请稍候。';

  @override
  String get containerCreationInProgressWait => '正在创建容器，请稍候。';

  @override
  String get createEncryptedVaultTitle => '创建加密保险库';

  @override
  String get createEncryptedContainerTitle => '创建加密容器';

  @override
  String get unitMbShort => 'MB';

  @override
  String get unitGbShort => 'GB';

  @override
  String get couldNotReadDriveCapacity => '无法读取驱动器容量——请手动输入大小。';

  @override
  String get selectUsbDriveFirst => '请先选择一个USB驱动器';

  @override
  String eraseDeviceTitle(String name) {
    return '清除“$name”？';
  }

  @override
  String get eraseDeviceMessage => '将永久清除此USB驱动器上的所有内容，并替换为新的加密容器。无法撤销。';

  @override
  String get eraseAndCreateButton => '清除并创建';

  @override
  String get usbPermissionRequiredToContinue => '需要USB权限才能继续';

  @override
  String get usbContainerCreatedSnack => 'USB容器已创建。使用“挂载USB驱动器”将其解锁。';

  @override
  String get usbContainerCreationFailed => 'USB容器创建失败。';

  @override
  String get formattingErasesEverythingWarning => '格式化会清除驱动器上的所有内容。';

  @override
  String get selectUsbDriveLabel => '选择USB驱动器';

  @override
  String get noUsbStorageDetected => '未检测到USB存储设备';

  @override
  String get connectOtgDriveToFormat => '连接OTG驱动器以进行格式化';

  @override
  String get refreshListButton => '刷新列表';

  @override
  String get readyToFormat => '已准备好格式化';

  @override
  String get permissionRequired => '需要权限';

  @override
  String get readingDriveCapacity => '正在读取驱动器容量…';

  @override
  String get mustNotExceedDriveCapacity => '不得超过驱动器的实际容量。';

  @override
  String get quickFormatTitle => '快速格式化';

  @override
  String get quickFormatDescription => '跳过零填充。速度更快，但不会安全擦除旧数据。';

  @override
  String get eraseAndCreateContainerButton => '清除并创建容器';

  @override
  String get usbContainerCreationInProgressWait => '正在创建容器，请稍候。';

  @override
  String get formatUsbDriveScreenTitle => '格式化USB驱动器';

  @override
  String get playlistTransitionAnimationLabel => '播放列表切换动画';

  @override
  String get playlistTransitionSlideLabel => '滑动（默认）';

  @override
  String get playlistTransitionFadeLabel => '淡入淡出';

  @override
  String get playlistTransitionZoomLabel => '缩放';

  @override
  String get playlistTransitionDepthLabel => '深度堆叠';

  @override
  String get playlistTransitionCubeLabel => '3D立方体';

  @override
  String get playlistTransitionFlipLabel => '3D翻转';

  @override
  String get useBackupHeaderToggleTitle => '使用备份卷头';

  @override
  String get useBackupHeaderToggleSubtitle => '主标头损坏时，使用卷末尾的备份标头。';

  @override
  String get keepCurrentOption => '保持当前';

  @override
  String get toolExpandVolumeSubtitle => '扩大标准卷，类似桌面版Volume Expander';

  @override
  String get luksToolsExpandNote =>
      '请先备份容器。支持LUKS1和LUKS2。NTFS和ext2/3/4可原地扩展，FAT和exFAT不行。新增空间可用加密的零填充。使用密钥文件时将替代密码。';

  @override
  String get bitlockerToolsExpandNote =>
      '请先备份容器。此操作会重写BitLocker元数据以覆盖新增空间，请先在副本上测试。适用于完全加密的BitLocker卷（Windows 7及更高版本），可为原始文件，或位于固定/动态VHD/VHDX中。对于磁盘映像，请输入新的总大小；虚拟磁盘及其最后一个分区（MBR或GPT）也会扩大，因此BitLocker分区必须是最后一个。不支持BitLocker To Go和仅加密已用空间。NTFS可原地扩展，FAT和exFAT不行。新增空间可用加密的零填充。使用密码或48位恢复密钥解锁。';

  @override
  String get bitlockerToolsPasswordLabel => '密码或恢复密钥';

  @override
  String get toolHiddenInExistingTitle => '添加隐藏卷';

  @override
  String get toolHiddenInExistingSubtitle => '在现有标准卷内创建隐藏卷';

  @override
  String get vcToolsNoContainer => '未选择容器';

  @override
  String get vcToolsPasswordLabel => '卷密码';

  @override
  String get vcToolsPimLabel => 'PIM（可选）';

  @override
  String get vcToolsInitFreeSpace => '初始化新空间';

  @override
  String get vcToolsInitFreeSpaceHint => '用加密数据填充新增空间，使其与其余部分无法区分。关闭可快速扩展。';

  @override
  String get vcToolsExpandAction => '扩展卷';

  @override
  String get vcToolsExpandNote =>
      '先扩大容器，再在可行时让文件系统扩展到新空间（NTFS、ext2/3/4）。FAT和exFAT无法原地扩展，其新增空间将保持未分配。请先备份。';

  @override
  String get vcToolsExpandDone => '卷已扩展';

  @override
  String get vcToolsGrowFsToggle => '同时扩展文件系统';

  @override
  String get vcToolsGrowFsToggleHint => '让NTFS和ext2/3/4卷无需重新格式化即可立即使用新增空间。';

  @override
  String get vcToolsGrowFsOnlyAction => '仅扩展文件系统';

  @override
  String get vcToolsFsGrown => '文件系统已扩展：新增空间可以使用了。';

  @override
  String get vcToolsFsAlreadyFills => '文件系统已占满整个卷。';

  @override
  String get vcToolsFsUnsupported =>
      '此文件系统无法原地扩展（FAT、exFAT）。在重新格式化之前，新增空间将保持未分配；请先备份文件。';

  @override
  String get vcToolsFsBusy => '仍有文件处于打开状态。请关闭文件、锁定卷，然后重试“仅扩展文件系统”。';

  @override
  String get vcToolsFsNeedsCheck => '文件系统需要检查。请运行“检查与修复”，然后使用“仅扩展文件系统”。';

  @override
  String get vcToolsFsFailed => '无法扩展文件系统。卷本身已扩展；使用前请运行“检查与修复”。';

  @override
  String get vcToolsAnalyzeAction => '检查可用空间';

  @override
  String get vcToolsMaxHidden => '最大可能隐藏卷';

  @override
  String get vcToolsNoRoom => '没有空间创建隐藏卷：外部卷末尾已被占用。';

  @override
  String get vcToolsHiddenSizeLabel => '隐藏卷大小 (MiB)';

  @override
  String get vcToolsHiddenPasswordLabel => '隐藏卷密码';

  @override
  String get vcToolsHiddenConfirmLabel => '确认隐藏卷密码';

  @override
  String get vcToolsHiddenFsLabel => '隐藏卷文件系统';

  @override
  String get vcToolsQuickFormat => '快速格式化';

  @override
  String get vcToolsCreateHiddenAction => '创建隐藏卷';

  @override
  String get vcToolsHiddenDone => '隐藏卷已创建';

  @override
  String get vcToolsHiddenNote =>
      '隐藏卷使用外部卷末尾的可用空间。向外部卷写入时，务必启用隐藏卷保护进行挂载，否则隐藏卷可能被覆盖。';

  @override
  String get vcToolsPasswordsDiffer => '密码不匹配。';

  @override
  String get vcToolsInvalidSize => '请输入有效的大小。';

  @override
  String get vcToolsCredentialsRequired => '请输入卷密码或添加密钥文件。';

  @override
  String get readOnlyModeLabel => '只读模式';

  @override
  String get alwaysOpenReadOnlyLabel => '始终只读';

  @override
  String get changePasswordTitle => '更改密码';

  @override
  String get confirmNewPasswordLabel => '确认新密码';

  @override
  String get mediaDiagnosticsTitle => '媒体诊断';

  @override
  String get textEditorReadOnlyIndicatorLabel => '只读';

  @override
  String get textEditorCaretScrubberLabel => '向左或向右拖动以移动光标';

  @override
  String get textEditorFindTooltip => '在文件中查找';

  @override
  String get textEditorFindHint => '查找';

  @override
  String get textEditorReplaceHint => '替换';

  @override
  String get textEditorToggleReplaceTooltip => '切换替换';

  @override
  String get textEditorPreviousMatchTooltip => '上一个匹配项';

  @override
  String get textEditorNextMatchTooltip => '下一个匹配项';

  @override
  String get textEditorCaseSensitiveTooltip => '区分大小写';

  @override
  String get textEditorRegexTooltip => '使用正则表达式';

  @override
  String get textEditorCloseFindTooltip => '关闭查找';

  @override
  String get textEditorNoMatches => '无结果';

  @override
  String get textEditorReplaceAllButton => '全部替换';

  @override
  String get textEditorMoreActionsTooltip => '更多操作';

  @override
  String get textEditorGoToLineMenuItem => '转到行…';

  @override
  String get textEditorGoToStartMenuItem => '转到开头';

  @override
  String get textEditorGoToEndMenuItem => '转到末尾';

  @override
  String get textEditorFormatDocumentMenuItem => '格式化文档';

  @override
  String get textEditorMinifyJsonMenuItem => '压缩 JSON';

  @override
  String get textEditorFormatFailedMessage => '无法格式化此文件，请先检查其是否有效';

  @override
  String get textEditorGoToLineDialogTitle => '转到行';

  @override
  String get textEditorGoToLineFieldLabel => '行号';

  @override
  String textEditorGoToLineHelperText(int maxLine) {
    return '1–$maxLine';
  }

  @override
  String textEditorGoToLineInvalidNumber(int maxLine) {
    return '请输入介于 1 和 $maxLine 之间的行号';
  }

  @override
  String get goToLineButton => '转到';

  @override
  String selectionBarSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已选择$count个项目',
    );
    return '$_temp0';
  }

  @override
  String get selectAll => '全选';

  @override
  String get deselectAll => '取消全选';

  @override
  String get layoutModeMasonry => '瀑布流';

  @override
  String get conflictResolutionTitle => '文件冲突';

  @override
  String get replaceExistingFile => '替换现有文件';

  @override
  String get sortContainersModeManual => '手动（拖动以重新排序）';

  @override
  String get sortContainersModeUnlockStatus => '解锁状态（已解锁优先）';

  @override
  String get sortContainersModeNameAZ => '名称（A–Z）';

  @override
  String get sortContainersModeNameZA => '名称（Z–A）';

  @override
  String get sortContainersModeNewest => '最新优先';

  @override
  String get sortContainersModeOldest => '最旧优先';

  @override
  String get thumbnailCacheAppCacheLabel => '应用缓存';

  @override
  String get thumbnailCacheAppCacheDesc => '加密存储在应用缓存中。速度快；存储空间不足时自动清除。';

  @override
  String get thumbnailCacheInContainerLabel => '容器内部';

  @override
  String get thumbnailCacheInContainerDesc => '存储在加密容器内。受保护，但写入较慢。';

  @override
  String get thumbnailCacheHiddenFolderLabel => '隐藏文件夹';

  @override
  String get thumbnailCacheHiddenFolderDesc =>
      '存储在根目录的隐藏文件夹 .thumbcache 中。不会自动清除。';

  @override
  String get thumbnailCacheDisabledLabel => '已禁用';

  @override
  String get thumbnailCacheDisabledDesc => '无磁盘缓存。每次加载时都会重新生成缩略图。';

  @override
  String get unlockContainerTitle => '解锁容器';

  @override
  String get standardVolumeSlotName => '标准卷';

  @override
  String get passwordLabel => '密码';

  @override
  String get unlockVaultButtonLabel => '解锁保险库';

  @override
  String get cryfsStorageAccessWarning => 'CryFS使用数千个小型块文件。没有快速存储访问时会慢得多。';

  @override
  String get folderVaultStorageAccessWarning => '快速存储访问已关闭。文件夹保险库可能变慢。';

  @override
  String get unlockDriveButton => '解锁驱动器';

  @override
  String get selectAllAction => '全选';

  @override
  String get clearSelectionAction => '清除选择';

  @override
  String get clearSelectionTooltip => '清除选择';

  @override
  String get selectionOptionsTooltip => '选择选项';

  @override
  String get readOnlyContainerTooltip => '只读容器';

  @override
  String get moveAction => '移动';

  @override
  String get renameAction => '重命名';

  @override
  String get exportToDeviceAction => '导出到设备';

  @override
  String get openWithAppAction => '用应用打开';

  @override
  String get shareAction => '分享';

  @override
  String get pinAction => '固定';

  @override
  String get pinSelectedAction => '固定所选项';

  @override
  String get unpinAction => '取消固定';

  @override
  String get unpinSelectedAction => '取消固定所选项';

  @override
  String get documentProviderSettingsMenu => '文档提供程序设置';

  @override
  String get exposeAsDocumentProviderMenu => '公开为文档提供程序';

  @override
  String get searchInThisFolderHint => '在此文件夹中搜索…';

  @override
  String get clearTooltip => '清除';

  @override
  String get backToDashboardTooltip => '返回仪表盘';

  @override
  String get cancelPasteButton => '取消粘贴';

  @override
  String get cancelImportButton => '取消导入';

  @override
  String get continueButton => '继续';

  @override
  String get skipButton => '跳过';

  @override
  String get keepBothButton => '两者都保留';

  @override
  String get clearAllButton => '全部清除';

  @override
  String get autoMountWhenUnlocksTitle => '容器解锁时自动挂载';

  @override
  String get autoMountWhenUnlocksSubtitle => '下次自动重新公开此文件夹';

  @override
  String get unmountButton => '卸载';

  @override
  String get filtersMenuItem => '筛选';

  @override
  String get sortOptionsTooltip => '排序选项';

  @override
  String get layoutOptionsTooltip => '布局选项';

  @override
  String get lockContainerTooltip => '锁定容器';

  @override
  String get renameTooltip => '重命名';

  @override
  String get cancelUpdatingPasswordTooltip => '取消更新密码';

  @override
  String get unlockSettingsButton => '解锁设置';

  @override
  String get updateSavedCredentialsButton => '更新已保存的凭据';

  @override
  String get verifyCredentialsTitle => '验证凭据';

  @override
  String get verifyButton => '验证';

  @override
  String get displayNameTitle => '显示名称';

  @override
  String get containerNameHint => '容器名称';

  @override
  String get deleteFileDialogTitle => '删除文件？';

  @override
  String get deleteFilePermanentWarning => '此操作是永久性的，无法撤销。';

  @override
  String get unsavedChangesTitle => '未保存的更改';

  @override
  String get unsavedChangesMessage => '有未保存的更改。关闭前要保存吗？';

  @override
  String get discardButton => '放弃';

  @override
  String get decryptingFileContent => '正在解密文件内容...';

  @override
  String get cannotOpenFile => '无法打开文件';

  @override
  String get changesSavedSuccessfully => '更改已成功保存';

  @override
  String saveFailedWithError(String error) {
    return '保存失败：$error';
  }

  @override
  String linesCount(int count) {
    return '行数：$count';
  }

  @override
  String charsCount(int count) {
    return '字符数：$count';
  }

  @override
  String get textEditorDecryptFailedMessage => '从保险库解密文件失败。';

  @override
  String get textEditorInvalidTextFileMessage => '该文件似乎不是有效的文本文件。';

  @override
  String get textEditorWriteBackFailedMessage => '将文件写回保险库失败。';

  @override
  String get markdownViewerPreviewTooltip => '预览';

  @override
  String get markdownEmptyPreviewMessage => '暂无可预览的内容。';

  @override
  String get backTooltip => '后退';

  @override
  String get forwardTooltip => '前进';

  @override
  String get reloadTooltip => '重新加载';

  @override
  String get optionsTooltip => '选项';

  @override
  String get htmlViewerErrorTitle => '无法显示此页面';

  @override
  String get htmlViewerLoadFailedMessage => '加载文件失败';

  @override
  String get enableJavaScriptDialogTitle => '启用JavaScript？';

  @override
  String get enableJavaScriptDialogMessage => '页面将可运行自己的本地脚本。它仍然无法访问网络。';

  @override
  String get disableJavaScriptMenu => '禁用JavaScript';

  @override
  String get enableJavaScriptMenu => '启用JavaScript';

  @override
  String get enterFullscreenMenu => '进入全屏';

  @override
  String get thisFolderMenu => '此文件夹';

  @override
  String get allInclSubfoldersMenu => '全部（含子文件夹）';

  @override
  String get disableShuffleMenu => '关闭随机播放';

  @override
  String get shufflePlaylistMenu => '随机播放列表';

  @override
  String get playlistOptionsTooltip => '播放列表选项';

  @override
  String get screenOrientationMenu => '屏幕方向';

  @override
  String get playlistTransitionMenu => '播放列表切换效果';

  @override
  String get renameFileMenu => '重命名文件';

  @override
  String get deleteFileMenu => '删除文件';

  @override
  String get thumbnailCarouselTooltip => '缩略图轮播';

  @override
  String get advancedSettingsTooltip => '高级设置';

  @override
  String get previousTooltip => '上一个';

  @override
  String get nextTooltip => '下一个';

  @override
  String get diagnosticsCopiedToClipboard => '诊断信息已复制到剪贴板';

  @override
  String get diagnosticsErrorLabel => '错误';

  @override
  String get diagnosticsStateBuffering => '正在缓冲';

  @override
  String get diagnosticsStatePlaying => '正在播放';

  @override
  String get diagnosticsStatePaused => '已暂停';

  @override
  String get rotate90Label => '旋转90°';

  @override
  String get imageFitModeLabel => '图片适配模式';

  @override
  String get slideshowDelayLabel => '幻灯片间隔';

  @override
  String get playbackSpeedLabel => '播放速度';

  @override
  String get subtitlesLabel => '字幕';

  @override
  String get playbackSettingsTitle => '播放设置';

  @override
  String get imageFitContain => '完整显示';

  @override
  String get imageFitWidth => '适应宽度';

  @override
  String get imageFitHeight => '适应高度';

  @override
  String nSecondsDelay(int n) {
    return '$n秒';
  }

  @override
  String playbackSpeedNormal(String speed) {
    return '$speed倍（正常）';
  }

  @override
  String playbackSpeedValue(String speed) {
    return '$speed倍';
  }

  @override
  String slideshowDelaySecondsValue(int seconds) {
    return '$seconds秒';
  }

  @override
  String rotationDegreesValue(int degrees) {
    return '$degrees°';
  }

  @override
  String get sourceCodeTooltip => '源代码';

  @override
  String get donateTooltip => '捐赠';

  @override
  String get shareAppTooltip => '分享应用';

  @override
  String get resetToDefaultsTooltip => '重置为默认值';

  @override
  String get staticLabel => '静止';

  @override
  String get unmuteTooltip => '取消静音';

  @override
  String get muteTooltip => '静音';

  @override
  String get clearThumbnailCacheDialogTitle => '清除缩略图缓存？';

  @override
  String get clearThumbnailCacheDialogMessage => '删除此保险库的缓存缩略图。浏览媒体时会重新生成。';

  @override
  String get clearCacheButton => '清除缓存';

  @override
  String get appCacheClearedUnlockMessage => '应用缓存已清除。解锁容器以清除内部缓存。';

  @override
  String get allThumbnailCachesClearedMessage => '所有缩略图缓存已成功清除。';

  @override
  String get appCacheClearedContainerFailedMessage => '应用缓存已清除，但清除容器内部缓存失败。';

  @override
  String get failedToClearThumbnailCachesMessage => '清除缩略图缓存失败。';

  @override
  String get authenticateToModifySettingsPrompt => '进行身份验证以修改设置';

  @override
  String get usbVaultSettingsTitle => 'USB保险库设置';

  @override
  String get vaultSettingsTitle => '保险库设置';

  @override
  String get generalSectionHeader => '通用';

  @override
  String get securityCredentialsSectionHeader => '安全与凭据';

  @override
  String get securityOptionsLockedTitle => '安全选项已锁定';

  @override
  String get authenticateOriginalCredentialsMessage => '请使用原始凭据验证身份以更改安全设置。';

  @override
  String get unlockCredentialsLabel => '解锁凭据';

  @override
  String get unavailableSuffixLabel => '（不可用）';

  @override
  String get patternSetupRequiredBeforeSaving => '保存前请先设置图案。';

  @override
  String get changePatternButton => '更改图案';

  @override
  String get setPatternButton => '设置图案';

  @override
  String get cacheDerivedKeyLabel => '缓存派生密钥';

  @override
  String get cryfsSkipScryptKdfSubtitle =>
      '下次跳过CryFS的scrypt KDF（密钥保存在Android Keystore中）';

  @override
  String get reuseKeyMaterialKeystoreSubtitle => '重用Android Keystore中的密钥材料';

  @override
  String nDays(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count天',
    );
    return '$_temp0';
  }

  @override
  String get cacheDerivedKeyLifetimeTitle => '缓存密钥的保留时长';

  @override
  String get cacheDerivedKeyLifetimeNever => '直到我关闭为止';

  @override
  String cacheDerivedKeyLifetimeExpiresOn(String date) {
    return '将于 $date 自动删除';
  }

  @override
  String get pinAlgorithmSkipAutoDetectSubtitle => '固定算法以在解锁时跳过自动检测。';

  @override
  String get changeContainerPasswordTitle => '更改容器密码';

  @override
  String get bitlockerCredentialsChangeNotSupportedMessage =>
      '无法在此更改BitLocker凭据。请在Windows中使用“管理BitLocker”。';

  @override
  String get systemIntegrationSectionHeader => '系统与集成';

  @override
  String get autoLockDurationLabel => '自动锁定时长';

  @override
  String get neverAutoLockOptionSubtitle => '即使应用锁定或屏幕熄灭也保持打开状态';

  @override
  String get defaultAutoLockOptionSubtitle => '遵循应用的自动锁定和屏幕锁定设置';

  @override
  String get exposeContentToFilePickerSubtitle => '解锁时向系统文件选择器公开内容';

  @override
  String get thumbnailStorageSectionHeader => '缩略图存储';

  @override
  String get cacheModeLabel => '缓存模式';

  @override
  String get useGlobalDefaultSubtitle => '使用全局默认值';

  @override
  String get thumbnailQualityLabel => '缩略图质量';

  @override
  String get clearThumbnailCacheTitle => '清除缩略图缓存';

  @override
  String get vaultInformationSectionHeader => '保险库信息';

  @override
  String get vaultInformationTileTitle => '查看保险库详情';

  @override
  String get vaultInfoLocationLabel => '位置';

  @override
  String get vaultInfoRequiresUnlockTitle => '需要解锁';

  @override
  String get vaultInfoRequiresUnlockMessage => '解锁此保险库以查看其技术详情。';

  @override
  String get vaultInfoLoadFailedTitle => '无法加载保险库信息';

  @override
  String get vaultInfoLoadFailedMessage => '读取此保险库的详情时出了点问题。';

  @override
  String get vaultInfoVolumeSizeLabel => '卷大小';

  @override
  String get vaultInfoFileSystemLabel => '文件系统';

  @override
  String get vaultInfoReadOnlyLabel => '只读';

  @override
  String get vaultInfoLuksVersionLabel => 'LUKS版本';

  @override
  String get vaultInfoSectorSizeLabel => '扇区大小';

  @override
  String get vaultInfoVaultFormatLabel => '保险库格式';

  @override
  String get vaultInfoCipherComboLabel => '加密算法组合';

  @override
  String get vaultInfoShorteningThresholdLabel => '文件名缩短阈值';

  @override
  String get vaultInfoFormatVersionLabel => '格式版本';

  @override
  String get vaultInfoContentCipherLabel => '内容加密算法';

  @override
  String get vaultInfoFilenameEncryptionLabel => '文件名';

  @override
  String get vaultInfoPlaintextNamesValue => '明文';

  @override
  String get vaultInfoEncryptedNamesValue => '已加密';

  @override
  String get vaultInfoBlockCipherLabel => '分组加密算法';

  @override
  String get vaultInfoCreatedWithVersionLabel => '创建版本';

  @override
  String get vaultInfoLastOpenedWithVersionLabel => '最后打开版本';

  @override
  String get vaultInfoYesValue => '是';

  @override
  String get vaultInfoNoValue => '否';

  @override
  String get vaultInfoBitlockerNote => '不会解析BitLocker头部元数据，因此无法显示加密算法和版本详情。';

  @override
  String get patternSetupRequiredAboveBeforeSaving => '保存前请先在上方设置图案。';

  @override
  String get passwordOrCacheDerivedKeyRequiredMessage =>
      '此解锁方式需要密码，或搭配密钥文件使用“缓存派生密钥”。';

  @override
  String get saveConfigurationButton => '保存配置';

  @override
  String get incorrectPatternError => '图案错误';

  @override
  String get verifyPatternTitle => '验证图案';

  @override
  String get verificationFailedError => '验证失败';

  @override
  String get incorrectCredentialsError => '凭据不正确';

  @override
  String get containerPasswordOptionalLabel => '容器密码（仅使用密钥文件时可选）';

  @override
  String get pimOptionalLabel => 'PIM（可选）';

  @override
  String get usbDriveLockedLabel => 'USB驱动器・已锁定';

  @override
  String get lockedContainerLabel => '已锁定的容器';

  @override
  String get operationInProgressWaitMessage => '操作正在进行中。请在锁定前稍候。';

  @override
  String lockFailedMessage(String errorType) {
    return '锁定失败：$errorType';
  }

  @override
  String get newPasswordOrKeyfilesRequired => '需要新密码或密钥文件。';

  @override
  String get newPasswordsDoNotMatch => '新密码不匹配。';

  @override
  String get passwordChangedSuccessfullyMessage => '密码更改成功。';

  @override
  String get failedToChangePasswordMessage => '更改密码失败。请检查旧凭据。';

  @override
  String get currentCredentialsSectionHeader => '当前凭据';

  @override
  String get oldPasswordLabel => '旧密码';

  @override
  String get oldPimOptionalLabel => '旧PIM（可选）';

  @override
  String get newCredentialsSectionHeader => '新凭据';

  @override
  String get newPimOptionalLabel => '新PIM（可选）';

  @override
  String get noContainersYetTitle => '尚无容器';

  @override
  String get dashboardEmptyStateMessage => '挂载VeraCrypt容器、连接USB驱动器，或创建新的保险库。';

  @override
  String get sortFieldName => '名称';

  @override
  String get sortFieldSize => '大小';

  @override
  String get sortFieldType => '类型';

  @override
  String get sortFieldDate => '日期';

  @override
  String get layoutModeDetailedList => '详细列表';

  @override
  String get layoutModeCompactList => '紧凑列表';

  @override
  String get layoutModeGalleryGrid => '图库网格';

  @override
  String get galleryModeAction => '图库';

  @override
  String get galleryModeTooltip => '图库模式';

  @override
  String get optionsAction => '选项';

  @override
  String get optionsActionTooltip => '选项';

  @override
  String get dateToday => '今天';

  @override
  String get dateYesterday => '昨天';

  @override
  String get dateEarlier => '更早';

  @override
  String get readOnlyCantDeleteTooltip => '只读——无法删除';

  @override
  String get readOnlyCantMoveTooltip => '只读——无法移动';

  @override
  String get readOnlyCantRenameTooltip => '只读——无法重命名';

  @override
  String sizeCalculatingWithBytesLabel(String bytes) {
    return '$bytes（正在计算…）';
  }

  @override
  String get sizeCalculatingLabel => '正在计算…';

  @override
  String get editSecureItemsToRenameMessage => '编辑安全项目以重命名它们';

  @override
  String get vaultItemsCannotBeOpenedExternallyMessage => '保险库项目无法在外部应用中打开';

  @override
  String get itemsCannotBeSharedMessage => '这些项目无法与其他应用共享';

  @override
  String get mountedReadOnlyTooltip => '以只读方式挂载';

  @override
  String get readOnlyBadgeAbbreviation => '只读';

  @override
  String freeSpaceLabel(String bytes) {
    return '剩余$bytes';
  }

  @override
  String get filteredLabel => '已筛选';

  @override
  String statsFolderCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count个文件夹',
    );
    return '$_temp0';
  }

  @override
  String statsFileCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count个文件',
    );
    return '$_temp0';
  }

  @override
  String get filterAllFilesOption => '所有文件';

  @override
  String get filterImagesOption => '图片';

  @override
  String get filterVideosOption => '视频';

  @override
  String get filterAudioOption => '音频';

  @override
  String get filterDocumentsOption => '文档';

  @override
  String get folderExposedAsStorageExplanation => '此文件夹已作为存储位置公开，其他应用可浏览其中的文件。';

  @override
  String conflictItemsAlreadyExistTitle(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已存在$count个项目',
    );
    return '$_temp0';
  }

  @override
  String get conflictResolutionSubtitle => '为每个项目选择操作，或将一项操作应用于全部。';

  @override
  String get skipAllChipLabel => '全部跳过';

  @override
  String get overwriteAllChipLabel => '全部覆盖';

  @override
  String get overwriteItemDropdownLabel => '覆盖';

  @override
  String get overwriteFolderDropdownLabel => '覆盖文件夹';

  @override
  String get fileOpsTransfersInProgressTitle => '正在传输';

  @override
  String get fileOpsRecentTransfersTitle => '最近的传输';

  @override
  String get fileOpsNoRecentTransfersMessage => '没有最近的传输';

  @override
  String get fileOpsNoRecentTransfersSubtitle => '复制、移动和删除操作运行时将显示在此处。';

  @override
  String fileOpsShowDetailsLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count个项目',
    );
    return '$_temp0';
  }

  @override
  String get fileOpsDismissTooltip => '关闭';

  @override
  String fileOpsItemsFailedLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count个项目失败：',
    );
    return '$_temp0';
  }

  @override
  String fileOpsMoreItemsLabel(num count) {
    return '+还有$count个';
  }

  @override
  String get transferActivityTooltip => '传输';

  @override
  String fileOpsSpeedLabel(String speed) {
    return '$speed/秒';
  }

  @override
  String fileOpsEtaLabel(String time) {
    return '剩余约$time';
  }

  @override
  String archiveErrorReadingFile(String error) {
    return '读取文件出错：$error';
  }

  @override
  String get archivePreviewNotAvailableMessage => '此文件类型不支持预览。';

  @override
  String get avifFailedToRenderMessage => '渲染AVIF失败';

  @override
  String get encryptedImageLoadFailedMessage => '加载加密图片失败';

  @override
  String encryptedImageLoadFailedWithReasonMessage(String error) {
    return '加载加密图片失败：$error';
  }

  @override
  String get imagePreviewTooLargeMessage => '此图片过大，无法预览';

  @override
  String get imagePreviewOutOfMemoryMessage => '内存不足，无法预览此图片。请关闭其他应用后重试。';

  @override
  String get invalidOrCorruptedImageMessage => '图片格式无效或已损坏。';

  @override
  String mediaViewerPlaylistPositionLabel(num current, num total) {
    return '第$current项，共$total项';
  }

  @override
  String mediaViewerPlaylistPositionScanningLabel(num current, num total) {
    return '第$current项，共$total项  ·  正在扫描…';
  }

  @override
  String get mediaViewerScanningLabel => '正在扫描…';

  @override
  String get mediaFileDeletedMessage => '文件删除成功';

  @override
  String get mediaFileDeleteFailedMessage => '删除文件失败';

  @override
  String get mediaFileRenamedMessage => '文件重命名成功';

  @override
  String get aboutScreenTitle => '关于';

  @override
  String get couldNotOpenLinkMessage => '无法打开链接';

  @override
  String get fileManagerSettingsTitle => '文件管理器设置';

  @override
  String get showMediaThumbnailsLabel => '显示媒体缩略图';

  @override
  String get showMediaThumbnailsDesc => '在列表视图中显示图片和视频缩略图';

  @override
  String get showFileNamesLabel => '显示文件名';

  @override
  String get showFileNamesDesc => '在网格布局中于项目下方显示文本标签';

  @override
  String get showBreadcrumbBarLabel => '显示面包屑导航栏';

  @override
  String get showBreadcrumbBarDesc => '浏览器顶部的路径导航栏';

  @override
  String get showStatsBarLabel => '显示统计栏';

  @override
  String get showStatsBarDesc => '显示文件数量和可用空间信息的横幅';

  @override
  String get autoStartPlaylistModeLabel => '自动启动播放列表模式';

  @override
  String get autoStartPlaylistModeDesc => '打开媒体项目时以播放列表模式启动';

  @override
  String get showPlaylistCarouselLabel => '显示播放列表轮播';

  @override
  String get pauseLabel => '暂停';

  @override
  String get playLabel => '播放';

  @override
  String get emptyFolderTitle => '空文件夹';

  @override
  String get emptyFolderMessage => '使用“添加”操作创建文件，或从设备导入。';

  @override
  String get noResultsTitle => '没有结果';

  @override
  String noResultsForQueryMessage(String query) {
    return '此文件夹中没有与“$query”匹配的内容。';
  }

  @override
  String get playlistScrollModeMenu => '播放列表滚动模式';

  @override
  String get playlistScrollHorizontalLabel => '水平';

  @override
  String get playlistScrollVerticalPageLabel => '垂直分页';

  @override
  String get playlistScrollVerticalContinuousLabel => '垂直连续';

  @override
  String get redoTooltip => '重做';

  @override
  String get autosavingLabel => '正在自动保存…';

  @override
  String get savingLabel => '正在保存…';

  @override
  String cameraDisconnectedError(String message) {
    return '相机已断开连接：$message';
  }

  @override
  String get unknownErrorFallback => '未知错误';

  @override
  String get panoramaModeWide => '宽幅';

  @override
  String get panoramaStitching => '正在拼接…';

  @override
  String panoramaShotCount(int count) {
    return '照片数：$count';
  }

  @override
  String get panoramaWaitingForMotionSensor => '正在等待动作传感器…';

  @override
  String get panoramaStartSphereHint => '点击快门，然后依次对准每个圆点';

  @override
  String get panoramaStartWideHint => '点击快门，然后平稳地移动设备';

  @override
  String get panoramaHoldStillHint => '请保持静止…';

  @override
  String get panoramaKeepVerticallyAlignedHint => '保持垂直对齐';

  @override
  String get panoramaKeepLevelHint => '保持手机水平';

  @override
  String get panoramaAimAtDotOrHoldStillHint => '对准圆点（拍摄时请保持静止）';

  @override
  String get panoramaSlowDownHint => '移动慢一些';

  @override
  String get panoramaAimAtDotHint => '对准圆点';

  @override
  String panoramaFollowLineHint(String done) {
    return '沿着线移动 — 完成后点击“$done”';
  }

  @override
  String get panoramaNoMotionSensorError => '此设备没有用于全景拍摄的动作传感器';

  @override
  String get panoramaRearCameraRequiredError => '全景拍摄需要使用后置摄像头';

  @override
  String get panoramaNotEnoughPhotosError => '照片数量不足。请再移动一会儿。';

  @override
  String get panoramaStitchFailedError => '无法拼接全景照片';

  @override
  String get cameraPermissionsRequiredMessage => '需要相机和麦克风权限。';

  @override
  String cameraErrorMessage(String error) {
    return '相机错误：$error';
  }

  @override
  String get cameraPhotoCaptureFailedMessage => '拍照失败';

  @override
  String get cameraRecordingFailedMessage => '录制失败';

  @override
  String cameraRecordingFailedWithReasonMessage(String error) {
    return '录制失败：$error';
  }

  @override
  String get cameraRecordingTooShortMessage => '录制时间过短，无法保存';

  @override
  String get cameraCouldNotSaveRecordingMessage => '无法保存录制内容';

  @override
  String get cameraCouldNotSaveCaptureMessage => '无法保存拍摄内容。内容仍然保留，可以重试。';

  @override
  String get cameraNotEnoughVaultSpaceMessage => '保险库空间不足。请释放一些空间后重试。';

  @override
  String cameraCouldNotSaveRecordingWithReasonMessage(String error) {
    return '无法保存录制内容：$error';
  }

  @override
  String get aboutApplicationSectionHeader => '应用程序';

  @override
  String get aboutTagline => '免费・开源・离线加密保险库';

  @override
  String get aboutVersionTitle => '版本';

  @override
  String aboutVersionSubtitle(String version) {
    return 'v$version';
  }

  @override
  String get aboutWhatsNewTitle => '新功能';

  @override
  String get aboutWhatsNewSubtitle => '查看最近的更改和版本说明';

  @override
  String get aboutPrivacySecurityTitle => '隐私与安全';

  @override
  String get aboutPrivacySecuritySubtitleDesktop => '无遥测，解密在内存中进行';

  @override
  String get aboutPrivacySheetSubtitleDesktop => '无遥测、内存解密以及系统仍可能保留的内容';

  @override
  String get aboutPrivacySecuritySubtitle => '无网络访问，解密在内存中进行';

  @override
  String get aboutSupportedFormatsSectionHeader => '支持的格式';

  @override
  String get aboutVeraCryptLuksTitle => 'VeraCrypt 与 LUKS1/2';

  @override
  String get aboutVeraCryptLuksSubtitle =>
      '标准卷与隐藏卷、自定义PIM、密钥文件、xts-plain64、Argon2id/i';

  @override
  String get aboutBitLockerTitle => 'BitLocker 与 BitLocker To Go';

  @override
  String get aboutBitLockerSubtitle => '支持用户密码及48位数字恢复密钥';

  @override
  String get aboutDirectoryVaultsTitle => '文件夹保险库';

  @override
  String get aboutDirectoryVaultsSubtitle =>
      'Cryptomator（v7/v8 SIV_GCM 与 SIV_CTRMAC）、gocryptfs（v2 AES-GCM、XChaCha20 与 AES-SIV）、CryFS（v0.10+，21 种密码）';

  @override
  String get aboutVhdTitle => '虚拟硬盘（VHD / VHDX）';

  @override
  String get aboutVhdSubtitle => '适用于固定及动态可扩展磁盘映像的BAT转换';

  @override
  String get aboutNativeCoreEngineSectionHeader => '原生核心引擎';

  @override
  String get aboutCompiledLibrariesTitle => '已编译的C++库';

  @override
  String get aboutCompiledLibrariesBody =>
      '• BoringSSL（ARMv8硬件加密与SHA-2）\n• libavif 与 libgav1（原生AVIF图像解码器）\n• libarchive v3.8.9（ZIP、7-Zip、RAR 与 TAR 归档引擎）\n• ChaN FatFs v4.0.4（FAT12/16/32 与 exFAT）\n• Tuxera NTFS-3G 与内置mkntfs\n• e2fsprogs v1.47.4 libext2fs（ext2/ext3/ext4）\n• Dislocker Virtual I/O（BitLocker FVE / To Go）\n• VeraCrypt 1.26.29（Twofish、Serpent、Camellia、Kuznyechik、Whirlpool、Streebog、BLAKE2s、Argon2id/i）\n• ZXing-C++ v3.1.1 （二维码扫描）\n• cJSON v1.7.18（LUKS2 与 Cryptomator 元数据）';

  @override
  String get aboutCommunitySectionHeader => '社区与开源';

  @override
  String get aboutReportIssueTitle => '报告问题';

  @override
  String get aboutReportIssueSubtitle => '发现了错误？在GitHub上提交issue';

  @override
  String get reportIssueSheetTitle => '报告问题';

  @override
  String get reportIssueSheetSubtitle => '选择最接近的选项——将打开预填好的GitHub表单';

  @override
  String get reportIssueBugTitle => '错误报告';

  @override
  String get reportIssueContainerTitle => '容器／保险库问题';

  @override
  String get reportIssueContainerSubtitle => '解锁、挂载或特定格式相关问题';

  @override
  String get reportIssueFeatureTitle => '功能请求';

  @override
  String get reportIssueOtherTitle => '其他问题';

  @override
  String get reportIssueOtherSubtitle => '浏览 GitHub 上的所有模板';

  @override
  String get aboutContributorsTitle => '贡献者';

  @override
  String get aboutContributorsSubtitle => '帮助构建VaultExplorer的人们';

  @override
  String get aboutLicensesTitle => '开源许可证';

  @override
  String get aboutLicensesSubtitle => '本应用使用的第三方库';

  @override
  String get aboutFooterMadeWithLove => '为隐私而用❤打造。';

  @override
  String aboutShareText(String url) {
    return 'VaultExplorer——一款适用于 Android 和桌面端的免费开源离线保险库应用。\n\n将密码、笔记和文件存储在加密容器（VeraCrypt、LUKS、BitLocker、Cryptomator、gocryptfs、CryFS）中。\n\n$url';
  }

  @override
  String get aboutShareLinkCopiedMessage => '可分享的链接已复制到剪贴板';

  @override
  String get aboutPrivacySheetTitle => '隐私与数据安全';

  @override
  String get aboutPrivacySheetSubtitle => '100%离线，基于本地内存的安全设计';

  @override
  String get privacyPointNoNetworkTitle => '无需网络访问';

  @override
  String get privacyPointNoNetworkBody =>
      'VaultExplorer不会请求android.permission.INTERNET权限，因此无法使用任何网络。';

  @override
  String get privacyPointNoNetworkBodyDesktop =>
      'VaultExplorer 没有分析或遥测功能。媒体播放通过此计算机上的仅本地连接传输到内置播放器，并由随机令牌保护。';

  @override
  String get privacyPointNoDiskLeaksBodyDesktop =>
      '解密和重新加密都在内存中进行。只有少数操作会在此计算机上留下可读数据：导出、在其他应用中打开文件，以及从压缩包内预览文件。压缩包预览使用只有您的账户才能打开的私有文件夹；当您锁定保险库或关闭应用时，该文件夹会被清空。对 CryFS 保险库的大规模编辑会保存在内存中或加密的临时文件中。';

  @override
  String get privacyPointSavedVaultsTitleDesktop => '已保存的保险库列表';

  @override
  String get privacyPointSavedVaultsBodyDesktop =>
      '您选择记住的保险库名称、路径和解锁方式保存在您账户本地应用数据文件夹中的加密文件里，而不是在“文档”或任何同步文件夹中。在设置中开启“不保存保险库列表”即可仅在内存中保留它们。旧版本曾将该列表未加密地存储在“文档”中；如果该文件夹会同步到云端，请删除其中的旧 containers_v2.json 文件。';

  @override
  String get privacyPointOsLimitsTitleDesktop => '系统仍可能保留的内容';

  @override
  String get privacyPointOsLimitsBodyDesktop =>
      '您导出、在其他应用中打开、挂载或复制到外部的任何内容都会脱离 VaultExplorer 的保护：接收应用可能会保留副本，您的操作系统也可能会保留最近文件列表、崩溃或内存转储以及安装痕迹。仅在确实需要时使用这些操作。';

  @override
  String get privacyPointNoDiskLeaksTitle => '在内存中解密';

  @override
  String get privacyPointNoDiskLeaksBody =>
      '解密和重新加密均在内存中完成。少数需要临时文件的操作（如录制视频或导出）会将其存放在应用的私有存储中，并在完成后用零覆盖。';

  @override
  String get privacyPointNoAnalyticsTitle => '无分析或遥测';

  @override
  String get privacyPointNoAnalyticsBody => '没有崩溃报告、使用情况跟踪或第三方SDK收集您或您设备的数据。';

  @override
  String get privacyPointKeystoreTitleDesktop => '密钥和凭据保留在系统凭据存储中';

  @override
  String get privacyPointKeystoreBodyDesktop =>
      '记住的密码和密钥通过操作系统的凭据保护机制（Windows DPAPI 或 Linux 密钥环）存储，而不是保存在 VaultExplorer 自己的文件中。';

  @override
  String get privacyPointKeystoreTitle => '密钥保留在Android Keystore中';

  @override
  String get privacyPointKeystoreBody =>
      '记住的密码、图案和缓存的派生密钥，使用Android Keystore中的密钥进行AES-GCM加密（支持时由硬件保护）。';

  @override
  String get privacyPointPosixTitle => 'POSIX加速与存储访问';

  @override
  String get privacyPointPosixBody => '文件夹保险库中的文件在可能时会被直接读写，绕过Android较慢的SAF层。';

  @override
  String get privacyPointScreenClipboardTitle => '屏幕与剪贴板保护';

  @override
  String get privacyPointScreenClipboardBody =>
      '阻止任务切换器预览，可选阻止截屏（FLAG_SECURE），并在窗口获得焦点时自动清理损坏的剪贴板内容。从项目保险库复制的密码在Android 13及以上版本中会被标记为敏感信息，若30秒内未使用则会自动清除。';

  @override
  String get privacyPointMaskModeTitle => '伪装模式';

  @override
  String get privacyPointMaskModeBody =>
      '可选择将应用伪装成可正常使用的本地文件管理器，并使用不同的图标和名称。长按标题2秒即可进入保险库。';

  @override
  String get privacyPointExternalLinksTitle => '外部链接在浏览器中打开';

  @override
  String get privacyPointExternalLinksBody => '链接会在默认浏览器中打开。';

  @override
  String get truncatedListingWarning => '正在显示前50,000个项目——此文件夹中还有更多文件。';

  @override
  String get masonryStyleLabel => '瀑布流布局';

  @override
  String get masonryStyleRows => '两端对齐的行';

  @override
  String get masonryStyleColumns => '列';

  @override
  String get gridCornerStyleLabel => '缩略图边角';

  @override
  String get gridCornerRoundedLabel => '圆角';

  @override
  String get gridCornerSquareLabel => '直角';

  @override
  String get gridSpacingLabel => '缩略图间距';

  @override
  String get gridSpacingNone => '无';

  @override
  String gridSpacingValue(int value) {
    return '$value dp';
  }

  @override
  String get thumbnailAutoSizeLabel => '匹配网格单元格大小';

  @override
  String thumbnailQualityAutoSummary(int quality) {
    return '自动尺寸 · $quality% 质量';
  }

  @override
  String thumbnailQualitySummary(int size, int quality) {
    return '$size像素 · $quality%质量';
  }

  @override
  String get toolbarLayoutSectionHeader => '工具栏布局';

  @override
  String get listViewOptionsSectionHeader => '列表视图选项';

  @override
  String get detailedListViewColumnsSectionHeader => '详细列表视图列';

  @override
  String get galleryGridViewSectionHeader => '图库网格视图';

  @override
  String get browserLayoutSectionHeader => '浏览器布局';

  @override
  String get mediaViewerSectionHeader => '媒体查看器';

  @override
  String get viewModeAction => '查看模式';

  @override
  String get sortAction => '排序';

  @override
  String get playMediaAction => '播放媒体';

  @override
  String get libraryTabAlbums => '专辑';

  @override
  String get libraryTabArtists => '艺术家';

  @override
  String get libraryTabGenres => '流派';

  @override
  String get libraryTabTracks => '曲目';

  @override
  String get libraryTabFolders => '文件夹';

  @override
  String get nowPlayingQueue => '播放队列';

  @override
  String get nowPlayingShuffle => '随机播放';

  @override
  String get nowPlayingRepeatOff => '关闭循环';

  @override
  String get nowPlayingRepeatAll => '全部循环';

  @override
  String get nowPlayingRepeatOne => '单曲循环';

  @override
  String get nowPlayingOpenViewer => '在媒体播放器中打开';

  @override
  String get nowPlayingCollapse => '最小化播放器';

  @override
  String libraryFolderCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个文件夹',
      one: '1 个文件夹',
    );
    return '$_temp0';
  }

  @override
  String get librarySearchHint => '搜索音乐';

  @override
  String libraryScanListing(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已找到 $count 个音频文件',
      one: '已找到 1 个音频文件',
    );
    return '正在扫描文件夹... $_temp0';
  }

  @override
  String libraryScanReading(int read, int total) {
    return '正在读取标签... $read / $total';
  }

  @override
  String get libraryScanStop => '停止';

  @override
  String get libraryEmptyTitle => '未找到音乐';

  @override
  String get libraryEmptyMessage => '此保险库中没有音频文件，或无法读取其所在文件夹。';

  @override
  String get libraryNoResults => '没有与搜索匹配的结果';

  @override
  String get libraryUnknownArtist => '未知艺术家';

  @override
  String get libraryUnknownAlbum => '未知专辑';

  @override
  String get libraryUnknownGenre => '未知流派';

  @override
  String get libraryVariousArtists => '群星';

  @override
  String libraryTrackCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 首曲目',
      one: '1 首曲目',
    );
    return '$_temp0';
  }

  @override
  String libraryAlbumCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 张专辑',
      one: '1 张专辑',
    );
    return '$_temp0';
  }

  @override
  String get libraryPlayAll => '播放';

  @override
  String get libraryShuffleAll => '随机播放';

  @override
  String get libraryMenuRescan => '扫描更改';

  @override
  String get libraryMenuRebuild => '重新读取所有标签';

  @override
  String get libraryMenuDeleteSaved => '删除已保存的索引';

  @override
  String get libraryMenuDeleteSavedDone => '已删除保存的索引';

  @override
  String get libraryIncompleteNote => '部分文件夹无法读取，因此已删除的文件可能仍会列出。';

  @override
  String libraryReadFailuresNote(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个文件无法读取',
      one: '1 个文件无法读取',
    );
    return '$_temp0';
  }

  @override
  String get librarySortTooltip => '排序';

  @override
  String get librarySortTitle => '标题';

  @override
  String get librarySortArtist => '艺术家';

  @override
  String get librarySortYear => '年份';

  @override
  String get librarySortRecentlyAdded => '最近添加';

  @override
  String get librarySortName => '名称';

  @override
  String get librarySortTrackCount => '曲目数量';

  @override
  String get librarySortLength => '时长';

  @override
  String get librarySortReverse => '倒序';

  @override
  String get musicModeAction => '音乐模式';

  @override
  String get musicModeMenuFolders => '音乐文件夹';

  @override
  String get musicModeMenuTurnOff => '关闭音乐模式';

  @override
  String get libraryStorageInVault => '索引保存在此保管库内';

  @override
  String get libraryStorageThisDevice => '索引加密保存在此设备上';

  @override
  String get musicScopeMessage => '选择音乐模式应包含的内容。';

  @override
  String get musicScopeAll => '此位置的全部内容';

  @override
  String get musicScopeAllHint => '检索所有文件夹。在大型存储位置上扫描可能较慢。';

  @override
  String get musicScopeChoose => '仅部分文件夹';

  @override
  String get musicScopeAddFolder => '添加文件夹';

  @override
  String get musicScopeNoFolders => '尚未选择文件夹';

  @override
  String get musicScopeStart => '开始';

  @override
  String get musicScopePickerAdd => '添加此文件夹';

  @override
  String get musicScopePickerEmpty => '此处没有子文件夹';

  @override
  String get musicScopePickerRoot => '顶级目录';

  @override
  String get musicScopeRemoveFolder => '移除文件夹';

  @override
  String libraryArtistCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 位艺术家',
      one: '1 位艺术家',
    );
    return '$_temp0';
  }

  @override
  String libraryGenreCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个流派',
      one: '1 个流派',
    );
    return '$_temp0';
  }

  @override
  String musicPlayPartialNote(num count, String source) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count首曲目',
      one: '1首曲目',
    );
    return '正在播放$source中的$_temp0。其余曲目位于其他位置。';
  }

  @override
  String get musicCoverChoose => '选择封面图片';

  @override
  String get musicCoverRemove => '移除自定义封面';

  @override
  String get musicCoverFailed => '无法将该图片用作封面';

  @override
  String get musicMiniPrevious => '上一首';

  @override
  String get musicMiniNext => '下一首';

  @override
  String get musicMiniPlay => '播放';

  @override
  String get musicMiniPause => '暂停';

  @override
  String get musicMiniStop => '停止播放';

  @override
  String containerSpaceSummary(String free, String total) {
    return '$free 可用 / $total';
  }

  @override
  String volMountedSummary(int volId) {
    return '卷$volId · 已挂载';
  }

  @override
  String driveUsableCapacity(int mb) {
    return '驱动器可用容量：$mb MB。不得超过此容量。';
  }

  @override
  String get unlockMethodManualPassword => '手动密码';

  @override
  String get unlockMethodRememberPassword => '记住密码';

  @override
  String get unlockMethodBiometrics => '生物识别解锁';

  @override
  String get unlockMethodPattern => '图案解锁';

  @override
  String get unlockMethodPin => 'PIN解锁';

  @override
  String get unlockMethodSubtitlePassword => '每次都输入密码';

  @override
  String get unlockMethodSubtitleRememberPassword => '安全存储在Android Keystore中';

  @override
  String get unlockMethodSubtitleBiometrics => '使用指纹或面容解锁';

  @override
  String get unlockMethodSubtitlePattern => '绘制图案以解锁';

  @override
  String get unlockMethodSubtitlePin => '输入PIN以解锁';

  @override
  String get videoDecoderUnavailableError => '视频解码器不可用——硬件编解码器争用';

  @override
  String get mediaStreamInitFailedError => '媒体流初始化失败';

  @override
  String get invalidAvifImage => '无效的AVIF图像';

  @override
  String get verbImport => '导入';

  @override
  String get verbImported => '已导入';

  @override
  String get verbExported => '已导出';

  @override
  String get verbMoved => '已移动';

  @override
  String get verbCopied => '已复制';

  @override
  String get verbDeleted => '已删除';

  @override
  String get verbImporting => '正在导入';

  @override
  String get verbExporting => '正在导出';

  @override
  String get verbMoving => '正在移动';

  @override
  String get verbCopying => '正在复制';

  @override
  String get verbDeleting => '正在删除';

  @override
  String fileOpItemsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count个项目',
    );
    return '$_temp0';
  }

  @override
  String fileOpSummaryCount(num count, String verb) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count个项目已$verb',
    );
    return '$_temp0';
  }

  @override
  String fileOpSummarySkipped(num count) {
    return '已跳过$count个';
  }

  @override
  String fileOpSummaryFailed(num count) {
    return '$count个失败';
  }

  @override
  String get statusCancelled => '已取消';

  @override
  String get statusFailed => '失败';

  @override
  String get statusCompleted => '已完成';

  @override
  String get fileOpCheckingSpace => '正在检查可用空间…';

  @override
  String get fileOpResolvingConflicts => '正在解决冲突…';

  @override
  String fileOpNotEnoughSpace(String required, String free) {
    return '空间不足——需要$required，仅剩$free可用';
  }

  @override
  String get fileOpMoveFailed => '移动失败';

  @override
  String get fileOpCopyFailed => '复制失败';

  @override
  String get fileOpDeleteFailed => '删除失败';

  @override
  String get fileOpDiskFull => '磁盘已满';

  @override
  String get fileOpImporting => '正在导入…';

  @override
  String get fileOpExporting => '正在导出…';

  @override
  String fileOpImportingName(String name) {
    return '正在导入$name…';
  }

  @override
  String fileOpExportingName(String name) {
    return '正在导出 $name…';
  }

  @override
  String fileOpMovingName(String name) {
    return '正在移动$name…';
  }

  @override
  String fileOpCopyingName(String name) {
    return '正在复制$name…';
  }

  @override
  String get fileOpDeleting => '正在删除…';

  @override
  String fileOpDeletingName(String name) {
    return '正在删除$name…';
  }

  @override
  String fileOpDeletedSoFar(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已移除$count个项目',
    );
    return '$_temp0';
  }

  @override
  String get searchInSubfoldersHint => '搜索所有子文件夹…';

  @override
  String get deepSearchEnabledTooltip => '正在搜索子文件夹——点击以仅搜索当前文件夹';

  @override
  String get deepSearchDisabledTooltip => '正在搜索当前文件夹——点击以搜索子文件夹';

  @override
  String get filterAction => '筛选';

  @override
  String get bookmarkAction => '收藏';

  @override
  String get unbookmarkAction => '取消收藏';

  @override
  String get bookmarkSelectedAction => '收藏所选项';

  @override
  String get unbookmarkSelectedAction => '取消收藏所选项';

  @override
  String bookmarkedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已收藏$count个项目',
    );
    return '$_temp0';
  }

  @override
  String unbookmarkedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已取消收藏$count个项目',
    );
    return '$_temp0';
  }

  @override
  String get showBookmarkBarLabel => '显示收藏栏';

  @override
  String get showBookmarkBarDesc => '在收藏栏或侧边栏中显示已收藏的项目';

  @override
  String get bookmarkBarSectionHeader => '收藏栏';

  @override
  String get noBookmarksYet => '尚未收藏任何项目';

  @override
  String get reorderBookmarksTitle => '重新排列收藏项';

  @override
  String get drawerBookmarksSectionTitle => '收藏';

  @override
  String get openAction => '打开';

  @override
  String get bookmarkTargetMissing => '收藏的项目已不存在';

  @override
  String get navBarVaultsLabel => '保险库';

  @override
  String get navBarToolsLabel => '工具';

  @override
  String get toolsSearchHint => '搜索工具…';

  @override
  String get toolsSectionContainerUtilities => '容器实用工具';

  @override
  String get toolsSectionFileCryptography => '文件加密';

  @override
  String get toolsSectionStorageDiagnostics => '存储与诊断';

  @override
  String get toolContainerSplitterTitle => '拆分与合并';

  @override
  String get toolContainerSplitterSubtitle => '将容器拆分为多个块，或重新合并它们';

  @override
  String get toolContainerRepairTitle => '检查与修复';

  @override
  String get toolContainerRepairSubtitle => '诊断头部或文件系统问题';

  @override
  String get toolSingleFileCryptoTitle => '加密/解密文件';

  @override
  String get toolSingleFileCryptoSubtitle => '无需完整容器即可保护一个或多个文件';

  @override
  String get toolStorageAnalyzerTitle => '存储分析器';

  @override
  String get toolStorageAnalyzerSubtitle => '查看本地存储或已挂载保险库中哪些内容占用了空间。';

  @override
  String get toolDuplicateFinderTitle => '重复文件查找器';

  @override
  String get toolDuplicateFinderSubtitle => '查找并删除字节完全相同的重复文件以回收空间';

  @override
  String get toolHashVerifierTitle => '文件校验和与哈希验证器';

  @override
  String get toolHashVerifierSubtitle => '使用MD5/SHA校验和验证大文件未损坏';

  @override
  String get hashVerifierModeCompute => '计算';

  @override
  String get hashVerifierModeVerify => '验证';

  @override
  String get hashVerifierSelectSourceTitle => '选择文件来源';

  @override
  String get hashVerifierAlgorithmsLabel => '算法';

  @override
  String get hashVerifierNoAlgorithmSelected => '请至少选择一种算法';

  @override
  String get hashVerifierFilesLabel => '待哈希的文件';

  @override
  String hashVerifierComputeButton(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '计算$count个哈希值',
    );
    return '$_temp0';
  }

  @override
  String hashVerifierBatchProgressLabel(Object current, Object total) {
    return '文件 $current/$total';
  }

  @override
  String get hashVerifierCancelledMessage => '已取消。';

  @override
  String hashVerifierComputeErrorsMessage(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count个文件哈希计算失败',
    );
    return '$_temp0';
  }

  @override
  String get hashVerifierCopiedMessage => '已复制到剪贴板';

  @override
  String get hashVerifierExportManifestButton => '导出为清单文件';

  @override
  String get hashVerifierExportAlgorithmLabel => '清单算法';

  @override
  String hashVerifierExportSuccessMessage(Object path) {
    return '已保存到$path';
  }

  @override
  String hashVerifierExportFailedMessage(Object error) {
    return '导出失败：$error';
  }

  @override
  String get hashVerifierLoadManifestButton => '加载清单文件';

  @override
  String get hashVerifierChangeManifestButton => '更改';

  @override
  String get hashVerifierManifestLabel => '清单文件';

  @override
  String hashVerifierManifestEntryCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count个条目',
    );
    return '$_temp0';
  }

  @override
  String get hashVerifierAutoAddFolderButton => '添加此文件夹中的所有文件';

  @override
  String get hashVerifierAddFilesToVerifyButton => '添加待验证文件';

  @override
  String get hashVerifierVerifyAllButton => '全部验证';

  @override
  String hashVerifierVerifyProgressLabel(Object current, Object total) {
    return '正在验证文件 $current/$total';
  }

  @override
  String hashVerifierSummaryMessage(
    Object ok,
    Object mismatch,
    Object missing,
  ) {
    return '匹配$ok个，不匹配$mismatch个，缺失$missing个';
  }

  @override
  String get hashVerifierStatusMatch => '匹配';

  @override
  String get hashVerifierStatusMismatch => '不匹配';

  @override
  String get hashVerifierStatusMissing => '文件未添加';

  @override
  String get hashVerifierStatusPending => '尚未验证';

  @override
  String get hashVerifierExpectedLabel => '预期值';

  @override
  String get hashVerifierActualLabel => '实际值';

  @override
  String hashVerifierExtraFilesLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '有$count个未列入清单的额外文件',
    );
    return '$_temp0';
  }

  @override
  String get hashVerifierNoManifestLoadedMessage => '加载清单文件以开始';

  @override
  String get hashVerifierManifestParseEmptyMessage => '此文件中未找到任何校验和条目';

  @override
  String hashVerifierLoadManifestFailedMessage(Object error) {
    return '无法读取清单文件：$error';
  }

  @override
  String hashVerifierAutoAddedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已从保险库文件夹添加$count个文件',
    );
    return '$_temp0';
  }

  @override
  String get hashVerifierModeVault => '保险库';

  @override
  String get hashVerifierVaultPickerLabel => '保险库';

  @override
  String get hashVerifierVaultNoVaultsMessage => '当前没有已挂载的保险库';

  @override
  String get hashVerifierCheckEntireVaultButton => '检查整个保险库';

  @override
  String get hashVerifierVaultScanningLabel => '正在扫描保险库…';

  @override
  String hashVerifierVaultFilesDiscoveredLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已发现$count个文件',
    );
    return '$_temp0';
  }

  @override
  String get hashVerifierVaultConfirmTitle => '检查整个保险库？';

  @override
  String hashVerifierVaultConfirmFilesLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count个文件',
    );
    return '$_temp0';
  }

  @override
  String get hashVerifierVaultStartButton => '开始检查';

  @override
  String hashVerifierVaultHashingProgressLabel(Object current, Object total) {
    return '正在检查 $current / $total';
  }

  @override
  String get hashVerifierVaultCompleteTitle => '保险库检查完成';

  @override
  String hashVerifierVaultCompleteFilesLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已检查$count个文件',
    );
    return '$_temp0';
  }

  @override
  String hashVerifierVaultCompleteBytesLabel(Object size) {
    return '已处理$size';
  }

  @override
  String hashVerifierVaultCompleteSucceededLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count个成功',
    );
    return '$_temp0';
  }

  @override
  String hashVerifierVaultCompleteFailedLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count个失败',
    );
    return '$_temp0';
  }

  @override
  String hashVerifierVaultElapsedLabel(Object time) {
    return '已用时间：$time';
  }

  @override
  String get hashVerifierVaultCancelledMessage => '保险库检查已取消。';

  @override
  String hashVerifierVaultFailedMessage(Object error) {
    return '保险库检查失败：$error';
  }

  @override
  String get hashVerifierVaultNewCheckButton => '新检查';

  @override
  String get hashVerifierVaultActionComputeTitle => '计算整个保险库';

  @override
  String get hashVerifierVaultActionVerifyTitle => '验证整个保险库';

  @override
  String get hashVerifierVaultVerifyRequiresVaultManifestMessage =>
      '验证整个保险库需要来自保险库内部的清单。';

  @override
  String get duplicateFinderTargetLabel => '目标保险库';

  @override
  String get duplicateFinderTargetAllVaults => '所有已打开的保险库';

  @override
  String get duplicateFinderStartScan => '开始扫描';

  @override
  String get duplicateFinderCancelScan => '取消扫描';

  @override
  String get duplicateFinderRescan => '重新扫描';

  @override
  String get duplicateFinderScanningStage1 => '第1阶段：正在索引并按大小分组...';

  @override
  String get duplicateFinderScanningStage2 => '第2阶段：正在检查部分文件头...';

  @override
  String get duplicateFinderScanningStage3 => '第3阶段：正在验证完整字节哈希...';

  @override
  String get duplicateFinderNoDuplicatesTitle => '未找到重复文件';

  @override
  String get duplicateFinderNoDuplicatesMessage => '没有重复项——所有已扫描的文件都是唯一的。';

  @override
  String get duplicateFinderSelectRedundant => '选择冗余项';

  @override
  String get duplicateFinderSelectAll => '全选';

  @override
  String get duplicateFinderOriginalLabel => '原始文件';

  @override
  String get duplicateFinderDuplicateLabel => '重复项';

  @override
  String get duplicateFinderConfirmDeleteTitle => '删除重复文件？';

  @override
  String get duplicateFinderSearchHint => '按文件名或路径搜索重复项...';

  @override
  String get toolNotImplementedYetMessage => '暂不可用——将在后续更新中推出。';

  @override
  String get splitJoinModeSplit => '拆分';

  @override
  String get splitJoinModeJoin => '合并';

  @override
  String get splitSourceFileLabel => '源文件';

  @override
  String get splitChunkSizeLabel => '分块大小';

  @override
  String get splitChunkSizeCustomLabel => '自定义大小（MB）';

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
  String get splitChunkSizeCustom => '自定义';

  @override
  String get splitContainerButton => '拆分容器';

  @override
  String get joinFirstPartLabel => '第一部分';

  @override
  String get joinOutputFileNameLabel => '输出文件名';

  @override
  String get joinContainerButton => '合并文件';

  @override
  String get chooseFileButton => '选择文件';

  @override
  String get chooseFolderButton => '选择文件夹';

  @override
  String get noFileSelectedLabel => '未选择文件';

  @override
  String get noFolderSelectedLabel => '未选择文件夹';

  @override
  String splitJoinOperationProgress(String done, String total) {
    return '$done / $total';
  }

  @override
  String get splitContainerSuccessMessage => '容器拆分成功';

  @override
  String get joinContainerSuccessMessage => '文件合并成功';

  @override
  String get cryptoDirectionEncrypt => '加密';

  @override
  String get cryptoDirectionDecrypt => '解密';

  @override
  String get singleFileCryptoInputFileLabel => '输入文件';

  @override
  String get singleFileCryptoCipherLabel => '加密算法';

  @override
  String get singleFileCryptoDeleteOriginalLabel => '加密后删除原始文件';

  @override
  String get agePassphraseOnly => 'age 文件仅由密码短语保护，无法使用密钥文件。';

  @override
  String get ageNotPassphraseError => '此 age 文件是用公钥而非密码短语加密的，无法在此打开。';

  @override
  String get ageWorkFactorError => '此 age 文件的密码工作因子超出了本应用支持的范围。';

  @override
  String get qrBackupButton => '纸质备份（QR / PDF）';

  @override
  String get qrBackupTitle => '纸质备份';

  @override
  String get qrBackupHint => '此二维码只包含加密后的文件，不包含密码短语。请保存或打印，并将密码短语另行保管。';

  @override
  String get qrBackupFailedError => '无法生成二维码。二维码最多约可容纳 1.9 KiB，文件可能过大。';

  @override
  String get qrNotAgeError => '该二维码不包含 age 文件。';

  @override
  String get cryptoAddTextButton => '添加文本';

  @override
  String get cryptoPasteTextButton => '粘贴文本';

  @override
  String get cryptoTextFieldLabel => '要加密的文本';

  @override
  String get cryptoPasteFieldLabel => '已加密的文本';

  @override
  String get cryptoTextNameLabel => '名称';

  @override
  String get cryptoRemoveTextTooltip => '移除文本';

  @override
  String get cryptoTextMemoryNote => '仅保留在内存中，只保存加密后的结果。';

  @override
  String cryptoItemsSelectedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已选择$count项',
    );
    return '$_temp0';
  }

  @override
  String get cryptoEncryptTextButton => '加密文本';

  @override
  String get cryptoDecryptTextButton => '解密文本';

  @override
  String cryptoEncryptItemsButton(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '加密$count项',
    );
    return '$_temp0';
  }

  @override
  String cryptoDecryptItemsButton(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '解密$count项',
    );
    return '$_temp0';
  }

  @override
  String get cryptoShowOnScreenLabel => '仅在屏幕上显示，不保存';

  @override
  String get cryptoDecryptAndShowButton => '解密并显示';

  @override
  String get cryptoEmptyTextError => '请先输入或粘贴文本。';

  @override
  String get cryptoNotArmoredError => '这不是完整的 age 文本块。请包含 BEGIN 行和 END 行。';

  @override
  String get cryptoViewTooLargeError => '内容过大，无法在屏幕上显示。请关闭“仅在屏幕上显示”以保存为文件。';

  @override
  String get cryptoCopiedMessage => '已复制';

  @override
  String cryptoPaperSizeFits(Object size, Object max) {
    return '$size / $max 字节：可制作纸质备份';
  }

  @override
  String cryptoPaperSizeOver(Object size, Object max) {
    return '$size / $max 字节：超出纸质备份的长度';
  }

  @override
  String get cryptoCipherNoteVxenc => '只能用 VaultExplorer 打开，可使用密钥文件。';

  @override
  String get cryptoCipherNoteAesCrypt =>
      'AES Crypt 格式（.aes）。未使用密钥文件时，其他 AES Crypt 应用也能打开。';

  @override
  String get cryptoCipherNoteAge =>
      '标准 age 格式：也可用 age、rage 等 age 工具打开，并可打印为纸质备份。';

  @override
  String get paperBackupTitleLabel => '标题';

  @override
  String get paperBackupNotesLabel => '备注';

  @override
  String get paperBackupClearTextWarning => '标题和备注以明文打印。请勿在其中填写秘密内容或密码短语。';

  @override
  String get paperBackupDefaultTitle => '加密文本备份';

  @override
  String get paperBackupCopyText => '复制文本';

  @override
  String get paperBackupSaveImage => '保存 PNG';

  @override
  String get paperBackupSavePdf => '保存 PDF';

  @override
  String get paperBackupPdfSaved => 'PDF 已保存';

  @override
  String get paperBackupInstructions =>
      '恢复方法：用 VaultExplorer 扫描二维码（解密 → 扫描二维码），或将下面的文本块按打印内容原样输入到文本文件中。在 VaultExplorer 中用密码短语打开，或使用 age 工具：age -d backup.age';

  @override
  String singleFileCryptoEncryptButton(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '加密$count个文件',
    );
    return '$_temp0';
  }

  @override
  String singleFileCryptoDecryptButton(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '解密$count个文件',
    );
    return '$_temp0';
  }

  @override
  String singleFileCryptoSuccessMessage(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '完成——已处理$count个文件',
    );
    return '$_temp0';
  }

  @override
  String singleFileCryptoPartialFailureMessage(
    Object succeeded,
    Object total,
    Object failed,
  ) {
    return '$total个文件中已处理$succeeded个——$failed个失败';
  }

  @override
  String get singleFileCryptoAddFilesButton => '添加文件';

  @override
  String get singleFileCryptoClearFilesButton => '清除';

  @override
  String singleFileCryptoFilesQueuedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已选择$count个文件',
    );
    return '$_temp0';
  }

  @override
  String singleFileCryptoBatchProgressLabel(Object current, Object total) {
    return '文件 $current/$total';
  }

  @override
  String get repairTargetStepTitle => '选择目标';

  @override
  String get repairTargetUnmountedFileOption => '未挂载的文件';

  @override
  String get repairTargetUnmountedFileSubtitle => '在您尚未打开的容器上恢复备份头';

  @override
  String get repairTargetMountedVolumeSubtitle => '对已打开的保险库运行文件系统检查';

  @override
  String get repairNoMountedVolumes => '当前没有已挂载的保险库';

  @override
  String get repairScanButton => '运行诊断扫描';

  @override
  String get repairDiagnosisHealthy => '未发现问题';

  @override
  String get repairDiagnosisHeaderCorrupted => '头部已损坏';

  @override
  String get repairDiagnosisFilesystemDirty => '文件系统不干净／未正常卸载';

  @override
  String get repairRestoreBackupHeaderButton => '恢复备份头';

  @override
  String get repairRunFilesystemCheckButton => '运行文件系统检查与修复';

  @override
  String get repairActionSucceededMessage => '修复已成功完成';

  @override
  String get repairActionFailedMessage => '修复操作未成功';

  @override
  String get storageAnalyzerTargetLabel => '卷';

  @override
  String get storageAnalyzerNoTargetsTitle => '没有可分析的内容';

  @override
  String get storageAnalyzerNoTargetsMessage => '请先打开本地存储或挂载保险库。';

  @override
  String storageAnalyzerUsedOfTotal(String used, String total) {
    return '已用$used，共$total';
  }

  @override
  String get storageAnalyzerBreakdownHeader => '按文件类型';

  @override
  String get storageAnalyzerScanningMessage => '正在扫描卷…';

  @override
  String storageAnalyzerScanTruncatedNotice(String count) {
    return '已扫描$count个文件后停止——结果可能不完整。';
  }

  @override
  String get storageAnalyzerNoFilesFound => '未找到文件';

  @override
  String get storageCategoryImages => '图片';

  @override
  String get storageCategoryVideos => '视频';

  @override
  String get storageCategoryAudio => '音频';

  @override
  String get storageCategoryArchives => '压缩包';

  @override
  String get storageAnalyzerTabMap => '分布图';

  @override
  String get storageAnalyzerTabFolders => '文件夹';

  @override
  String get storageAnalyzerTabTypes => '类型';

  @override
  String get storageAnalyzerTabCleanup => '清理';

  @override
  String storageAnalyzerFreeSpace(String free) {
    return '剩余 $free';
  }

  @override
  String storageAnalyzerFileCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个文件',
    );
    return '$_temp0';
  }

  @override
  String storageAnalyzerItemCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个项目',
    );
    return '$_temp0';
  }

  @override
  String storageAnalyzerContentSize(String size) {
    return '保管库内容：$size';
  }

  @override
  String storageAnalyzerScanProgress(String files, String size) {
    return '已扫描 $files 个文件 · $size';
  }

  @override
  String get storageAnalyzerPartialNotice => '部分文件夹未能完整读取，因此总计可能偏低。';

  @override
  String get storageAnalyzerStaleNotice => '此卷在扫描后已被修改。';

  @override
  String get storageAnalyzerUpOneLevel => '返回上一级';

  @override
  String get storageAnalyzerEmptyFolder => '此文件夹为空。';

  @override
  String get storageAnalyzerMapHint => '点击文件夹以打开，长按可进行选择。';

  @override
  String get storageAnalyzerSortFiles => '文件数量';

  @override
  String get storageAnalyzerAllTypes => '所有类型';

  @override
  String storageAnalyzerLargestOfType(String type) {
    return '最大文件 · $type';
  }

  @override
  String get storageAnalyzerCleanupHeader => '建议';

  @override
  String get storageAnalyzerCleanupLarge => '大文件';

  @override
  String get storageAnalyzerCleanupStale => '超过一年未修改';

  @override
  String get storageAnalyzerCleanupTemp => '临时文件与垃圾文件';

  @override
  String get storageAnalyzerCleanupEmpty => '空文件夹';

  @override
  String get storageAnalyzerCleanupReview => '查看';

  @override
  String get storageAnalyzerCleanupNothing => '没有需要清理的内容，此卷井井有条。';

  @override
  String get storageAnalyzerBiggestFiles => '最大的文件';

  @override
  String get storageAnalyzerBiggestFilesSubtitle => '浏览此卷中体积最大的文件';

  @override
  String get storageAnalyzerAllSuggestions => '所有建议';

  @override
  String storageAnalyzerSelectedSummary(int count, String size) {
    return '已选 $count 项 · $size';
  }

  @override
  String storageAnalyzerDeleteFilesMessage(String size) {
    return '将永久删除所选项目并释放 $size。无法撤销。';
  }

  @override
  String storageAnalyzerDeleteFoldersMessage(String files, String size) {
    return '将永久删除所选项目（含文件夹内容共$files个文件）并释放 $size。无法撤销。';
  }

  @override
  String storageAnalyzerDeleteDone(String size) {
    return '已释放 $size';
  }

  @override
  String storageAnalyzerDeletePartial(
    String deleted,
    String failed,
    String size,
  ) {
    return '已删除 $deleted 项，但有 $failed 项无法删除。已释放 $size。';
  }

  @override
  String get storageAnalyzerDeleteNone => '未删除任何内容。';

  @override
  String get storageAnalyzerDeleteError => '无法删除所选项目。';

  @override
  String get storageAnalyzerRescanFolder => '重新扫描此文件夹';

  @override
  String get storageAnalyzerSelectAction => '选择';

  @override
  String get storageAnalyzerSelectAllHere => '选择此文件夹中的全部项目';

  @override
  String get storageAnalyzerOpenFolder => '打开文件夹';

  @override
  String get keyfilePassphraseGeneratorTitle => '密钥文件与密码短语生成器';

  @override
  String get keyfilePassphraseGeneratorSubtitle =>
      '生成Diceware密码短语、自定义密码和高熵密钥文件';

  @override
  String get tabPassphrase => '密码短语';

  @override
  String get tabKeyfile => '密钥文件';

  @override
  String get modeDiceware => 'Diceware密码短语';

  @override
  String get modeCustomPassword => '自定义密码';

  @override
  String get keyfileTypeBinary => '二进制密钥文件（.key）';

  @override
  String get keyfileTypeImage => '噪点图像密钥文件（.png）';

  @override
  String get copyPassphraseSuccess => '密码短语已复制到安全剪贴板';

  @override
  String get copyFingerprintSuccess => 'SHA-256指纹已复制到剪贴板';

  @override
  String get saveKeyfileToVault => '保存到已挂载的保险库';

  @override
  String get exportKeyfileToStorage => '导出到设备存储';

  @override
  String get keyfileNoOpenVaultsMessage => '没有可用的已打开保险库。请先挂载一个保险库。';

  @override
  String get keyfileSelectDestinationVaultTitle => '选择目标保险库';

  @override
  String keyfileVolumeIdLabel(Object volId) {
    return '卷ID：$volId';
  }

  @override
  String keyfileExportSuccessMessage(Object path) {
    return '密钥文件已导出到$path';
  }

  @override
  String keyfileSavedToVaultMessage(Object vaultName, Object path) {
    return '密钥文件已保存到$vaultName：$path';
  }

  @override
  String get keyfileWriteFailedMessage => '无法将密钥文件写入保险库';

  @override
  String keyfileSaveErrorMessage(Object error) {
    return '保存到保险库时出错：$error';
  }

  @override
  String get passphraseGeneratedSecretLabel => '生成的密钥';

  @override
  String get copyToClipboardTooltip => '复制到剪贴板';

  @override
  String get generateNewTooltip => '重新生成';

  @override
  String get passphraseStrengthWeak => '弱';

  @override
  String get passphraseStrengthGood => '良好';

  @override
  String get passphraseStrengthStrong => '强';

  @override
  String get passphraseStrengthUnbreakable => '无法破解';

  @override
  String get passphraseCrackTimeInstant => '小于1秒';

  @override
  String get passphraseCrackTimeShort => '几天/几个月';

  @override
  String get passphraseCrackTimeCenturies => '数个世纪';

  @override
  String get passphraseCrackTimeMillionsOfYears => '数百万年';

  @override
  String passphraseStrengthLabel(Object label) {
    return '强度：$label';
  }

  @override
  String passphraseEntropyBitsLabel(Object bits) {
    return '熵值$bits位';
  }

  @override
  String passphraseCrackTimeLabel(Object crackTime) {
    return '预计破解时间：$crackTime';
  }

  @override
  String get dicewareOptionsTitle => 'EFF Diceware选项';

  @override
  String dicewareWordCountLabel(Object count) {
    return '单词数：$count个';
  }

  @override
  String dicewareWordCountBitsLabel(Object bits) {
    return '$bits位';
  }

  @override
  String dicewareWordCountSliderLabel(Object count) {
    return '$count个单词';
  }

  @override
  String get dicewareWordSeparatorLabel => '单词分隔符';

  @override
  String get dicewareSeparatorHyphen => '连字符（-）';

  @override
  String get dicewareSeparatorSpace => '空格（ ）';

  @override
  String get dicewareSeparatorUnderscore => '下划线（_）';

  @override
  String get dicewareSeparatorDot => '点（.）';

  @override
  String get dicewareSeparatorSlash => '斜杠（/）';

  @override
  String get dicewareWordCasingLabel => '单词大小写';

  @override
  String get dicewareCasingLowercase => '小写';

  @override
  String get dicewareCasingTitleCase => '首字母大写';

  @override
  String get dicewareCasingUppercase => '大写';

  @override
  String get dicewareAppendDigitLabel => '附加随机数字（0-9）';

  @override
  String get dicewareAppendSymbolLabel => '附加随机符号（!@#\$%）';

  @override
  String get customPasswordOptionsTitle => '自定义密码选项';

  @override
  String customPasswordLengthLabel(Object length) {
    return '长度：$length个字符';
  }

  @override
  String customPasswordLengthSliderLabel(Object length) {
    return '$length个字符';
  }

  @override
  String get customPasswordUppercaseLabel => '大写字母（A-Z）';

  @override
  String get customPasswordLowercaseLabel => '小写字母（a-z）';

  @override
  String get customPasswordNumbersLabel => '数字（0-9）';

  @override
  String get customPasswordSymbolsLabel => '符号（!@#\$%^&*）';

  @override
  String get customPasswordExcludeAmbiguousLabel => '排除易混淆字符（1、l、I、0、O）';

  @override
  String get keyfileBinarySizeTitle => '二进制密钥文件大小';

  @override
  String get keyfileImageResolutionTitle => '噪点图像分辨率';

  @override
  String get keyfilePresetBytes64 => '64字节（VeraCrypt标准）';

  @override
  String get keyfilePresetBytes256 => '256字节';

  @override
  String get keyfilePresetBytes2048 => '2 KB';

  @override
  String get keyfilePresetBytes64kb => '64 KB';

  @override
  String get keyfilePresetBytes1mb => '1 MB（最大限制）';

  @override
  String get keyfilePresetRes64 => '64×64像素（约16 KB）';

  @override
  String get keyfilePresetRes256 => '256×256像素（约256 KB）';

  @override
  String get keyfilePresetRes512 => '512×512像素（约1 MB）';

  @override
  String get keyfileGenerateNewTooltip => '生成新密钥文件';

  @override
  String keyfileSizeLabel(Object size) {
    return '大小：$size';
  }

  @override
  String get keyfileFingerprintLabel => 'SHA-256指纹';

  @override
  String get keyfileCopyFingerprintTooltip => '复制指纹';

  @override
  String get duplicateFinderNoVaultsTitle => '没有已挂载的保险库';

  @override
  String get duplicateFinderNoVaultsMessage => '至少挂载一个保险库才能扫描重复文件。';

  @override
  String duplicateFinderConfirmDeleteMessage(Object count, Object size) {
    return '要从保险库中永久删除$count个重复文件（$size）吗？无法撤销。';
  }

  @override
  String get duplicateFinderDeletePermanentlyButton => '永久删除';

  @override
  String duplicateFinderDeleteSuccessMessage(Object count) {
    return '已成功删除$count个重复文件。';
  }

  @override
  String get duplicateFinderIntroTitle => '三阶段字节级完全匹配查找';

  @override
  String get duplicateFinderStagesDescription =>
      '• 第1阶段：按大小分组（即时元数据扫描）\n• 第2阶段：部分文件头检查（16 KB SHA-256文件头）\n• 第3阶段：完整哈希验证（精确的SHA-256字节匹配）';

  @override
  String get duplicateFinderScanningVaultFallback => '正在扫描保险库...';

  @override
  String duplicateFinderProcessingFileLabel(Object fileName) {
    return '正在处理：$fileName';
  }

  @override
  String duplicateFinderScanStatsLabel(
    Object scanned,
    Object groups,
    Object saved,
  ) {
    return '已扫描文件：$scanned | 发现重复：$groups组（$saved）';
  }

  @override
  String duplicateFinderGroupsFoundLabel(Object count) {
    return '发现$count个重复组';
  }

  @override
  String duplicateFinderGroupsSummaryLabel(Object copies, Object saved) {
    return '发现$copies份副本 • 可节省$saved存储空间';
  }

  @override
  String duplicateFinderVaultsSelectedLabel(Object count) {
    return '已选择$count个保险库';
  }

  @override
  String duplicateFinderGroupTitleLabel(
    Object groupIndex,
    Object size,
    Object count,
  ) {
    return '第$groupIndex组：$size（发现$count份副本）';
  }

  @override
  String duplicateFinderRecoverableSpaceLabel(Object size) {
    return '可恢复空间：$size';
  }

  @override
  String get duplicateFinderPreviewFileTooltip => '预览文件';

  @override
  String duplicateFinderPreviewFailedMessage(Object fileName) {
    return '无法打开$fileName的文件预览';
  }

  @override
  String duplicateFinderPreviewErrorMessage(Object error) {
    return '预览文件时出错：$error';
  }

  @override
  String duplicateFinderFilesSelectedLabel(Object count) {
    return '已选择$count个文件';
  }

  @override
  String duplicateFinderBytesToBeFreedLabel(Object size) {
    return '将释放$size';
  }

  @override
  String duplicateFinderDeleteSelectedButton(Object count) {
    return '删除所选（$count）';
  }

  @override
  String get vaultBrowserRootFolderLabel => '根文件夹';

  @override
  String vaultFilePickerTitle(Object vaultName) {
    return '选择文件（$vaultName）';
  }

  @override
  String get vaultFilePickerEmptyMessage => '文件夹为空';

  @override
  String vaultFilePickerConfirmButton(Object count) {
    return '选择$count个文件';
  }

  @override
  String vaultFolderPickerTitle(Object vaultName) {
    return '选择文件夹（$vaultName）';
  }

  @override
  String get vaultFolderPickerEmptyMessage => '此处没有子文件夹';

  @override
  String get vaultFolderPickerConfirmRootButton => '选择根文件夹';

  @override
  String vaultFolderPickerConfirmNamedButton(Object folderName) {
    return '选择“$folderName”';
  }

  @override
  String get singleFileCryptoSelectInputTitle => '选择输入文件';

  @override
  String get singleFileCryptoFromDeviceTitle => '从设备存储';

  @override
  String get singleFileCryptoFromDeviceSubtitle => '使用系统文件选择器从设备中选取文件';

  @override
  String get singleFileCryptoFromVaultTitle => '从已挂载的保险库';

  @override
  String get singleFileCryptoFromVaultSubtitle => '从已打开的加密容器中选取文件';

  @override
  String get singleFileCryptoSelectDestinationTitle => '选择目标文件夹';

  @override
  String get singleFileCryptoDeviceFolderTitle => '设备存储文件夹';

  @override
  String get singleFileCryptoDeviceFolderSubtitle => '将输出保存到设备存储中的文件夹';

  @override
  String get singleFileCryptoVaultFolderTitle => '已挂载的保险库文件夹';

  @override
  String get singleFileCryptoVaultFolderSubtitle => '将输出保存在已打开的加密容器内';

  @override
  String get toolsSectionBackupSync => '备份与同步';

  @override
  String get toolVaultSyncTitle => '保险库同步';

  @override
  String get toolVaultSyncSubtitle => '比较两个保险库并复制缺失或更新的内容';

  @override
  String get vaultSyncTapToSelect => '点击选择保险库和文件夹';

  @override
  String get vaultSyncSwapTooltip => '交换两个存储';

  @override
  String get vaultSyncIntroTitle => '比较两个保险库';

  @override
  String get vaultSyncCompareButton => '比较';

  @override
  String get vaultSyncComparingLabel => '正在比较保险库…';

  @override
  String get vaultSyncScanFailedTitle => '无法读取文件夹';

  @override
  String get vaultSyncScanFailedMessage =>
      '无法读取保险库中的某个文件夹，比较已停止。未做任何更改。请锁定并重新解锁保险库，然后再次比较。';

  @override
  String vaultSyncCompareStatsLabel(Object dirs, Object entries) {
    return '已扫描文件夹：$dirs | 发现差异：$entries';
  }

  @override
  String get vaultSyncInSyncTitle => '已同步';

  @override
  String vaultSyncInSyncMessage(Object count) {
    return '所有$count个匹配文件在两侧完全相同。';
  }

  @override
  String get vaultSyncRecompareButton => '重新比较';

  @override
  String vaultSyncDifferencesFoundLabel(Object count) {
    return '发现$count处差异';
  }

  @override
  String vaultSyncInSyncCountLabel(Object count) {
    return '$count个文件在两侧已经匹配';
  }

  @override
  String vaultSyncBadgeConflicts(Object count) {
    return '需审核$count个';
  }

  @override
  String get vaultSyncDirectionLabel => '同步方向';

  @override
  String get vaultSyncDirectionTwoWay => '双向';

  @override
  String get vaultSyncDirectionTwoWaySubtitle => '将缺失文件和较新版本复制到另一侧。';

  @override
  String get vaultSyncStatusConflict => '需审核';

  @override
  String get vaultSyncStatusTypeMismatch => '类型不匹配';

  @override
  String get vaultSyncTypeMismatchTooltip => '一侧是文件，另一侧是文件夹——请在文件浏览器中处理';

  @override
  String get vaultSyncChangeActionTooltip => '更改同步操作';

  @override
  String vaultSyncChangesQueuedLabel(Object count) {
    return '已排队$count项更改';
  }

  @override
  String get vaultSyncSyncNowButton => '立即同步';

  @override
  String get vaultSyncConfirmTitle => '开始同步？';

  @override
  String vaultSyncConfirmMessage(Object count, Object bytes) {
    return '将在两侧之间复制 $count 个项目（$bytes）。同名文件将被覆盖。';
  }

  @override
  String vaultSyncPickLocationTitle(Object side) {
    return '选择$side保险库和文件夹';
  }

  @override
  String get vaultSyncOverlapWarning => '两个文件夹不能相同，也不能互相嵌套。';

  @override
  String vaultSyncPlaintextWarning(Object targets) {
    return '从保险库复制到$targets的文件将以未加密形式存储。';
  }

  @override
  String get vaultSyncTargetKindVault => '加密保险库';

  @override
  String get vaultSyncTargetKindDevice => '设备存储 · 未加密';

  @override
  String get vaultSyncTargetKindProvider => '文档提供程序 · 未加密';

  @override
  String get vaultSyncEnableLocalStorageTooltip => '启用本地存储访问';

  @override
  String get vaultSyncNoStoragesTitle => '还没有可同步的存储';

  @override
  String get vaultSyncNoStoragesMessage => '点击“+”添加文件夹或提供程序，或挂载保险库。';

  @override
  String get vaultSyncReadOnlyBadge => '只读';

  @override
  String get vaultSyncReadOnlyTooltip => '保险库为只读——无法向其中复制文件';

  @override
  String get vaultSyncSyncingButton => '正在同步…';

  @override
  String get vaultSyncNotEnoughSpaceTitle => '空间不足';

  @override
  String vaultSyncNotEnoughSpaceMessage(
    Object side,
    Object required,
    Object free,
  ) {
    return '$side空间不足：需要 $required，剩余 $free。';
  }

  @override
  String get removeMasterPasswordTitle => '移除主密码';

  @override
  String get confirmRemoveMasterPasswordMessage => '请输入您当前的主密码以确认移除：';

  @override
  String get incorrectPassword => '密码错误';

  @override
  String get rememberPerFolderLayoutLabel => '记住各文件夹的布局与排序';

  @override
  String get rememberPerFolderLayoutDesc => '按文件夹分别保存布局（列表、网格、瀑布流）和排序方式';

  @override
  String get defaultFolderLayoutLabel => '默认文件夹布局';

  @override
  String get fileInfoAction => '信息';

  @override
  String get goToLocationAction => '转到所在位置';

  @override
  String get copyPathAction => '复制路径';

  @override
  String get automationTileTitle => '自动化';

  @override
  String get automationTileSubtitle => '允许自动化解锁、锁定、导入或导出此保险库的文件';

  @override
  String get automationScreenTitle => '自动化（Tasker / MacroDroid）';

  @override
  String get automationUsbUnsupportedMessage => 'USB连接的保险库尚不支持自动化。';

  @override
  String get automationThisVaultSectionHeader => '此保险库';

  @override
  String get automationAccessLabel => '自动化访问权限';

  @override
  String get automationPasswordSectionHeader => '自动化密码';

  @override
  String get automationPasswordStoredHint =>
      '已保存用于无人值守UNLOCK_VAULT的密码。保存新密码可替换它，保存空值可清除。自动化也可在广播中直接发送密码。';

  @override
  String get automationPasswordNotStoredHint =>
      '可选。未保存时，自动化必须在每次UNLOCK_VAULT广播中发送密码。';

  @override
  String get automationNewPasswordFieldLabel => '新密码';

  @override
  String get automationPasswordFieldLabel => '密码';

  @override
  String get automationClearPasswordButton => '清除已存储的密码';

  @override
  String get automationSavePasswordButton => '保存密码';

  @override
  String get automationTokenSectionHeader => 'API令牌';

  @override
  String get automationTokenDescription =>
      '所有已启用自动化访问的保险库共用。每次广播都需带回；错误或缺失的令牌会被静默忽略。';

  @override
  String get automationRegenerateTokenButton => '重新生成令牌';

  @override
  String get automationRegenerateTokenDialogTitle => '重新生成令牌？';

  @override
  String get automationRegenerateTokenDialogMessage =>
      '使用当前令牌的Tasker配置和MacroDroid宏将静默失效，直到您更新它们。';

  @override
  String get automationRegenerateConfirmLabel => '重新生成';

  @override
  String get automationTokenRegeneratedMessage => '令牌已重新生成。';

  @override
  String get automationRegenerateTokenFailedMessage => '无法重新生成令牌。';

  @override
  String get automationUpdateSettingsFailedMessage => '无法更新自动化设置。';

  @override
  String get automationSavePasswordFailedMessage => '无法保存自动化密码。';

  @override
  String get automationPasswordClearedMessage => '自动化密码已清除。';

  @override
  String get automationPasswordSavedMessage => '自动化密码已保存。';

  @override
  String get automationConfigSectionHeader => '配置字符串';

  @override
  String get automationConfigIntro =>
      '点按某个值即可复制。在Tasker中使用“Send Intent”；在MacroDroid中使用“Intent”，并将Intent Type设为Broadcast。使用Activity或Service会报错“unable to find explicit activity class”。';

  @override
  String get automationConfigPackageLabel => '包名';

  @override
  String get automationConfigClassLabel => '接收器类';

  @override
  String get automationConfigVaultUriLabel => '此保险库的URI';

  @override
  String get automationConfigActionsSectionHeader => '广播操作';

  @override
  String get automationActionUnlockLabel => '解锁保险库';

  @override
  String get automationActionLockLabel => '锁定保险库';

  @override
  String get automationActionImportLabel => '导入文件';

  @override
  String get automationActionExportLabel => '导出文件';

  @override
  String get automationActionWipeLabel => '清除文件';

  @override
  String get automationActionEmergencyLockLabel => '紧急锁定 (级别 1)';

  @override
  String get automationActionEmergencyPurgeLabel => '紧急清除';

  @override
  String get automationTierOffLabel => '关闭';

  @override
  String get automationTierOffSubtitle => '自动化无法访问此保险库';

  @override
  String get automationTierLifecycleLabel => '仅解锁／锁定';

  @override
  String get automationTierLifecycleSubtitle => '自动化只能解锁和锁定此保险库，不能执行其他操作';

  @override
  String get automationTierFullLabel => '解锁／锁定 + 文件导入导出 + 同步';

  @override
  String get automationTierFullSubtitle => '此保险库解锁期间，自动化还可同步文件夹并导入或导出文件';

  @override
  String get automationTutorialLinkLabel => '阅读完整的分步教程';

  @override
  String get showHiddenFilesLabel => '显示隐藏文件';

  @override
  String get showHiddenFilesDesc => '显示点文件和系统文件夹';

  @override
  String get dontAskAgain => '不再询问';

  @override
  String get deleteAfterImportLabel => '导入后删除文件';

  @override
  String get deleteAfterImportModeAsk => '每次询问';

  @override
  String get deleteAfterImportModeAskSubtitle => '导入后询问是否删除原始文件';

  @override
  String get deleteAfterImportModeKeep => '保留原始文件（不删除）';

  @override
  String get deleteAfterImportModeKeepSubtitle => '永不删除原始文件，且不再询问';

  @override
  String get deleteAfterImportModeDelete => '自动删除原始文件';

  @override
  String get deleteAfterImportModeDeleteSubtitle => '导入后自动从设备中删除原始文件';

  @override
  String get deleteAfterImportVaultSettingLabel => '此保险库的导入后文件删除设置';

  @override
  String get deleteAfterImportInheritGlobal => '继承全局默认设置';

  @override
  String deleteAfterImportInheritGlobalSubtitle(String mode) {
    return '当前使用全局默认设置：$mode';
  }

  @override
  String get deleteAfterImportVaultAsk => '每次询问';

  @override
  String get deleteAfterImportVaultKeep => '始终保留源文件';

  @override
  String get deleteAfterImportVaultDelete => '始终删除源文件';

  @override
  String get wizardBackButton => '返回';

  @override
  String get wizardNextButton => '下一步';

  @override
  String get wizardStepBasicInfoTitle => '基本信息';

  @override
  String get wizardStepReviewTitle => '回顾';

  @override
  String get wizardCreateTypePrompt => '你想创建什么？';

  @override
  String get wizardChooseFormatPrompt => '选择容器格式';

  @override
  String get wizardEncryptionDetailsRowTitle => '加密详情';

  @override
  String get wizardSummaryTitle => '摘要';

  @override
  String get wizardSummaryPasswordLabel => '密码';

  @override
  String get wizardPasswordSetValue => '已设置';

  @override
  String get wizardPasswordNotSetValue => '未设置（使用密钥文件）';

  @override
  String get wizardSummaryKeyfilesLabel => '密钥文件';

  @override
  String get wizardSummaryPimDefaultValue => '默认';

  @override
  String get wizardSummaryPimLabel => 'PIM';

  @override
  String get wizardSummaryDriveLabel => 'USB 驱动器';

  @override
  String get sectionKeyStorageIntegration => '密钥存储与系统访问';

  @override
  String get advancedOptionsTitle => '高级选项';

  @override
  String get audioTrackTitle => '音轨';

  @override
  String get noAudioTracksAvailable => '没有可用的音轨';

  @override
  String trackNumberLabel(int number) {
    return '轨道 $number';
  }

  @override
  String subtitleTrackNumberLabel(int number) {
    return '字幕 $number';
  }

  @override
  String get offLabel => '关闭';

  @override
  String get externalSubtitlesLabel => '外部字幕 (.srt/.vtt)';

  @override
  String get subtitleSizeSmall => '小';

  @override
  String get subtitleSizeMedium => '中';

  @override
  String get subtitleSizeLarge => '大';

  @override
  String get subtitleSizeExtraLarge => '特大';

  @override
  String get subtitlePositionLabel => '位置';

  @override
  String get subtitlePositionBottom => '底部';

  @override
  String get subtitlePositionLower => '下方';

  @override
  String get subtitlePositionCenter => '居中';

  @override
  String get subtitlePositionTop => '顶部';

  @override
  String get editImageAction => '编辑图片';

  @override
  String get imageEditorUnsupportedFormatMessage => '此图片格式不支持编辑。';

  @override
  String get cropToolLabel => '裁剪';

  @override
  String get drawToolLabel => '绘制';

  @override
  String get textToolLabel => '文本';

  @override
  String get redactToolLabel => '遮盖';

  @override
  String get rotateRightTooltip => '向右旋转';

  @override
  String get cropAspectFreeLabel => '自由';

  @override
  String get cropAspectSquareLabel => '正方形';

  @override
  String get cropAspectOriginalLabel => '原始比例';

  @override
  String get resetImageTooltip => '重置为原图';

  @override
  String get resetImageConfirmTitle => '重置图片？';

  @override
  String get resetImageConfirmMessage => '将放弃本次会话中的所有裁剪和绘制更改。';

  @override
  String get addTextAnnotationTitle => '添加文字';

  @override
  String get addTextAnnotationHint => '输入一些内容…';

  @override
  String get saveImageSheetTitle => '保存更改';

  @override
  String get saveAsNewFileOption => '另存为新文件';

  @override
  String get overwriteOriginalOption => '覆盖原文件';

  @override
  String get newFileNameLabel => '文件名';

  @override
  String get imageEditorPngNoteMessage => '编辑后的图片将保存为 PNG 格式。';

  @override
  String get imageSavedMessage => '图片已保存';

  @override
  String imageSaveFailedMessage(String error) {
    return '无法保存图片：$error';
  }

  @override
  String get advancedRenameButton => '高级';

  @override
  String get advancedRenameBatchTitle => '批量重命名';

  @override
  String get advancedRenameRulesTab => '规则';

  @override
  String advancedRenamePreviewTab(int count) {
    return '预览 ($count)';
  }

  @override
  String get advancedRenameSearchReplaceTitle => '查找和替换';

  @override
  String get advancedRenameFindTextLabel => '查找文本';

  @override
  String get advancedRenameFindTextHint => '输入要匹配的文本或模式…';

  @override
  String get advancedRenameReplaceWithLabel => '替换为';

  @override
  String get advancedRenameReplaceWithHint => '新文本或变量…';

  @override
  String get advancedRenameInsertVariableTooltip => '插入动态变量标记';

  @override
  String get advancedRenameDateTimeTokens => '日期和时间标记';

  @override
  String advancedRenameStandardDate(String token) {
    return '标准日期 ($token)';
  }

  @override
  String advancedRenameYearFourDigit(String token) {
    return '4 位年份 ($token)';
  }

  @override
  String advancedRenameMonth(String token) {
    return '月份 ($token)';
  }

  @override
  String advancedRenameDayOfMonth(String token) {
    return '日期 ($token)';
  }

  @override
  String advancedRenameTime(String token) {
    return '时间 ($token)';
  }

  @override
  String get advancedRenameDynamicIdentifiers => '动态标识符';

  @override
  String advancedRenameUniqueUuid(String token) {
    return '唯一 UUID v4 ($token)';
  }

  @override
  String get advancedRenameRandomAlphanumeric => '随机字母数字（8 位）';

  @override
  String get advancedRenameRandomDigits => '随机数字（6 位）';

  @override
  String get advancedRenameEmbeddedCounter => '内嵌计数器';

  @override
  String advancedRenamePaddedCounter(String token) {
    return '补零计数器 ($token)';
  }

  @override
  String get advancedRenameRegex => '正则表达式';

  @override
  String get advancedRenameMatchCase => '区分大小写';

  @override
  String get advancedRenameAllOccurrences => '所有匹配项';

  @override
  String get advancedRenameScopeFormatting => '范围与格式';

  @override
  String get advancedRenameApplyChangesTo => '应用更改到';

  @override
  String get advancedRenameFilename => '文件名';

  @override
  String get advancedRenameExtension => '扩展名';

  @override
  String get advancedRenameBoth => '两者';

  @override
  String get advancedRenameCaseTransformation => '大小写转换';

  @override
  String get advancedRenameNoChange => '不更改';

  @override
  String get advancedRenameTitleCase => '标题大小写';

  @override
  String get advancedRenameCapitalize => '首字母大写';

  @override
  String get advancedRenameSequentialCounter => '顺序计数器';

  @override
  String get advancedRenameCounterDescription => '在文件名前面或后面添加顺序编号';

  @override
  String get advancedRenameSuffix => '后缀（末尾）';

  @override
  String get advancedRenamePrefix => '前缀（开头）';

  @override
  String get advancedRenameStartAt => '起始值';

  @override
  String get advancedRenameDigits => '位数';

  @override
  String get advancedRenameDigitsHint => '例如 2 (01)';

  @override
  String get advancedRenameSeparator => '分隔符';

  @override
  String get advancedRenameSeparatorHint => '_ 或 -';

  @override
  String get advancedRenameLivePreview => '实时预览';

  @override
  String get advancedRenameDeselect => '取消选择';

  @override
  String get advancedRenameSelectAll => '全选';

  @override
  String get advancedRenameNoFilesSelected => '未选择任何文件';

  @override
  String get advancedRenameNameConflictDetected => '检测到名称冲突';

  @override
  String get advancedRenameCheckPreviewToFix => '请查看“预览”标签页以修复';

  @override
  String get advancedRenameReadyToRename => '准备好重命名';

  @override
  String get advancedRenameErrorsDetected => '检测到错误';

  @override
  String advancedRenameApply(int count) {
    return '应用 ($count)';
  }

  @override
  String get advancedRenameNameCollisionWithinBatch => '批处理内名称冲突。';

  @override
  String get advancedRenameCollidesWithUnselectedFile => '与未选中的文件冲突。';

  @override
  String advancedRenameReadyCount(int valid, int total) {
    return '$valid 个已准备好重命名（共 $total 个）';
  }

  @override
  String advancedRenameReadyOfTotal(int valid, int total) {
    return '$total 个中有 $valid 个已就绪';
  }

  @override
  String advancedRenameRenamedItems(int succeeded, int failed) {
    return '已重命名 $succeeded 个项目（$failed 个失败）。';
  }

  @override
  String advancedRenameSuccessfullyRenamed(int count) {
    return '已成功重命名 $count 个项目。';
  }

  @override
  String get advancedRenameMonthsFull =>
      '一月|二月|三月|四月|五月|六月|七月|八月|九月|十月|十一月|十二月';

  @override
  String get advancedRenameMonthsAbbr =>
      '1月|2月|3月|4月|5月|6月|7月|8月|9月|10月|11月|12月';

  @override
  String get advancedRenameDaysFull => '星期一|星期二|星期三|星期四|星期五|星期六|星期日';

  @override
  String get advancedRenameDaysAbbr => '周一|周二|周三|周四|周五|周六|周日';

  @override
  String get advancedRenameResolveConflicts => '应用前请解决名称冲突';

  @override
  String advancedRenameChangedCount(int changed, int total) {
    return '$total 个中的 $changed 个';
  }

  @override
  String get automationKeyfilesPimSectionHeader => '密钥文件与 PIM';

  @override
  String get automationKeyfilesPimDescription =>
      '与自动化密码一同保存，并在UNLOCK_VAULT中以同样方式使用，适用于需要密钥文件或非默认PIM的VeraCrypt/LUKS保险库。';

  @override
  String get automationSavePimButton => '保存 PIM';

  @override
  String get automationCameraDescription =>
      '允许自动化为此保险库触发TAKE_PHOTO / START_RECORDING / STOP_RECORDING / START_AUDIO_RECORDING / STOP_AUDIO_RECORDING。即使是完全访问也默认关闭：拍照无需屏幕指示，因此需单独授权。';

  @override
  String get automationOverlayPermissionTitle => '在其他应用上层显示';

  @override
  String get automationPimSavedMessage => 'PIM 已保存';

  @override
  String get automationActionImportFolderLabel => '导入文件夹';

  @override
  String get automationActionExportFolderLabel => '导出文件夹';

  @override
  String get automationActionTakePhotoLabel => '拍照';

  @override
  String get automationActionStartAudioRecordingLabel => '开始录制音频';

  @override
  String get automationActionStopAudioRecordingLabel => '停止录制音频';

  @override
  String get filePropertiesSectionHeader => '文件属性';

  @override
  String get fullPathLabel => '完整路径';

  @override
  String get modifiedLabel => '修改时间';

  @override
  String get vaultLabel => '保险库';

  @override
  String get mediaDimensionsSectionHeader => '媒体与尺寸';

  @override
  String get resolutionLabel => '分辨率';

  @override
  String get aspectRatioLabel => '宽高比';

  @override
  String get formatLabel => '格式';

  @override
  String get exifCameraDataSectionHeader => 'EXIF 与相机数据';

  @override
  String get cameraLabel => '相机';

  @override
  String get lensLabel => '镜头';

  @override
  String get dateTakenLabel => '拍摄日期';

  @override
  String get shutterSpeedLabel => '快门速度';

  @override
  String get apertureLabel => '光圈';

  @override
  String get isoLabel => 'ISO';

  @override
  String get focalLengthLabel => '焦距';

  @override
  String get flashLabel => '闪光灯';

  @override
  String get softwareLabel => '软件';

  @override
  String get gpsLocationLabel => 'GPS 位置';

  @override
  String get integrityChecksumSectionHeader => '完整性与校验和';

  @override
  String get computingHashMessage => '正在计算哈希值…';

  @override
  String get copyDiagnosticsButton => '复制诊断信息';

  @override
  String get hwAcceleratedBadge => '硬件加速';

  @override
  String get swDecoderBadge => '软件解码器';

  @override
  String get videoDecoderHardwareSection => '视频解码器与硬件';

  @override
  String get decoderNameLabel => '解码器名称';

  @override
  String get accelerationLabel => '加速方式';

  @override
  String get hardwareGpuDirect => '硬件（GPU 直连）';

  @override
  String get softwareCpuFallback => '软件（CPU 回退）';

  @override
  String get unknownValue => '未知';

  @override
  String get framerateLabel => '帧率';

  @override
  String get variableOrUnknown => '可变／未知';

  @override
  String get videoCodecLabel => '视频编解码器';

  @override
  String get autoDetected => '自动检测';

  @override
  String get colorFormatLabel => '色彩格式';

  @override
  String get initLatencyLabel => '初始化延迟';

  @override
  String get audioEngineSection => '音频引擎';

  @override
  String get audioDecoderLabel => '音频解码器';

  @override
  String get audioCodecLabel => '音频编解码器';

  @override
  String get pipelineHealthSection => '处理管线与健康状态';

  @override
  String get playbackStateLabel => '播放状态';

  @override
  String get decryptedBufferLabel => '解密缓冲区';

  @override
  String secondsCached(String seconds) {
    return '已缓存 $seconds 秒';
  }

  @override
  String get droppedFramesLabel => '丢帧数';

  @override
  String nFrames(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 帧',
    );
    return '$_temp0';
  }

  @override
  String get sourceStorageLabel => '源存储';

  @override
  String directJniStreamSource(int volId) {
    return '直接 C++ JNI 流（volId=$volId）';
  }

  @override
  String get filesTabLabel => '文件';

  @override
  String get filesPermissionMessage => '允许访问以浏览您设备上的文件。';

  @override
  String get filesEmptyMessage => '此文件夹为空。';

  @override
  String get filesDeleteFailed => '无法删除';

  @override
  String get toolHeaderBackupTitle => '头部备份';

  @override
  String get toolHeaderBackupSubtitle => '备份或恢复容器头部及保险库配置';

  @override
  String get headerBackupModeExport => '保存备份';

  @override
  String get headerBackupModeRestore => '恢复备份';

  @override
  String get headerBackupPickExportTarget => '选择要备份的目标。';

  @override
  String get headerBackupPickRestoreTarget => '选择要将备份恢复到的目标。';

  @override
  String get headerBackupTargetContainerSubtitle => 'VeraCrypt、LUKS1 或 LUKS2';

  @override
  String get headerBackupTargetFolderSubtitle =>
      'gocryptfs、CryFS 或 Cryptomator';

  @override
  String get headerBackupExportInfoBanner =>
      '容器标头包含其密钥材料。一旦丢失（坏扇区、写入失败），即使数据区完好也无法恢复。文件夹保险库把这些信息存放在根目录的一个小配置文件中。请将备份与容器分开保存。';

  @override
  String get headerBackupRestoreInfoBanner =>
      '恢复会用备份覆盖目标的标头（或配置文件）。系统会先验证备份是否适用于此格式，但请确认您选择了正确的目标。';

  @override
  String headerBackupUnhealthyExportWarning(String diagnosis) {
    return '此容器状态不健康（$diagnosis）；备份会带有同样的问题。请先运行“检查与修复”，或在这是唯一机会时直接备份。';
  }

  @override
  String get headerBackupBackUpAnyway => '仍然备份';

  @override
  String get headerBackupExportHeader => '导出头部';

  @override
  String get headerBackupSavedBanner => '备份已保存。请将其与容器分开保存。';

  @override
  String get headerBackupSaveBackupFile => '保存备份文件';

  @override
  String get headerBackupPickBackupFile => '选择备份文件';

  @override
  String get headerBackupMismatchFolderVaultError => '此备份属于文件夹保险库，但目标是容器文件。';

  @override
  String get headerBackupMismatchContainerFileError => '此备份属于容器文件，但目标是文件夹保险库。';

  @override
  String get headerBackupRestoredSuccess => '头部已恢复。';

  @override
  String get headerBackupRestore => '恢复';

  @override
  String headerBackupBackedUpAt(String date) {
    return '备份于 $date';
  }

  @override
  String get headerBackupLogIdle => '控制台日志输出保持空闲...';

  @override
  String get compositeCreateScreenTitle => '创建复合容器';

  @override
  String get compositeProcessingStatus => '正在处理…';

  @override
  String compositeCarrierFilesCountHeader(int count) {
    return '载体文件 ($count)';
  }

  @override
  String get compositeAddCarrierFilesTitle => '添加载体文件';

  @override
  String get compositeAddCarrierFilesSubtitle => '选择图片、视频、音频或文档';

  @override
  String get compositeBrowseButtonLabel => '浏览';

  @override
  String compositeCarrierAllocatableSubtitle(String format, String size) {
    return '$format • 可分配：$size';
  }

  @override
  String get compositeCarrierAnalyzingStatus => '正在分析…';

  @override
  String get compositeTotalUsableCapacityHeader => '总可用容量';

  @override
  String compositeCapacityDistributedSubtitle(int count) {
    return '分布在 $count 个文件中（按 512 字节扇区对齐）';
  }

  @override
  String get compositePimFieldLabel => 'PIM（个人迭代乘数）';

  @override
  String get compositeRememberContainerTitle => '记住此容器';

  @override
  String get compositeRememberContainerSubtitle =>
      '固定到仪表板，即可无需重新选择这些文件。关联的文件信息会加密存储在此设备上。';

  @override
  String get compositeEncryptionAndFilesystemHeader => '加密与文件系统';

  @override
  String get compositeEncryptionAlgorithmLabel => '加密算法';

  @override
  String get compositeHashAlgorithmLabel => '哈希算法 (KDF)';

  @override
  String get compositeFilesystemTypeLabel => '文件系统类型';

  @override
  String get compositeQuickFormatTitle => '快速格式化';

  @override
  String get compositeQuickFormatSubtitle => '跳过对载体已分配空间的零填充';

  @override
  String get compositeCreateContainerButton => '创建容器';

  @override
  String get compositeCreateSuccessMessage => '复合容器创建成功！';

  @override
  String compositeDefaultContainerName(int count) {
    return '复合容器 ($count 个文件)';
  }

  @override
  String get compositeAlreadyHaveUnlockPrompt => '已有复合容器？解锁并挂载';

  @override
  String compositeBadgeMultipleCarriers(int count) {
    return '复合（$count 个载体）';
  }

  @override
  String get compositeBadgeSingleCarrier => '复合载体（已选 1 个）';

  @override
  String get compositeBadgeDefault => '复合容器';

  @override
  String get compositeSingleCarrierWarningBanner => '检测到复合载体。解锁需要全部载体文件。';

  @override
  String get compositeCarriersMissingTitle => '缺少复合载体';

  @override
  String get compositeCarriersMissingExplanation => '一个或多个载体文件已被移动或无法访问。';

  @override
  String get compositeRelocateCarriersButton => '重新定位载体文件';

  @override
  String get generateStrongPasswordTooltip => '生成强密码';

  @override
  String get cryfsBlockSizeDefaultLabel => '32 KiB（默认）';

  @override
  String get hiddenVolumeConfiguredInNextStepNotice => '隐藏卷参数将在下一步中设置。';

  @override
  String get hiddenVolumeExplanationBanner =>
      '隐藏卷位于外部卷的可用空间内。其密码和密钥文件必须与外部卷不同。';

  @override
  String get hiddenVolumeCredentialsSectionHeader => '隐藏卷凭据';

  @override
  String get hiddenVolumeSizeAndFormatSectionHeader => '隐藏卷大小与格式';

  @override
  String get shareSheetIntegrationTitle => '分享菜单集成';

  @override
  String get shareSheetIntegrationSubtitle => '允许其他应用通过Android分享菜单将文件分享到保险库。';

  @override
  String get shareSheetIntegrationUpdateErrorMessage => '无法更新分享菜单集成设置。';

  @override
  String get autoLockOnShareImportTitle => '分享导入后自动锁定';

  @override
  String get autoLockOnShareImportSubtitle => '重新锁定仅为导入分享文件而解锁的保险库';

  @override
  String get shareImportExpiredMessage => '无导入内容 — 分享请求已过期。';

  @override
  String get sharedFileDefaultDisplayName => '共享文件';

  @override
  String importingSharedFilesMessage(int count, String destination) {
    return '正在将 $count 个文件导入至 $destination';
  }

  @override
  String sharedFileSavedMessage(int count, String destination) {
    return '已将 $count 个文件保存到 $destination';
  }

  @override
  String get sharedFileSaveFailedMessage => '无法保存共享文件。';

  @override
  String get saveToVaultTitle => '保存至保管库';

  @override
  String get noVaultsAvailableAddFromDashboardPrompt => '暂无保管库。请先在仪表板添加一个。';

  @override
  String get vaultStatusUnlocked => '已解锁';

  @override
  String get vaultStatusLocked => '已锁定';

  @override
  String get compositeCarrierGrowthSectionHeader => '隐蔽性与容量';

  @override
  String get compositeCarrierGrowthSliderTitle => '载体文件增幅';

  @override
  String compositeCarrierGrowthPercentLabel(int percent) {
    return '每个文件 +$percent%';
  }

  @override
  String get compositeCarrierGrowthUltraStealthDesc =>
      '极高隐蔽 (~5%)：文件体积几乎无变化，与相机传感器的自然噪点差异完全无法区分。';

  @override
  String get compositeCarrierGrowthRecommendedDesc =>
      '推荐 (~10%)：在隐蔽性与实用的保险库容量之间取得良好平衡。';

  @override
  String get compositeCarrierGrowthHighCapacityDesc =>
      '高容量 (~20%+)：最大限度提高保险库空间，但载体文件的增大较为明显。';

  @override
  String get emergencyPanicTitle => '紧急恐慌与胁迫防御';

  @override
  String get emergencyPanicSubtitle => '恐慌触发器、快捷设置磁贴、PanicKit 与胁迫解锁';

  @override
  String get sectionPanicTiers => '恐慌清除等级';

  @override
  String get panicTierSessionLabel => '级别 1：会话清除';

  @override
  String get panicTierSessionSubtitle => '卸载保险库、清零内存、清除已记住的密码';

  @override
  String get panicTierCredentialLabel => '级别 2：凭据清除';

  @override
  String get panicTierCredentialSubtitle => '清除保险库列表，重置主锁和设置，清除Keystore';

  @override
  String get panicTierNuclearLabel => '级别 3：彻底销毁 (Nuclear Wipe)';

  @override
  String get panicTierNuclearSubtitle => '用零填充并销毁所有应用存储，然后请求卸载';

  @override
  String get panicQuickTileTitle => '快捷设置磁贴';

  @override
  String get panicQuickTileSubtitle => '启用系统快捷设置磁贴以立即触发所配置的恐慌级别';

  @override
  String get triggerPanicNowTitle => '立即触发恐慌';

  @override
  String get triggerPanicNowSubtitle => '立即执行已配置的恐慌清除级别';

  @override
  String get triggerPanicConfirmTitle => '触发紧急恐慌？';

  @override
  String triggerPanicConfirmMessage(String tier) {
    return '将立即执行$tier。根据此级别，将清除已打开的容器和凭据。';
  }

  @override
  String get triggerPanicButton => '触发恐慌';

  @override
  String get sectionPanicBootTrigger => '重启时清除';

  @override
  String get panicBootTriggerLevelLabel => '重启时运行的级别';

  @override
  String get panicBootTriggerArmTitle => '为下次启动准备';

  @override
  String panicBootTriggerArmedSubtitle(Object tier) {
    return '已启用——下次开机时执行$tier，之后自动解除';
  }

  @override
  String get panicBootTriggerDisarmedSubtitle => '关闭 — 设备将正常重启';

  @override
  String get panicBootTriggerConfirmTitle => '是否准备重启时擦除？';

  @override
  String panicBootTriggerConfirmMessage(Object tier) {
    return '下次开机时（包括普通重启或自动更新），$tier会在您打开应用前自动执行。仅触发一次，随后自动解除。';
  }

  @override
  String get panicBootTriggerArmButton => '准备';

  @override
  String get panicBootTriggerArmedSuccessMessage => '启动触发器已准备就绪';

  @override
  String get panicBootTriggerDisarmedSuccessMessage => '启动触发器已解除';

  @override
  String get sectionPanicKit => 'PanicKit 响应程序';

  @override
  String get panicKitEnableSubtitle => '允许已配对的恐慌应用（如Ripple、Wasted）触发恐慌';

  @override
  String get panicKitEnforcePairingTitle => '强制应用配对';

  @override
  String get panicKitEnforcePairingSubtitle => '每次触发时验证包身份和证书SHA-256摘要';

  @override
  String get panicKitPairedAppLabel => '已配对的触发应用';

  @override
  String get panicKitNoAppPaired => '未配对触发应用';

  @override
  String get panicKitUnpairButton => '解除配对';

  @override
  String get panicKitUnpairSuccess => '已解除 PanicKit 触发应用配对';

  @override
  String get sectionDuressUnlock => '主锁定胁迫解锁';

  @override
  String get duressPasswordTitle => '胁迫密码';

  @override
  String get duressPasswordConfiguredSubtitle => '已启用 — 在锁定屏幕上输入此密码将触发胁迫操作';

  @override
  String get duressPasswordNotConfiguredSubtitle => '在锁定屏幕输入专用密码以触发紧急操作';

  @override
  String get removeDuressPasswordButton => '移除胁迫密码';

  @override
  String get duressPasswordSetSuccess => '已配置胁迫密码';

  @override
  String get duressPasswordRemovedSuccess => '已移除胁迫密码';

  @override
  String get duressPinConfiguredTitle => '胁迫 PIN 码';

  @override
  String get duressPinConfiguredSubtitle => '已启用 — 在键盘上输入此 PIN 码将触发胁迫操作';

  @override
  String get duressPinNotConfiguredSubtitle => '在键盘输入专用 PIN 码以触发紧急操作';

  @override
  String get removeDuressPinButton => '移除胁迫 PIN 码';

  @override
  String get duressPinSetSuccess => '已配置胁迫 PIN 码';

  @override
  String get duressPinRemovedSuccess => '已移除胁迫 PIN 码';

  @override
  String get duressPatternTitle => '胁迫图案';

  @override
  String get duressPatternConfiguredSubtitle => '已启用 — 绘制此图案将触发胁迫操作';

  @override
  String get duressPatternNotConfiguredSubtitle => '在锁定屏幕绘制专用图案以触发紧急操作';

  @override
  String get removeDuressPatternButton => '移除胁迫图案';

  @override
  String get duressPatternSetSuccess => '已配置胁迫图案';

  @override
  String get duressPatternRemovedSuccess => '已移除胁迫图案';

  @override
  String get duressMatchesMasterPasswordError => '胁迫密码不能与主密码相同';

  @override
  String get duressMatchesMasterPinError => '不能与主PIN码相同';

  @override
  String get duressMatchesMasterPatternError => '不能与主图案相同';

  @override
  String get masterMatchesDuressPasswordError => '主密码不能与胁迫密码相同';

  @override
  String get masterMatchesDuressPinError => '不能与胁迫PIN码相同';

  @override
  String get masterMatchesDuressPatternError => '不能与胁迫图案相同';

  @override
  String get toolCompositeContainerTitle => '复合容器';

  @override
  String get toolCompositeContainerSubtitle => '跨多个媒体文件嵌入并挂载加密保险库';

  @override
  String get compositePasswordChangeNotSupportedMessage => '复合容器不支持修改密码';

  @override
  String get compositeNoCarrierFilesFoundError => '未找到复合容器的载体文件';

  @override
  String get compositeIncorrectCredentialsOrCarrierMismatchError =>
      '凭据不正确或载体文件集不匹配';

  @override
  String get incorrectCredentialsOrInvalidContainer => '凭据不正确或无效的容器';

  @override
  String get repairTargetFolderVaultOption => '文件夹保险库';

  @override
  String get repairTargetFolderVaultSubtitle => 'gocryptfs、CryFS 或 Cryptomator';

  @override
  String get repairFolderVaultHealthyDeepScan => '未发现问题 —— 所有文件的内容均已验证。';

  @override
  String get repairFolderVaultHealthyStructureOnly =>
      '没有结构问题。如需同时验证文件内容，请使用密码运行深度扫描。';

  @override
  String repairFolderVaultIssuesCount(num count) {
    return '发现 $count 个问题';
  }

  @override
  String get repairFolderVaultStructureOnlySuffix => '（仅结构 —— 运行深度扫描以进行完整内容检查）';

  @override
  String get repairDeepScanWithPasswordButton => '使用密码深度扫描';

  @override
  String repairFolderVaultSummary(
    Object fixed,
    Object recovered,
    Object removed,
  ) {
    return '修复摘要：已修复 $fixed 项，已恢复 $recovered 项至 /LOST+FOUND，已清理 $removed 项。';
  }

  @override
  String get repairAndRecoverVaultButton => '修复并恢复保险库';

  @override
  String get repairScanAgainButton => '重新扫描';

  @override
  String panicPurgeCompletedMessage(Object count) {
    return '紧急清除完成（已锁定 $count 个）。';
  }

  @override
  String get usbPermissionRequiredError => '需要 USB 权限';

  @override
  String get logcatScrollToBottomTooltip => '滚动到底部';

  @override
  String logcatLinesCount(num count) {
    return '$count 行';
  }

  @override
  String get compositeSpaceTooSmallError => '可分配空间过小（至少需要 300 KB）';

  @override
  String get compositeInitializingStatusMessage => '正在初始化复合 VeraCrypt 卷…';

  @override
  String get compositeCreationFailedError => '创建复合容器失败';

  @override
  String get compositeSelectCarriersFirstError => '请先选择载体文件';

  @override
  String get compositePasswordOrKeyfileRequiredError => '需要密码或密钥文件';

  @override
  String get compositeMountingStatusMessage => '正在挂载复合卷…';

  @override
  String get compositeAuthFailedOrCarrierMismatchError => '身份验证失败或载体文件集不匹配';

  @override
  String get layoutModeColumnedList => '分栏列表';

  @override
  String get longFileNameDisplayLabel => '长文件名显示';

  @override
  String get longFileNameEllipsizeStartLabel => '省略开头';

  @override
  String get longFileNameEllipsizeStartDesc => '截断长名称的开头；结尾和扩展名保持可见。';

  @override
  String get longFileNameEllipsizeMiddleLabel => '省略中间';

  @override
  String get longFileNameEllipsizeMiddleDesc => '截断长名称的中间部分；开头和扩展名保持可见。';

  @override
  String get longFileNameEllipsizeEndLabel => '省略末尾';

  @override
  String get longFileNameEllipsizeEndDesc => '截断长名称的结尾；开头保持可见。';

  @override
  String get longFileNameMarqueeLabel => '跑马灯滚动';

  @override
  String get longFileNameMarqueeDesc => '来回滚动显示完整名称。';

  @override
  String get showItemActionsMenuLabel => '显示项目三点操作菜单';

  @override
  String get showItemActionsMenuDesc => '在列表、网格和瀑布流视图中，为文件和文件夹显示三点菜单';

  @override
  String get gridAspectRatioLabel => '网格宽高比';

  @override
  String get gridAspectSquareLabel => '1:1 (正方形)';

  @override
  String get gridAspectLandscapeLabel => '16:9 (横向)';

  @override
  String get gridAspectPortraitLabel => '9:16 (纵向)';

  @override
  String get autoHideAppBarLabel => '滚动时自动隐藏应用栏';

  @override
  String get autoHideAppBarDesc => '向下滚动时隐藏顶部栏';

  @override
  String get autoHideToolbarLabel => '滚动时自动隐藏工具栏';

  @override
  String get autoHideToolbarDesc => '向下滚动时隐藏底部工具栏';

  @override
  String get autoHideBreadcrumbBarLabel => '滚动时自动隐藏路径栏';

  @override
  String get autoHideBreadcrumbBarDesc => '向下滚动时隐藏路径栏';

  @override
  String get useFabForToolbarLabel => '使用浮动按钮作为工具栏';

  @override
  String get useFabForToolbarDesc => '用悬浮按钮替换底部栏';

  @override
  String get bottomSelectionBarLabel => '在底部显示选择栏';

  @override
  String get bottomSelectionBarDesc => '在底部而非顶部显示选择工具栏';

  @override
  String get clipboardFabTapToPaste => '点按粘贴，长按查看详情';

  @override
  String get storageLocationsTitle => '存储位置';

  @override
  String get addStorageLocationTitle => '添加存储位置';

  @override
  String get renameStorageLocationTitle => '重命名位置';

  @override
  String get removeStorageLocationTitle => '移除位置';

  @override
  String removeStorageLocationConfirm(String name) {
    return '要从存储位置中移除“$name”吗？其中的文件不会被删除。';
  }

  @override
  String get storageLocationSelfReferenceError =>
      '这是应用自己的保险库存储，无法作为外部位置添加。请从保险库列表中打开。';

  @override
  String get internalStorageSubtitle => '内部存储';

  @override
  String get mediaViewerActionPlayPause => '播放 / 暂停';

  @override
  String get mediaViewerActionPlaybackMode => '播放模式';

  @override
  String get mediaViewerActionBookmark => '书签';

  @override
  String get mediaViewerActionDiagnostics => '诊断';

  @override
  String get mediaViewerCustomizeControls => '自定义控制...';

  @override
  String get mediaPlayerControlsTitle => '媒体播放器控制';

  @override
  String get resumePlaybackTitle => '恢复播放';

  @override
  String get resumePlaybackAskEveryTime => '每次询问';

  @override
  String get resumePlaybackNever => '从不';

  @override
  String get resumePlaybackAlways => '总是';

  @override
  String get resumePlaybackPromptTitle => '恢复播放？';

  @override
  String resumePlaybackPromptMessage(String position) {
    return '从 $position 继续播放？';
  }

  @override
  String get resumePlaybackStartOver => '从头开始';

  @override
  String get resumePlaybackResume => '继续';

  @override
  String get pictureInPictureTitle => '自动画中画';

  @override
  String get pictureInPictureAction => '画中画';

  @override
  String get mediaViewerActionLockControls => '锁定控件';

  @override
  String get mediaViewerHoldToUnlock => '长按解锁';

  @override
  String get keepAudioPlayingTitle => '关闭后继续播放音频';

  @override
  String get mediaControlsResetSuccess => '媒体控制已重置为默认设置';

  @override
  String get playbackAndDisplayHeader => '播放与显示';

  @override
  String get showProgressBarTitle => '显示进度条（快进快退滑块）';

  @override
  String get scrubPreviewStyleTitle => '拖动预览样式';

  @override
  String get scrubPreviewMiniBoxLabel => '迷你小窗';

  @override
  String get scrubPreviewMiniBoxDesc => '在进度条上方显示小缩略图';

  @override
  String get scrubPreviewFullscreenLabel => '全屏';

  @override
  String get scrubPreviewFullscreenDesc => '拖动进度条时，大画面铺满整个屏幕';

  @override
  String get showTransportControlsOnPhotosTitle => '在照片上显示播放控制';

  @override
  String get statusBadgeTitle => '状态徽章';

  @override
  String get statusBadgeSubtitle => '幻灯片播放时显示倒计时';

  @override
  String get topBarActionsHeader => '顶部栏操作';

  @override
  String get topBarActionsEmptyHint => '将操作拖动到此处以固定到顶部栏';

  @override
  String get bottomDockActionsHeader => '底部 Dock 操作';

  @override
  String get bottomDockActionsEmptyHint => '将操作拖动到此处以固定到底部 Dock';

  @override
  String get moreMenuActionsHeader => '“更多”菜单（•••）操作';

  @override
  String get moreMenuActionsEmptyHint => '将操作拖动到此处以添加到顶部栏下拉菜单';

  @override
  String get advancedSettingsActionsHeader => '高级设置操作（溢出）';

  @override
  String get advancedSettingsActionsEmptyHint => '将操作拖动到此处以添加到高级设置面板';

  @override
  String get moveToAdvancedSettingsTooltip => '移动到高级设置';

  @override
  String get vaultsSectionTitle => '保险库';

  @override
  String get lockVaultTooltip => '锁定保险库';

  @override
  String get lockAllVaultsTitle => '全部锁定';

  @override
  String get contentsLabel => '内容';

  @override
  String get totalSizeLabel => '总大小';

  @override
  String folderItemCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个项目',
      zero: '空',
    );
    return '$_temp0';
  }

  @override
  String get calculatingFolderStats => '正在计算…';

  @override
  String get videoGesturesHeader => '视频手势与缩放';

  @override
  String get swipeToSeekTitle => '滑动快进/快退';

  @override
  String get swipeToDismissTitle => '滑动关闭';

  @override
  String get edgeSwipeBrightnessTitle => '边缘滑动调节亮度';

  @override
  String get edgeSwipeBrightnessSubtitle => '在左侧边缘附近滑动以调节屏幕亮度';

  @override
  String get edgeSwipeVolumeTitle => '边缘滑动调节音量';

  @override
  String get edgeSwipeVolumeSubtitle => '在右侧边缘附近滑动以调节音量';

  @override
  String get edgeSwipeHudTitle => '显示手势指示器';

  @override
  String get edgeSwipeWidthTitle => '边缘区域宽度';

  @override
  String get pinchZoomOutTitle => '允许缩小画面';

  @override
  String get minZoomTitle => '最小缩放比例';

  @override
  String get holdSpeedMultiplierTitle => '长按倍速快进';

  @override
  String get defaultAspectRatioTitle => '默认画面比例';

  @override
  String get aspectRatioModeLabel => '画面比例';

  @override
  String get aspectRatioBestFit => '最佳适应';

  @override
  String get aspectRatioFill => '填充';

  @override
  String get aspectRatio16x9 => '16:9';

  @override
  String get aspectRatio4x3 => '4:3';

  @override
  String get aspectRatioCentre => '居中';

  @override
  String get autoSyncMenuAction => '自动同步…';

  @override
  String get autoSyncSheetTitle => '自动同步';

  @override
  String get autoSyncSheetIntro =>
      '让此文件夹与另一个文件夹保持同步。若文件在两侧都被修改，除非另行选择，否则两个版本都会保留。';

  @override
  String get autoSyncTargetSection => '同步对象';

  @override
  String get autoSyncChooseFolder => '选择文件夹';

  @override
  String get autoSyncTargetNotSetHere => '此规则是在另一台设备上设置的。请选择在此设备上使用的文件夹。';

  @override
  String get autoSyncPickerSideLabel => '同步目标';

  @override
  String get autoSyncDirectionSection => '方向';

  @override
  String get autoSyncDirectionTwoWay => '双向';

  @override
  String get autoSyncDirectionTwoWayHint => '任一侧的更改都会复制到另一侧。';

  @override
  String get autoSyncDirectionVaultToTarget => '保险库到文件夹';

  @override
  String get autoSyncDirectionVaultToTargetHint => '备份：文件夹跟随保险库。文件夹中的更改不会复制回去。';

  @override
  String get autoSyncDirectionTargetToVault => '文件夹到保险库';

  @override
  String get autoSyncDirectionTargetToVaultHint => '导入：保险库跟随文件夹。保险库中的更改不会复制回去。';

  @override
  String get autoSyncConflictSection => '如果两侧都修改了同一文件';

  @override
  String get autoSyncConflictKeepBoth => '保留两个版本';

  @override
  String get autoSyncConflictKeepBothHint => '另一个版本会以重命名副本的形式保留在两侧。';

  @override
  String get autoSyncConflictKeepNewer => '保留较新的';

  @override
  String get autoSyncConflictKeepNewerHint => '无法判断哪个较新时，会同时保留两者。';

  @override
  String get autoSyncConflictVaultWins => '以保险库版本为准';

  @override
  String get autoSyncConflictVaultWinsHint => '文件夹中的版本将被替换。';

  @override
  String get autoSyncConflictTargetWins => '以文件夹版本为准';

  @override
  String get autoSyncConflictTargetWinsHint => '保险库中的版本将被替换。';

  @override
  String get autoSyncOptionsSection => '选项';

  @override
  String get autoSyncOnUnlockTitle => '保险库解锁时同步';

  @override
  String get autoSyncLiveTitle => '解锁期间保持同步';

  @override
  String get autoSyncLiveSubtitle => '保险库打开期间定期检查更改。并非每项更改都会被立即发现。';

  @override
  String get autoSyncDeleteTitle => '同时同步删除';

  @override
  String get autoSyncDeleteSubtitle => '在一侧删除文件，另一侧也会删除。若某个文件夹意外显示为空，则暂停删除。';

  @override
  String get autoSyncDeleteSourceAfterImportTitle => '导入后删除源文件';

  @override
  String get autoSyncDeleteSourceAfterImportSubtitle =>
      '仅适用于文件夹到保险库。保险库副本提交且SHA-256匹配后，才会删除源文件。';

  @override
  String get autoSyncIgnoreLabel => '跳过匹配的文件和文件夹';

  @override
  String get autoSyncIgnoreHelper =>
      '每行一个模式：*.tmp 匹配任意位置的名称；node_modules 在任意位置跳过该文件夹；Projects/old 跳过从同步根目录起的该路径。';

  @override
  String get autoSyncNeverSynced => '尚未同步';

  @override
  String autoSyncLastSynced(String time) {
    return '上次同步：$time';
  }

  @override
  String autoSyncReportSummary(int copied, int deleted, int kept) {
    return '已复制 $copied · 已删除 $deleted · 保留冲突 $kept';
  }

  @override
  String autoSyncReportFailed(int count) {
    return '无法同步的文件：$count';
  }

  @override
  String get autoSyncReportDeletionsPaused => '已暂停删除：某个文件夹意外显示为空，或将要删除的文件过多。';

  @override
  String get autoSyncReportIncomplete => '无法读取文件夹的一部分，因此这些文件保持原样。';

  @override
  String get autoSyncSyncNow => '立即同步';

  @override
  String get autoSyncRemove => '移除自动同步';

  @override
  String get autoSyncRemoveTitle => '移除自动同步？';

  @override
  String get autoSyncRemoveMessage => '此文件夹将停止同步。两个文件夹中的文件保持原样。';

  @override
  String get autoSyncSaved => '自动同步已保存';

  @override
  String get autoSyncStarted => '已开始同步';

  @override
  String get autoSyncRemoved => '已移除自动同步';

  @override
  String get autoSyncSaveFailed => '无法保存自动同步设置';

  @override
  String get autoSyncUnavailable => '此保险库当前无法同步。';

  @override
  String get autoSyncProblemNoTarget => '请选择要同步的文件夹。';

  @override
  String get autoSyncProblemOverlapsTarget => '同步文件夹不能位于此文件夹内，也不能包含此文件夹。';

  @override
  String get autoSyncProblemOverlapsOtherRule => '此文件夹或其上级、下级文件夹已设置自动同步。';

  @override
  String get autoSyncProblemTargetIsVault =>
      '此文件夹存放着某个保险库的加密数据。请解锁该保险库，并从保险库列表中选择它。';

  @override
  String get autoSyncReadOnlyNotice => '此保险库为只读，无法保存自动同步。';

  @override
  String get autoSyncConfigUnreadable => '无法读取此保险库的自动同步设置。';

  @override
  String autoSyncBannerRunning(String target, int done, int total) {
    return '正在与 $target 同步 · $done/$total';
  }

  @override
  String get autoSyncBannerAttention => '部分文件夹未能完全同步。详情请查看该文件夹的自动同步设置。';

  @override
  String autoSyncAttentionOne(String folder) {
    return '$folder 未完全同步';
  }

  @override
  String autoSyncAttentionMany(int count) {
    return '未完全同步的文件夹：$count';
  }

  @override
  String get autoSyncReviewAction => '查看';

  @override
  String get autoSyncNotificationTitle => '正在同步文件夹';

  @override
  String autoSyncNotificationProgress(int done, int total) {
    return '$done/$total 个文件';
  }

  @override
  String get quickCaptureSettingsTitle => '快速捕获';

  @override
  String get quickCaptureSettingsSubtitle => '用于直接捕获到保险库的快捷设置磁贴和主屏幕快捷方式';

  @override
  String get quickCaptureTileToggleSubtitle =>
      '直接从快捷设置打开相机，无需输入PIN或图案。保存前仍需选择并解锁保险库。';

  @override
  String get quickCaptureAddShortcutTitle => '添加到主屏幕';

  @override
  String get quickCaptureAddShortcutSubtitle => '如果您的启动器支持，将\"快速捕获\"图标固定到主屏幕';

  @override
  String get quickCaptureShortcutRequestedMessage => '已请求——请查看您的主屏幕';

  @override
  String get quickCaptureShortcutUnsupportedMessage => '您的启动器不支持固定快捷方式';

  @override
  String quickCaptureSavedToast(String name, String destination) {
    return '已将 $name 保存至 $destination';
  }

  @override
  String get appLockBehaviorTitle => '应用锁定行为';

  @override
  String get lockAppOnScreenOffTitle => '屏幕熄灭时锁定应用';

  @override
  String get lockAppOnScreenOffSubtitle => '屏幕熄灭时立即显示锁定屏幕';

  @override
  String get settingsHubStorageSubtitle => '存储访问、后台服务及分享菜单';

  @override
  String get settingsHubFileHandlingSubtitle => '自动打开、缩略图及文件关联';

  @override
  String get settingsHubAdvancedSubtitle => '设置备份、调试日志及Logcat';

  @override
  String get toolPasswordInterchangeTitle => '导入 / 导出密码';

  @override
  String get toolPasswordInterchangeSubtitle =>
      '在 KeePass、Bitwarden 和其他密码管理器之间迁移登录信息、卡片和备忘录';

  @override
  String get toolsSectionPasswordManager => '密码管理器';

  @override
  String get passwordInterchangeExportTab => '导出';

  @override
  String get passwordInterchangeImportTab => '导入';

  @override
  String get passwordInterchangeSourceHeader => '来源';

  @override
  String get passwordInterchangeChooseFolder => '选择保险库文件夹';

  @override
  String get passwordInterchangeIncludeSubfolders => '包含子文件夹';

  @override
  String get passwordInterchangeFormatLabel => '文件格式';

  @override
  String get passwordInterchangeConfirmPassword => '确认密码';

  @override
  String get passwordInterchangePasswordsDontMatch => '密码不匹配';

  @override
  String get passwordInterchangeRunExport => '导出';

  @override
  String passwordInterchangeExportReady(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个项目已准备好导出',
      one: '1 个项目已准备好导出',
    );
    return '$_temp0';
  }

  @override
  String get passwordInterchangeSaveToDevice => '保存到设备…';

  @override
  String get passwordInterchangeSaved => '已保存。';

  @override
  String get passwordInterchangeFileHeader => '文件';

  @override
  String get passwordInterchangeChooseFile => '选择文件…';

  @override
  String get passwordInterchangeReadFile => '读取文件';

  @override
  String passwordInterchangeFoundItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '找到 $count 个项目',
      one: '找到 1 个项目',
    );
    return '$_temp0';
  }

  @override
  String get passwordInterchangeSelectAll => '全选';

  @override
  String get passwordInterchangeSelectNone => '取消全选';

  @override
  String passwordInterchangeWarningsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 行无法读取',
      one: '1 行无法读取',
    );
    return '$_temp0';
  }

  @override
  String get passwordInterchangeDestinationHeader => '保存到';

  @override
  String get passwordInterchangeMirrorFolders => '重新创建文件夹';

  @override
  String passwordInterchangeRunImport(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '导入 $count 个项目',
      one: '导入 1 个项目',
    );
    return '$_temp0';
  }

  @override
  String passwordInterchangeImportedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已导入 $count 个项目',
      one: '已导入 1 个项目',
    );
    return '$_temp0';
  }

  @override
  String passwordInterchangeSkippedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已跳过 $count 个项目',
      one: '已跳过 1 个项目',
    );
    return '$_temp0';
  }

  @override
  String autoLockIndicatorLocksAfter(String duration) {
    return '闲置锁定: $duration';
  }

  @override
  String autoLockIndicatorLocksAfterTooltip(String duration) {
    return '闲置 $duration 后锁定（使用应用时重置）';
  }

  @override
  String get badgeExperimental => '实验性';

  @override
  String get createCompositeHintPrompt => '想通过将文件库分块附加到普通文件来隐藏它吗？';

  @override
  String get createCompositeHintAction => '打开复合卷向导';

  @override
  String get plainDiskImageNotice => '未加密的磁盘映像——挂载时无需密码。';

  @override
  String storageLocationUnavailable(String name) {
    return '存储位置“$name”不可用或已断开连接。';
  }

  @override
  String get fieldIssuer => '发行方';

  @override
  String get fieldAuthenticatorAccount => '账户';

  @override
  String get fieldSecretKey => '密钥';

  @override
  String get fieldTotpAlgorithm => '算法（默认：SHA1）';

  @override
  String get fieldTotpDigits => '位数（默认：6）';

  @override
  String get fieldTotpPeriod => '刷新间隔，秒（默认：30）';

  @override
  String get authenticatorScreenTitle => '身份验证器';

  @override
  String get authenticatorEmptyStateTitle => '暂无身份验证器代码';

  @override
  String get authenticatorEmptyStateMessage =>
      '在任意已解锁的保险库中，为密码项添加TOTP密钥或创建身份验证器项，即可在此查看实时验证码。';

  @override
  String get authenticatorNoVaultsUnlockedMessage => '解锁保险库即可在此查看其中的项目和验证码。';

  @override
  String get authenticatorCodeLabel => '代码';

  @override
  String get authenticatorInvalidSecretError => '无效的密钥';

  @override
  String get authenticatorAddButtonTooltip => '添加身份验证器';

  @override
  String get authenticatorChooseVaultTitle => '选择保管库';

  @override
  String get authenticatorOpenItemTooltip => '打开项目';

  @override
  String get authenticatorNextCodeLabel => '下一个验证码';

  @override
  String get authenticatorNextCodePrefix => '下一个';

  @override
  String get authenticatorCopyNextCodeTooltip => '复制下一个验证码';

  @override
  String get authenticatorSettingsTitle => '安全项目设置';

  @override
  String get authenticatorEnableTitle => '启用安全项目';

  @override
  String get authenticatorEnableSubtitle => '扫描已解锁的保险库以查找安全项目和双重验证码';

  @override
  String get authenticatorShowCodesTitle => '显示验证码';

  @override
  String get authenticatorShowCodesSubtitle => '直接显示数字而非为了隐私进行遮挡';

  @override
  String get authenticatorSearchPlacementLabel => '搜索栏位置';

  @override
  String get authenticatorPlacementBottom => '底部';

  @override
  String get authenticatorPlacementTop => '顶部';

  @override
  String get authenticatorInterchangeSection => '导入与导出';

  @override
  String get scanQrCodeTooltip => '扫描二维码';

  @override
  String get qrScannerTitle => '扫描二维码';

  @override
  String get qrScannerHint => '将二维码对齐在框内';

  @override
  String get qrCodeScannedSuccess => '二维码扫描成功';

  @override
  String get invalidQrCodeError => '无效的双重验证二维码';

  @override
  String get immediateAutoLockOptionSubtitle => '屏幕熄灭或应用进入后台时立即锁定';

  @override
  String get autoLockIndicatorLocksImmediately => '立即锁定';

  @override
  String get quickActionLockModeLeaveAsFoundLabel => '保持原有状态';

  @override
  String get quickActionLockModeLeaveAsFoundSubtitle => '仅在保存前处于锁定状态时锁定';

  @override
  String get quickActionLockModeAlwaysLockLabel => '始终锁定';

  @override
  String get quickActionLockModeAlwaysLockSubtitle => '保存后立即锁定保险库';

  @override
  String get quickActionLockModeLeaveOpenLabel => '保持解锁';

  @override
  String get quickActionLockModeLeaveOpenSubtitle => '保持保险库开启并遵循自动锁定计时器';

  @override
  String get textEditorThemeMenuItem => '编辑器外观…';

  @override
  String get textEditorThemeSheetTitle => '编辑器外观';

  @override
  String get textEditorBackgroundSectionTitle => '背景';

  @override
  String get textEditorSyntaxThemeSectionTitle => '语法主题';

  @override
  String get textEditorBackgroundMatchTheme => '跟随主题';

  @override
  String get textEditorBackgroundAmoledBlack => 'AMOLED 纯黑';

  @override
  String get textEditorBackgroundDarkSlate => '深青灰';

  @override
  String get textEditorBackgroundClassicLight => '经典浅色';

  @override
  String get textEditorBackgroundSepia => '复古羊皮纸 (Sepia)';

  @override
  String get textEditorSyntaxThemeAuto => '自动';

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
  String get textEditorRelativeLineNumbersLabel => '相对行号';

  @override
  String get textEditorRelativeLineNumbersDescription => '显示每行相对于光标的距离，而非绝对行号';

  @override
  String get textEditorAutoSaveLabel => '自动保存';

  @override
  String get textEditorShowLineNumbersLabel => '显示行号';

  @override
  String get textEditorShowAccessoryBarLabel => '显示键盘辅助快捷栏';

  @override
  String textEditorFontSizeLabel(int size) {
    return '字体大小: $size pt';
  }

  @override
  String get textEditorCustomizeKeyBarLabel => '自定义快捷符号';

  @override
  String get textEditorCustomizeKeyBarDescription => '编辑和重新排列键盘上方的符号';

  @override
  String get textEditorCustomizeKeyBarTitle => '自定义符号';

  @override
  String get textEditorCustomizeKeyBarHint => '用空格分隔符号';

  @override
  String get textEditorSaveAsMenuItem => '另存为…';

  @override
  String get textEditorSaveAsDialogTitle => '另存为';

  @override
  String get textEditorSaveAsButton => '另存为';

  @override
  String get textEditorFileAlreadyExistsError => '此处已存在同名文件';

  @override
  String get textEditorProjectFilesTitle => '项目文件';

  @override
  String get textEditorResetToDefault => '恢复默认设置';

  @override
  String get textEditorLivePreviewTitle => '实时预览';

  @override
  String get textEditorReadOnly => '只读';

  @override
  String get selectImageTitle => '选择图片';

  @override
  String get noImagesFoundMessage => '此文件夹中未找到图片。';

  @override
  String get textEditorShowSymbolsBarLabel => '显示符号栏';

  @override
  String get textEditorShowSymbolsBarDescription => '显示快速输入符号与标点栏';

  @override
  String get textEditorShowActionsBarLabel => '显示操作栏';

  @override
  String get textEditorCustomizeActionsLabel => '自定义操作按钮';

  @override
  String get textEditorCustomizeActionsTitle => '自定义操作';

  @override
  String get actionRedo => '重做';

  @override
  String get actionCursorLeft => '光标向左';

  @override
  String get actionCursorRight => '光标向右';

  @override
  String get actionSelectWord => '选择单词';

  @override
  String get actionCut => '剪切';

  @override
  String get actionFind => '查找与替换';

  @override
  String get actionWordWrap => '自动换行';

  @override
  String get actionGoToLine => '跳转到行';

  @override
  String get actionGoToStart => '跳转至开头';

  @override
  String get actionGoToEnd => '跳转至末尾';

  @override
  String get actionIndent => '增加缩进';

  @override
  String get actionOutdent => '减少缩进';

  @override
  String get actionFormat => '格式化代码';

  @override
  String get actionReadOnly => '只读';

  @override
  String get screenLockOnlyAutoLockOption => '仅屏幕锁定';

  @override
  String get screenLockOnlyAutoLockOptionSubtitle => '仅在屏幕关闭时锁定 — 应用进入后台时不锁定';

  @override
  String get authenticatorScanQrSubtitle => '扫描单个验证码或 Google 身份验证器转移二维码';

  @override
  String get authenticatorImportBackupsSubtitle =>
      '从 Aegis、2FAS、Bitwarden、Ente、Proton 或 andOTP 备份导入';

  @override
  String authenticatorGoogleAuthImportSuccess(int count) {
    return '已从 Google 身份验证器导入 $count 个账号';
  }

  @override
  String get authenticatorMultiQrTitle => '检测到其他二维码';

  @override
  String get authenticatorMultiQrMessage =>
      'Google Authenticator将此导出拆分为多个二维码。要扫描下一个吗？';

  @override
  String get authenticatorScanNextQr => '扫描下一个';

  @override
  String authenticatorGoogleAuthImportError(String error) {
    return '导入 Google 身份验证器二维码失败：$error';
  }

  @override
  String get passwordInterchangeOptionalPasswordHelper => '仅当此备份受密码保护时才需要';

  @override
  String authenticatorSingleAccountImportedHint(String title) {
    return '已填入第一个账户（$title）。要导入全部账户，请在安全项目界面扫描。';
  }

  @override
  String get authenticatorHotpReadOnlyError => '保险库为只读——无法推进HOTP计数器。';

  @override
  String get authenticatorHotpSaveError => '无法保存新的 HOTP 计数器。';

  @override
  String get authenticatorGenerateNextCode => '生成下一个验证码';

  @override
  String get actionSelectAll => '全选';

  @override
  String get textEditorSelectAllMenuItem => '全选';

  @override
  String get textEditorShowCaretScrubberLabel => '显示光标滑块';

  @override
  String get textEditorShowCaretScrubberDescription => '用于精确定位光标的滑动条';

  @override
  String get textEditorShowStatusBarLabel => '显示状态栏';

  @override
  String textEditorCursorPosition(int line, int column) {
    return '第 $line 行，第 $column 列';
  }

  @override
  String get textEditorNewFileTooltip => '新建文件';

  @override
  String get textEditorCloseOtherTabs => '关闭其他';

  @override
  String get textEditorCloseAllTabs => '关闭所有';

  @override
  String get textEditorRevertToSaved => '还原到已保存状态';

  @override
  String get textEditorRevertDialogTitle => '放弃更改？';

  @override
  String get textEditorRevertDialogMessage => '要放弃未保存的编辑并从保险库重新加载文件吗？';

  @override
  String get revertButton => '还原';

  @override
  String get textEditorNewFolderTooltip => '新建文件夹';

  @override
  String get textEditorNewFolderFieldLabel => '文件夹名称';

  @override
  String get textEditorRenameMenuItem => '重命名';

  @override
  String get textEditorRenameDialogTitle => '重命名';

  @override
  String get textEditorMoveToMenuItem => '移动到...';

  @override
  String get textEditorMoveToDialogTitle => '移动到文件夹';

  @override
  String get textEditorMoveHereButton => '移动到此处';

  @override
  String textEditorDeleteConfirmTitle(String name) {
    return '删除 $name？';
  }

  @override
  String textEditorDeleteConfirmMessage(String name) {
    return '要删除“$name”吗？无法撤销。';
  }

  @override
  String get videoEditorEditAction => '编辑视频';

  @override
  String get videoEditorExportAction => '导出';

  @override
  String get videoEditorTimelineLabel => '视频时间线';

  @override
  String get videoEditorSetStart => '设置起点';

  @override
  String get videoEditorSetEnd => '设置终点';

  @override
  String get videoEditorAddSegment => '添加';

  @override
  String get videoEditorSplit => '拆分';

  @override
  String get videoEditorModeKeep => '保留';

  @override
  String get videoEditorModeCutOut => '剪出';

  @override
  String get videoEditorNoSegments => '暂无片段。移动播放指针并点击“添加”。';

  @override
  String videoEditorOutputSummary(int count, String duration) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '输出：$count 个片段 · $duration',
    );
    return '$_temp0';
  }

  @override
  String get videoEditorBoundaryInvalid => '这会导致片段过短。';

  @override
  String get videoEditorNoRoom => '此处没有放置片段的空间。';

  @override
  String get videoEditorNothingToExport => '没有可导出的内容。';

  @override
  String get videoEditorReadOnly => '此保管库为只读模式，因此无法保存编辑后的视频。';

  @override
  String videoEditorLoadFailed(String message) {
    return '无法打开此视频：$message';
  }

  @override
  String get videoEditorZoomIn => '放大';

  @override
  String get videoEditorZoomOut => '缩小';

  @override
  String get videoEditorZoomFit => '适应屏幕';

  @override
  String get videoEditorPrevFrame => '上一帧';

  @override
  String get videoEditorNextFrame => '下一帧';

  @override
  String get videoEditorPrevKeyframe => '上一个关键帧';

  @override
  String get videoEditorNextKeyframe => '下一个关键帧';

  @override
  String get videoEditorExporting => '正在导出视频';

  @override
  String videoEditorCutting(int current, int total) {
    return '正在剪辑片段 $current / $total';
  }

  @override
  String get videoEditorCuttingOne => '正在剪辑…';

  @override
  String get videoEditorSaving => '正在保存…';

  @override
  String videoEditorSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已保存 $count 个视频',
    );
    return '$_temp0';
  }

  @override
  String get videoEditorAudioDropped => '无法复制部分音轨。';

  @override
  String videoEditorExportFailed(String message) {
    return '导出失败：$message';
  }

  @override
  String get videoEditorExportCancelled => '导出已取消';

  @override
  String get videoEditorExportTitle => '导出';

  @override
  String videoEditorExportSummary(int count, String duration) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个片段 · $duration',
    );
    return '$_temp0';
  }

  @override
  String get videoEditorExportMerge => '合并为一个视频';

  @override
  String get videoEditorExportSeparate => '保存为单独的视频';

  @override
  String get videoEditorLosslessNote =>
      '剪辑为无损：不会重新编码。片段从起点前的关键帧开始，到终点后的关键帧结束。时间轴下方的条形显示将保存的内容。';

  @override
  String get videoEditorAnalyzing => '正在分析视频…';

  @override
  String get videoEditorDiscardTitle => '放弃编辑？';

  @override
  String get videoEditorDiscardMessage => '有未保存的更改。要放弃吗？';

  @override
  String get videoEditorDiscardAction => '放弃';

  @override
  String get videoEditorPreviewCut => '预览剪辑';

  @override
  String get videoEditorSegments => '片段';

  @override
  String get videoEditorReplaceOriginal => '替换原视频';

  @override
  String get videoEditorCustomFileName => '输出文件名';

  @override
  String get videoEditorSubtitlesWarning => '无损导出无法保留内嵌字幕轨道。';

  @override
  String get videoEditorRemoveSection => '删除片段';

  @override
  String get fileSkinScreenTitle => '文件管理器皮肤';

  @override
  String get fileSkinSectionHeader => '外观';

  @override
  String get fileSkinEntryTitle => '皮肤';

  @override
  String get fileSkinPreviewHeader => '预览';

  @override
  String get fileSkinPresetsHeader => '皮肤';

  @override
  String get fileSkinFoldersHeader => '文件夹';

  @override
  String get fileSkinTextHeader => '文本';

  @override
  String get fileSkinIconStyleLabel => '图标样式';

  @override
  String get fileSkinContainerLabel => '图标背景';

  @override
  String get fileSkinIconColorLabel => '图标颜色';

  @override
  String get fileSkinCustomIconColorLabel => '自定义图标颜色';

  @override
  String get fileSkinNameColorLabel => '名称颜色';

  @override
  String get fileSkinDetailsColorLabel => '详细信息颜色';

  @override
  String get fileSkinMonospaceLabel => '等宽名称';

  @override
  String get fileSkinMonospaceDesc => '对文件和文件夹名称使用等宽字体';

  @override
  String get fileSkinIconFamilyDefault => '默认';

  @override
  String get fileSkinIconFamilyRounded => '圆角';

  @override
  String get fileSkinIconFamilySharp => '直角';

  @override
  String get fileSkinContainerFilled => '实心';

  @override
  String get fileSkinContainerOutlined => '轮廓';

  @override
  String get fileSkinContainerNone => '无';

  @override
  String get fileSkinColorAuto => '自动';

  @override
  String get fileSkinColorAccent => '主题强调色';

  @override
  String get fileSkinColorNeutral => '中性';

  @override
  String get fileSkinColorCustom => '自定义';

  @override
  String get fileSkinColorDefault => '默认';

  @override
  String get fileSkinPresetClassic => '经典';

  @override
  String get fileSkinPresetMinimalOutline => '极简轮廓';

  @override
  String get fileSkinPresetFrames => '边框';

  @override
  String get fileSkinPresetVivid => '鲜艳';

  @override
  String get fileSkinPresetTerminal => '终端';

  @override
  String get fileSkinPresetCustom => '自定义';

  @override
  String get compositeArchiveCarrierBlockingWarning =>
      '请移除压缩包后继续。压缩包不能用作复合载体，因为添加保险库可能会损坏它们。';

  @override
  String get compositeArchiveCarrierRowWarning => '不支持此压缩包，请将其从所选文件中移除。';

  @override
  String get videoEditorKeepModeDescription => '导出选中的片段并舍弃其余部分。';

  @override
  String get videoEditorCutOutModeDescription => '移除选中的片段并导出剩余视频。';

  @override
  String get tapEdgesToNavigateTitle => '点按屏幕边缘进行导航';

  @override
  String get doubleTapPlayPauseTitle => '双击播放/暂停';

  @override
  String get doubleTapSkipTitle => '双击跳转';

  @override
  String get doubleTapSkipDurationTitle => '跳转时长';

  @override
  String get loopPlaylistTitle => '循环播放列表';

  @override
  String get showFileNamesInMediaNotificationTitle => '在媒体通知中显示文件名';

  @override
  String get showFileNamesInMediaNotificationSubtitle =>
      '在通知、锁屏和已连接的设备上显示解密后的文件名。';

  @override
  String get textEditorEncodingTooltip => '文本编码';

  @override
  String get textEditorEncodingEncodeError => '部分字符无法使用此编码保存。';

  @override
  String get textEditorShowTabBarLabel => '显示编辑器标签页';

  @override
  String get textEditorAutoHideTabBarLabel => '滚动时隐藏标签页';

  @override
  String get textEditorAutoHideTabBarDescription => '向下滚动时隐藏标签栏，向上滚动时重新显示。';

  @override
  String get lockWaitingForOperationsMessage => '正在等待当前操作完成后再锁定…';

  @override
  String get mirrorSyncActivityLabel => '正在将保险库更改保存到存储空间';

  @override
  String get seekGestureSensitivityTitle => '搜索手势灵敏度';

  @override
  String get volumeGestureSensitivityTitle => '音量手势灵敏度';

  @override
  String get brightnessGestureSensitivityTitle => '亮度手势灵敏度';

  @override
  String get thumbnailSettingsHeader => '缩略图生成';

  @override
  String get thumbnailGenerationStrategyTitle => '缩略图帧策略';

  @override
  String get thumbnailFirstFrameOption => '第一帧';

  @override
  String get thumbnailPercentageFrameOption => '指定位置的帧';

  @override
  String get thumbnailHybridOption => '混合（跳过空白开头）';

  @override
  String get thumbnailFramePositionTitle => '首选帧位置';

  @override
  String get volumeBoostHeader => '音量增强';

  @override
  String get volumeBoostTitle => '启用音量增强';

  @override
  String get volumeBoostGainTitle => '增强幅度';

  @override
  String get decoderSelectionHeader => '解码器选择';

  @override
  String get videoDecoderTitle => '视频解码器';

  @override
  String get audioDecoderTitle => '音频解码器';

  @override
  String get decoderAutoOption => '自动';

  @override
  String get decoderHardwareOption => '硬件';

  @override
  String get decoderSoftwareOption => '软件';

  @override
  String get decoderFfmpegOption => 'FFmpeg';

  @override
  String get autoSyncLocalRootDeleteWarningTitle => '要删除本地存储根目录中的文件吗？';

  @override
  String get autoSyncLocalRootDeleteWarningMessage =>
      '此单向同步会扫描整个本地存储根目录。启用“导入后删除源文件”后，已复制到保险库并通过SHA-256验证的文件会从设备中删除。仅在确定要删除这些原文件时再继续。';

  @override
  String get autoSyncLocalRootDeleteWarningConfirm => '我已了解';

  @override
  String get autoSyncScheduledTitle => '保险库锁定时每天运行';

  @override
  String get autoSyncScheduledSubtitle =>
      '应用关闭时在后台运行。Android可能会延迟运行或中止耗时较长的任务。完成后保险库会重新锁定。';

  @override
  String get autoSyncScheduledSetupRequired => '需要启用完整自动化权限并保存保险库密码。';

  @override
  String get autoSyncScheduledConfigure => '设置后台访问权限';

  @override
  String get autoSyncScheduleWarningTitle => '启用计划同步？';

  @override
  String get autoSyncScheduleWarningMessage =>
      '应用每天在后台解锁此保险库一次，并在同步后重新锁定。Android可能会延迟运行。启用导入后删除时，只有在保险库副本提交且大小和SHA-256都匹配后，才会删除源文件。';

  @override
  String get autoSyncScheduleEnable => '启用计划';

  @override
  String get autoSyncScheduleNotificationRequired =>
      '请允许通知，以便Android在后台同步期间显示“Syncing vault...”。';

  @override
  String get autoSyncScheduleFailed => '规则已保存，但无法启用计划同步。';

  @override
  String get autoSyncSavedScheduled => '规则和每日计划已保存。';

  @override
  String get autoSyncScheduledTimeTitle => '每日运行时间';

  @override
  String get autoSyncScheduledTimeSubtitle =>
      '设备本地时间。测试时可选择一两分钟后的时间；Android可能会稍后才运行。';

  @override
  String get autoSyncExactAlarmAccessTitle => '允许每日同步使用精确闹钟？';

  @override
  String get autoSyncExactAlarmAccessMessage =>
      'Android要求授予“闹钟和提醒”权限，才能在应用关闭时启动每日同步。请在下一屏幕允许，然后返回此处，重新开启定时同步。';

  @override
  String get autoSyncExactAlarmAccessOpen => '打开设置';

  @override
  String get autoSyncExactAlarmAccessUnavailable =>
      '无法打开Android闹钟设置。请手动为Vault Explorer启用“闹钟和提醒”，然后重试。';

  @override
  String get localStoragePermissionTitle => '允许访问本地存储';

  @override
  String get localStorageGrantAccess => '授予访问权限';

  @override
  String get hideStorageLocationsTitle => '隐藏存储位置？';

  @override
  String get hideStorageLocationsPrompt =>
      '未授予所有文件访问权限。要从侧边栏隐藏本地存储和已添加的位置吗？之后可在设置中重新显示。';

  @override
  String get hide => '隐藏';

  @override
  String get adjustmentsSheetTitle => '调整';

  @override
  String get adjustmentBrightness => '亮度';

  @override
  String get adjustmentContrast => '对比度';

  @override
  String get adjustmentSaturation => '饱和度';

  @override
  String get adjustmentHue => '色调';

  @override
  String get adjustmentGamma => '伽马';

  @override
  String get adjustmentsApplyToAll => '应用到所有文件';

  @override
  String get adjustmentsCompareHold => '按住以对比';

  @override
  String get adjustmentPresetVivid => '鲜艳';

  @override
  String get adjustmentPresetBlackAndWhite => '黑白';

  @override
  String get adjustmentPresetWarm => '暖色';

  @override
  String get adjustmentPresetCool => '冷色';

  @override
  String get videoFilePropertiesSectionHeader => '视频与音频';

  @override
  String get durationLabel => '时长';

  @override
  String get rotationLabel => '旋转';

  @override
  String get videoBitrateLabel => '视频码率';

  @override
  String get audioBitrateLabel => '音频码率';

  @override
  String get sampleRateLabel => '采样率';

  @override
  String get audioChannelsLabel => '音频声道';

  @override
  String get subtitleTracksLabel => '字幕轨道';

  @override
  String get skinActionAccent => '操作强调色';

  @override
  String get skinEmphasisForActionIconsActiveControlsProgressAndLinks =>
      '用于操作图标、活动控件、进度和链接的强调。';

  @override
  String get skinTextAndIconsOnAccentButtons => '强调按钮上的文本和图标';

  @override
  String get skinForegroundForButtonsFilledWithTheActionAccentColor =>
      '使用操作强调色填充的按钮的前景色。';

  @override
  String get skinSelectionAndIconTileBackground => '选定项和图标平铺背景';

  @override
  String get skinSelectedFilesAndVaultFormat076e52 =>
      '选定文件和保管库格式图标平铺使用此颜色。悬浮按钮填充有其独立设置。';

  @override
  String get skinTextAndIconsOnSelectionColors => '选择颜色上的文本和图标';

  @override
  String get skinForegroundForIconTilesAndOtherPrimaryContainerSurfaces =>
      '图标平铺及其他主要容器表面的前景色。';

  @override
  String get skinSteadyMainAccent => '固定主强调色';

  @override
  String get skinAPrimaryAccentThatStaysTheSameInLightAndDarkSurfaces =>
      '在浅色和深色表面上保持一致的主要强调色。';

  @override
  String get skinMutedSteadyMainAccent => '柔和固定主强调色';

  @override
  String get skinASofterVersionOfTheSteadyPrimaryAccent => '固定主要强调色的更柔和版本。';

  @override
  String get skinTextOnSteadyMainAccent => '固定主强调色上的文本';

  @override
  String get skinForegroundForPrimaryFixedColors => '主要固定颜色的前景色。';

  @override
  String get skinMutedTextOnSteadyMainAccent => '固定主强调色上的柔和文本';

  @override
  String get skinSecondaryForegroundForPrimaryFixedColors => '主要固定颜色的辅助前景色。';

  @override
  String get skinSecondaryAccent => '辅助强调色';

  @override
  String get skinSupportingActionsAndLessProminentHighlights => '次要操作和较不显著的高亮。';

  @override
  String get skinTextOnSecondaryAccent => '辅助强调色上的文本';

  @override
  String get skinLabelsAndIconsOnSecondaryColoredAreas => '辅助颜色区域上的标签和图标。';

  @override
  String get skinSecondaryBackground => '次要背景';

  @override
  String get skinSoftFillForSupportingContent => '辅助内容的柔和填充。';

  @override
  String get skinTextOnSecondaryBackgrounds => '次要背景上的文本';

  @override
  String get skinForegroundForSecondaryContainers => '次要容器的前景色。';

  @override
  String get skinSteadySecondaryAccent => '固定辅助强调色';

  @override
  String get skinASecondaryAccentThatStaysTheSameAcrossSurfaces =>
      '在不同表面间保持一致的辅助强调色。';

  @override
  String get skinMutedSteadySecondaryAccent => '柔和固定辅助强调色';

  @override
  String get skinASofterVersionOfTheSteadySecondaryAccent => '固定辅助强调色的更柔和版本。';

  @override
  String get skinTextOnSteadySecondaryAccent => '固定辅助强调色上的文本';

  @override
  String get skinForegroundForSecondaryFixedColors => '辅助固定颜色的前景色。';

  @override
  String get skinMutedTextOnSteadySecondaryAccent => '固定辅助强调色上的柔和文本';

  @override
  String get skinSecondaryForegroundForSecondaryFixedColors => '辅助固定颜色的辅助前景色。';

  @override
  String get skinExtraAccentColor => '附加强调色';

  @override
  String get skinDecorativeHighlightsAndContrastingAccents => '装饰性高亮与对比强调。';

  @override
  String get skinTextOnExtraAccent => '附加强调色上的文本';

  @override
  String get skinLabelsAndIconsOnTertiaryColoredAreas => '第三级颜色区域上的标签和图标。';

  @override
  String get skinExtraAccentBackground => '附加强调背景';

  @override
  String get skinSoftFillForTertiaryContent => '第三级内容的柔和填充。';

  @override
  String get skinTextOnExtraAccentBackgrounds => '附加强调背景上的文本';

  @override
  String get skinForegroundForTertiaryContainers => '第三级容器的前景色。';

  @override
  String get skinSteadyExtraAccent => '固定附加强调色';

  @override
  String get skinATertiaryAccentThatStaysTheSameAcrossSurfaces =>
      '在不同表面间保持一致的第三级强调色。';

  @override
  String get skinMutedSteadyExtraAccent => '柔和固定附加强调色';

  @override
  String get skinASofterVersionOfTheSteadyTertiaryAccent => '固定第三级强调色的更柔和版本。';

  @override
  String get skinTextOnSteadyExtraAccent => '固定附加强调色上的文本';

  @override
  String get skinForegroundForTertiaryFixedColors => '第三级固定颜色的前景色。';

  @override
  String get skinMutedTextOnSteadyExtraAccent => '固定附加强调色上的柔和文本';

  @override
  String get skinSecondaryForegroundForTertiaryFixedColors => '第三级固定颜色的辅助前景色。';

  @override
  String get skinErrorColor => '错误颜色';

  @override
  String get skinErrorsDestructiveActionsAndInvalidInput => '错误、破坏性操作和无效输入。';

  @override
  String get skinTextOnErrorColor => '错误颜色上的文本';

  @override
  String get skinLabelsAndIconsOnErrorColoredAreas => '错误颜色区域上的标签和图标。';

  @override
  String get skinErrorBackground => '错误背景';

  @override
  String get skinSoftFillBehindErrorMessages => '错误消息背后的柔和填充。';

  @override
  String get skinTextOnErrorBackgrounds => '错误背景上的文本';

  @override
  String get skinForegroundForErrorContainers => '错误容器的前景色。';

  @override
  String get skinPageBackground => '页面背景';

  @override
  String get skinTheMainBackgroundBehindAppContent => '应用内容背后的主要背景。';

  @override
  String get skinMainTextAndIcons => '主文本和图标';

  @override
  String get skinPrimaryContentDrawnOnPageAndCardBackgrounds =>
      '在页面和卡片背景上绘制的主要内容。';

  @override
  String get skinDimmedBackground => '暗淡背景';

  @override
  String get skinTheDarkestNeutralSurfaceLayer => '最暗的中性表面层。';

  @override
  String get skinBrightBackground => '明亮背景';

  @override
  String get skinTheLightestNeutralSurfaceLayer => '最亮的中性表面层。';

  @override
  String get skinDeepestCardLayer => '最深卡片层';

  @override
  String get skinTheLowestAndQuietestSurfaceContainer => '层级最低、最隐蔽的表面容器。';

  @override
  String get skinLowCardLayer => '低层卡片层';

  @override
  String get skinSubtleCardsAndRecessedAreas => '微妙的卡片和凹陷区域。';

  @override
  String get skinStandardCardLayer => '标准卡片层';

  @override
  String get skinCommonCardsAndGroupedContent => '常规卡片和分组内容。';

  @override
  String get skinRaisedCardLayer => '凸起卡片层';

  @override
  String get skinRaisedCardsMenusAndAppBars => '凸起卡片、菜单和应用栏。';

  @override
  String get skinTopCardLayer => '顶层卡片层';

  @override
  String get skinProminentPanelsAndSelectedSurfaces => '醒目面板和选定表面。';

  @override
  String get skinSecondaryTextAndIcons => '次要文本和图标';

  @override
  String get skinDetailsHintsAndSupportingLabels => '详细信息、提示和辅助标签。';

  @override
  String get skinStrongBorder => '粗边框';

  @override
  String get skinVisibleBordersAndSeparators => '可见边框和分隔线。';

  @override
  String get skinSubtleBorder => '精细边框';

  @override
  String get skinQuietOutlinesAndLowEmphasisSeparators => '柔和轮廓与低强调分隔线。';

  @override
  String get skinShadowTint => '阴影色调';

  @override
  String get skinTintUsedByElevatedSurfaces => '凸起表面使用的色调。';

  @override
  String get skinModalBackdrop => '模态背景遮罩';

  @override
  String get skinTintBehindDialogsAndModalSheets => '对话框和模态面板背后的底色。';

  @override
  String get skinInvertedSurface => '反转表面';

  @override
  String get skinAContrastingSurfaceForInverseElements => '用于反转元素的高对比度表面。';

  @override
  String get skinTextOnInvertedSurfaces => '反转表面上的文本';

  @override
  String get skinForegroundUsedOverInverseSurfaces => '在反转表面上使用的前景色。';

  @override
  String get skinInvertedMainAccent => '反转主强调色';

  @override
  String get skinPrimaryAccentUsedOnInverseSurfaces => '在反转表面上使用的主要强调色。';

  @override
  String get skinElevationTint => '仰角高度色调';

  @override
  String get skinTintAppliedToElevatedSurfaces => '应用于凸起表面的色调。';

  @override
  String get skinSuccessColor => '成功颜色';

  @override
  String get skinCompletedActionsAndPositiveStatus => '已完成的操作和良好状态。';

  @override
  String get skinTextOnSuccessColor => '成功颜色上的文本';

  @override
  String get skinForegroundForSuccessColoredContent => '成功颜色内容的前景色。';

  @override
  String get skinSuccessBackground => '成功背景';

  @override
  String get skinSoftFillBehindPositiveStatusMessages => '正面状态消息背后的柔和填充。';

  @override
  String get skinTextOnSuccessBackgrounds => '成功背景上的文本';

  @override
  String get skinForegroundForSuccessContainers => '成功容器的前景色。';

  @override
  String get skinWarningColor => '警告颜色';

  @override
  String get skinCautionAttentionAndPendingStatus => '注意、警示和待处理状态。';

  @override
  String get skinTextOnWarningColor => '警告颜色上的文本';

  @override
  String get skinForegroundForWarningColoredContent => '警告颜色内容的前景色。';

  @override
  String get skinWarningBackground => '警告背景';

  @override
  String get skinSoftFillBehindWarningMessages => '警告消息背后的柔和填充。';

  @override
  String get skinTextOnWarningBackgrounds => '警告背景上的文本';

  @override
  String get skinForegroundForWarningContainers => '警告容器的前景色。';

  @override
  String get skinBookmarkColor => '书签颜色';

  @override
  String get skinSavedAndBookmarkedItems => '已保存和添加书签的项目。';

  @override
  String get skinMainActions => '主要操作';

  @override
  String get skinPrimaryButtonsSelectionsAndFixedPrimaryAccents =>
      '主要按钮、选择和固定主强调色。';

  @override
  String get skinSupportingAccents => '辅助强调色';

  @override
  String get skinSecondaryAndTertiaryHighlightsAndTheirTextColors =>
      '辅助和第三级高亮及其文本颜色。';

  @override
  String get skinErrorMessagesAndDestructiveOrInvalidStates =>
      '错误消息以及破坏性或无效状态。';

  @override
  String get skinPagesCardsAndText => '页面、卡片和文本';

  @override
  String get skinAppBackgroundsCardsMenusAndForegroundText =>
      '应用背景、卡片、菜单和前景文本。';

  @override
  String get skinBordersAndOverlays => '边框和覆层';

  @override
  String get skinOutlinesShadowsAndModalBackdrops => '轮廓、阴影和模态遮罩。';

  @override
  String get skinCustomizeSkin => '自定义皮肤';

  @override
  String get skinLight => '浅色';

  @override
  String get skinDark => '深色';

  @override
  String get skinEditor => '编辑器';

  @override
  String get skinSkinDetails => '皮肤详情';

  @override
  String get skinSkinName => '皮肤名称';

  @override
  String get skinMyCustomSkin => '我的自定义皮肤';

  @override
  String get skinLightColors => '浅色调';

  @override
  String get skinDarkColors => '深色调';

  @override
  String get skinPageAndActions => '页面与操作';

  @override
  String get skinAppBar => '应用栏';

  @override
  String get skinTitleAndIcons => '标题和图标';

  @override
  String get skinFloatingActionButton => '悬浮操作按钮';

  @override
  String get skinButtonFill => '按钮填充';

  @override
  String get skinButtonIcon => '按钮图标';

  @override
  String get skinFineTuneAppColors => '微调应用颜色';

  @override
  String get skinStatusAndBookmarkColors => '状态和书签颜色';

  @override
  String get skinTheCustomSkinIsActive971ce3 =>
      '自定义皮肤立即生效，同时文件管理器和编辑器已设置为沿用应用皮肤。';

  @override
  String get skinEditorBackground => '编辑器背景';

  @override
  String get skinEditorLineNumbers => '编辑器行号';

  @override
  String get skinEditorTextColor => '代码文本颜色';

  @override
  String get skinEditorCursor => '编辑器光标';

  @override
  String get skinEditorSelectionHighlight => '编辑器选中高亮';

  @override
  String get skinEditorKeywords => '关键字';

  @override
  String get skinEditorTypes => '类型与类';

  @override
  String get skinEditorStrings => '字符串';

  @override
  String get skinEditorNumbers => '数字与值';

  @override
  String get skinEditorFunctions => '函数与方法';

  @override
  String get skinEditorComments => '注释';

  @override
  String get textEditorColorsSectionTitle => '编辑器颜色与字体';

  @override
  String get textEditorSyntaxColorsSectionTitle => '语法元素颜色';

  @override
  String get textEditorColorsCustomized => '已启用自定义颜色';

  @override
  String get textEditorFollowAppSkinNotice => '编辑器颜色遵循当前应用皮肤。';

  @override
  String get textEditorCustomizeColorsIndependently => '单独自定义颜色';

  @override
  String get textEditorDefaultFromTheme => '默认（来自主题）';

  @override
  String get skinFileManager => '文件管理器';

  @override
  String get skinDetailsTextColor => '详细信息文本颜色';

  @override
  String get skinUseTheAppSSupportingTextColor => '使用应用的辅助文本颜色';

  @override
  String get skinCustomColor => '自定义颜色';

  @override
  String get skinMonospaceFileNames => '等宽字体文件名';

  @override
  String get skinBackgroundBehindTheIcon => '图标背后的背景';

  @override
  String get skinIconColorSource => '图标颜色来源';

  @override
  String get skinUseTheAppSMainTextColor => '使用应用的主文本颜色';

  @override
  String get skinTextEditor => '文本编辑器';

  @override
  String get skinEditorBackgroundTemplate => '编辑器背景模板';

  @override
  String get skinSyntaxTemplate => '语法模板';

  @override
  String get skinDefaultVaultExplorerIcons => '默认 Vault Explorer 图标';

  @override
  String get skinSolidIcons => '实心图标';

  @override
  String get skinRoundedIcons => '圆角图标';

  @override
  String get skinOutlineIcons => '轮廓图标';

  @override
  String get skinSquareCornerIcons => '直角图标';

  @override
  String get skinTintedTileBehindTheIcon => '图标背后的着色平铺';

  @override
  String get skinOutlinedTileBehindTheIcon => '图标背后的轮廓平铺';

  @override
  String get skinNoTile => '无平铺';

  @override
  String get skinAutomaticFileTypeOrFolderColor => '自动 (文件类型或文件夹颜色)';

  @override
  String get skinUseTheMainAppAccent => '使用应用主强调色';

  @override
  String get skinUseAMutedNeutralColor => '使用柔和中性色';

  @override
  String get skinChooseAColorBelow => '在下方选择颜色';

  @override
  String get skinUseTheSyntaxThemeBackground => '使用语法主题背景';

  @override
  String get skinPureBlack => '纯黑';

  @override
  String get skinDarkSlate => '深灰石';

  @override
  String get skinCleanWhite => '纯净白';

  @override
  String get skinWarmSepia => '暖乌贼墨褐';

  @override
  String get skinAutomaticMatchLightOrDarkMode => '自动 (匹配浅色或深色模式)';

  @override
  String get skinRemoveSkin => '移除皮肤？';

  @override
  String get skinAppSkin => '应用皮肤';

  @override
  String get skinImportSkins => '导入皮肤';

  @override
  String get skinExportSkins => '导出皮肤';

  @override
  String get skinChooseACoordinatedLookForTheAppFileManagerAndEditor =>
      '为应用、文件管理器和编辑器选择协调统一的外观。 ';

  @override
  String get skinLightAndDarkSystemThemesUseMatchingPaletteVariants =>
      '浅色和深色系统主题使用相匹配的调色板变体。';

  @override
  String get skinEditCurrentSkin => '编辑当前皮肤';

  @override
  String get skinCreateASkinFromThisLook => '根据此外观创建皮肤';

  @override
  String get skinYourSkins => '您的皮肤';

  @override
  String get skinCustomAppFileManagerAndEditorColors => '自定义应用、文件管理器和编辑器颜色';

  @override
  String get skinMaterialColorsWithLightAndDarkVariants =>
      '具有浅色和深色变体的 Material 颜色';

  @override
  String get skinTrueBlackEditorAndDarkf97e8f => '纯黑编辑器和深色应用表面，搭配 OLED 强调色调色板';

  @override
  String get skinYourEditableAppFileManagerAndEditorColors =>
      '可编辑的应用、文件管理器和编辑器颜色';

  @override
  String get skinSkinActions => '皮肤操作';

  @override
  String get skinEditSkin => '编辑皮肤';

  @override
  String get skinExportSkin => '导出皮肤';

  @override
  String get skinRemoveSkinf09101 => '移除皮肤';

  @override
  String get skinDragAroundTheRingTo868d62 => '在色环上拖动以选择色相，然后在内部移动以调整明暗。';

  @override
  String get skinQuickColors => '快捷颜色';

  @override
  String get skinEnterAnExactColor => '输入准确颜色';

  @override
  String get skinOptionalRGBOrARGBValue => '可选的 RGB 或 ARGB 值';

  @override
  String get skinRGBARGB => 'RGB / ARGB';

  @override
  String get skinUseThisValue => '使用此值';

  @override
  String get skinDefaultLightDark => '默认 浅色 / 深色';

  @override
  String get skinOLEDPureBlack => 'OLED 纯黑';

  @override
  String get skinCustomSkin => '自定义皮肤';

  @override
  String skinImportSucceeded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已导入 # 个皮肤。',
    );
    return '$_temp0';
  }

  @override
  String skinImportFailed(String error) {
    return '无法导入皮肤：$error';
  }

  @override
  String skinExportFailed(String error) {
    return '无法导出皮肤：$error';
  }

  @override
  String skinRemoveConfirmation(String skin) {
    return '“$skin”将从您保存的皮肤中移除。';
  }

  @override
  String skinIconColorForItem(String item) {
    return '$item 图标颜色';
  }

  @override
  String skinNameColorForItem(String item) {
    return '$item 名称颜色';
  }

  @override
  String get skinExportedSingle => '皮肤已导出。';

  @override
  String get skinExportedMultiple => '皮肤已导出。';

  @override
  String get skinExportSkinsOnly => '仅皮肤';

  @override
  String get skinExportSkinsOnlySubtitle => '颜色和图标样式。可放心分享。';

  @override
  String get skinExportSkinsAndInterface => '皮肤和界面';

  @override
  String get skinExportSkinsAndInterfaceSubtitle =>
      '同时保存主题模式、工具栏和网格布局、编辑器外观以及媒体查看器布局。供您自己备份使用。';

  @override
  String get skinAppearanceExported => '皮肤和界面已导出。';

  @override
  String get skinImportInterfaceTitle => '应用界面设置？';

  @override
  String get skinImportInterfaceMessage =>
      '此文件还包含界面设置。应用后将替换您当前的主题模式、工具栏和网格布局、编辑器外观以及媒体查看器布局。';

  @override
  String get skinImportInterfaceApply => '应用';

  @override
  String get skinInterfaceApplied => '界面设置已应用。';

  @override
  String get automationBatterySettingsOpenFailedMessage =>
      '无法打开应用设置。请前往 设置 > 应用 > VaultExplorer > 电池 并选择“无限制”。';

  @override
  String get apkOpenPackageInstaller => '软件包安装程序';

  @override
  String get apkOpenAsZip => '作为 ZIP 打开';

  @override
  String get audioEditorEditAction => '编辑音频';

  @override
  String get audioEditorTimelineLabel => '音频时间轴';

  @override
  String get audioEditorAnalyzing => '正在读取音频…';

  @override
  String audioEditorLoadFailed(String message) {
    return '无法打开此音频文件：$message';
  }

  @override
  String get audioEditorReadOnly => '此保险库为只读，无法保存编辑后的音频。';

  @override
  String get audioEditorExporting => '正在导出音频';

  @override
  String audioEditorSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已保存 $count 个音频文件',
    );
    return '$_temp0';
  }

  @override
  String get audioEditorExportMerge => '合并为一个文件';

  @override
  String get audioEditorExportSeparate => '保存为多个独立文件';

  @override
  String get audioEditorReplaceOriginal => '替换原音频';

  @override
  String get audioEditorLosslessNote =>
      '剪辑为无损：音频直接复制，不重新编码。剪切点会落在最近的音频帧上，偏差仅几毫秒。标签和封面不会保留。';

  @override
  String get audioEditorCutOutModeDescription => '移除选中的片段并导出剩余部分。';

  @override
  String audioEditorUnsupportedFormat(String format) {
    return '此设备无法编辑$format文件。可以播放此文件，但无法导出。';
  }

  @override
  String get audioEditorPrevCutPoint => '上一个剪辑点';

  @override
  String get audioEditorNextCutPoint => '下一个剪辑点';

  @override
  String get audioEditorStepBack => '后退一步';

  @override
  String get audioEditorStepForward => '前进一步';

  @override
  String audioEditorReencodeBanner(String format) {
    return '$format音频无法原样复制，因此导出时会重新编码为AAC（.m4a）。';
  }

  @override
  String get audioEditorReencodeNote =>
      '此格式无法直接复制，因此导出的音频会重新编码为AAC。音质仍然很高，但并非逐位相同。剪切点精确落在您设置的位置。标签和封面不会保留。';

  @override
  String get mediaViewerActionAbLoop => 'A-B 循环';

  @override
  String abLoopStartMarkedMessage(String time) {
    return 'A 点已设为 $time。再次轻按以设置 B 点。';
  }

  @override
  String abLoopStartedMessage(String start, String end) {
    return '正在循环 $start – $end';
  }

  @override
  String get abLoopClearedMessage => 'A-B 循环已关闭';

  @override
  String get skinEditorPanelBackground => '编辑器面板背景';

  @override
  String get skinFollowAppSkin => '跟随应用皮肤';

  @override
  String get fileSkinManagedByAppSkinTitle => '文件管理器正在跟随应用皮肤';

  @override
  String get fileSkinManagedByAppSkinDescription =>
      '更改下方的预设或样式后，会保存独立的文件管理器皮肤，并关闭“跟随应用皮肤”。';

  @override
  String get skinFileManagerIndependentTitle => '文件管理器使用独立皮肤';

  @override
  String get skinFileManagerIndependentDescription =>
      '开启“跟随应用皮肤”即可在文件管理器中应用此皮肤。';

  @override
  String get skinChooseOrCreateSkin => '选择或创建皮肤';

  @override
  String get skinSkinShortcutCustomDescription =>
      '编辑应用全局颜色和共享标记。此页面上的组件覆盖设置会保留。';

  @override
  String get skinSkinShortcutPresetDescription => '浏览内置皮肤，或根据当前外观创建自定义皮肤。';

  @override
  String get fileSkinComponentStyling => '组件样式';

  @override
  String get textEditorStyling => '编辑器样式';

  @override
  String get audioFilePropertiesSectionHeader => '音频';

  @override
  String get audioTagsSectionHeader => '曲目信息';

  @override
  String get artistLabel => '艺术家';

  @override
  String get albumLabel => '专辑';

  @override
  String get yearLabel => '年份';

  @override
  String get genreLabel => '流派';

  @override
  String get audioTrackLabel => '曲目';

  @override
  String get bitDepthLabel => '位深度';

  @override
  String get colorModeLabel => '色彩模式';

  @override
  String get transparencyLabel => '透明度';

  @override
  String get animationLabel => '动画';

  @override
  String get orientationLabel => '方向';

  @override
  String get densityLabel => '像素密度';

  @override
  String get encodingLabel => '编码';

  @override
  String get skinEditorInterfaceText => '编辑器界面文字';

  @override
  String get equalizerTitle => '均衡器';

  @override
  String get equalizerPresetCustom => '自定义';

  @override
  String get equalizerPreampLabel => '前置放大';

  @override
  String get equalizerPreventClippingTitle => '防止削波';

  @override
  String get equalizerPreventClippingSubtitle => '仅在必要范围内降低整体音量，避免增强的频段失真';

  @override
  String get equalizerPresetFlat => '平坦';

  @override
  String get equalizerPresetBassBoost => '低音增强';

  @override
  String get equalizerPresetTrebleBoost => '高音增强';

  @override
  String get equalizerPresetVoice => '人声';

  @override
  String get equalizerPresetRock => '摇滚';

  @override
  String get equalizerPresetPop => '流行';

  @override
  String get equalizerPresetJazz => '爵士';

  @override
  String get equalizerPresetClassical => '古典';

  @override
  String get equalizerPresetElectronic => '电子';

  @override
  String get equalizerPresetLoudness => '响度';

  @override
  String get audioRecorder => '录音机';

  @override
  String get audioCapturedEncrypted => '音频已保存';

  @override
  String get audioMicPermissionRequiredMessage => '录制音频需要麦克风权限。';

  @override
  String get audioRecordingAllowMicrophone => '允许使用麦克风';

  @override
  String get audioRecordingStartTooltip => '开始录制';

  @override
  String get audioRecordingStopTooltip => '停止录制';

  @override
  String get audioRecordingPauseTooltip => '暂停';

  @override
  String get audioRecordingResumeTooltip => '继续';

  @override
  String get audioRecordingDiscardTitle => '放弃录音？';

  @override
  String get audioRecordingDiscardMessage => '这段未保存的录音将被永久删除。';

  @override
  String get skinAreaDashboard => '仪表盘';

  @override
  String get skinAreaDrawer => '侧边菜单';

  @override
  String get skinSharedPaletteTitle => '共享调色板';

  @override
  String get skinPagesTitle => '页面颜色';

  @override
  String get skinResetPageColors => '重置页面颜色';

  @override
  String get inPlaceEditDone => '完成';

  @override
  String get inPlaceEditTitle => '排列控制项';

  @override
  String get inPlaceEditHint => '在工具栏之间拖动操作或点击进行排列';

  @override
  String get inPlaceEditTopDock => '顶部栏';

  @override
  String get inPlaceEditBottomDock => '底部栏';

  @override
  String get inPlaceEditDragToRemove => '拖动至此移除';

  @override
  String get inPlaceEditAddToTop => '添加至顶部栏';

  @override
  String get inPlaceEditAddToBottom => '添加至底部栏';

  @override
  String get inPlaceEditEmptyDock => '将操作拖放至此处';

  @override
  String get inPlaceEditPlayerSettings => '播放器设置';

  @override
  String get inPlaceEditMoveToMore => '移动至“更多”菜单';

  @override
  String get inPlaceEditMoveToAdvanced => '移动至高级设置';

  @override
  String get inPlaceEditHideAction => '隐藏操作';

  @override
  String get inPlaceEditHidden => '已隐藏';

  @override
  String get textEditorAutoHideAppBarLabel => '自动隐藏应用栏';

  @override
  String get textEditorCopyToMenuItem => '复制到...';

  @override
  String get textEditorCopyToDialogTitle => '复制到文件夹';

  @override
  String get textEditorCopyHereButton => '复制到此处';

  @override
  String get textEditorDuplicateMenuItem => '创建副本';

  @override
  String get textEditorCopiedSuccessfully => '复制成功';

  @override
  String get textEditorSearchFilesHint => '筛选文件…';

  @override
  String get audioRecordingQualityLabel => '音频录制质量';

  @override
  String get audioRecordingQualityVoice => '语音';

  @override
  String get audioRecordingQualityStandard => '标准';

  @override
  String get audioRecordingQualityHigh => '高';

  @override
  String audioRecordingQualityDetails(String bitrate, String sampleRate) {
    return 'AAC · $bitrate kbps · $sampleRate kHz · 单声道';
  }

  @override
  String get audioEditorCompressTitle => '文件大小';

  @override
  String get audioEditorCompressOriginal => '原始';

  @override
  String audioEditorCompressEstimate(String size) {
    return '预计大小：约 $size';
  }

  @override
  String get audioEditorCompressNote =>
      '以较低码率重新编码为AAC：文件更小，音质更低。剪切点精确落在您设置的位置。标签和封面不会保留。';

  @override
  String get entropyStepTitle => '添加随机性';

  @override
  String get entropyIntro =>
      '在面板上用手指划出多变、不可预测的轨迹。您的动作会与设备的安全随机数生成器一起混入加密密钥和盐值，绝不会取代它。';

  @override
  String get entropyPadHint => '在此用手指涂画';

  @override
  String get entropyPadSemantics => '随机性面板。用手指在上面滑动以收集随机动作。';

  @override
  String entropyProgress(int percent) {
    return '正在收集随机性… $percent%';
  }

  @override
  String get entropyComplete => '已收集足够的随机性。可继续滑动以增加更多，或直接继续。';

  @override
  String get entropySkippedStatus => '已跳过。仅使用设备的安全随机数生成器。在面板上绘制即可重新添加随机性。';

  @override
  String get entropyPoolLabel => '随机池';

  @override
  String get entropySkip => '跳过，仅使用设备生成器';

  @override
  String get entropyReviewLabel => '随机性';

  @override
  String get entropyReviewUserAdded => '触摸动作 + 设备生成器';

  @override
  String get entropyReviewDeviceOnly => '仅设备生成器';

  @override
  String get automationCaptureSectionHeader => '相机与麦克风';

  @override
  String get automationAllowCaptureTitle => '允许相机和麦克风捕获';

  @override
  String get automationPermissionsSectionHeader => '权限';

  @override
  String get automationPermissionsIntro =>
      '这些是Android权限，因此适用于整个应用，而不仅是此保险库。仅列出此保险库设置可用的权限及其状态。';

  @override
  String get automationPermSetupNeededTitle => '需要设置';

  @override
  String get automationPermAlmostReadyTitle => '即将就绪';

  @override
  String get automationPermReadyTitle => '已就绪';

  @override
  String get automationPermReadyMessage => '此保管库自动化所需的所有设置均已就绪。';

  @override
  String get automationPermGrantButton => '授予';

  @override
  String get automationPermGranted => '已授予';

  @override
  String get automationPermTagRequired => '必需';

  @override
  String get automationPermTagRecommended => '推荐';

  @override
  String get automationPermTagOptional => '可选';

  @override
  String get automationPermDeniedMessage => '未授予权限。如果Android不再询问，请在应用设置中启用。';

  @override
  String get automationPermSettingsOpenFailedMessage =>
      '无法打开应用设置。请前往“设置 > 应用 > VaultExplorer > 权限”。';

  @override
  String get automationPermBatteryTitle => '无限制电池使用';

  @override
  String get automationPermBatteryDescription =>
      '允许在 VaultExplorer 完全关闭时通过自动化解锁此保管库。若未开启，Android 可能会拦截该操作。';

  @override
  String get automationPermNotificationsTitle => '通知';

  @override
  String get automationPermNotificationsDescription =>
      '显示导入、导出和同步的进度，以及录制运行中的状态指示器。';

  @override
  String get automationPermAllFilesTitle => '所有文件访问权限';

  @override
  String get automationPermAllFilesDescription =>
      '允许导入和导出操作使用普通文件路径（例如 /storage/emulated/0/…）。content:// 链接无需此权限。';

  @override
  String get automationPermCameraTitle => '相机';

  @override
  String get automationPermCameraDescription => '用于自动化拍摄的照片和录制的视频。';

  @override
  String get automationPermMicrophoneTitle => '麦克风';

  @override
  String get automationPermMicrophoneDescription => '用于录音和视频伴音。拍照和录像捕获时也会进行检查。';

  @override
  String get automationPermOverlayDescription =>
      '仅在 Android 14+ 上自动化应用通过广播（Broadcast）启动照片或视频捕获时才需要。若直接针对捕获 Activity，则不需要。';

  @override
  String automationPermSetupNeededMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '缺少$count项必需权限。授予之前，部分自动化操作会失败。',
    );
    return '$_temp0';
  }

  @override
  String automationPermAlmostReadyMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '有$count项推荐设置未开启。自动化可以运行，但可能不够稳定。',
    );
    return '$_temp0';
  }

  @override
  String get resetSizeOnLayoutChangeLabel => '切换布局时重置大小';

  @override
  String get resetSizeOnLayoutChangeDesc => '切换布局时，将列表缩放和网格/瀑布流列数恢复为默认值';

  @override
  String get resetVaultThumbnailsTitle => '将所有保险库重置为默认值';

  @override
  String get resetVaultThumbnailsSubtitle => '让所有保险库（包括有自己设置的）都遵循上方的缩略图默认值。';

  @override
  String resetVaultThumbnailsConfirmMessage(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count个保险库有各自的缩略图设置。要让它们改为使用默认设置吗？',
    );
    return '$_temp0';
  }

  @override
  String resetVaultThumbnailsDone(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个保险库现在已遵循默认值',
    );
    return '$_temp0';
  }

  @override
  String get scanAdjustCornersTitle => '调整边角';

  @override
  String get scanResultTitle => '已扫描页面';

  @override
  String get scanAutoDetectButton => '自动检测';

  @override
  String get scanFullImageButton => '完整图像';

  @override
  String get scanFilterColor => '彩色';

  @override
  String get scanFilterGrayscale => '灰度';

  @override
  String get scanHintSearching => '请将相机对准文档';

  @override
  String get scanHintFound => '已检测到文档';

  @override
  String get scanNoDocumentFound => '未检测到文档。请拖动边角以贴合页面。';

  @override
  String get scanProcessingFailed => '无法处理此页面';

  @override
  String get scanDetectingEdges => '正在检测边缘…';

  @override
  String get scanOutputPdf => 'PDF';

  @override
  String get scanOutputImages => '图片';

  @override
  String get scanPdfFailed => '无法创建PDF';

  @override
  String get settingsSearchHint => '搜索设置';

  @override
  String get settingsSearchClear => '清除搜索';

  @override
  String get settingsSearchNoResults => '没有匹配的设置';

  @override
  String get settingsSearchNoResultsHint => '请尝试其他关键词，或检查拼写。';

  @override
  String get settingsSearchUnavailable => '此选项仅在开启相关设置后显示。';

  @override
  String createArchiveCompressingSubtitle(String count, String size) {
    return '正在压缩 $count ($size)';
  }

  @override
  String createArchiveInsufficientSpace(String required, String available) {
    return '可用空间不足 — 需要 $required，仅剩 $available。';
  }

  @override
  String get createArchiveNameLabel => '压缩包名称';

  @override
  String get createArchiveNameHint => 'archive';

  @override
  String get createArchiveSelectFormatTooltip => '选择格式';

  @override
  String get createArchivePasswordLabel => '密码（可选）';

  @override
  String get createArchiveConfirmPasswordLabel => '确认密码';

  @override
  String get passphraseStrengthFair => '一般';

  @override
  String get createArchiveCompressionLevel => '压缩等级';

  @override
  String get createArchiveSplitVolumes => '分卷压缩';

  @override
  String get createArchiveSplitVolumeNone => '无';

  @override
  String get createArchiveCustomVolumeSizeLabel => '自定义分卷大小 (MB)';

  @override
  String get createArchiveCustomVolumeSizeHint => '例如 50';

  @override
  String get archiveCompressionStoreTitle => '仅存储 (0) — 不压缩';

  @override
  String get archiveCompressionFastTitle => '快速 (1–3) — 速度快';

  @override
  String get archiveCompressionNormalTitle => '标准 (5) — 均衡';

  @override
  String get archiveCompressionUltraTitle => '极限 (9) — 最小体积';

  @override
  String get fileAssocDocumentViewer => '应用内文档查看器';

  @override
  String get archiveCompressionMethodLabel => '压缩方法';

  @override
  String get browserTabsEnabledTitle => '使用文件管理器标签页';

  @override
  String get browserTabsEnabledSubtitle => '保持多个位置处于打开状态并在它们之间切换。';

  @override
  String get browserTabNew => '新标签页';

  @override
  String get browserTabClose => '关闭标签页';

  @override
  String get browserTabCloseOthers => '关闭其他标签页';

  @override
  String get browserTabDuplicate => '复制标签页';

  @override
  String get browserTabMoveToOtherPane => '移到另一个窗格';

  @override
  String get browserTabOpenInNewTab => '在新标签页中打开';

  @override
  String browserTabLimitReached(int max) {
    return '已达到标签页上限（$max）';
  }

  @override
  String get browserTabCloseToLeft => '关闭左侧标签页';

  @override
  String get browserTabCloseToRight => '关闭右侧标签页';

  @override
  String get dualPaneEnabledTitle => '使用双栏视图';

  @override
  String get dualPaneEnabledSubtitle => '屏幕足够宽时并排显示两个已打开的标签页。需要启用文件管理器标签页。';

  @override
  String get pressBackAgainToExit => '再按一次返回键退出';

  @override
  String get tabEdgeSwipeLabel => '标签页滑动手势';

  @override
  String get tabSwipeBetweenTabsTitle => '在标签页之间滑动';

  @override
  String get tabSwipeBetweenTabsOnDesc => '在文件夹上左右滑动，可切换到下一个或上一个标签页。';

  @override
  String get tabSwipeBetweenTabsOffDesc => '只能从标签栏切换标签页。下面两种滑动手势将在屏幕任意位置生效。';

  @override
  String get tabSwipeRightOnFirstTab => '在第一个标签页向右滑动';

  @override
  String get tabSwipeRightAnywhere => '在任意位置向右滑动';

  @override
  String get tabSwipeLeftOnLastTab => '在最后一个标签页向左滑动';

  @override
  String get tabSwipeLeftAnywhere => '在任意位置向左滑动';

  @override
  String get tabSwipeActionNewTab => '新建标签页';

  @override
  String get tabSwipeActionOpenDrawer => '打开侧边菜单';

  @override
  String get hideSidebarTooltip => '隐藏侧边菜单';

  @override
  String get showSidebarTooltip => '显示侧边菜单';

  @override
  String get tabSwipeActionLoopFirst => '循环到第一个标签页';

  @override
  String get tabSwipeActionLoopLast => '循环到最后一个标签页';

  @override
  String get tabSwipeActionNothing => '不执行任何操作';

  @override
  String get tabSwipeRightNothingDesc => '仍可从屏幕左边缘或菜单按钮打开侧边菜单。';

  @override
  String get tabSwipeRightLoopDesc =>
      '可从屏幕左边缘或菜单按钮打开侧边菜单。只有一个标签页时，该滑动会直接打开侧边菜单。';

  @override
  String get tabSwipeNewTabsFromStripDesc => '仍可从标签栏新建标签页。';

  @override
  String get tabSwipePreviewFirstTab => '第一个标签页';

  @override
  String get tabSwipePreviewLastTab => '最后一个标签页';

  @override
  String get appBarAtBottomLabel => '将应用栏显示在底部';

  @override
  String get appBarAtBottomDesc => '将应用栏从屏幕顶部移到底部，方便用拇指操作。';

  @override
  String get sectionNavigation => '导航';

  @override
  String get predictiveBackAnimationsLabel => '预测性返回动画';

  @override
  String get predictiveBackAnimationsDesc => '返回上一页时显示交互式预览和动画。';

  @override
  String get selectByIconLabel => '点按图标选择';

  @override
  String get selectByIconDesc => '在列表视图中，点按文件或文件夹的图标即可将其选中。关闭后，点按图标不会有任何反应。';

  @override
  String get doubleClickToOpenLabel => '双击打开';

  @override
  String get doubleClickToOpenDesc => '单击选中项目，双击打开，与桌面文件管理器一致。关闭后，单次点按或单击即可打开。';

  @override
  String get showFileExtensionsLabel => '显示文件扩展名';

  @override
  String get showFileExtensionsDesc => '在文件名末尾显示扩展名。搜索时始终显示扩展名。';

  @override
  String get itemActionsMenuTitle => '项目操作';

  @override
  String get itemActionsQuickRowHeader => '快捷操作行';

  @override
  String get itemActionsMenuListHeader => '菜单列表';

  @override
  String get itemActionsMoveToQuickRow => '移到快捷操作行';

  @override
  String get itemActionsMoveToMenuList => '移到菜单列表';

  @override
  String get skinEditStarted => '皮肤编辑器已开启。在任意界面使用悬浮按钮即可选取并更改颜色。';

  @override
  String get skinEditSaved => '皮肤已保存';

  @override
  String get skinEditPickTooltip => '选取要更改颜色的元素';

  @override
  String get skinEditPickStopTooltip => '停止选取，正常使用应用';

  @override
  String get skinEditDoneTooltip => '保存并关闭皮肤编辑器';

  @override
  String get skinEditHint => '点按任意元素即可更改其颜色。再次点按吸管可正常使用应用。';

  @override
  String get skinEditLayersTitle => '此处的颜色';

  @override
  String get skinEditAlsoUsedBy => '同一颜色还用于';

  @override
  String get skinEditClosest => '此颜色没有完全匹配的皮肤颜色，这是最接近的一个。';

  @override
  String get skinEditNoMatch => '此处没有直接使用皮肤颜色。请从列表中选择颜色。';

  @override
  String get skinEditAllColors => '所有颜色';

  @override
  String get skinEditBackToEditor => '返回颜色编辑器';

  @override
  String get skinEditStatusInherited => '继承';

  @override
  String get skinEditReset => '重置';

  @override
  String get skinEditMoreOptions => '所有颜色和选项';

  @override
  String get skinEditCollapse => '收起面板';

  @override
  String get skinEditExpand => '展开面板';

  @override
  String skinEditPageColors(String page) {
    return '$page的颜色';
  }

  @override
  String get skinEditDockTop => '将面板移到顶部';

  @override
  String get skinEditDockBottom => '将面板移到底部';

  @override
  String get skinEditEditorIndependent =>
      '文本编辑器使用自己的颜色，因此在它跟随应用皮肤之前，这里的更改不会显示在其中。';

  @override
  String get cameraKeepShootingTooltip => '拍摄后继续拍摄';

  @override
  String get cameraSegmentLengthOff => '关闭';

  @override
  String cameraSegmentLengthMinutes(int minutes) {
    return '$minutes 分钟';
  }

  @override
  String get cameraSegmentLengthTooltip => '将录制分段并在录制时自动保存';

  @override
  String get cameraFrameRateAuto => '自动';

  @override
  String get cameraSegmentSpaceMessage => '保险库空间不足。录制已停止；未能保存的部分会保留以供查看。';

  @override
  String get audioSegmentedStopTitle => '停止录音？';

  @override
  String get audioSegmentedStopMessage => '到目前为止录制的部分已保存到保险库中。要现在停止并保存其余部分吗？';

  @override
  String get audioSegmentedStopAction => '停止并保存';

  @override
  String get audioUnsavedPartsTitle => '部分分段未保存';

  @override
  String audioUnsavedPartsMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '有$count个录制片段无法保存。',
    );
    return '$_temp0释放空间后重试，或将其放弃。';
  }

  @override
  String get segmentRetrySave => '重试';

  @override
  String get imageEditorActionAuto => '自动';

  @override
  String get imageEditorActionFlip => '翻转';

  @override
  String get imageEditorActionRotate => '旋转';

  @override
  String get imageEditorActionColor => '颜色';

  @override
  String get imageEditorActionOpacity => '不透明度';

  @override
  String get imageEditorActionStyle => '样式';

  @override
  String get imageEditorExportSave => '导出 / 保存';

  @override
  String get imageEditorRevertOriginal => '恢复原始';

  @override
  String get imageEditorTuneImageToolLabel => '调整图片';

  @override
  String get imageEditorLooksToolLabel => '样式';

  @override
  String get imageEditorLookCurrent => '当前';

  @override
  String get imageEditorLookPortrait => '肖像';

  @override
  String get imageEditorLookDramatic => '戏剧';

  @override
  String get imageEditorLookVintage => '复古';

  @override
  String get imageEditorTuneAmbiance => '氛围';

  @override
  String get imageEditorTuneWarmth => '色温';

  @override
  String get imageEditorTuneShadows => '阴影';

  @override
  String get imageEditorCropAspectDin => 'DIN';

  @override
  String get imageEditorAngle => '角度';

  @override
  String get imageEditorTextPlaceholder => '双击此处更改文字';

  @override
  String imageEditorPhotoLabel(int index) {
    return '照片 $index';
  }

  @override
  String get cameraPauseRecordingTooltip => '暂停录制';

  @override
  String get cameraResumeRecordingTooltip => '继续录制';

  @override
  String get cameraSnapshotTooltip => '录制时拍照';

  @override
  String get cameraPauseFailedMessage => '无法暂停或恢复录制';

  @override
  String get floatingPlayerTitle => '悬浮视频播放器';

  @override
  String get floatingPlayerSubtitle => '播放视频时关闭播放器，视频会在可拖动的小窗口中继续播放。';

  @override
  String get keepScreenOnPlaybackTitle => '播放时保持屏幕常亮';

  @override
  String get keepScreenOnImagesTitle => '查看图片时保持屏幕常亮';

  @override
  String get keepScreenOnImagesIdleTitle => '无触摸达到此时长后停止';

  @override
  String get keepScreenOnImagesIdleNeverSubtitle =>
      '只要图片处于打开状态，屏幕就会一直常亮，因此依赖屏幕熄灭的锁定不会触发';

  @override
  String get floatingPlayerExpandTooltip => '展开';

  @override
  String get floatingPlayerAudioOnly => '仅音频';

  @override
  String get masterLockTitle => '主锁';

  @override
  String get masterLockInactiveSubtitle => '打开应用时需要密码、PIN或图案';

  @override
  String get masterLockChooseTitle => '选择应用的锁定方式';

  @override
  String get masterLockBackupTitle => '添加备用解锁方式';

  @override
  String get masterLockBackupMessage => '生物识别解锁需要密码、PIN或图案作为备用。请同时设置其中一种。';

  @override
  String get masterCredentialPassword => '密码';

  @override
  String get masterCredentialPattern => '图案';

  @override
  String get masterCredentialSet => '已设置';

  @override
  String get masterCredentialNotSet => '未设置';

  @override
  String get duressMasterLockRequired => '配置胁迫解锁前，必须在安全设置中启用主锁。';

  @override
  String get skinTokenGroupSurface => '表面';

  @override
  String get skinTokenGroupContent => '文本与图标';

  @override
  String get skinTokenGroupBorder => '边框';

  @override
  String get skinTokenGroupChrome => '顶栏';

  @override
  String get skinTokenGroupAction => '按钮';

  @override
  String get skinTokenGroupControl => '开关与滑块';

  @override
  String get skinTokenGroupChoice => '标签与分段';

  @override
  String get skinTokenGroupSelection => '选中项';

  @override
  String get skinTokenGroupOverlay => '菜单、对话框与底栏';

  @override
  String get skinTokenGroupFloating => '浮动元素';

  @override
  String get skinTokenSurfacePage => '页面背景';

  @override
  String get skinTokenSurfaceCard => '卡片与行';

  @override
  String get skinTokenSurfaceCardActive => '活动卡片';

  @override
  String get skinTokenSurfaceTile => '磁贴与缩略图';

  @override
  String get skinTokenSurfaceField => '输入框';

  @override
  String get skinTokenContentPrimary => '主要文本';

  @override
  String get skinTokenContentSecondary => '次要文本';

  @override
  String get skinTokenContentIcon => '图标';

  @override
  String get skinTokenBorderDivider => '分割线';

  @override
  String get skinTokenBorderOutline => '轮廓';

  @override
  String get skinTokenBorderFocus => '聚焦环';

  @override
  String get skinTokenChromeOnTopBar => '顶栏文本与图标';

  @override
  String get skinTokenActionPrimary => '填充按钮';

  @override
  String get skinTokenActionOnPrimary => '填充按钮标签';

  @override
  String get skinTokenActionTonal => '突起按钮';

  @override
  String get skinTokenActionOnTonal => '突起按钮标签';

  @override
  String get skinTokenActionText => '文本与轮廓按钮';

  @override
  String get skinTokenControlActive => '控件开启状态';

  @override
  String get skinTokenControlOnActive => '开关滑块与对勾';

  @override
  String get skinTokenControlTrack => '控件滑轨';

  @override
  String get skinTokenControlInactive => '控件关闭状态';

  @override
  String get skinTokenChoiceBackground => '标签';

  @override
  String get skinTokenChoiceSelected => '选中标签';

  @override
  String get skinTokenChoiceOnSelected => '选中标签文本';

  @override
  String get skinTokenChoiceBorder => '标签边框';

  @override
  String get skinTokenSelectionFill => '选中行';

  @override
  String get skinTokenSelectionOn => '选中行文本与图标';

  @override
  String get skinTokenOverlayMenu => '菜单';

  @override
  String get skinTokenOverlayOnMenu => '菜单文本';

  @override
  String get skinTokenOverlayDialog => '对话框';

  @override
  String get skinTokenOverlayOnDialog => '对话框标题';

  @override
  String get skinTokenOverlaySheet => '底部工作表';

  @override
  String get skinTokenOverlayOnSheet => '底部工作表文本';

  @override
  String get skinTokenOverlayScrim => '对话框背景遮罩';

  @override
  String get skinTokenFloatingFab => '圆形添加按钮';

  @override
  String get skinTokenFloatingOnFab => '圆形添加按钮图标';

  @override
  String get skinTokenFloatingToast => '提示条';

  @override
  String get skinTokenFloatingOnToast => '提示条文本';

  @override
  String get skinTokenFloatingTooltip => '工具提示';

  @override
  String get skinTokenFloatingOnTooltip => '工具提示文本';

  @override
  String get skinTokenGroupAccent => '强调色';

  @override
  String get skinTokenGroupStatus => '状态与错误';

  @override
  String get skinTokenSurfacePanel => '面板';

  @override
  String get skinTokenChromeBar => '栏与标签条';

  @override
  String get skinTokenAccentPrimary => '强调';

  @override
  String get skinTokenAccentSecondary => '次要强调';

  @override
  String get skinTokenAccentTertiary => '三级强调';

  @override
  String get skinTokenAccentTertiaryContainer => '三级强调填充';

  @override
  String get skinTokenAccentOnTertiaryContainer => '三级强调填充文本';

  @override
  String get skinTokenStatusDanger => '错误与删除';

  @override
  String get skinTokenStatusOnDanger => '错误颜色上的文本';

  @override
  String get skinTokenStatusDangerContainer => '错误信息填充';

  @override
  String get skinTokenStatusOnDangerContainer => '错误信息文本';

  @override
  String get skinTokenStatusInfo => '提示信息填充';

  @override
  String get skinTokenStatusOnInfo => '提示信息文本';

  @override
  String get bookReaderOpenFailed => '无法打开这本书';

  @override
  String get comicNoPages => '此漫画中未找到图片';

  @override
  String get comicPageLoadFailed => '无法加载此页面';

  @override
  String get comicReadingDirectionRtl => '从右向左阅读';

  @override
  String get comicReadingDirectionLtr => '从左向右阅读';

  @override
  String get epubTextSize => '文字大小';

  @override
  String get epubThemeOriginal => '原始';

  @override
  String epubChapterFallbackTitle(int number) {
    return '第 $number 章';
  }

  @override
  String get bookReaderSettingsTitle => '阅读器设置';

  @override
  String get bookReaderTextSection => '文本';

  @override
  String get bookReaderReadingModeTitle => '阅读模式';

  @override
  String get bookReaderPageFlippingLabel => '翻页方式';

  @override
  String get bookReaderColorModeLabel => '颜色模式';

  @override
  String get bookReaderTextDirectionLabel => '文本方向';

  @override
  String get bookReaderTwoPageLandscapeLabel => '横屏双页';

  @override
  String get bookReaderPageMarginsLabel => '页边距';

  @override
  String get bookReaderFontFaceLabel => '字体';

  @override
  String get bookReaderFontPublisherDefault => '出版商默认';

  @override
  String get bookReaderFontSerif => '衬线';

  @override
  String get bookReaderFontSansSerif => '无衬线';

  @override
  String get bookReaderFontMonospace => '等宽';

  @override
  String get bookReaderFontWeightLabel => '字体粗细';

  @override
  String get bookReaderLineSpacingLabel => '行距';

  @override
  String get bookReaderTextAlignmentLabel => '文本对齐';

  @override
  String get bookReaderTextAlignLeft => '左对齐';

  @override
  String get bookReaderTextAlignJustified => '两端对齐';

  @override
  String get bookReaderTextAlignCenter => '居中';

  @override
  String get bookReaderTextAlignRight => '右对齐';

  @override
  String get comicReaderModeSinglePage => '单页';

  @override
  String get comicReaderModeTwoPageSpread => '双页';

  @override
  String get vaultSyncBrowseAllButton => '浏览所有项目';

  @override
  String get vaultSyncExplorerTitle => '浏览两个存储';

  @override
  String get vaultSyncExplorerEmptyTitle => '没有可显示的内容';

  @override
  String get vaultSyncExplorerEmptyMessage => '此文件夹中没有符合该筛选条件的项目。';

  @override
  String get vaultSyncExplorerLoadFailedTitle => '无法读取此文件夹';

  @override
  String get vaultSyncExplorerLoadFailedMessage =>
      '其中一个存储无法列出内容。请确认两者都已解锁并连接，然后重试。';

  @override
  String get vaultSyncFilterAll => '全部';

  @override
  String get vaultSyncFilterDifferences => '差异';

  @override
  String get vaultSyncFilterNewer => '较新的副本';

  @override
  String get vaultSyncFilterConflicts => '需审核';

  @override
  String get vaultSyncFilterDeletions => '删除';

  @override
  String get vaultSyncFilterNoMatchesMessage => '没有符合该筛选条件的项目。';

  @override
  String get vaultSyncSortTooltip => '排序';

  @override
  String get vaultSyncSortPath => '路径';

  @override
  String get vaultSyncSortSize => '从大到小';

  @override
  String get vaultSyncSortModified => '最新优先';

  @override
  String get vaultSyncSortStatus => '状态';

  @override
  String get vaultSyncStatusInSync => '已同步';

  @override
  String get vaultSyncStatusFolder => '文件夹';

  @override
  String vaultSyncDeletionsQueuedLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count项删除',
    );
    return '$_temp0';
  }

  @override
  String vaultSyncConfirmDeletionsMessage(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '要永久删除$count个项目吗？无法撤销。',
    );
    return '$_temp0';
  }

  @override
  String get vaultSyncResultsStaleMessage => '删除后结果可能已过期。请重新比较以刷新。';

  @override
  String vaultSyncSelectedCount(num count) {
    return '已选择$count项';
  }

  @override
  String vaultSyncOpenCopyAction(String side) {
    return '打开$side中的副本';
  }

  @override
  String get vaultSyncOpenFolderAction => '打开文件夹';

  @override
  String get vaultSyncShowInFolderAction => '在文件夹中显示';

  @override
  String get vaultSyncDeleteFromBothAction => '从两个存储中删除';

  @override
  String vaultSyncDeleteBothSidesLabel(String left, String right) {
    return '$left和$right';
  }

  @override
  String vaultSyncDeleteConfirmMessage(String where) {
    return '将从$where永久删除这些项目，包括文件夹内容。无法撤销。';
  }

  @override
  String vaultSyncDeleteDoneMessage(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已删除$count个项目',
    );
    return '$_temp0';
  }

  @override
  String vaultSyncDeletePartialMessage(int deleted, int failed) {
    return '已删除$deleted个，但有$failed个无法删除';
  }

  @override
  String get vaultSyncCopyDoneMessage => '已复制';

  @override
  String get vaultSyncCopyFailedMessage => '部分项目无法复制。详情请查看传输列表。';

  @override
  String vaultSyncOpenFailedMessage(String name) {
    return '无法打开$name';
  }

  @override
  String get vaultSyncDetailsNotOnThisSide => '不在此存储中';

  @override
  String get vaultSyncDetailsFolder => '文件夹';

  @override
  String vaultSyncStatusNewerIn(String storage) {
    return '$storage中较新';
  }

  @override
  String vaultSyncBadgeOnlyIn(int count, String storage) {
    return '仅在$storage中：$count个';
  }

  @override
  String vaultSyncBadgeNewerIn(int count, String storage) {
    return '$storage中较新：$count个';
  }

  @override
  String vaultSyncFolderOnlyInDetail(String storage) {
    return '文件夹 — 仅在$storage中';
  }

  @override
  String get vaultSyncDirectionOneWay => '单向复制';

  @override
  String get vaultSyncDirectionOneWaySubtitle => '按所示方向复制新增和更新的文件；源位置不会更改。';

  @override
  String get vaultSyncDirectionMirror => '镜像同步';

  @override
  String get vaultSyncDirectionMirrorSubtitle => '将目标替换为完全副本；仅存在于目标中的项目会被删除。';

  @override
  String vaultSyncActionCopyTo(String storage) {
    return '复制 → $storage';
  }

  @override
  String vaultSyncCopyNowToAction(String storage) {
    return '立即复制到$storage';
  }

  @override
  String vaultSyncDeleteFromAction(String storage) {
    return '从$storage删除';
  }

  @override
  String vaultSyncPlanDeleteFrom(String storage) {
    return '同步时从$storage删除';
  }

  @override
  String vaultSyncFilterOnlyIn(String storage) {
    return '仅在$storage中';
  }

  @override
  String get vaultSyncChooseFirstStorage => '选择第一个存储';

  @override
  String get vaultSyncChooseSecondStorage => '选择第二个存储';

  @override
  String get vaultSyncChangeButton => '更改';

  @override
  String get vaultSyncChooseButton => '选择';

  @override
  String get vaultSyncChooseStorageTitle => '选择存储';

  @override
  String get vaultSyncChooseStorageHint => '请先选择一个存储，再选择其中要比较的文件夹。';

  @override
  String get vaultSyncCurrentStorageBadge => '当前';

  @override
  String vaultSyncPickFolderTitle(String storage) {
    return '$storage中的文件夹';
  }

  @override
  String get vaultSyncDirectionSectionTitle => '方向';

  @override
  String get vaultSyncDirectionMirrorWarning => '删除文件';

  @override
  String get vaultSyncDirectionSourceLabel => '来源';

  @override
  String get vaultSyncDirectionTargetLabel => '目标';

  @override
  String get vaultSyncDirectionSwapButton => '调换';

  @override
  String get vaultSyncDirectionRecommendedLabel => '推荐';

  @override
  String get categoriesSectionTitle => '分类';

  @override
  String get categoryShortcutsTitle => '分类快捷方式';

  @override
  String get categoryShortcutsEnable => '显示分类快捷方式';

  @override
  String get categoryShortcutsEnableSubtitle => '在抽屉菜单中显示来自所有存储空间的图片、视频、音频和文档';

  @override
  String get categoryShortcutsRestore => '恢复默认快捷方式';

  @override
  String get categorySourceAll => '所有存储';

  @override
  String get categorySourceTooltip => '选择来源';

  @override
  String get categoryFolderStructure => '显示原始文件夹结构';

  @override
  String categoryScanning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '正在扫描… 已检查 $count 个文件夹',
    );
    return '$_temp0';
  }

  @override
  String get categoryEmpty => '此分类中未找到任何内容';

  @override
  String get categoryNoVaultsUnlocked => '没有已解锁的保险库';

  @override
  String get categoryScanLimitReached => '结果可能不完整 — 扫描已达到上限。';

  @override
  String get categoryShareOneSource => '一次只能选择来自同一个存储空间的文件进行共享。';

  @override
  String categoryClipboardReady(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个文件准备就绪',
    );
    return '$_temp0 — 打开文件夹以粘贴';
  }

  @override
  String get categoryIndexInVaultsTitle => '在保险库中保留分类索引';

  @override
  String get categoryIndexInVaultsSubtitle =>
      '打开类别时，会加密保存到每个保险库的配置文件夹中，下次文件即可立即显示。手机上不会保存任何内容。';

  @override
  String get categoryIndexClear => '清除分类索引';

  @override
  String get categoryIndexClearSubtitle => '从每个已解锁的保险库中移除索引';

  @override
  String get categoryIndexCleared => '已清除分类索引';

  @override
  String get lockFlushRefusedTitle => '无法写入设备';

  @override
  String lockFlushRefusedMessage(String name) {
    return '由于设备未接受最新更改，$name 未被锁定。这些更改仍保留在应用中。请检查连接后重试，或仍然锁定并放弃这些更改。';
  }

  @override
  String get lockAnywayButton => '仍然锁定';

  @override
  String vaultListingHiddenEntryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '有 # 个条目未显示',
      zero: '没有未显示的条目',
    );
    return '$_temp0';
  }

  @override
  String get vaultListingDetails => '详情';

  @override
  String get vaultListingSymbolicLinksTitle => '快捷方式';

  @override
  String get vaultListingSymbolicLinksNote =>
      '点按快捷方式会打开其目标。相对目标限于此保险库内；绝对路径或已失效的目标无法打开。';

  @override
  String get vaultListingHiddenEntriesTitle => '未显示的条目';

  @override
  String get vaultListingHiddenEntriesBody =>
      '这些条目存在于保险库中，但无法列出。通常是同步应用创建了冲突副本（例如“name (1)”），或上传尚未完成。可以在电脑上的 Cryptomator 中解决冲突副本。此处没有任何内容被更改或删除。';

  @override
  String get vaultListingTargetUnreadable => '（无法读取目标）';

  @override
  String get vaultListingLinkTargetCopied => '已复制链接目标';

  @override
  String get galleryFilterTooltip => '筛选';

  @override
  String get galleryFilterMenuOpen => '筛选…';

  @override
  String get galleryFilterClearAll => '清除筛选';

  @override
  String get galleryFilterClear => '清除';

  @override
  String get galleryFilterMatchAny => '任一';

  @override
  String get galleryFilterMatchAll => '全部';

  @override
  String get galleryFoldersMenu => '图库文件夹';

  @override
  String get galleryFoldersHint => '选择图库要扫描的文件夹（含子文件夹）。未选择任何文件夹时，将扫描整个存储。';

  @override
  String galleryFilterShownOfTotal(int shown, int total) {
    return '已显示 $shown / $total';
  }

  @override
  String galleryFilterTotal(int count) {
    return '共 $count 项';
  }

  @override
  String galleryFilterIndexing(int done, int total) {
    return '正在读取照片详情：$done / $total。标签、地点和相机会随读取进度逐步出现。';
  }

  @override
  String get galleryFilterSearchHint => '搜索标签、地点、相机、文件夹…';

  @override
  String get galleryFilterTapHint => '点按仅显示，长按排除。';

  @override
  String get galleryFilterGroupBy => '分组方式';

  @override
  String galleryFilterShowAll(int count) {
    return '全部（$count）';
  }

  @override
  String get galleryFilterShowFewer => '收起';

  @override
  String get galleryGroupNone => '无';

  @override
  String get galleryGroupDay => '日';

  @override
  String get galleryGroupMonth => '月';

  @override
  String get galleryGroupYear => '年';

  @override
  String get galleryGroupFolder => '文件夹';

  @override
  String get galleryGroupType => '类型';

  @override
  String get galleryGroupPlace => '地点';

  @override
  String get galleryGroupCamera => '相机';

  @override
  String get galleryFilterSectionType => '类型';

  @override
  String get galleryFilterSectionTags => '标签';

  @override
  String get galleryFilterSectionPlaces => '地点';

  @override
  String get galleryFilterSectionCameras => '相机';

  @override
  String get galleryFilterSectionRating => '评分';

  @override
  String get galleryFilterSectionSize => '文件大小';

  @override
  String get galleryFilterSectionFolders => '文件夹';

  @override
  String get galleryFilterSectionMissing => '缺失';

  @override
  String get galleryTypePhotos => '照片';

  @override
  String get galleryTypeVideos => '视频';

  @override
  String get galleryTypeAnimated => '动图';

  @override
  String get galleryOrientationLandscape => '横向';

  @override
  String get galleryOrientationPortrait => '纵向';

  @override
  String get galleryOrientationSquare => '方形';

  @override
  String get gallerySizeSmall => '小于 1 MB';

  @override
  String get gallerySizeMedium => '1 – 10 MB';

  @override
  String get gallerySizeLarge => '大于 10 MB';

  @override
  String get galleryMissingLocation => '无位置信息';

  @override
  String get galleryMissingTags => '无标签';

  @override
  String get galleryMissingCamera => '无相机信息';

  @override
  String get galleryMissingDateTaken => '无拍摄日期';

  @override
  String galleryPlaceHintCity(int km) {
    return '最近的城市（$km 公里内）';
  }

  @override
  String galleryPlaceHintCoordinates(int km) {
    return '$km 公里内没有城市：按坐标分组';
  }

  @override
  String get cryptomatorBackupKeyFilesTitle => '解锁时备份密钥文件';

  @override
  String get cryptomatorBackupKeyFilesSubtitle =>
      '与桌面版 Cryptomator 一样，在原文件旁保留 masterkey.cryptomator 和 vault.cryptomator 的副本。从下次解锁起生效。只读会话不会写入。';

  @override
  String get cryptomatorUpgradeTitle => '升级保险库格式';

  @override
  String get cryptomatorUpgradeSubtitle => '此保险库使用较旧的格式 7。';

  @override
  String get cryptomatorUpgradeLockFirst => '请先锁定保险库再升级';

  @override
  String get cryptomatorUpgradeWarning =>
      '升级会将此保险库更改为格式 8。此操作无法撤销，之后低于 1.6 的 Cryptomator 版本将无法再打开该保险库。\n\n当前密钥文件的副本会以 masterkey.cryptomator.<id>.bkup 的名称保留。如果有其他应用正在同步此保险库，请先等待同步完成。';

  @override
  String get cryptomatorUpgradeConfirm => '我了解此操作无法撤销';

  @override
  String get cryptomatorUpgradeAction => '升级';

  @override
  String get cryptomatorUpgradedMessage => '保险库已升级到格式 8';

  @override
  String get cryptomatorUpgradeUnlockedError => '请先锁定保险库';

  @override
  String get cryptomatorConfigMissingWarning =>
      '缺少vault.cryptomator。如果有其他应用正在同步此保险库，请等待其完成后重试。请勿升级。';

  @override
  String get cryptomatorUpgradeFailedMessage => '无法升级保险库';

  @override
  String get newSymbolicLinkTitle => '新建符号链接';

  @override
  String get symbolicLinkNameHint => '链接名称';

  @override
  String get symbolicLinkTargetHint => '指向';

  @override
  String get symbolicLinkTargetHelper => '按输入原样存储。相对目标在打开时于此保险库内解析；不会跟随绝对目标。';

  @override
  String get symbolicLinkTargetTooLong => '目标过长（最多 32,767 字节）';

  @override
  String get symbolicLinkTargetInvalid => '目标不能包含空字符';

  @override
  String get symbolicLinkNameTaken => '已存在同名的文件、文件夹或链接';

  @override
  String get deleteSymbolicLinkTitle => '删除符号链接？';

  @override
  String deleteSymbolicLinkMessage(String name) {
    return '要删除链接“$name”吗？只会删除链接本身，不会删除其指向的内容。';
  }

  @override
  String get symbolicLinkRenameTitle => '重命名符号链接';

  @override
  String get symbolicLinkBrowseTarget => '浏览保险库';

  @override
  String get symbolicLinkSelectTargetTitle => '选择快捷方式目标';

  @override
  String get symbolicLinkSelectThisFolder => '选择此文件夹';

  @override
  String get symbolicLinkPickerLoadError => '无法加载此文件夹';

  @override
  String get shortcutBadge => '快捷方式';

  @override
  String get emptyFolder => '此文件夹为空';

  @override
  String get symbolicLinkTargetHelperRelative =>
      '请使用此容器内的相对路径。目标可以不存在；重命名或删除链接不会改变目标。';

  @override
  String get symbolicLinkTargetOutsideVault => '目标必须是保留在此容器内的相对路径。';

  @override
  String get symbolicLinkPickerUnresolvable => '无法从此处生成相对目标。请手动输入目标。';

  @override
  String get editMetadataAction => '编辑元数据';

  @override
  String get editTagsAction => '编辑标签';

  @override
  String get editDateTimeAction => '编辑日期和时间';

  @override
  String get removeMetadataAction => '移除元数据';

  @override
  String get metadataFormatsNote =>
      '标签、日期和移除操作会写入JPEG、PNG和WebP图片，日期也会写入HEIC。其他文件只会更新修改日期。';

  @override
  String get metadataReadOnlyMessage => '此保险库为只读';

  @override
  String get tagsAddHint => '添加标签，以逗号分隔';

  @override
  String get tagsNoneYet => '暂无标签';

  @override
  String get dateModeSet => '设置';

  @override
  String get dateModeShift => '偏移';

  @override
  String get dateModeFromModified => '来自修改日期';

  @override
  String get dateModeFromName => '来自文件名';

  @override
  String get dateShiftLater => '推后';

  @override
  String get dateShiftEarlier => '提前';

  @override
  String get dateDaysLabel => '天';

  @override
  String get dateHoursLabel => '小时';

  @override
  String get dateMinutesLabel => '分钟';

  @override
  String get dateAlsoSetModified => '同时设置文件的修改日期';

  @override
  String dateFromNameMatches(int matched, int total) {
    return '$total 个文件名中有 $matched 个包含日期';
  }

  @override
  String get stripExifLabel => 'Exif（相机、日期、位置）';

  @override
  String get stripXmpLabel => 'XMP（标签、评分、编辑数据）';

  @override
  String get stripIptcLabel => 'IPTC / Photoshop（说明、署名）';

  @override
  String get stripCommentsLabel => '注释';

  @override
  String get stripIccLabel => '色彩配置文件（可能改变颜色）';

  @override
  String get stripKeepOrientationLabel => '保留方向';

  @override
  String get stripKeepOrientationDesc => '不保留时，横向拍摄的照片可能显示为旋转状态';

  @override
  String get stripWarning => '此操作会重写文件，且无法撤销。';

  @override
  String metadataProgress(int done, int total) {
    return '正在更新 $done/$total';
  }

  @override
  String metadataResultUpdated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已更新 $count 个文件',
    );
    return '$_temp0';
  }

  @override
  String get metadataResultUnchanged => '无需更改';

  @override
  String metadataResultSkipped(int count) {
    return '已跳过 $count 个（不支持）';
  }

  @override
  String metadataResultFailed(int count) {
    return '$count 个失败';
  }

  @override
  String get showNoMediaFoldersLabel => '显示 .nomedia 文件夹';

  @override
  String get showNoMediaFoldersDesc => '包含带有.nomedia标记的文件夹（图库应用通常会跳过它们）';

  @override
  String get motionPhotoCopyNote => '编辑后的副本为静态图片。原文件、其EXIF元数据以及内嵌视频均保持不变。';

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
  String get galleryMetadataClearConfirmMessage => '将删除已保存的照片详情。浏览时会重新生成索引。';

  @override
  String get galleryMetadataIndexClearedMessage =>
      'Gallery metadata index cleared.';

  @override
  String get musicIndexClearAction => 'Clear saved music index';

  @override
  String get musicIndexClearConfirmTitle => 'Clear saved music index?';

  @override
  String get musicIndexClearConfirmMessage => '将删除已保存的曲目详情。音乐模式下次打开时会重新生成索引。';

  @override
  String get musicIndexClearedMessage => 'Music index cleared.';

  @override
  String get clearSavedIndexButton => 'Clear index';

  @override
  String get appIndexClearedUnlockMessage =>
      '已清除应用存储中的副本。请以写入权限打开保险库，以清除其内部的索引副本。';

  @override
  String get savedIndexClearFailedMessage =>
      'Could not clear all saved index data.';

  @override
  String get libraryStorageReadOnly =>
      'Vault is read-only; the music index is not saved.';

  @override
  String get clearLocalStorageThumbnailCacheMessage =>
      '将删除本地存储的缓存缩略图。浏览媒体时会重新生成。';

  @override
  String vcToolsDetectedFormat(String format) {
    return '已检测到：$format';
  }

  @override
  String get vcToolsUnencryptedDetected => '此文件似乎未加密；此工具需要加密容器';

  @override
  String get vcToolsAssumingVeraCrypt => '无法自动检测，暂按 VeraCrypt 处理';

  @override
  String get vcToolsManualFormat => '手动设置';

  @override
  String get vcToolsExpandInsufficientSpaceForSize => '设备上没有足够的可用空间来满足此大小。';

  @override
  String vcToolsNewSizePreview(String size) {
    return '新大小：$size';
  }

  @override
  String vcToolsNewSizePreviewWithAdded(String size, String added) {
    return '新大小：$size（+$added）';
  }

  @override
  String get vcToolsFileSize => '文件大小';

  @override
  String get vcToolsCurrentSize => '当前大小';

  @override
  String vcToolsFreeOnDevice(String size) {
    return '设备可用空间：$size';
  }

  @override
  String get vcToolsSetExactTotalInstead => '改为设置精确的总大小';

  @override
  String get vcToolsBitLockerDiskImageSizeHint =>
      '对于磁盘映像（VHD/VHDX），请输入新的虚拟磁盘总大小，而不是文件大小。';

  @override
  String get vcToolsNewTotalSize => '新的总大小';

  @override
  String get vcToolsAddSize => '增加大小';

  @override
  String vcToolsQuickAddGiB(String amount) {
    return '+$amount GiB';
  }

  @override
  String get vcToolsDoubleSize => '加倍';

  @override
  String get vcToolsSizeMustExceedCurrent => '新大小必须大于当前大小。';

  @override
  String get vcToolsInsufficientFreeSpace => '设备上的可用空间不足。';

  @override
  String get vcToolsContainerSectionHeader => '容器';

  @override
  String get vcToolsCredentialsSectionHeader => '凭据';

  @override
  String get vcToolsVolumeOptionsSectionHeader => '卷选项';

  @override
  String get vcToolsDetectingFormat => '正在检测…';

  @override
  String get indexesAndThumbnailsTitle => '索引和缩略图';

  @override
  String get resetFileManagerSettingsTitle => '要重置文件管理器设置吗？';

  @override
  String get resetFileManagerSettingsMessage =>
      '将此屏幕上的所有选项恢复为默认值，包括标签页、布局、工具栏、网格、缩略图、查看器和皮肤设置。文件、书签和各文件夹的单独设置不会改变。';

  @override
  String get dropImportOverlayLabel => '松开以导入到此文件夹';

  @override
  String dropImportSkippedItems(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '有 $count 个拖入的项目无法导入',
    );
    return '$_temp0';
  }

  @override
  String get dropVaultOverlayLabel => '松开以添加容器或保险库文件夹';

  @override
  String get dropVaultUnsupported => '请拖入容器文件，或仅拖入一个保险库文件夹。';

  @override
  String get pathFieldHint => '输入路径';

  @override
  String get editPathTooltip => '编辑路径';

  @override
  String get goToPathTooltip => '前往';

  @override
  String get pathOutsideStorage => '该路径位于此存储之外';

  @override
  String pathNotFound(String path) {
    return '未找到路径：$path';
  }

  @override
  String get browserTabOpenInNewWindow => '在新窗口中打开';

  @override
  String get storageLocationLabel => '存储位置';

  @override
  String get storageLocationPicked => '选择位置';

  @override
  String get storageLocationAppStorage => '应用存储';

  @override
  String get appStorageCreateNote =>
      '保存在应用的私有存储中，只有此应用能访问。卸载应用或清除其数据会将其删除，请备份重要内容。';

  @override
  String get vaultNameLabel => '保险库名称';

  @override
  String get vaultNameRequired => '必须填写保险库名称';

  @override
  String get moveToAppStorageTile => '移到应用存储';

  @override
  String get moveToAppStorageSubtitle => '将此保险库保存在应用的私有存储中';

  @override
  String get moveOutOfAppStorageTile => '移出应用存储';

  @override
  String get moveOutOfAppStorageSubtitle => '将此保险库保存到您选择的位置';

  @override
  String get relocateSaveChangesFirst => '移动保险库之前，请先保存或放弃您的更改。';

  @override
  String get relocateToAppStorageTitle => '移到应用存储？';

  @override
  String get relocateToAppStorageBody =>
      '保险库会先复制到应用的私有存储并逐字节验证。已保存的密码和设置会随之迁移。';

  @override
  String get relocateFromAppStorageTitle => '移出应用存储？';

  @override
  String get relocateFromAppStorageBody =>
      '由您选择保险库的保存位置。保险库会先复制到该位置并逐字节验证。已保存的密码和设置会随之迁移。';

  @override
  String get appStorageRiskNote => '如果卸载应用、清除其数据或执行紧急擦除，应用存储中的保险库会被删除。请备份重要内容。';

  @override
  String get relocateDeleteOriginal => '副本校验通过后删除原件';

  @override
  String get relocatePhaseCopying => '正在复制并校验保险库…';

  @override
  String get relocatePhaseSwitching => '正在切换到新位置…';

  @override
  String get relocatePhaseFinishing => '正在完成…';

  @override
  String get relocatedToAppStorage => '保险库已移到应用存储。';

  @override
  String get relocatedFromAppStorage => '保险库已移出应用存储。';

  @override
  String get relocateNoteBiometricsDropped => '无法迁移生物识别解锁。请使用密码解锁，并重新设置生物识别。';

  @override
  String get relocateNoteAutomationReset => '此保险库的自动化访问已被重置。请在其自动化设置中重新开启。';

  @override
  String get relocateNoteOriginalLeftBehind => '无法删除原件，它仍在原位置。您可以自行删除。';

  @override
  String get relocateErrorUnlocked => '移动保险库之前请先将其锁定。';

  @override
  String get relocateErrorUnsupported => '无法移动此类保险库。';

  @override
  String get relocateErrorSplit => '无法移动已拆分的容器。请先合并各部分。';

  @override
  String get relocateErrorNotVaultFolder => '此文件夹中没有保险库的配置文件。';

  @override
  String get relocateErrorVerifyFailed => '副本与原文件不一致，已被丢弃。未做任何更改。';

  @override
  String get relocateErrorSwitchFailed => '已创建副本，但应用无法切换到它，因此已将其移除。未做任何更改。';

  @override
  String relocateErrorGeneric(String details) {
    return '无法移动保险库。$details';
  }

  @override
  String get deleteAppStorageVaultTitle => '删除此保险库？';

  @override
  String deleteAppStorageVaultBody(String name) {
    return '“$name”存储在应用内部，因此移除会将其永久删除。除非您做过备份，否则不存在其他副本。';
  }

  @override
  String get deleteAppStorageVaultMoveOut => '改为移出';

  @override
  String get deleteAppStorageVaultFailed => '无法删除保险库。';

  @override
  String get dateModeToModified => '修改日期来自拍摄日期';

  @override
  String get dateToModifiedNote => '将每个文件的修改日期设为其拍摄日期。没有拍摄日期的文件会被跳过。文件本身不会被更改。';

  @override
  String get dashboardColumnFree => '可用空间';

  @override
  String get dashboardColumnUsage => '已用';

  @override
  String get newTabBehaviorLabel => '打开新标签页时';

  @override
  String get newTabBehaviorDuplicate => '复制当前标签页';

  @override
  String get newTabBehaviorDuplicateDesc => '在同一位置打开当前标签页的副本。';

  @override
  String get newTabBehaviorPrompt => '询问打开位置';

  @override
  String get newTabBehaviorPromptDesc => '显示可供选择的位置列表。';

  @override
  String get newTabBehaviorSpecificStorage => '打开指定位置';

  @override
  String get newTabBehaviorSpecificStorageDesc => '始终打开下方所选的位置。若无法打开，则改为询问您。';

  @override
  String get newTabStorageLabel => '新标签页的位置';

  @override
  String get newTabStorageUnavailable => '位置不可用';

  @override
  String get containerOpenedReadOnlyNoWriteAccess =>
      '已以只读方式打开，因为 Android 仅授予了此文件的读取权限。';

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
      '部分驱动器已列出但无法打开。直接读取磁盘需要在Linux上使用root或“disk”组，在Windows上使用管理员权限。';

  @override
  String get driveInUseLabel => 'Mounted by the system';

  @override
  String get driveSystemLabel => 'System drive';

  @override
  String fileOpWinPercentComplete(int percent) {
    return '已完成 $percent%';
  }

  @override
  String fileOpWinFromTo(
    String verb,
    String items,
    String source,
    String destination,
  ) {
    return '$verb：$items（$source → $destination）';
  }

  @override
  String fileOpWinFrom(String verb, String items, String source) {
    return '$verb：$items（$source）';
  }

  @override
  String fileOpWinTo(String verb, String items, String destination) {
    return '$verb：$items → $destination';
  }

  @override
  String fileOpWinSpeed(String speed) {
    return '速度：$speed/秒';
  }

  @override
  String fileOpWinTimeRemaining(String time) {
    return '剩余时间：$time';
  }

  @override
  String fileOpWinItemsRemaining(int count, String size) {
    return '剩余项目：$count ($size)';
  }

  @override
  String fileOpWinItemsRemainingNoSize(int count) {
    return '剩余项目：$count';
  }

  @override
  String get drawerArrangeTitle => '排列侧边菜单';

  @override
  String get drawerArrangeRestore => '恢复默认顺序';

  @override
  String get drawerArrangeSettingsSubtitle => '选择保险库、收藏、存储和分类的顺序';

  @override
  String get backgroundRecordingVideoLabel => '正在录制视频';

  @override
  String get backgroundRecordingAudioLabel => '正在录制音频';

  @override
  String get backgroundRecordingMinimizeTooltip => '在后台继续录制';

  @override
  String get backgroundRecordingReturnLabel => '返回录制界面';

  @override
  String get backgroundRecordingBusyMessage => '已有录制正在进行。请先停止，再开始新的录制。';

  @override
  String get homeTitle => 'Home';

  @override
  String get homeArrangeTitle => '自定义主页';

  @override
  String get homeArrangeSettingsSubtitle => '显示、隐藏并重新排序主页部分';

  @override
  String get homeArrangeRestore => '恢复默认设置';

  @override
  String get homeAllSectionsHiddenTitle => '主页未显示任何内容';

  @override
  String get homeAllSectionsHiddenMessage =>
      '所有部分均已隐藏。可在此处自定义主页，或在侧边栏长按“主页”进行设置。';

  @override
  String get homeBookmarksEmptyMessage => '暂无书签';

  @override
  String get pdfViewerSecureSandboxFailed => '无法在安全沙盒中加载 PDF。无法显示该文档。';

  @override
  String get pdfViewerRendererCrashed => '处理此文档时 PDF 渲染器意外停止。为保护您的保险库，已关闭该文档。';

  @override
  String get quickCaptureSaveTargetTitle => '要保存到哪里？';

  @override
  String get quickCaptureSaveTargetVaultTitle => '保险库';

  @override
  String get quickCaptureSaveTargetVaultSubtitle => '解锁一个保险库并保存到其中。';

  @override
  String get quickCaptureSaveTargetAppStorageTitle => '应用存储空间';

  @override
  String get quickCaptureSaveTargetAppStorageSubtitle =>
      '无需解锁。在您将其移入保险库之前，它会在应用内保持加密。';

  @override
  String get quickCaptureSaveTargetDeviceTitle => '设备文件夹';

  @override
  String quickCaptureSaveTargetDeviceSubtitle(String folder) {
    return '将作为普通的未加密文件保存到 $folder。其他应用和拿到手机的任何人都能看到。';
  }

  @override
  String get quickCaptureSaveTargetDeviceUnusable =>
      '所选文件夹已无法使用。请在快速捕获设置中重新选择。';

  @override
  String get quickCaptureSavedToAppStorageToast => '已保存到应用存储空间。有空时请将其移入保险库。';

  @override
  String quickCaptureSavedToDeviceToast(String folder) {
    return '已保存到 $folder';
  }

  @override
  String get quickCaptureSaveWithoutUnlockSection => '无需解锁即可保存';

  @override
  String get quickCaptureInboxToggleTitle => '提供应用存储空间选项';

  @override
  String get quickCaptureInboxToggleSubtitle => '在您有空将捕获内容移入保险库之前，使其在应用内保持加密。';

  @override
  String get quickCaptureDeviceToggleTitle => '提供设备文件夹选项';

  @override
  String get quickCaptureDeviceToggleSubtitle =>
      '保存其他应用可见的未加密文件。仅适用于您不介意不受保护的捕获内容。';

  @override
  String get quickCaptureDeviceFolderNotChosen => '未选择文件夹';

  @override
  String get quickCaptureDeviceFolderUnusable => '不可用。请重新选择文件夹。';

  @override
  String get quickCaptureInboxEntryTitle => '待处理的捕获';

  @override
  String get quickCaptureInboxEntryEmpty => '没有待处理项';

  @override
  String quickCaptureInboxEntryCount(int count) {
    return '等待移入保险库：$count';
  }

  @override
  String get captureInboxIntro =>
      '这些内容是在未解锁保险库的情况下保存的。在您将其移入保险库之前，它们会在应用内保持加密。';

  @override
  String get captureInboxEmpty => '没有待处理的捕获。';

  @override
  String get captureInboxMoveAll => '全部移入保险库';

  @override
  String get captureInboxMoveOne => '移入保险库';

  @override
  String get captureInboxPhoto => '照片';

  @override
  String get captureInboxUnreadableTitle => '无法打开';

  @override
  String get captureInboxUnreadableHint => '其密钥已丢失，因此只能删除。';

  @override
  String get captureInboxDeleteTitle => '删除此捕获？';

  @override
  String get captureInboxDeleteBody => '将被永久清除，无法撤销。';

  @override
  String captureInboxMovedToast(String vault) {
    return '已移至 $vault';
  }

  @override
  String get captureInboxMoveFailed => '无法移动所有捕获。剩余的仍在此处。';

  @override
  String get animatedThumbnailsLabel => '动态缩略图';

  @override
  String get animatedThumbnailsOffOption => '关闭';

  @override
  String get animatedThumbnailsGifsOption => 'GIF';

  @override
  String get animatedThumbnailsGifsAndVideosOption => 'GIF 和视频';

  @override
  String get quickCaptureDefaultTargetTitle => '保存时';

  @override
  String get quickCaptureDefaultTargetAskTitle => '每次询问';

  @override
  String get quickCaptureDefaultTargetLastTitle => '与上次相同';

  @override
  String get quickCaptureDefaultTargetHint => '长按 ✓ 按钮，可为单次捕获选择其他位置。';

  @override
  String get quickCaptureStashToggleTitle => '每次拍摄后立即保存到应用存储空间';

  @override
  String get quickCaptureStashToggleSubtitle =>
      '无需预览，也不再询问：每张照片或拍完的视频都会立即加密保存到应用存储空间，您可以继续拍摄。需要开启应用存储空间。';

  @override
  String get quickCaptureStashSavedToast => '已保存到应用存储空间';

  @override
  String get actionVerifyHash => '验证哈希';

  @override
  String get actionAnalyzeDirectory => '分析文件夹';

  @override
  String get fileOpDiskFullKept => '磁盘已满 — 已复制的文件已保留。请释放空间，然后继续。';

  @override
  String get fileOpDestinationFailing => '目标位置持续拒绝写入，因此传输已停止。已复制的文件已保留。';

  @override
  String fileOpUnfinishedName(String name) {
    return '$name — 未完成';
  }

  @override
  String fileOpFilesDoneOfTotal(int done, int total) {
    return '已完成 $done / $total 个文件';
  }

  @override
  String get transferStopLock => '锁定保险库时已暂停';

  @override
  String get transferStopProcessEnded => '关闭应用时已中断';

  @override
  String get transferResumeButton => '继续';

  @override
  String get transferRetryFailedButton => '重试失败的文件';

  @override
  String transferUnlockToResume(String name) {
    return '解锁 $name 以继续';
  }

  @override
  String transferNamesHidden(String name) {
    return '解锁 $name 前将隐藏文件名';
  }

  @override
  String transferFilesSummary(int done, int failed, int pending) {
    return '$done 已完成 · $failed 失败 · $pending 等待中';
  }

  @override
  String get transferFileDone => '已完成';

  @override
  String get transferFileFailed => '失败';

  @override
  String get transferFilePending => '等待中';

  @override
  String get transferFileRunning => '正在复制';

  @override
  String get transferReasonSourceMissing => '找不到原始文件';

  @override
  String get transferReasonUnreadableSource => '无法读取原始文件';

  @override
  String get transferReasonCopyFailed => '无法复制';

  @override
  String get transferReasonDestinationWrite => '无法写入目标位置';

  @override
  String get transferReasonDiskFull => '空间不足';

  @override
  String get transferReasonParentFolder => '无法创建其所在文件夹';

  @override
  String get transferReasonUnexpected => '意外错误';

  @override
  String get transferReasonMoveFailed => '无法移动';

  @override
  String get transferOriginalNotRemoved => '已复制，但无法移除原始项目';

  @override
  String get transferOriginalsKept => '在所有文件都复制完成前，原始文件都会保留';

  @override
  String get transferFileIncomplete => '目标位置存在不完整的文件，继续时将被替换';

  @override
  String get transferDiscardTitle => '放弃此传输？';

  @override
  String get transferDiscardBody => '已复制的文件将保留在原位。不会再复制或移除任何内容。';

  @override
  String get transferDiscardIncompleteBody =>
      '已复制的文件将保留在原位。目标位置中的部分文件不完整，放弃此传输后也不会被清理。不会再复制或移除任何内容。';

  @override
  String get transferDiscardConfirm => '放弃';

  @override
  String get transferReasonSourceChanged => '原文件已更改';

  @override
  String get transferReasonAccessDenied => '需要存储访问权限';

  @override
  String transferStorageUnavailable(String name) {
    return '$name 不可用';
  }

  @override
  String get localTransferRecordsTitle => '重启后继续本地复制';

  @override
  String get localTransferRecordsSubtitle => '加密保存设备文件夹之间未完成的复制记录';

  @override
  String get panicLevel2ShredAppVaultsTitle => '级别 2 也彻底销毁应用存储中的保险库';

  @override
  String get panicLevel2ShredAppVaultsSubtitle =>
      '关闭：保险库文件仍保留在设备上，只是应用不再记得它们。开启：这些文件也会被填零并删除。级别 3 始终会销毁它们。';

  @override
  String get mountAppStorageVaultTitle => '从应用存储添加保险库';

  @override
  String get mountAppStorageVaultSubtitle => '通过密码在应用存储中查找保险库';

  @override
  String get appStorageRecoverTitle => '应用存储中的保险库';

  @override
  String get appStorageRecoverBody =>
      '请输入密码。应用存储中凡是能用它打开的保险库，都会重新添加到您的列表。如果一个都打不开，则不会发生任何事，也不会显示任何内容。';

  @override
  String get appStorageRecoverAction => '查找并添加保险库';

  @override
  String get appStorageRecoverSearching => '正在搜索应用存储…';

  @override
  String get lockAppOnSessionLockTitle => 'Lock App When the Computer Locks';

  @override
  String get lockAppOnSessionLockSubtitle =>
      'Show the lock screen as soon as you lock your computer or it goes to sleep';

  @override
  String get screenLockOnlyAutoLockOptionSubtitleDesktop =>
      'Locks only when you lock your computer or it goes to sleep — not when the app is backgrounded';

  @override
  String get transferDiscardDeleteTitle => '放弃此删除操作？';

  @override
  String get transferDiscardDeleteBody => '已删除的项目将保持删除状态，不会再删除其他内容。';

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
  String get transferPickFolderAgain => '重新选择文件夹';

  @override
  String transferFolderAccessLost(String name) {
    return '已失去对 $name 的访问权限。请重新选择该文件夹以继续。';
  }

  @override
  String get transferFolderNotSame => '这不是文件被复制到的文件夹。';

  @override
  String get autoSyncIncludeLabel => '仅同步匹配的项目';

  @override
  String get autoSyncIncludeHelper =>
      '留空则同步所有内容。每行一个规则：*.pdf 选取任意位置的这类文件；Photos 选取任何同名文件夹内的所有内容；Projects/2024 选取同步根目录下的该路径。下方的跳过列表仍然优先。';

  @override
  String get autoSyncDeleteSourceAfterExportTitle => '导出后删除保险库文件';

  @override
  String get autoSyncDeleteSourceAfterExportSubtitle =>
      '仅适用于保险库到文件夹。文件夹副本提交且SHA-256匹配后，才会删除保险库文件。文件夹中的副本不会加密。';

  @override
  String get autoSyncDeleteAfterExportWarningTitle => '要从保险库中删除文件吗？';

  @override
  String get autoSyncDeleteAfterExportWarningMessage =>
      '启用后，此规则复制到保险库之外的每个文件，在文件夹中的副本通过SHA-256验证后，都会从保险库中删除。此后只剩文件夹中的副本，且VaultExplorer不会对其加密。仅在确定要删除保险库副本时再继续。';

  @override
  String get autoSyncDeleteUnavailableWhileMoving => '在复制后删除源文件期间不使用。';

  @override
  String get transferImportPickAgain => '请重新选择文件以导入其余部分。';

  @override
  String get transferReasonInvalidName => '此处不允许使用该名称';

  @override
  String get transferArchiveRestart => '将从头重新开始。可能残留不完整的压缩包。';

  @override
  String get transferExtractRestart => '将从头重新开始。部分文件可能已被解压。';

  @override
  String get transferArchiveRemovePartial => '删除不完整的压缩包';

  @override
  String get transferArchiveRemoveConfirm => '删除此压缩包？应用停止时它正在写入，可能不完整。';

  @override
  String get dropImportCannotDropHere => '无法将文件拖放到此处。';

  @override
  String get sectionMessages => '消息';

  @override
  String get toastModeLabel => '弹出消息';

  @override
  String get toastModeAll => '全部';

  @override
  String get toastModeAllDesc => '确认、警告和错误';

  @override
  String get toastModeProblems => '仅问题';

  @override
  String get toastModeProblemsDesc => '警告和错误';

  @override
  String get toastModeOffDesc => '全部不显示(包括错误)';

  @override
  String get mountLocationTitle => '挂载位置';

  @override
  String get mountLocationAutomatic => '自动';

  @override
  String get mountLocationAutomaticWindows => '空闲的盘符，从 Z: 开始向前';

  @override
  String get mountLocationAutomaticLinux => '应用数据目录中的文件夹';

  @override
  String get mountLocationDriveLetter => '盘符';

  @override
  String get mountLocationDriveLetterHint => '第一个保险库使用此盘符，之后的使用其后的空闲盘符';

  @override
  String get mountLocationFolder => '文件夹';

  @override
  String get mountLocationFolderHint => '每个保险库都会作为所选文件夹的独立子文件夹挂载';

  @override
  String get mountFolderTitle => '挂载文件夹';

  @override
  String get desktopExposeVaultWindowsTitle => '公开为驱动器或文件夹';

  @override
  String get desktopExposeVaultLinuxTitle => '公开为文件夹';

  @override
  String get desktopExposeVaultSubtitle => '在解锁期间让已解密文件可在系统文件管理器中访问';

  @override
  String get desktopDefaultExposeTitle => '解锁时公开保险库';

  @override
  String get desktopDefaultExposeWindowsSubtitle => '除非按保险库单独覆盖，否则自动挂载为驱动器或文件夹';

  @override
  String get desktopDefaultExposeLinuxSubtitle => '除非按保险库单独覆盖，否则自动挂载为文件夹';

  @override
  String get mountLocationUseGlobalDefault => '使用全局默认设置';

  @override
  String mountLocationInheritSummary(String effective) {
    return '跟随设置 ($effective)';
  }

  @override
  String get mountLocationEffectiveAutoWindows => '自动（从 Z: 向下）';

  @override
  String get mountLocationEffectiveAutoLinux => '默认应用文件夹';

  @override
  String get mountLocationChooseFolder => '选择文件夹…';

  @override
  String get desktopMountActiveAtLabel => '已挂载于';

  @override
  String desktopMountUnavailableBanner(String reason) {
    return '系统挂载不可用：$reason';
  }

  @override
  String get desktopExposeFolderMenu => '在文件管理器中公开';

  @override
  String get desktopExposedFolderSettingsMenu => '系统挂载设置';

  @override
  String get mirrorCacheSettingsTitle => '存储缓存';

  @override
  String get mirrorCacheSettingsSubtitle => '外部文件的临时副本';

  @override
  String get mirrorCacheExplain =>
      '云端等外部文件夹中的文件在使用时会临时复制到此处。SD 卡和 USB 驱动器则直接读取。';

  @override
  String get mirrorCacheInUseTitle => '已使用';

  @override
  String mirrorCacheInUseValue(String used, String limit) {
    return '$used / $limit';
  }

  @override
  String get mirrorCacheClearTitle => '清除缓存';

  @override
  String get mirrorCacheClearSubtitle => '需要时会重新获取文件';

  @override
  String mirrorCacheClearedMessage(String size) {
    return '已释放 $size';
  }

  @override
  String get mirrorCacheClearFailedMessage => '无法清除缓存';

  @override
  String get mirrorCacheLimitSection => '大小上限';

  @override
  String get mirrorCacheLimitAuto => '自动';

  @override
  String get mirrorCacheLimitAutoSubtitle => '根据可用空间调整';

  @override
  String get mirrorCacheLoadFailed => '无法获取缓存信息';

  @override
  String get trayMenuNewWindow => '新建窗口';

  @override
  String get sectionMusicPlayer => '音乐播放器';

  @override
  String get useWaveformTimelineTitle => '波形时间轴';

  @override
  String get useAmbientBackgroundTitle => '氛围背景';

  @override
  String get useAmbientBackgroundSubtitle => '用封面图片中的颜色为音乐播放器背景着色。';

  @override
  String get exposureLockConflictTitle => '会在其他应用使用之前锁定';

  @override
  String get exposureLockConflictMessage =>
      '设为“立即”的保险库会在你离开此应用的瞬间锁定，而其他应用只有在此应用处于后台时才能访问已公开的保险库。“仅屏幕锁定”会让它保持可用，直到屏幕熄灭。';

  @override
  String get exposureLockConflictUseScreenLockOnly => '使用“仅屏幕锁定”';

  @override
  String get exposureLockConflictKeepImmediately => '保持“立即”';

  @override
  String get exposureLockConflictHint =>
      '设为“立即”后，此保险库会在你离开应用时立即锁定，因此其他应用无法使用它。“仅屏幕锁定”会让它保持可用，直到屏幕熄灭。';

  @override
  String get immediateAutoLockOptionSubtitleDesktop =>
      '在你锁定电脑或电脑进入睡眠时锁定，并在你离开应用后返回时锁定';

  @override
  String get exposureLockConflictHintInherited =>
      '此保险库遵循应用全局的“立即”锁定设置，因此会在你离开应用时立即锁定，其他应用无法使用它。“仅屏幕锁定”会让它保持可用，直到屏幕熄灭。';

  @override
  String get sectionReset => '重置';

  @override
  String get eraseAppDataTitle => '清除所有应用数据';

  @override
  String get eraseAppDataSubtitle => '从这台电脑删除设置、已保存的密码和保险库列表。保险库文件会保留。';

  @override
  String get eraseAppDataConfirmBody =>
      '将删除此用户帐户的设置、应用锁、已保存的密码和保险库列表。保险库文件不会被删除。请先关闭其他正在运行的 VaultExplorer。完成后应用将关闭。此操作无法撤销。';

  @override
  String get eraseAppDataConfirmAction => '清除并关闭';

  @override
  String get eraseAppDataLockFirst => '请先锁定所有保险库，再清除应用数据。';

  @override
  String eraseAppDataFailed(String items) {
    return '部分数据无法清除。请关闭 VaultExplorer 并手动删除：\n$items';
  }

  @override
  String get defaultFolderSetTitle => '设为默认目标文件夹';

  @override
  String get defaultFolderSetSubtitle => '下次将自动选择此文件夹。单次操作时仍可选择其他文件夹。';

  @override
  String get defaultFolderBadge => '默认';

  @override
  String get chooseDifferentFolderButton => '选择其他文件夹';

  @override
  String useDefaultFolderButton(String folder) {
    return '使用默认文件夹：$folder';
  }

  @override
  String get clearDefaultFolderButton => '清除默认';

  @override
  String get defaultFolderUnavailableMessage => '默认文件夹已不可用，请重新选择文件夹。';

  @override
  String get defaultFolderSheetTitle => '目标文件夹';

  @override
  String defaultFolderSheetUseButton(String folder) {
    return '保存到 $folder';
  }

  @override
  String get qrImportDialogTitle => '导入二维码';

  @override
  String get qrImportDialogHint => '选择二维码图片，或按 Ctrl+V 粘贴截图。';

  @override
  String get qrImportChoosePicture => '选择图片…';

  @override
  String get qrImportPasteFromClipboard => '从剪贴板粘贴';

  @override
  String get qrImportReading => '正在读取图片…';

  @override
  String get qrImportNoCodeFound => '在该图片中未找到二维码。请换一张更清晰或更大的图片。';

  @override
  String get qrImportUnsupportedPicture => '无法读取这种类型的图片。请使用 PNG、JPEG 或 WebP。';

  @override
  String get qrImportClipboardEmpty => '剪贴板中没有图片。';

  @override
  String get qrImportFailed => '无法读取该图片。';

  @override
  String get qrImportPictureTypes => '图片';

  @override
  String get authenticatorImportQrSubtitleDesktop =>
      '来自图片或剪贴板：单个二维码或 Google Authenticator 迁移二维码';

  @override
  String get maskHideAfterTitle => '离开后隐藏保险库';

  @override
  String get maskHideAfterConfirmTitle => '离开后保持保险库打开？';

  @override
  String get maskHideAfterConfirmMessage =>
      '在此期间，任何使用你已解锁手机的人都能打开保险库。关闭屏幕或长按标题即可将其隐藏。';

  @override
  String get maskHideAfterConfirmButton => '保持打开';

  @override
  String get maskHideAfterLockConflictTitle => '离开时保险库会锁定';

  @override
  String maskHideAfterLockConflictMessage(String time) {
    return '你离开应用的瞬间，它们的标签页就会关闭，只剩本地存储仍可见。改为在 $time 后锁定保险库？';
  }

  @override
  String maskHideAfterLockConflictUse(String time) {
    return '$time后锁定';
  }

  @override
  String get credentialsSectionHeader => '自动填充和通行密钥';

  @override
  String get credentialsAutofillTitle => '自动填充';

  @override
  String get credentialsPasskeysTitle => '通行密钥';

  @override
  String get credentialsPasskeysSubtitle => '在 Android 设置中开启';

  @override
  String get credentialsKeyboardTitle => '私密键盘';

  @override
  String get credentialsStatusOn => '已开启';

  @override
  String get credentialsStatusOff => '已关闭';

  @override
  String get credentialsVerifyTitle => '填充前验证';

  @override
  String get credentialsKeyboardLettersTitle => '专用键盘字母输入';

  @override
  String get credentialsKeyboardLettersSubtitle => '添加 ABC 键用于手动输入';

  @override
  String get credentialsOpenFailed => '无法打开设置';

  @override
  String get fieldPasskey => '通行密钥';

  @override
  String get credentialsAutoLockHint => '“立即”自动锁定会在填充前关闭保险库。';

  @override
  String get authenticatorTabCodes => '验证码';

  @override
  String get authenticatorTabItems => '全部项目';

  @override
  String get itemsFilterAll => '全部';

  @override
  String get itemsAllVaults => '所有保险库';

  @override
  String get itemsSortRecentlyModified => '最近修改';

  @override
  String get itemsEmptyStateTitle => '暂无项目';

  @override
  String get itemsEmptyStateMessage => '已解锁保险库中的登录信息、笔记、卡片及其他安全项目会显示在这里。';

  @override
  String get secureItemsTitle => '安全项目';

  @override
  String get customFieldsSectionLabel => '自定义字段';

  @override
  String get addCustomField => '添加自定义字段';

  @override
  String get customFieldNameLabel => '字段名称';

  @override
  String get customFieldValueLabel => '值';

  @override
  String get customFieldHideValue => '隐藏值';

  @override
  String get customFieldNameRequired => '请为每个自定义字段命名。';

  @override
  String customFieldNameInUse(String name) {
    return '已存在名为“$name”的字段。';
  }

  @override
  String get qrResultAuthenticatorCode => '验证码';

  @override
  String get qrResultAuthenticatorExport => '身份验证器导出';

  @override
  String get qrResultAgeFile => 'age 文件';

  @override
  String get qrResultLink => '链接';

  @override
  String get qrResultSms => '短信';

  @override
  String get qrResultWifi => 'Wi-Fi 网络';

  @override
  String get qrResultContact => '联系人名片';

  @override
  String get qrResultText => '文本';

  @override
  String get qrActionCopyPassword => '复制密码';

  @override
  String get qrActionSaveFile => '保存为文件';

  @override
  String get qrNeedsVault => '请先解锁保险库';

  @override
  String get qrOpenFailed => '没有应用可以打开';

  @override
  String get qrSaveFailed => '无法保存';

  @override
  String qrImportAccountsTitle(int count) {
    return '找到 $count 个账户';
  }

  @override
  String qrImportAccountsMessage(String vault) {
    return '导入到“$vault”？';
  }

  @override
  String qrFileSaved(String name) {
    return '已保存 $name';
  }

  @override
  String get decryptPromptTitle => '加密文件';

  @override
  String get decryptPromptViewOnly => '仅查看';

  @override
  String get decryptPromptViewOnlyHint => '在内存中解密，不创建任何文件。';

  @override
  String get decryptPromptDecryptHere => '解密到此处';

  @override
  String get decryptPromptDeleteEncrypted => '完成后删除加密文件';

  @override
  String get decryptPromptTooLarge => '文件过大，无法在不保存的情况下查看。请使用“解密到此处”。';

  @override
  String get decryptPromptFailed => '无法解密该文件';

  @override
  String get decryptPromptDone => '文件已解密';

  @override
  String get otpQrWarning => '任何扫描它的人都能生成你的验证码。';

  @override
  String get otpQrShow => '显示';

  @override
  String get otpQrFailed => '无法生成二维码';

  @override
  String get additionalWebsiteLabel => '其他网站';

  @override
  String get addWebsiteButton => '添加网站';

  @override
  String get passkeysSectionLabel => '通行密钥';

  @override
  String get passkeyRemovalHint => '移除的通行密钥会在保存时删除，且无法撤销。';

  @override
  String get attachmentsSectionLabel => '附件';

  @override
  String get attachFileButton => '添加附件';

  @override
  String attachmentsTooLarge(int limit) {
    return '每个条目最多可附加 $limit MB 的文件。';
  }

  @override
  String attachmentReadFailed(String name) {
    return '无法读取 $name。';
  }

  @override
  String get attachmentSaveCopy => '保存副本';

  @override
  String attachmentSaved(String name) {
    return '已保存 $name';
  }

  @override
  String get attachmentSaveFailed => '无法保存文件。';

  @override
  String get attachmentCopyTitle => '要保存未加密的副本吗？';

  @override
  String attachmentCopyMessage(String name) {
    return '$name 将保存到保管库之外，且不加密。该文件夹中的同名文件会被替换。';
  }

  @override
  String passwordInterchangeAttachmentsOmitted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个附件未包含在内：只有 KeePass（.kdbx）导出能携带文件。',
    );
    return '$_temp0';
  }

  @override
  String passwordInterchangePasskeysUnusable(int count) {
    return '目标应用无法用于登录的通行密钥（密钥类型不受支持）：$count。请同时保留在您的保险库中。';
  }

  @override
  String get passwordInterchangeExportPasswordOptional => '可选。留空则导出时不加密。';

  @override
  String passwordInterchangeCodesLeftOut(int count) {
    return '此应用不支持、未导出的验证码：$count。';
  }

  @override
  String get passwordInterchangeShowQrCodes => '显示二维码';

  @override
  String get passwordInterchangeQrInstructions =>
      '在 Google 身份验证器中依次选择“转移账号”和“导入账号”，然后扫描每个二维码。';

  @override
  String get passwordInterchangeQrFailed => '无法生成此二维码。';

  @override
  String get textEditorEditSource => '编辑源代码';

  @override
  String get keyboardShortcutsTitle => '键盘快捷键';

  @override
  String get keyboardShortcutsSubtitle => '查看和重新绑定键盘快捷键';

  @override
  String get keyboardShortcutsSearchHint => '搜索快捷键或按键';

  @override
  String get keyboardShortcutsFilterAll => '全部';

  @override
  String get keyboardShortcutsResetAll => '全部重置';

  @override
  String get keyboardShortcutsResetAllTitle => '重置所有快捷键？';

  @override
  String get keyboardShortcutsResetAllMessage => '这将把所有键盘快捷键恢复为默认按键绑定。';

  @override
  String get keyboardShortcutsResetOneTooltip => '恢复默认';

  @override
  String get keyboardShortcutsModifiedLabel => '已修改';

  @override
  String get keyboardShortcutsUnboundLabel => '未绑定';

  @override
  String get keyboardShortcutsFixedLabel => '固定';

  @override
  String get keyboardShortcutsNoResults => '没有匹配的快捷键';

  @override
  String keyboardShortcutsConflictBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '检测到 $count 处快捷键冲突。请重新绑定或清除高亮显示的按键。',
    );
    return '$_temp0';
  }

  @override
  String keyboardShortcutsConflictTooltip(String other) {
    return '与 $other 冲突';
  }

  @override
  String get keyboardShortcutsRebindPrompt => '请按下组合键';

  @override
  String get keyboardShortcutsRebindHint => '按 Esc 取消，或使用下方按钮清除或重置。';

  @override
  String keyboardShortcutsCurrentLabel(String keys) {
    return '当前：$keys';
  }

  @override
  String keyboardShortcutsDefaultLabel(String keys) {
    return '默认：$keys';
  }

  @override
  String get keyboardShortcutsClearButton => '清除';

  @override
  String get keyboardShortcutsUseEscapeButton => '使用 Esc';

  @override
  String get keyboardShortcutsReplaceButton => '替换';

  @override
  String keyboardShortcutsAlreadyUsedMessage(
    String keys,
    String action,
    String group,
  ) {
    return '$keys 已被“$action”（$group）使用。替换后将解除原有的绑定。';
  }

  @override
  String keyboardShortcutsAlreadyUsedMultipleMessage(
    String keys,
    String others,
  ) {
    return '$keys 已被 $others 使用。替换后将解除原有的绑定。';
  }

  @override
  String get keyboardShortcutsGroupApp => '应用与标签页';

  @override
  String get keyboardShortcutsGroupFileBrowser => '文件管理器';

  @override
  String get keyboardShortcutsGroupMediaViewer => '媒体查看器';

  @override
  String get keyboardShortcutsGroupTextEditor => '文本编辑器';

  @override
  String get keyboardShortcutsGroupPdfViewer => 'PDF 查看器';

  @override
  String get keyboardShortcutsGroupComicReader => '漫画与图书阅读器';

  @override
  String get keyboardShortcutsGroupImageEditor => '图像编辑器';

  @override
  String get keyboardShortcutsGroupAuthenticator => '身份验证器';

  @override
  String get shortcutAppOpenSettings => '打开设置';

  @override
  String get shortcutAppShowShortcuts => '显示键盘快捷键';

  @override
  String get shortcutAppNewWindow => '新建窗口';

  @override
  String get shortcutTabNew => '新建标签页';

  @override
  String get shortcutTabClose => '关闭标签页';

  @override
  String get shortcutTabNext => '下一个标签页';

  @override
  String get shortcutTabPrevious => '上一个标签页';

  @override
  String get shortcutTabJump => '跳转到第 1–8 / 最后一个标签页';

  @override
  String get shortcutBrowserBack => '返回';

  @override
  String get shortcutBrowserForward => '前进';

  @override
  String get shortcutBrowserUp => '返回上级文件夹';

  @override
  String get shortcutBrowserEditPath => '编辑路径';

  @override
  String get shortcutBrowserSearch => '在文件夹中搜索';

  @override
  String get shortcutBrowserRefresh => '刷新';

  @override
  String get shortcutBrowserNewFolder => '新建文件夹';

  @override
  String get shortcutBrowserSelectAll => '全选';

  @override
  String get shortcutBrowserCopy => '复制';

  @override
  String get shortcutBrowserCut => '剪切';

  @override
  String get shortcutBrowserPaste => '粘贴';

  @override
  String get shortcutBrowserRename => '重命名';

  @override
  String get shortcutBrowserDelete => '删除';

  @override
  String get shortcutBrowserOpen => '打开所选项';

  @override
  String get shortcutBrowserClearSelection => '清除选择';

  @override
  String get shortcutBrowserJumpFirst => '跳转到第一项';

  @override
  String get shortcutBrowserJumpLast => '跳转到最后一项';

  @override
  String get shortcutBrowserArrows => '移动选择（按住 Shift 扩展选择）';

  @override
  String get shortcutBrowserTypeAhead => '按名称跳转到项目';

  @override
  String get shortcutBrowserTypeAheadKey => '输入字母';

  @override
  String get shortcutMediaPlayPause => '播放 / 暂停';

  @override
  String get shortcutMediaSeekBack => '后退 5 秒 / 上一张图片';

  @override
  String get shortcutMediaSeekForward => '前进 5 秒 / 下一张图片';

  @override
  String get shortcutMediaSeekHint => '按住 Shift 在视频中快进/快退 30 秒';

  @override
  String get shortcutMediaSeekBack10 => '后退 10 秒';

  @override
  String get shortcutMediaSeekForward10 => '前进 10 秒';

  @override
  String get shortcutMediaVolumeUp => '增大音量';

  @override
  String get shortcutMediaVolumeDown => '减小音量';

  @override
  String get shortcutMediaMute => '静音 / 取消静音';

  @override
  String get shortcutMediaSpeedDown => '降低播放速度';

  @override
  String get shortcutMediaSpeedUp => '提高播放速度';

  @override
  String get shortcutMediaJumpStart => '跳到开头';

  @override
  String get shortcutMediaJumpEnd => '跳到结尾';

  @override
  String get shortcutMediaSubtitles => '切换字幕';

  @override
  String get shortcutMediaAbLoop => 'A-B 循环';

  @override
  String get shortcutMediaNext => '下一个文件';

  @override
  String get shortcutMediaPrevious => '上一个文件';

  @override
  String get shortcutMediaCopyImage => '复制图片到剪贴板';

  @override
  String get shortcutMediaRotate => '旋转 90°';

  @override
  String get shortcutMediaFileInfo => '文件信息';

  @override
  String get shortcutMediaBookmark => '书签';

  @override
  String get shortcutMediaThumbnails => '缩略图轮播';

  @override
  String get shortcutMediaOpenWith => '用其他应用打开';

  @override
  String get shortcutMediaRename => '重命名';

  @override
  String get shortcutMediaDelete => '删除';

  @override
  String get shortcutMediaToggleUi => '显示 / 隐藏控件';

  @override
  String get shortcutMediaFullscreen => '切换全屏';

  @override
  String get shortcutMediaClose => '关闭轮播 / 查看器';

  @override
  String get shortcutMediaJumpPercent => '跳转到视频 0%–90%';

  @override
  String get shortcutEditorSave => '保存';

  @override
  String get shortcutEditorFind => '查找';

  @override
  String get shortcutEditorFindNext => '查找下一个（富文本）';

  @override
  String get shortcutEditorFindPrevious => '查找上一个（富文本）';

  @override
  String get shortcutEditorGoToLine => '跳转到行';

  @override
  String get shortcutEditorUndo => '撤销';

  @override
  String get shortcutEditorRedo => '重做';

  @override
  String get shortcutEditorSelectAll => '全选';

  @override
  String get shortcutEditorToggleComment => '切换注释';

  @override
  String get shortcutEditorWordWrap => '切换自动换行';

  @override
  String get shortcutEditorMoveLineUp => '上移行';

  @override
  String get shortcutEditorMoveLineDown => '下移行';

  @override
  String get shortcutEditorIndent => '增加缩进';

  @override
  String get shortcutEditorOutdent => '减少缩进';

  @override
  String get shortcutEditorCloseTab => '关闭标签页';

  @override
  String get shortcutEditorNextTab => '下一个标签页';

  @override
  String get shortcutEditorPreviousTab => '上一个标签页';

  @override
  String get shortcutPdfFind => '查找';

  @override
  String get shortcutPdfFindNext => '查找下一个';

  @override
  String get shortcutPdfFindPrevious => '查找上一个';

  @override
  String get shortcutPdfPrint => '打印';

  @override
  String get shortcutPdfZoomIn => '放大';

  @override
  String get shortcutPdfZoomOut => '缩小';

  @override
  String get shortcutPdfFitZoom => '适应窗口';

  @override
  String get shortcutPdfCopy => '复制所选内容';

  @override
  String get shortcutPdfSelectAll => '全选';

  @override
  String get shortcutPdfPageNext => '下一屏';

  @override
  String get shortcutPdfPagePrevious => '上一屏';

  @override
  String get shortcutPdfFirstPage => '第一页';

  @override
  String get shortcutPdfLastPage => '最后一页';

  @override
  String get shortcutPdfScroll => '垂直滚动';

  @override
  String get shortcutPdfPanOrTurn => '平移或翻页';

  @override
  String get shortcutPdfClose => '关闭查找或查看器';

  @override
  String get shortcutComicNextPage => '下一页';

  @override
  String get shortcutComicPreviousPage => '上一页';

  @override
  String get shortcutComicScrollDown => '向下滚动';

  @override
  String get shortcutComicScrollUp => '向上滚动';

  @override
  String get shortcutComicFirstPage => '第一页';

  @override
  String get shortcutComicLastPage => '最后一页';

  @override
  String get shortcutComicTurnDirection => '翻页（跟随阅读方向）';

  @override
  String get shortcutComicClose => '关闭阅读器';

  @override
  String get shortcutImageEditorUndo => '撤销';

  @override
  String get shortcutImageEditorSave => '保存';

  @override
  String get shortcutImageEditorClose => '取消工具或关闭';

  @override
  String get shortcutAuthSearch => '聚焦搜索';

  @override
  String get shortcutAuthRefresh => '刷新';

  @override
  String get rootFolderFull => '顶层文件夹已满，但仍有可用空间。请删除其中的部分文件或将其移入子文件夹后重试。';

  @override
  String get externalReadCompatTitle => '外部应用兼容模式';

  @override
  String get externalReadCompatSubtitle =>
      '修复在流式读取失败的设备上使用外部应用时出现的黑屏或播放故障。打开速度会变慢：会先完整解密文件，需要至少“文件大小 + 256 MB”的可用空间，并将已解除链接的临时副本写入应用私有存储（保险库锁定时清除）。';

  @override
  String get externalReadCompatUpdateErrorMessage => '无法更新外部应用兼容模式';

  @override
  String get externalReadPrepareTitle => '正在准备文件…';

  @override
  String get externalReadPrepareStarting => '正在准备…';

  @override
  String externalReadPrepareProgress(String done, String total) {
    return '$done / $total';
  }

  @override
  String get externalReadPrepareCancelling => '正在取消…';

  @override
  String get externalReadCacheTitle => '临时副本';

  @override
  String get externalReadCacheSubtitle =>
      '即使保险库保持解锁状态也会清除已缓存的副本。正在读取副本的外部应用会立即停止，需要重新打开该文件。';

  @override
  String get externalReadCacheClearButton => '清除';

  @override
  String get externalReadCacheLoadFailed => '无法获取占用空间';

  @override
  String get textEditorDefaultEncodingLabel => '默认编码';

  @override
  String get textEditorDefaultEncodingDescription => '用于没有 BOM 且不是有效 UTF-8 的文件';

  @override
  String textEditorDefaultEncodingUnsupported(String encoding) {
    return '此平台不支持 $encoding；将使用 UTF-8';
  }

  @override
  String get textEditorEncodingSearchHint => '搜索编码…';
}
