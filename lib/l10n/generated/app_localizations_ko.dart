// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get usbAttachPromptTitle => 'USB 연결 안내 표시';

  @override
  String get usbAttachPromptSubtitle =>
      'USB 드라이브 연결 시 Android 안내를 표시합니다. 꺼도 \'USB 드라이브 마운트\'는 사용할 수 있습니다.';

  @override
  String get usbAttachPromptUpdateErrorMessage => 'USB 연결 설정을 변경하지 못했습니다.';

  @override
  String get cancel => '취소';

  @override
  String get close => '닫기';

  @override
  String get search => '검색';

  @override
  String get goBack => '뒤로';

  @override
  String xOfYCounter(int current, int total) {
    return '$current / $total';
  }

  @override
  String get pdfViewerGoToPageTitle => '페이지로 이동';

  @override
  String pdfViewerPageNumberHint(int pageCount) {
    return '페이지 번호 (1~$pageCount)';
  }

  @override
  String get pdfViewerPageLabel => '페이지';

  @override
  String get pdfViewerGoButton => '이동';

  @override
  String get pdfViewerPrintTooltip => '문서 인쇄';

  @override
  String get pdfViewerPrintFailed => '인쇄하지 못했습니다';

  @override
  String get pdfViewerLoadingDocument => '문서 로드 중…';

  @override
  String get pdfViewerCannotOpenTitle => 'PDF를 열 수 없음';

  @override
  String get pdfViewerEditUnavailable => '이 문서는 편집을 사용할 수 없습니다';

  @override
  String get paste => '붙여넣기';

  @override
  String get clear => '지우기';

  @override
  String clipboardTooltipInteractive(String verb, int count) {
    return '$verb ($count) — 탭하면 세부정보, 길게 누르면 붙여넣기';
  }

  @override
  String clipboardTooltipViewOnly(String verb, int count) {
    return '$verb ($count) — 클립보드 세부정보';
  }

  @override
  String clipboardSourceLabel(String source) {
    return '출처: $source';
  }

  @override
  String get clipboardDefaultSourceName => '볼트';

  @override
  String clipboardHeaderCount(String verb, num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '항목 $count개',
    );
    return '$verb $_temp0';
  }

  @override
  String clipboardMoreItems(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count개 더보기',
    );
    return '$_temp0';
  }

  @override
  String get advancedParametersTitle => '고급 매개변수';

  @override
  String get encryptionAlgorithmLabel => '암호화 알고리즘';

  @override
  String get hashAlgorithmLabel => '해시 알고리즘';

  @override
  String get clipboardVerbCopying => '복사 중';

  @override
  String clipboardFromSourceSuffix(String source) {
    return ' \"$source\"에서';
  }

  @override
  String get clipboardOpenContainerToPaste => '붙여넣으려면 컨테이너를 여세요';

  @override
  String get keyfilesOptionalLabel => '키파일 (선택 사항)';

  @override
  String get addFile => '파일 추가';

  @override
  String get noKeyfilesAttached => '첨부된 키파일 없음';

  @override
  String multiOpLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '전송 $count개',
    );
    return '$_temp0';
  }

  @override
  String get thumbnailSizeResolutionLabel => '썸네일 크기 (해상도)';

  @override
  String get jpegCompressionQualityLabel => 'JPEG 압축 품질';

  @override
  String get done => '완료';

  @override
  String get confirm => '확인';

  @override
  String get couldNotPickKeyfiles => '키파일을 선택할 수 없습니다';

  @override
  String get filesystemLabelEncryptedVault => '이 암호화된 볼트';

  @override
  String get filesystemLabelThisContainer => '이 컨테이너';

  @override
  String get nounFile => '파일';

  @override
  String get nounFolder => '폴더';

  @override
  String get nounFileCapitalized => '파일';

  @override
  String get nounFolderCapitalized => '폴더';

  @override
  String get unitBytes => '바이트';

  @override
  String get unitCharacters => '자';

  @override
  String get validationEmptyName => '이름은 비워 둘 수 없습니다.';

  @override
  String validationReservedNavName(String name, String noun) {
    return '\"$name\"은(는) 예약된 이름이라 $noun 이름으로 쓸 수 없습니다.';
  }

  @override
  String validationIllegalChar(String char, int position, String fsLabel) {
    return '$position번째 위치의 \"$char\"은(는) $fsLabel에서 허용되지 않습니다.';
  }

  @override
  String validationControlChar(int position, String code, String fsLabel) {
    return '$position번째 위치: 제어 문자(코드 $code)는 $fsLabel에서 허용되지 않습니다.';
  }

  @override
  String validationReservedDeviceName(String name, String fsLabel) {
    return '\"$name\"은(는) $fsLabel의 예약된 장치 이름입니다(CON, PRN, AUX, NUL, COM0–9, LPT0–9). 확장자가 있어도 사용할 수 없습니다.';
  }

  @override
  String validationTrailingSpace(String noun, String fsLabel) {
    return '$fsLabel에서 $noun 이름은 공백으로 끝날 수 없습니다';
  }

  @override
  String validationTrailingDot(String noun, String fsLabel) {
    return '$fsLabel에서 $noun 이름은 \".\"으로 끝날 수 없습니다';
  }

  @override
  String validationNameTooLong(
    int length,
    String unit,
    String fsLabel,
    int maxLength,
    String noun,
  ) {
    return '이 이름은 $length$unit입니다. $fsLabel에서는 $noun 이름당 최대 $maxLength$unit까지 허용됩니다.';
  }

  @override
  String validationPathTooLong(int length, String fsLabel, int maxLength) {
    return '전체 경로는 $length자입니다. $fsLabel에서는 최대 $maxLength자까지 허용됩니다.';
  }

  @override
  String conflictSameType(String noun, String name) {
    return '\"$name\"(이)라는 이름의 $noun이(가) 이미 여기에 있습니다.';
  }

  @override
  String conflictCrossType(
    String existingNoun,
    String name,
    String candidateNoun,
  ) {
    return '\"$name\"(이)라는 이름의 $existingNoun이(가) 이미 여기에 있습니다 — $candidateNoun과(와) 같은 이름을 사용할 수 없습니다.';
  }

  @override
  String get readOnlyContainerWarning => '이 컨테이너는 읽기 전용으로 마운트되었습니다.';

  @override
  String get protectHiddenVolumeToggleTitle => '숨김 볼륨 보호';

  @override
  String get protectHiddenVolumeToggleSubtitle => '외부 볼륨에 쓰기로 인한 손상 방지';

  @override
  String deleteItemsTitle(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '항목 $count개를 삭제할까요?',
    );
    return '$_temp0';
  }

  @override
  String get deleteFoldersWarning => '이 항목과 폴더의 모든 내용이 영구적으로 삭제됩니다.';

  @override
  String get deleteFilesWarning => '이 항목은 볼륨에서 영구적으로 삭제됩니다.';

  @override
  String get delete => '삭제';

  @override
  String get remove => '제거';

  @override
  String get create => '만들기';

  @override
  String get rename => '이름 변경';

  @override
  String renameMultipleTitle(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '항목 $count개의 이름 변경',
    );
    return '$_temp0';
  }

  @override
  String get newFolderTitle => '새 폴더';

  @override
  String get newTextFileTitle => '새 텍스트 파일';

  @override
  String get folderNameHint => '폴더 이름';

  @override
  String get filenameHint => '파일이름.txt';

  @override
  String get newNameHint => '새 이름';

  @override
  String get baseNameHint => '기본 이름';

  @override
  String couldntCreateItem(String name) {
    return '\"$name\"을(를) 만들 수 없습니다 — 컨테이너가 계속 마운트되어 있는지 확인하세요';
  }

  @override
  String couldntCreateItemWriteFailed(String name) {
    return 'Couldn\'t create \"$name\" — writing to the container failed';
  }

  @override
  String couldntRenameSingle(String name) {
    return '\"$name\"의 이름을 변경할 수 없습니다 — 같은 이름의 항목이 이미 있을 수 있습니다';
  }

  @override
  String couldntRenameMultiWithReason(num count, String reason) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '항목 $count개의 이름을 변경할 수 없습니다: $reason',
    );
    return '$_temp0';
  }

  @override
  String couldntRenameMultiNoReason(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '항목 $count개의 이름을 변경할 수 없습니다',
    );
    return '$_temp0';
  }

  @override
  String get hiddenVolumeErrorInvalidSize => '0보다 큰 유효한 숨김 크기를 입력하세요';

  @override
  String get hiddenVolumeErrorTooLargeVsOuter => '숨김 볼륨 크기는 외부 볼륨 크기보다 작아야 합니다';

  @override
  String get hiddenVolumeErrorTooLargeForContainer =>
      '숨김 볼륨 크기가 이 컨테이너 크기에 비해 너무 큽니다';

  @override
  String get hiddenVolumeErrorCredentialsRequired =>
      '숨김 볼륨에는 별도의 비밀번호 또는 키파일이 필요합니다.';

  @override
  String get hiddenVolumeErrorCredentialsMustDiffer =>
      '숨김 볼륨의 자격 증명(비밀번호, PIM, 키파일)은 외부 볼륨과 같을 수 없습니다.';

  @override
  String get vaultItemTypePassword => '비밀번호';

  @override
  String get vaultItemTypePaymentCard => '결제 카드';

  @override
  String get vaultItemTypeIdentity => '신분증';

  @override
  String get vaultItemTypeSecureNote => '보안 메모';

  @override
  String get vaultItemTypeBankAccount => '은행 계좌';

  @override
  String get vaultItemTypeSoftwareLicense => '소프트웨어 라이선스';

  @override
  String get fieldUsernameEmail => '사용자 이름 / 이메일';

  @override
  String get fieldPassword => '비밀번호';

  @override
  String get fieldWebsiteUrl => '웹사이트 URL';

  @override
  String get fieldTotpSecret => 'TOTP 비밀 키 (2FA)';

  @override
  String get fieldNotes => '메모';

  @override
  String get fieldCardholderName => '카드 소유자 이름';

  @override
  String get fieldCardNumber => '카드 번호';

  @override
  String get fieldExpiryMMYY => '유효 기간 (MM/YY)';

  @override
  String get fieldCvvCvc => 'CVV / CVC';

  @override
  String get fieldPin => 'PIN';

  @override
  String get fieldIssuingBank => '발급 은행';

  @override
  String get fieldFullName => '성명';

  @override
  String get fieldDateOfBirth => '생년월일';

  @override
  String get fieldNationality => '국적';

  @override
  String get fieldPassportNumber => '여권 번호';

  @override
  String get fieldPassportExpiry => '여권 만료일';

  @override
  String get fieldNationalIdSsn => '주민등록번호 / 국민 ID';

  @override
  String get fieldDriversLicense => '운전면허증';

  @override
  String get fieldAddress => '주소';

  @override
  String get fieldPhone => '전화번호';

  @override
  String get fieldEmail => '이메일';

  @override
  String get fieldNote => '메모';

  @override
  String get fieldBankName => '은행명';

  @override
  String get fieldAccountHolder => '예금주';

  @override
  String get fieldAccountNumber => '계좌번호';

  @override
  String get fieldRoutingSortCode => '은행 코드 / 지점 코드';

  @override
  String get fieldIban => 'IBAN';

  @override
  String get fieldSwiftBic => 'SWIFT / BIC';

  @override
  String get fieldAccountType => '계좌 유형';

  @override
  String get fieldProductName => '제품명';

  @override
  String get fieldLicenseKey => '라이선스 키';

  @override
  String get fieldRegisteredTo => '등록 대상';

  @override
  String get fieldPurchaseDate => '구매일';

  @override
  String get fieldExpiryRenewalDate => '만료일 / 갱신일';

  @override
  String get fieldDownloadUrl => '다운로드 URL';

  @override
  String get fieldRegistrationEmail => '등록 이메일';

  @override
  String get titleRequired => '제목은 필수입니다';

  @override
  String newTypeTitle(String typeLabel) {
    return '새 $typeLabel';
  }

  @override
  String editItemTitle(String title) {
    return '$title 편집';
  }

  @override
  String get save => '저장';

  @override
  String typeNameHint(String typeLabel) {
    return '$typeLabel 이름';
  }

  @override
  String get titleSectionLabel => '제목';

  @override
  String get fieldsSectionLabel => '필드';

  @override
  String get encryptedStorageHint => '모든 필드는 컨테이너 내부에 암호화되어 저장됩니다.';

  @override
  String copiedSuffix(String fieldLabel) {
    return '$fieldLabel 복사됨';
  }

  @override
  String get copy => '복사';

  @override
  String get failedToSaveCheckMounted =>
      '저장하지 못했습니다 — 컨테이너가 계속 마운트되어 있는지 확인하세요';

  @override
  String get discardChangesTitle => '변경 사항을 취소할까요?';

  @override
  String get discardChangesMessage => '저장하지 않은 변경 사항이 사라집니다.';

  @override
  String get discard => '취소';

  @override
  String get keepEditing => '계속 편집';

  @override
  String get deleteItemTitle => '항목을 삭제할까요?';

  @override
  String deleteItemMessage(String title) {
    return '\"$title\"이(가) 볼트에서 영구적으로 삭제됩니다.';
  }

  @override
  String get removeFromBookmarks => '북마크에서 제거';

  @override
  String get edit => '편집';

  @override
  String labelCopiedToClipboard(String label) {
    return '$label이(가) 클립보드에 복사되었습니다';
  }

  @override
  String get noFieldsFilledIn => '입력된 필드가 없습니다.\n편집을 눌러 세부 정보를 추가하세요.';

  @override
  String get sectionLabelDetails => '세부 정보';

  @override
  String get sectionLabelInfo => '정보';

  @override
  String get metaLabelType => '유형';

  @override
  String get metaLabelCreated => '생성일';

  @override
  String get metaLabelModified => '수정일';

  @override
  String copyFieldTooltip(String fieldLabel) {
    return '$fieldLabel 복사';
  }

  @override
  String get readOnlyCantAddItemsTooltip => '읽기 전용 — 항목을 추가할 수 없습니다';

  @override
  String get extractArchive => '압축 풀기';

  @override
  String get verbArchive => '압축';

  @override
  String get verbArchived => '압축됨';

  @override
  String get verbExtracted => '압축 풀림';

  @override
  String get verbArchiving => '압축 중';

  @override
  String get verbExtracting => '압축 푸는 중';

  @override
  String get fileOpExtractingArchive => '압축 푸는 중…';

  @override
  String fileOpExtractingArchiveName(String name) {
    return '$name 압축 푸는 중…';
  }

  @override
  String fileOpArchivingBytes(String bytes) {
    return '압축 중… ($bytes)';
  }

  @override
  String get newItemTooltip => '새 항목';

  @override
  String get camera => '카메라';

  @override
  String get importFiles => '파일 가져오기';

  @override
  String get importFolder => '폴더 가져오기';

  @override
  String get secureItem => '보안 항목';

  @override
  String get appNameVaultExplorer => 'Vault Explorer';

  @override
  String get appNameZipExplorer => 'Archive Explorer';

  @override
  String get archiveExplorerPermissionTitle => '저장소 접근 권한 필요';

  @override
  String get archiveExplorerGrantAccess => '접근 허용';

  @override
  String get fileAssocInAppTextEditor => '앱 내장 텍스트 편집기';

  @override
  String get fileAssocInAppMediaViewer => '앱 내장 미디어 뷰어';

  @override
  String fileAssocAppPrefix(String name) {
    return '앱: $name';
  }

  @override
  String get fileAssocExternalApp => '외부 앱';

  @override
  String get appSettingsTitle => '앱 설정';

  @override
  String get sectionSecurityPrivacy => '보안 및 개인정보 보호';

  @override
  String get sectionAppearanceInterface => '화면 및 인터페이스';

  @override
  String get sectionVaultFileHandling => '볼트 및 파일 처리';

  @override
  String get masterPasswordTitle => '마스터 비밀번호';

  @override
  String get masterPasswordActiveSubtitle => '활성화됨 — 탭하여 제거';

  @override
  String get newPasswordLabel => '새 비밀번호';

  @override
  String get masterPasswordFieldLabel => '마스터 비밀번호';

  @override
  String get confirmPasswordLabel => '비밀번호 확인';

  @override
  String get setPassword => '비밀번호 설정';

  @override
  String get biometricUnlockTitle => '생체 인식 잠금 해제';

  @override
  String get autoLockContainersTitle => '컨테이너 자동 잠금';

  @override
  String get autoLockContainersSubtitle => '비활성 상태가 지속되면 열려 있는 볼트를 자동으로 잠급니다';

  @override
  String get autoLockTimeoutLabel => '자동 잠금 시간';

  @override
  String get immediately => '즉시';

  @override
  String nMinutes(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count분',
    );
    return '$_temp0';
  }

  @override
  String nHours(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count시간',
    );
    return '$_temp0';
  }

  @override
  String get customDurationOption => '사용자 지정…';

  @override
  String get customDurationDialogTitle => '사용자 지정 시간';

  @override
  String get sessionOnlyVaultsTitle => '볼트 목록 저장 안 함';

  @override
  String get sessionOnlyVaultsSubtitle =>
      '추가하거나 연 볼트를 앱을 닫을 때까지만 유지하며, 이를 식별할 수 있는 어떤 정보도 디스크에 쓰지 않습니다';

  @override
  String get closeToTrayTitle => '닫으면 트레이로 보내기';

  @override
  String get closeToTraySubtitle =>
      '창을 닫으면 앱이 종료되지 않고 시스템 트레이로 숨겨집니다. 종료하려면 트레이 메뉴를 사용하세요.';

  @override
  String get trayMenuShow => 'VaultExplorer 표시';

  @override
  String get trayMenuQuit => '종료';

  @override
  String get blockScreenshotsTitle => '스크린샷 차단';

  @override
  String get blockScreenshotsSubtitle => '스크린샷을 방지하고 최근 앱 미리보기를 숨깁니다';

  @override
  String get blockScreenshotsSubtitleDesktop => '스크린샷 및 화면 녹화를 방지합니다';

  @override
  String get scramblePinPadTitle => 'PIN 키패드 섞기';

  @override
  String get scramblePinPadSubtitle => '잠금 해제 PIN을 입력할 때 숫자 배열을 섞습니다';

  @override
  String get hidePatternTraceTitle => '패턴 경로 숨기기';

  @override
  String get hidePatternTraceSubtitle => '잠금 해제 패턴을 그리는 동안 선과 점을 표시하지 않습니다';

  @override
  String get keepVaultsRunningInBackgroundTitle => '백그라운드에서 볼트 유지';

  @override
  String get keepVaultsRunningInBackgroundSubtitle => '키는 잠글 때까지 메모리에 남습니다.';

  @override
  String get lightModeTitle => '라이트 모드(백그라운드에서 메모리 확보)';

  @override
  String get lightModeSubtitle =>
      '앱이 선택한 시간 동안 백그라운드에 있으면 앱의 인터페이스를 닫아 메모리를 확보합니다. 다시 열 때 잠시 걸리며 저장하지 않은 편집 내용은 사라집니다.';

  @override
  String get lightModeDelayLabel => '인터페이스를 닫을 때까지의 시간';

  @override
  String get lightModeStatusReady => '준비됨: 선택한 시간 동안 백그라운드에 있으면 인터페이스가 닫힙니다.';

  @override
  String get lightModeStatusScreenLock =>
      '비활성: 잠금 해제된 볼트가 일정 시간 동안 사용하지 않으면 잠기도록 설정되어 있어 인터페이스가 필요합니다. 해당 볼트의 자동 닫기를 \'안 함\' 또는 \'화면 잠금만\'로, 또는 앱 전체 자동 잠금을 \'화면 잠금만\' 또는 \'즉시\'으로 설정하세요.';

  @override
  String get lightModeStatusKeepRunning =>
      '비활성: 잠금 해제된 볼트를 계속 사용할 수 있도록 \'백그라운드에서 볼트 유지\'을(를) 켜세요(또는 볼트를 다른 앱과 공유하세요).';

  @override
  String get lightModeStatusUsb => '비활성: USB 볼트가 잠금 해제되어 있습니다.';

  @override
  String get lightModeStatusBusy => '현재 비활성: 파일 작업, 미디어 재생 또는 녹화가 진행 중입니다.';

  @override
  String get memoryProfileTitle => '메모리 사용량';

  @override
  String get memoryProfileSubtitle =>
      '낮은 설정은 메모리를 절약하지만 이미지를 더 자주 다시 불러옵니다. 자동은 기기에 맞는 단계를 선택합니다.';

  @override
  String get memoryProfileAuto => '자동';

  @override
  String get memoryProfileLow => '낮음';

  @override
  String get memoryProfileBalanced => '균형';

  @override
  String get memoryProfileHigh => '높음';

  @override
  String get notificationPermissionDeniedMessage =>
      '알림 권한이 거부되었습니다. 볼트는 계속 열려 있지만 알림은 표시되지 않습니다.';

  @override
  String get discreteModeTitle => '마스크 모드';

  @override
  String get discreteModeActiveSubtitle =>
      '활성화됨 — 앱이 현재 \"Archive Explorer\"로 표시됩니다';

  @override
  String get discreteModeInactiveSubtitle => '홈 화면에서 이 앱을 zip 압축 파일 탐색기로 위장합니다';

  @override
  String get enableDiscreteModeTitle => '마스크 모드를 활성화할까요?';

  @override
  String get disableDiscreteModeTitle => '마스크 모드를 비활성화할까요?';

  @override
  String get enableDiscreteModeMessage =>
      '앱 아이콘과 이름이 ZIP 탐색기 및 압축 해제 앱인 \"Archive Explorer\"로 바뀝니다.\n\n볼트를 열려면 제목을 2초간 길게 누르세요.';

  @override
  String get disableDiscreteModeMessage =>
      '아이콘과 이름이 \"Vault Explorer\"로 돌아갑니다.';

  @override
  String get enable => '활성화';

  @override
  String get disable => '비활성화';

  @override
  String get discreteModeEnabledSnack =>
      '마스크 모드를 켰습니다. 앱이 종료됩니다. 새 아이콘으로 다시 여세요.';

  @override
  String get discreteModeDisabledSnack =>
      '마스크 모드를 껐습니다. 앱이 종료됩니다. 새 아이콘으로 다시 여세요.';

  @override
  String get failedToChangeDiscreteMode => '마스크 모드 변경에 실패했습니다';

  @override
  String get cacheDerivedKeysTitle => '파생 키를 기본적으로 캐시';

  @override
  String get cacheDerivedKeysSubtitle => '더 빠른 잠금 해제를 위해 파생된 키 자료를 키스토어에 저장합니다';

  @override
  String get appThemeLabel => '앱 테마';

  @override
  String get systemDefault => '시스템 기본값';

  @override
  String get lightTheme => '라이트 테마';

  @override
  String get darkTheme => '다크 테마';

  @override
  String get useMaterialYouTitle => 'Material You 사용';

  @override
  String get useMaterialYouSubtitle => '앱 색상을 배경화면에 맞춥니다 (Android 12 이상)';

  @override
  String get sortContainersByLabel => '컨테이너 정렬 기준';

  @override
  String get autoOpenOnUnlockTitle => '잠금 해제 시 자동으로 열기';

  @override
  String get autoOpenOnUnlockActiveSubtitle => '볼트 잠금 해제 후 자동으로 엽니다';

  @override
  String get autoOpenOnUnlockInactiveSubtitle => '볼트만 잠금 해제하고 대시보드에 머무릅니다';

  @override
  String get enableJsHtmlTitle => 'HTML 뷰어에서 자바스크립트 활성화';

  @override
  String get jsEnabledSubtitle => '로컬 HTML 파일에 자바스크립트가 활성화되어 있습니다';

  @override
  String get jsDisabledSubtitle => '로컬 HTML 파일에 자바스크립트가 비활성화되어 있습니다';

  @override
  String get fastStorageAccessTitle => '빠른 저장소 접근';

  @override
  String get fastStorageAccessGrantedSubtitle => '모든 파일 접근 권한이 부여됨 (최대 속도)';

  @override
  String get fastStorageAccessNotGrantedSubtitle =>
      '최적의 속도를 위해 시스템 설정에서 모든 파일 접근 권한을 부여하세요';

  @override
  String get showStorageLocationsTitle => '사이드바에 저장소 위치 표시';

  @override
  String get showStorageLocationsSubtitle =>
      '로컬 저장소와 추가한 위치를 표시합니다. 로컬 저장소에는 모든 파일 접근 권한이 필요합니다.';

  @override
  String get localStorageCardTitle => '로컬 저장소';

  @override
  String get enableFastStorageAccessTitle => '빠른 저장소 접근 활성화';

  @override
  String get enableFastStorageAccessMessage =>
      '모든 파일 접근 권한을 허용하면 파일을 직접 처리해 폴더 볼트가 빨라집니다.';

  @override
  String get disableStorageAccessTitle => '저장소 접근 비활성화';

  @override
  String get disableStorageAccessMessage =>
      '모든 파일 접근 권한은 시스템 설정에서 꺼야 합니다. 설정을 여시겠습니까?';

  @override
  String get enableStoragePermissionLegacyTitle => '저장소 접근 허용';

  @override
  String get enableStoragePermissionLegacyMessage =>
      '저장소 권한을 허용하면 파일을 직접 처리해 폴더 볼트가 빨라집니다. Android가 확인을 요청합니다.';

  @override
  String get disableStoragePermissionLegacyMessage =>
      '저장소 권한은 시스템 설정에서 꺼야 합니다. 설정을 여시겠습니까?';

  @override
  String get openSettings => '설정 열기';

  @override
  String get useThisPasswordButton => '이 비밀번호 사용';

  @override
  String get quickPasswordGeneratorSheetTitle => '비밀번호 생성기';

  @override
  String get androidFileProviderTitle => 'Android 파일 제공자';

  @override
  String get androidFileProviderSubtitle => '새 컨테이너를 기본적으로 Android 파일 선택기에 노출';

  @override
  String get thumbnailCachingDefaultLabel => '썸네일 캐싱 (기본값)';

  @override
  String get thumbnailQualityDefaultLabel => '썸네일 품질 (기본값)';

  @override
  String get fileAssociationsHeader => '파일 연결';

  @override
  String get noFileAssociationsYet => '저장된 파일 연결이 없습니다.';

  @override
  String get defaultActionsHeader => '비표준 파일을 열 때의 기본 동작:';

  @override
  String get removeAssociationTooltip => '연결 제거';

  @override
  String get sectionBackupRestore => '백업';

  @override
  String get exportSettingsTitle => '설정 내보내기';

  @override
  String get exportSettingsSubtitle =>
      '앱, 파일 관리자, 미디어 플레이어, 텍스트 편집기 설정을 파일로 저장합니다. 스킨은 선택 사항입니다.';

  @override
  String get importSettingsTitle => '설정 가져오기';

  @override
  String get importSettingsSubtitle =>
      '파일에서 앱, 파일 관리자, 미디어 플레이어, 텍스트 편집기 설정을 복원';

  @override
  String get importSettingsConfirmTitle => '설정을 가져올까요?';

  @override
  String get importSettingsConfirmMessage =>
      '앱 설정을 덮어씁니다. 스킨과 레이아웃은 유지됩니다. 되돌릴 수 없습니다.';

  @override
  String get exportSettingsOnlyTitle => '설정만';

  @override
  String get exportSettingsOnlySubtitle => '앱, 파일 관리자, 미디어 플레이어, 텍스트 편집기 설정';

  @override
  String get exportSettingsWithSkinsTitle => '설정 및 스킨';

  @override
  String get exportSettingsWithSkinsSubtitle => '사용자 지정 앱 스킨도 함께 저장합니다';

  @override
  String get importSettingsConfirmFullMessage =>
      '앱, 파일 관리자, 미디어 플레이어, 텍스트 편집기 설정을 레이아웃까지 덮어씁니다. 스킨은 유지됩니다. 되돌릴 수 없습니다.';

  @override
  String get importSettingsConfirmFullSkinsMessage =>
      '앱, 파일 관리자, 미디어 플레이어, 텍스트 편집기 설정을 레이아웃까지 덮어쓰고 이 파일의 스킨을 추가합니다. 이미 있는 스킨은 교체됩니다. 되돌릴 수 없습니다.';

  @override
  String get exportSettingsSuccessMessage => '설정을 내보냈습니다';

  @override
  String get importSettingsSuccessMessage => '설정을 가져왔습니다';

  @override
  String get exportSettingsErrorMessage => '설정을 내보낼 수 없습니다';

  @override
  String get importSettingsInvalidFileMessage => '해당 파일은 유효한 설정 내보내기 파일이 아닙니다';

  @override
  String get sectionDebug => '디버그';

  @override
  String get debugLoggingTitle => '디버그 로깅';

  @override
  String get debugLoggingSubtitle => '컨테이너 작업에 대한 자세한 진단 로그를 기록합니다';

  @override
  String get logcatTitle => 'Logcat';

  @override
  String get logcatSubtitle => '기기 로그 보기 및 저장';

  @override
  String logcatSavedMessage(String path) {
    return '로그가 $path에 저장되었습니다';
  }

  @override
  String get logcatSaveErrorMessage => '로그 저장에 실패했습니다';

  @override
  String get logcatCopiedMessage => '로그가 클립보드에 복사되었습니다';

  @override
  String get logcatUnavailableMessage => '이 기기에서는 Logcat을 사용할 수 없습니다';

  @override
  String get logcatEmptyMessage => '로그 줄을 기다리는 중…';

  @override
  String get logcatClearTooltip => '로그 지우기';

  @override
  String get logcatSaveTooltip => '로그 저장';

  @override
  String get logcatFilterAppOnly => '앱만';

  @override
  String get logcatFilterAll => '모든 로그';

  @override
  String get logcatSearchHint => '로그 검색…';

  @override
  String get logcatClearedMessage => '로그가 지워졌습니다';

  @override
  String get logcatCopyTooltip => '로그 복사';

  @override
  String get retryButton => '다시 시도';

  @override
  String get aboutAppTitle => 'VaultExplorer 정보';

  @override
  String get failedToSaveSettings => '설정 저장에 실패했습니다';

  @override
  String get masterPasswordSetSnack => '마스터 비밀번호가 설정되었습니다';

  @override
  String get passwordCannotBeEmpty => '비밀번호는 비워 둘 수 없습니다';

  @override
  String get atLeast4CharsRequired => '4자 이상 필요합니다';

  @override
  String get passwordsDoNotMatch => '비밀번호가 일치하지 않습니다';

  @override
  String get failedToHashPassword => '비밀번호 해시 생성에 실패했습니다 — 다시 시도해 주세요';

  @override
  String get languageLabel => '언어';

  @override
  String get biometricNotAvailable => '이 기기에서는 생체 인식을 사용할 수 없습니다';

  @override
  String get biometricsChangedFallbackMessage =>
      '기기의 생체 정보가 변경되어 생체 인식 잠금 해제가 꺼졌습니다. 비밀번호를 사용하세요.';

  @override
  String get unlockVaultExplorerReason => 'VaultExplorer 잠금 해제';

  @override
  String biometricErrorWithCode(String code) {
    return '생체 인식 오류: $code';
  }

  @override
  String tooManyFailedAttempts(num seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds초',
    );
    return '실패 횟수가 너무 많습니다. $_temp0 후 다시 시도하세요.';
  }

  @override
  String get enterMasterPasswordPrompt => '마스터 비밀번호를 입력하세요';

  @override
  String incorrectPasswordLockedFor(int seconds, num attempts) {
    String _temp0 = intl.Intl.pluralLogic(
      attempts,
      locale: localeName,
      other: '$attempts회',
    );
    return '비밀번호가 올바르지 않습니다. $_temp0 실패하여 $seconds초 동안 잠깁니다.';
  }

  @override
  String incorrectPasswordAttempts(num attempts) {
    String _temp0 = intl.Intl.pluralLogic(
      attempts,
      locale: localeName,
      other: '실패 $attempts회',
    );
    return '비밀번호가 올바르지 않습니다 ($_temp0).';
  }

  @override
  String get brandNameNoSpace => 'VaultExplorer';

  @override
  String get enterPasswordSubtitle => '계속하려면 마스터 비밀번호를 입력하세요';

  @override
  String get masterPasswordFieldLabelTitleCase => '마스터 비밀번호';

  @override
  String get unlock => '잠금 해제';

  @override
  String get connectAtLeast4Dots => '점을 4개 이상 연결하세요';

  @override
  String get patternsDontMatch => '패턴이 일치하지 않습니다 — 다시 시도하세요';

  @override
  String get drawUnlockPatternTitle => '잠금 해제 패턴 그리기';

  @override
  String get confirmPatternTitle => '패턴을 확인하세요';

  @override
  String get drawSamePatternAgain => '같은 패턴을 다시 그리세요';

  @override
  String get enterAtLeast4Digits => '4자리 이상의 숫자를 입력하세요';

  @override
  String get pinsDontMatch => 'PIN이 일치하지 않습니다 — 다시 시도하세요';

  @override
  String get createUnlockPinTitle => '잠금 해제 PIN을 만드세요';

  @override
  String get confirmPinTitle => 'PIN을 확인하세요';

  @override
  String get enterSamePinAgain => '같은 PIN을 다시 입력하세요';

  @override
  String get enterUnlockPinTitle => '잠금 해제 PIN 입력';

  @override
  String get noPinConfiguredMessage => '설정된 PIN이 없습니다. 비밀번호를 수동으로 입력하세요.';

  @override
  String pinLockedForSeconds(int seconds) {
    return '실패 횟수가 너무 많습니다. $seconds초 동안 잠깁니다.';
  }

  @override
  String get initSecureCredsPinMessage =>
      '보안 자격 증명을 설정하는 중입니다. PIN 접근을 허용하려면 한 번 직접 잠금 해제하세요.';

  @override
  String get setPinButton => 'PIN 설정';

  @override
  String get changePinButton => 'PIN 변경';

  @override
  String get pinSetupRequiredBeforeSaving => '저장하기 전에 PIN을 설정하세요.';

  @override
  String get pinSetupRequiredAboveBeforeSaving => '저장하기 전에 위에서 PIN을 설정하세요.';

  @override
  String get verifyPinTitle => 'PIN 확인';

  @override
  String get incorrectPinError => 'PIN이 올바르지 않습니다';

  @override
  String get moreOptionsTooltip => '더보기';

  @override
  String get containerAlreadyMounted => '이 컨테이너는 이미 마운트되어 있습니다.';

  @override
  String get noVaultFolderFormatDetected =>
      '이 폴더에 masterkey.cryptomator, gocryptfs.conf, cryfs.config가 없습니다.';

  @override
  String get savedContainerSettingsNotFound => '이 컨테이너의 저장된 설정을 찾을 수 없습니다.';

  @override
  String couldNotUpdateContainerLocation(String error) {
    return '컨테이너 위치를 업데이트할 수 없습니다: $error';
  }

  @override
  String filePickerFailed(String error) {
    return '파일 선택기 실패: $error';
  }

  @override
  String get passwordOrKeyfilesRequired => '비밀번호 또는 키파일이 필요합니다';

  @override
  String get incorrectPasswordOrInvalidVault => '비밀번호가 잘못되었거나 유효하지 않은 볼트입니다';

  @override
  String get incorrectPasswordOrInvalidContainer =>
      '비밀번호가 잘못되었거나 유효하지 않은 컨테이너입니다';

  @override
  String get decryptingLabel => '복호화 중…';

  @override
  String get loadingContainerFromStorage =>
      '컨테이너를 불러오는 중… 큰 컨테이너나 클라우드 컨테이너는 시간이 걸릴 수 있습니다.';

  @override
  String luksKeyslotProgress(int attempted, int total) {
    return '키 슬롯 $attempted/$total 시도 중…';
  }

  @override
  String get luksKeyslotProgressUnknown => '키 슬롯 시도 중…';

  @override
  String bitlockerCredentialProgress(int attempted, int total) {
    return '자격 증명 $attempted/$total 확인 중…';
  }

  @override
  String get bitlockerCredentialProgressUnknown => '자격 증명 확인 중…';

  @override
  String veracryptAlgoProgress(String algo, String slotName) {
    return '$algo($slotName) 시도 중…';
  }

  @override
  String get mountContainerTitle => '컨테이너 마운트';

  @override
  String formatContainerLabel(String format) {
    return '$format 컨테이너';
  }

  @override
  String formatVaultLabel(String format) {
    return '$format 볼트';
  }

  @override
  String get encryptedContainerLabel => '암호화된 컨테이너';

  @override
  String get tapToSelectVaultFolder => '탭하여 볼트 폴더 선택…';

  @override
  String get tapToSelectContainerFile => '탭하여 컨테이너 파일 선택…';

  @override
  String get containerMissingTitle => '컨테이너 없음';

  @override
  String get containerMissingExplanation =>
      '컨테이너가 이동 또는 삭제되었거나 저장소가 연결 해제되었습니다.';

  @override
  String get retryButtonLabel => '다시 시도';

  @override
  String get locateFileButtonLabel => '파일 찾기';

  @override
  String get usePasswordButtonLabel => '비밀번호 사용';

  @override
  String get authenticateButtonLabel => '인증';

  @override
  String get usePasswordInsteadButtonLabel => '대신 비밀번호 사용';

  @override
  String get usingSavedPasswordTooltip => '저장된 비밀번호 사용 중';

  @override
  String get luksKeyfileReplacesPasswordNote =>
      'LUKS 컨테이너에서는 키파일이 비밀번호를 대체합니다.';

  @override
  String get readOnlyModeContainerSubtitle => '이 컨테이너 변경을 허용하지 않고 마운트합니다';

  @override
  String get rememberContainerLabel => '컨테이너 기억';

  @override
  String get rememberContainerSubtitle => '빠른 접근을 위해 대시보드에 고정';

  @override
  String get cancelUnlockButtonLabel => '잠금 해제 취소';

  @override
  String get biometricSubjectContainer => '컨테이너';

  @override
  String get biometricSubjectUsbDrive => 'USB 드라이브';

  @override
  String get usbNoSavedCredentialsMessage => '저장된 비밀번호를 찾을 수 없습니다. 수동으로 입력하세요.';

  @override
  String get decryptingDriveLabel => '드라이브 복호화 중…';

  @override
  String reconnectUsbDriveTitle(String label) {
    return '\"$label\" 다시 연결';
  }

  @override
  String get unlockUsbDriveTitle => 'USB 드라이브 잠금 해제';

  @override
  String get noUsbStorageDetectedTitle => 'USB 저장소가 감지되지 않음';

  @override
  String authenticateToUnlockPrompt(String subject) {
    return '$subject 잠금 해제를 위해 인증하세요';
  }

  @override
  String get noPatternConfiguredMessage => '설정된 패턴이 없습니다. 비밀번호를 수동으로 입력하세요.';

  @override
  String patternLockedForSeconds(int seconds) {
    return '실패 횟수가 너무 많습니다. $seconds초 동안 잠깁니다.';
  }

  @override
  String get initSecureCredsBiometricMessage =>
      '보안 자격 증명을 설정하는 중입니다. 생체 인식 접근을 허용하려면 한 번 직접 잠금 해제하세요.';

  @override
  String get initSecureCredsPatternMessage =>
      '보안 자격 증명을 설정하는 중입니다. 패턴 접근을 허용하려면 한 번 직접 잠금 해제하세요.';

  @override
  String get mountExistingContainerTitle => '기존 컨테이너 마운트';

  @override
  String get mountUsbDriveTitle => 'USB 드라이브 마운트';

  @override
  String get mountUsbDriveSubtitle => 'OTG 플래시 드라이브의 컨테이너 잠금을 해제합니다';

  @override
  String get formatUsbDriveTitle => 'USB 드라이브 포맷';

  @override
  String get formatUsbDriveSubtitle => '드라이브를 지우고 새 암호화 컨테이너를 만듭니다';

  @override
  String get createNewContainerTitle => '새 컨테이너 만들기';

  @override
  String get lockBeforeRemovingWarning => '제거하기 전에 컨테이너를 잠그세요.';

  @override
  String get settingsTooltip => '설정';

  @override
  String get addVaultFabLabel => '볼트 추가';

  @override
  String removedLabelUndo(String label) {
    return '\"$label\" 제거됨';
  }

  @override
  String get undo => '실행 취소';

  @override
  String get pdfViewerNoSourceProvided => 'PDF 소스가 제공되지 않았습니다.';

  @override
  String get pdfViewerFileEmpty => 'PDF 파일이 비어 있거나 읽을 수 없습니다.';

  @override
  String get pdfViewerNoDocumentLoaded => '로드된 PDF 문서가 없습니다.';

  @override
  String get add => '추가';

  @override
  String get reset => '재설정';

  @override
  String couldNotExpose(String name) {
    return '\"$name\"을(를) 노출할 수 없습니다.';
  }

  @override
  String nowAvailableToOtherApps(String name) {
    return '\"$name\"이(가) 이제 다른 앱에서 사용할 수 있습니다.';
  }

  @override
  String couldNotUnmount(String name) {
    return '\"$name\"을(를) 마운트 해제할 수 없습니다.';
  }

  @override
  String pinnedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '항목 $count개 고정됨',
    );
    return '$_temp0';
  }

  @override
  String unpinnedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '항목 $count개 고정 해제됨',
    );
    return '$_temp0';
  }

  @override
  String get readOnlyThumbnailWarning =>
      '읽기 전용 마운트 — 썸네일은 표시되지만 이번 세션에는 컨테이너에 저장되지 않습니다.';

  @override
  String failedLoadingFolder(String type) {
    return '폴더 로드 실패: $type';
  }

  @override
  String failedToReadArchive(String type) {
    return '압축 파일 읽기 실패: $type';
  }

  @override
  String get archivePasswordPromptTitle => '비밀번호로 보호됨';

  @override
  String get archivePasswordPromptMessage =>
      '비밀번호로 보호된 압축 파일입니다. 보려면 비밀번호를 입력하세요.';

  @override
  String get failedToReadFileFromArchive => '압축 파일에서 파일을 읽지 못했습니다';

  @override
  String failedToExtractFile(String type) {
    return '파일 압축 풀기 실패: $type';
  }

  @override
  String get failedToReadSecureItem => '보안 항목 읽기 실패';

  @override
  String get openFileDialogTitle => '파일 열기';

  @override
  String chooseHowToOpen(String name) {
    return '\"$name\"을(를) 여는 방법을 선택하세요:';
  }

  @override
  String get openAsEllipsis => '다른 형식으로 열기…';

  @override
  String get chooseFileTypeToOpenAs => '열 파일 형식을 선택하세요';

  @override
  String alwaysRememberChoiceExt(String ext) {
    return '.$ext 파일에 대해 항상 선택 항목 기억';
  }

  @override
  String get alwaysRememberChoiceNoExt => '확장자 없는 파일에 대해 항상 선택 항목 기억';

  @override
  String get openAsDialogTitle => '다른 형식으로 열기';

  @override
  String get mimeTypeText => '텍스트';

  @override
  String get mimeTypeImage => '이미지';

  @override
  String get mimeTypeVideo => '동영상';

  @override
  String get mimeTypeAudio => '오디오';

  @override
  String get mimeTypeArchive => '압축 파일';

  @override
  String get mimeTypeOther => '기타';

  @override
  String get scanningSubfoldersForMedia => '하위 폴더에서 미디어를 검색하는 중…';

  @override
  String get noMediaFilesFoundRecursive => '이 폴더 또는 하위 폴더에서 미디어 파일을 찾을 수 없습니다';

  @override
  String failedToScanSubfolders(String error) {
    return '하위 폴더 검색 실패: $error';
  }

  @override
  String scanningSubfoldersForMediaProgress(int count) {
    return '하위 폴더에서 미디어 검색 중… $count개 확인함';
  }

  @override
  String get mediaScanCancelled => '미디어 검색이 취소되었습니다';

  @override
  String get mediaScanLimitReached => '많은 폴더를 확인한 후 검색을 중단했습니다. 미디어를 찾지 못했습니다.';

  @override
  String get noAppFoundForFileType => '이 파일 형식을 처리할 앱을 찾을 수 없습니다';

  @override
  String couldNotOpenFile(String name) {
    return '\"$name\"을(를) 열 수 없습니다';
  }

  @override
  String get couldNotShareFiles => '선택한 파일을 공유할 수 없습니다';

  @override
  String get readOnlyCantMove => '읽기 전용 컨테이너 — 항목을 이동할 수 없습니다.';

  @override
  String get readOnlyCantPaste => '읽기 전용 컨테이너 — 항목을 붙여넣을 수 없습니다.';

  @override
  String get clipboardSourceInvalid => '클립보드 소스가 유효하지 않습니다';

  @override
  String get crossContainerPasteNotConfigured => '컨테이너 간 붙여넣기가 설정되어 있지 않습니다.';

  @override
  String get crossContainerPasteRequiresBothMounted =>
      '컨테이너 간에 붙여넣으려면 두 컨테이너가 모두 마운트되어 있어야 합니다.';

  @override
  String get readOnlyCantDelete => '읽기 전용 컨테이너 — 항목을 삭제할 수 없습니다.';

  @override
  String exportedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '파일 $count개 내보내기 완료',
    );
    return '$_temp0';
  }

  @override
  String get exportCancelledOrFailed => '내보내기가 취소되었거나 실패했습니다';

  @override
  String get deleteOriginalTitle => '원본을 삭제할까요?';

  @override
  String get deleteOriginalFolderMessage => '가져오기 완료. 원본 폴더를 기기에서 삭제할까요?';

  @override
  String get deleteOriginalFilesMessage => '가져오기 완료. 원본 파일을 기기에서 삭제할까요?';

  @override
  String get keepOriginal => '원본 유지';

  @override
  String get deleteOriginalButton => '원본 삭제';

  @override
  String deletedOriginalCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '원본 항목 $count개 삭제됨',
    );
    return '$_temp0';
  }

  @override
  String get couldNotDeleteOriginals => '원본을 안전하게 삭제할 수 없습니다';

  @override
  String get videoCapturedEncrypted => '동영상이 저장되었습니다';

  @override
  String get photoCapturedEncrypted => '사진이 저장되었습니다';

  @override
  String cameraCaptureFailed(String type) {
    return '카메라 촬영 실패: $type';
  }

  @override
  String extractAllFilesToFolder(String folder) {
    return '모든 파일을 \"$folder\" 폴더에 압축 풀까요?';
  }

  @override
  String get extract => '압축 풀기';

  @override
  String extractedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '파일 $count개 압축 풀기 완료',
    );
    return '$_temp0';
  }

  @override
  String failedToExtractGeneric(String type) {
    return '압축 풀기 실패: $type';
  }

  @override
  String get archiveSelectionAction => '압축';

  @override
  String get createArchiveTitle => '압축 파일 만들기';

  @override
  String failedToArchiveGeneric(String type) {
    return '압축 실패: $type';
  }

  @override
  String get createArchiveEncryptFilenames => '파일 이름 암호화';

  @override
  String get closeSearchTooltip => '검색 닫기';

  @override
  String get searchInThisFolderTooltip => '이 폴더에서 검색';

  @override
  String get playMediaHereTooltip => '여기서 미디어 재생';

  @override
  String get rootFolderLabel => '루트';

  @override
  String folderPickerFailed(String error) {
    return '폴더 선택기 실패: $error';
  }

  @override
  String get addAVaultTitle => '볼트 추가';

  @override
  String get selectEmptyDestinationFolderFirst => '먼저 빈 대상 폴더를 선택하세요';

  @override
  String get passwordRequired => '비밀번호가 필요합니다';

  @override
  String get vaultCreatedSuccessfully => '볼트가 성공적으로 생성되었습니다.';

  @override
  String get vaultCreationFailedEmptyFolder => '볼트 생성 실패 — 폴더가 비어 있어야 합니다.';

  @override
  String get unknownErrorOccurred => '알 수 없는 오류가 발생했습니다';

  @override
  String get containerNameRequired => '컨테이너 이름이 필요합니다';

  @override
  String get enterValidSizeGreaterThanZero => '0보다 큰 유효한 크기를 입력하세요';

  @override
  String get passwordOrKeyfileRequired => '비밀번호 또는 최소 1개의 키파일이 필요합니다';

  @override
  String get standardVolumePasswordsDoNotMatch => '표준 볼륨 비밀번호가 일치하지 않습니다';

  @override
  String get hiddenVolumePasswordsDoNotMatch => '숨김 볼륨 비밀번호가 일치하지 않습니다';

  @override
  String get containerFileCreatedSuccessfully => '컨테이너 파일이 성공적으로 생성되었습니다.';

  @override
  String get containerCreationCancelledOrFailed => '컨테이너 생성이 취소되었거나 실패했습니다.';

  @override
  String insufficientSpaceForContainer(String needed, String available) {
    return '여유 공간이 부족합니다. 필요: $needed, 사용 가능: $available.';
  }

  @override
  String get vaultKindContainerFile => '컨테이너 파일';

  @override
  String get vaultKindFolderVault => '폴더 볼트';

  @override
  String get formatFileSystemLabel => '파일 시스템 포맷';

  @override
  String get containerFormatLabel => '컨테이너 형식';

  @override
  String get fileNameLabel => '파일 이름';

  @override
  String get containerSizeLabel => '컨테이너 크기';

  @override
  String get unitLabel => '단위';

  @override
  String get passwordFieldLabel => '비밀번호';

  @override
  String get confirmPasswordFieldLabelTitleCase => '비밀번호 확인';

  @override
  String get hiddenVolumeHeader => '숨김 볼륨';

  @override
  String get createHiddenVolumeToggleTitle => '숨김 볼륨 만들기';

  @override
  String get createInvisibleSecondaryVolume => '보이지 않는 보조 볼륨을 만듭니다';

  @override
  String get setOuterPasswordFirstToEnable => '활성화하려면 먼저 외부 비밀번호 또는 키파일을 설정하세요';

  @override
  String get hiddenPasswordLabel => '숨김 비밀번호';

  @override
  String get confirmHiddenPasswordLabel => '숨김 비밀번호 확인';

  @override
  String get hiddenSizeLabel => '숨김 크기';

  @override
  String get unitMbMegabytes => 'MB(메가바이트)';

  @override
  String get unitGbGigabytes => 'GB(기가바이트)';

  @override
  String get hiddenFileSystemLabel => '숨김 파일 시스템';

  @override
  String get vaultFormatLabel => '볼트 형식';

  @override
  String get gocryptfsCipherLabel => '콘텐츠 암호화 방식';

  @override
  String get gocryptfsNamesRandomIvOption => '폴더별 무작위(기본값)';

  @override
  String get gocryptfsNamesDeterministicOption => '결정론적(동기화 폴더용)';

  @override
  String get cryfsCipherLabel => '콘텐츠 암호화 방식';

  @override
  String get cryfsBlockSizeLabel => '블록 크기';

  @override
  String get destinationFolderLabel => '대상 폴더';

  @override
  String get selectEmptyFolderLabel => '빈 폴더를 선택하세요';

  @override
  String get tapToChooseVaultLocation => '탭하여 볼트가 생성될 위치 선택…';

  @override
  String get folderVaultLimitationsNote =>
      '폴더 볼트는 키파일, PIM, 숨김 볼륨, VeraCrypt/LUKS 암호를 지원하지 않습니다.';

  @override
  String get createVaultButton => '볼트 만들기';

  @override
  String get createContainerButton => '컨테이너 만들기';

  @override
  String get vaultCreationInProgressWait => '볼트를 만드는 중입니다. 잠시 기다려 주세요.';

  @override
  String get containerCreationInProgressWait => '컨테이너를 만드는 중입니다. 잠시 기다려 주세요.';

  @override
  String get createEncryptedVaultTitle => '암호화된 볼트 만들기';

  @override
  String get createEncryptedContainerTitle => '암호화된 컨테이너 만들기';

  @override
  String get unitMbShort => 'MB';

  @override
  String get unitGbShort => 'GB';

  @override
  String get couldNotReadDriveCapacity =>
      '드라이브 용량을 읽을 수 없습니다 — 크기를 수동으로 입력하세요.';

  @override
  String get selectUsbDriveFirst => '먼저 USB 드라이브를 선택하세요';

  @override
  String eraseDeviceTitle(String name) {
    return '\"$name\"을(를) 지울까요?';
  }

  @override
  String get eraseDeviceMessage =>
      '이 USB 드라이브의 모든 데이터를 영구적으로 삭제하고 새 암호화 컨테이너로 대체합니다. 되돌릴 수 없습니다.';

  @override
  String get eraseAndCreateButton => '지우고 만들기';

  @override
  String get usbPermissionRequiredToContinue => '계속하려면 USB 권한이 필요합니다';

  @override
  String get usbContainerCreatedSnack =>
      'USB 컨테이너가 생성되었습니다. 잠금을 해제하려면 \"USB 드라이브 마운트\"를 사용하세요.';

  @override
  String get usbContainerCreationFailed => 'USB 컨테이너 생성에 실패했습니다.';

  @override
  String get formattingErasesEverythingWarning => '포맷하면 드라이브의 모든 데이터가 삭제됩니다.';

  @override
  String get selectUsbDriveLabel => 'USB 드라이브 선택';

  @override
  String get noUsbStorageDetected => 'USB 저장소가 감지되지 않음';

  @override
  String get connectOtgDriveToFormat => '포맷하려면 OTG 드라이브를 연결하세요';

  @override
  String get refreshListButton => '목록 새로고침';

  @override
  String get readyToFormat => '포맷 준비 완료';

  @override
  String get permissionRequired => '권한 필요';

  @override
  String get readingDriveCapacity => '드라이브 용량을 읽는 중…';

  @override
  String get mustNotExceedDriveCapacity => '드라이브의 실제 용량을 초과할 수 없습니다.';

  @override
  String get quickFormatTitle => '빠른 포맷';

  @override
  String get quickFormatDescription =>
      '0으로 채우기를 건너뜁니다. 더 빠르지만 기존 데이터가 안전하게 지워지지 않습니다.';

  @override
  String get eraseAndCreateContainerButton => '지우고 컨테이너 만들기';

  @override
  String get usbContainerCreationInProgressWait =>
      '컨테이너를 만드는 중입니다. 잠시 기다려 주세요.';

  @override
  String get formatUsbDriveScreenTitle => 'USB 드라이브 포맷';

  @override
  String get playlistTransitionAnimationLabel => '재생 목록 전환 애니메이션';

  @override
  String get playlistTransitionSlideLabel => '슬라이드(기본값)';

  @override
  String get playlistTransitionFadeLabel => '페이드';

  @override
  String get playlistTransitionZoomLabel => '확대/축소';

  @override
  String get playlistTransitionDepthLabel => '깊이 스택';

  @override
  String get playlistTransitionCubeLabel => '3D 큐브';

  @override
  String get playlistTransitionFlipLabel => '3D 플립';

  @override
  String get useBackupHeaderToggleTitle => '백업 헤더 사용';

  @override
  String get useBackupHeaderToggleSubtitle =>
      '기본 헤더가 손상된 경우 볼륨 끝의 백업 헤더를 사용합니다.';

  @override
  String get keepCurrentOption => '현재 설정 유지';

  @override
  String get toolExpandVolumeSubtitle => '데스크톱 Volume Expander처럼 표준 볼륨을 확장합니다';

  @override
  String get luksToolsExpandNote =>
      '먼저 컨테이너를 백업하세요. LUKS1과 LUKS2를 지원합니다. NTFS와 ext2/3/4는 제자리에서 확장할 수 있지만 FAT와 exFAT는 할 수 없습니다. 추가 공간은 암호화된 0으로 채울 수 있습니다. 키파일은 비밀번호를 대체합니다.';

  @override
  String get bitlockerToolsExpandNote =>
      '먼저 컨테이너를 백업하세요. 추가 공간을 포함하도록 BitLocker 메타데이터를 다시 쓰므로 먼저 사본으로 테스트하세요. 완전히 암호화된 BitLocker 볼륨(Windows 7 이상)에서 사용할 수 있으며, 원시 파일 또는 고정/동적 VHD/VHDX 안에서 동작합니다. 디스크 이미지는 새 전체 크기를 입력하세요. 가상 디스크와 마지막 파티션(MBR 또는 GPT)도 함께 커지므로 BitLocker 파티션이 마지막이어야 합니다. BitLocker To Go와 사용된 공간만 암호화하는 방식은 지원하지 않습니다. NTFS는 제자리에서 확장할 수 있지만 FAT와 exFAT는 할 수 없습니다. 추가 공간은 암호화된 0으로 채울 수 있습니다. 비밀번호 또는 48자리 복구 키로 잠금 해제하세요.';

  @override
  String get bitlockerToolsPasswordLabel => '비밀번호 또는 복구 키';

  @override
  String get toolHiddenInExistingTitle => '숨김 볼륨 추가';

  @override
  String get toolHiddenInExistingSubtitle => '기존 표준 볼륨 내에 숨김 볼륨 생성';

  @override
  String get vcToolsNoContainer => '선택된 컨테이너 없음';

  @override
  String get vcToolsPasswordLabel => '볼륨 비밀번호';

  @override
  String get vcToolsPimLabel => 'PIM(선택 사항)';

  @override
  String get vcToolsInitFreeSpace => '새 공간 초기화';

  @override
  String get vcToolsInitFreeSpaceHint =>
      '추가 공간을 암호화된 데이터로 채워 나머지와 구분되지 않게 합니다. 빠르게 확장하려면 끄세요.';

  @override
  String get vcToolsExpandAction => '볼륨 확장';

  @override
  String get vcToolsExpandNote =>
      '먼저 컨테이너를 확장한 다음, 가능한 경우 파일 시스템을 새 공간까지 늘립니다(NTFS, ext2/3/4). FAT와 exFAT는 제자리에서 확장할 수 없으며 새 공간은 할당되지 않은 상태로 남습니다. 먼저 백업하세요.';

  @override
  String get vcToolsExpandDone => '볼륨이 확장되었습니다';

  @override
  String get vcToolsGrowFsToggle => '파일 시스템도 확장';

  @override
  String get vcToolsGrowFsToggleHint =>
      'NTFS 및 ext2/3/4 볼륨이 다시 포맷하지 않고 새 공간을 바로 사용할 수 있게 합니다.';

  @override
  String get vcToolsGrowFsOnlyAction => '파일 시스템만 확장';

  @override
  String get vcToolsFsGrown => '파일 시스템이 확장되었습니다. 추가된 공간을 사용할 수 있습니다.';

  @override
  String get vcToolsFsAlreadyFills => '파일 시스템이 이미 볼륨 전체를 사용하고 있습니다.';

  @override
  String get vcToolsFsUnsupported =>
      '이 파일 시스템은 제자리에서 확장할 수 없습니다(FAT, exFAT). 다시 포맷하기 전까지 새 공간은 할당되지 않은 상태로 남습니다. 먼저 파일을 백업하세요.';

  @override
  String get vcToolsFsBusy =>
      '아직 열려 있는 파일이 있습니다. 파일을 닫고 볼륨을 잠근 뒤 “파일 시스템만 확장”을 다시 시도하세요.';

  @override
  String get vcToolsFsNeedsCheck =>
      '파일 시스템 검사가 필요합니다. “확인 및 복구”를 실행한 후 “파일 시스템만 확장”을 사용하세요.';

  @override
  String get vcToolsFsFailed =>
      '파일 시스템을 확장하지 못했습니다. 볼륨 자체는 확장되었습니다. 사용하기 전에 “확인 및 복구”를 실행하세요.';

  @override
  String get vcToolsAnalyzeAction => '여유 공간 확인';

  @override
  String get vcToolsMaxHidden => '생성 가능한 최대 숨김 볼륨 크기';

  @override
  String get vcToolsNoRoom => '숨김 볼륨을 만들 공간이 없습니다. 외부 볼륨의 끝부분이 사용 중입니다.';

  @override
  String get vcToolsHiddenSizeLabel => '숨김 볼륨 크기(MiB)';

  @override
  String get vcToolsHiddenPasswordLabel => '숨김 볼륨 비밀번호';

  @override
  String get vcToolsHiddenConfirmLabel => '숨김 볼륨 비밀번호 확인';

  @override
  String get vcToolsHiddenFsLabel => '숨김 볼륨 파일 시스템';

  @override
  String get vcToolsQuickFormat => '빠른 포맷';

  @override
  String get vcToolsCreateHiddenAction => '숨김 볼륨 생성';

  @override
  String get vcToolsHiddenDone => '숨김 볼륨이 생성되었습니다';

  @override
  String get vcToolsHiddenNote =>
      '숨김 볼륨은 외부 볼륨 끝의 여유 공간을 사용합니다. 외부 볼륨에 쓸 때는 항상 숨김 볼륨 보호를 켜고 마운트하세요. 그렇지 않으면 숨김 볼륨이 덮어써질 수 있습니다.';

  @override
  String get vcToolsPasswordsDiffer => '비밀번호가 일치하지 않습니다.';

  @override
  String get vcToolsInvalidSize => '유효한 크기를 입력하십시오.';

  @override
  String get vcToolsCredentialsRequired => '볼륨 비밀번호를 입력하거나 키파일을 추가하십시오.';

  @override
  String get readOnlyModeLabel => '읽기 전용 모드';

  @override
  String get alwaysOpenReadOnlyLabel => '항상 읽기 전용';

  @override
  String get changePasswordTitle => '비밀번호 변경';

  @override
  String get confirmNewPasswordLabel => '새 비밀번호 확인';

  @override
  String get mediaDiagnosticsTitle => '미디어 진단';

  @override
  String get textEditorReadOnlyIndicatorLabel => '읽기 전용';

  @override
  String get textEditorCaretScrubberLabel => '커서를 이동하려면 좌우로 드래그하세요';

  @override
  String get textEditorFindTooltip => '파일에서 찾기';

  @override
  String get textEditorFindHint => '찾기';

  @override
  String get textEditorReplaceHint => '바꾸기';

  @override
  String get textEditorToggleReplaceTooltip => '바꾸기 전환';

  @override
  String get textEditorPreviousMatchTooltip => '이전 일치 항목';

  @override
  String get textEditorNextMatchTooltip => '다음 일치 항목';

  @override
  String get textEditorCaseSensitiveTooltip => '대/소문자 구분';

  @override
  String get textEditorRegexTooltip => '정규식 사용';

  @override
  String get textEditorCloseFindTooltip => '찾기 닫기';

  @override
  String get textEditorNoMatches => '결과 없음';

  @override
  String get textEditorReplaceAllButton => '모두 바꾸기';

  @override
  String get textEditorMoreActionsTooltip => '추가 작업';

  @override
  String get textEditorGoToLineMenuItem => '줄로 이동…';

  @override
  String get textEditorGoToStartMenuItem => '처음으로 이동';

  @override
  String get textEditorGoToEndMenuItem => '끝으로 이동';

  @override
  String get textEditorFormatDocumentMenuItem => '문서 서식 지정';

  @override
  String get textEditorMinifyJsonMenuItem => 'JSON 축소';

  @override
  String get textEditorFormatFailedMessage =>
      '이 파일의 서식을 지정할 수 없습니다. 먼저 유효한지 확인하세요';

  @override
  String get textEditorGoToLineDialogTitle => '줄로 이동';

  @override
  String get textEditorGoToLineFieldLabel => '줄 번호';

  @override
  String textEditorGoToLineHelperText(int maxLine) {
    return '1–$maxLine';
  }

  @override
  String textEditorGoToLineInvalidNumber(int maxLine) {
    return '1에서 $maxLine 사이의 줄 번호를 입력하세요';
  }

  @override
  String get goToLineButton => '이동';

  @override
  String selectionBarSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개 항목 선택됨',
    );
    return '$_temp0';
  }

  @override
  String get selectAll => '모두 선택';

  @override
  String get deselectAll => '모두 선택 해제';

  @override
  String get layoutModeMasonry => '매스너리';

  @override
  String get conflictResolutionTitle => '파일 충돌';

  @override
  String get replaceExistingFile => '기존 파일 바꾸기';

  @override
  String get sortContainersModeManual => '수동 (드래그하여 순서 변경)';

  @override
  String get sortContainersModeUnlockStatus => '잠금 해제 상태 (해제된 항목 먼저)';

  @override
  String get sortContainersModeNameAZ => '이름 (A–Z)';

  @override
  String get sortContainersModeNameZA => '이름 (Z–A)';

  @override
  String get sortContainersModeNewest => '최신순';

  @override
  String get sortContainersModeOldest => '오래된순';

  @override
  String get thumbnailCacheAppCacheLabel => '앱 캐시';

  @override
  String get thumbnailCacheAppCacheDesc =>
      '앱 캐시에 암호화되어 저장됩니다. 빠르며, 저장 공간이 부족하면 자동으로 삭제됩니다.';

  @override
  String get thumbnailCacheInContainerLabel => '컨테이너 내부';

  @override
  String get thumbnailCacheInContainerDesc =>
      '암호화된 컨테이너 안에 저장됩니다. 안전하지만 쓰기가 느립니다.';

  @override
  String get thumbnailCacheHiddenFolderLabel => '숨김 폴더';

  @override
  String get thumbnailCacheHiddenFolderDesc =>
      '루트의 숨김 폴더 .thumbcache에 저장됩니다. 자동으로 삭제되지 않습니다.';

  @override
  String get thumbnailCacheDisabledLabel => '비활성화됨';

  @override
  String get thumbnailCacheDisabledDesc =>
      '디스크 캐시가 없습니다. 썸네일은 로드할 때마다 다시 생성됩니다.';

  @override
  String get unlockContainerTitle => '컨테이너 잠금 해제';

  @override
  String get standardVolumeSlotName => '표준 볼륨';

  @override
  String get passwordLabel => '비밀번호';

  @override
  String get unlockVaultButtonLabel => '볼트 잠금 해제';

  @override
  String get cryfsStorageAccessWarning =>
      'CryFS는 수천 개의 작은 블록 파일을 사용합니다. 빠른 저장소 접근이 없으면 훨씬 느려집니다.';

  @override
  String get folderVaultStorageAccessWarning =>
      '빠른 저장소 접근이 꺼져 있습니다. 폴더 볼트가 느려질 수 있습니다.';

  @override
  String get unlockDriveButton => '드라이브 잠금 해제';

  @override
  String get selectAllAction => '모두 선택';

  @override
  String get clearSelectionAction => '선택 해제';

  @override
  String get clearSelectionTooltip => '선택 해제';

  @override
  String get selectionOptionsTooltip => '선택 옵션';

  @override
  String get readOnlyContainerTooltip => '읽기 전용 컨테이너';

  @override
  String get moveAction => '이동';

  @override
  String get renameAction => '이름 변경';

  @override
  String get exportToDeviceAction => '기기로 내보내기';

  @override
  String get openWithAppAction => '앱으로 열기';

  @override
  String get shareAction => '공유';

  @override
  String get pinAction => '고정';

  @override
  String get pinSelectedAction => '선택 항목 고정';

  @override
  String get unpinAction => '고정 해제';

  @override
  String get unpinSelectedAction => '선택 항목 고정 해제';

  @override
  String get documentProviderSettingsMenu => '문서 제공자 설정';

  @override
  String get exposeAsDocumentProviderMenu => '문서 제공자로 노출';

  @override
  String get searchInThisFolderHint => '이 폴더에서 검색…';

  @override
  String get clearTooltip => '지우기';

  @override
  String get backToDashboardTooltip => '대시보드로 돌아가기';

  @override
  String get cancelPasteButton => '붙여넣기 취소';

  @override
  String get cancelImportButton => '가져오기 취소';

  @override
  String get continueButton => '계속';

  @override
  String get skipButton => '건너뛰기';

  @override
  String get keepBothButton => '둘 다 유지';

  @override
  String get clearAllButton => '모두 지우기';

  @override
  String get autoMountWhenUnlocksTitle => '컨테이너 잠금 해제 시 자동 마운트';

  @override
  String get autoMountWhenUnlocksSubtitle => '다음에도 이 폴더를 자동으로 다시 노출';

  @override
  String get unmountButton => '마운트 해제';

  @override
  String get filtersMenuItem => '필터';

  @override
  String get sortOptionsTooltip => '정렬 옵션';

  @override
  String get layoutOptionsTooltip => '레이아웃 옵션';

  @override
  String get lockContainerTooltip => '컨테이너 잠금';

  @override
  String get renameTooltip => '이름 변경';

  @override
  String get cancelUpdatingPasswordTooltip => '비밀번호 업데이트 취소';

  @override
  String get unlockSettingsButton => '잠금 해제 설정';

  @override
  String get updateSavedCredentialsButton => '저장된 자격 증명 업데이트';

  @override
  String get verifyCredentialsTitle => '자격 증명 확인';

  @override
  String get verifyButton => '확인';

  @override
  String get displayNameTitle => '표시 이름';

  @override
  String get containerNameHint => '컨테이너 이름';

  @override
  String get deleteFileDialogTitle => '파일을 삭제할까요?';

  @override
  String get deleteFilePermanentWarning => '이 작업은 영구적이며 되돌릴 수 없습니다.';

  @override
  String get unsavedChangesTitle => '저장되지 않은 변경 사항';

  @override
  String get unsavedChangesMessage => '저장되지 않은 변경 사항이 있습니다. 닫기 전에 저장할까요?';

  @override
  String get discardButton => '취소';

  @override
  String get decryptingFileContent => '파일 내용을 복호화하는 중...';

  @override
  String get cannotOpenFile => '파일을 열 수 없습니다';

  @override
  String get changesSavedSuccessfully => '변경 사항이 성공적으로 저장되었습니다';

  @override
  String saveFailedWithError(String error) {
    return '저장 실패: $error';
  }

  @override
  String linesCount(int count) {
    return '줄 수: $count';
  }

  @override
  String charsCount(int count) {
    return '글자 수: $count';
  }

  @override
  String get textEditorDecryptFailedMessage => '볼트에서 파일을 복호화하지 못했습니다.';

  @override
  String get textEditorInvalidTextFileMessage => '이 파일은 유효한 텍스트 파일이 아닌 것 같습니다.';

  @override
  String get textEditorWriteBackFailedMessage => '볼트에 파일을 다시 쓰지 못했습니다.';

  @override
  String get markdownViewerPreviewTooltip => '미리보기';

  @override
  String get markdownEmptyPreviewMessage => '아직 미리 볼 내용이 없습니다.';

  @override
  String get backTooltip => '뒤로';

  @override
  String get forwardTooltip => '앞으로';

  @override
  String get reloadTooltip => '새로고침';

  @override
  String get optionsTooltip => '옵션';

  @override
  String get htmlViewerErrorTitle => '이 페이지를 표시할 수 없습니다';

  @override
  String get htmlViewerLoadFailedMessage => '파일 로드에 실패했습니다';

  @override
  String get enableJavaScriptDialogTitle => '자바스크립트를 활성화할까요?';

  @override
  String get enableJavaScriptDialogMessage =>
      '페이지가 자체 로컬 스크립트를 실행할 수 있습니다. 네트워크 접근은 여전히 불가능합니다.';

  @override
  String get disableJavaScriptMenu => '자바스크립트 비활성화';

  @override
  String get enableJavaScriptMenu => '자바스크립트 활성화';

  @override
  String get enterFullscreenMenu => '전체 화면으로 전환';

  @override
  String get thisFolderMenu => '이 폴더';

  @override
  String get allInclSubfoldersMenu => '전체(하위 폴더 포함)';

  @override
  String get disableShuffleMenu => '셔플 비활성화';

  @override
  String get shufflePlaylistMenu => '재생 목록 셔플';

  @override
  String get playlistOptionsTooltip => '재생 목록 옵션';

  @override
  String get screenOrientationMenu => '화면 방향';

  @override
  String get playlistTransitionMenu => '재생 목록 전환';

  @override
  String get renameFileMenu => '파일 이름 변경';

  @override
  String get deleteFileMenu => '파일 삭제';

  @override
  String get thumbnailCarouselTooltip => '썸네일 캐러셀';

  @override
  String get advancedSettingsTooltip => '고급 설정';

  @override
  String get previousTooltip => '이전';

  @override
  String get nextTooltip => '다음';

  @override
  String get diagnosticsCopiedToClipboard => '진단 정보가 클립보드에 복사되었습니다';

  @override
  String get diagnosticsErrorLabel => '오류';

  @override
  String get diagnosticsStateBuffering => '버퍼링 중';

  @override
  String get diagnosticsStatePlaying => '재생 중';

  @override
  String get diagnosticsStatePaused => '일시 중지됨';

  @override
  String get rotate90Label => '90° 회전';

  @override
  String get imageFitModeLabel => '이미지 맞춤 모드';

  @override
  String get slideshowDelayLabel => '슬라이드쇼 지연 시간';

  @override
  String get playbackSpeedLabel => '재생 속도';

  @override
  String get subtitlesLabel => '자막';

  @override
  String get playbackSettingsTitle => '재생 설정';

  @override
  String get imageFitContain => '전체 맞춤';

  @override
  String get imageFitWidth => '너비에 맞춤';

  @override
  String get imageFitHeight => '높이에 맞춤';

  @override
  String nSecondsDelay(int n) {
    return '$n초';
  }

  @override
  String playbackSpeedNormal(String speed) {
    return '$speed배(표준)';
  }

  @override
  String playbackSpeedValue(String speed) {
    return '$speed배';
  }

  @override
  String slideshowDelaySecondsValue(int seconds) {
    return '$seconds초';
  }

  @override
  String rotationDegreesValue(int degrees) {
    return '$degrees°';
  }

  @override
  String get sourceCodeTooltip => '소스 코드';

  @override
  String get donateTooltip => '기부';

  @override
  String get shareAppTooltip => '앱 공유';

  @override
  String get resetToDefaultsTooltip => '기본값으로 재설정';

  @override
  String get staticLabel => '정지';

  @override
  String get unmuteTooltip => '음소거 해제';

  @override
  String get muteTooltip => '음소거';

  @override
  String get clearThumbnailCacheDialogTitle => '썸네일 캐시를 지울까요?';

  @override
  String get clearThumbnailCacheDialogMessage =>
      '이 볼트의 캐시된 썸네일을 삭제합니다. 미디어를 둘러보면 다시 생성됩니다.';

  @override
  String get clearCacheButton => '캐시 지우기';

  @override
  String get appCacheClearedUnlockMessage =>
      '앱 캐시가 지워졌습니다. 내부 캐시를 지우려면 컨테이너의 잠금을 해제하세요.';

  @override
  String get allThumbnailCachesClearedMessage => '모든 썸네일 캐시가 성공적으로 지워졌습니다.';

  @override
  String get appCacheClearedContainerFailedMessage =>
      '앱 캐시는 지워졌지만 컨테이너 내부는 지우지 못했습니다.';

  @override
  String get failedToClearThumbnailCachesMessage => '썸네일 캐시를 지우지 못했습니다.';

  @override
  String get authenticateToModifySettingsPrompt => '설정을 변경하려면 인증하세요';

  @override
  String get usbVaultSettingsTitle => 'USB 볼트 설정';

  @override
  String get vaultSettingsTitle => '볼트 설정';

  @override
  String get generalSectionHeader => '일반';

  @override
  String get securityCredentialsSectionHeader => '보안 및 자격 증명';

  @override
  String get securityOptionsLockedTitle => '보안 옵션 잠김';

  @override
  String get authenticateOriginalCredentialsMessage =>
      '보안 설정을 변경하려면 원래 자격 증명으로 인증하세요.';

  @override
  String get unlockCredentialsLabel => '잠금 해제 자격 증명';

  @override
  String get unavailableSuffixLabel => '(사용 불가)';

  @override
  String get patternSetupRequiredBeforeSaving => '저장하기 전에 패턴을 설정하세요.';

  @override
  String get changePatternButton => '패턴 변경';

  @override
  String get setPatternButton => '패턴 설정';

  @override
  String get cacheDerivedKeyLabel => '파생 키 캐시';

  @override
  String get cryfsSkipScryptKdfSubtitle =>
      '다음부터 CryFS의 scrypt KDF 건너뛰기(키는 Android 키스토어에 보관)';

  @override
  String get reuseKeyMaterialKeystoreSubtitle => 'Android 키스토어의 키 자료를 재사용';

  @override
  String nDays(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count일',
    );
    return '$_temp0';
  }

  @override
  String get cacheDerivedKeyLifetimeTitle => '캐시된 키 보관 기간';

  @override
  String get cacheDerivedKeyLifetimeNever => '끌 때까지';

  @override
  String cacheDerivedKeyLifetimeExpiresOn(String date) {
    return '$date에 자동으로 삭제됨';
  }

  @override
  String get pinAlgorithmSkipAutoDetectSubtitle =>
      '잠금 해제 시 자동 감지를 건너뛰도록 알고리즘을 고정합니다.';

  @override
  String get changeContainerPasswordTitle => '컨테이너 비밀번호 변경';

  @override
  String get bitlockerCredentialsChangeNotSupportedMessage =>
      'BitLocker 자격 증명은 여기서 변경할 수 없습니다. Windows의 \"BitLocker 관리\"를 사용하세요.';

  @override
  String get systemIntegrationSectionHeader => '시스템 및 통합';

  @override
  String get autoLockDurationLabel => '자동 잠금 시간';

  @override
  String get neverAutoLockOptionSubtitle => '앱이 잠기거나 화면이 꺼져도 열려 있는 상태를 유지합니다';

  @override
  String get defaultAutoLockOptionSubtitle => '앱의 자동 잠금 및 화면 잠금 설정을 따릅니다';

  @override
  String get exposeContentToFilePickerSubtitle => '잠금 해제 시 시스템 파일 선택기에 콘텐츠 노출';

  @override
  String get thumbnailStorageSectionHeader => '썸네일 저장소';

  @override
  String get cacheModeLabel => '캐시 모드';

  @override
  String get useGlobalDefaultSubtitle => '전역 기본값 사용';

  @override
  String get thumbnailQualityLabel => '썸네일 품질';

  @override
  String get clearThumbnailCacheTitle => '썸네일 캐시 지우기';

  @override
  String get vaultInformationSectionHeader => '볼트 정보';

  @override
  String get vaultInformationTileTitle => '볼트 세부정보 보기';

  @override
  String get vaultInfoLocationLabel => '위치';

  @override
  String get vaultInfoRequiresUnlockTitle => '잠금 해제 필요';

  @override
  String get vaultInfoRequiresUnlockMessage => '기술 세부정보를 보려면 이 볼트의 잠금을 해제하세요.';

  @override
  String get vaultInfoLoadFailedTitle => '볼트 정보를 불러올 수 없습니다';

  @override
  String get vaultInfoLoadFailedMessage => '이 볼트의 세부정보를 읽는 중 문제가 발생했습니다.';

  @override
  String get vaultInfoVolumeSizeLabel => '볼륨 크기';

  @override
  String get vaultInfoFileSystemLabel => '파일 시스템';

  @override
  String get vaultInfoReadOnlyLabel => '읽기 전용';

  @override
  String get vaultInfoLuksVersionLabel => 'LUKS 버전';

  @override
  String get vaultInfoSectorSizeLabel => '섹터 크기';

  @override
  String get vaultInfoVaultFormatLabel => '볼트 형식';

  @override
  String get vaultInfoCipherComboLabel => '암호화 방식 조합';

  @override
  String get vaultInfoShorteningThresholdLabel => '파일명 축약 기준';

  @override
  String get vaultInfoFormatVersionLabel => '형식 버전';

  @override
  String get vaultInfoContentCipherLabel => '콘텐츠 암호화 방식';

  @override
  String get vaultInfoFilenameEncryptionLabel => '파일명';

  @override
  String get vaultInfoPlaintextNamesValue => '평문';

  @override
  String get vaultInfoEncryptedNamesValue => '암호화됨';

  @override
  String get vaultInfoBlockCipherLabel => '블록 암호화 방식';

  @override
  String get vaultInfoCreatedWithVersionLabel => '생성 시 버전';

  @override
  String get vaultInfoLastOpenedWithVersionLabel => '마지막 사용 버전';

  @override
  String get vaultInfoYesValue => '예';

  @override
  String get vaultInfoNoValue => '아니요';

  @override
  String get vaultInfoBitlockerNote =>
      'BitLocker 헤더 메타데이터를 분석하지 않으므로 암호와 버전 정보를 표시할 수 없습니다.';

  @override
  String get patternSetupRequiredAboveBeforeSaving => '저장하기 전에 위에서 패턴을 설정하세요.';

  @override
  String get passwordOrCacheDerivedKeyRequiredMessage =>
      '이 잠금 해제 방법에는 비밀번호, 또는 키파일과 \"파생 키 캐시\"가 필요합니다.';

  @override
  String get saveConfigurationButton => '구성 저장';

  @override
  String get incorrectPatternError => '잘못된 패턴';

  @override
  String get verifyPatternTitle => '패턴 확인';

  @override
  String get verificationFailedError => '확인 실패';

  @override
  String get incorrectCredentialsError => '잘못된 자격 증명';

  @override
  String get containerPasswordOptionalLabel => '컨테이너 비밀번호(키파일만 사용 시 선택 사항)';

  @override
  String get pimOptionalLabel => 'PIM(선택 사항)';

  @override
  String get usbDriveLockedLabel => 'USB 드라이브 · 잠김';

  @override
  String get lockedContainerLabel => '잠긴 컨테이너';

  @override
  String get operationInProgressWaitMessage => '작업이 진행 중입니다. 잠그기 전에 기다려 주세요.';

  @override
  String lockFailedMessage(String errorType) {
    return '잠금 실패: $errorType';
  }

  @override
  String get newPasswordOrKeyfilesRequired => '새 비밀번호 또는 키파일이 필요합니다.';

  @override
  String get newPasswordsDoNotMatch => '새 비밀번호가 일치하지 않습니다.';

  @override
  String get passwordChangedSuccessfullyMessage => '비밀번호가 성공적으로 변경되었습니다.';

  @override
  String get failedToChangePasswordMessage =>
      '비밀번호 변경에 실패했습니다. 이전 자격 증명을 확인하세요.';

  @override
  String get currentCredentialsSectionHeader => '현재 자격 증명';

  @override
  String get oldPasswordLabel => '이전 비밀번호';

  @override
  String get oldPimOptionalLabel => '이전 PIM(선택 사항)';

  @override
  String get newCredentialsSectionHeader => '새 자격 증명';

  @override
  String get newPimOptionalLabel => '새 PIM(선택 사항)';

  @override
  String get noContainersYetTitle => '아직 컨테이너가 없습니다';

  @override
  String get dashboardEmptyStateMessage =>
      'VeraCrypt 컨테이너를 마운트하거나, USB 드라이브를 연결하거나, 새 볼트를 만드세요.';

  @override
  String get sortFieldName => '이름';

  @override
  String get sortFieldSize => '크기';

  @override
  String get sortFieldType => '유형';

  @override
  String get sortFieldDate => '날짜';

  @override
  String get layoutModeDetailedList => '자세한 목록';

  @override
  String get layoutModeCompactList => '간단한 목록';

  @override
  String get layoutModeGalleryGrid => '갤러리 그리드';

  @override
  String get galleryModeAction => '갤러리';

  @override
  String get galleryModeTooltip => '갤러리 모드';

  @override
  String get optionsAction => '옵션';

  @override
  String get optionsActionTooltip => '옵션';

  @override
  String get dateToday => '오늘';

  @override
  String get dateYesterday => '어제';

  @override
  String get dateEarlier => '이전';

  @override
  String get readOnlyCantDeleteTooltip => '읽기 전용 — 삭제할 수 없음';

  @override
  String get readOnlyCantMoveTooltip => '읽기 전용 — 이동할 수 없음';

  @override
  String get readOnlyCantRenameTooltip => '읽기 전용 — 이름을 변경할 수 없음';

  @override
  String sizeCalculatingWithBytesLabel(String bytes) {
    return '$bytes(계산 중…)';
  }

  @override
  String get sizeCalculatingLabel => '계산 중…';

  @override
  String get editSecureItemsToRenameMessage => '이름을 변경하려면 보안 항목을 편집하세요';

  @override
  String get vaultItemsCannotBeOpenedExternallyMessage =>
      '볼트 항목은 외부 앱에서 열 수 없습니다';

  @override
  String get itemsCannotBeSharedMessage => '이 항목은 다른 앱과 공유할 수 없습니다';

  @override
  String get mountedReadOnlyTooltip => '읽기 전용으로 마운트됨';

  @override
  String get readOnlyBadgeAbbreviation => 'RO';

  @override
  String freeSpaceLabel(String bytes) {
    return '여유 공간 $bytes';
  }

  @override
  String get filteredLabel => '필터링됨';

  @override
  String statsFolderCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '폴더 $count개',
    );
    return '$_temp0';
  }

  @override
  String statsFileCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '파일 $count개',
    );
    return '$_temp0';
  }

  @override
  String get filterAllFilesOption => '모든 파일';

  @override
  String get filterImagesOption => '이미지';

  @override
  String get filterVideosOption => '동영상';

  @override
  String get filterAudioOption => '오디오';

  @override
  String get filterDocumentsOption => '문서';

  @override
  String get folderExposedAsStorageExplanation =>
      '이 폴더는 저장소 위치로 공개되어 있어 다른 앱에서 파일을 탐색할 수 있습니다.';

  @override
  String conflictItemsAlreadyExistTitle(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '이미 존재하는 항목 $count개',
    );
    return '$_temp0';
  }

  @override
  String get conflictResolutionSubtitle => '항목마다 동작을 선택하거나 하나를 모두에 적용하세요.';

  @override
  String get skipAllChipLabel => '모두 건너뛰기';

  @override
  String get overwriteAllChipLabel => '모두 덮어쓰기';

  @override
  String get overwriteItemDropdownLabel => '덮어쓰기';

  @override
  String get overwriteFolderDropdownLabel => '폴더 덮어쓰기';

  @override
  String get fileOpsTransfersInProgressTitle => '진행 중인 전송';

  @override
  String get fileOpsRecentTransfersTitle => '최근 전송';

  @override
  String get fileOpsNoRecentTransfersMessage => '최근 전송 없음';

  @override
  String get fileOpsNoRecentTransfersSubtitle =>
      '복사, 이동, 삭제 작업이 실행되는 동안 여기에 표시됩니다.';

  @override
  String fileOpsShowDetailsLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '항목 $count개',
    );
    return '$_temp0';
  }

  @override
  String get fileOpsDismissTooltip => '닫기';

  @override
  String fileOpsItemsFailedLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개 항목 실패:',
    );
    return '$_temp0';
  }

  @override
  String fileOpsMoreItemsLabel(num count) {
    return '+$count개 더 보기';
  }

  @override
  String get transferActivityTooltip => '전송';

  @override
  String fileOpsSpeedLabel(String speed) {
    return '$speed/초';
  }

  @override
  String fileOpsEtaLabel(String time) {
    return '약 $time 남음';
  }

  @override
  String archiveErrorReadingFile(String error) {
    return '파일 읽기 오류: $error';
  }

  @override
  String get archivePreviewNotAvailableMessage => '이 파일 형식은 미리보기를 사용할 수 없습니다.';

  @override
  String get avifFailedToRenderMessage => 'AVIF 렌더링에 실패했습니다';

  @override
  String get encryptedImageLoadFailedMessage => '암호화된 이미지를 불러오지 못했습니다';

  @override
  String encryptedImageLoadFailedWithReasonMessage(String error) {
    return '암호화된 이미지를 불러오지 못했습니다: $error';
  }

  @override
  String get imagePreviewTooLargeMessage => '이 이미지는 너무 커서 미리 볼 수 없습니다';

  @override
  String get imagePreviewOutOfMemoryMessage =>
      '이 이미지를 미리 볼 메모리가 부족합니다. 다른 앱을 닫고 다시 시도하세요.';

  @override
  String get invalidOrCorruptedImageMessage => '잘못되었거나 손상된 이미지 형식입니다.';

  @override
  String mediaViewerPlaylistPositionLabel(num current, num total) {
    return '$total개 중 $current번째';
  }

  @override
  String mediaViewerPlaylistPositionScanningLabel(num current, num total) {
    return '$total개 중 $current번째  ·  검색 중…';
  }

  @override
  String get mediaViewerScanningLabel => '검색 중…';

  @override
  String get mediaFileDeletedMessage => '파일이 성공적으로 삭제되었습니다';

  @override
  String get mediaFileDeleteFailedMessage => '파일 삭제에 실패했습니다';

  @override
  String get mediaFileRenamedMessage => '파일 이름이 성공적으로 변경되었습니다';

  @override
  String get aboutScreenTitle => '정보';

  @override
  String get couldNotOpenLinkMessage => '링크를 열 수 없습니다';

  @override
  String get fileManagerSettingsTitle => '파일 관리자 설정';

  @override
  String get showMediaThumbnailsLabel => '미디어 썸네일 표시';

  @override
  String get showMediaThumbnailsDesc => '목록 보기에서 이미지와 동영상 썸네일 표시';

  @override
  String get showFileNamesLabel => '파일 이름 표시';

  @override
  String get showFileNamesDesc => '그리드 레이아웃에서 항목 아래에 텍스트 라벨을 표시합니다';

  @override
  String get showBreadcrumbBarLabel => '경로 표시줄 표시';

  @override
  String get showBreadcrumbBarDesc => '탐색기 상단의 경로 탐색 표시줄';

  @override
  String get showStatsBarLabel => '통계 표시줄 표시';

  @override
  String get showStatsBarDesc => '파일 수 및 여유 공간 정보 배너';

  @override
  String get autoStartPlaylistModeLabel => '재생 목록 모드 자동 시작';

  @override
  String get autoStartPlaylistModeDesc => '미디어 항목을 열 때 재생목록 모드로 시작';

  @override
  String get showPlaylistCarouselLabel => '재생 목록 캐러셀 표시';

  @override
  String get pauseLabel => '일시 정지';

  @override
  String get playLabel => '재생';

  @override
  String get emptyFolderTitle => '빈 폴더';

  @override
  String get emptyFolderMessage => '추가 작업을 사용해 파일을 만들거나 기기에서 가져오세요.';

  @override
  String get noResultsTitle => '결과 없음';

  @override
  String noResultsForQueryMessage(String query) {
    return '이 폴더에 \"$query\"와(과) 일치하는 항목이 없습니다.';
  }

  @override
  String get playlistScrollModeMenu => '재생 목록 스크롤 모드';

  @override
  String get playlistScrollHorizontalLabel => '가로';

  @override
  String get playlistScrollVerticalPageLabel => '세로 페이지 넘김';

  @override
  String get playlistScrollVerticalContinuousLabel => '세로 연속 스크롤';

  @override
  String get redoTooltip => '다시 실행';

  @override
  String get autosavingLabel => '자동 저장 중…';

  @override
  String get savingLabel => '저장 중…';

  @override
  String cameraDisconnectedError(String message) {
    return '카메라 연결 끊김: $message';
  }

  @override
  String get unknownErrorFallback => '알 수 없는 오류';

  @override
  String get panoramaModeWide => '와이드';

  @override
  String get panoramaStitching => '이미지 합치는 중…';

  @override
  String panoramaShotCount(int count) {
    return '촬영: $count';
  }

  @override
  String get panoramaWaitingForMotionSensor => '모션 센서를 기다리는 중…';

  @override
  String get panoramaStartSphereHint => '셔터를 누른 다음 각 점을 향해 주세요';

  @override
  String get panoramaStartWideHint => '셔터를 누른 다음 부드럽게 움직여 주세요';

  @override
  String get panoramaHoldStillHint => '움직이지 마세요…';

  @override
  String get panoramaKeepVerticallyAlignedHint => '세로 방향을 맞춰 주세요';

  @override
  String get panoramaKeepLevelHint => '휴대전화를 수평으로 유지하세요';

  @override
  String get panoramaAimAtDotOrHoldStillHint => '점을 향해 주세요 (촬영할 때는 움직이지 마세요)';

  @override
  String get panoramaSlowDownHint => '천천히 움직이세요';

  @override
  String get panoramaAimAtDotHint => '점을 향해 주세요';

  @override
  String panoramaFollowLineHint(String done) {
    return '선을 따라 움직이고 끝나면 $done을 누르세요';
  }

  @override
  String get panoramaNoMotionSensorError => '이 기기에는 파노라마 촬영용 모션 센서가 없습니다';

  @override
  String get panoramaRearCameraRequiredError => '파노라마에는 후면 카메라가 필요합니다';

  @override
  String get panoramaNotEnoughPhotosError => '사진이 부족합니다. 조금 더 움직여 주세요.';

  @override
  String get panoramaStitchFailedError => '파노라마를 합칠 수 없습니다';

  @override
  String get cameraPermissionsRequiredMessage => '카메라 및 마이크 권한이 필요합니다.';

  @override
  String cameraErrorMessage(String error) {
    return '카메라 오류: $error';
  }

  @override
  String get cameraPhotoCaptureFailedMessage => '사진 촬영에 실패했습니다';

  @override
  String get cameraRecordingFailedMessage => '녹화에 실패했습니다';

  @override
  String cameraRecordingFailedWithReasonMessage(String error) {
    return '녹화에 실패했습니다: $error';
  }

  @override
  String get cameraRecordingTooShortMessage => '녹화 시간이 너무 짧아 저장할 수 없습니다';

  @override
  String get cameraCouldNotSaveRecordingMessage => '녹화 내용을 저장할 수 없습니다';

  @override
  String get cameraCouldNotSaveCaptureMessage =>
      '촬영한 파일을 저장할 수 없습니다. 다시 시도할 수 있도록 파일은 그대로 남아 있습니다.';

  @override
  String get cameraNotEnoughVaultSpaceMessage =>
      '볼트 공간이 부족합니다. 공간을 확보한 후 다시 시도하세요.';

  @override
  String cameraCouldNotSaveRecordingWithReasonMessage(String error) {
    return '녹화 내용을 저장할 수 없습니다: $error';
  }

  @override
  String get aboutApplicationSectionHeader => '애플리케이션';

  @override
  String get aboutTagline => '무료 · 오픈 소스 · 오프라인 암호화 볼트';

  @override
  String get aboutVersionTitle => '버전';

  @override
  String aboutVersionSubtitle(String version) {
    return 'v$version';
  }

  @override
  String get aboutWhatsNewTitle => '새로운 기능';

  @override
  String get aboutWhatsNewSubtitle => '최근 변경 사항 및 릴리스 노트 보기';

  @override
  String get aboutPrivacySecurityTitle => '개인정보 보호 및 보안';

  @override
  String get aboutPrivacySecuritySubtitleDesktop => '원격 분석 없음, 복호화는 메모리에서 이루어짐';

  @override
  String get aboutPrivacySheetSubtitleDesktop =>
      '원격 분석 없음, 메모리 내 복호화 및 시스템이 보관할 수 있는 정보';

  @override
  String get aboutPrivacySecuritySubtitle => '네트워크 접근 없음, 복호화는 메모리에서 이루어짐';

  @override
  String get aboutSupportedFormatsSectionHeader => '지원되는 형식';

  @override
  String get aboutVeraCryptLuksTitle => 'VeraCrypt 및 LUKS1/2';

  @override
  String get aboutVeraCryptLuksSubtitle =>
      '표준 및 숨김 볼륨, 사용자 지정 PIM, 키파일, xts-plain64, Argon2id/i';

  @override
  String get aboutBitLockerTitle => 'BitLocker 및 BitLocker To Go';

  @override
  String get aboutBitLockerSubtitle => '사용자 암호 및 48자리 숫자 복구 키 지원';

  @override
  String get aboutDirectoryVaultsTitle => '폴더 볼트';

  @override
  String get aboutDirectoryVaultsSubtitle =>
      'Cryptomator(v7/v8 SIV_GCM 및 SIV_CTRMAC), gocryptfs(v2 AES-GCM, XChaCha20 및 AES-SIV), CryFS(v0.10+, 암호 21종)';

  @override
  String get aboutVhdTitle => '가상 하드 디스크(VHD / VHDX)';

  @override
  String get aboutVhdSubtitle => '고정 및 동적 확장 디스크 이미지를 위한 BAT 변환';

  @override
  String get aboutNativeCoreEngineSectionHeader => '네이티브 코어 엔진';

  @override
  String get aboutCompiledLibrariesTitle => '컴파일된 C++ 라이브러리';

  @override
  String get aboutCompiledLibrariesBody =>
      '• BoringSSL(ARMv8 하드웨어 암호화 및 SHA-2)\n• libavif 및 libgav1(네이티브 AVIF 이미지 디코더)\n• libarchive v3.8.9(ZIP, 7-Zip, RAR 및 TAR 압축 엔진)\n• ChaN FatFs v4.0.4(FAT12/16/32 및 exFAT)\n• Tuxera NTFS-3G 및 내장 mkntfs\n• e2fsprogs v1.47.4 libext2fs(ext2/ext3/ext4)\n• Dislocker Virtual I/O(BitLocker FVE / To Go)\n• VeraCrypt 1.26.29(Twofish, Serpent, Camellia, Kuznyechik, Whirlpool, Streebog, BLAKE2s, Argon2id/i)\n• ZXing-C++ v3.1.1 (QR 코드 스캔)\n• cJSON v1.7.18(LUKS2 및 Cryptomator 메타데이터)';

  @override
  String get aboutCommunitySectionHeader => '커뮤니티 및 오픈 소스';

  @override
  String get aboutReportIssueTitle => '문제 신고';

  @override
  String get aboutReportIssueSubtitle => '버그를 발견하셨나요? GitHub에 이슈를 제출하세요';

  @override
  String get reportIssueSheetTitle => '문제 신고';

  @override
  String get reportIssueSheetSubtitle =>
      '가장 가까운 항목을 선택하면 미리 채워진 GitHub 양식이 열립니다';

  @override
  String get reportIssueBugTitle => '버그 신고';

  @override
  String get reportIssueContainerTitle => '컨테이너/볼트 문제';

  @override
  String get reportIssueContainerSubtitle => '잠금 해제, 마운트 또는 형식별 문제';

  @override
  String get reportIssueFeatureTitle => '기능 요청';

  @override
  String get reportIssueOtherTitle => '기타';

  @override
  String get reportIssueOtherSubtitle => 'GitHub에서 모든 템플릿 찾아보기';

  @override
  String get aboutContributorsTitle => '기여자';

  @override
  String get aboutContributorsSubtitle => 'VaultExplorer 개발에 도움을 준 사람들';

  @override
  String get aboutLicensesTitle => '오픈 소스 라이선스';

  @override
  String get aboutLicensesSubtitle => '이 앱에서 사용된 타사 라이브러리';

  @override
  String get aboutFooterMadeWithLove => '프라이버시를 위해 ❤로 만들었습니다.';

  @override
  String aboutShareText(String url) {
    return 'VaultExplorer — Android 및 데스크톱용 무료 오픈 소스 오프라인 볼트입니다.\n\n암호화된 컨테이너(VeraCrypt, LUKS, BitLocker, Cryptomator, gocryptfs, CryFS) 안에 비밀번호, 메모, 파일을 저장하세요.\n\n$url';
  }

  @override
  String get aboutShareLinkCopiedMessage => '공유 가능한 링크가 클립보드에 복사되었습니다';

  @override
  String get aboutPrivacySheetTitle => '개인정보 보호 및 데이터 보안';

  @override
  String get aboutPrivacySheetSubtitle => '100% 오프라인, 로컬 메모리 기반 보안 설계';

  @override
  String get privacyPointNoNetworkTitle => '네트워크 접근 불필요';

  @override
  String get privacyPointNoNetworkBody =>
      'VaultExplorer는 android.permission.INTERNET 권한을 요청하지 않으므로 어떤 네트워크도 사용할 수 없습니다.';

  @override
  String get privacyPointNoNetworkBodyDesktop =>
      'VaultExplorer에는 분석이나 텔레메트리가 없습니다. 미디어 재생은 무작위 토큰으로 보호되는 이 컴퓨터 내부의 로컬 전용 연결을 통해 내장 플레이어로 전달됩니다.';

  @override
  String get privacyPointNoDiskLeaksBodyDesktop =>
      '복호화와 재암호화는 메모리에서 이루어집니다. 내보내기, 다른 앱에서 파일 열기, 압축 파일 내부의 파일 미리 보기 같은 일부 작업은 이 컴퓨터에 읽을 수 있는 데이터를 남깁니다. 압축 파일 미리 보기는 본인 계정만 열 수 있는 비공개 폴더를 사용하며, 볼트를 잠그거나 앱을 닫으면 비워집니다. CryFS 볼트의 큰 편집 내용은 메모리나 암호화된 임시 파일에 보관됩니다.';

  @override
  String get privacyPointSavedVaultsTitleDesktop => '저장된 볼트 목록';

  @override
  String get privacyPointSavedVaultsBodyDesktop =>
      '기억하도록 선택한 볼트의 이름, 경로, 잠금 해제 방법은 문서 폴더나 동기화되는 폴더가 아니라 계정의 로컬 애플리케이션 데이터 폴더 내 암호화된 파일에 보관됩니다. 메모리에만 유지하려면 설정에서 \'볼트 목록 저장 안 함\'을 켜세요. 이전 버전에서는 이 목록을 문서 폴더에 암호화하지 않고 저장했으므로, 해당 폴더가 클라우드에 동기화된다면 그곳의 오래된 containers_v2.json 파일을 삭제하세요.';

  @override
  String get privacyPointOsLimitsTitleDesktop => '시스템이 여전히 보관할 수 있는 정보';

  @override
  String get privacyPointOsLimitsBodyDesktop =>
      '내보내거나, 다른 앱에서 열거나, 마운트하거나, 바깥으로 복사한 모든 항목은 VaultExplorer의 보호 범위를 벗어납니다. 받는 앱이 사본을 보관할 수 있으며, 운영체제가 최근 파일 목록, 충돌 또는 메모리 덤프, 설치 흔적을 남길 수 있습니다. 이러한 작업은 꼭 필요한 경우에만 사용하세요.';

  @override
  String get privacyPointNoDiskLeaksTitle => '메모리에서 복호화';

  @override
  String get privacyPointNoDiskLeaksBody =>
      '복호화와 재암호화는 메모리에서 처리됩니다. 동영상 녹화나 내보내기처럼 임시 파일이 필요한 일부 작업은 앱 전용 저장소에 파일을 두고, 끝나면 0으로 덮어씁니다.';

  @override
  String get privacyPointNoAnalyticsTitle => '분석 또는 원격 측정 없음';

  @override
  String get privacyPointNoAnalyticsBody =>
      '충돌 보고, 사용 추적, 서드파티 SDK가 사용자나 기기에 대한 데이터를 수집하지 않습니다.';

  @override
  String get privacyPointKeystoreTitleDesktop => '비밀 정보는 시스템 자격 증명 저장소에 보관됩니다';

  @override
  String get privacyPointKeystoreBodyDesktop =>
      '기억한 비밀번호와 키는 VaultExplorer 자체 파일이 아니라 운영체제의 자격 증명 보호 기능(Windows DPAPI 또는 Linux 키링)으로 저장됩니다.';

  @override
  String get privacyPointKeystoreTitle => '비밀 정보는 Android 키스토어에 보관됨';

  @override
  String get privacyPointKeystoreBody =>
      '저장된 비밀번호, 패턴, 캐시된 파생 키는 Android Keystore의 키로 AES-GCM 암호화됩니다(지원되는 경우 하드웨어 기반).';

  @override
  String get privacyPointPosixTitle => 'POSIX 가속 및 저장소 접근';

  @override
  String get privacyPointPosixBody =>
      '폴더 볼트의 파일은 가능하면 직접 읽고 써서 Android의 느린 SAF 계층을 거치지 않습니다.';

  @override
  String get privacyPointScreenClipboardTitle => '화면 및 클립보드 보호';

  @override
  String get privacyPointScreenClipboardBody =>
      '작업 전환기 미리보기 차단과 선택적 스크린샷 차단(FLAG_SECURE)과 함께, 창이 포커스될 때 손상된 클립보드를 자동으로 정리합니다. 항목 볼트에서 복사된 비밀번호는 Android 13 이상에서 민감한 정보로 표시되며, 사용하지 않으면 30초 후 자동으로 지워집니다.';

  @override
  String get privacyPointMaskModeTitle => '마스크 모드';

  @override
  String get privacyPointMaskModeBody =>
      '선택적으로 앱을 다른 아이콘과 이름의 실제 동작하는 로컬 파일 관리자로 위장합니다. 제목을 2초간 길게 누르면 볼트에 접근할 수 있습니다.';

  @override
  String get privacyPointExternalLinksTitle => '외부 링크는 브라우저에서 열립니다';

  @override
  String get privacyPointExternalLinksBody => '링크는 기본 브라우저에서 열립니다.';

  @override
  String get truncatedListingWarning =>
      '처음 50,000개 항목을 표시 중입니다 — 이 폴더에는 더 많은 파일이 있습니다.';

  @override
  String get masonryStyleLabel => '매스너리 배치';

  @override
  String get masonryStyleRows => '양쪽 맞춤 행';

  @override
  String get masonryStyleColumns => '열';

  @override
  String get gridCornerStyleLabel => '썸네일 모서리';

  @override
  String get gridCornerRoundedLabel => '둥글게';

  @override
  String get gridCornerSquareLabel => '직각';

  @override
  String get gridSpacingLabel => '썸네일 간격';

  @override
  String get gridSpacingNone => '없음';

  @override
  String gridSpacingValue(int value) {
    return '$value dp';
  }

  @override
  String get thumbnailAutoSizeLabel => '그리드 셀 크기에 맞춤';

  @override
  String thumbnailQualityAutoSummary(int quality) {
    return '자동 크기 · 품질 $quality%';
  }

  @override
  String thumbnailQualitySummary(int size, int quality) {
    return '${size}px · 품질 $quality%';
  }

  @override
  String get toolbarLayoutSectionHeader => '도구 모음 레이아웃';

  @override
  String get listViewOptionsSectionHeader => '목록 보기 옵션';

  @override
  String get detailedListViewColumnsSectionHeader => '자세한 목록 보기 열';

  @override
  String get galleryGridViewSectionHeader => '갤러리 그리드 보기';

  @override
  String get browserLayoutSectionHeader => '탐색기 레이아웃';

  @override
  String get mediaViewerSectionHeader => '미디어 뷰어';

  @override
  String get viewModeAction => '보기 모드';

  @override
  String get sortAction => '정렬';

  @override
  String get playMediaAction => '미디어 재생';

  @override
  String get libraryTabAlbums => '앨범';

  @override
  String get libraryTabArtists => '아티스트';

  @override
  String get libraryTabGenres => '장르';

  @override
  String get libraryTabTracks => '트랙';

  @override
  String get libraryTabFolders => '폴더';

  @override
  String get nowPlayingQueue => '재생 대기열';

  @override
  String get nowPlayingShuffle => '셔플';

  @override
  String get nowPlayingRepeatOff => '반복 안 함';

  @override
  String get nowPlayingRepeatAll => '전체 반복';

  @override
  String get nowPlayingRepeatOne => '이 트랙 반복';

  @override
  String get nowPlayingOpenViewer => '미디어 플레이어에서 열기';

  @override
  String get nowPlayingCollapse => '플레이어 최소화';

  @override
  String libraryFolderCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '폴더 $count개',
      one: '폴더 1개',
    );
    return '$_temp0';
  }

  @override
  String get librarySearchHint => '음악 검색';

  @override
  String libraryScanListing(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '현재 오디오 파일 $count개',
      one: '현재 오디오 파일 1개',
    );
    return '폴더 검색 중... $_temp0';
  }

  @override
  String libraryScanReading(int read, int total) {
    return '태그 읽는 중... $read / $total';
  }

  @override
  String get libraryScanStop => '중지';

  @override
  String get libraryEmptyTitle => '음악을 찾을 수 없음';

  @override
  String get libraryEmptyMessage => '이 볼트에 오디오 파일이 없거나 해당 폴더를 읽을 수 없습니다.';

  @override
  String get libraryNoResults => '검색 결과가 없습니다';

  @override
  String get libraryUnknownArtist => '알 수 없는 아티스트';

  @override
  String get libraryUnknownAlbum => '알 수 없는 앨범';

  @override
  String get libraryUnknownGenre => '알 수 없는 장르';

  @override
  String get libraryVariousArtists => '다양한 아티스트';

  @override
  String libraryTrackCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '트랙 $count개',
      one: '트랙 1개',
    );
    return '$_temp0';
  }

  @override
  String libraryAlbumCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '앨범 $count개',
      one: '앨범 1개',
    );
    return '$_temp0';
  }

  @override
  String get libraryPlayAll => '재생';

  @override
  String get libraryShuffleAll => '셔플';

  @override
  String get libraryMenuRescan => '변경 사항 확인';

  @override
  String get libraryMenuRebuild => '모든 태그 다시 읽기';

  @override
  String get libraryMenuDeleteSaved => '저장된 색인 삭제';

  @override
  String get libraryMenuDeleteSavedDone => '저장된 색인이 삭제되었습니다';

  @override
  String get libraryIncompleteNote => '일부 폴더를 읽을 수 없어 삭제된 파일이 계속 표시될 수 있습니다.';

  @override
  String libraryReadFailuresNote(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '파일 $count개를 읽지 못했습니다',
      one: '파일 1개를 읽지 못했습니다',
    );
    return '$_temp0';
  }

  @override
  String get librarySortTooltip => '정렬';

  @override
  String get librarySortTitle => '제목';

  @override
  String get librarySortArtist => '아티스트';

  @override
  String get librarySortYear => '연도';

  @override
  String get librarySortRecentlyAdded => '최근 추가된 항목';

  @override
  String get librarySortName => '이름';

  @override
  String get librarySortTrackCount => '트랙 수';

  @override
  String get librarySortLength => '길이';

  @override
  String get librarySortReverse => '역순 정렬';

  @override
  String get musicModeAction => '음악 모드';

  @override
  String get musicModeMenuFolders => '음악 폴더';

  @override
  String get musicModeMenuTurnOff => '음악 모드 끄기';

  @override
  String get libraryStorageInVault => '색인이 이 보관소 내에 저장됨';

  @override
  String get libraryStorageThisDevice => '색인이 이 기기에 암호화되어 저장됨';

  @override
  String get musicScopeMessage => '음악 모드에 포함할 대상을 선택하세요.';

  @override
  String get musicScopeAll => '이 위치의 모든 항목';

  @override
  String get musicScopeAllHint => '모든 폴더를 탐색합니다. 위치 규모가 크면 시간이 더 걸립니다.';

  @override
  String get musicScopeChoose => '일부 폴더만 선택';

  @override
  String get musicScopeAddFolder => '폴더 추가';

  @override
  String get musicScopeNoFolders => '아직 선택된 폴더가 없습니다';

  @override
  String get musicScopeStart => '시작';

  @override
  String get musicScopePickerAdd => '이 폴더 추가';

  @override
  String get musicScopePickerEmpty => '하위 폴더 없음';

  @override
  String get musicScopePickerRoot => '최상위 레벨';

  @override
  String get musicScopeRemoveFolder => '폴더 제거';

  @override
  String libraryArtistCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '아티스트 $count명',
      one: '아티스트 1명',
    );
    return '$_temp0';
  }

  @override
  String libraryGenreCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '장르 $count개',
      one: '장르 1개',
    );
    return '$_temp0';
  }

  @override
  String musicPlayPartialNote(num count, String source) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '트랙 $count개',
      one: '트랙 1개',
    );
    return '$source의 $_temp0를 재생합니다. 나머지는 다른 위치에 있습니다.';
  }

  @override
  String get musicCoverChoose => '커버 이미지 선택';

  @override
  String get musicCoverRemove => '사용자 지정 커버 제거';

  @override
  String get musicCoverFailed => '해당 이미지를 커버로 사용할 수 없습니다';

  @override
  String get musicMiniPrevious => '이전';

  @override
  String get musicMiniNext => '다음';

  @override
  String get musicMiniPlay => '재생';

  @override
  String get musicMiniPause => '일시 중지';

  @override
  String get musicMiniStop => '재생 중지';

  @override
  String containerSpaceSummary(String free, String total) {
    return '$free 여유 / $total';
  }

  @override
  String volMountedSummary(int volId) {
    return '볼륨 $volId · 마운트됨';
  }

  @override
  String driveUsableCapacity(int mb) {
    return '드라이브 사용 가능 용량: ${mb}MB. 이를 초과할 수 없습니다.';
  }

  @override
  String get unlockMethodManualPassword => '수동 비밀번호';

  @override
  String get unlockMethodRememberPassword => '비밀번호 기억';

  @override
  String get unlockMethodBiometrics => '생체 인식 잠금 해제';

  @override
  String get unlockMethodPattern => '패턴 잠금 해제';

  @override
  String get unlockMethodPin => 'PIN 잠금 해제';

  @override
  String get unlockMethodSubtitlePassword => '매번 비밀번호 입력';

  @override
  String get unlockMethodSubtitleRememberPassword => 'Android 키스토어에 안전하게 저장됨';

  @override
  String get unlockMethodSubtitleBiometrics => '지문 또는 얼굴로 잠금 해제';

  @override
  String get unlockMethodSubtitlePattern => '패턴을 그려 잠금 해제';

  @override
  String get unlockMethodSubtitlePin => 'PIN을 입력해 잠금 해제';

  @override
  String get videoDecoderUnavailableError => '동영상 디코더를 사용할 수 없음 — 하드웨어 코덱 충돌';

  @override
  String get mediaStreamInitFailedError => '미디어 스트림 초기화에 실패했습니다';

  @override
  String get invalidAvifImage => '잘못된 AVIF 이미지';

  @override
  String get verbImport => '가져오기';

  @override
  String get verbImported => '가져옴';

  @override
  String get verbExported => '내보내기 완료';

  @override
  String get verbMoved => '이동됨';

  @override
  String get verbCopied => '복사됨';

  @override
  String get verbDeleted => '삭제됨';

  @override
  String get verbImporting => '가져오는 중';

  @override
  String get verbExporting => '내보내는 중';

  @override
  String get verbMoving => '이동 중';

  @override
  String get verbCopying => '복사 중';

  @override
  String get verbDeleting => '삭제 중';

  @override
  String fileOpItemsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '항목 $count개',
    );
    return '$_temp0';
  }

  @override
  String fileOpSummaryCount(num count, String verb) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '항목 $count개 $verb',
    );
    return '$_temp0';
  }

  @override
  String fileOpSummarySkipped(num count) {
    return '$count개 건너뜀';
  }

  @override
  String fileOpSummaryFailed(num count) {
    return '$count개 실패';
  }

  @override
  String get statusCancelled => '취소됨';

  @override
  String get statusFailed => '실패';

  @override
  String get statusCompleted => '완료됨';

  @override
  String get fileOpCheckingSpace => '사용 가능한 공간 확인 중…';

  @override
  String get fileOpResolvingConflicts => '충돌 해결 중…';

  @override
  String fileOpNotEnoughSpace(String required, String free) {
    return '공간 부족 — $required 필요, $free만 사용 가능';
  }

  @override
  String get fileOpMoveFailed => '이동 실패';

  @override
  String get fileOpCopyFailed => '복사 실패';

  @override
  String get fileOpDeleteFailed => '삭제 실패';

  @override
  String get fileOpDiskFull => '디스크 가득 참';

  @override
  String get fileOpImporting => '가져오는 중…';

  @override
  String get fileOpExporting => '내보내는 중…';

  @override
  String fileOpImportingName(String name) {
    return '$name 가져오는 중…';
  }

  @override
  String fileOpExportingName(String name) {
    return '$name 내보내는 중…';
  }

  @override
  String fileOpMovingName(String name) {
    return '$name 이동 중…';
  }

  @override
  String fileOpCopyingName(String name) {
    return '$name 복사 중…';
  }

  @override
  String get fileOpDeleting => '삭제하는 중…';

  @override
  String fileOpDeletingName(String name) {
    return '$name 삭제하는 중…';
  }

  @override
  String fileOpDeletedSoFar(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '항목 $count개 제거됨',
    );
    return '$_temp0';
  }

  @override
  String get searchInSubfoldersHint => '모든 하위 폴더 검색…';

  @override
  String get deepSearchEnabledTooltip => '하위 폴더 검색 중 — 현재 폴더만 검색하려면 탭하세요';

  @override
  String get deepSearchDisabledTooltip => '현재 폴더 검색 중 — 하위 폴더도 검색하려면 탭하세요';

  @override
  String get filterAction => '필터';

  @override
  String get bookmarkAction => '북마크';

  @override
  String get unbookmarkAction => '북마크 해제';

  @override
  String get bookmarkSelectedAction => '선택 항목 북마크';

  @override
  String get unbookmarkSelectedAction => '선택 항목 북마크 해제';

  @override
  String bookmarkedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '항목 $count개 북마크됨',
    );
    return '$_temp0';
  }

  @override
  String unbookmarkedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '항목 $count개 북마크 해제됨',
    );
    return '$_temp0';
  }

  @override
  String get showBookmarkBarLabel => '북마크 표시줄 표시';

  @override
  String get showBookmarkBarDesc => '북마크 표시줄 또는 사이드바에 북마크된 항목 표시';

  @override
  String get bookmarkBarSectionHeader => '북마크 표시줄';

  @override
  String get noBookmarksYet => '아직 북마크된 항목이 없습니다';

  @override
  String get reorderBookmarksTitle => '북마크 재정렬';

  @override
  String get drawerBookmarksSectionTitle => '북마크';

  @override
  String get openAction => '열기';

  @override
  String get bookmarkTargetMissing => '북마크한 항목이 더 이상 존재하지 않습니다';

  @override
  String get navBarVaultsLabel => '볼트';

  @override
  String get navBarToolsLabel => '도구';

  @override
  String get toolsSearchHint => '도구 검색…';

  @override
  String get toolsSectionContainerUtilities => '컨테이너 유틸리티';

  @override
  String get toolsSectionFileCryptography => '파일 암호화';

  @override
  String get toolsSectionStorageDiagnostics => '저장소 및 진단';

  @override
  String get toolContainerSplitterTitle => '분할 및 결합';

  @override
  String get toolContainerSplitterSubtitle => '컨테이너를 여러 조각으로 분할하거나 다시 결합합니다';

  @override
  String get toolContainerRepairTitle => '확인 및 복구';

  @override
  String get toolContainerRepairSubtitle => '헤더 또는 파일 시스템 문제 진단';

  @override
  String get toolSingleFileCryptoTitle => '파일 암호화 / 복호화';

  @override
  String get toolSingleFileCryptoSubtitle => '전체 컨테이너 없이 하나 이상의 파일을 보호합니다';

  @override
  String get toolStorageAnalyzerTitle => '저장소 분석기';

  @override
  String get toolStorageAnalyzerSubtitle =>
      '로컬 저장소 또는 마운트된 볼트에서 공간을 차지하는 항목을 확인합니다.';

  @override
  String get toolDuplicateFinderTitle => '중복 파일 찾기';

  @override
  String get toolDuplicateFinderSubtitle =>
      '바이트 단위로 동일한 중복 파일을 찾아 제거하여 공간을 확보합니다';

  @override
  String get toolHashVerifierTitle => '파일 체크섬 및 해시 검증기';

  @override
  String get toolHashVerifierSubtitle => 'MD5/SHA 체크섬으로 큰 파일이 손상되지 않았는지 확인합니다';

  @override
  String get hashVerifierModeCompute => '계산';

  @override
  String get hashVerifierModeVerify => '검증';

  @override
  String get hashVerifierSelectSourceTitle => '파일 소스 선택';

  @override
  String get hashVerifierAlgorithmsLabel => '알고리즘';

  @override
  String get hashVerifierNoAlgorithmSelected => '알고리즘을 하나 이상 선택하세요';

  @override
  String get hashVerifierFilesLabel => '해시할 파일';

  @override
  String hashVerifierComputeButton(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '해시 $count개 계산',
    );
    return '$_temp0';
  }

  @override
  String hashVerifierBatchProgressLabel(Object current, Object total) {
    return '파일 $current/$total';
  }

  @override
  String get hashVerifierCancelledMessage => '취소되었습니다.';

  @override
  String hashVerifierComputeErrorsMessage(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개 파일의 해시 계산에 실패했습니다',
    );
    return '$_temp0';
  }

  @override
  String get hashVerifierCopiedMessage => '클립보드에 복사됨';

  @override
  String get hashVerifierExportManifestButton => '매니페스트로 내보내기';

  @override
  String get hashVerifierExportAlgorithmLabel => '매니페스트 알고리즘';

  @override
  String hashVerifierExportSuccessMessage(Object path) {
    return '$path에 저장됨';
  }

  @override
  String hashVerifierExportFailedMessage(Object error) {
    return '내보내기 실패: $error';
  }

  @override
  String get hashVerifierLoadManifestButton => '매니페스트 불러오기';

  @override
  String get hashVerifierChangeManifestButton => '변경';

  @override
  String get hashVerifierManifestLabel => '매니페스트 파일';

  @override
  String hashVerifierManifestEntryCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '항목 $count개',
    );
    return '$_temp0';
  }

  @override
  String get hashVerifierAutoAddFolderButton => '이 폴더의 모든 파일 추가';

  @override
  String get hashVerifierAddFilesToVerifyButton => '검증할 파일 추가';

  @override
  String get hashVerifierVerifyAllButton => '모두 검증';

  @override
  String hashVerifierVerifyProgressLabel(Object current, Object total) {
    return '파일 $current/$total 검증 중';
  }

  @override
  String hashVerifierSummaryMessage(
    Object ok,
    Object mismatch,
    Object missing,
  ) {
    return '일치 $ok개, 불일치 $mismatch개, 누락 $missing개';
  }

  @override
  String get hashVerifierStatusMatch => '일치';

  @override
  String get hashVerifierStatusMismatch => '불일치';

  @override
  String get hashVerifierStatusMissing => '파일이 추가되지 않음';

  @override
  String get hashVerifierStatusPending => '아직 검증되지 않음';

  @override
  String get hashVerifierExpectedLabel => '예상값';

  @override
  String get hashVerifierActualLabel => '실제값';

  @override
  String hashVerifierExtraFilesLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '매니페스트에 없는 추가 파일 $count개',
    );
    return '$_temp0';
  }

  @override
  String get hashVerifierNoManifestLoadedMessage => '시작하려면 매니페스트 파일을 불러오세요';

  @override
  String get hashVerifierManifestParseEmptyMessage =>
      '이 파일에서 체크섬 항목을 찾을 수 없습니다';

  @override
  String hashVerifierLoadManifestFailedMessage(Object error) {
    return '매니페스트를 읽을 수 없습니다: $error';
  }

  @override
  String hashVerifierAutoAddedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '볼트 폴더에서 파일 $count개를 추가했습니다',
    );
    return '$_temp0';
  }

  @override
  String get hashVerifierModeVault => '볼트';

  @override
  String get hashVerifierVaultPickerLabel => '볼트';

  @override
  String get hashVerifierVaultNoVaultsMessage => '현재 마운트된 볼트가 없습니다';

  @override
  String get hashVerifierCheckEntireVaultButton => '전체 볼트 확인';

  @override
  String get hashVerifierVaultScanningLabel => '볼트 검색 중…';

  @override
  String hashVerifierVaultFilesDiscoveredLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '파일 $count개 발견됨',
    );
    return '$_temp0';
  }

  @override
  String get hashVerifierVaultConfirmTitle => '전체 볼트를 확인할까요?';

  @override
  String hashVerifierVaultConfirmFilesLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '파일 $count개',
    );
    return '$_temp0';
  }

  @override
  String get hashVerifierVaultStartButton => '확인 시작';

  @override
  String hashVerifierVaultHashingProgressLabel(Object current, Object total) {
    return '확인 중 $current / $total';
  }

  @override
  String get hashVerifierVaultCompleteTitle => '볼트 확인 완료';

  @override
  String hashVerifierVaultCompleteFilesLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '파일 $count개 확인됨',
    );
    return '$_temp0';
  }

  @override
  String hashVerifierVaultCompleteBytesLabel(Object size) {
    return '$size 처리됨';
  }

  @override
  String hashVerifierVaultCompleteSucceededLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '성공 $count개',
    );
    return '$_temp0';
  }

  @override
  String hashVerifierVaultCompleteFailedLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '실패 $count개',
    );
    return '$_temp0';
  }

  @override
  String hashVerifierVaultElapsedLabel(Object time) {
    return '경과 시간: $time';
  }

  @override
  String get hashVerifierVaultCancelledMessage => '볼트 확인이 취소되었습니다.';

  @override
  String hashVerifierVaultFailedMessage(Object error) {
    return '볼트 확인 실패: $error';
  }

  @override
  String get hashVerifierVaultNewCheckButton => '새 확인';

  @override
  String get hashVerifierVaultActionComputeTitle => '전체 볼트 계산';

  @override
  String get hashVerifierVaultActionVerifyTitle => '전체 볼트 검증';

  @override
  String get hashVerifierVaultVerifyRequiresVaultManifestMessage =>
      '볼트 전체를 검증하려면 볼트 안의 매니페스트가 필요합니다.';

  @override
  String get duplicateFinderTargetLabel => '대상 볼트';

  @override
  String get duplicateFinderTargetAllVaults => '열려 있는 모든 볼트';

  @override
  String get duplicateFinderStartScan => '검사 시작';

  @override
  String get duplicateFinderCancelScan => '검사 취소';

  @override
  String get duplicateFinderRescan => '다시 검사';

  @override
  String get duplicateFinderScanningStage1 => '1단계: 색인 생성 및 크기별 그룹화...';

  @override
  String get duplicateFinderScanningStage2 => '2단계: 부분 파일 헤더 확인...';

  @override
  String get duplicateFinderScanningStage3 => '3단계: 전체 바이트 해시 검증...';

  @override
  String get duplicateFinderNoDuplicatesTitle => '중복 파일을 찾지 못했습니다';

  @override
  String get duplicateFinderNoDuplicatesMessage =>
      '중복이 없습니다. 검색한 모든 파일이 고유합니다.';

  @override
  String get duplicateFinderSelectRedundant => '중복 항목 선택';

  @override
  String get duplicateFinderSelectAll => '모두 선택';

  @override
  String get duplicateFinderOriginalLabel => '원본';

  @override
  String get duplicateFinderDuplicateLabel => '중복';

  @override
  String get duplicateFinderConfirmDeleteTitle => '중복 파일을 삭제할까요?';

  @override
  String get duplicateFinderSearchHint => '파일 이름 또는 경로로 중복 항목 검색...';

  @override
  String get toolNotImplementedYetMessage => '아직 사용할 수 없습니다. 이후 업데이트에서 제공됩니다.';

  @override
  String get splitJoinModeSplit => '분할';

  @override
  String get splitJoinModeJoin => '결합';

  @override
  String get splitSourceFileLabel => '원본 파일';

  @override
  String get splitChunkSizeLabel => '조각 크기';

  @override
  String get splitChunkSizeCustomLabel => '사용자 지정 크기(MB)';

  @override
  String get splitChunkSizeFourMb => '4MB';

  @override
  String get splitChunkSizeCloud8mb => '8MB';

  @override
  String get splitChunkSizeCloud32mb => '32MB';

  @override
  String get splitChunkSizeCloud => '100MB';

  @override
  String get splitChunkSizeFat32 => '2GB';

  @override
  String get splitChunkSizeFourGb => '4GB';

  @override
  String get splitChunkSizeCustom => '사용자 지정';

  @override
  String get splitContainerButton => '컨테이너 분할';

  @override
  String get joinFirstPartLabel => '첫 번째 조각';

  @override
  String get joinOutputFileNameLabel => '출력 파일 이름';

  @override
  String get joinContainerButton => '파일 결합';

  @override
  String get chooseFileButton => '파일 선택';

  @override
  String get chooseFolderButton => '폴더 선택';

  @override
  String get noFileSelectedLabel => '선택된 파일 없음';

  @override
  String get noFolderSelectedLabel => '선택된 폴더 없음';

  @override
  String splitJoinOperationProgress(String done, String total) {
    return '$done / $total';
  }

  @override
  String get splitContainerSuccessMessage => '컨테이너가 성공적으로 분할되었습니다';

  @override
  String get joinContainerSuccessMessage => '파일이 성공적으로 결합되었습니다';

  @override
  String get cryptoDirectionEncrypt => '암호화';

  @override
  String get cryptoDirectionDecrypt => '복호화';

  @override
  String get singleFileCryptoInputFileLabel => '입력 파일';

  @override
  String get singleFileCryptoCipherLabel => '암호화 방식';

  @override
  String get singleFileCryptoDeleteOriginalLabel => '암호화 후 원본 파일 삭제';

  @override
  String get agePassphraseOnly => 'age 파일은 암호문으로만 보호됩니다. 키파일은 사용할 수 없습니다.';

  @override
  String get ageNotPassphraseError =>
      '이 age 파일은 암호문이 아닌 공개 키로 암호화되어 있어 여기에서 열 수 없습니다.';

  @override
  String get ageWorkFactorError => '이 age 파일의 비밀번호 작업 계수가 이 앱이 지원하는 값보다 높습니다.';

  @override
  String get qrBackupButton => '종이 백업 (QR / PDF)';

  @override
  String get qrBackupTitle => '종이 백업';

  @override
  String get qrBackupHint =>
      '이 코드에는 암호화된 파일만 들어 있고 암호문은 들어 있지 않습니다. 저장하거나 인쇄하고, 암호문은 다른 곳에 보관하세요.';

  @override
  String get qrBackupFailedError =>
      'QR 코드를 만들 수 없습니다. 코드에는 최대 약 1.9 KiB까지 담을 수 있어 파일이 너무 클 수 있습니다.';

  @override
  String get qrNotAgeError => '이 QR 코드에는 age 파일이 없습니다.';

  @override
  String get cryptoAddTextButton => '텍스트 추가';

  @override
  String get cryptoPasteTextButton => '텍스트 붙여넣기';

  @override
  String get cryptoTextFieldLabel => '암호화할 텍스트';

  @override
  String get cryptoPasteFieldLabel => '암호화된 텍스트';

  @override
  String get cryptoTextNameLabel => '이름';

  @override
  String get cryptoRemoveTextTooltip => '텍스트 제거';

  @override
  String get cryptoTextMemoryNote => '메모리에만 보관됩니다. 암호화된 결과만 저장됩니다.';

  @override
  String cryptoItemsSelectedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '항목 $count개 선택됨',
    );
    return '$_temp0';
  }

  @override
  String get cryptoEncryptTextButton => '텍스트 암호화';

  @override
  String get cryptoDecryptTextButton => '텍스트 복호화';

  @override
  String cryptoEncryptItemsButton(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '항목 $count개 암호화',
    );
    return '$_temp0';
  }

  @override
  String cryptoDecryptItemsButton(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '항목 $count개 복호화',
    );
    return '$_temp0';
  }

  @override
  String get cryptoShowOnScreenLabel => '저장하지 않고 화면에 표시';

  @override
  String get cryptoDecryptAndShowButton => '복호화하여 표시';

  @override
  String get cryptoEmptyTextError => '먼저 텍스트를 입력하거나 붙여넣으세요.';

  @override
  String get cryptoNotArmoredError =>
      '완전한 age 텍스트 블록이 아닙니다. BEGIN 줄과 END 줄을 모두 포함하세요.';

  @override
  String get cryptoViewTooLargeError =>
      '화면에 표시하기에는 너무 큽니다. 파일로 저장하려면 ‘화면에 표시’를 끄세요.';

  @override
  String get cryptoCopiedMessage => '복사됨';

  @override
  String cryptoPaperSizeFits(Object size, Object max) {
    return '$size / $max바이트: 종이 백업에 들어갑니다';
  }

  @override
  String cryptoPaperSizeOver(Object size, Object max) {
    return '$size / $max바이트: 종이 백업에는 너무 깁니다';
  }

  @override
  String get cryptoCipherNoteVxenc =>
      'VaultExplorer에서만 열립니다. 키 파일을 사용할 수 있습니다.';

  @override
  String get cryptoCipherNoteAesCrypt =>
      'AES Crypt 형식(.aes). 키 파일을 사용하지 않으면 다른 AES Crypt 앱에서도 열 수 있습니다.';

  @override
  String get cryptoCipherNoteAge =>
      '표준 age 형식: age, rage 등 age 도구로도 열 수 있습니다. 종이 백업으로 인쇄할 수 있습니다.';

  @override
  String get paperBackupTitleLabel => '제목';

  @override
  String get paperBackupNotesLabel => '메모';

  @override
  String get paperBackupClearTextWarning =>
      '제목과 메모는 암호화되지 않은 채 인쇄됩니다. 비밀 내용이나 암호문구를 적지 마세요.';

  @override
  String get paperBackupDefaultTitle => '암호화된 텍스트 백업';

  @override
  String get paperBackupCopyText => '텍스트 복사';

  @override
  String get paperBackupSaveImage => 'PNG 저장';

  @override
  String get paperBackupSavePdf => 'PDF 저장';

  @override
  String get paperBackupPdfSaved => 'PDF를 저장했습니다';

  @override
  String get paperBackupInstructions =>
      '복구 방법: VaultExplorer로 코드를 스캔하거나(복호화 → QR 코드 스캔), 아래 블록을 인쇄된 그대로 텍스트 파일에 입력하세요. VaultExplorer에서 암호문구로 열거나 age 도구를 사용하세요: age -d backup.age';

  @override
  String singleFileCryptoEncryptButton(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '파일 $count개 암호화',
    );
    return '$_temp0';
  }

  @override
  String singleFileCryptoDecryptButton(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '파일 $count개 복호화',
    );
    return '$_temp0';
  }

  @override
  String singleFileCryptoSuccessMessage(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '완료 — 파일 $count개 처리됨',
    );
    return '$_temp0';
  }

  @override
  String singleFileCryptoPartialFailureMessage(
    Object succeeded,
    Object total,
    Object failed,
  ) {
    return '$total개 중 $succeeded개 파일 처리됨 — $failed개 실패';
  }

  @override
  String get singleFileCryptoAddFilesButton => '파일 추가';

  @override
  String get singleFileCryptoClearFilesButton => '지우기';

  @override
  String singleFileCryptoFilesQueuedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '파일 $count개 선택됨',
    );
    return '$_temp0';
  }

  @override
  String singleFileCryptoBatchProgressLabel(Object current, Object total) {
    return '파일 $current/$total';
  }

  @override
  String get repairTargetStepTitle => '대상 선택';

  @override
  String get repairTargetUnmountedFileOption => '마운트되지 않은 파일';

  @override
  String get repairTargetUnmountedFileSubtitle => '열지 않은 컨테이너의 백업 헤더를 복원합니다';

  @override
  String get repairTargetMountedVolumeSubtitle =>
      '이미 열려 있는 볼트에서 파일 시스템 검사를 실행합니다';

  @override
  String get repairNoMountedVolumes => '현재 마운트된 볼트가 없습니다';

  @override
  String get repairScanButton => '진단 스캔 실행';

  @override
  String get repairDiagnosisHealthy => '문제가 발견되지 않았습니다';

  @override
  String get repairDiagnosisHeaderCorrupted => '헤더가 손상됨';

  @override
  String get repairDiagnosisFilesystemDirty => '파일 시스템 불안정 / 비정상 마운트 해제';

  @override
  String get repairRestoreBackupHeaderButton => '백업 헤더 복원';

  @override
  String get repairRunFilesystemCheckButton => '파일 시스템 검사 및 수정 실행';

  @override
  String get repairActionSucceededMessage => '복구가 성공적으로 완료되었습니다';

  @override
  String get repairActionFailedMessage => '복구 작업이 성공하지 못했습니다';

  @override
  String get storageAnalyzerTargetLabel => '볼륨';

  @override
  String get storageAnalyzerNoTargetsTitle => '분석할 항목 없음';

  @override
  String get storageAnalyzerNoTargetsMessage => '먼저 로컬 저장소를 열거나 볼트를 마운트하세요.';

  @override
  String storageAnalyzerUsedOfTotal(String used, String total) {
    return '$total 중 $used 사용됨';
  }

  @override
  String get storageAnalyzerBreakdownHeader => '파일 형식별';

  @override
  String get storageAnalyzerScanningMessage => '볼륨 검색 중…';

  @override
  String storageAnalyzerScanTruncatedNotice(String count) {
    return '파일 $count개를 처리한 후 검색을 중단했습니다. 결과가 불완전할 수 있습니다.';
  }

  @override
  String get storageAnalyzerNoFilesFound => '파일을 찾을 수 없습니다';

  @override
  String get storageCategoryImages => '이미지';

  @override
  String get storageCategoryVideos => '동영상';

  @override
  String get storageCategoryAudio => '오디오';

  @override
  String get storageCategoryArchives => '압축 파일';

  @override
  String get storageAnalyzerTabMap => '지도';

  @override
  String get storageAnalyzerTabFolders => '폴더';

  @override
  String get storageAnalyzerTabTypes => '유형';

  @override
  String get storageAnalyzerTabCleanup => '정리';

  @override
  String storageAnalyzerFreeSpace(String free) {
    return '$free 여유 공간';
  }

  @override
  String storageAnalyzerFileCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개 파일',
    );
    return '$_temp0';
  }

  @override
  String storageAnalyzerItemCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개 항목',
    );
    return '$_temp0';
  }

  @override
  String storageAnalyzerContentSize(String size) {
    return '보관함 크기: $size';
  }

  @override
  String storageAnalyzerScanProgress(String files, String size) {
    return '파일 $files개 · 현재 $size';
  }

  @override
  String get storageAnalyzerPartialNotice =>
      '일부 폴더를 완전히 읽지 못해 합계가 실제보다 작을 수 있습니다.';

  @override
  String get storageAnalyzerStaleNotice => '스캔 이후 이 볼륨이 변경되었습니다.';

  @override
  String get storageAnalyzerUpOneLevel => '상위 폴더로 이동';

  @override
  String get storageAnalyzerEmptyFolder => '이 폴더는 비어 있습니다.';

  @override
  String get storageAnalyzerMapHint => '폴더를 탭하여 엽니다. 길게 눌러 선택합니다.';

  @override
  String get storageAnalyzerSortFiles => '파일 수';

  @override
  String get storageAnalyzerAllTypes => '모든 유형';

  @override
  String storageAnalyzerLargestOfType(String type) {
    return '가장 큰 파일 · $type';
  }

  @override
  String get storageAnalyzerCleanupHeader => '제안';

  @override
  String get storageAnalyzerCleanupLarge => '대용량 파일';

  @override
  String get storageAnalyzerCleanupStale => '1년 이상 수정되지 않음';

  @override
  String get storageAnalyzerCleanupTemp => '임시 및 불필요한 파일';

  @override
  String get storageAnalyzerCleanupEmpty => '빈 폴더';

  @override
  String get storageAnalyzerCleanupReview => '검토';

  @override
  String get storageAnalyzerCleanupNothing => '정리할 항목이 없습니다. 볼륨이 잘 정리되어 있습니다.';

  @override
  String get storageAnalyzerBiggestFiles => '가장 큰 파일';

  @override
  String get storageAnalyzerBiggestFilesSubtitle => '이 볼륨에서 가장 큰 파일 찾아보기';

  @override
  String get storageAnalyzerAllSuggestions => '모든 제안';

  @override
  String storageAnalyzerSelectedSummary(int count, String size) {
    return '$count개 선택됨 · $size';
  }

  @override
  String storageAnalyzerDeleteFilesMessage(String size) {
    return '선택한 항목을 영구적으로 삭제하고 $size을(를) 확보합니다. 되돌릴 수 없습니다.';
  }

  @override
  String storageAnalyzerDeleteFoldersMessage(String files, String size) {
    return '선택한 항목(폴더 내용 포함 파일 $files개)을 영구적으로 삭제하고 $size을(를) 확보합니다. 되돌릴 수 없습니다.';
  }

  @override
  String storageAnalyzerDeleteDone(String size) {
    return '$size 공간을 확보했습니다';
  }

  @override
  String storageAnalyzerDeletePartial(
    String deleted,
    String failed,
    String size,
  ) {
    return '$deleted개 삭제됨, $failed개 삭제 실패. $size 공간이 확보되었습니다.';
  }

  @override
  String get storageAnalyzerDeleteNone => '삭제된 항목이 없습니다.';

  @override
  String get storageAnalyzerDeleteError => '선택한 항목을 삭제할 수 없습니다.';

  @override
  String get storageAnalyzerRescanFolder => '이 폴더 다시 검사';

  @override
  String get storageAnalyzerSelectAction => '선택';

  @override
  String get storageAnalyzerSelectAllHere => '이 폴더의 모든 항목 선택';

  @override
  String get storageAnalyzerOpenFolder => '폴더 열기';

  @override
  String get keyfilePassphraseGeneratorTitle => '키파일 및 패스프레이즈 생성기';

  @override
  String get keyfilePassphraseGeneratorSubtitle =>
      'Diceware 패스프레이즈, 사용자 지정 비밀번호, 고엔트로피 키파일을 생성합니다';

  @override
  String get tabPassphrase => '패스프레이즈';

  @override
  String get tabKeyfile => '키파일';

  @override
  String get modeDiceware => 'Diceware 패스프레이즈';

  @override
  String get modeCustomPassword => '사용자 지정 비밀번호';

  @override
  String get keyfileTypeBinary => '바이너리 키파일(.key)';

  @override
  String get keyfileTypeImage => '노이즈 이미지 키파일(.png)';

  @override
  String get copyPassphraseSuccess => '패스프레이즈가 보안 클립보드에 복사되었습니다';

  @override
  String get copyFingerprintSuccess => 'SHA-256 지문이 클립보드에 복사되었습니다';

  @override
  String get saveKeyfileToVault => '마운트된 볼트에 저장';

  @override
  String get exportKeyfileToStorage => '기기 저장소로 내보내기';

  @override
  String get keyfileNoOpenVaultsMessage => '열려 있는 볼트가 없습니다. 먼저 볼트를 마운트하세요.';

  @override
  String get keyfileSelectDestinationVaultTitle => '대상 볼트 선택';

  @override
  String keyfileVolumeIdLabel(Object volId) {
    return '볼륨 ID: $volId';
  }

  @override
  String keyfileExportSuccessMessage(Object path) {
    return '키파일을 $path에 내보냈습니다';
  }

  @override
  String keyfileSavedToVaultMessage(Object vaultName, Object path) {
    return '키파일이 $vaultName에 저장되었습니다: $path';
  }

  @override
  String get keyfileWriteFailedMessage => '볼트에 키파일을 쓰지 못했습니다';

  @override
  String keyfileSaveErrorMessage(Object error) {
    return '볼트에 저장하는 중 오류 발생: $error';
  }

  @override
  String get passphraseGeneratedSecretLabel => '생성된 비밀 값';

  @override
  String get copyToClipboardTooltip => '클립보드에 복사';

  @override
  String get generateNewTooltip => '새로 생성';

  @override
  String get passphraseStrengthWeak => '약함';

  @override
  String get passphraseStrengthGood => '좋음';

  @override
  String get passphraseStrengthStrong => '강함';

  @override
  String get passphraseStrengthUnbreakable => '해독 불가';

  @override
  String get passphraseCrackTimeInstant => '1초 미만';

  @override
  String get passphraseCrackTimeShort => '며칠 ~ 몇 달';

  @override
  String get passphraseCrackTimeCenturies => '수 세기';

  @override
  String get passphraseCrackTimeMillionsOfYears => '수백만 년';

  @override
  String passphraseStrengthLabel(Object label) {
    return '강도: $label';
  }

  @override
  String passphraseEntropyBitsLabel(Object bits) {
    return '엔트로피 $bits비트';
  }

  @override
  String passphraseCrackTimeLabel(Object crackTime) {
    return '예상 해독 시간: $crackTime';
  }

  @override
  String get dicewareOptionsTitle => 'EFF Diceware 옵션';

  @override
  String dicewareWordCountLabel(Object count) {
    return '단어 수: $count개';
  }

  @override
  String dicewareWordCountBitsLabel(Object bits) {
    return '$bits비트';
  }

  @override
  String dicewareWordCountSliderLabel(Object count) {
    return '$count개 단어';
  }

  @override
  String get dicewareWordSeparatorLabel => '단어 구분 기호';

  @override
  String get dicewareSeparatorHyphen => '하이픈( - )';

  @override
  String get dicewareSeparatorSpace => '공백(   )';

  @override
  String get dicewareSeparatorUnderscore => '밑줄( _ )';

  @override
  String get dicewareSeparatorDot => '마침표( . )';

  @override
  String get dicewareSeparatorSlash => '슬래시( / )';

  @override
  String get dicewareWordCasingLabel => '단어 대소문자';

  @override
  String get dicewareCasingLowercase => '소문자';

  @override
  String get dicewareCasingTitleCase => '타이틀 케이스';

  @override
  String get dicewareCasingUppercase => '대문자';

  @override
  String get dicewareAppendDigitLabel => '임의의 숫자 추가(0-9)';

  @override
  String get dicewareAppendSymbolLabel => '임의의 기호 추가(!@#\$%)';

  @override
  String get customPasswordOptionsTitle => '사용자 지정 비밀번호 옵션';

  @override
  String customPasswordLengthLabel(Object length) {
    return '길이: $length자';
  }

  @override
  String customPasswordLengthSliderLabel(Object length) {
    return '$length자';
  }

  @override
  String get customPasswordUppercaseLabel => '대문자(A-Z)';

  @override
  String get customPasswordLowercaseLabel => '소문자(a-z)';

  @override
  String get customPasswordNumbersLabel => '숫자(0-9)';

  @override
  String get customPasswordSymbolsLabel => '기호(!@#\$%^&*)';

  @override
  String get customPasswordExcludeAmbiguousLabel => '혼동되는 문자 제외(1, l, I, 0, O)';

  @override
  String get keyfileBinarySizeTitle => '바이너리 키파일 크기';

  @override
  String get keyfileImageResolutionTitle => '노이즈 이미지 해상도';

  @override
  String get keyfilePresetBytes64 => '64바이트(VeraCrypt 표준)';

  @override
  String get keyfilePresetBytes256 => '256바이트';

  @override
  String get keyfilePresetBytes2048 => '2KB';

  @override
  String get keyfilePresetBytes64kb => '64KB';

  @override
  String get keyfilePresetBytes1mb => '1MB(최대 한도)';

  @override
  String get keyfilePresetRes64 => '64x64픽셀(~16KB)';

  @override
  String get keyfilePresetRes256 => '256x256픽셀(~256KB)';

  @override
  String get keyfilePresetRes512 => '512x512픽셀(~1MB)';

  @override
  String get keyfileGenerateNewTooltip => '새 키파일 생성';

  @override
  String keyfileSizeLabel(Object size) {
    return '크기: $size';
  }

  @override
  String get keyfileFingerprintLabel => 'SHA-256 지문';

  @override
  String get keyfileCopyFingerprintTooltip => '지문 복사';

  @override
  String get duplicateFinderNoVaultsTitle => '마운트된 볼트 없음';

  @override
  String get duplicateFinderNoVaultsMessage => '중복 파일을 검색하려면 볼트를 하나 이상 마운트하세요.';

  @override
  String duplicateFinderConfirmDeleteMessage(Object count, Object size) {
    return '볼트에서 중복 파일 $count개($size)를 영구적으로 삭제할까요? 되돌릴 수 없습니다.';
  }

  @override
  String get duplicateFinderDeletePermanentlyButton => '영구 삭제';

  @override
  String duplicateFinderDeleteSuccessMessage(Object count) {
    return '중복 파일 $count개를 성공적으로 삭제했습니다.';
  }

  @override
  String get duplicateFinderIntroTitle => '3단계 바이트 일치 검색기';

  @override
  String get duplicateFinderStagesDescription =>
      '• 1단계: 크기별 그룹화(즉시 메타데이터 탐색)\n• 2단계: 부분 헤더 확인(16KB SHA-256 헤더)\n• 3단계: 전체 해시 검증(정확한 SHA-256 바이트 일치)';

  @override
  String get duplicateFinderScanningVaultFallback => '볼트 검색 중...';

  @override
  String duplicateFinderProcessingFileLabel(Object fileName) {
    return '처리 중: $fileName';
  }

  @override
  String duplicateFinderScanStatsLabel(
    Object scanned,
    Object groups,
    Object saved,
  ) {
    return '검사한 파일: $scanned개 | 발견된 중복: $groups개 그룹($saved)';
  }

  @override
  String duplicateFinderGroupsFoundLabel(Object count) {
    return '중복 그룹 $count개 발견됨';
  }

  @override
  String duplicateFinderGroupsSummaryLabel(Object copies, Object saved) {
    return '$copies개 사본 발견 • $saved 저장 공간 절약 가능';
  }

  @override
  String duplicateFinderVaultsSelectedLabel(Object count) {
    return '볼트 $count개 선택됨';
  }

  @override
  String duplicateFinderGroupTitleLabel(
    Object groupIndex,
    Object size,
    Object count,
  ) {
    return '그룹 $groupIndex: $size($count개 사본 발견)';
  }

  @override
  String duplicateFinderRecoverableSpaceLabel(Object size) {
    return '복구 가능한 공간: $size';
  }

  @override
  String get duplicateFinderPreviewFileTooltip => '파일 미리보기';

  @override
  String duplicateFinderPreviewFailedMessage(Object fileName) {
    return '$fileName의 파일 미리보기를 열 수 없습니다';
  }

  @override
  String duplicateFinderPreviewErrorMessage(Object error) {
    return '파일 미리보기 오류: $error';
  }

  @override
  String duplicateFinderFilesSelectedLabel(Object count) {
    return '파일 $count개 선택됨';
  }

  @override
  String duplicateFinderBytesToBeFreedLabel(Object size) {
    return '$size 확보 예정';
  }

  @override
  String duplicateFinderDeleteSelectedButton(Object count) {
    return '선택 항목 삭제($count)';
  }

  @override
  String get vaultBrowserRootFolderLabel => '루트 폴더';

  @override
  String vaultFilePickerTitle(Object vaultName) {
    return '파일 선택($vaultName)';
  }

  @override
  String get vaultFilePickerEmptyMessage => '폴더가 비어 있습니다';

  @override
  String vaultFilePickerConfirmButton(Object count) {
    return '파일 $count개 선택';
  }

  @override
  String vaultFolderPickerTitle(Object vaultName) {
    return '폴더 선택($vaultName)';
  }

  @override
  String get vaultFolderPickerEmptyMessage => '여기에는 하위 폴더가 없습니다';

  @override
  String get vaultFolderPickerConfirmRootButton => '루트 폴더 선택';

  @override
  String vaultFolderPickerConfirmNamedButton(Object folderName) {
    return '\"$folderName\" 선택';
  }

  @override
  String get singleFileCryptoSelectInputTitle => '입력 파일 선택';

  @override
  String get singleFileCryptoFromDeviceTitle => '기기 저장소에서';

  @override
  String get singleFileCryptoFromDeviceSubtitle => '시스템 파일 선택기로 기기에서 파일 선택';

  @override
  String get singleFileCryptoFromVaultTitle => '마운트된 볼트에서';

  @override
  String get singleFileCryptoFromVaultSubtitle => '열려 있는 암호화된 컨테이너에서 파일 선택';

  @override
  String get singleFileCryptoSelectDestinationTitle => '대상 폴더 선택';

  @override
  String get singleFileCryptoDeviceFolderTitle => '기기 저장소 폴더';

  @override
  String get singleFileCryptoDeviceFolderSubtitle => '출력을 기기 저장소의 폴더에 저장합니다';

  @override
  String get singleFileCryptoVaultFolderTitle => '마운트된 볼트 폴더';

  @override
  String get singleFileCryptoVaultFolderSubtitle =>
      '출력을 열려 있는 암호화된 컨테이너 안에 저장합니다';

  @override
  String get toolsSectionBackupSync => '백업 및 동기화';

  @override
  String get toolVaultSyncTitle => '볼트 동기화';

  @override
  String get toolVaultSyncSubtitle => '두 볼트를 비교하고 누락되었거나 더 최신인 항목을 복사합니다';

  @override
  String get vaultSyncTapToSelect => '탭하여 볼트 및 폴더 선택';

  @override
  String get vaultSyncSwapTooltip => '두 저장소 서로 바꾸기';

  @override
  String get vaultSyncIntroTitle => '두 볼트 비교';

  @override
  String get vaultSyncCompareButton => '비교';

  @override
  String get vaultSyncComparingLabel => '볼트 비교 중…';

  @override
  String get vaultSyncScanFailedTitle => '폴더를 읽을 수 없습니다';

  @override
  String get vaultSyncScanFailedMessage =>
      '볼트의 폴더를 읽을 수 없어 비교를 중단했습니다. 아무것도 변경되지 않았습니다. 볼트를 잠갔다가 다시 잠금 해제한 뒤 다시 비교하세요.';

  @override
  String vaultSyncCompareStatsLabel(Object dirs, Object entries) {
    return '검사한 폴더: $dirs | 발견된 차이점: $entries';
  }

  @override
  String get vaultSyncInSyncTitle => '이미 동기화됨';

  @override
  String vaultSyncInSyncMessage(Object count) {
    return '일치하는 $count개 파일이 양쪽에서 모두 동일합니다.';
  }

  @override
  String get vaultSyncRecompareButton => '다시 비교';

  @override
  String vaultSyncDifferencesFoundLabel(Object count) {
    return '차이점 $count개 발견됨';
  }

  @override
  String vaultSyncInSyncCountLabel(Object count) {
    return '$count개 파일이 이미 양쪽에서 일치합니다';
  }

  @override
  String vaultSyncBadgeConflicts(Object count) {
    return '검토가 필요한 $count개';
  }

  @override
  String get vaultSyncDirectionLabel => '동기화 방향';

  @override
  String get vaultSyncDirectionTwoWay => '양방향';

  @override
  String get vaultSyncDirectionTwoWaySubtitle => '누락된 파일과 더 최신 버전을 반대쪽에 복사합니다.';

  @override
  String get vaultSyncStatusConflict => '검토 필요';

  @override
  String get vaultSyncStatusTypeMismatch => '유형 불일치';

  @override
  String get vaultSyncTypeMismatchTooltip =>
      '한쪽은 파일, 다른 쪽은 폴더입니다. 파일 브라우저에서 직접 해결하세요';

  @override
  String get vaultSyncChangeActionTooltip => '동기화 작업 변경';

  @override
  String vaultSyncChangesQueuedLabel(Object count) {
    return '변경 사항 $count개 대기 중';
  }

  @override
  String get vaultSyncSyncNowButton => '지금 동기화';

  @override
  String get vaultSyncConfirmTitle => '동기화를 시작할까요?';

  @override
  String vaultSyncConfirmMessage(Object count, Object bytes) {
    return '양쪽 사이에 $count개 항목($bytes)을 복사합니다. 이름이 같은 파일은 덮어씁니다.';
  }

  @override
  String vaultSyncPickLocationTitle(Object side) {
    return '$side 볼트 및 폴더 선택';
  }

  @override
  String get vaultSyncOverlapWarning => '두 폴더는 같거나 서로 포함 관계일 수 없습니다.';

  @override
  String vaultSyncPlaintextWarning(Object targets) {
    return '볼트에서 $targets(으)로 복사한 파일은 암호화되지 않은 상태로 저장됩니다.';
  }

  @override
  String get vaultSyncTargetKindVault => '암호화된 볼트';

  @override
  String get vaultSyncTargetKindDevice => '기기 저장소 · 암호화되지 않음';

  @override
  String get vaultSyncTargetKindProvider => '문서 제공자 · 암호화되지 않음';

  @override
  String get vaultSyncEnableLocalStorageTooltip => '로컬 저장소 접근 사용';

  @override
  String get vaultSyncNoStoragesTitle => '아직 동기화할 저장소가 없습니다';

  @override
  String get vaultSyncNoStoragesMessage => '+로 폴더나 제공자를 추가하거나 볼트를 마운트하세요.';

  @override
  String get vaultSyncReadOnlyBadge => '읽기 전용';

  @override
  String get vaultSyncReadOnlyTooltip => '읽기 전용 볼트 — 파일을 복사할 수 없습니다';

  @override
  String get vaultSyncSyncingButton => '동기화 중…';

  @override
  String get vaultSyncNotEnoughSpaceTitle => '공간 부족';

  @override
  String vaultSyncNotEnoughSpaceMessage(
    Object side,
    Object required,
    Object free,
  ) {
    return '$side의 공간이 부족합니다. 필요: $required, 여유: $free.';
  }

  @override
  String get removeMasterPasswordTitle => '마스터 비밀번호 제거';

  @override
  String get confirmRemoveMasterPasswordMessage =>
      '제거를 확인하려면 현재 마스터 비밀번호를 입력하세요:';

  @override
  String get incorrectPassword => '잘못된 비밀번호';

  @override
  String get rememberPerFolderLayoutLabel => '폴더별 레이아웃 및 정렬 기억';

  @override
  String get rememberPerFolderLayoutDesc =>
      '레이아웃(목록, 그리드, 메이슨리)과 정렬 순서를 폴더별로 저장';

  @override
  String get defaultFolderLayoutLabel => '기본 폴더 레이아웃';

  @override
  String get fileInfoAction => '정보';

  @override
  String get goToLocationAction => '위치로 이동';

  @override
  String get copyPathAction => '경로 복사';

  @override
  String get automationTileTitle => '자동화';

  @override
  String get automationTileSubtitle =>
      '자동화가 이 볼트를 잠금 해제, 잠금, 파일 가져오기 또는 내보내기를 하도록 허용합니다';

  @override
  String get automationScreenTitle => '자동화(Tasker / MacroDroid)';

  @override
  String get automationUsbUnsupportedMessage =>
      'USB로 연결된 볼트에는 아직 자동화를 사용할 수 없습니다.';

  @override
  String get automationThisVaultSectionHeader => '이 볼트';

  @override
  String get automationAccessLabel => '자동화 접근 권한';

  @override
  String get automationPasswordSectionHeader => '자동화 비밀번호';

  @override
  String get automationPasswordStoredHint =>
      '무인 UNLOCK_VAULT용 비밀번호가 저장되어 있습니다. 새 비밀번호를 저장하면 교체되고, 빈 값으로 저장하면 삭제됩니다. 자동화에서 브로드캐스트로 비밀번호를 직접 보낼 수도 있습니다.';

  @override
  String get automationPasswordNotStoredHint =>
      '선택 사항입니다. 없으면 자동화에서 UNLOCK_VAULT 브로드캐스트마다 비밀번호를 보내야 합니다.';

  @override
  String get automationNewPasswordFieldLabel => '새 비밀번호';

  @override
  String get automationPasswordFieldLabel => '비밀번호';

  @override
  String get automationClearPasswordButton => '저장된 비밀번호 지우기';

  @override
  String get automationSavePasswordButton => '비밀번호 저장';

  @override
  String get automationTokenSectionHeader => 'API 토큰';

  @override
  String get automationTokenDescription =>
      '자동화 접근이 켜진 모든 볼트가 공유합니다. 브로드캐스트마다 함께 전송되며, 잘못되었거나 없는 토큰은 알림 없이 무시됩니다.';

  @override
  String get automationRegenerateTokenButton => '토큰 재생성';

  @override
  String get automationRegenerateTokenDialogTitle => '토큰을 재생성할까요?';

  @override
  String get automationRegenerateTokenDialogMessage =>
      '현재 토큰을 사용하는 Tasker 프로필과 MacroDroid 매크로는 업데이트하기 전까지 알림 없이 작동하지 않습니다.';

  @override
  String get automationRegenerateConfirmLabel => '재생성';

  @override
  String get automationTokenRegeneratedMessage => '토큰이 재생성되었습니다.';

  @override
  String get automationRegenerateTokenFailedMessage => '토큰을 재생성할 수 없습니다.';

  @override
  String get automationUpdateSettingsFailedMessage => '자동화 설정을 업데이트할 수 없습니다.';

  @override
  String get automationSavePasswordFailedMessage => '자동화 비밀번호를 저장할 수 없습니다.';

  @override
  String get automationPasswordClearedMessage => '자동화 비밀번호가 지워졌습니다.';

  @override
  String get automationPasswordSavedMessage => '자동화 비밀번호가 저장되었습니다.';

  @override
  String get automationConfigSectionHeader => '구성 문자열';

  @override
  String get automationConfigIntro =>
      '값을 탭하면 복사됩니다. Tasker에서는 \"Send Intent\"를, MacroDroid에서는 \"Intent\"를 사용하고 Intent Type을 Broadcast로 설정하세요. Activity나 Service는 \"unable to find explicit activity class\" 오류로 실패합니다.';

  @override
  String get automationConfigPackageLabel => '패키지 이름';

  @override
  String get automationConfigClassLabel => '리시버 클래스';

  @override
  String get automationConfigVaultUriLabel => '이 볼트의 URI';

  @override
  String get automationConfigActionsSectionHeader => '브로드캐스트 작업';

  @override
  String get automationActionUnlockLabel => '볼트 잠금 해제';

  @override
  String get automationActionLockLabel => '볼트 잠금';

  @override
  String get automationActionImportLabel => '파일 가져오기';

  @override
  String get automationActionExportLabel => '파일 내보내기';

  @override
  String get automationActionWipeLabel => '파일 삭제';

  @override
  String get automationActionEmergencyLockLabel => '비상 잠금 (1단계)';

  @override
  String get automationActionEmergencyPurgeLabel => '비상 퍼지';

  @override
  String get automationTierOffLabel => '끄기';

  @override
  String get automationTierOffSubtitle => '자동화가 이 볼트에 접근할 수 없습니다';

  @override
  String get automationTierLifecycleLabel => '잠금 해제/잠금만';

  @override
  String get automationTierLifecycleSubtitle => '자동화는 이 볼트를 잠금 해제하고 잠글 수만 있습니다';

  @override
  String get automationTierFullLabel => '잠금 해제/잠금 + 파일 가져오기-내보내기 + 동기화';

  @override
  String get automationTierFullSubtitle =>
      '이 볼트가 잠금 해제된 동안 자동화로 폴더 동기화와 파일 가져오기·내보내기도 할 수 있습니다';

  @override
  String get automationTutorialLinkLabel => '전체 단계별 튜토리얼 읽기';

  @override
  String get showHiddenFilesLabel => '숨김 파일 표시';

  @override
  String get showHiddenFilesDesc => '점 파일 및 시스템 폴더를 표시합니다';

  @override
  String get dontAskAgain => '다시 묻지 않기';

  @override
  String get deleteAfterImportLabel => '가져온 후 파일 삭제';

  @override
  String get deleteAfterImportModeAsk => '매번 묻기';

  @override
  String get deleteAfterImportModeAskSubtitle => '가져오기 후 원본 파일을 삭제할지 묻습니다';

  @override
  String get deleteAfterImportModeKeep => '원본 유지(삭제하지 않음)';

  @override
  String get deleteAfterImportModeKeepSubtitle => '원본 파일을 절대 삭제하지 않으며 묻지 않습니다';

  @override
  String get deleteAfterImportModeDelete => '원본 자동 삭제';

  @override
  String get deleteAfterImportModeDeleteSubtitle =>
      '가져오기 후 기기에서 원본 파일을 자동으로 삭제합니다';

  @override
  String get deleteAfterImportVaultSettingLabel => '이 보관함의 가져오기 후 파일 삭제';

  @override
  String get deleteAfterImportInheritGlobal => '전역 기본값 상속';

  @override
  String deleteAfterImportInheritGlobalSubtitle(String mode) {
    return '전역 기본값 사용 중: $mode';
  }

  @override
  String get deleteAfterImportVaultAsk => '매번 묻기';

  @override
  String get deleteAfterImportVaultKeep => '원본 파일 항상 유지';

  @override
  String get deleteAfterImportVaultDelete => '원본 파일 항상 삭제';

  @override
  String get wizardBackButton => '뒤로';

  @override
  String get wizardNextButton => '다음';

  @override
  String get wizardStepBasicInfoTitle => '기본 정보';

  @override
  String get wizardStepReviewTitle => '검토';

  @override
  String get wizardCreateTypePrompt => '무엇을 만드시겠습니까?';

  @override
  String get wizardChooseFormatPrompt => '컨테이너 형식을 선택하세요';

  @override
  String get wizardEncryptionDetailsRowTitle => '암호화 세부정보';

  @override
  String get wizardSummaryTitle => '요약';

  @override
  String get wizardSummaryPasswordLabel => '비밀번호';

  @override
  String get wizardPasswordSetValue => '설정됨';

  @override
  String get wizardPasswordNotSetValue => '설정 안 됨(키파일 사용)';

  @override
  String get wizardSummaryKeyfilesLabel => '키파일';

  @override
  String get wizardSummaryPimDefaultValue => '기본값';

  @override
  String get wizardSummaryPimLabel => 'PIM';

  @override
  String get wizardSummaryDriveLabel => 'USB 드라이브';

  @override
  String get sectionKeyStorageIntegration => '키 저장소 및 시스템 접근';

  @override
  String get advancedOptionsTitle => '고급 옵션';

  @override
  String get audioTrackTitle => '오디오 트랙';

  @override
  String get noAudioTracksAvailable => '사용 가능한 오디오 트랙이 없습니다';

  @override
  String trackNumberLabel(int number) {
    return '트랙 $number';
  }

  @override
  String subtitleTrackNumberLabel(int number) {
    return '자막 $number';
  }

  @override
  String get offLabel => '끄기';

  @override
  String get externalSubtitlesLabel => '외부 자막 (.srt/.vtt)';

  @override
  String get subtitleSizeSmall => '소';

  @override
  String get subtitleSizeMedium => '중';

  @override
  String get subtitleSizeLarge => '대';

  @override
  String get subtitleSizeExtraLarge => '특대';

  @override
  String get subtitlePositionLabel => '위치';

  @override
  String get subtitlePositionBottom => '하단';

  @override
  String get subtitlePositionLower => '하단 근처';

  @override
  String get subtitlePositionCenter => '중앙';

  @override
  String get subtitlePositionTop => '상단';

  @override
  String get editImageAction => '이미지 편집';

  @override
  String get imageEditorUnsupportedFormatMessage => '이 이미지 형식은 편집을 지원하지 않습니다.';

  @override
  String get cropToolLabel => '자르기';

  @override
  String get drawToolLabel => '그리기';

  @override
  String get textToolLabel => '텍스트';

  @override
  String get redactToolLabel => '가리기';

  @override
  String get rotateRightTooltip => '오른쪽으로 회전';

  @override
  String get cropAspectFreeLabel => '자유';

  @override
  String get cropAspectSquareLabel => '정사각형';

  @override
  String get cropAspectOriginalLabel => '원본';

  @override
  String get resetImageTooltip => '원본으로 재설정';

  @override
  String get resetImageConfirmTitle => '이미지를 재설정할까요?';

  @override
  String get resetImageConfirmMessage => '이번 세션의 자르기 및 그리기 변경 사항을 모두 취소합니다.';

  @override
  String get addTextAnnotationTitle => '텍스트 추가';

  @override
  String get addTextAnnotationHint => '내용을 입력하세요…';

  @override
  String get saveImageSheetTitle => '변경 사항 저장';

  @override
  String get saveAsNewFileOption => '새 파일로 저장';

  @override
  String get overwriteOriginalOption => '원본 덮어쓰기';

  @override
  String get newFileNameLabel => '파일 이름';

  @override
  String get imageEditorPngNoteMessage => '편집한 이미지는 PNG로 저장됩니다.';

  @override
  String get imageSavedMessage => '이미지가 저장되었습니다';

  @override
  String imageSaveFailedMessage(String error) {
    return '이미지를 저장할 수 없습니다: $error';
  }

  @override
  String get advancedRenameButton => '고급';

  @override
  String get advancedRenameBatchTitle => '일괄 이름 변경';

  @override
  String get advancedRenameRulesTab => '규칙';

  @override
  String advancedRenamePreviewTab(int count) {
    return '미리보기 ($count)';
  }

  @override
  String get advancedRenameSearchReplaceTitle => '찾기 및 바꾸기';

  @override
  String get advancedRenameFindTextLabel => '찾을 텍스트';

  @override
  String get advancedRenameFindTextHint => '일치시킬 텍스트나 패턴 입력...';

  @override
  String get advancedRenameReplaceWithLabel => '바꿀 텍스트';

  @override
  String get advancedRenameReplaceWithHint => '새 텍스트 또는 변수...';

  @override
  String get advancedRenameInsertVariableTooltip => '동적 변수 토큰 삽입';

  @override
  String get advancedRenameDateTimeTokens => '날짜 및 시간 토큰';

  @override
  String advancedRenameStandardDate(String token) {
    return '표준 날짜 ($token)';
  }

  @override
  String advancedRenameYearFourDigit(String token) {
    return '4자리 연도 ($token)';
  }

  @override
  String advancedRenameMonth(String token) {
    return '월 ($token)';
  }

  @override
  String advancedRenameDayOfMonth(String token) {
    return '일 ($token)';
  }

  @override
  String advancedRenameTime(String token) {
    return '시간 ($token)';
  }

  @override
  String get advancedRenameDynamicIdentifiers => '동적 식별자';

  @override
  String advancedRenameUniqueUuid(String token) {
    return '고유 UUID v4 ($token)';
  }

  @override
  String get advancedRenameRandomAlphanumeric => '무작위 영숫자(8자)';

  @override
  String get advancedRenameRandomDigits => '무작위 숫자(6자리)';

  @override
  String get advancedRenameEmbeddedCounter => '내장 카운터';

  @override
  String advancedRenamePaddedCounter(String token) {
    return '자릿수 맞춤 카운터 ($token)';
  }

  @override
  String get advancedRenameRegex => '정규식';

  @override
  String get advancedRenameMatchCase => '대소문자 구분';

  @override
  String get advancedRenameAllOccurrences => '모든 항목';

  @override
  String get advancedRenameScopeFormatting => '범위 및 서식';

  @override
  String get advancedRenameApplyChangesTo => '변경 적용 대상';

  @override
  String get advancedRenameFilename => '파일 이름';

  @override
  String get advancedRenameExtension => '확장자';

  @override
  String get advancedRenameBoth => '둘 다';

  @override
  String get advancedRenameCaseTransformation => '대소문자 변환';

  @override
  String get advancedRenameNoChange => '변경 없음';

  @override
  String get advancedRenameTitleCase => '제목 표기';

  @override
  String get advancedRenameCapitalize => '첫 글자 대문자';

  @override
  String get advancedRenameSequentialCounter => '순차 카운터';

  @override
  String get advancedRenameCounterDescription => '순서대로 번호를 앞이나 뒤에 추가합니다';

  @override
  String get advancedRenameSuffix => '접미사(끝)';

  @override
  String get advancedRenamePrefix => '접두사(시작)';

  @override
  String get advancedRenameStartAt => '시작 값';

  @override
  String get advancedRenameDigits => '자릿수';

  @override
  String get advancedRenameDigitsHint => '예: 2 (01)';

  @override
  String get advancedRenameSeparator => '구분 기호';

  @override
  String get advancedRenameSeparatorHint => '_ 또는 -';

  @override
  String get advancedRenameLivePreview => '실시간 미리보기';

  @override
  String get advancedRenameDeselect => '선택 해제';

  @override
  String get advancedRenameSelectAll => '모두 선택';

  @override
  String get advancedRenameNoFilesSelected => '선택된 파일이 없습니다';

  @override
  String get advancedRenameNameConflictDetected => '이름 충돌이 감지됨';

  @override
  String get advancedRenameCheckPreviewToFix => '수정하려면 미리보기 탭을 확인하세요';

  @override
  String get advancedRenameReadyToRename => '이름 변경 준비 완료';

  @override
  String get advancedRenameErrorsDetected => '오류 감지됨';

  @override
  String advancedRenameApply(int count) {
    return '적용 ($count)';
  }

  @override
  String get advancedRenameNameCollisionWithinBatch => '배치 내 이름 충돌.';

  @override
  String get advancedRenameCollidesWithUnselectedFile => '선택하지 않은 파일과 충돌합니다.';

  @override
  String advancedRenameReadyCount(int valid, int total) {
    return '이름 변경 준비됨 $valid개(전체 $total개)';
  }

  @override
  String advancedRenameReadyOfTotal(int valid, int total) {
    return '$total개 중 $valid개 준비됨';
  }

  @override
  String advancedRenameRenamedItems(int succeeded, int failed) {
    return '$succeeded개 이름 변경됨($failed개 실패).';
  }

  @override
  String advancedRenameSuccessfullyRenamed(int count) {
    return '$count개 항목의 이름을 성공적으로 변경했습니다.';
  }

  @override
  String get advancedRenameMonthsFull =>
      '1월|2월|3월|4월|5월|6월|7월|8월|9월|10월|11월|12월';

  @override
  String get advancedRenameMonthsAbbr =>
      '1월|2월|3월|4월|5월|6월|7월|8월|9월|10월|11월|12월';

  @override
  String get advancedRenameDaysFull => '월요일|화요일|수요일|목요일|금요일|토요일|일요일';

  @override
  String get advancedRenameDaysAbbr => '월|화|수|목|금|토|일';

  @override
  String get advancedRenameResolveConflicts => '적용하기 전에 이름 충돌을 해결하세요';

  @override
  String advancedRenameChangedCount(int changed, int total) {
    return '$total개 중 $changed개';
  }

  @override
  String get automationKeyfilesPimSectionHeader => '키파일 및 PIM';

  @override
  String get automationKeyfilesPimDescription =>
      '자동화 비밀번호와 함께 저장되며 UNLOCK_VAULT에서 같은 방식으로 사용됩니다. 키파일이나 기본값이 아닌 PIM이 필요한 VeraCrypt/LUKS 볼트용입니다.';

  @override
  String get automationSavePimButton => 'PIM 저장';

  @override
  String get automationCameraDescription =>
      '이 볼트에서 자동화가 TAKE_PHOTO / START_RECORDING / STOP_RECORDING / START_AUDIO_RECORDING / STOP_AUDIO_RECORDING를 실행할 수 있게 합니다. 전체 접근에서도 기본값은 꺼짐입니다. 사진 촬영은 화면 표시가 필요 없으므로 별도로 허용해야 합니다.';

  @override
  String get automationOverlayPermissionTitle => '다른 앱 위에 표시';

  @override
  String get automationPimSavedMessage => 'PIM이 저장되었습니다';

  @override
  String get automationActionImportFolderLabel => '폴더 가져오기';

  @override
  String get automationActionExportFolderLabel => '폴더 내보내기';

  @override
  String get automationActionTakePhotoLabel => '사진 촬영';

  @override
  String get automationActionStartAudioRecordingLabel => '오디오 녹음 시작';

  @override
  String get automationActionStopAudioRecordingLabel => '오디오 녹음 중지';

  @override
  String get filePropertiesSectionHeader => '파일 속성';

  @override
  String get fullPathLabel => '전체 경로';

  @override
  String get modifiedLabel => '수정됨';

  @override
  String get vaultLabel => '볼트';

  @override
  String get mediaDimensionsSectionHeader => '미디어 및 크기';

  @override
  String get resolutionLabel => '해상도';

  @override
  String get aspectRatioLabel => '화면 비율';

  @override
  String get formatLabel => '형식';

  @override
  String get exifCameraDataSectionHeader => 'EXIF 및 카메라 데이터';

  @override
  String get cameraLabel => '카메라';

  @override
  String get lensLabel => '렌즈';

  @override
  String get dateTakenLabel => '촬영 날짜';

  @override
  String get shutterSpeedLabel => '셔터 속도';

  @override
  String get apertureLabel => '조리개';

  @override
  String get isoLabel => 'ISO';

  @override
  String get focalLengthLabel => '초점 거리';

  @override
  String get flashLabel => '플래시';

  @override
  String get softwareLabel => '소프트웨어';

  @override
  String get gpsLocationLabel => 'GPS 위치';

  @override
  String get integrityChecksumSectionHeader => '무결성 및 체크섬';

  @override
  String get computingHashMessage => '해시 계산 중…';

  @override
  String get copyDiagnosticsButton => '진단 정보 복사';

  @override
  String get hwAcceleratedBadge => 'HW 가속';

  @override
  String get swDecoderBadge => 'SW 디코더';

  @override
  String get videoDecoderHardwareSection => '비디오 디코더 및 하드웨어';

  @override
  String get decoderNameLabel => '디코더 이름';

  @override
  String get accelerationLabel => '가속';

  @override
  String get hardwareGpuDirect => '하드웨어(GPU 다이렉트)';

  @override
  String get softwareCpuFallback => '소프트웨어(CPU 대체)';

  @override
  String get unknownValue => '알 수 없음';

  @override
  String get framerateLabel => '프레임 속도';

  @override
  String get variableOrUnknown => '가변/알 수 없음';

  @override
  String get videoCodecLabel => '비디오 코덱';

  @override
  String get autoDetected => '자동 감지됨';

  @override
  String get colorFormatLabel => '색상 형식';

  @override
  String get initLatencyLabel => '초기화 지연 시간';

  @override
  String get audioEngineSection => '오디오 엔진';

  @override
  String get audioDecoderLabel => '오디오 디코더';

  @override
  String get audioCodecLabel => '오디오 코덱';

  @override
  String get pipelineHealthSection => '파이프라인 및 상태';

  @override
  String get playbackStateLabel => '재생 상태';

  @override
  String get decryptedBufferLabel => '복호화된 버퍼';

  @override
  String secondsCached(String seconds) {
    return '$seconds초 캐시됨';
  }

  @override
  String get droppedFramesLabel => '드롭된 프레임';

  @override
  String nFrames(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '프레임 $count개',
    );
    return '$_temp0';
  }

  @override
  String get sourceStorageLabel => '원본 저장소';

  @override
  String directJniStreamSource(int volId) {
    return '직접 C++ JNI 스트림(volId=$volId)';
  }

  @override
  String get filesTabLabel => '파일';

  @override
  String get filesPermissionMessage => '기기의 파일을 탐색하려면 접근을 허용하세요.';

  @override
  String get filesEmptyMessage => '이 폴더는 비어 있습니다.';

  @override
  String get filesDeleteFailed => '삭제할 수 없습니다';

  @override
  String get toolHeaderBackupTitle => '헤더 백업';

  @override
  String get toolHeaderBackupSubtitle => '컨테이너 헤더 및 볼트 설정 백업 또는 복원';

  @override
  String get headerBackupModeExport => '백업 저장';

  @override
  String get headerBackupModeRestore => '백업 복원';

  @override
  String get headerBackupPickExportTarget => '백업할 대상을 선택하세요.';

  @override
  String get headerBackupPickRestoreTarget => '백업을 복원할 대상을 선택하세요.';

  @override
  String get headerBackupTargetContainerSubtitle => 'VeraCrypt, LUKS1 또는 LUKS2';

  @override
  String get headerBackupTargetFolderSubtitle =>
      'gocryptfs, CryFS 또는 Cryptomator';

  @override
  String get headerBackupExportInfoBanner =>
      '컨테이너 헤더에는 키 정보가 들어 있습니다. 불량 섹터나 쓰기 실패 등으로 헤더를 잃으면 데이터 영역이 멀쩡해도 복구할 수 없습니다. 폴더 볼트는 루트의 작은 설정 파일에 이 정보를 보관합니다. 백업은 컨테이너와 별도로 보관하세요.';

  @override
  String get headerBackupRestoreInfoBanner =>
      '복원하면 대상의 헤더(또는 설정 파일)가 백업으로 덮어써집니다. 백업이 이 형식에 맞는지 먼저 검증하지만, 올바른 대상을 선택했는지 확인하세요.';

  @override
  String headerBackupUnhealthyExportWarning(String diagnosis) {
    return '이 컨테이너는 정상 상태가 아닙니다($diagnosis). 백업에도 같은 문제가 포함됩니다. 먼저 \"확인 및 복구\"를 실행하거나, 이번이 유일한 기회라면 그대로 백업하세요.';
  }

  @override
  String get headerBackupBackUpAnyway => '그래도 백업';

  @override
  String get headerBackupExportHeader => '헤더 내보내기';

  @override
  String get headerBackupSavedBanner => '백업을 저장했습니다. 컨테이너와 별도로 보관하세요.';

  @override
  String get headerBackupSaveBackupFile => '백업 파일 저장';

  @override
  String get headerBackupPickBackupFile => '백업 파일 선택';

  @override
  String get headerBackupMismatchFolderVaultError =>
      '이 백업은 폴더 볼트용이지만 대상은 컨테이너 파일입니다.';

  @override
  String get headerBackupMismatchContainerFileError =>
      '이 백업은 컨테이너 파일용이지만 대상은 폴더 볼트입니다.';

  @override
  String get headerBackupRestoredSuccess => '헤더가 복원되었습니다.';

  @override
  String get headerBackupRestore => '복원';

  @override
  String headerBackupBackedUpAt(String date) {
    return '백업 일시: $date';
  }

  @override
  String get headerBackupLogIdle => '콘솔 로그 출력이 대기 상태입니다...';

  @override
  String get compositeCreateScreenTitle => '복합 컨테이너 생성';

  @override
  String get compositeProcessingStatus => '처리 중…';

  @override
  String compositeCarrierFilesCountHeader(int count) {
    return '캐리어 파일 ($count)';
  }

  @override
  String get compositeAddCarrierFilesTitle => '캐리어 파일 추가';

  @override
  String get compositeAddCarrierFilesSubtitle => '이미지, 동영상, 오디오 또는 문서 선택';

  @override
  String get compositeBrowseButtonLabel => '찾아보기';

  @override
  String compositeCarrierAllocatableSubtitle(String format, String size) {
    return '$format • 할당 가능: $size';
  }

  @override
  String get compositeCarrierAnalyzingStatus => '분석 중…';

  @override
  String get compositeTotalUsableCapacityHeader => '총 사용 가능 용량';

  @override
  String compositeCapacityDistributedSubtitle(int count) {
    return '$count개 파일에 분산 (512B 섹터 정렬)';
  }

  @override
  String get compositePimFieldLabel => 'PIM (개인 반복 승수)';

  @override
  String get compositeRememberContainerTitle => '이 컨테이너 기억하기';

  @override
  String get compositeRememberContainerSubtitle =>
      '대시보드에 고정하면 이 파일들을 다시 선택하지 않아도 됩니다. 연결된 파일 정보는 이 기기에 암호화되어 저장됩니다.';

  @override
  String get compositeEncryptionAndFilesystemHeader => '암호화 및 파일 시스템';

  @override
  String get compositeEncryptionAlgorithmLabel => '암호화 알고리즘';

  @override
  String get compositeHashAlgorithmLabel => '해시 알고리즘 (KDF)';

  @override
  String get compositeFilesystemTypeLabel => '파일 시스템 종류';

  @override
  String get compositeQuickFormatTitle => '빠른 포맷';

  @override
  String get compositeQuickFormatSubtitle => '캐리어 할당 공간의 0 채우기 건너뛰기';

  @override
  String get compositeCreateContainerButton => '컨테이너 생성';

  @override
  String get compositeCreateSuccessMessage => '복합 컨테이너가 성공적으로 생성되었습니다!';

  @override
  String compositeDefaultContainerName(int count) {
    return '복합 컨테이너 ($count개 파일)';
  }

  @override
  String get compositeAlreadyHaveUnlockPrompt =>
      '이미 복합 컨테이너가 있습니까? 잠금 해제 및 마운트';

  @override
  String compositeBadgeMultipleCarriers(int count) {
    return '복합 ($count개 캐리어)';
  }

  @override
  String get compositeBadgeSingleCarrier => '복합 캐리어 (1개 선택됨)';

  @override
  String get compositeBadgeDefault => '복합 컨테이너';

  @override
  String get compositeSingleCarrierWarningBanner =>
      '복합 캐리어가 감지되었습니다. 잠금 해제에는 모든 캐리어 파일이 필요합니다.';

  @override
  String get compositeCarriersMissingTitle => '복합 캐리어 누락됨';

  @override
  String get compositeCarriersMissingExplanation =>
      '하나 이상의 캐리어 파일이 이동되었거나 접근할 수 없습니다.';

  @override
  String get compositeRelocateCarriersButton => '캐리어 파일 위치 재지정';

  @override
  String get generateStrongPasswordTooltip => '강력한 비밀번호 생성';

  @override
  String get cryfsBlockSizeDefaultLabel => '32 KiB (기본값)';

  @override
  String get hiddenVolumeConfiguredInNextStepNotice =>
      '숨김 볼륨 설정은 다음 단계에서 진행합니다.';

  @override
  String get hiddenVolumeExplanationBanner =>
      '숨김 볼륨은 외부 볼륨의 여유 공간에 만들어집니다. 비밀번호와 키파일은 외부 볼륨과 반드시 달라야 합니다.';

  @override
  String get hiddenVolumeCredentialsSectionHeader => '숨겨진 볼륨 자격 증명';

  @override
  String get hiddenVolumeSizeAndFormatSectionHeader => '숨겨진 볼륨 크기 및 포맷';

  @override
  String get shareSheetIntegrationTitle => '공유 시트 통합';

  @override
  String get shareSheetIntegrationSubtitle =>
      '다른 앱에서 Android 공유 메뉴를 통해 볼트로 파일을 공유할 수 있게 합니다.';

  @override
  String get shareSheetIntegrationUpdateErrorMessage =>
      '공유 시트 통합을 업데이트할 수 없습니다.';

  @override
  String get autoLockOnShareImportTitle => '공유 파일 가져온 후 자동 잠금';

  @override
  String get autoLockOnShareImportSubtitle =>
      '공유된 파일을 가져오기 위해서만 잠금 해제한 볼트를 다시 잠급니다';

  @override
  String get shareImportExpiredMessage => '가져올 항목이 없습니다. 공유 요청이 만료되었습니다.';

  @override
  String get sharedFileDefaultDisplayName => '공유된 파일';

  @override
  String importingSharedFilesMessage(int count, String destination) {
    return '$count개 파일을 $destination(으)로 가져오는 중';
  }

  @override
  String sharedFileSavedMessage(int count, String destination) {
    return '$count개 파일을 $destination에 저장했습니다';
  }

  @override
  String get sharedFileSaveFailedMessage => '공유된 파일을 저장하지 못했습니다.';

  @override
  String get saveToVaultTitle => '볼트에 저장';

  @override
  String get noVaultsAvailableAddFromDashboardPrompt =>
      '아직 볼트가 없습니다. 대시보드에서 먼저 추가하세요.';

  @override
  String get vaultStatusUnlocked => '잠금 해제됨';

  @override
  String get vaultStatusLocked => '잠김';

  @override
  String get compositeCarrierGrowthSectionHeader => '은폐성 및 용량';

  @override
  String get compositeCarrierGrowthSliderTitle => '캐리어 파일 크기 증가';

  @override
  String compositeCarrierGrowthPercentLabel(int percent) {
    return '파일당 +$percent%';
  }

  @override
  String get compositeCarrierGrowthUltraStealthDesc =>
      '최대 은폐 (~5%): 파일 크기가 거의 증가하지 않습니다. 카메라 센서의 자연스러운 편차와 구별할 수 없습니다.';

  @override
  String get compositeCarrierGrowthRecommendedDesc =>
      '권장 (~10%): 은폐성과 유용한 보관소 용량 간의 균형을 맞춥니다.';

  @override
  String get compositeCarrierGrowthHighCapacityDesc =>
      '대용량 (~20%+): 보관소 공간을 극대화하지만, 캐리어 파일 크기가 눈에 띄게 증가합니다.';

  @override
  String get emergencyPanicTitle => '비상 패닉 및 강요 대응';

  @override
  String get emergencyPanicSubtitle => '패닉 트리거, 빠른 설정 타일, PanicKit 및 강요 해제';

  @override
  String get sectionPanicTiers => '패닉 초기화 레벨';

  @override
  String get panicTierSessionLabel => '레벨 1: 세션 초기화';

  @override
  String get panicTierSessionSubtitle => '볼트 마운트 해제, 메모리 초기화, 저장된 비밀번호 삭제';

  @override
  String get panicTierCredentialLabel => '레벨 2: 자격 증명 초기화';

  @override
  String get panicTierCredentialSubtitle =>
      '볼트 목록 삭제, 마스터 잠금과 설정 초기화, Keystore 삭제';

  @override
  String get panicTierNuclearLabel => '레벨 3: 완전 삭제 (Nuclear Wipe)';

  @override
  String get panicTierNuclearSubtitle => '앱 저장소 전체를 0으로 덮어쓰고 파쇄한 뒤 제거를 요청합니다';

  @override
  String get panicQuickTileTitle => '빠른 설정 타일';

  @override
  String get panicQuickTileSubtitle => '설정된 패닉 레벨을 즉시 실행하는 빠른 설정 타일 활성화';

  @override
  String get triggerPanicNowTitle => '지금 패닉 실행';

  @override
  String get triggerPanicNowSubtitle => '설정된 패닉 초기화 레벨을 즉시 실행합니다';

  @override
  String get triggerPanicConfirmTitle => '비상 패닉을 실행하시겠습니까?';

  @override
  String triggerPanicConfirmMessage(String tier) {
    return '$tier을(를) 즉시 실행합니다. 이 단계에 따라 열린 컨테이너와 자격 증명이 삭제됩니다.';
  }

  @override
  String get triggerPanicButton => '패닉 실행';

  @override
  String get sectionPanicBootTrigger => '재부팅 시 삭제';

  @override
  String get panicBootTriggerLevelLabel => '재부팅 시 실행할 레벨';

  @override
  String get panicBootTriggerArmTitle => '다음 부팅을 위해 가동';

  @override
  String panicBootTriggerArmedSubtitle(Object tier) {
    return '활성화됨 — 다음 부팅 시 $tier이(가) 실행된 후 해제됩니다';
  }

  @override
  String get panicBootTriggerDisarmedSubtitle => '꺼짐 — 기기가 정상적으로 재부팅됩니다';

  @override
  String get panicBootTriggerConfirmTitle => '재부팅 시 초기화를 가동할까요?';

  @override
  String panicBootTriggerConfirmMessage(Object tier) {
    return '다음 부팅 시(일반 재시작이나 자동 업데이트 포함) 앱을 열기 전에 $tier이(가) 자동으로 실행됩니다. 한 번 실행된 후 해제됩니다.';
  }

  @override
  String get panicBootTriggerArmButton => '가동';

  @override
  String get panicBootTriggerArmedSuccessMessage => '부팅 트리거 가동됨';

  @override
  String get panicBootTriggerDisarmedSuccessMessage => '부팅 트리거 해제됨';

  @override
  String get sectionPanicKit => 'PanicKit 응답기';

  @override
  String get panicKitEnableSubtitle =>
      '페어링된 패닉 앱(예: Ripple, Wasted)이 패닉을 실행하도록 허용';

  @override
  String get panicKitEnforcePairingTitle => '앱 페어링 강제 적용';

  @override
  String get panicKitEnforcePairingSubtitle =>
      '트리거할 때마다 패키지 ID와 인증서 SHA-256 다이제스트를 확인합니다';

  @override
  String get panicKitPairedAppLabel => '페어링된 트리거 앱';

  @override
  String get panicKitNoAppPaired => '페어링된 트리거 앱 없음';

  @override
  String get panicKitUnpairButton => '페어링 해제';

  @override
  String get panicKitUnpairSuccess => 'PanicKit 트리거 페어링이 해제되었습니다';

  @override
  String get sectionDuressUnlock => '마스터 잠금 강요 해제';

  @override
  String get duressPasswordTitle => '강요 비밀번호';

  @override
  String get duressPasswordConfiguredSubtitle =>
      '활성 — 잠금 화면에서 이 비밀번호를 입력하면 강요 액션이 실행됩니다';

  @override
  String get duressPasswordNotConfiguredSubtitle =>
      '잠금 화면에서 비상 액션을 실행할 별도의 비밀번호 입력';

  @override
  String get removeDuressPasswordButton => '강요 비밀번호 삭제';

  @override
  String get duressPasswordSetSuccess => '강요 비밀번호가 설정되었습니다';

  @override
  String get duressPasswordRemovedSuccess => '강요 비밀번호가 삭제되었습니다';

  @override
  String get duressPinConfiguredTitle => '강요 PIN';

  @override
  String get duressPinConfiguredSubtitle =>
      '활성 — 키패드에서 이 PIN을 입력하면 강요 액션이 실행됩니다';

  @override
  String get duressPinNotConfiguredSubtitle => '키패드에서 비상 액션을 실행할 별도의 PIN 입력';

  @override
  String get removeDuressPinButton => '강요 PIN 삭제';

  @override
  String get duressPinSetSuccess => '강요 PIN이 설정되었습니다';

  @override
  String get duressPinRemovedSuccess => '강요 PIN이 삭제되었습니다';

  @override
  String get duressPatternTitle => '강요 패턴';

  @override
  String get duressPatternConfiguredSubtitle => '활성 — 이 패턴을 그리면 강요 액션이 실행됩니다';

  @override
  String get duressPatternNotConfiguredSubtitle =>
      '잠금 화면에서 비상 액션을 실행할 별도의 패턴 그리기';

  @override
  String get removeDuressPatternButton => '강요 패턴 삭제';

  @override
  String get duressPatternSetSuccess => '강요 패턴이 설정되었습니다';

  @override
  String get duressPatternRemovedSuccess => '강요 패턴이 삭제되었습니다';

  @override
  String get duressMatchesMasterPasswordError =>
      '듀레스 비밀번호는 마스터 비밀번호와 일치할 수 없습니다';

  @override
  String get duressMatchesMasterPinError => '마스터 PIN과 일치할 수 없습니다';

  @override
  String get duressMatchesMasterPatternError => '마스터 패턴과 일치할 수 없습니다';

  @override
  String get masterMatchesDuressPasswordError =>
      '마스터 비밀번호는 듀레스 비밀번호와 일치할 수 없습니다';

  @override
  String get masterMatchesDuressPinError => '듀레스 PIN과 일치할 수 없습니다';

  @override
  String get masterMatchesDuressPatternError => '듀레스 패턴과 일치할 수 없습니다';

  @override
  String get toolCompositeContainerTitle => '복합 컨테이너';

  @override
  String get toolCompositeContainerSubtitle =>
      '여러 미디어 파일에 걸쳐 암호화된 보관함을 분산 삽입 및 마운트';

  @override
  String get compositePasswordChangeNotSupportedMessage =>
      '복합 컨테이너는 비밀번호 변경을 지원하지 않습니다';

  @override
  String get compositeNoCarrierFilesFoundError => '복합 컨테이너용 캐리어 파일을 찾을 수 없습니다';

  @override
  String get compositeIncorrectCredentialsOrCarrierMismatchError =>
      '인증 정보가 올바르지 않거나 캐리어 파일 세트가 일치하지 않습니다';

  @override
  String get incorrectCredentialsOrInvalidContainer =>
      '인증 정보가 올바르지 않거나 유효하지 않은 컨테이너입니다';

  @override
  String get repairTargetFolderVaultOption => '폴더 보관함';

  @override
  String get repairTargetFolderVaultSubtitle =>
      'gocryptfs, CryFS 또는 Cryptomator';

  @override
  String get repairFolderVaultHealthyDeepScan =>
      '문제가 발견되지 않았습니다 -- 모든 파일의 내용이 검증되었습니다.';

  @override
  String get repairFolderVaultHealthyStructureOnly =>
      '구조상 문제가 없습니다. 파일 내용까지 검증하려면 비밀번호로 정밀 검사를 실행하세요.';

  @override
  String repairFolderVaultIssuesCount(num count) {
    return '$count개의 문제 발견';
  }

  @override
  String get repairFolderVaultStructureOnlySuffix =>
      ' (구조만 확인됨 -- 전체 내용 검사를 위해 정밀 검사를 실행하세요)';

  @override
  String get repairDeepScanWithPasswordButton => '비밀번호로 정밀 검사';

  @override
  String repairFolderVaultSummary(
    Object fixed,
    Object recovered,
    Object removed,
  ) {
    return '복구 요약: $fixed개 수정됨, $recovered개 /LOST+FOUND에 복구됨, $removed개 정리됨.';
  }

  @override
  String get repairAndRecoverVaultButton => '보관함 복구 및 복원';

  @override
  String get repairScanAgainButton => '다시 검사';

  @override
  String panicPurgeCompletedMessage(Object count) {
    return '긴급 제거 완료 ($count개 잠김).';
  }

  @override
  String get usbPermissionRequiredError => 'USB 권한이 필요합니다';

  @override
  String get logcatScrollToBottomTooltip => '맨 아래로 스크롤';

  @override
  String logcatLinesCount(num count) {
    return '$count줄';
  }

  @override
  String get compositeSpaceTooSmallError => '할당 가능한 공간이 너무 작습니다 (최소 300KB 필요)';

  @override
  String get compositeInitializingStatusMessage => '복합 VeraCrypt 볼륨 초기화 중…';

  @override
  String get compositeCreationFailedError => '복합 컨테이너 생성 실패';

  @override
  String get compositeSelectCarriersFirstError => '캐리어 파일을 먼저 선택하세요';

  @override
  String get compositePasswordOrKeyfileRequiredError => '비밀번호 또는 키 파일이 필요합니다';

  @override
  String get compositeMountingStatusMessage => '복합 볼륨 마운트 중…';

  @override
  String get compositeAuthFailedOrCarrierMismatchError =>
      '인증 실패 또는 캐리어 파일 세트 불일치';

  @override
  String get layoutModeColumnedList => '열 목록';

  @override
  String get longFileNameDisplayLabel => '긴 파일 이름 표시';

  @override
  String get longFileNameEllipsizeStartLabel => '앞부분 생략';

  @override
  String get longFileNameEllipsizeStartDesc =>
      '긴 이름의 앞부분을 줄입니다. 끝부분과 확장자는 계속 보입니다.';

  @override
  String get longFileNameEllipsizeMiddleLabel => '가운데 생략';

  @override
  String get longFileNameEllipsizeMiddleDesc =>
      '긴 이름의 가운데를 줄입니다. 앞부분과 확장자는 계속 보입니다.';

  @override
  String get longFileNameEllipsizeEndLabel => '끝부분 생략';

  @override
  String get longFileNameEllipsizeEndDesc => '긴 이름의 끝부분을 줄입니다. 앞부분은 계속 보입니다.';

  @override
  String get longFileNameMarqueeLabel => '스크롤 (마키)';

  @override
  String get longFileNameMarqueeDesc => '전체 이름을 좌우로 스크롤합니다.';

  @override
  String get showItemActionsMenuLabel => '항목 더보기(3개 점) 메뉴 표시';

  @override
  String get showItemActionsMenuDesc => '목록, 그리드, 메이슨리 보기에서 파일과 폴더에 점 3개 메뉴 표시';

  @override
  String get gridAspectRatioLabel => '그리드 가로세로 비율';

  @override
  String get gridAspectSquareLabel => '1:1 (정사각형)';

  @override
  String get gridAspectLandscapeLabel => '16:9 (가로)';

  @override
  String get gridAspectPortraitLabel => '9:16 (세로)';

  @override
  String get autoHideAppBarLabel => '스크롤 시 앱 바 자동 숨김';

  @override
  String get autoHideAppBarDesc => '아래로 스크롤할 때 상단 바 숨기기';

  @override
  String get autoHideToolbarLabel => '스크롤 시 도구 모음 자동 숨기기';

  @override
  String get autoHideToolbarDesc => '아래로 스크롤할 때 하단 도구 모음 숨기기';

  @override
  String get autoHideBreadcrumbBarLabel => '스크롤 시 경로 표시줄 자동 숨기기';

  @override
  String get autoHideBreadcrumbBarDesc => '아래로 스크롤할 때 경로 표시줄 숨기기';

  @override
  String get useFabForToolbarLabel => '도구 모음에 플로팅 버튼 사용';

  @override
  String get useFabForToolbarDesc => '하단 바를 플로팅 버튼으로 대체';

  @override
  String get bottomSelectionBarLabel => '선택 표시줄을 하단에 표시';

  @override
  String get bottomSelectionBarDesc => '선택 도구 모음을 상단 대신 하단에 표시';

  @override
  String get clipboardFabTapToPaste => '탭하여 붙여넣기, 길게 눌러 세부정보';

  @override
  String get storageLocationsTitle => '저장소 위치';

  @override
  String get addStorageLocationTitle => '저장소 위치 추가';

  @override
  String get renameStorageLocationTitle => '위치 이름 변경';

  @override
  String get removeStorageLocationTitle => '위치 제거';

  @override
  String removeStorageLocationConfirm(String name) {
    return '저장소 위치에서 \"$name\"을(를) 제거할까요? 파일은 삭제되지 않습니다.';
  }

  @override
  String get storageLocationSelfReferenceError =>
      '앱 자체의 볼트 저장소이므로 외부 위치로 추가할 수 없습니다. 볼트 목록에서 여세요.';

  @override
  String get internalStorageSubtitle => '내부 저장소';

  @override
  String get mediaViewerActionPlayPause => '재생 / 일시 정지';

  @override
  String get mediaViewerActionPlaybackMode => '재생 모드';

  @override
  String get mediaViewerActionBookmark => '북마크';

  @override
  String get mediaViewerActionDiagnostics => '진단';

  @override
  String get mediaViewerCustomizeControls => '컨트롤 사용자 정의...';

  @override
  String get mediaPlayerControlsTitle => '미디어 플레이어 컨트롤';

  @override
  String get resumePlaybackTitle => '재생 이어보기';

  @override
  String get resumePlaybackAskEveryTime => '매번 묻기';

  @override
  String get resumePlaybackNever => '안 함';

  @override
  String get resumePlaybackAlways => '항상';

  @override
  String get resumePlaybackPromptTitle => '이어서 재생하시겠습니까?';

  @override
  String resumePlaybackPromptMessage(String position) {
    return '$position부터 계속하시겠습니까?';
  }

  @override
  String get resumePlaybackStartOver => '처음부터';

  @override
  String get resumePlaybackResume => '이어보기';

  @override
  String get pictureInPictureTitle => '자동 화면 속 화면';

  @override
  String get pictureInPictureAction => '화면 속 화면';

  @override
  String get mediaViewerActionLockControls => '컨트롤 잠금';

  @override
  String get mediaViewerHoldToUnlock => '길게 눌러 잠금 해제';

  @override
  String get keepAudioPlayingTitle => '닫은 후에도 오디오 계속 재생';

  @override
  String get mediaControlsResetSuccess => '미디어 컨트롤을 기본값으로 초기화했습니다';

  @override
  String get playbackAndDisplayHeader => '재생 및 디스플레이';

  @override
  String get showProgressBarTitle => '진행률 표시줄(스크러버) 표시';

  @override
  String get scrubPreviewStyleTitle => '탐색 미리보기 스타일';

  @override
  String get scrubPreviewMiniBoxLabel => '미니 박스';

  @override
  String get scrubPreviewMiniBoxDesc => '진행률 표시줄 위에 작은 썸네일 표시';

  @override
  String get scrubPreviewFullscreenLabel => '전체 화면';

  @override
  String get scrubPreviewFullscreenDesc =>
      '진행률 표시줄을 드래그하는 동안 큰 프레임이 화면을 가득 채웁니다';

  @override
  String get showTransportControlsOnPhotosTitle => '사진에 탐색 컨트롤 표시';

  @override
  String get statusBadgeTitle => '상태 배지';

  @override
  String get statusBadgeSubtitle => '슬라이드쇼가 재생되는 동안 카운트다운 표시';

  @override
  String get topBarActionsHeader => '상단 표시줄 작업';

  @override
  String get topBarActionsEmptyHint => '상단 표시줄에 고정하려면 작업을 여기로 드래그하세요';

  @override
  String get bottomDockActionsHeader => '하단 도크 작업';

  @override
  String get bottomDockActionsEmptyHint => '하단 도크에 고정하려면 작업을 여기로 드래그하세요';

  @override
  String get moreMenuActionsHeader => '더보기 메뉴(•••) 작업';

  @override
  String get moreMenuActionsEmptyHint => '상단 표시줄 드롭다운 메뉴용 작업을 여기로 드래그하세요';

  @override
  String get advancedSettingsActionsHeader => '고급 설정 작업(더보기)';

  @override
  String get advancedSettingsActionsEmptyHint => '고급 설정 시트용 작업을 여기로 드래그하세요';

  @override
  String get moveToAdvancedSettingsTooltip => '고급 설정으로 이동';

  @override
  String get vaultsSectionTitle => '보관함';

  @override
  String get lockVaultTooltip => '보관함 잠금';

  @override
  String get lockAllVaultsTitle => '모두 잠그기';

  @override
  String get contentsLabel => '콘텐츠';

  @override
  String get totalSizeLabel => '총 크기';

  @override
  String folderItemCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개 항목',
      zero: '비어 있음',
    );
    return '$_temp0';
  }

  @override
  String get calculatingFolderStats => '계산 중…';

  @override
  String get videoGesturesHeader => '동영상 제스처 및 줌';

  @override
  String get swipeToSeekTitle => '스와이프하여 탐색';

  @override
  String get swipeToDismissTitle => '스와이프하여 닫기';

  @override
  String get edgeSwipeBrightnessTitle => '밝기 조절 스와이프 제스처';

  @override
  String get edgeSwipeBrightnessSubtitle => '화면 왼쪽 가장자리를 스와이프하여 밝기를 조절합니다';

  @override
  String get edgeSwipeVolumeTitle => '볼륨 조절 스와이프 제스처';

  @override
  String get edgeSwipeVolumeSubtitle => '화면 오른쪽 가장자리를 스와이프하여 볼륨을 조절합니다';

  @override
  String get edgeSwipeHudTitle => '제스처 표시기 표시';

  @override
  String get edgeSwipeWidthTitle => '가장자리 영역 너비';

  @override
  String get pinchZoomOutTitle => '축소 허용';

  @override
  String get minZoomTitle => '최소 줌 배율';

  @override
  String get holdSpeedMultiplierTitle => '길게 눌러 빨리감기 속도';

  @override
  String get defaultAspectRatioTitle => '기본 화면 비율';

  @override
  String get aspectRatioModeLabel => '화면 비율';

  @override
  String get aspectRatioBestFit => '최적 맞춤';

  @override
  String get aspectRatioFill => '화면 채우기';

  @override
  String get aspectRatio16x9 => '16:9';

  @override
  String get aspectRatio4x3 => '4:3';

  @override
  String get aspectRatioCentre => '가운데 정렬';

  @override
  String get autoSyncMenuAction => '자동 동기화…';

  @override
  String get autoSyncSheetTitle => '자동 동기화';

  @override
  String get autoSyncSheetIntro =>
      '이 폴더와 다른 폴더를 동기화된 상태로 유지합니다. 양쪽에서 변경된 파일은 다르게 설정하지 않는 한 두 버전을 모두 보관합니다.';

  @override
  String get autoSyncTargetSection => '동기화 대상';

  @override
  String get autoSyncChooseFolder => '폴더 선택';

  @override
  String get autoSyncTargetNotSetHere =>
      '이 규칙은 다른 기기에서 설정되었습니다. 여기서 사용할 폴더를 선택하세요.';

  @override
  String get autoSyncPickerSideLabel => '동기화 대상';

  @override
  String get autoSyncDirectionSection => '방향';

  @override
  String get autoSyncDirectionTwoWay => '양방향';

  @override
  String get autoSyncDirectionTwoWayHint => '어느 한쪽의 변경 사항이 다른 쪽으로 복사됩니다.';

  @override
  String get autoSyncDirectionVaultToTarget => '볼트에서 폴더로';

  @override
  String get autoSyncDirectionVaultToTargetHint =>
      '백업: 폴더가 볼트를 따라갑니다. 폴더에서 변경한 내용은 다시 복사되지 않습니다.';

  @override
  String get autoSyncDirectionTargetToVault => '폴더에서 볼트로';

  @override
  String get autoSyncDirectionTargetToVaultHint =>
      '가져오기: 볼트가 폴더를 따라갑니다. 볼트에서 변경한 내용은 다시 복사되지 않습니다.';

  @override
  String get autoSyncConflictSection => '양쪽에서 파일이 변경된 경우';

  @override
  String get autoSyncConflictKeepBoth => '두 버전 모두 유지';

  @override
  String get autoSyncConflictKeepBothHint => '다른 버전은 이름이 바뀐 사본으로 양쪽에 보존됩니다.';

  @override
  String get autoSyncConflictKeepNewer => '최신 버전 유지';

  @override
  String get autoSyncConflictKeepNewerHint => '어느 쪽이 더 최신인지 알 수 없으면 둘 다 유지합니다.';

  @override
  String get autoSyncConflictVaultWins => '볼트 버전 우선';

  @override
  String get autoSyncConflictVaultWinsHint => '폴더의 버전이 대체됩니다.';

  @override
  String get autoSyncConflictTargetWins => '폴더 버전 우선';

  @override
  String get autoSyncConflictTargetWinsHint => '볼트의 버전이 대체됩니다.';

  @override
  String get autoSyncOptionsSection => '옵션';

  @override
  String get autoSyncOnUnlockTitle => '볼트 잠금 해제 시 동기화';

  @override
  String get autoSyncLiveTitle => '잠금 해제 중 동기화 유지';

  @override
  String get autoSyncLiveSubtitle =>
      '볼트가 열려 있는 동안 주기적으로 변경 사항을 확인합니다. 모든 변경이 즉시 감지되지는 않습니다.';

  @override
  String get autoSyncDeleteTitle => '삭제도 함께 반영';

  @override
  String get autoSyncDeleteSubtitle =>
      '한쪽에서 파일을 삭제하면 다른 쪽에서도 삭제됩니다. 폴더가 예기치 않게 비어 보이면 삭제가 일시 중지됩니다.';

  @override
  String get autoSyncDeleteSourceAfterImportTitle => '가져온 후 원본 파일 삭제';

  @override
  String get autoSyncDeleteSourceAfterImportSubtitle =>
      '폴더 → 볼트 동기화에서만 적용됩니다. 볼트 복사본이 확정되고 SHA-256이 일치하면 원본 파일을 삭제합니다.';

  @override
  String get autoSyncIgnoreLabel => '다음과 일치하는 파일 및 폴더 건너뛰기';

  @override
  String get autoSyncIgnoreHelper =>
      '한 줄에 패턴 하나씩 입력합니다. *.tmp는 어디서나 이름과 일치하고, node_modules는 어디에 있든 해당 폴더를 건너뛰며, Projects/old는 동기화 루트 기준 해당 경로를 건너뜁니다.';

  @override
  String get autoSyncNeverSynced => '아직 동기화되지 않음';

  @override
  String autoSyncLastSynced(String time) {
    return '마지막 동기화: $time';
  }

  @override
  String autoSyncReportSummary(int copied, int deleted, int kept) {
    return '복사 $copied개 · 삭제 $deleted개 · 충돌 보존 $kept개';
  }

  @override
  String autoSyncReportFailed(int count) {
    return '동기화하지 못한 파일: $count';
  }

  @override
  String get autoSyncReportDeletionsPaused =>
      '삭제를 일시 중지했습니다. 폴더가 예기치 않게 비어 보였거나 삭제할 파일이 너무 많았습니다.';

  @override
  String get autoSyncReportIncomplete => '폴더의 일부를 읽을 수 없어 해당 파일은 그대로 두었습니다.';

  @override
  String get autoSyncSyncNow => '지금 동기화';

  @override
  String get autoSyncRemove => '자동 동기화 제거';

  @override
  String get autoSyncRemoveTitle => '자동 동기화를 제거할까요?';

  @override
  String get autoSyncRemoveMessage => '이 폴더의 동기화가 중지됩니다. 두 폴더의 파일은 그대로 유지됩니다.';

  @override
  String get autoSyncSaved => '자동 동기화가 저장되었습니다';

  @override
  String get autoSyncStarted => '동기화를 시작했습니다';

  @override
  String get autoSyncRemoved => '자동 동기화가 제거되었습니다';

  @override
  String get autoSyncSaveFailed => '자동 동기화 설정을 저장할 수 없습니다';

  @override
  String get autoSyncUnavailable => '지금은 이 볼트에서 동기화를 사용할 수 없습니다.';

  @override
  String get autoSyncProblemNoTarget => '동기화할 폴더를 선택하세요.';

  @override
  String get autoSyncProblemOverlapsTarget =>
      '동기화 폴더는 이 폴더 안에 있거나 이 폴더를 포함할 수 없습니다.';

  @override
  String get autoSyncProblemOverlapsOtherRule =>
      '이 폴더 또는 상위·하위 폴더에 이미 자동 동기화가 설정되어 있습니다.';

  @override
  String get autoSyncProblemTargetIsVault =>
      '이 폴더에는 볼트의 암호화된 데이터가 들어 있습니다. 해당 볼트의 잠금을 해제하고 볼트 목록에서 선택하세요.';

  @override
  String get autoSyncReadOnlyNotice => '이 볼트는 읽기 전용이므로 자동 동기화를 저장할 수 없습니다.';

  @override
  String get autoSyncConfigUnreadable => '이 볼트의 자동 동기화 설정을 읽을 수 없습니다.';

  @override
  String autoSyncBannerRunning(String target, int done, int total) {
    return '$target과(와) 동기화 중 · $done/$total';
  }

  @override
  String get autoSyncBannerAttention =>
      '일부 폴더가 완전히 동기화되지 않았습니다. 자세한 내용은 해당 폴더의 자동 동기화 설정을 확인하세요.';

  @override
  String autoSyncAttentionOne(String folder) {
    return '$folder: 완전히 동기화되지 않음';
  }

  @override
  String autoSyncAttentionMany(int count) {
    return '완전히 동기화되지 않은 폴더: $count';
  }

  @override
  String get autoSyncReviewAction => '검토';

  @override
  String get autoSyncNotificationTitle => '폴더 동기화 중';

  @override
  String autoSyncNotificationProgress(int done, int total) {
    return '$done/$total개 파일';
  }

  @override
  String get quickCaptureSettingsTitle => '빠른 캡처';

  @override
  String get quickCaptureSettingsSubtitle =>
      '볼트로 바로 캡처하기 위한 빠른 설정 타일 및 홈 화면 바로가기';

  @override
  String get quickCaptureTileToggleSubtitle =>
      '빠른 설정에서 PIN이나 패턴 입력 없이 바로 카메라를 엽니다. 저장하기 전에 볼트를 선택하고 잠금 해제해야 합니다.';

  @override
  String get quickCaptureAddShortcutTitle => '홈 화면에 추가';

  @override
  String get quickCaptureAddShortcutSubtitle =>
      '런처가 지원하는 경우 빠른 캡처 아이콘을 홈 화면에 고정합니다';

  @override
  String get quickCaptureShortcutRequestedMessage => '요청됨 — 홈 화면을 확인하세요';

  @override
  String get quickCaptureShortcutUnsupportedMessage => '런처가 바로가기 고정을 지원하지 않습니다';

  @override
  String quickCaptureSavedToast(String name, String destination) {
    return '$name을(를) $destination에 저장했습니다';
  }

  @override
  String get appLockBehaviorTitle => '앱 잠금 동작';

  @override
  String get lockAppOnScreenOffTitle => '화면이 꺼질 때 앱 잠금';

  @override
  String get lockAppOnScreenOffSubtitle => '화면이 꺼지는 즉시 잠금 화면을 표시합니다';

  @override
  String get settingsHubStorageSubtitle => '저장소 접근, 백그라운드 서비스 및 공유 메뉴';

  @override
  String get settingsHubFileHandlingSubtitle => '자동 열기, 섬네일 및 파일 연결';

  @override
  String get settingsHubAdvancedSubtitle => '설정 백업, 디버그 로그 및 로그캣';

  @override
  String get toolPasswordInterchangeTitle => '비밀번호 가져오기 / 내보내기';

  @override
  String get toolPasswordInterchangeSubtitle =>
      'KeePass, Bitwarden 및 기타 비밀번호 관리자와 로그인, 카드, 메모를 주고받기';

  @override
  String get toolsSectionPasswordManager => '비밀번호 관리자';

  @override
  String get passwordInterchangeExportTab => '내보내기';

  @override
  String get passwordInterchangeImportTab => '가져오기';

  @override
  String get passwordInterchangeSourceHeader => '보낼 위치';

  @override
  String get passwordInterchangeChooseFolder => '보관함 폴더 선택';

  @override
  String get passwordInterchangeIncludeSubfolders => '하위 폴더 포함';

  @override
  String get passwordInterchangeFormatLabel => '파일 형식';

  @override
  String get passwordInterchangeConfirmPassword => '비밀번호 확인';

  @override
  String get passwordInterchangePasswordsDontMatch => '비밀번호가 일치하지 않습니다';

  @override
  String get passwordInterchangeRunExport => '내보내기';

  @override
  String passwordInterchangeExportReady(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개 항목 내보내기 준비 완료',
      one: '1개 항목 내보내기 준비 완료',
    );
    return '$_temp0';
  }

  @override
  String get passwordInterchangeSaveToDevice => '기기에 저장…';

  @override
  String get passwordInterchangeSaved => '저장되었습니다.';

  @override
  String get passwordInterchangeFileHeader => '파일';

  @override
  String get passwordInterchangeChooseFile => '파일 선택…';

  @override
  String get passwordInterchangeReadFile => '파일 읽기';

  @override
  String passwordInterchangeFoundItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개 항목 발견',
      one: '1개 항목 발견',
    );
    return '$_temp0';
  }

  @override
  String get passwordInterchangeSelectAll => '모두 선택';

  @override
  String get passwordInterchangeSelectNone => '선택 해제';

  @override
  String passwordInterchangeWarningsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개 행을 읽을 수 없습니다',
      one: '1개 행을 읽을 수 없습니다',
    );
    return '$_temp0';
  }

  @override
  String get passwordInterchangeDestinationHeader => '저장 위치';

  @override
  String get passwordInterchangeMirrorFolders => '폴더 재구성';

  @override
  String passwordInterchangeRunImport(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개 항목 가져오기',
      one: '1개 항목 가져오기',
    );
    return '$_temp0';
  }

  @override
  String passwordInterchangeImportedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개 항목을 가져왔습니다',
      one: '1개 항목을 가져왔습니다',
    );
    return '$_temp0';
  }

  @override
  String passwordInterchangeSkippedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개 항목을 건너뛰었습니다',
      one: '1개 항목을 건너뛰었습니다',
    );
    return '$_temp0';
  }

  @override
  String autoLockIndicatorLocksAfter(String duration) {
    return '비활동 잠금: $duration';
  }

  @override
  String autoLockIndicatorLocksAfterTooltip(String duration) {
    return '$duration 동안 활동이 없으면 잠김 (사용 중에는 초기화됨)';
  }

  @override
  String get badgeExperimental => '실험적';

  @override
  String get createCompositeHintPrompt => '볼트 조각을 일반 파일에 첨부하여 숨기시겠습니까?';

  @override
  String get createCompositeHintAction => '복합 볼륨 마법사 열기';

  @override
  String get plainDiskImageNotice => '암호화되지 않은 디스크 이미지입니다. 마운트에 비밀번호가 필요 없습니다.';

  @override
  String storageLocationUnavailable(String name) {
    return '저장 위치 \"$name\"을(를) 사용할 수 없거나 연결이 끊어졌습니다.';
  }

  @override
  String get fieldIssuer => '발급자';

  @override
  String get fieldAuthenticatorAccount => '계정';

  @override
  String get fieldSecretKey => '비밀 키';

  @override
  String get fieldTotpAlgorithm => '알고리즘 (기본값: SHA1)';

  @override
  String get fieldTotpDigits => '자릿수 (기본값: 6)';

  @override
  String get fieldTotpPeriod => '새로고침 간격, 초 (기본값: 30)';

  @override
  String get authenticatorScreenTitle => '인증기';

  @override
  String get authenticatorEmptyStateTitle => '아직 인증기 코드가 없습니다';

  @override
  String get authenticatorEmptyStateMessage =>
      '잠금 해제된 볼트에서 비밀번호 항목에 TOTP 시크릿을 추가하거나 인증기 항목을 만들면 여기에 실시간 코드가 표시됩니다.';

  @override
  String get authenticatorNoVaultsUnlockedMessage =>
      '금고를 잠금 해제하면 항목과 코드가 여기에 표시됩니다.';

  @override
  String get authenticatorCodeLabel => '코드';

  @override
  String get authenticatorInvalidSecretError => '잘못된 비밀값';

  @override
  String get authenticatorAddButtonTooltip => '인증기 추가';

  @override
  String get authenticatorChooseVaultTitle => '보관함 선택';

  @override
  String get authenticatorOpenItemTooltip => '항목 열기';

  @override
  String get authenticatorNextCodeLabel => '다음 코드';

  @override
  String get authenticatorNextCodePrefix => '다음';

  @override
  String get authenticatorCopyNextCodeTooltip => '다음 코드 복사';

  @override
  String get authenticatorSettingsTitle => '보안 항목 설정';

  @override
  String get authenticatorEnableTitle => '보안 항목 사용';

  @override
  String get authenticatorEnableSubtitle => '열린 금고에서 보안 항목과 2FA 코드 검색';

  @override
  String get authenticatorShowCodesTitle => '인증 코드 표시';

  @override
  String get authenticatorShowCodesSubtitle => '개인정보 보호를 위해 마스킹하는 대신 숫자를 표시';

  @override
  String get authenticatorSearchPlacementLabel => '검색창 위치';

  @override
  String get authenticatorPlacementBottom => '하단';

  @override
  String get authenticatorPlacementTop => '상단';

  @override
  String get authenticatorInterchangeSection => '가져오기 및 내보내기';

  @override
  String get scanQrCodeTooltip => 'QR 코드 스캔';

  @override
  String get qrScannerTitle => 'QR 코드 스캔';

  @override
  String get qrScannerHint => '프레임 안에 QR 코드를 맞춰주세요';

  @override
  String get qrCodeScannedSuccess => 'QR 코드를 성공적으로 스캔했습니다';

  @override
  String get invalidQrCodeError => '올바른 2FA QR 코드가 아닙니다';

  @override
  String get immediateAutoLockOptionSubtitle =>
      '화면이 꺼지거나 앱이 백그라운드로 전환되는 즉시 잠깁니다';

  @override
  String get autoLockIndicatorLocksImmediately => '즉시 잠금';

  @override
  String get quickActionLockModeLeaveAsFoundLabel => '이전 상태 유지';

  @override
  String get quickActionLockModeLeaveAsFoundSubtitle =>
      '저장 전에 보관함이 잠겨 있던 경우에만 잠금';

  @override
  String get quickActionLockModeAlwaysLockLabel => '항상 잠금';

  @override
  String get quickActionLockModeAlwaysLockSubtitle => '저장 직후 보관함을 즉시 잠금';

  @override
  String get quickActionLockModeLeaveOpenLabel => '잠금 해제 상태 유지';

  @override
  String get quickActionLockModeLeaveOpenSubtitle => '보관함을 열어두고 자동 잠금 타이머를 따름';

  @override
  String get textEditorThemeMenuItem => '편집기 모양…';

  @override
  String get textEditorThemeSheetTitle => '편집기 모양';

  @override
  String get textEditorBackgroundSectionTitle => '배경';

  @override
  String get textEditorSyntaxThemeSectionTitle => '구문 테마';

  @override
  String get textEditorBackgroundMatchTheme => '테마 배경 사용';

  @override
  String get textEditorBackgroundAmoledBlack => 'AMOLED 블랙';

  @override
  String get textEditorBackgroundDarkSlate => '다크 슬레이트';

  @override
  String get textEditorBackgroundClassicLight => '클래식 라이트';

  @override
  String get textEditorBackgroundSepia => '세피아';

  @override
  String get textEditorSyntaxThemeAuto => '자동';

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
  String get textEditorRelativeLineNumbersLabel => '상대 줄 번호';

  @override
  String get textEditorRelativeLineNumbersDescription =>
      '절대 줄 번호 대신 커서로부터의 거리 표시';

  @override
  String get textEditorAutoSaveLabel => '자동 저장';

  @override
  String get textEditorShowLineNumbersLabel => '줄 번호 표시';

  @override
  String get textEditorShowAccessoryBarLabel => '키보드 단축키 모음 표시';

  @override
  String textEditorFontSizeLabel(int size) {
    return '글꼴 크기: $size pt';
  }

  @override
  String get textEditorCustomizeKeyBarLabel => '단축 기호 사용자 지정';

  @override
  String get textEditorCustomizeKeyBarDescription => '표시되는 기호 편집 및 재정렬';

  @override
  String get textEditorCustomizeKeyBarTitle => '기호 사용자 지정';

  @override
  String get textEditorCustomizeKeyBarHint => '공백으로 구분된 기호';

  @override
  String get textEditorSaveAsMenuItem => '다른 이름으로 저장…';

  @override
  String get textEditorSaveAsDialogTitle => '다른 이름으로 저장';

  @override
  String get textEditorSaveAsButton => '저장';

  @override
  String get textEditorFileAlreadyExistsError => '해당 이름의 파일이 이미 존재합니다';

  @override
  String get textEditorProjectFilesTitle => '프로젝트 파일';

  @override
  String get textEditorResetToDefault => '기본값으로 재설정';

  @override
  String get textEditorLivePreviewTitle => '실시간 미리보기';

  @override
  String get textEditorReadOnly => '읽기 전용';

  @override
  String get selectImageTitle => '이미지 선택';

  @override
  String get noImagesFoundMessage => '이 폴더에서 이미지를 찾을 수 없습니다.';

  @override
  String get textEditorShowSymbolsBarLabel => '기호 바 표시';

  @override
  String get textEditorShowSymbolsBarDescription => '특수 문자 및 기호 바로가기 표시';

  @override
  String get textEditorShowActionsBarLabel => '동작 바 표시';

  @override
  String get textEditorCustomizeActionsLabel => '동작 버튼 맞춤설정';

  @override
  String get textEditorCustomizeActionsTitle => '동작 맞춤설정';

  @override
  String get actionRedo => '다시 실행';

  @override
  String get actionCursorLeft => '커서 왼쪽 이동';

  @override
  String get actionCursorRight => '커서 오른쪽 이동';

  @override
  String get actionSelectWord => '단어 선택';

  @override
  String get actionCut => '잘라내기';

  @override
  String get actionFind => '찾기 및 바꾸기';

  @override
  String get actionWordWrap => '자동 줄바꿈';

  @override
  String get actionGoToLine => '줄로 이동';

  @override
  String get actionGoToStart => '문서 시작으로 이동';

  @override
  String get actionGoToEnd => '문서 끝으로 이동';

  @override
  String get actionIndent => '들여쓰기';

  @override
  String get actionOutdent => '내어쓰기';

  @override
  String get actionFormat => '코드 서식 지정';

  @override
  String get actionReadOnly => '읽기 전용';

  @override
  String get screenLockOnlyAutoLockOption => '화면 잠금만';

  @override
  String get screenLockOnlyAutoLockOptionSubtitle =>
      '화면이 꺼질 때만 잠김 — 앱이 백그라운드로 이동할 때는 잠기지 않음';

  @override
  String get authenticatorScanQrSubtitle => '단일 코드 또는 Google OTP 전송 QR 코드 스캔';

  @override
  String get authenticatorImportBackupsSubtitle =>
      'Aegis, 2FAS, Bitwarden, Ente, Proton 또는 andOTP 백업에서 가져오기';

  @override
  String authenticatorGoogleAuthImportSuccess(int count) {
    return 'Google OTP에서 $count개의 계정을 가져왔습니다';
  }

  @override
  String get authenticatorMultiQrTitle => '추가 QR 코드 감지됨';

  @override
  String get authenticatorMultiQrMessage =>
      'Google Authenticator가 이 내보내기를 여러 QR 코드로 나누었습니다. 다음 코드를 스캔할까요?';

  @override
  String get authenticatorScanNextQr => '다음 스캔';

  @override
  String authenticatorGoogleAuthImportError(String error) {
    return 'Google OTP QR 코드를 가져오지 못했습니다: $error';
  }

  @override
  String get passwordInterchangeOptionalPasswordHelper =>
      '이 백업이 비밀번호로 보호되어 있는 경우에만 필요합니다';

  @override
  String authenticatorSingleAccountImportedHint(String title) {
    return '첫 번째 계정($title)으로 채웠습니다. 모두 가져오려면 보안 항목 화면에서 스캔하세요.';
  }

  @override
  String get authenticatorHotpReadOnlyError =>
      '읽기 전용 볼트 — HOTP 카운터를 증가시킬 수 없습니다.';

  @override
  String get authenticatorHotpSaveError => '새 HOTP 카운터를 저장할 수 없습니다.';

  @override
  String get authenticatorGenerateNextCode => '다음 코드 생성';

  @override
  String get actionSelectAll => '모두 선택';

  @override
  String get textEditorSelectAllMenuItem => '모두 선택';

  @override
  String get textEditorShowCaretScrubberLabel => '커서 스크러버 표시';

  @override
  String get textEditorShowCaretScrubberDescription => '정밀한 커서 이동을 위한 드래그 바';

  @override
  String get textEditorShowStatusBarLabel => '상태 표시줄 표시';

  @override
  String textEditorCursorPosition(int line, int column) {
    return '줄 $line, 열 $column';
  }

  @override
  String get textEditorNewFileTooltip => '새 파일';

  @override
  String get textEditorCloseOtherTabs => '나머지 닫기';

  @override
  String get textEditorCloseAllTabs => '모두 닫기';

  @override
  String get textEditorRevertToSaved => '저장된 상태로 되돌리기';

  @override
  String get textEditorRevertDialogTitle => '변경 사항을 취소하시겠습니까?';

  @override
  String get textEditorRevertDialogMessage =>
      '저장하지 않은 편집 내용을 버리고 볼트에서 파일을 다시 불러올까요?';

  @override
  String get revertButton => '되돌리기';

  @override
  String get textEditorNewFolderTooltip => '새 폴더';

  @override
  String get textEditorNewFolderFieldLabel => '폴더 이름';

  @override
  String get textEditorRenameMenuItem => '이름 바꾸기';

  @override
  String get textEditorRenameDialogTitle => '이름 바꾸기';

  @override
  String get textEditorMoveToMenuItem => '이동...';

  @override
  String get textEditorMoveToDialogTitle => '폴더로 이동';

  @override
  String get textEditorMoveHereButton => '여기로 이동';

  @override
  String textEditorDeleteConfirmTitle(String name) {
    return '$name 삭제?';
  }

  @override
  String textEditorDeleteConfirmMessage(String name) {
    return '\"$name\"을(를) 삭제할까요? 되돌릴 수 없습니다.';
  }

  @override
  String get videoEditorEditAction => '동영상 편집';

  @override
  String get videoEditorExportAction => '내보내기';

  @override
  String get videoEditorTimelineLabel => '동영상 타임라인';

  @override
  String get videoEditorSetStart => '시작 설정';

  @override
  String get videoEditorSetEnd => '끝 설정';

  @override
  String get videoEditorAddSegment => '추가';

  @override
  String get videoEditorSplit => '분할';

  @override
  String get videoEditorModeKeep => '유지';

  @override
  String get videoEditorModeCutOut => '잘라내기';

  @override
  String get videoEditorNoSegments => '아직 세그먼트가 없습니다. 재생 헤드를 이동하고 추가를 탭하세요.';

  @override
  String videoEditorOutputSummary(int count, String duration) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '출력: 클립 $count개 · $duration',
    );
    return '$_temp0';
  }

  @override
  String get videoEditorBoundaryInvalid => '세그먼트가 너무 짧아집니다.';

  @override
  String get videoEditorNoRoom => '여기에 세그먼트를 추가할 공간이 없습니다.';

  @override
  String get videoEditorNothingToExport => '내보낼 항목이 없습니다.';

  @override
  String get videoEditorReadOnly => '이 보관함은 읽기 전용이므로 편집한 동영상을 저장할 수 없습니다.';

  @override
  String videoEditorLoadFailed(String message) {
    return '이 동영상을 열 수 없습니다: $message';
  }

  @override
  String get videoEditorZoomIn => '확대';

  @override
  String get videoEditorZoomOut => '축소';

  @override
  String get videoEditorZoomFit => '화면에 맞추기';

  @override
  String get videoEditorPrevFrame => '이전 프레임';

  @override
  String get videoEditorNextFrame => '다음 프레임';

  @override
  String get videoEditorPrevKeyframe => '이전 키프레임';

  @override
  String get videoEditorNextKeyframe => '다음 키프레임';

  @override
  String get videoEditorExporting => '동영상 내보내는 중';

  @override
  String videoEditorCutting(int current, int total) {
    return '클립 $current/$total 자르는 중';
  }

  @override
  String get videoEditorCuttingOne => '자르는 중…';

  @override
  String get videoEditorSaving => '저장 중…';

  @override
  String videoEditorSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '동영상 $count개를 저장했습니다',
    );
    return '$_temp0';
  }

  @override
  String get videoEditorAudioDropped => '일부 오디오 트랙을 복사할 수 없습니다.';

  @override
  String videoEditorExportFailed(String message) {
    return '내보내기 실패: $message';
  }

  @override
  String get videoEditorExportCancelled => '내보내기가 취소되었습니다';

  @override
  String get videoEditorExportTitle => '내보내기';

  @override
  String videoEditorExportSummary(int count, String duration) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '클립 $count개 · $duration',
    );
    return '$_temp0';
  }

  @override
  String get videoEditorExportMerge => '하나의 동영상으로 병합';

  @override
  String get videoEditorExportSeparate => '개별 동영상으로 저장';

  @override
  String get videoEditorLosslessNote =>
      '컷은 무손실이며 재인코딩하지 않습니다. 클립은 시작 지점 앞의 키프레임에서 시작해 종료 지점 뒤의 키프레임에서 끝납니다. 타임라인 아래 막대가 저장될 구간을 보여 줍니다.';

  @override
  String get videoEditorAnalyzing => '동영상 분석 중…';

  @override
  String get videoEditorDiscardTitle => '편집 내용을 취소하시겠습니까?';

  @override
  String get videoEditorDiscardMessage => '저장하지 않은 변경 사항이 있습니다. 버릴까요?';

  @override
  String get videoEditorDiscardAction => '삭제';

  @override
  String get videoEditorPreviewCut => '컷 미리보기';

  @override
  String get videoEditorSegments => '구간';

  @override
  String get videoEditorReplaceOriginal => '원본 동영상 대체';

  @override
  String get videoEditorCustomFileName => '출력 파일 이름';

  @override
  String get videoEditorSubtitlesWarning => '포함된 자막 트랙은 무손실 내보내기에서 유지할 수 없습니다.';

  @override
  String get videoEditorRemoveSection => '구간 삭제';

  @override
  String get fileSkinScreenTitle => '파일 관리자 스킨';

  @override
  String get fileSkinSectionHeader => '모양';

  @override
  String get fileSkinEntryTitle => '스킨';

  @override
  String get fileSkinPreviewHeader => '미리보기';

  @override
  String get fileSkinPresetsHeader => '스킨';

  @override
  String get fileSkinFoldersHeader => '폴더';

  @override
  String get fileSkinTextHeader => '텍스트';

  @override
  String get fileSkinIconStyleLabel => '아이콘 스타일';

  @override
  String get fileSkinContainerLabel => '아이콘 배경';

  @override
  String get fileSkinIconColorLabel => '아이콘 색상';

  @override
  String get fileSkinCustomIconColorLabel => '사용자 지정 아이콘 색상';

  @override
  String get fileSkinNameColorLabel => '이름 색상';

  @override
  String get fileSkinDetailsColorLabel => '세부 정보 색상';

  @override
  String get fileSkinMonospaceLabel => '고정폭 이름';

  @override
  String get fileSkinMonospaceDesc => '파일 및 폴더 이름에 고정폭 글꼴을 사용합니다';

  @override
  String get fileSkinIconFamilyDefault => '기본값';

  @override
  String get fileSkinIconFamilyRounded => '둥근';

  @override
  String get fileSkinIconFamilySharp => '각진';

  @override
  String get fileSkinContainerFilled => '채움';

  @override
  String get fileSkinContainerOutlined => '윤곽선';

  @override
  String get fileSkinContainerNone => '없음';

  @override
  String get fileSkinColorAuto => '자동';

  @override
  String get fileSkinColorAccent => '테마 강조색';

  @override
  String get fileSkinColorNeutral => '중립';

  @override
  String get fileSkinColorCustom => '사용자 지정';

  @override
  String get fileSkinColorDefault => '기본값';

  @override
  String get fileSkinPresetClassic => '클래식';

  @override
  String get fileSkinPresetMinimalOutline => '미니멀 윤곽선';

  @override
  String get fileSkinPresetFrames => '프레임';

  @override
  String get fileSkinPresetVivid => '선명한';

  @override
  String get fileSkinPresetTerminal => '터미널';

  @override
  String get fileSkinPresetCustom => '사용자 지정';

  @override
  String get compositeArchiveCarrierBlockingWarning =>
      '계속하려면 압축 파일을 제거하세요. 볼트를 추가하면 손상될 수 있어 압축 파일은 복합 캐리어로 사용할 수 없습니다.';

  @override
  String get compositeArchiveCarrierRowWarning =>
      '지원되지 않는 압축 파일입니다. 선택 항목에서 제거하세요.';

  @override
  String get videoEditorKeepModeDescription => '선택한 세그먼트만 내보내고 나머지는 제외합니다.';

  @override
  String get videoEditorCutOutModeDescription =>
      '선택한 세그먼트를 제거하고 나머지 영상을 내보냅니다.';

  @override
  String get tapEdgesToNavigateTitle => '화면 가장자리를 눌러 이동';

  @override
  String get doubleTapPlayPauseTitle => '두 번 탭하여 재생/일시정지';

  @override
  String get doubleTapSkipTitle => '두 번 탭하여 건너뛰기';

  @override
  String get doubleTapSkipDurationTitle => '건너뛰기 시간';

  @override
  String get loopPlaylistTitle => '재생목록 반복';

  @override
  String get showFileNamesInMediaNotificationTitle => '미디어 알림에 파일 이름 표시';

  @override
  String get showFileNamesInMediaNotificationSubtitle =>
      '복호화된 파일 이름을 알림, 잠금 화면 및 연결된 기기에 표시합니다.';

  @override
  String get textEditorEncodingTooltip => '텍스트 인코딩';

  @override
  String get textEditorEncodingEncodeError => '이 인코딩으로 저장할 수 없는 문자가 포함되어 있습니다.';

  @override
  String get textEditorShowTabBarLabel => '편집기 탭 표시';

  @override
  String get textEditorAutoHideTabBarLabel => '스크롤할 때 탭 숨기기';

  @override
  String get textEditorAutoHideTabBarDescription =>
      '아래로 스크롤하면 탭 표시줄을 숨기고 위로 스크롤하면 다시 표시합니다.';

  @override
  String get lockWaitingForOperationsMessage =>
      '잠그기 전에 진행 중인 작업이 완료되기를 기다리는 중…';

  @override
  String get mirrorSyncActivityLabel => '볼트 변경 사항을 저장소에 저장 중';

  @override
  String get seekGestureSensitivityTitle => '탐색 제스처 감도';

  @override
  String get volumeGestureSensitivityTitle => '볼륨 제스처 감도';

  @override
  String get brightnessGestureSensitivityTitle => '밝기 제스처 감도';

  @override
  String get thumbnailSettingsHeader => '썸네일 생성';

  @override
  String get thumbnailGenerationStrategyTitle => '썸네일 프레임 선택 방식';

  @override
  String get thumbnailFirstFrameOption => '첫 프레임';

  @override
  String get thumbnailPercentageFrameOption => '지정 위치의 프레임';

  @override
  String get thumbnailHybridOption => '하이브리드 (빈 시작 부분 건너뛰기)';

  @override
  String get thumbnailFramePositionTitle => '선호 프레임 위치';

  @override
  String get volumeBoostHeader => '볼륨 부스트';

  @override
  String get volumeBoostTitle => '볼륨 부스트 사용';

  @override
  String get volumeBoostGainTitle => '부스트 크기';

  @override
  String get decoderSelectionHeader => '디코더 선택';

  @override
  String get videoDecoderTitle => '비디오 디코더';

  @override
  String get audioDecoderTitle => '오디오 디코더';

  @override
  String get decoderAutoOption => '자동';

  @override
  String get decoderHardwareOption => '하드웨어';

  @override
  String get decoderSoftwareOption => '소프트웨어';

  @override
  String get decoderFfmpegOption => 'FFmpeg';

  @override
  String get autoSyncLocalRootDeleteWarningTitle => '로컬 저장소 루트의 파일을 삭제할까요?';

  @override
  String get autoSyncLocalRootDeleteWarningMessage =>
      '이 단방향 동기화는 로컬 저장소 루트 전체를 검사합니다. \"가져온 후 원본 파일 삭제\"가 켜져 있으면 볼트로 복사되어 SHA-256으로 검증된 파일이 기기에서 삭제됩니다. 원본을 삭제해도 되는 경우에만 계속하세요.';

  @override
  String get autoSyncLocalRootDeleteWarningConfirm => '이해했습니다';

  @override
  String get autoSyncScheduledTitle => '볼트가 잠겨 있을 때 매일 실행';

  @override
  String get autoSyncScheduledSubtitle =>
      '앱이 닫혀 있어도 백그라운드에서 실행됩니다. Android가 실행을 지연하거나 긴 작업을 중단할 수 있습니다. 완료되면 볼트가 다시 잠깁니다.';

  @override
  String get autoSyncScheduledSetupRequired => '전체 자동화 권한과 저장된 볼트 비밀번호가 필요합니다.';

  @override
  String get autoSyncScheduledConfigure => '백그라운드 액세스 설정';

  @override
  String get autoSyncScheduleWarningTitle => '예약 동기화를 사용 설정할까요?';

  @override
  String get autoSyncScheduleWarningMessage =>
      '앱이 하루에 한 번 백그라운드에서 이 볼트를 잠금 해제하고 동기화 후 다시 잠급니다. Android가 실행을 지연할 수 있습니다. 가져온 후 삭제를 켜면 볼트 복사본이 확정되고 크기와 SHA-256이 일치한 뒤에만 원본 파일을 삭제합니다.';

  @override
  String get autoSyncScheduleEnable => '예약 사용 설정';

  @override
  String get autoSyncScheduleNotificationRequired =>
      '백그라운드 동기화 중 Android가 \"Syncing vault...\"를 표시할 수 있도록 알림을 허용하세요.';

  @override
  String get autoSyncScheduleFailed => '규칙은 저장했지만 예약 동기화를 사용 설정하지 못했습니다.';

  @override
  String get autoSyncSavedScheduled => '규칙과 일일 일정을 저장했습니다.';

  @override
  String get autoSyncScheduledTimeTitle => '매일 실행 시간';

  @override
  String get autoSyncScheduledTimeSubtitle =>
      '기기 현지 시간입니다. 테스트하려면 1~2분 뒤 시각을 선택하세요. Android가 더 늦게 실행할 수 있습니다.';

  @override
  String get autoSyncExactAlarmAccessTitle => '매일 동기화에 정확한 알람을 허용할까요?';

  @override
  String get autoSyncExactAlarmAccessMessage =>
      '앱이 닫힌 상태에서 매일 동기화를 시작하려면 Android의 \"알람 및 리마인더\" 접근 권한이 필요합니다. 다음 화면에서 허용하고, 여기로 돌아와 예약 동기화를 다시 켜세요.';

  @override
  String get autoSyncExactAlarmAccessOpen => '설정 열기';

  @override
  String get autoSyncExactAlarmAccessUnavailable =>
      'Android 알람 설정을 열 수 없습니다. Vault Explorer의 \"알람 및 리마인더\"를 직접 켠 후 다시 시도하세요.';

  @override
  String get localStoragePermissionTitle => '로컬 저장소 접근 허용';

  @override
  String get localStorageGrantAccess => '접근 허용';

  @override
  String get hideStorageLocationsTitle => '저장 위치를 숨길까요?';

  @override
  String get hideStorageLocationsPrompt =>
      '모든 파일 접근 권한이 허용되지 않았습니다. 사이드바에서 로컬 저장소와 추가한 위치를 숨길까요? 설정에서 다시 표시할 수 있습니다.';

  @override
  String get hide => '숨기기';

  @override
  String get adjustmentsSheetTitle => '조절';

  @override
  String get adjustmentBrightness => '밝기';

  @override
  String get adjustmentContrast => '대비';

  @override
  String get adjustmentSaturation => '채도';

  @override
  String get adjustmentHue => '색조';

  @override
  String get adjustmentGamma => '감마';

  @override
  String get adjustmentsApplyToAll => '모든 파일에 적용';

  @override
  String get adjustmentsCompareHold => '길게 눌러 비교';

  @override
  String get adjustmentPresetVivid => '생생하게';

  @override
  String get adjustmentPresetBlackAndWhite => '흑백';

  @override
  String get adjustmentPresetWarm => '따뜻함';

  @override
  String get adjustmentPresetCool => '차가움';

  @override
  String get videoFilePropertiesSectionHeader => '비디오 및 오디오';

  @override
  String get durationLabel => '재생 시간';

  @override
  String get rotationLabel => '회전';

  @override
  String get videoBitrateLabel => '비디오 비트레이트';

  @override
  String get audioBitrateLabel => '오디오 비트레이트';

  @override
  String get sampleRateLabel => '샘플 레이트';

  @override
  String get audioChannelsLabel => '오디오 채널';

  @override
  String get subtitleTracksLabel => '자막 트랙';

  @override
  String get skinActionAccent => '작업 강조색';

  @override
  String get skinEmphasisForActionIconsActiveControlsProgressAndLinks =>
      '작업 아이콘, 활성 컨트롤, 진행률 및 링크 강조 표시.';

  @override
  String get skinTextAndIconsOnAccentButtons => '강조 버튼의 텍스트 및 아이콘';

  @override
  String get skinForegroundForButtonsFilledWithTheActionAccentColor =>
      '작업 강조색으로 채워진 버튼의 전경색.';

  @override
  String get skinSelectionAndIconTileBackground => '선택 항목 및 아이콘 타일 배경';

  @override
  String get skinSelectedFilesAndVaultFormat076e52 =>
      '선택한 파일과 보관함 형식 아이콘 타일에 이 색상이 사용됩니다. 플로팅 버튼 채우기는 별도의 설정이 있습니다.';

  @override
  String get skinTextAndIconsOnSelectionColors => '선택 색상의 텍스트 및 아이콘';

  @override
  String get skinForegroundForIconTilesAndOtherPrimaryContainerSurfaces =>
      '아이콘 타일 및 기타 기본 컨테이너 표면의 전경색.';

  @override
  String get skinSteadyMainAccent => '고정 기본 강조색';

  @override
  String get skinAPrimaryAccentThatStaysTheSameInLightAndDarkSurfaces =>
      '밝은 표면과 어두운 표면에서 동일하게 유지되는 기본 강조색입니다.';

  @override
  String get skinMutedSteadyMainAccent => '차분한 고정 기본 강조색';

  @override
  String get skinASofterVersionOfTheSteadyPrimaryAccent =>
      '고정 기본 강조색의 더 부드러운 버전입니다.';

  @override
  String get skinTextOnSteadyMainAccent => '고정 기본 강조색 위의 텍스트';

  @override
  String get skinForegroundForPrimaryFixedColors => '기본 고정 색상의 전경색.';

  @override
  String get skinMutedTextOnSteadyMainAccent => '고정 기본 강조색 위의 차분한 텍스트';

  @override
  String get skinSecondaryForegroundForPrimaryFixedColors =>
      '기본 고정 색상의 보조 전경색.';

  @override
  String get skinSecondaryAccent => '보조 강조색';

  @override
  String get skinSupportingActionsAndLessProminentHighlights =>
      '보조 작업 및 덜 두드러진 강조 항목.';

  @override
  String get skinTextOnSecondaryAccent => '보조 강조색 위의 텍스트';

  @override
  String get skinLabelsAndIconsOnSecondaryColoredAreas =>
      '보조 색상 영역의 레이블 및 아이콘.';

  @override
  String get skinSecondaryBackground => '보조 배경';

  @override
  String get skinSoftFillForSupportingContent => '보조 콘텐츠를 위한 부드러운 채우기.';

  @override
  String get skinTextOnSecondaryBackgrounds => '보조 배경 위의 텍스트';

  @override
  String get skinForegroundForSecondaryContainers => '보조 컨테이너의 전경색.';

  @override
  String get skinSteadySecondaryAccent => '고정 보조 강조색';

  @override
  String get skinASecondaryAccentThatStaysTheSameAcrossSurfaces =>
      '모든 표면에서 동일하게 유지되는 보조 강조색입니다.';

  @override
  String get skinMutedSteadySecondaryAccent => '차분한 고정 보조 강조색';

  @override
  String get skinASofterVersionOfTheSteadySecondaryAccent =>
      '고정 보조 강조색의 더 부드러운 버전입니다.';

  @override
  String get skinTextOnSteadySecondaryAccent => '고정 보조 강조색 위의 텍스트';

  @override
  String get skinForegroundForSecondaryFixedColors => '보조 고정 색상의 전경색.';

  @override
  String get skinMutedTextOnSteadySecondaryAccent => '고정 보조 강조색 위의 차분한 텍스트';

  @override
  String get skinSecondaryForegroundForSecondaryFixedColors =>
      '보조 고정 색상의 보조 전경색.';

  @override
  String get skinExtraAccentColor => '추가 강조색';

  @override
  String get skinDecorativeHighlightsAndContrastingAccents =>
      '장식용 강조 표시 및 대비 강조색.';

  @override
  String get skinTextOnExtraAccent => '추가 강조색 위의 텍스트';

  @override
  String get skinLabelsAndIconsOnTertiaryColoredAreas => '3차 색상 영역의 레이블 및 아이콘.';

  @override
  String get skinExtraAccentBackground => '추가 강조 배경';

  @override
  String get skinSoftFillForTertiaryContent => '3차 콘텐츠를 위한 부드러운 채우기.';

  @override
  String get skinTextOnExtraAccentBackgrounds => '추가 강조 배경 위의 텍스트';

  @override
  String get skinForegroundForTertiaryContainers => '3차 컨테이너의 전경색.';

  @override
  String get skinSteadyExtraAccent => '고정 추가 강조색';

  @override
  String get skinATertiaryAccentThatStaysTheSameAcrossSurfaces =>
      '모든 표면에서 동일하게 유지되는 3차 강조색입니다.';

  @override
  String get skinMutedSteadyExtraAccent => '차분한 고정 추가 강조색';

  @override
  String get skinASofterVersionOfTheSteadyTertiaryAccent =>
      '고정 3차 강조색의 더 부드러운 버전입니다.';

  @override
  String get skinTextOnSteadyExtraAccent => '고정 추가 강조색 위의 텍스트';

  @override
  String get skinForegroundForTertiaryFixedColors => '3차 고정 색상의 전경색.';

  @override
  String get skinMutedTextOnSteadyExtraAccent => '고정 추가 강조색 위의 차분한 텍스트';

  @override
  String get skinSecondaryForegroundForTertiaryFixedColors =>
      '3차 고정 색상의 보조 전경색.';

  @override
  String get skinErrorColor => '오류 색상';

  @override
  String get skinErrorsDestructiveActionsAndInvalidInput =>
      '오류, 파괴적인 작업 및 잘못된 입력.';

  @override
  String get skinTextOnErrorColor => '오류 색상 위의 텍스트';

  @override
  String get skinLabelsAndIconsOnErrorColoredAreas => '오류 색상 영역의 레이블 및 아이콘.';

  @override
  String get skinErrorBackground => '오류 배경';

  @override
  String get skinSoftFillBehindErrorMessages => '오류 메시지 뒤의 부드러운 채우기.';

  @override
  String get skinTextOnErrorBackgrounds => '오류 배경 위의 텍스트';

  @override
  String get skinForegroundForErrorContainers => '오류 컨테이너의 전경색.';

  @override
  String get skinPageBackground => '페이지 배경';

  @override
  String get skinTheMainBackgroundBehindAppContent => '앱 콘텐츠 뒤의 기본 배경입니다.';

  @override
  String get skinMainTextAndIcons => '기본 텍스트 및 아이콘';

  @override
  String get skinPrimaryContentDrawnOnPageAndCardBackgrounds =>
      '페이지 및 카드 배경에 그려지는 기본 콘텐츠입니다.';

  @override
  String get skinDimmedBackground => '어두운 배경';

  @override
  String get skinTheDarkestNeutralSurfaceLayer => '가장 어두운 중립 표면 레이어입니다.';

  @override
  String get skinBrightBackground => '밝은 배경';

  @override
  String get skinTheLightestNeutralSurfaceLayer => '가장 밝은 중립 표면 레이어입니다.';

  @override
  String get skinDeepestCardLayer => '가장 깊은 카드 레이어';

  @override
  String get skinTheLowestAndQuietestSurfaceContainer =>
      '가장 낮고 차분한 표면 컨테이너입니다.';

  @override
  String get skinLowCardLayer => '낮은 카드 레이어';

  @override
  String get skinSubtleCardsAndRecessedAreas => '은은한 카드 및 오목한 영역.';

  @override
  String get skinStandardCardLayer => '표준 카드 레이어';

  @override
  String get skinCommonCardsAndGroupedContent => '일반 카드 및 그룹화된 콘텐츠.';

  @override
  String get skinRaisedCardLayer => '돌출된 카드 레이어';

  @override
  String get skinRaisedCardsMenusAndAppBars => '돌출된 카드, 메뉴 및 앱 바.';

  @override
  String get skinTopCardLayer => '최상위 카드 레이어';

  @override
  String get skinProminentPanelsAndSelectedSurfaces => '눈에 띄는 패널 및 선택된 표면.';

  @override
  String get skinSecondaryTextAndIcons => '보조 텍스트 및 아이콘';

  @override
  String get skinDetailsHintsAndSupportingLabels => '세부정보, 힌트 및 보조 레이블.';

  @override
  String get skinStrongBorder => '진한 테두리';

  @override
  String get skinVisibleBordersAndSeparators => '눈에 띄는 테두리 및 구분선.';

  @override
  String get skinSubtleBorder => '은은한 테두리';

  @override
  String get skinQuietOutlinesAndLowEmphasisSeparators =>
      '차분한 윤곽선 및 낮은 강조 구분선.';

  @override
  String get skinShadowTint => '그림자 색조';

  @override
  String get skinTintUsedByElevatedSurfaces => '돌출된 표면에서 사용되는 색조.';

  @override
  String get skinModalBackdrop => '모달 배경';

  @override
  String get skinTintBehindDialogsAndModalSheets => '대화 상자 및 모달 시트 뒤의 색조.';

  @override
  String get skinInvertedSurface => '반전된 표면';

  @override
  String get skinAContrastingSurfaceForInverseElements => '반전 요소를 위한 대비 표면입니다.';

  @override
  String get skinTextOnInvertedSurfaces => '반전된 표면 위의 텍스트';

  @override
  String get skinForegroundUsedOverInverseSurfaces => '반전된 표면 위에서 사용되는 전경색.';

  @override
  String get skinInvertedMainAccent => '반전된 기본 강조색';

  @override
  String get skinPrimaryAccentUsedOnInverseSurfaces => '반전된 표면에서 사용되는 기본 강조색.';

  @override
  String get skinElevationTint => '고도 색조';

  @override
  String get skinTintAppliedToElevatedSurfaces => '돌출된 표면에 적용되는 색조.';

  @override
  String get skinSuccessColor => '성공 색상';

  @override
  String get skinCompletedActionsAndPositiveStatus => '완료된 작업 및 긍정적인 상태.';

  @override
  String get skinTextOnSuccessColor => '성공 색상 위의 텍스트';

  @override
  String get skinForegroundForSuccessColoredContent => '성공 색상 콘텐츠의 전경색.';

  @override
  String get skinSuccessBackground => '성공 배경';

  @override
  String get skinSoftFillBehindPositiveStatusMessages =>
      '긍정적인 상태 메시지 뒤의 부드러운 채우기.';

  @override
  String get skinTextOnSuccessBackgrounds => '성공 배경 위의 텍스트';

  @override
  String get skinForegroundForSuccessContainers => '성공 컨테이너의 전경색.';

  @override
  String get skinWarningColor => '경고 색상';

  @override
  String get skinCautionAttentionAndPendingStatus => '주의, 주의 사항 및 대기 중인 상태.';

  @override
  String get skinTextOnWarningColor => '경고 색상 위의 텍스트';

  @override
  String get skinForegroundForWarningColoredContent => '경고 색상 콘텐츠의 전경색.';

  @override
  String get skinWarningBackground => '경고 배경';

  @override
  String get skinSoftFillBehindWarningMessages => '경고 메시지 뒤의 부드러운 채우기.';

  @override
  String get skinTextOnWarningBackgrounds => '경고 배경 위의 텍스트';

  @override
  String get skinForegroundForWarningContainers => '경고 컨테이너의 전경색.';

  @override
  String get skinBookmarkColor => '북마크 색상';

  @override
  String get skinSavedAndBookmarkedItems => '저장 및 북마크된 항목.';

  @override
  String get skinMainActions => '주요 작업';

  @override
  String get skinPrimaryButtonsSelectionsAndFixedPrimaryAccents =>
      '기본 버튼, 선택 항목 및 고정 기본 강조색.';

  @override
  String get skinSupportingAccents => '보조 강조색';

  @override
  String get skinSecondaryAndTertiaryHighlightsAndTheirTextColors =>
      '보조 및 3차 강조 표시와 해당 텍스트 색상.';

  @override
  String get skinErrorMessagesAndDestructiveOrInvalidStates =>
      '오류 메시지 및 파괴적이거나 잘못된 상태.';

  @override
  String get skinPagesCardsAndText => '페이지, 카드 및 텍스트';

  @override
  String get skinAppBackgroundsCardsMenusAndForegroundText =>
      '앱 배경, 카드, 메뉴 및 전경 텍스트.';

  @override
  String get skinBordersAndOverlays => '테두리 및 오버레이';

  @override
  String get skinOutlinesShadowsAndModalBackdrops => '윤곽선, 그림자 및 모달 배경.';

  @override
  String get skinCustomizeSkin => '스킨 사용자 정의';

  @override
  String get skinLight => '라이트';

  @override
  String get skinDark => '다크';

  @override
  String get skinEditor => '편집기';

  @override
  String get skinSkinDetails => '스킨 세부정보';

  @override
  String get skinSkinName => '스킨 이름';

  @override
  String get skinMyCustomSkin => '내 맞춤 스킨';

  @override
  String get skinLightColors => '라이트 색상';

  @override
  String get skinDarkColors => '다크 색상';

  @override
  String get skinPageAndActions => '페이지 및 작업';

  @override
  String get skinAppBar => '앱 바';

  @override
  String get skinTitleAndIcons => '제목 및 아이콘';

  @override
  String get skinFloatingActionButton => '플로팅 작업 버튼';

  @override
  String get skinButtonFill => '버튼 채우기';

  @override
  String get skinButtonIcon => '버튼 아이콘';

  @override
  String get skinFineTuneAppColors => '앱 색상 미세 조정';

  @override
  String get skinStatusAndBookmarkColors => '상태 및 북마크 색상';

  @override
  String get skinTheCustomSkinIsActive971ce3 =>
      '파일 관리자 및 편집기가 앱 스킨을 따르도록 설정된 상태에서 맞춤 스킨이 즉시 활성화됩니다.';

  @override
  String get skinEditorBackground => '편집기 배경';

  @override
  String get skinEditorLineNumbers => '편집기 줄 번호';

  @override
  String get skinEditorTextColor => '코드 텍스트 색상';

  @override
  String get skinEditorCursor => '편집기 커서';

  @override
  String get skinEditorSelectionHighlight => '편집기 선택 영역 강조';

  @override
  String get skinEditorKeywords => '키워드';

  @override
  String get skinEditorTypes => '타입 및 클래스';

  @override
  String get skinEditorStrings => '문자열';

  @override
  String get skinEditorNumbers => '숫자 및 값';

  @override
  String get skinEditorFunctions => '함수 및 메서드';

  @override
  String get skinEditorComments => '주석';

  @override
  String get textEditorColorsSectionTitle => '편집기 색상 및 글꼴';

  @override
  String get textEditorSyntaxColorsSectionTitle => '구문 요소 색상';

  @override
  String get textEditorColorsCustomized => '사용자 지정 색상 활성화됨';

  @override
  String get textEditorFollowAppSkinNotice => '편집기 색상은 현재 앱 스킨을 따릅니다.';

  @override
  String get textEditorCustomizeColorsIndependently => '색상 독립적으로 사용자 지정';

  @override
  String get textEditorDefaultFromTheme => '기본값 (테마 기준)';

  @override
  String get skinFileManager => '파일 관리자';

  @override
  String get skinDetailsTextColor => '세부정보 텍스트 색상';

  @override
  String get skinUseTheAppSSupportingTextColor => '앱의 보조 텍스트 색상 사용';

  @override
  String get skinCustomColor => '사용자 지정 색상';

  @override
  String get skinMonospaceFileNames => '고정폭 파일 이름';

  @override
  String get skinBackgroundBehindTheIcon => '아이콘 뒤의 배경';

  @override
  String get skinIconColorSource => '아이콘 색상 소스';

  @override
  String get skinUseTheAppSMainTextColor => '앱의 기본 텍스트 색상 사용';

  @override
  String get skinTextEditor => '텍스트 편집기';

  @override
  String get skinEditorBackgroundTemplate => '편집기 배경 템플릿';

  @override
  String get skinSyntaxTemplate => '구문 템플릿';

  @override
  String get skinDefaultVaultExplorerIcons => '기본 Vault Explorer 아이콘';

  @override
  String get skinSolidIcons => '단색 아이콘';

  @override
  String get skinRoundedIcons => '둥근 아이콘';

  @override
  String get skinOutlineIcons => '윤곽선 아이콘';

  @override
  String get skinSquareCornerIcons => '직각 모서리 아이콘';

  @override
  String get skinTintedTileBehindTheIcon => '아이콘 뒤의 색조 타일';

  @override
  String get skinOutlinedTileBehindTheIcon => '아이콘 뒤의 윤곽선 타일';

  @override
  String get skinNoTile => '타일 없음';

  @override
  String get skinAutomaticFileTypeOrFolderColor => '자동 (파일 유형 또는 폴더 색상)';

  @override
  String get skinUseTheMainAppAccent => '앱의 기본 강조색 사용';

  @override
  String get skinUseAMutedNeutralColor => '차분한 중립 색상 사용';

  @override
  String get skinChooseAColorBelow => '아래에서 색상 선택';

  @override
  String get skinUseTheSyntaxThemeBackground => '구문 테마 배경 사용';

  @override
  String get skinPureBlack => '퓨어 블랙';

  @override
  String get skinDarkSlate => '다크 슬레이트';

  @override
  String get skinCleanWhite => '클린 화이트';

  @override
  String get skinWarmSepia => '웜 세피아';

  @override
  String get skinAutomaticMatchLightOrDarkMode => '자동 (라이트 또는 다크 모드에 맞춤)';

  @override
  String get skinRemoveSkin => '스킨을 삭제하시겠습니까?';

  @override
  String get skinAppSkin => '앱 스킨';

  @override
  String get skinImportSkins => '스킨 가져오기';

  @override
  String get skinExportSkins => '스킨 내보내기';

  @override
  String get skinChooseACoordinatedLookForTheAppFileManagerAndEditor =>
      '앱, 파일 관리자 및 편집기에 조화로운 스타일을 선택하세요. ';

  @override
  String get skinLightAndDarkSystemThemesUseMatchingPaletteVariants =>
      '라이트 및 다크 시스템 테마는 일치하는 팔레트 변형을 사용합니다.';

  @override
  String get skinEditCurrentSkin => '현재 스킨 수정';

  @override
  String get skinCreateASkinFromThisLook => '이 스타일로 스킨 생성';

  @override
  String get skinYourSkins => '내 스킨';

  @override
  String get skinCustomAppFileManagerAndEditorColors =>
      '사용자 지정 앱, 파일 관리자 및 편집기 색상';

  @override
  String get skinMaterialColorsWithLightAndDarkVariants =>
      '라이트 및 다크 변형이 포함된 Material 색상';

  @override
  String get skinTrueBlackEditorAndDarkf97e8f =>
      'OLED 강조 팔레트가 적용된 트루 블랙 편집기 및 어두운 앱 표면';

  @override
  String get skinYourEditableAppFileManagerAndEditorColors =>
      '편집 가능한 앱, 파일 관리자 및 편집기 색상';

  @override
  String get skinSkinActions => '스킨 작업';

  @override
  String get skinEditSkin => '스킨 수정';

  @override
  String get skinExportSkin => '스킨 내보내기';

  @override
  String get skinRemoveSkinf09101 => '스킨 삭제';

  @override
  String get skinDragAroundTheRingTo868d62 =>
      '링 주위를 드래그하여 색조를 선택한 다음 내부로 이동하여 음영을 조정하세요.';

  @override
  String get skinQuickColors => '빠른 색상';

  @override
  String get skinEnterAnExactColor => '정확한 색상 입력';

  @override
  String get skinOptionalRGBOrARGBValue => '선택사항인 RGB 또는 ARGB 값';

  @override
  String get skinRGBARGB => 'RGB / ARGB';

  @override
  String get skinUseThisValue => '이 값 사용';

  @override
  String get skinDefaultLightDark => '기본 라이트 / 다크';

  @override
  String get skinOLEDPureBlack => 'OLED 퓨어 블랙';

  @override
  String get skinCustomSkin => '사용자 지정 스킨';

  @override
  String skinImportSucceeded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '#개의 스킨을 가져왔습니다.',
    );
    return '$_temp0';
  }

  @override
  String skinImportFailed(String error) {
    return '스킨을 가져올 수 없습니다: $error';
  }

  @override
  String skinExportFailed(String error) {
    return '스킨을 내보낼 수 없습니다: $error';
  }

  @override
  String skinRemoveConfirmation(String skin) {
    return '저장된 스킨에서 “$skin”이(가) 삭제됩니다.';
  }

  @override
  String skinIconColorForItem(String item) {
    return '$item 아이콘 색상';
  }

  @override
  String skinNameColorForItem(String item) {
    return '$item 이름 색상';
  }

  @override
  String get skinExportedSingle => '스킨을 내보냈습니다.';

  @override
  String get skinExportedMultiple => '스킨들을 내보냈습니다.';

  @override
  String get skinExportSkinsOnly => '스킨만';

  @override
  String get skinExportSkinsOnlySubtitle => '색상과 아이콘 스타일. 공유해도 안전합니다.';

  @override
  String get skinExportSkinsAndInterface => '스킨 및 인터페이스';

  @override
  String get skinExportSkinsAndInterfaceSubtitle =>
      '테마 모드, 도구 모음 및 그리드 레이아웃, 편집기 모양, 미디어 뷰어 레이아웃도 함께 저장합니다. 개인 백업용입니다.';

  @override
  String get skinAppearanceExported => '스킨과 인터페이스를 내보냈습니다.';

  @override
  String get skinImportInterfaceTitle => '인터페이스 설정을 적용할까요?';

  @override
  String get skinImportInterfaceMessage =>
      '이 파일에는 인터페이스 설정도 포함되어 있습니다. 적용하면 현재 테마 모드, 도구 모음 및 그리드 레이아웃, 편집기 모양, 미디어 뷰어 레이아웃이 대체됩니다.';

  @override
  String get skinImportInterfaceApply => '적용';

  @override
  String get skinInterfaceApplied => '인터페이스 설정을 적용했습니다.';

  @override
  String get automationBatterySettingsOpenFailedMessage =>
      '앱 설정을 열 수 없습니다. 설정 > 애플리케이션 > VaultExplorer > 배터리로 이동하여 \'제한 없음\'을 선택하세요.';

  @override
  String get apkOpenPackageInstaller => '패키지 설치 프로그램';

  @override
  String get apkOpenAsZip => 'ZIP으로 열기';

  @override
  String get audioEditorEditAction => '오디오 편집';

  @override
  String get audioEditorTimelineLabel => '오디오 타임라인';

  @override
  String get audioEditorAnalyzing => '오디오를 읽는 중…';

  @override
  String audioEditorLoadFailed(String message) {
    return '이 오디오 파일을 열 수 없습니다: $message';
  }

  @override
  String get audioEditorReadOnly => '이 볼트는 읽기 전용이라 편집한 오디오를 저장할 수 없습니다.';

  @override
  String get audioEditorExporting => '오디오 내보내는 중';

  @override
  String audioEditorSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '오디오 파일 $count개 저장됨',
    );
    return '$_temp0';
  }

  @override
  String get audioEditorExportMerge => '하나의 파일로 병합';

  @override
  String get audioEditorExportSeparate => '별도의 파일로 저장';

  @override
  String get audioEditorReplaceOriginal => '원본 오디오 대체';

  @override
  String get audioEditorLosslessNote =>
      '컷은 무손실이며 오디오를 재인코딩하지 않고 복사합니다. 컷은 가장 가까운 오디오 프레임에 맞춰져 수 밀리초 차이가 날 수 있습니다. 태그와 커버 아트는 유지되지 않습니다.';

  @override
  String get audioEditorCutOutModeDescription => '선택한 세그먼트를 제거하고 나머지를 내보냅니다.';

  @override
  String audioEditorUnsupportedFormat(String format) {
    return '$format 파일은 이 기기에서 편집할 수 없습니다. 이 파일은 재생할 수 있지만 내보낼 수는 없습니다.';
  }

  @override
  String get audioEditorPrevCutPoint => '이전 컷 지점';

  @override
  String get audioEditorNextCutPoint => '다음 컷 지점';

  @override
  String get audioEditorStepBack => '한 단계 뒤로';

  @override
  String get audioEditorStepForward => '한 단계 앞으로';

  @override
  String audioEditorReencodeBanner(String format) {
    return '$format 오디오는 그대로 복사할 수 없어 내보낼 때 AAC(.m4a)로 재인코딩됩니다.';
  }

  @override
  String get audioEditorReencodeNote =>
      '이 형식은 복사할 수 없어 내보내는 오디오가 AAC로 재인코딩됩니다. 품질은 높게 유지되지만 비트 단위로 동일하지는 않습니다. 컷은 지정한 위치에 정확히 맞춰집니다. 태그와 커버 아트는 유지되지 않습니다.';

  @override
  String get mediaViewerActionAbLoop => 'A-B 구간 반복';

  @override
  String abLoopStartMarkedMessage(String time) {
    return 'A 지점이 $time에 설정되었습니다. 다시 탭하여 B 지점을 설정하세요.';
  }

  @override
  String abLoopStartedMessage(String start, String end) {
    return '$start – $end 반복 중';
  }

  @override
  String get abLoopClearedMessage => 'A-B 구간 반복 꺼짐';

  @override
  String get skinEditorPanelBackground => '편집기 패널 배경';

  @override
  String get skinFollowAppSkin => '앱 스킨 따르기';

  @override
  String get fileSkinManagedByAppSkinTitle => '파일 관리자가 앱 스킨을 따르고 있습니다';

  @override
  String get fileSkinManagedByAppSkinDescription =>
      '아래 프리셋이나 스타일을 변경하면 파일 관리자 전용 스킨이 저장되고 ‘앱 스킨 따르기’가 꺼집니다.';

  @override
  String get skinFileManagerIndependentTitle => '파일 관리자가 독립 스킨을 사용합니다';

  @override
  String get skinFileManagerIndependentDescription =>
      '이 앱 스킨을 적용하려면 ‘앱 스킨 따르기’를 켜세요.';

  @override
  String get skinChooseOrCreateSkin => '스킨 선택 또는 만들기';

  @override
  String get skinSkinShortcutCustomDescription =>
      '앱 전체 색상과 공통 토큰을 편집합니다. 구성 요소별 설정은 이 페이지에 유지됩니다.';

  @override
  String get skinSkinShortcutPresetDescription =>
      '기본 제공 스킨을 둘러보거나 현재 모습으로 사용자 지정 스킨을 만듭니다.';

  @override
  String get fileSkinComponentStyling => '구성 요소 스타일';

  @override
  String get textEditorStyling => '편집기 스타일';

  @override
  String get audioFilePropertiesSectionHeader => '오디오';

  @override
  String get audioTagsSectionHeader => '트랙 정보';

  @override
  String get artistLabel => '아티스트';

  @override
  String get albumLabel => '앨범';

  @override
  String get yearLabel => '연도';

  @override
  String get genreLabel => '장르';

  @override
  String get audioTrackLabel => '트랙';

  @override
  String get bitDepthLabel => '비트 심도';

  @override
  String get colorModeLabel => '색상 모드';

  @override
  String get transparencyLabel => '투명도';

  @override
  String get animationLabel => '애니메이션';

  @override
  String get orientationLabel => '방향';

  @override
  String get densityLabel => '픽셀 밀도';

  @override
  String get encodingLabel => '인코딩';

  @override
  String get skinEditorInterfaceText => '편집기 인터페이스 텍스트';

  @override
  String get equalizerTitle => '이퀄라이저';

  @override
  String get equalizerPresetCustom => '사용자 지정';

  @override
  String get equalizerPreampLabel => '프리앰프';

  @override
  String get equalizerPreventClippingTitle => '클리핑 방지';

  @override
  String get equalizerPreventClippingSubtitle =>
      '증폭한 대역이 왜곡되지 않도록 전체 볼륨을 필요한 만큼만 낮춥니다';

  @override
  String get equalizerPresetFlat => '플랫';

  @override
  String get equalizerPresetBassBoost => '저음 강화';

  @override
  String get equalizerPresetTrebleBoost => '고음 강화';

  @override
  String get equalizerPresetVoice => '보컬';

  @override
  String get equalizerPresetRock => '록';

  @override
  String get equalizerPresetPop => '팝';

  @override
  String get equalizerPresetJazz => '재즈';

  @override
  String get equalizerPresetClassical => '클래식';

  @override
  String get equalizerPresetElectronic => '일렉트로닉';

  @override
  String get equalizerPresetLoudness => '라우드니스';

  @override
  String get audioRecorder => '오디오 녹음기';

  @override
  String get audioCapturedEncrypted => '오디오가 저장되었습니다';

  @override
  String get audioMicPermissionRequiredMessage => '오디오를 녹음하려면 마이크 권한이 필요합니다.';

  @override
  String get audioRecordingAllowMicrophone => '마이크 허용';

  @override
  String get audioRecordingStartTooltip => '녹화 시작';

  @override
  String get audioRecordingStopTooltip => '녹화 중지';

  @override
  String get audioRecordingPauseTooltip => '일시 정지';

  @override
  String get audioRecordingResumeTooltip => '이어보기';

  @override
  String get audioRecordingDiscardTitle => '녹음을 취소할까요?';

  @override
  String get audioRecordingDiscardMessage => '저장하지 않은 이 녹음은 영구적으로 삭제됩니다.';

  @override
  String get skinAreaDashboard => '대시보드';

  @override
  String get skinAreaDrawer => '사이드 메뉴';

  @override
  String get skinSharedPaletteTitle => '공유 팔레트';

  @override
  String get skinPagesTitle => '페이지 색상';

  @override
  String get skinResetPageColors => '페이지 색상 재설정';

  @override
  String get inPlaceEditDone => '완료';

  @override
  String get inPlaceEditTitle => '컨트롤 배치';

  @override
  String get inPlaceEditHint => '바 사이로 동작을 드래그하거나 눌러서 배치';

  @override
  String get inPlaceEditTopDock => '상단 바';

  @override
  String get inPlaceEditBottomDock => '하단 독';

  @override
  String get inPlaceEditDragToRemove => '삭제하려면 여기로 드래그';

  @override
  String get inPlaceEditAddToTop => '상단 바에 추가';

  @override
  String get inPlaceEditAddToBottom => '하단 독에 추가';

  @override
  String get inPlaceEditEmptyDock => '여기에 동작 놓기';

  @override
  String get inPlaceEditPlayerSettings => '플레이어 설정';

  @override
  String get inPlaceEditMoveToMore => '더보기 메뉴로 이동';

  @override
  String get inPlaceEditMoveToAdvanced => '고급 설정으로 이동';

  @override
  String get inPlaceEditHideAction => '동작 숨기기';

  @override
  String get inPlaceEditHidden => '숨김';

  @override
  String get textEditorAutoHideAppBarLabel => '앱 바 자동 숨기기';

  @override
  String get textEditorCopyToMenuItem => '다음으로 복사...';

  @override
  String get textEditorCopyToDialogTitle => '폴더로 복사';

  @override
  String get textEditorCopyHereButton => '여기에 복사';

  @override
  String get textEditorDuplicateMenuItem => '사본 만들기';

  @override
  String get textEditorCopiedSuccessfully => '성공적으로 복사됨';

  @override
  String get textEditorSearchFilesHint => '파일 필터링…';

  @override
  String get audioRecordingQualityLabel => '오디오 녹음 품질';

  @override
  String get audioRecordingQualityVoice => '음성';

  @override
  String get audioRecordingQualityStandard => '표준';

  @override
  String get audioRecordingQualityHigh => '높음';

  @override
  String audioRecordingQualityDetails(String bitrate, String sampleRate) {
    return 'AAC · $bitrate kbps · $sampleRate kHz · 모노';
  }

  @override
  String get audioEditorCompressTitle => '파일 크기';

  @override
  String get audioEditorCompressOriginal => '원본';

  @override
  String audioEditorCompressEstimate(String size) {
    return '예상 크기: 약 $size';
  }

  @override
  String get audioEditorCompressNote =>
      '더 낮은 비트레이트의 AAC로 재인코딩합니다. 파일은 작아지지만 음질은 떨어집니다. 컷은 지정한 위치에 정확히 맞춰집니다. 태그와 커버 아트는 유지되지 않습니다.';

  @override
  String get entropyStepTitle => '무작위성 추가';

  @override
  String get entropyIntro =>
      '패드 위에서 손가락을 다양하고 예측하기 어렵게 움직이세요. 움직임은 기기의 보안 난수 생성기와 함께 암호화 키와 솔트에 섞이며, 난수 생성기를 대체하지는 않습니다.';

  @override
  String get entropyPadHint => '여기에 손가락으로 그리세요';

  @override
  String get entropyPadSemantics => '무작위성 패드. 손가락으로 문질러 무작위 움직임을 수집합니다.';

  @override
  String entropyProgress(int percent) {
    return '무작위성 수집 중… $percent%';
  }

  @override
  String get entropyComplete => '충분한 무작위성이 수집되었습니다. 계속 움직여 더 추가하거나 다음으로 진행하세요.';

  @override
  String get entropySkippedStatus =>
      '건너뛰었습니다. 기기의 보안 난수 생성기만 사용합니다. 패드에 그리면 다시 무작위성을 추가할 수 있습니다.';

  @override
  String get entropyPoolLabel => '난수 풀';

  @override
  String get entropySkip => '건너뛰고 기기 생성기만 사용';

  @override
  String get entropyReviewLabel => '무작위성';

  @override
  String get entropyReviewUserAdded => '터치 움직임 + 기기 생성기';

  @override
  String get entropyReviewDeviceOnly => '기기 생성기만 사용';

  @override
  String get automationCaptureSectionHeader => '카메라 및 마이크';

  @override
  String get automationAllowCaptureTitle => '카메라 및 마이크 촬영 허용';

  @override
  String get automationPermissionsSectionHeader => '권한';

  @override
  String get automationPermissionsIntro =>
      '이 권한은 Android 권한이므로 이 볼트뿐 아니라 앱 전체에 적용됩니다. 이 볼트 설정에서 사용할 수 있는 권한만 현재 상태와 함께 표시됩니다.';

  @override
  String get automationPermSetupNeededTitle => '설정 필요';

  @override
  String get automationPermAlmostReadyTitle => '거의 완료됨';

  @override
  String get automationPermReadyTitle => '준비 완료';

  @override
  String get automationPermReadyMessage => '이 보관함의 자동화에 필요한 모든 설정이 완료되었습니다.';

  @override
  String get automationPermGrantButton => '허용';

  @override
  String get automationPermGranted => '허용됨';

  @override
  String get automationPermTagRequired => '필수';

  @override
  String get automationPermTagRecommended => '권장';

  @override
  String get automationPermTagOptional => '선택 사항';

  @override
  String get automationPermDeniedMessage =>
      '권한이 허용되지 않았습니다. Android가 다시 묻지 않으면 앱 설정에서 켜세요.';

  @override
  String get automationPermSettingsOpenFailedMessage =>
      '앱 설정을 열 수 없습니다. 설정 > 애플리케이션 > VaultExplorer > 권한으로 이동하세요.';

  @override
  String get automationPermBatteryTitle => '배터리 사용량 제한 없음';

  @override
  String get automationPermBatteryDescription =>
      'VaultExplorer가 완전히 종료된 상태에서도 자동화가 이 보관함의 잠금을 해제할 수 있도록 합니다. 이 권한이 없으면 Android에서 작업을 차단할 수 있습니다.';

  @override
  String get automationPermNotificationsTitle => '알림';

  @override
  String get automationPermNotificationsDescription =>
      '가져오기, 내보내기, 동기화 진행 상황과 녹음/녹화가 진행되는 동안 표시기를 표시합니다.';

  @override
  String get automationPermAllFilesTitle => '모든 파일에 대한 접근 권한';

  @override
  String get automationPermAllFilesDescription =>
      '가져오기 및 내보내기 작업에서 /storage/emulated/0/… 과 같은 일반 파일 경로를 사용할 수 있도록 합니다. content:// 링크에는 필요하지 않습니다.';

  @override
  String get automationPermCameraTitle => '카메라';

  @override
  String get automationPermCameraDescription => '자동화로 캡처하는 사진 및 동영상.';

  @override
  String get automationPermMicrophoneTitle => '마이크';

  @override
  String get automationPermMicrophoneDescription =>
      '오디오 녹음 및 동영상 소리. 사진 및 동영상 캡처 시에도 확인합니다.';

  @override
  String get automationPermOverlayDescription =>
      'Android 14 이상에서 자동화 앱이 브로드캐스트로 사진 또는 동영상 캡처를 시작할 때만 필요합니다. 캡처 액티비티를 직접 실행하는 경우에는 필요하지 않습니다.';

  @override
  String automationPermSetupNeededMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '필요한 권한 $count개가 없습니다. 허용하기 전까지 일부 자동화 동작이 실패합니다.',
    );
    return '$_temp0';
  }

  @override
  String automationPermAlmostReadyMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '권장 설정 $count개가 꺼져 있습니다. 자동화는 작동하지만 안정성이 떨어질 수 있습니다.',
    );
    return '$_temp0';
  }

  @override
  String get resetSizeOnLayoutChangeLabel => '레이아웃 변경 시 크기 초기화';

  @override
  String get resetSizeOnLayoutChangeDesc =>
      '레이아웃을 바꿀 때 목록 확대와 그리드/메이슨리 열 수를 기본값으로 되돌립니다';

  @override
  String get resetVaultThumbnailsTitle => '모든 볼트를 기본값으로 재설정';

  @override
  String get resetVaultThumbnailsSubtitle =>
      '자체 설정이 있는 볼트를 포함해 모든 볼트가 위의 썸네일 기본값을 따르게 합니다.';

  @override
  String resetVaultThumbnailsConfirmMessage(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개 볼트에 개별 썸네일 설정이 있습니다. 기본 설정을 따르게 할까요?',
    );
    return '$_temp0';
  }

  @override
  String resetVaultThumbnailsDone(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '볼트 $count개가 이제 기본값을 따릅니다',
    );
    return '$_temp0';
  }

  @override
  String get scanAdjustCornersTitle => '모서리 조정';

  @override
  String get scanResultTitle => '스캔한 페이지';

  @override
  String get scanAutoDetectButton => '자동 감지';

  @override
  String get scanFullImageButton => '전체 이미지';

  @override
  String get scanFilterColor => '컬러';

  @override
  String get scanFilterGrayscale => '회색조';

  @override
  String get scanHintSearching => '카메라를 문서에 향하세요';

  @override
  String get scanHintFound => '문서를 감지했습니다';

  @override
  String get scanNoDocumentFound => '문서를 감지하지 못했습니다. 모서리를 드래그하여 페이지에 맞추세요.';

  @override
  String get scanProcessingFailed => '이 페이지를 처리할 수 없습니다';

  @override
  String get scanDetectingEdges => '가장자리 감지 중…';

  @override
  String get scanOutputPdf => 'PDF';

  @override
  String get scanOutputImages => '이미지';

  @override
  String get scanPdfFailed => 'PDF를 만들 수 없습니다';

  @override
  String get settingsSearchHint => '설정 검색';

  @override
  String get settingsSearchClear => '검색어 지우기';

  @override
  String get settingsSearchNoResults => '일치하는 설정이 없습니다';

  @override
  String get settingsSearchNoResultsHint => '다른 단어를 입력하거나 맞춤법을 확인해 보세요.';

  @override
  String get settingsSearchUnavailable => '이 옵션은 관련 설정이 켜져 있을 때만 표시됩니다.';

  @override
  String createArchiveCompressingSubtitle(String count, String size) {
    return '$count 압축 중 ($size)';
  }

  @override
  String createArchiveInsufficientSpace(String required, String available) {
    return '여유 공간이 부족합니다 — $required 필요, $available 사용 가능.';
  }

  @override
  String get createArchiveNameLabel => '아카이브 이름';

  @override
  String get createArchiveNameHint => 'archive';

  @override
  String get createArchiveSelectFormatTooltip => '형식 선택';

  @override
  String get createArchivePasswordLabel => '비밀번호 (선택사항)';

  @override
  String get createArchiveConfirmPasswordLabel => '비밀번호 확인';

  @override
  String get passphraseStrengthFair => '보통';

  @override
  String get createArchiveCompressionLevel => '압축 수준';

  @override
  String get createArchiveSplitVolumes => '분할 압축';

  @override
  String get createArchiveSplitVolumeNone => '없음';

  @override
  String get createArchiveCustomVolumeSizeLabel => '사용자 지정 분할 크기 (MB)';

  @override
  String get createArchiveCustomVolumeSizeHint => '예: 50';

  @override
  String get archiveCompressionStoreTitle => '저장 (0) — 압축 안 함';

  @override
  String get archiveCompressionFastTitle => '빠름 (1–3) — 빠른 속도';

  @override
  String get archiveCompressionNormalTitle => '보통 (5) — 균형';

  @override
  String get archiveCompressionUltraTitle => '최대 (9) — 최소 크기';

  @override
  String get fileAssocDocumentViewer => '앱 내장 문서 뷰어';

  @override
  String get archiveCompressionMethodLabel => '압축 방식';

  @override
  String get browserTabsEnabledTitle => '파일 관리자 탭 사용';

  @override
  String get browserTabsEnabledSubtitle => '여러 위치를 열어 두고 서로 전환합니다.';

  @override
  String get browserTabNew => '새 탭';

  @override
  String get browserTabClose => '탭 닫기';

  @override
  String get browserTabCloseOthers => '다른 탭 닫기';

  @override
  String get browserTabDuplicate => '탭 복제';

  @override
  String get browserTabMoveToOtherPane => '다른 패널로 이동';

  @override
  String get browserTabOpenInNewTab => '새 탭에서 열기';

  @override
  String browserTabLimitReached(int max) {
    return '탭 한도에 도달했습니다($max)';
  }

  @override
  String get browserTabCloseToLeft => '왼쪽 탭 닫기';

  @override
  String get browserTabCloseToRight => '오른쪽 탭 닫기';

  @override
  String get dualPaneEnabledTitle => '이중 창 사용';

  @override
  String get dualPaneEnabledSubtitle =>
      '화면 폭이 충분하면 열린 탭 두 개를 나란히 표시합니다. 파일 관리자 탭이 필요합니다.';

  @override
  String get pressBackAgainToExit => '한 번 더 뒤로 가기를 누르면 종료됩니다';

  @override
  String get tabEdgeSwipeLabel => '탭 스와이프 동작';

  @override
  String get tabSwipeBetweenTabsTitle => '탭 간 스와이프';

  @override
  String get tabSwipeBetweenTabsOnDesc => '폴더에서 옆으로 스와이프하면 다음 또는 이전 탭으로 이동합니다.';

  @override
  String get tabSwipeBetweenTabsOffDesc =>
      '탭 전환은 탭 바에서만 합니다. 아래 두 동작은 화면 어디에서나 작동합니다.';

  @override
  String get tabSwipeRightOnFirstTab => '첫 번째 탭에서 오른쪽으로 스와이프';

  @override
  String get tabSwipeRightAnywhere => '어디서나 오른쪽으로 스와이프';

  @override
  String get tabSwipeLeftOnLastTab => '마지막 탭에서 왼쪽으로 스와이프';

  @override
  String get tabSwipeLeftAnywhere => '어디서나 왼쪽으로 스와이프';

  @override
  String get tabSwipeActionNewTab => '새 탭 열기';

  @override
  String get tabSwipeActionOpenDrawer => '사이드 메뉴 열기';

  @override
  String get hideSidebarTooltip => '사이드 메뉴 숨기기';

  @override
  String get showSidebarTooltip => '사이드 메뉴 표시';

  @override
  String get tabSwipeActionLoopFirst => '첫 번째 탭으로 순환';

  @override
  String get tabSwipeActionLoopLast => '마지막 탭으로 순환';

  @override
  String get tabSwipeActionNothing => '아무 동작 안 함';

  @override
  String get tabSwipeRightNothingDesc =>
      '사이드 메뉴는 화면 왼쪽 가장자리나 메뉴 버튼으로 계속 열 수 있습니다.';

  @override
  String get tabSwipeRightLoopDesc =>
      '사이드 메뉴는 화면 왼쪽 가장자리나 메뉴 버튼으로 엽니다. 탭이 하나뿐이면 이 스와이프로 사이드 메뉴가 열립니다.';

  @override
  String get tabSwipeNewTabsFromStripDesc => '새 탭은 계속 탭 바에서 열 수 있습니다.';

  @override
  String get tabSwipePreviewFirstTab => '첫 번째 탭';

  @override
  String get tabSwipePreviewLastTab => '마지막 탭';

  @override
  String get appBarAtBottomLabel => '앱 바를 아래에 표시';

  @override
  String get appBarAtBottomDesc =>
      '앱 바를 화면 위쪽에서 아래쪽으로 옮겨 엄지손가락으로 더 쉽게 닿도록 합니다.';

  @override
  String get sectionNavigation => '탐색';

  @override
  String get predictiveBackAnimationsLabel => '예측형 뒤로가기 애니메이션';

  @override
  String get predictiveBackAnimationsDesc => '뒤로 이동할 때 대화형 미리보기와 애니메이션을 표시합니다.';

  @override
  String get selectByIconLabel => '아이콘을 탭하여 선택';

  @override
  String get selectByIconDesc =>
      '목록 보기에서 파일이나 폴더의 아이콘을 탭하면 선택됩니다. 끄면 아이콘을 탭해도 아무 일도 일어나지 않습니다.';

  @override
  String get doubleClickToOpenLabel => '두 번 클릭하여 열기';

  @override
  String get doubleClickToOpenDesc =>
      '한 번 클릭하면 항목이 선택되고 두 번 클릭하면 열립니다. 데스크톱 파일 관리자와 같은 방식입니다. 끄면 한 번 탭하거나 클릭해 바로 엽니다.';

  @override
  String get showFileExtensionsLabel => '파일 확장자 표시';

  @override
  String get showFileExtensionsDesc =>
      '파일 이름 끝에 확장자를 표시합니다. 검색 중에는 항상 확장자가 표시됩니다.';

  @override
  String get itemActionsMenuTitle => '항목 작업';

  @override
  String get itemActionsQuickRowHeader => '빠른 작업 줄';

  @override
  String get itemActionsMenuListHeader => '메뉴 목록';

  @override
  String get itemActionsMoveToQuickRow => '빠른 작업 줄로 이동';

  @override
  String get itemActionsMoveToMenuList => '메뉴 목록으로 이동';

  @override
  String get skinEditStarted =>
      '스킨 편집기가 켜졌습니다. 어느 화면에서든 떠 있는 버튼으로 색을 골라 바꿀 수 있습니다.';

  @override
  String get skinEditSaved => '스킨이 저장되었습니다';

  @override
  String get skinEditPickTooltip => '색을 바꿀 요소 선택';

  @override
  String get skinEditPickStopTooltip => '선택을 끄고 앱을 평소처럼 사용';

  @override
  String get skinEditDoneTooltip => '저장하고 스킨 편집기 닫기';

  @override
  String get skinEditHint =>
      '요소를 탭하면 색을 바꿀 수 있습니다. 스포이트를 다시 탭하면 앱을 평소처럼 사용할 수 있습니다.';

  @override
  String get skinEditLayersTitle => '이 위치의 색';

  @override
  String get skinEditAlsoUsedBy => '같은 색을 함께 사용하는 항목';

  @override
  String get skinEditClosest => '이 색과 정확히 일치하는 스킨 색이 없어 가장 가까운 색을 보여 줍니다.';

  @override
  String get skinEditNoMatch => '이 위치는 스킨 색을 직접 사용하지 않습니다. 목록에서 색을 선택하세요.';

  @override
  String get skinEditAllColors => '모든 색';

  @override
  String get skinEditBackToEditor => '색 편집기로 돌아가기';

  @override
  String get skinEditStatusInherited => '상속됨';

  @override
  String get skinEditReset => '초기화';

  @override
  String get skinEditMoreOptions => '모든 색과 옵션';

  @override
  String get skinEditCollapse => '패널 접기';

  @override
  String get skinEditExpand => '패널 펼치기';

  @override
  String skinEditPageColors(String page) {
    return '$page의 색';
  }

  @override
  String get skinEditDockTop => '패널을 위로 이동';

  @override
  String get skinEditDockBottom => '패널을 아래로 이동';

  @override
  String get skinEditEditorIndependent =>
      '텍스트 편집기는 자체 색상을 사용하므로 앱 스킨을 따르도록 설정하기 전에는 여기서 바꾼 색이 적용되지 않습니다.';

  @override
  String get cameraKeepShootingTooltip => '촬영 후에도 계속 촬영';

  @override
  String get cameraSegmentLengthOff => '끄기';

  @override
  String cameraSegmentLengthMinutes(int minutes) {
    return '$minutes분';
  }

  @override
  String get cameraSegmentLengthTooltip => '녹화를 분할하여 실시간으로 저장';

  @override
  String get cameraFrameRateAuto => '자동';

  @override
  String get cameraSegmentSpaceMessage =>
      '볼트 공간이 부족합니다. 녹화가 중지되었으며 저장하지 못한 부분은 검토용으로 보관됩니다.';

  @override
  String get audioSegmentedStopTitle => '녹음을 중지할까요?';

  @override
  String get audioSegmentedStopMessage =>
      '지금까지 녹음한 부분은 이미 볼트에 저장되어 있습니다. 지금 중지하고 나머지를 저장할까요?';

  @override
  String get audioSegmentedStopAction => '중지하고 저장';

  @override
  String get audioUnsavedPartsTitle => '일부 파트가 저장되지 않았습니다';

  @override
  String audioUnsavedPartsMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '녹음한 부분 $count개를 저장하지 못했습니다.',
    );
    return '$_temp0 공간을 확보한 후 다시 시도하거나 버리세요.';
  }

  @override
  String get segmentRetrySave => '다시 시도';

  @override
  String get imageEditorActionAuto => '자동';

  @override
  String get imageEditorActionFlip => '대칭';

  @override
  String get imageEditorActionRotate => '회전';

  @override
  String get imageEditorActionColor => '색상';

  @override
  String get imageEditorActionOpacity => '불투명도';

  @override
  String get imageEditorActionStyle => '스타일';

  @override
  String get imageEditorExportSave => '내보내기 / 저장';

  @override
  String get imageEditorRevertOriginal => '원본으로 되돌리기';

  @override
  String get imageEditorTuneImageToolLabel => '기본 보정';

  @override
  String get imageEditorLooksToolLabel => '스타일';

  @override
  String get imageEditorLookCurrent => '현재';

  @override
  String get imageEditorLookPortrait => '인물';

  @override
  String get imageEditorLookDramatic => '드라마틱';

  @override
  String get imageEditorLookVintage => '빈티지';

  @override
  String get imageEditorTuneAmbiance => '분위기';

  @override
  String get imageEditorTuneWarmth => '따뜻함';

  @override
  String get imageEditorTuneShadows => '어두운 영역';

  @override
  String get imageEditorCropAspectDin => 'DIN';

  @override
  String get imageEditorAngle => '각도';

  @override
  String get imageEditorTextPlaceholder => '두 번 탭하여 텍스트 변경';

  @override
  String imageEditorPhotoLabel(int index) {
    return '사진 $index';
  }

  @override
  String get cameraPauseRecordingTooltip => '녹화 일시중지';

  @override
  String get cameraResumeRecordingTooltip => '녹화 재개';

  @override
  String get cameraSnapshotTooltip => '녹화 중 사진 촬영';

  @override
  String get cameraPauseFailedMessage => '녹화를 일시중지하거나 재개할 수 없습니다';

  @override
  String get floatingPlayerTitle => '플로팅 동영상 플레이어';

  @override
  String get floatingPlayerSubtitle =>
      '동영상 재생 중 플레이어를 닫으면 옮길 수 있는 작은 창에서 계속 재생됩니다.';

  @override
  String get keepScreenOnPlaybackTitle => '재생 중 화면 켜 두기';

  @override
  String get keepScreenOnImagesTitle => '이미지를 보는 동안 화면 켜 두기';

  @override
  String get keepScreenOnImagesIdleTitle => '터치가 없는 상태가 이만큼 지속되면 해제';

  @override
  String get keepScreenOnImagesIdleNeverSubtitle =>
      '이미지가 열려 있는 동안 화면이 계속 켜져 있으므로, 화면이 꺼지기를 기다리는 잠금은 작동하지 않습니다';

  @override
  String get floatingPlayerExpandTooltip => '확대';

  @override
  String get floatingPlayerAudioOnly => '오디오만';

  @override
  String get masterLockTitle => '마스터 잠금';

  @override
  String get masterLockInactiveSubtitle => '앱을 열 때 비밀번호, PIN 또는 패턴 요구';

  @override
  String get masterLockChooseTitle => '앱 잠금 방식을 선택하세요';

  @override
  String get masterLockBackupTitle => '백업 잠금 해제 추가';

  @override
  String get masterLockBackupMessage =>
      '생체 인식 잠금 해제에는 대체 수단으로 비밀번호, PIN 또는 패턴이 필요합니다. 하나를 함께 설정하세요.';

  @override
  String get masterCredentialPassword => '비밀번호';

  @override
  String get masterCredentialPattern => '패턴';

  @override
  String get masterCredentialSet => '설정됨';

  @override
  String get masterCredentialNotSet => '설정 안 됨';

  @override
  String get duressMasterLockRequired =>
      '강요 해제를 설정하려면 먼저 보안 설정에서 마스터 잠금을 활성화해야 합니다.';

  @override
  String get skinTokenGroupSurface => '표면';

  @override
  String get skinTokenGroupContent => '텍스트 및 아이콘';

  @override
  String get skinTokenGroupBorder => '테두리';

  @override
  String get skinTokenGroupChrome => '상단 표시줄';

  @override
  String get skinTokenGroupAction => '버튼';

  @override
  String get skinTokenGroupControl => '스위치 및 슬라이더';

  @override
  String get skinTokenGroupChoice => '칩 및 세그먼트';

  @override
  String get skinTokenGroupSelection => '선택된 항목';

  @override
  String get skinTokenGroupOverlay => '메뉴, 대화상자 및 시트';

  @override
  String get skinTokenGroupFloating => '플로팅 요소';

  @override
  String get skinTokenSurfacePage => '페이지 배경';

  @override
  String get skinTokenSurfaceCard => '카드 및 행';

  @override
  String get skinTokenSurfaceCardActive => '활성 카드';

  @override
  String get skinTokenSurfaceTile => '타일 및 썸네일';

  @override
  String get skinTokenSurfaceField => '입력 필드';

  @override
  String get skinTokenContentPrimary => '기본 텍스트';

  @override
  String get skinTokenContentSecondary => '보조 텍스트';

  @override
  String get skinTokenContentIcon => '아이콘';

  @override
  String get skinTokenBorderDivider => '구분선';

  @override
  String get skinTokenBorderOutline => '윤곽선';

  @override
  String get skinTokenBorderFocus => '포커스 링';

  @override
  String get skinTokenChromeOnTopBar => '상단 표시줄 텍스트 및 아이콘';

  @override
  String get skinTokenActionPrimary => '채워진 버튼';

  @override
  String get skinTokenActionOnPrimary => '채워진 버튼 레이블';

  @override
  String get skinTokenActionTonal => '돌출형 버튼';

  @override
  String get skinTokenActionOnTonal => '돌출형 버튼 레이블';

  @override
  String get skinTokenActionText => '텍스트 및 외곽선 버튼';

  @override
  String get skinTokenControlActive => '컨트롤 켜짐 상태';

  @override
  String get skinTokenControlOnActive => '스위치 손잡이 및 체크 표시';

  @override
  String get skinTokenControlTrack => '컨트롤 트랙';

  @override
  String get skinTokenControlInactive => '컨트롤 꺼짐 상태';

  @override
  String get skinTokenChoiceBackground => '칩';

  @override
  String get skinTokenChoiceSelected => '선택된 칩';

  @override
  String get skinTokenChoiceOnSelected => '선택된 칩 레이블';

  @override
  String get skinTokenChoiceBorder => '칩 테두리';

  @override
  String get skinTokenSelectionFill => '선택된 행';

  @override
  String get skinTokenSelectionOn => '선택된 행 텍스트 및 아이콘';

  @override
  String get skinTokenOverlayMenu => '메뉴';

  @override
  String get skinTokenOverlayOnMenu => '메뉴 텍스트';

  @override
  String get skinTokenOverlayDialog => '대화상자';

  @override
  String get skinTokenOverlayOnDialog => '대화상자 제목';

  @override
  String get skinTokenOverlaySheet => '하단 시트';

  @override
  String get skinTokenOverlayOnSheet => '하단 시트 텍스트';

  @override
  String get skinTokenOverlayScrim => '대화상자 뒤 어둡게 하기';

  @override
  String get skinTokenFloatingFab => '원형 추가 버튼';

  @override
  String get skinTokenFloatingOnFab => '원형 추가 버튼 아이콘';

  @override
  String get skinTokenFloatingToast => '알림 캡슐';

  @override
  String get skinTokenFloatingOnToast => '알림 캡슐 텍스트';

  @override
  String get skinTokenFloatingTooltip => '툴팁';

  @override
  String get skinTokenFloatingOnTooltip => '툴팁 텍스트';

  @override
  String get skinTokenGroupAccent => '강조 색상';

  @override
  String get skinTokenGroupStatus => '상태 및 오류';

  @override
  String get skinTokenSurfacePanel => '패널';

  @override
  String get skinTokenChromeBar => '바 및 탭 스트립';

  @override
  String get skinTokenAccentPrimary => '강조';

  @override
  String get skinTokenAccentSecondary => '보조 강조';

  @override
  String get skinTokenAccentTertiary => '3차 강조';

  @override
  String get skinTokenAccentTertiaryContainer => '3차 강조 채우기';

  @override
  String get skinTokenAccentOnTertiaryContainer => '3차 강조 채우기 텍스트';

  @override
  String get skinTokenStatusDanger => '오류 및 삭제';

  @override
  String get skinTokenStatusOnDanger => '오류 색상 위 텍스트';

  @override
  String get skinTokenStatusDangerContainer => '오류 메시지 채우기';

  @override
  String get skinTokenStatusOnDangerContainer => '오류 메시지 텍스트';

  @override
  String get skinTokenStatusInfo => '안내 메시지 채우기';

  @override
  String get skinTokenStatusOnInfo => '안내 메시지 텍스트';

  @override
  String get bookReaderOpenFailed => '이 책을 열 수 없습니다';

  @override
  String get comicNoPages => '이 만화에서 이미지를 찾을 수 없습니다';

  @override
  String get comicPageLoadFailed => '이 페이지를 불러올 수 없습니다';

  @override
  String get comicReadingDirectionRtl => '오른쪽에서 왼쪽으로 읽기';

  @override
  String get comicReadingDirectionLtr => '왼쪽에서 오른쪽으로 읽기';

  @override
  String get epubTextSize => '글자 크기';

  @override
  String get epubThemeOriginal => '원본';

  @override
  String epubChapterFallbackTitle(int number) {
    return '$number장';
  }

  @override
  String get bookReaderSettingsTitle => '리더 설정';

  @override
  String get bookReaderTextSection => '텍스트';

  @override
  String get bookReaderReadingModeTitle => '읽기 모드';

  @override
  String get bookReaderPageFlippingLabel => '페이지 넘김';

  @override
  String get bookReaderColorModeLabel => '색상 모드';

  @override
  String get bookReaderTextDirectionLabel => '텍스트 방향';

  @override
  String get bookReaderTwoPageLandscapeLabel => '가로 모드에서 두 페이지';

  @override
  String get bookReaderPageMarginsLabel => '페이지 여백';

  @override
  String get bookReaderFontFaceLabel => '글꼴';

  @override
  String get bookReaderFontPublisherDefault => '출판사 기본값';

  @override
  String get bookReaderFontSerif => '세리프';

  @override
  String get bookReaderFontSansSerif => '산세리프';

  @override
  String get bookReaderFontMonospace => '고정폭';

  @override
  String get bookReaderFontWeightLabel => '글꼴 굵기';

  @override
  String get bookReaderLineSpacingLabel => '줄 간격';

  @override
  String get bookReaderTextAlignmentLabel => '텍스트 정렬';

  @override
  String get bookReaderTextAlignLeft => '왼쪽';

  @override
  String get bookReaderTextAlignJustified => '양쪽 맞춤';

  @override
  String get bookReaderTextAlignCenter => '가운데';

  @override
  String get bookReaderTextAlignRight => '오른쪽';

  @override
  String get comicReaderModeSinglePage => '한 페이지';

  @override
  String get comicReaderModeTwoPageSpread => '두 페이지 펼침';

  @override
  String get vaultSyncBrowseAllButton => '모든 항목 찾아보기';

  @override
  String get vaultSyncExplorerTitle => '두 저장소 모두 찾아보기';

  @override
  String get vaultSyncExplorerEmptyTitle => '표시할 항목이 없습니다';

  @override
  String get vaultSyncExplorerEmptyMessage => '이 폴더에는 이 필터와 일치하는 항목이 없습니다.';

  @override
  String get vaultSyncExplorerLoadFailedTitle => '이 폴더를 읽을 수 없습니다';

  @override
  String get vaultSyncExplorerLoadFailedMessage =>
      '두 저장소 중 하나의 목록을 가져올 수 없습니다. 둘 다 잠금 해제되어 연결되어 있는지 확인한 후 다시 시도하세요.';

  @override
  String get vaultSyncFilterAll => '전체';

  @override
  String get vaultSyncFilterDifferences => '차이점';

  @override
  String get vaultSyncFilterNewer => '더 새로운 사본';

  @override
  String get vaultSyncFilterConflicts => '검토 필요';

  @override
  String get vaultSyncFilterDeletions => '삭제';

  @override
  String get vaultSyncFilterNoMatchesMessage => '이 필터와 일치하는 항목이 없습니다.';

  @override
  String get vaultSyncSortTooltip => '정렬';

  @override
  String get vaultSyncSortPath => '경로';

  @override
  String get vaultSyncSortSize => '큰 순';

  @override
  String get vaultSyncSortModified => '최신 순';

  @override
  String get vaultSyncSortStatus => '상태';

  @override
  String get vaultSyncStatusInSync => '동기화됨';

  @override
  String get vaultSyncStatusFolder => '폴더';

  @override
  String vaultSyncDeletionsQueuedLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '삭제 $count건',
    );
    return '$_temp0';
  }

  @override
  String vaultSyncConfirmDeletionsMessage(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '항목 $count개를 영구적으로 삭제할까요? 되돌릴 수 없습니다.',
    );
    return '$_temp0';
  }

  @override
  String get vaultSyncResultsStaleMessage =>
      '삭제 후에는 결과가 최신이 아닐 수 있습니다. 다시 비교해 새로 고치세요.';

  @override
  String vaultSyncSelectedCount(num count) {
    return '$count개 선택됨';
  }

  @override
  String vaultSyncOpenCopyAction(String side) {
    return '$side의 사본 열기';
  }

  @override
  String get vaultSyncOpenFolderAction => '폴더 열기';

  @override
  String get vaultSyncShowInFolderAction => '폴더에서 보기';

  @override
  String get vaultSyncDeleteFromBothAction => '두 저장소에서 모두 삭제';

  @override
  String vaultSyncDeleteBothSidesLabel(String left, String right) {
    return '$left 및 $right';
  }

  @override
  String vaultSyncDeleteConfirmMessage(String where) {
    return '이 항목을 폴더 내용까지 포함해 $where에서 영구적으로 삭제합니다. 되돌릴 수 없습니다.';
  }

  @override
  String vaultSyncDeleteDoneMessage(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '항목 $count개를 삭제했습니다',
    );
    return '$_temp0';
  }

  @override
  String vaultSyncDeletePartialMessage(int deleted, int failed) {
    return '$deleted개를 삭제했지만 $failed개는 삭제하지 못했습니다';
  }

  @override
  String get vaultSyncCopyDoneMessage => '복사했습니다';

  @override
  String get vaultSyncCopyFailedMessage =>
      '일부 항목을 복사하지 못했습니다. 자세한 내용은 전송 목록을 확인하세요.';

  @override
  String vaultSyncOpenFailedMessage(String name) {
    return '$name을(를) 열 수 없습니다';
  }

  @override
  String get vaultSyncDetailsNotOnThisSide => '이 저장소에 없음';

  @override
  String get vaultSyncDetailsFolder => '폴더';

  @override
  String vaultSyncStatusNewerIn(String storage) {
    return '$storage에서 더 최신';
  }

  @override
  String vaultSyncBadgeOnlyIn(int count, String storage) {
    return '$storage에만 $count개';
  }

  @override
  String vaultSyncBadgeNewerIn(int count, String storage) {
    return '$storage에서 더 최신 $count개';
  }

  @override
  String vaultSyncFolderOnlyInDetail(String storage) {
    return '폴더 — $storage에만 있음';
  }

  @override
  String get vaultSyncDirectionOneWay => '단방향 복사';

  @override
  String get vaultSyncDirectionOneWaySubtitle =>
      '새 파일과 업데이트된 파일을 표시된 방향으로 복사합니다. 원본은 변경되지 않습니다.';

  @override
  String get vaultSyncDirectionMirror => '미러 동기화';

  @override
  String get vaultSyncDirectionMirrorSubtitle =>
      '대상을 정확한 사본으로 바꿉니다. 대상에만 있는 항목은 삭제됩니다.';

  @override
  String vaultSyncActionCopyTo(String storage) {
    return '복사 → $storage';
  }

  @override
  String vaultSyncCopyNowToAction(String storage) {
    return '지금 $storage(으)로 복사';
  }

  @override
  String vaultSyncDeleteFromAction(String storage) {
    return '$storage에서 삭제';
  }

  @override
  String vaultSyncPlanDeleteFrom(String storage) {
    return '동기화할 때 $storage에서 삭제';
  }

  @override
  String vaultSyncFilterOnlyIn(String storage) {
    return '$storage에만 있음';
  }

  @override
  String get vaultSyncChooseFirstStorage => '첫 번째 저장소 선택';

  @override
  String get vaultSyncChooseSecondStorage => '두 번째 저장소 선택';

  @override
  String get vaultSyncChangeButton => '변경';

  @override
  String get vaultSyncChooseButton => '선택';

  @override
  String get vaultSyncChooseStorageTitle => '저장소 선택';

  @override
  String get vaultSyncChooseStorageHint => '먼저 저장소를 고른 다음, 그 안에서 비교할 폴더를 고르세요.';

  @override
  String get vaultSyncCurrentStorageBadge => '현재';

  @override
  String vaultSyncPickFolderTitle(String storage) {
    return '$storage의 폴더';
  }

  @override
  String get vaultSyncDirectionSectionTitle => '방향';

  @override
  String get vaultSyncDirectionMirrorWarning => '파일 삭제';

  @override
  String get vaultSyncDirectionSourceLabel => '원본';

  @override
  String get vaultSyncDirectionTargetLabel => '대상';

  @override
  String get vaultSyncDirectionSwapButton => '순서 바꾸기';

  @override
  String get vaultSyncDirectionRecommendedLabel => '권장';

  @override
  String get categoriesSectionTitle => '카테고리';

  @override
  String get categoryShortcutsTitle => '카테고리 바로가기';

  @override
  String get categoryShortcutsEnable => '카테고리 바로가기 표시';

  @override
  String get categoryShortcutsEnableSubtitle =>
      '모든 저장소의 사진, 동영상, 오디오, 문서를 서랍 메뉴에 표시';

  @override
  String get categoryShortcutsRestore => '기본 바로가기 복원';

  @override
  String get categorySourceAll => '모든 저장소';

  @override
  String get categorySourceTooltip => '소스 선택';

  @override
  String get categoryFolderStructure => '원본 폴더 구조 표시';

  @override
  String categoryScanning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '스캔 중… $count개 폴더 확인됨',
    );
    return '$_temp0';
  }

  @override
  String get categoryEmpty => '이 카테고리에서 아무것도 찾을 수 없습니다';

  @override
  String get categoryNoVaultsUnlocked => '잠금 해제된 금고가 없습니다';

  @override
  String get categoryScanLimitReached => '결과가 불완전할 수 있습니다 — 스캔이 한도에 도달했습니다.';

  @override
  String get categoryShareOneSource => '공유하려면 한 번에 하나의 저장소에서 파일을 선택하세요.';

  @override
  String categoryClipboardReady(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '붙여넣을 파일 $count개 준비됨',
    );
    return '$_temp0 — 붙여넣을 폴더를 여세요';
  }

  @override
  String get categoryIndexInVaultsTitle => '금고에 카테고리 색인 보관';

  @override
  String get categoryIndexInVaultsSubtitle =>
      '카테고리를 열면 각 볼트의 설정 폴더에 암호화되어 저장되어 다음에는 파일이 즉시 표시됩니다. 휴대폰에는 아무것도 저장되지 않습니다.';

  @override
  String get categoryIndexClear => '카테고리 색인 지우기';

  @override
  String get categoryIndexClearSubtitle => '잠금 해제된 모든 금고에서 색인을 삭제합니다';

  @override
  String get categoryIndexCleared => '카테고리 색인이 삭제되었습니다';

  @override
  String get lockFlushRefusedTitle => '기기에 쓸 수 없습니다';

  @override
  String lockFlushRefusedMessage(String name) {
    return '기기가 최근 변경 사항을 받아들이지 않아 $name을(를) 잠글 수 없었습니다. 변경 사항은 아직 앱에 남아 있습니다. 연결을 확인하고 다시 시도하거나, 그대로 잠그고 변경 사항을 버리세요.';
  }

  @override
  String get lockAnywayButton => '그래도 잠그기';

  @override
  String vaultListingHiddenEntryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '표시되지 않는 항목 #개',
      zero: '표시되지 않는 항목 없음',
    );
    return '$_temp0';
  }

  @override
  String get vaultListingDetails => '세부정보';

  @override
  String get vaultListingSymbolicLinksTitle => '바로가기';

  @override
  String get vaultListingSymbolicLinksNote =>
      '바로 가기는 탭하면 대상을 엽니다. 상대 경로 대상은 이 볼트 안에 머물며, 절대 경로나 끊어진 대상은 열 수 없습니다.';

  @override
  String get vaultListingHiddenEntriesTitle => '표시되지 않는 항목';

  @override
  String get vaultListingHiddenEntriesBody =>
      '이 항목은 보관함에 있지만 목록에 표시할 수 없습니다. 동기화 앱이 충돌 복사본(예: \"name (1)\")을 만들었거나 업로드가 아직 완료되지 않은 경우가 대부분입니다. 컴퓨터의 Cryptomator에서 충돌 복사본을 해결할 수 있습니다. 여기서는 아무것도 변경되거나 삭제되지 않았습니다.';

  @override
  String get vaultListingTargetUnreadable => '(대상을 읽을 수 없음)';

  @override
  String get vaultListingLinkTargetCopied => '링크 대상을 복사했습니다';

  @override
  String get galleryFilterTooltip => '필터';

  @override
  String get galleryFilterMenuOpen => '필터…';

  @override
  String get galleryFilterClearAll => '필터 지우기';

  @override
  String get galleryFilterClear => '지우기';

  @override
  String get galleryFilterMatchAny => '하나라도';

  @override
  String get galleryFilterMatchAll => '모두';

  @override
  String get galleryFoldersMenu => '갤러리 폴더';

  @override
  String get galleryFoldersHint =>
      '갤러리가 검색할 폴더를 선택하세요(하위 폴더 포함). 선택하지 않으면 저장소 전체를 검색합니다.';

  @override
  String galleryFilterShownOfTotal(int shown, int total) {
    return '$total개 중 $shown개 표시';
  }

  @override
  String galleryFilterTotal(int count) {
    return '전체: $count개';
  }

  @override
  String galleryFilterIndexing(int done, int total) {
    return '사진 정보 읽는 중: $total개 중 $done개. 태그, 장소, 카메라는 읽는 대로 표시됩니다.';
  }

  @override
  String get galleryFilterSearchHint => '태그, 장소, 카메라, 폴더 검색…';

  @override
  String get galleryFilterTapHint => '탭하면 해당 항목만 표시하고, 길게 누르면 숨깁니다.';

  @override
  String get galleryFilterGroupBy => '그룹 기준';

  @override
  String galleryFilterShowAll(int count) {
    return '전체 ($count)';
  }

  @override
  String get galleryFilterShowFewer => '간단히';

  @override
  String get galleryGroupNone => '없음';

  @override
  String get galleryGroupDay => '일';

  @override
  String get galleryGroupMonth => '월';

  @override
  String get galleryGroupYear => '년';

  @override
  String get galleryGroupFolder => '폴더';

  @override
  String get galleryGroupType => '유형';

  @override
  String get galleryGroupPlace => '장소';

  @override
  String get galleryGroupCamera => '카메라';

  @override
  String get galleryFilterSectionType => '유형';

  @override
  String get galleryFilterSectionTags => '태그';

  @override
  String get galleryFilterSectionPlaces => '장소';

  @override
  String get galleryFilterSectionCameras => '카메라';

  @override
  String get galleryFilterSectionRating => '평점';

  @override
  String get galleryFilterSectionSize => '파일 크기';

  @override
  String get galleryFilterSectionFolders => '폴더';

  @override
  String get galleryFilterSectionMissing => '누락';

  @override
  String get galleryTypePhotos => '사진';

  @override
  String get galleryTypeVideos => '동영상';

  @override
  String get galleryTypeAnimated => '애니메이션';

  @override
  String get galleryOrientationLandscape => '가로';

  @override
  String get galleryOrientationPortrait => '세로';

  @override
  String get galleryOrientationSquare => '정사각형';

  @override
  String get gallerySizeSmall => '1 MB 미만';

  @override
  String get gallerySizeMedium => '1 – 10 MB';

  @override
  String get gallerySizeLarge => '10 MB 초과';

  @override
  String get galleryMissingLocation => '위치 없음';

  @override
  String get galleryMissingTags => '태그 없음';

  @override
  String get galleryMissingCamera => '카메라 정보 없음';

  @override
  String get galleryMissingDateTaken => '촬영 날짜 없음';

  @override
  String galleryPlaceHintCity(int km) {
    return '가장 가까운 도시 ($km km 이내)';
  }

  @override
  String galleryPlaceHintCoordinates(int km) {
    return '$km km 이내에 도시 없음: 좌표로 그룹화';
  }

  @override
  String get cryptomatorBackupKeyFilesTitle => '잠금 해제 시 키 파일 백업';

  @override
  String get cryptomatorBackupKeyFilesSubtitle =>
      '데스크톱 Cryptomator처럼 masterkey.cryptomator와 vault.cryptomator의 사본을 원본 옆에 보관합니다. 다음 잠금 해제부터 적용됩니다. 읽기 전용 세션에서는 아무것도 쓰지 않습니다.';

  @override
  String get cryptomatorUpgradeTitle => '보관함 형식 업그레이드';

  @override
  String get cryptomatorUpgradeSubtitle => '이 보관함은 이전 형식인 7을 사용합니다.';

  @override
  String get cryptomatorUpgradeLockFirst => '업그레이드하려면 보관함을 잠그세요';

  @override
  String get cryptomatorUpgradeWarning =>
      '업그레이드하면 이 보관함이 형식 8로 변경됩니다. 되돌릴 수 없으며, 이후에는 1.6 이전 버전의 Cryptomator로 이 보관함을 열 수 없습니다.\n\n현재 키 파일의 사본은 masterkey.cryptomator.<id>.bkup로 보관됩니다. 다른 앱이 이 보관함을 동기화하고 있다면 먼저 동기화가 끝날 때까지 기다리세요.';

  @override
  String get cryptomatorUpgradeConfirm => '되돌릴 수 없음을 이해합니다';

  @override
  String get cryptomatorUpgradeAction => '업그레이드';

  @override
  String get cryptomatorUpgradedMessage => '보관함을 형식 8로 업그레이드했습니다';

  @override
  String get cryptomatorUpgradeUnlockedError => '먼저 보관함을 잠그세요';

  @override
  String get cryptomatorConfigMissingWarning =>
      'vault.cryptomator가 없습니다. 다른 앱이 이 볼트를 동기화 중이면 끝날 때까지 기다린 후 다시 시도하세요. 업그레이드하지 마세요.';

  @override
  String get cryptomatorUpgradeFailedMessage => '보관함을 업그레이드하지 못했습니다';

  @override
  String get newSymbolicLinkTitle => '새 기호 링크';

  @override
  String get symbolicLinkNameHint => '링크 이름';

  @override
  String get symbolicLinkTargetHint => '가리키는 대상';

  @override
  String get symbolicLinkTargetHelper =>
      '입력한 그대로 저장됩니다. 상대 경로 대상은 열 때 이 볼트 안에서 해석되며, 절대 경로는 따라가지 않습니다.';

  @override
  String get symbolicLinkTargetTooLong => '대상이 너무 깁니다(최대 32,767바이트)';

  @override
  String get symbolicLinkTargetInvalid => '대상에는 null 문자를 사용할 수 없습니다';

  @override
  String get symbolicLinkNameTaken => '이 이름의 파일, 폴더 또는 링크가 이미 있습니다';

  @override
  String get deleteSymbolicLinkTitle => '기호 링크를 삭제할까요?';

  @override
  String deleteSymbolicLinkMessage(String name) {
    return '링크 \"$name\"을(를) 삭제할까요? 링크만 삭제되며 가리키는 대상은 삭제되지 않습니다.';
  }

  @override
  String get symbolicLinkRenameTitle => '기호 링크 이름 바꾸기';

  @override
  String get symbolicLinkBrowseTarget => '볼트 찾아보기';

  @override
  String get symbolicLinkSelectTargetTitle => '바로가기 대상 선택';

  @override
  String get symbolicLinkSelectThisFolder => '이 폴더 선택';

  @override
  String get symbolicLinkPickerLoadError => '이 폴더를 불러올 수 없습니다';

  @override
  String get shortcutBadge => '바로가기';

  @override
  String get emptyFolder => '이 폴더는 비어 있습니다';

  @override
  String get symbolicLinkTargetHelperRelative =>
      '이 컨테이너 안의 상대 경로를 사용하세요. 대상이 없어도 됩니다. 링크의 이름을 바꾸거나 삭제해도 대상은 바뀌지 않습니다.';

  @override
  String get symbolicLinkTargetOutsideVault =>
      '대상은 이 컨테이너 내부에 머무르는 상대 경로여야 합니다.';

  @override
  String get symbolicLinkPickerUnresolvable =>
      '여기서는 상대 대상을 만들 수 없습니다. 대상을 직접 입력하세요.';

  @override
  String get editMetadataAction => '메타데이터 편집';

  @override
  String get editTagsAction => '태그 편집';

  @override
  String get editDateTimeAction => '날짜 및 시간 편집';

  @override
  String get removeMetadataAction => '메타데이터 제거';

  @override
  String get metadataFormatsNote =>
      '태그, 날짜, 제거 내용은 JPEG, PNG, WebP 이미지에 기록되고 날짜는 HEIC에도 기록됩니다. 그 외 파일은 수정 날짜만 새로 바뀝니다.';

  @override
  String get metadataReadOnlyMessage => '이 보관함은 읽기 전용입니다';

  @override
  String get tagsAddHint => '쉼표로 구분하여 태그 추가';

  @override
  String get tagsNoneYet => '아직 태그가 없습니다';

  @override
  String get dateModeSet => '설정';

  @override
  String get dateModeShift => '이동';

  @override
  String get dateModeFromModified => '수정 날짜에서';

  @override
  String get dateModeFromName => '파일 이름에서';

  @override
  String get dateShiftLater => '나중으로';

  @override
  String get dateShiftEarlier => '이전으로';

  @override
  String get dateDaysLabel => '일';

  @override
  String get dateHoursLabel => '시간';

  @override
  String get dateMinutesLabel => '분';

  @override
  String get dateAlsoSetModified => '파일 수정 날짜도 설정';

  @override
  String dateFromNameMatches(int matched, int total) {
    return '파일 이름 $total개 중 $matched개에 날짜가 포함되어 있습니다';
  }

  @override
  String get stripExifLabel => 'Exif(카메라, 날짜, 위치)';

  @override
  String get stripXmpLabel => 'XMP(태그, 평점, 편집 데이터)';

  @override
  String get stripIptcLabel => 'IPTC / Photoshop(캡션, 크레딧)';

  @override
  String get stripCommentsLabel => '댓글';

  @override
  String get stripIccLabel => '색상 프로필(색상이 바뀔 수 있음)';

  @override
  String get stripKeepOrientationLabel => '방향 유지';

  @override
  String get stripKeepOrientationDesc => '유지하지 않으면 가로로 찍은 사진이 회전되어 보일 수 있습니다';

  @override
  String get stripWarning => '파일을 다시 쓰며 되돌릴 수 없습니다.';

  @override
  String metadataProgress(int done, int total) {
    return '$total개 중 $done개 업데이트 중';
  }

  @override
  String metadataResultUpdated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '파일 $count개 업데이트됨',
    );
    return '$_temp0';
  }

  @override
  String get metadataResultUnchanged => '변경할 내용이 없습니다';

  @override
  String metadataResultSkipped(int count) {
    return '$count개 건너뜀(지원되지 않음)';
  }

  @override
  String metadataResultFailed(int count) {
    return '$count개 실패';
  }

  @override
  String get showNoMediaFoldersLabel => '.nomedia 폴더 표시';

  @override
  String get showNoMediaFoldersDesc => '갤러리 앱이 보통 건너뛰는 .nomedia 폴더를 포함합니다';

  @override
  String get motionPhotoCopyNote =>
      '편집된 사본은 정지 이미지입니다. 원본 파일, EXIF 메타데이터, 포함된 동영상은 변경되지 않습니다.';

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
      '저장된 사진 정보를 삭제합니다. 둘러보는 동안 색인이 다시 만들어집니다.';

  @override
  String get galleryMetadataIndexClearedMessage =>
      'Gallery metadata index cleared.';

  @override
  String get musicIndexClearAction => 'Clear saved music index';

  @override
  String get musicIndexClearConfirmTitle => 'Clear saved music index?';

  @override
  String get musicIndexClearConfirmMessage =>
      '저장된 트랙 정보를 삭제합니다. 음악 모드를 다음에 열 때 색인이 다시 만들어집니다.';

  @override
  String get musicIndexClearedMessage => 'Music index cleared.';

  @override
  String get clearSavedIndexButton => 'Clear index';

  @override
  String get appIndexClearedUnlockMessage =>
      '앱 저장소의 사본을 삭제했습니다. 볼트 안의 색인 사본도 삭제하려면 쓰기 권한으로 볼트를 여세요.';

  @override
  String get savedIndexClearFailedMessage =>
      'Could not clear all saved index data.';

  @override
  String get libraryStorageReadOnly =>
      'Vault is read-only; the music index is not saved.';

  @override
  String get clearLocalStorageThumbnailCacheMessage =>
      '로컬 저장소의 캐시된 썸네일을 삭제합니다. 미디어를 둘러보면 다시 생성됩니다.';

  @override
  String vcToolsDetectedFormat(String format) {
    return '감지됨: $format';
  }

  @override
  String get vcToolsUnencryptedDetected =>
      '암호화되지 않은 것으로 보입니다. 이 도구에는 암호화된 컨테이너가 필요합니다';

  @override
  String get vcToolsAssumingVeraCrypt => '자동으로 감지되지 않아 VeraCrypt로 간주합니다';

  @override
  String get vcToolsManualFormat => '직접 설정';

  @override
  String get vcToolsExpandInsufficientSpaceForSize =>
      '이 크기에 필요한 여유 공간이 장치에 부족합니다.';

  @override
  String vcToolsNewSizePreview(String size) {
    return '새 크기: $size';
  }

  @override
  String vcToolsNewSizePreviewWithAdded(String size, String added) {
    return '새 크기: $size (+$added)';
  }

  @override
  String get vcToolsFileSize => '파일 크기';

  @override
  String get vcToolsCurrentSize => '현재 크기';

  @override
  String vcToolsFreeOnDevice(String size) {
    return '장치 여유 공간: $size';
  }

  @override
  String get vcToolsSetExactTotalInstead => '대신 전체 크기를 직접 설정';

  @override
  String get vcToolsBitLockerDiskImageSizeHint =>
      '디스크 이미지(VHD/VHDX)의 경우 파일 크기가 아니라 가상 디스크의 새 전체 크기를 입력하세요.';

  @override
  String get vcToolsNewTotalSize => '새 전체 크기';

  @override
  String get vcToolsAddSize => '추가할 크기';

  @override
  String vcToolsQuickAddGiB(String amount) {
    return '+$amount GiB';
  }

  @override
  String get vcToolsDoubleSize => '두 배로 늘리기';

  @override
  String get vcToolsSizeMustExceedCurrent => '새 크기는 현재 크기보다 커야 합니다.';

  @override
  String get vcToolsInsufficientFreeSpace => '장치의 여유 공간이 부족합니다.';

  @override
  String get vcToolsContainerSectionHeader => '컨테이너';

  @override
  String get vcToolsCredentialsSectionHeader => '인증 정보';

  @override
  String get vcToolsVolumeOptionsSectionHeader => '볼륨 옵션';

  @override
  String get vcToolsDetectingFormat => '감지 중…';

  @override
  String get indexesAndThumbnailsTitle => '인덱스 및 썸네일';

  @override
  String get resetFileManagerSettingsTitle => '파일 관리자 설정을 초기화할까요?';

  @override
  String get resetFileManagerSettingsMessage =>
      '탭, 레이아웃, 도구 모음, 그리드, 썸네일, 뷰어, 스킨 설정을 포함해 이 화면의 모든 옵션을 기본값으로 되돌립니다. 파일, 북마크, 폴더별 설정은 변경되지 않습니다.';

  @override
  String get dropImportOverlayLabel => '여기에 놓아 이 폴더로 가져오기';

  @override
  String dropImportSkippedItems(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '놓은 항목 $count개를 가져올 수 없습니다',
    );
    return '$_temp0';
  }

  @override
  String get dropVaultOverlayLabel => '컨테이너 또는 볼트 폴더를 놓아 추가하기';

  @override
  String get dropVaultUnsupported => '컨테이너 파일 또는 볼트 폴더 하나만 놓아 주세요.';

  @override
  String get pathFieldHint => '경로 입력';

  @override
  String get editPathTooltip => '경로 편집';

  @override
  String get goToPathTooltip => '이동';

  @override
  String get pathOutsideStorage => '이 경로는 이 저장소 밖에 있습니다';

  @override
  String pathNotFound(String path) {
    return '경로를 찾을 수 없음: $path';
  }

  @override
  String get browserTabOpenInNewWindow => '새 창에서 열기';

  @override
  String get storageLocationLabel => '저장 위치';

  @override
  String get storageLocationPicked => '위치 선택';

  @override
  String get storageLocationAppStorage => '앱 저장소';

  @override
  String get appStorageCreateNote =>
      '이 앱만 접근할 수 있는 앱 전용 저장소에 보관됩니다. 앱을 삭제하거나 데이터를 지우면 함께 삭제되므로 중요한 데이터는 백업하세요.';

  @override
  String get vaultNameLabel => '볼트 이름';

  @override
  String get vaultNameRequired => '볼트 이름이 필요합니다';

  @override
  String get moveToAppStorageTile => '앱 저장소로 이동';

  @override
  String get moveToAppStorageSubtitle => '이 볼트를 앱의 비공개 저장소 안에 보관합니다';

  @override
  String get moveOutOfAppStorageTile => '앱 저장소에서 꺼내기';

  @override
  String get moveOutOfAppStorageSubtitle => '이 볼트를 선택한 위치에 저장합니다';

  @override
  String get relocateSaveChangesFirst => '볼트를 이동하기 전에 변경 사항을 저장하거나 취소하세요.';

  @override
  String get relocateToAppStorageTitle => '앱 저장소로 이동할까요?';

  @override
  String get relocateToAppStorageBody =>
      '볼트를 앱 전용 저장소로 복사하고 먼저 바이트 단위로 검증합니다. 저장된 비밀번호와 설정도 함께 이동합니다.';

  @override
  String get relocateFromAppStorageTitle => '앱 저장소에서 꺼낼까요?';

  @override
  String get relocateFromAppStorageBody =>
      '볼트를 저장할 위치를 직접 선택합니다. 그곳으로 복사한 뒤 먼저 바이트 단위로 검증합니다. 저장된 비밀번호와 설정도 함께 이동합니다.';

  @override
  String get appStorageRiskNote =>
      '앱 저장소의 볼트는 앱을 삭제하거나, 데이터를 지우거나, 긴급 삭제를 실행하면 삭제됩니다. 중요한 데이터는 백업하세요.';

  @override
  String get relocateDeleteOriginal => '복사본 확인 후 원본 삭제';

  @override
  String get relocatePhaseCopying => '볼트를 복사하고 확인하는 중…';

  @override
  String get relocatePhaseSwitching => '새 위치로 전환하는 중…';

  @override
  String get relocatePhaseFinishing => '마무리하는 중…';

  @override
  String get relocatedToAppStorage => '볼트를 앱 저장소로 이동했습니다.';

  @override
  String get relocatedFromAppStorage => '볼트를 앱 저장소에서 꺼냈습니다.';

  @override
  String get relocateNoteBiometricsDropped =>
      '생체 인식 잠금 해제를 옮기지 못했습니다. 비밀번호로 잠금을 해제한 후 생체 인식을 다시 설정하세요.';

  @override
  String get relocateNoteAutomationReset =>
      '이 볼트의 자동화 접근이 초기화되었습니다. 볼트의 자동화 설정에서 다시 켜세요.';

  @override
  String get relocateNoteOriginalLeftBehind =>
      '원본을 삭제하지 못해 이전 위치에 그대로 남아 있습니다. 직접 삭제할 수 있습니다.';

  @override
  String get relocateErrorUnlocked => '이동하기 전에 볼트를 잠그세요.';

  @override
  String get relocateErrorUnsupported => '이 종류의 볼트는 이동할 수 없습니다.';

  @override
  String get relocateErrorSplit => '분할된 컨테이너는 이동할 수 없습니다. 먼저 조각을 합치세요.';

  @override
  String get relocateErrorNotVaultFolder => '이 폴더에는 볼트 구성 파일이 없습니다.';

  @override
  String get relocateErrorVerifyFailed =>
      '사본이 원본과 일치하지 않아 폐기했습니다. 변경된 것은 없습니다.';

  @override
  String get relocateErrorSwitchFailed =>
      '사본은 만들어졌지만 앱이 사본으로 전환하지 못해 삭제했습니다. 변경된 것은 없습니다.';

  @override
  String relocateErrorGeneric(String details) {
    return '볼트를 이동하지 못했습니다. $details';
  }

  @override
  String get deleteAppStorageVaultTitle => '이 볼트를 삭제할까요?';

  @override
  String deleteAppStorageVaultBody(String name) {
    return '\"$name\"은(는) 앱 안에 저장되어 있어 제거하면 영구적으로 삭제됩니다. 백업을 만들어 두지 않았다면 다른 사본은 없습니다.';
  }

  @override
  String get deleteAppStorageVaultMoveOut => '대신 꺼내기';

  @override
  String get deleteAppStorageVaultFailed => '볼트를 삭제하지 못했습니다.';

  @override
  String get dateModeToModified => '촬영 날짜에서 수정 날짜로';

  @override
  String get dateToModifiedNote =>
      '각 파일의 수정 날짜를 촬영 날짜로 설정합니다. 촬영 날짜가 없는 파일은 건너뜁니다. 파일 자체는 변경되지 않습니다.';

  @override
  String get dashboardColumnFree => '여유 공간';

  @override
  String get dashboardColumnUsage => '사용량';

  @override
  String get newTabBehaviorLabel => '새 탭을 열 때';

  @override
  String get newTabBehaviorDuplicate => '현재 탭 복제';

  @override
  String get newTabBehaviorDuplicateDesc => '앞에 있는 탭의 복사본을 같은 위치에서 엽니다.';

  @override
  String get newTabBehaviorPrompt => '열 위치 묻기';

  @override
  String get newTabBehaviorPromptDesc => '선택할 수 있는 위치 목록을 표시합니다.';

  @override
  String get newTabBehaviorSpecificStorage => '특정 위치 열기';

  @override
  String get newTabBehaviorSpecificStorageDesc =>
      '항상 아래에서 선택한 위치를 엽니다. 열 수 없으면 대신 어떻게 할지 묻습니다.';

  @override
  String get newTabStorageLabel => '새 탭 위치';

  @override
  String get newTabStorageUnavailable => '위치를 사용할 수 없음';

  @override
  String get containerOpenedReadOnlyNoWriteAccess =>
      'Android가 이 파일에 읽기 권한만 부여했기 때문에 읽기 전용으로 열었습니다.';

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
      '목록에는 있지만 열 수 없는 드라이브가 있습니다. 디스크를 직접 읽으려면 Linux에서는 root 또는 \"disk\" 그룹, Windows에서는 관리자 권한이 필요합니다.';

  @override
  String get driveInUseLabel => 'Mounted by the system';

  @override
  String get driveSystemLabel => 'System drive';

  @override
  String fileOpWinPercentComplete(int percent) {
    return '$percent% 완료';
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
    return '속도: $speed/초';
  }

  @override
  String fileOpWinTimeRemaining(String time) {
    return '남은 시간: $time';
  }

  @override
  String fileOpWinItemsRemaining(int count, String size) {
    return '남은 항목: $count ($size)';
  }

  @override
  String fileOpWinItemsRemainingNoSize(int count) {
    return '남은 항목: $count';
  }

  @override
  String get drawerArrangeTitle => '사이드 메뉴 정렬';

  @override
  String get drawerArrangeRestore => '기본 순서로 복원';

  @override
  String get drawerArrangeSettingsSubtitle => '보관함, 북마크, 저장소, 카테고리의 순서를 선택';

  @override
  String get backgroundRecordingVideoLabel => '동영상 녹화 중';

  @override
  String get backgroundRecordingAudioLabel => '오디오 녹음 중';

  @override
  String get backgroundRecordingMinimizeTooltip => '백그라운드에서 계속 녹음·녹화';

  @override
  String get backgroundRecordingReturnLabel => '녹음기로 돌아가기';

  @override
  String get backgroundRecordingBusyMessage =>
      '이미 녹음 또는 녹화가 진행 중입니다. 새로 시작하기 전에 먼저 중지하세요.';

  @override
  String get homeTitle => 'Home';

  @override
  String get homeArrangeTitle => '홈 맞춤설정';

  @override
  String get homeArrangeSettingsSubtitle => '홈 화면 섹션 표시, 숨기기 및 순서 변경';

  @override
  String get homeArrangeRestore => '기본값 복원';

  @override
  String get homeAllSectionsHiddenTitle => '홈에 표시할 항목이 없습니다';

  @override
  String get homeAllSectionsHiddenMessage =>
      '모든 섹션이 숨겨져 있습니다. 여기에서 또는 사이드 메뉴의 홈을 길게 눌러 맞춤설정하세요.';

  @override
  String get homeBookmarksEmptyMessage => '아직 북마크가 없습니다';

  @override
  String get pdfViewerSecureSandboxFailed =>
      '보안 샌드박스에서 PDF를 불러오지 못했습니다. 문서를 표시할 수 없습니다.';

  @override
  String get pdfViewerRendererCrashed =>
      '이 문서를 처리하는 중 PDF 렌더러가 예기치 않게 중지되었습니다. 볼트를 보호하기 위해 문서를 닫았습니다.';

  @override
  String get quickCaptureSaveTargetTitle => '어디에 저장할까요?';

  @override
  String get quickCaptureSaveTargetVaultTitle => '볼트';

  @override
  String get quickCaptureSaveTargetVaultSubtitle => '볼트의 잠금을 해제하고 그 안에 저장합니다.';

  @override
  String get quickCaptureSaveTargetAppStorageTitle => '앱 저장소';

  @override
  String get quickCaptureSaveTargetAppStorageSubtitle =>
      '잠금 해제가 필요 없습니다. 볼트로 옮길 때까지 앱 안에서 암호화된 상태로 유지됩니다.';

  @override
  String get quickCaptureSaveTargetDeviceTitle => '기기 폴더';

  @override
  String quickCaptureSaveTargetDeviceSubtitle(String folder) {
    return '$folder에 암호화되지 않은 일반 파일로 저장됩니다. 다른 앱과 휴대폰을 손에 넣은 누구나 볼 수 있습니다.';
  }

  @override
  String get quickCaptureSaveTargetDeviceUnusable =>
      '선택한 폴더를 더 이상 사용할 수 없습니다. 빠른 캡처 설정에서 다시 선택하세요.';

  @override
  String get quickCaptureSavedToAppStorageToast =>
      '앱 저장소에 저장했습니다. 시간이 날 때 볼트로 옮기세요.';

  @override
  String quickCaptureSavedToDeviceToast(String folder) {
    return '$folder에 저장했습니다';
  }

  @override
  String get quickCaptureSaveWithoutUnlockSection => '잠금 해제 없이 저장';

  @override
  String get quickCaptureInboxToggleTitle => '앱 저장소 옵션 제공';

  @override
  String get quickCaptureInboxToggleSubtitle =>
      '볼트로 옮길 시간이 생길 때까지 캡처를 앱 안에서 암호화된 상태로 보관합니다.';

  @override
  String get quickCaptureDeviceToggleTitle => '기기 폴더 옵션 제공';

  @override
  String get quickCaptureDeviceToggleSubtitle =>
      '다른 앱에서 볼 수 있는 암호화되지 않은 파일로 저장합니다. 보호 없이 두어도 괜찮은 캡처에만 사용하세요.';

  @override
  String get quickCaptureDeviceFolderNotChosen => '선택된 폴더 없음';

  @override
  String get quickCaptureDeviceFolderUnusable => '사용할 수 없습니다. 폴더를 다시 선택하세요.';

  @override
  String get quickCaptureInboxEntryTitle => '대기 중인 캡처';

  @override
  String get quickCaptureInboxEntryEmpty => '대기 중인 항목 없음';

  @override
  String quickCaptureInboxEntryCount(int count) {
    return '볼트로 이동 대기 중: $count';
  }

  @override
  String get captureInboxIntro =>
      '볼트의 잠금을 해제하지 않고 저장된 항목입니다. 볼트로 옮길 때까지 앱 안에서 암호화된 상태로 유지됩니다.';

  @override
  String get captureInboxEmpty => '대기 중인 캡처가 없습니다.';

  @override
  String get captureInboxMoveAll => '모두 볼트로 이동';

  @override
  String get captureInboxMoveOne => '볼트로 이동';

  @override
  String get captureInboxPhoto => '사진';

  @override
  String get captureInboxUnreadableTitle => '열 수 없음';

  @override
  String get captureInboxUnreadableHint => '키가 사라져서 삭제만 할 수 있습니다.';

  @override
  String get captureInboxDeleteTitle => '이 캡처를 삭제할까요?';

  @override
  String get captureInboxDeleteBody => '영구적으로 삭제됩니다. 되돌릴 수 없습니다.';

  @override
  String captureInboxMovedToast(String vault) {
    return '$vault(으)로 이동했습니다';
  }

  @override
  String get captureInboxMoveFailed => '일부 캡처를 이동하지 못했습니다. 남은 항목은 아직 여기에 있습니다.';

  @override
  String get animatedThumbnailsLabel => '움직이는 썸네일';

  @override
  String get animatedThumbnailsOffOption => '끄기';

  @override
  String get animatedThumbnailsGifsOption => 'GIF';

  @override
  String get animatedThumbnailsGifsAndVideosOption => 'GIF 및 동영상';

  @override
  String get quickCaptureDefaultTargetTitle => '저장할 때';

  @override
  String get quickCaptureDefaultTargetAskTitle => '매번 묻기';

  @override
  String get quickCaptureDefaultTargetLastTitle => '지난번과 동일';

  @override
  String get quickCaptureDefaultTargetHint =>
      '✓ 버튼을 길게 누르면 해당 캡처 하나만 다른 위치를 선택할 수 있습니다.';

  @override
  String get quickCaptureStashToggleTitle => '촬영 직후 앱 저장소에 바로 저장';

  @override
  String get quickCaptureStashToggleSubtitle =>
      '미리보기도 질문도 없이: 사진이나 촬영을 마친 동영상이 즉시 암호화되어 앱 저장소에 저장되므로 계속 촬영할 수 있습니다. 앱 저장소가 켜져 있어야 합니다.';

  @override
  String get quickCaptureStashSavedToast => '앱 저장소에 저장했습니다';

  @override
  String get actionVerifyHash => '해시 검증';

  @override
  String get actionAnalyzeDirectory => '폴더 분석';

  @override
  String get fileOpDiskFullKept =>
      '디스크 공간이 부족합니다 — 이미 복사된 파일은 유지되었습니다. 공간을 확보한 다음 재개하세요.';

  @override
  String get fileOpDestinationFailing =>
      '대상이 쓰기를 계속 거부하여 전송이 중지되었습니다. 이미 복사된 파일은 유지되었습니다.';

  @override
  String fileOpUnfinishedName(String name) {
    return '$name — 완료되지 않음';
  }

  @override
  String fileOpFilesDoneOfTotal(int done, int total) {
    return '파일 $total개 중 $done개 완료';
  }

  @override
  String get transferStopLock => '볼트가 잠겨 일시 중지됨';

  @override
  String get transferStopProcessEnded => '앱이 닫혀 중단됨';

  @override
  String get transferResumeButton => '재개';

  @override
  String get transferRetryFailedButton => '실패한 파일 다시 시도';

  @override
  String transferUnlockToResume(String name) {
    return '재개하려면 $name의 잠금을 해제하세요';
  }

  @override
  String transferNamesHidden(String name) {
    return '$name의 잠금이 해제될 때까지 파일 이름이 숨겨집니다';
  }

  @override
  String transferFilesSummary(int done, int failed, int pending) {
    return '완료 $done · 실패 $failed · 대기 $pending';
  }

  @override
  String get transferFileDone => '완료';

  @override
  String get transferFileFailed => '실패';

  @override
  String get transferFilePending => '대기 중';

  @override
  String get transferFileRunning => '복사 중';

  @override
  String get transferReasonSourceMissing => '원본을 찾을 수 없음';

  @override
  String get transferReasonUnreadableSource => '원본을 읽을 수 없음';

  @override
  String get transferReasonCopyFailed => '복사할 수 없음';

  @override
  String get transferReasonDestinationWrite => '대상에 쓸 수 없음';

  @override
  String get transferReasonDiskFull => '공간이 부족함';

  @override
  String get transferReasonParentFolder => '해당 폴더를 만들 수 없음';

  @override
  String get transferReasonUnexpected => '예기치 않은 오류';

  @override
  String get transferReasonMoveFailed => '이동할 수 없음';

  @override
  String get transferOriginalNotRemoved => '복사되었으나 원본을 제거할 수 없음';

  @override
  String get transferOriginalsKept => '모든 파일이 복사될 때까지 원본이 유지됩니다';

  @override
  String get transferFileIncomplete => '대상에 불완전한 파일이 있으며 재개 시 교체됩니다';

  @override
  String get transferDiscardTitle => '이 전송을 버리시겠습니까?';

  @override
  String get transferDiscardBody =>
      '이미 복사된 파일은 그대로 유지됩니다. 더 이상 복사하거나 제거하지 않습니다.';

  @override
  String get transferDiscardIncompleteBody =>
      '이미 복사된 파일은 그대로 유지됩니다. 대상의 일부 파일은 불완전한 상태이며, 이를 버리면 자동으로 정리되지 않습니다. 더 이상 복사하거나 제거하지 않습니다.';

  @override
  String get transferDiscardConfirm => '버리기';

  @override
  String get transferReasonSourceChanged => '원본이 변경됨';

  @override
  String get transferReasonAccessDenied => '저장소 접근 필요';

  @override
  String transferStorageUnavailable(String name) {
    return '$name을(를) 사용할 수 없음';
  }

  @override
  String get localTransferRecordsTitle => '재시작 후 로컬 복사 이어서 하기';

  @override
  String get localTransferRecordsSubtitle => '기기 폴더 간 미완료 복사 기록을 암호화하여 보관';

  @override
  String get panicLevel2ShredAppVaultsTitle => '레벨 2에서 앱 저장소의 볼트도 완전 삭제';

  @override
  String get panicLevel2ShredAppVaultsSubtitle =>
      '꺼짐: 볼트 파일은 기기에 남지만 앱은 이를 잊어버립니다. 켜짐: 파일도 0으로 덮어쓴 뒤 삭제합니다. 레벨 3은 항상 완전 삭제합니다.';

  @override
  String get mountAppStorageVaultTitle => '앱 저장소에서 볼트 추가';

  @override
  String get mountAppStorageVaultSubtitle => '비밀번호로 앱 저장소의 볼트 찾기';

  @override
  String get appStorageRecoverTitle => '앱 저장소 볼트';

  @override
  String get appStorageRecoverBody =>
      '비밀번호를 입력하세요. 앱 저장소에서 이 비밀번호로 열리는 볼트는 모두 목록에 다시 추가됩니다. 열리는 볼트가 없으면 아무 일도 일어나지 않고 아무것도 표시되지 않습니다.';

  @override
  String get appStorageRecoverAction => '볼트 찾아서 추가';

  @override
  String get appStorageRecoverSearching => '앱 저장소 검색 중…';

  @override
  String get lockAppOnSessionLockTitle => 'Lock App When the Computer Locks';

  @override
  String get lockAppOnSessionLockSubtitle =>
      'Show the lock screen as soon as you lock your computer or it goes to sleep';

  @override
  String get screenLockOnlyAutoLockOptionSubtitleDesktop =>
      'Locks only when you lock your computer or it goes to sleep — not when the app is backgrounded';

  @override
  String get transferDiscardDeleteTitle => '이 삭제를 취소할까요?';

  @override
  String get transferDiscardDeleteBody =>
      '이미 삭제된 항목은 그대로 삭제된 상태로 유지됩니다. 더 이상 삭제되지 않습니다.';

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
  String get transferPickFolderAgain => '폴더 다시 선택';

  @override
  String transferFolderAccessLost(String name) {
    return '$name에 대한 접근 권한을 잃었습니다. 계속하려면 폴더를 다시 선택하세요.';
  }

  @override
  String get transferFolderNotSame => '파일이 복사된 폴더가 아닙니다.';

  @override
  String get autoSyncIncludeLabel => '일치하는 항목만 동기화';

  @override
  String get autoSyncIncludeHelper =>
      '비워 두면 모두 동기화합니다. 한 줄에 패턴 하나: *.pdf는 위치와 관계없이 해당 파일을 선택하고, Photos는 이름이 같은 폴더 안의 모든 항목을 선택하며, Projects/2024는 동기화 루트에서 해당 경로를 선택합니다. 아래의 건너뛰기 목록이 계속 우선합니다.';

  @override
  String get autoSyncDeleteSourceAfterExportTitle => '내보낸 후 볼트 파일 삭제';

  @override
  String get autoSyncDeleteSourceAfterExportSubtitle =>
      '볼트 → 폴더 동기화에서만 적용됩니다. 폴더 복사본이 확정되고 SHA-256이 일치하면 볼트 파일을 삭제합니다. 폴더의 복사본은 암호화되지 않습니다.';

  @override
  String get autoSyncDeleteAfterExportWarningTitle => '볼트에서 파일을 삭제할까요?';

  @override
  String get autoSyncDeleteAfterExportWarningMessage =>
      '이 옵션을 켜면 이 규칙이 볼트 밖으로 복사한 모든 파일은 폴더의 복사본이 SHA-256으로 검증된 뒤 볼트에서 삭제됩니다. 이후에는 폴더의 복사본만 남으며 VaultExplorer는 이를 암호화하지 않습니다. 볼트 복사본을 삭제해도 되는 경우에만 계속하세요.';

  @override
  String get autoSyncDeleteUnavailableWhileMoving =>
      '복사 후 원본 파일을 삭제하는 동안에는 사용되지 않습니다.';

  @override
  String get transferImportPickAgain => '나머지를 가져오려면 파일을 다시 선택하세요.';

  @override
  String get transferReasonInvalidName => '여기서는 사용할 수 없는 이름';

  @override
  String get transferArchiveRestart =>
      '처음부터 다시 시작합니다. 불완전한 압축 파일이 남아 있을 수 있습니다.';

  @override
  String get transferExtractRestart =>
      '처음부터 다시 시작합니다. 일부 파일은 이미 압축 해제되었을 수 있습니다.';

  @override
  String get transferArchiveRemovePartial => '불완전한 압축 파일 삭제';

  @override
  String get transferArchiveRemoveConfirm =>
      '이 압축 파일을 삭제할까요? 앱이 멈췄을 때 작성 중이었으며 불완전할 수 있습니다.';

  @override
  String get dropImportCannotDropHere => '여기에는 파일을 놓을 수 없습니다.';

  @override
  String get sectionMessages => '메시지';

  @override
  String get toastModeLabel => '팝업 메시지';

  @override
  String get toastModeAll => '모두';

  @override
  String get toastModeAllDesc => '확인, 경고, 오류';

  @override
  String get toastModeProblems => '문제만';

  @override
  String get toastModeProblemsDesc => '경고와 오류';

  @override
  String get toastModeOffDesc => '표시 안 함(오류 포함)';

  @override
  String get mountLocationTitle => '마운트 위치';

  @override
  String get mountLocationAutomatic => '자동';

  @override
  String get mountLocationAutomaticWindows => '사용 가능한 드라이브 문자 (Z:부터 아래로)';

  @override
  String get mountLocationAutomaticLinux => '앱 데이터 디렉터리 안의 폴더';

  @override
  String get mountLocationDriveLetter => '드라이브 문자';

  @override
  String get mountLocationDriveLetterHint =>
      '첫 번째 볼트가 이 문자를 사용하고, 이후 볼트는 뒤따르는 사용 가능한 문자를 사용합니다';

  @override
  String get mountLocationFolder => '폴더';

  @override
  String get mountLocationFolderHint => '각 볼트는 선택한 폴더의 하위 폴더로 마운트됩니다';

  @override
  String get mountFolderTitle => '마운트 폴더';

  @override
  String get desktopExposeVaultWindowsTitle => '드라이브 또는 폴더로 노출';

  @override
  String get desktopExposeVaultLinuxTitle => '폴더로 노출';

  @override
  String get desktopExposeVaultSubtitle =>
      '잠금 해제된 동안 시스템 파일 관리자에서 복호화된 파일에 접근할 수 있게 합니다';

  @override
  String get desktopDefaultExposeTitle => '잠금 해제 시 보관함 노출';

  @override
  String get desktopDefaultExposeWindowsSubtitle =>
      '보관함별로 따로 지정하지 않으면 자동으로 드라이브 또는 폴더로 마운트합니다';

  @override
  String get desktopDefaultExposeLinuxSubtitle =>
      '보관함별로 따로 지정하지 않으면 자동으로 폴더로 마운트합니다';

  @override
  String get mountLocationUseGlobalDefault => '전역 기본값 사용';

  @override
  String mountLocationInheritSummary(String effective) {
    return '설정 따름 ($effective)';
  }

  @override
  String get mountLocationEffectiveAutoWindows => '자동 (Z:부터 역순)';

  @override
  String get mountLocationEffectiveAutoLinux => '기본 앱 폴더';

  @override
  String get mountLocationChooseFolder => '폴더 선택…';

  @override
  String get desktopMountActiveAtLabel => '마운트 위치';

  @override
  String desktopMountUnavailableBanner(String reason) {
    return '시스템 마운트를 사용할 수 없음: $reason';
  }

  @override
  String get desktopExposeFolderMenu => '파일 관리자에 노출';

  @override
  String get desktopExposedFolderSettingsMenu => 'OS 마운트 설정';

  @override
  String get mirrorCacheSettingsTitle => '저장소 캐시';

  @override
  String get mirrorCacheSettingsSubtitle => '외부 파일의 임시 사본';

  @override
  String get mirrorCacheExplain =>
      '클라우드 등 외부 폴더의 파일은 사용하는 동안 여기에 임시로 복사됩니다. SD 카드와 USB 드라이브는 직접 읽습니다.';

  @override
  String get mirrorCacheInUseTitle => '사용 중';

  @override
  String mirrorCacheInUseValue(String used, String limit) {
    return '$used / $limit';
  }

  @override
  String get mirrorCacheClearTitle => '캐시 지우기';

  @override
  String get mirrorCacheClearSubtitle => '필요할 때 파일을 다시 가져옵니다';

  @override
  String mirrorCacheClearedMessage(String size) {
    return '$size 확보됨';
  }

  @override
  String get mirrorCacheClearFailedMessage => '캐시를 지우지 못했습니다';

  @override
  String get mirrorCacheLimitSection => '크기 제한';

  @override
  String get mirrorCacheLimitAuto => '자동';

  @override
  String get mirrorCacheLimitAutoSubtitle => '여유 공간에 맞춰 조정';

  @override
  String get mirrorCacheLoadFailed => '캐시 정보를 불러올 수 없습니다';

  @override
  String get trayMenuNewWindow => '새 창';

  @override
  String get sectionMusicPlayer => '음악 플레이어';

  @override
  String get useWaveformTimelineTitle => '파형 타임라인';

  @override
  String get useAmbientBackgroundTitle => '앰비언트 배경';

  @override
  String get useAmbientBackgroundSubtitle => '앨범 커버의 색상으로 음악 플레이어 배경에 색을 입힙니다.';

  @override
  String get exposureLockConflictTitle => '다른 앱이 사용하기 전에 잠깁니다';

  @override
  String get exposureLockConflictMessage =>
      '\'즉시\'로 설정된 볼트는 이 앱을 떠나는 순간 잠기며, 다른 앱은 이 앱이 백그라운드에 있는 동안에만 공개된 볼트에 접근할 수 있습니다. \'화면 잠금만\'을 사용하면 화면이 꺼질 때까지 계속 사용할 수 있습니다.';

  @override
  String get exposureLockConflictUseScreenLockOnly => '\'화면 잠금만\' 사용';

  @override
  String get exposureLockConflictKeepImmediately => '\'즉시\' 유지';

  @override
  String get exposureLockConflictHint =>
      '\'즉시\'로 설정하면 이 볼트는 앱을 떠나자마자 잠기므로 다른 앱에서 사용할 수 없습니다. \'화면 잠금만\'을 사용하면 화면이 꺼질 때까지 계속 사용할 수 있습니다.';

  @override
  String get immediateAutoLockOptionSubtitleDesktop =>
      '컴퓨터를 잠그거나 절전 모드로 전환될 때, 그리고 앱을 떠났다가 돌아올 때 잠깁니다';

  @override
  String get exposureLockConflictHintInherited =>
      '이 볼트는 앱 전체의 \'즉시\' 잠금 설정을 따르므로 앱을 떠나자마자 잠기고 다른 앱에서 사용할 수 없습니다. \'화면 잠금만\'을 사용하면 화면이 꺼질 때까지 계속 사용할 수 있습니다.';

  @override
  String get sectionReset => '초기화';

  @override
  String get eraseAppDataTitle => '모든 앱 데이터 지우기';

  @override
  String get eraseAppDataSubtitle =>
      '이 컴퓨터에서 설정, 저장된 비밀번호, 보관함 목록을 삭제합니다. 보관함 파일은 유지됩니다.';

  @override
  String get eraseAppDataConfirmBody =>
      '이 사용자 계정의 설정, 앱 잠금, 저장된 비밀번호, 보관함 목록이 삭제됩니다. 보관함 파일은 삭제되지 않습니다. 먼저 실행 중인 다른 VaultExplorer를 모두 종료하세요. 완료되면 앱이 종료됩니다. 되돌릴 수 없습니다.';

  @override
  String get eraseAppDataConfirmAction => '지우고 종료';

  @override
  String get eraseAppDataLockFirst => '앱 데이터를 지우기 전에 모든 보관함을 잠그세요.';

  @override
  String eraseAppDataFailed(String items) {
    return '일부 데이터를 지우지 못했습니다. VaultExplorer를 종료하고 직접 삭제하세요:\n$items';
  }

  @override
  String get defaultFolderSetTitle => '기본 대상 폴더로 설정';

  @override
  String get defaultFolderSetSubtitle =>
      '다음부터 이 폴더가 자동으로 선택됩니다. 한 번만 다른 폴더를 선택할 수도 있습니다.';

  @override
  String get defaultFolderBadge => '기본';

  @override
  String get chooseDifferentFolderButton => '다른 폴더 선택';

  @override
  String useDefaultFolderButton(String folder) {
    return '기본 폴더 사용: $folder';
  }

  @override
  String get clearDefaultFolderButton => '기본값 지우기';

  @override
  String get defaultFolderUnavailableMessage =>
      '기본 폴더를 더 이상 사용할 수 없습니다. 폴더를 다시 선택하세요.';

  @override
  String get defaultFolderSheetTitle => '대상 폴더';

  @override
  String defaultFolderSheetUseButton(String folder) {
    return '$folder에 저장';
  }

  @override
  String get qrImportDialogTitle => 'QR 코드 가져오기';

  @override
  String get qrImportDialogHint => 'QR 코드 이미지를 선택하거나 Ctrl+V로 스크린샷을 붙여넣으세요.';

  @override
  String get qrImportChoosePicture => '이미지 선택…';

  @override
  String get qrImportPasteFromClipboard => '클립보드에서 붙여넣기';

  @override
  String get qrImportReading => '이미지를 읽는 중…';

  @override
  String get qrImportNoCodeFound =>
      '이 이미지에서 QR 코드를 찾지 못했습니다. 더 선명하거나 더 큰 이미지를 사용해 보세요.';

  @override
  String get qrImportUnsupportedPicture =>
      '이 형식의 이미지는 읽을 수 없습니다. PNG, JPEG 또는 WebP를 사용하세요.';

  @override
  String get qrImportClipboardEmpty => '클립보드에 이미지가 없습니다.';

  @override
  String get qrImportFailed => '이 이미지를 읽을 수 없습니다.';

  @override
  String get qrImportPictureTypes => '이미지';

  @override
  String get authenticatorImportQrSubtitleDesktop =>
      '이미지 또는 클립보드에서: 단일 코드 또는 Google Authenticator 이전용 QR 코드';

  @override
  String get maskHideAfterTitle => '나간 후 볼트 숨기기';

  @override
  String get maskHideAfterConfirmTitle => '나간 후에도 볼트를 열어 둘까요?';

  @override
  String get maskHideAfterConfirmMessage =>
      '이 시간 동안에는 잠금이 해제된 휴대폰을 사용하는 누구나 볼트를 열 수 있습니다. 화면을 끄거나 제목을 길게 누르면 숨겨집니다.';

  @override
  String get maskHideAfterConfirmButton => '열어 두기';

  @override
  String get maskHideAfterLockConflictTitle => '나가면 볼트가 잠깁니다';

  @override
  String maskHideAfterLockConflictMessage(String time) {
    return '앱을 나가는 순간 탭이 닫히므로 로컬 저장소만 계속 표시됩니다. 대신 $time 후에 볼트를 잠글까요?';
  }

  @override
  String maskHideAfterLockConflictUse(String time) {
    return '$time 후 잠금';
  }

  @override
  String get credentialsSectionHeader => '자동 완성 및 패스키';

  @override
  String get credentialsAutofillTitle => '자동 완성';

  @override
  String get credentialsPasskeysTitle => '패스키';

  @override
  String get credentialsPasskeysSubtitle => 'Android 설정에서 지정';

  @override
  String get credentialsKeyboardTitle => '비공개 키보드';

  @override
  String get credentialsStatusOn => '켜짐';

  @override
  String get credentialsStatusOff => '꺼짐';

  @override
  String get credentialsVerifyTitle => '입력 전 본인 확인';

  @override
  String get credentialsKeyboardLettersTitle => '비공개 키보드 문자 입력';

  @override
  String get credentialsKeyboardLettersSubtitle => '직접 입력할 수 있는 ABC 키를 추가합니다';

  @override
  String get credentialsOpenFailed => '설정을 열 수 없음';

  @override
  String get fieldPasskey => '패스키';

  @override
  String get credentialsAutoLockHint => '자동 잠금이 “즉시”이면 입력 전에 보관함이 닫힙니다.';

  @override
  String get authenticatorTabCodes => '코드';

  @override
  String get authenticatorTabItems => '모든 항목';

  @override
  String get itemsFilterAll => '전체';

  @override
  String get itemsAllVaults => '모든 금고';

  @override
  String get itemsSortRecentlyModified => '최근 수정순';

  @override
  String get itemsEmptyStateTitle => '아직 항목이 없습니다';

  @override
  String get itemsEmptyStateMessage =>
      '열린 금고의 로그인, 메모, 카드 및 기타 보안 항목이 여기에 표시됩니다.';

  @override
  String get secureItemsTitle => '보안 항목';

  @override
  String get customFieldsSectionLabel => '사용자 지정 필드';

  @override
  String get addCustomField => '사용자 지정 필드 추가';

  @override
  String get customFieldNameLabel => '필드 이름';

  @override
  String get customFieldValueLabel => '값';

  @override
  String get customFieldHideValue => '값 숨기기';

  @override
  String get customFieldNameRequired => '모든 사용자 지정 필드에 이름을 입력하세요.';

  @override
  String customFieldNameInUse(String name) {
    return '\"$name\" 필드가 이미 있습니다.';
  }

  @override
  String get qrResultAuthenticatorCode => '인증 코드';

  @override
  String get qrResultAuthenticatorExport => '인증 앱 내보내기';

  @override
  String get qrResultAgeFile => 'age 파일';

  @override
  String get qrResultLink => '링크';

  @override
  String get qrResultSms => '문자 메시지';

  @override
  String get qrResultWifi => 'Wi-Fi 네트워크';

  @override
  String get qrResultContact => '연락처';

  @override
  String get qrResultText => '텍스트';

  @override
  String get qrActionCopyPassword => '비밀번호 복사';

  @override
  String get qrActionSaveFile => '파일로 저장';

  @override
  String get qrNeedsVault => '먼저 볼트를 잠금 해제하세요';

  @override
  String get qrOpenFailed => '열 수 있는 앱이 없습니다';

  @override
  String get qrSaveFailed => '저장할 수 없습니다';

  @override
  String qrImportAccountsTitle(int count) {
    return '찾은 계정: $count';
  }

  @override
  String qrImportAccountsMessage(String vault) {
    return '“$vault”(으)로 가져올까요?';
  }

  @override
  String qrFileSaved(String name) {
    return '$name 저장됨';
  }

  @override
  String get decryptPromptTitle => '암호화된 파일';

  @override
  String get decryptPromptViewOnly => '보기만';

  @override
  String get decryptPromptViewOnlyHint => '메모리에서 복호화합니다. 파일은 생성되지 않습니다.';

  @override
  String get decryptPromptDecryptHere => '여기에 복호화';

  @override
  String get decryptPromptDeleteEncrypted => '복호화 후 암호화 파일 삭제';

  @override
  String get decryptPromptTooLarge =>
      '너무 커서 저장하지 않고는 볼 수 없습니다. ‘여기에 복호화’를 사용하세요.';

  @override
  String get decryptPromptFailed => '파일을 복호화할 수 없습니다';

  @override
  String get decryptPromptDone => '파일을 복호화했습니다';

  @override
  String get otpQrWarning => '스캔하는 사람은 누구나 코드를 생성할 수 있습니다.';

  @override
  String get otpQrShow => '표시';

  @override
  String get otpQrFailed => 'QR 코드를 만들 수 없습니다';

  @override
  String get additionalWebsiteLabel => '추가 웹사이트';

  @override
  String get addWebsiteButton => '웹사이트 추가';

  @override
  String get passkeysSectionLabel => '패스키';

  @override
  String get passkeyRemovalHint => '삭제한 패스키는 저장할 때 지워지며 되돌릴 수 없습니다.';

  @override
  String get attachmentsSectionLabel => '첨부 파일';

  @override
  String get attachFileButton => '파일 첨부';

  @override
  String attachmentsTooLarge(int limit) {
    return '항목 하나에는 파일을 최대 $limit MB까지 첨부할 수 있습니다.';
  }

  @override
  String attachmentReadFailed(String name) {
    return '$name 파일을 읽을 수 없습니다.';
  }

  @override
  String get attachmentSaveCopy => '사본 저장';

  @override
  String attachmentSaved(String name) {
    return '$name 저장됨';
  }

  @override
  String get attachmentSaveFailed => '파일을 저장할 수 없습니다.';

  @override
  String get attachmentCopyTitle => '암호화되지 않은 사본을 저장할까요?';

  @override
  String attachmentCopyMessage(String name) {
    return '$name 파일이 보관소 밖에 암호화되지 않은 상태로 저장됩니다. 해당 폴더에 같은 이름의 파일이 있으면 대체됩니다.';
  }

  @override
  String passwordInterchangeAttachmentsOmitted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '첨부 파일 $count개는 포함되지 않습니다. 파일은 KeePass(.kdbx) 내보내기에만 담을 수 있습니다.',
    );
    return '$_temp0';
  }

  @override
  String passwordInterchangePasskeysUnusable(int count) {
    return '해당 앱에서 로그인에 사용할 수 없는 패스키(지원되지 않는 키 유형): $count. 보관함에도 그대로 두세요.';
  }

  @override
  String get passwordInterchangeExportPasswordOptional =>
      '선택 사항입니다. 비워 두면 암호화 없이 내보냅니다.';

  @override
  String passwordInterchangeCodesLeftOut(int count) {
    return '이 앱에서 지원하지 않아 제외한 코드: $count.';
  }

  @override
  String get passwordInterchangeShowQrCodes => 'QR 코드 표시';

  @override
  String get passwordInterchangeQrInstructions =>
      'Google OTP에서 계정 이전, 계정 가져오기를 차례로 선택한 다음 각 코드를 스캔하세요.';

  @override
  String get passwordInterchangeQrFailed => '이 QR 코드를 만들 수 없습니다.';

  @override
  String get textEditorEditSource => '소스 편집';

  @override
  String get keyboardShortcutsTitle => '키보드 단축키';

  @override
  String get keyboardShortcutsSubtitle => '키보드 단축키 보기 및 다시 지정';

  @override
  String get keyboardShortcutsSearchHint => '단축키 또는 키 검색';

  @override
  String get keyboardShortcutsFilterAll => '전체';

  @override
  String get keyboardShortcutsResetAll => '모두 초기화';

  @override
  String get keyboardShortcutsResetAllTitle => '모든 단축키를 초기화하시겠습니까?';

  @override
  String get keyboardShortcutsResetAllMessage => '모든 키보드 단축키를 기본 키 설정으로 되돌립니다.';

  @override
  String get keyboardShortcutsResetOneTooltip => '기본값으로 초기화';

  @override
  String get keyboardShortcutsModifiedLabel => '수정됨';

  @override
  String get keyboardShortcutsUnboundLabel => '지정 안 됨';

  @override
  String get keyboardShortcutsFixedLabel => '고정됨';

  @override
  String get keyboardShortcutsNoResults => '일치하는 단축키 없음';

  @override
  String keyboardShortcutsConflictBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '단축키 충돌 $count건이 감지되었습니다. 강조 표시된 키를 다시 지정하거나 지우세요.',
    );
    return '$_temp0';
  }

  @override
  String keyboardShortcutsConflictTooltip(String other) {
    return '$other와(과) 충돌';
  }

  @override
  String get keyboardShortcutsRebindPrompt => '키 조합을 누르세요';

  @override
  String get keyboardShortcutsRebindHint =>
      'Esc를 눌러 취소하거나 아래 버튼을 사용해 지우거나 초기화하세요.';

  @override
  String keyboardShortcutsCurrentLabel(String keys) {
    return '현재: $keys';
  }

  @override
  String keyboardShortcutsDefaultLabel(String keys) {
    return '기본값: $keys';
  }

  @override
  String get keyboardShortcutsClearButton => '지우기';

  @override
  String get keyboardShortcutsUseEscapeButton => 'Esc 사용';

  @override
  String get keyboardShortcutsReplaceButton => '바꾸기';

  @override
  String keyboardShortcutsAlreadyUsedMessage(
    String keys,
    String action,
    String group,
  ) {
    return '$keys 키는 이미 \"$action\"($group)에서 사용 중입니다. 바꾸면 기존 지정이 해제됩니다.';
  }

  @override
  String keyboardShortcutsAlreadyUsedMultipleMessage(
    String keys,
    String others,
  ) {
    return '$keys 키는 이미 $others에서 사용 중입니다. 바꾸면 기존 지정이 해제됩니다.';
  }

  @override
  String get keyboardShortcutsGroupApp => '앱 및 탭';

  @override
  String get keyboardShortcutsGroupFileBrowser => '파일 관리자';

  @override
  String get keyboardShortcutsGroupMediaViewer => '미디어 뷰어';

  @override
  String get keyboardShortcutsGroupTextEditor => '텍스트 편집기';

  @override
  String get keyboardShortcutsGroupPdfViewer => 'PDF 뷰어';

  @override
  String get keyboardShortcutsGroupComicReader => '만화 및 도서 리더';

  @override
  String get keyboardShortcutsGroupImageEditor => '이미지 편집기';

  @override
  String get keyboardShortcutsGroupAuthenticator => '인증기';

  @override
  String get shortcutAppOpenSettings => '설정 열기';

  @override
  String get shortcutAppShowShortcuts => '키보드 단축키 표시';

  @override
  String get shortcutAppNewWindow => '새 창';

  @override
  String get shortcutTabNew => '새 탭';

  @override
  String get shortcutTabClose => '탭 닫기';

  @override
  String get shortcutTabNext => '다음 탭';

  @override
  String get shortcutTabPrevious => '이전 탭';

  @override
  String get shortcutTabJump => '탭 1–8 / 마지막 탭으로 이동';

  @override
  String get shortcutBrowserBack => '뒤로';

  @override
  String get shortcutBrowserForward => '앞으로';

  @override
  String get shortcutBrowserUp => '상위 폴더로';

  @override
  String get shortcutBrowserEditPath => '경로 편집';

  @override
  String get shortcutBrowserSearch => '폴더에서 검색';

  @override
  String get shortcutBrowserRefresh => '새로 고침';

  @override
  String get shortcutBrowserNewFolder => '새 폴더';

  @override
  String get shortcutBrowserSelectAll => '모두 선택';

  @override
  String get shortcutBrowserCopy => '복사';

  @override
  String get shortcutBrowserCut => '잘라내기';

  @override
  String get shortcutBrowserPaste => '붙여넣기';

  @override
  String get shortcutBrowserRename => '이름 바꾸기';

  @override
  String get shortcutBrowserDelete => '삭제';

  @override
  String get shortcutBrowserOpen => '선택한 항목 열기';

  @override
  String get shortcutBrowserClearSelection => '선택 해제';

  @override
  String get shortcutBrowserJumpFirst => '첫 번째 항목으로 이동';

  @override
  String get shortcutBrowserJumpLast => '마지막 항목으로 이동';

  @override
  String get shortcutBrowserArrows => '선택 이동 (Shift를 누른 채 확장)';

  @override
  String get shortcutBrowserTypeAhead => '이름으로 항목 이동';

  @override
  String get shortcutBrowserTypeAheadKey => '문자 입력';

  @override
  String get shortcutMediaPlayPause => '재생 / 일시정지';

  @override
  String get shortcutMediaSeekBack => '5초 뒤로 / 이전 이미지';

  @override
  String get shortcutMediaSeekForward => '5초 앞으로 / 다음 이미지';

  @override
  String get shortcutMediaSeekHint => '동영상에서 Shift를 누르면 30초 이동';

  @override
  String get shortcutMediaSeekBack10 => '10초 뒤로';

  @override
  String get shortcutMediaSeekForward10 => '10초 앞으로';

  @override
  String get shortcutMediaVolumeUp => '음량 높이기';

  @override
  String get shortcutMediaVolumeDown => '음량 낮추기';

  @override
  String get shortcutMediaMute => '음소거 전환';

  @override
  String get shortcutMediaSpeedDown => '재생 속도 느리게';

  @override
  String get shortcutMediaSpeedUp => '재생 속도 빠르게';

  @override
  String get shortcutMediaJumpStart => '처음으로 이동';

  @override
  String get shortcutMediaJumpEnd => '끝으로 이동';

  @override
  String get shortcutMediaSubtitles => '자막 전환';

  @override
  String get shortcutMediaAbLoop => 'A-B 구간 반복';

  @override
  String get shortcutMediaNext => '다음 파일';

  @override
  String get shortcutMediaPrevious => '이전 파일';

  @override
  String get shortcutMediaCopyImage => '이미지를 클립보드에 복사';

  @override
  String get shortcutMediaRotate => '90° 회전';

  @override
  String get shortcutMediaFileInfo => '파일 정보';

  @override
  String get shortcutMediaBookmark => '북마크';

  @override
  String get shortcutMediaThumbnails => '썸네일 캐러셀';

  @override
  String get shortcutMediaOpenWith => '다른 앱으로 열기';

  @override
  String get shortcutMediaRename => '이름 바꾸기';

  @override
  String get shortcutMediaDelete => '삭제';

  @override
  String get shortcutMediaToggleUi => '컨트롤 표시 / 숨기기';

  @override
  String get shortcutMediaFullscreen => '전체 화면 전환';

  @override
  String get shortcutMediaClose => '캐러셀 / 뷰어 닫기';

  @override
  String get shortcutMediaJumpPercent => '동영상의 0%–90% 위치로 이동';

  @override
  String get shortcutEditorSave => '저장';

  @override
  String get shortcutEditorFind => '찾기';

  @override
  String get shortcutEditorFindNext => '다음 찾기 (서식 있는 텍스트)';

  @override
  String get shortcutEditorFindPrevious => '이전 찾기 (서식 있는 텍스트)';

  @override
  String get shortcutEditorGoToLine => '줄로 이동';

  @override
  String get shortcutEditorUndo => '실행 취소';

  @override
  String get shortcutEditorRedo => '다시 실행';

  @override
  String get shortcutEditorSelectAll => '모두 선택';

  @override
  String get shortcutEditorToggleComment => '주석 전환';

  @override
  String get shortcutEditorWordWrap => '자동 줄 바꿈 전환';

  @override
  String get shortcutEditorMoveLineUp => '줄 위로 이동';

  @override
  String get shortcutEditorMoveLineDown => '줄 아래로 이동';

  @override
  String get shortcutEditorIndent => '들여쓰기';

  @override
  String get shortcutEditorOutdent => '내어쓰기';

  @override
  String get shortcutEditorCloseTab => '탭 닫기';

  @override
  String get shortcutEditorNextTab => '다음 탭';

  @override
  String get shortcutEditorPreviousTab => '이전 탭';

  @override
  String get shortcutPdfFind => '찾기';

  @override
  String get shortcutPdfFindNext => '다음 찾기';

  @override
  String get shortcutPdfFindPrevious => '이전 찾기';

  @override
  String get shortcutPdfPrint => '인쇄';

  @override
  String get shortcutPdfZoomIn => '확대';

  @override
  String get shortcutPdfZoomOut => '축소';

  @override
  String get shortcutPdfFitZoom => '창에 맞추기';

  @override
  String get shortcutPdfCopy => '선택 영역 복사';

  @override
  String get shortcutPdfSelectAll => '모두 선택';

  @override
  String get shortcutPdfPageNext => '다음 화면';

  @override
  String get shortcutPdfPagePrevious => '이전 화면';

  @override
  String get shortcutPdfFirstPage => '첫 페이지';

  @override
  String get shortcutPdfLastPage => '마지막 페이지';

  @override
  String get shortcutPdfScroll => '세로 스크롤';

  @override
  String get shortcutPdfPanOrTurn => '이동 또는 페이지 넘기기';

  @override
  String get shortcutPdfClose => '찾기 또는 뷰어 닫기';

  @override
  String get shortcutComicNextPage => '다음 페이지';

  @override
  String get shortcutComicPreviousPage => '이전 페이지';

  @override
  String get shortcutComicScrollDown => '아래로 스크롤';

  @override
  String get shortcutComicScrollUp => '위로 스크롤';

  @override
  String get shortcutComicFirstPage => '첫 페이지';

  @override
  String get shortcutComicLastPage => '마지막 페이지';

  @override
  String get shortcutComicTurnDirection => '페이지 넘기기 (읽기 방향 따름)';

  @override
  String get shortcutComicClose => '리더 닫기';

  @override
  String get shortcutImageEditorUndo => '실행 취소';

  @override
  String get shortcutImageEditorSave => '저장';

  @override
  String get shortcutImageEditorClose => '도구 취소 또는 닫기';

  @override
  String get shortcutAuthSearch => '검색에 포커스';

  @override
  String get shortcutAuthRefresh => '새로 고침';

  @override
  String get rootFolderFull =>
      '여유 공간이 있지만 최상위 폴더가 가득 찼습니다. 파일을 삭제하거나 하위 폴더로 옮긴 후 다시 시도하세요.';

  @override
  String get externalReadCompatTitle => '외부 앱 호환 모드';

  @override
  String get externalReadCompatSubtitle =>
      '스트리밍에 실패하는 기기에서 외부 앱의 검은 화면이나 재생 오류를 해결합니다. 여는 속도가 느려집니다: 먼저 파일 전체를 복호화하며, 파일 크기 + 256 MB의 여유 공간이 필요하고, 연결 해제된 임시 사본을 앱 전용 저장소에 저장합니다(금고를 잠그면 삭제됨).';

  @override
  String get externalReadCompatUpdateErrorMessage => '외부 앱 호환 모드를 업데이트할 수 없습니다';

  @override
  String get externalReadPrepareTitle => '파일 준비 중…';

  @override
  String get externalReadPrepareStarting => '준비 중…';

  @override
  String externalReadPrepareProgress(String done, String total) {
    return '$done / $total';
  }

  @override
  String get externalReadPrepareCancelling => '취소 중…';

  @override
  String get externalReadCacheTitle => '임시 사본';

  @override
  String get externalReadCacheSubtitle =>
      '금고 잠금이 해제된 상태에서도 캐시된 사본을 지웁니다. 현재 읽고 있는 외부 앱은 중단되며 다시 열어야 합니다.';

  @override
  String get externalReadCacheClearButton => '지우기';

  @override
  String get externalReadCacheLoadFailed => '사용량을 불러올 수 없음';

  @override
  String get textEditorDefaultEncodingLabel => '기본 인코딩';

  @override
  String get textEditorDefaultEncodingDescription =>
      'BOM이 없고 올바른 UTF-8이 아닌 파일에 사용됩니다';

  @override
  String textEditorDefaultEncodingUnsupported(String encoding) {
    return '이 플랫폼에서는 $encoding을(를) 지원하지 않아 UTF-8을 사용합니다';
  }

  @override
  String get textEditorEncodingSearchHint => '인코딩 검색…';
}
