// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get usbAttachPromptTitle => 'USB接続時の確認を表示';

  @override
  String get usbAttachPromptSubtitle =>
      'USBドライブ接続時にAndroidの確認画面を表示します。オフでも「USBドライブをマウント」は使えます。';

  @override
  String get usbAttachPromptUpdateErrorMessage => 'USB接続の設定を変更できませんでした。';

  @override
  String get cancel => 'キャンセル';

  @override
  String get close => '閉じる';

  @override
  String get search => '検索';

  @override
  String get goBack => '戻る';

  @override
  String xOfYCounter(int current, int total) {
    return '$current / $total';
  }

  @override
  String get pdfViewerGoToPageTitle => 'ページに移動';

  @override
  String pdfViewerPageNumberHint(int pageCount) {
    return 'ページ番号（1～$pageCount）';
  }

  @override
  String get pdfViewerPageLabel => 'ページ';

  @override
  String get pdfViewerGoButton => '移動';

  @override
  String get pdfViewerPrintTooltip => '文書を印刷';

  @override
  String get pdfViewerPrintFailed => '印刷できませんでした';

  @override
  String get pdfViewerLoadingDocument => '文書を読み込み中…';

  @override
  String get pdfViewerCannotOpenTitle => 'PDFを開けません';

  @override
  String get pdfViewerEditUnavailable => 'この文書では編集を利用できません';

  @override
  String get paste => '貼り付け';

  @override
  String get clear => 'クリア';

  @override
  String clipboardTooltipInteractive(String verb, int count) {
    return '$verb（$count）— タップで詳細、長押しで貼り付け';
  }

  @override
  String clipboardTooltipViewOnly(String verb, int count) {
    return '$verb（$count）— クリップボードの詳細';
  }

  @override
  String clipboardSourceLabel(String source) {
    return '元: $source';
  }

  @override
  String get clipboardDefaultSourceName => '保管庫';

  @override
  String clipboardHeaderCount(String verb, num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count個のアイテム',
    );
    return '$verb $_temp0';
  }

  @override
  String clipboardMoreItems(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '他$count個',
    );
    return '$_temp0';
  }

  @override
  String get advancedParametersTitle => '詳細パラメータ';

  @override
  String get encryptionAlgorithmLabel => '暗号化アルゴリズム';

  @override
  String get hashAlgorithmLabel => 'ハッシュアルゴリズム';

  @override
  String get clipboardVerbCopying => 'コピー中';

  @override
  String clipboardFromSourceSuffix(String source) {
    return ' 「$source」から';
  }

  @override
  String get clipboardOpenContainerToPaste => '貼り付け先のコンテナを開いてください';

  @override
  String get keyfilesOptionalLabel => 'キーファイル（任意）';

  @override
  String get addFile => 'ファイルを追加';

  @override
  String get noKeyfilesAttached => 'キーファイルが添付されていません';

  @override
  String multiOpLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件の転送',
    );
    return '$_temp0';
  }

  @override
  String get thumbnailSizeResolutionLabel => 'サムネイルサイズ（解像度）';

  @override
  String get jpegCompressionQualityLabel => 'JPEG圧縮品質';

  @override
  String get done => '完了';

  @override
  String get confirm => '確認';

  @override
  String get couldNotPickKeyfiles => 'キーファイルを選択できませんでした';

  @override
  String get filesystemLabelEncryptedVault => 'この暗号化された保管庫';

  @override
  String get filesystemLabelThisContainer => 'このコンテナ';

  @override
  String get nounFile => 'ファイル';

  @override
  String get nounFolder => 'フォルダ';

  @override
  String get nounFileCapitalized => 'ファイル';

  @override
  String get nounFolderCapitalized => 'フォルダ';

  @override
  String get unitBytes => 'バイト';

  @override
  String get unitCharacters => '文字';

  @override
  String get validationEmptyName => '名前を空にすることはできません。';

  @override
  String validationReservedNavName(String name, String noun) {
    return '「$name」は予約されているため、$noun名に使用できません。';
  }

  @override
  String validationIllegalChar(String char, int position, String fsLabel) {
    return '$position文字目の「$char」は$fsLabelでは使用できません。';
  }

  @override
  String validationControlChar(int position, String code, String fsLabel) {
    return '$position文字目: 制御文字（コード $code）は$fsLabelでは使用できません。';
  }

  @override
  String validationReservedDeviceName(String name, String fsLabel) {
    return '「$name」は$fsLabelの予約済みデバイス名です（CON、PRN、AUX、NUL、COM0–9、LPT0–9）。拡張子の有無にかかわらず使用できません。';
  }

  @override
  String validationTrailingSpace(String noun, String fsLabel) {
    return '$fsLabelでは、$noun名を空白で終わらせることはできません';
  }

  @override
  String validationTrailingDot(String noun, String fsLabel) {
    return '$fsLabelでは、$noun名を「.」で終わらせることはできません';
  }

  @override
  String validationNameTooLong(
    int length,
    String unit,
    String fsLabel,
    int maxLength,
    String noun,
  ) {
    return 'この名前は$length$unitです。$fsLabelでは$noun名につき最大$maxLength$unitまでです。';
  }

  @override
  String validationPathTooLong(int length, String fsLabel, int maxLength) {
    return '完全なパスは$length文字です。$fsLabelでは最大$maxLength文字までです。';
  }

  @override
  String conflictSameType(String noun, String name) {
    return '「$name」という名前の$nounはすでにここに存在します。';
  }

  @override
  String conflictCrossType(
    String existingNoun,
    String name,
    String candidateNoun,
  ) {
    return '「$name」という名前の$existingNounはすでにここに存在します — $candidateNounと同じ名前は使用できません。';
  }

  @override
  String get readOnlyContainerWarning => 'このコンテナは読み取り専用でマウントされています。';

  @override
  String get protectHiddenVolumeToggleTitle => '隠しボリュームを保護';

  @override
  String get protectHiddenVolumeToggleSubtitle => '外側のボリュームへの書き込みによる損傷を防止します';

  @override
  String deleteItemsTitle(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のアイテムを削除しますか？',
    );
    return '$_temp0';
  }

  @override
  String get deleteFoldersWarning => 'これらの項目とフォルダ内のすべての内容が完全に削除されます。';

  @override
  String get deleteFilesWarning => 'これらの項目はボリュームから完全に削除されます。';

  @override
  String get delete => '削除';

  @override
  String get remove => '外す';

  @override
  String get create => '作成';

  @override
  String get rename => '名前を変更';

  @override
  String renameMultipleTitle(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のアイテムの名前を変更',
    );
    return '$_temp0';
  }

  @override
  String get newFolderTitle => '新規フォルダ';

  @override
  String get newTextFileTitle => '新規テキストファイル';

  @override
  String get folderNameHint => 'フォルダ名';

  @override
  String get filenameHint => 'ファイル名.txt';

  @override
  String get newNameHint => '新しい名前';

  @override
  String get baseNameHint => 'ベース名';

  @override
  String couldntCreateItem(String name) {
    return '「$name」を作成できませんでした — コンテナがまだマウントされているか確認してください';
  }

  @override
  String couldntCreateItemWriteFailed(String name) {
    return 'Couldn\'t create \"$name\" — writing to the container failed';
  }

  @override
  String couldntRenameSingle(String name) {
    return '「$name」の名前を変更できませんでした — 同じ名前の項目がすでに存在する可能性があります';
  }

  @override
  String couldntRenameMultiWithReason(num count, String reason) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件の名前を変更できませんでした: $reason',
    );
    return '$_temp0';
  }

  @override
  String couldntRenameMultiNoReason(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件の名前を変更できませんでした',
    );
    return '$_temp0';
  }

  @override
  String get hiddenVolumeErrorInvalidSize => '0より大きい有効な隠しサイズを入力してください';

  @override
  String get hiddenVolumeErrorTooLargeVsOuter =>
      '隠しボリュームのサイズは外側のボリュームのサイズより小さくする必要があります';

  @override
  String get hiddenVolumeErrorTooLargeForContainer =>
      '隠しボリュームのサイズがこのコンテナサイズに対して大きすぎます';

  @override
  String get hiddenVolumeErrorCredentialsRequired =>
      '隠しボリュームには専用のパスワードまたはキーファイルが必要です。';

  @override
  String get hiddenVolumeErrorCredentialsMustDiffer =>
      '隠しボリュームの認証情報（パスワード、PIM、キーファイル）を外部ボリュームと同じにすることはできません。';

  @override
  String get vaultItemTypePassword => 'パスワード';

  @override
  String get vaultItemTypePaymentCard => '支払いカード';

  @override
  String get vaultItemTypeIdentity => '身分証明書';

  @override
  String get vaultItemTypeSecureNote => 'セキュアノート';

  @override
  String get vaultItemTypeBankAccount => '銀行口座';

  @override
  String get vaultItemTypeSoftwareLicense => 'ソフトウェアライセンス';

  @override
  String get fieldUsernameEmail => 'ユーザー名 / メールアドレス';

  @override
  String get fieldPassword => 'パスワード';

  @override
  String get fieldWebsiteUrl => 'ウェブサイトURL';

  @override
  String get fieldTotpSecret => 'TOTPシークレット（2FA）';

  @override
  String get fieldNotes => 'メモ';

  @override
  String get fieldCardholderName => 'カード名義人';

  @override
  String get fieldCardNumber => 'カード番号';

  @override
  String get fieldExpiryMMYY => '有効期限（MM/YY）';

  @override
  String get fieldCvvCvc => 'CVV / CVC';

  @override
  String get fieldPin => 'PIN';

  @override
  String get fieldIssuingBank => '発行銀行';

  @override
  String get fieldFullName => '氏名';

  @override
  String get fieldDateOfBirth => '生年月日';

  @override
  String get fieldNationality => '国籍';

  @override
  String get fieldPassportNumber => 'パスポート番号';

  @override
  String get fieldPassportExpiry => 'パスポート有効期限';

  @override
  String get fieldNationalIdSsn => 'マイナンバー / 国民ID';

  @override
  String get fieldDriversLicense => '運転免許証';

  @override
  String get fieldAddress => '住所';

  @override
  String get fieldPhone => '電話番号';

  @override
  String get fieldEmail => 'メールアドレス';

  @override
  String get fieldNote => 'メモ';

  @override
  String get fieldBankName => '銀行名';

  @override
  String get fieldAccountHolder => '口座名義人';

  @override
  String get fieldAccountNumber => '口座番号';

  @override
  String get fieldRoutingSortCode => '銀行コード / 支店コード';

  @override
  String get fieldIban => 'IBAN';

  @override
  String get fieldSwiftBic => 'SWIFT / BIC';

  @override
  String get fieldAccountType => '口座種別';

  @override
  String get fieldProductName => '製品名';

  @override
  String get fieldLicenseKey => 'ライセンスキー';

  @override
  String get fieldRegisteredTo => '登録者';

  @override
  String get fieldPurchaseDate => '購入日';

  @override
  String get fieldExpiryRenewalDate => '有効期限 / 更新日';

  @override
  String get fieldDownloadUrl => 'ダウンロードURL';

  @override
  String get fieldRegistrationEmail => '登録用メールアドレス';

  @override
  String get titleRequired => 'タイトルは必須です';

  @override
  String newTypeTitle(String typeLabel) {
    return '新規$typeLabel';
  }

  @override
  String editItemTitle(String title) {
    return '$titleを編集';
  }

  @override
  String get save => '保存';

  @override
  String typeNameHint(String typeLabel) {
    return '$typeLabelの名前';
  }

  @override
  String get titleSectionLabel => 'タイトル';

  @override
  String get fieldsSectionLabel => '項目';

  @override
  String get encryptedStorageHint => 'すべての項目はコンテナ内に暗号化されて保存されます。';

  @override
  String copiedSuffix(String fieldLabel) {
    return '$fieldLabelをコピーしました';
  }

  @override
  String get copy => 'コピー';

  @override
  String get failedToSaveCheckMounted =>
      '保存に失敗しました — コンテナがまだマウントされているか確認してください';

  @override
  String get discardChangesTitle => '変更を破棄しますか？';

  @override
  String get discardChangesMessage => '保存されていない変更は失われます。';

  @override
  String get discard => '破棄';

  @override
  String get keepEditing => '編集を続ける';

  @override
  String get deleteItemTitle => 'アイテムを削除しますか？';

  @override
  String deleteItemMessage(String title) {
    return '「$title」は保管庫から完全に削除されます。';
  }

  @override
  String get removeFromBookmarks => 'ブックマークから削除';

  @override
  String get edit => '編集';

  @override
  String labelCopiedToClipboard(String label) {
    return '$labelをクリップボードにコピーしました';
  }

  @override
  String get noFieldsFilledIn => '入力された項目がありません。\n「編集」をタップして詳細を追加してください。';

  @override
  String get sectionLabelDetails => '詳細';

  @override
  String get sectionLabelInfo => '情報';

  @override
  String get metaLabelType => '種類';

  @override
  String get metaLabelCreated => '作成日';

  @override
  String get metaLabelModified => '更新日';

  @override
  String copyFieldTooltip(String fieldLabel) {
    return '$fieldLabelをコピー';
  }

  @override
  String get readOnlyCantAddItemsTooltip => '読み取り専用 — アイテムを追加できません';

  @override
  String get extractArchive => 'アーカイブを展開';

  @override
  String get verbArchive => '圧縮';

  @override
  String get verbArchived => '圧縮済み';

  @override
  String get verbExtracted => '展開済み';

  @override
  String get verbArchiving => '圧縮中';

  @override
  String get verbExtracting => '展開中';

  @override
  String get fileOpExtractingArchive => 'アーカイブを展開中…';

  @override
  String fileOpExtractingArchiveName(String name) {
    return '$nameを展開中…';
  }

  @override
  String fileOpArchivingBytes(String bytes) {
    return '圧縮中… ($bytes)';
  }

  @override
  String get newItemTooltip => '新規アイテム';

  @override
  String get camera => 'カメラ';

  @override
  String get importFiles => 'ファイルをインポート';

  @override
  String get importFolder => 'フォルダをインポート';

  @override
  String get secureItem => 'セキュアアイテム';

  @override
  String get appNameVaultExplorer => 'Vault Explorer';

  @override
  String get appNameZipExplorer => 'Archive Explorer';

  @override
  String get archiveExplorerPermissionTitle => 'ストレージへのアクセスが必要です';

  @override
  String get archiveExplorerGrantAccess => 'アクセスを許可';

  @override
  String get fileAssocInAppTextEditor => 'アプリ内テキストエディタ';

  @override
  String get fileAssocInAppMediaViewer => 'アプリ内メディアビューア';

  @override
  String fileAssocAppPrefix(String name) {
    return 'アプリ: $name';
  }

  @override
  String get fileAssocExternalApp => '外部アプリ';

  @override
  String get appSettingsTitle => 'アプリ設定';

  @override
  String get sectionSecurityPrivacy => 'セキュリティとプライバシー';

  @override
  String get sectionAppearanceInterface => '外観とインターフェース';

  @override
  String get sectionVaultFileHandling => '保管庫とファイル処理';

  @override
  String get masterPasswordTitle => 'マスターパスワード';

  @override
  String get masterPasswordActiveSubtitle => '有効 — タップして解除';

  @override
  String get newPasswordLabel => '新しいパスワード';

  @override
  String get masterPasswordFieldLabel => 'マスターパスワード';

  @override
  String get confirmPasswordLabel => 'パスワードの確認';

  @override
  String get setPassword => 'パスワードを設定';

  @override
  String get biometricUnlockTitle => '生体認証ロック解除';

  @override
  String get autoLockContainersTitle => 'コンテナの自動ロック';

  @override
  String get autoLockContainersSubtitle => '非アクティブ状態が続くと、開いている保管庫を自動的にロックします';

  @override
  String get autoLockTimeoutLabel => '自動ロックまでの時間';

  @override
  String get immediately => 'すぐに';

  @override
  String nMinutes(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count分',
    );
    return '$_temp0';
  }

  @override
  String nHours(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count時間',
    );
    return '$_temp0';
  }

  @override
  String get customDurationOption => 'カスタム…';

  @override
  String get customDurationDialogTitle => 'カスタム時間';

  @override
  String get sessionOnlyVaultsTitle => '保管庫リストを保存しない';

  @override
  String get sessionOnlyVaultsSubtitle =>
      '追加または開いた保管庫をアプリを閉じるまでのみ保持し、それらを特定する情報は一切ディスクに書き込みません';

  @override
  String get closeToTrayTitle => '閉じるとトレイに格納';

  @override
  String get closeToTraySubtitle =>
      'ウィンドウを閉じても終了せず、システムトレイに隠れます。終了するにはトレイのメニューを使います。';

  @override
  String get trayMenuShow => 'VaultExplorer を表示';

  @override
  String get trayMenuQuit => '終了';

  @override
  String get blockScreenshotsTitle => 'スクリーンショットをブロック';

  @override
  String get blockScreenshotsSubtitle => 'スクリーンショットを防止し、最近使ったアプリのプレビューを非表示にします';

  @override
  String get blockScreenshotsSubtitleDesktop => 'スクリーンショットと画面録画を防止します';

  @override
  String get scramblePinPadTitle => 'PINキーの配置をシャッフル';

  @override
  String get scramblePinPadSubtitle => 'ロック解除のPIN入力時に数字の並びをランダムにします';

  @override
  String get hidePatternTraceTitle => 'パターンの軌跡を隠す';

  @override
  String get hidePatternTraceSubtitle => 'ロック解除パターンの入力中に線と点を表示しません';

  @override
  String get keepVaultsRunningInBackgroundTitle => '保管庫をバックグラウンドで維持';

  @override
  String get keepVaultsRunningInBackgroundSubtitle => '鍵はロックするまでメモリに残ります。';

  @override
  String get lightModeTitle => 'ライトモード（バックグラウンドでメモリを解放）';

  @override
  String get lightModeSubtitle =>
      'アプリが選択した時間バックグラウンドにあると、アプリの画面を閉じてメモリを解放します。再度開くには少し時間がかかり、未保存の編集内容は失われます。';

  @override
  String get lightModeDelayLabel => 'インターフェースを閉じるまでの時間';

  @override
  String get lightModeStatusReady => '準備完了：選択した時間バックグラウンドにあると、画面が閉じられます。';

  @override
  String get lightModeStatusScreenLock =>
      '無効：ロック解除済みの保管庫が一定時間操作がないと自動でロックされる設定で、画面（インターフェース）が必要です。保管庫の自動クローズを「しない」または「画面ロック時のみ」に、またはアプリ全体の自動ロックを「画面ロック時のみ」または「すぐに」にしてください。';

  @override
  String get lightModeStatusKeepRunning =>
      '無効：ロック解除済みの保管庫を利用可能に保つため、「保管庫をバックグラウンドで維持」を有効にしてください（または保管庫を他のアプリと共有してください）。';

  @override
  String get lightModeStatusUsb => '無効：USB の保管庫がロック解除されています。';

  @override
  String get lightModeStatusBusy => '現在は無効：ファイル操作、メディア再生、または録画が進行中です。';

  @override
  String get memoryProfileTitle => 'メモリ使用量';

  @override
  String get memoryProfileSubtitle =>
      '低い設定ではメモリを節約できますが、画像の再読み込みが増えます。自動ではデバイスに合わせて段階が選ばれます。';

  @override
  String get memoryProfileAuto => '自動';

  @override
  String get memoryProfileLow => '低';

  @override
  String get memoryProfileBalanced => 'バランス';

  @override
  String get memoryProfileHigh => '高';

  @override
  String get notificationPermissionDeniedMessage =>
      '通知の権限が拒否されました。保管庫は開いたままですが、通知は表示されません。';

  @override
  String get discreteModeTitle => 'マスクモード';

  @override
  String get discreteModeActiveSubtitle =>
      '有効 — 現在アプリは「Archive Explorer」として表示されています';

  @override
  String get discreteModeInactiveSubtitle => 'ホーム画面でこのアプリをzipアーカイブブラウザに偽装します';

  @override
  String get enableDiscreteModeTitle => 'マスクモードを有効にしますか？';

  @override
  String get disableDiscreteModeTitle => 'マスクモードを無効にしますか？';

  @override
  String get enableDiscreteModeMessage =>
      'アプリのアイコンと名前が「Archive Explorer」（ZIPの閲覧・展開アプリ）に変わります。\n\n保管庫を開くには、タイトルを2秒間長押ししてください。';

  @override
  String get disableDiscreteModeMessage => 'アイコンと名前が「Vault Explorer」に戻ります。';

  @override
  String get enable => '有効にする';

  @override
  String get disable => '無効にする';

  @override
  String get discreteModeEnabledSnack =>
      'マスクモードをオンにしました。アプリを終了します。新しいアイコンから開き直してください。';

  @override
  String get discreteModeDisabledSnack =>
      'マスクモードをオフにしました。アプリを終了します。新しいアイコンから開き直してください。';

  @override
  String get failedToChangeDiscreteMode => 'マスクモードの変更に失敗しました';

  @override
  String get cacheDerivedKeysTitle => '導出鍵をデフォルトでキャッシュ';

  @override
  String get cacheDerivedKeysSubtitle => '導出された鍵情報をKeystoreに保存し、ロック解除を高速化します';

  @override
  String get appThemeLabel => 'アプリテーマ';

  @override
  String get systemDefault => 'システムのデフォルト';

  @override
  String get lightTheme => 'ライトテーマ';

  @override
  String get darkTheme => 'ダークテーマ';

  @override
  String get useMaterialYouTitle => 'Material Youを使用';

  @override
  String get useMaterialYouSubtitle => 'アプリの色を壁紙に合わせます（Android 12以降）';

  @override
  String get sortContainersByLabel => 'コンテナの並べ替え基準';

  @override
  String get autoOpenOnUnlockTitle => 'ロック解除時に自動で開く';

  @override
  String get autoOpenOnUnlockActiveSubtitle => '保管庫のロック解除後に自動的に開きます';

  @override
  String get autoOpenOnUnlockInactiveSubtitle => '保管庫のロック解除のみ行い、ダッシュボードにとどまります';

  @override
  String get enableJsHtmlTitle => 'HTMLビューアでJavaScriptを有効にする';

  @override
  String get jsEnabledSubtitle => 'ローカルHTMLファイルでJavaScriptが有効です';

  @override
  String get jsDisabledSubtitle => 'ローカルHTMLファイルでJavaScriptが無効です';

  @override
  String get fastStorageAccessTitle => '高速ストレージアクセス';

  @override
  String get fastStorageAccessGrantedSubtitle =>
      'すべてのファイルへのアクセスが許可されています（最大速度）';

  @override
  String get fastStorageAccessNotGrantedSubtitle =>
      '最適な速度のため、システム設定で「すべてのファイルへのアクセス」を許可してください';

  @override
  String get showStorageLocationsTitle => 'サイドバーにストレージの場所を表示';

  @override
  String get showStorageLocationsSubtitle =>
      'ローカルストレージと追加した場所を表示します。ローカルストレージには「すべてのファイルへのアクセス」が必要です。';

  @override
  String get localStorageCardTitle => 'ローカルストレージ';

  @override
  String get enableFastStorageAccessTitle => '高速ストレージアクセスを有効にする';

  @override
  String get enableFastStorageAccessMessage =>
      '「すべてのファイルへのアクセス」により直接のファイル操作が可能になり、フォルダ保管庫が高速化します。';

  @override
  String get disableStorageAccessTitle => 'ストレージアクセスを無効にする';

  @override
  String get disableStorageAccessMessage =>
      '「すべてのファイルへのアクセス」は、システム設定でオフにする必要があります。設定を開きますか？';

  @override
  String get enableStoragePermissionLegacyTitle => 'ストレージへのアクセスを許可';

  @override
  String get enableStoragePermissionLegacyMessage =>
      'ストレージ権限により直接のファイル操作が可能になり、フォルダ保管庫が高速化します。Androidが確認を求めます。';

  @override
  String get disableStoragePermissionLegacyMessage =>
      'ストレージ権限は、システム設定でオフにする必要があります。設定を開きますか？';

  @override
  String get openSettings => '設定を開く';

  @override
  String get useThisPasswordButton => 'このパスワードを使用';

  @override
  String get quickPasswordGeneratorSheetTitle => 'パスワード生成ツール';

  @override
  String get androidFileProviderTitle => 'Androidファイルプロバイダ';

  @override
  String get androidFileProviderSubtitle =>
      '新規コンテナをデフォルトでAndroidファイルピッカーに公開します';

  @override
  String get thumbnailCachingDefaultLabel => 'サムネイルのキャッシュ（デフォルト）';

  @override
  String get thumbnailQualityDefaultLabel => 'サムネイルの画質（デフォルト）';

  @override
  String get fileAssociationsHeader => 'ファイルの関連付け';

  @override
  String get noFileAssociationsYet => '保存済みのファイル関連付けはありません。';

  @override
  String get defaultActionsHeader => '非標準ファイルを開く際のデフォルト動作：';

  @override
  String get removeAssociationTooltip => '関連付けを削除';

  @override
  String get sectionBackupRestore => 'バックアップ';

  @override
  String get exportSettingsTitle => '設定をエクスポート';

  @override
  String get exportSettingsSubtitle =>
      'アプリ、ファイルマネージャー、メディアプレーヤー、テキストエディタの設定をファイルに保存します。スキンは任意です。';

  @override
  String get importSettingsTitle => '設定をインポート';

  @override
  String get importSettingsSubtitle =>
      'ファイルからアプリ、ファイルマネージャー、メディアプレーヤー、テキストエディタの設定を復元します';

  @override
  String get importSettingsConfirmTitle => '設定をインポートしますか？';

  @override
  String get importSettingsConfirmMessage =>
      'アプリの設定を置き換えます。スキンとレイアウトは変更されません。元に戻せません。';

  @override
  String get exportSettingsOnlyTitle => '設定のみ';

  @override
  String get exportSettingsOnlySubtitle =>
      'アプリ、ファイルマネージャー、メディアプレーヤー、テキストエディタの設定';

  @override
  String get exportSettingsWithSkinsTitle => '設定とスキン';

  @override
  String get exportSettingsWithSkinsSubtitle => 'カスタムアプリスキンも保存します';

  @override
  String get importSettingsConfirmFullMessage =>
      'アプリ、ファイルマネージャー、メディアプレーヤー、テキストエディタの設定をレイアウトごと置き換えます。スキンは変更されません。元に戻せません。';

  @override
  String get importSettingsConfirmFullSkinsMessage =>
      'アプリ、ファイルマネージャー、メディアプレーヤー、テキストエディタの設定をレイアウトごと置き換え、このファイルのスキンを追加します。同名のスキンは置き換えられます。元に戻せません。';

  @override
  String get exportSettingsSuccessMessage => '設定をエクスポートしました';

  @override
  String get importSettingsSuccessMessage => '設定をインポートしました';

  @override
  String get exportSettingsErrorMessage => '設定をエクスポートできませんでした';

  @override
  String get importSettingsInvalidFileMessage => 'そのファイルは有効な設定エクスポートではありません';

  @override
  String get sectionDebug => 'デバッグ';

  @override
  String get debugLoggingTitle => 'デバッグログ';

  @override
  String get debugLoggingSubtitle => 'コンテナ操作の詳細な診断ログを記録します';

  @override
  String get logcatTitle => 'Logcat';

  @override
  String get logcatSubtitle => 'デバイスログの表示と保存';

  @override
  String logcatSavedMessage(String path) {
    return 'ログを$pathに保存しました';
  }

  @override
  String get logcatSaveErrorMessage => 'ログの保存に失敗しました';

  @override
  String get logcatCopiedMessage => 'ログをクリップボードにコピーしました';

  @override
  String get logcatUnavailableMessage => 'このデバイスではLogcatを利用できません';

  @override
  String get logcatEmptyMessage => 'ログ行を待機しています…';

  @override
  String get logcatClearTooltip => 'ログを消去';

  @override
  String get logcatSaveTooltip => 'ログを保存';

  @override
  String get logcatFilterAppOnly => 'アプリのみ';

  @override
  String get logcatFilterAll => 'すべてのログ';

  @override
  String get logcatSearchHint => 'ログを検索…';

  @override
  String get logcatClearedMessage => 'ログを消去しました';

  @override
  String get logcatCopyTooltip => 'ログをコピー';

  @override
  String get retryButton => '再試行';

  @override
  String get aboutAppTitle => 'VaultExplorerについて';

  @override
  String get failedToSaveSettings => '設定の保存に失敗しました';

  @override
  String get masterPasswordSetSnack => 'マスターパスワードを設定しました';

  @override
  String get passwordCannotBeEmpty => 'パスワードを空にすることはできません';

  @override
  String get atLeast4CharsRequired => '4文字以上必要です';

  @override
  String get passwordsDoNotMatch => 'パスワードが一致しません';

  @override
  String get failedToHashPassword => 'パスワードのハッシュ化に失敗しました — もう一度お試しください';

  @override
  String get languageLabel => '言語';

  @override
  String get biometricNotAvailable => 'このデバイスでは生体認証を利用できません';

  @override
  String get biometricsChangedFallbackMessage =>
      '生体情報が変更されたため、生体認証によるロック解除をオフにしました。パスワードを使用してください。';

  @override
  String get unlockVaultExplorerReason => 'VaultExplorerのロックを解除';

  @override
  String biometricErrorWithCode(String code) {
    return '生体認証エラー: $code';
  }

  @override
  String tooManyFailedAttempts(num seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds秒',
    );
    return '失敗回数が多すぎます。$_temp0後にもう一度お試しください。';
  }

  @override
  String get enterMasterPasswordPrompt => 'マスターパスワードを入力してください';

  @override
  String incorrectPasswordLockedFor(int seconds, num attempts) {
    String _temp0 = intl.Intl.pluralLogic(
      attempts,
      locale: localeName,
      other: '$attempts回',
    );
    return 'パスワードが正しくありません。$_temp0失敗したため、$seconds秒間ロックされます。';
  }

  @override
  String incorrectPasswordAttempts(num attempts) {
    String _temp0 = intl.Intl.pluralLogic(
      attempts,
      locale: localeName,
      other: '失敗$attempts回',
    );
    return 'パスワードが正しくありません（$_temp0）。';
  }

  @override
  String get brandNameNoSpace => 'VaultExplorer';

  @override
  String get enterPasswordSubtitle => '続行するにはマスターパスワードを入力してください';

  @override
  String get masterPasswordFieldLabelTitleCase => 'マスターパスワード';

  @override
  String get unlock => 'ロック解除';

  @override
  String get connectAtLeast4Dots => '4つ以上のドットをつないでください';

  @override
  String get patternsDontMatch => 'パターンが一致しません — もう一度お試しください';

  @override
  String get drawUnlockPatternTitle => 'ロック解除パターンを描く';

  @override
  String get confirmPatternTitle => 'パターンを確認してください';

  @override
  String get drawSamePatternAgain => '同じパターンをもう一度描いてください';

  @override
  String get enterAtLeast4Digits => '4桁以上の数字を入力してください';

  @override
  String get pinsDontMatch => 'PINが一致しません — もう一度お試しください';

  @override
  String get createUnlockPinTitle => 'ロック解除用PINを作成してください';

  @override
  String get confirmPinTitle => 'PINを確認してください';

  @override
  String get enterSamePinAgain => '同じPINをもう一度入力してください';

  @override
  String get enterUnlockPinTitle => 'ロック解除用PINを入力';

  @override
  String get noPinConfiguredMessage => 'PINが設定されていません。パスワードを手動で入力してください。';

  @override
  String pinLockedForSeconds(int seconds) {
    return '失敗回数が多すぎます。$seconds秒間ロックされます。';
  }

  @override
  String get initSecureCredsPinMessage =>
      '安全な認証情報を設定しています。PINでのアクセスを許可するため、一度手動でロックを解除してください。';

  @override
  String get setPinButton => 'PINを設定';

  @override
  String get changePinButton => 'PINを変更';

  @override
  String get pinSetupRequiredBeforeSaving => '保存する前にPINを設定してください。';

  @override
  String get pinSetupRequiredAboveBeforeSaving => '保存する前に上でPINを設定してください。';

  @override
  String get verifyPinTitle => 'PINを確認';

  @override
  String get incorrectPinError => 'PINが正しくありません';

  @override
  String get moreOptionsTooltip => 'その他のオプション';

  @override
  String get containerAlreadyMounted => 'このコンテナはすでにマウントされています。';

  @override
  String get noVaultFolderFormatDetected =>
      'このフォルダにmasterkey.cryptomator、gocryptfs.conf、cryfs.configがありません。';

  @override
  String get savedContainerSettingsNotFound => 'このコンテナの保存済み設定が見つかりませんでした。';

  @override
  String couldNotUpdateContainerLocation(String error) {
    return 'コンテナの場所を更新できませんでした: $error';
  }

  @override
  String filePickerFailed(String error) {
    return 'ファイル選択に失敗しました: $error';
  }

  @override
  String get passwordOrKeyfilesRequired => 'パスワードまたはキーファイルが必要です';

  @override
  String get incorrectPasswordOrInvalidVault => 'パスワードが違うか、無効な保管庫です';

  @override
  String get incorrectPasswordOrInvalidContainer => 'パスワードが違うか、無効なコンテナです';

  @override
  String get decryptingLabel => '復号中…';

  @override
  String get loadingContainerFromStorage =>
      'コンテナを読み込み中… 大きいコンテナやクラウド上のコンテナは時間がかかります。';

  @override
  String luksKeyslotProgress(int attempted, int total) {
    return 'キースロット $attempted/$total を試しています…';
  }

  @override
  String get luksKeyslotProgressUnknown => 'キースロットを試しています…';

  @override
  String bitlockerCredentialProgress(int attempted, int total) {
    return '認証情報 $attempted/$total を確認しています…';
  }

  @override
  String get bitlockerCredentialProgressUnknown => '認証情報を確認しています…';

  @override
  String veracryptAlgoProgress(String algo, String slotName) {
    return '$algo（$slotName）を試しています…';
  }

  @override
  String get mountContainerTitle => 'コンテナをマウント';

  @override
  String formatContainerLabel(String format) {
    return '$formatコンテナ';
  }

  @override
  String formatVaultLabel(String format) {
    return '$format保管庫';
  }

  @override
  String get encryptedContainerLabel => '暗号化コンテナ';

  @override
  String get tapToSelectVaultFolder => 'タップして保管庫フォルダを選択…';

  @override
  String get tapToSelectContainerFile => 'タップしてコンテナファイルを選択…';

  @override
  String get containerMissingTitle => 'コンテナが見つかりません';

  @override
  String get containerMissingExplanation => 'コンテナが移動または削除されたか、ストレージが切断されています。';

  @override
  String get retryButtonLabel => '再試行';

  @override
  String get locateFileButtonLabel => 'ファイルを探す';

  @override
  String get usePasswordButtonLabel => 'パスワードを使用';

  @override
  String get authenticateButtonLabel => '認証';

  @override
  String get usePasswordInsteadButtonLabel => '代わりにパスワードを使用';

  @override
  String get usingSavedPasswordTooltip => '保存済みのパスワードを使用中';

  @override
  String get luksKeyfileReplacesPasswordNote =>
      'LUKSコンテナでは、キーファイルがパスワードの代わりになります。';

  @override
  String get readOnlyModeContainerSubtitle => 'このコンテナへの変更を許可せずにマウントします';

  @override
  String get rememberContainerLabel => 'コンテナを記憶';

  @override
  String get rememberContainerSubtitle => 'すばやくアクセスできるようダッシュボードにピン留めします';

  @override
  String get cancelUnlockButtonLabel => 'ロック解除をキャンセル';

  @override
  String get biometricSubjectContainer => 'コンテナ';

  @override
  String get biometricSubjectUsbDrive => 'USBドライブ';

  @override
  String get usbNoSavedCredentialsMessage => '保存済みのパスワードが見つかりません。手動で入力してください。';

  @override
  String get decryptingDriveLabel => 'ドライブを復号中…';

  @override
  String reconnectUsbDriveTitle(String label) {
    return '「$label」を再接続';
  }

  @override
  String get unlockUsbDriveTitle => 'USBドライブのロックを解除';

  @override
  String get noUsbStorageDetectedTitle => 'USBストレージが検出されません';

  @override
  String authenticateToUnlockPrompt(String subject) {
    return '$subjectのロックを解除するために認証してください';
  }

  @override
  String get noPatternConfiguredMessage => 'パターンが設定されていません。パスワードを手動で入力してください。';

  @override
  String patternLockedForSeconds(int seconds) {
    return '失敗回数が多すぎます。$seconds秒間ロックされます。';
  }

  @override
  String get initSecureCredsBiometricMessage =>
      '安全な認証情報を設定しています。生体認証でのアクセスを許可するため、一度手動でロックを解除してください。';

  @override
  String get initSecureCredsPatternMessage =>
      '安全な認証情報を設定しています。パターンでのアクセスを許可するため、一度手動でロックを解除してください。';

  @override
  String get mountExistingContainerTitle => '既存のコンテナをマウント';

  @override
  String get mountUsbDriveTitle => 'USBドライブをマウント';

  @override
  String get mountUsbDriveSubtitle => 'OTGフラッシュドライブ上のコンテナのロックを解除します';

  @override
  String get formatUsbDriveTitle => 'USBドライブをフォーマット';

  @override
  String get formatUsbDriveSubtitle => 'ドライブを消去し、新しい暗号化コンテナを作成します';

  @override
  String get createNewContainerTitle => '新しいコンテナを作成';

  @override
  String get lockBeforeRemovingWarning => '削除する前にコンテナをロックしてください。';

  @override
  String get settingsTooltip => '設定';

  @override
  String get addVaultFabLabel => '保管庫を追加';

  @override
  String removedLabelUndo(String label) {
    return '「$label」を削除しました';
  }

  @override
  String get undo => '元に戻す';

  @override
  String get pdfViewerNoSourceProvided => 'PDFのソースが指定されていません。';

  @override
  String get pdfViewerFileEmpty => 'PDFファイルが空か読み取れません。';

  @override
  String get pdfViewerNoDocumentLoaded => 'PDF文書が読み込まれていません。';

  @override
  String get add => '追加';

  @override
  String get reset => 'リセット';

  @override
  String couldNotExpose(String name) {
    return '「$name」を公開できませんでした。';
  }

  @override
  String nowAvailableToOtherApps(String name) {
    return '「$name」が他のアプリで利用可能になりました。';
  }

  @override
  String couldNotUnmount(String name) {
    return '「$name」をアンマウントできませんでした。';
  }

  @override
  String pinnedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のアイテムをピン留めしました',
    );
    return '$_temp0';
  }

  @override
  String unpinnedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のアイテムのピン留めを解除しました',
    );
    return '$_temp0';
  }

  @override
  String get readOnlyThumbnailWarning =>
      '読み取り専用でマウント中 — サムネイルは表示されますが、このセッションではコンテナに保存されません。';

  @override
  String failedLoadingFolder(String type) {
    return 'フォルダの読み込みに失敗しました: $type';
  }

  @override
  String failedToReadArchive(String type) {
    return 'アーカイブの読み込みに失敗しました: $type';
  }

  @override
  String get archivePasswordPromptTitle => 'パスワード保護';

  @override
  String get archivePasswordPromptMessage =>
      'パスワードで保護されたアーカイブです。表示するにはパスワードを入力してください。';

  @override
  String get failedToReadFileFromArchive => 'アーカイブからファイルを読み込めませんでした';

  @override
  String failedToExtractFile(String type) {
    return 'ファイルの展開に失敗しました: $type';
  }

  @override
  String get failedToReadSecureItem => 'セキュアアイテムの読み込みに失敗しました';

  @override
  String get openFileDialogTitle => 'ファイルを開く';

  @override
  String chooseHowToOpen(String name) {
    return '「$name」の開き方を選択してください:';
  }

  @override
  String get openAsEllipsis => '開き方を指定…';

  @override
  String get chooseFileTypeToOpenAs => '開くファイルタイプを選択';

  @override
  String alwaysRememberChoiceExt(String ext) {
    return '.$extファイルの選択を常に記憶する';
  }

  @override
  String get alwaysRememberChoiceNoExt => '拡張子のないファイルの選択を常に記憶する';

  @override
  String get openAsDialogTitle => '開き方を指定';

  @override
  String get mimeTypeText => 'テキスト';

  @override
  String get mimeTypeImage => '画像';

  @override
  String get mimeTypeVideo => '動画';

  @override
  String get mimeTypeAudio => '音声';

  @override
  String get mimeTypeArchive => 'アーカイブ';

  @override
  String get mimeTypeOther => 'その他';

  @override
  String get scanningSubfoldersForMedia => 'サブフォルダ内のメディアをスキャン中…';

  @override
  String get noMediaFilesFoundRecursive => 'このフォルダまたはサブフォルダにメディアファイルが見つかりません';

  @override
  String failedToScanSubfolders(String error) {
    return 'サブフォルダのスキャンに失敗しました: $error';
  }

  @override
  String scanningSubfoldersForMediaProgress(int count) {
    return 'サブフォルダ内のメディアをスキャン中…$count 件確認済み';
  }

  @override
  String get mediaScanCancelled => 'メディアのスキャンをキャンセルしました';

  @override
  String get mediaScanLimitReached =>
      '多数のフォルダーを確認したためスキャンを停止しました。メディアは見つかりませんでした。';

  @override
  String get noAppFoundForFileType => 'このファイルタイプに対応するアプリが見つかりません';

  @override
  String couldNotOpenFile(String name) {
    return '「$name」を開けませんでした';
  }

  @override
  String get couldNotShareFiles => '選択したファイルを共有できませんでした';

  @override
  String get readOnlyCantMove => '読み取り専用コンテナのため、項目を移動できません。';

  @override
  String get readOnlyCantPaste => '読み取り専用コンテナのため、項目を貼り付けできません。';

  @override
  String get clipboardSourceInvalid => 'クリップボードのソースが無効です';

  @override
  String get crossContainerPasteNotConfigured => 'コンテナ間の貼り付けは設定されていません。';

  @override
  String get crossContainerPasteRequiresBothMounted =>
      'コンテナ間で貼り付けるには、両方をマウントしたままにしてください。';

  @override
  String get readOnlyCantDelete => '読み取り専用コンテナのため、項目を削除できません。';

  @override
  String exportedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count個のファイルをエクスポートしました',
    );
    return '$_temp0';
  }

  @override
  String get exportCancelledOrFailed => 'エクスポートがキャンセルされたか失敗しました';

  @override
  String get deleteOriginalTitle => '元のファイルを削除しますか？';

  @override
  String get deleteOriginalFolderMessage => 'インポート完了。元のフォルダーをデバイスから削除しますか？';

  @override
  String get deleteOriginalFilesMessage => 'インポート完了。元のファイルをデバイスから削除しますか？';

  @override
  String get keepOriginal => '元のファイルを保持';

  @override
  String get deleteOriginalButton => '元のファイルを削除';

  @override
  String deletedOriginalCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '元のアイテムを$count件削除しました',
    );
    return '$_temp0';
  }

  @override
  String get couldNotDeleteOriginals => '元のファイルを安全に削除できませんでした';

  @override
  String get videoCapturedEncrypted => '動画を保存しました';

  @override
  String get photoCapturedEncrypted => '写真を保存しました';

  @override
  String cameraCaptureFailed(String type) {
    return 'カメラでの撮影に失敗しました: $type';
  }

  @override
  String extractAllFilesToFolder(String folder) {
    return 'すべてのファイルをフォルダ「$folder」に展開しますか？';
  }

  @override
  String get extract => '展開';

  @override
  String extractedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count個のファイルを展開しました',
    );
    return '$_temp0';
  }

  @override
  String failedToExtractGeneric(String type) {
    return '展開に失敗しました: $type';
  }

  @override
  String get archiveSelectionAction => '圧縮';

  @override
  String get createArchiveTitle => 'アーカイブを作成';

  @override
  String failedToArchiveGeneric(String type) {
    return '圧縮に失敗しました: $type';
  }

  @override
  String get createArchiveEncryptFilenames => 'ファイル名を暗号化';

  @override
  String get closeSearchTooltip => '検索を閉じる';

  @override
  String get searchInThisFolderTooltip => 'このフォルダ内を検索';

  @override
  String get playMediaHereTooltip => 'ここでメディアを再生';

  @override
  String get rootFolderLabel => 'ルート';

  @override
  String folderPickerFailed(String error) {
    return 'フォルダ選択に失敗しました: $error';
  }

  @override
  String get addAVaultTitle => '保管庫を追加';

  @override
  String get selectEmptyDestinationFolderFirst => '先に空の保存先フォルダを選択してください';

  @override
  String get passwordRequired => 'パスワードが必要です';

  @override
  String get vaultCreatedSuccessfully => '保管庫が正常に作成されました。';

  @override
  String get vaultCreationFailedEmptyFolder =>
      '保管庫の作成に失敗しました — フォルダーは空である必要があります。';

  @override
  String get unknownErrorOccurred => '不明なエラーが発生しました';

  @override
  String get containerNameRequired => 'コンテナ名が必要です';

  @override
  String get enterValidSizeGreaterThanZero => '0より大きい有効なサイズを入力してください';

  @override
  String get passwordOrKeyfileRequired => 'パスワードまたは少なくとも1つのキーファイルが必要です';

  @override
  String get standardVolumePasswordsDoNotMatch => '標準ボリュームのパスワードが一致しません';

  @override
  String get hiddenVolumePasswordsDoNotMatch => '隠しボリュームのパスワードが一致しません';

  @override
  String get containerFileCreatedSuccessfully => 'コンテナファイルが正常に作成されました。';

  @override
  String get containerCreationCancelledOrFailed => 'コンテナの作成がキャンセルされたか失敗しました。';

  @override
  String insufficientSpaceForContainer(String needed, String available) {
    return '空き容量が不足しています。必要: $needed、利用可能: $available。';
  }

  @override
  String get vaultKindContainerFile => 'コンテナファイル';

  @override
  String get vaultKindFolderVault => 'フォルダ保管庫';

  @override
  String get formatFileSystemLabel => 'ファイルシステムをフォーマット';

  @override
  String get containerFormatLabel => 'コンテナ形式';

  @override
  String get fileNameLabel => 'ファイル名';

  @override
  String get containerSizeLabel => 'コンテナサイズ';

  @override
  String get unitLabel => '単位';

  @override
  String get passwordFieldLabel => 'パスワード';

  @override
  String get confirmPasswordFieldLabelTitleCase => 'パスワードの確認';

  @override
  String get hiddenVolumeHeader => '隠しボリューム';

  @override
  String get createHiddenVolumeToggleTitle => '隠しボリュームを作成';

  @override
  String get createInvisibleSecondaryVolume => '目に見えない第2のボリュームを作成します';

  @override
  String get setOuterPasswordFirstToEnable =>
      '有効にするには、先に外側のパスワードまたはキーファイルを設定してください';

  @override
  String get hiddenPasswordLabel => '隠しパスワード';

  @override
  String get confirmHiddenPasswordLabel => '隠しパスワードの確認';

  @override
  String get hiddenSizeLabel => '隠しサイズ';

  @override
  String get unitMbMegabytes => 'MB（メガバイト）';

  @override
  String get unitGbGigabytes => 'GB（ギガバイト）';

  @override
  String get hiddenFileSystemLabel => '隠しファイルシステム';

  @override
  String get vaultFormatLabel => '保管庫形式';

  @override
  String get gocryptfsCipherLabel => 'コンテンツ暗号方式';

  @override
  String get gocryptfsNamesRandomIvOption => 'フォルダーごとにランダム（デフォルト）';

  @override
  String get gocryptfsNamesDeterministicOption => '決定論的（同期フォルダー用）';

  @override
  String get cryfsCipherLabel => 'コンテンツ暗号方式';

  @override
  String get cryfsBlockSizeLabel => 'ブロックサイズ';

  @override
  String get destinationFolderLabel => '保存先フォルダ';

  @override
  String get selectEmptyFolderLabel => '空のフォルダを選択してください';

  @override
  String get tapToChooseVaultLocation => 'タップして保管庫の作成場所を選択…';

  @override
  String get folderVaultLimitationsNote =>
      'フォルダ保管庫は、キーファイル、PIM、隠しボリューム、VeraCrypt/LUKSの暗号方式に対応していません。';

  @override
  String get createVaultButton => '保管庫を作成';

  @override
  String get createContainerButton => 'コンテナを作成';

  @override
  String get vaultCreationInProgressWait => '保管庫を作成しています。お待ちください。';

  @override
  String get containerCreationInProgressWait => 'コンテナを作成しています。お待ちください。';

  @override
  String get createEncryptedVaultTitle => '暗号化保管庫を作成';

  @override
  String get createEncryptedContainerTitle => '暗号化コンテナを作成';

  @override
  String get unitMbShort => 'MB';

  @override
  String get unitGbShort => 'GB';

  @override
  String get couldNotReadDriveCapacity =>
      'ドライブの容量を読み取れませんでした — サイズを手動で入力してください。';

  @override
  String get selectUsbDriveFirst => '先にUSBドライブを選択してください';

  @override
  String eraseDeviceTitle(String name) {
    return '「$name」を消去しますか？';
  }

  @override
  String get eraseDeviceMessage =>
      'このUSBドライブのすべてのデータを完全に消去し、新しい暗号化コンテナに置き換えます。元に戻せません。';

  @override
  String get eraseAndCreateButton => '消去して作成';

  @override
  String get usbPermissionRequiredToContinue => '続行するにはUSBの権限が必要です';

  @override
  String get usbContainerCreatedSnack =>
      'USBコンテナを作成しました。ロック解除するには「USBドライブをマウント」を使用してください。';

  @override
  String get usbContainerCreationFailed => 'USBコンテナの作成に失敗しました。';

  @override
  String get formattingErasesEverythingWarning =>
      'フォーマットするとドライブ上のすべてのデータが消去されます。';

  @override
  String get selectUsbDriveLabel => 'USBドライブを選択';

  @override
  String get noUsbStorageDetected => 'USBストレージが検出されません';

  @override
  String get connectOtgDriveToFormat => 'フォーマットするにはOTGドライブを接続してください';

  @override
  String get refreshListButton => 'リストを更新';

  @override
  String get readyToFormat => 'フォーマットの準備完了';

  @override
  String get permissionRequired => '権限が必要です';

  @override
  String get readingDriveCapacity => 'ドライブ容量を読み取っています…';

  @override
  String get mustNotExceedDriveCapacity => 'ドライブの実際の容量を超えないようにしてください。';

  @override
  String get quickFormatTitle => 'クイックフォーマット';

  @override
  String get quickFormatDescription => 'ゼロ埋めを省略します。高速ですが、古いデータは安全に消去されません。';

  @override
  String get eraseAndCreateContainerButton => '消去してコンテナを作成';

  @override
  String get usbContainerCreationInProgressWait => 'コンテナを作成しています。お待ちください。';

  @override
  String get formatUsbDriveScreenTitle => 'USBドライブをフォーマット';

  @override
  String get playlistTransitionAnimationLabel => 'プレイリストの切り替えアニメーション';

  @override
  String get playlistTransitionSlideLabel => 'スライド（デフォルト）';

  @override
  String get playlistTransitionFadeLabel => 'フェード';

  @override
  String get playlistTransitionZoomLabel => 'ズーム＆スケール';

  @override
  String get playlistTransitionDepthLabel => '奥行きスタック';

  @override
  String get playlistTransitionCubeLabel => '3Dキューブ';

  @override
  String get playlistTransitionFlipLabel => '3Dフリップ';

  @override
  String get useBackupHeaderToggleTitle => 'バックアップヘッダーを使用';

  @override
  String get useBackupHeaderToggleSubtitle =>
      'メインヘッダーが破損している場合に、ボリューム末尾のバックアップヘッダーを使用します。';

  @override
  String get keepCurrentOption => '現在の設定を維持';

  @override
  String get toolExpandVolumeSubtitle =>
      '標準ボリュームを拡大します（デスクトップ版のVolume Expanderと同様）';

  @override
  String get luksToolsExpandNote =>
      '先にコンテナをバックアップしてください。LUKS1とLUKS2に対応しています。NTFSとext2/3/4はその場で拡張できますが、FATとexFATはできません。追加領域は暗号化されたゼロで埋められます。キーファイルを使う場合はパスワードの代わりになります。';

  @override
  String get bitlockerToolsExpandNote =>
      '先にコンテナをバックアップしてください。追加領域をカバーするためBitLockerのメタデータを書き換えます。まずコピーで試してください。完全に暗号化されたBitLockerボリューム（Windows 7以降）に対応し、生のファイル、または固定/動的のVHD/VHDX内で使えます。ディスクイメージでは新しい合計サイズを入力します。仮想ディスクと最後のパーティション（MBRまたはGPT）も拡大されるため、BitLockerパーティションが最後である必要があります。BitLocker To Goと使用領域のみの暗号化には対応していません。NTFSはその場で拡張できますが、FATとexFATはできません。追加領域は暗号化されたゼロで埋められます。パスワードまたは48桁の回復キーでロックを解除します。';

  @override
  String get bitlockerToolsPasswordLabel => 'パスワードまたは回復キー';

  @override
  String get toolHiddenInExistingTitle => '隠しボリュームを追加';

  @override
  String get toolHiddenInExistingSubtitle => '既存の標準ボリューム内に隠しボリュームを作成します';

  @override
  String get vcToolsNoContainer => 'コンテナが選択されていません';

  @override
  String get vcToolsPasswordLabel => 'ボリュームのパスワード';

  @override
  String get vcToolsPimLabel => 'PIM（省略可能）';

  @override
  String get vcToolsInitFreeSpace => '新しい領域を初期化';

  @override
  String get vcToolsInitFreeSpaceHint =>
      '追加領域を暗号化データで埋め、他の領域と区別できないようにします。高速に拡張するにはオフにします。';

  @override
  String get vcToolsExpandAction => 'ボリュームを拡張';

  @override
  String get vcToolsExpandNote =>
      '先にコンテナを拡大し、その後、可能な場合はファイルシステムを新しい領域まで拡張します（NTFS、ext2/3/4）。FATとexFATはその場で拡張できず、新しい領域は未割り当てのままです。先にバックアップしてください。';

  @override
  String get vcToolsExpandDone => 'ボリュームを拡張しました';

  @override
  String get vcToolsGrowFsToggle => 'ファイルシステムも拡張する';

  @override
  String get vcToolsGrowFsToggleHint =>
      'NTFSとext2/3/4のボリュームで、再フォーマットせずに新しい領域をすぐに使えるようにします。';

  @override
  String get vcToolsGrowFsOnlyAction => 'ファイルシステムのみ拡張';

  @override
  String get vcToolsFsGrown => 'ファイルシステムを拡張しました。追加された領域を使用できます。';

  @override
  String get vcToolsFsAlreadyFills => 'ファイルシステムはすでにボリューム全体を使用しています。';

  @override
  String get vcToolsFsUnsupported =>
      'このファイルシステムはその場で拡張できません（FAT、exFAT）。再フォーマットするまで新しい領域は未割り当てのままです。先にファイルをバックアップしてください。';

  @override
  String get vcToolsFsBusy =>
      'ファイルがまだ開かれています。閉じてボリュームをロックし、「ファイルシステムのみ拡張」を再試行してください。';

  @override
  String get vcToolsFsNeedsCheck =>
      'ファイルシステムの確認が必要です。「確認と修復」を実行してから「ファイルシステムのみ拡張」を使用してください。';

  @override
  String get vcToolsFsFailed =>
      'ファイルシステムを拡張できませんでした。ボリューム自体は拡張済みです。使用前に「確認と修復」を実行してください。';

  @override
  String get vcToolsAnalyzeAction => '空き領域を確認';

  @override
  String get vcToolsMaxHidden => '作成可能な最大の隠しボリューム';

  @override
  String get vcToolsNoRoom => '隠しボリュームの空きがありません。外部ボリュームの末尾が使用されています。';

  @override
  String get vcToolsHiddenSizeLabel => '隠しボリュームのサイズ (MiB)';

  @override
  String get vcToolsHiddenPasswordLabel => '隠しボリュームのパスワード';

  @override
  String get vcToolsHiddenConfirmLabel => '隠しボリュームのパスワードを確認';

  @override
  String get vcToolsHiddenFsLabel => '隠しボリュームのファイルシステム';

  @override
  String get vcToolsQuickFormat => 'クイックフォーマット';

  @override
  String get vcToolsCreateHiddenAction => '隠しボリュームを作成';

  @override
  String get vcToolsHiddenDone => '隠しボリュームを作成しました';

  @override
  String get vcToolsHiddenNote =>
      '隠しボリュームは外部ボリューム末尾の空き領域を使用します。外部ボリュームに書き込むときは、必ず隠しボリューム保護を有効にしてマウントしてください。そうしないと隠しボリュームが上書きされる可能性があります。';

  @override
  String get vcToolsPasswordsDiffer => 'パスワードが一致しません。';

  @override
  String get vcToolsInvalidSize => '有効なサイズを入力してください。';

  @override
  String get vcToolsCredentialsRequired => 'ボリュームのパスワードを入力するか、キーファイルを追加してください。';

  @override
  String get readOnlyModeLabel => '読み取り専用モード';

  @override
  String get alwaysOpenReadOnlyLabel => '常に読み取り専用';

  @override
  String get changePasswordTitle => 'パスワードを変更';

  @override
  String get confirmNewPasswordLabel => '新しいパスワードの確認';

  @override
  String get mediaDiagnosticsTitle => 'メディア診断';

  @override
  String get textEditorReadOnlyIndicatorLabel => '読み取り専用';

  @override
  String get textEditorCaretScrubberLabel => '左右にドラッグしてカーソルを移動';

  @override
  String get textEditorFindTooltip => 'ファイル内を検索';

  @override
  String get textEditorFindHint => '検索';

  @override
  String get textEditorReplaceHint => '置換';

  @override
  String get textEditorToggleReplaceTooltip => '置換の切り替え';

  @override
  String get textEditorPreviousMatchTooltip => '前の一致';

  @override
  String get textEditorNextMatchTooltip => '次の一致';

  @override
  String get textEditorCaseSensitiveTooltip => '大文字と小文字を区別';

  @override
  String get textEditorRegexTooltip => '正規表現を使用';

  @override
  String get textEditorCloseFindTooltip => '検索を閉じる';

  @override
  String get textEditorNoMatches => '結果なし';

  @override
  String get textEditorReplaceAllButton => 'すべて置換';

  @override
  String get textEditorMoreActionsTooltip => 'その他の操作';

  @override
  String get textEditorGoToLineMenuItem => '行へ移動…';

  @override
  String get textEditorGoToStartMenuItem => '先頭へ移動';

  @override
  String get textEditorGoToEndMenuItem => '末尾へ移動';

  @override
  String get textEditorFormatDocumentMenuItem => 'ドキュメントのフォーマット';

  @override
  String get textEditorMinifyJsonMenuItem => 'JSON を最小化';

  @override
  String get textEditorFormatFailedMessage =>
      'このファイルをフォーマットできませんでした。有効な形式か確認してください';

  @override
  String get textEditorGoToLineDialogTitle => '行へ移動';

  @override
  String get textEditorGoToLineFieldLabel => '行番号';

  @override
  String textEditorGoToLineHelperText(int maxLine) {
    return '1–$maxLine';
  }

  @override
  String textEditorGoToLineInvalidNumber(int maxLine) {
    return '1 から $maxLine までの行番号を入力してください';
  }

  @override
  String get goToLineButton => '移動';

  @override
  String selectionBarSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件選択中',
    );
    return '$_temp0';
  }

  @override
  String get selectAll => 'すべて選択';

  @override
  String get deselectAll => '選択を解除';

  @override
  String get layoutModeMasonry => 'マソンリー';

  @override
  String get conflictResolutionTitle => 'ファイルの競合';

  @override
  String get replaceExistingFile => '既存のファイルを置き換える';

  @override
  String get sortContainersModeManual => '手動（ドラッグで並べ替え）';

  @override
  String get sortContainersModeUnlockStatus => 'ロック解除状態（解除済みを先に）';

  @override
  String get sortContainersModeNameAZ => '名前（A→Z）';

  @override
  String get sortContainersModeNameZA => '名前（Z→A）';

  @override
  String get sortContainersModeNewest => '新しい順';

  @override
  String get sortContainersModeOldest => '古い順';

  @override
  String get thumbnailCacheAppCacheLabel => 'アプリキャッシュ';

  @override
  String get thumbnailCacheAppCacheDesc =>
      'アプリのキャッシュに暗号化して保存します。高速で、空き容量が少ないと自動的に削除されます。';

  @override
  String get thumbnailCacheInContainerLabel => 'コンテナ内';

  @override
  String get thumbnailCacheInContainerDesc =>
      '暗号化コンテナ内に保存します。保護されますが、書き込みは遅くなります。';

  @override
  String get thumbnailCacheHiddenFolderLabel => '非表示フォルダ';

  @override
  String get thumbnailCacheHiddenFolderDesc =>
      'ルートの非表示フォルダ .thumbcache に保存します。自動では削除されません。';

  @override
  String get thumbnailCacheDisabledLabel => '無効';

  @override
  String get thumbnailCacheDisabledDesc => 'ディスクキャッシュなし。サムネイルは読み込みのたびに再生成されます。';

  @override
  String get unlockContainerTitle => 'コンテナのロックを解除';

  @override
  String get standardVolumeSlotName => '標準ボリューム';

  @override
  String get passwordLabel => 'パスワード';

  @override
  String get unlockVaultButtonLabel => '保管庫のロックを解除';

  @override
  String get cryfsStorageAccessWarning =>
      'CryFSは数千個の小さなブロックファイルを使用します。直接ストレージアクセスがないと大幅に遅くなります。';

  @override
  String get folderVaultStorageAccessWarning =>
      '直接ストレージアクセスがオフです。フォルダ保管庫が遅くなる場合があります。';

  @override
  String get unlockDriveButton => 'ドライブのロックを解除';

  @override
  String get selectAllAction => 'すべて選択';

  @override
  String get clearSelectionAction => '選択を解除';

  @override
  String get clearSelectionTooltip => '選択を解除';

  @override
  String get selectionOptionsTooltip => '選択オプション';

  @override
  String get readOnlyContainerTooltip => '読み取り専用コンテナ';

  @override
  String get moveAction => '移動';

  @override
  String get renameAction => '名前を変更';

  @override
  String get exportToDeviceAction => 'デバイスにエクスポート';

  @override
  String get openWithAppAction => 'アプリで開く';

  @override
  String get shareAction => '共有';

  @override
  String get pinAction => 'ピン留め';

  @override
  String get pinSelectedAction => '選択項目をピン留め';

  @override
  String get unpinAction => 'ピン留めを解除';

  @override
  String get unpinSelectedAction => '選択項目のピン留めを解除';

  @override
  String get documentProviderSettingsMenu => 'ドキュメントプロバイダの設定';

  @override
  String get exposeAsDocumentProviderMenu => 'ドキュメントプロバイダとして公開';

  @override
  String get searchInThisFolderHint => 'このフォルダ内を検索…';

  @override
  String get clearTooltip => 'クリア';

  @override
  String get backToDashboardTooltip => 'ダッシュボードに戻る';

  @override
  String get cancelPasteButton => '貼り付けをキャンセル';

  @override
  String get cancelImportButton => 'インポートをキャンセル';

  @override
  String get continueButton => '続行';

  @override
  String get skipButton => 'スキップ';

  @override
  String get keepBothButton => '両方を保持';

  @override
  String get clearAllButton => 'すべて消去';

  @override
  String get autoMountWhenUnlocksTitle => 'コンテナのロック解除時に自動マウント';

  @override
  String get autoMountWhenUnlocksSubtitle => '次回もこのフォルダを自動的に公開する';

  @override
  String get unmountButton => 'アンマウント';

  @override
  String get filtersMenuItem => 'フィルター';

  @override
  String get sortOptionsTooltip => '並べ替えオプション';

  @override
  String get layoutOptionsTooltip => 'レイアウトオプション';

  @override
  String get lockContainerTooltip => 'コンテナをロック';

  @override
  String get renameTooltip => '名前を変更';

  @override
  String get cancelUpdatingPasswordTooltip => 'パスワードの更新をキャンセル';

  @override
  String get unlockSettingsButton => 'ロック解除設定';

  @override
  String get updateSavedCredentialsButton => '保存済みの認証情報を更新';

  @override
  String get verifyCredentialsTitle => '認証情報を確認';

  @override
  String get verifyButton => '確認';

  @override
  String get displayNameTitle => '表示名';

  @override
  String get containerNameHint => 'コンテナ名';

  @override
  String get deleteFileDialogTitle => 'ファイルを削除しますか？';

  @override
  String get deleteFilePermanentWarning => 'この操作は完全であり、元に戻せません。';

  @override
  String get unsavedChangesTitle => '未保存の変更';

  @override
  String get unsavedChangesMessage => '未保存の変更があります。閉じる前に保存しますか？';

  @override
  String get discardButton => '破棄';

  @override
  String get decryptingFileContent => 'ファイルの内容を復号しています...';

  @override
  String get cannotOpenFile => 'ファイルを開けません';

  @override
  String get changesSavedSuccessfully => '変更を正常に保存しました';

  @override
  String saveFailedWithError(String error) {
    return '保存に失敗しました: $error';
  }

  @override
  String linesCount(int count) {
    return '行数: $count';
  }

  @override
  String charsCount(int count) {
    return '文字数: $count';
  }

  @override
  String get textEditorDecryptFailedMessage => '保管庫からファイルを復号できませんでした。';

  @override
  String get textEditorInvalidTextFileMessage => 'このファイルは有効なテキストファイルではないようです。';

  @override
  String get textEditorWriteBackFailedMessage => '保管庫へのファイルの書き戻しに失敗しました。';

  @override
  String get markdownViewerPreviewTooltip => 'プレビュー';

  @override
  String get markdownEmptyPreviewMessage => 'プレビューする内容がまだありません。';

  @override
  String get backTooltip => '戻る';

  @override
  String get forwardTooltip => '進む';

  @override
  String get reloadTooltip => '再読み込み';

  @override
  String get optionsTooltip => 'オプション';

  @override
  String get htmlViewerErrorTitle => 'このページを表示できません';

  @override
  String get htmlViewerLoadFailedMessage => 'ファイルの読み込みに失敗しました';

  @override
  String get enableJavaScriptDialogTitle => 'JavaScriptを有効にしますか？';

  @override
  String get enableJavaScriptDialogMessage =>
      'ページが独自のローカルスクリプトを実行できるようになります。ネットワークアクセスは引き続きありません。';

  @override
  String get disableJavaScriptMenu => 'JavaScriptを無効にする';

  @override
  String get enableJavaScriptMenu => 'JavaScriptを有効にする';

  @override
  String get enterFullscreenMenu => '全画面表示にする';

  @override
  String get thisFolderMenu => 'このフォルダ';

  @override
  String get allInclSubfoldersMenu => 'すべて（サブフォルダを含む）';

  @override
  String get disableShuffleMenu => 'シャッフルを無効にする';

  @override
  String get shufflePlaylistMenu => 'プレイリストをシャッフル';

  @override
  String get playlistOptionsTooltip => 'プレイリストオプション';

  @override
  String get screenOrientationMenu => '画面の向き';

  @override
  String get playlistTransitionMenu => 'プレイリストの切り替え';

  @override
  String get renameFileMenu => 'ファイル名を変更';

  @override
  String get deleteFileMenu => 'ファイルを削除';

  @override
  String get thumbnailCarouselTooltip => 'サムネイルカルーセル';

  @override
  String get advancedSettingsTooltip => '詳細設定';

  @override
  String get previousTooltip => '前へ';

  @override
  String get nextTooltip => '次へ';

  @override
  String get diagnosticsCopiedToClipboard => '診断情報をクリップボードにコピーしました';

  @override
  String get diagnosticsErrorLabel => 'エラー';

  @override
  String get diagnosticsStateBuffering => 'バッファリング中';

  @override
  String get diagnosticsStatePlaying => '再生中';

  @override
  String get diagnosticsStatePaused => '一時停止中';

  @override
  String get rotate90Label => '90°回転';

  @override
  String get imageFitModeLabel => '画像の表示方法';

  @override
  String get slideshowDelayLabel => 'スライドショーの間隔';

  @override
  String get playbackSpeedLabel => '再生速度';

  @override
  String get subtitlesLabel => '字幕';

  @override
  String get playbackSettingsTitle => '再生設定';

  @override
  String get imageFitContain => '全体表示';

  @override
  String get imageFitWidth => '幅に合わせる';

  @override
  String get imageFitHeight => '高さに合わせる';

  @override
  String nSecondsDelay(int n) {
    return '$n秒';
  }

  @override
  String playbackSpeedNormal(String speed) {
    return '$speed倍（標準）';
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
  String get sourceCodeTooltip => 'ソースコード';

  @override
  String get donateTooltip => '寄付';

  @override
  String get shareAppTooltip => 'アプリを共有';

  @override
  String get resetToDefaultsTooltip => 'デフォルトに戻す';

  @override
  String get staticLabel => '静止';

  @override
  String get unmuteTooltip => 'ミュート解除';

  @override
  String get muteTooltip => 'ミュート';

  @override
  String get clearThumbnailCacheDialogTitle => 'サムネイルキャッシュを消去しますか？';

  @override
  String get clearThumbnailCacheDialogMessage =>
      'この保管庫のキャッシュ済みサムネイルを削除します。メディアを閲覧すると再生成されます。';

  @override
  String get clearCacheButton => 'キャッシュを消去';

  @override
  String get appCacheClearedUnlockMessage =>
      'アプリキャッシュを消去しました。内部キャッシュを消去するにはコンテナのロックを解除してください。';

  @override
  String get allThumbnailCachesClearedMessage => 'すべてのサムネイルキャッシュを正常に消去しました。';

  @override
  String get appCacheClearedContainerFailedMessage =>
      'アプリキャッシュは消去されましたが、コンテナ内部のキャッシュ消去に失敗しました。';

  @override
  String get failedToClearThumbnailCachesMessage => 'サムネイルキャッシュの消去に失敗しました。';

  @override
  String get authenticateToModifySettingsPrompt => '設定を変更するために認証してください';

  @override
  String get usbVaultSettingsTitle => 'USB保管庫の設定';

  @override
  String get vaultSettingsTitle => '保管庫の設定';

  @override
  String get generalSectionHeader => '一般';

  @override
  String get securityCredentialsSectionHeader => 'セキュリティと認証情報';

  @override
  String get securityOptionsLockedTitle => 'セキュリティオプションはロックされています';

  @override
  String get authenticateOriginalCredentialsMessage =>
      'セキュリティ設定を変更するには、元の認証情報で認証してください。';

  @override
  String get unlockCredentialsLabel => 'ロック解除の認証情報';

  @override
  String get unavailableSuffixLabel => '（利用不可）';

  @override
  String get patternSetupRequiredBeforeSaving => '保存する前にパターンを設定してください。';

  @override
  String get changePatternButton => 'パターンを変更';

  @override
  String get setPatternButton => 'パターンを設定';

  @override
  String get cacheDerivedKeyLabel => '導出鍵をキャッシュ';

  @override
  String get cryfsSkipScryptKdfSubtitle =>
      '次回からCryFSのscrypt KDFをスキップします（鍵はAndroid Keystoreに保持）';

  @override
  String get reuseKeyMaterialKeystoreSubtitle => 'Android Keystore内の鍵情報を再利用します';

  @override
  String nDays(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count日',
    );
    return '$_temp0';
  }

  @override
  String get cacheDerivedKeyLifetimeTitle => 'キャッシュした鍵の保持期間';

  @override
  String get cacheDerivedKeyLifetimeNever => 'オフにするまで';

  @override
  String cacheDerivedKeyLifetimeExpiresOn(String date) {
    return '$dateに自動的に削除されます';
  }

  @override
  String get pinAlgorithmSkipAutoDetectSubtitle =>
      'ロック解除時の自動検出をスキップするようアルゴリズムを固定します。';

  @override
  String get changeContainerPasswordTitle => 'コンテナのパスワードを変更';

  @override
  String get bitlockerCredentialsChangeNotSupportedMessage =>
      'BitLockerの認証情報はここでは変更できません。Windowsの「BitLockerの管理」を使用してください。';

  @override
  String get systemIntegrationSectionHeader => 'システムと連携';

  @override
  String get autoLockDurationLabel => '自動ロックまでの時間';

  @override
  String get neverAutoLockOptionSubtitle => 'アプリがロックされたり画面がオフになったりしても開いたままにします';

  @override
  String get defaultAutoLockOptionSubtitle => 'アプリの自動ロックおよび画面ロック設定に従います';

  @override
  String get exposeContentToFilePickerSubtitle =>
      'ロック解除中はシステムのファイルピッカーにコンテンツを公開する';

  @override
  String get thumbnailStorageSectionHeader => 'サムネイルの保存';

  @override
  String get cacheModeLabel => 'キャッシュモード';

  @override
  String get useGlobalDefaultSubtitle => 'グローバルデフォルトを使用';

  @override
  String get thumbnailQualityLabel => 'サムネイルの画質';

  @override
  String get clearThumbnailCacheTitle => 'サムネイルキャッシュを消去';

  @override
  String get vaultInformationSectionHeader => '保管庫情報';

  @override
  String get vaultInformationTileTitle => '保管庫の詳細を表示';

  @override
  String get vaultInfoLocationLabel => '場所';

  @override
  String get vaultInfoRequiresUnlockTitle => 'ロック解除が必要です';

  @override
  String get vaultInfoRequiresUnlockMessage =>
      '技術的詳細を表示するには、この保管庫のロックを解除してください。';

  @override
  String get vaultInfoLoadFailedTitle => '保管庫情報を読み込めませんでした';

  @override
  String get vaultInfoLoadFailedMessage => 'この保管庫の詳細を読み取る際に問題が発生しました。';

  @override
  String get vaultInfoVolumeSizeLabel => 'ボリュームサイズ';

  @override
  String get vaultInfoFileSystemLabel => 'ファイルシステム';

  @override
  String get vaultInfoReadOnlyLabel => '読み取り専用';

  @override
  String get vaultInfoLuksVersionLabel => 'LUKSバージョン';

  @override
  String get vaultInfoSectorSizeLabel => 'セクタサイズ';

  @override
  String get vaultInfoVaultFormatLabel => '保管庫の形式';

  @override
  String get vaultInfoCipherComboLabel => '暗号方式の組み合わせ';

  @override
  String get vaultInfoShorteningThresholdLabel => 'ファイル名短縮のしきい値';

  @override
  String get vaultInfoFormatVersionLabel => '形式のバージョン';

  @override
  String get vaultInfoContentCipherLabel => 'コンテンツ暗号方式';

  @override
  String get vaultInfoFilenameEncryptionLabel => 'ファイル名';

  @override
  String get vaultInfoPlaintextNamesValue => '平文';

  @override
  String get vaultInfoEncryptedNamesValue => '暗号化済み';

  @override
  String get vaultInfoBlockCipherLabel => 'ブロック暗号方式';

  @override
  String get vaultInfoCreatedWithVersionLabel => '作成時のバージョン';

  @override
  String get vaultInfoLastOpenedWithVersionLabel => '最終使用バージョン';

  @override
  String get vaultInfoYesValue => 'はい';

  @override
  String get vaultInfoNoValue => 'いいえ';

  @override
  String get vaultInfoBitlockerNote =>
      'BitLockerのヘッダーメタデータは解析しないため、暗号方式やバージョンの詳細は表示できません。';

  @override
  String get patternSetupRequiredAboveBeforeSaving => '保存する前に上でパターンを設定してください。';

  @override
  String get passwordOrCacheDerivedKeyRequiredMessage =>
      'このロック解除方法には、パスワード、またはキーファイルと「導出鍵をキャッシュ」が必要です。';

  @override
  String get saveConfigurationButton => '設定を保存';

  @override
  String get incorrectPatternError => 'パターンが正しくありません';

  @override
  String get verifyPatternTitle => 'パターンを確認';

  @override
  String get verificationFailedError => '確認に失敗しました';

  @override
  String get incorrectCredentialsError => '認証情報が正しくありません';

  @override
  String get containerPasswordOptionalLabel => 'コンテナのパスワード（キーファイルのみの場合は任意）';

  @override
  String get pimOptionalLabel => 'PIM（任意）';

  @override
  String get usbDriveLockedLabel => 'USBドライブ・ロック中';

  @override
  String get lockedContainerLabel => 'ロックされたコンテナ';

  @override
  String get operationInProgressWaitMessage => '操作が進行中です。ロックする前にお待ちください。';

  @override
  String lockFailedMessage(String errorType) {
    return 'ロックに失敗しました: $errorType';
  }

  @override
  String get newPasswordOrKeyfilesRequired => '新しいパスワードまたはキーファイルが必要です。';

  @override
  String get newPasswordsDoNotMatch => '新しいパスワードが一致しません。';

  @override
  String get passwordChangedSuccessfullyMessage => 'パスワードを正常に変更しました。';

  @override
  String get failedToChangePasswordMessage =>
      'パスワードの変更に失敗しました。以前の認証情報を確認してください。';

  @override
  String get currentCredentialsSectionHeader => '現在の認証情報';

  @override
  String get oldPasswordLabel => '現在のパスワード';

  @override
  String get oldPimOptionalLabel => '現在のPIM（任意）';

  @override
  String get newCredentialsSectionHeader => '新しい認証情報';

  @override
  String get newPimOptionalLabel => '新しいPIM（任意）';

  @override
  String get noContainersYetTitle => 'コンテナがまだありません';

  @override
  String get dashboardEmptyStateMessage =>
      'VeraCryptコンテナをマウントするか、USBドライブを接続するか、新しい保管庫を作成します。';

  @override
  String get sortFieldName => '名前';

  @override
  String get sortFieldSize => 'サイズ';

  @override
  String get sortFieldType => '種類';

  @override
  String get sortFieldDate => '日付';

  @override
  String get layoutModeDetailedList => '詳細リスト';

  @override
  String get layoutModeCompactList => 'コンパクトリスト';

  @override
  String get layoutModeGalleryGrid => 'ギャラリーグリッド';

  @override
  String get galleryModeAction => 'ギャラリー';

  @override
  String get galleryModeTooltip => 'ギャラリーモード';

  @override
  String get optionsAction => 'オプション';

  @override
  String get optionsActionTooltip => 'オプション';

  @override
  String get dateToday => '今日';

  @override
  String get dateYesterday => '昨日';

  @override
  String get dateEarlier => '以前';

  @override
  String get readOnlyCantDeleteTooltip => '読み取り専用 — 削除できません';

  @override
  String get readOnlyCantMoveTooltip => '読み取り専用 — 移動できません';

  @override
  String get readOnlyCantRenameTooltip => '読み取り専用 — 名前を変更できません';

  @override
  String sizeCalculatingWithBytesLabel(String bytes) {
    return '$bytes（計算中…）';
  }

  @override
  String get sizeCalculatingLabel => '計算中…';

  @override
  String get editSecureItemsToRenameMessage => '名前を変更するにはセキュアアイテムを編集してください';

  @override
  String get vaultItemsCannotBeOpenedExternallyMessage =>
      '保管庫のアイテムは外部アプリで開けません';

  @override
  String get itemsCannotBeSharedMessage => 'これらの項目は他のアプリと共有できません';

  @override
  String get mountedReadOnlyTooltip => '読み取り専用でマウント中';

  @override
  String get readOnlyBadgeAbbreviation => 'RO';

  @override
  String freeSpaceLabel(String bytes) {
    return '空き容量 $bytes';
  }

  @override
  String get filteredLabel => 'フィルター中';

  @override
  String statsFolderCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count個のフォルダ',
    );
    return '$_temp0';
  }

  @override
  String statsFileCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count個のファイル',
    );
    return '$_temp0';
  }

  @override
  String get filterAllFilesOption => 'すべてのファイル';

  @override
  String get filterImagesOption => '画像';

  @override
  String get filterVideosOption => '動画';

  @override
  String get filterAudioOption => '音声';

  @override
  String get filterDocumentsOption => 'ドキュメント';

  @override
  String get folderExposedAsStorageExplanation =>
      'このフォルダはストレージの場所として公開されているため、他のアプリからファイルを参照できます。';

  @override
  String conflictItemsAlreadyExistTitle(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のアイテムがすでに存在します',
    );
    return '$_temp0';
  }

  @override
  String get conflictResolutionSubtitle => '項目ごとに操作を選ぶか、1つの操作をすべてに適用します。';

  @override
  String get skipAllChipLabel => 'すべてスキップ';

  @override
  String get overwriteAllChipLabel => 'すべて上書き';

  @override
  String get overwriteItemDropdownLabel => '上書き';

  @override
  String get overwriteFolderDropdownLabel => 'フォルダを上書き';

  @override
  String get fileOpsTransfersInProgressTitle => '転送中';

  @override
  String get fileOpsRecentTransfersTitle => '最近の転送';

  @override
  String get fileOpsNoRecentTransfersMessage => '最近の転送はありません';

  @override
  String get fileOpsNoRecentTransfersSubtitle => 'コピー、移動、削除の実行中にここに表示されます。';

  @override
  String fileOpsShowDetailsLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のアイテム',
    );
    return '$_temp0';
  }

  @override
  String get fileOpsDismissTooltip => '閉じる';

  @override
  String fileOpsItemsFailedLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のアイテムが失敗しました:',
    );
    return '$_temp0';
  }

  @override
  String fileOpsMoreItemsLabel(num count) {
    return '他$count件';
  }

  @override
  String get transferActivityTooltip => '転送';

  @override
  String fileOpsSpeedLabel(String speed) {
    return '$speed/秒';
  }

  @override
  String fileOpsEtaLabel(String time) {
    return '残り約$time';
  }

  @override
  String archiveErrorReadingFile(String error) {
    return 'ファイルの読み込みエラー: $error';
  }

  @override
  String get archivePreviewNotAvailableMessage => 'このファイル形式のプレビューは利用できません。';

  @override
  String get avifFailedToRenderMessage => 'AVIFの表示に失敗しました';

  @override
  String get encryptedImageLoadFailedMessage => '暗号化画像の読み込みに失敗しました';

  @override
  String encryptedImageLoadFailedWithReasonMessage(String error) {
    return '暗号化画像の読み込みに失敗しました: $error';
  }

  @override
  String get imagePreviewTooLargeMessage => 'この画像は大きすぎるためプレビューできません';

  @override
  String get imagePreviewOutOfMemoryMessage =>
      'この画像をプレビューするためのメモリが不足しています。他のアプリを閉じて再試行してください。';

  @override
  String get invalidOrCorruptedImageMessage => '無効または破損した画像形式です。';

  @override
  String mediaViewerPlaylistPositionLabel(num current, num total) {
    return '$total件中$current件目';
  }

  @override
  String mediaViewerPlaylistPositionScanningLabel(num current, num total) {
    return '$total件中$current件目  ·  スキャン中…';
  }

  @override
  String get mediaViewerScanningLabel => 'スキャン中…';

  @override
  String get mediaFileDeletedMessage => 'ファイルを正常に削除しました';

  @override
  String get mediaFileDeleteFailedMessage => 'ファイルの削除に失敗しました';

  @override
  String get mediaFileRenamedMessage => 'ファイル名を正常に変更しました';

  @override
  String get aboutScreenTitle => 'アプリについて';

  @override
  String get couldNotOpenLinkMessage => 'リンクを開けませんでした';

  @override
  String get fileManagerSettingsTitle => 'ファイルマネージャー設定';

  @override
  String get showMediaThumbnailsLabel => 'メディアのサムネイルを表示';

  @override
  String get showMediaThumbnailsDesc => 'リスト表示で画像と動画のサムネイルを表示';

  @override
  String get showFileNamesLabel => 'ファイル名を表示';

  @override
  String get showFileNamesDesc => 'グリッド表示でアイテムの下にテキストラベルを表示します';

  @override
  String get showBreadcrumbBarLabel => 'パンくずバーを表示';

  @override
  String get showBreadcrumbBarDesc => 'ブラウザ上部のパス移動バー';

  @override
  String get showStatsBarLabel => '統計バーを表示';

  @override
  String get showStatsBarDesc => 'ファイル数と空き容量情報のバナー';

  @override
  String get autoStartPlaylistModeLabel => 'プレイリストモードを自動開始';

  @override
  String get autoStartPlaylistModeDesc => 'メディアを開いたときにプレイリストモードで開始';

  @override
  String get showPlaylistCarouselLabel => 'プレイリストカルーセルを表示';

  @override
  String get pauseLabel => '一時停止';

  @override
  String get playLabel => '再生';

  @override
  String get emptyFolderTitle => '空のフォルダ';

  @override
  String get emptyFolderMessage => '「追加」アクションを使ってファイルを作成するか、デバイスからインポートしてください。';

  @override
  String get noResultsTitle => '結果なし';

  @override
  String noResultsForQueryMessage(String query) {
    return 'このフォルダには「$query」に一致するものがありません。';
  }

  @override
  String get playlistScrollModeMenu => 'プレイリストのスクロールモード';

  @override
  String get playlistScrollHorizontalLabel => '横方向';

  @override
  String get playlistScrollVerticalPageLabel => '縦方向（ページ送り）';

  @override
  String get playlistScrollVerticalContinuousLabel => '縦方向（連続スクロール）';

  @override
  String get redoTooltip => 'やり直す';

  @override
  String get autosavingLabel => '自動保存中…';

  @override
  String get savingLabel => '保存中…';

  @override
  String cameraDisconnectedError(String message) {
    return 'カメラが切断されました: $message';
  }

  @override
  String get unknownErrorFallback => '不明なエラー';

  @override
  String get panoramaModeWide => 'パノラマ';

  @override
  String get panoramaStitching => '画像を合成中…';

  @override
  String panoramaShotCount(int count) {
    return '撮影枚数: $count';
  }

  @override
  String get panoramaWaitingForMotionSensor => 'モーションセンサーを待っています…';

  @override
  String get panoramaStartSphereHint => 'シャッターを押してから、各点にカメラを向けてください';

  @override
  String get panoramaStartWideHint => 'シャッターを押してから、滑らかに動かしてください';

  @override
  String get panoramaHoldStillHint => '動かさないでください…';

  @override
  String get panoramaKeepVerticallyAlignedHint => '縦方向を合わせてください';

  @override
  String get panoramaKeepLevelHint => 'スマートフォンを水平に保ってください';

  @override
  String get panoramaAimAtDotOrHoldStillHint => '点に向けてください（撮影時は静止してください）';

  @override
  String get panoramaSlowDownHint => 'ゆっくり動かしてください';

  @override
  String get panoramaAimAtDotHint => '点に向けてください';

  @override
  String panoramaFollowLineHint(String done) {
    return '線に沿って動かし、完了したら「$done」を押してください';
  }

  @override
  String get panoramaNoMotionSensorError => 'この端末にはパノラマ撮影用のモーションセンサーがありません';

  @override
  String get panoramaRearCameraRequiredError => 'パノラマ撮影には背面カメラが必要です';

  @override
  String get panoramaNotEnoughPhotosError => '写真が足りません。もう少し動かしてください。';

  @override
  String get panoramaStitchFailedError => 'パノラマを合成できませんでした';

  @override
  String get cameraPermissionsRequiredMessage => 'カメラとマイクの権限が必要です。';

  @override
  String cameraErrorMessage(String error) {
    return 'カメラエラー: $error';
  }

  @override
  String get cameraPhotoCaptureFailedMessage => '写真の撮影に失敗しました';

  @override
  String get cameraRecordingFailedMessage => '録画に失敗しました';

  @override
  String cameraRecordingFailedWithReasonMessage(String error) {
    return '録画に失敗しました: $error';
  }

  @override
  String get cameraRecordingTooShortMessage => '録画時間が短すぎたため保存できませんでした';

  @override
  String get cameraCouldNotSaveRecordingMessage => '録画を保存できませんでした';

  @override
  String get cameraCouldNotSaveCaptureMessage =>
      '撮影データを保存できませんでした。もう一度保存できるよう、データは残っています。';

  @override
  String get cameraNotEnoughVaultSpaceMessage =>
      '保管庫の空き容量が不足しています。空きを確保して再試行してください。';

  @override
  String cameraCouldNotSaveRecordingWithReasonMessage(String error) {
    return '録画を保存できませんでした: $error';
  }

  @override
  String get aboutApplicationSectionHeader => 'アプリケーション';

  @override
  String get aboutTagline => '無料・オープンソース・オフライン暗号化保管庫';

  @override
  String get aboutVersionTitle => 'バージョン';

  @override
  String aboutVersionSubtitle(String version) {
    return 'v$version';
  }

  @override
  String get aboutWhatsNewTitle => '新機能';

  @override
  String get aboutWhatsNewSubtitle => '最近の変更点とリリースノートを見る';

  @override
  String get aboutPrivacySecurityTitle => 'プライバシーとセキュリティ';

  @override
  String get aboutPrivacySecuritySubtitleDesktop => 'テレメトリなし、復号はメモリ内で行われます';

  @override
  String get aboutPrivacySheetSubtitleDesktop =>
      'テレメトリなし、メモリ内での復号、およびシステムが保持し得る情報';

  @override
  String get aboutPrivacySecuritySubtitle => 'ネットワークアクセスなし、復号はメモリ内で行われます';

  @override
  String get aboutSupportedFormatsSectionHeader => '対応形式';

  @override
  String get aboutVeraCryptLuksTitle => 'VeraCrypt および LUKS1/2';

  @override
  String get aboutVeraCryptLuksSubtitle =>
      '標準・隠しボリューム、カスタムPIM、キーファイル、xts-plain64、Argon2id/i';

  @override
  String get aboutBitLockerTitle => 'BitLocker および BitLocker To Go';

  @override
  String get aboutBitLockerSubtitle => 'ユーザーパスフレーズおよび48桁の数値回復キーに対応';

  @override
  String get aboutDirectoryVaultsTitle => 'フォルダ保管庫';

  @override
  String get aboutDirectoryVaultsSubtitle =>
      'Cryptomator（v7/v8 SIV_GCM および SIV_CTRMAC）、gocryptfs（v2 AES-GCM、XChaCha20、AES-SIV）、CryFS（v0.10+、暗号21種）';

  @override
  String get aboutVhdTitle => '仮想ハードディスク（VHD / VHDX）';

  @override
  String get aboutVhdSubtitle => '固定・可変拡張ディスクイメージ向けのBAT変換';

  @override
  String get aboutNativeCoreEngineSectionHeader => 'ネイティブコアエンジン';

  @override
  String get aboutCompiledLibrariesTitle => 'コンパイル済みC++ライブラリ';

  @override
  String get aboutCompiledLibrariesBody =>
      '• BoringSSL（ARMv8ハードウェア暗号化 & SHA-2）\n• libavif & libgav1（ネイティブAVIF画像デコーダー）\n• libarchive v3.8.9（ZIP、7-Zip、RAR、TARアーカイブエンジン）\n• ChaN FatFs v4.0.4（FAT12/16/32 & exFAT）\n• Tuxera NTFS-3G & 組み込みmkntfs\n• e2fsprogs v1.47.4 libext2fs（ext2/ext3/ext4）\n• Dislocker Virtual I/O（BitLocker FVE / To Go）\n• VeraCrypt 1.26.29（Twofish、Serpent、Camellia、Kuznyechik、Whirlpool、Streebog、BLAKE2s、Argon2id/i）\n• ZXing-C++ v3.1.1 （QRコード読み取り）\n• cJSON v1.7.18（LUKS2 & Cryptomatorのメタデータ）';

  @override
  String get aboutCommunitySectionHeader => 'コミュニティとオープンソース';

  @override
  String get aboutReportIssueTitle => '問題を報告';

  @override
  String get aboutReportIssueSubtitle => 'バグを見つけましたか？GitHubで報告してください';

  @override
  String get reportIssueSheetTitle => '問題を報告';

  @override
  String get reportIssueSheetSubtitle => '最も近い項目を選ぶと、入力済みのGitHubフォームが開きます';

  @override
  String get reportIssueBugTitle => 'バグ報告';

  @override
  String get reportIssueContainerTitle => 'コンテナ／ボールトの問題';

  @override
  String get reportIssueContainerSubtitle => 'アンロック、マウント、または形式固有の問題';

  @override
  String get reportIssueFeatureTitle => '機能リクエスト';

  @override
  String get reportIssueOtherTitle => 'その他';

  @override
  String get reportIssueOtherSubtitle => 'GitHubのすべてのテンプレートを見る';

  @override
  String get aboutContributorsTitle => 'コントリビューター';

  @override
  String get aboutContributorsSubtitle => 'VaultExplorerの開発に協力してくれた人々';

  @override
  String get aboutLicensesTitle => 'オープンソースライセンス';

  @override
  String get aboutLicensesSubtitle => 'このアプリで使用されているサードパーティライブラリ';

  @override
  String get aboutFooterMadeWithLove => 'プライバシーのために❤を込めて。';

  @override
  String aboutShareText(String url) {
    return 'VaultExplorer — Androidとデスクトップ向けの無料・オープンソース・オフライン保管庫。\n\nパスワード、メモ、ファイルを暗号化コンテナ（VeraCrypt、LUKS、BitLocker、Cryptomator、gocryptfs、CryFS）内に保存できます。\n\n$url';
  }

  @override
  String get aboutShareLinkCopiedMessage => '共有可能なリンクをクリップボードにコピーしました';

  @override
  String get aboutPrivacySheetTitle => 'プライバシーとデータセキュリティ';

  @override
  String get aboutPrivacySheetSubtitle => '100%オフライン、ローカルメモリでのセキュリティ設計';

  @override
  String get privacyPointNoNetworkTitle => 'ネットワークアクセス不要';

  @override
  String get privacyPointNoNetworkBody =>
      'VaultExplorerはandroid.permission.INTERNET権限を要求しないため、ネットワークを一切使用できません。';

  @override
  String get privacyPointNoNetworkBodyDesktop =>
      'VaultExplorer には分析機能もテレメトリもありません。メディア再生は、ランダムなトークンで保護されたこのコンピュータ上のローカル専用接続を通じて内蔵プレーヤーに届きます。';

  @override
  String get privacyPointNoDiskLeaksBodyDesktop =>
      '復号と再暗号化はメモリ上で行われます。エクスポート、別のアプリでファイルを開く操作、アーカイブ内のファイルのプレビューといった一部の操作では、読み取り可能なデータがこのコンピュータ上に置かれます。アーカイブのプレビューには、お使いのアカウントのみが開けるプライベートフォルダが使用され、保管庫をロックするかアプリを閉じると空になります。CryFS 保管庫への大きな編集は、メモリ上または暗号化された一時ファイルに保持されます。';

  @override
  String get privacyPointSavedVaultsTitleDesktop => '保存済み保管庫リスト';

  @override
  String get privacyPointSavedVaultsBodyDesktop =>
      '記憶することを選んだ保管庫の名前、パス、ロック解除方法は、ドキュメントや同期フォルダではなく、お使いのアカウントのローカルアプリケーションデータフォルダ内の暗号化ファイルに保存されます。メモリ上のみに保持するには、設定で「保管庫リストを保存しない」をオンにしてください。以前のバージョンではこのリストがドキュメント内に暗号化されずに保存されていました。そのフォルダがクラウドに同期されている場合は、そこにある古い containers_v2.json ファイルを削除してください。';

  @override
  String get privacyPointOsLimitsTitleDesktop => 'システムが引き続き保持し得る情報';

  @override
  String get privacyPointOsLimitsBodyDesktop =>
      'エクスポート、別のアプリで開く、マウント、または外部へコピーしたものはすべて VaultExplorer の保護下から離れます。受け取り側のアプリがコピーを保持することがあり、OS が最近使ったファイルの一覧、クラッシュダンプやメモリダンプ、インストールの痕跡を残す場合があります。これらの操作は必要なものにのみ使用してください。';

  @override
  String get privacyPointNoDiskLeaksTitle => 'メモリ内で復号';

  @override
  String get privacyPointNoDiskLeaksBody =>
      '復号と再暗号化はメモリ上で行われます。動画の録画やエクスポートなど、一時ファイルが必要な少数の処理では、アプリの専用ストレージに保存し、完了後にゼロで上書きします。';

  @override
  String get privacyPointNoAnalyticsTitle => '分析・テレメトリなし';

  @override
  String get privacyPointNoAnalyticsBody =>
      'クラッシュレポート、利用状況の追跡、サードパーティSDKによるユーザーやデバイスの情報収集は一切ありません。';

  @override
  String get privacyPointKeystoreTitleDesktop => '秘密情報はシステムの資格情報ストアに保管されます';

  @override
  String get privacyPointKeystoreBodyDesktop =>
      '記憶したパスワードやキーは、VaultExplorer 独自のファイルではなく、OS の資格情報保護機能（Windows DPAPI または Linux キーリング）を使って保存されます。';

  @override
  String get privacyPointKeystoreTitle => '秘密情報はAndroid Keystore内に保持';

  @override
  String get privacyPointKeystoreBody =>
      '保存されたパスワード、パターン、キャッシュされた導出鍵は、Android Keystore内の鍵でAES-GCM暗号化されます（対応端末ではハードウェア保護）。';

  @override
  String get privacyPointPosixTitle => 'POSIXアクセラレーションとストレージアクセス';

  @override
  String get privacyPointPosixBody =>
      'フォルダ保管庫内のファイルは、可能な場合は直接読み書きされ、Androidの低速なSAF層を経由しません。';

  @override
  String get privacyPointScreenClipboardTitle => '画面とクリップボードの保護';

  @override
  String get privacyPointScreenClipboardBody =>
      'タスク切り替えプレビューのブロックと任意のスクリーンショットブロック（FLAG_SECURE）に加え、ウィンドウがフォーカスされた際に破損したクリップボードを自動的にサニタイズします。アイテムボールトからコピーされたパスワードはAndroid 13以降で機密情報としてマークされ、未使用の場合は30秒後に自動的に消去されます。';

  @override
  String get privacyPointMaskModeTitle => 'マスクモード';

  @override
  String get privacyPointMaskModeBody =>
      '任意で、アプリを別のアイコンと名前の、実際に使えるローカルファイルマネージャーに偽装します。タイトルを2秒間長押しすると保管庫にアクセスできます。';

  @override
  String get privacyPointExternalLinksTitle => '外部リンクはブラウザで開きます';

  @override
  String get privacyPointExternalLinksBody => 'リンクは既定のブラウザで開きます。';

  @override
  String get truncatedListingWarning =>
      '最初の50,000件を表示しています — このフォルダにはさらに多くのファイルがあります。';

  @override
  String get masonryStyleLabel => 'マソンリーの配置';

  @override
  String get masonryStyleRows => '行を揃える';

  @override
  String get masonryStyleColumns => '列';

  @override
  String get gridCornerStyleLabel => 'サムネイルの角';

  @override
  String get gridCornerRoundedLabel => '角丸';

  @override
  String get gridCornerSquareLabel => '四角';

  @override
  String get gridSpacingLabel => 'サムネイルの間隔';

  @override
  String get gridSpacingNone => 'なし';

  @override
  String gridSpacingValue(int value) {
    return '$value dp';
  }

  @override
  String get thumbnailAutoSizeLabel => 'グリッドのセルサイズに合わせる';

  @override
  String thumbnailQualityAutoSummary(int quality) {
    return '自動サイズ · 品質 $quality%';
  }

  @override
  String thumbnailQualitySummary(int size, int quality) {
    return '${size}px・画質$quality%';
  }

  @override
  String get toolbarLayoutSectionHeader => 'ツールバーのレイアウト';

  @override
  String get listViewOptionsSectionHeader => 'リスト表示のオプション';

  @override
  String get detailedListViewColumnsSectionHeader => '詳細リスト表示の列';

  @override
  String get galleryGridViewSectionHeader => 'ギャラリーグリッド表示';

  @override
  String get browserLayoutSectionHeader => 'ブラウザのレイアウト';

  @override
  String get mediaViewerSectionHeader => 'メディアビューア';

  @override
  String get viewModeAction => '表示モード';

  @override
  String get sortAction => '並べ替え';

  @override
  String get playMediaAction => 'メディアを再生';

  @override
  String get libraryTabAlbums => 'アルバム';

  @override
  String get libraryTabArtists => 'アーティスト';

  @override
  String get libraryTabGenres => 'ジャンル';

  @override
  String get libraryTabTracks => 'トラック';

  @override
  String get libraryTabFolders => 'フォルダー';

  @override
  String get nowPlayingQueue => '再生キュー';

  @override
  String get nowPlayingShuffle => 'シャッフル';

  @override
  String get nowPlayingRepeatOff => 'リピートオフ';

  @override
  String get nowPlayingRepeatAll => 'すべてリピート';

  @override
  String get nowPlayingRepeatOne => 'この曲をリピート';

  @override
  String get nowPlayingOpenViewer => 'メディアプレーヤーで開く';

  @override
  String get nowPlayingCollapse => 'プレーヤーを最小化';

  @override
  String libraryFolderCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件のフォルダー',
      one: '1 件のフォルダー',
    );
    return '$_temp0';
  }

  @override
  String get librarySearchHint => '音楽を検索';

  @override
  String libraryScanListing(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '現在 $count 件の音声ファイル',
      one: '現在 1 件の音声ファイル',
    );
    return 'フォルダーを確認中... $_temp0';
  }

  @override
  String libraryScanReading(int read, int total) {
    return 'タグを読み込み中... $read / $total';
  }

  @override
  String get libraryScanStop => '停止';

  @override
  String get libraryEmptyTitle => '音楽が見つかりません';

  @override
  String get libraryEmptyMessage => 'この保管庫に音声ファイルがないか、そのフォルダを読み取れませんでした。';

  @override
  String get libraryNoResults => '一致する検索結果がありません';

  @override
  String get libraryUnknownArtist => '不明なアーティスト';

  @override
  String get libraryUnknownAlbum => '不明なアルバム';

  @override
  String get libraryUnknownGenre => '不明なジャンル';

  @override
  String get libraryVariousArtists => 'オムニバス';

  @override
  String libraryTrackCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 曲',
      one: '1 曲',
    );
    return '$_temp0';
  }

  @override
  String libraryAlbumCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 枚のアルバム',
      one: '1 枚のアルバム',
    );
    return '$_temp0';
  }

  @override
  String get libraryPlayAll => '再生';

  @override
  String get libraryShuffleAll => 'シャッフル';

  @override
  String get libraryMenuRescan => '変更を確認';

  @override
  String get libraryMenuRebuild => 'すべてのタグを再読み込み';

  @override
  String get libraryMenuDeleteSaved => '保存されたインデックスを削除';

  @override
  String get libraryMenuDeleteSavedDone => '保存されたインデックスを削除しました';

  @override
  String get libraryIncompleteNote =>
      '読み取れなかったフォルダがあるため、削除済みのファイルが残って表示される場合があります。';

  @override
  String libraryReadFailuresNote(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件のファイルを読み取れませんでした',
      one: '1 件のファイルを読み取れませんでした',
    );
    return '$_temp0';
  }

  @override
  String get librarySortTooltip => '並べ替え';

  @override
  String get librarySortTitle => 'タイトル';

  @override
  String get librarySortArtist => 'アーティスト';

  @override
  String get librarySortYear => 'リリース年';

  @override
  String get librarySortRecentlyAdded => '最近追加された順';

  @override
  String get librarySortName => '名前';

  @override
  String get librarySortTrackCount => 'トラック数';

  @override
  String get librarySortLength => '再生時間';

  @override
  String get librarySortReverse => '逆順';

  @override
  String get musicModeAction => 'ミュージックモード';

  @override
  String get musicModeMenuFolders => '音楽フォルダー';

  @override
  String get musicModeMenuTurnOff => 'ミュージックモードをオフにする';

  @override
  String get libraryStorageInVault => 'インデックスはこの保管庫内に保存されています';

  @override
  String get libraryStorageThisDevice => 'インデックスはこの端末に暗号化されて保存されています';

  @override
  String get musicScopeMessage => 'ミュージックモードに含める対象を選択してください。';

  @override
  String get musicScopeAll => 'この場所のすべて';

  @override
  String get musicScopeAllHint => 'すべてのフォルダーを検索します。データ量が多い場合は時間がかかります。';

  @override
  String get musicScopeChoose => '特定のフォルダーのみ';

  @override
  String get musicScopeAddFolder => 'フォルダーを追加';

  @override
  String get musicScopeNoFolders => '選択されたフォルダーはありません';

  @override
  String get musicScopeStart => '開始';

  @override
  String get musicScopePickerAdd => 'このフォルダーを追加';

  @override
  String get musicScopePickerEmpty => 'サブフォルダーはありません';

  @override
  String get musicScopePickerRoot => 'トップレベル';

  @override
  String get musicScopeRemoveFolder => 'フォルダーを削除';

  @override
  String libraryArtistCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 組のアーティスト',
      one: '1 組のアーティスト',
    );
    return '$_temp0';
  }

  @override
  String libraryGenreCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ジャンル',
      one: '1 ジャンル',
    );
    return '$_temp0';
  }

  @override
  String musicPlayPartialNote(num count, String source) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count曲',
      one: '1曲',
    );
    return '$sourceの$_temp0を再生中です。残りは別の場所にあります。';
  }

  @override
  String get musicCoverChoose => 'カバー画像を選択';

  @override
  String get musicCoverRemove => 'カスタムカバーを削除';

  @override
  String get musicCoverFailed => 'その画像はカバーとして使用できませんでした';

  @override
  String get musicMiniPrevious => '前の曲';

  @override
  String get musicMiniNext => '次の曲';

  @override
  String get musicMiniPlay => '再生';

  @override
  String get musicMiniPause => '一時停止';

  @override
  String get musicMiniStop => '再生を停止';

  @override
  String containerSpaceSummary(String free, String total) {
    return '$free 空き / $total';
  }

  @override
  String volMountedSummary(int volId) {
    return 'ボリューム$volId・マウント中';
  }

  @override
  String driveUsableCapacity(int mb) {
    return 'ドライブの使用可能容量: $mb MB。これを超えないようにしてください。';
  }

  @override
  String get unlockMethodManualPassword => '手動パスワード';

  @override
  String get unlockMethodRememberPassword => 'パスワードを記憶';

  @override
  String get unlockMethodBiometrics => '生体認証によるロック解除';

  @override
  String get unlockMethodPattern => 'パターンによるロック解除';

  @override
  String get unlockMethodPin => 'PINによるロック解除';

  @override
  String get unlockMethodSubtitlePassword => '毎回パスワードを入力します';

  @override
  String get unlockMethodSubtitleRememberPassword =>
      'Android Keystoreに安全に保存されます';

  @override
  String get unlockMethodSubtitleBiometrics => '指紋または顔でロックを解除します';

  @override
  String get unlockMethodSubtitlePattern => 'パターンを描いてロックを解除します';

  @override
  String get unlockMethodSubtitlePin => 'PINを入力してロックを解除します';

  @override
  String get videoDecoderUnavailableError => '動画デコーダーを利用できません — ハードウェアコーデックの競合';

  @override
  String get mediaStreamInitFailedError => 'メディアストリームの初期化に失敗しました';

  @override
  String get invalidAvifImage => '無効なAVIF画像です';

  @override
  String get verbImport => 'インポート';

  @override
  String get verbImported => 'インポート済み';

  @override
  String get verbExported => 'エクスポート済み';

  @override
  String get verbMoved => '移動済み';

  @override
  String get verbCopied => 'コピー済み';

  @override
  String get verbDeleted => '削除済み';

  @override
  String get verbImporting => 'インポート中';

  @override
  String get verbExporting => 'エクスポート中';

  @override
  String get verbMoving => '移動中';

  @override
  String get verbCopying => 'コピー中';

  @override
  String get verbDeleting => '削除中';

  @override
  String fileOpItemsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count個のアイテム',
    );
    return '$_temp0';
  }

  @override
  String fileOpSummaryCount(num count, String verb) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count個のアイテムを$verb',
    );
    return '$_temp0';
  }

  @override
  String fileOpSummarySkipped(num count) {
    return '$count件スキップ';
  }

  @override
  String fileOpSummaryFailed(num count) {
    return '$count件失敗';
  }

  @override
  String get statusCancelled => 'キャンセル済み';

  @override
  String get statusFailed => '失敗';

  @override
  String get statusCompleted => '完了';

  @override
  String get fileOpCheckingSpace => '空き容量を確認しています…';

  @override
  String get fileOpResolvingConflicts => '競合を解決しています…';

  @override
  String fileOpNotEnoughSpace(String required, String free) {
    return '空き容量が不足しています — 必要:$required、空き:$freeのみ';
  }

  @override
  String get fileOpMoveFailed => '移動に失敗しました';

  @override
  String get fileOpCopyFailed => 'コピーに失敗しました';

  @override
  String get fileOpDeleteFailed => '削除に失敗しました';

  @override
  String get fileOpDiskFull => 'ディスクがいっぱいです';

  @override
  String get fileOpImporting => 'インポート中…';

  @override
  String get fileOpExporting => 'エクスポート中…';

  @override
  String fileOpImportingName(String name) {
    return '$nameをインポート中…';
  }

  @override
  String fileOpExportingName(String name) {
    return '$name をエクスポート中…';
  }

  @override
  String fileOpMovingName(String name) {
    return '$nameを移動中…';
  }

  @override
  String fileOpCopyingName(String name) {
    return '$nameをコピー中…';
  }

  @override
  String get fileOpDeleting => '削除中…';

  @override
  String fileOpDeletingName(String name) {
    return '$nameを削除中…';
  }

  @override
  String fileOpDeletedSoFar(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件削除しました',
    );
    return '$_temp0';
  }

  @override
  String get searchInSubfoldersHint => 'すべてのサブフォルダを検索…';

  @override
  String get deepSearchEnabledTooltip => 'サブフォルダを検索中 — タップで現在のフォルダのみに切り替え';

  @override
  String get deepSearchDisabledTooltip => '現在のフォルダを検索中 — タップでサブフォルダも検索';

  @override
  String get filterAction => 'フィルター';

  @override
  String get bookmarkAction => 'ブックマーク';

  @override
  String get unbookmarkAction => 'ブックマーク解除';

  @override
  String get bookmarkSelectedAction => '選択項目をブックマーク';

  @override
  String get unbookmarkSelectedAction => '選択項目のブックマークを解除';

  @override
  String bookmarkedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件をブックマークしました',
    );
    return '$_temp0';
  }

  @override
  String unbookmarkedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のブックマークを解除しました',
    );
    return '$_temp0';
  }

  @override
  String get showBookmarkBarLabel => 'ブックマークバーを表示';

  @override
  String get showBookmarkBarDesc => 'ブックマークバーまたはサイドバーにブックマーク済みアイテムを表示します';

  @override
  String get bookmarkBarSectionHeader => 'ブックマークバー';

  @override
  String get noBookmarksYet => 'まだブックマークされたアイテムがありません';

  @override
  String get reorderBookmarksTitle => 'ブックマークを並べ替え';

  @override
  String get drawerBookmarksSectionTitle => 'ブックマーク';

  @override
  String get openAction => '開く';

  @override
  String get bookmarkTargetMissing => 'ブックマークした項目は存在しなくなりました';

  @override
  String get navBarVaultsLabel => 'ボールト';

  @override
  String get navBarToolsLabel => 'ツール';

  @override
  String get toolsSearchHint => 'ツールを検索…';

  @override
  String get toolsSectionContainerUtilities => 'コンテナユーティリティ';

  @override
  String get toolsSectionFileCryptography => 'ファイル暗号化';

  @override
  String get toolsSectionStorageDiagnostics => 'ストレージと診断';

  @override
  String get toolContainerSplitterTitle => '分割と結合';

  @override
  String get toolContainerSplitterSubtitle => 'コンテナを分割、または結合します';

  @override
  String get toolContainerRepairTitle => '確認と修復';

  @override
  String get toolContainerRepairSubtitle => 'ヘッダーまたはファイルシステムの問題を診断します';

  @override
  String get toolSingleFileCryptoTitle => 'ファイルの暗号化／復号';

  @override
  String get toolSingleFileCryptoSubtitle => 'コンテナ全体を使わずに1つ以上のファイルを保護します';

  @override
  String get toolStorageAnalyzerTitle => 'ストレージ分析';

  @override
  String get toolStorageAnalyzerSubtitle =>
      'ローカルストレージまたはマウント済みの保管庫で容量を使っている項目を確認します。';

  @override
  String get toolDuplicateFinderTitle => '重複ファイル検出';

  @override
  String get toolDuplicateFinderSubtitle => 'バイト単位で同一の重複ファイルを検出・削除して容量を回収します';

  @override
  String get toolHashVerifierTitle => 'ファイルチェックサム・ハッシュ検証';

  @override
  String get toolHashVerifierSubtitle => 'MD5/SHAチェックサムで大きなファイルが破損していないか確認します';

  @override
  String get hashVerifierModeCompute => '計算';

  @override
  String get hashVerifierModeVerify => '検証';

  @override
  String get hashVerifierSelectSourceTitle => 'ファイルソースを選択';

  @override
  String get hashVerifierAlgorithmsLabel => 'アルゴリズム';

  @override
  String get hashVerifierNoAlgorithmSelected => '少なくとも1つのアルゴリズムを選択してください';

  @override
  String get hashVerifierFilesLabel => 'ハッシュ化するファイル';

  @override
  String hashVerifierComputeButton(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count個のハッシュを計算',
    );
    return '$_temp0';
  }

  @override
  String hashVerifierBatchProgressLabel(Object current, Object total) {
    return 'ファイル $current/$total';
  }

  @override
  String get hashVerifierCancelledMessage => 'キャンセルしました。';

  @override
  String hashVerifierComputeErrorsMessage(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count個のファイルのハッシュ化に失敗しました',
    );
    return '$_temp0';
  }

  @override
  String get hashVerifierCopiedMessage => 'クリップボードにコピーしました';

  @override
  String get hashVerifierExportManifestButton => 'マニフェストとしてエクスポート';

  @override
  String get hashVerifierExportAlgorithmLabel => 'マニフェストのアルゴリズム';

  @override
  String hashVerifierExportSuccessMessage(Object path) {
    return '$pathに保存しました';
  }

  @override
  String hashVerifierExportFailedMessage(Object error) {
    return 'エクスポートに失敗しました: $error';
  }

  @override
  String get hashVerifierLoadManifestButton => 'マニフェストを読み込む';

  @override
  String get hashVerifierChangeManifestButton => '変更';

  @override
  String get hashVerifierManifestLabel => 'マニフェストファイル';

  @override
  String hashVerifierManifestEntryCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のエントリ',
    );
    return '$_temp0';
  }

  @override
  String get hashVerifierAutoAddFolderButton => 'このフォルダのすべてのファイルを追加';

  @override
  String get hashVerifierAddFilesToVerifyButton => '検証するファイルを追加';

  @override
  String get hashVerifierVerifyAllButton => 'すべて検証';

  @override
  String hashVerifierVerifyProgressLabel(Object current, Object total) {
    return 'ファイル $current/$total を検証中';
  }

  @override
  String hashVerifierSummaryMessage(
    Object ok,
    Object mismatch,
    Object missing,
  ) {
    return '一致$ok件、不一致$mismatch件、未検出$missing件';
  }

  @override
  String get hashVerifierStatusMatch => '一致';

  @override
  String get hashVerifierStatusMismatch => '不一致';

  @override
  String get hashVerifierStatusMissing => 'ファイル未追加';

  @override
  String get hashVerifierStatusPending => '未検証';

  @override
  String get hashVerifierExpectedLabel => '期待値';

  @override
  String get hashVerifierActualLabel => '実際の値';

  @override
  String hashVerifierExtraFilesLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'マニフェストに記載のないファイルが$count個あります',
    );
    return '$_temp0';
  }

  @override
  String get hashVerifierNoManifestLoadedMessage =>
      '開始するにはマニフェストファイルを読み込んでください';

  @override
  String get hashVerifierManifestParseEmptyMessage =>
      'このファイルにはチェックサムのエントリが見つかりませんでした';

  @override
  String hashVerifierLoadManifestFailedMessage(Object error) {
    return 'マニフェストを読み込めませんでした: $error';
  }

  @override
  String hashVerifierAutoAddedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '保管庫フォルダから$count個のファイルを追加しました',
    );
    return '$_temp0';
  }

  @override
  String get hashVerifierModeVault => '保管庫';

  @override
  String get hashVerifierVaultPickerLabel => '保管庫';

  @override
  String get hashVerifierVaultNoVaultsMessage => '現在マウントされている保管庫はありません';

  @override
  String get hashVerifierCheckEntireVaultButton => '保管庫全体を確認';

  @override
  String get hashVerifierVaultScanningLabel => '保管庫をスキャン中…';

  @override
  String hashVerifierVaultFilesDiscoveredLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count個のファイルを検出',
    );
    return '$_temp0';
  }

  @override
  String get hashVerifierVaultConfirmTitle => '保管庫全体を確認しますか？';

  @override
  String hashVerifierVaultConfirmFilesLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count個のファイル',
    );
    return '$_temp0';
  }

  @override
  String get hashVerifierVaultStartButton => '確認を開始';

  @override
  String hashVerifierVaultHashingProgressLabel(Object current, Object total) {
    return '確認中 $current / $total';
  }

  @override
  String get hashVerifierVaultCompleteTitle => '保管庫の確認が完了しました';

  @override
  String hashVerifierVaultCompleteFilesLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count個のファイルを確認',
    );
    return '$_temp0';
  }

  @override
  String hashVerifierVaultCompleteBytesLabel(Object size) {
    return '$sizeを処理';
  }

  @override
  String hashVerifierVaultCompleteSucceededLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '成功$count件',
    );
    return '$_temp0';
  }

  @override
  String hashVerifierVaultCompleteFailedLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '失敗$count件',
    );
    return '$_temp0';
  }

  @override
  String hashVerifierVaultElapsedLabel(Object time) {
    return '経過時間: $time';
  }

  @override
  String get hashVerifierVaultCancelledMessage => '保管庫の確認をキャンセルしました。';

  @override
  String hashVerifierVaultFailedMessage(Object error) {
    return '保管庫の確認に失敗しました: $error';
  }

  @override
  String get hashVerifierVaultNewCheckButton => '新しい確認';

  @override
  String get hashVerifierVaultActionComputeTitle => '保管庫全体を計算';

  @override
  String get hashVerifierVaultActionVerifyTitle => '保管庫全体を検証';

  @override
  String get hashVerifierVaultVerifyRequiresVaultManifestMessage =>
      '保管庫全体を検証するには、保管庫内のマニフェストが必要です。';

  @override
  String get duplicateFinderTargetLabel => '対象の保管庫';

  @override
  String get duplicateFinderTargetAllVaults => '開いているすべての保管庫';

  @override
  String get duplicateFinderStartScan => 'スキャンを開始';

  @override
  String get duplicateFinderCancelScan => 'スキャンをキャンセル';

  @override
  String get duplicateFinderRescan => '再スキャン';

  @override
  String get duplicateFinderScanningStage1 => 'ステージ1：インデックス作成とサイズによるグループ化...';

  @override
  String get duplicateFinderScanningStage2 => 'ステージ2：部分ファイルヘッダーの確認...';

  @override
  String get duplicateFinderScanningStage3 => 'ステージ3：完全なバイトハッシュの検証...';

  @override
  String get duplicateFinderNoDuplicatesTitle => '重複ファイルは見つかりませんでした';

  @override
  String get duplicateFinderNoDuplicatesMessage =>
      '重複はありません。スキャンしたすべてのファイルが一意です。';

  @override
  String get duplicateFinderSelectRedundant => '重複コピーを選択';

  @override
  String get duplicateFinderSelectAll => 'すべて選択';

  @override
  String get duplicateFinderOriginalLabel => 'オリジナル';

  @override
  String get duplicateFinderDuplicateLabel => '重複';

  @override
  String get duplicateFinderConfirmDeleteTitle => '重複ファイルを削除しますか？';

  @override
  String get duplicateFinderSearchHint => 'ファイル名またはパスで重複を検索...';

  @override
  String get toolNotImplementedYetMessage => 'まだ利用できません。今後のアップデートで対応予定です。';

  @override
  String get splitJoinModeSplit => '分割';

  @override
  String get splitJoinModeJoin => '結合';

  @override
  String get splitSourceFileLabel => '元のファイル';

  @override
  String get splitChunkSizeLabel => '分割サイズ';

  @override
  String get splitChunkSizeCustomLabel => 'カスタムサイズ（MB）';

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
  String get splitChunkSizeCustom => 'カスタム';

  @override
  String get splitContainerButton => 'コンテナを分割';

  @override
  String get joinFirstPartLabel => '最初のパート';

  @override
  String get joinOutputFileNameLabel => '出力ファイル名';

  @override
  String get joinContainerButton => 'ファイルを結合';

  @override
  String get chooseFileButton => 'ファイルを選択';

  @override
  String get chooseFolderButton => 'フォルダを選択';

  @override
  String get noFileSelectedLabel => 'ファイルが選択されていません';

  @override
  String get noFolderSelectedLabel => 'フォルダが選択されていません';

  @override
  String splitJoinOperationProgress(String done, String total) {
    return '$done / $total';
  }

  @override
  String get splitContainerSuccessMessage => 'コンテナの分割に成功しました';

  @override
  String get joinContainerSuccessMessage => 'ファイルの結合に成功しました';

  @override
  String get cryptoDirectionEncrypt => '暗号化';

  @override
  String get cryptoDirectionDecrypt => '復号';

  @override
  String get singleFileCryptoInputFileLabel => '入力ファイル';

  @override
  String get singleFileCryptoCipherLabel => '暗号方式';

  @override
  String get singleFileCryptoDeleteOriginalLabel => '暗号化後に元のファイルを削除';

  @override
  String get agePassphraseOnly => 'age ファイルはパスフレーズのみで保護されます。キーファイルは使用できません。';

  @override
  String get ageNotPassphraseError =>
      'この age ファイルはパスフレーズではなく公開鍵で暗号化されているため、ここでは開けません。';

  @override
  String get ageWorkFactorError =>
      'この age ファイルのパスワードのワークファクターは、このアプリが対応する上限を超えています。';

  @override
  String get qrBackupButton => '紙のバックアップ (QR / PDF)';

  @override
  String get qrBackupTitle => '紙のバックアップ';

  @override
  String get qrBackupHint =>
      'このコードに含まれるのは暗号化されたファイルで、パスフレーズは含まれません。保存または印刷し、パスフレーズは別の場所に保管してください。';

  @override
  String get qrBackupFailedError =>
      'QR コードを作成できませんでした。コードに入るのは最大約 1.9 KiB のため、ファイルが大きすぎる可能性があります。';

  @override
  String get qrNotAgeError => 'この QR コードに age ファイルは含まれていません。';

  @override
  String get cryptoAddTextButton => 'テキストを追加';

  @override
  String get cryptoPasteTextButton => 'テキストを貼り付け';

  @override
  String get cryptoTextFieldLabel => '暗号化するテキスト';

  @override
  String get cryptoPasteFieldLabel => '暗号化されたテキスト';

  @override
  String get cryptoTextNameLabel => '名前';

  @override
  String get cryptoRemoveTextTooltip => 'テキストを削除';

  @override
  String get cryptoTextMemoryNote => 'メモリ上にのみ保持します。保存されるのは暗号化結果だけです。';

  @override
  String cryptoItemsSelectedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件を選択中',
    );
    return '$_temp0';
  }

  @override
  String get cryptoEncryptTextButton => 'テキストを暗号化';

  @override
  String get cryptoDecryptTextButton => 'テキストを復号';

  @override
  String cryptoEncryptItemsButton(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件を暗号化',
    );
    return '$_temp0';
  }

  @override
  String cryptoDecryptItemsButton(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件を復号',
    );
    return '$_temp0';
  }

  @override
  String get cryptoShowOnScreenLabel => '保存せず画面に表示';

  @override
  String get cryptoDecryptAndShowButton => '復号して表示';

  @override
  String get cryptoEmptyTextError => '先にテキストを入力または貼り付けてください。';

  @override
  String get cryptoNotArmoredError =>
      'age の完全なテキストブロックではありません。BEGIN 行と END 行の両方を含めてください。';

  @override
  String get cryptoViewTooLargeError =>
      '大きすぎて画面に表示できません。「画面に表示」をオフにしてファイルとして保存してください。';

  @override
  String get cryptoCopiedMessage => 'コピーしました';

  @override
  String cryptoPaperSizeFits(Object size, Object max) {
    return '$size / $max バイト: 紙のバックアップに収まります';
  }

  @override
  String cryptoPaperSizeOver(Object size, Object max) {
    return '$size / $max バイト: 紙のバックアップには長すぎます';
  }

  @override
  String get cryptoCipherNoteVxenc => 'VaultExplorer でのみ開けます。キーファイルを使用できます。';

  @override
  String get cryptoCipherNoteAesCrypt =>
      'AES Crypt 形式 (.aes)。キーファイルを使わなければ他の AES Crypt アプリでも開けます。';

  @override
  String get cryptoCipherNoteAge =>
      '標準の age 形式です。age や rage などの age ツールでも開けます。紙のバックアップとして印刷できます。';

  @override
  String get paperBackupTitleLabel => 'タイトル';

  @override
  String get paperBackupNotesLabel => 'メモ';

  @override
  String get paperBackupClearTextWarning =>
      'タイトルとメモは暗号化されずに印刷されます。秘密の内容やパスフレーズは書かないでください。';

  @override
  String get paperBackupDefaultTitle => '暗号化テキストのバックアップ';

  @override
  String get paperBackupCopyText => 'テキストをコピー';

  @override
  String get paperBackupSaveImage => 'PNG を保存';

  @override
  String get paperBackupSavePdf => 'PDF を保存';

  @override
  String get paperBackupPdfSaved => 'PDF を保存しました';

  @override
  String get paperBackupInstructions =>
      '復元方法: VaultExplorer でコードをスキャンする（「復号」→「QRコードをスキャン」）か、下のブロックを印刷どおり正確にテキストファイルへ入力します。VaultExplorer でパスフレーズを使って開くか、age ツールを使います: age -d backup.age';

  @override
  String singleFileCryptoEncryptButton(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count個のファイルを暗号化',
    );
    return '$_temp0';
  }

  @override
  String singleFileCryptoDecryptButton(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count個のファイルを復号',
    );
    return '$_temp0';
  }

  @override
  String singleFileCryptoSuccessMessage(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '完了 — $count個のファイルを処理しました',
    );
    return '$_temp0';
  }

  @override
  String singleFileCryptoPartialFailureMessage(
    Object succeeded,
    Object total,
    Object failed,
  ) {
    return '$total個中$succeeded個のファイルを処理しました — $failed個失敗';
  }

  @override
  String get singleFileCryptoAddFilesButton => 'ファイルを追加';

  @override
  String get singleFileCryptoClearFilesButton => 'クリア';

  @override
  String singleFileCryptoFilesQueuedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count個のファイルを選択中',
    );
    return '$_temp0';
  }

  @override
  String singleFileCryptoBatchProgressLabel(Object current, Object total) {
    return 'ファイル $current/$total';
  }

  @override
  String get repairTargetStepTitle => '対象を選択';

  @override
  String get repairTargetUnmountedFileOption => 'アンマウント状態のファイル';

  @override
  String get repairTargetUnmountedFileSubtitle =>
      'まだ開いていないコンテナのバックアップヘッダーを復元します';

  @override
  String get repairTargetMountedVolumeSubtitle =>
      'すでに開いている保管庫でファイルシステムチェックを実行します';

  @override
  String get repairNoMountedVolumes => '現在マウントされている保管庫はありません';

  @override
  String get repairScanButton => '診断スキャンを実行';

  @override
  String get repairDiagnosisHealthy => '問題は見つかりませんでした';

  @override
  String get repairDiagnosisHeaderCorrupted => 'ヘッダーが破損しています';

  @override
  String get repairDiagnosisFilesystemDirty => 'ファイルシステムが不整合／正常にアンマウントされていません';

  @override
  String get repairRestoreBackupHeaderButton => 'バックアップヘッダーを復元';

  @override
  String get repairRunFilesystemCheckButton => 'ファイルシステムのチェックと修正を実行';

  @override
  String get repairActionSucceededMessage => '修復が正常に完了しました';

  @override
  String get repairActionFailedMessage => '修復アクションは成功しませんでした';

  @override
  String get storageAnalyzerTargetLabel => 'ボリューム';

  @override
  String get storageAnalyzerNoTargetsTitle => '分析対象がありません';

  @override
  String get storageAnalyzerNoTargetsMessage =>
      '先にローカルストレージを開くか、保管庫をマウントしてください。';

  @override
  String storageAnalyzerUsedOfTotal(String used, String total) {
    return '$total中$usedを使用';
  }

  @override
  String get storageAnalyzerBreakdownHeader => 'ファイル種類別';

  @override
  String get storageAnalyzerScanningMessage => 'ボリュームをスキャン中…';

  @override
  String storageAnalyzerScanTruncatedNotice(String count) {
    return '$count個のファイルでスキャンを停止しました。結果が不完全な可能性があります。';
  }

  @override
  String get storageAnalyzerNoFilesFound => 'ファイルが見つかりません';

  @override
  String get storageCategoryImages => '画像';

  @override
  String get storageCategoryVideos => '動画';

  @override
  String get storageCategoryAudio => '音声';

  @override
  String get storageCategoryArchives => 'アーカイブ';

  @override
  String get storageAnalyzerTabMap => 'マップ';

  @override
  String get storageAnalyzerTabFolders => 'フォルダー';

  @override
  String get storageAnalyzerTabTypes => '種類';

  @override
  String get storageAnalyzerTabCleanup => 'クリーンアップ';

  @override
  String storageAnalyzerFreeSpace(String free) {
    return '空き容量: $free';
  }

  @override
  String storageAnalyzerFileCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count個のファイル',
    );
    return '$_temp0';
  }

  @override
  String storageAnalyzerItemCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count個のアイテム',
    );
    return '$_temp0';
  }

  @override
  String storageAnalyzerContentSize(String size) {
    return '保管庫の容量: $size';
  }

  @override
  String storageAnalyzerScanProgress(String files, String size) {
    return '$files個のファイル · 現在 $size';
  }

  @override
  String get storageAnalyzerPartialNotice =>
      '一部のフォルダを完全に読み取れなかったため、合計が実際より小さい場合があります。';

  @override
  String get storageAnalyzerStaleNotice => 'このボリュームはスキャン後に変更されました。';

  @override
  String get storageAnalyzerUpOneLevel => '1つ上の階層へ';

  @override
  String get storageAnalyzerEmptyFolder => 'このフォルダーは空です。';

  @override
  String get storageAnalyzerMapHint => 'タップしてフォルダーを開きます。長押しで選択します。';

  @override
  String get storageAnalyzerSortFiles => 'ファイル数';

  @override
  String get storageAnalyzerAllTypes => 'すべての種類';

  @override
  String storageAnalyzerLargestOfType(String type) {
    return 'サイズの大きいファイル · $type';
  }

  @override
  String get storageAnalyzerCleanupHeader => 'おすすめ';

  @override
  String get storageAnalyzerCleanupLarge => '大容量ファイル';

  @override
  String get storageAnalyzerCleanupStale => '1年以上変更されていません';

  @override
  String get storageAnalyzerCleanupTemp => '一時ファイルと不要ファイル';

  @override
  String get storageAnalyzerCleanupEmpty => '空のフォルダー';

  @override
  String get storageAnalyzerCleanupReview => '確認';

  @override
  String get storageAnalyzerCleanupNothing =>
      '整理が必要な項目はありません。このボリュームは整理されています。';

  @override
  String get storageAnalyzerBiggestFiles => '最大のファイル';

  @override
  String get storageAnalyzerBiggestFilesSubtitle => 'このボリュームで最もサイズの大きいファイルを表示';

  @override
  String get storageAnalyzerAllSuggestions => 'すべてのおすすめ';

  @override
  String storageAnalyzerSelectedSummary(int count, String size) {
    return '$count個を選択中 · $size';
  }

  @override
  String storageAnalyzerDeleteFilesMessage(String size) {
    return '選択した項目を完全に削除し、$sizeを解放します。元に戻せません。';
  }

  @override
  String storageAnalyzerDeleteFoldersMessage(String files, String size) {
    return '選択した項目（フォルダ内を含む$files個のファイル）を完全に削除し、$sizeを解放します。元に戻せません。';
  }

  @override
  String storageAnalyzerDeleteDone(String size) {
    return '$sizeを解放しました';
  }

  @override
  String storageAnalyzerDeletePartial(
    String deleted,
    String failed,
    String size,
  ) {
    return '$deleted個を削除しましたが、$failed個を削除できませんでした。$sizeを解放しました。';
  }

  @override
  String get storageAnalyzerDeleteNone => '何も削除されませんでした。';

  @override
  String get storageAnalyzerDeleteError => '選択したアイテムを削除できませんでした。';

  @override
  String get storageAnalyzerRescanFolder => 'このフォルダーを再スキャン';

  @override
  String get storageAnalyzerSelectAction => '選択';

  @override
  String get storageAnalyzerSelectAllHere => 'このフォルダー内をすべて選択';

  @override
  String get storageAnalyzerOpenFolder => 'フォルダーを開く';

  @override
  String get keyfilePassphraseGeneratorTitle => 'キーファイル・パスフレーズ生成ツール';

  @override
  String get keyfilePassphraseGeneratorSubtitle =>
      'Dicewareパスフレーズ、カスタムパスワード、高エントロピーのキーファイルを生成します';

  @override
  String get tabPassphrase => 'パスフレーズ';

  @override
  String get tabKeyfile => 'キーファイル';

  @override
  String get modeDiceware => 'Dicewareパスフレーズ';

  @override
  String get modeCustomPassword => 'カスタムパスワード';

  @override
  String get keyfileTypeBinary => 'バイナリキーファイル（.key）';

  @override
  String get keyfileTypeImage => 'ノイズ画像キーファイル（.png）';

  @override
  String get copyPassphraseSuccess => 'パスフレーズを機密クリップボードにコピーしました';

  @override
  String get copyFingerprintSuccess => 'SHA-256フィンガープリントをクリップボードにコピーしました';

  @override
  String get saveKeyfileToVault => 'マウント中の保管庫に保存';

  @override
  String get exportKeyfileToStorage => 'デバイスストレージにエクスポート';

  @override
  String get keyfileNoOpenVaultsMessage => '開いている保管庫がありません。先に保管庫をマウントしてください。';

  @override
  String get keyfileSelectDestinationVaultTitle => '保存先の保管庫を選択';

  @override
  String keyfileVolumeIdLabel(Object volId) {
    return 'ボリュームID: $volId';
  }

  @override
  String keyfileExportSuccessMessage(Object path) {
    return 'キーファイルを$pathにエクスポートしました';
  }

  @override
  String keyfileSavedToVaultMessage(Object vaultName, Object path) {
    return 'キーファイルを$vaultNameに保存しました: $path';
  }

  @override
  String get keyfileWriteFailedMessage => 'キーファイルを保管庫に書き込めませんでした';

  @override
  String keyfileSaveErrorMessage(Object error) {
    return '保管庫への保存エラー: $error';
  }

  @override
  String get passphraseGeneratedSecretLabel => '生成されたシークレット';

  @override
  String get copyToClipboardTooltip => 'クリップボードにコピー';

  @override
  String get generateNewTooltip => '新規生成';

  @override
  String get passphraseStrengthWeak => '弱い';

  @override
  String get passphraseStrengthGood => '良好';

  @override
  String get passphraseStrengthStrong => '強い';

  @override
  String get passphraseStrengthUnbreakable => '解読不能';

  @override
  String get passphraseCrackTimeInstant => '1秒未満';

  @override
  String get passphraseCrackTimeShort => '数日～数か月';

  @override
  String get passphraseCrackTimeCenturies => '数世紀';

  @override
  String get passphraseCrackTimeMillionsOfYears => '数百万年';

  @override
  String passphraseStrengthLabel(Object label) {
    return '強度: $label';
  }

  @override
  String passphraseEntropyBitsLabel(Object bits) {
    return 'エントロピー$bitsビット';
  }

  @override
  String passphraseCrackTimeLabel(Object crackTime) {
    return '推定解読時間: $crackTime';
  }

  @override
  String get dicewareOptionsTitle => 'EFF Dicewareオプション';

  @override
  String dicewareWordCountLabel(Object count) {
    return '単語数: $count語';
  }

  @override
  String dicewareWordCountBitsLabel(Object bits) {
    return '$bitsビット';
  }

  @override
  String dicewareWordCountSliderLabel(Object count) {
    return '$count語';
  }

  @override
  String get dicewareWordSeparatorLabel => '単語の区切り文字';

  @override
  String get dicewareSeparatorHyphen => 'ハイフン（-）';

  @override
  String get dicewareSeparatorSpace => 'スペース（　）';

  @override
  String get dicewareSeparatorUnderscore => 'アンダースコア（_）';

  @override
  String get dicewareSeparatorDot => 'ドット（.）';

  @override
  String get dicewareSeparatorSlash => 'スラッシュ（/）';

  @override
  String get dicewareWordCasingLabel => '単語の大文字・小文字';

  @override
  String get dicewareCasingLowercase => '小文字';

  @override
  String get dicewareCasingTitleCase => 'タイトルケース';

  @override
  String get dicewareCasingUppercase => '大文字';

  @override
  String get dicewareAppendDigitLabel => 'ランダムな数字を追加（0～9）';

  @override
  String get dicewareAppendSymbolLabel => 'ランダムな記号を追加（!@#\$%）';

  @override
  String get customPasswordOptionsTitle => 'カスタムパスワードのオプション';

  @override
  String customPasswordLengthLabel(Object length) {
    return '長さ: $length文字';
  }

  @override
  String customPasswordLengthSliderLabel(Object length) {
    return '$length文字';
  }

  @override
  String get customPasswordUppercaseLabel => '大文字（A～Z）';

  @override
  String get customPasswordLowercaseLabel => '小文字（a～z）';

  @override
  String get customPasswordNumbersLabel => '数字（0～9）';

  @override
  String get customPasswordSymbolsLabel => '記号（!@#\$%^&*）';

  @override
  String get customPasswordExcludeAmbiguousLabel => '紛らわしい文字を除外（1、l、I、0、O）';

  @override
  String get keyfileBinarySizeTitle => 'バイナリキーファイルのサイズ';

  @override
  String get keyfileImageResolutionTitle => 'ノイズ画像の解像度';

  @override
  String get keyfilePresetBytes64 => '64バイト（VeraCrypt標準）';

  @override
  String get keyfilePresetBytes256 => '256バイト';

  @override
  String get keyfilePresetBytes2048 => '2KB';

  @override
  String get keyfilePresetBytes64kb => '64KB';

  @override
  String get keyfilePresetBytes1mb => '1MB（最大境界）';

  @override
  String get keyfilePresetRes64 => '64×64ピクセル（約16KB）';

  @override
  String get keyfilePresetRes256 => '256×256ピクセル（約256KB）';

  @override
  String get keyfilePresetRes512 => '512×512ピクセル（約1MB）';

  @override
  String get keyfileGenerateNewTooltip => '新しいキーファイルを生成';

  @override
  String keyfileSizeLabel(Object size) {
    return 'サイズ: $size';
  }

  @override
  String get keyfileFingerprintLabel => 'SHA-256フィンガープリント';

  @override
  String get keyfileCopyFingerprintTooltip => 'フィンガープリントをコピー';

  @override
  String get duplicateFinderNoVaultsTitle => 'マウントされた保管庫がありません';

  @override
  String get duplicateFinderNoVaultsMessage =>
      '重複ファイルをスキャンするには、保管庫を1つ以上マウントしてください。';

  @override
  String duplicateFinderConfirmDeleteMessage(Object count, Object size) {
    return '重複ファイル$count個（$size）を保管庫から完全に削除しますか？元に戻せません。';
  }

  @override
  String get duplicateFinderDeletePermanentlyButton => '完全に削除';

  @override
  String duplicateFinderDeleteSuccessMessage(Object count) {
    return '$count個の重複ファイルを正常に削除しました。';
  }

  @override
  String get duplicateFinderIntroTitle => '3段階バイト一致検出';

  @override
  String get duplicateFinderStagesDescription =>
      '• ステージ1：サイズによるグループ化（即時のメタデータ走査）\n• ステージ2：部分ヘッダーの確認（16KBのSHA-256ヘッダー）\n• ステージ3：完全なハッシュ検証（正確なSHA-256バイト一致）';

  @override
  String get duplicateFinderScanningVaultFallback => '保管庫をスキャン中...';

  @override
  String duplicateFinderProcessingFileLabel(Object fileName) {
    return '処理中: $fileName';
  }

  @override
  String duplicateFinderScanStatsLabel(
    Object scanned,
    Object groups,
    Object saved,
  ) {
    return 'スキャン済みファイル: $scanned | 検出された重複: $groupsグループ（$saved）';
  }

  @override
  String duplicateFinderGroupsFoundLabel(Object count) {
    return '$count件の重複グループが見つかりました';
  }

  @override
  String duplicateFinderGroupsSummaryLabel(Object copies, Object saved) {
    return '$copies件のコピーを検出 • $savedのストレージを節約可能';
  }

  @override
  String duplicateFinderVaultsSelectedLabel(Object count) {
    return '$count個の保管庫を選択中';
  }

  @override
  String duplicateFinderGroupTitleLabel(
    Object groupIndex,
    Object size,
    Object count,
  ) {
    return 'グループ$groupIndex：$size（$count件のコピーを検出）';
  }

  @override
  String duplicateFinderRecoverableSpaceLabel(Object size) {
    return '回収可能な容量: $size';
  }

  @override
  String get duplicateFinderPreviewFileTooltip => 'ファイルをプレビュー';

  @override
  String duplicateFinderPreviewFailedMessage(Object fileName) {
    return '$fileNameのファイルプレビューを開けませんでした';
  }

  @override
  String duplicateFinderPreviewErrorMessage(Object error) {
    return 'ファイルのプレビュー中にエラーが発生しました: $error';
  }

  @override
  String duplicateFinderFilesSelectedLabel(Object count) {
    return '$count個のファイルを選択中';
  }

  @override
  String duplicateFinderBytesToBeFreedLabel(Object size) {
    return '$sizeを解放予定';
  }

  @override
  String duplicateFinderDeleteSelectedButton(Object count) {
    return '選択項目を削除（$count）';
  }

  @override
  String get vaultBrowserRootFolderLabel => 'ルートフォルダ';

  @override
  String vaultFilePickerTitle(Object vaultName) {
    return 'ファイルを選択（$vaultName）';
  }

  @override
  String get vaultFilePickerEmptyMessage => 'フォルダは空です';

  @override
  String vaultFilePickerConfirmButton(Object count) {
    return '$count個のファイルを選択';
  }

  @override
  String vaultFolderPickerTitle(Object vaultName) {
    return 'フォルダを選択（$vaultName）';
  }

  @override
  String get vaultFolderPickerEmptyMessage => 'ここにはサブフォルダがありません';

  @override
  String get vaultFolderPickerConfirmRootButton => 'ルートフォルダを選択';

  @override
  String vaultFolderPickerConfirmNamedButton(Object folderName) {
    return '「$folderName」を選択';
  }

  @override
  String get singleFileCryptoSelectInputTitle => '入力ファイルを選択';

  @override
  String get singleFileCryptoFromDeviceTitle => 'デバイスストレージから';

  @override
  String get singleFileCryptoFromDeviceSubtitle =>
      'システムのファイル選択機能を使ってデバイスからファイルを選択します';

  @override
  String get singleFileCryptoFromVaultTitle => 'マウント中の保管庫から';

  @override
  String get singleFileCryptoFromVaultSubtitle => '開いている暗号化コンテナからファイルを選択します';

  @override
  String get singleFileCryptoSelectDestinationTitle => '保存先フォルダを選択';

  @override
  String get singleFileCryptoDeviceFolderTitle => 'デバイスストレージのフォルダ';

  @override
  String get singleFileCryptoDeviceFolderSubtitle => '出力をデバイスストレージ内のフォルダに保存します';

  @override
  String get singleFileCryptoVaultFolderTitle => 'マウント中の保管庫フォルダ';

  @override
  String get singleFileCryptoVaultFolderSubtitle => '出力を開いている暗号化コンテナ内に保存します';

  @override
  String get toolsSectionBackupSync => 'バックアップと同期';

  @override
  String get toolVaultSyncTitle => '保管庫の同期';

  @override
  String get toolVaultSyncSubtitle => '2つの保管庫を比較し、欠けているファイルや新しいファイルをコピーします';

  @override
  String get vaultSyncTapToSelect => 'タップして保管庫とフォルダを選択';

  @override
  String get vaultSyncSwapTooltip => '2つのストレージを入れ替え';

  @override
  String get vaultSyncIntroTitle => '2つの保管庫を比較';

  @override
  String get vaultSyncCompareButton => '比較';

  @override
  String get vaultSyncComparingLabel => '保管庫を比較中…';

  @override
  String get vaultSyncScanFailedTitle => 'フォルダを読み取れませんでした';

  @override
  String get vaultSyncScanFailedMessage =>
      '保管庫内のフォルダを読み取れなかったため、比較を中止しました。何も変更されていません。保管庫をロックして再度ロック解除し、もう一度比較してください。';

  @override
  String vaultSyncCompareStatsLabel(Object dirs, Object entries) {
    return 'スキャン済みフォルダ: $dirs | 検出された差分: $entries';
  }

  @override
  String get vaultSyncInSyncTitle => 'すでに同期済みです';

  @override
  String vaultSyncInSyncMessage(Object count) {
    return '一致する$count件のファイルはすべて両側で同一です。';
  }

  @override
  String get vaultSyncRecompareButton => '再比較';

  @override
  String vaultSyncDifferencesFoundLabel(Object count) {
    return '$count件の差分が見つかりました';
  }

  @override
  String vaultSyncInSyncCountLabel(Object count) {
    return '$count件のファイルはすでに両側で一致しています';
  }

  @override
  String vaultSyncBadgeConflicts(Object count) {
    return '確認が必要$count件';
  }

  @override
  String get vaultSyncDirectionLabel => '同期の方向';

  @override
  String get vaultSyncDirectionTwoWay => '双方向';

  @override
  String get vaultSyncDirectionTwoWaySubtitle =>
      '不足しているファイルや新しいバージョンを反対側にコピーします。';

  @override
  String get vaultSyncStatusConflict => '確認が必要';

  @override
  String get vaultSyncStatusTypeMismatch => '種類が不一致';

  @override
  String get vaultSyncTypeMismatchTooltip =>
      '一方がファイル、もう一方がフォルダです。ファイルブラウザで手動で解決してください';

  @override
  String get vaultSyncChangeActionTooltip => '同期アクションを変更';

  @override
  String vaultSyncChangesQueuedLabel(Object count) {
    return '$count件の変更がキュー登録済み';
  }

  @override
  String get vaultSyncSyncNowButton => '今すぐ同期';

  @override
  String get vaultSyncConfirmTitle => '同期を開始しますか？';

  @override
  String vaultSyncConfirmMessage(Object count, Object bytes) {
    return '2つの間で$count個の項目（$bytes）をコピーします。同名のファイルは上書きされます。';
  }

  @override
  String vaultSyncPickLocationTitle(Object side) {
    return '$sideの保管庫とフォルダを選択';
  }

  @override
  String get vaultSyncOverlapWarning => '2つのフォルダは同一にも入れ子にもできません。';

  @override
  String vaultSyncPlaintextWarning(Object targets) {
    return '保管庫から$targetsにコピーしたファイルは暗号化されずに保存されます。';
  }

  @override
  String get vaultSyncTargetKindVault => '暗号化された保管庫';

  @override
  String get vaultSyncTargetKindDevice => 'デバイスストレージ · 暗号化なし';

  @override
  String get vaultSyncTargetKindProvider => 'ドキュメントプロバイダ · 暗号化なし';

  @override
  String get vaultSyncEnableLocalStorageTooltip => 'ローカルストレージへのアクセスを有効にする';

  @override
  String get vaultSyncNoStoragesTitle => '同期できるストレージがまだありません';

  @override
  String get vaultSyncNoStoragesMessage =>
      '「+」でフォルダやプロバイダーを追加するか、保管庫をマウントしてください。';

  @override
  String get vaultSyncReadOnlyBadge => '読み取り専用';

  @override
  String get vaultSyncReadOnlyTooltip => '読み取り専用の保管庫のため、ファイルをコピーできません';

  @override
  String get vaultSyncSyncingButton => '同期中…';

  @override
  String get vaultSyncNotEnoughSpaceTitle => '空き容量が不足しています';

  @override
  String vaultSyncNotEnoughSpaceMessage(
    Object side,
    Object required,
    Object free,
  ) {
    return '$sideの空き容量が不足しています。必要: $required、空き: $free。';
  }

  @override
  String get removeMasterPasswordTitle => 'マスターパスワードを削除';

  @override
  String get confirmRemoveMasterPasswordMessage =>
      '削除を確認するため、現在のマスターパスワードを入力してください：';

  @override
  String get incorrectPassword => 'パスワードが正しくありません';

  @override
  String get rememberPerFolderLayoutLabel => 'フォルダーごとのレイアウトと並べ替えを記憶';

  @override
  String get rememberPerFolderLayoutDesc =>
      'レイアウト（リスト、グリッド、メイソンリー）と並べ替えをフォルダごとに保存';

  @override
  String get defaultFolderLayoutLabel => 'デフォルトのフォルダーレイアウト';

  @override
  String get fileInfoAction => '情報';

  @override
  String get goToLocationAction => '場所へ移動';

  @override
  String get copyPathAction => 'パスをコピー';

  @override
  String get automationTileTitle => '自動化';

  @override
  String get automationTileSubtitle =>
      '自動化によるこのボールトのロック解除・ロック・ファイルのインポート／エクスポートを許可します';

  @override
  String get automationScreenTitle => '自動化（Tasker / MacroDroid）';

  @override
  String get automationUsbUnsupportedMessage => 'USB接続の保管庫では自動化はまだ利用できません。';

  @override
  String get automationThisVaultSectionHeader => 'この保管庫';

  @override
  String get automationAccessLabel => '自動化アクセス';

  @override
  String get automationPasswordSectionHeader => '自動化パスワード';

  @override
  String get automationPasswordStoredHint =>
      '無人実行のUNLOCK_VAULT用にパスワードが保存されています。新しいパスワードを保存すると置き換わり、空で保存すると削除されます。自動化側がブロードキャストでパスワードを送ることもできます。';

  @override
  String get automationPasswordNotStoredHint =>
      '任意です。未保存の場合、自動化はUNLOCK_VAULTのブロードキャストごとにパスワードを送る必要があります。';

  @override
  String get automationNewPasswordFieldLabel => '新しいパスワード';

  @override
  String get automationPasswordFieldLabel => 'パスワード';

  @override
  String get automationClearPasswordButton => '保存済みパスワードを消去';

  @override
  String get automationSavePasswordButton => 'パスワードを保存';

  @override
  String get automationTokenSectionHeader => 'APIトークン';

  @override
  String get automationTokenDescription =>
      '自動化アクセスが有効なすべての保管庫で共通です。ブロードキャストのたびに送り返され、誤ったトークンや未指定のトークンは通知なしに無視されます。';

  @override
  String get automationRegenerateTokenButton => 'トークンを再生成';

  @override
  String get automationRegenerateTokenDialogTitle => 'トークンを再生成しますか？';

  @override
  String get automationRegenerateTokenDialogMessage =>
      '現在のトークンを使うTaskerのプロファイルやMacroDroidのマクロは、更新するまで通知なしに動作しなくなります。';

  @override
  String get automationRegenerateConfirmLabel => '再生成';

  @override
  String get automationTokenRegeneratedMessage => 'トークンを再生成しました。';

  @override
  String get automationRegenerateTokenFailedMessage => 'トークンを再生成できませんでした。';

  @override
  String get automationUpdateSettingsFailedMessage => '自動化の設定を更新できませんでした。';

  @override
  String get automationSavePasswordFailedMessage => '自動化パスワードを保存できませんでした。';

  @override
  String get automationPasswordClearedMessage => '自動化パスワードを消去しました。';

  @override
  String get automationPasswordSavedMessage => '自動化パスワードを保存しました。';

  @override
  String get automationConfigSectionHeader => '設定用文字列';

  @override
  String get automationConfigIntro =>
      '値をタップするとコピーできます。Taskerでは「Send Intent」、MacroDroidでは「Intent」を使い、Intent TypeをBroadcastに設定してください。ActivityやServiceでは「unable to find explicit activity class」で失敗します。';

  @override
  String get automationConfigPackageLabel => 'パッケージ名';

  @override
  String get automationConfigClassLabel => 'レシーバークラス';

  @override
  String get automationConfigVaultUriLabel => 'この保管庫のURI';

  @override
  String get automationConfigActionsSectionHeader => 'ブロードキャストアクション';

  @override
  String get automationActionUnlockLabel => '保管庫のロック解除';

  @override
  String get automationActionLockLabel => '保管庫のロック';

  @override
  String get automationActionImportLabel => 'ファイルをインポート';

  @override
  String get automationActionExportLabel => 'ファイルをエクスポート';

  @override
  String get automationActionWipeLabel => 'ファイルを消去';

  @override
  String get automationActionEmergencyLockLabel => '緊急ロック（レベル1）';

  @override
  String get automationActionEmergencyPurgeLabel => '緊急パージ';

  @override
  String get automationTierOffLabel => 'オフ';

  @override
  String get automationTierOffSubtitle => '自動化はこの保管庫に一切アクセスできません';

  @override
  String get automationTierLifecycleLabel => 'ロック解除／ロックのみ';

  @override
  String get automationTierLifecycleSubtitle => '自動化はこの保管庫のロック解除とロックのみ行えます';

  @override
  String get automationTierFullLabel => 'ロック解除／ロック + ファイルのインポート・エクスポート + 同期';

  @override
  String get automationTierFullSubtitle =>
      'この保管庫のロック解除中は、自動化でフォルダの同期やファイルのインポート・エクスポートも可能です';

  @override
  String get automationTutorialLinkLabel => '手順を追った完全なチュートリアルを読む';

  @override
  String get showHiddenFilesLabel => '隠しファイルを表示';

  @override
  String get showHiddenFilesDesc => 'ドットファイルとシステムフォルダを表示します';

  @override
  String get dontAskAgain => '今後表示しない';

  @override
  String get deleteAfterImportLabel => 'インポート後にファイルを削除';

  @override
  String get deleteAfterImportModeAsk => '毎回確認する';

  @override
  String get deleteAfterImportModeAskSubtitle => 'インポート後に元のファイルを削除するかどうかを確認します';

  @override
  String get deleteAfterImportModeKeep => '元のファイルを保持する（削除しない）';

  @override
  String get deleteAfterImportModeKeepSubtitle => '元のファイルを削除せず、確認もしません';

  @override
  String get deleteAfterImportModeDelete => '元のファイルを自動的に削除する';

  @override
  String get deleteAfterImportModeDeleteSubtitle =>
      'インポート後、デバイスから元のファイルを自動的に削除します';

  @override
  String get deleteAfterImportVaultSettingLabel => 'この保管庫でのインポート後のファイル削除';

  @override
  String get deleteAfterImportInheritGlobal => '全体設定を継承';

  @override
  String deleteAfterImportInheritGlobalSubtitle(String mode) {
    return '全体設定を使用: $mode';
  }

  @override
  String get deleteAfterImportVaultAsk => '毎回確認';

  @override
  String get deleteAfterImportVaultKeep => '常に元のファイルを保持';

  @override
  String get deleteAfterImportVaultDelete => '常に元のファイルを削除';

  @override
  String get wizardBackButton => '戻る';

  @override
  String get wizardNextButton => '次へ';

  @override
  String get wizardStepBasicInfoTitle => '基本情報';

  @override
  String get wizardStepReviewTitle => '確認';

  @override
  String get wizardCreateTypePrompt => '何を作成しますか？';

  @override
  String get wizardChooseFormatPrompt => 'コンテナ形式を選択してください';

  @override
  String get wizardEncryptionDetailsRowTitle => '暗号化の詳細';

  @override
  String get wizardSummaryTitle => '概要';

  @override
  String get wizardSummaryPasswordLabel => 'パスワード';

  @override
  String get wizardPasswordSetValue => '設定済み';

  @override
  String get wizardPasswordNotSetValue => '未設定（キーファイルを使用）';

  @override
  String get wizardSummaryKeyfilesLabel => 'キーファイル';

  @override
  String get wizardSummaryPimDefaultValue => 'デフォルト';

  @override
  String get wizardSummaryPimLabel => 'PIM';

  @override
  String get wizardSummaryDriveLabel => 'USBドライブ';

  @override
  String get sectionKeyStorageIntegration => '鍵の保存とシステムアクセス';

  @override
  String get advancedOptionsTitle => '詳細オプション';

  @override
  String get audioTrackTitle => '音声トラック';

  @override
  String get noAudioTracksAvailable => '利用可能な音声トラックがありません';

  @override
  String trackNumberLabel(int number) {
    return 'トラック $number';
  }

  @override
  String subtitleTrackNumberLabel(int number) {
    return '字幕 $number';
  }

  @override
  String get offLabel => 'オフ';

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
  String get subtitlePositionBottom => '下';

  @override
  String get subtitlePositionLower => '下寄り';

  @override
  String get subtitlePositionCenter => '中央';

  @override
  String get subtitlePositionTop => '上';

  @override
  String get editImageAction => '画像を編集';

  @override
  String get imageEditorUnsupportedFormatMessage => 'この画像形式は編集に対応していません。';

  @override
  String get cropToolLabel => '切り抜き';

  @override
  String get drawToolLabel => '描画';

  @override
  String get textToolLabel => 'テキスト';

  @override
  String get redactToolLabel => '墨消し';

  @override
  String get rotateRightTooltip => '右に回転';

  @override
  String get cropAspectFreeLabel => '自由';

  @override
  String get cropAspectSquareLabel => '正方形';

  @override
  String get cropAspectOriginalLabel => '元の比率';

  @override
  String get resetImageTooltip => '元の画像に戻す';

  @override
  String get resetImageConfirmTitle => '画像をリセットしますか？';

  @override
  String get resetImageConfirmMessage => 'このセッションでのトリミングと描画の変更をすべて破棄します。';

  @override
  String get addTextAnnotationTitle => 'テキストを追加';

  @override
  String get addTextAnnotationHint => '何か入力してください…';

  @override
  String get saveImageSheetTitle => '変更を保存';

  @override
  String get saveAsNewFileOption => '新しいファイルとして保存';

  @override
  String get overwriteOriginalOption => '元のファイルを上書き';

  @override
  String get newFileNameLabel => 'ファイル名';

  @override
  String get imageEditorPngNoteMessage => '編集した画像はPNG形式で保存されます。';

  @override
  String get imageSavedMessage => '画像を保存しました';

  @override
  String imageSaveFailedMessage(String error) {
    return '画像を保存できませんでした：$error';
  }

  @override
  String get advancedRenameButton => '詳細';

  @override
  String get advancedRenameBatchTitle => '一括名前変更';

  @override
  String get advancedRenameRulesTab => 'ルール';

  @override
  String advancedRenamePreviewTab(int count) {
    return 'プレビュー ($count)';
  }

  @override
  String get advancedRenameSearchReplaceTitle => '検索と置換';

  @override
  String get advancedRenameFindTextLabel => '検索するテキスト';

  @override
  String get advancedRenameFindTextHint => '一致させるテキストまたはパターンを入力...';

  @override
  String get advancedRenameReplaceWithLabel => '置換後のテキスト';

  @override
  String get advancedRenameReplaceWithHint => '新しいテキストまたは変数...';

  @override
  String get advancedRenameInsertVariableTooltip => '動的な変数トークンを挿入';

  @override
  String get advancedRenameDateTimeTokens => '日付と時刻のトークン';

  @override
  String advancedRenameStandardDate(String token) {
    return '標準日付 ($token)';
  }

  @override
  String advancedRenameYearFourDigit(String token) {
    return '西暦4桁 ($token)';
  }

  @override
  String advancedRenameMonth(String token) {
    return '月 ($token)';
  }

  @override
  String advancedRenameDayOfMonth(String token) {
    return '日 ($token)';
  }

  @override
  String advancedRenameTime(String token) {
    return '時刻 ($token)';
  }

  @override
  String get advancedRenameDynamicIdentifiers => '動的識別子';

  @override
  String advancedRenameUniqueUuid(String token) {
    return '一意のUUID v4 ($token)';
  }

  @override
  String get advancedRenameRandomAlphanumeric => 'ランダム英数字（8文字）';

  @override
  String get advancedRenameRandomDigits => 'ランダム数字（6桁）';

  @override
  String get advancedRenameEmbeddedCounter => '埋め込みカウンター';

  @override
  String advancedRenamePaddedCounter(String token) {
    return 'ゼロ埋めカウンター ($token)';
  }

  @override
  String get advancedRenameRegex => '正規表現';

  @override
  String get advancedRenameMatchCase => '大文字と小文字を区別';

  @override
  String get advancedRenameAllOccurrences => 'すべての一致箇所';

  @override
  String get advancedRenameScopeFormatting => '適用範囲と書式';

  @override
  String get advancedRenameApplyChangesTo => '変更を適用する対象';

  @override
  String get advancedRenameFilename => 'ファイル名';

  @override
  String get advancedRenameExtension => '拡張子';

  @override
  String get advancedRenameBoth => '両方';

  @override
  String get advancedRenameCaseTransformation => '大文字・小文字の変換';

  @override
  String get advancedRenameNoChange => '変更なし';

  @override
  String get advancedRenameTitleCase => 'タイトルケース';

  @override
  String get advancedRenameCapitalize => '先頭を大文字に';

  @override
  String get advancedRenameSequentialCounter => '連番カウンター';

  @override
  String get advancedRenameCounterDescription => '連番を前または後ろに追加します';

  @override
  String get advancedRenameSuffix => '接尾（末尾）';

  @override
  String get advancedRenamePrefix => '接頭（先頭）';

  @override
  String get advancedRenameStartAt => '開始番号';

  @override
  String get advancedRenameDigits => '桁数';

  @override
  String get advancedRenameDigitsHint => '例：2 (01)';

  @override
  String get advancedRenameSeparator => '区切り文字';

  @override
  String get advancedRenameSeparatorHint => '_ または -';

  @override
  String get advancedRenameLivePreview => 'リアルタイムプレビュー';

  @override
  String get advancedRenameDeselect => '選択を解除';

  @override
  String get advancedRenameSelectAll => 'すべて選択';

  @override
  String get advancedRenameNoFilesSelected => 'ファイルが選択されていません';

  @override
  String get advancedRenameNameConflictDetected => '名前の競合が検出されました';

  @override
  String get advancedRenameCheckPreviewToFix => '修正するにはプレビュータブを確認してください';

  @override
  String get advancedRenameReadyToRename => '名前変更の準備完了';

  @override
  String get advancedRenameErrorsDetected => 'エラーが検出されました';

  @override
  String advancedRenameApply(int count) {
    return '適用 ($count)';
  }

  @override
  String get advancedRenameNameCollisionWithinBatch => 'バッチ内で名前が競合しています。';

  @override
  String get advancedRenameCollidesWithUnselectedFile => '未選択のファイルと競合しています。';

  @override
  String advancedRenameReadyCount(int valid, int total) {
    return '$valid 件が名前変更の準備完了（全 $total 件中）';
  }

  @override
  String advancedRenameReadyOfTotal(int valid, int total) {
    return '$total 件中 $valid 件が準備完了';
  }

  @override
  String advancedRenameRenamedItems(int succeeded, int failed) {
    return '$succeeded 件の名前を変更しました（$failed 件失敗）。';
  }

  @override
  String advancedRenameSuccessfullyRenamed(int count) {
    return '$count 件の名前を正常に変更しました。';
  }

  @override
  String get advancedRenameMonthsFull =>
      '1月|2月|3月|4月|5月|6月|7月|8月|9月|10月|11月|12月';

  @override
  String get advancedRenameMonthsAbbr =>
      '1月|2月|3月|4月|5月|6月|7月|8月|9月|10月|11月|12月';

  @override
  String get advancedRenameDaysFull => '月曜日|火曜日|水曜日|木曜日|金曜日|土曜日|日曜日';

  @override
  String get advancedRenameDaysAbbr => '月|火|水|木|金|土|日';

  @override
  String get advancedRenameResolveConflicts => '適用する前に名前の競合を解決してください';

  @override
  String advancedRenameChangedCount(int changed, int total) {
    return '$total 件中 $changed 件';
  }

  @override
  String get automationKeyfilesPimSectionHeader => 'キーファイルとPIM';

  @override
  String get automationKeyfilesPimDescription =>
      '自動化パスワードと一緒に保存され、UNLOCK_VAULTで同じように使われます。キーファイルや既定以外のPIMが必要なVeraCrypt/LUKS保管庫向けです。';

  @override
  String get automationSavePimButton => 'PIMを保存';

  @override
  String get automationCameraDescription =>
      'この保管庫で自動化がTAKE_PHOTO / START_RECORDING / STOP_RECORDING / START_AUDIO_RECORDING / STOP_AUDIO_RECORDINGを実行できるようにします。フルアクセスでも既定はオフです。写真撮影は画面上の表示が不要なため、別途オプトインが必要です。';

  @override
  String get automationOverlayPermissionTitle => '他のアプリの上に重ねて表示';

  @override
  String get automationPimSavedMessage => 'PIMを保存しました';

  @override
  String get automationActionImportFolderLabel => 'フォルダをインポート';

  @override
  String get automationActionExportFolderLabel => 'フォルダをエクスポート';

  @override
  String get automationActionTakePhotoLabel => '写真を撮る';

  @override
  String get automationActionStartAudioRecordingLabel => '音声録音を開始';

  @override
  String get automationActionStopAudioRecordingLabel => '音声録音を停止';

  @override
  String get filePropertiesSectionHeader => 'ファイルのプロパティ';

  @override
  String get fullPathLabel => 'フルパス';

  @override
  String get modifiedLabel => '更新日時';

  @override
  String get vaultLabel => 'ボールト';

  @override
  String get mediaDimensionsSectionHeader => 'メディアと解像度';

  @override
  String get resolutionLabel => '解像度';

  @override
  String get aspectRatioLabel => 'アスペクト比';

  @override
  String get formatLabel => '形式';

  @override
  String get exifCameraDataSectionHeader => 'EXIF・カメラ情報';

  @override
  String get cameraLabel => 'カメラ';

  @override
  String get lensLabel => 'レンズ';

  @override
  String get dateTakenLabel => '撮影日時';

  @override
  String get shutterSpeedLabel => 'シャッター速度';

  @override
  String get apertureLabel => '絞り';

  @override
  String get isoLabel => 'ISO';

  @override
  String get focalLengthLabel => '焦点距離';

  @override
  String get flashLabel => 'フラッシュ';

  @override
  String get softwareLabel => 'ソフトウェア';

  @override
  String get gpsLocationLabel => 'GPS位置情報';

  @override
  String get integrityChecksumSectionHeader => '整合性とチェックサム';

  @override
  String get computingHashMessage => 'ハッシュを計算中…';

  @override
  String get copyDiagnosticsButton => '診断情報をコピー';

  @override
  String get hwAcceleratedBadge => 'ハードウェア支援';

  @override
  String get swDecoderBadge => 'ソフトウェアデコーダー';

  @override
  String get videoDecoderHardwareSection => '動画デコーダーとハードウェア';

  @override
  String get decoderNameLabel => 'デコーダー名';

  @override
  String get accelerationLabel => 'アクセラレーション';

  @override
  String get hardwareGpuDirect => 'ハードウェア（GPUダイレクト）';

  @override
  String get softwareCpuFallback => 'ソフトウェア（CPUフォールバック）';

  @override
  String get unknownValue => '不明';

  @override
  String get framerateLabel => 'フレームレート';

  @override
  String get variableOrUnknown => '可変／不明';

  @override
  String get videoCodecLabel => '動画コーデック';

  @override
  String get autoDetected => '自動検出';

  @override
  String get colorFormatLabel => 'カラーフォーマット';

  @override
  String get initLatencyLabel => '初期化レイテンシ';

  @override
  String get audioEngineSection => 'オーディオエンジン';

  @override
  String get audioDecoderLabel => '音声デコーダー';

  @override
  String get audioCodecLabel => '音声コーデック';

  @override
  String get pipelineHealthSection => 'パイプラインと状態';

  @override
  String get playbackStateLabel => '再生状態';

  @override
  String get decryptedBufferLabel => '復号済みバッファー';

  @override
  String secondsCached(String seconds) {
    return '$seconds 秒キャッシュ済み';
  }

  @override
  String get droppedFramesLabel => 'ドロップフレーム';

  @override
  String nFrames(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count フレーム',
    );
    return '$_temp0';
  }

  @override
  String get sourceStorageLabel => 'ソースストレージ';

  @override
  String directJniStreamSource(int volId) {
    return '直接C++ JNIストリーム（volId=$volId）';
  }

  @override
  String get filesTabLabel => 'ファイル';

  @override
  String get filesPermissionMessage => 'デバイス上のファイルを閲覧するにはアクセスを許可してください。';

  @override
  String get filesEmptyMessage => 'このフォルダは空です。';

  @override
  String get filesDeleteFailed => '削除できませんでした';

  @override
  String get toolHeaderBackupTitle => 'ヘッダーのバックアップ';

  @override
  String get toolHeaderBackupSubtitle => 'コンテナヘッダーと保管庫設定のバックアップまたは復元';

  @override
  String get headerBackupModeExport => 'バックアップを保存';

  @override
  String get headerBackupModeRestore => 'バックアップを復元';

  @override
  String get headerBackupPickExportTarget => 'バックアップする対象を選択してください。';

  @override
  String get headerBackupPickRestoreTarget => 'バックアップを復元する対象を選択してください。';

  @override
  String get headerBackupTargetContainerSubtitle => 'VeraCrypt、LUKS1、またはLUKS2';

  @override
  String get headerBackupTargetFolderSubtitle =>
      'gocryptfs、CryFS、またはCryptomator';

  @override
  String get headerBackupExportInfoBanner =>
      'コンテナのヘッダーには鍵情報が含まれています。不良セクターや書き込み失敗などで失われると、データ領域が無傷でも復元できません。フォルダ保管庫では、ルートにある小さな設定ファイルが同じ役割を持ちます。バックアップはコンテナとは別の場所に保管してください。';

  @override
  String get headerBackupRestoreInfoBanner =>
      '復元すると、対象のヘッダー（または設定ファイル）がバックアップで上書きされます。バックアップはこの形式として事前に検証されますが、対象が正しいか確認してください。';

  @override
  String headerBackupUnhealthyExportWarning(String diagnosis) {
    return 'このコンテナは正常ではありません（$diagnosis）。バックアップにも同じ問題が含まれます。先に「確認と修復」を実行するか、これが唯一の機会ならそのままバックアップしてください。';
  }

  @override
  String get headerBackupBackUpAnyway => 'とにかくバックアップ';

  @override
  String get headerBackupExportHeader => 'ヘッダーをエクスポート';

  @override
  String get headerBackupSavedBanner => 'バックアップを保存しました。コンテナとは別の場所に保管してください。';

  @override
  String get headerBackupSaveBackupFile => 'バックアップファイルを保存';

  @override
  String get headerBackupPickBackupFile => 'バックアップファイルを選択';

  @override
  String get headerBackupMismatchFolderVaultError =>
      'このバックアップはフォルダ保管庫用ですが、対象はコンテナファイルです。';

  @override
  String get headerBackupMismatchContainerFileError =>
      'このバックアップはコンテナファイル用ですが、対象はフォルダ保管庫です。';

  @override
  String get headerBackupRestoredSuccess => 'ヘッダーを復元しました。';

  @override
  String get headerBackupRestore => '復元';

  @override
  String headerBackupBackedUpAt(String date) {
    return 'バックアップ日時: $date';
  }

  @override
  String get headerBackupLogIdle => 'コンソールログの出力は待機状態です...';

  @override
  String get compositeCreateScreenTitle => '複合コンテナの作成';

  @override
  String get compositeProcessingStatus => '処理中…';

  @override
  String compositeCarrierFilesCountHeader(int count) {
    return 'キャリアファイル ($count)';
  }

  @override
  String get compositeAddCarrierFilesTitle => 'キャリアファイルを追加';

  @override
  String get compositeAddCarrierFilesSubtitle => '画像、動画、音声、またはドキュメントを選択';

  @override
  String get compositeBrowseButtonLabel => '参照';

  @override
  String compositeCarrierAllocatableSubtitle(String format, String size) {
    return '$format • 割り当て可能: $size';
  }

  @override
  String get compositeCarrierAnalyzingStatus => '解析中…';

  @override
  String get compositeTotalUsableCapacityHeader => '合計使用可能容量';

  @override
  String compositeCapacityDistributedSubtitle(int count) {
    return '$count 個のファイルに分散 (512B セクタにアライメント)';
  }

  @override
  String get compositePimFieldLabel => 'PIM (Personal Iteration Multiplier)';

  @override
  String get compositeRememberContainerTitle => 'このコンテナを記憶';

  @override
  String get compositeRememberContainerSubtitle =>
      'ダッシュボードにピン留めすると、これらのファイルを選び直す必要がなくなります。リンクされたファイルの情報は、このデバイス上に暗号化して保存されます。';

  @override
  String get compositeEncryptionAndFilesystemHeader => '暗号化とファイルシステム';

  @override
  String get compositeEncryptionAlgorithmLabel => '暗号化アルゴリズム';

  @override
  String get compositeHashAlgorithmLabel => 'ハッシュアルゴリズム (KDF)';

  @override
  String get compositeFilesystemTypeLabel => 'ファイルシステムの種類';

  @override
  String get compositeQuickFormatTitle => 'クイックフォーマット';

  @override
  String get compositeQuickFormatSubtitle => 'キャリアの割り当て領域のゼロ埋めをスキップ';

  @override
  String get compositeCreateContainerButton => 'コンテナを作成';

  @override
  String get compositeCreateSuccessMessage => '複合コンテナが正常に作成されました！';

  @override
  String compositeDefaultContainerName(int count) {
    return '複合コンテナ ($count 個のファイル)';
  }

  @override
  String get compositeAlreadyHaveUnlockPrompt =>
      'すでに複合コンテナをお持ちですか？ ロック解除してマウント';

  @override
  String compositeBadgeMultipleCarriers(int count) {
    return '複合 ($count 個のキャリア)';
  }

  @override
  String get compositeBadgeSingleCarrier => '複合キャリア (1個選択)';

  @override
  String get compositeBadgeDefault => '複合コンテナ';

  @override
  String get compositeSingleCarrierWarningBanner =>
      'コンポジットキャリアを検出しました。ロック解除にはすべてのキャリアファイルが必要です。';

  @override
  String get compositeCarriersMissingTitle => '複合キャリアが見つかりません';

  @override
  String get compositeCarriersMissingExplanation =>
      '1つ以上のキャリアファイルが移動されたか、アクセスできません。';

  @override
  String get compositeRelocateCarriersButton => 'キャリアファイルを再指定';

  @override
  String get generateStrongPasswordTooltip => '強力なパスワードを生成';

  @override
  String get cryfsBlockSizeDefaultLabel => '32 KiB (デフォルト)';

  @override
  String get hiddenVolumeConfiguredInNextStepNotice =>
      '隠しボリュームの設定は次のステップで行います。';

  @override
  String get hiddenVolumeExplanationBanner =>
      '隠しボリュームは外部ボリュームの空き領域に作成されます。パスワードとキーファイルは外部ボリュームと異なるものにする必要があります。';

  @override
  String get hiddenVolumeCredentialsSectionHeader => '隠しボリュームの認証情報';

  @override
  String get hiddenVolumeSizeAndFormatSectionHeader => '隠しボリュームのサイズとフォーマット';

  @override
  String get shareSheetIntegrationTitle => '共有シートとの連携';

  @override
  String get shareSheetIntegrationSubtitle =>
      '他のアプリからAndroidの共有メニュー経由で保管庫にファイルを共有できるようにします。';

  @override
  String get shareSheetIntegrationUpdateErrorMessage => '共有シート連携を更新できませんでした。';

  @override
  String get autoLockOnShareImportTitle => '共有インポート後の自動ロック';

  @override
  String get autoLockOnShareImportSubtitle =>
      '共有ファイルのインポートのためだけにロック解除した保管庫を、再びロックします';

  @override
  String get shareImportExpiredMessage => 'インポートするものがありません。共有リクエストが期限切れになりました。';

  @override
  String get sharedFileDefaultDisplayName => '共有ファイル';

  @override
  String importingSharedFilesMessage(int count, String destination) {
    return '$count 個のファイルを $destination にインポート中';
  }

  @override
  String sharedFileSavedMessage(int count, String destination) {
    return '$count 個のファイルを $destination に保存しました';
  }

  @override
  String get sharedFileSaveFailedMessage => '共有ファイルを保存できませんでした。';

  @override
  String get saveToVaultTitle => '保管庫に保存';

  @override
  String get noVaultsAvailableAddFromDashboardPrompt =>
      '保管庫がまだありません。最初にダッシュボードから追加してください。';

  @override
  String get vaultStatusUnlocked => 'ロック解除済み';

  @override
  String get vaultStatusLocked => 'ロック中';

  @override
  String get compositeCarrierGrowthSectionHeader => '秘匿性と容量';

  @override
  String get compositeCarrierGrowthSliderTitle => 'キャリアファイルのサイズ増加';

  @override
  String compositeCarrierGrowthPercentLabel(int percent) {
    return 'ファイルごとに +$percent%';
  }

  @override
  String get compositeCarrierGrowthUltraStealthDesc =>
      '超ステルス（約5%）: ファイルサイズはほとんど増加しません。カメラセンサーの自然なばらつきと完全に区別がつきません。';

  @override
  String get compositeCarrierGrowthRecommendedDesc =>
      '推奨（約10%）: 秘匿性と実用的な保管庫容量のバランスを取ります。';

  @override
  String get compositeCarrierGrowthHighCapacityDesc =>
      '大容量（約20%以上）: 保管庫の容量を最大化しますが、キャリアファイルのサイズ増加が目立ちます。';

  @override
  String get emergencyPanicTitle => '緊急パニック & 強要対策';

  @override
  String get emergencyPanicSubtitle => 'パニックトリガー、クイック設定タイル、PanicKit、強要解除';

  @override
  String get sectionPanicTiers => 'パニック消去レベル';

  @override
  String get panicTierSessionLabel => 'レベル 1: セッション消去';

  @override
  String get panicTierSessionSubtitle => '保管庫をアンマウントし、メモリをゼロ化し、保存済みパスワードを消去します';

  @override
  String get panicTierCredentialLabel => 'レベル 2: 認証情報消去';

  @override
  String get panicTierCredentialSubtitle =>
      '保管庫リストを消去し、マスターロックと設定をリセットし、Keystoreを消去します';

  @override
  String get panicTierNuclearLabel => 'レベル 3: 完全消去 (Nuclear Wipe)';

  @override
  String get panicTierNuclearSubtitle => 'アプリのストレージ全体をゼロで埋めて破棄し、アンインストールを要求します';

  @override
  String get panicQuickTileTitle => 'クイック設定タイル';

  @override
  String get panicQuickTileSubtitle => '設定されたパニックレベルを即座に実行するクイック設定タイルを有効化';

  @override
  String get triggerPanicNowTitle => '今すぐパニックを実行';

  @override
  String get triggerPanicNowSubtitle => '設定されているパニック消去レベルを直ちに実行します';

  @override
  String get triggerPanicConfirmTitle => '緊急パニックを実行しますか？';

  @override
  String triggerPanicConfirmMessage(String tier) {
    return '$tierを直ちに実行します。このレベルに応じて、開いているコンテナと認証情報が消去されます。';
  }

  @override
  String get triggerPanicButton => 'パニックを実行';

  @override
  String get sectionPanicBootTrigger => '再起動時に消去';

  @override
  String get panicBootTriggerLevelLabel => '再起動時に実行するレベル';

  @override
  String get panicBootTriggerArmTitle => '次回の起動に備える';

  @override
  String panicBootTriggerArmedSubtitle(Object tier) {
    return '有効 — 次回の起動時に$tierが実行され、その後解除されます';
  }

  @override
  String get panicBootTriggerDisarmedSubtitle => 'オフ — デバイスは通常通り再起動します';

  @override
  String get panicBootTriggerConfirmTitle => '再起動時のワイプを準備しますか？';

  @override
  String panicBootTriggerConfirmMessage(Object tier) {
    return '次回の起動時（通常の再起動や自動更新を含む）、アプリを開く前に$tierが自動的に実行されます。1回実行されると解除されます。';
  }

  @override
  String get panicBootTriggerArmButton => '準備する';

  @override
  String get panicBootTriggerArmedSuccessMessage => '起動トリガーを準備しました';

  @override
  String get panicBootTriggerDisarmedSuccessMessage => '起動トリガーを解除しました';

  @override
  String get sectionPanicKit => 'PanicKit レスポンダー';

  @override
  String get panicKitEnableSubtitle =>
      'ペアリング済みのパニックアプリ（Ripple、Wastedなど）によるパニックの実行を許可';

  @override
  String get panicKitEnforcePairingTitle => 'アプリのペアリングを強制';

  @override
  String get panicKitEnforcePairingSubtitle =>
      'トリガーのたびにパッケージの識別情報と証明書のSHA-256ダイジェストを検証します';

  @override
  String get panicKitPairedAppLabel => 'ペアリング済みトリガーアプリ';

  @override
  String get panicKitNoAppPaired => 'ペアリングされたアプリはありません';

  @override
  String get panicKitUnpairButton => 'ペアリング解除';

  @override
  String get panicKitUnpairSuccess => 'PanicKitトリガーのペアリングを解除しました';

  @override
  String get sectionDuressUnlock => 'マスターロック強要解除';

  @override
  String get duressPasswordTitle => '強要用パスワード';

  @override
  String get duressPasswordConfiguredSubtitle =>
      '有効 — ロック画面でこのパスワードを入力すると強要アクションが実行されます';

  @override
  String get duressPasswordNotConfiguredSubtitle =>
      'ロック画面で緊急アクションを発動するための別のパスワードを設定';

  @override
  String get removeDuressPasswordButton => '強要用パスワードを削除';

  @override
  String get duressPasswordSetSuccess => '強要用パスワードを設定しました';

  @override
  String get duressPasswordRemovedSuccess => '強要用パスワードを削除しました';

  @override
  String get duressPinConfiguredTitle => '強要用PIN';

  @override
  String get duressPinConfiguredSubtitle =>
      '有効 — キーパッドでこのPINを入力すると強要アクションが実行されます';

  @override
  String get duressPinNotConfiguredSubtitle => 'キーパッドで緊急アクションを発動するための別のPINを設定';

  @override
  String get removeDuressPinButton => '強要用PINを削除';

  @override
  String get duressPinSetSuccess => '強要用PINを設定しました';

  @override
  String get duressPinRemovedSuccess => '強要用PINを削除しました';

  @override
  String get duressPatternTitle => '強要用パターン';

  @override
  String get duressPatternConfiguredSubtitle =>
      '有効 — このパターンを描画すると強要アクションが実行されます';

  @override
  String get duressPatternNotConfiguredSubtitle =>
      'ロック画面で緊急アクションを発動するための別のパターンを設定';

  @override
  String get removeDuressPatternButton => '強要用パターンを削除';

  @override
  String get duressPatternSetSuccess => '強要用パターンを設定しました';

  @override
  String get duressPatternRemovedSuccess => '強要用パターンを削除しました';

  @override
  String get duressMatchesMasterPasswordError => 'デュレスパスワードはマスターパスワードと一致できません';

  @override
  String get duressMatchesMasterPinError => 'マスターPINと一致できません';

  @override
  String get duressMatchesMasterPatternError => 'マスターパターンと一致できません';

  @override
  String get masterMatchesDuressPasswordError => 'マスターパスワードはデュレスパスワードと一致できません';

  @override
  String get masterMatchesDuressPinError => 'デュレスPINと一致できません';

  @override
  String get masterMatchesDuressPatternError => 'デュレスパターンと一致できません';

  @override
  String get toolCompositeContainerTitle => 'コンポジットコンテナ';

  @override
  String get toolCompositeContainerSubtitle =>
      '複数のメディアファイルにまたがって暗号化保管庫を埋め込みマウント';

  @override
  String get compositePasswordChangeNotSupportedMessage =>
      'コンポジットコンテナのパスワード変更はサポートされていません';

  @override
  String get compositeNoCarrierFilesFoundError => 'コンポジットコンテナのキャリアファイルが見つかりません';

  @override
  String get compositeIncorrectCredentialsOrCarrierMismatchError =>
      '認証情報が正しくないか、キャリアファイルの組み合わせが一致しません';

  @override
  String get incorrectCredentialsOrInvalidContainer => '認証情報が正しくないか、無効なコンテナです';

  @override
  String get repairTargetFolderVaultOption => 'フォルダ保管庫';

  @override
  String get repairTargetFolderVaultSubtitle =>
      'gocryptfs、CryFS、または Cryptomator';

  @override
  String get repairFolderVaultHealthyDeepScan =>
      '問題は見つかりませんでした -- 全ファイルのコンテンツが検証されました。';

  @override
  String get repairFolderVaultHealthyStructureOnly =>
      '構造上の問題はありません。ファイルの内容も検証するには、パスワードを使って詳細スキャンを実行してください。';

  @override
  String repairFolderVaultIssuesCount(num count) {
    return '$count 個の問題が見つかりました';
  }

  @override
  String get repairFolderVaultStructureOnlySuffix =>
      ' (構造のみ -- 完全な内容検証にはディープスキャンを実行してください)';

  @override
  String get repairDeepScanWithPasswordButton => 'パスワードでディープスキャン';

  @override
  String repairFolderVaultSummary(
    Object fixed,
    Object recovered,
    Object removed,
  ) {
    return '修復の概要: $fixed 件修正、$recovered 件を /LOST+FOUND に復元、$removed 件クリーンアップ。';
  }

  @override
  String get repairAndRecoverVaultButton => '保管庫の修復と復元';

  @override
  String get repairScanAgainButton => '再スキャン';

  @override
  String panicPurgeCompletedMessage(Object count) {
    return 'パニックパージ完了 ($count 個ロック)。';
  }

  @override
  String get usbPermissionRequiredError => 'USB 権限が必要です';

  @override
  String get logcatScrollToBottomTooltip => '一番下までスクロール';

  @override
  String logcatLinesCount(num count) {
    return '$count 行';
  }

  @override
  String get compositeSpaceTooSmallError => '割り当て可能スペースが小さすぎます (最低 300 KB 必要)';

  @override
  String get compositeInitializingStatusMessage =>
      'コンポジット VeraCrypt ボリュームを初期化中…';

  @override
  String get compositeCreationFailedError => 'コンポジットコンテナの作成に失敗しました';

  @override
  String get compositeSelectCarriersFirstError => '最初にキャリアファイルを選択してください';

  @override
  String get compositePasswordOrKeyfileRequiredError => 'パスワードまたはキーファイルが必要です';

  @override
  String get compositeMountingStatusMessage => 'コンポジットボリュームをマウント中…';

  @override
  String get compositeAuthFailedOrCarrierMismatchError =>
      '認証に失敗したか、キャリアファイルの組み合わせが一致しません';

  @override
  String get layoutModeColumnedList => 'カラム形式リスト';

  @override
  String get longFileNameDisplayLabel => '長いファイル名の表示';

  @override
  String get longFileNameEllipsizeStartLabel => '先頭を省略';

  @override
  String get longFileNameEllipsizeStartDesc =>
      '長い名前の先頭を省略します。末尾と拡張子は表示されたままです。';

  @override
  String get longFileNameEllipsizeMiddleLabel => '中間を省略';

  @override
  String get longFileNameEllipsizeMiddleDesc =>
      '長い名前の中間を省略します。先頭と拡張子は表示されたままです。';

  @override
  String get longFileNameEllipsizeEndLabel => '末尾を省略';

  @override
  String get longFileNameEllipsizeEndDesc => '長い名前の末尾を省略します。先頭は表示されたままです。';

  @override
  String get longFileNameMarqueeLabel => 'スクロール (マーキー)';

  @override
  String get longFileNameMarqueeDesc => '名前全体を左右にスクロールして表示します。';

  @override
  String get showItemActionsMenuLabel => '項目の3点リーダーメニューを表示';

  @override
  String get showItemActionsMenuDesc =>
      'リスト、グリッド、メイソンリー表示で、ファイルとフォルダーに3点メニューを表示';

  @override
  String get gridAspectRatioLabel => 'グリッドのアスペクト比';

  @override
  String get gridAspectSquareLabel => '1:1 (正方形)';

  @override
  String get gridAspectLandscapeLabel => '16:9 (横長)';

  @override
  String get gridAspectPortraitLabel => '9:16 (縦長)';

  @override
  String get autoHideAppBarLabel => 'スクロール時にアプリバーを自動非表示';

  @override
  String get autoHideAppBarDesc => '下にスクロールすると上部バーを非表示にします';

  @override
  String get autoHideToolbarLabel => 'スクロール時にツールバーを自動で隠す';

  @override
  String get autoHideToolbarDesc => '下にスクロールすると下部ツールバーを非表示にします';

  @override
  String get autoHideBreadcrumbBarLabel => 'スクロール時にパンくずバーを自動で隠す';

  @override
  String get autoHideBreadcrumbBarDesc => '下にスクロールするとパスバーを非表示にします';

  @override
  String get useFabForToolbarLabel => 'ツールバーにフローティングボタンを使用';

  @override
  String get useFabForToolbarDesc => '下部バーをフローティングボタンに置き換えます';

  @override
  String get bottomSelectionBarLabel => '選択バーを下部に表示';

  @override
  String get bottomSelectionBarDesc => '選択ツールバーを上部ではなく下部に表示';

  @override
  String get clipboardFabTapToPaste => 'タップで貼り付け、長押しで詳細';

  @override
  String get storageLocationsTitle => 'ストレージの場所';

  @override
  String get addStorageLocationTitle => 'ストレージの場所を追加';

  @override
  String get renameStorageLocationTitle => '場所の名前を変更';

  @override
  String get removeStorageLocationTitle => '場所を削除';

  @override
  String removeStorageLocationConfirm(String name) {
    return 'ストレージの場所から「$name」を削除しますか？ファイルは削除されません。';
  }

  @override
  String get storageLocationSelfReferenceError =>
      'これはアプリ自身の保管庫ストレージのため、外部の場所として追加できません。保管庫の一覧から開いてください。';

  @override
  String get internalStorageSubtitle => '内部ストレージ';

  @override
  String get mediaViewerActionPlayPause => '再生 / 一時停止';

  @override
  String get mediaViewerActionPlaybackMode => '再生モード';

  @override
  String get mediaViewerActionBookmark => 'ブックマーク';

  @override
  String get mediaViewerActionDiagnostics => '診断';

  @override
  String get mediaViewerCustomizeControls => 'コントロールをカスタマイズ...';

  @override
  String get mediaPlayerControlsTitle => 'メディアプレーヤーの操作設定';

  @override
  String get resumePlaybackTitle => '再生を再開';

  @override
  String get resumePlaybackAskEveryTime => '毎回確認';

  @override
  String get resumePlaybackNever => 'しない';

  @override
  String get resumePlaybackAlways => '常に';

  @override
  String get resumePlaybackPromptTitle => '再生を再開しますか？';

  @override
  String resumePlaybackPromptMessage(String position) {
    return '$position から再開しますか？';
  }

  @override
  String get resumePlaybackStartOver => '最初から';

  @override
  String get resumePlaybackResume => '再開';

  @override
  String get pictureInPictureTitle => '自動ピクチャーインピクチャー';

  @override
  String get pictureInPictureAction => 'ピクチャーインピクチャー';

  @override
  String get mediaViewerActionLockControls => '操作をロック';

  @override
  String get mediaViewerHoldToUnlock => '長押しでロック解除';

  @override
  String get keepAudioPlayingTitle => '閉じた後も音声を再生し続ける';

  @override
  String get mediaControlsResetSuccess => 'メディア操作設定をデフォルトに戻しました';

  @override
  String get playbackAndDisplayHeader => '再生と表示';

  @override
  String get showProgressBarTitle => 'プログレスバー（シークバー）を表示';

  @override
  String get scrubPreviewStyleTitle => 'シーク時のプレビュー表示';

  @override
  String get scrubPreviewMiniBoxLabel => 'ミニボックス';

  @override
  String get scrubPreviewMiniBoxDesc => 'シークバーの上に小さなサムネイルを表示';

  @override
  String get scrubPreviewFullscreenLabel => '全画面';

  @override
  String get scrubPreviewFullscreenDesc => 'シークバーのドラッグ中、大きなフレームを画面全体に表示';

  @override
  String get showTransportControlsOnPhotosTitle => '写真に再生コントロールを表示';

  @override
  String get statusBadgeTitle => 'ステータスバッジ';

  @override
  String get statusBadgeSubtitle => 'スライドショーの再生中にカウントダウンを表示';

  @override
  String get topBarActionsHeader => 'トップバーのアクション';

  @override
  String get topBarActionsEmptyHint => 'アクションをここにドラッグしてトップバーに固定';

  @override
  String get bottomDockActionsHeader => 'ボトムドックのアクション';

  @override
  String get bottomDockActionsEmptyHint => 'アクションをここにドラッグしてボトムドックに固定';

  @override
  String get moreMenuActionsHeader => 'その他メニュー（•••）のアクション';

  @override
  String get moreMenuActionsEmptyHint => 'アクションをここにドラッグしてトップバーのドロップダウンに追加';

  @override
  String get advancedSettingsActionsHeader => '詳細設定アクション（オーバーフロー）';

  @override
  String get advancedSettingsActionsEmptyHint => 'アクションをここにドラッグして詳細設定シートに追加';

  @override
  String get moveToAdvancedSettingsTooltip => '詳細設定に移動';

  @override
  String get vaultsSectionTitle => '保管庫';

  @override
  String get lockVaultTooltip => '保管庫をロック';

  @override
  String get lockAllVaultsTitle => 'すべてロック';

  @override
  String get contentsLabel => 'コンテンツ';

  @override
  String get totalSizeLabel => '合計サイズ';

  @override
  String folderItemCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count個の項目',
      zero: '空',
    );
    return '$_temp0';
  }

  @override
  String get calculatingFolderStats => '計算中…';

  @override
  String get videoGesturesHeader => '動画のジェスチャーとズーム';

  @override
  String get swipeToSeekTitle => 'スワイプでシーク';

  @override
  String get swipeToDismissTitle => 'スワイプで閉じる';

  @override
  String get edgeSwipeBrightnessTitle => '明るさスワイプジェスチャー';

  @override
  String get edgeSwipeBrightnessSubtitle => '左端近くをスワイプして画面の明るさを調整します';

  @override
  String get edgeSwipeVolumeTitle => '音量スワイプジェスチャー';

  @override
  String get edgeSwipeVolumeSubtitle => '右端近くをスワイプして音量を調整します';

  @override
  String get edgeSwipeHudTitle => 'ジェスチャーインジケーターを表示';

  @override
  String get edgeSwipeWidthTitle => 'エッジゾーンの幅';

  @override
  String get pinchZoomOutTitle => 'ズームアウトを許可';

  @override
  String get minZoomTitle => '最小ズームレベル';

  @override
  String get holdSpeedMultiplierTitle => '長押し早送り速度';

  @override
  String get defaultAspectRatioTitle => 'デフォルトのアスペクト比';

  @override
  String get aspectRatioModeLabel => 'アスペクト比';

  @override
  String get aspectRatioBestFit => '最適表示';

  @override
  String get aspectRatioFill => '画面いっぱいに表示';

  @override
  String get aspectRatio16x9 => '16:9';

  @override
  String get aspectRatio4x3 => '4:3';

  @override
  String get aspectRatioCentre => '中央表示';

  @override
  String get autoSyncMenuAction => '自動同期…';

  @override
  String get autoSyncSheetTitle => '自動同期';

  @override
  String get autoSyncSheetIntro =>
      'このフォルダと別のフォルダを同期した状態に保ちます。両側で変更されたファイルは、別の設定をしない限り両方のバージョンが残ります。';

  @override
  String get autoSyncTargetSection => '同期先';

  @override
  String get autoSyncChooseFolder => 'フォルダを選択';

  @override
  String get autoSyncTargetNotSetHere =>
      'このルールは別のデバイスで設定されました。ここで使用するフォルダを選んでください。';

  @override
  String get autoSyncPickerSideLabel => '同期先';

  @override
  String get autoSyncDirectionSection => '方向';

  @override
  String get autoSyncDirectionTwoWay => '双方向';

  @override
  String get autoSyncDirectionTwoWayHint => 'どちらか一方の変更がもう一方にコピーされます。';

  @override
  String get autoSyncDirectionVaultToTarget => '保管庫からフォルダへ';

  @override
  String get autoSyncDirectionVaultToTargetHint =>
      'バックアップ: フォルダは保管庫に追従します。フォルダ側の変更は書き戻されません。';

  @override
  String get autoSyncDirectionTargetToVault => 'フォルダから保管庫へ';

  @override
  String get autoSyncDirectionTargetToVaultHint =>
      'インポート: 保管庫はフォルダに追従します。保管庫側の変更は書き戻されません。';

  @override
  String get autoSyncConflictSection => '両側でファイルが変更された場合';

  @override
  String get autoSyncConflictKeepBoth => '両方のバージョンを保持';

  @override
  String get autoSyncConflictKeepBothHint => 'もう一方のバージョンは、名前を変えたコピーとして両側に残ります。';

  @override
  String get autoSyncConflictKeepNewer => '新しい方を保持';

  @override
  String get autoSyncConflictKeepNewerHint => 'どちらが新しいか判断できない場合は両方を保持します。';

  @override
  String get autoSyncConflictVaultWins => '保管庫側を優先';

  @override
  String get autoSyncConflictVaultWinsHint => 'フォルダ側のバージョンは置き換えられます。';

  @override
  String get autoSyncConflictTargetWins => 'フォルダ側を優先';

  @override
  String get autoSyncConflictTargetWinsHint => '保管庫側のバージョンは置き換えられます。';

  @override
  String get autoSyncOptionsSection => 'オプション';

  @override
  String get autoSyncOnUnlockTitle => '保管庫のロック解除時に同期';

  @override
  String get autoSyncLiveTitle => 'ロック解除中は同期を維持';

  @override
  String get autoSyncLiveSubtitle =>
      '保管庫が開いている間、定期的に変更を確認します。すべての変更がすぐに検出されるわけではありません。';

  @override
  String get autoSyncDeleteTitle => '削除も反映';

  @override
  String get autoSyncDeleteSubtitle =>
      '片側で削除したファイルはもう一方でも削除されます。フォルダが予期せず空に見える場合、削除は一時停止されます。';

  @override
  String get autoSyncDeleteSourceAfterImportTitle => 'インポート後に元のファイルを削除';

  @override
  String get autoSyncDeleteSourceAfterImportSubtitle =>
      'フォルダから保管庫への同期のみ。保管庫へのコピーが確定し、SHA-256が一致した後に元ファイルを削除します。';

  @override
  String get autoSyncIgnoreLabel => '一致するファイルとフォルダーを除外';

  @override
  String get autoSyncIgnoreHelper =>
      '1行に1パターン。*.tmp はどこにある名前にも一致し、node_modules はどこにあってもそのフォルダを除外し、Projects/old は同期ルートからのそのパスを除外します。';

  @override
  String get autoSyncNeverSynced => 'まだ同期されていません';

  @override
  String autoSyncLastSynced(String time) {
    return '最終同期: $time';
  }

  @override
  String autoSyncReportSummary(int copied, int deleted, int kept) {
    return 'コピー $copied 件 · 削除 $deleted 件 · 競合を保持 $kept 件';
  }

  @override
  String autoSyncReportFailed(int count) {
    return '同期できなかったファイル: $count';
  }

  @override
  String get autoSyncReportDeletionsPaused =>
      '削除を一時停止しました。フォルダが予期せず空に見えたか、削除対象のファイルが多すぎました。';

  @override
  String get autoSyncReportIncomplete =>
      'フォルダの一部を読み取れなかったため、それらのファイルには手を付けていません。';

  @override
  String get autoSyncSyncNow => '今すぐ同期';

  @override
  String get autoSyncRemove => '自動同期を解除';

  @override
  String get autoSyncRemoveTitle => '自動同期を解除しますか?';

  @override
  String get autoSyncRemoveMessage => 'このフォルダの同期は停止します。両方のフォルダのファイルはそのまま残ります。';

  @override
  String get autoSyncSaved => '自動同期を保存しました';

  @override
  String get autoSyncStarted => '同期を開始しました';

  @override
  String get autoSyncRemoved => '自動同期を解除しました';

  @override
  String get autoSyncSaveFailed => '自動同期の設定を保存できませんでした';

  @override
  String get autoSyncUnavailable => '現在、この保管庫では同期を利用できません。';

  @override
  String get autoSyncProblemNoTarget => '同期するフォルダを選択してください。';

  @override
  String get autoSyncProblemOverlapsTarget =>
      '同期先フォルダは、このフォルダの内側にも外側（親）にも設定できません。';

  @override
  String get autoSyncProblemOverlapsOtherRule =>
      'このフォルダ、またはその上位や内側のフォルダには、すでに自動同期が設定されています。';

  @override
  String get autoSyncProblemTargetIsVault =>
      'このフォルダには保管庫の暗号化データが入っています。その保管庫のロックを解除し、保管庫の一覧から選んでください。';

  @override
  String get autoSyncReadOnlyNotice => 'この保管庫は読み取り専用のため、自動同期を保存できません。';

  @override
  String get autoSyncConfigUnreadable => 'この保管庫の自動同期の設定を読み取れませんでした。';

  @override
  String autoSyncBannerRunning(String target, int done, int total) {
    return '$target と同期中 · $done/$total';
  }

  @override
  String get autoSyncBannerAttention =>
      '一部のフォルダが完全には同期されませんでした。詳細はフォルダの自動同期設定で確認してください。';

  @override
  String autoSyncAttentionOne(String folder) {
    return '$folder は完全には同期されませんでした';
  }

  @override
  String autoSyncAttentionMany(int count) {
    return '完全には同期されていないフォルダ: $count';
  }

  @override
  String get autoSyncReviewAction => '確認';

  @override
  String get autoSyncNotificationTitle => 'フォルダを同期中';

  @override
  String autoSyncNotificationProgress(int done, int total) {
    return '$done/$total ファイル';
  }

  @override
  String get quickCaptureSettingsTitle => 'クイックキャプチャ';

  @override
  String get quickCaptureSettingsSubtitle =>
      '保管庫へ直接キャプチャするためのクイック設定タイルとホーム画面のショートカット';

  @override
  String get quickCaptureTileToggleSubtitle =>
      'クイック設定から直接カメラを開き、PINやパターンは求めません。保存前に、保管庫の選択とロック解除は必要です。';

  @override
  String get quickCaptureAddShortcutTitle => 'ホーム画面に追加';

  @override
  String get quickCaptureAddShortcutSubtitle =>
      'ランチャーが対応していれば、クイックキャプチャのアイコンをホーム画面に固定します';

  @override
  String get quickCaptureShortcutRequestedMessage => 'リクエストしました。ホーム画面を確認してください';

  @override
  String get quickCaptureShortcutUnsupportedMessage =>
      'お使いのランチャーはショートカットの固定に対応していません';

  @override
  String quickCaptureSavedToast(String name, String destination) {
    return '$nameを$destinationに保存しました';
  }

  @override
  String get appLockBehaviorTitle => 'アプリのロック動作';

  @override
  String get lockAppOnScreenOffTitle => '画面消灯時にアプリをロック';

  @override
  String get lockAppOnScreenOffSubtitle => '画面が消灯するとすぐにロック画面を表示します';

  @override
  String get settingsHubStorageSubtitle => 'ストレージアクセス、バックグラウンド、共有メニュー';

  @override
  String get settingsHubFileHandlingSubtitle => '自動オープン、サムネイル、ファイルの関連付け';

  @override
  String get settingsHubAdvancedSubtitle => '設定のバックアップ、デバッグログ、Logcat';

  @override
  String get toolPasswordInterchangeTitle => 'パスワードのインポート／エクスポート';

  @override
  String get toolPasswordInterchangeSubtitle =>
      'KeePass、Bitwarden、その他のパスワードマネージャーとの間でログイン情報、カード、メモを移行';

  @override
  String get toolsSectionPasswordManager => 'パスワードマネージャー';

  @override
  String get passwordInterchangeExportTab => 'エクスポート';

  @override
  String get passwordInterchangeImportTab => 'インポート';

  @override
  String get passwordInterchangeSourceHeader => 'エクスポート元';

  @override
  String get passwordInterchangeChooseFolder => '保管庫フォルダを選択';

  @override
  String get passwordInterchangeIncludeSubfolders => 'サブフォルダを含める';

  @override
  String get passwordInterchangeFormatLabel => 'ファイル形式';

  @override
  String get passwordInterchangeConfirmPassword => 'パスワードを再入力';

  @override
  String get passwordInterchangePasswordsDontMatch => 'パスワードが一致しません';

  @override
  String get passwordInterchangeRunExport => 'エクスポート';

  @override
  String passwordInterchangeExportReady(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件の項目がエクスポート可能',
      one: '1 件の項目がエクスポート可能',
    );
    return '$_temp0';
  }

  @override
  String get passwordInterchangeSaveToDevice => '端末に保存…';

  @override
  String get passwordInterchangeSaved => '保存しました。';

  @override
  String get passwordInterchangeFileHeader => 'ファイル';

  @override
  String get passwordInterchangeChooseFile => 'ファイルを選択…';

  @override
  String get passwordInterchangeReadFile => 'ファイルを読み込む';

  @override
  String passwordInterchangeFoundItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件の項目が見つかりました',
      one: '1 件の項目が見つかりました',
    );
    return '$_temp0';
  }

  @override
  String get passwordInterchangeSelectAll => 'すべて選択';

  @override
  String get passwordInterchangeSelectNone => '選択を解除';

  @override
  String passwordInterchangeWarningsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 行を読み込めませんでした',
      one: '1 行を読み込めませんでした',
    );
    return '$_temp0';
  }

  @override
  String get passwordInterchangeDestinationHeader => '保存先';

  @override
  String get passwordInterchangeMirrorFolders => 'フォルダを再現';

  @override
  String passwordInterchangeRunImport(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件の項目をインポート',
      one: '1 件の項目をインポート',
    );
    return '$_temp0';
  }

  @override
  String passwordInterchangeImportedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件の項目をインポートしました',
      one: '1 件の項目をインポートしました',
    );
    return '$_temp0';
  }

  @override
  String passwordInterchangeSkippedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件の項目をスキップしました',
      one: '1 件の項目をスキップしました',
    );
    return '$_temp0';
  }

  @override
  String autoLockIndicatorLocksAfter(String duration) {
    return '無操作ロック: $duration';
  }

  @override
  String autoLockIndicatorLocksAfterTooltip(String duration) {
    return '無操作が$duration続くとロック（操作中はリセット）';
  }

  @override
  String get badgeExperimental => '実験的';

  @override
  String get createCompositeHintPrompt => 'チャンクを通常のファイルに添付して保管庫を隠しますか？';

  @override
  String get createCompositeHintAction => 'コンポジットウィザードを開く';

  @override
  String get plainDiskImageNotice => '暗号化されていないディスクイメージです。マウントにパスワードは不要です。';

  @override
  String storageLocationUnavailable(String name) {
    return 'ストレージの場所「$name」は利用できないか、切断されています。';
  }

  @override
  String get fieldIssuer => '発行者';

  @override
  String get fieldAuthenticatorAccount => 'アカウント';

  @override
  String get fieldSecretKey => 'シークレットキー';

  @override
  String get fieldTotpAlgorithm => 'アルゴリズム（デフォルト：SHA1）';

  @override
  String get fieldTotpDigits => '桁数（デフォルト：6）';

  @override
  String get fieldTotpPeriod => '更新間隔（秒、デフォルト：30）';

  @override
  String get authenticatorScreenTitle => '認証システム';

  @override
  String get authenticatorEmptyStateTitle => '認証コードはまだありません';

  @override
  String get authenticatorEmptyStateMessage =>
      'ロック解除済みの保管庫で、パスワード項目にTOTPシークレットを追加するか、認証システム項目を作成すると、ここにライブコードが表示されます。';

  @override
  String get authenticatorNoVaultsUnlockedMessage =>
      '保管庫のロックを解除すると、アイテムとコードがここに表示されます。';

  @override
  String get authenticatorCodeLabel => 'コード';

  @override
  String get authenticatorInvalidSecretError => '無効なシークレット';

  @override
  String get authenticatorAddButtonTooltip => '認証システムを追加';

  @override
  String get authenticatorChooseVaultTitle => '保管庫を選択';

  @override
  String get authenticatorOpenItemTooltip => '項目を開く';

  @override
  String get authenticatorNextCodeLabel => '次のコード';

  @override
  String get authenticatorNextCodePrefix => '次';

  @override
  String get authenticatorCopyNextCodeTooltip => '次のコードをコピー';

  @override
  String get authenticatorSettingsTitle => 'セキュアアイテムの設定';

  @override
  String get authenticatorEnableTitle => 'セキュアアイテムを有効にする';

  @override
  String get authenticatorEnableSubtitle => 'ロック解除された保管庫のアイテムと2FAコードをスキャン';

  @override
  String get authenticatorShowCodesTitle => '確認コードを表示';

  @override
  String get authenticatorShowCodesSubtitle => 'プライバシー保護のためにマスクせず数字を表示する';

  @override
  String get authenticatorSearchPlacementLabel => '検索バーの配置';

  @override
  String get authenticatorPlacementBottom => '下部';

  @override
  String get authenticatorPlacementTop => '上部';

  @override
  String get authenticatorInterchangeSection => 'インポートとエクスポート';

  @override
  String get scanQrCodeTooltip => 'QRコードをスキャン';

  @override
  String get qrScannerTitle => 'QRコードをスキャン';

  @override
  String get qrScannerHint => 'フレーム内にQRコードを合わせてください';

  @override
  String get qrCodeScannedSuccess => 'QRコードを正常にスキャンしました';

  @override
  String get invalidQrCodeError => '有効な2FA QRコードではありません';

  @override
  String get immediateAutoLockOptionSubtitle =>
      '画面が消灯するかアプリがバックグラウンドに移行するとすぐにロックされます';

  @override
  String get autoLockIndicatorLocksImmediately => '即時ロック';

  @override
  String get quickActionLockModeLeaveAsFoundLabel => '元の状態を維持';

  @override
  String get quickActionLockModeLeaveAsFoundSubtitle => '保存前にロックされていた場合のみロック';

  @override
  String get quickActionLockModeAlwaysLockLabel => '常にロック';

  @override
  String get quickActionLockModeAlwaysLockSubtitle => '保存後すぐにボールトをロック';

  @override
  String get quickActionLockModeLeaveOpenLabel => 'ロック解除のまま維持';

  @override
  String get quickActionLockModeLeaveOpenSubtitle =>
      'ボールトを開いたままにし、自動ロックタイマーに従う';

  @override
  String get textEditorThemeMenuItem => 'エディタの外観…';

  @override
  String get textEditorThemeSheetTitle => 'エディタの外観';

  @override
  String get textEditorBackgroundSectionTitle => '背景';

  @override
  String get textEditorSyntaxThemeSectionTitle => '構文テーマ';

  @override
  String get textEditorBackgroundMatchTheme => 'テーマに合わせる';

  @override
  String get textEditorBackgroundAmoledBlack => 'AMOLEDブラック';

  @override
  String get textEditorBackgroundDarkSlate => 'ダークスレート';

  @override
  String get textEditorBackgroundClassicLight => 'クラシックライト';

  @override
  String get textEditorBackgroundSepia => 'セピア';

  @override
  String get textEditorSyntaxThemeAuto => '自動';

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
  String get textEditorRelativeLineNumbersLabel => '相対行番号';

  @override
  String get textEditorRelativeLineNumbersDescription =>
      '絶対行番号の代わりにカーソルからの行数を表示';

  @override
  String get textEditorAutoSaveLabel => '自動保存';

  @override
  String get textEditorShowLineNumbersLabel => '行番号を表示';

  @override
  String get textEditorShowAccessoryBarLabel => 'ショートカットバーを表示';

  @override
  String textEditorFontSizeLabel(int size) {
    return 'フォントサイズ: $size pt';
  }

  @override
  String get textEditorCustomizeKeyBarLabel => '記号のカスタマイズ';

  @override
  String get textEditorCustomizeKeyBarDescription => '表示する記号を編集および並べ替えます';

  @override
  String get textEditorCustomizeKeyBarTitle => '記号をカスタマイズ';

  @override
  String get textEditorCustomizeKeyBarHint => 'スペース区切りの記号';

  @override
  String get textEditorSaveAsMenuItem => '名前を付けて保存…';

  @override
  String get textEditorSaveAsDialogTitle => '名前を付けて保存';

  @override
  String get textEditorSaveAsButton => '保存';

  @override
  String get textEditorFileAlreadyExistsError => 'この名前のファイルは既に存在します';

  @override
  String get textEditorProjectFilesTitle => 'プロジェクトファイル';

  @override
  String get textEditorResetToDefault => 'デフォルトに戻す';

  @override
  String get textEditorLivePreviewTitle => 'ライブプレビュー';

  @override
  String get textEditorReadOnly => '読み取り専用';

  @override
  String get selectImageTitle => '画像を選択';

  @override
  String get noImagesFoundMessage => 'このフォルダーに画像は見つかりませんでした。';

  @override
  String get textEditorShowSymbolsBarLabel => '記号バーを表示';

  @override
  String get textEditorShowSymbolsBarDescription => '記号と句読点のショートカットを表示';

  @override
  String get textEditorShowActionsBarLabel => 'アクションバーを表示';

  @override
  String get textEditorCustomizeActionsLabel => 'アクションボタンをカスタマイズ';

  @override
  String get textEditorCustomizeActionsTitle => 'アクションのカスタマイズ';

  @override
  String get actionRedo => 'やり直し';

  @override
  String get actionCursorLeft => 'カーソルを左へ';

  @override
  String get actionCursorRight => 'カーソルを右へ';

  @override
  String get actionSelectWord => '単語を選択';

  @override
  String get actionCut => '切り取り';

  @override
  String get actionFind => '検索と置換';

  @override
  String get actionWordWrap => 'テキストの折り返し';

  @override
  String get actionGoToLine => '指定行へ移動';

  @override
  String get actionGoToStart => '先頭へ移動';

  @override
  String get actionGoToEnd => '末尾へ移動';

  @override
  String get actionIndent => 'インデント';

  @override
  String get actionOutdent => 'インデント解除';

  @override
  String get actionFormat => 'コードの整形';

  @override
  String get actionReadOnly => '読み取り専用';

  @override
  String get screenLockOnlyAutoLockOption => '画面ロック時のみ';

  @override
  String get screenLockOnlyAutoLockOptionSubtitle =>
      '画面がオフになった時のみロック — アプリがバックグラウンドになった時はロックされません';

  @override
  String get authenticatorScanQrSubtitle =>
      '単一のコードまたはGoogle認証システムの移行用QRコードをスキャン';

  @override
  String get authenticatorImportBackupsSubtitle =>
      'Aegis、2FAS、Bitwarden、Ente、Proton、またはandOTPのバックアップからインポート';

  @override
  String authenticatorGoogleAuthImportSuccess(int count) {
    return 'Google認証システムから$count件のアカウントをインポートしました';
  }

  @override
  String get authenticatorMultiQrTitle => '追加のQRコードが検出されました';

  @override
  String get authenticatorMultiQrMessage =>
      'Google Authenticatorがこのエクスポートを複数のQRコードに分割しました。次のコードをスキャンしますか？';

  @override
  String get authenticatorScanNextQr => '次をスキャン';

  @override
  String authenticatorGoogleAuthImportError(String error) {
    return 'Google認証システムQRコードのインポートに失敗しました: $error';
  }

  @override
  String get passwordInterchangeOptionalPasswordHelper =>
      'このバックアップがパスワードで保護されている場合のみ必要です';

  @override
  String authenticatorSingleAccountImportedHint(String title) {
    return '最初のアカウント（$title）を入力しました。すべてインポートするには、セキュアアイテム画面でスキャンしてください。';
  }

  @override
  String get authenticatorHotpReadOnlyError =>
      '読み取り専用の保管庫のため、HOTPカウンターを進められません。';

  @override
  String get authenticatorHotpSaveError => '新しいHOTPカウンターを保存できませんでした。';

  @override
  String get authenticatorGenerateNextCode => '次のコードを生成';

  @override
  String get actionSelectAll => 'すべて選択';

  @override
  String get textEditorSelectAllMenuItem => 'すべて選択';

  @override
  String get textEditorShowCaretScrubberLabel => 'カーソルスクラバーを表示';

  @override
  String get textEditorShowCaretScrubberDescription =>
      'カーソルを正確に移動するためのドラッグストリップ';

  @override
  String get textEditorShowStatusBarLabel => 'ステータスバーを表示';

  @override
  String textEditorCursorPosition(int line, int column) {
    return '行 $line、列 $column';
  }

  @override
  String get textEditorNewFileTooltip => '新規ファイル';

  @override
  String get textEditorCloseOtherTabs => '他を閉じる';

  @override
  String get textEditorCloseAllTabs => 'すべて閉じる';

  @override
  String get textEditorRevertToSaved => '保存時の状態に戻す';

  @override
  String get textEditorRevertDialogTitle => '変更を破棄しますか？';

  @override
  String get textEditorRevertDialogMessage => '未保存の編集を破棄し、保管庫からファイルを再読み込みしますか？';

  @override
  String get revertButton => '元に戻す';

  @override
  String get textEditorNewFolderTooltip => '新規フォルダー';

  @override
  String get textEditorNewFolderFieldLabel => 'フォルダー名';

  @override
  String get textEditorRenameMenuItem => '名前を変更';

  @override
  String get textEditorRenameDialogTitle => '名前を変更';

  @override
  String get textEditorMoveToMenuItem => '移動...';

  @override
  String get textEditorMoveToDialogTitle => 'フォルダーへ移動';

  @override
  String get textEditorMoveHereButton => 'ここに移動';

  @override
  String textEditorDeleteConfirmTitle(String name) {
    return '$name を削除しますか？';
  }

  @override
  String textEditorDeleteConfirmMessage(String name) {
    return '「$name」を削除しますか？元に戻せません。';
  }

  @override
  String get videoEditorEditAction => '動画を編集';

  @override
  String get videoEditorExportAction => 'エクスポート';

  @override
  String get videoEditorTimelineLabel => '動画タイムライン';

  @override
  String get videoEditorSetStart => '開始を設定';

  @override
  String get videoEditorSetEnd => '終了を設定';

  @override
  String get videoEditorAddSegment => '追加';

  @override
  String get videoEditorSplit => '分割';

  @override
  String get videoEditorModeKeep => '保持';

  @override
  String get videoEditorModeCutOut => 'カット';

  @override
  String get videoEditorNoSegments => 'セグメントはまだありません。再生ヘッドを移動して「追加」をタップしてください。';

  @override
  String videoEditorOutputSummary(int count, String duration) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '出力：$count件のクリップ · $duration',
    );
    return '$_temp0';
  }

  @override
  String get videoEditorBoundaryInvalid => 'セグメントが短すぎます。';

  @override
  String get videoEditorNoRoom => 'ここにセグメントを配置するスペースがありません。';

  @override
  String get videoEditorNothingToExport => 'エクスポートするものがありません。';

  @override
  String get videoEditorReadOnly => 'この保管庫は読み取り専用のため、編集した動画を保存できません。';

  @override
  String videoEditorLoadFailed(String message) {
    return 'この動画を開けませんでした：$message';
  }

  @override
  String get videoEditorZoomIn => '拡大';

  @override
  String get videoEditorZoomOut => '縮小';

  @override
  String get videoEditorZoomFit => '画面に合わせる';

  @override
  String get videoEditorPrevFrame => '前のフレーム';

  @override
  String get videoEditorNextFrame => '次のフレーム';

  @override
  String get videoEditorPrevKeyframe => '前のキーフレーム';

  @override
  String get videoEditorNextKeyframe => '次のキーフレーム';

  @override
  String get videoEditorExporting => '動画をエクスポート中';

  @override
  String videoEditorCutting(int current, int total) {
    return 'クリップ $current / $total をカット中';
  }

  @override
  String get videoEditorCuttingOne => 'カット中…';

  @override
  String get videoEditorSaving => '保存中…';

  @override
  String videoEditorSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件の動画を保存しました',
    );
    return '$_temp0';
  }

  @override
  String get videoEditorAudioDropped => '一部のオーディオトラックをコピーできませんでした。';

  @override
  String videoEditorExportFailed(String message) {
    return 'エクスポートに失敗しました：$message';
  }

  @override
  String get videoEditorExportCancelled => 'エクスポートがキャンセルされました';

  @override
  String get videoEditorExportTitle => 'エクスポート';

  @override
  String videoEditorExportSummary(int count, String duration) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のクリップ · $duration',
    );
    return '$_temp0';
  }

  @override
  String get videoEditorExportMerge => '1つの動画に結合';

  @override
  String get videoEditorExportSeparate => '個別の動画として保存';

  @override
  String get videoEditorLosslessNote =>
      'カットは無劣化で、再エンコードは行いません。クリップは開始位置の直前のキーフレームから始まり、終了位置の直後のキーフレームで終わります。タイムライン下のバーが保存される範囲を示します。';

  @override
  String get videoEditorAnalyzing => '動画を解析中…';

  @override
  String get videoEditorDiscardTitle => '編集を破棄しますか？';

  @override
  String get videoEditorDiscardMessage => '未保存の変更があります。破棄しますか？';

  @override
  String get videoEditorDiscardAction => '破棄';

  @override
  String get videoEditorPreviewCut => 'カットをプレビュー';

  @override
  String get videoEditorSegments => 'セグメント';

  @override
  String get videoEditorReplaceOriginal => '元の動画を置き換える';

  @override
  String get videoEditorCustomFileName => '出力ファイル名';

  @override
  String get videoEditorSubtitlesWarning => '埋め込み字幕トラックは、無劣化エクスポートでは保持できません。';

  @override
  String get videoEditorRemoveSection => 'セクションを削除';

  @override
  String get fileSkinScreenTitle => 'ファイルマネージャーのスキン';

  @override
  String get fileSkinSectionHeader => '外観';

  @override
  String get fileSkinEntryTitle => 'スキン';

  @override
  String get fileSkinPreviewHeader => 'プレビュー';

  @override
  String get fileSkinPresetsHeader => 'スキン';

  @override
  String get fileSkinFoldersHeader => 'フォルダ';

  @override
  String get fileSkinTextHeader => 'テキスト';

  @override
  String get fileSkinIconStyleLabel => 'アイコンのスタイル';

  @override
  String get fileSkinContainerLabel => 'アイコンの背景';

  @override
  String get fileSkinIconColorLabel => 'アイコンの色';

  @override
  String get fileSkinCustomIconColorLabel => 'カスタムのアイコン色';

  @override
  String get fileSkinNameColorLabel => '名前の色';

  @override
  String get fileSkinDetailsColorLabel => '詳細の色';

  @override
  String get fileSkinMonospaceLabel => '等幅フォントの名前';

  @override
  String get fileSkinMonospaceDesc => 'ファイル名とフォルダ名に等幅フォントを使用します';

  @override
  String get fileSkinIconFamilyDefault => 'デフォルト';

  @override
  String get fileSkinIconFamilyRounded => '丸み';

  @override
  String get fileSkinIconFamilySharp => 'シャープ';

  @override
  String get fileSkinContainerFilled => '塗りつぶし';

  @override
  String get fileSkinContainerOutlined => 'アウトライン';

  @override
  String get fileSkinContainerNone => 'なし';

  @override
  String get fileSkinColorAuto => '自動';

  @override
  String get fileSkinColorAccent => 'テーマのアクセント';

  @override
  String get fileSkinColorNeutral => 'ニュートラル';

  @override
  String get fileSkinColorCustom => 'カスタム';

  @override
  String get fileSkinColorDefault => 'デフォルト';

  @override
  String get fileSkinPresetClassic => 'クラシック';

  @override
  String get fileSkinPresetMinimalOutline => 'ミニマルアウトライン';

  @override
  String get fileSkinPresetFrames => 'フレーム';

  @override
  String get fileSkinPresetVivid => 'ビビッド';

  @override
  String get fileSkinPresetTerminal => 'ターミナル';

  @override
  String get fileSkinPresetCustom => 'カスタム';

  @override
  String get compositeArchiveCarrierBlockingWarning =>
      '続行するにはアーカイブを選択から外してください。保管庫を追加するとアーカイブが破損する恐れがあるため、コンポジットキャリアには使用できません。';

  @override
  String get compositeArchiveCarrierRowWarning =>
      'サポートされていないアーカイブです。選択から削除してください。';

  @override
  String get videoEditorKeepModeDescription => '選択したセグメントをエクスポートし、それ以外を破棄します。';

  @override
  String get videoEditorCutOutModeDescription =>
      '選択したセグメントを削除し、残りの映像をエクスポートします。';

  @override
  String get tapEdgesToNavigateTitle => '画面端をタップして移動';

  @override
  String get doubleTapPlayPauseTitle => 'ダブルタップで再生/一時停止';

  @override
  String get doubleTapSkipTitle => 'ダブルタップでスキップ';

  @override
  String get doubleTapSkipDurationTitle => 'スキップ時間';

  @override
  String get loopPlaylistTitle => 'プレイリストをループ';

  @override
  String get showFileNamesInMediaNotificationTitle => 'メディア通知にファイル名を表示';

  @override
  String get showFileNamesInMediaNotificationSubtitle =>
      '復号されたファイル名を通知、ロック画面、接続済みデバイスに表示します。';

  @override
  String get textEditorEncodingTooltip => 'テキストのエンコード';

  @override
  String get textEditorEncodingEncodeError => 'このエンコードでは保存できない文字が含まれています。';

  @override
  String get textEditorShowTabBarLabel => 'エディターのタブを表示';

  @override
  String get textEditorAutoHideTabBarLabel => 'スクロール時にタブを隠す';

  @override
  String get textEditorAutoHideTabBarDescription =>
      '下にスクロールするとタブバーを隠し、上にスクロールすると再表示します。';

  @override
  String get lockWaitingForOperationsMessage => 'ロックする前に、進行中の操作が完了するのを待っています…';

  @override
  String get mirrorSyncActivityLabel => '保管庫の変更をストレージに保存中';

  @override
  String get seekGestureSensitivityTitle => 'シークジェスチャーの感度';

  @override
  String get volumeGestureSensitivityTitle => '音量ジェスチャーの感度';

  @override
  String get brightnessGestureSensitivityTitle => '明るさジェスチャーの感度';

  @override
  String get thumbnailSettingsHeader => 'サムネイル生成';

  @override
  String get thumbnailGenerationStrategyTitle => 'サムネイルのフレーム選択方法';

  @override
  String get thumbnailFirstFrameOption => '最初のフレーム';

  @override
  String get thumbnailPercentageFrameOption => '指定位置のフレーム';

  @override
  String get thumbnailHybridOption => 'ハイブリッド（冒頭の空白をスキップ）';

  @override
  String get thumbnailFramePositionTitle => '優先するフレーム位置';

  @override
  String get volumeBoostHeader => '音量ブースト';

  @override
  String get volumeBoostTitle => '音量ブーストを有効にする';

  @override
  String get volumeBoostGainTitle => 'ブースト量';

  @override
  String get decoderSelectionHeader => 'デコーダーの選択';

  @override
  String get videoDecoderTitle => '動画デコーダー';

  @override
  String get audioDecoderTitle => '音声デコーダー';

  @override
  String get decoderAutoOption => '自動';

  @override
  String get decoderHardwareOption => 'ハードウェア';

  @override
  String get decoderSoftwareOption => 'ソフトウェア';

  @override
  String get decoderFfmpegOption => 'FFmpeg';

  @override
  String get autoSyncLocalRootDeleteWarningTitle =>
      'ローカルストレージのルートからファイルを削除しますか？';

  @override
  String get autoSyncLocalRootDeleteWarningMessage =>
      'この一方向の同期はローカルストレージのルート全体をスキャンします。「インポート後に元のファイルを削除」がオンの場合、保管庫にコピーされSHA-256で検証されたファイルはデバイスから削除されます。元ファイルを削除してよい場合のみ続行してください。';

  @override
  String get autoSyncLocalRootDeleteWarningConfirm => '理解しました';

  @override
  String get autoSyncScheduledTitle => 'Vault のロック中に毎日実行';

  @override
  String get autoSyncScheduledSubtitle =>
      'アプリを閉じていてもバックグラウンドで実行されます。Androidによって遅延したり、長時間の実行が停止されたりする場合があります。完了後、保管庫は再びロックされます。';

  @override
  String get autoSyncScheduledSetupRequired =>
      '完全な自動化アクセスと、保存済みの Vault パスワードが必要です。';

  @override
  String get autoSyncScheduledConfigure => 'バックグラウンドアクセスを設定';

  @override
  String get autoSyncScheduleWarningTitle => 'スケジュール同期を有効にしますか？';

  @override
  String get autoSyncScheduleWarningMessage =>
      'アプリは1日1回、バックグラウンドでこの保管庫のロックを解除し、同期後に再びロックします。Androidにより実行が遅れる場合があります。インポート後に削除する設定では、保管庫へのコピーが確定し、サイズとSHA-256が一致した後にのみ元ファイルを削除します。';

  @override
  String get autoSyncScheduleEnable => 'スケジュールを有効化';

  @override
  String get autoSyncScheduleNotificationRequired =>
      'バックグラウンド同期中にAndroidが「Syncing vault...」を表示できるよう、通知を許可してください。';

  @override
  String get autoSyncScheduleFailed => 'ルールは保存されましたが、スケジュール同期を有効にできませんでした。';

  @override
  String get autoSyncSavedScheduled => 'ルールと毎日のスケジュールを保存しました。';

  @override
  String get autoSyncScheduledTimeTitle => '毎日の実行時刻';

  @override
  String get autoSyncScheduledTimeSubtitle =>
      'デバイスのローカル時刻です。テストするには1〜2分後の時刻を選んでください。Androidにより実行が遅れる場合があります。';

  @override
  String get autoSyncExactAlarmAccessTitle => '毎日の同期に正確なアラームを許可しますか？';

  @override
  String get autoSyncExactAlarmAccessMessage =>
      'アプリを閉じた状態で毎日の同期を開始するには、Androidの「アラームとリマインダー」へのアクセスが必要です。次の画面で許可し、ここに戻って「スケジュール同期」を再度オンにしてください。';

  @override
  String get autoSyncExactAlarmAccessOpen => '設定を開く';

  @override
  String get autoSyncExactAlarmAccessUnavailable =>
      'Androidのアラーム設定を開けませんでした。Vault Explorerの「アラームとリマインダー」を手動で有効にしてから、もう一度お試しください。';

  @override
  String get localStoragePermissionTitle => 'ローカルストレージへのアクセスを許可';

  @override
  String get localStorageGrantAccess => 'アクセスを許可';

  @override
  String get hideStorageLocationsTitle => '保存場所を非表示にしますか？';

  @override
  String get hideStorageLocationsPrompt =>
      '「すべてのファイルへのアクセス」が許可されませんでした。サイドバーからローカルストレージと追加した場所を非表示にしますか？設定でいつでも再表示できます。';

  @override
  String get hide => '非表示';

  @override
  String get adjustmentsSheetTitle => '調整';

  @override
  String get adjustmentBrightness => '明るさ';

  @override
  String get adjustmentContrast => 'コントラスト';

  @override
  String get adjustmentSaturation => '彩度';

  @override
  String get adjustmentHue => '色相';

  @override
  String get adjustmentGamma => 'ガンマ';

  @override
  String get adjustmentsApplyToAll => 'すべてのファイルに適用';

  @override
  String get adjustmentsCompareHold => '長押しして比較';

  @override
  String get adjustmentPresetVivid => 'ビビッド';

  @override
  String get adjustmentPresetBlackAndWhite => '白黒';

  @override
  String get adjustmentPresetWarm => '暖色';

  @override
  String get adjustmentPresetCool => '寒色';

  @override
  String get videoFilePropertiesSectionHeader => '動画と音声';

  @override
  String get durationLabel => '再生時間';

  @override
  String get rotationLabel => '回転';

  @override
  String get videoBitrateLabel => '動画ビットレート';

  @override
  String get audioBitrateLabel => '音声ビットレート';

  @override
  String get sampleRateLabel => 'サンプルレート';

  @override
  String get audioChannelsLabel => '音声チャンネル';

  @override
  String get subtitleTracksLabel => '字幕トラック';

  @override
  String get skinActionAccent => 'アクションアクセント';

  @override
  String get skinEmphasisForActionIconsActiveControlsProgressAndLinks =>
      'アクションアイコン、アクティブなコントロール、進行状況、リンクの強調。';

  @override
  String get skinTextAndIconsOnAccentButtons => 'アクセントボタン上のテキストとアイコン';

  @override
  String get skinForegroundForButtonsFilledWithTheActionAccentColor =>
      'アクションアクセントカラーで塗りつぶされたボタンの前景色。';

  @override
  String get skinSelectionAndIconTileBackground => '選択およびアイコンタイルの背景';

  @override
  String get skinSelectedFilesAndVaultFormat076e52 =>
      '選択されたファイルと保管庫形式のアイコンタイルにこの色が使われます。フローティングボタンの塗りつぶしには個別の設定があります。';

  @override
  String get skinTextAndIconsOnSelectionColors => '選択色上のテキストとアイコン';

  @override
  String get skinForegroundForIconTilesAndOtherPrimaryContainerSurfaces =>
      'アイコンタイルおよびその他のプライマリコンテナ表面の前景色。';

  @override
  String get skinSteadyMainAccent => '固定メインアクセント';

  @override
  String get skinAPrimaryAccentThatStaysTheSameInLightAndDarkSurfaces =>
      '明るい表面でも暗い表面でも変わらないプライマリアクセント。';

  @override
  String get skinMutedSteadyMainAccent => '控えめな固定メインアクセント';

  @override
  String get skinASofterVersionOfTheSteadyPrimaryAccent =>
      '固定プライマリアクセントのより柔らかいバージョン。';

  @override
  String get skinTextOnSteadyMainAccent => '固定メインアクセント上のテキスト';

  @override
  String get skinForegroundForPrimaryFixedColors => 'プライマリ固定カラーの前景色。';

  @override
  String get skinMutedTextOnSteadyMainAccent => '固定メインアクセント上の控えめなテキスト';

  @override
  String get skinSecondaryForegroundForPrimaryFixedColors =>
      'プライマリ固定カラーのセカンダリ前景色。';

  @override
  String get skinSecondaryAccent => 'セカンダリアクセント';

  @override
  String get skinSupportingActionsAndLessProminentHighlights =>
      '補助的なアクションと控えめなハイライト。';

  @override
  String get skinTextOnSecondaryAccent => 'セカンダリアクセント上のテキスト';

  @override
  String get skinLabelsAndIconsOnSecondaryColoredAreas =>
      'セカンダリカラー領域上のラベルとアイコン。';

  @override
  String get skinSecondaryBackground => 'セカンダリ背景';

  @override
  String get skinSoftFillForSupportingContent => '補助コンテンツ用の柔らかな塗りつぶし。';

  @override
  String get skinTextOnSecondaryBackgrounds => 'セカンダリ背景上のテキスト';

  @override
  String get skinForegroundForSecondaryContainers => 'セカンダリコンテナの前景色。';

  @override
  String get skinSteadySecondaryAccent => '固定セカンダリアクセント';

  @override
  String get skinASecondaryAccentThatStaysTheSameAcrossSurfaces =>
      '表面に関わらず一貫して保たれるセカンダリアクセント。';

  @override
  String get skinMutedSteadySecondaryAccent => '控えめな固定セカンダリアクセント';

  @override
  String get skinASofterVersionOfTheSteadySecondaryAccent =>
      '固定セカンダリアクセントのより柔らかいバージョン。';

  @override
  String get skinTextOnSteadySecondaryAccent => '固定セカンダリアクセント上のテキスト';

  @override
  String get skinForegroundForSecondaryFixedColors => 'セカンダリ固定カラーの前景色。';

  @override
  String get skinMutedTextOnSteadySecondaryAccent => '固定セカンダリアクセント上の控えめなテキスト';

  @override
  String get skinSecondaryForegroundForSecondaryFixedColors =>
      'セカンダリ固定カラーのセカンダリ前景色。';

  @override
  String get skinExtraAccentColor => '追加のアクセントカラー';

  @override
  String get skinDecorativeHighlightsAndContrastingAccents =>
      '装飾的なハイライトと対照的なアクセント。';

  @override
  String get skinTextOnExtraAccent => '追加のアクセント上のテキスト';

  @override
  String get skinLabelsAndIconsOnTertiaryColoredAreas =>
      'ターシャリカラー領域上のラベルとアイコン。';

  @override
  String get skinExtraAccentBackground => '追加のアクセント背景';

  @override
  String get skinSoftFillForTertiaryContent => 'ターシャリコンテンツ用の柔らかな塗りつぶし。';

  @override
  String get skinTextOnExtraAccentBackgrounds => '追加のアクセント背景上のテキスト';

  @override
  String get skinForegroundForTertiaryContainers => 'ターシャリコンテナの前景色。';

  @override
  String get skinSteadyExtraAccent => '固定追加アクセント';

  @override
  String get skinATertiaryAccentThatStaysTheSameAcrossSurfaces =>
      '表面に関わらず一貫して保たれるターシャリアクセント。';

  @override
  String get skinMutedSteadyExtraAccent => '控えめな固定追加アクセント';

  @override
  String get skinASofterVersionOfTheSteadyTertiaryAccent =>
      '固定ターシャリアクセントのより柔らかいバージョン。';

  @override
  String get skinTextOnSteadyExtraAccent => '固定追加アクセント上のテキスト';

  @override
  String get skinForegroundForTertiaryFixedColors => 'ターシャリ固定カラーの前景色。';

  @override
  String get skinMutedTextOnSteadyExtraAccent => '固定追加アクセント上の控えめなテキスト';

  @override
  String get skinSecondaryForegroundForTertiaryFixedColors =>
      'ターシャリ固定カラーのセカンダリ前景色。';

  @override
  String get skinErrorColor => 'エラー色';

  @override
  String get skinErrorsDestructiveActionsAndInvalidInput =>
      'エラー、破壊的なアクション、無効な入力。';

  @override
  String get skinTextOnErrorColor => 'エラー色上のテキスト';

  @override
  String get skinLabelsAndIconsOnErrorColoredAreas => 'エラー色領域上のラベルとアイコン。';

  @override
  String get skinErrorBackground => 'エラー背景';

  @override
  String get skinSoftFillBehindErrorMessages => 'エラーメッセージの背面の柔らかな塗りつぶし。';

  @override
  String get skinTextOnErrorBackgrounds => 'エラー背景上のテキスト';

  @override
  String get skinForegroundForErrorContainers => 'エラーコンテナの前景色。';

  @override
  String get skinPageBackground => 'ページの背景';

  @override
  String get skinTheMainBackgroundBehindAppContent => 'アプリコンテンツの背後にあるメイン背景。';

  @override
  String get skinMainTextAndIcons => 'メインテキストとアイコン';

  @override
  String get skinPrimaryContentDrawnOnPageAndCardBackgrounds =>
      'ページおよびカードの背景に描画される主要コンテンツ。';

  @override
  String get skinDimmedBackground => '減光された背景';

  @override
  String get skinTheDarkestNeutralSurfaceLayer => '最も暗いニュートラルなサーフェスレイヤー。';

  @override
  String get skinBrightBackground => '明るい背景';

  @override
  String get skinTheLightestNeutralSurfaceLayer => '最も明るいニュートラルなサーフェスレイヤー。';

  @override
  String get skinDeepestCardLayer => '最深部のカードレイヤー';

  @override
  String get skinTheLowestAndQuietestSurfaceContainer => '最も低く控えめなサーフェスコンテナ。';

  @override
  String get skinLowCardLayer => '低位のカードレイヤー';

  @override
  String get skinSubtleCardsAndRecessedAreas => '控えめなカードとくぼんだ領域。';

  @override
  String get skinStandardCardLayer => '標準のカードレイヤー';

  @override
  String get skinCommonCardsAndGroupedContent => '一般的なカードとグループ化されたコンテンツ。';

  @override
  String get skinRaisedCardLayer => '浮き上がったカードレイヤー';

  @override
  String get skinRaisedCardsMenusAndAppBars => '浮き上がったカード、メニュー、アプリバー。';

  @override
  String get skinTopCardLayer => '最上位のカードレイヤー';

  @override
  String get skinProminentPanelsAndSelectedSurfaces => '目立つパネルと選択された表面。';

  @override
  String get skinSecondaryTextAndIcons => 'セカンダリテキストとアイコン';

  @override
  String get skinDetailsHintsAndSupportingLabels => '詳細、ヒント、補足ラベル。';

  @override
  String get skinStrongBorder => '強調された境界線';

  @override
  String get skinVisibleBordersAndSeparators => '目に見える境界線と区切り線。';

  @override
  String get skinSubtleBorder => '控えめな境界線';

  @override
  String get skinQuietOutlinesAndLowEmphasisSeparators => '控えめな輪郭と強調度の低い区切り線。';

  @override
  String get skinShadowTint => '影の色合い';

  @override
  String get skinTintUsedByElevatedSurfaces => '浮き上がった表面で使用される色合い。';

  @override
  String get skinModalBackdrop => 'モーダルの背景';

  @override
  String get skinTintBehindDialogsAndModalSheets => 'ダイアログやモーダルシートの背後の色合い。';

  @override
  String get skinInvertedSurface => '反転サーフェス';

  @override
  String get skinAContrastingSurfaceForInverseElements => '反転要素のための対照的な表面。';

  @override
  String get skinTextOnInvertedSurfaces => '反転サーフェス上のテキスト';

  @override
  String get skinForegroundUsedOverInverseSurfaces => '反転サーフェス上で使用される前景色。';

  @override
  String get skinInvertedMainAccent => '反転メインアクセント';

  @override
  String get skinPrimaryAccentUsedOnInverseSurfaces =>
      '反転サーフェスで使用されるプライマリアクセント。';

  @override
  String get skinElevationTint => 'エレベーションの色合い';

  @override
  String get skinTintAppliedToElevatedSurfaces => '浮き上がった表面に適用される色合い。';

  @override
  String get skinSuccessColor => '成功の色';

  @override
  String get skinCompletedActionsAndPositiveStatus => '完了したアクションとポジティブな状態。';

  @override
  String get skinTextOnSuccessColor => '成功色上のテキスト';

  @override
  String get skinForegroundForSuccessColoredContent => '成功色のコンテンツの前景色。';

  @override
  String get skinSuccessBackground => '成功の背景';

  @override
  String get skinSoftFillBehindPositiveStatusMessages =>
      'ポジティブなステータスメッセージ背面の柔らかな塗りつぶし。';

  @override
  String get skinTextOnSuccessBackgrounds => '成功背景上のテキスト';

  @override
  String get skinForegroundForSuccessContainers => '成功コンテナの前景色。';

  @override
  String get skinWarningColor => '警告色';

  @override
  String get skinCautionAttentionAndPendingStatus => '注意、警告、保留中の状態。';

  @override
  String get skinTextOnWarningColor => '警告色上のテキスト';

  @override
  String get skinForegroundForWarningColoredContent => '警告色コンテンツの前景色。';

  @override
  String get skinWarningBackground => '警告の背景';

  @override
  String get skinSoftFillBehindWarningMessages => '警告メッセージ背面の柔らかな塗りつぶし。';

  @override
  String get skinTextOnWarningBackgrounds => '警告背景上のテキスト';

  @override
  String get skinForegroundForWarningContainers => '警告コンテナの前景色。';

  @override
  String get skinBookmarkColor => 'ブックマークの色';

  @override
  String get skinSavedAndBookmarkedItems => '保存およびブックマークされたアイテム。';

  @override
  String get skinMainActions => 'メインアクション';

  @override
  String get skinPrimaryButtonsSelectionsAndFixedPrimaryAccents =>
      'プライマリボタン、選択、固定プライマリアクセント。';

  @override
  String get skinSupportingAccents => '補助アクセント';

  @override
  String get skinSecondaryAndTertiaryHighlightsAndTheirTextColors =>
      'セカンダリおよびターシャリのハイライトとそのテキスト色。';

  @override
  String get skinErrorMessagesAndDestructiveOrInvalidStates =>
      'エラーメッセージ、破壊的または無効な状態。';

  @override
  String get skinPagesCardsAndText => 'ページ、カード、テキスト';

  @override
  String get skinAppBackgroundsCardsMenusAndForegroundText =>
      'アプリの背景、カード、メニュー、前景色テキスト。';

  @override
  String get skinBordersAndOverlays => '境界線とオーバーレイ';

  @override
  String get skinOutlinesShadowsAndModalBackdrops => '輪郭、影、モーダル背景。';

  @override
  String get skinCustomizeSkin => 'スキンをカスタマイズ';

  @override
  String get skinLight => 'ライト';

  @override
  String get skinDark => 'ダーク';

  @override
  String get skinEditor => 'エディタ';

  @override
  String get skinSkinDetails => 'スキンの詳細';

  @override
  String get skinSkinName => 'スキン名';

  @override
  String get skinMyCustomSkin => 'マイスキン';

  @override
  String get skinLightColors => 'ライトカラー';

  @override
  String get skinDarkColors => 'ダークカラー';

  @override
  String get skinPageAndActions => 'ページとアクション';

  @override
  String get skinAppBar => 'アプリバー';

  @override
  String get skinTitleAndIcons => 'タイトルとアイコン';

  @override
  String get skinFloatingActionButton => 'フローティングアクションボタン';

  @override
  String get skinButtonFill => 'ボタンの塗りつぶし';

  @override
  String get skinButtonIcon => 'ボタンアイコン';

  @override
  String get skinFineTuneAppColors => 'アプリの色を微調整';

  @override
  String get skinStatusAndBookmarkColors => 'ステータスとブックマークの色';

  @override
  String get skinTheCustomSkinIsActive971ce3 =>
      'カスタムスキンはすぐに適用され、ファイルマネージャーとエディタはアプリスキンに従うよう設定されます。';

  @override
  String get skinEditorBackground => 'エディタの背景';

  @override
  String get skinEditorLineNumbers => 'エディタの行番号';

  @override
  String get skinEditorTextColor => 'コードの文字色';

  @override
  String get skinEditorCursor => 'エディタカーソル';

  @override
  String get skinEditorSelectionHighlight => 'エディタの選択ハイライト';

  @override
  String get skinEditorKeywords => 'キーワード';

  @override
  String get skinEditorTypes => '型とクラス';

  @override
  String get skinEditorStrings => '文字列';

  @override
  String get skinEditorNumbers => '数値と値';

  @override
  String get skinEditorFunctions => '関数とメソッド';

  @override
  String get skinEditorComments => 'コメント';

  @override
  String get textEditorColorsSectionTitle => 'エディタの色とフォント';

  @override
  String get textEditorSyntaxColorsSectionTitle => '構文要素の色';

  @override
  String get textEditorColorsCustomized => 'カスタム色を適用中';

  @override
  String get textEditorFollowAppSkinNotice => 'エディタの色はアクティブなアプリスキンに従います。';

  @override
  String get textEditorCustomizeColorsIndependently => '個別に色をカスタマイズ';

  @override
  String get textEditorDefaultFromTheme => 'デフォルト（テーマから）';

  @override
  String get skinFileManager => 'ファイルマネージャー';

  @override
  String get skinDetailsTextColor => '詳細テキストの色';

  @override
  String get skinUseTheAppSSupportingTextColor => 'アプリの補足テキスト色を使用';

  @override
  String get skinCustomColor => 'カスタムカラー';

  @override
  String get skinMonospaceFileNames => '等幅フォントのファイル名';

  @override
  String get skinBackgroundBehindTheIcon => 'アイコン背面の背景';

  @override
  String get skinIconColorSource => 'アイコンカラーのソース';

  @override
  String get skinUseTheAppSMainTextColor => 'アプリのメインテキスト色を使用';

  @override
  String get skinTextEditor => 'テキストエディタ';

  @override
  String get skinEditorBackgroundTemplate => 'エディタの背景テンプレート';

  @override
  String get skinSyntaxTemplate => 'シンタックステンプレート';

  @override
  String get skinDefaultVaultExplorerIcons => 'デフォルトのVault Explorerアイコン';

  @override
  String get skinSolidIcons => '塗りつぶしアイコン';

  @override
  String get skinRoundedIcons => '角丸アイコン';

  @override
  String get skinOutlineIcons => 'アウトラインアイコン';

  @override
  String get skinSquareCornerIcons => '直角アイコン';

  @override
  String get skinTintedTileBehindTheIcon => 'アイコン背面の着色タイル';

  @override
  String get skinOutlinedTileBehindTheIcon => 'アイコン背面の輪郭付きタイル';

  @override
  String get skinNoTile => 'タイルなし';

  @override
  String get skinAutomaticFileTypeOrFolderColor => '自動 (ファイル形式またはフォルダの色)';

  @override
  String get skinUseTheMainAppAccent => 'アプリのメインアクセントを使用';

  @override
  String get skinUseAMutedNeutralColor => '控えめなニュートラルカラーを使用';

  @override
  String get skinChooseAColorBelow => '下から色を選択';

  @override
  String get skinUseTheSyntaxThemeBackground => 'シンタックステーマの背景を使用';

  @override
  String get skinPureBlack => 'ピュアブラック';

  @override
  String get skinDarkSlate => 'ダークスレート';

  @override
  String get skinCleanWhite => 'クリーンホワイト';

  @override
  String get skinWarmSepia => 'ウォームセピア';

  @override
  String get skinAutomaticMatchLightOrDarkMode => '自動 (ライトモードまたはダークモードに合わせる)';

  @override
  String get skinRemoveSkin => 'スキンを削除しますか？';

  @override
  String get skinAppSkin => 'アプリスキン';

  @override
  String get skinImportSkins => 'スキンをインポート';

  @override
  String get skinExportSkins => 'スキンをエクスポート';

  @override
  String get skinChooseACoordinatedLookForTheAppFileManagerAndEditor =>
      'アプリ、ファイルマネージャー、エディタに統一されたデザインを選択します。 ';

  @override
  String get skinLightAndDarkSystemThemesUseMatchingPaletteVariants =>
      'ライトおよびダークのシステムテーマは一致するパレットのバリエーションを使用します。';

  @override
  String get skinEditCurrentSkin => '現在のスキンを編集';

  @override
  String get skinCreateASkinFromThisLook => 'このデザインからスキンを作成';

  @override
  String get skinYourSkins => '保存されたスキン';

  @override
  String get skinCustomAppFileManagerAndEditorColors =>
      'カスタムのアプリ、ファイルマネージャー、エディタの色';

  @override
  String get skinMaterialColorsWithLightAndDarkVariants =>
      'ライトとダークのバリエーションを持つMaterialカラー';

  @override
  String get skinTrueBlackEditorAndDarkf97e8f =>
      'OLEDアクセントパレットを備えたピュアブラックのエディタとダークなアプリ表面';

  @override
  String get skinYourEditableAppFileManagerAndEditorColors =>
      '編集可能なアプリ、ファイルマネージャー、エディタの色';

  @override
  String get skinSkinActions => 'スキンアクション';

  @override
  String get skinEditSkin => 'スキンを編集';

  @override
  String get skinExportSkin => 'スキンをエクスポート';

  @override
  String get skinRemoveSkinf09101 => 'スキンを削除';

  @override
  String get skinDragAroundTheRingTo868d62 =>
      'リングの周囲をドラッグして色相を選択し、内部で明暗を調整します。';

  @override
  String get skinQuickColors => 'クイックカラー';

  @override
  String get skinEnterAnExactColor => '正確な色を入力';

  @override
  String get skinOptionalRGBOrARGBValue => 'オプションのRGBまたはARGB値';

  @override
  String get skinRGBARGB => 'RGB / ARGB';

  @override
  String get skinUseThisValue => 'この値を使用';

  @override
  String get skinDefaultLightDark => 'デフォルト ライト / ダーク';

  @override
  String get skinOLEDPureBlack => 'OLED ピュアブラック';

  @override
  String get skinCustomSkin => 'カスタムスキン';

  @override
  String skinImportSucceeded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# 個のスキンをインポートしました。',
    );
    return '$_temp0';
  }

  @override
  String skinImportFailed(String error) {
    return 'スキンをインポートできませんでした: $error';
  }

  @override
  String skinExportFailed(String error) {
    return 'スキンをエクスポートできませんでした: $error';
  }

  @override
  String skinRemoveConfirmation(String skin) {
    return '「$skin」が保存されたスキンから削除されます。';
  }

  @override
  String skinIconColorForItem(String item) {
    return '$item のアイコン色';
  }

  @override
  String skinNameColorForItem(String item) {
    return '$item の名前の色';
  }

  @override
  String get skinExportedSingle => 'スキンをエクスポートしました。';

  @override
  String get skinExportedMultiple => 'スキンをエクスポートしました。';

  @override
  String get skinExportSkinsOnly => 'スキンのみ';

  @override
  String get skinExportSkinsOnlySubtitle => '色とアイコンスタイル。共有しても安全です。';

  @override
  String get skinExportSkinsAndInterface => 'スキンとインターフェース';

  @override
  String get skinExportSkinsAndInterfaceSubtitle =>
      'テーマモード、ツールバーとグリッドのレイアウト、エディターの外観、メディアビューアーのレイアウトも保存します。ご自身のバックアップ用です。';

  @override
  String get skinAppearanceExported => 'スキンとインターフェースをエクスポートしました。';

  @override
  String get skinImportInterfaceTitle => 'インターフェース設定を適用しますか？';

  @override
  String get skinImportInterfaceMessage =>
      'このファイルにはインターフェース設定も含まれています。適用すると、現在のテーマモード、ツールバーとグリッドのレイアウト、エディターの外観、メディアビューアーのレイアウトが置き換えられます。';

  @override
  String get skinImportInterfaceApply => '適用';

  @override
  String get skinInterfaceApplied => 'インターフェース設定を適用しました。';

  @override
  String get automationBatterySettingsOpenFailedMessage =>
      'アプリの設定を開けませんでした。「設定」>「アプリ」>「VaultExplorer」>「バッテリー」を開き、「制限なし」を選択してください。';

  @override
  String get apkOpenPackageInstaller => 'パッケージインストーラー';

  @override
  String get apkOpenAsZip => 'ZIPとして開く';

  @override
  String get audioEditorEditAction => 'オーディオを編集';

  @override
  String get audioEditorTimelineLabel => 'オーディオのタイムライン';

  @override
  String get audioEditorAnalyzing => 'オーディオを読み込み中…';

  @override
  String audioEditorLoadFailed(String message) {
    return 'このオーディオファイルを開けませんでした: $message';
  }

  @override
  String get audioEditorReadOnly => 'この保管庫は読み取り専用のため、編集したオーディオを保存できません。';

  @override
  String get audioEditorExporting => 'オーディオをエクスポート中';

  @override
  String audioEditorSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件のオーディオファイルを保存しました',
    );
    return '$_temp0';
  }

  @override
  String get audioEditorExportMerge => '1つのファイルに結合';

  @override
  String get audioEditorExportSeparate => '別々のファイルとして保存';

  @override
  String get audioEditorReplaceOriginal => '元のオーディオを置き換える';

  @override
  String get audioEditorLosslessNote =>
      'カットは無劣化で、音声は再エンコードせずコピーされます。カット位置は最も近いオーディオフレームになり、数ミリ秒ずれます。タグとカバーアートは引き継がれません。';

  @override
  String get audioEditorCutOutModeDescription => '選択したセグメントを削除し、残りをエクスポートします。';

  @override
  String audioEditorUnsupportedFormat(String format) {
    return '$formatファイルはこのデバイスでは編集できません。このファイルは再生できますが、エクスポートはできません。';
  }

  @override
  String get audioEditorPrevCutPoint => '前のカット位置';

  @override
  String get audioEditorNextCutPoint => '次のカット位置';

  @override
  String get audioEditorStepBack => '少し戻る';

  @override
  String get audioEditorStepForward => '少し進む';

  @override
  String audioEditorReencodeBanner(String format) {
    return '$formatの音声はそのままコピーできないため、エクスポート時にAAC（.m4a）に再エンコードされます。';
  }

  @override
  String get audioEditorReencodeNote =>
      'この形式はコピーできないため、エクスポートする音声はAACに再エンコードされます。品質は高いままですが、ビット単位では同一になりません。カットは指定した位置に正確に入ります。タグとカバーアートは引き継がれません。';

  @override
  String get mediaViewerActionAbLoop => 'A-Bリピート';

  @override
  String abLoopStartMarkedMessage(String time) {
    return 'A地点を $time に設定しました。もう一度タップしてB地点を設定してください。';
  }

  @override
  String abLoopStartedMessage(String start, String end) {
    return '$start – $end をリピート再生中';
  }

  @override
  String get abLoopClearedMessage => 'A-Bリピート オフ';

  @override
  String get skinEditorPanelBackground => 'エディターパネルの背景';

  @override
  String get skinFollowAppSkin => 'アプリのスキンに合わせる';

  @override
  String get fileSkinManagedByAppSkinTitle => 'ファイルマネージャーはアプリスキンに合わせています';

  @override
  String get fileSkinManagedByAppSkinDescription =>
      '以下のプリセットまたはスタイルを変更すると、ファイルマネージャー用の独立したスキンが保存され、「アプリのスキンに合わせる」がオフになります。';

  @override
  String get skinFileManagerIndependentTitle => 'ファイルマネージャーは独立したスキンを使用しています';

  @override
  String get skinFileManagerIndependentDescription =>
      '「アプリのスキンに合わせる」をオンにすると、このスキンが適用されます。';

  @override
  String get skinChooseOrCreateSkin => 'スキンを選択または作成';

  @override
  String get skinSkinShortcutCustomDescription =>
      'アプリ全体の色と共通トークンを編集します。コンポーネント固有の設定はこのページに残ります。';

  @override
  String get skinSkinShortcutPresetDescription =>
      '内蔵スキンを確認するか、現在の外観からカスタムスキンを作成します。';

  @override
  String get fileSkinComponentStyling => 'コンポーネントのスタイル';

  @override
  String get textEditorStyling => 'エディターのスタイル';

  @override
  String get audioFilePropertiesSectionHeader => 'オーディオ';

  @override
  String get audioTagsSectionHeader => 'トラック情報';

  @override
  String get artistLabel => 'アーティスト';

  @override
  String get albumLabel => 'アルバム';

  @override
  String get yearLabel => '年';

  @override
  String get genreLabel => 'ジャンル';

  @override
  String get audioTrackLabel => 'トラック';

  @override
  String get bitDepthLabel => 'ビット深度';

  @override
  String get colorModeLabel => 'カラーモード';

  @override
  String get transparencyLabel => '透明度';

  @override
  String get animationLabel => 'アニメーション';

  @override
  String get orientationLabel => '向き';

  @override
  String get densityLabel => 'ピクセル密度';

  @override
  String get encodingLabel => 'エンコード';

  @override
  String get skinEditorInterfaceText => 'エディターインターフェースの文字色';

  @override
  String get equalizerTitle => 'イコライザー';

  @override
  String get equalizerPresetCustom => 'カスタム';

  @override
  String get equalizerPreampLabel => 'プリアンプ';

  @override
  String get equalizerPreventClippingTitle => 'クリッピングを防止';

  @override
  String get equalizerPreventClippingSubtitle =>
      '強調した帯域が歪まないよう、全体の音量を必要な分だけ下げます';

  @override
  String get equalizerPresetFlat => 'フラット';

  @override
  String get equalizerPresetBassBoost => '低音を強調';

  @override
  String get equalizerPresetTrebleBoost => '高音を強調';

  @override
  String get equalizerPresetVoice => 'ボーカル';

  @override
  String get equalizerPresetRock => 'ロック';

  @override
  String get equalizerPresetPop => 'ポップ';

  @override
  String get equalizerPresetJazz => 'ジャズ';

  @override
  String get equalizerPresetClassical => 'クラシック';

  @override
  String get equalizerPresetElectronic => 'エレクトロニック';

  @override
  String get equalizerPresetLoudness => 'ラウドネス';

  @override
  String get audioRecorder => '音声レコーダー';

  @override
  String get audioCapturedEncrypted => '音声を保存しました';

  @override
  String get audioMicPermissionRequiredMessage => '音声を録音するには、マイクの権限が必要です。';

  @override
  String get audioRecordingAllowMicrophone => 'マイクを許可';

  @override
  String get audioRecordingStartTooltip => '録画を開始';

  @override
  String get audioRecordingStopTooltip => '録画を停止';

  @override
  String get audioRecordingPauseTooltip => '一時停止';

  @override
  String get audioRecordingResumeTooltip => '再開';

  @override
  String get audioRecordingDiscardTitle => '録音を破棄しますか？';

  @override
  String get audioRecordingDiscardMessage => 'この未保存の録音は完全に削除されます。';

  @override
  String get skinAreaDashboard => 'ダッシュボード';

  @override
  String get skinAreaDrawer => 'サイドメニュー';

  @override
  String get skinSharedPaletteTitle => '共通パレット';

  @override
  String get skinPagesTitle => 'ページごとの色';

  @override
  String get skinResetPageColors => 'ページの色をリセット';

  @override
  String get inPlaceEditDone => '完了';

  @override
  String get inPlaceEditTitle => 'コントロールを配置';

  @override
  String get inPlaceEditHint => 'バー間でアクションをドラッグするかタップして配置';

  @override
  String get inPlaceEditTopDock => '上部バー';

  @override
  String get inPlaceEditBottomDock => '下部ドック';

  @override
  String get inPlaceEditDragToRemove => 'ここにドラッグして削除';

  @override
  String get inPlaceEditAddToTop => '上部バーに追加';

  @override
  String get inPlaceEditAddToBottom => '下部ドックに追加';

  @override
  String get inPlaceEditEmptyDock => 'ここにアクションをドロップ';

  @override
  String get inPlaceEditPlayerSettings => 'プレーヤー設定';

  @override
  String get inPlaceEditMoveToMore => '詳細メニューに移動';

  @override
  String get inPlaceEditMoveToAdvanced => '詳細設定に移動';

  @override
  String get inPlaceEditHideAction => 'アクションを非表示';

  @override
  String get inPlaceEditHidden => '非表示';

  @override
  String get textEditorAutoHideAppBarLabel => 'アプリバーを自動的に非表示';

  @override
  String get textEditorCopyToMenuItem => 'コピー先...';

  @override
  String get textEditorCopyToDialogTitle => 'フォルダーにコピー';

  @override
  String get textEditorCopyHereButton => 'ここにコピー';

  @override
  String get textEditorDuplicateMenuItem => 'コピーを作成';

  @override
  String get textEditorCopiedSuccessfully => 'コピーしました';

  @override
  String get textEditorSearchFilesHint => 'ファイルを絞り込み…';

  @override
  String get audioRecordingQualityLabel => '音声録音の品質';

  @override
  String get audioRecordingQualityVoice => '音声';

  @override
  String get audioRecordingQualityStandard => '標準';

  @override
  String get audioRecordingQualityHigh => '高';

  @override
  String audioRecordingQualityDetails(String bitrate, String sampleRate) {
    return 'AAC · $bitrate kbps · $sampleRate kHz · モノラル';
  }

  @override
  String get audioEditorCompressTitle => 'ファイルサイズ';

  @override
  String get audioEditorCompressOriginal => 'オリジナル';

  @override
  String audioEditorCompressEstimate(String size) {
    return '推定サイズ: 約 $size';
  }

  @override
  String get audioEditorCompressNote =>
      '低いビットレートのAACに再エンコードします。ファイルは小さくなりますが、音質は下がります。カットは指定した位置に正確に入ります。タグとカバーアートは引き継がれません。';

  @override
  String get entropyStepTitle => 'ランダム性を追加';

  @override
  String get entropyIntro =>
      'パッド上で指を、予測しにくいさまざまな動きで動かしてください。動きは、端末の安全な乱数生成器に加えて暗号鍵とソルトに混ぜ込まれ、乱数生成器の代わりになることはありません。';

  @override
  String get entropyPadHint => 'ここを指でなぞってください';

  @override
  String get entropyPadSemantics => 'ランダム性パッド。指でなぞってランダムな動きを集めます。';

  @override
  String entropyProgress(int percent) {
    return 'ランダム性を収集中… $percent%';
  }

  @override
  String get entropyComplete => '十分なランダム性を収集しました。さらに動かして追加するか、次へ進めます。';

  @override
  String get entropySkippedStatus =>
      'スキップしました。端末の安全な乱数生成器のみが使われます。パッド上に描くと、再びランダム性を追加できます。';

  @override
  String get entropyPoolLabel => 'ランダムプール';

  @override
  String get entropySkip => 'スキップして端末の生成器のみ使う';

  @override
  String get entropyReviewLabel => 'ランダム性';

  @override
  String get entropyReviewUserAdded => 'タッチ操作 + 端末の生成器';

  @override
  String get entropyReviewDeviceOnly => '端末の生成器のみ';

  @override
  String get automationCaptureSectionHeader => 'カメラとマイク';

  @override
  String get automationAllowCaptureTitle => 'カメラとマイクの撮影・録音を許可';

  @override
  String get automationPermissionsSectionHeader => '権限';

  @override
  String get automationPermissionsIntro =>
      'これらはAndroidの権限のため、このボルトだけでなくアプリ全体に適用されます。この保管庫の設定で使えるものだけが、現在の状態とともに表示されます。';

  @override
  String get automationPermSetupNeededTitle => '設定が必要です';

  @override
  String get automationPermAlmostReadyTitle => 'ほぼ完了';

  @override
  String get automationPermReadyTitle => '準備完了';

  @override
  String get automationPermReadyMessage => 'この保管庫の自動化に必要な設定はすべて整っています。';

  @override
  String get automationPermGrantButton => '許可する';

  @override
  String get automationPermGranted => '許可済み';

  @override
  String get automationPermTagRequired => '必須';

  @override
  String get automationPermTagRecommended => '推奨';

  @override
  String get automationPermTagOptional => '任意';

  @override
  String get automationPermDeniedMessage =>
      '権限が許可されていません。Androidが再度確認しない場合は、アプリの設定で有効にしてください。';

  @override
  String get automationPermSettingsOpenFailedMessage =>
      'アプリの設定を開けませんでした。「設定 > アプリ > VaultExplorer > 権限」から開いてください。';

  @override
  String get automationPermBatteryTitle => 'バッテリー使用量の無制限';

  @override
  String get automationPermBatteryDescription =>
      'VaultExplorerが完全に終了している状態でも、自動化によってこの保管庫のロックを解除できるようにします。無効の場合、Androidがアクションをブロックすることがあります。';

  @override
  String get automationPermNotificationsTitle => '通知';

  @override
  String get automationPermNotificationsDescription =>
      'インポート、エクスポート、同期の進行状況や、録音・録画実行中のインジケーターを表示します。';

  @override
  String get automationPermAllFilesTitle => 'すべてのファイルへのアクセス';

  @override
  String get automationPermAllFilesDescription =>
      'インポートおよびエクスポートで /storage/emulated/0/… などの通常のファイルパスを使用できるようにします。content:// リンクの場合は不要です。';

  @override
  String get automationPermCameraTitle => 'カメラ';

  @override
  String get automationPermCameraDescription => '自動化によって撮影される写真および動画用。';

  @override
  String get automationPermMicrophoneTitle => 'マイク';

  @override
  String get automationPermMicrophoneDescription =>
      '音声録音および動画の音声用。写真や動画の撮影時にも確認されます。';

  @override
  String get automationPermOverlayDescription =>
      'Android 14以降で、自動化アプリがブロードキャスト経由で写真や動画の撮影を開始する場合にのみ必要です。撮影アクティビティを直接起動する場合は不要です。';

  @override
  String automationPermSetupNeededMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '必要な権限が$count個不足しています。許可するまで、一部の自動化アクションは失敗します。',
    );
    return '$_temp0';
  }

  @override
  String automationPermAlmostReadyMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '推奨設定が$count個オフです。自動化は動作しますが、信頼性が下がる場合があります。',
    );
    return '$_temp0';
  }

  @override
  String get resetSizeOnLayoutChangeLabel => 'レイアウト変更時にサイズをリセット';

  @override
  String get resetSizeOnLayoutChangeDesc =>
      'レイアウトを切り替えるとき、リストのズームとグリッド/メイソンリーの列数を既定値に戻します';

  @override
  String get resetVaultThumbnailsTitle => 'すべての保管庫をデフォルトに戻す';

  @override
  String get resetVaultThumbnailsSubtitle =>
      '独自の設定を持つ保管庫を含め、すべての保管庫が上記のサムネイルのデフォルトに従うようにします。';

  @override
  String resetVaultThumbnailsConfirmMessage(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count個の保管庫に個別のサムネイル設定があります。既定の設定に合わせますか？',
    );
    return '$_temp0';
  }

  @override
  String resetVaultThumbnailsDone(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count個の保管庫がデフォルトに従うようになりました',
    );
    return '$_temp0';
  }

  @override
  String get scanAdjustCornersTitle => '角を調整';

  @override
  String get scanResultTitle => 'スキャンしたページ';

  @override
  String get scanAutoDetectButton => '自動検出';

  @override
  String get scanFullImageButton => '画像全体';

  @override
  String get scanFilterColor => 'カラー';

  @override
  String get scanFilterGrayscale => 'グレースケール';

  @override
  String get scanHintSearching => 'カメラを書類に向けてください';

  @override
  String get scanHintFound => '書類を検出しました';

  @override
  String get scanNoDocumentFound => '書類を検出できませんでした。角をドラッグしてページに合わせてください。';

  @override
  String get scanProcessingFailed => 'このページを処理できませんでした';

  @override
  String get scanDetectingEdges => '端を検出中…';

  @override
  String get scanOutputPdf => 'PDF';

  @override
  String get scanOutputImages => '画像';

  @override
  String get scanPdfFailed => 'PDFを作成できませんでした';

  @override
  String get settingsSearchHint => '設定を検索';

  @override
  String get settingsSearchClear => '検索をクリア';

  @override
  String get settingsSearchNoResults => '一致する設定がありません';

  @override
  String get settingsSearchNoResultsHint => '別のキーワードを試すか、スペルを確認してください。';

  @override
  String get settingsSearchUnavailable => 'このオプションは、関連する設定がオンのときにのみ表示されます。';

  @override
  String createArchiveCompressingSubtitle(String count, String size) {
    return '$count を圧縮中 ($size)';
  }

  @override
  String createArchiveInsufficientSpace(String required, String available) {
    return '空き容量が不足しています — $required が必要ですが、空きは $available のみです。';
  }

  @override
  String get createArchiveNameLabel => 'アーカイブ名';

  @override
  String get createArchiveNameHint => 'archive';

  @override
  String get createArchiveSelectFormatTooltip => '形式を選択';

  @override
  String get createArchivePasswordLabel => 'パスワード (省略可能)';

  @override
  String get createArchiveConfirmPasswordLabel => 'パスワードの確認';

  @override
  String get passphraseStrengthFair => '普通';

  @override
  String get createArchiveCompressionLevel => '圧縮レベル';

  @override
  String get createArchiveSplitVolumes => '分割アーカイブ';

  @override
  String get createArchiveSplitVolumeNone => 'なし';

  @override
  String get createArchiveCustomVolumeSizeLabel => 'カスタム分割サイズ (MB)';

  @override
  String get createArchiveCustomVolumeSizeHint => '例: 50';

  @override
  String get archiveCompressionStoreTitle => '無圧縮 (0) — 圧縮なし';

  @override
  String get archiveCompressionFastTitle => '高速 (1–3) — すばやく圧縮';

  @override
  String get archiveCompressionNormalTitle => '標準 (5) — バランス';

  @override
  String get archiveCompressionUltraTitle => '最高 (9) — 最小サイズ';

  @override
  String get fileAssocDocumentViewer => 'アプリ内ドキュメントビューア';

  @override
  String get archiveCompressionMethodLabel => '圧縮方式';

  @override
  String get browserTabsEnabledTitle => 'ファイルマネージャーのタブを使用';

  @override
  String get browserTabsEnabledSubtitle => '複数の場所を開いたまま切り替えられます。';

  @override
  String get browserTabNew => '新しいタブ';

  @override
  String get browserTabClose => 'タブを閉じる';

  @override
  String get browserTabCloseOthers => '他のタブを閉じる';

  @override
  String get browserTabDuplicate => 'タブを複製';

  @override
  String get browserTabMoveToOtherPane => 'もう一方のペインに移動';

  @override
  String get browserTabOpenInNewTab => '新しいタブで開く';

  @override
  String browserTabLimitReached(int max) {
    return 'タブの上限に達しました（$max）';
  }

  @override
  String get browserTabCloseToLeft => '左側のタブを閉じる';

  @override
  String get browserTabCloseToRight => '右側のタブを閉じる';

  @override
  String get dualPaneEnabledTitle => '2ペイン表示を使用';

  @override
  String get dualPaneEnabledSubtitle =>
      '画面に十分な幅があるとき、開いている2つのタブを並べて表示します。ファイルマネージャーのタブが必要です。';

  @override
  String get pressBackAgainToExit => 'もう一度戻るを押すと終了します';

  @override
  String get tabEdgeSwipeLabel => 'タブのスワイプ操作';

  @override
  String get tabSwipeBetweenTabsTitle => 'タブ間のスワイプ';

  @override
  String get tabSwipeBetweenTabsOnDesc => 'フォルダ上で横にスワイプすると、次または前のタブに移動します。';

  @override
  String get tabSwipeBetweenTabsOffDesc =>
      'タブの切り替えはタブバーからのみ行います。下の2つの操作は画面のどこでも使えます。';

  @override
  String get tabSwipeRightOnFirstTab => '最初のタブで右にスワイプ';

  @override
  String get tabSwipeRightAnywhere => 'どこでも右にスワイプ';

  @override
  String get tabSwipeLeftOnLastTab => '最後のタブで左にスワイプ';

  @override
  String get tabSwipeLeftAnywhere => 'どこでも左にスワイプ';

  @override
  String get tabSwipeActionNewTab => '新しいタブを開く';

  @override
  String get tabSwipeActionOpenDrawer => 'サイドメニューを開く';

  @override
  String get hideSidebarTooltip => 'サイドメニューを非表示';

  @override
  String get showSidebarTooltip => 'サイドメニューを表示';

  @override
  String get tabSwipeActionLoopFirst => '最初のタブにループ';

  @override
  String get tabSwipeActionLoopLast => '最後のタブにループ';

  @override
  String get tabSwipeActionNothing => '何もしない';

  @override
  String get tabSwipeRightNothingDesc => 'サイドメニューは、画面の左端またはメニューボタンから引き続き開けます。';

  @override
  String get tabSwipeRightLoopDesc =>
      'サイドメニューは画面の左端またはメニューボタンから開きます。タブが1つだけの場合は、このスワイプで開きます。';

  @override
  String get tabSwipeNewTabsFromStripDesc => '新しいタブは、引き続きタブバーから開けます。';

  @override
  String get tabSwipePreviewFirstTab => '最初のタブ';

  @override
  String get tabSwipePreviewLastTab => '最後のタブ';

  @override
  String get appBarAtBottomLabel => 'アプリバーを下に表示';

  @override
  String get appBarAtBottomDesc => 'アプリバーを画面の上部から下部に移動し、親指で届きやすくします。';

  @override
  String get sectionNavigation => 'ナビゲーション';

  @override
  String get predictiveBackAnimationsLabel => '予測型「戻る」アニメーション';

  @override
  String get predictiveBackAnimationsDesc =>
      '前の画面に戻るときに、インタラクティブなプレビューとアニメーションを表示します。';

  @override
  String get selectByIconLabel => 'アイコンのタップで選択';

  @override
  String get selectByIconDesc =>
      'リスト表示で、ファイルまたはフォルダのアイコンをタップすると選択されます。オフにすると、アイコンをタップしても何も起こりません。';

  @override
  String get doubleClickToOpenLabel => 'ダブルクリックで開く';

  @override
  String get doubleClickToOpenDesc =>
      'クリックで項目を選択し、ダブルクリックで開きます。デスクトップのファイルマネージャーと同じ動作です。オフの場合は、1回のタップまたはクリックで開きます。';

  @override
  String get showFileExtensionsLabel => 'ファイルの拡張子を表示';

  @override
  String get showFileExtensionsDesc => 'ファイル名の末尾に拡張子を表示します。検索中は常に拡張子が表示されます。';

  @override
  String get itemActionsMenuTitle => 'アイテムの操作';

  @override
  String get itemActionsQuickRowHeader => 'クイック操作の行';

  @override
  String get itemActionsMenuListHeader => 'メニューリスト';

  @override
  String get itemActionsMoveToQuickRow => 'クイック操作の行に移動';

  @override
  String get itemActionsMoveToMenuList => 'メニューリストに移動';

  @override
  String get skinEditStarted => 'スキンエディターがオンになりました。どの画面でも浮かぶボタンで色を選んで変更できます。';

  @override
  String get skinEditSaved => 'スキンを保存しました';

  @override
  String get skinEditPickTooltip => '色を変える要素を選ぶ';

  @override
  String get skinEditPickStopTooltip => '選択を終了して通常どおりアプリを操作';

  @override
  String get skinEditDoneTooltip => '保存してスキンエディターを閉じる';

  @override
  String get skinEditHint => '要素をタップすると色を変更できます。スポイトをもう一度タップすると通常どおり操作できます。';

  @override
  String get skinEditLayersTitle => 'この位置の色';

  @override
  String get skinEditAlsoUsedBy => '同じ色は次でも使われています';

  @override
  String get skinEditClosest => 'この色と完全に一致するスキンカラーはありません。最も近い色です。';

  @override
  String get skinEditNoMatch => 'この位置ではスキンカラーが直接使われていません。リストから色を選んでください。';

  @override
  String get skinEditAllColors => 'すべての色';

  @override
  String get skinEditBackToEditor => 'カラーエディターに戻る';

  @override
  String get skinEditStatusInherited => '継承';

  @override
  String get skinEditReset => 'リセット';

  @override
  String get skinEditMoreOptions => 'すべての色とオプション';

  @override
  String get skinEditCollapse => 'パネルを折りたたむ';

  @override
  String get skinEditExpand => 'パネルを展開';

  @override
  String skinEditPageColors(String page) {
    return '$pageの色';
  }

  @override
  String get skinEditDockTop => 'パネルを上に移動';

  @override
  String get skinEditDockBottom => 'パネルを下に移動';

  @override
  String get skinEditEditorIndependent =>
      'テキストエディターは独自の色を使っているため、アプリのスキンに従うよう設定するまで、ここでの変更は反映されません。';

  @override
  String get cameraKeepShootingTooltip => '撮影後もそのまま撮影を続ける';

  @override
  String get cameraSegmentLengthOff => 'オフ';

  @override
  String cameraSegmentLengthMinutes(int minutes) {
    return '$minutes分';
  }

  @override
  String get cameraSegmentLengthTooltip => '録画を分割し、進行に合わせて順次保存する';

  @override
  String get cameraFrameRateAuto => '自動';

  @override
  String get cameraSegmentSpaceMessage =>
      '保管庫の空き容量が不足しています。録画を停止しました。保存できなかった部分は確認用に保持されます。';

  @override
  String get audioSegmentedStopTitle => '録音を停止しますか？';

  @override
  String get audioSegmentedStopMessage =>
      'ここまでに録音した分はすでに保管庫に保存されています。今すぐ停止して残りを保存しますか？';

  @override
  String get audioSegmentedStopAction => '停止して保存';

  @override
  String get audioUnsavedPartsTitle => '一部のパートが保存されませんでした';

  @override
  String audioUnsavedPartsMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '録音した$count個のパートを保存できませんでした。',
    );
    return '$_temp0空き容量を確保して再試行するか、破棄してください。';
  }

  @override
  String get segmentRetrySave => '再試行';

  @override
  String get imageEditorActionAuto => '自動';

  @override
  String get imageEditorActionFlip => '反転';

  @override
  String get imageEditorActionRotate => '回転';

  @override
  String get imageEditorActionColor => '色';

  @override
  String get imageEditorActionOpacity => '不透明度';

  @override
  String get imageEditorActionStyle => 'スタイル';

  @override
  String get imageEditorExportSave => 'エクスポート / 保存';

  @override
  String get imageEditorRevertOriginal => '元に戻す';

  @override
  String get imageEditorTuneImageToolLabel => '画像調整';

  @override
  String get imageEditorLooksToolLabel => 'スタイル';

  @override
  String get imageEditorLookCurrent => '現在';

  @override
  String get imageEditorLookPortrait => 'ポートレート';

  @override
  String get imageEditorLookDramatic => 'ドラマチック';

  @override
  String get imageEditorLookVintage => 'ビンテージ';

  @override
  String get imageEditorTuneAmbiance => 'アンビアンス';

  @override
  String get imageEditorTuneWarmth => '色温度';

  @override
  String get imageEditorTuneShadows => 'シャドウ';

  @override
  String get imageEditorCropAspectDin => 'DIN';

  @override
  String get imageEditorAngle => '角度';

  @override
  String get imageEditorTextPlaceholder => 'ダブルタップしてテキストを変更';

  @override
  String imageEditorPhotoLabel(int index) {
    return '写真 $index';
  }

  @override
  String get cameraPauseRecordingTooltip => '録画を一時停止';

  @override
  String get cameraResumeRecordingTooltip => '録画を再開';

  @override
  String get cameraSnapshotTooltip => '録画中に写真を撮影';

  @override
  String get cameraPauseFailedMessage => '録画の一時停止または再開ができませんでした';

  @override
  String get floatingPlayerTitle => 'フローティング動画プレーヤー';

  @override
  String get floatingPlayerSubtitle =>
      '動画の再生中にプレーヤーを閉じると、移動できる小さなウィンドウで再生を続けます。';

  @override
  String get keepScreenOnPlaybackTitle => '再生中は画面を点灯したままにする';

  @override
  String get keepScreenOnImagesTitle => '画像の表示中は画面を点灯したままにする';

  @override
  String get keepScreenOnImagesIdleTitle => '操作がない状態がこの時間続いたら解除';

  @override
  String get keepScreenOnImagesIdleNeverSubtitle =>
      '画像を開いている間は画面が点灯したままになるため、画面の消灯を待つロックは作動しません';

  @override
  String get floatingPlayerExpandTooltip => '拡大';

  @override
  String get floatingPlayerAudioOnly => '音声のみ';

  @override
  String get masterLockTitle => 'マスターロック';

  @override
  String get masterLockInactiveSubtitle => 'アプリを開く際にパスワード、PIN、またはパターンを要求する';

  @override
  String get masterLockChooseTitle => 'アプリのロック方法を選択';

  @override
  String get masterLockBackupTitle => 'バックアップ用のロック解除を追加';

  @override
  String get masterLockBackupMessage =>
      '生体認証によるロック解除には、予備としてパスワード、PIN、パターンのいずれかが必要です。あわせて設定してください。';

  @override
  String get masterCredentialPassword => 'パスワード';

  @override
  String get masterCredentialPattern => 'パターン';

  @override
  String get masterCredentialSet => '設定済み';

  @override
  String get masterCredentialNotSet => '未設定';

  @override
  String get duressMasterLockRequired =>
      '強要解除を設定する前に、セキュリティでマスターロックを有効にする必要があります。';

  @override
  String get skinTokenGroupSurface => 'サーフェス';

  @override
  String get skinTokenGroupContent => 'テキストとアイコン';

  @override
  String get skinTokenGroupBorder => '枠線';

  @override
  String get skinTokenGroupChrome => 'トップバー';

  @override
  String get skinTokenGroupAction => 'ボタン';

  @override
  String get skinTokenGroupControl => 'スイッチとスライダー';

  @override
  String get skinTokenGroupChoice => 'チップとセグメント';

  @override
  String get skinTokenGroupSelection => '選択項目';

  @override
  String get skinTokenGroupOverlay => 'メニュー、ダイアログ、シート';

  @override
  String get skinTokenGroupFloating => 'フローティング要素';

  @override
  String get skinTokenSurfacePage => 'ページ背景';

  @override
  String get skinTokenSurfaceCard => 'カードと行';

  @override
  String get skinTokenSurfaceCardActive => 'アクティブなカード';

  @override
  String get skinTokenSurfaceTile => 'タイルとサムネイル';

  @override
  String get skinTokenSurfaceField => '入力フィールド';

  @override
  String get skinTokenContentPrimary => 'メインテキスト';

  @override
  String get skinTokenContentSecondary => 'セカンダリテキスト';

  @override
  String get skinTokenContentIcon => 'アイコン';

  @override
  String get skinTokenBorderDivider => '区切り線';

  @override
  String get skinTokenBorderOutline => 'アウトライン';

  @override
  String get skinTokenBorderFocus => 'フォーカスリング';

  @override
  String get skinTokenChromeOnTopBar => 'トップバーのテキストとアイコン';

  @override
  String get skinTokenActionPrimary => '塗りつぶしボタン';

  @override
  String get skinTokenActionOnPrimary => '塗りつぶしボタンのラベル';

  @override
  String get skinTokenActionTonal => 'トナルボタン';

  @override
  String get skinTokenActionOnTonal => 'トナルボタンのラベル';

  @override
  String get skinTokenActionText => 'テキストおよびアウトラインボタン';

  @override
  String get skinTokenControlActive => 'コントロールのオン状態';

  @override
  String get skinTokenControlOnActive => 'スイッチのつまみとチェックマーク';

  @override
  String get skinTokenControlTrack => 'コントロールの軌道';

  @override
  String get skinTokenControlInactive => 'コントロールのオフ状態';

  @override
  String get skinTokenChoiceBackground => 'チップ';

  @override
  String get skinTokenChoiceSelected => '選択されたチップ';

  @override
  String get skinTokenChoiceOnSelected => '選択チップのラベル';

  @override
  String get skinTokenChoiceBorder => 'チップの枠線';

  @override
  String get skinTokenSelectionFill => '選択された行';

  @override
  String get skinTokenSelectionOn => '選択行のテキストとアイコン';

  @override
  String get skinTokenOverlayMenu => 'メニュー';

  @override
  String get skinTokenOverlayOnMenu => 'メニューテキスト';

  @override
  String get skinTokenOverlayDialog => 'ダイアログ';

  @override
  String get skinTokenOverlayOnDialog => 'ダイアログのタイトル';

  @override
  String get skinTokenOverlaySheet => 'ボトムシート';

  @override
  String get skinTokenOverlayOnSheet => 'ボトムシートのテキスト';

  @override
  String get skinTokenOverlayScrim => 'ダイアログ背面の暗転';

  @override
  String get skinTokenFloatingFab => '丸い追加ボタン';

  @override
  String get skinTokenFloatingOnFab => '丸い追加ボタンのアイコン';

  @override
  String get skinTokenFloatingToast => 'メッセージピル';

  @override
  String get skinTokenFloatingOnToast => 'メッセージピルのテキスト';

  @override
  String get skinTokenFloatingTooltip => 'ツールチップ';

  @override
  String get skinTokenFloatingOnTooltip => 'ツールチップのテキスト';

  @override
  String get skinTokenGroupAccent => 'アクセントカラー';

  @override
  String get skinTokenGroupStatus => 'ステータスとエラー';

  @override
  String get skinTokenSurfacePanel => 'パネル';

  @override
  String get skinTokenChromeBar => 'バーとタブストリップ';

  @override
  String get skinTokenAccentPrimary => 'アクセント';

  @override
  String get skinTokenAccentSecondary => 'セカンダリアクセント';

  @override
  String get skinTokenAccentTertiary => 'ターシャリアクセント';

  @override
  String get skinTokenAccentTertiaryContainer => 'ターシャリアクセントの塗りつぶし';

  @override
  String get skinTokenAccentOnTertiaryContainer => 'ターシャリアクセント塗りつぶしのテキスト';

  @override
  String get skinTokenStatusDanger => 'エラーと削除';

  @override
  String get skinTokenStatusOnDanger => 'エラーカラー上のテキスト';

  @override
  String get skinTokenStatusDangerContainer => 'エラーメッセージの塗りつぶし';

  @override
  String get skinTokenStatusOnDangerContainer => 'エラーメッセージのテキスト';

  @override
  String get skinTokenStatusInfo => '情報メッセージの塗りつぶし';

  @override
  String get skinTokenStatusOnInfo => '情報メッセージのテキスト';

  @override
  String get bookReaderOpenFailed => 'この本を開けませんでした';

  @override
  String get comicNoPages => 'このコミックに画像が見つかりません';

  @override
  String get comicPageLoadFailed => 'このページを読み込めませんでした';

  @override
  String get comicReadingDirectionRtl => '右から左へ読む';

  @override
  String get comicReadingDirectionLtr => '左から右へ読む';

  @override
  String get epubTextSize => '文字サイズ';

  @override
  String get epubThemeOriginal => 'オリジナル';

  @override
  String epubChapterFallbackTitle(int number) {
    return '第$number章';
  }

  @override
  String get bookReaderSettingsTitle => 'リーダー設定';

  @override
  String get bookReaderTextSection => 'テキスト';

  @override
  String get bookReaderReadingModeTitle => '読書モード';

  @override
  String get bookReaderPageFlippingLabel => 'ページめくり';

  @override
  String get bookReaderColorModeLabel => 'カラーモード';

  @override
  String get bookReaderTextDirectionLabel => 'テキストの方向';

  @override
  String get bookReaderTwoPageLandscapeLabel => '横向きで2ページ表示';

  @override
  String get bookReaderPageMarginsLabel => 'ページ余白';

  @override
  String get bookReaderFontFaceLabel => 'フォント';

  @override
  String get bookReaderFontPublisherDefault => '出版社の既定';

  @override
  String get bookReaderFontSerif => 'セリフ';

  @override
  String get bookReaderFontSansSerif => 'サンセリフ';

  @override
  String get bookReaderFontMonospace => '等幅';

  @override
  String get bookReaderFontWeightLabel => 'フォントの太さ';

  @override
  String get bookReaderLineSpacingLabel => '行間';

  @override
  String get bookReaderTextAlignmentLabel => 'テキスト配置';

  @override
  String get bookReaderTextAlignLeft => '左揃え';

  @override
  String get bookReaderTextAlignJustified => '両端揃え';

  @override
  String get bookReaderTextAlignCenter => '中央揃え';

  @override
  String get bookReaderTextAlignRight => '右揃え';

  @override
  String get comicReaderModeSinglePage => '単ページ';

  @override
  String get comicReaderModeTwoPageSpread => '見開き';

  @override
  String get vaultSyncBrowseAllButton => 'すべての項目を参照';

  @override
  String get vaultSyncExplorerTitle => '両方のストレージを参照';

  @override
  String get vaultSyncExplorerEmptyTitle => '表示するものがありません';

  @override
  String get vaultSyncExplorerEmptyMessage => 'このフォルダにはこのフィルターに一致する項目がありません。';

  @override
  String get vaultSyncExplorerLoadFailedTitle => 'このフォルダを読み取れませんでした';

  @override
  String get vaultSyncExplorerLoadFailedMessage =>
      '2つのストレージのうち一方の一覧を取得できませんでした。両方がロック解除済みで接続されていることを確認して、もう一度お試しください。';

  @override
  String get vaultSyncFilterAll => 'すべて';

  @override
  String get vaultSyncFilterDifferences => '相違点';

  @override
  String get vaultSyncFilterNewer => '新しいコピー';

  @override
  String get vaultSyncFilterConflicts => '確認が必要';

  @override
  String get vaultSyncFilterDeletions => '削除';

  @override
  String get vaultSyncFilterNoMatchesMessage => 'このフィルターに一致する項目はありません。';

  @override
  String get vaultSyncSortTooltip => '並べ替え';

  @override
  String get vaultSyncSortPath => 'パス';

  @override
  String get vaultSyncSortSize => 'サイズの大きい順';

  @override
  String get vaultSyncSortModified => '新しい順';

  @override
  String get vaultSyncSortStatus => 'ステータス';

  @override
  String get vaultSyncStatusInSync => '同期済み';

  @override
  String get vaultSyncStatusFolder => 'フォルダ';

  @override
  String vaultSyncDeletionsQueuedLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '削除$count件',
    );
    return '$_temp0';
  }

  @override
  String vaultSyncConfirmDeletionsMessage(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count個の項目を完全に削除しますか？元に戻せません。',
    );
    return '$_temp0';
  }

  @override
  String get vaultSyncResultsStaleMessage =>
      '削除後は結果が古くなっている可能性があります。もう一度比較して更新してください。';

  @override
  String vaultSyncSelectedCount(num count) {
    return '$count件選択中';
  }

  @override
  String vaultSyncOpenCopyAction(String side) {
    return '$sideのコピーを開く';
  }

  @override
  String get vaultSyncOpenFolderAction => 'フォルダを開く';

  @override
  String get vaultSyncShowInFolderAction => 'フォルダ内で表示';

  @override
  String get vaultSyncDeleteFromBothAction => '両方のストレージから削除';

  @override
  String vaultSyncDeleteBothSidesLabel(String left, String right) {
    return '$leftと$right';
  }

  @override
  String vaultSyncDeleteConfirmMessage(String where) {
    return 'これらの項目を$whereから、フォルダ内の内容も含めて完全に削除します。元に戻せません。';
  }

  @override
  String vaultSyncDeleteDoneMessage(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件の項目を削除しました',
    );
    return '$_temp0';
  }

  @override
  String vaultSyncDeletePartialMessage(int deleted, int failed) {
    return '$deleted件を削除しましたが、$failed件は削除できませんでした';
  }

  @override
  String get vaultSyncCopyDoneMessage => 'コピーしました';

  @override
  String get vaultSyncCopyFailedMessage =>
      '一部の項目をコピーできませんでした。詳細は転送リストをご確認ください。';

  @override
  String vaultSyncOpenFailedMessage(String name) {
    return '$nameを開けませんでした';
  }

  @override
  String get vaultSyncDetailsNotOnThisSide => 'このストレージにはありません';

  @override
  String get vaultSyncDetailsFolder => 'フォルダ';

  @override
  String vaultSyncStatusNewerIn(String storage) {
    return '$storageの方が新しい';
  }

  @override
  String vaultSyncBadgeOnlyIn(int count, String storage) {
    return '$storageのみ$count件';
  }

  @override
  String vaultSyncBadgeNewerIn(int count, String storage) {
    return '$storageの方が新しい：$count件';
  }

  @override
  String vaultSyncFolderOnlyInDetail(String storage) {
    return 'フォルダ — $storageのみ';
  }

  @override
  String get vaultSyncDirectionOneWay => '一方向にコピー';

  @override
  String get vaultSyncDirectionOneWaySubtitle =>
      '新規・更新ファイルを表示された方向にコピーします。コピー元は変更されません。';

  @override
  String get vaultSyncDirectionMirror => 'ミラー同期';

  @override
  String get vaultSyncDirectionMirrorSubtitle =>
      'コピー先を完全なコピーで置き換えます。コピー先にのみある項目は削除されます。';

  @override
  String vaultSyncActionCopyTo(String storage) {
    return 'コピー → $storage';
  }

  @override
  String vaultSyncCopyNowToAction(String storage) {
    return '今すぐ$storageにコピー';
  }

  @override
  String vaultSyncDeleteFromAction(String storage) {
    return '$storageから削除';
  }

  @override
  String vaultSyncPlanDeleteFrom(String storage) {
    return '同期時に$storageから削除';
  }

  @override
  String vaultSyncFilterOnlyIn(String storage) {
    return '$storageのみ';
  }

  @override
  String get vaultSyncChooseFirstStorage => '1つ目のストレージを選択';

  @override
  String get vaultSyncChooseSecondStorage => '2つ目のストレージを選択';

  @override
  String get vaultSyncChangeButton => '変更';

  @override
  String get vaultSyncChooseButton => '選択';

  @override
  String get vaultSyncChooseStorageTitle => 'ストレージを選択';

  @override
  String get vaultSyncChooseStorageHint => 'まずストレージを選び、次にその中で比較するフォルダを選びます。';

  @override
  String get vaultSyncCurrentStorageBadge => '現在';

  @override
  String vaultSyncPickFolderTitle(String storage) {
    return '$storage内のフォルダ';
  }

  @override
  String get vaultSyncDirectionSectionTitle => '方向';

  @override
  String get vaultSyncDirectionMirrorWarning => 'ファイルを削除';

  @override
  String get vaultSyncDirectionSourceLabel => 'コピー元';

  @override
  String get vaultSyncDirectionTargetLabel => 'コピー先';

  @override
  String get vaultSyncDirectionSwapButton => '入れ替え';

  @override
  String get vaultSyncDirectionRecommendedLabel => 'おすすめ';

  @override
  String get categoriesSectionTitle => 'カテゴリ';

  @override
  String get categoryShortcutsTitle => 'カテゴリのショートカット';

  @override
  String get categoryShortcutsEnable => 'カテゴリのショートカットを表示';

  @override
  String get categoryShortcutsEnableSubtitle =>
      'すべてのストレージの画像、動画、音声、ドキュメントをドロワーに表示';

  @override
  String get categoryShortcutsRestore => 'デフォルトのショートカットに戻す';

  @override
  String get categorySourceAll => 'すべてのストレージ';

  @override
  String get categorySourceTooltip => 'ソースを選択';

  @override
  String get categoryFolderStructure => '元のフォルダー構造を表示';

  @override
  String categoryScanning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'スキャン中… $count 個のフォルダーを確認済み',
    );
    return '$_temp0';
  }

  @override
  String get categoryEmpty => 'このカテゴリには何も見つかりませんでした';

  @override
  String get categoryNoVaultsUnlocked => 'ロック解除された保管庫はありません';

  @override
  String get categoryScanLimitReached => '結果が不完全な可能性があります — スキャンが上限に達しました。';

  @override
  String get categoryShareOneSource => '共有するには、一度に1つのストレージからファイルを選択してください。';

  @override
  String categoryClipboardReady(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個のファイルを貼り付ける準備ができました',
    );
    return '$_temp0 — 貼り付けるフォルダーを開いてください';
  }

  @override
  String get categoryIndexInVaultsTitle => '保管庫内にカテゴリのインデックスを保持';

  @override
  String get categoryIndexInVaultsSubtitle =>
      'カテゴリを開くと、各保管庫の設定フォルダ内に暗号化して保存され、次回はファイルがすぐに表示されます。スマートフォンには何も保存されません。';

  @override
  String get categoryIndexClear => 'カテゴリのインデックスを消去';

  @override
  String get categoryIndexClearSubtitle => 'ロック解除されたすべての保管庫からインデックスを削除';

  @override
  String get categoryIndexCleared => 'カテゴリのインデックスを消去しました';

  @override
  String get lockFlushRefusedTitle => 'デバイスに書き込めませんでした';

  @override
  String lockFlushRefusedMessage(String name) {
    return 'デバイスが最新の変更を受け付けなかったため、$name はロックされませんでした。変更はまだアプリ内に保持されています。接続を確認して再試行するか、そのままロックして変更を破棄してください。';
  }

  @override
  String get lockAnywayButton => 'このままロック';

  @override
  String vaultListingHiddenEntryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件の項目が表示されていません',
      zero: '表示されていない項目はありません',
    );
    return '$_temp0';
  }

  @override
  String get vaultListingDetails => '詳細';

  @override
  String get vaultListingSymbolicLinksTitle => 'ショートカット';

  @override
  String get vaultListingSymbolicLinksNote =>
      'ショートカットはタップすると参照先を開きます。相対パスの参照先はこの保管庫内にとどまり、絶対パスやリンク切れの参照先は開けません。';

  @override
  String get vaultListingHiddenEntriesTitle => '表示されていない項目';

  @override
  String get vaultListingHiddenEntriesBody =>
      'これらの項目は保管庫内にありますが、一覧に表示できませんでした。同期アプリが競合コピー（例: \"name (1)\"）を作成した場合や、アップロードが完了していない場合によく発生します。競合コピーはパソコン版 Cryptomator で解決できます。ここでは何も変更または削除されていません。';

  @override
  String get vaultListingTargetUnreadable => '(リンク先を読み取れません)';

  @override
  String get vaultListingLinkTargetCopied => 'リンク先をコピーしました';

  @override
  String get galleryFilterTooltip => 'フィルター';

  @override
  String get galleryFilterMenuOpen => 'フィルター…';

  @override
  String get galleryFilterClearAll => 'フィルターを解除';

  @override
  String get galleryFilterClear => 'クリア';

  @override
  String get galleryFilterMatchAny => 'いずれか';

  @override
  String get galleryFilterMatchAll => 'すべて';

  @override
  String get galleryFoldersMenu => 'ギャラリーのフォルダ';

  @override
  String get galleryFoldersHint =>
      'ギャラリーがスキャンするフォルダ（サブフォルダを含む）を選びます。何も選ばない場合は、ストレージ全体をスキャンします。';

  @override
  String galleryFilterShownOfTotal(int shown, int total) {
    return '$total件中$shown件を表示';
  }

  @override
  String galleryFilterTotal(int count) {
    return '合計: $count件';
  }

  @override
  String galleryFilterIndexing(int done, int total) {
    return '写真の詳細を読み込み中: $done/$total。タグ、場所、カメラは読み込みが進むにつれて表示されます。';
  }

  @override
  String get galleryFilterSearchHint => 'タグ、場所、カメラ、フォルダーを検索…';

  @override
  String get galleryFilterTapHint => 'タップでそれだけを表示、長押しで除外します。';

  @override
  String get galleryFilterGroupBy => 'グループ化';

  @override
  String galleryFilterShowAll(int count) {
    return 'すべて（$count）';
  }

  @override
  String get galleryFilterShowFewer => '少なく表示';

  @override
  String get galleryGroupNone => 'なし';

  @override
  String get galleryGroupDay => '日';

  @override
  String get galleryGroupMonth => '月';

  @override
  String get galleryGroupYear => '年';

  @override
  String get galleryGroupFolder => 'フォルダー';

  @override
  String get galleryGroupType => '種類';

  @override
  String get galleryGroupPlace => '場所';

  @override
  String get galleryGroupCamera => 'カメラ';

  @override
  String get galleryFilterSectionType => '種類';

  @override
  String get galleryFilterSectionTags => 'タグ';

  @override
  String get galleryFilterSectionPlaces => '場所';

  @override
  String get galleryFilterSectionCameras => 'カメラ';

  @override
  String get galleryFilterSectionRating => '評価';

  @override
  String get galleryFilterSectionSize => 'ファイルサイズ';

  @override
  String get galleryFilterSectionFolders => 'フォルダー';

  @override
  String get galleryFilterSectionMissing => '未設定';

  @override
  String get galleryTypePhotos => '写真';

  @override
  String get galleryTypeVideos => '動画';

  @override
  String get galleryTypeAnimated => 'アニメーション';

  @override
  String get galleryOrientationLandscape => '横向き';

  @override
  String get galleryOrientationPortrait => '縦向き';

  @override
  String get galleryOrientationSquare => '正方形';

  @override
  String get gallerySizeSmall => '1 MB 未満';

  @override
  String get gallerySizeMedium => '1 – 10 MB';

  @override
  String get gallerySizeLarge => '10 MB 超';

  @override
  String get galleryMissingLocation => '位置情報なし';

  @override
  String get galleryMissingTags => 'タグなし';

  @override
  String get galleryMissingCamera => 'カメラ情報なし';

  @override
  String get galleryMissingDateTaken => '撮影日なし';

  @override
  String galleryPlaceHintCity(int km) {
    return '最寄りの都市（$km km 以内）';
  }

  @override
  String galleryPlaceHintCoordinates(int km) {
    return '$km km 以内に都市なし: 座標でグループ化';
  }

  @override
  String get cryptomatorBackupKeyFilesTitle => 'ロック解除時にキーファイルをバックアップ';

  @override
  String get cryptomatorBackupKeyFilesSubtitle =>
      'デスクトップ版 Cryptomator と同様に、masterkey.cryptomator と vault.cryptomator のコピーを元のファイルの隣に保存します。次回のロック解除から有効です。読み取り専用のセッションでは書き込みません。';

  @override
  String get cryptomatorUpgradeTitle => '保管庫の形式をアップグレード';

  @override
  String get cryptomatorUpgradeSubtitle => 'この保管庫は古い形式 7 を使用しています。';

  @override
  String get cryptomatorUpgradeLockFirst => 'アップグレードするには保管庫をロックしてください';

  @override
  String get cryptomatorUpgradeWarning =>
      'アップグレードすると、この保管庫は形式 8 に変更されます。元に戻すことはできず、その後は 1.6 より前のバージョンの Cryptomator ではこの保管庫を開けなくなります。\n\n現在のキーファイルのコピーは masterkey.cryptomator.<id>.bkup として保持されます。別のアプリがこの保管庫を同期している場合は、先に同期が完了するまで待ってください。';

  @override
  String get cryptomatorUpgradeConfirm => '元に戻せないことを理解しました';

  @override
  String get cryptomatorUpgradeAction => 'アップグレード';

  @override
  String get cryptomatorUpgradedMessage => '保管庫を形式 8 にアップグレードしました';

  @override
  String get cryptomatorUpgradeUnlockedError => '先に保管庫をロックしてください';

  @override
  String get cryptomatorConfigMissingWarning =>
      'vault.cryptomatorがありません。別のアプリがこの保管庫を同期中の場合は、完了を待ってからもう一度お試しください。アップグレードはしないでください。';

  @override
  String get cryptomatorUpgradeFailedMessage => '保管庫をアップグレードできませんでした';

  @override
  String get newSymbolicLinkTitle => '新規シンボリックリンク';

  @override
  String get symbolicLinkNameHint => 'リンク名';

  @override
  String get symbolicLinkTargetHint => 'リンク先';

  @override
  String get symbolicLinkTargetHelper =>
      '入力したとおりに保存されます。相対パスの参照先は、開くときにこの保管庫内で解決され、絶対パスは辿られません。';

  @override
  String get symbolicLinkTargetTooLong => 'リンク先が長すぎます（最大 32,767 バイト）';

  @override
  String get symbolicLinkTargetInvalid => 'リンク先に null 文字は使えません';

  @override
  String get symbolicLinkNameTaken => 'この名前のファイル、フォルダ、またはリンクはすでに存在します';

  @override
  String get deleteSymbolicLinkTitle => 'シンボリックリンクを削除しますか？';

  @override
  String deleteSymbolicLinkMessage(String name) {
    return 'リンク「$name」を削除しますか？削除されるのはリンクだけで、参照先は削除されません。';
  }

  @override
  String get symbolicLinkRenameTitle => 'シンボリックリンクの名前を変更';

  @override
  String get symbolicLinkBrowseTarget => '保管庫を参照';

  @override
  String get symbolicLinkSelectTargetTitle => 'ショートカットのリンク先を選択';

  @override
  String get symbolicLinkSelectThisFolder => 'このフォルダーを選択';

  @override
  String get symbolicLinkPickerLoadError => 'このフォルダーを読み込めませんでした';

  @override
  String get shortcutBadge => 'ショートカット';

  @override
  String get emptyFolder => 'このフォルダーは空です';

  @override
  String get symbolicLinkTargetHelperRelative =>
      'このコンテナ内の相対パスを指定してください。参照先が存在しなくても構いません。リンクの名前変更や削除は参照先に影響しません。';

  @override
  String get symbolicLinkTargetOutsideVault =>
      'リンク先はこのコンテナー内に収まる相対パスである必要があります。';

  @override
  String get symbolicLinkPickerUnresolvable =>
      'ここからは相対的なリンク先を作成できません。リンク先を直接入力してください。';

  @override
  String get editMetadataAction => 'メタデータを編集';

  @override
  String get editTagsAction => 'タグを編集';

  @override
  String get editDateTimeAction => '日付と時刻を編集';

  @override
  String get removeMetadataAction => 'メタデータを削除';

  @override
  String get metadataFormatsNote =>
      'タグ、日付、削除はJPEG、PNG、WebP画像に書き込まれ、日付はHEICにも書き込まれます。それ以外のファイルは更新日のみが変更されます。';

  @override
  String get metadataReadOnlyMessage => 'この保管庫は読み取り専用です';

  @override
  String get tagsAddHint => 'タグをカンマ区切りで追加';

  @override
  String get tagsNoneYet => 'タグはまだありません';

  @override
  String get dateModeSet => '設定';

  @override
  String get dateModeShift => 'ずらす';

  @override
  String get dateModeFromModified => '更新日時から';

  @override
  String get dateModeFromName => 'ファイル名から';

  @override
  String get dateShiftLater => '後へ';

  @override
  String get dateShiftEarlier => '前へ';

  @override
  String get dateDaysLabel => '日';

  @override
  String get dateHoursLabel => '時間';

  @override
  String get dateMinutesLabel => '分';

  @override
  String get dateAlsoSetModified => 'ファイルの更新日時も設定する';

  @override
  String dateFromNameMatches(int matched, int total) {
    return '$total 件中 $matched 件のファイル名に日付が含まれています';
  }

  @override
  String get stripExifLabel => 'Exif（カメラ、日付、位置情報）';

  @override
  String get stripXmpLabel => 'XMP（タグ、評価、編集データ）';

  @override
  String get stripIptcLabel => 'IPTC / Photoshop（キャプション、クレジット）';

  @override
  String get stripCommentsLabel => 'コメント';

  @override
  String get stripIccLabel => 'カラープロファイル（色が変わる場合があります）';

  @override
  String get stripKeepOrientationLabel => '向きを保持';

  @override
  String get stripKeepOrientationDesc => '保持しないと、横向きで撮影した写真が回転して表示されることがあります';

  @override
  String get stripWarning => 'ファイルを書き換えます。元に戻すことはできません。';

  @override
  String metadataProgress(int done, int total) {
    return '$total 件中 $done 件を更新中';
  }

  @override
  String metadataResultUpdated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件のファイルを更新しました',
    );
    return '$_temp0';
  }

  @override
  String get metadataResultUnchanged => '変更の必要はありませんでした';

  @override
  String metadataResultSkipped(int count) {
    return '$count 件をスキップ（非対応）';
  }

  @override
  String metadataResultFailed(int count) {
    return '$count 件が失敗';
  }

  @override
  String get showNoMediaFoldersLabel => '.nomedia フォルダーを表示';

  @override
  String get showNoMediaFoldersDesc =>
      'ギャラリーアプリが通常スキップする、.nomediaが置かれたフォルダも含めます';

  @override
  String get motionPhotoCopyNote =>
      '編集後のコピーは静止画になります。元のファイル、そのEXIFメタデータ、埋め込み動画は変更されません。';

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
      '保存された写真の詳細を削除します。閲覧すると索引が再構築されます。';

  @override
  String get galleryMetadataIndexClearedMessage =>
      'Gallery metadata index cleared.';

  @override
  String get musicIndexClearAction => 'Clear saved music index';

  @override
  String get musicIndexClearConfirmTitle => 'Clear saved music index?';

  @override
  String get musicIndexClearConfirmMessage =>
      '保存された曲の詳細を削除します。次にミュージックモードを開くと索引が再構築されます。';

  @override
  String get musicIndexClearedMessage => 'Music index cleared.';

  @override
  String get clearSavedIndexButton => 'Clear index';

  @override
  String get appIndexClearedUnlockMessage =>
      'アプリのストレージ内のコピーを消去しました。保管庫内のインデックスのコピーも消去するには、書き込み権限付きで保管庫を開いてください。';

  @override
  String get savedIndexClearFailedMessage =>
      'Could not clear all saved index data.';

  @override
  String get libraryStorageReadOnly =>
      'Vault is read-only; the music index is not saved.';

  @override
  String get clearLocalStorageThumbnailCacheMessage =>
      'ローカルストレージのキャッシュ済みサムネイルを削除します。メディアを閲覧すると再生成されます。';

  @override
  String vcToolsDetectedFormat(String format) {
    return '検出された形式: $format';
  }

  @override
  String get vcToolsUnencryptedDetected => '暗号化されていないようです。このツールには暗号化コンテナーが必要です';

  @override
  String get vcToolsAssumingVeraCrypt => '自動検出できません。VeraCrypt として扱います';

  @override
  String get vcToolsManualFormat => '手動で設定';

  @override
  String get vcToolsExpandInsufficientSpaceForSize =>
      'このサイズに必要な空き容量がデバイスにありません。';

  @override
  String vcToolsNewSizePreview(String size) {
    return '新しいサイズ: $size';
  }

  @override
  String vcToolsNewSizePreviewWithAdded(String size, String added) {
    return '新しいサイズ: $size（+$added）';
  }

  @override
  String get vcToolsFileSize => 'ファイルサイズ';

  @override
  String get vcToolsCurrentSize => '現在のサイズ';

  @override
  String vcToolsFreeOnDevice(String size) {
    return 'デバイスの空き容量: $size';
  }

  @override
  String get vcToolsSetExactTotalInstead => '代わりに合計サイズを指定';

  @override
  String get vcToolsBitLockerDiskImageSizeHint =>
      'ディスクイメージ（VHD/VHDX）の場合は、ファイルサイズではなく仮想ディスクの新しい合計サイズを入力してください。';

  @override
  String get vcToolsNewTotalSize => '新しい合計サイズ';

  @override
  String get vcToolsAddSize => '追加するサイズ';

  @override
  String vcToolsQuickAddGiB(String amount) {
    return '+$amount GiB';
  }

  @override
  String get vcToolsDoubleSize => '2 倍にする';

  @override
  String get vcToolsSizeMustExceedCurrent => '新しいサイズは現在のサイズより大きくしてください。';

  @override
  String get vcToolsInsufficientFreeSpace => 'デバイスの空き容量が不足しています。';

  @override
  String get vcToolsContainerSectionHeader => 'コンテナー';

  @override
  String get vcToolsCredentialsSectionHeader => '認証情報';

  @override
  String get vcToolsVolumeOptionsSectionHeader => 'ボリュームのオプション';

  @override
  String get vcToolsDetectingFormat => '検出中…';

  @override
  String get indexesAndThumbnailsTitle => 'インデックスとサムネイル';

  @override
  String get resetFileManagerSettingsTitle => 'ファイルマネージャーの設定をリセットしますか？';

  @override
  String get resetFileManagerSettingsMessage =>
      'この画面のすべての設定を、タブ、レイアウト、ツールバー、グリッド、サムネイル、ビューア、スキンも含めて既定値に戻します。ファイル、ブックマーク、フォルダごとの設定は変更されません。';

  @override
  String get dropImportOverlayLabel => 'ドロップしてこのフォルダにインポート';

  @override
  String dropImportSkippedItems(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ドロップされた$count件の項目はインポートできません',
    );
    return '$_temp0';
  }

  @override
  String get dropVaultOverlayLabel => 'コンテナまたは保管庫フォルダをドロップして追加';

  @override
  String get dropVaultUnsupported => 'コンテナファイル、または保管庫フォルダ1つだけをドロップしてください。';

  @override
  String get pathFieldHint => 'パスを入力';

  @override
  String get editPathTooltip => 'パスを編集';

  @override
  String get goToPathTooltip => '移動';

  @override
  String get pathOutsideStorage => 'このパスはこのストレージの外にあります';

  @override
  String pathNotFound(String path) {
    return 'パスが見つかりません: $path';
  }

  @override
  String get browserTabOpenInNewWindow => '新しいウィンドウで開く';

  @override
  String get storageLocationLabel => '保存場所';

  @override
  String get storageLocationPicked => '場所を選択';

  @override
  String get storageLocationAppStorage => 'アプリ内ストレージ';

  @override
  String get appStorageCreateNote =>
      'アプリ専用のプライベートストレージに保存され、このアプリ以外はアクセスできません。アプリをアンインストールするかデータを消去すると削除されるため、重要なデータはバックアップしてください。';

  @override
  String get vaultNameLabel => '保管庫の名前';

  @override
  String get vaultNameRequired => '保管庫の名前が必要です';

  @override
  String get moveToAppStorageTile => 'アプリ内ストレージに移動';

  @override
  String get moveToAppStorageSubtitle => 'この保管庫をアプリ専用ストレージ内に保管します';

  @override
  String get moveOutOfAppStorageTile => 'アプリ内ストレージから移動';

  @override
  String get moveOutOfAppStorageSubtitle => 'この保管庫を選択した場所に保存します';

  @override
  String get relocateSaveChangesFirst => '保管庫を移動する前に、変更を保存するか破棄してください。';

  @override
  String get relocateToAppStorageTitle => 'アプリ内ストレージに移動しますか？';

  @override
  String get relocateToAppStorageBody =>
      '保管庫をアプリのプライベートストレージにコピーし、まずバイト単位で検証します。保存済みのパスワードと設定も一緒に移動します。';

  @override
  String get relocateFromAppStorageTitle => 'アプリ内ストレージから移動しますか？';

  @override
  String get relocateFromAppStorageBody =>
      '保管庫の保存先を選びます。そこにコピーし、まずバイト単位で検証します。保存済みのパスワードと設定も一緒に移動します。';

  @override
  String get appStorageRiskNote =>
      'アプリのストレージ内の保管庫は、アプリのアンインストール、データ消去、緊急ワイプの実行で削除されます。重要なデータはバックアップしてください。';

  @override
  String get relocateDeleteOriginal => 'コピーの検証後に元のデータを削除する';

  @override
  String get relocatePhaseCopying => '保管庫をコピーして確認しています…';

  @override
  String get relocatePhaseSwitching => '新しい場所に切り替えています…';

  @override
  String get relocatePhaseFinishing => '仕上げています…';

  @override
  String get relocatedToAppStorage => '保管庫をアプリ内ストレージに移動しました。';

  @override
  String get relocatedFromAppStorage => '保管庫をアプリ内ストレージから移動しました。';

  @override
  String get relocateNoteBiometricsDropped =>
      '生体認証によるロック解除は引き継げませんでした。パスワードでロックを解除し、生体認証を再設定してください。';

  @override
  String get relocateNoteAutomationReset =>
      'この保管庫の自動化アクセスがリセットされました。保管庫の自動化設定で再度オンにしてください。';

  @override
  String get relocateNoteOriginalLeftBehind =>
      '元のデータを削除できず、以前の場所に残っています。ご自身で削除できます。';

  @override
  String get relocateErrorUnlocked => '移動する前に保管庫をロックしてください。';

  @override
  String get relocateErrorUnsupported => 'この種類の保管庫は移動できません。';

  @override
  String get relocateErrorSplit => '分割コンテナは移動できません。先にパーツを結合してください。';

  @override
  String get relocateErrorNotVaultFolder => 'このフォルダには保管庫の設定ファイルがありません。';

  @override
  String get relocateErrorVerifyFailed =>
      'コピーが元のデータと一致しなかったため破棄しました。何も変更されていません。';

  @override
  String get relocateErrorSwitchFailed =>
      'コピーは作成されましたが、アプリがそちらに切り替えられなかったため削除しました。何も変更されていません。';

  @override
  String relocateErrorGeneric(String details) {
    return '保管庫を移動できませんでした。$details';
  }

  @override
  String get deleteAppStorageVaultTitle => 'この保管庫を削除しますか？';

  @override
  String deleteAppStorageVaultBody(String name) {
    return '「$name」はアプリ内に保存されているため、削除すると完全に失われます。バックアップがない限り、他にコピーはありません。';
  }

  @override
  String get deleteAppStorageVaultMoveOut => '代わりに移動する';

  @override
  String get deleteAppStorageVaultFailed => '保管庫を削除できませんでした。';

  @override
  String get dateModeToModified => '撮影日時から更新日時へ';

  @override
  String get dateToModifiedNote =>
      '各ファイルの更新日を撮影日に設定します。撮影日のないファイルはスキップされます。ファイルの内容自体は変更されません。';

  @override
  String get dashboardColumnFree => '空き容量';

  @override
  String get dashboardColumnUsage => '使用状況';

  @override
  String get newTabBehaviorLabel => '新しいタブを開くとき';

  @override
  String get newTabBehaviorDuplicate => '現在のタブを複製';

  @override
  String get newTabBehaviorDuplicateDesc => '手前のタブのコピーを同じ場所で開きます。';

  @override
  String get newTabBehaviorPrompt => '開く場所を尋ねる';

  @override
  String get newTabBehaviorPromptDesc => '選択できる場所の一覧を表示します。';

  @override
  String get newTabBehaviorSpecificStorage => '特定の場所を開く';

  @override
  String get newTabBehaviorSpecificStorageDesc =>
      '常に下で選んだ場所を開きます。開けない場合は、代わりに確認が表示されます。';

  @override
  String get newTabStorageLabel => '新しいタブの場所';

  @override
  String get newTabStorageUnavailable => '場所を利用できません';

  @override
  String get containerOpenedReadOnlyNoWriteAccess =>
      'Android がこのファイルに読み取りアクセスのみを許可したため、読み取り専用で開きました。';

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
      '一覧に表示されても開けないドライブがあります。ディスクを直接読み取るには、Linuxではrootまたは「disk」グループ、Windowsでは管理者権限が必要です。';

  @override
  String get driveInUseLabel => 'Mounted by the system';

  @override
  String get driveSystemLabel => 'System drive';

  @override
  String fileOpWinPercentComplete(int percent) {
    return '$percent% 完了';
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
    return '速度: $speed/秒';
  }

  @override
  String fileOpWinTimeRemaining(String time) {
    return '残り時間: $time';
  }

  @override
  String fileOpWinItemsRemaining(int count, String size) {
    return '残りの項目: $count ($size)';
  }

  @override
  String fileOpWinItemsRemainingNoSize(int count) {
    return '残りの項目: $count';
  }

  @override
  String get drawerArrangeTitle => 'サイドメニューを並べ替え';

  @override
  String get drawerArrangeRestore => 'デフォルトの順序に戻す';

  @override
  String get drawerArrangeSettingsSubtitle => '保管庫、ブックマーク、ストレージ、カテゴリの順序を選択';

  @override
  String get backgroundRecordingVideoLabel => '動画を録画中';

  @override
  String get backgroundRecordingAudioLabel => '音声を録音中';

  @override
  String get backgroundRecordingMinimizeTooltip => 'バックグラウンドで録音・録画を続ける';

  @override
  String get backgroundRecordingReturnLabel => 'レコーダーに戻る';

  @override
  String get backgroundRecordingBusyMessage =>
      'すでに録音または録画が進行中です。新しく開始する前に停止してください。';

  @override
  String get homeTitle => 'Home';

  @override
  String get homeArrangeTitle => 'ホームをカスタマイズ';

  @override
  String get homeArrangeSettingsSubtitle => 'ホーム画面のセクションの表示・非表示と並べ替え';

  @override
  String get homeArrangeRestore => 'デフォルトに戻す';

  @override
  String get homeAllSectionsHiddenTitle => 'ホームに表示する項目がありません';

  @override
  String get homeAllSectionsHiddenMessage =>
      'すべてのセクションが非表示です。ここから、またはサイドメニューの「ホーム」を長押ししてカスタマイズできます。';

  @override
  String get homeBookmarksEmptyMessage => 'ブックマークはまだありません';

  @override
  String get pdfViewerSecureSandboxFailed =>
      'セキュアなサンドボックスでPDFを読み込めませんでした。ドキュメントを表示できません。';

  @override
  String get pdfViewerRendererCrashed =>
      'このドキュメントの処理中にPDFレンダラーが予期せず停止しました。ボールトを保護するため、ドキュメントを閉じました。';

  @override
  String get quickCaptureSaveTargetTitle => 'どこに保存しますか？';

  @override
  String get quickCaptureSaveTargetVaultTitle => '保管庫';

  @override
  String get quickCaptureSaveTargetVaultSubtitle => '保管庫のロックを解除して、その中に保存します。';

  @override
  String get quickCaptureSaveTargetAppStorageTitle => 'アプリ内ストレージ';

  @override
  String get quickCaptureSaveTargetAppStorageSubtitle =>
      'ロック解除は不要です。保管庫に移動するまで、アプリ内で暗号化されたまま保持されます。';

  @override
  String get quickCaptureSaveTargetDeviceTitle => '端末のフォルダ';

  @override
  String quickCaptureSaveTargetDeviceSubtitle(String folder) {
    return '$folder に、暗号化されていない通常のファイルとして保存されます。他のアプリや、端末を手にした人なら誰でも見られます。';
  }

  @override
  String get quickCaptureSaveTargetDeviceUnusable =>
      '選択したフォルダは使用できなくなりました。クイックキャプチャの設定でもう一度選択してください。';

  @override
  String get quickCaptureSavedToAppStorageToast =>
      'アプリ内ストレージに保存しました。時間のあるときに保管庫へ移動してください。';

  @override
  String quickCaptureSavedToDeviceToast(String folder) {
    return '$folder に保存しました';
  }

  @override
  String get quickCaptureSaveWithoutUnlockSection => 'ロック解除せずに保存';

  @override
  String get quickCaptureInboxToggleTitle => 'アプリ内ストレージを選択肢に表示';

  @override
  String get quickCaptureInboxToggleSubtitle =>
      '保管庫に移動する時間ができるまで、キャプチャをアプリ内で暗号化したまま保持します。';

  @override
  String get quickCaptureDeviceToggleTitle => '端末のフォルダを選択肢に表示';

  @override
  String get quickCaptureDeviceToggleSubtitle =>
      '他のアプリから見える、暗号化されていないファイルとして保存します。保護なしで残してもかまわないキャプチャにのみ使用してください。';

  @override
  String get quickCaptureDeviceFolderNotChosen => 'フォルダが選択されていません';

  @override
  String get quickCaptureDeviceFolderUnusable => '利用できません。フォルダを選択し直してください。';

  @override
  String get quickCaptureInboxEntryTitle => '待機中のキャプチャ';

  @override
  String get quickCaptureInboxEntryEmpty => '待機中のものはありません';

  @override
  String quickCaptureInboxEntryCount(int count) {
    return '保管庫への移動待ち：$count';
  }

  @override
  String get captureInboxIntro =>
      'これらは保管庫のロックを解除せずに保存されました。保管庫に移動するまで、アプリ内で暗号化されたままです。';

  @override
  String get captureInboxEmpty => '待機中のキャプチャはありません。';

  @override
  String get captureInboxMoveAll => 'すべて保管庫に移動';

  @override
  String get captureInboxMoveOne => '保管庫に移動';

  @override
  String get captureInboxPhoto => '写真';

  @override
  String get captureInboxUnreadableTitle => '開けません';

  @override
  String get captureInboxUnreadableHint => 'キーが失われているため、削除のみ可能です。';

  @override
  String get captureInboxDeleteTitle => 'このキャプチャを削除しますか？';

  @override
  String get captureInboxDeleteBody => '完全に消去されます。この操作は元に戻せません。';

  @override
  String captureInboxMovedToast(String vault) {
    return '$vault に移動しました';
  }

  @override
  String get captureInboxMoveFailed => '一部のキャプチャを移動できませんでした。残りはここに残っています。';

  @override
  String get animatedThumbnailsLabel => 'アニメーションサムネイル';

  @override
  String get animatedThumbnailsOffOption => 'オフ';

  @override
  String get animatedThumbnailsGifsOption => 'GIF';

  @override
  String get animatedThumbnailsGifsAndVideosOption => 'GIFと動画';

  @override
  String get quickCaptureDefaultTargetTitle => '保存するとき';

  @override
  String get quickCaptureDefaultTargetAskTitle => '毎回確認する';

  @override
  String get quickCaptureDefaultTargetLastTitle => '前回と同じ';

  @override
  String get quickCaptureDefaultTargetHint => '✓ ボタンを長押しすると、その1回だけ別の保存先を選べます。';

  @override
  String get quickCaptureStashToggleTitle => '撮影のたびにすぐアプリ内ストレージへ保存';

  @override
  String get quickCaptureStashToggleSubtitle =>
      'プレビューも確認もなし：写真や撮り終えた動画は、その場で暗号化してアプリ内ストレージに保存されるので、続けて撮影できます。アプリ内ストレージが有効である必要があります。';

  @override
  String get quickCaptureStashSavedToast => 'アプリ内ストレージに保存しました';

  @override
  String get actionVerifyHash => 'ハッシュを検証';

  @override
  String get actionAnalyzeDirectory => 'フォルダーを分析';

  @override
  String get fileOpDiskFullKept =>
      'ディスクの空き容量が不足しています — すでにコピーされたファイルは保持されています。空き容量を増やしてから再開してください。';

  @override
  String get fileOpDestinationFailing =>
      '保存先への書き込みが繰り返し拒否されたため、転送を停止しました。すでにコピーされたファイルは保持されています。';

  @override
  String fileOpUnfinishedName(String name) {
    return '$name — 未完了';
  }

  @override
  String fileOpFilesDoneOfTotal(int done, int total) {
    return '$total 件中 $done 件のファイルが完了';
  }

  @override
  String get transferStopLock => '保管庫のロック時に一時停止しました';

  @override
  String get transferStopProcessEnded => 'アプリを閉じたため中断されました';

  @override
  String get transferResumeButton => '再開';

  @override
  String get transferRetryFailedButton => '失敗したファイルを再試行';

  @override
  String transferUnlockToResume(String name) {
    return '再開するには $name のロックを解除してください';
  }

  @override
  String transferNamesHidden(String name) {
    return '$name のロックを解除するまでファイル名は非表示になります';
  }

  @override
  String transferFilesSummary(int done, int failed, int pending) {
    return '$done 件完了 · $failed 件失敗 · $pending 件待機中';
  }

  @override
  String get transferFileDone => '完了';

  @override
  String get transferFileFailed => '失敗';

  @override
  String get transferFilePending => '待機中';

  @override
  String get transferFileRunning => 'コピー中';

  @override
  String get transferReasonSourceMissing => '元のファイルが見つかりません';

  @override
  String get transferReasonUnreadableSource => '元のファイルを読み取れませんでした';

  @override
  String get transferReasonCopyFailed => 'コピーできませんでした';

  @override
  String get transferReasonDestinationWrite => '保存先に書き込めませんでした';

  @override
  String get transferReasonDiskFull => '空き容量が不足しています';

  @override
  String get transferReasonParentFolder => '所属するフォルダを作成できませんでした';

  @override
  String get transferReasonUnexpected => '予期しないエラー';

  @override
  String get transferReasonMoveFailed => '移動できませんでした';

  @override
  String get transferOriginalNotRemoved => 'コピーされましたが、元の項目を削除できませんでした';

  @override
  String get transferOriginalsKept => 'すべてのファイルがコピーされるまで元のファイルは保持されます';

  @override
  String get transferFileIncomplete => '保存先に不完全なファイルがあり、再開時に置き換えられます';

  @override
  String get transferDiscardTitle => 'この転送を破棄しますか？';

  @override
  String get transferDiscardBody => 'すでにコピーされたファイルはそのまま残ります。これ以上コピーや削除は行われません。';

  @override
  String get transferDiscardIncompleteBody =>
      'すでにコピーされたファイルはそのまま残ります。保存先の一部のファイルは不完全であり、これを破棄すると自動的には整理されません。これ以上コピーや削除は行われません。';

  @override
  String get transferDiscardConfirm => '破棄';

  @override
  String get transferReasonSourceChanged => '元のファイルが変更されました';

  @override
  String get transferReasonAccessDenied => 'ストレージへのアクセスが必要です';

  @override
  String transferStorageUnavailable(String name) {
    return '$name は利用できません';
  }

  @override
  String get localTransferRecordsTitle => '再起動後にローカルコピーを再開';

  @override
  String get localTransferRecordsSubtitle => '端末内フォルダ間の未完了のコピーを暗号化して記録します';

  @override
  String get panicLevel2ShredAppVaultsTitle => 'レベル 2 でアプリ内ストレージの保管庫も完全消去する';

  @override
  String get panicLevel2ShredAppVaultsSubtitle =>
      'オフ: 保管庫のファイルは端末に残りますが、アプリは認識しなくなります。オン: ファイルもゼロで上書きして削除します。レベル 3 では常に完全消去されます。';

  @override
  String get mountAppStorageVaultTitle => 'アプリ内ストレージから保管庫を追加';

  @override
  String get mountAppStorageVaultSubtitle => 'パスワードでアプリ内ストレージの保管庫を探す';

  @override
  String get appStorageRecoverTitle => 'アプリ内ストレージの保管庫';

  @override
  String get appStorageRecoverBody =>
      'パスワードを入力してください。アプリ内ストレージ内でそのパスワードで開けた保管庫はすべてリストに再び追加されます。どれも開けなかった場合は何も起こらず、何も表示されません。';

  @override
  String get appStorageRecoverAction => '保管庫を探して追加';

  @override
  String get appStorageRecoverSearching => 'アプリ内ストレージを検索中…';

  @override
  String get lockAppOnSessionLockTitle => 'Lock App When the Computer Locks';

  @override
  String get lockAppOnSessionLockSubtitle =>
      'Show the lock screen as soon as you lock your computer or it goes to sleep';

  @override
  String get screenLockOnlyAutoLockOptionSubtitleDesktop =>
      'Locks only when you lock your computer or it goes to sleep — not when the app is backgrounded';

  @override
  String get transferDiscardDeleteTitle => 'この削除を破棄しますか？';

  @override
  String get transferDiscardDeleteBody => '削除済みの項目は削除されたままです。これ以上は削除されません。';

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
  String get transferPickFolderAgain => 'フォルダを選び直す';

  @override
  String transferFolderAccessLost(String name) {
    return '$name へのアクセスが失われました。続けるにはフォルダを選び直してください。';
  }

  @override
  String get transferFolderNotSame => 'ファイルのコピー先のフォルダではありません。';

  @override
  String get autoSyncIncludeLabel => '一致する項目のみ同期';

  @override
  String get autoSyncIncludeHelper =>
      '空欄にするとすべてを同期します。1行に1パターン：*.pdf はどこにあってもそれらのファイルを対象にし、Photos はその名前のフォルダ内のすべてを対象にし、Projects/2024 は同期ルートからそのパスを対象にします。下のスキップリストが引き続き優先されます。';

  @override
  String get autoSyncDeleteSourceAfterExportTitle => 'エクスポート後に保管庫のファイルを削除';

  @override
  String get autoSyncDeleteSourceAfterExportSubtitle =>
      '保管庫からフォルダへの同期のみ。フォルダへのコピーが確定し、SHA-256が一致した後に保管庫のファイルを削除します。フォルダ内のコピーは暗号化されません。';

  @override
  String get autoSyncDeleteAfterExportWarningTitle => '保管庫からファイルを削除しますか？';

  @override
  String get autoSyncDeleteAfterExportWarningMessage =>
      'オンにすると、このルールが保管庫の外へコピーしたすべてのファイルは、フォルダ内のコピーがSHA-256で検証された後、保管庫から削除されます。その後はフォルダ内のコピーだけが残り、VaultExplorerはそれを暗号化しません。保管庫のコピーを削除してよい場合のみ続行してください。';

  @override
  String get autoSyncDeleteUnavailableWhileMoving =>
      'コピー後に元のファイルを削除する設定の間は使用されません。';

  @override
  String get transferImportPickAgain => '残りをインポートするには、ファイルを選び直してください。';

  @override
  String get transferReasonInvalidName => 'この名前は使用できません';

  @override
  String get transferArchiveRestart => '最初からやり直します。不完全なアーカイブが残っている場合があります。';

  @override
  String get transferExtractRestart => '最初からやり直します。一部のファイルはすでに展開されている場合があります。';

  @override
  String get transferArchiveRemovePartial => '不完全なアーカイブを削除';

  @override
  String get transferArchiveRemoveConfirm =>
      'このアーカイブを削除しますか？アプリが停止したときに書き込み中で、不完全な可能性があります。';

  @override
  String get dropImportCannotDropHere => 'ここにはファイルをドロップできません。';

  @override
  String get sectionMessages => 'メッセージ';

  @override
  String get toastModeLabel => 'ポップアップメッセージ';

  @override
  String get toastModeAll => 'すべて';

  @override
  String get toastModeAllDesc => '確認、警告、エラー';

  @override
  String get toastModeProblems => '問題のみ';

  @override
  String get toastModeProblemsDesc => '警告とエラー';

  @override
  String get toastModeOffDesc => '何も表示しない(エラーも含む)';

  @override
  String get mountLocationTitle => 'マウント先';

  @override
  String get mountLocationAutomatic => '自動';

  @override
  String get mountLocationAutomaticWindows => '空いているドライブ文字（Z: から順に下へ）';

  @override
  String get mountLocationAutomaticLinux => 'アプリのデータディレクトリ内のフォルダ';

  @override
  String get mountLocationDriveLetter => 'ドライブ文字';

  @override
  String get mountLocationDriveLetterHint =>
      '最初の保管庫にこの文字が割り当てられ、以降は後ろの空いている文字が使われます';

  @override
  String get mountLocationFolder => 'フォルダ';

  @override
  String get mountLocationFolderHint => '各保管庫は、選択したフォルダ内の専用サブフォルダとしてマウントされます';

  @override
  String get mountFolderTitle => 'マウント用フォルダ';

  @override
  String get desktopExposeVaultWindowsTitle => 'ドライブまたはフォルダとして公開';

  @override
  String get desktopExposeVaultLinuxTitle => 'フォルダとして公開';

  @override
  String get desktopExposeVaultSubtitle =>
      'ロック解除中、復号されたファイルをシステムのファイルマネージャーから利用可能にします';

  @override
  String get desktopDefaultExposeTitle => 'ロック解除時に自動で公開';

  @override
  String get desktopDefaultExposeWindowsSubtitle =>
      '保管庫ごとに変更しない限り、自動的にドライブまたはフォルダとしてマウントします';

  @override
  String get desktopDefaultExposeLinuxSubtitle =>
      '保管庫ごとに変更しない限り、自動的にフォルダとしてマウントします';

  @override
  String get mountLocationUseGlobalDefault => '全体の既定値を使用';

  @override
  String mountLocationInheritSummary(String effective) {
    return '設定に従う ($effective)';
  }

  @override
  String get mountLocationEffectiveAutoWindows => '自動 (Z: から降順)';

  @override
  String get mountLocationEffectiveAutoLinux => '既定のアプリフォルダ';

  @override
  String get mountLocationChooseFolder => 'フォルダを選択…';

  @override
  String get desktopMountActiveAtLabel => 'マウント先';

  @override
  String desktopMountUnavailableBanner(String reason) {
    return 'システムマウントを利用できません: $reason';
  }

  @override
  String get desktopExposeFolderMenu => 'ファイルマネージャーに公開';

  @override
  String get desktopExposedFolderSettingsMenu => 'OS マウント設定';

  @override
  String get mirrorCacheSettingsTitle => 'ストレージキャッシュ';

  @override
  String get mirrorCacheSettingsSubtitle => '外部ファイルの一時コピー';

  @override
  String get mirrorCacheExplain =>
      'クラウドなど外部フォルダーのファイルは、使用中ここに一時的にコピーされます。SDカードとUSBドライブは直接読み込まれます。';

  @override
  String get mirrorCacheInUseTitle => '使用中';

  @override
  String mirrorCacheInUseValue(String used, String limit) {
    return '$used / $limit';
  }

  @override
  String get mirrorCacheClearTitle => 'キャッシュを消去';

  @override
  String get mirrorCacheClearSubtitle => '必要なときにファイルを再取得します';

  @override
  String mirrorCacheClearedMessage(String size) {
    return '$size を解放しました';
  }

  @override
  String get mirrorCacheClearFailedMessage => 'キャッシュを消去できませんでした';

  @override
  String get mirrorCacheLimitSection => 'サイズ上限';

  @override
  String get mirrorCacheLimitAuto => '自動';

  @override
  String get mirrorCacheLimitAutoSubtitle => '空き容量に合わせて調整';

  @override
  String get mirrorCacheLoadFailed => 'キャッシュ情報を取得できません';

  @override
  String get trayMenuNewWindow => '新しいウィンドウ';

  @override
  String get sectionMusicPlayer => '音楽プレーヤー';

  @override
  String get useWaveformTimelineTitle => '波形タイムライン';

  @override
  String get useAmbientBackgroundTitle => 'アンビエント背景';

  @override
  String get useAmbientBackgroundSubtitle => 'ジャケット画像から抽出した色で音楽プレーヤーの背景を彩ります。';

  @override
  String get exposureLockConflictTitle => '他のアプリが使う前にロックされます';

  @override
  String get exposureLockConflictMessage =>
      '「すぐに」に設定したボルトは、このアプリを離れた瞬間にロックされます。公開したボルトに他のアプリがアクセスできるのは、このアプリがバックグラウンドにある間だけです。「画面ロック時のみ」にすると、画面が消えるまで利用可能なままになります。';

  @override
  String get exposureLockConflictUseScreenLockOnly => '「画面ロック時のみ」を使う';

  @override
  String get exposureLockConflictKeepImmediately => '「すぐに」のままにする';

  @override
  String get exposureLockConflictHint =>
      '「すぐに」に設定すると、このボルトはアプリを離れた時点でロックされるため、他のアプリは使用できません。「画面ロック時のみ」にすると、画面が消えるまで利用可能なままになります。';

  @override
  String get immediateAutoLockOptionSubtitleDesktop =>
      'コンピューターをロックしたとき、スリープに入ったとき、およびアプリを離れてから戻ったときにロックされます';

  @override
  String get exposureLockConflictHintInherited =>
      'このボルトはアプリ全体の「すぐに」ロック設定に従うため、アプリを離れた時点でロックされ、他のアプリは使用できません。「画面ロック時のみ」にすると、画面が消えるまで利用可能なままになります。';

  @override
  String get sectionReset => 'リセット';

  @override
  String get eraseAppDataTitle => 'アプリのデータをすべて消去';

  @override
  String get eraseAppDataSubtitle =>
      'このパソコンから設定、保存したパスワード、保管庫の一覧を削除します。保管庫のファイルは残ります。';

  @override
  String get eraseAppDataConfirmBody =>
      'このユーザーアカウントの設定、アプリロック、保存したパスワード、保管庫の一覧を削除します。保管庫のファイルは削除されません。先に、起動中の他の VaultExplorer をすべて終了してください。完了するとアプリは終了します。この操作は元に戻せません。';

  @override
  String get eraseAppDataConfirmAction => '消去して終了';

  @override
  String get eraseAppDataLockFirst => 'アプリのデータを消去する前に、すべての保管庫をロックしてください。';

  @override
  String eraseAppDataFailed(String items) {
    return '一部のデータを消去できませんでした。VaultExplorer を終了して、手動で削除してください:\n$items';
  }

  @override
  String get defaultFolderSetTitle => 'デフォルトの保存先フォルダに設定';

  @override
  String get defaultFolderSetSubtitle =>
      '次回からこのフォルダが自動的に選択されます。1回だけ別のフォルダを選ぶこともできます。';

  @override
  String get defaultFolderBadge => 'デフォルト';

  @override
  String get chooseDifferentFolderButton => '別のフォルダを選択';

  @override
  String useDefaultFolderButton(String folder) {
    return 'デフォルトのフォルダを使用: $folder';
  }

  @override
  String get clearDefaultFolderButton => 'デフォルトを解除';

  @override
  String get defaultFolderUnavailableMessage =>
      'デフォルトのフォルダは利用できなくなりました。もう一度フォルダを選択してください。';

  @override
  String get defaultFolderSheetTitle => '保存先フォルダ';

  @override
  String defaultFolderSheetUseButton(String folder) {
    return '$folder に保存';
  }

  @override
  String get qrImportDialogTitle => 'QRコードをインポート';

  @override
  String get qrImportDialogHint =>
      'QRコードの画像を選択するか、Ctrl+V でスクリーンショットを貼り付けてください。';

  @override
  String get qrImportChoosePicture => '画像を選択…';

  @override
  String get qrImportPasteFromClipboard => 'クリップボードから貼り付け';

  @override
  String get qrImportReading => '画像を読み取っています…';

  @override
  String get qrImportNoCodeFound =>
      'この画像にQRコードが見つかりませんでした。より鮮明な画像、または大きな画像をお試しください。';

  @override
  String get qrImportUnsupportedPicture =>
      'この種類の画像は読み取れません。PNG、JPEG、WebP を使用してください。';

  @override
  String get qrImportClipboardEmpty => 'クリップボードに画像がありません。';

  @override
  String get qrImportFailed => 'この画像を読み取れませんでした。';

  @override
  String get qrImportPictureTypes => '画像';

  @override
  String get authenticatorImportQrSubtitleDesktop =>
      '画像またはクリップボードから：単一のコード、または Google Authenticator の移行用QRコード';

  @override
  String get maskHideAfterTitle => '離れた後にボルトを隠す';

  @override
  String get maskHideAfterConfirmTitle => '離れた後もボルトを開いたままにしますか？';

  @override
  String get maskHideAfterConfirmMessage =>
      'この間は、ロック解除された端末を使う人なら誰でもボルトを開けます。画面を消すか、タイトルを長押しすると隠れます。';

  @override
  String get maskHideAfterConfirmButton => '開いたままにする';

  @override
  String get maskHideAfterLockConflictTitle => '離れるとボルトがロックされます';

  @override
  String maskHideAfterLockConflictMessage(String time) {
    return 'アプリを離れた瞬間にタブが閉じるため、表示され続けるのは内部ストレージだけです。代わりに$time後にボルトをロックしますか？';
  }

  @override
  String maskHideAfterLockConflictUse(String time) {
    return '$time後にロック';
  }

  @override
  String get credentialsSectionHeader => '自動入力とパスキー';

  @override
  String get credentialsAutofillTitle => '自動入力';

  @override
  String get credentialsPasskeysTitle => 'パスキー';

  @override
  String get credentialsPasskeysSubtitle => 'Android の設定で指定';

  @override
  String get credentialsKeyboardTitle => 'プライベートキーボード';

  @override
  String get credentialsStatusOn => 'オン';

  @override
  String get credentialsStatusOff => 'オフ';

  @override
  String get credentialsVerifyTitle => '入力前に本人確認';

  @override
  String get credentialsKeyboardLettersTitle => 'プライベートキーボードの英字入力';

  @override
  String get credentialsKeyboardLettersSubtitle => '手入力用のABCキーを追加します';

  @override
  String get credentialsOpenFailed => '設定を開けません';

  @override
  String get fieldPasskey => 'パスキー';

  @override
  String get credentialsAutoLockHint => '自動ロックが「すぐに」だと、入力前に保管庫が閉じます。';

  @override
  String get authenticatorTabCodes => 'コード';

  @override
  String get authenticatorTabItems => 'すべてのアイテム';

  @override
  String get itemsFilterAll => 'すべて';

  @override
  String get itemsAllVaults => 'すべての保管庫';

  @override
  String get itemsSortRecentlyModified => '最近の更新順';

  @override
  String get itemsEmptyStateTitle => 'アイテムはまだありません';

  @override
  String get itemsEmptyStateMessage => 'ロック解除された保管庫のログイン情報、メモ、カードなどがここに表示されます。';

  @override
  String get secureItemsTitle => 'セキュアアイテム';

  @override
  String get customFieldsSectionLabel => 'カスタム項目';

  @override
  String get addCustomField => 'カスタム項目を追加';

  @override
  String get customFieldNameLabel => '項目名';

  @override
  String get customFieldValueLabel => '値';

  @override
  String get customFieldHideValue => '値を隠す';

  @override
  String get customFieldNameRequired => 'すべてのカスタム項目に名前を付けてください。';

  @override
  String customFieldNameInUse(String name) {
    return '「$name」という項目はすでにあります。';
  }

  @override
  String get qrResultAuthenticatorCode => '認証コード';

  @override
  String get qrResultAuthenticatorExport => '認証アプリのエクスポート';

  @override
  String get qrResultAgeFile => 'age ファイル';

  @override
  String get qrResultLink => 'リンク';

  @override
  String get qrResultSms => 'SMS';

  @override
  String get qrResultWifi => 'Wi-Fi ネットワーク';

  @override
  String get qrResultContact => '連絡先';

  @override
  String get qrResultText => 'テキスト';

  @override
  String get qrActionCopyPassword => 'パスワードをコピー';

  @override
  String get qrActionSaveFile => 'ファイルに保存';

  @override
  String get qrNeedsVault => '先にボルトのロックを解除してください';

  @override
  String get qrOpenFailed => '開けるアプリがありません';

  @override
  String get qrSaveFailed => '保存できませんでした';

  @override
  String qrImportAccountsTitle(int count) {
    return 'アカウント数：$count';
  }

  @override
  String qrImportAccountsMessage(String vault) {
    return '「$vault」にインポートしますか？';
  }

  @override
  String qrFileSaved(String name) {
    return '$name を保存しました';
  }

  @override
  String get decryptPromptTitle => '暗号化されたファイル';

  @override
  String get decryptPromptViewOnly => '閲覧のみ';

  @override
  String get decryptPromptViewOnlyHint => 'メモリ上で復号します。ファイルは作成されません。';

  @override
  String get decryptPromptDecryptHere => 'ここに復号';

  @override
  String get decryptPromptDeleteEncrypted => '復号後に暗号化ファイルを削除';

  @override
  String get decryptPromptTooLarge => '大きすぎて保存せずには表示できません。「ここに復号」を使用してください。';

  @override
  String get decryptPromptFailed => 'ファイルを復号できませんでした';

  @override
  String get decryptPromptDone => 'ファイルを復号しました';

  @override
  String get otpQrWarning => 'スキャンした人はあなたのコードを生成できます。';

  @override
  String get otpQrShow => '表示';

  @override
  String get otpQrFailed => 'QR コードを作成できませんでした';

  @override
  String get additionalWebsiteLabel => '追加のウェブサイト';

  @override
  String get addWebsiteButton => 'ウェブサイトを追加';

  @override
  String get passkeysSectionLabel => 'パスキー';

  @override
  String get passkeyRemovalHint => '削除したパスキーは保存時に消去されます。元に戻すことはできません。';

  @override
  String get attachmentsSectionLabel => '添付ファイル';

  @override
  String get attachFileButton => 'ファイルを添付';

  @override
  String attachmentsTooLarge(int limit) {
    return '1件のアイテムに添付できるファイルは合計$limit MBまでです。';
  }

  @override
  String attachmentReadFailed(String name) {
    return '$nameを読み込めませんでした。';
  }

  @override
  String get attachmentSaveCopy => 'コピーを保存';

  @override
  String attachmentSaved(String name) {
    return '$nameを保存しました';
  }

  @override
  String get attachmentSaveFailed => 'ファイルを保存できませんでした。';

  @override
  String get attachmentCopyTitle => '暗号化されていないコピーを保存しますか？';

  @override
  String attachmentCopyMessage(String name) {
    return '$nameは保管庫の外に暗号化せずに保存されます。そのフォルダに同じ名前のファイルがある場合は置き換えられます。';
  }

  @override
  String passwordInterchangeAttachmentsOmitted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '添付ファイル$count件は含まれません。ファイルを保存できるのはKeePass（.kdbx）形式の書き出しのみです。',
    );
    return '$_temp0';
  }

  @override
  String passwordInterchangePasskeysUnusable(int count) {
    return '移行先のアプリでサインインできないパスキー（未対応の鍵の種類）: $count。お使いの保管庫にも残してください。';
  }

  @override
  String get passwordInterchangeExportPasswordOptional =>
      '任意です。空欄のままにすると暗号化せずにエクスポートします。';

  @override
  String passwordInterchangeCodesLeftOut(int count) {
    return 'このアプリが対応していないため除外したコード: $count。';
  }

  @override
  String get passwordInterchangeShowQrCodes => 'QR コードを表示';

  @override
  String get passwordInterchangeQrInstructions =>
      'Google 認証システムで「アカウントを移行」→「アカウントのインポート」を選び、各コードをスキャンしてください。';

  @override
  String get passwordInterchangeQrFailed => 'この QR コードを作成できませんでした。';

  @override
  String get textEditorEditSource => 'ソースを編集';

  @override
  String get keyboardShortcutsTitle => 'キーボードショートカット';

  @override
  String get keyboardShortcutsSubtitle => 'キーボードショートカットの表示と再割り当て';

  @override
  String get keyboardShortcutsSearchHint => 'ショートカットやキーを検索';

  @override
  String get keyboardShortcutsFilterAll => 'すべて';

  @override
  String get keyboardShortcutsResetAll => 'すべてリセット';

  @override
  String get keyboardShortcutsResetAllTitle => 'すべてのショートカットをリセットしますか？';

  @override
  String get keyboardShortcutsResetAllMessage =>
      'すべてのキーボードショートカットを既定のキー割り当てに戻します。';

  @override
  String get keyboardShortcutsResetOneTooltip => '既定に戻す';

  @override
  String get keyboardShortcutsModifiedLabel => '変更済み';

  @override
  String get keyboardShortcutsUnboundLabel => '未割り当て';

  @override
  String get keyboardShortcutsFixedLabel => '固定';

  @override
  String get keyboardShortcutsNoResults => '一致するショートカットがありません';

  @override
  String keyboardShortcutsConflictBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件のショートカットの競合が検出されました。強調表示されたキーを再割り当てするかクリアしてください。',
    );
    return '$_temp0';
  }

  @override
  String keyboardShortcutsConflictTooltip(String other) {
    return '$other と競合';
  }

  @override
  String get keyboardShortcutsRebindPrompt => 'キーの組み合わせを押してください';

  @override
  String get keyboardShortcutsRebindHint =>
      'Esc でキャンセルするか、下のボタンでクリアまたはリセットできます。';

  @override
  String keyboardShortcutsCurrentLabel(String keys) {
    return '現在: $keys';
  }

  @override
  String keyboardShortcutsDefaultLabel(String keys) {
    return '既定: $keys';
  }

  @override
  String get keyboardShortcutsClearButton => 'クリア';

  @override
  String get keyboardShortcutsUseEscapeButton => 'Esc を使用';

  @override
  String get keyboardShortcutsReplaceButton => '置き換え';

  @override
  String keyboardShortcutsAlreadyUsedMessage(
    String keys,
    String action,
    String group,
  ) {
    return '$keys はすでに「$action」（$group）で使用されています。置き換えると元の割り当ては解除されます。';
  }

  @override
  String keyboardShortcutsAlreadyUsedMultipleMessage(
    String keys,
    String others,
  ) {
    return '$keys はすでに $others で使用されています。置き換えると元の割り当ては解除されます。';
  }

  @override
  String get keyboardShortcutsGroupApp => 'アプリとタブ';

  @override
  String get keyboardShortcutsGroupFileBrowser => 'ファイルマネージャー';

  @override
  String get keyboardShortcutsGroupMediaViewer => 'メディアビューアー';

  @override
  String get keyboardShortcutsGroupTextEditor => 'テキストエディター';

  @override
  String get keyboardShortcutsGroupPdfViewer => 'PDFビューアー';

  @override
  String get keyboardShortcutsGroupComicReader => 'コミック・ブックリーダー';

  @override
  String get keyboardShortcutsGroupImageEditor => '画像エディター';

  @override
  String get keyboardShortcutsGroupAuthenticator => '認証ツール';

  @override
  String get shortcutAppOpenSettings => '設定を開く';

  @override
  String get shortcutAppShowShortcuts => 'キーボードショートカットを表示';

  @override
  String get shortcutAppNewWindow => '新しいウィンドウ';

  @override
  String get shortcutTabNew => '新しいタブ';

  @override
  String get shortcutTabClose => 'タブを閉じる';

  @override
  String get shortcutTabNext => '次のタブ';

  @override
  String get shortcutTabPrevious => '前のタブ';

  @override
  String get shortcutTabJump => 'タブ 1–8 / 最後のタブへ移動';

  @override
  String get shortcutBrowserBack => '戻る';

  @override
  String get shortcutBrowserForward => '進む';

  @override
  String get shortcutBrowserUp => '1つ上のフォルダーへ';

  @override
  String get shortcutBrowserEditPath => 'パスを編集';

  @override
  String get shortcutBrowserSearch => 'フォルダー内を検索';

  @override
  String get shortcutBrowserRefresh => '更新';

  @override
  String get shortcutBrowserNewFolder => '新しいフォルダー';

  @override
  String get shortcutBrowserSelectAll => 'すべて選択';

  @override
  String get shortcutBrowserCopy => 'コピー';

  @override
  String get shortcutBrowserCut => '切り取り';

  @override
  String get shortcutBrowserPaste => '貼り付け';

  @override
  String get shortcutBrowserRename => '名前の変更';

  @override
  String get shortcutBrowserDelete => '削除';

  @override
  String get shortcutBrowserOpen => '選択した項目を開く';

  @override
  String get shortcutBrowserClearSelection => '選択を解除';

  @override
  String get shortcutBrowserJumpFirst => '最初の項目へ移動';

  @override
  String get shortcutBrowserJumpLast => '最後の項目へ移動';

  @override
  String get shortcutBrowserArrows => '選択を移動（Shift を押しながらで範囲拡張）';

  @override
  String get shortcutBrowserTypeAhead => '名前で項目へ移動';

  @override
  String get shortcutBrowserTypeAheadKey => '文字を入力';

  @override
  String get shortcutMediaPlayPause => '再生 / 一時停止';

  @override
  String get shortcutMediaSeekBack => '5秒戻る / 前の画像';

  @override
  String get shortcutMediaSeekForward => '5秒進む / 次の画像';

  @override
  String get shortcutMediaSeekHint => 'Shift を押しながらで動画を 30 秒移動';

  @override
  String get shortcutMediaSeekBack10 => '10秒戻る';

  @override
  String get shortcutMediaSeekForward10 => '10秒進む';

  @override
  String get shortcutMediaVolumeUp => '音量を上げる';

  @override
  String get shortcutMediaVolumeDown => '音量を下げる';

  @override
  String get shortcutMediaMute => 'ミュート切り替え';

  @override
  String get shortcutMediaSpeedDown => '再生速度を下げる';

  @override
  String get shortcutMediaSpeedUp => '再生速度を上げる';

  @override
  String get shortcutMediaJumpStart => '先頭へ移動';

  @override
  String get shortcutMediaJumpEnd => '末尾へ移動';

  @override
  String get shortcutMediaSubtitles => '字幕の切り替え';

  @override
  String get shortcutMediaAbLoop => 'A-B ループ';

  @override
  String get shortcutMediaNext => '次のファイル';

  @override
  String get shortcutMediaPrevious => '前のファイル';

  @override
  String get shortcutMediaCopyImage => '画像をクリップボードにコピー';

  @override
  String get shortcutMediaRotate => '90°回転';

  @override
  String get shortcutMediaFileInfo => 'ファイル情報';

  @override
  String get shortcutMediaBookmark => 'ブックマーク';

  @override
  String get shortcutMediaThumbnails => 'サムネイルカルーセル';

  @override
  String get shortcutMediaOpenWith => '別のアプリで開く';

  @override
  String get shortcutMediaRename => '名前の変更';

  @override
  String get shortcutMediaDelete => '削除';

  @override
  String get shortcutMediaToggleUi => 'コントロールの表示 / 非表示';

  @override
  String get shortcutMediaFullscreen => '全画面表示の切り替え';

  @override
  String get shortcutMediaClose => 'カルーセル / ビューアーを閉じる';

  @override
  String get shortcutMediaJumpPercent => '動画の 0%–90% へ移動';

  @override
  String get shortcutEditorSave => '保存';

  @override
  String get shortcutEditorFind => '検索';

  @override
  String get shortcutEditorFindNext => '次を検索（リッチテキスト）';

  @override
  String get shortcutEditorFindPrevious => '前を検索（リッチテキスト）';

  @override
  String get shortcutEditorGoToLine => '指定行へ移動';

  @override
  String get shortcutEditorUndo => '元に戻す';

  @override
  String get shortcutEditorRedo => 'やり直す';

  @override
  String get shortcutEditorSelectAll => 'すべて選択';

  @override
  String get shortcutEditorToggleComment => 'コメントの切り替え';

  @override
  String get shortcutEditorWordWrap => '折り返しの切り替え';

  @override
  String get shortcutEditorMoveLineUp => '行を上へ移動';

  @override
  String get shortcutEditorMoveLineDown => '行を下へ移動';

  @override
  String get shortcutEditorIndent => 'インデント';

  @override
  String get shortcutEditorOutdent => 'インデント解除';

  @override
  String get shortcutEditorCloseTab => 'タブを閉じる';

  @override
  String get shortcutEditorNextTab => '次のタブ';

  @override
  String get shortcutEditorPreviousTab => '前のタブ';

  @override
  String get shortcutPdfFind => '検索';

  @override
  String get shortcutPdfFindNext => '次を検索';

  @override
  String get shortcutPdfFindPrevious => '前を検索';

  @override
  String get shortcutPdfPrint => '印刷';

  @override
  String get shortcutPdfZoomIn => '拡大';

  @override
  String get shortcutPdfZoomOut => '縮小';

  @override
  String get shortcutPdfFitZoom => 'ウィンドウに合わせる';

  @override
  String get shortcutPdfCopy => '選択範囲をコピー';

  @override
  String get shortcutPdfSelectAll => 'すべて選択';

  @override
  String get shortcutPdfPageNext => '次の画面';

  @override
  String get shortcutPdfPagePrevious => '前の画面';

  @override
  String get shortcutPdfFirstPage => '最初のページ';

  @override
  String get shortcutPdfLastPage => '最後のページ';

  @override
  String get shortcutPdfScroll => '縦方向にスクロール';

  @override
  String get shortcutPdfPanOrTurn => '移動またはページめくり';

  @override
  String get shortcutPdfClose => '検索またはビューアーを閉じる';

  @override
  String get shortcutComicNextPage => '次のページ';

  @override
  String get shortcutComicPreviousPage => '前のページ';

  @override
  String get shortcutComicScrollDown => '下へスクロール';

  @override
  String get shortcutComicScrollUp => '上へスクロール';

  @override
  String get shortcutComicFirstPage => '最初のページ';

  @override
  String get shortcutComicLastPage => '最後のページ';

  @override
  String get shortcutComicTurnDirection => 'ページをめくる（読み方向に追従）';

  @override
  String get shortcutComicClose => 'リーダーを閉じる';

  @override
  String get shortcutImageEditorUndo => '元に戻す';

  @override
  String get shortcutImageEditorSave => '保存';

  @override
  String get shortcutImageEditorClose => 'ツールをキャンセルまたは閉じる';

  @override
  String get shortcutAuthSearch => '検索にフォーカス';

  @override
  String get shortcutAuthRefresh => '更新';

  @override
  String get rootFolderFull =>
      '空き容量はありますが、最上位フォルダがいっぱいです。ファイルを削除するかサブフォルダに移動してから、もう一度お試しください。';

  @override
  String get externalReadCompatTitle => '外部アプリ互換モード';

  @override
  String get externalReadCompatSubtitle =>
      'ストリーミングに失敗する端末で、外部アプリの黒い画面や再生エラーを修正します。開くのに時間がかかります：まずファイル全体を復号し、ファイルサイズ + 256 MB の空き容量が必要で、リンク解除された一時コピーをアプリ専用ストレージに書き込みます（保管庫のロック時に消去）。';

  @override
  String get externalReadCompatUpdateErrorMessage => '外部アプリ互換モードを更新できませんでした';

  @override
  String get externalReadPrepareTitle => 'ファイルを準備中…';

  @override
  String get externalReadPrepareStarting => '準備中…';

  @override
  String externalReadPrepareProgress(String done, String total) {
    return '$done / $total';
  }

  @override
  String get externalReadPrepareCancelling => 'キャンセル中…';

  @override
  String get externalReadCacheTitle => '一時コピー';

  @override
  String get externalReadCacheSubtitle =>
      '保管庫のロックを解除したままでもキャッシュ済みのコピーを消去します。現在読み込んでいる外部アプリは停止し、再度開く必要があります。';

  @override
  String get externalReadCacheClearButton => '消去';

  @override
  String get externalReadCacheLoadFailed => '使用量を取得できません';

  @override
  String get textEditorDefaultEncodingLabel => '既定のエンコーディング';

  @override
  String get textEditorDefaultEncodingDescription =>
      'BOMがなく有効なUTF-8ではないファイルに使用します';

  @override
  String textEditorDefaultEncodingUnsupported(String encoding) {
    return '$encodingはこのプラットフォームでは非対応のため、UTF-8を使用します';
  }

  @override
  String get textEditorEncodingSearchHint => 'エンコーディングを検索…';
}
