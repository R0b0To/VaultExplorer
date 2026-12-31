// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get usbAttachPromptTitle => 'Mostrar aviso de conexión USB';

  @override
  String get usbAttachPromptSubtitle =>
      'Muestra el aviso de Android al conectar una unidad USB. «Montar unidad USB» sigue funcionando si lo desactivas.';

  @override
  String get usbAttachPromptUpdateErrorMessage =>
      'No se pudo cambiar la opción de conexión USB.';

  @override
  String get cancel => 'Cancelar';

  @override
  String get close => 'Cerrar';

  @override
  String get search => 'Buscar';

  @override
  String get goBack => 'Volver';

  @override
  String xOfYCounter(int current, int total) {
    return '$current / $total';
  }

  @override
  String get pdfViewerGoToPageTitle => 'Ir a la página';

  @override
  String pdfViewerPageNumberHint(int pageCount) {
    return 'Número de página (1 - $pageCount)';
  }

  @override
  String get pdfViewerPageLabel => 'Página';

  @override
  String get pdfViewerGoButton => 'Ir';

  @override
  String get pdfViewerPrintTooltip => 'Imprimir documento';

  @override
  String get pdfViewerPrintFailed => 'Error al imprimir';

  @override
  String get pdfViewerLoadingDocument => 'Cargando documento…';

  @override
  String get pdfViewerCannotOpenTitle => 'No se puede abrir el PDF';

  @override
  String get pdfViewerEditUnavailable =>
      'La edición no está disponible para este documento';

  @override
  String get paste => 'Pegar';

  @override
  String get clear => 'Borrar';

  @override
  String clipboardTooltipInteractive(String verb, int count) {
    return '$verb ($count) — Toca para ver detalles, mantén pulsado para pegar';
  }

  @override
  String clipboardTooltipViewOnly(String verb, int count) {
    return '$verb ($count) — Detalles del portapapeles';
  }

  @override
  String clipboardSourceLabel(String source) {
    return 'Origen: $source';
  }

  @override
  String get clipboardDefaultSourceName => 'Bóveda';

  @override
  String clipboardHeaderCount(String verb, num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementos',
      one: '1 elemento',
    );
    return '$verb $_temp0';
  }

  @override
  String clipboardMoreItems(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count elementos más',
      one: '+1 elemento más',
    );
    return '$_temp0';
  }

  @override
  String get advancedParametersTitle => 'Parámetros avanzados';

  @override
  String get encryptionAlgorithmLabel => 'Algoritmo de cifrado';

  @override
  String get hashAlgorithmLabel => 'Algoritmo hash';

  @override
  String get clipboardVerbCopying => 'Copiando';

  @override
  String clipboardFromSourceSuffix(String source) {
    return ' desde \"$source\"';
  }

  @override
  String get clipboardOpenContainerToPaste => 'Abre un contenedor para pegar';

  @override
  String get keyfilesOptionalLabel => 'Archivos clave (opcional)';

  @override
  String get addFile => 'Añadir archivo';

  @override
  String get noKeyfilesAttached => 'No hay archivos clave adjuntos';

  @override
  String multiOpLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transferencias',
      one: '1 transferencia',
    );
    return '$_temp0';
  }

  @override
  String get thumbnailSizeResolutionLabel => 'Tamaño de miniatura (resolución)';

  @override
  String get jpegCompressionQualityLabel => 'Calidad de compresión JPEG';

  @override
  String get done => 'Hecho';

  @override
  String get confirm => 'Confirmar';

  @override
  String get couldNotPickKeyfiles =>
      'No se pudieron seleccionar los archivos clave';

  @override
  String get filesystemLabelEncryptedVault => 'esta bóveda cifrada';

  @override
  String get filesystemLabelThisContainer => 'este contenedor';

  @override
  String get nounFile => 'archivo';

  @override
  String get nounFolder => 'carpeta';

  @override
  String get nounFileCapitalized => 'Archivo';

  @override
  String get nounFolderCapitalized => 'Carpeta';

  @override
  String get unitBytes => 'bytes';

  @override
  String get unitCharacters => 'caracteres';

  @override
  String get validationEmptyName => 'El nombre no puede estar vacío.';

  @override
  String validationReservedNavName(String name, String noun) {
    return '\"$name\" es un nombre reservado y no puede usarse como nombre de $noun.';
  }

  @override
  String validationIllegalChar(String char, int position, String fsLabel) {
    return '\"$char\" en la posición $position no está permitido en $fsLabel.';
  }

  @override
  String validationControlChar(int position, String code, String fsLabel) {
    return 'Posición $position: el carácter de control (código $code) no está permitido en $fsLabel.';
  }

  @override
  String validationReservedDeviceName(String name, String fsLabel) {
    return '\"$name\" es un nombre de dispositivo reservado en $fsLabel (CON, PRN, AUX, NUL, COM0–9, LPT0–9), con o sin extensión.';
  }

  @override
  String validationTrailingSpace(String noun, String fsLabel) {
    return 'Los nombres de $noun no pueden terminar con un espacio en $fsLabel';
  }

  @override
  String validationTrailingDot(String noun, String fsLabel) {
    return 'Los nombres de $noun no pueden terminar con un \".\" en $fsLabel';
  }

  @override
  String validationNameTooLong(
    int length,
    String unit,
    String fsLabel,
    int maxLength,
    String noun,
  ) {
    return 'Este nombre tiene $length $unit; $fsLabel permite como máximo $maxLength $unit por nombre de $noun.';
  }

  @override
  String validationPathTooLong(int length, String fsLabel, int maxLength) {
    return 'La ruta completa tiene $length caracteres; $fsLabel permite como máximo $maxLength.';
  }

  @override
  String conflictSameType(String noun, String name) {
    return 'Ya existe un $noun llamado \"$name\" aquí.';
  }

  @override
  String conflictCrossType(
    String existingNoun,
    String name,
    String candidateNoun,
  ) {
    return 'Ya existe un $existingNoun llamado \"$name\" aquí — no puede compartir nombre con un $candidateNoun.';
  }

  @override
  String get readOnlyContainerWarning =>
      'Este contenedor está montado en modo de solo lectura.';

  @override
  String get protectHiddenVolumeToggleTitle => 'Proteger volumen oculto';

  @override
  String get protectHiddenVolumeToggleSubtitle =>
      'Evita daños causados al escribir en el volumen externo';

  @override
  String deleteItemsTitle(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '¿Eliminar $count elementos?',
      one: '¿Eliminar 1 elemento?',
    );
    return '$_temp0';
  }

  @override
  String get deleteFoldersWarning =>
      'Estos elementos y todo el contenido de las carpetas se eliminarán de forma permanente.';

  @override
  String get deleteFilesWarning =>
      'Estos elementos se eliminarán de forma permanente del volumen.';

  @override
  String get delete => 'Eliminar';

  @override
  String get remove => 'Quitar';

  @override
  String get create => 'Crear';

  @override
  String get rename => 'Renombrar';

  @override
  String renameMultipleTitle(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Renombrar $count elementos',
      one: 'Renombrar 1 elemento',
    );
    return '$_temp0';
  }

  @override
  String get newFolderTitle => 'Nueva carpeta';

  @override
  String get newTextFileTitle => 'Nuevo archivo de texto';

  @override
  String get folderNameHint => 'Nombre de la carpeta';

  @override
  String get filenameHint => 'archivo.txt';

  @override
  String get newNameHint => 'Nuevo nombre';

  @override
  String get baseNameHint => 'Nombre base';

  @override
  String couldntCreateItem(String name) {
    return 'No se pudo crear \"$name\" — comprueba que el contenedor siga montado';
  }

  @override
  String couldntCreateItemWriteFailed(String name) {
    return 'Couldn\'t create \"$name\" — writing to the container failed';
  }

  @override
  String couldntRenameSingle(String name) {
    return 'No se pudo renombrar \"$name\" — puede que ya exista un elemento con ese nombre';
  }

  @override
  String couldntRenameMultiWithReason(num count, String reason) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'No se pudieron renombrar $count elementos: $reason',
      one: 'No se pudo renombrar 1 elemento: $reason',
    );
    return '$_temp0';
  }

  @override
  String couldntRenameMultiNoReason(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'No se pudieron renombrar $count elementos',
      one: 'No se pudo renombrar 1 elemento',
    );
    return '$_temp0';
  }

  @override
  String get hiddenVolumeErrorInvalidSize =>
      'Introduce un tamaño oculto válido mayor que 0';

  @override
  String get hiddenVolumeErrorTooLargeVsOuter =>
      'El tamaño del volumen oculto debe ser menor que el del volumen externo';

  @override
  String get hiddenVolumeErrorTooLargeForContainer =>
      'El tamaño del volumen oculto es demasiado grande para el tamaño de este contenedor';

  @override
  String get hiddenVolumeErrorCredentialsRequired =>
      'Un volumen oculto necesita su propia contraseña o archivo clave.';

  @override
  String get hiddenVolumeErrorCredentialsMustDiffer =>
      'Las credenciales del volumen oculto (contraseña, PIM, archivos clave) no pueden coincidir con las del volumen exterior.';

  @override
  String get vaultItemTypePassword => 'Contraseña';

  @override
  String get vaultItemTypePaymentCard => 'Tarjeta de pago';

  @override
  String get vaultItemTypeIdentity => 'Identidad';

  @override
  String get vaultItemTypeSecureNote => 'Nota segura';

  @override
  String get vaultItemTypeBankAccount => 'Cuenta bancaria';

  @override
  String get vaultItemTypeSoftwareLicense => 'Licencia de software';

  @override
  String get fieldUsernameEmail => 'Usuario / Correo electrónico';

  @override
  String get fieldPassword => 'Contraseña';

  @override
  String get fieldWebsiteUrl => 'URL del sitio web';

  @override
  String get fieldTotpSecret => 'Secreto TOTP (2FA)';

  @override
  String get fieldNotes => 'Notas';

  @override
  String get fieldCardholderName => 'Nombre del titular';

  @override
  String get fieldCardNumber => 'Número de tarjeta';

  @override
  String get fieldExpiryMMYY => 'Vencimiento (MM/AA)';

  @override
  String get fieldCvvCvc => 'CVV / CVC';

  @override
  String get fieldPin => 'PIN';

  @override
  String get fieldIssuingBank => 'Banco emisor';

  @override
  String get fieldFullName => 'Nombre completo';

  @override
  String get fieldDateOfBirth => 'Fecha de nacimiento';

  @override
  String get fieldNationality => 'Nacionalidad';

  @override
  String get fieldPassportNumber => 'Número de pasaporte';

  @override
  String get fieldPassportExpiry => 'Vencimiento del pasaporte';

  @override
  String get fieldNationalIdSsn => 'DNI / Documento nacional';

  @override
  String get fieldDriversLicense => 'Carné de conducir';

  @override
  String get fieldAddress => 'Dirección';

  @override
  String get fieldPhone => 'Teléfono';

  @override
  String get fieldEmail => 'Correo electrónico';

  @override
  String get fieldNote => 'Nota';

  @override
  String get fieldBankName => 'Nombre del banco';

  @override
  String get fieldAccountHolder => 'Titular de la cuenta';

  @override
  String get fieldAccountNumber => 'Número de cuenta';

  @override
  String get fieldRoutingSortCode => 'Código de ruta / código de sucursal';

  @override
  String get fieldIban => 'IBAN';

  @override
  String get fieldSwiftBic => 'SWIFT / BIC';

  @override
  String get fieldAccountType => 'Tipo de cuenta';

  @override
  String get fieldProductName => 'Nombre del producto';

  @override
  String get fieldLicenseKey => 'Clave de licencia';

  @override
  String get fieldRegisteredTo => 'Registrado a nombre de';

  @override
  String get fieldPurchaseDate => 'Fecha de compra';

  @override
  String get fieldExpiryRenewalDate => 'Fecha de vencimiento / renovación';

  @override
  String get fieldDownloadUrl => 'URL de descarga';

  @override
  String get fieldRegistrationEmail => 'Correo de registro';

  @override
  String get titleRequired => 'Se requiere un título';

  @override
  String newTypeTitle(String typeLabel) {
    return 'Nuevo $typeLabel';
  }

  @override
  String editItemTitle(String title) {
    return 'Editar $title';
  }

  @override
  String get save => 'Guardar';

  @override
  String typeNameHint(String typeLabel) {
    return 'Nombre de $typeLabel';
  }

  @override
  String get titleSectionLabel => 'Título';

  @override
  String get fieldsSectionLabel => 'Campos';

  @override
  String get encryptedStorageHint =>
      'Todos los campos se almacenan cifrados dentro del contenedor.';

  @override
  String copiedSuffix(String fieldLabel) {
    return '$fieldLabel copiado';
  }

  @override
  String get copy => 'Copiar';

  @override
  String get failedToSaveCheckMounted =>
      'Error al guardar — comprueba que el contenedor siga montado';

  @override
  String get discardChangesTitle => '¿Descartar cambios?';

  @override
  String get discardChangesMessage => 'Se perderán los cambios no guardados.';

  @override
  String get discard => 'Descartar';

  @override
  String get keepEditing => 'Seguir editando';

  @override
  String get deleteItemTitle => '¿Eliminar elemento?';

  @override
  String deleteItemMessage(String title) {
    return '\"$title\" se eliminará permanentemente de la bóveda.';
  }

  @override
  String get removeFromBookmarks => 'Quitar de marcadores';

  @override
  String get edit => 'Editar';

  @override
  String labelCopiedToClipboard(String label) {
    return '$label copiado al portapapeles';
  }

  @override
  String get noFieldsFilledIn =>
      'No hay campos rellenados.\nToca Editar para añadir detalles.';

  @override
  String get sectionLabelDetails => 'Detalles';

  @override
  String get sectionLabelInfo => 'Info';

  @override
  String get metaLabelType => 'Tipo';

  @override
  String get metaLabelCreated => 'Creado';

  @override
  String get metaLabelModified => 'Modificado';

  @override
  String copyFieldTooltip(String fieldLabel) {
    return 'Copiar $fieldLabel';
  }

  @override
  String get readOnlyCantAddItemsTooltip =>
      'Solo lectura — no se pueden añadir elementos';

  @override
  String get extractArchive => 'Extraer archivo';

  @override
  String get verbArchive => 'Comprimir';

  @override
  String get verbArchived => 'Comprimido';

  @override
  String get verbExtracted => 'Extraído';

  @override
  String get verbArchiving => 'Comprimiendo';

  @override
  String get verbExtracting => 'Extrayendo';

  @override
  String get fileOpExtractingArchive => 'Extrayendo archivo comprimido…';

  @override
  String fileOpExtractingArchiveName(String name) {
    return 'Extrayendo $name…';
  }

  @override
  String fileOpArchivingBytes(String bytes) {
    return 'Comprimiendo… ($bytes)';
  }

  @override
  String get newItemTooltip => 'Nuevo elemento';

  @override
  String get camera => 'Cámara';

  @override
  String get importFiles => 'Importar archivos';

  @override
  String get importFolder => 'Importar carpeta';

  @override
  String get secureItem => 'Elemento seguro';

  @override
  String get appNameVaultExplorer => 'Vault Explorer';

  @override
  String get appNameZipExplorer => 'Archive Explorer';

  @override
  String get archiveExplorerPermissionTitle =>
      'Se necesita acceso al almacenamiento';

  @override
  String get archiveExplorerGrantAccess => 'Conceder acceso';

  @override
  String get fileAssocInAppTextEditor => 'Editor de texto integrado';

  @override
  String get fileAssocInAppMediaViewer => 'Visor de medios integrado';

  @override
  String fileAssocAppPrefix(String name) {
    return 'App: $name';
  }

  @override
  String get fileAssocExternalApp => 'App externa';

  @override
  String get appSettingsTitle => 'Ajustes de la app';

  @override
  String get sectionSecurityPrivacy => 'Seguridad y privacidad';

  @override
  String get sectionAppearanceInterface => 'Apariencia e interfaz';

  @override
  String get sectionVaultFileHandling => 'Bóveda y gestión de archivos';

  @override
  String get masterPasswordTitle => 'Contraseña maestra';

  @override
  String get masterPasswordActiveSubtitle =>
      'Activa — toca el interruptor para quitarla';

  @override
  String get newPasswordLabel => 'Nueva contraseña';

  @override
  String get masterPasswordFieldLabel => 'Contraseña maestra';

  @override
  String get confirmPasswordLabel => 'Confirmar contraseña';

  @override
  String get setPassword => 'Establecer contraseña';

  @override
  String get biometricUnlockTitle => 'Desbloqueo biométrico';

  @override
  String get autoLockContainersTitle => 'Bloqueo automático de contenedores';

  @override
  String get autoLockContainersSubtitle =>
      'Bloquea automáticamente las bóvedas abiertas tras un período de inactividad';

  @override
  String get autoLockTimeoutLabel => 'Tiempo de bloqueo automático';

  @override
  String get immediately => 'Inmediatamente';

  @override
  String nMinutes(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutos',
      one: '1 minuto',
    );
    return '$_temp0';
  }

  @override
  String nHours(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count horas',
      one: '1 hora',
    );
    return '$_temp0';
  }

  @override
  String get customDurationOption => 'Personalizado…';

  @override
  String get customDurationDialogTitle => 'Duración personalizada';

  @override
  String get sessionOnlyVaultsTitle => 'No guardar la lista de bóvedas';

  @override
  String get sessionOnlyVaultsSubtitle =>
      'Mantiene las bóvedas que añada o abra solo hasta que cierre la app; no se escribe en disco nada que las identifique';

  @override
  String get closeToTrayTitle => 'Cerrar a la bandeja';

  @override
  String get closeToTraySubtitle =>
      'Al cerrar la ventana, la app se oculta en la bandeja del sistema en lugar de salir. Usa el menú de la bandeja para salir.';

  @override
  String get trayMenuShow => 'Mostrar VaultExplorer';

  @override
  String get trayMenuQuit => 'Salir';

  @override
  String get blockScreenshotsTitle => 'Bloquear capturas de pantalla';

  @override
  String get blockScreenshotsSubtitle =>
      'Evita las capturas de pantalla y oculta la vista previa en apps recientes';

  @override
  String get blockScreenshotsSubtitleDesktop =>
      'Evitar capturas y grabaciones de pantalla';

  @override
  String get scramblePinPadTitle => 'Mezclar el teclado PIN';

  @override
  String get scramblePinPadSubtitle =>
      'Desordena los dígitos al introducir el PIN para desbloquear';

  @override
  String get hidePatternTraceTitle => 'Ocultar el trazo del patrón';

  @override
  String get hidePatternTraceSubtitle =>
      'No muestra líneas ni puntos al dibujar el patrón de desbloqueo';

  @override
  String get keepVaultsRunningInBackgroundTitle =>
      'Mantener contenedores abiertos en segundo plano';

  @override
  String get keepVaultsRunningInBackgroundSubtitle =>
      'Las claves permanecen en memoria hasta el bloqueo.';

  @override
  String get lightModeTitle => 'Modo ligero (liberar memoria en segundo plano)';

  @override
  String get lightModeSubtitle =>
      'Libera memoria cerrando la interfaz de la app cuando lleva en segundo plano el tiempo elegido. Volver a abrir tarda un momento y se pierden los cambios sin guardar.';

  @override
  String get lightModeDelayLabel => 'Cerrar la interfaz después de';

  @override
  String get lightModeStatusReady =>
      'Listo: la interfaz se cerrará tras el tiempo elegido en segundo plano.';

  @override
  String get lightModeStatusScreenLock =>
      'Inactivo: una bóveda desbloqueada se bloquea tras un periodo de inactividad, lo que necesita la interfaz. Configura su cierre automático en «Nunca» o «Solo bloqueo de pantalla», o el bloqueo automático general en «Solo bloqueo de pantalla» o «Inmediatamente».';

  @override
  String get lightModeStatusKeepRunning =>
      'Inactivo: activa «Mantener contenedores abiertos en segundo plano» (o comparte una bóveda con otras apps) para que las bóvedas desbloqueadas sigan disponibles.';

  @override
  String get lightModeStatusUsb => 'Inactivo: hay una bóveda USB desbloqueada.';

  @override
  String get lightModeStatusBusy =>
      'Inactivo por ahora: hay una operación de archivos, reproducción multimedia o grabación en curso.';

  @override
  String get memoryProfileTitle => 'Uso de memoria';

  @override
  String get memoryProfileSubtitle =>
      'Los valores más bajos liberan memoria pero recargan las imágenes con más frecuencia. Automático elige un nivel según tu dispositivo.';

  @override
  String get memoryProfileAuto => 'Automático';

  @override
  String get memoryProfileLow => 'Bajo';

  @override
  String get memoryProfileBalanced => 'Equilibrado';

  @override
  String get memoryProfileHigh => 'Alto';

  @override
  String get notificationPermissionDeniedMessage =>
      'Permiso de notificaciones denegado. Las bóvedas seguirán abiertas, pero sin notificación.';

  @override
  String get discreteModeTitle => 'Modo Máscara';

  @override
  String get discreteModeActiveSubtitle =>
      'Activo — la app aparece actualmente como \"Archive Explorer\"';

  @override
  String get discreteModeInactiveSubtitle =>
      'Disfraza esta app como un explorador de archivos zip en la pantalla de inicio';

  @override
  String get enableDiscreteModeTitle => '¿Activar el Modo Máscara?';

  @override
  String get disableDiscreteModeTitle => '¿Desactivar el Modo Máscara?';

  @override
  String get enableDiscreteModeMessage =>
      'El icono y el nombre de la app cambiarán a \"Archive Explorer\", un explorador y extractor de zip.\n\nPara abrir tu bóveda, mantén pulsado el título durante 2 segundos.';

  @override
  String get disableDiscreteModeMessage =>
      'El icono y el nombre volverán a \"Vault Explorer\".';

  @override
  String get enable => 'Activar';

  @override
  String get disable => 'Desactivar';

  @override
  String get discreteModeEnabledSnack =>
      'Modo Máscara activado. La app se cerrará — ábrela de nuevo desde el nuevo icono.';

  @override
  String get discreteModeDisabledSnack =>
      'Modo Máscara desactivado. La app se cerrará — ábrela de nuevo desde el nuevo icono.';

  @override
  String get failedToChangeDiscreteMode => 'Error al cambiar el Modo Máscara';

  @override
  String get cacheDerivedKeysTitle =>
      'Guardar en caché claves derivadas por defecto';

  @override
  String get cacheDerivedKeysSubtitle =>
      'Almacena material de claves derivadas en Keystore para desbloqueos más rápidos';

  @override
  String get appThemeLabel => 'Tema de la app';

  @override
  String get systemDefault => 'Predeterminado del sistema';

  @override
  String get lightTheme => 'Tema claro';

  @override
  String get darkTheme => 'Tema oscuro';

  @override
  String get useMaterialYouTitle => 'Usar Material You';

  @override
  String get useMaterialYouSubtitle =>
      'Ajusta los colores de la app a tu fondo de pantalla (Android 12+)';

  @override
  String get sortContainersByLabel => 'Ordenar contenedores por';

  @override
  String get autoOpenOnUnlockTitle => 'Abrir automáticamente al desbloquear';

  @override
  String get autoOpenOnUnlockActiveSubtitle =>
      'Abre automáticamente tras desbloquear una bóveda';

  @override
  String get autoOpenOnUnlockInactiveSubtitle =>
      'Solo desbloquea la bóveda y permanece en el panel principal';

  @override
  String get enableJsHtmlTitle => 'Activar JavaScript en el visor HTML';

  @override
  String get jsEnabledSubtitle =>
      'JavaScript activado para archivos HTML locales';

  @override
  String get jsDisabledSubtitle =>
      'JavaScript desactivado para archivos HTML locales';

  @override
  String get fastStorageAccessTitle => 'Acceso rápido al almacenamiento';

  @override
  String get fastStorageAccessGrantedSubtitle =>
      'Acceso a todos los archivos concedido (velocidad máxima)';

  @override
  String get fastStorageAccessNotGrantedSubtitle =>
      'Concede el acceso a todos los archivos en los ajustes del sistema para obtener la velocidad óptima';

  @override
  String get showStorageLocationsTitle =>
      'Mostrar ubicaciones de almacenamiento en la barra lateral';

  @override
  String get showStorageLocationsSubtitle =>
      'Muestra Almacenamiento local y las ubicaciones añadidas. Almacenamiento local requiere acceso a todos los archivos.';

  @override
  String get localStorageCardTitle => 'Almacenamiento local';

  @override
  String get enableFastStorageAccessTitle =>
      'Activar acceso rápido al almacenamiento';

  @override
  String get enableFastStorageAccessMessage =>
      '«Acceso a todos los archivos» habilita operaciones directas con archivos y acelera las bóvedas de carpeta.';

  @override
  String get disableStorageAccessTitle => 'Desactivar acceso al almacenamiento';

  @override
  String get disableStorageAccessMessage =>
      'Android exige desactivar «Acceso a todos los archivos» en los Ajustes del sistema. ¿Abrir Ajustes?';

  @override
  String get enableStoragePermissionLegacyTitle =>
      'Permitir acceso al almacenamiento';

  @override
  String get enableStoragePermissionLegacyMessage =>
      'El permiso de almacenamiento habilita operaciones directas con archivos y acelera las bóvedas de carpeta. Android te pedirá confirmación.';

  @override
  String get disableStoragePermissionLegacyMessage =>
      'Android exige desactivar el permiso de almacenamiento en los Ajustes del sistema. ¿Abrir Ajustes?';

  @override
  String get openSettings => 'Abrir ajustes';

  @override
  String get useThisPasswordButton => 'Usar esta contraseña';

  @override
  String get quickPasswordGeneratorSheetTitle => 'Generador de contraseñas';

  @override
  String get androidFileProviderTitle => 'Proveedor de archivos de Android';

  @override
  String get androidFileProviderSubtitle =>
      'Exponer nuevos contenedores al selector de archivos de Android por defecto';

  @override
  String get thumbnailCachingDefaultLabel =>
      'Caché de miniaturas (predeterminado)';

  @override
  String get thumbnailQualityDefaultLabel =>
      'Calidad de miniaturas (predeterminado)';

  @override
  String get fileAssociationsHeader => 'Asociaciones de archivos';

  @override
  String get noFileAssociationsYet =>
      'No hay asociaciones de archivos guardadas.';

  @override
  String get defaultActionsHeader =>
      'Acciones predeterminadas al abrir archivos no estándar:';

  @override
  String get removeAssociationTooltip => 'Quitar asociación';

  @override
  String get sectionBackupRestore => 'Copia de seguridad';

  @override
  String get exportSettingsTitle => 'Exportar ajustes';

  @override
  String get exportSettingsSubtitle =>
      'Guarda los ajustes de la app, el administrador de archivos, el reproductor y el editor de texto en un archivo. Aspectos opcionales.';

  @override
  String get importSettingsTitle => 'Importar ajustes';

  @override
  String get importSettingsSubtitle =>
      'Restaura los ajustes de la app, del administrador de archivos, del reproductor multimedia y del editor de texto desde un archivo';

  @override
  String get importSettingsConfirmTitle => '¿Importar ajustes?';

  @override
  String get importSettingsConfirmMessage =>
      'Reemplaza los ajustes de la app. Los aspectos y el diseño no cambian. No se puede deshacer.';

  @override
  String get exportSettingsOnlyTitle => 'Solo ajustes';

  @override
  String get exportSettingsOnlySubtitle =>
      'Ajustes de la app, del administrador de archivos, del reproductor multimedia y del editor de texto';

  @override
  String get exportSettingsWithSkinsTitle => 'Ajustes y aspectos';

  @override
  String get exportSettingsWithSkinsSubtitle =>
      'También guarda tus aspectos personalizados de la app';

  @override
  String get importSettingsConfirmFullMessage =>
      'Reemplaza los ajustes de la app, el administrador de archivos, el reproductor y el editor de texto, incluido el diseño. Los aspectos no cambian. No se puede deshacer.';

  @override
  String get importSettingsConfirmFullSkinsMessage =>
      'Reemplaza los ajustes de la app, el administrador de archivos, el reproductor y el editor de texto, incluido el diseño, y añade los aspectos de este archivo. Los que ya tengas se reemplazan. No se puede deshacer.';

  @override
  String get exportSettingsSuccessMessage => 'Ajustes exportados';

  @override
  String get importSettingsSuccessMessage => 'Ajustes importados';

  @override
  String get exportSettingsErrorMessage =>
      'No se pudieron exportar los ajustes';

  @override
  String get importSettingsInvalidFileMessage =>
      'Ese archivo no es una exportación de ajustes válida';

  @override
  String get sectionDebug => 'Depuración';

  @override
  String get debugLoggingTitle => 'Registro de depuración';

  @override
  String get debugLoggingSubtitle =>
      'Registra información de diagnóstico detallada para las operaciones del contenedor';

  @override
  String get logcatTitle => 'Logcat';

  @override
  String get logcatSubtitle => 'Ver y guardar los registros del dispositivo';

  @override
  String logcatSavedMessage(String path) {
    return 'Registro guardado en $path';
  }

  @override
  String get logcatSaveErrorMessage => 'No se pudo guardar el registro';

  @override
  String get logcatCopiedMessage => 'Registro copiado al portapapeles';

  @override
  String get logcatUnavailableMessage =>
      'Logcat no está disponible en este dispositivo';

  @override
  String get logcatEmptyMessage => 'Esperando líneas de registro…';

  @override
  String get logcatClearTooltip => 'Borrar registro';

  @override
  String get logcatSaveTooltip => 'Guardar registro';

  @override
  String get logcatFilterAppOnly => 'Solo la app';

  @override
  String get logcatFilterAll => 'Todos los registros';

  @override
  String get logcatSearchHint => 'Buscar en los registros…';

  @override
  String get logcatClearedMessage => 'Registros borrados';

  @override
  String get logcatCopyTooltip => 'Copiar registro';

  @override
  String get retryButton => 'Reintentar';

  @override
  String get aboutAppTitle => 'Acerca de VaultExplorer';

  @override
  String get failedToSaveSettings => 'Error al guardar los ajustes';

  @override
  String get masterPasswordSetSnack => 'Contraseña maestra establecida';

  @override
  String get passwordCannotBeEmpty => 'La contraseña no puede estar vacía';

  @override
  String get atLeast4CharsRequired => 'Se requieren al menos 4 caracteres';

  @override
  String get passwordsDoNotMatch => 'Las contraseñas no coinciden';

  @override
  String get failedToHashPassword =>
      'Error al aplicar hash a la contraseña — inténtalo de nuevo';

  @override
  String get languageLabel => 'Idioma';

  @override
  String get biometricNotAvailable =>
      'La biometría no está disponible en este dispositivo';

  @override
  String get biometricsChangedFallbackMessage =>
      'La biometría del dispositivo cambió, así que se desactivó el desbloqueo biométrico. Usa tu contraseña.';

  @override
  String get unlockVaultExplorerReason => 'Desbloquear VaultExplorer';

  @override
  String biometricErrorWithCode(String code) {
    return 'Error biométrico: $code';
  }

  @override
  String tooManyFailedAttempts(num seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds segundos',
      one: '1 segundo',
    );
    return 'Demasiados intentos fallidos. Vuelve a intentarlo en $_temp0.';
  }

  @override
  String get enterMasterPasswordPrompt => 'Introduce tu contraseña maestra';

  @override
  String incorrectPasswordLockedFor(int seconds, num attempts) {
    String _temp0 = intl.Intl.pluralLogic(
      attempts,
      locale: localeName,
      other: '$attempts intentos fallidos',
      one: '1 intento fallido',
    );
    return 'Contraseña incorrecta. Bloqueado durante ${seconds}s debido a $_temp0.';
  }

  @override
  String incorrectPasswordAttempts(num attempts) {
    String _temp0 = intl.Intl.pluralLogic(
      attempts,
      locale: localeName,
      other: '$attempts intentos fallidos',
      one: '1 intento fallido',
    );
    return 'Contraseña incorrecta ($_temp0).';
  }

  @override
  String get brandNameNoSpace => 'VaultExplorer';

  @override
  String get enterPasswordSubtitle =>
      'Introduce tu contraseña maestra para continuar';

  @override
  String get masterPasswordFieldLabelTitleCase => 'Contraseña maestra';

  @override
  String get unlock => 'Desbloquear';

  @override
  String get connectAtLeast4Dots => 'Conecta al menos 4 puntos';

  @override
  String get patternsDontMatch =>
      'Los patrones no coinciden — inténtalo de nuevo';

  @override
  String get drawUnlockPatternTitle => 'Dibuja el patrón de desbloqueo';

  @override
  String get confirmPatternTitle => 'Confirma tu patrón';

  @override
  String get drawSamePatternAgain => 'Dibuja el mismo patrón otra vez';

  @override
  String get enterAtLeast4Digits => 'Introduce al menos 4 dígitos';

  @override
  String get pinsDontMatch => 'Los PIN no coinciden. Inténtalo de nuevo';

  @override
  String get createUnlockPinTitle => 'Crea tu PIN de desbloqueo';

  @override
  String get confirmPinTitle => 'Confirma tu PIN';

  @override
  String get enterSamePinAgain => 'Introduce el mismo PIN de nuevo';

  @override
  String get enterUnlockPinTitle => 'Introduce el PIN de desbloqueo';

  @override
  String get noPinConfiguredMessage =>
      'No hay ningún PIN configurado. Introduce la contraseña manualmente.';

  @override
  String pinLockedForSeconds(int seconds) {
    return 'Demasiados intentos fallidos. Bloqueado durante ${seconds}s.';
  }

  @override
  String get initSecureCredsPinMessage =>
      'Configurando credenciales seguras. Desbloquea manualmente una vez para permitir el acceso con PIN.';

  @override
  String get setPinButton => 'Establecer PIN';

  @override
  String get changePinButton => 'Cambiar PIN';

  @override
  String get pinSetupRequiredBeforeSaving =>
      'Configura un PIN antes de guardar.';

  @override
  String get pinSetupRequiredAboveBeforeSaving =>
      'Configura un PIN arriba antes de guardar.';

  @override
  String get verifyPinTitle => 'Verificar PIN';

  @override
  String get incorrectPinError => 'PIN incorrecto';

  @override
  String get moreOptionsTooltip => 'Más opciones';

  @override
  String get containerAlreadyMounted => 'Este contenedor ya está montado.';

  @override
  String get noVaultFolderFormatDetected =>
      'No hay masterkey.cryptomator, gocryptfs.conf ni cryfs.config en esta carpeta.';

  @override
  String get savedContainerSettingsNotFound =>
      'No se encontraron los ajustes guardados de este contenedor.';

  @override
  String couldNotUpdateContainerLocation(String error) {
    return 'No se pudo actualizar la ubicación del contenedor: $error';
  }

  @override
  String filePickerFailed(String error) {
    return 'Error del selector de archivos: $error';
  }

  @override
  String get passwordOrKeyfilesRequired =>
      'Se requiere una contraseña o archivos clave';

  @override
  String get incorrectPasswordOrInvalidVault =>
      'Contraseña incorrecta o bóveda no válida';

  @override
  String get incorrectPasswordOrInvalidContainer =>
      'Contraseña incorrecta o contenedor no válido';

  @override
  String get decryptingLabel => 'Descifrando…';

  @override
  String get loadingContainerFromStorage =>
      'Cargando contenedor… Los contenedores grandes o en la nube pueden tardar.';

  @override
  String luksKeyslotProgress(int attempted, int total) {
    return 'Probando ranura de clave $attempted de $total…';
  }

  @override
  String get luksKeyslotProgressUnknown => 'Probando ranura de clave…';

  @override
  String bitlockerCredentialProgress(int attempted, int total) {
    return 'Verificando credencial $attempted de $total…';
  }

  @override
  String get bitlockerCredentialProgressUnknown => 'Verificando credencial…';

  @override
  String veracryptAlgoProgress(String algo, String slotName) {
    return 'Probando $algo ($slotName)…';
  }

  @override
  String get mountContainerTitle => 'Montar contenedor';

  @override
  String formatContainerLabel(String format) {
    return 'Contenedor $format';
  }

  @override
  String formatVaultLabel(String format) {
    return 'Bóveda $format';
  }

  @override
  String get encryptedContainerLabel => 'Contenedor cifrado';

  @override
  String get tapToSelectVaultFolder =>
      'Toca para seleccionar la carpeta de la bóveda…';

  @override
  String get tapToSelectContainerFile =>
      'Toca para seleccionar el archivo contenedor…';

  @override
  String get containerMissingTitle => 'Contenedor no encontrado';

  @override
  String get containerMissingExplanation =>
      'El contenedor se movió o eliminó, o su almacenamiento está desconectado.';

  @override
  String get retryButtonLabel => 'Reintentar';

  @override
  String get locateFileButtonLabel => 'Localizar archivo';

  @override
  String get usePasswordButtonLabel => 'Usar contraseña';

  @override
  String get authenticateButtonLabel => 'Autenticar';

  @override
  String get usePasswordInsteadButtonLabel => 'Usar contraseña en su lugar';

  @override
  String get usingSavedPasswordTooltip => 'Usando contraseña guardada';

  @override
  String get luksKeyfileReplacesPasswordNote =>
      'En los contenedores LUKS, el archivo clave reemplaza a la contraseña.';

  @override
  String get readOnlyModeContainerSubtitle =>
      'Monta sin permitir cambios en este contenedor';

  @override
  String get rememberContainerLabel => 'Recordar contenedor';

  @override
  String get rememberContainerSubtitle =>
      'Fija el contenedor en el panel principal para acceso rápido';

  @override
  String get cancelUnlockButtonLabel => 'Cancelar desbloqueo';

  @override
  String get biometricSubjectContainer => 'contenedor';

  @override
  String get biometricSubjectUsbDrive => 'unidad USB';

  @override
  String get usbNoSavedCredentialsMessage =>
      'No se encontró ninguna contraseña guardada. Introdúcela manualmente.';

  @override
  String get decryptingDriveLabel => 'Descifrando unidad…';

  @override
  String reconnectUsbDriveTitle(String label) {
    return 'Reconectar \"$label\"';
  }

  @override
  String get unlockUsbDriveTitle => 'Desbloquear unidad USB';

  @override
  String get noUsbStorageDetectedTitle => 'No se detectó almacenamiento USB';

  @override
  String authenticateToUnlockPrompt(String subject) {
    return 'Autentícate para desbloquear $subject';
  }

  @override
  String get noPatternConfiguredMessage =>
      'No hay ningún patrón configurado. Introduce la contraseña manualmente.';

  @override
  String patternLockedForSeconds(int seconds) {
    return 'Demasiados intentos fallidos. Bloqueado durante ${seconds}s.';
  }

  @override
  String get initSecureCredsBiometricMessage =>
      'Configurando credenciales seguras. Desbloquea manualmente una vez para permitir el acceso biométrico.';

  @override
  String get initSecureCredsPatternMessage =>
      'Configurando credenciales seguras. Desbloquea manualmente una vez para permitir el acceso con patrón.';

  @override
  String get mountExistingContainerTitle => 'Montar contenedor existente';

  @override
  String get mountUsbDriveTitle => 'Montar unidad USB';

  @override
  String get mountUsbDriveSubtitle =>
      'Desbloquea un contenedor en una unidad flash OTG';

  @override
  String get formatUsbDriveTitle => 'Formatear unidad USB';

  @override
  String get formatUsbDriveSubtitle =>
      'Borra una unidad y crea en ella un nuevo contenedor cifrado';

  @override
  String get createNewContainerTitle => 'Crear nuevo contenedor';

  @override
  String get lockBeforeRemovingWarning =>
      'Bloquea el contenedor antes de quitarlo.';

  @override
  String get settingsTooltip => 'Ajustes';

  @override
  String get addVaultFabLabel => 'Añadir bóveda';

  @override
  String removedLabelUndo(String label) {
    return 'Se quitó \"$label\"';
  }

  @override
  String get undo => 'Deshacer';

  @override
  String get pdfViewerNoSourceProvided =>
      'No se proporcionó ninguna fuente de PDF.';

  @override
  String get pdfViewerFileEmpty =>
      'El archivo PDF está vacío o no se puede leer.';

  @override
  String get pdfViewerNoDocumentLoaded =>
      'No hay ningún documento PDF cargado.';

  @override
  String get add => 'Añadir';

  @override
  String get reset => 'Restablecer';

  @override
  String couldNotExpose(String name) {
    return 'No se pudo exponer \"$name\".';
  }

  @override
  String nowAvailableToOtherApps(String name) {
    return '\"$name\" ya está disponible para otras apps.';
  }

  @override
  String couldNotUnmount(String name) {
    return 'No se pudo desmontar \"$name\".';
  }

  @override
  String pinnedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se fijaron $count elementos',
      one: 'Se fijó 1 elemento',
    );
    return '$_temp0';
  }

  @override
  String unpinnedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se desfijaron $count elementos',
      one: 'Se desfijó 1 elemento',
    );
    return '$_temp0';
  }

  @override
  String get readOnlyThumbnailWarning =>
      'Montaje de solo lectura: las miniaturas se muestran, pero no se guardan en el contenedor en esta sesión.';

  @override
  String failedLoadingFolder(String type) {
    return 'Error al cargar la carpeta: $type';
  }

  @override
  String failedToReadArchive(String type) {
    return 'Error al leer el archivo: $type';
  }

  @override
  String get archivePasswordPromptTitle => 'Protegido por contraseña';

  @override
  String get archivePasswordPromptMessage =>
      'Archivo protegido con contraseña. Introduce la contraseña para verlo.';

  @override
  String get failedToReadFileFromArchive =>
      'Error al leer el archivo desde el paquete comprimido';

  @override
  String failedToExtractFile(String type) {
    return 'Error al extraer el archivo: $type';
  }

  @override
  String get failedToReadSecureItem => 'Error al leer el elemento seguro';

  @override
  String get openFileDialogTitle => 'Abrir archivo';

  @override
  String chooseHowToOpen(String name) {
    return 'Elige cómo abrir \"$name\":';
  }

  @override
  String get openAsEllipsis => 'Abrir como…';

  @override
  String get chooseFileTypeToOpenAs =>
      'Elige el tipo de archivo para abrir como';

  @override
  String alwaysRememberChoiceExt(String ext) {
    return 'Recordar siempre la elección para archivos .$ext';
  }

  @override
  String get alwaysRememberChoiceNoExt =>
      'Recordar siempre la elección para archivos sin extensión';

  @override
  String get openAsDialogTitle => 'Abrir como';

  @override
  String get mimeTypeText => 'Texto';

  @override
  String get mimeTypeImage => 'Imagen';

  @override
  String get mimeTypeVideo => 'Vídeo';

  @override
  String get mimeTypeAudio => 'Audio';

  @override
  String get mimeTypeArchive => 'Archivo comprimido';

  @override
  String get mimeTypeOther => 'Otro';

  @override
  String get scanningSubfoldersForMedia => 'Buscando medios en subcarpetas…';

  @override
  String get noMediaFilesFoundRecursive =>
      'No se encontraron archivos multimedia en esta carpeta ni en sus subcarpetas';

  @override
  String failedToScanSubfolders(String error) {
    return 'Error al buscar en las subcarpetas: $error';
  }

  @override
  String scanningSubfoldersForMediaProgress(int count) {
    return 'Buscando contenido multimedia en subcarpetas… $count revisadas';
  }

  @override
  String get mediaScanCancelled => 'Búsqueda de contenido multimedia cancelada';

  @override
  String get mediaScanLimitReached =>
      'El análisis se detuvo tras revisar muchas carpetas. No se encontraron archivos multimedia.';

  @override
  String get noAppFoundForFileType =>
      'No se encontró ninguna app para este tipo de archivo';

  @override
  String couldNotOpenFile(String name) {
    return 'No se pudo abrir \"$name\"';
  }

  @override
  String get couldNotShareFiles =>
      'No se pudieron compartir los archivos seleccionados';

  @override
  String get readOnlyCantMove =>
      'Contenedor de solo lectura: no se pueden mover elementos.';

  @override
  String get readOnlyCantPaste =>
      'Contenedor de solo lectura: no se pueden pegar elementos.';

  @override
  String get clipboardSourceInvalid =>
      'El origen del portapapeles no es válido';

  @override
  String get crossContainerPasteNotConfigured =>
      'El pegado entre contenedores no está configurado.';

  @override
  String get crossContainerPasteRequiresBothMounted =>
      'Ambos contenedores deben seguir montados para pegar entre ellos.';

  @override
  String get readOnlyCantDelete =>
      'Contenedor de solo lectura: no se pueden eliminar elementos.';

  @override
  String exportedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se exportaron $count archivos',
      one: 'Se exportó 1 archivo',
    );
    return '$_temp0';
  }

  @override
  String get exportCancelledOrFailed => 'Exportación cancelada o fallida';

  @override
  String get deleteOriginalTitle => '¿Eliminar el original?';

  @override
  String get deleteOriginalFolderMessage =>
      'Importado. ¿Eliminar la carpeta original del dispositivo?';

  @override
  String get deleteOriginalFilesMessage =>
      'Importados. ¿Eliminar los archivos originales del dispositivo?';

  @override
  String get keepOriginal => 'Conservar original';

  @override
  String get deleteOriginalButton => 'Eliminar original';

  @override
  String deletedOriginalCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se eliminaron $count elementos originales',
      one: 'Se eliminó 1 elemento original',
    );
    return '$_temp0';
  }

  @override
  String get couldNotDeleteOriginals =>
      'No se pudieron eliminar los originales de forma segura';

  @override
  String get videoCapturedEncrypted => 'Video guardado';

  @override
  String get photoCapturedEncrypted => 'Foto guardada';

  @override
  String cameraCaptureFailed(String type) {
    return 'Error al capturar con la cámara: $type';
  }

  @override
  String extractAllFilesToFolder(String folder) {
    return '¿Extraer todos los archivos a la carpeta \"$folder\"?';
  }

  @override
  String get extract => 'Extraer';

  @override
  String extractedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se extrajeron $count archivos',
      one: 'Se extrajo 1 archivo',
    );
    return '$_temp0';
  }

  @override
  String failedToExtractGeneric(String type) {
    return 'Error al extraer: $type';
  }

  @override
  String get archiveSelectionAction => 'Comprimir';

  @override
  String get createArchiveTitle => 'Crear archivo comprimido';

  @override
  String failedToArchiveGeneric(String type) {
    return 'Error al comprimir: $type';
  }

  @override
  String get createArchiveEncryptFilenames => 'Cifrar nombres de archivo';

  @override
  String get closeSearchTooltip => 'Cerrar búsqueda';

  @override
  String get searchInThisFolderTooltip => 'Buscar en esta carpeta';

  @override
  String get playMediaHereTooltip => 'Reproducir medios aquí';

  @override
  String get rootFolderLabel => 'Raíz';

  @override
  String folderPickerFailed(String error) {
    return 'Error del selector de carpetas: $error';
  }

  @override
  String get addAVaultTitle => 'Añadir una bóveda';

  @override
  String get selectEmptyDestinationFolderFirst =>
      'Selecciona primero una carpeta de destino vacía';

  @override
  String get passwordRequired => 'Se requiere una contraseña';

  @override
  String get vaultCreatedSuccessfully => 'Bóveda creada correctamente.';

  @override
  String get vaultCreationFailedEmptyFolder =>
      'Error al crear la bóveda: la carpeta debe estar vacía.';

  @override
  String get unknownErrorOccurred => 'Se produjo un error desconocido';

  @override
  String get containerNameRequired =>
      'Se requiere un nombre para el contenedor';

  @override
  String get enterValidSizeGreaterThanZero =>
      'Introduce un tamaño válido mayor que 0';

  @override
  String get passwordOrKeyfileRequired =>
      'Se requiere una contraseña o al menos un archivo clave';

  @override
  String get standardVolumePasswordsDoNotMatch =>
      'Las contraseñas del volumen estándar no coinciden';

  @override
  String get hiddenVolumePasswordsDoNotMatch =>
      'Las contraseñas del volumen oculto no coinciden';

  @override
  String get containerFileCreatedSuccessfully =>
      'Archivo contenedor creado correctamente.';

  @override
  String get containerCreationCancelledOrFailed =>
      'Creación del contenedor cancelada o fallida.';

  @override
  String insufficientSpaceForContainer(String needed, String available) {
    return 'No hay espacio libre suficiente. Se necesitan $needed; disponibles: $available.';
  }

  @override
  String get vaultKindContainerFile => 'Archivo contenedor';

  @override
  String get vaultKindFolderVault => 'Bóveda de carpeta';

  @override
  String get formatFileSystemLabel => 'Formatear sistema de archivos';

  @override
  String get containerFormatLabel => 'Formato del contenedor';

  @override
  String get fileNameLabel => 'Nombre del archivo';

  @override
  String get containerSizeLabel => 'Tamaño del contenedor';

  @override
  String get unitLabel => 'Unidad';

  @override
  String get passwordFieldLabel => 'Contraseña';

  @override
  String get confirmPasswordFieldLabelTitleCase => 'Confirmar contraseña';

  @override
  String get hiddenVolumeHeader => 'Volumen oculto';

  @override
  String get createHiddenVolumeToggleTitle => 'Crear volumen oculto';

  @override
  String get createInvisibleSecondaryVolume =>
      'Crea un volumen secundario invisible';

  @override
  String get setOuterPasswordFirstToEnable =>
      'Establece primero la contraseña o archivos clave externos para activarlo';

  @override
  String get hiddenPasswordLabel => 'Contraseña oculta';

  @override
  String get confirmHiddenPasswordLabel => 'Confirmar contraseña oculta';

  @override
  String get hiddenSizeLabel => 'Tamaño oculto';

  @override
  String get unitMbMegabytes => 'MB (Megabytes)';

  @override
  String get unitGbGigabytes => 'GB (Gigabytes)';

  @override
  String get hiddenFileSystemLabel => 'Sistema de archivos oculto';

  @override
  String get vaultFormatLabel => 'Formato de la bóveda';

  @override
  String get gocryptfsCipherLabel => 'Cifrado de contenido';

  @override
  String get gocryptfsNamesRandomIvOption =>
      'Aleatorio por carpeta (predeterminado)';

  @override
  String get gocryptfsNamesDeterministicOption =>
      'Determinista (para carpetas sincronizadas)';

  @override
  String get cryfsCipherLabel => 'Cifrado de contenido';

  @override
  String get cryfsBlockSizeLabel => 'Tamaño de bloque';

  @override
  String get destinationFolderLabel => 'Carpeta de destino';

  @override
  String get selectEmptyFolderLabel => 'Selecciona una carpeta vacía';

  @override
  String get tapToChooseVaultLocation =>
      'Toca para elegir dónde se creará la bóveda…';

  @override
  String get folderVaultLimitationsNote =>
      'Las bóvedas de carpeta no admiten archivos clave, PIM, volúmenes ocultos ni cifrados de VeraCrypt/LUKS.';

  @override
  String get createVaultButton => 'Crear bóveda';

  @override
  String get createContainerButton => 'Crear contenedor';

  @override
  String get vaultCreationInProgressWait =>
      'Creación de la bóveda en curso. Espera un momento.';

  @override
  String get containerCreationInProgressWait =>
      'Creación del contenedor en curso. Espera un momento.';

  @override
  String get createEncryptedVaultTitle => 'Crear bóveda cifrada';

  @override
  String get createEncryptedContainerTitle => 'Crear contenedor cifrado';

  @override
  String get unitMbShort => 'MB';

  @override
  String get unitGbShort => 'GB';

  @override
  String get couldNotReadDriveCapacity =>
      'No se pudo leer la capacidad de la unidad — introduce el tamaño manualmente.';

  @override
  String get selectUsbDriveFirst => 'Selecciona primero una unidad USB';

  @override
  String eraseDeviceTitle(String name) {
    return '¿Borrar \"$name\"?';
  }

  @override
  String get eraseDeviceMessage =>
      'Esto borra de forma permanente todo el contenido de esta unidad USB y lo sustituye por un contenedor cifrado nuevo. No se puede deshacer.';

  @override
  String get eraseAndCreateButton => 'Borrar y crear';

  @override
  String get usbPermissionRequiredToContinue =>
      'Se requiere permiso USB para continuar';

  @override
  String get usbContainerCreatedSnack =>
      'Contenedor USB creado. Usa \"Montar unidad USB\" para desbloquearlo.';

  @override
  String get usbContainerCreationFailed => 'Error al crear el contenedor USB.';

  @override
  String get formattingErasesEverythingWarning =>
      'Formatear borra todo el contenido de la unidad.';

  @override
  String get selectUsbDriveLabel => 'Seleccionar unidad USB';

  @override
  String get noUsbStorageDetected => 'No se detectó almacenamiento USB';

  @override
  String get connectOtgDriveToFormat =>
      'Conecta una unidad OTG para formatearla';

  @override
  String get refreshListButton => 'Actualizar lista';

  @override
  String get readyToFormat => 'Listo para formatear';

  @override
  String get permissionRequired => 'Se requiere permiso';

  @override
  String get readingDriveCapacity => 'Leyendo la capacidad de la unidad…';

  @override
  String get mustNotExceedDriveCapacity =>
      'No debe superar la capacidad real de la unidad.';

  @override
  String get quickFormatTitle => 'Formato rápido';

  @override
  String get quickFormatDescription =>
      'Omite el relleno con ceros. Es más rápido, pero los datos antiguos no se borran de forma segura.';

  @override
  String get eraseAndCreateContainerButton => 'Borrar y crear contenedor';

  @override
  String get usbContainerCreationInProgressWait =>
      'Creación del contenedor en curso. Espera un momento.';

  @override
  String get formatUsbDriveScreenTitle => 'Formatear unidad USB';

  @override
  String get playlistTransitionAnimationLabel =>
      'Animación de transición de la lista de reproducción';

  @override
  String get playlistTransitionSlideLabel => 'Deslizar (predeterminado)';

  @override
  String get playlistTransitionFadeLabel => 'Desvanecer';

  @override
  String get playlistTransitionZoomLabel => 'Zoom y escala';

  @override
  String get playlistTransitionDepthLabel => 'Pila de profundidad';

  @override
  String get playlistTransitionCubeLabel => 'Cubo 3D';

  @override
  String get playlistTransitionFlipLabel => 'Giro 3D';

  @override
  String get useBackupHeaderToggleTitle => 'Usar encabezado de respaldo';

  @override
  String get useBackupHeaderToggleSubtitle =>
      'Usa el encabezado de copia de seguridad al final del volumen si el principal está dañado.';

  @override
  String get keepCurrentOption => 'Mantener actual';

  @override
  String get toolExpandVolumeSubtitle =>
      'Amplía un volumen estándar, como el Volume Expander de escritorio';

  @override
  String get luksToolsExpandNote =>
      'Haz primero una copia de seguridad del contenedor. Admite LUKS1 y LUKS2. NTFS y ext2/3/4 pueden ampliarse en el sitio; FAT y exFAT no. El espacio añadido puede rellenarse con ceros cifrados. Un archivo clave sustituye a la contraseña.';

  @override
  String get bitlockerToolsExpandNote =>
      'Haz primero una copia de seguridad del contenedor. Esto reescribe los metadatos de BitLocker para cubrir el espacio añadido; prueba antes con una copia. Funciona con volúmenes BitLocker totalmente cifrados (Windows 7 o posterior), como archivo sin formato o dentro de un VHD/VHDX fijo o dinámico. En imágenes de disco, introduce el nuevo tamaño total; el disco virtual y su última partición (MBR o GPT) también crecen, así que la partición BitLocker debe ser la última. BitLocker To Go y el cifrado solo del espacio usado no son compatibles. NTFS puede ampliarse en el sitio; FAT y exFAT no. El espacio añadido puede rellenarse con ceros cifrados. Desbloquea con la contraseña o la clave de recuperación de 48 dígitos.';

  @override
  String get bitlockerToolsPasswordLabel =>
      'Contraseña o clave de recuperación';

  @override
  String get toolHiddenInExistingTitle => 'Añadir volumen oculto';

  @override
  String get toolHiddenInExistingSubtitle =>
      'Crear un volumen oculto dentro de un volumen estándar existente';

  @override
  String get vcToolsNoContainer => 'Ningún contenedor seleccionado';

  @override
  String get vcToolsPasswordLabel => 'Contraseña del volumen';

  @override
  String get vcToolsPimLabel => 'PIM (opcional)';

  @override
  String get vcToolsInitFreeSpace => 'Inicializar nuevo espacio';

  @override
  String get vcToolsInitFreeSpaceHint =>
      'Rellena el espacio añadido con datos cifrados para que no se distinga del resto. Desactívalo para una ampliación rápida.';

  @override
  String get vcToolsExpandAction => 'Expandir volumen';

  @override
  String get vcToolsExpandNote =>
      'Primero se amplía el contenedor y luego el sistema de archivos ocupa el espacio nuevo cuando es posible (NTFS, ext2/3/4). FAT y exFAT no pueden ampliarse en el sitio; su espacio nuevo queda sin asignar. Haz antes una copia de seguridad.';

  @override
  String get vcToolsExpandDone => 'Volumen expandido';

  @override
  String get vcToolsGrowFsToggle => 'Ampliar también el sistema de archivos';

  @override
  String get vcToolsGrowFsToggleHint =>
      'Permite que los volúmenes NTFS y ext2/3/4 usen el espacio nuevo de inmediato, sin reformatear.';

  @override
  String get vcToolsGrowFsOnlyAction => 'Ampliar solo el sistema de archivos';

  @override
  String get vcToolsFsGrown =>
      'Sistema de archivos ampliado: el espacio añadido ya se puede usar.';

  @override
  String get vcToolsFsAlreadyFills =>
      'El sistema de archivos ya ocupa todo el volumen.';

  @override
  String get vcToolsFsUnsupported =>
      'Este sistema de archivos no puede ampliarse en el sitio (FAT, exFAT). El espacio nuevo queda sin asignar hasta que reformatees; haz antes una copia de tus archivos.';

  @override
  String get vcToolsFsBusy =>
      'Aún hay archivos abiertos. Ciérralos, bloquea el volumen y reintenta «Ampliar solo el sistema de archivos».';

  @override
  String get vcToolsFsNeedsCheck =>
      'El sistema de archivos necesita una comprobación. Ejecuta «Comprobar y reparar» y luego usa «Ampliar solo el sistema de archivos».';

  @override
  String get vcToolsFsFailed =>
      'No se pudo ampliar el sistema de archivos. El volumen sí se amplió; ejecuta «Comprobar y reparar» antes de usarlo.';

  @override
  String get vcToolsAnalyzeAction => 'Comprobar espacio libre';

  @override
  String get vcToolsMaxHidden => 'Tamaño máximo de volumen oculto posible';

  @override
  String get vcToolsNoRoom =>
      'No hay espacio para un volumen oculto: el final del volumen exterior está en uso.';

  @override
  String get vcToolsHiddenSizeLabel => 'Tamaño del volumen oculto (MiB)';

  @override
  String get vcToolsHiddenPasswordLabel => 'Contraseña del volumen oculto';

  @override
  String get vcToolsHiddenConfirmLabel =>
      'Confirmar contraseña del volumen oculto';

  @override
  String get vcToolsHiddenFsLabel => 'Sistema de archivos del volumen oculto';

  @override
  String get vcToolsQuickFormat => 'Formato rápido';

  @override
  String get vcToolsCreateHiddenAction => 'Crear volumen oculto';

  @override
  String get vcToolsHiddenDone => 'Volumen oculto creado';

  @override
  String get vcToolsHiddenNote =>
      'El volumen oculto usa el espacio libre al final del volumen exterior. Monta siempre el volumen exterior con protección del volumen oculto al escribir en él, o el oculto podría sobrescribirse.';

  @override
  String get vcToolsPasswordsDiffer => 'Las contraseñas no coinciden.';

  @override
  String get vcToolsInvalidSize => 'Introduce un tamaño válido.';

  @override
  String get vcToolsCredentialsRequired =>
      'Introduce la contraseña del volumen o añade un archivo de claves.';

  @override
  String get readOnlyModeLabel => 'Modo de solo lectura';

  @override
  String get alwaysOpenReadOnlyLabel => 'Siempre en modo de solo lectura';

  @override
  String get changePasswordTitle => 'Cambiar contraseña';

  @override
  String get confirmNewPasswordLabel => 'Confirmar nueva contraseña';

  @override
  String get mediaDiagnosticsTitle => 'Diagnóstico de medios';

  @override
  String get textEditorReadOnlyIndicatorLabel => 'Solo lectura';

  @override
  String get textEditorCaretScrubberLabel =>
      'Arrastra hacia la izquierda o derecha para mover el cursor';

  @override
  String get textEditorFindTooltip => 'Buscar en el archivo';

  @override
  String get textEditorFindHint => 'Buscar';

  @override
  String get textEditorReplaceHint => 'Reemplazar';

  @override
  String get textEditorToggleReplaceTooltip => 'Alternar reemplazar';

  @override
  String get textEditorPreviousMatchTooltip => 'Coincidencia anterior';

  @override
  String get textEditorNextMatchTooltip => 'Coincidencia siguiente';

  @override
  String get textEditorCaseSensitiveTooltip =>
      'Coincidir mayúsculas y minúsculas';

  @override
  String get textEditorRegexTooltip => 'Usar expresión regular';

  @override
  String get textEditorCloseFindTooltip => 'Cerrar búsqueda';

  @override
  String get textEditorNoMatches => 'Sin resultados';

  @override
  String get textEditorReplaceAllButton => 'Reemplazar todo';

  @override
  String get textEditorMoreActionsTooltip => 'Más acciones';

  @override
  String get textEditorGoToLineMenuItem => 'Ir a la línea…';

  @override
  String get textEditorGoToStartMenuItem => 'Ir al principio';

  @override
  String get textEditorGoToEndMenuItem => 'Ir al final';

  @override
  String get textEditorFormatDocumentMenuItem => 'Dar formato al documento';

  @override
  String get textEditorMinifyJsonMenuItem => 'Minificar JSON';

  @override
  String get textEditorFormatFailedMessage =>
      'No se pudo formatear este archivo: comprueba primero que sea válido';

  @override
  String get textEditorGoToLineDialogTitle => 'Ir a la línea';

  @override
  String get textEditorGoToLineFieldLabel => 'Número de línea';

  @override
  String textEditorGoToLineHelperText(int maxLine) {
    return '1–$maxLine';
  }

  @override
  String textEditorGoToLineInvalidNumber(int maxLine) {
    return 'Introduce un número de línea entre 1 y $maxLine';
  }

  @override
  String get goToLineButton => 'Ir';

  @override
  String selectionBarSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementos seleccionados',
      one: '1 elemento seleccionado',
    );
    return '$_temp0';
  }

  @override
  String get selectAll => 'Seleccionar todo';

  @override
  String get deselectAll => 'Deseleccionar todo';

  @override
  String get layoutModeMasonry => 'Mosaico';

  @override
  String get conflictResolutionTitle => 'Conflicto de archivo';

  @override
  String get replaceExistingFile => 'Reemplazar archivo existente';

  @override
  String get sortContainersModeManual => 'Manual (arrastrar para reordenar)';

  @override
  String get sortContainersModeUnlockStatus =>
      'Estado de desbloqueo (desbloqueados primero)';

  @override
  String get sortContainersModeNameAZ => 'Nombre (A–Z)';

  @override
  String get sortContainersModeNameZA => 'Nombre (Z–A)';

  @override
  String get sortContainersModeNewest => 'Más recientes primero';

  @override
  String get sortContainersModeOldest => 'Más antiguos primero';

  @override
  String get thumbnailCacheAppCacheLabel => 'Caché de la app';

  @override
  String get thumbnailCacheAppCacheDesc =>
      'Cifradas en la caché de la app. Rápido; se borra automáticamente cuando hay poco espacio.';

  @override
  String get thumbnailCacheInContainerLabel => 'Dentro del contenedor';

  @override
  String get thumbnailCacheInContainerDesc =>
      'Se guardan dentro del contenedor cifrado. Protegido, pero las escrituras son más lentas.';

  @override
  String get thumbnailCacheHiddenFolderLabel => 'Carpeta oculta';

  @override
  String get thumbnailCacheHiddenFolderDesc =>
      'Se guardan en una carpeta oculta .thumbcache en la raíz. No se borra automáticamente.';

  @override
  String get thumbnailCacheDisabledLabel => 'Desactivado';

  @override
  String get thumbnailCacheDisabledDesc =>
      'Sin caché en disco. Las miniaturas se regeneran en cada carga.';

  @override
  String get unlockContainerTitle => 'Desbloquear contenedor';

  @override
  String get standardVolumeSlotName => 'Volumen estándar';

  @override
  String get passwordLabel => 'Contraseña';

  @override
  String get unlockVaultButtonLabel => 'Desbloquear bóveda';

  @override
  String get cryfsStorageAccessWarning =>
      'CryFS usa miles de archivos de bloque pequeños. Sin acceso directo al almacenamiento es mucho más lento.';

  @override
  String get folderVaultStorageAccessWarning =>
      'El acceso directo al almacenamiento está desactivado. Las bóvedas de carpeta pueden ser más lentas.';

  @override
  String get unlockDriveButton => 'Desbloquear unidad';

  @override
  String get selectAllAction => 'Seleccionar todo';

  @override
  String get clearSelectionAction => 'Borrar selección';

  @override
  String get clearSelectionTooltip => 'Borrar selección';

  @override
  String get selectionOptionsTooltip => 'Opciones de selección';

  @override
  String get readOnlyContainerTooltip => 'Contenedor de solo lectura';

  @override
  String get moveAction => 'Mover';

  @override
  String get renameAction => 'Renombrar';

  @override
  String get exportToDeviceAction => 'Exportar al dispositivo';

  @override
  String get openWithAppAction => 'Abrir con app';

  @override
  String get shareAction => 'Compartir';

  @override
  String get pinAction => 'Fijar';

  @override
  String get pinSelectedAction => 'Fijar seleccionados';

  @override
  String get unpinAction => 'Desfijar';

  @override
  String get unpinSelectedAction => 'Desfijar seleccionados';

  @override
  String get documentProviderSettingsMenu =>
      'Ajustes del proveedor de documentos';

  @override
  String get exposeAsDocumentProviderMenu =>
      'Exponer como proveedor de documentos';

  @override
  String get searchInThisFolderHint => 'Buscar en esta carpeta…';

  @override
  String get clearTooltip => 'Borrar';

  @override
  String get backToDashboardTooltip => 'Volver al panel principal';

  @override
  String get cancelPasteButton => 'Cancelar pegado';

  @override
  String get cancelImportButton => 'Cancelar importación';

  @override
  String get continueButton => 'Continuar';

  @override
  String get skipButton => 'Omitir';

  @override
  String get keepBothButton => 'Conservar ambos';

  @override
  String get clearAllButton => 'Borrar todo';

  @override
  String get autoMountWhenUnlocksTitle =>
      'Montar automáticamente al desbloquear el contenedor';

  @override
  String get autoMountWhenUnlocksSubtitle =>
      'Exponer esta carpeta automáticamente de nuevo la próxima vez';

  @override
  String get unmountButton => 'Desmontar';

  @override
  String get filtersMenuItem => 'Filtros';

  @override
  String get sortOptionsTooltip => 'Opciones de orden';

  @override
  String get layoutOptionsTooltip => 'Opciones de diseño';

  @override
  String get lockContainerTooltip => 'Bloquear contenedor';

  @override
  String get renameTooltip => 'Renombrar';

  @override
  String get cancelUpdatingPasswordTooltip =>
      'Cancelar actualización de contraseña';

  @override
  String get unlockSettingsButton => 'Ajustes de desbloqueo';

  @override
  String get updateSavedCredentialsButton =>
      'Actualizar credenciales guardadas';

  @override
  String get verifyCredentialsTitle => 'Verificar credenciales';

  @override
  String get verifyButton => 'Verificar';

  @override
  String get displayNameTitle => 'Nombre visible';

  @override
  String get containerNameHint => 'Nombre del contenedor';

  @override
  String get deleteFileDialogTitle => '¿Eliminar archivo?';

  @override
  String get deleteFilePermanentWarning =>
      'Esta acción es permanente y no se puede deshacer.';

  @override
  String get unsavedChangesTitle => 'Cambios no guardados';

  @override
  String get unsavedChangesMessage =>
      'Hay cambios sin guardar. ¿Guardar antes de cerrar?';

  @override
  String get discardButton => 'Descartar';

  @override
  String get decryptingFileContent => 'Descifrando el contenido del archivo...';

  @override
  String get cannotOpenFile => 'No se puede abrir el archivo';

  @override
  String get changesSavedSuccessfully => 'Cambios guardados correctamente';

  @override
  String saveFailedWithError(String error) {
    return 'Error al guardar: $error';
  }

  @override
  String linesCount(int count) {
    return 'Líneas: $count';
  }

  @override
  String charsCount(int count) {
    return 'Caracteres: $count';
  }

  @override
  String get textEditorDecryptFailedMessage =>
      'Error al descifrar el archivo de la bóveda.';

  @override
  String get textEditorInvalidTextFileMessage =>
      'El archivo no parece ser un archivo de texto válido.';

  @override
  String get textEditorWriteBackFailedMessage =>
      'Error al escribir el archivo de vuelta en la bóveda.';

  @override
  String get markdownViewerPreviewTooltip => 'Vista previa';

  @override
  String get markdownEmptyPreviewMessage =>
      'Aún no hay nada para previsualizar.';

  @override
  String get backTooltip => 'Atrás';

  @override
  String get forwardTooltip => 'Adelante';

  @override
  String get reloadTooltip => 'Recargar';

  @override
  String get optionsTooltip => 'Opciones';

  @override
  String get htmlViewerErrorTitle => 'No se puede mostrar esta página';

  @override
  String get htmlViewerLoadFailedMessage => 'Error al cargar el archivo';

  @override
  String get enableJavaScriptDialogTitle => '¿Activar JavaScript?';

  @override
  String get enableJavaScriptDialogMessage =>
      'La página podrá ejecutar sus propios scripts locales. Sigue sin tener acceso a la red.';

  @override
  String get disableJavaScriptMenu => 'Desactivar JavaScript';

  @override
  String get enableJavaScriptMenu => 'Activar JavaScript';

  @override
  String get enterFullscreenMenu => 'Entrar en pantalla completa';

  @override
  String get thisFolderMenu => 'Esta carpeta';

  @override
  String get allInclSubfoldersMenu => 'Todo (incl. subcarpetas)';

  @override
  String get disableShuffleMenu => 'Desactivar aleatorio';

  @override
  String get shufflePlaylistMenu => 'Reproducir lista al azar';

  @override
  String get playlistOptionsTooltip => 'Opciones de la lista de reproducción';

  @override
  String get screenOrientationMenu => 'Orientación de pantalla';

  @override
  String get playlistTransitionMenu => 'Transición de la lista de reproducción';

  @override
  String get renameFileMenu => 'Renombrar archivo';

  @override
  String get deleteFileMenu => 'Eliminar archivo';

  @override
  String get thumbnailCarouselTooltip => 'Carrusel de miniaturas';

  @override
  String get advancedSettingsTooltip => 'Ajustes avanzados';

  @override
  String get previousTooltip => 'Anterior';

  @override
  String get nextTooltip => 'Siguiente';

  @override
  String get diagnosticsCopiedToClipboard =>
      'Diagnóstico copiado al portapapeles';

  @override
  String get diagnosticsErrorLabel => 'Error';

  @override
  String get diagnosticsStateBuffering => 'Cargando';

  @override
  String get diagnosticsStatePlaying => 'Reproduciendo';

  @override
  String get diagnosticsStatePaused => 'Pausado';

  @override
  String get rotate90Label => 'Girar 90°';

  @override
  String get imageFitModeLabel => 'Modo de ajuste de imagen';

  @override
  String get slideshowDelayLabel => 'Retardo de presentación';

  @override
  String get playbackSpeedLabel => 'Velocidad de reproducción';

  @override
  String get subtitlesLabel => 'Subtítulos';

  @override
  String get playbackSettingsTitle => 'Ajustes de reproducción';

  @override
  String get imageFitContain => 'Contener';

  @override
  String get imageFitWidth => 'Ajustar ancho';

  @override
  String get imageFitHeight => 'Ajustar alto';

  @override
  String nSecondsDelay(int n) {
    return '$n segundos';
  }

  @override
  String playbackSpeedNormal(String speed) {
    return '${speed}x (normal)';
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
  String get sourceCodeTooltip => 'Código fuente';

  @override
  String get donateTooltip => 'Donar';

  @override
  String get shareAppTooltip => 'Compartir app';

  @override
  String get resetToDefaultsTooltip => 'Restablecer valores predeterminados';

  @override
  String get staticLabel => 'Estático';

  @override
  String get unmuteTooltip => 'Activar sonido';

  @override
  String get muteTooltip => 'Silenciar';

  @override
  String get clearThumbnailCacheDialogTitle =>
      '¿Borrar la caché de miniaturas?';

  @override
  String get clearThumbnailCacheDialogMessage =>
      'Elimina las miniaturas en caché de esta bóveda. Se regeneran al explorar los archivos multimedia.';

  @override
  String get clearCacheButton => 'Borrar caché';

  @override
  String get appCacheClearedUnlockMessage =>
      'Caché de la app borrada. Desbloquea el contenedor para borrar la caché interna.';

  @override
  String get allThumbnailCachesClearedMessage =>
      'Todas las cachés de miniaturas se borraron correctamente.';

  @override
  String get appCacheClearedContainerFailedMessage =>
      'Se borró la caché de la app, pero no se pudo borrar la del interior del contenedor.';

  @override
  String get failedToClearThumbnailCachesMessage =>
      'Error al borrar las cachés de miniaturas.';

  @override
  String get authenticateToModifySettingsPrompt =>
      'Autentícate para modificar los ajustes';

  @override
  String get usbVaultSettingsTitle => 'Ajustes de la bóveda USB';

  @override
  String get vaultSettingsTitle => 'Ajustes de la bóveda';

  @override
  String get generalSectionHeader => 'General';

  @override
  String get securityCredentialsSectionHeader => 'Seguridad y credenciales';

  @override
  String get securityOptionsLockedTitle => 'Opciones de seguridad bloqueadas';

  @override
  String get authenticateOriginalCredentialsMessage =>
      'Autentícate con las credenciales originales para cambiar los ajustes de seguridad.';

  @override
  String get unlockCredentialsLabel => 'Credenciales de desbloqueo';

  @override
  String get unavailableSuffixLabel => '(No disponible)';

  @override
  String get patternSetupRequiredBeforeSaving =>
      'Configura un patrón antes de guardar.';

  @override
  String get changePatternButton => 'Cambiar patrón';

  @override
  String get setPatternButton => 'Establecer patrón';

  @override
  String get cacheDerivedKeyLabel => 'Guardar clave derivada en caché';

  @override
  String get cryfsSkipScryptKdfSubtitle =>
      'Omitir la KDF scrypt de CryFS la próxima vez (la clave se guarda en Android Keystore)';

  @override
  String get reuseKeyMaterialKeystoreSubtitle =>
      'Reutilizar material de claves en Android Keystore';

  @override
  String nDays(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días',
      one: '1 día',
    );
    return '$_temp0';
  }

  @override
  String get cacheDerivedKeyLifetimeTitle => 'Duración de la clave en caché';

  @override
  String get cacheDerivedKeyLifetimeNever => 'Hasta que lo desactive';

  @override
  String cacheDerivedKeyLifetimeExpiresOn(String date) {
    return 'Se eliminará automáticamente el $date';
  }

  @override
  String get pinAlgorithmSkipAutoDetectSubtitle =>
      'Fija el algoritmo para omitir la detección automática al desbloquear.';

  @override
  String get changeContainerPasswordTitle =>
      'Cambiar contraseña del contenedor';

  @override
  String get bitlockerCredentialsChangeNotSupportedMessage =>
      'Las credenciales de BitLocker no se pueden cambiar aquí. Usa \"Administrar BitLocker\" en Windows.';

  @override
  String get systemIntegrationSectionHeader => 'Sistema e integración';

  @override
  String get autoLockDurationLabel => 'Duración del bloqueo automático';

  @override
  String get neverAutoLockOptionSubtitle =>
      'Permanece abierto incluso cuando la app se bloquea o la pantalla se apaga';

  @override
  String get defaultAutoLockOptionSubtitle =>
      'Sigue los ajustes de bloqueo automático y bloqueo de pantalla de la app';

  @override
  String get exposeContentToFilePickerSubtitle =>
      'Exponer el contenido al selector de archivos del sistema cuando esté desbloqueado';

  @override
  String get thumbnailStorageSectionHeader => 'Almacenamiento de miniaturas';

  @override
  String get cacheModeLabel => 'Modo de caché';

  @override
  String get useGlobalDefaultSubtitle => 'Usar el valor predeterminado global';

  @override
  String get thumbnailQualityLabel => 'Calidad de miniaturas';

  @override
  String get clearThumbnailCacheTitle => 'Borrar caché de miniaturas';

  @override
  String get vaultInformationSectionHeader => 'Información de la bóveda';

  @override
  String get vaultInformationTileTitle => 'Ver detalles de la bóveda';

  @override
  String get vaultInfoLocationLabel => 'Ubicación';

  @override
  String get vaultInfoRequiresUnlockTitle => 'Desbloqueo necesario';

  @override
  String get vaultInfoRequiresUnlockMessage =>
      'Desbloquea esta bóveda para ver sus detalles técnicos.';

  @override
  String get vaultInfoLoadFailedTitle =>
      'No se pudo cargar la información de la bóveda';

  @override
  String get vaultInfoLoadFailedMessage =>
      'Ocurrió un error al leer los detalles de esta bóveda.';

  @override
  String get vaultInfoVolumeSizeLabel => 'Tamaño del volumen';

  @override
  String get vaultInfoFileSystemLabel => 'Sistema de archivos';

  @override
  String get vaultInfoReadOnlyLabel => 'Solo lectura';

  @override
  String get vaultInfoLuksVersionLabel => 'Versión de LUKS';

  @override
  String get vaultInfoSectorSizeLabel => 'Tamaño de sector';

  @override
  String get vaultInfoVaultFormatLabel => 'Formato de la bóveda';

  @override
  String get vaultInfoCipherComboLabel => 'Combinación de cifrado';

  @override
  String get vaultInfoShorteningThresholdLabel =>
      'Umbral de acortamiento de nombres de archivo';

  @override
  String get vaultInfoFormatVersionLabel => 'Versión de formato';

  @override
  String get vaultInfoContentCipherLabel => 'Cifrado de contenido';

  @override
  String get vaultInfoFilenameEncryptionLabel => 'Nombres de archivo';

  @override
  String get vaultInfoPlaintextNamesValue => 'Sin cifrar';

  @override
  String get vaultInfoEncryptedNamesValue => 'Cifrados';

  @override
  String get vaultInfoBlockCipherLabel => 'Cifrado de bloque';

  @override
  String get vaultInfoCreatedWithVersionLabel => 'Creada con';

  @override
  String get vaultInfoLastOpenedWithVersionLabel =>
      'Abierta por última vez con';

  @override
  String get vaultInfoYesValue => 'Sí';

  @override
  String get vaultInfoNoValue => 'No';

  @override
  String get vaultInfoBitlockerNote =>
      'Los metadatos del encabezado de BitLocker no se analizan, por lo que no hay detalles de cifrado ni de versión.';

  @override
  String get patternSetupRequiredAboveBeforeSaving =>
      'Configura un patrón arriba antes de guardar.';

  @override
  String get passwordOrCacheDerivedKeyRequiredMessage =>
      'Este método de desbloqueo requiere una contraseña, o \"Guardar clave derivada en caché\" con archivos clave.';

  @override
  String get saveConfigurationButton => 'Guardar configuración';

  @override
  String get incorrectPatternError => 'Patrón incorrecto';

  @override
  String get verifyPatternTitle => 'Verificar patrón';

  @override
  String get verificationFailedError => 'Error de verificación';

  @override
  String get incorrectCredentialsError => 'Credenciales incorrectas';

  @override
  String get containerPasswordOptionalLabel =>
      'Contraseña del contenedor (opcional si solo usas archivo clave)';

  @override
  String get pimOptionalLabel => 'PIM (opcional)';

  @override
  String get usbDriveLockedLabel => 'Unidad USB · Bloqueada';

  @override
  String get lockedContainerLabel => 'Contenedor bloqueado';

  @override
  String get operationInProgressWaitMessage =>
      'Hay una operación en curso. Espera antes de bloquear.';

  @override
  String lockFailedMessage(String errorType) {
    return 'Error al bloquear: $errorType';
  }

  @override
  String get newPasswordOrKeyfilesRequired =>
      'Se requiere una nueva contraseña o archivos clave.';

  @override
  String get newPasswordsDoNotMatch => 'Las nuevas contraseñas no coinciden.';

  @override
  String get passwordChangedSuccessfullyMessage =>
      'Contraseña cambiada correctamente.';

  @override
  String get failedToChangePasswordMessage =>
      'Error al cambiar la contraseña. Comprueba las credenciales anteriores.';

  @override
  String get currentCredentialsSectionHeader => 'Credenciales actuales';

  @override
  String get oldPasswordLabel => 'Contraseña anterior';

  @override
  String get oldPimOptionalLabel => 'PIM anterior (opcional)';

  @override
  String get newCredentialsSectionHeader => 'Nuevas credenciales';

  @override
  String get newPimOptionalLabel => 'Nuevo PIM (opcional)';

  @override
  String get noContainersYetTitle => 'Aún no hay contenedores';

  @override
  String get dashboardEmptyStateMessage =>
      'Monta un contenedor VeraCrypt, conecta una unidad USB o crea una bóveda nueva.';

  @override
  String get sortFieldName => 'Nombre';

  @override
  String get sortFieldSize => 'Tamaño';

  @override
  String get sortFieldType => 'Tipo';

  @override
  String get sortFieldDate => 'Fecha';

  @override
  String get layoutModeDetailedList => 'Lista detallada';

  @override
  String get layoutModeCompactList => 'Lista compacta';

  @override
  String get layoutModeGalleryGrid => 'Cuadrícula de galería';

  @override
  String get galleryModeAction => 'Galería';

  @override
  String get galleryModeTooltip => 'Modo galería';

  @override
  String get optionsAction => 'Opciones';

  @override
  String get optionsActionTooltip => 'Opciones';

  @override
  String get dateToday => 'Hoy';

  @override
  String get dateYesterday => 'Ayer';

  @override
  String get dateEarlier => 'Anteriormente';

  @override
  String get readOnlyCantDeleteTooltip => 'Solo lectura — no se puede eliminar';

  @override
  String get readOnlyCantMoveTooltip => 'Solo lectura — no se puede mover';

  @override
  String get readOnlyCantRenameTooltip =>
      'Solo lectura — no se puede renombrar';

  @override
  String sizeCalculatingWithBytesLabel(String bytes) {
    return '$bytes (calculando…)';
  }

  @override
  String get sizeCalculatingLabel => 'calculando…';

  @override
  String get editSecureItemsToRenameMessage =>
      'Edita los elementos seguros para renombrarlos';

  @override
  String get vaultItemsCannotBeOpenedExternallyMessage =>
      'Los elementos de la bóveda no se pueden abrir en apps externas';

  @override
  String get itemsCannotBeSharedMessage =>
      'Estos elementos no se pueden compartir con otras apps';

  @override
  String get mountedReadOnlyTooltip => 'Montado en solo lectura';

  @override
  String get readOnlyBadgeAbbreviation => 'SL';

  @override
  String freeSpaceLabel(String bytes) {
    return '$bytes libres';
  }

  @override
  String get filteredLabel => 'filtrado';

  @override
  String statsFolderCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count carpetas',
      one: '1 carpeta',
    );
    return '$_temp0';
  }

  @override
  String statsFileCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivos',
      one: '1 archivo',
    );
    return '$_temp0';
  }

  @override
  String get filterAllFilesOption => 'Todos los archivos';

  @override
  String get filterImagesOption => 'Imágenes';

  @override
  String get filterVideosOption => 'Vídeos';

  @override
  String get filterAudioOption => 'Audio';

  @override
  String get filterDocumentsOption => 'Documentos';

  @override
  String get folderExposedAsStorageExplanation =>
      'Esta carpeta se expone como ubicación de almacenamiento, por lo que otras apps pueden explorar sus archivos.';

  @override
  String conflictItemsAlreadyExistTitle(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ya existen $count elementos',
      one: 'Ya existe 1 elemento',
    );
    return '$_temp0';
  }

  @override
  String get conflictResolutionSubtitle =>
      'Elige una acción para cada elemento o aplica una a todos.';

  @override
  String get skipAllChipLabel => 'Omitir todo';

  @override
  String get overwriteAllChipLabel => 'Sobrescribir todo';

  @override
  String get overwriteItemDropdownLabel => 'Sobrescribir';

  @override
  String get overwriteFolderDropdownLabel => 'Sobrescribir carpeta';

  @override
  String get fileOpsTransfersInProgressTitle => 'Transferencias en curso';

  @override
  String get fileOpsRecentTransfersTitle => 'Transferencias recientes';

  @override
  String get fileOpsNoRecentTransfersMessage =>
      'No hay transferencias recientes';

  @override
  String get fileOpsNoRecentTransfersSubtitle =>
      'Las copias, movimientos y eliminaciones aparecerán aquí mientras se ejecutan.';

  @override
  String fileOpsShowDetailsLabel(num count) {
    return 'Mostrar detalles';
  }

  @override
  String get fileOpsDismissTooltip => 'Descartar';

  @override
  String fileOpsItemsFailedLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementos fallaron:',
      one: '1 elemento falló:',
    );
    return '$_temp0';
  }

  @override
  String fileOpsMoreItemsLabel(num count) {
    return '+ $count más';
  }

  @override
  String get transferActivityTooltip => 'Transferencias';

  @override
  String fileOpsSpeedLabel(String speed) {
    return '$speed/s';
  }

  @override
  String fileOpsEtaLabel(String time) {
    return '~$time restante';
  }

  @override
  String archiveErrorReadingFile(String error) {
    return 'Error al leer el archivo: $error';
  }

  @override
  String get archivePreviewNotAvailableMessage =>
      'Vista previa no disponible para este tipo de archivo.';

  @override
  String get avifFailedToRenderMessage => 'Error al renderizar AVIF';

  @override
  String get encryptedImageLoadFailedMessage =>
      'Error al cargar la imagen cifrada';

  @override
  String encryptedImageLoadFailedWithReasonMessage(String error) {
    return 'Error al cargar la imagen cifrada: $error';
  }

  @override
  String get imagePreviewTooLargeMessage =>
      'Esta imagen es demasiado grande para previsualizarla';

  @override
  String get imagePreviewOutOfMemoryMessage =>
      'No hay memoria suficiente para previsualizar esta imagen. Cierra otras apps y reintenta.';

  @override
  String get invalidOrCorruptedImageMessage =>
      'Formato de imagen no válido o dañado.';

  @override
  String mediaViewerPlaylistPositionLabel(num current, num total) {
    return '$current de $total';
  }

  @override
  String mediaViewerPlaylistPositionScanningLabel(num current, num total) {
    return '$current de $total  ·  buscando…';
  }

  @override
  String get mediaViewerScanningLabel => 'Buscando…';

  @override
  String get mediaFileDeletedMessage => 'Archivo eliminado correctamente';

  @override
  String get mediaFileDeleteFailedMessage => 'Error al eliminar el archivo';

  @override
  String get mediaFileRenamedMessage => 'Archivo renombrado correctamente';

  @override
  String get aboutScreenTitle => 'Acerca de';

  @override
  String get couldNotOpenLinkMessage => 'No se pudo abrir el enlace';

  @override
  String get fileManagerSettingsTitle => 'Ajustes del gestor de archivos';

  @override
  String get showMediaThumbnailsLabel => 'Mostrar miniaturas de medios';

  @override
  String get showMediaThumbnailsDesc =>
      'Muestra miniaturas de imágenes y vídeos en la vista de lista';

  @override
  String get showFileNamesLabel => 'Mostrar nombres de archivo';

  @override
  String get showFileNamesDesc =>
      'Muestra etiquetas de texto debajo de los elementos en la vista de cuadrícula';

  @override
  String get showBreadcrumbBarLabel => 'Mostrar barra de ruta';

  @override
  String get showBreadcrumbBarDesc =>
      'Barra de navegación de ruta en la parte superior del explorador';

  @override
  String get showStatsBarLabel => 'Mostrar barra de estadísticas';

  @override
  String get showStatsBarDesc =>
      'Banner con el número de archivos e información de espacio libre';

  @override
  String get autoStartPlaylistModeLabel =>
      'Iniciar automáticamente el modo lista de reproducción';

  @override
  String get autoStartPlaylistModeDesc =>
      'Inicia en modo lista de reproducción al abrir un elemento multimedia';

  @override
  String get showPlaylistCarouselLabel =>
      'Mostrar carrusel de lista de reproducción';

  @override
  String get pauseLabel => 'Pausar';

  @override
  String get playLabel => 'Reproducir';

  @override
  String get emptyFolderTitle => 'Carpeta vacía';

  @override
  String get emptyFolderMessage =>
      'Usa la acción Añadir para crear archivos o importar desde el dispositivo.';

  @override
  String get noResultsTitle => 'Sin resultados';

  @override
  String noResultsForQueryMessage(String query) {
    return 'Nada en esta carpeta coincide con \"$query\".';
  }

  @override
  String get playlistScrollModeMenu =>
      'Modo de desplazamiento de la lista de reproducción';

  @override
  String get playlistScrollHorizontalLabel => 'Horizontal';

  @override
  String get playlistScrollVerticalPageLabel => 'Vertical por páginas';

  @override
  String get playlistScrollVerticalContinuousLabel => 'Vertical continuo';

  @override
  String get redoTooltip => 'Rehacer';

  @override
  String get autosavingLabel => 'Autoguardando…';

  @override
  String get savingLabel => 'Guardando…';

  @override
  String cameraDisconnectedError(String message) {
    return 'Cámara desconectada: $message';
  }

  @override
  String get unknownErrorFallback => 'error desconocido';

  @override
  String get panoramaModeWide => 'Amplio';

  @override
  String get panoramaStitching => 'Uniendo imágenes…';

  @override
  String panoramaShotCount(int count) {
    return 'Fotos: $count';
  }

  @override
  String get panoramaWaitingForMotionSensor =>
      'Esperando al sensor de movimiento…';

  @override
  String get panoramaStartSphereHint =>
      'Toca el obturador y apunta a cada punto';

  @override
  String get panoramaStartWideHint => 'Toca el obturador y barre suavemente';

  @override
  String get panoramaHoldStillHint => 'No te muevas…';

  @override
  String get panoramaKeepVerticallyAlignedHint =>
      'Mantén la alineación vertical';

  @override
  String get panoramaKeepLevelHint => 'Mantén el teléfono nivelado';

  @override
  String get panoramaAimAtDotOrHoldStillHint =>
      'Apunta a un punto (o no te muevas para disparar)';

  @override
  String get panoramaSlowDownHint => 'Ve más despacio';

  @override
  String get panoramaAimAtDotHint => 'Apunta a un punto';

  @override
  String panoramaFollowLineHint(String done) {
    return 'Sigue la línea — toca $done al terminar';
  }

  @override
  String get panoramaNoMotionSensorError =>
      'Este dispositivo no tiene sensor de movimiento para panorámicas';

  @override
  String get panoramaRearCameraRequiredError =>
      'Las panorámicas requieren la cámara trasera';

  @override
  String get panoramaNotEnoughPhotosError =>
      'No hay suficientes fotos. Sigue barriendo un poco más.';

  @override
  String get panoramaStitchFailedError => 'No se pudo unir la panorámica';

  @override
  String get cameraPermissionsRequiredMessage =>
      'Se requieren permisos de cámara y micrófono.';

  @override
  String cameraErrorMessage(String error) {
    return 'Error de cámara: $error';
  }

  @override
  String get cameraPhotoCaptureFailedMessage => 'Error al capturar la foto';

  @override
  String get cameraRecordingFailedMessage => 'Error en la grabación';

  @override
  String cameraRecordingFailedWithReasonMessage(String error) {
    return 'Error en la grabación: $error';
  }

  @override
  String get cameraRecordingTooShortMessage =>
      'La grabación fue demasiado corta para guardarse';

  @override
  String get cameraCouldNotSaveRecordingMessage =>
      'No se pudo guardar la grabación';

  @override
  String get cameraCouldNotSaveCaptureMessage =>
      'No se pudo guardar la captura. Sigue disponible para volver a intentarlo.';

  @override
  String get cameraNotEnoughVaultSpaceMessage =>
      'No hay espacio suficiente en la bóveda. Libera espacio y reintenta.';

  @override
  String cameraCouldNotSaveRecordingWithReasonMessage(String error) {
    return 'No se pudo guardar la grabación: $error';
  }

  @override
  String get aboutApplicationSectionHeader => 'Aplicación';

  @override
  String get aboutTagline =>
      'Gratis · Código abierto · Bóveda cifrada sin conexión';

  @override
  String get aboutVersionTitle => 'Versión';

  @override
  String aboutVersionSubtitle(String version) {
    return 'v$version';
  }

  @override
  String get aboutWhatsNewTitle => 'Novedades';

  @override
  String get aboutWhatsNewSubtitle =>
      'Consulta los cambios recientes y las notas de la versión';

  @override
  String get aboutPrivacySecurityTitle => 'Privacidad y seguridad';

  @override
  String get aboutPrivacySecuritySubtitleDesktop =>
      'Sin telemetría, el descifrado ocurre en memoria';

  @override
  String get aboutPrivacySheetSubtitleDesktop =>
      'Sin telemetría, descifrado en memoria y lo que el sistema aún puede conservar';

  @override
  String get aboutPrivacySecuritySubtitle =>
      'Sin acceso a la red, el descifrado ocurre en memoria';

  @override
  String get aboutSupportedFormatsSectionHeader => 'Formatos compatibles';

  @override
  String get aboutVeraCryptLuksTitle => 'VeraCrypt y LUKS1/2';

  @override
  String get aboutVeraCryptLuksSubtitle =>
      'Volúmenes estándar y ocultos, PIM personalizado, archivos clave, xts-plain64, Argon2id/i';

  @override
  String get aboutBitLockerTitle => 'BitLocker y BitLocker To Go';

  @override
  String get aboutBitLockerSubtitle =>
      'Compatibilidad con frases de contraseña de usuario y clave de recuperación numérica de 48 dígitos';

  @override
  String get aboutDirectoryVaultsTitle => 'Bóvedas de directorio';

  @override
  String get aboutDirectoryVaultsSubtitle =>
      'Cryptomator (v7/v8 SIV_GCM y SIV_CTRMAC), gocryptfs (v2 AES-GCM, XChaCha20 y AES-SIV), CryFS (v0.10+, 21 cifrados)';

  @override
  String get aboutVhdTitle => 'Discos duros virtuales (VHD / VHDX)';

  @override
  String get aboutVhdSubtitle =>
      'Traducción de BAT para imágenes de disco fijas y dinámicas expandibles';

  @override
  String get aboutNativeCoreEngineSectionHeader => 'Motor nativo principal';

  @override
  String get aboutCompiledLibrariesTitle => 'Bibliotecas C++ compiladas';

  @override
  String get aboutCompiledLibrariesBody =>
      '• BoringSSL (criptografía por hardware ARMv8 y SHA-2)\n• libavif y libgav1 (decodificador nativo de imágenes AVIF)\n• libarchive v3.8.9 (motor de archivos ZIP, 7-Zip, RAR y TAR)\n• ChaN FatFs v4.0.4 (FAT12/16/32 y exFAT)\n• Tuxera NTFS-3G y mkntfs integrado\n• e2fsprogs v1.47.4 libext2fs (ext2/ext3/ext4)\n• E/S virtual de Dislocker (BitLocker FVE / To Go)\n• VeraCrypt 1.26.29 (Twofish, Serpent, Camellia, Kuznyechik, Whirlpool, Streebog, BLAKE2s, Argon2id/i)\n• ZXing-C++ v3.1.1 (lectura de códigos QR)\n• cJSON v1.7.18 (metadatos de LUKS2 y Cryptomator)';

  @override
  String get aboutCommunitySectionHeader => 'Comunidad y código abierto';

  @override
  String get aboutReportIssueTitle => 'Informar de un problema';

  @override
  String get aboutReportIssueSubtitle =>
      '¿Encontraste un error? Envía un informe en GitHub';

  @override
  String get reportIssueSheetTitle => 'Informar de un problema';

  @override
  String get reportIssueSheetSubtitle =>
      'Elige la opción más cercana: se abre un formulario de GitHub rellenado';

  @override
  String get reportIssueBugTitle => 'Informe de error';

  @override
  String get reportIssueContainerTitle => 'Problema de contenedor/bóveda';

  @override
  String get reportIssueContainerSubtitle =>
      'Problema al desbloquear, montar o específico del formato';

  @override
  String get reportIssueFeatureTitle => 'Solicitud de función';

  @override
  String get reportIssueOtherTitle => 'Algo más';

  @override
  String get reportIssueOtherSubtitle =>
      'Explora todas las plantillas en GitHub';

  @override
  String get aboutContributorsTitle => 'Colaboradores';

  @override
  String get aboutContributorsSubtitle =>
      'Personas que ayudaron a construir VaultExplorer';

  @override
  String get aboutLicensesTitle => 'Licencias de código abierto';

  @override
  String get aboutLicensesSubtitle =>
      'Bibliotecas de terceros usadas en esta app';

  @override
  String get aboutFooterMadeWithLove => 'Hecho con ❤ por la privacidad.';

  @override
  String aboutShareText(String url) {
    return 'VaultExplorer — una bóveda gratuita, de código abierto y sin conexión para Android y escritorio.\n\nGuarda contraseñas, notas y archivos dentro de un contenedor cifrado (VeraCrypt, LUKS, BitLocker, Cryptomator, gocryptfs, CryFS).\n\n$url';
  }

  @override
  String get aboutShareLinkCopiedMessage =>
      'Se copió un enlace para compartir en tu portapapeles';

  @override
  String get aboutPrivacySheetTitle => 'Privacidad y seguridad de datos';

  @override
  String get aboutPrivacySheetSubtitle =>
      '100% sin conexión, diseño de seguridad en memoria local';

  @override
  String get privacyPointNoNetworkTitle => 'No requiere acceso a la red';

  @override
  String get privacyPointNoNetworkBody =>
      'VaultExplorer no solicita el permiso android.permission.INTERNET, así que no puede usar ninguna red.';

  @override
  String get privacyPointNoNetworkBodyDesktop =>
      'VaultExplorer no tiene análisis ni telemetría. La reproducción multimedia llega al reproductor integrado mediante una conexión únicamente local en este equipo, protegida por un token aleatorio.';

  @override
  String get privacyPointNoDiskLeaksBodyDesktop =>
      'El descifrado y el nuevo cifrado se realizan en memoria. Algunas acciones dejan datos legibles en este equipo: exportar, abrir un archivo en otra app y previsualizar un archivo desde dentro de un archivo comprimido. Las vistas previas de archivos comprimidos usan una carpeta privada que solo su cuenta puede abrir; se vacía al bloquear la bóveda o cerrar la app. Las ediciones grandes en bóvedas CryFS se mantienen en memoria o en un archivo temporal cifrado.';

  @override
  String get privacyPointSavedVaultsTitleDesktop =>
      'Lista de bóvedas guardadas';

  @override
  String get privacyPointSavedVaultsBodyDesktop =>
      'Los nombres, las rutas y los métodos de desbloqueo de las bóvedas que decida recordar se guardan en un archivo cifrado dentro de la carpeta local de datos de aplicación de su cuenta, no en Documentos ni en ninguna carpeta sincronizada. Active «No guardar la lista de bóvedas» en Ajustes para mantenerlos solo en memoria. Versiones anteriores guardaban esta lista sin cifrar en Documentos; si esa carpeta se sincroniza con la nube, elimine allí el antiguo archivo containers_v2.json.';

  @override
  String get privacyPointOsLimitsTitleDesktop =>
      'Lo que el sistema aún puede conservar';

  @override
  String get privacyPointOsLimitsBodyDesktop =>
      'Todo lo que exporte, abra en otra app, monte o copie fuera sale de la protección de VaultExplorer: la app receptora puede conservar una copia y su sistema operativo puede guardar listas de archivos recientes, volcados de fallos o de memoria y rastros de instalación. Use esas acciones solo para lo que necesite.';

  @override
  String get privacyPointNoDiskLeaksTitle => 'Descifrado en memoria';

  @override
  String get privacyPointNoDiskLeaksBody =>
      'El descifrado y el recifrado se hacen en memoria. Las pocas operaciones que necesitan un archivo temporal, como grabar vídeo o exportar, lo guardan en el almacenamiento privado de la app y lo sobrescriben con ceros al terminar.';

  @override
  String get privacyPointNoAnalyticsTitle => 'Sin análisis ni telemetría';

  @override
  String get privacyPointNoAnalyticsBody =>
      'Ningún informe de fallos, seguimiento de uso ni SDK de terceros recopila datos sobre ti o tu dispositivo.';

  @override
  String get privacyPointKeystoreTitleDesktop =>
      'Los secretos permanecen en el almacén de credenciales del sistema';

  @override
  String get privacyPointKeystoreBodyDesktop =>
      'Las contraseñas y claves recordadas se guardan con la protección de credenciales de su sistema operativo (Windows DPAPI o el depósito de claves de Linux), no en los archivos propios de VaultExplorer.';

  @override
  String get privacyPointKeystoreTitle =>
      'Los secretos permanecen en Android Keystore';

  @override
  String get privacyPointKeystoreBody =>
      'Las contraseñas, patrones y claves derivadas en caché que se recuerdan se cifran con AES-GCM mediante una clave del Android Keystore (respaldada por hardware cuando es posible).';

  @override
  String get privacyPointPosixTitle =>
      'Aceleración POSIX y acceso al almacenamiento';

  @override
  String get privacyPointPosixBody =>
      'Los archivos de las bóvedas de carpeta se leen y escriben directamente cuando es posible, sin pasar por la capa SAF, más lenta, de Android.';

  @override
  String get privacyPointScreenClipboardTitle =>
      'Protección de pantalla y portapapeles';

  @override
  String get privacyPointScreenClipboardBody =>
      'Bloqueo de la vista previa del selector de tareas, bloqueo opcional de capturas de pantalla (FLAG_SECURE) y limpieza automática del portapapeles corrupto al recuperar el foco de la ventana. Las contraseñas copiadas de los elementos de la bóveda se marcan como sensibles en Android 13+ y se borran automáticamente 30 segundos después si no se usan.';

  @override
  String get privacyPointMaskModeTitle => 'Modo Máscara';

  @override
  String get privacyPointMaskModeBody =>
      'Opcionalmente disfraza la app de un administrador de archivos local funcional, con otro icono y nombre. Mantén pulsado el título 2 segundos para acceder a tu bóveda.';

  @override
  String get privacyPointExternalLinksTitle =>
      'Los enlaces externos se abren en el navegador';

  @override
  String get privacyPointExternalLinksBody =>
      'Los enlaces se abren en tu navegador predeterminado.';

  @override
  String get truncatedListingWarning =>
      'Mostrando los primeros 50 000 elementos — esta carpeta tiene más archivos.';

  @override
  String get masonryStyleLabel => 'Diseño del mosaico';

  @override
  String get masonryStyleRows => 'Filas justificadas';

  @override
  String get masonryStyleColumns => 'Columnas';

  @override
  String get gridCornerStyleLabel => 'Esquinas de las miniaturas';

  @override
  String get gridCornerRoundedLabel => 'Redondeadas';

  @override
  String get gridCornerSquareLabel => 'Cuadradas';

  @override
  String get gridSpacingLabel => 'Espaciado de miniaturas';

  @override
  String get gridSpacingNone => 'Ninguno';

  @override
  String gridSpacingValue(int value) {
    return '$value dp';
  }

  @override
  String get thumbnailAutoSizeLabel => 'Ajustar al tamaño de celda';

  @override
  String thumbnailQualityAutoSummary(int quality) {
    return 'Tamaño automático · $quality % de calidad';
  }

  @override
  String thumbnailQualitySummary(int size, int quality) {
    return '$size px · calidad $quality%';
  }

  @override
  String get toolbarLayoutSectionHeader => 'Diseño de la barra de herramientas';

  @override
  String get listViewOptionsSectionHeader => 'Opciones de vista de lista';

  @override
  String get detailedListViewColumnsSectionHeader =>
      'Columnas de la vista de lista detallada';

  @override
  String get galleryGridViewSectionHeader => 'Vista de cuadrícula de galería';

  @override
  String get browserLayoutSectionHeader => 'Diseño del explorador';

  @override
  String get mediaViewerSectionHeader => 'Visor de medios';

  @override
  String get viewModeAction => 'Modo de vista';

  @override
  String get sortAction => 'Ordenar';

  @override
  String get playMediaAction => 'Reproducir medios';

  @override
  String get libraryTabAlbums => 'Álbumes';

  @override
  String get libraryTabArtists => 'Artistas';

  @override
  String get libraryTabGenres => 'Géneros';

  @override
  String get libraryTabTracks => 'Pistas';

  @override
  String get libraryTabFolders => 'Carpetas';

  @override
  String get nowPlayingQueue => 'Cola de reproducción';

  @override
  String get nowPlayingShuffle => 'Aleatorio';

  @override
  String get nowPlayingRepeatOff => 'Repetición desactivada';

  @override
  String get nowPlayingRepeatAll => 'Repetir todo';

  @override
  String get nowPlayingRepeatOne => 'Repetir esta pista';

  @override
  String get nowPlayingOpenViewer => 'Abrir en el reproductor multimedia';

  @override
  String get nowPlayingCollapse => 'Minimizar reproductor';

  @override
  String libraryFolderCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count carpetas',
      one: '1 carpeta',
    );
    return '$_temp0';
  }

  @override
  String get librarySearchHint => 'Buscar música';

  @override
  String libraryScanListing(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivos de audio hasta ahora',
      one: '1 archivo de audio hasta ahora',
    );
    return 'Buscando en las carpetas... $_temp0';
  }

  @override
  String libraryScanReading(int read, int total) {
    return 'Leyendo etiquetas... $read de $total';
  }

  @override
  String get libraryScanStop => 'Detener';

  @override
  String get libraryEmptyTitle => 'No se encontró música';

  @override
  String get libraryEmptyMessage =>
      'No hay archivos de audio en esta bóveda, o no se pudieron leer sus carpetas.';

  @override
  String get libraryNoResults => 'No hay resultados para su búsqueda';

  @override
  String get libraryUnknownArtist => 'Artista desconocido';

  @override
  String get libraryUnknownAlbum => 'Álbum desconocido';

  @override
  String get libraryUnknownGenre => 'Género desconocido';

  @override
  String get libraryVariousArtists => 'Varios artistas';

  @override
  String libraryTrackCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pistas',
      one: '1 pista',
    );
    return '$_temp0';
  }

  @override
  String libraryAlbumCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count álbumes',
      one: '1 álbum',
    );
    return '$_temp0';
  }

  @override
  String get libraryPlayAll => 'Reproducir';

  @override
  String get libraryShuffleAll => 'Aleatorio';

  @override
  String get libraryMenuRescan => 'Buscar cambios';

  @override
  String get libraryMenuRebuild => 'Releer todas las etiquetas';

  @override
  String get libraryMenuDeleteSaved => 'Eliminar índice guardado';

  @override
  String get libraryMenuDeleteSavedDone => 'Índice guardado eliminado';

  @override
  String get libraryIncompleteNote =>
      'No se pudieron leer algunas carpetas, así que puede que aún aparezcan archivos eliminados.';

  @override
  String libraryReadFailuresNote(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'No se pudieron leer $count archivos',
      one: 'No se pudo leer 1 archivo',
    );
    return '$_temp0';
  }

  @override
  String get librarySortTooltip => 'Ordenar';

  @override
  String get librarySortTitle => 'Título';

  @override
  String get librarySortArtist => 'Artista';

  @override
  String get librarySortYear => 'Año';

  @override
  String get librarySortRecentlyAdded => 'Añadidos recientemente';

  @override
  String get librarySortName => 'Nombre';

  @override
  String get librarySortTrackCount => 'Número de pistas';

  @override
  String get librarySortLength => 'Duración';

  @override
  String get librarySortReverse => 'Orden inverso';

  @override
  String get musicModeAction => 'Modo de música';

  @override
  String get musicModeMenuFolders => 'Carpetas de música';

  @override
  String get musicModeMenuTurnOff => 'Desactivar modo de música';

  @override
  String get libraryStorageInVault => 'Índice guardado dentro de esta bóveda';

  @override
  String get libraryStorageThisDevice =>
      'Índice guardado de forma cifrada en este dispositivo';

  @override
  String get musicScopeMessage => 'Elija qué debe incluir el modo de música.';

  @override
  String get musicScopeAll => 'Todo en esta ubicación';

  @override
  String get musicScopeAllHint =>
      'Examina todas las carpetas. Es más lento en ubicaciones grandes.';

  @override
  String get musicScopeChoose => 'Solo algunas carpetas';

  @override
  String get musicScopeAddFolder => 'Añadir una carpeta';

  @override
  String get musicScopeNoFolders => 'Aún no se han elegido carpetas';

  @override
  String get musicScopeStart => 'Iniciar';

  @override
  String get musicScopePickerAdd => 'Añadir esta carpeta';

  @override
  String get musicScopePickerEmpty => 'No hay subcarpetas aquí';

  @override
  String get musicScopePickerRoot => 'Nivel superior';

  @override
  String get musicScopeRemoveFolder => 'Eliminar carpeta';

  @override
  String libraryArtistCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count artistas',
      one: '1 artista',
    );
    return '$_temp0';
  }

  @override
  String libraryGenreCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count géneros',
      one: '1 género',
    );
    return '$_temp0';
  }

  @override
  String musicPlayPartialNote(num count, String source) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pistas',
      one: '1 pista',
    );
    return 'Reproduciendo $_temp0 de $source. El resto está en otras ubicaciones.';
  }

  @override
  String get musicCoverChoose => 'Elegir una imagen de portada';

  @override
  String get musicCoverRemove => 'Eliminar portada personalizada';

  @override
  String get musicCoverFailed => 'No se pudo usar esa imagen como portada';

  @override
  String get musicMiniPrevious => 'Anterior';

  @override
  String get musicMiniNext => 'Siguiente';

  @override
  String get musicMiniPlay => 'Reproducir';

  @override
  String get musicMiniPause => 'Pausar';

  @override
  String get musicMiniStop => 'Detener reproducción';

  @override
  String containerSpaceSummary(String free, String total) {
    return '$free libres / $total';
  }

  @override
  String volMountedSummary(int volId) {
    return 'Vol $volId · Montado';
  }

  @override
  String driveUsableCapacity(int mb) {
    return 'Capacidad útil de la unidad: $mb MB. No debe superarse.';
  }

  @override
  String get unlockMethodManualPassword => 'Contraseña manual';

  @override
  String get unlockMethodRememberPassword => 'Recordar contraseña';

  @override
  String get unlockMethodBiometrics => 'Desbloqueo biométrico';

  @override
  String get unlockMethodPattern => 'Desbloqueo por patrón';

  @override
  String get unlockMethodPin => 'Desbloqueo por PIN';

  @override
  String get unlockMethodSubtitlePassword => 'Escribe la contraseña cada vez';

  @override
  String get unlockMethodSubtitleRememberPassword =>
      'Almacenada de forma segura en Android Keystore';

  @override
  String get unlockMethodSubtitleBiometrics =>
      'Usa la huella o el rostro para desbloquear';

  @override
  String get unlockMethodSubtitlePattern => 'Dibuja un patrón para desbloquear';

  @override
  String get unlockMethodSubtitlePin => 'Introduce un PIN para desbloquear';

  @override
  String get videoDecoderUnavailableError =>
      'Decodificador de vídeo no disponible — conflicto de codec por hardware';

  @override
  String get mediaStreamInitFailedError =>
      'Error al inicializar el flujo multimedia';

  @override
  String get invalidAvifImage => 'Imagen AVIF no válida';

  @override
  String get verbImport => 'Importar';

  @override
  String get verbImported => 'Importado';

  @override
  String get verbExported => 'Exportado';

  @override
  String get verbMoved => 'Movido';

  @override
  String get verbCopied => 'Copiado';

  @override
  String get verbDeleted => 'Eliminado';

  @override
  String get verbImporting => 'Importando';

  @override
  String get verbExporting => 'Exportando';

  @override
  String get verbMoving => 'Moviendo';

  @override
  String get verbCopying => 'Copiando';

  @override
  String get verbDeleting => 'Eliminando';

  @override
  String fileOpItemsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementos',
      one: '1 elemento',
    );
    return '$_temp0';
  }

  @override
  String fileOpSummaryCount(num count, String verb) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementos $verb',
      one: '1 elemento $verb',
    );
    return '$_temp0';
  }

  @override
  String fileOpSummarySkipped(num count) {
    return '$count omitidos';
  }

  @override
  String fileOpSummaryFailed(num count) {
    return '$count fallidos';
  }

  @override
  String get statusCancelled => 'Cancelado';

  @override
  String get statusFailed => 'Fallido';

  @override
  String get statusCompleted => 'Completado';

  @override
  String get fileOpCheckingSpace => 'Comprobando el espacio disponible…';

  @override
  String get fileOpResolvingConflicts => 'Resolviendo conflictos…';

  @override
  String fileOpNotEnoughSpace(String required, String free) {
    return 'No hay espacio suficiente — se necesitan $required, solo hay $free libres';
  }

  @override
  String get fileOpMoveFailed => 'Error al mover';

  @override
  String get fileOpCopyFailed => 'Error al copiar';

  @override
  String get fileOpDeleteFailed => 'Error al eliminar';

  @override
  String get fileOpDiskFull => 'Disco lleno';

  @override
  String get fileOpImporting => 'Importando…';

  @override
  String get fileOpExporting => 'Exportando…';

  @override
  String fileOpImportingName(String name) {
    return 'Importando $name…';
  }

  @override
  String fileOpExportingName(String name) {
    return 'Exportando $name…';
  }

  @override
  String fileOpMovingName(String name) {
    return 'Moviendo $name…';
  }

  @override
  String fileOpCopyingName(String name) {
    return 'Copiando $name…';
  }

  @override
  String get fileOpDeleting => 'Eliminando…';

  @override
  String fileOpDeletingName(String name) {
    return 'Eliminando $name…';
  }

  @override
  String fileOpDeletedSoFar(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementos eliminados',
      one: '1 elemento eliminado',
    );
    return '$_temp0';
  }

  @override
  String get searchInSubfoldersHint => 'Buscar en todas las subcarpetas…';

  @override
  String get deepSearchEnabledTooltip =>
      'Buscando en subcarpetas — toca para buscar solo en la carpeta actual';

  @override
  String get deepSearchDisabledTooltip =>
      'Buscando en la carpeta actual — toca para buscar en subcarpetas';

  @override
  String get filterAction => 'Filtrar';

  @override
  String get bookmarkAction => 'Añadir a marcadores';

  @override
  String get unbookmarkAction => 'Quitar de marcadores';

  @override
  String get bookmarkSelectedAction => 'Añadir seleccionados a marcadores';

  @override
  String get unbookmarkSelectedAction => 'Quitar seleccionados de marcadores';

  @override
  String bookmarkedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se añadieron $count elementos a marcadores',
      one: 'Se añadió 1 elemento a marcadores',
    );
    return '$_temp0';
  }

  @override
  String unbookmarkedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se quitaron $count elementos de marcadores',
      one: 'Se quitó 1 elemento de marcadores',
    );
    return '$_temp0';
  }

  @override
  String get showBookmarkBarLabel => 'Mostrar barra de marcadores';

  @override
  String get showBookmarkBarDesc =>
      'Muestra los elementos marcados en una barra de marcadores o panel lateral';

  @override
  String get bookmarkBarSectionHeader => 'Barra de marcadores';

  @override
  String get noBookmarksYet => 'Aún no hay elementos marcados';

  @override
  String get reorderBookmarksTitle => 'Reordenar marcadores';

  @override
  String get drawerBookmarksSectionTitle => 'Marcadores';

  @override
  String get openAction => 'Abrir';

  @override
  String get bookmarkTargetMissing => 'El elemento marcado ya no existe';

  @override
  String get navBarVaultsLabel => 'Bóvedas';

  @override
  String get navBarToolsLabel => 'Herramientas';

  @override
  String get toolsSearchHint => 'Buscar herramientas…';

  @override
  String get toolsSectionContainerUtilities => 'Utilidades de contenedor';

  @override
  String get toolsSectionFileCryptography => 'Criptografía de archivos';

  @override
  String get toolsSectionStorageDiagnostics => 'Almacenamiento y diagnóstico';

  @override
  String get toolContainerSplitterTitle => 'Dividir y unir';

  @override
  String get toolContainerSplitterSubtitle =>
      'Divide un contenedor en partes, o vuelve a unirlas';

  @override
  String get toolContainerRepairTitle => 'Comprobar y reparar';

  @override
  String get toolContainerRepairSubtitle =>
      'Diagnostica problemas de cabecera o del sistema de archivos';

  @override
  String get toolSingleFileCryptoTitle => 'Cifrar / descifrar archivos';

  @override
  String get toolSingleFileCryptoSubtitle =>
      'Protege uno o varios archivos sin necesidad de un contenedor completo';

  @override
  String get toolStorageAnalyzerTitle => 'Analizador de almacenamiento';

  @override
  String get toolStorageAnalyzerSubtitle =>
      'Consulta qué ocupa espacio en el almacenamiento local o en una bóveda montada.';

  @override
  String get toolDuplicateFinderTitle => 'Buscador de archivos duplicados';

  @override
  String get toolDuplicateFinderSubtitle =>
      'Encuentra y elimina archivos duplicados idénticos byte a byte para liberar espacio';

  @override
  String get toolHashVerifierTitle =>
      'Verificador de suma de comprobación y hash';

  @override
  String get toolHashVerifierSubtitle =>
      'Verifica que los archivos grandes no se hayan dañado usando sumas de comprobación MD5/SHA';

  @override
  String get hashVerifierModeCompute => 'Calcular';

  @override
  String get hashVerifierModeVerify => 'Verificar';

  @override
  String get hashVerifierSelectSourceTitle => 'Seleccionar origen de archivos';

  @override
  String get hashVerifierAlgorithmsLabel => 'Algoritmos';

  @override
  String get hashVerifierNoAlgorithmSelected =>
      'Selecciona al menos un algoritmo';

  @override
  String get hashVerifierFilesLabel => 'Archivos para calcular hash';

  @override
  String hashVerifierComputeButton(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Calcular $count hashes',
      one: 'Calcular hash',
    );
    return '$_temp0';
  }

  @override
  String hashVerifierBatchProgressLabel(Object current, Object total) {
    return 'Archivo $current de $total';
  }

  @override
  String get hashVerifierCancelledMessage => 'Cancelado.';

  @override
  String hashVerifierComputeErrorsMessage(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Error al calcular el hash de $count archivos',
      one: 'Error al calcular el hash de 1 archivo',
    );
    return '$_temp0';
  }

  @override
  String get hashVerifierCopiedMessage => 'Copiado al portapapeles';

  @override
  String get hashVerifierExportManifestButton => 'Exportar como manifiesto';

  @override
  String get hashVerifierExportAlgorithmLabel => 'Algoritmo del manifiesto';

  @override
  String hashVerifierExportSuccessMessage(Object path) {
    return 'Guardado en $path';
  }

  @override
  String hashVerifierExportFailedMessage(Object error) {
    return 'Error al exportar: $error';
  }

  @override
  String get hashVerifierLoadManifestButton => 'Cargar manifiesto';

  @override
  String get hashVerifierChangeManifestButton => 'Cambiar';

  @override
  String get hashVerifierManifestLabel => 'Archivo de manifiesto';

  @override
  String hashVerifierManifestEntryCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entradas',
      one: '1 entrada',
      zero: 'Sin entradas',
    );
    return '$_temp0';
  }

  @override
  String get hashVerifierAutoAddFolderButton =>
      'Añadir todos los archivos de esta carpeta';

  @override
  String get hashVerifierAddFilesToVerifyButton =>
      'Añadir archivos para verificar';

  @override
  String get hashVerifierVerifyAllButton => 'Verificar todo';

  @override
  String hashVerifierVerifyProgressLabel(Object current, Object total) {
    return 'Verificando archivo $current de $total';
  }

  @override
  String hashVerifierSummaryMessage(
    Object ok,
    Object mismatch,
    Object missing,
  ) {
    return '$ok coinciden, $mismatch no coinciden, $missing faltan';
  }

  @override
  String get hashVerifierStatusMatch => 'Coincide';

  @override
  String get hashVerifierStatusMismatch => 'No coincide';

  @override
  String get hashVerifierStatusMissing => 'Archivo no añadido';

  @override
  String get hashVerifierStatusPending => 'Aún no verificado';

  @override
  String get hashVerifierExpectedLabel => 'Esperado';

  @override
  String get hashVerifierActualLabel => 'Obtenido';

  @override
  String hashVerifierExtraFilesLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivos adicionales no incluidos en el manifiesto',
      one: '1 archivo adicional no incluido en el manifiesto',
    );
    return '$_temp0';
  }

  @override
  String get hashVerifierNoManifestLoadedMessage =>
      'Carga un archivo de manifiesto para empezar';

  @override
  String get hashVerifierManifestParseEmptyMessage =>
      'No se encontraron entradas de suma de comprobación en este archivo';

  @override
  String hashVerifierLoadManifestFailedMessage(Object error) {
    return 'No se pudo leer el manifiesto: $error';
  }

  @override
  String hashVerifierAutoAddedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se añadieron $count archivos de la carpeta de la bóveda',
      one: 'Se añadió 1 archivo de la carpeta de la bóveda',
      zero: 'No se encontraron archivos nuevos',
    );
    return '$_temp0';
  }

  @override
  String get hashVerifierModeVault => 'Bóveda';

  @override
  String get hashVerifierVaultPickerLabel => 'Bóveda';

  @override
  String get hashVerifierVaultNoVaultsMessage =>
      'No hay ninguna bóveda montada actualmente';

  @override
  String get hashVerifierCheckEntireVaultButton => 'Comprobar toda la bóveda';

  @override
  String get hashVerifierVaultScanningLabel => 'Analizando bóveda…';

  @override
  String hashVerifierVaultFilesDiscoveredLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivos encontrados',
      one: '1 archivo encontrado',
      zero: 'Aún no se han encontrado archivos',
    );
    return '$_temp0';
  }

  @override
  String get hashVerifierVaultConfirmTitle => '¿Comprobar toda la bóveda?';

  @override
  String hashVerifierVaultConfirmFilesLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivos',
      one: '1 archivo',
    );
    return '$_temp0';
  }

  @override
  String get hashVerifierVaultStartButton => 'Iniciar comprobación';

  @override
  String hashVerifierVaultHashingProgressLabel(Object current, Object total) {
    return 'Comprobando $current / $total';
  }

  @override
  String get hashVerifierVaultCompleteTitle =>
      'Comprobación de la bóveda completada';

  @override
  String hashVerifierVaultCompleteFilesLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivos comprobados',
      one: '1 archivo comprobado',
    );
    return '$_temp0';
  }

  @override
  String hashVerifierVaultCompleteBytesLabel(Object size) {
    return '$size procesados';
  }

  @override
  String hashVerifierVaultCompleteSucceededLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count correctos',
      one: '1 correcto',
    );
    return '$_temp0';
  }

  @override
  String hashVerifierVaultCompleteFailedLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fallidos',
      one: '1 fallido',
      zero: '0 fallidos',
    );
    return '$_temp0';
  }

  @override
  String hashVerifierVaultElapsedLabel(Object time) {
    return 'Tiempo transcurrido: $time';
  }

  @override
  String get hashVerifierVaultCancelledMessage =>
      'Comprobación de la bóveda cancelada.';

  @override
  String hashVerifierVaultFailedMessage(Object error) {
    return 'Error en la comprobación de la bóveda: $error';
  }

  @override
  String get hashVerifierVaultNewCheckButton => 'Nueva comprobación';

  @override
  String get hashVerifierVaultActionComputeTitle => 'Calcular toda la bóveda';

  @override
  String get hashVerifierVaultActionVerifyTitle => 'Verificar toda la bóveda';

  @override
  String get hashVerifierVaultVerifyRequiresVaultManifestMessage =>
      'Verificar una bóveda completa requiere un manifiesto de dentro de una bóveda.';

  @override
  String get duplicateFinderTargetLabel => 'Bóveda de destino';

  @override
  String get duplicateFinderTargetAllVaults => 'Todas las bóvedas abiertas';

  @override
  String get duplicateFinderStartScan => 'Iniciar análisis';

  @override
  String get duplicateFinderCancelScan => 'Cancelar análisis';

  @override
  String get duplicateFinderRescan => 'Volver a analizar';

  @override
  String get duplicateFinderScanningStage1 =>
      'Etapa 1: Indexación y agrupación por tamaño...';

  @override
  String get duplicateFinderScanningStage2 =>
      'Etapa 2: Comprobando cabeceras parciales de archivo...';

  @override
  String get duplicateFinderScanningStage3 =>
      'Etapa 3: Verificando hashes completos por bytes...';

  @override
  String get duplicateFinderNoDuplicatesTitle =>
      'No se encontraron archivos duplicados';

  @override
  String get duplicateFinderNoDuplicatesMessage =>
      'Sin duplicados: todos los archivos analizados son únicos.';

  @override
  String get duplicateFinderSelectRedundant => 'Seleccionar redundantes';

  @override
  String get duplicateFinderSelectAll => 'Seleccionar todo';

  @override
  String get duplicateFinderOriginalLabel => 'Original';

  @override
  String get duplicateFinderDuplicateLabel => 'Duplicado';

  @override
  String get duplicateFinderConfirmDeleteTitle =>
      '¿Eliminar archivos duplicados?';

  @override
  String get duplicateFinderSearchHint =>
      'Buscar duplicados por nombre de archivo o ruta...';

  @override
  String get toolNotImplementedYetMessage =>
      'Aún no disponible: llegará en una próxima actualización.';

  @override
  String get splitJoinModeSplit => 'Dividir';

  @override
  String get splitJoinModeJoin => 'Unir';

  @override
  String get splitSourceFileLabel => 'Archivo de origen';

  @override
  String get splitChunkSizeLabel => 'Tamaño de fragmento';

  @override
  String get splitChunkSizeCustomLabel => 'Tamaño personalizado (MB)';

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
  String get splitChunkSizeCustom => 'Personalizado';

  @override
  String get splitContainerButton => 'Dividir contenedor';

  @override
  String get joinFirstPartLabel => 'Primera parte';

  @override
  String get joinOutputFileNameLabel => 'Nombre del archivo de salida';

  @override
  String get joinContainerButton => 'Unir archivos';

  @override
  String get chooseFileButton => 'Elegir archivo';

  @override
  String get chooseFolderButton => 'Elegir carpeta';

  @override
  String get noFileSelectedLabel => 'Ningún archivo seleccionado';

  @override
  String get noFolderSelectedLabel => 'Ninguna carpeta seleccionada';

  @override
  String splitJoinOperationProgress(String done, String total) {
    return '$done / $total';
  }

  @override
  String get splitContainerSuccessMessage =>
      'Contenedor dividido correctamente';

  @override
  String get joinContainerSuccessMessage => 'Archivos unidos correctamente';

  @override
  String get cryptoDirectionEncrypt => 'Cifrar';

  @override
  String get cryptoDirectionDecrypt => 'Descifrar';

  @override
  String get singleFileCryptoInputFileLabel => 'Archivos de entrada';

  @override
  String get singleFileCryptoCipherLabel => 'Cifrado';

  @override
  String get singleFileCryptoDeleteOriginalLabel =>
      'Eliminar archivos originales tras el cifrado';

  @override
  String get agePassphraseOnly =>
      'Los archivos age solo se protegen con una frase de contraseña. No se pueden usar archivos clave.';

  @override
  String get ageNotPassphraseError =>
      'Este archivo age está cifrado para una clave pública, no con una frase de contraseña, así que no se puede abrir aquí.';

  @override
  String get ageWorkFactorError =>
      'El factor de trabajo de la contraseña de este archivo age supera el que admite esta aplicación.';

  @override
  String get qrBackupButton => 'Copia en papel (QR / PDF)';

  @override
  String get qrBackupTitle => 'Copia en papel';

  @override
  String get qrBackupHint =>
      'Este código contiene el archivo cifrado, no la frase de contraseña. Guárdelo o imprímalo y conserve la frase de contraseña en otro lugar.';

  @override
  String get qrBackupFailedError =>
      'No se pudo crear el código QR. Un código admite como máximo unos 1,9 KiB, así que el archivo puede ser demasiado grande.';

  @override
  String get qrNotAgeError => 'Ese código QR no contiene un archivo age.';

  @override
  String get cryptoAddTextButton => 'Añadir texto';

  @override
  String get cryptoPasteTextButton => 'Pegar texto';

  @override
  String get cryptoTextFieldLabel => 'Texto para cifrar';

  @override
  String get cryptoPasteFieldLabel => 'Texto cifrado';

  @override
  String get cryptoTextNameLabel => 'Nombre';

  @override
  String get cryptoRemoveTextTooltip => 'Quitar texto';

  @override
  String get cryptoTextMemoryNote =>
      'Se mantiene en memoria. Solo se guarda el resultado cifrado.';

  @override
  String cryptoItemsSelectedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementos seleccionados',
      one: '1 elemento seleccionado',
    );
    return '$_temp0';
  }

  @override
  String get cryptoEncryptTextButton => 'Cifrar texto';

  @override
  String get cryptoDecryptTextButton => 'Descifrar texto';

  @override
  String cryptoEncryptItemsButton(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cifrar $count elementos',
      one: 'Cifrar 1 elemento',
    );
    return '$_temp0';
  }

  @override
  String cryptoDecryptItemsButton(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Descifrar $count elementos',
      one: 'Descifrar 1 elemento',
    );
    return '$_temp0';
  }

  @override
  String get cryptoShowOnScreenLabel => 'Mostrar en pantalla sin guardar';

  @override
  String get cryptoDecryptAndShowButton => 'Descifrar y mostrar';

  @override
  String get cryptoEmptyTextError => 'Primero escribe o pega un texto.';

  @override
  String get cryptoNotArmoredError =>
      'No es un bloque de texto age completo. Incluye las líneas BEGIN y END.';

  @override
  String get cryptoViewTooLargeError =>
      'Demasiado grande para mostrarlo. Desactiva «Mostrar en pantalla» para guardarlo como archivo.';

  @override
  String get cryptoCopiedMessage => 'Copiado';

  @override
  String cryptoPaperSizeFits(Object size, Object max) {
    return '$size de $max bytes: cabe en una copia en papel';
  }

  @override
  String cryptoPaperSizeOver(Object size, Object max) {
    return '$size de $max bytes: demasiado largo para una copia en papel';
  }

  @override
  String get cryptoCipherNoteVxenc =>
      'Solo se abre en VaultExplorer. Admite archivos clave.';

  @override
  String get cryptoCipherNoteAesCrypt =>
      'Formato AES Crypt (.aes). Otras apps de AES Crypt pueden abrirlo si no usas archivos clave.';

  @override
  String get cryptoCipherNoteAge =>
      'Formato estándar age: también se abre con age, rage y otras herramientas age. Se puede imprimir como copia en papel.';

  @override
  String get paperBackupTitleLabel => 'Título';

  @override
  String get paperBackupNotesLabel => 'Notas';

  @override
  String get paperBackupClearTextWarning =>
      'El título y las notas se imprimen sin cifrar. No escribas ahí el secreto ni la frase de contraseña.';

  @override
  String get paperBackupDefaultTitle => 'Copia de texto cifrado';

  @override
  String get paperBackupCopyText => 'Copiar texto';

  @override
  String get paperBackupSaveImage => 'Guardar PNG';

  @override
  String get paperBackupSavePdf => 'Guardar PDF';

  @override
  String get paperBackupPdfSaved => 'PDF guardado';

  @override
  String get paperBackupInstructions =>
      'Para recuperarlo: escanea el código con VaultExplorer (Descifrar y luego Escanear código QR) o escribe el bloque de abajo en un archivo de texto exactamente como está impreso. Ábrelo con tu frase de contraseña en VaultExplorer o con la herramienta age: age -d backup.age';

  @override
  String singleFileCryptoEncryptButton(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cifrar $count archivos',
      one: 'Cifrar archivo',
    );
    return '$_temp0';
  }

  @override
  String singleFileCryptoDecryptButton(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Descifrar $count archivos',
      one: 'Descifrar archivo',
    );
    return '$_temp0';
  }

  @override
  String singleFileCryptoSuccessMessage(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Listo — $count archivos procesados',
      one: 'Listo',
    );
    return '$_temp0';
  }

  @override
  String singleFileCryptoPartialFailureMessage(
    Object succeeded,
    Object total,
    Object failed,
  ) {
    return '$succeeded de $total archivos procesados — $failed fallaron';
  }

  @override
  String get singleFileCryptoAddFilesButton => 'Añadir archivos';

  @override
  String get singleFileCryptoClearFilesButton => 'Borrar';

  @override
  String singleFileCryptoFilesQueuedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivos seleccionados',
      one: '1 archivo seleccionado',
      zero: 'Ningún archivo seleccionado',
    );
    return '$_temp0';
  }

  @override
  String singleFileCryptoBatchProgressLabel(Object current, Object total) {
    return 'Archivo $current de $total';
  }

  @override
  String get repairTargetStepTitle => 'Elige un objetivo';

  @override
  String get repairTargetUnmountedFileOption => 'Archivo no montado';

  @override
  String get repairTargetUnmountedFileSubtitle =>
      'Restaura una cabecera de respaldo en un contenedor que no has abierto';

  @override
  String get repairTargetMountedVolumeSubtitle =>
      'Ejecuta una comprobación del sistema de archivos en una bóveda ya abierta';

  @override
  String get repairNoMountedVolumes =>
      'No hay ninguna bóveda montada actualmente';

  @override
  String get repairScanButton => 'Ejecutar análisis de diagnóstico';

  @override
  String get repairDiagnosisHealthy => 'No se encontraron problemas';

  @override
  String get repairDiagnosisHeaderCorrupted => 'Cabecera dañada';

  @override
  String get repairDiagnosisFilesystemDirty =>
      'Sistema de archivos sucio / desmontaje incorrecto';

  @override
  String get repairRestoreBackupHeaderButton =>
      'Restaurar cabecera de respaldo';

  @override
  String get repairRunFilesystemCheckButton =>
      'Ejecutar comprobación y reparación del sistema de archivos';

  @override
  String get repairActionSucceededMessage =>
      'Reparación completada correctamente';

  @override
  String get repairActionFailedMessage =>
      'La acción de reparación no tuvo éxito';

  @override
  String get storageAnalyzerTargetLabel => 'Volumen';

  @override
  String get storageAnalyzerNoTargetsTitle => 'Nada que analizar';

  @override
  String get storageAnalyzerNoTargetsMessage =>
      'Abre Almacenamiento local o monta una bóveda primero.';

  @override
  String storageAnalyzerUsedOfTotal(String used, String total) {
    return '$used de $total usados';
  }

  @override
  String get storageAnalyzerBreakdownHeader => 'Por tipo de archivo';

  @override
  String get storageAnalyzerScanningMessage => 'Analizando volumen…';

  @override
  String storageAnalyzerScanTruncatedNotice(String count) {
    return 'El análisis se detuvo tras $count archivos; los resultados pueden estar incompletos.';
  }

  @override
  String get storageAnalyzerNoFilesFound => 'No se encontraron archivos';

  @override
  String get storageCategoryImages => 'Imágenes';

  @override
  String get storageCategoryVideos => 'Vídeos';

  @override
  String get storageCategoryAudio => 'Audio';

  @override
  String get storageCategoryArchives => 'Archivos comprimidos';

  @override
  String get storageAnalyzerTabMap => 'Mapa';

  @override
  String get storageAnalyzerTabFolders => 'Carpetas';

  @override
  String get storageAnalyzerTabTypes => 'Tipos';

  @override
  String get storageAnalyzerTabCleanup => 'Limpieza';

  @override
  String storageAnalyzerFreeSpace(String free) {
    return '$free libre';
  }

  @override
  String storageAnalyzerFileCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivos',
      one: '1 archivo',
    );
    return '$_temp0';
  }

  @override
  String storageAnalyzerItemCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementos',
      one: '1 elemento',
    );
    return '$_temp0';
  }

  @override
  String storageAnalyzerContentSize(String size) {
    return 'Contenido de la bóveda: $size';
  }

  @override
  String storageAnalyzerScanProgress(String files, String size) {
    return '$files archivos · $size hasta ahora';
  }

  @override
  String get storageAnalyzerPartialNotice =>
      'Algunas carpetas no se pudieron leer por completo, así que los totales pueden ser menores que los reales.';

  @override
  String get storageAnalyzerStaleNotice =>
      'Este volumen ha cambiado desde que se analizó.';

  @override
  String get storageAnalyzerUpOneLevel => 'Subir un nivel';

  @override
  String get storageAnalyzerEmptyFolder => 'Esta carpeta está vacía.';

  @override
  String get storageAnalyzerMapHint =>
      'Toca una carpeta para abrirla. Mantén presionado para seleccionar.';

  @override
  String get storageAnalyzerSortFiles => 'Cantidad de archivos';

  @override
  String get storageAnalyzerAllTypes => 'Todos los tipos';

  @override
  String storageAnalyzerLargestOfType(String type) {
    return 'Archivos más grandes · $type';
  }

  @override
  String get storageAnalyzerCleanupHeader => 'Sugerencias';

  @override
  String get storageAnalyzerCleanupLarge => 'Archivos grandes';

  @override
  String get storageAnalyzerCleanupStale => 'No modificado en más de un año';

  @override
  String get storageAnalyzerCleanupTemp => 'Archivos temporales y basura';

  @override
  String get storageAnalyzerCleanupEmpty => 'Carpetas vacías';

  @override
  String get storageAnalyzerCleanupReview => 'Revisar';

  @override
  String get storageAnalyzerCleanupNothing =>
      'Nada obvio para limpiar. Este volumen se ve ordenado.';

  @override
  String get storageAnalyzerBiggestFiles => 'Archivos más grandes';

  @override
  String get storageAnalyzerBiggestFilesSubtitle =>
      'Explora los archivos más grandes en este volumen';

  @override
  String get storageAnalyzerAllSuggestions => 'Todas las sugerencias';

  @override
  String storageAnalyzerSelectedSummary(int count, String size) {
    return '$count seleccionados · $size';
  }

  @override
  String storageAnalyzerDeleteFilesMessage(String size) {
    return 'Elimina de forma permanente los elementos seleccionados y libera $size. No se puede deshacer.';
  }

  @override
  String storageAnalyzerDeleteFoldersMessage(String files, String size) {
    return 'Elimina de forma permanente los elementos seleccionados ($files archivos, incluido el contenido de las carpetas) y libera $size. No se puede deshacer.';
  }

  @override
  String storageAnalyzerDeleteDone(String size) {
    return '$size liberados';
  }

  @override
  String storageAnalyzerDeletePartial(
    String deleted,
    String failed,
    String size,
  ) {
    return 'Se eliminaron $deleted, pero no se pudieron eliminar $failed. Se liberaron $size.';
  }

  @override
  String get storageAnalyzerDeleteNone => 'No se eliminó nada.';

  @override
  String get storageAnalyzerDeleteError =>
      'No se pudieron eliminar los elementos seleccionados.';

  @override
  String get storageAnalyzerRescanFolder => 'Volver a analizar esta carpeta';

  @override
  String get storageAnalyzerSelectAction => 'Seleccionar';

  @override
  String get storageAnalyzerSelectAllHere => 'Seleccionar todo en esta carpeta';

  @override
  String get storageAnalyzerOpenFolder => 'Abrir carpeta';

  @override
  String get keyfilePassphraseGeneratorTitle =>
      'Generador de archivos clave y frases de contraseña';

  @override
  String get keyfilePassphraseGeneratorSubtitle =>
      'Genera frases de contraseña Diceware, contraseñas personalizadas y archivos clave de alta entropía';

  @override
  String get tabPassphrase => 'Frase de contraseña';

  @override
  String get tabKeyfile => 'Archivo clave';

  @override
  String get modeDiceware => 'Frase de contraseña Diceware';

  @override
  String get modeCustomPassword => 'Contraseña personalizada';

  @override
  String get keyfileTypeBinary => 'Archivo clave binario (.key)';

  @override
  String get keyfileTypeImage => 'Archivo clave de imagen de ruido (.png)';

  @override
  String get copyPassphraseSuccess =>
      'Frase de contraseña copiada al portapapeles seguro';

  @override
  String get copyFingerprintSuccess => 'Huella SHA-256 copiada al portapapeles';

  @override
  String get saveKeyfileToVault => 'Guardar en la bóveda montada';

  @override
  String get exportKeyfileToStorage =>
      'Exportar al almacenamiento del dispositivo';

  @override
  String get keyfileNoOpenVaultsMessage =>
      'No hay ninguna bóveda abierta disponible. Monta primero una bóveda.';

  @override
  String get keyfileSelectDestinationVaultTitle =>
      'Seleccionar bóveda de destino';

  @override
  String keyfileVolumeIdLabel(Object volId) {
    return 'ID de volumen: $volId';
  }

  @override
  String keyfileExportSuccessMessage(Object path) {
    return 'Archivo clave exportado a $path';
  }

  @override
  String keyfileSavedToVaultMessage(Object vaultName, Object path) {
    return 'Archivo clave guardado en $vaultName: $path';
  }

  @override
  String get keyfileWriteFailedMessage =>
      'Error al escribir el archivo clave en la bóveda';

  @override
  String keyfileSaveErrorMessage(Object error) {
    return 'Error al guardar en la bóveda: $error';
  }

  @override
  String get passphraseGeneratedSecretLabel => 'Secreto generado';

  @override
  String get copyToClipboardTooltip => 'Copiar al portapapeles';

  @override
  String get generateNewTooltip => 'Generar nuevo';

  @override
  String get passphraseStrengthWeak => 'Débil';

  @override
  String get passphraseStrengthGood => 'Buena';

  @override
  String get passphraseStrengthStrong => 'Fuerte';

  @override
  String get passphraseStrengthUnbreakable => 'Irrompible';

  @override
  String get passphraseCrackTimeInstant => '< 1 segundo';

  @override
  String get passphraseCrackTimeShort => 'Unos días o meses';

  @override
  String get passphraseCrackTimeCenturies => 'Varios siglos';

  @override
  String get passphraseCrackTimeMillionsOfYears => 'Millones de años';

  @override
  String passphraseStrengthLabel(Object label) {
    return 'Fortaleza: $label';
  }

  @override
  String passphraseEntropyBitsLabel(Object bits) {
    return '$bits bits de entropía';
  }

  @override
  String passphraseCrackTimeLabel(Object crackTime) {
    return 'Tiempo estimado de descifrado: $crackTime';
  }

  @override
  String get dicewareOptionsTitle => 'Opciones de Diceware de la EFF';

  @override
  String dicewareWordCountLabel(Object count) {
    return 'Número de palabras: $count palabras';
  }

  @override
  String dicewareWordCountBitsLabel(Object bits) {
    return '$bits bits';
  }

  @override
  String dicewareWordCountSliderLabel(Object count) {
    return '$count palabras';
  }

  @override
  String get dicewareWordSeparatorLabel => 'Separador de palabras';

  @override
  String get dicewareSeparatorHyphen => 'Guion ( - )';

  @override
  String get dicewareSeparatorSpace => 'Espacio (   )';

  @override
  String get dicewareSeparatorUnderscore => 'Guion bajo ( _ )';

  @override
  String get dicewareSeparatorDot => 'Punto ( . )';

  @override
  String get dicewareSeparatorSlash => 'Barra ( / )';

  @override
  String get dicewareWordCasingLabel => 'Uso de mayúsculas';

  @override
  String get dicewareCasingLowercase => 'minúsculas';

  @override
  String get dicewareCasingTitleCase => 'Tipo Título';

  @override
  String get dicewareCasingUppercase => 'MAYÚSCULAS';

  @override
  String get dicewareAppendDigitLabel => 'Añadir dígito aleatorio (0-9)';

  @override
  String get dicewareAppendSymbolLabel => 'Añadir símbolo aleatorio (!@#\$%)';

  @override
  String get customPasswordOptionsTitle =>
      'Opciones de contraseña personalizada';

  @override
  String customPasswordLengthLabel(Object length) {
    return 'Longitud: $length caracteres';
  }

  @override
  String customPasswordLengthSliderLabel(Object length) {
    return '$length caracteres';
  }

  @override
  String get customPasswordUppercaseLabel => 'Letras mayúsculas (A-Z)';

  @override
  String get customPasswordLowercaseLabel => 'Letras minúsculas (a-z)';

  @override
  String get customPasswordNumbersLabel => 'Números (0-9)';

  @override
  String get customPasswordSymbolsLabel => 'Símbolos (!@#\$%^&*)';

  @override
  String get customPasswordExcludeAmbiguousLabel =>
      'Excluir ambiguos (1, l, I, 0, O)';

  @override
  String get keyfileBinarySizeTitle => 'Tamaño del archivo clave binario';

  @override
  String get keyfileImageResolutionTitle => 'Resolución de la imagen de ruido';

  @override
  String get keyfilePresetBytes64 => '64 bytes (estándar VeraCrypt)';

  @override
  String get keyfilePresetBytes256 => '256 bytes';

  @override
  String get keyfilePresetBytes2048 => '2 KB';

  @override
  String get keyfilePresetBytes64kb => '64 KB';

  @override
  String get keyfilePresetBytes1mb => '1 MB (límite máximo)';

  @override
  String get keyfilePresetRes64 => '64 x 64 píxeles (~16 KB)';

  @override
  String get keyfilePresetRes256 => '256 x 256 píxeles (~256 KB)';

  @override
  String get keyfilePresetRes512 => '512 x 512 píxeles (~1 MB)';

  @override
  String get keyfileGenerateNewTooltip => 'Generar nuevo archivo clave';

  @override
  String keyfileSizeLabel(Object size) {
    return 'Tamaño: $size';
  }

  @override
  String get keyfileFingerprintLabel => 'Huella SHA-256';

  @override
  String get keyfileCopyFingerprintTooltip => 'Copiar huella';

  @override
  String get duplicateFinderNoVaultsTitle => 'No hay bóvedas montadas';

  @override
  String get duplicateFinderNoVaultsMessage =>
      'Monta al menos una bóveda para buscar duplicados.';

  @override
  String duplicateFinderConfirmDeleteMessage(Object count, Object size) {
    return '¿Eliminar de forma permanente $count archivo(s) duplicado(s) ($size) de tus bóvedas? No se puede deshacer.';
  }

  @override
  String get duplicateFinderDeletePermanentlyButton =>
      'Eliminar permanentemente';

  @override
  String duplicateFinderDeleteSuccessMessage(Object count) {
    return 'Se eliminaron correctamente $count archivo(s) duplicado(s).';
  }

  @override
  String get duplicateFinderIntroTitle =>
      'Buscador de duplicados exactos en 3 etapas';

  @override
  String get duplicateFinderStagesDescription =>
      '• Etapa 1: Agrupación por tamaño (recorrido de metadatos instantáneo)\n• Etapa 2: Comprobación de cabecera parcial (cabecera SHA-256 de 16 KB)\n• Etapa 3: Verificación de hash completo (coincidencia exacta de bytes SHA-256)';

  @override
  String get duplicateFinderScanningVaultFallback => 'Analizando bóveda...';

  @override
  String duplicateFinderProcessingFileLabel(Object fileName) {
    return 'Procesando: $fileName';
  }

  @override
  String duplicateFinderScanStatsLabel(
    Object scanned,
    Object groups,
    Object saved,
  ) {
    return 'Archivos analizados: $scanned | Duplicados encontrados: $groups grupos ($saved)';
  }

  @override
  String duplicateFinderGroupsFoundLabel(Object count) {
    return '$count grupos de duplicados encontrados';
  }

  @override
  String duplicateFinderGroupsSummaryLabel(Object copies, Object saved) {
    return '$copies copias encontradas • Ahorra $saved de espacio de almacenamiento';
  }

  @override
  String duplicateFinderVaultsSelectedLabel(Object count) {
    return '$count bóvedas seleccionadas';
  }

  @override
  String duplicateFinderGroupTitleLabel(
    Object groupIndex,
    Object size,
    Object count,
  ) {
    return 'Grupo $groupIndex: $size ($count copias encontradas)';
  }

  @override
  String duplicateFinderRecoverableSpaceLabel(Object size) {
    return 'Espacio recuperable: $size';
  }

  @override
  String get duplicateFinderPreviewFileTooltip => 'Vista previa del archivo';

  @override
  String duplicateFinderPreviewFailedMessage(Object fileName) {
    return 'No se pudo abrir la vista previa del archivo para $fileName';
  }

  @override
  String duplicateFinderPreviewErrorMessage(Object error) {
    return 'Error al previsualizar el archivo: $error';
  }

  @override
  String duplicateFinderFilesSelectedLabel(Object count) {
    return '$count archivos seleccionados';
  }

  @override
  String duplicateFinderBytesToBeFreedLabel(Object size) {
    return '$size que se liberarán';
  }

  @override
  String duplicateFinderDeleteSelectedButton(Object count) {
    return 'Eliminar seleccionados ($count)';
  }

  @override
  String get vaultBrowserRootFolderLabel => 'Carpeta raíz';

  @override
  String vaultFilePickerTitle(Object vaultName) {
    return 'Seleccionar archivos ($vaultName)';
  }

  @override
  String get vaultFilePickerEmptyMessage => 'La carpeta está vacía';

  @override
  String vaultFilePickerConfirmButton(Object count) {
    return 'Seleccionar $count archivo(s)';
  }

  @override
  String vaultFolderPickerTitle(Object vaultName) {
    return 'Seleccionar carpeta ($vaultName)';
  }

  @override
  String get vaultFolderPickerEmptyMessage => 'No hay subcarpetas aquí';

  @override
  String get vaultFolderPickerConfirmRootButton => 'Seleccionar carpeta raíz';

  @override
  String vaultFolderPickerConfirmNamedButton(Object folderName) {
    return 'Seleccionar \"$folderName\"';
  }

  @override
  String get singleFileCryptoSelectInputTitle =>
      'Seleccionar archivos de entrada';

  @override
  String get singleFileCryptoFromDeviceTitle =>
      'Desde el almacenamiento del dispositivo';

  @override
  String get singleFileCryptoFromDeviceSubtitle =>
      'Elige archivos del dispositivo con el selector de archivos del sistema';

  @override
  String get singleFileCryptoFromVaultTitle => 'Desde una bóveda montada';

  @override
  String get singleFileCryptoFromVaultSubtitle =>
      'Elige archivos de un contenedor cifrado abierto';

  @override
  String get singleFileCryptoSelectDestinationTitle =>
      'Seleccionar carpeta de destino';

  @override
  String get singleFileCryptoDeviceFolderTitle =>
      'Carpeta de almacenamiento del dispositivo';

  @override
  String get singleFileCryptoDeviceFolderSubtitle =>
      'Guarda el resultado en una carpeta del almacenamiento del dispositivo';

  @override
  String get singleFileCryptoVaultFolderTitle => 'Carpeta de bóveda montada';

  @override
  String get singleFileCryptoVaultFolderSubtitle =>
      'Guarda el resultado dentro de un contenedor cifrado abierto';

  @override
  String get toolsSectionBackupSync => 'Copia de seguridad y sincronización';

  @override
  String get toolVaultSyncTitle => 'Sincronización de bóvedas';

  @override
  String get toolVaultSyncSubtitle =>
      'Compara dos bóvedas y copia lo que falte o sea más reciente';

  @override
  String get vaultSyncTapToSelect =>
      'Toca para seleccionar una bóveda y carpeta';

  @override
  String get vaultSyncSwapTooltip => 'Intercambiar los dos almacenamientos';

  @override
  String get vaultSyncIntroTitle => 'Comparar dos bóvedas';

  @override
  String get vaultSyncCompareButton => 'Comparar';

  @override
  String get vaultSyncComparingLabel => 'Comparando bóvedas…';

  @override
  String get vaultSyncScanFailedTitle => 'No se pudo leer una carpeta';

  @override
  String get vaultSyncScanFailedMessage =>
      'No se pudo leer una carpeta de la bóveda, así que la comparación se detuvo. No se cambió nada. Bloquea y desbloquea la bóveda y compara de nuevo.';

  @override
  String vaultSyncCompareStatsLabel(Object dirs, Object entries) {
    return 'Carpetas analizadas: $dirs | Diferencias encontradas: $entries';
  }

  @override
  String get vaultSyncInSyncTitle => 'Ya sincronizadas';

  @override
  String vaultSyncInSyncMessage(Object count) {
    return 'Los $count archivos coincidentes son idénticos en ambos lados.';
  }

  @override
  String get vaultSyncRecompareButton => 'Volver a comparar';

  @override
  String vaultSyncDifferencesFoundLabel(Object count) {
    return '$count diferencias encontradas';
  }

  @override
  String vaultSyncInSyncCountLabel(Object count) {
    return '$count archivos ya coinciden en ambos lados';
  }

  @override
  String vaultSyncBadgeConflicts(Object count) {
    return '$count necesitan revisión';
  }

  @override
  String get vaultSyncDirectionLabel => 'Dirección de sincronización';

  @override
  String get vaultSyncDirectionTwoWay => 'Bidireccional';

  @override
  String get vaultSyncDirectionTwoWaySubtitle =>
      'Copia los archivos que faltan y las versiones más recientes al otro lado.';

  @override
  String get vaultSyncStatusConflict => 'Necesita revisión';

  @override
  String get vaultSyncStatusTypeMismatch => 'Tipos no coinciden';

  @override
  String get vaultSyncTypeMismatchTooltip =>
      'Un archivo en un lado y una carpeta en el otro: resuélvelo en el explorador de archivos';

  @override
  String get vaultSyncChangeActionTooltip => 'Cambiar acción de sincronización';

  @override
  String vaultSyncChangesQueuedLabel(Object count) {
    return '$count cambios en cola';
  }

  @override
  String get vaultSyncSyncNowButton => 'Sincronizar ahora';

  @override
  String get vaultSyncConfirmTitle => '¿Iniciar sincronización?';

  @override
  String vaultSyncConfirmMessage(Object count, Object bytes) {
    return 'Copia $count elementos ($bytes) entre ambos lados. Los archivos con el mismo nombre se sobrescriben.';
  }

  @override
  String vaultSyncPickLocationTitle(Object side) {
    return 'Seleccionar bóveda y carpeta de $side';
  }

  @override
  String get vaultSyncOverlapWarning =>
      'Las carpetas no pueden ser la misma ni estar anidadas.';

  @override
  String vaultSyncPlaintextWarning(Object targets) {
    return 'Los archivos copiados de una bóveda a $targets se guardan sin cifrar.';
  }

  @override
  String get vaultSyncTargetKindVault => 'Bóveda cifrada';

  @override
  String get vaultSyncTargetKindDevice =>
      'Almacenamiento del dispositivo · sin cifrar';

  @override
  String get vaultSyncTargetKindProvider =>
      'Proveedor de documentos · sin cifrar';

  @override
  String get vaultSyncEnableLocalStorageTooltip =>
      'Activar el acceso al almacenamiento local';

  @override
  String get vaultSyncNoStoragesTitle =>
      'Aún no hay almacenamiento para sincronizar';

  @override
  String get vaultSyncNoStoragesMessage =>
      'Añade una carpeta o proveedor con +, o monta una bóveda.';

  @override
  String get vaultSyncReadOnlyBadge => 'Solo lectura';

  @override
  String get vaultSyncReadOnlyTooltip =>
      'Bóveda de solo lectura: no se pueden copiar archivos en ella';

  @override
  String get vaultSyncSyncingButton => 'Sincronizando…';

  @override
  String get vaultSyncNotEnoughSpaceTitle => 'Espacio insuficiente';

  @override
  String vaultSyncNotEnoughSpaceMessage(
    Object side,
    Object required,
    Object free,
  ) {
    return 'No hay espacio suficiente en $side: se necesitan $required; libres: $free.';
  }

  @override
  String get removeMasterPasswordTitle => 'Quitar contraseña maestra';

  @override
  String get confirmRemoveMasterPasswordMessage =>
      'Introduce tu contraseña maestra actual para confirmar la eliminación:';

  @override
  String get incorrectPassword => 'Contraseña incorrecta';

  @override
  String get rememberPerFolderLayoutLabel =>
      'Recordar diseño y orden por carpeta';

  @override
  String get rememberPerFolderLayoutDesc =>
      'Guarda el diseño (lista, cuadrícula, mosaico) y el orden por carpeta';

  @override
  String get defaultFolderLayoutLabel => 'Diseño de carpeta predeterminado';

  @override
  String get fileInfoAction => 'Info';

  @override
  String get goToLocationAction => 'Ir a la ubicación';

  @override
  String get copyPathAction => 'Copiar ruta';

  @override
  String get automationTileTitle => 'Automatización';

  @override
  String get automationTileSubtitle =>
      'Permite que la automatización desbloquee, bloquee, importe o exporte archivos de esta bóveda';

  @override
  String get automationScreenTitle => 'Automatización (Tasker / MacroDroid)';

  @override
  String get automationUsbUnsupportedMessage =>
      'La automatización aún no está disponible para bóvedas conectadas por USB.';

  @override
  String get automationThisVaultSectionHeader => 'Esta bóveda';

  @override
  String get automationAccessLabel => 'Acceso de automatización';

  @override
  String get automationPasswordSectionHeader => 'Contraseña de automatización';

  @override
  String get automationPasswordStoredHint =>
      'Hay una contraseña guardada para UNLOCK_VAULT sin supervisión. Guarda una nueva para reemplazarla o déjala vacía para borrarla. La automatización también puede enviar una contraseña en el broadcast.';

  @override
  String get automationPasswordNotStoredHint =>
      'Opcional. Sin ella, la automatización debe enviar una contraseña en cada broadcast UNLOCK_VAULT.';

  @override
  String get automationNewPasswordFieldLabel => 'Nueva contraseña';

  @override
  String get automationPasswordFieldLabel => 'Contraseña';

  @override
  String get automationClearPasswordButton => 'Borrar contraseña almacenada';

  @override
  String get automationSavePasswordButton => 'Guardar contraseña';

  @override
  String get automationTokenSectionHeader => 'Token de API';

  @override
  String get automationTokenDescription =>
      'Compartido por todas las bóvedas con acceso de automatización. Se envía en cada broadcast; un token incorrecto o ausente se ignora sin aviso.';

  @override
  String get automationRegenerateTokenButton => 'Regenerar token';

  @override
  String get automationRegenerateTokenDialogTitle => '¿Regenerar el token?';

  @override
  String get automationRegenerateTokenDialogMessage =>
      'Los perfiles de Tasker y las macros de MacroDroid que usen el token actual dejarán de funcionar sin aviso hasta que los actualices.';

  @override
  String get automationRegenerateConfirmLabel => 'Regenerar';

  @override
  String get automationTokenRegeneratedMessage => 'Token regenerado.';

  @override
  String get automationRegenerateTokenFailedMessage =>
      'No se pudo regenerar el token.';

  @override
  String get automationUpdateSettingsFailedMessage =>
      'No se pudo actualizar la configuración de automatización.';

  @override
  String get automationSavePasswordFailedMessage =>
      'No se pudo guardar la contraseña de automatización.';

  @override
  String get automationPasswordClearedMessage =>
      'Contraseña de automatización borrada.';

  @override
  String get automationPasswordSavedMessage =>
      'Contraseña de automatización guardada.';

  @override
  String get automationConfigSectionHeader => 'Cadenas de configuración';

  @override
  String get automationConfigIntro =>
      'Toca un valor para copiarlo. En Tasker usa \"Send Intent\"; en MacroDroid usa \"Intent\" con Intent Type en Broadcast. Activity o Service fallan con \"unable to find explicit activity class\".';

  @override
  String get automationConfigPackageLabel => 'Nombre del paquete';

  @override
  String get automationConfigClassLabel => 'Clase receptora';

  @override
  String get automationConfigVaultUriLabel => 'URI de esta bóveda';

  @override
  String get automationConfigActionsSectionHeader => 'Acciones de difusión';

  @override
  String get automationActionUnlockLabel => 'Desbloquear bóveda';

  @override
  String get automationActionLockLabel => 'Bloquear bóveda';

  @override
  String get automationActionImportLabel => 'Importar archivo';

  @override
  String get automationActionExportLabel => 'Exportar archivo';

  @override
  String get automationActionWipeLabel => 'Borrar archivo';

  @override
  String get automationActionEmergencyLockLabel =>
      'Bloqueo de emergencia (Nivel 1)';

  @override
  String get automationActionEmergencyPurgeLabel => 'Purga de emergencia';

  @override
  String get automationTierOffLabel => 'Desactivada';

  @override
  String get automationTierOffSubtitle =>
      'La automatización no puede acceder a esta bóveda';

  @override
  String get automationTierLifecycleLabel => 'Solo desbloquear/bloquear';

  @override
  String get automationTierLifecycleSubtitle =>
      'La automatización solo puede desbloquear y bloquear esta bóveda, nada más';

  @override
  String get automationTierFullLabel =>
      'Desbloquear/bloquear + importar-exportar archivos + sincronizar';

  @override
  String get automationTierFullSubtitle =>
      'La automatización también puede sincronizar carpetas e importar o exportar archivos mientras esta bóveda esté desbloqueada';

  @override
  String get automationTutorialLinkLabel =>
      'Leer el tutorial completo paso a paso';

  @override
  String get showHiddenFilesLabel => 'Mostrar archivos ocultos';

  @override
  String get showHiddenFilesDesc =>
      'Mostrar archivos ocultos y carpetas del sistema';

  @override
  String get dontAskAgain => 'No volver a preguntar';

  @override
  String get deleteAfterImportLabel => 'Eliminar archivos después de importar';

  @override
  String get deleteAfterImportModeAsk => 'Preguntar cada vez';

  @override
  String get deleteAfterImportModeAskSubtitle =>
      'Preguntar si se deben eliminar los archivos originales después de importar';

  @override
  String get deleteAfterImportModeKeep => 'Conservar originales (no eliminar)';

  @override
  String get deleteAfterImportModeKeepSubtitle =>
      'Nunca eliminar los archivos originales y no preguntar';

  @override
  String get deleteAfterImportModeDelete =>
      'Eliminar originales automáticamente';

  @override
  String get deleteAfterImportModeDeleteSubtitle =>
      'Eliminar automáticamente los archivos originales del dispositivo después de importar';

  @override
  String get deleteAfterImportVaultSettingLabel =>
      'Eliminar archivos después de importarlos en esta bóveda';

  @override
  String get deleteAfterImportInheritGlobal => 'Heredar el valor global';

  @override
  String deleteAfterImportInheritGlobalSubtitle(String mode) {
    return 'Se usa el valor global: $mode';
  }

  @override
  String get deleteAfterImportVaultAsk => 'Preguntar siempre';

  @override
  String get deleteAfterImportVaultKeep =>
      'Conservar siempre los archivos de origen';

  @override
  String get deleteAfterImportVaultDelete =>
      'Eliminar siempre los archivos de origen';

  @override
  String get wizardBackButton => 'Atrás';

  @override
  String get wizardNextButton => 'Siguiente';

  @override
  String get wizardStepBasicInfoTitle => 'Información básica';

  @override
  String get wizardStepReviewTitle => 'Revisión';

  @override
  String get wizardCreateTypePrompt => '¿Qué te gustaría crear?';

  @override
  String get wizardChooseFormatPrompt => 'Elige un formato de contenedor';

  @override
  String get wizardEncryptionDetailsRowTitle => 'Detalles de cifrado';

  @override
  String get wizardSummaryTitle => 'Resumen';

  @override
  String get wizardSummaryPasswordLabel => 'Contraseña';

  @override
  String get wizardPasswordSetValue => 'Establecida';

  @override
  String get wizardPasswordNotSetValue =>
      'No establecida (se usan archivos clave)';

  @override
  String get wizardSummaryKeyfilesLabel => 'Archivos clave';

  @override
  String get wizardSummaryPimDefaultValue => 'Predeterminado';

  @override
  String get wizardSummaryPimLabel => 'PIM';

  @override
  String get wizardSummaryDriveLabel => 'Unidad USB';

  @override
  String get sectionKeyStorageIntegration =>
      'Almacenamiento de claves y acceso al sistema';

  @override
  String get advancedOptionsTitle => 'Opciones avanzadas';

  @override
  String get audioTrackTitle => 'Pista de audio';

  @override
  String get noAudioTracksAvailable => 'No hay pistas de audio disponibles';

  @override
  String trackNumberLabel(int number) {
    return 'Pista $number';
  }

  @override
  String subtitleTrackNumberLabel(int number) {
    return 'Subtítulo $number';
  }

  @override
  String get offLabel => 'Desactivado';

  @override
  String get externalSubtitlesLabel => 'Subtítulos externos (.srt/.vtt)';

  @override
  String get subtitleSizeSmall => 'P';

  @override
  String get subtitleSizeMedium => 'M';

  @override
  String get subtitleSizeLarge => 'G';

  @override
  String get subtitleSizeExtraLarge => 'XG';

  @override
  String get subtitlePositionLabel => 'Posición';

  @override
  String get subtitlePositionBottom => 'Abajo';

  @override
  String get subtitlePositionLower => 'Tercio inferior';

  @override
  String get subtitlePositionCenter => 'Centro';

  @override
  String get subtitlePositionTop => 'Arriba';

  @override
  String get editImageAction => 'Editar imagen';

  @override
  String get imageEditorUnsupportedFormatMessage =>
      'Este formato de imagen no admite edición.';

  @override
  String get cropToolLabel => 'Recortar';

  @override
  String get drawToolLabel => 'Dibujar';

  @override
  String get textToolLabel => 'Texto';

  @override
  String get redactToolLabel => 'Ocultar';

  @override
  String get rotateRightTooltip => 'Girar a la derecha';

  @override
  String get cropAspectFreeLabel => 'Libre';

  @override
  String get cropAspectSquareLabel => 'Cuadrado';

  @override
  String get cropAspectOriginalLabel => 'Original';

  @override
  String get resetImageTooltip => 'Restablecer al original';

  @override
  String get resetImageConfirmTitle => '¿Restablecer imagen?';

  @override
  String get resetImageConfirmMessage =>
      'Descarta todos los cambios de recorte y dibujo de esta sesión.';

  @override
  String get addTextAnnotationTitle => 'Añadir texto';

  @override
  String get addTextAnnotationHint => 'Escribe algo…';

  @override
  String get saveImageSheetTitle => 'Guardar cambios';

  @override
  String get saveAsNewFileOption => 'Guardar como archivo nuevo';

  @override
  String get overwriteOriginalOption => 'Sobrescribir original';

  @override
  String get newFileNameLabel => 'Nombre del archivo';

  @override
  String get imageEditorPngNoteMessage =>
      'Las imágenes editadas se guardan como PNG.';

  @override
  String get imageSavedMessage => 'Imagen guardada';

  @override
  String imageSaveFailedMessage(String error) {
    return 'No se pudo guardar la imagen: $error';
  }

  @override
  String get advancedRenameButton => 'Avanzado';

  @override
  String get advancedRenameBatchTitle => 'Cambio de nombre por lotes';

  @override
  String get advancedRenameRulesTab => 'Reglas';

  @override
  String advancedRenamePreviewTab(int count) {
    return 'Vista previa ($count)';
  }

  @override
  String get advancedRenameSearchReplaceTitle => 'Buscar y reemplazar';

  @override
  String get advancedRenameFindTextLabel => 'Buscar texto';

  @override
  String get advancedRenameFindTextHint =>
      'Introduce texto o patrón a buscar...';

  @override
  String get advancedRenameReplaceWithLabel => 'Reemplazar con';

  @override
  String get advancedRenameReplaceWithHint => 'Texto nuevo o variables...';

  @override
  String get advancedRenameInsertVariableTooltip =>
      'Insertar token de variable dinámica';

  @override
  String get advancedRenameDateTimeTokens => 'TOKENS DE FECHA Y HORA';

  @override
  String advancedRenameStandardDate(String token) {
    return 'Fecha estándar ($token)';
  }

  @override
  String advancedRenameYearFourDigit(String token) {
    return 'Año de 4 dígitos ($token)';
  }

  @override
  String advancedRenameMonth(String token) {
    return 'Mes ($token)';
  }

  @override
  String advancedRenameDayOfMonth(String token) {
    return 'Día del mes ($token)';
  }

  @override
  String advancedRenameTime(String token) {
    return 'Hora ($token)';
  }

  @override
  String get advancedRenameDynamicIdentifiers => 'IDENTIFICADORES DINÁMICOS';

  @override
  String advancedRenameUniqueUuid(String token) {
    return 'UUID v4 único ($token)';
  }

  @override
  String get advancedRenameRandomAlphanumeric =>
      'Alfanumérico aleatorio (8 caracteres)';

  @override
  String get advancedRenameRandomDigits => 'Dígitos aleatorios (6 dígitos)';

  @override
  String get advancedRenameEmbeddedCounter => 'CONTADOR INTEGRADO';

  @override
  String advancedRenamePaddedCounter(String token) {
    return 'Contador con ceros ($token)';
  }

  @override
  String get advancedRenameRegex => 'Regex';

  @override
  String get advancedRenameMatchCase => 'Distinguir mayúsculas/minúsculas';

  @override
  String get advancedRenameAllOccurrences => 'Todas las coincidencias';

  @override
  String get advancedRenameScopeFormatting => 'Alcance y formato';

  @override
  String get advancedRenameApplyChangesTo => 'Aplicar cambios a';

  @override
  String get advancedRenameFilename => 'Nombre de archivo';

  @override
  String get advancedRenameExtension => 'Extensión';

  @override
  String get advancedRenameBoth => 'Ambos';

  @override
  String get advancedRenameCaseTransformation =>
      'Transformación de mayúsculas/minúsculas';

  @override
  String get advancedRenameNoChange => 'Sin cambios';

  @override
  String get advancedRenameTitleCase => 'Tipo Título';

  @override
  String get advancedRenameCapitalize => 'Capitalizar';

  @override
  String get advancedRenameSequentialCounter => 'Contador secuencial';

  @override
  String get advancedRenameCounterDescription =>
      'Añadir números ordenados al final o al principio';

  @override
  String get advancedRenameSuffix => 'Sufijo (al final)';

  @override
  String get advancedRenamePrefix => 'Prefijo (al principio)';

  @override
  String get advancedRenameStartAt => 'Empezar en';

  @override
  String get advancedRenameDigits => 'Dígitos';

  @override
  String get advancedRenameDigitsHint => 'p. ej. 2 (01)';

  @override
  String get advancedRenameSeparator => 'Separador';

  @override
  String get advancedRenameSeparatorHint => '_ o -';

  @override
  String get advancedRenameLivePreview => 'Vista previa en vivo';

  @override
  String get advancedRenameDeselect => 'Deseleccionar';

  @override
  String get advancedRenameSelectAll => 'Seleccionar todo';

  @override
  String get advancedRenameNoFilesSelected => 'No hay archivos seleccionados';

  @override
  String get advancedRenameNameConflictDetected =>
      'Conflicto de nombre detectado';

  @override
  String get advancedRenameCheckPreviewToFix =>
      'Consulta la pestaña Vista previa para solucionarlo';

  @override
  String get advancedRenameReadyToRename => 'Listo para renombrar';

  @override
  String get advancedRenameErrorsDetected => 'Errores detectados';

  @override
  String advancedRenameApply(int count) {
    return 'Aplicar ($count)';
  }

  @override
  String get advancedRenameNameCollisionWithinBatch =>
      'Conflicto de nombre dentro del lote.';

  @override
  String get advancedRenameCollidesWithUnselectedFile =>
      'Coincide con un archivo no seleccionado.';

  @override
  String advancedRenameReadyCount(int valid, int total) {
    return '$valid listos para renombrar (de $total en total)';
  }

  @override
  String advancedRenameReadyOfTotal(int valid, int total) {
    return '$valid de $total listos';
  }

  @override
  String advancedRenameRenamedItems(int succeeded, int failed) {
    return 'Se renombraron $succeeded elementos ($failed fallaron).';
  }

  @override
  String advancedRenameSuccessfullyRenamed(int count) {
    return 'Se renombraron correctamente $count elementos.';
  }

  @override
  String get advancedRenameMonthsFull =>
      'enero|febrero|marzo|abril|mayo|junio|julio|agosto|septiembre|octubre|noviembre|diciembre';

  @override
  String get advancedRenameMonthsAbbr =>
      'ene|feb|mar|abr|may|jun|jul|ago|sep|oct|nov|dic';

  @override
  String get advancedRenameDaysFull =>
      'lunes|martes|miércoles|jueves|viernes|sábado|domingo';

  @override
  String get advancedRenameDaysAbbr => 'lun|mar|mié|jue|vie|sáb|dom';

  @override
  String get advancedRenameResolveConflicts =>
      'Resuelve los conflictos de nombre antes de aplicar';

  @override
  String advancedRenameChangedCount(int changed, int total) {
    return '$changed de $total';
  }

  @override
  String get automationKeyfilesPimSectionHeader => 'Archivos clave y PIM';

  @override
  String get automationKeyfilesPimDescription =>
      'Se guarda junto con la contraseña de automatización y se usa igual en UNLOCK_VAULT, para bóvedas VeraCrypt/LUKS que requieren un archivo clave o un PIM no predeterminado.';

  @override
  String get automationSavePimButton => 'Guardar PIM';

  @override
  String get automationCameraDescription =>
      'Permite que la automatización active TAKE_PHOTO / START_RECORDING / STOP_RECORDING / START_AUDIO_RECORDING / STOP_AUDIO_RECORDING en esta bóveda. Desactivado por defecto, incluso con acceso completo: una foto no necesita ningún indicador en pantalla, así que es una autorización aparte.';

  @override
  String get automationOverlayPermissionTitle =>
      'Mostrar sobre otras aplicaciones';

  @override
  String get automationPimSavedMessage => 'PIM guardado';

  @override
  String get automationActionImportFolderLabel => 'Importar carpeta';

  @override
  String get automationActionExportFolderLabel => 'Exportar carpeta';

  @override
  String get automationActionTakePhotoLabel => 'Tomar foto';

  @override
  String get automationActionStartAudioRecordingLabel =>
      'Iniciar grabación de audio';

  @override
  String get automationActionStopAudioRecordingLabel =>
      'Detener grabación de audio';

  @override
  String get filePropertiesSectionHeader => 'PROPIEDADES DEL ARCHIVO';

  @override
  String get fullPathLabel => 'Ruta completa';

  @override
  String get modifiedLabel => 'Modificado';

  @override
  String get vaultLabel => 'Bóveda';

  @override
  String get mediaDimensionsSectionHeader => 'MEDIOS Y DIMENSIONES';

  @override
  String get resolutionLabel => 'Resolución';

  @override
  String get aspectRatioLabel => 'Relación de aspecto';

  @override
  String get formatLabel => 'Formato';

  @override
  String get exifCameraDataSectionHeader => 'DATOS EXIF Y DE CÁMARA';

  @override
  String get cameraLabel => 'Cámara';

  @override
  String get lensLabel => 'Objetivo';

  @override
  String get dateTakenLabel => 'Fecha de captura';

  @override
  String get shutterSpeedLabel => 'Velocidad de obturación';

  @override
  String get apertureLabel => 'Apertura';

  @override
  String get isoLabel => 'ISO';

  @override
  String get focalLengthLabel => 'Distancia focal';

  @override
  String get flashLabel => 'Flash';

  @override
  String get softwareLabel => 'Software';

  @override
  String get gpsLocationLabel => 'Ubicación GPS';

  @override
  String get integrityChecksumSectionHeader =>
      'INTEGRIDAD Y SUMA DE COMPROBACIÓN';

  @override
  String get computingHashMessage => 'Calculando hash…';

  @override
  String get copyDiagnosticsButton => 'Copiar diagnóstico';

  @override
  String get hwAcceleratedBadge => 'ACELERADO POR HW';

  @override
  String get swDecoderBadge => 'DECODIFICADOR SW';

  @override
  String get videoDecoderHardwareSection => 'DECODIFICADOR DE VÍDEO Y HARDWARE';

  @override
  String get decoderNameLabel => 'Nombre del decodificador';

  @override
  String get accelerationLabel => 'Aceleración';

  @override
  String get hardwareGpuDirect => 'Hardware (GPU directa)';

  @override
  String get softwareCpuFallback => 'Software (reserva de CPU)';

  @override
  String get unknownValue => 'Desconocido';

  @override
  String get framerateLabel => 'Fotogramas por segundo';

  @override
  String get variableOrUnknown => 'Variable / Desconocido';

  @override
  String get videoCodecLabel => 'Códec de vídeo';

  @override
  String get autoDetected => 'Detectado automáticamente';

  @override
  String get colorFormatLabel => 'Formato de color';

  @override
  String get initLatencyLabel => 'Latencia de inicialización';

  @override
  String get audioEngineSection => 'MOTOR DE AUDIO';

  @override
  String get audioDecoderLabel => 'Decodificador de audio';

  @override
  String get audioCodecLabel => 'Códec de audio';

  @override
  String get pipelineHealthSection => 'CANALIZACIÓN Y ESTADO';

  @override
  String get playbackStateLabel => 'Estado de reproducción';

  @override
  String get decryptedBufferLabel => 'Búfer descifrado';

  @override
  String secondsCached(String seconds) {
    return '$seconds s en búfer';
  }

  @override
  String get droppedFramesLabel => 'Fotogramas descartados';

  @override
  String nFrames(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fotogramas',
      one: '1 fotograma',
    );
    return '$_temp0';
  }

  @override
  String get sourceStorageLabel => 'Almacenamiento de origen';

  @override
  String directJniStreamSource(int volId) {
    return 'Flujo JNI directo en C++ (volId=$volId)';
  }

  @override
  String get filesTabLabel => 'Archivos';

  @override
  String get filesPermissionMessage =>
      'Permite el acceso para explorar archivos en tu dispositivo.';

  @override
  String get filesEmptyMessage => 'Esta carpeta está vacía.';

  @override
  String get filesDeleteFailed => 'No se pudo eliminar';

  @override
  String get toolHeaderBackupTitle => 'Copia de seguridad de cabecera';

  @override
  String get toolHeaderBackupSubtitle =>
      'Copia de seguridad o restauración de cabeceras de contenedores y configuraciones de bóvedas';

  @override
  String get headerBackupModeExport => 'Guardar copia';

  @override
  String get headerBackupModeRestore => 'Restaurar copia';

  @override
  String get headerBackupPickExportTarget =>
      'Elige de qué quieres hacer una copia de seguridad.';

  @override
  String get headerBackupPickRestoreTarget =>
      'Elige en qué deseas restaurar una copia de seguridad.';

  @override
  String get headerBackupTargetContainerSubtitle => 'VeraCrypt, LUKS1 o LUKS2';

  @override
  String get headerBackupTargetFolderSubtitle =>
      'gocryptfs, CryFS o Cryptomator';

  @override
  String get headerBackupExportInfoBanner =>
      'El encabezado de un contenedor guarda su material de claves. Si se pierde (sectores defectuosos, escritura fallida), los datos son irrecuperables aunque estén intactos. Las bóvedas de carpeta lo guardan en un pequeño archivo de configuración en la raíz. Guarda la copia por separado del contenedor.';

  @override
  String get headerBackupRestoreInfoBanner =>
      'Restaurar sobrescribe el encabezado (o archivo de configuración) del destino con la copia. Antes se verifica que la copia sea válida para este formato, pero comprueba que has elegido el destino correcto.';

  @override
  String headerBackupUnhealthyExportWarning(String diagnosis) {
    return 'Este contenedor no está en buen estado ($diagnosis); la copia tendrá el mismo problema. Ejecuta antes «Comprobar y reparar», o haz la copia igualmente si es tu única oportunidad.';
  }

  @override
  String get headerBackupBackUpAnyway => 'Hacer copia de todos modos';

  @override
  String get headerBackupExportHeader => 'Exportar cabecera';

  @override
  String get headerBackupSavedBanner =>
      'Copia guardada. Guárdala por separado del contenedor.';

  @override
  String get headerBackupSaveBackupFile => 'Guardar archivo de copia';

  @override
  String get headerBackupPickBackupFile => 'Elegir archivo de copia';

  @override
  String get headerBackupMismatchFolderVaultError =>
      'Esta copia es de una bóveda de carpeta, pero el destino es un archivo contenedor.';

  @override
  String get headerBackupMismatchContainerFileError =>
      'Esta copia es de un archivo contenedor, pero el destino es una bóveda de carpeta.';

  @override
  String get headerBackupRestoredSuccess => 'Cabecera restaurada.';

  @override
  String get headerBackupRestore => 'Restaurar';

  @override
  String headerBackupBackedUpAt(String date) {
    return 'copia creada el $date';
  }

  @override
  String get headerBackupLogIdle =>
      'La salida de registro de la consola permanece inactiva...';

  @override
  String get compositeCreateScreenTitle => 'Crear contenedor compuesto';

  @override
  String get compositeProcessingStatus => 'Procesando…';

  @override
  String compositeCarrierFilesCountHeader(int count) {
    return 'Archivos portadores ($count)';
  }

  @override
  String get compositeAddCarrierFilesTitle => 'Añadir archivos portadores';

  @override
  String get compositeAddCarrierFilesSubtitle =>
      'Seleccionar imágenes, vídeos, audio o documentos';

  @override
  String get compositeBrowseButtonLabel => 'Examinar';

  @override
  String compositeCarrierAllocatableSubtitle(String format, String size) {
    return '$format • Asignable: $size';
  }

  @override
  String get compositeCarrierAnalyzingStatus => 'Analizando…';

  @override
  String get compositeTotalUsableCapacityHeader => 'Capacidad útil total';

  @override
  String compositeCapacityDistributedSubtitle(int count) {
    return 'Distribuida en $count archivos (alineada a sectores de 512 B)';
  }

  @override
  String get compositePimFieldLabel =>
      'PIM (Multiplicador de iteración personal)';

  @override
  String get compositeRememberContainerTitle => 'Recordar este contenedor';

  @override
  String get compositeRememberContainerSubtitle =>
      'Fíjala en el panel para no volver a elegir estos archivos. Qué archivos están vinculados se guarda cifrado en este dispositivo.';

  @override
  String get compositeEncryptionAndFilesystemHeader =>
      'Cifrado y sistema de archivos';

  @override
  String get compositeEncryptionAlgorithmLabel => 'Algoritmo de cifrado';

  @override
  String get compositeHashAlgorithmLabel => 'Algoritmo hash (KDF)';

  @override
  String get compositeFilesystemTypeLabel => 'Tipo de sistema de archivos';

  @override
  String get compositeQuickFormatTitle => 'Formato rápido';

  @override
  String get compositeQuickFormatSubtitle =>
      'Omite el llenado con ceros del espacio asignado en los portadores';

  @override
  String get compositeCreateContainerButton => 'Crear contenedor';

  @override
  String get compositeCreateSuccessMessage =>
      '¡Contenedor compuesto creado con éxito!';

  @override
  String compositeDefaultContainerName(int count) {
    return 'Contenedor compuesto ($count archivos)';
  }

  @override
  String get compositeAlreadyHaveUnlockPrompt =>
      '¿Ya tienes un contenedor compuesto? Desbloquear y montar';

  @override
  String compositeBadgeMultipleCarriers(int count) {
    return 'Compuesto ($count portadores)';
  }

  @override
  String get compositeBadgeSingleCarrier =>
      'Portador compuesto (1 seleccionado)';

  @override
  String get compositeBadgeDefault => 'Contenedor compuesto';

  @override
  String get compositeSingleCarrierWarningBanner =>
      'Portador compuesto detectado. Se necesitan todos los archivos portadores para desbloquear.';

  @override
  String get compositeCarriersMissingTitle => 'Faltan portadores compuestos';

  @override
  String get compositeCarriersMissingExplanation =>
      'Uno o más archivos portadores se movieron o no son accesibles.';

  @override
  String get compositeRelocateCarriersButton => 'Reubicar archivos portadores';

  @override
  String get generateStrongPasswordTooltip => 'Generar contraseña segura';

  @override
  String get cryfsBlockSizeDefaultLabel => '32 KiB (predeterminado)';

  @override
  String get hiddenVolumeConfiguredInNextStepNotice =>
      'Los parámetros del volumen oculto se configuran en el siguiente paso.';

  @override
  String get hiddenVolumeExplanationBanner =>
      'Un volumen oculto reside en el espacio libre del volumen exterior. Su contraseña y archivos clave DEBEN ser distintos de los del volumen exterior.';

  @override
  String get hiddenVolumeCredentialsSectionHeader =>
      'Credenciales del volumen oculto';

  @override
  String get hiddenVolumeSizeAndFormatSectionHeader =>
      'Tamaño y formato del volumen oculto';

  @override
  String get shareSheetIntegrationTitle => 'Integración con el menú Compartir';

  @override
  String get shareSheetIntegrationSubtitle =>
      'Permite que otras apps compartan archivos a una bóveda desde el menú Compartir de Android.';

  @override
  String get shareSheetIntegrationUpdateErrorMessage =>
      'No se pudo actualizar la integración con el menú Compartir.';

  @override
  String get autoLockOnShareImportTitle => 'Bloqueo automático tras importar';

  @override
  String get autoLockOnShareImportSubtitle =>
      'Vuelve a bloquear una bóveda que se desbloqueó solo para importar un archivo compartido';

  @override
  String get shareImportExpiredMessage =>
      'Nada que importar: la solicitud para compartir ha caducado.';

  @override
  String get sharedFileDefaultDisplayName => 'Archivo compartido';

  @override
  String importingSharedFilesMessage(int count, String destination) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importando $count archivos en $destination',
      one: 'Importando 1 archivo en $destination',
    );
    return '$_temp0';
  }

  @override
  String sharedFileSavedMessage(int count, String destination) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivos guardados en $destination',
      one: '1 archivo guardado en $destination',
    );
    return '$_temp0';
  }

  @override
  String get sharedFileSaveFailedMessage =>
      'No se pudo guardar el archivo compartido.';

  @override
  String get saveToVaultTitle => 'Guardar en la bóveda';

  @override
  String get noVaultsAvailableAddFromDashboardPrompt =>
      'Aún no hay bóvedas. Agrega una desde el panel primero.';

  @override
  String get vaultStatusUnlocked => 'Desbloqueada';

  @override
  String get vaultStatusLocked => 'Bloqueada';

  @override
  String get compositeCarrierGrowthSectionHeader => 'Sigilo y capacidad';

  @override
  String get compositeCarrierGrowthSliderTitle =>
      'Crecimiento del archivo portador';

  @override
  String compositeCarrierGrowthPercentLabel(int percent) {
    return '+$percent% por archivo';
  }

  @override
  String get compositeCarrierGrowthUltraStealthDesc =>
      'Ultra sigilo (~5%): Los archivos apenas aumentan. Totalmente indistinguible de la variación natural del sensor de la cámara.';

  @override
  String get compositeCarrierGrowthRecommendedDesc =>
      'Recomendado (~10%): Equilibra el sigilo con una buena capacidad de bóveda utilizable.';

  @override
  String get compositeCarrierGrowthHighCapacityDesc =>
      'Alta capacidad (~20%+): Maximiza el espacio de la bóveda, pero los archivos portadores crecen de forma notable.';

  @override
  String get emergencyPanicTitle => 'Pánico de emergencia y coacción';

  @override
  String get emergencyPanicSubtitle =>
      'Disparadores de pánico, mosaico de Ajustes rápidos, PanicKit y desbloqueo bajo coacción';

  @override
  String get sectionPanicTiers => 'Nivel de purga de pánico';

  @override
  String get panicTierSessionLabel => 'Nivel 1: Purga de sesión';

  @override
  String get panicTierSessionSubtitle =>
      'Desmonta las bóvedas, pon la memoria a cero y borra las contraseñas guardadas';

  @override
  String get panicTierCredentialLabel => 'Nivel 2: Purga de credenciales';

  @override
  String get panicTierCredentialSubtitle =>
      'Borra la lista de bóvedas, restablece el bloqueo maestro y los ajustes, y purga el Keystore';

  @override
  String get panicTierNuclearLabel => 'Nivel 3: Borrado total (nuclear)';

  @override
  String get panicTierNuclearSubtitle =>
      'Rellena con ceros y destruye todo el almacenamiento de la app y solicita la desinstalación';

  @override
  String get panicQuickTileTitle => 'Mosaico de Ajustes rápidos';

  @override
  String get panicQuickTileSubtitle =>
      'Habilita el mosaico de Ajustes rápidos para activar de inmediato el nivel de pánico configurado';

  @override
  String get triggerPanicNowTitle => 'Activar pánico ahora';

  @override
  String get triggerPanicNowSubtitle =>
      'Ejecuta de inmediato el nivel de purga de pánico configurado';

  @override
  String get triggerPanicConfirmTitle => '¿Activar pánico de emergencia?';

  @override
  String triggerPanicConfirmMessage(String tier) {
    return 'Ejecuta $tier de inmediato. Los contenedores abiertos y las credenciales se purgan según este nivel.';
  }

  @override
  String get triggerPanicButton => 'Activar pánico';

  @override
  String get sectionPanicBootTrigger => 'Borrado al reiniciar';

  @override
  String get panicBootTriggerLevelLabel => 'Nivel a ejecutar al reiniciar';

  @override
  String get panicBootTriggerArmTitle => 'Armar para el próximo reinicio';

  @override
  String panicBootTriggerArmedSubtitle(Object tier) {
    return 'Armado: $tier se ejecuta en el próximo arranque y luego se desarma';
  }

  @override
  String get panicBootTriggerDisarmedSubtitle =>
      'Desactivado — el reinicio del dispositivo se comportará con normalidad';

  @override
  String get panicBootTriggerConfirmTitle => '¿Armar borrado al reiniciar?';

  @override
  String panicBootTriggerConfirmMessage(Object tier) {
    return 'En el próximo arranque —incluido un reinicio normal o una actualización automática— se ejecuta $tier automáticamente antes de que abras la app. Se activa una vez y luego se desarma.';
  }

  @override
  String get panicBootTriggerArmButton => 'Armar';

  @override
  String get panicBootTriggerArmedSuccessMessage =>
      'Disparador de inicio armado';

  @override
  String get panicBootTriggerDisarmedSuccessMessage =>
      'Disparador de inicio desarmado';

  @override
  String get sectionPanicKit => 'Respondedor PanicKit';

  @override
  String get panicKitEnableSubtitle =>
      'Permite que las apps de pánico vinculadas (p. ej., Ripple, Wasted) activen el pánico';

  @override
  String get panicKitEnforcePairingTitle => 'Exigir vinculación de apps';

  @override
  String get panicKitEnforcePairingSubtitle =>
      'Verifica la identidad del paquete y el resumen SHA-256 del certificado en cada activación';

  @override
  String get panicKitPairedAppLabel => 'App activadora vinculada';

  @override
  String get panicKitNoAppPaired => 'Ninguna app vinculada';

  @override
  String get panicKitUnpairButton => 'Desvincular';

  @override
  String get panicKitUnpairSuccess => 'Activador PanicKit desvinculado';

  @override
  String get sectionDuressUnlock => 'Coacción en bloqueo maestro';

  @override
  String get duressPasswordTitle => 'Contraseña de coacción';

  @override
  String get duressPasswordConfiguredSubtitle =>
      'Activa: introducir esta contraseña en la pantalla de bloqueo activa la acción de coacción';

  @override
  String get duressPasswordNotConfiguredSubtitle =>
      'Introduce una contraseña distinta en la pantalla de bloqueo para activar acciones de emergencia';

  @override
  String get removeDuressPasswordButton => 'Eliminar contraseña de coacción';

  @override
  String get duressPasswordSetSuccess => 'Contraseña de coacción configurada';

  @override
  String get duressPasswordRemovedSuccess => 'Contraseña de coacción eliminada';

  @override
  String get duressPinConfiguredTitle => 'PIN de coacción';

  @override
  String get duressPinConfiguredSubtitle =>
      'Activo: introducir este PIN en el teclado numérico activa la acción de coacción';

  @override
  String get duressPinNotConfiguredSubtitle =>
      'Introduce un PIN distinto en el teclado para activar acciones de emergencia';

  @override
  String get removeDuressPinButton => 'Eliminar PIN de coacción';

  @override
  String get duressPinSetSuccess => 'PIN de coacción configurado';

  @override
  String get duressPinRemovedSuccess => 'PIN de coacción eliminado';

  @override
  String get duressPatternTitle => 'Patrón de coacción';

  @override
  String get duressPatternConfiguredSubtitle =>
      'Activo: trazar este patrón activa la acción de coacción';

  @override
  String get duressPatternNotConfiguredSubtitle =>
      'Traza un patrón distinto en la pantalla de bloqueo para activar acciones de emergencia';

  @override
  String get removeDuressPatternButton => 'Eliminar patrón de coacción';

  @override
  String get duressPatternSetSuccess => 'Patrón de coacción configurado';

  @override
  String get duressPatternRemovedSuccess => 'Patrón de coacción eliminado';

  @override
  String get duressMatchesMasterPasswordError =>
      'La contraseña de coacción no puede coincidir con la contraseña maestra';

  @override
  String get duressMatchesMasterPinError =>
      'No puede coincidir con el PIN maestro';

  @override
  String get duressMatchesMasterPatternError =>
      'No puede coincidir con el patrón maestro';

  @override
  String get masterMatchesDuressPasswordError =>
      'La contraseña maestra no puede coincidir con la contraseña de coacción';

  @override
  String get masterMatchesDuressPinError =>
      'No puede coincidir con el PIN de coacción';

  @override
  String get masterMatchesDuressPatternError =>
      'No puede coincidir con el patrón de coacción';

  @override
  String get toolCompositeContainerTitle => 'Contenedor compuesto';

  @override
  String get toolCompositeContainerSubtitle =>
      'Incrustar y montar una bóveda cifrada en múltiples archivos multimedia';

  @override
  String get compositePasswordChangeNotSupportedMessage =>
      'El cambio de contraseña no es compatible con contenedores compuestos';

  @override
  String get compositeNoCarrierFilesFoundError =>
      'No se encontraron archivos portadores para el contenedor compuesto';

  @override
  String get compositeIncorrectCredentialsOrCarrierMismatchError =>
      'Credenciales incorrectas o discrepancia en el conjunto de portadores';

  @override
  String get incorrectCredentialsOrInvalidContainer =>
      'Credenciales incorrectas o contenedor no válido';

  @override
  String get repairTargetFolderVaultOption => 'Bóveda de carpetas';

  @override
  String get repairTargetFolderVaultSubtitle =>
      'gocryptfs, CryFS o Cryptomator';

  @override
  String get repairFolderVaultHealthyDeepScan =>
      'No se encontraron problemas: contenidos de todos los archivos verificados.';

  @override
  String get repairFolderVaultHealthyStructureOnly =>
      'Sin problemas estructurales. Ejecuta un análisis profundo con la contraseña para verificar también el contenido de los archivos.';

  @override
  String repairFolderVaultIssuesCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count problemas encontrados',
      one: '1 problema encontrado',
    );
    return '$_temp0';
  }

  @override
  String get repairFolderVaultStructureOnlySuffix =>
      ' (solo estructura: ejecute análisis profundo para verificar contenido)';

  @override
  String get repairDeepScanWithPasswordButton =>
      'Análisis profundo con contraseña';

  @override
  String repairFolderVaultSummary(
    Object fixed,
    Object recovered,
    Object removed,
  ) {
    return 'Resumen de reparación: $fixed corregidos, $recovered recuperados en /LOST+FOUND, $removed eliminados.';
  }

  @override
  String get repairAndRecoverVaultButton => 'Reparar y recuperar bóveda';

  @override
  String get repairScanAgainButton => 'Volver a analizar';

  @override
  String panicPurgeCompletedMessage(Object count) {
    return 'Purga de pánico completada ($count bloqueados).';
  }

  @override
  String get usbPermissionRequiredError => 'Permiso USB requerido';

  @override
  String get logcatScrollToBottomTooltip => 'Desplazarse al final';

  @override
  String logcatLinesCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count líneas',
      one: '1 línea',
    );
    return '$_temp0';
  }

  @override
  String get compositeSpaceTooSmallError =>
      'El espacio asignable es demasiado pequeño (mínimo 300 KB requerido)';

  @override
  String get compositeInitializingStatusMessage =>
      'Inicializando volumen compuesto VeraCrypt…';

  @override
  String get compositeCreationFailedError =>
      'Error al crear el contenedor compuesto';

  @override
  String get compositeSelectCarriersFirstError =>
      'Seleccione los archivos portadores primero';

  @override
  String get compositePasswordOrKeyfileRequiredError =>
      'Se requiere contraseña o archivo clave';

  @override
  String get compositeMountingStatusMessage => 'Montando volumen compuesto…';

  @override
  String get compositeAuthFailedOrCarrierMismatchError =>
      'Fallo de autenticación o discrepancia en el conjunto de portadores';

  @override
  String get layoutModeColumnedList => 'Lista en columnas';

  @override
  String get longFileNameDisplayLabel => 'Nombres de archivo largos';

  @override
  String get longFileNameEllipsizeStartLabel => 'Puntos suspensivos al inicio';

  @override
  String get longFileNameEllipsizeStartDesc =>
      'Recorta el inicio de los nombres largos; el final y la extensión siguen visibles.';

  @override
  String get longFileNameEllipsizeMiddleLabel => 'Puntos suspensivos al medio';

  @override
  String get longFileNameEllipsizeMiddleDesc =>
      'Recorta el centro de los nombres largos; el inicio y la extensión siguen visibles.';

  @override
  String get longFileNameEllipsizeEndLabel => 'Puntos suspensivos al final';

  @override
  String get longFileNameEllipsizeEndDesc =>
      'Recorta el final de los nombres largos; el inicio sigue visible.';

  @override
  String get longFileNameMarqueeLabel => 'Desplazamiento (Marquee)';

  @override
  String get longFileNameMarqueeDesc =>
      'Desplaza el nombre completo de un lado a otro.';

  @override
  String get showItemActionsMenuLabel =>
      'Mostrar menú de 3 puntos en elementos';

  @override
  String get showItemActionsMenuDesc =>
      'Muestra un menú de 3 puntos en archivos y carpetas en las vistas de lista, cuadrícula y mosaico';

  @override
  String get gridAspectRatioLabel => 'Relación de aspecto de cuadrícula';

  @override
  String get gridAspectSquareLabel => '1:1 (Cuadrado)';

  @override
  String get gridAspectLandscapeLabel => '16:9 (Horizontal)';

  @override
  String get gridAspectPortraitLabel => '9:16 (Vertical)';

  @override
  String get autoHideAppBarLabel => 'Ocultar barra superior al desplazarse';

  @override
  String get autoHideAppBarDesc =>
      'Oculta la barra superior al desplazarte hacia abajo';

  @override
  String get autoHideToolbarLabel =>
      'Ocultar automáticamente la barra de herramientas al desplazarse';

  @override
  String get autoHideToolbarDesc =>
      'Oculta la barra de herramientas inferior al desplazarte hacia abajo';

  @override
  String get autoHideBreadcrumbBarLabel =>
      'Ocultar automáticamente la barra de ruta al desplazarse';

  @override
  String get autoHideBreadcrumbBarDesc =>
      'Oculta la barra de ruta al desplazarte hacia abajo';

  @override
  String get useFabForToolbarLabel => 'Usar botón flotante para la barra';

  @override
  String get useFabForToolbarDesc =>
      'Sustituye la barra inferior por un botón flotante';

  @override
  String get bottomSelectionBarLabel => 'Mostrar barra de selección abajo';

  @override
  String get bottomSelectionBarDesc =>
      'Mostrar la barra de selección en la parte inferior en lugar de la superior';

  @override
  String get clipboardFabTapToPaste =>
      'Toca para pegar, mantén presionado para detalles';

  @override
  String get storageLocationsTitle => 'Ubicaciones de almacenamiento';

  @override
  String get addStorageLocationTitle => 'Añadir ubicación de almacenamiento';

  @override
  String get renameStorageLocationTitle => 'Renombrar ubicación';

  @override
  String get removeStorageLocationTitle => 'Eliminar ubicación';

  @override
  String removeStorageLocationConfirm(String name) {
    return '¿Quitar \"$name\" de las ubicaciones de almacenamiento? Sus archivos no se eliminan.';
  }

  @override
  String get storageLocationSelfReferenceError =>
      'Este es el almacenamiento de bóvedas de la propia app y no puede añadirse como ubicación externa. Ábrelo desde tu lista de bóvedas.';

  @override
  String get internalStorageSubtitle => 'Almacenamiento interno';

  @override
  String get mediaViewerActionPlayPause => 'Reproducir / Pausa';

  @override
  String get mediaViewerActionPlaybackMode => 'Modo de reproducción';

  @override
  String get mediaViewerActionBookmark => 'Marcador';

  @override
  String get mediaViewerActionDiagnostics => 'Diagnóstico';

  @override
  String get mediaViewerCustomizeControls => 'Personalizar controles...';

  @override
  String get mediaPlayerControlsTitle => 'Controles del reproductor multimedia';

  @override
  String get resumePlaybackTitle => 'Reanudar reproducción';

  @override
  String get resumePlaybackAskEveryTime => 'Preguntar siempre';

  @override
  String get resumePlaybackNever => 'Nunca';

  @override
  String get resumePlaybackAlways => 'Siempre';

  @override
  String get resumePlaybackPromptTitle => '¿Reanudar reproducción?';

  @override
  String resumePlaybackPromptMessage(String position) {
    return '¿Continuar desde $position?';
  }

  @override
  String get resumePlaybackStartOver => 'Empezar de nuevo';

  @override
  String get resumePlaybackResume => 'Reanudar';

  @override
  String get pictureInPictureTitle => 'Imagen en imagen automática';

  @override
  String get pictureInPictureAction => 'Imagen en imagen';

  @override
  String get mediaViewerActionLockControls => 'Bloquear controles';

  @override
  String get mediaViewerHoldToUnlock => 'Mantén pulsado para desbloquear';

  @override
  String get keepAudioPlayingTitle => 'Seguir reproduciendo audio al cerrar';

  @override
  String get mediaControlsResetSuccess =>
      'Controles multimedia restablecidos a los valores predeterminados';

  @override
  String get playbackAndDisplayHeader => 'Reproducción y visualización';

  @override
  String get showProgressBarTitle => 'Mostrar barra de progreso (scrubber)';

  @override
  String get scrubPreviewStyleTitle => 'Estilo de vista previa al arrastrar';

  @override
  String get scrubPreviewMiniBoxLabel => 'Cuadro pequeño';

  @override
  String get scrubPreviewMiniBoxDesc =>
      'Miniatura pequeña sobre la barra de progreso';

  @override
  String get scrubPreviewFullscreenLabel => 'Pantalla completa';

  @override
  String get scrubPreviewFullscreenDesc =>
      'Un fotograma grande ocupa toda la pantalla al arrastrar la barra de progreso';

  @override
  String get showTransportControlsOnPhotosTitle =>
      'Mostrar controles de transporte en fotos';

  @override
  String get statusBadgeTitle => 'Insignia de estado';

  @override
  String get statusBadgeSubtitle =>
      'Muestra la cuenta atrás de la presentación mientras se reproduce';

  @override
  String get topBarActionsHeader => 'Acciones de la barra superior';

  @override
  String get topBarActionsEmptyHint =>
      'Arrastra acciones aquí para fijarlas en la barra superior';

  @override
  String get bottomDockActionsHeader => 'Acciones del dock inferior';

  @override
  String get bottomDockActionsEmptyHint =>
      'Arrastra acciones aquí para fijarlas en el dock inferior';

  @override
  String get moreMenuActionsHeader => 'Acciones del menú Más (•••)';

  @override
  String get moreMenuActionsEmptyHint =>
      'Arrastra acciones aquí para el menú desplegable de la barra superior';

  @override
  String get advancedSettingsActionsHeader =>
      'Acciones de ajustes avanzados (Desbordamiento)';

  @override
  String get advancedSettingsActionsEmptyHint =>
      'Arrastra acciones aquí para el panel de ajustes avanzados';

  @override
  String get moveToAdvancedSettingsTooltip => 'Mover a ajustes avanzados';

  @override
  String get vaultsSectionTitle => 'Bóvedas';

  @override
  String get lockVaultTooltip => 'Bloquear bóveda';

  @override
  String get lockAllVaultsTitle => 'Bloquear todo';

  @override
  String get contentsLabel => 'Contenido';

  @override
  String get totalSizeLabel => 'Tamaño total';

  @override
  String folderItemCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementos',
      one: '1 elemento',
      zero: 'Vacía',
    );
    return '$_temp0';
  }

  @override
  String get calculatingFolderStats => 'Calculando…';

  @override
  String get videoGesturesHeader => 'Gestos de vídeo y zoom';

  @override
  String get swipeToSeekTitle => 'Deslizar para buscar';

  @override
  String get swipeToDismissTitle => 'Deslizar para cerrar';

  @override
  String get edgeSwipeBrightnessTitle => 'Gesto de deslizamiento de brillo';

  @override
  String get edgeSwipeBrightnessSubtitle =>
      'Desliza cerca del borde izquierdo para ajustar el brillo de la pantalla';

  @override
  String get edgeSwipeVolumeTitle => 'Gesto de deslizamiento de volumen';

  @override
  String get edgeSwipeVolumeSubtitle =>
      'Desliza cerca del borde derecho para ajustar el volumen';

  @override
  String get edgeSwipeHudTitle => 'Mostrar indicador de gestos';

  @override
  String get edgeSwipeWidthTitle => 'Ancho de la zona del borde';

  @override
  String get pinchZoomOutTitle => 'Permitir alejar zoom';

  @override
  String get minZoomTitle => 'Nivel mínimo de zoom';

  @override
  String get holdSpeedMultiplierTitle => 'Velocidad al mantener presionado';

  @override
  String get defaultAspectRatioTitle => 'Relación de aspecto predeterminada';

  @override
  String get aspectRatioModeLabel => 'Relación de aspecto';

  @override
  String get aspectRatioBestFit => 'Mejor ajuste';

  @override
  String get aspectRatioFill => 'Rellenar';

  @override
  String get aspectRatio16x9 => '16:9';

  @override
  String get aspectRatio4x3 => '4:3';

  @override
  String get aspectRatioCentre => 'Centrado';

  @override
  String get autoSyncMenuAction => 'Sincronización automática…';

  @override
  String get autoSyncSheetTitle => 'Sincronización automática';

  @override
  String get autoSyncSheetIntro =>
      'Mantiene esta carpeta y otra sincronizadas. Si un archivo cambió en ambos lados, se conservan ambas versiones salvo que elijas otra cosa.';

  @override
  String get autoSyncTargetSection => 'Sincronizar con';

  @override
  String get autoSyncChooseFolder => 'Elegir una carpeta';

  @override
  String get autoSyncTargetNotSetHere =>
      'Esta regla se configuró en otro dispositivo. Elige la carpeta que usarás aquí.';

  @override
  String get autoSyncPickerSideLabel => 'Destino de sincronización';

  @override
  String get autoSyncDirectionSection => 'Dirección';

  @override
  String get autoSyncDirectionTwoWay => 'En ambos sentidos';

  @override
  String get autoSyncDirectionTwoWayHint =>
      'Los cambios de cualquiera de los lados se copian al otro.';

  @override
  String get autoSyncDirectionVaultToTarget => 'Bóveda a carpeta';

  @override
  String get autoSyncDirectionVaultToTargetHint =>
      'Copia de seguridad: la carpeta sigue a la bóveda. Los cambios en la carpeta no se copian de vuelta.';

  @override
  String get autoSyncDirectionTargetToVault => 'Carpeta a bóveda';

  @override
  String get autoSyncDirectionTargetToVaultHint =>
      'Importación: la bóveda sigue a la carpeta. Los cambios en la bóveda no se copian de vuelta.';

  @override
  String get autoSyncConflictSection => 'Si ambos lados cambiaron un archivo';

  @override
  String get autoSyncConflictKeepBoth => 'Conservar ambas versiones';

  @override
  String get autoSyncConflictKeepBothHint =>
      'La otra versión se conserva como copia renombrada en ambos lados.';

  @override
  String get autoSyncConflictKeepNewer => 'Conservar la más reciente';

  @override
  String get autoSyncConflictKeepNewerHint =>
      'Conserva ambas si no puede saber cuál es más reciente.';

  @override
  String get autoSyncConflictVaultWins => 'Gana la versión de la bóveda';

  @override
  String get autoSyncConflictVaultWinsHint =>
      'Se reemplaza la versión de la carpeta.';

  @override
  String get autoSyncConflictTargetWins => 'Gana la versión de la carpeta';

  @override
  String get autoSyncConflictTargetWinsHint =>
      'Se reemplaza la versión de la bóveda.';

  @override
  String get autoSyncOptionsSection => 'Opciones';

  @override
  String get autoSyncOnUnlockTitle => 'Sincronizar al desbloquear la bóveda';

  @override
  String get autoSyncLiveTitle =>
      'Mantener sincronizado mientras está desbloqueada';

  @override
  String get autoSyncLiveSubtitle =>
      'Busca cambios periódicamente mientras la bóveda está abierta. No todos los cambios se detectan al instante.';

  @override
  String get autoSyncDeleteTitle => 'Copiar también las eliminaciones';

  @override
  String get autoSyncDeleteSubtitle =>
      'Eliminar un archivo en un lado lo elimina en el otro. Las eliminaciones se pausan si una carpeta parece vacía de forma inesperada.';

  @override
  String get autoSyncDeleteSourceAfterImportTitle =>
      'Eliminar archivos de origen después de importar';

  @override
  String get autoSyncDeleteSourceAfterImportSubtitle =>
      'Solo de carpeta a bóveda. Un archivo de origen se elimina cuando la copia en la bóveda está confirmada y su SHA-256 coincide.';

  @override
  String get autoSyncIgnoreLabel =>
      'Omitir archivos y carpetas que coincidan con';

  @override
  String get autoSyncIgnoreHelper =>
      'Un patrón por línea: *.tmp coincide con nombres en cualquier lugar; node_modules omite esa carpeta en cualquier lugar; Projects/old omite esa ruta desde la raíz de sincronización.';

  @override
  String get autoSyncNeverSynced => 'Aún no sincronizado';

  @override
  String autoSyncLastSynced(String time) {
    return 'Última sincronización: $time';
  }

  @override
  String autoSyncReportSummary(int copied, int deleted, int kept) {
    return '$copied copiados · $deleted eliminados · $kept conflictos conservados';
  }

  @override
  String autoSyncReportFailed(int count) {
    return 'Archivos que no se pudieron sincronizar: $count';
  }

  @override
  String get autoSyncReportDeletionsPaused =>
      'Eliminaciones en pausa: una carpeta parecía vacía de forma inesperada o se habrían eliminado demasiados archivos.';

  @override
  String get autoSyncReportIncomplete =>
      'No se pudo leer una parte de una carpeta, así que esos archivos se dejaron como estaban.';

  @override
  String get autoSyncSyncNow => 'Sincronizar ahora';

  @override
  String get autoSyncRemove => 'Quitar la sincronización automática';

  @override
  String get autoSyncRemoveTitle => '¿Quitar la sincronización automática?';

  @override
  String get autoSyncRemoveMessage =>
      'La sincronización de esta carpeta se detiene. Los archivos de ambas carpetas se quedan como están.';

  @override
  String get autoSyncSaved => 'Sincronización automática guardada';

  @override
  String get autoSyncStarted => 'Sincronización iniciada';

  @override
  String get autoSyncRemoved => 'Sincronización automática quitada';

  @override
  String get autoSyncSaveFailed =>
      'No se pudieron guardar los ajustes de sincronización automática';

  @override
  String get autoSyncUnavailable =>
      'La sincronización no está disponible para esta bóveda en este momento.';

  @override
  String get autoSyncProblemNoTarget =>
      'Elige una carpeta con la que sincronizar.';

  @override
  String get autoSyncProblemOverlapsTarget =>
      'La carpeta de sincronización no puede estar dentro de esta carpeta ni contenerla.';

  @override
  String get autoSyncProblemOverlapsOtherRule =>
      'Esta carpeta, o una que la contiene o está dentro de ella, ya tiene sincronización automática.';

  @override
  String get autoSyncProblemTargetIsVault =>
      'Esta carpeta contiene los datos cifrados de una bóveda. Desbloquea esa bóveda y elígela en la lista de bóvedas.';

  @override
  String get autoSyncReadOnlyNotice =>
      'Esta bóveda es de solo lectura, así que no se puede guardar la sincronización automática.';

  @override
  String get autoSyncConfigUnreadable =>
      'No se pudieron leer los ajustes de sincronización automática de esta bóveda.';

  @override
  String autoSyncBannerRunning(String target, int done, int total) {
    return 'Sincronizando con $target · $done de $total';
  }

  @override
  String get autoSyncBannerAttention =>
      'Algunas carpetas no se sincronizaron por completo. Consulta los ajustes de sincronización automática de la carpeta para ver los detalles.';

  @override
  String autoSyncAttentionOne(String folder) {
    return '$folder no se sincronizó por completo';
  }

  @override
  String autoSyncAttentionMany(int count) {
    return 'Carpetas no sincronizadas por completo: $count';
  }

  @override
  String get autoSyncReviewAction => 'Revisar';

  @override
  String get autoSyncNotificationTitle => 'Sincronizando carpetas';

  @override
  String autoSyncNotificationProgress(int done, int total) {
    return '$done de $total archivos';
  }

  @override
  String get quickCaptureSettingsTitle => 'Captura rápida';

  @override
  String get quickCaptureSettingsSubtitle =>
      'Mosaico de Ajustes rápidos y acceso directo en la pantalla de inicio para capturar directamente en una bóveda';

  @override
  String get quickCaptureTileToggleSubtitle =>
      'Abre la cámara directamente desde Ajustes rápidos, sin pedir PIN ni patrón. Aun así debes elegir y desbloquear una bóveda antes de guardar.';

  @override
  String get quickCaptureAddShortcutTitle => 'Añadir a la pantalla de inicio';

  @override
  String get quickCaptureAddShortcutSubtitle =>
      'Fija un icono de Captura rápida en tu pantalla de inicio, si tu launcher lo permite';

  @override
  String get quickCaptureShortcutRequestedMessage =>
      'Solicitado: revisa tu pantalla de inicio';

  @override
  String get quickCaptureShortcutUnsupportedMessage =>
      'Tu launcher no permite fijar accesos directos';

  @override
  String quickCaptureSavedToast(String name, String destination) {
    return '$name guardado en $destination';
  }

  @override
  String get appLockBehaviorTitle => 'Comportamiento del bloqueo de la app';

  @override
  String get lockAppOnScreenOffTitle => 'Bloquear la app al apagar la pantalla';

  @override
  String get lockAppOnScreenOffSubtitle =>
      'Muestra la pantalla de bloqueo en cuanto se apaga la pantalla';

  @override
  String get settingsHubStorageSubtitle =>
      'Acceso a almacenamiento, servicio en segundo plano y menú compartir';

  @override
  String get settingsHubFileHandlingSubtitle =>
      'Apertura automática, miniaturas y asociaciones de archivos';

  @override
  String get settingsHubAdvancedSubtitle =>
      'Copia de ajustes, registros de depuración y logcat';

  @override
  String get toolPasswordInterchangeTitle => 'Importar / exportar contraseñas';

  @override
  String get toolPasswordInterchangeSubtitle =>
      'Mueve inicios de sesión, tarjetas y notas hacia o desde KeePass, Bitwarden y otros gestores de contraseñas';

  @override
  String get toolsSectionPasswordManager => 'Gestor de contraseñas';

  @override
  String get passwordInterchangeExportTab => 'Exportar';

  @override
  String get passwordInterchangeImportTab => 'Importar';

  @override
  String get passwordInterchangeSourceHeader => 'Desde';

  @override
  String get passwordInterchangeChooseFolder =>
      'Elige una carpeta de la bóveda';

  @override
  String get passwordInterchangeIncludeSubfolders => 'Incluir subcarpetas';

  @override
  String get passwordInterchangeFormatLabel => 'Formato de archivo';

  @override
  String get passwordInterchangeConfirmPassword => 'Confirmar contraseña';

  @override
  String get passwordInterchangePasswordsDontMatch =>
      'Las contraseñas no coinciden';

  @override
  String get passwordInterchangeRunExport => 'Exportar';

  @override
  String passwordInterchangeExportReady(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementos listos para exportar',
      one: '1 elemento listo para exportar',
    );
    return '$_temp0';
  }

  @override
  String get passwordInterchangeSaveToDevice => 'Guardar en el dispositivo…';

  @override
  String get passwordInterchangeSaved => 'Guardado.';

  @override
  String get passwordInterchangeFileHeader => 'Archivo';

  @override
  String get passwordInterchangeChooseFile => 'Elegir un archivo…';

  @override
  String get passwordInterchangeReadFile => 'Leer archivo';

  @override
  String passwordInterchangeFoundItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se encontraron $count elementos',
      one: 'Se encontró 1 elemento',
    );
    return '$_temp0';
  }

  @override
  String get passwordInterchangeSelectAll => 'Seleccionar todo';

  @override
  String get passwordInterchangeSelectNone => 'Deseleccionar todo';

  @override
  String passwordInterchangeWarningsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'No se pudieron leer $count filas',
      one: 'No se pudo leer 1 fila',
    );
    return '$_temp0';
  }

  @override
  String get passwordInterchangeDestinationHeader => 'Guardar en';

  @override
  String get passwordInterchangeMirrorFolders => 'Recrear carpetas';

  @override
  String passwordInterchangeRunImport(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importar $count elementos',
      one: 'Importar 1 elemento',
    );
    return '$_temp0';
  }

  @override
  String passwordInterchangeImportedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se importaron $count elementos',
      one: 'Se importó 1 elemento',
    );
    return '$_temp0';
  }

  @override
  String passwordInterchangeSkippedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se omitieron $count elementos',
      one: 'Se omitió 1 elemento',
    );
    return '$_temp0';
  }

  @override
  String autoLockIndicatorLocksAfter(String duration) {
    return 'Bloqueo por inactividad: $duration';
  }

  @override
  String autoLockIndicatorLocksAfterTooltip(String duration) {
    return 'Se bloquea tras $duration de inactividad (se reinicia al usar la app)';
  }

  @override
  String get badgeExperimental => 'Experimental';

  @override
  String get createCompositeHintPrompt =>
      '¿Ocultar una bóveda adjuntando sus fragmentos a otros archivos?';

  @override
  String get createCompositeHintAction =>
      'Abrir asistente de volumen compuesto';

  @override
  String get plainDiskImageNotice =>
      'Imagen de disco sin cifrar: no se necesita contraseña para montarla.';

  @override
  String storageLocationUnavailable(String name) {
    return 'La ubicación de almacenamiento \"$name\" no está disponible o está desconectada.';
  }

  @override
  String get fieldIssuer => 'Emisor';

  @override
  String get fieldAuthenticatorAccount => 'Cuenta';

  @override
  String get fieldSecretKey => 'Clave secreta';

  @override
  String get fieldTotpAlgorithm => 'Algoritmo (predeterminado: SHA1)';

  @override
  String get fieldTotpDigits => 'Dígitos (predeterminado: 6)';

  @override
  String get fieldTotpPeriod =>
      'Intervalo de actualización en segundos (predeterminado: 30)';

  @override
  String get authenticatorScreenTitle => 'Autenticador';

  @override
  String get authenticatorEmptyStateTitle =>
      'Aún no hay códigos de autenticación';

  @override
  String get authenticatorEmptyStateMessage =>
      'Añade un secreto TOTP a un elemento de contraseña, o crea un elemento Autenticador, en cualquier bóveda desbloqueada para ver aquí los códigos en vivo.';

  @override
  String get authenticatorNoVaultsUnlockedMessage =>
      'Desbloquea una bóveda para ver aquí sus elementos y códigos.';

  @override
  String get authenticatorCodeLabel => 'Código';

  @override
  String get authenticatorInvalidSecretError => 'Secreto no válido';

  @override
  String get authenticatorAddButtonTooltip => 'Añadir autenticador';

  @override
  String get authenticatorChooseVaultTitle => 'Elige una bóveda';

  @override
  String get authenticatorOpenItemTooltip => 'Abrir elemento';

  @override
  String get authenticatorNextCodeLabel => 'Siguiente código';

  @override
  String get authenticatorNextCodePrefix => 'Siguiente';

  @override
  String get authenticatorCopyNextCodeTooltip => 'Copiar siguiente código';

  @override
  String get authenticatorSettingsTitle => 'Ajustes de elementos seguros';

  @override
  String get authenticatorEnableTitle => 'Activar elementos seguros';

  @override
  String get authenticatorEnableSubtitle =>
      'Buscar elementos seguros y códigos 2FA en las bóvedas abiertas';

  @override
  String get authenticatorShowCodesTitle => 'Mostrar códigos de verificación';

  @override
  String get authenticatorShowCodesSubtitle =>
      'Mostrar los dígitos abiertamente en lugar de ocultarlos por privacidad';

  @override
  String get authenticatorSearchPlacementLabel =>
      'Ubicación de la barra de búsqueda';

  @override
  String get authenticatorPlacementBottom => 'Abajo';

  @override
  String get authenticatorPlacementTop => 'Arriba';

  @override
  String get authenticatorInterchangeSection => 'Importar y exportar';

  @override
  String get scanQrCodeTooltip => 'Escanear código QR';

  @override
  String get qrScannerTitle => 'Escanear código QR';

  @override
  String get qrScannerHint => 'Alinea el código QR dentro del marco';

  @override
  String get qrCodeScannedSuccess => 'Código QR escaneado con éxito';

  @override
  String get invalidQrCodeError => 'Código QR 2FA no válido';

  @override
  String get immediateAutoLockOptionSubtitle =>
      'Se bloquea tan pronto como se apaga la pantalla o la app pasa a segundo plano';

  @override
  String get autoLockIndicatorLocksImmediately => 'Bloqueo inmediato';

  @override
  String get quickActionLockModeLeaveAsFoundLabel => 'Dejar como estaba';

  @override
  String get quickActionLockModeLeaveAsFoundSubtitle =>
      'Bloquear solo si la bóveda estaba bloqueada antes de guardar';

  @override
  String get quickActionLockModeAlwaysLockLabel => 'Bloquear siempre';

  @override
  String get quickActionLockModeAlwaysLockSubtitle =>
      'Bloquear la bóveda inmediatamente después de guardar';

  @override
  String get quickActionLockModeLeaveOpenLabel => 'Mantener desbloqueada';

  @override
  String get quickActionLockModeLeaveOpenSubtitle =>
      'Dejar la bóveda abierta y seguir los temporizadores de autobloqueo';

  @override
  String get textEditorThemeMenuItem => 'Apariencia del editor…';

  @override
  String get textEditorThemeSheetTitle => 'Apariencia del editor';

  @override
  String get textEditorBackgroundSectionTitle => 'Fondo';

  @override
  String get textEditorSyntaxThemeSectionTitle => 'Tema de sintaxis';

  @override
  String get textEditorBackgroundMatchTheme => 'Coincidir con el tema';

  @override
  String get textEditorBackgroundAmoledBlack => 'Negro AMOLED';

  @override
  String get textEditorBackgroundDarkSlate => 'Pizarra oscura';

  @override
  String get textEditorBackgroundClassicLight => 'Claro clásico';

  @override
  String get textEditorBackgroundSepia => 'Sepia';

  @override
  String get textEditorSyntaxThemeAuto => 'Automático';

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
  String get textEditorRelativeLineNumbersLabel => 'Números de línea relativos';

  @override
  String get textEditorRelativeLineNumbersDescription =>
      'Mostrar la distancia de cada línea respecto al cursor en vez de su número absoluto';

  @override
  String get textEditorAutoSaveLabel => 'Guardado automático';

  @override
  String get textEditorShowLineNumbersLabel => 'Mostrar números de línea';

  @override
  String get textEditorShowAccessoryBarLabel =>
      'Mostrar barra de atajos del teclado';

  @override
  String textEditorFontSizeLabel(int size) {
    return 'Tamaño de fuente: $size pt';
  }

  @override
  String get textEditorCustomizeKeyBarLabel => 'Personalizar símbolos de atajo';

  @override
  String get textEditorCustomizeKeyBarDescription =>
      'Editar y reordenar los símbolos mostrados';

  @override
  String get textEditorCustomizeKeyBarTitle => 'Personalizar símbolos';

  @override
  String get textEditorCustomizeKeyBarHint => 'Símbolos separados por espacios';

  @override
  String get textEditorSaveAsMenuItem => 'Guardar como…';

  @override
  String get textEditorSaveAsDialogTitle => 'Guardar como';

  @override
  String get textEditorSaveAsButton => 'Guardar como';

  @override
  String get textEditorFileAlreadyExistsError =>
      'Ya existe un archivo con este nombre aquí';

  @override
  String get textEditorProjectFilesTitle => 'Archivos del proyecto';

  @override
  String get textEditorResetToDefault => 'Restablecer valores predeterminados';

  @override
  String get textEditorLivePreviewTitle => 'Vista previa en vivo';

  @override
  String get textEditorReadOnly => 'Solo lectura';

  @override
  String get selectImageTitle => 'Seleccionar imagen';

  @override
  String get noImagesFoundMessage =>
      'No se encontraron imágenes en esta carpeta.';

  @override
  String get textEditorShowSymbolsBarLabel => 'Mostrar barra de símbolos';

  @override
  String get textEditorShowSymbolsBarDescription =>
      'Mostrar barra rápida de caracteres y puntuación';

  @override
  String get textEditorShowActionsBarLabel => 'Mostrar barra de acciones';

  @override
  String get textEditorCustomizeActionsLabel =>
      'Personalizar botones de acción';

  @override
  String get textEditorCustomizeActionsTitle => 'Personalizar acciones';

  @override
  String get actionRedo => 'Rehacer';

  @override
  String get actionCursorLeft => 'Mover cursor a la izquierda';

  @override
  String get actionCursorRight => 'Mover cursor a la derecha';

  @override
  String get actionSelectWord => 'Seleccionar palabra';

  @override
  String get actionCut => 'Cortar';

  @override
  String get actionFind => 'Buscar y reemplazar';

  @override
  String get actionWordWrap => 'Ajuste de línea';

  @override
  String get actionGoToLine => 'Ir a la línea';

  @override
  String get actionGoToStart => 'Ir al inicio';

  @override
  String get actionGoToEnd => 'Ir al final';

  @override
  String get actionIndent => 'Aumentar sangría';

  @override
  String get actionOutdent => 'Reducir sangría';

  @override
  String get actionFormat => 'Formatear código';

  @override
  String get actionReadOnly => 'Solo lectura';

  @override
  String get screenLockOnlyAutoLockOption => 'Solo bloqueo de pantalla';

  @override
  String get screenLockOnlyAutoLockOptionSubtitle =>
      'Se bloquea solo cuando la pantalla se apaga — no cuando la app pasa a segundo plano';

  @override
  String get authenticatorScanQrSubtitle =>
      'Escanear un código individual o un código QR de transferencia de Google Authenticator';

  @override
  String get authenticatorImportBackupsSubtitle =>
      'Importar desde copias de seguridad de Aegis, 2FAS, Bitwarden, Ente, Proton o andOTP';

  @override
  String authenticatorGoogleAuthImportSuccess(int count) {
    return 'Se importaron $count cuenta(s) de Google Authenticator';
  }

  @override
  String get authenticatorMultiQrTitle => 'Códigos QR adicionales detectados';

  @override
  String get authenticatorMultiQrMessage =>
      'Google Authenticator dividió esta exportación en varios códigos QR. ¿Escanear el siguiente?';

  @override
  String get authenticatorScanNextQr => 'Escanear siguiente';

  @override
  String authenticatorGoogleAuthImportError(String error) {
    return 'Error al importar el QR de Google Authenticator: $error';
  }

  @override
  String get passwordInterchangeOptionalPasswordHelper =>
      'Solo necesario si esta copia de seguridad está protegida con contraseña';

  @override
  String authenticatorSingleAccountImportedHint(String title) {
    return 'Se rellenó con la primera cuenta ($title). Para importarlas todas, escanea desde la pantalla Elementos seguros.';
  }

  @override
  String get authenticatorHotpReadOnlyError =>
      'Bóveda de solo lectura: el contador HOTP no puede avanzar.';

  @override
  String get authenticatorHotpSaveError =>
      'No se pudo guardar el nuevo contador HOTP.';

  @override
  String get authenticatorGenerateNextCode => 'Generar siguiente código';

  @override
  String get actionSelectAll => 'Seleccionar todo';

  @override
  String get textEditorSelectAllMenuItem => 'Seleccionar todo';

  @override
  String get textEditorShowCaretScrubberLabel =>
      'Mostrar barra de desplazamiento del cursor';

  @override
  String get textEditorShowCaretScrubberDescription =>
      'Franja de arrastre para mover el cursor con precisión';

  @override
  String get textEditorShowStatusBarLabel => 'Mostrar barra de estado';

  @override
  String textEditorCursorPosition(int line, int column) {
    return 'Lín $line, Col $column';
  }

  @override
  String get textEditorNewFileTooltip => 'Nuevo archivo';

  @override
  String get textEditorCloseOtherTabs => 'Cerrar otros';

  @override
  String get textEditorCloseAllTabs => 'Cerrar todo';

  @override
  String get textEditorRevertToSaved => 'Revertir a lo guardado';

  @override
  String get textEditorRevertDialogTitle => '¿Descartar cambios?';

  @override
  String get textEditorRevertDialogMessage =>
      '¿Descartar los cambios sin guardar y recargar el archivo desde la bóveda?';

  @override
  String get revertButton => 'Revertir';

  @override
  String get textEditorNewFolderTooltip => 'Nueva carpeta';

  @override
  String get textEditorNewFolderFieldLabel => 'Nombre de la carpeta';

  @override
  String get textEditorRenameMenuItem => 'Renombrar';

  @override
  String get textEditorRenameDialogTitle => 'Renombrar';

  @override
  String get textEditorMoveToMenuItem => 'Mover a...';

  @override
  String get textEditorMoveToDialogTitle => 'Mover a carpeta';

  @override
  String get textEditorMoveHereButton => 'Mover aquí';

  @override
  String textEditorDeleteConfirmTitle(String name) {
    return '¿Eliminar $name?';
  }

  @override
  String textEditorDeleteConfirmMessage(String name) {
    return '¿Eliminar \"$name\"? No se puede deshacer.';
  }

  @override
  String get videoEditorEditAction => 'Editar vídeo';

  @override
  String get videoEditorExportAction => 'Exportar';

  @override
  String get videoEditorTimelineLabel => 'Línea de tiempo del vídeo';

  @override
  String get videoEditorSetStart => 'Marcar inicio';

  @override
  String get videoEditorSetEnd => 'Marcar fin';

  @override
  String get videoEditorAddSegment => 'Añadir';

  @override
  String get videoEditorSplit => 'Dividir';

  @override
  String get videoEditorModeKeep => 'Conservar';

  @override
  String get videoEditorModeCutOut => 'Quitar';

  @override
  String get videoEditorNoSegments =>
      'Aún no hay segmentos. Mueve el cursor de reproducción y toca Añadir.';

  @override
  String videoEditorOutputSummary(int count, String duration) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Resultado: $count clips · $duration',
      one: 'Resultado: 1 clip · $duration',
    );
    return '$_temp0';
  }

  @override
  String get videoEditorBoundaryInvalid =>
      'El segmento quedaría demasiado corto.';

  @override
  String get videoEditorNoRoom => 'Aquí no hay espacio para un segmento.';

  @override
  String get videoEditorNothingToExport => 'No hay nada que exportar.';

  @override
  String get videoEditorReadOnly =>
      'Esta bóveda es de solo lectura, así que no se puede guardar el vídeo editado.';

  @override
  String videoEditorLoadFailed(String message) {
    return 'No se pudo abrir este vídeo: $message';
  }

  @override
  String get videoEditorZoomIn => 'Acercar';

  @override
  String get videoEditorZoomOut => 'Alejar';

  @override
  String get videoEditorZoomFit => 'Ajustar a la pantalla';

  @override
  String get videoEditorPrevFrame => 'Fotograma anterior';

  @override
  String get videoEditorNextFrame => 'Fotograma siguiente';

  @override
  String get videoEditorPrevKeyframe => 'Fotograma clave anterior';

  @override
  String get videoEditorNextKeyframe => 'Fotograma clave siguiente';

  @override
  String get videoEditorExporting => 'Exportando vídeo';

  @override
  String videoEditorCutting(int current, int total) {
    return 'Cortando clip $current de $total';
  }

  @override
  String get videoEditorCuttingOne => 'Cortando…';

  @override
  String get videoEditorSaving => 'Guardando…';

  @override
  String videoEditorSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vídeos guardados',
      one: '1 vídeo guardado',
    );
    return '$_temp0';
  }

  @override
  String get videoEditorAudioDropped =>
      'No se pudieron copiar algunas pistas de audio.';

  @override
  String videoEditorExportFailed(String message) {
    return 'Error al exportar: $message';
  }

  @override
  String get videoEditorExportCancelled => 'Exportación cancelada';

  @override
  String get videoEditorExportTitle => 'Exportar';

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
  String get videoEditorExportMerge => 'Combinar en un solo vídeo';

  @override
  String get videoEditorExportSeparate => 'Guardar como vídeos separados';

  @override
  String get videoEditorLosslessNote =>
      'Los cortes no tienen pérdida: no se recodifica nada. Cada clip empieza en el fotograma clave anterior a tu punto de inicio y termina en el siguiente a tu punto final. Las barras bajo la línea de tiempo muestran lo que se guardará.';

  @override
  String get videoEditorAnalyzing => 'Analizando video…';

  @override
  String get videoEditorDiscardTitle => '¿Descartar cambios?';

  @override
  String get videoEditorDiscardMessage =>
      'Hay cambios sin guardar. ¿Descartarlos?';

  @override
  String get videoEditorDiscardAction => 'Descartar';

  @override
  String get videoEditorPreviewCut => 'Vista previa del corte';

  @override
  String get videoEditorSegments => 'Segmentos';

  @override
  String get videoEditorReplaceOriginal => 'Reemplazar video original';

  @override
  String get videoEditorCustomFileName => 'Nombre del archivo de salida';

  @override
  String get videoEditorSubtitlesWarning =>
      'Las pistas de subtítulos incrustadas no se pueden conservar en una exportación sin pérdida.';

  @override
  String get videoEditorRemoveSection => 'Eliminar sección';

  @override
  String get fileSkinScreenTitle => 'Aspecto del gestor de archivos';

  @override
  String get fileSkinSectionHeader => 'Apariencia';

  @override
  String get fileSkinEntryTitle => 'Aspecto';

  @override
  String get fileSkinPreviewHeader => 'Vista previa';

  @override
  String get fileSkinPresetsHeader => 'Aspectos';

  @override
  String get fileSkinFoldersHeader => 'Carpetas';

  @override
  String get fileSkinTextHeader => 'Texto';

  @override
  String get fileSkinIconStyleLabel => 'Estilo de icono';

  @override
  String get fileSkinContainerLabel => 'Fondo del icono';

  @override
  String get fileSkinIconColorLabel => 'Color del icono';

  @override
  String get fileSkinCustomIconColorLabel => 'Color de icono personalizado';

  @override
  String get fileSkinNameColorLabel => 'Color del nombre';

  @override
  String get fileSkinDetailsColorLabel => 'Color de los detalles';

  @override
  String get fileSkinMonospaceLabel => 'Nombres en fuente monoespaciada';

  @override
  String get fileSkinMonospaceDesc =>
      'Usar una fuente de ancho fijo para nombres de archivos y carpetas';

  @override
  String get fileSkinIconFamilyDefault => 'Predeterminado';

  @override
  String get fileSkinIconFamilyRounded => 'Redondeado';

  @override
  String get fileSkinIconFamilySharp => 'Angular';

  @override
  String get fileSkinContainerFilled => 'Relleno';

  @override
  String get fileSkinContainerOutlined => 'Contorno';

  @override
  String get fileSkinContainerNone => 'Ninguno';

  @override
  String get fileSkinColorAuto => 'Automático';

  @override
  String get fileSkinColorAccent => 'Acento del tema';

  @override
  String get fileSkinColorNeutral => 'Neutro';

  @override
  String get fileSkinColorCustom => 'Personalizado';

  @override
  String get fileSkinColorDefault => 'Predeterminado';

  @override
  String get fileSkinPresetClassic => 'Clásico';

  @override
  String get fileSkinPresetMinimalOutline => 'Contorno minimalista';

  @override
  String get fileSkinPresetFrames => 'Marcos';

  @override
  String get fileSkinPresetVivid => 'Vívido';

  @override
  String get fileSkinPresetTerminal => 'Terminal';

  @override
  String get fileSkinPresetCustom => 'Personalizado';

  @override
  String get compositeArchiveCarrierBlockingWarning =>
      'Quita el archivo comprimido para continuar. Los archivos comprimidos no pueden ser portadores compuestos, porque añadir una bóveda puede dañarlos.';

  @override
  String get compositeArchiveCarrierRowWarning =>
      'Archivo comprimido no compatible: quítalo de la selección.';

  @override
  String get videoEditorKeepModeDescription =>
      'Exporta los segmentos seleccionados y descarta el resto.';

  @override
  String get videoEditorCutOutModeDescription =>
      'Elimina los segmentos seleccionados y exporta el resto del vídeo.';

  @override
  String get tapEdgesToNavigateTitle => 'Tocar los bordes para navegar';

  @override
  String get doubleTapPlayPauseTitle => 'Doble toque para reproducir/pausar';

  @override
  String get doubleTapSkipTitle => 'Doble toque para saltar';

  @override
  String get doubleTapSkipDurationTitle => 'Tiempo de salto';

  @override
  String get loopPlaylistTitle => 'Repetir lista de reproducción';

  @override
  String get showFileNamesInMediaNotificationTitle =>
      'Mostrar nombres de archivo en notificaciones multimedia';

  @override
  String get showFileNamesInMediaNotificationSubtitle =>
      'Muestra los nombres de archivo descifrados en la notificación, la pantalla de bloqueo y los dispositivos conectados.';

  @override
  String get textEditorEncodingTooltip => 'Codificación de texto';

  @override
  String get textEditorEncodingEncodeError =>
      'Algunos caracteres no se pueden guardar con esta codificación.';

  @override
  String get textEditorShowTabBarLabel => 'Mostrar pestañas del editor';

  @override
  String get textEditorAutoHideTabBarLabel => 'Ocultar pestañas al desplazarse';

  @override
  String get textEditorAutoHideTabBarDescription =>
      'Ocultar la barra de pestañas al desplazarte hacia abajo y mostrarla de nuevo al desplazarte hacia arriba.';

  @override
  String get lockWaitingForOperationsMessage =>
      'Esperando a que terminen las operaciones en curso antes de bloquear…';

  @override
  String get mirrorSyncActivityLabel =>
      'Guardando cambios de la bóveda en el almacenamiento';

  @override
  String get seekGestureSensitivityTitle =>
      'Sensibilidad del gesto de búsqueda';

  @override
  String get volumeGestureSensitivityTitle =>
      'Sensibilidad del gesto de volumen';

  @override
  String get brightnessGestureSensitivityTitle =>
      'Sensibilidad del gesto de brillo';

  @override
  String get thumbnailSettingsHeader => 'Generación de miniaturas';

  @override
  String get thumbnailGenerationStrategyTitle =>
      'Estrategia del fotograma de miniatura';

  @override
  String get thumbnailFirstFrameOption => 'Primer fotograma';

  @override
  String get thumbnailPercentageFrameOption => 'Fotograma en una posición';

  @override
  String get thumbnailHybridOption => 'Híbrido (omitir inicio en blanco)';

  @override
  String get thumbnailFramePositionTitle => 'Posición preferida del fotograma';

  @override
  String get volumeBoostHeader => 'Amplificación de volumen';

  @override
  String get volumeBoostTitle => 'Activar amplificación de volumen';

  @override
  String get volumeBoostGainTitle => 'Nivel de amplificación';

  @override
  String get decoderSelectionHeader => 'Selección del decodificador';

  @override
  String get videoDecoderTitle => 'Decodificador de vídeo';

  @override
  String get audioDecoderTitle => 'Decodificador de audio';

  @override
  String get decoderAutoOption => 'Automático';

  @override
  String get decoderHardwareOption => 'Hardware';

  @override
  String get decoderSoftwareOption => 'Software';

  @override
  String get decoderFfmpegOption => 'FFmpeg';

  @override
  String get autoSyncLocalRootDeleteWarningTitle =>
      '¿Eliminar archivos de la raíz del almacenamiento local?';

  @override
  String get autoSyncLocalRootDeleteWarningMessage =>
      'Esta sincronización unidireccional analiza toda la raíz del almacenamiento local. Con «Eliminar archivos de origen después de importar» activado, los archivos copiados a la bóveda y verificados con SHA-256 se eliminan del dispositivo. Continúa solo si quieres borrar esos originales.';

  @override
  String get autoSyncLocalRootDeleteWarningConfirm => 'Lo entiendo';

  @override
  String get autoSyncScheduledTitle =>
      'Ejecutar a diario con la bóveda bloqueada';

  @override
  String get autoSyncScheduledSubtitle =>
      'Se ejecuta en segundo plano con la app cerrada. Android puede retrasarlo o detener una ejecución larga. La bóveda se vuelve a bloquear al terminar.';

  @override
  String get autoSyncScheduledSetupRequired =>
      'Requiere acceso de automatización completa y una contraseña de bóveda guardada.';

  @override
  String get autoSyncScheduledConfigure => 'Configurar acceso en segundo plano';

  @override
  String get autoSyncScheduleWarningTitle =>
      '¿Activar la sincronización programada?';

  @override
  String get autoSyncScheduleWarningMessage =>
      'La app desbloquea esta bóveda en segundo plano una vez al día y la bloquea tras sincronizar. Android puede retrasar las ejecuciones. Con la eliminación tras importar activada, un archivo de origen se elimina solo cuando la copia en la bóveda está confirmada y su tamaño y SHA-256 coinciden.';

  @override
  String get autoSyncScheduleEnable => 'Activar programación';

  @override
  String get autoSyncScheduleNotificationRequired =>
      'Permite las notificaciones para que Android muestre «Syncing vault...» durante la sincronización en segundo plano.';

  @override
  String get autoSyncScheduleFailed =>
      'Regla guardada, pero no se pudo activar la sincronización programada.';

  @override
  String get autoSyncSavedScheduled => 'Regla y programación diaria guardadas.';

  @override
  String get autoSyncScheduledTimeTitle => 'Hora de ejecución diaria';

  @override
  String get autoSyncScheduledTimeSubtitle =>
      'Hora local del dispositivo. Para probar, elige una hora uno o dos minutos más tarde; Android puede ejecutarla más tarde.';

  @override
  String get autoSyncExactAlarmAccessTitle =>
      '¿Permitir alarmas exactas para la sincronización diaria?';

  @override
  String get autoSyncExactAlarmAccessMessage =>
      'Android requiere el acceso a «Alarmas y recordatorios» para iniciar una sincronización diaria con la app cerrada. Permítelo en la siguiente pantalla, vuelve aquí y activa de nuevo la sincronización programada.';

  @override
  String get autoSyncExactAlarmAccessOpen => 'Abrir ajustes';

  @override
  String get autoSyncExactAlarmAccessUnavailable =>
      'No se pudieron abrir los ajustes de alarmas de Android. Activa «Alarmas y recordatorios» para Vault Explorer manualmente y reintenta.';

  @override
  String get localStoragePermissionTitle =>
      'Permitir acceso al almacenamiento local';

  @override
  String get localStorageGrantAccess => 'Conceder acceso';

  @override
  String get hideStorageLocationsTitle =>
      '¿Ocultar ubicaciones de almacenamiento?';

  @override
  String get hideStorageLocationsPrompt =>
      'No se concedió el acceso a todos los archivos. ¿Ocultar Almacenamiento local y las ubicaciones añadidas de la barra lateral? Puedes volver a mostrarlos en Ajustes.';

  @override
  String get hide => 'Ocultar';

  @override
  String get adjustmentsSheetTitle => 'Ajustes';

  @override
  String get adjustmentBrightness => 'Brillo';

  @override
  String get adjustmentContrast => 'Contraste';

  @override
  String get adjustmentSaturation => 'Saturación';

  @override
  String get adjustmentHue => 'Tono';

  @override
  String get adjustmentGamma => 'Gamma';

  @override
  String get adjustmentsApplyToAll => 'Aplicar a todos los archivos';

  @override
  String get adjustmentsCompareHold => 'Mantén presionado para comparar';

  @override
  String get adjustmentPresetVivid => 'Vívido';

  @override
  String get adjustmentPresetBlackAndWhite => 'B/N';

  @override
  String get adjustmentPresetWarm => 'Cálido';

  @override
  String get adjustmentPresetCool => 'Frío';

  @override
  String get videoFilePropertiesSectionHeader => 'VÍDEO Y AUDIO';

  @override
  String get durationLabel => 'Duración';

  @override
  String get rotationLabel => 'Rotación';

  @override
  String get videoBitrateLabel => 'Tasa de bits de vídeo';

  @override
  String get audioBitrateLabel => 'Tasa de bits de audio';

  @override
  String get sampleRateLabel => 'Frecuencia de muestreo';

  @override
  String get audioChannelsLabel => 'Canales de audio';

  @override
  String get subtitleTracksLabel => 'Pistas de subtítulos';

  @override
  String get skinActionAccent => 'Acento de acción';

  @override
  String get skinEmphasisForActionIconsActiveControlsProgressAndLinks =>
      'Énfasis para iconos de acción, controles activos, progreso y enlaces.';

  @override
  String get skinTextAndIconsOnAccentButtons =>
      'Texto e iconos en botones de acento';

  @override
  String get skinForegroundForButtonsFilledWithTheActionAccentColor =>
      'Primer plano para botones con el color de acento de acción.';

  @override
  String get skinSelectionAndIconTileBackground =>
      'Fondo de selección y mosaicos de iconos';

  @override
  String get skinSelectedFilesAndVaultFormat076e52 =>
      'Los archivos seleccionados y los mosaicos de formato de bóveda usan este color. El botón flotante tiene su propio ajuste.';

  @override
  String get skinTextAndIconsOnSelectionColors =>
      'Texto e iconos en colores de selección';

  @override
  String get skinForegroundForIconTilesAndOtherPrimaryContainerSurfaces =>
      'Primer plano para mosaicos de iconos y otras superficies de contenedor principal.';

  @override
  String get skinSteadyMainAccent => 'Acento principal fijo';

  @override
  String get skinAPrimaryAccentThatStaysTheSameInLightAndDarkSurfaces =>
      'Un acento principal que permanece igual en superficies claras y oscuras.';

  @override
  String get skinMutedSteadyMainAccent => 'Acento principal fijo atenuado';

  @override
  String get skinASofterVersionOfTheSteadyPrimaryAccent =>
      'Una versión más suave del acento principal fijo.';

  @override
  String get skinTextOnSteadyMainAccent => 'Texto sobre acento principal fijo';

  @override
  String get skinForegroundForPrimaryFixedColors =>
      'Primer plano para colores principales fijos.';

  @override
  String get skinMutedTextOnSteadyMainAccent =>
      'Texto atenuado sobre acento principal fijo';

  @override
  String get skinSecondaryForegroundForPrimaryFixedColors =>
      'Primer plano secundario para colores principales fijos.';

  @override
  String get skinSecondaryAccent => 'Acento secundario';

  @override
  String get skinSupportingActionsAndLessProminentHighlights =>
      'Acciones secundarias y destacados menos prominentes.';

  @override
  String get skinTextOnSecondaryAccent => 'Texto sobre acento secundario';

  @override
  String get skinLabelsAndIconsOnSecondaryColoredAreas =>
      'Etiquetas e iconos en áreas con color secundario.';

  @override
  String get skinSecondaryBackground => 'Fondo secundario';

  @override
  String get skinSoftFillForSupportingContent =>
      'Relleno suave para contenido secundario.';

  @override
  String get skinTextOnSecondaryBackgrounds => 'Texto en fondos secundarios';

  @override
  String get skinForegroundForSecondaryContainers =>
      'Primer plano para contenedores secundarios.';

  @override
  String get skinSteadySecondaryAccent => 'Acento secundario fijo';

  @override
  String get skinASecondaryAccentThatStaysTheSameAcrossSurfaces =>
      'Un acento secundario que permanece igual en todas las superficies.';

  @override
  String get skinMutedSteadySecondaryAccent =>
      'Acento secundario fijo atenuado';

  @override
  String get skinASofterVersionOfTheSteadySecondaryAccent =>
      'Una versión más suave del acento secundario fijo.';

  @override
  String get skinTextOnSteadySecondaryAccent =>
      'Texto sobre acento secundario fijo';

  @override
  String get skinForegroundForSecondaryFixedColors =>
      'Primer plano para colores secundarios fijos.';

  @override
  String get skinMutedTextOnSteadySecondaryAccent =>
      'Texto atenuado sobre acento secundario fijo';

  @override
  String get skinSecondaryForegroundForSecondaryFixedColors =>
      'Primer plano secundario para colores secundarios fijos.';

  @override
  String get skinExtraAccentColor => 'Color de acento adicional';

  @override
  String get skinDecorativeHighlightsAndContrastingAccents =>
      'Destacados decorativos y acentos de contraste.';

  @override
  String get skinTextOnExtraAccent => 'Texto sobre acento adicional';

  @override
  String get skinLabelsAndIconsOnTertiaryColoredAreas =>
      'Etiquetas e iconos en áreas con color terciario.';

  @override
  String get skinExtraAccentBackground => 'Fondo de acento adicional';

  @override
  String get skinSoftFillForTertiaryContent =>
      'Relleno suave para contenido terciario.';

  @override
  String get skinTextOnExtraAccentBackgrounds =>
      'Texto en fondos de acento adicional';

  @override
  String get skinForegroundForTertiaryContainers =>
      'Primer plano para contenedores terciarios.';

  @override
  String get skinSteadyExtraAccent => 'Acento adicional fijo';

  @override
  String get skinATertiaryAccentThatStaysTheSameAcrossSurfaces =>
      'Un acento terciario que permanece igual en todas las superficies.';

  @override
  String get skinMutedSteadyExtraAccent => 'Acento adicional fijo atenuado';

  @override
  String get skinASofterVersionOfTheSteadyTertiaryAccent =>
      'Una versión más suave del acento terciario fijo.';

  @override
  String get skinTextOnSteadyExtraAccent => 'Texto sobre acento adicional fijo';

  @override
  String get skinForegroundForTertiaryFixedColors =>
      'Primer plano para colores terciarios fijos.';

  @override
  String get skinMutedTextOnSteadyExtraAccent =>
      'Texto atenuado sobre acento adicional fijo';

  @override
  String get skinSecondaryForegroundForTertiaryFixedColors =>
      'Primer plano secundario para colores terciarios fijos.';

  @override
  String get skinErrorColor => 'Color de error';

  @override
  String get skinErrorsDestructiveActionsAndInvalidInput =>
      'Errores, acciones destructivas y entradas no válidas.';

  @override
  String get skinTextOnErrorColor => 'Texto sobre color de error';

  @override
  String get skinLabelsAndIconsOnErrorColoredAreas =>
      'Etiquetas e iconos en áreas con color de error.';

  @override
  String get skinErrorBackground => 'Fondo de error';

  @override
  String get skinSoftFillBehindErrorMessages =>
      'Relleno suave detrás de mensajes de error.';

  @override
  String get skinTextOnErrorBackgrounds => 'Texto en fondos de error';

  @override
  String get skinForegroundForErrorContainers =>
      'Primer plano para contenedores de error.';

  @override
  String get skinPageBackground => 'Fondo de página';

  @override
  String get skinTheMainBackgroundBehindAppContent =>
      'El fondo principal detrás del contenido de la app.';

  @override
  String get skinMainTextAndIcons => 'Texto e iconos principales';

  @override
  String get skinPrimaryContentDrawnOnPageAndCardBackgrounds =>
      'Contenido principal mostrado en fondos de página y tarjetas.';

  @override
  String get skinDimmedBackground => 'Fondo atenuado';

  @override
  String get skinTheDarkestNeutralSurfaceLayer =>
      'La capa de superficie neutra más oscura.';

  @override
  String get skinBrightBackground => 'Fondo brillante';

  @override
  String get skinTheLightestNeutralSurfaceLayer =>
      'La capa de superficie neutra más clara.';

  @override
  String get skinDeepestCardLayer => 'Capa de tarjeta más profunda';

  @override
  String get skinTheLowestAndQuietestSurfaceContainer =>
      'El contenedor de superficie más bajo y discreto.';

  @override
  String get skinLowCardLayer => 'Capa de tarjeta baja';

  @override
  String get skinSubtleCardsAndRecessedAreas =>
      'Tarjetas sutiles y áreas empotradas.';

  @override
  String get skinStandardCardLayer => 'Capa de tarjeta estándar';

  @override
  String get skinCommonCardsAndGroupedContent =>
      'Tarjetas comunes y contenido agrupado.';

  @override
  String get skinRaisedCardLayer => 'Capa de tarjeta elevada';

  @override
  String get skinRaisedCardsMenusAndAppBars =>
      'Tarjetas elevadas, menús y barras de aplicación.';

  @override
  String get skinTopCardLayer => 'Capa de tarjeta superior';

  @override
  String get skinProminentPanelsAndSelectedSurfaces =>
      'Paneles destacados y superficies seleccionadas.';

  @override
  String get skinSecondaryTextAndIcons => 'Texto e iconos secundarios';

  @override
  String get skinDetailsHintsAndSupportingLabels =>
      'Detalles, pistas y etiquetas complementarias.';

  @override
  String get skinStrongBorder => 'Borde marcado';

  @override
  String get skinVisibleBordersAndSeparators =>
      'Bordes y separadores visibles.';

  @override
  String get skinSubtleBorder => 'Borde sutil';

  @override
  String get skinQuietOutlinesAndLowEmphasisSeparators =>
      'Contornos suaves y separadores poco resaltados.';

  @override
  String get skinShadowTint => 'Tinte de sombra';

  @override
  String get skinTintUsedByElevatedSurfaces =>
      'Tinte usado por superficies elevadas.';

  @override
  String get skinModalBackdrop => 'Fondo modal';

  @override
  String get skinTintBehindDialogsAndModalSheets =>
      'Tinte detrás de diálogos y hojas modales.';

  @override
  String get skinInvertedSurface => 'Superficie invertida';

  @override
  String get skinAContrastingSurfaceForInverseElements =>
      'Una superficie de contraste para elementos inversos.';

  @override
  String get skinTextOnInvertedSurfaces => 'Texto en superficies invertidas';

  @override
  String get skinForegroundUsedOverInverseSurfaces =>
      'Primer plano usado sobre superficies inversas.';

  @override
  String get skinInvertedMainAccent => 'Acento principal invertido';

  @override
  String get skinPrimaryAccentUsedOnInverseSurfaces =>
      'Acento principal usado en superficies inversas.';

  @override
  String get skinElevationTint => 'Tinte de elevación';

  @override
  String get skinTintAppliedToElevatedSurfaces =>
      'Tinte aplicado a superficies elevadas.';

  @override
  String get skinSuccessColor => 'Color de éxito';

  @override
  String get skinCompletedActionsAndPositiveStatus =>
      'Acciones completadas y estado positivo.';

  @override
  String get skinTextOnSuccessColor => 'Texto sobre color de éxito';

  @override
  String get skinForegroundForSuccessColoredContent =>
      'Primer plano para contenido con color de éxito.';

  @override
  String get skinSuccessBackground => 'Fondo de éxito';

  @override
  String get skinSoftFillBehindPositiveStatusMessages =>
      'Relleno suave detrás de mensajes de estado positivo.';

  @override
  String get skinTextOnSuccessBackgrounds => 'Texto en fondos de éxito';

  @override
  String get skinForegroundForSuccessContainers =>
      'Primer plano para contenedores de éxito.';

  @override
  String get skinWarningColor => 'Color de advertencia';

  @override
  String get skinCautionAttentionAndPendingStatus =>
      'Precaución, atención y estado pendiente.';

  @override
  String get skinTextOnWarningColor => 'Texto sobre color de advertencia';

  @override
  String get skinForegroundForWarningColoredContent =>
      'Primer plano para contenido con color de advertencia.';

  @override
  String get skinWarningBackground => 'Fondo de advertencia';

  @override
  String get skinSoftFillBehindWarningMessages =>
      'Relleno suave detrás de mensajes de advertencia.';

  @override
  String get skinTextOnWarningBackgrounds => 'Texto en fondos de advertencia';

  @override
  String get skinForegroundForWarningContainers =>
      'Primer plano para contenedores de advertencia.';

  @override
  String get skinBookmarkColor => 'Color de marcador';

  @override
  String get skinSavedAndBookmarkedItems => 'Elementos guardados y marcados.';

  @override
  String get skinMainActions => 'Acciones principales';

  @override
  String get skinPrimaryButtonsSelectionsAndFixedPrimaryAccents =>
      'Botones principales, selecciones y acentos primarios fijos.';

  @override
  String get skinSupportingAccents => 'Acentos secundarios';

  @override
  String get skinSecondaryAndTertiaryHighlightsAndTheirTextColors =>
      'Destacados secundarios y terciarios y sus colores de texto.';

  @override
  String get skinErrorMessagesAndDestructiveOrInvalidStates =>
      'Mensajes de error y estados destructivos o no válidos.';

  @override
  String get skinPagesCardsAndText => 'Páginas, tarjetas y texto';

  @override
  String get skinAppBackgroundsCardsMenusAndForegroundText =>
      'Fondos de app, tarjetas, menús y texto de primer plano.';

  @override
  String get skinBordersAndOverlays => 'Bordes y superposiciones';

  @override
  String get skinOutlinesShadowsAndModalBackdrops =>
      'Contornos, sombras y fondos modales.';

  @override
  String get skinCustomizeSkin => 'Personalizar aspecto';

  @override
  String get skinLight => 'Claro';

  @override
  String get skinDark => 'Oscuro';

  @override
  String get skinEditor => 'Editor';

  @override
  String get skinSkinDetails => 'Detalles del aspecto';

  @override
  String get skinSkinName => 'Nombre del aspecto';

  @override
  String get skinMyCustomSkin => 'Mi aspecto personalizado';

  @override
  String get skinLightColors => 'Colores claros';

  @override
  String get skinDarkColors => 'Colores oscuros';

  @override
  String get skinPageAndActions => 'Página y acciones';

  @override
  String get skinAppBar => 'Barra de la app';

  @override
  String get skinTitleAndIcons => 'Título e iconos';

  @override
  String get skinFloatingActionButton => 'Botón de acción flotante';

  @override
  String get skinButtonFill => 'Relleno del botón';

  @override
  String get skinButtonIcon => 'Icono del botón';

  @override
  String get skinFineTuneAppColors => 'Ajustar colores de la app';

  @override
  String get skinStatusAndBookmarkColors => 'Colores de estado y marcadores';

  @override
  String get skinTheCustomSkinIsActive971ce3 =>
      'El aspecto personalizado se activa de inmediato, mientras que el Administrador de archivos y el Editor siguen el aspecto de la app.';

  @override
  String get skinEditorBackground => 'Fondo del editor';

  @override
  String get skinEditorLineNumbers => 'Números de línea del editor';

  @override
  String get skinEditorTextColor => 'Color del texto de código';

  @override
  String get skinEditorCursor => 'Cursor del editor';

  @override
  String get skinEditorSelectionHighlight => 'Resalte de selección del editor';

  @override
  String get skinEditorKeywords => 'Palabras clave';

  @override
  String get skinEditorTypes => 'Tipos y clases';

  @override
  String get skinEditorStrings => 'Cadenas de texto';

  @override
  String get skinEditorNumbers => 'Números y valores';

  @override
  String get skinEditorFunctions => 'Funciones y métodos';

  @override
  String get skinEditorComments => 'Comentarios';

  @override
  String get textEditorColorsSectionTitle => 'Colores y fuente del editor';

  @override
  String get textEditorSyntaxColorsSectionTitle =>
      'Colores de elementos de sintaxis';

  @override
  String get textEditorColorsCustomized => 'Colores personalizados activos';

  @override
  String get textEditorFollowAppSkinNotice =>
      'Los colores del editor siguen el tema activo de la aplicación.';

  @override
  String get textEditorCustomizeColorsIndependently =>
      'Personalizar colores de forma independiente';

  @override
  String get textEditorDefaultFromTheme => 'Predeterminado (del tema)';

  @override
  String get skinFileManager => 'Administrador de archivos';

  @override
  String get skinDetailsTextColor => 'Color de texto de detalles';

  @override
  String get skinUseTheAppSSupportingTextColor =>
      'Usar el color de texto secundario de la app';

  @override
  String get skinCustomColor => 'Color personalizado';

  @override
  String get skinMonospaceFileNames => 'Nombres de archivo monoespaciados';

  @override
  String get skinBackgroundBehindTheIcon => 'Fondo detrás del icono';

  @override
  String get skinIconColorSource => 'Origen del color del icono';

  @override
  String get skinUseTheAppSMainTextColor =>
      'Usar el color de texto principal de la app';

  @override
  String get skinTextEditor => 'Editor de texto';

  @override
  String get skinEditorBackgroundTemplate => 'Plantilla de fondo del editor';

  @override
  String get skinSyntaxTemplate => 'Plantilla de sintaxis';

  @override
  String get skinDefaultVaultExplorerIcons =>
      'Iconos predeterminados de Vault Explorer';

  @override
  String get skinSolidIcons => 'Iconos sólidos';

  @override
  String get skinRoundedIcons => 'Iconos redondeados';

  @override
  String get skinOutlineIcons => 'Iconos de contorno';

  @override
  String get skinSquareCornerIcons => 'Iconos de esquinas cuadradas';

  @override
  String get skinTintedTileBehindTheIcon => 'Mosaico tintado detrás del icono';

  @override
  String get skinOutlinedTileBehindTheIcon =>
      'Mosaico con contorno detrás del icono';

  @override
  String get skinNoTile => 'Sin mosaico';

  @override
  String get skinAutomaticFileTypeOrFolderColor =>
      'Automático (tipo de archivo o color de carpeta)';

  @override
  String get skinUseTheMainAppAccent => 'Usar el acento principal de la app';

  @override
  String get skinUseAMutedNeutralColor => 'Usar un color neutro atenuado';

  @override
  String get skinChooseAColorBelow => 'Elige un color a continuación';

  @override
  String get skinUseTheSyntaxThemeBackground =>
      'Usar el fondo del tema de sintaxis';

  @override
  String get skinPureBlack => 'Negro puro';

  @override
  String get skinDarkSlate => 'Pizarra oscura';

  @override
  String get skinCleanWhite => 'Blanco limpio';

  @override
  String get skinWarmSepia => 'Sepia cálido';

  @override
  String get skinAutomaticMatchLightOrDarkMode =>
      'Automático (coincidir con modo claro u oscuro)';

  @override
  String get skinRemoveSkin => '¿Eliminar aspecto?';

  @override
  String get skinAppSkin => 'Aspecto de la app';

  @override
  String get skinImportSkins => 'Importar aspectos';

  @override
  String get skinExportSkins => 'Exportar aspectos';

  @override
  String get skinChooseACoordinatedLookForTheAppFileManagerAndEditor =>
      'Elige un estilo coordinado para la app, el administrador de archivos y el editor. ';

  @override
  String get skinLightAndDarkSystemThemesUseMatchingPaletteVariants =>
      'Los temas claro y oscuro del sistema usan variantes de paleta a juego.';

  @override
  String get skinEditCurrentSkin => 'Editar aspecto actual';

  @override
  String get skinCreateASkinFromThisLook =>
      'Crear un aspecto a partir de este estilo';

  @override
  String get skinYourSkins => 'Tus aspectos';

  @override
  String get skinCustomAppFileManagerAndEditorColors =>
      'Colores personalizados de app, administrador de archivos y editor';

  @override
  String get skinMaterialColorsWithLightAndDarkVariants =>
      'Colores Material con variantes clara y oscura';

  @override
  String get skinTrueBlackEditorAndDarkf97e8f =>
      'Editor en negro puro y superficies oscuras de app con paleta de acentos OLED';

  @override
  String get skinYourEditableAppFileManagerAndEditorColors =>
      'Tus colores editables de app, administrador de archivos y editor';

  @override
  String get skinSkinActions => 'Acciones del aspecto';

  @override
  String get skinEditSkin => 'Editar aspecto';

  @override
  String get skinExportSkin => 'Exportar aspecto';

  @override
  String get skinRemoveSkinf09101 => 'Eliminar aspecto';

  @override
  String get skinDragAroundTheRingTo868d62 =>
      'Arrastra por el anillo para elegir un tono y muévete hacia el interior para ajustar la sombra.';

  @override
  String get skinQuickColors => 'Colores rápidos';

  @override
  String get skinEnterAnExactColor => 'Introduce un color exacto';

  @override
  String get skinOptionalRGBOrARGBValue => 'Valor RGB o ARGB opcional';

  @override
  String get skinRGBARGB => 'RGB / ARGB';

  @override
  String get skinUseThisValue => 'Usar este valor';

  @override
  String get skinDefaultLightDark => 'Predeterminado Claro / Oscuro';

  @override
  String get skinOLEDPureBlack => 'OLED Negro puro';

  @override
  String get skinCustomSkin => 'Aspecto personalizado';

  @override
  String skinImportSucceeded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se importaron # aspectos.',
      one: 'Se importó 1 aspecto.',
    );
    return '$_temp0';
  }

  @override
  String skinImportFailed(String error) {
    return 'No se pudo importar el aspecto: $error';
  }

  @override
  String skinExportFailed(String error) {
    return 'No se pudo exportar el aspecto: $error';
  }

  @override
  String skinRemoveConfirmation(String skin) {
    return '“$skin” se eliminará de tus aspectos guardados.';
  }

  @override
  String skinIconColorForItem(String item) {
    return 'Color de icono de $item';
  }

  @override
  String skinNameColorForItem(String item) {
    return 'Color de nombre de $item';
  }

  @override
  String get skinExportedSingle => 'Aspecto exportado.';

  @override
  String get skinExportedMultiple => 'Aspectos exportados.';

  @override
  String get skinExportSkinsOnly => 'Solo aspectos';

  @override
  String get skinExportSkinsOnlySubtitle =>
      'Colores y estilos de iconos. Seguro para compartir.';

  @override
  String get skinExportSkinsAndInterface => 'Aspectos e interfaz';

  @override
  String get skinExportSkinsAndInterfaceSubtitle =>
      'También guarda el modo de tema, el diseño de la barra de herramientas y la cuadrícula, la apariencia del editor y el diseño del visor multimedia. Para tus propias copias de seguridad.';

  @override
  String get skinAppearanceExported => 'Aspectos e interfaz exportados.';

  @override
  String get skinImportInterfaceTitle => '¿Aplicar los ajustes de interfaz?';

  @override
  String get skinImportInterfaceMessage =>
      'Este archivo también contiene ajustes de interfaz. Al aplicarlos se reemplazan tu modo de tema, el diseño de la barra de herramientas y la cuadrícula, la apariencia del editor y el diseño del visor multimedia actuales.';

  @override
  String get skinImportInterfaceApply => 'Aplicar';

  @override
  String get skinInterfaceApplied => 'Ajustes de interfaz aplicados.';

  @override
  String get automationBatterySettingsOpenFailedMessage =>
      'No se pudieron abrir los ajustes de la aplicación. Ve a Ajustes > Aplicaciones > VaultExplorer > Batería y selecciona «Sin restricciones».';

  @override
  String get apkOpenPackageInstaller => 'Instalador de paquetes';

  @override
  String get apkOpenAsZip => 'Abrir como ZIP';

  @override
  String get audioEditorEditAction => 'Editar audio';

  @override
  String get audioEditorTimelineLabel => 'Línea de tiempo del audio';

  @override
  String get audioEditorAnalyzing => 'Leyendo audio…';

  @override
  String audioEditorLoadFailed(String message) {
    return 'No se pudo abrir este archivo de audio: $message';
  }

  @override
  String get audioEditorReadOnly =>
      'Esta bóveda es de solo lectura, así que no se puede guardar el audio editado.';

  @override
  String get audioEditorExporting => 'Exportando audio';

  @override
  String audioEditorSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivos de audio guardados',
      one: '1 archivo de audio guardado',
    );
    return '$_temp0';
  }

  @override
  String get audioEditorExportMerge => 'Combinar en un solo archivo';

  @override
  String get audioEditorExportSeparate => 'Guardar como archivos separados';

  @override
  String get audioEditorReplaceOriginal => 'Reemplazar audio original';

  @override
  String get audioEditorLosslessNote =>
      'Los cortes no tienen pérdida: el audio se copia, no se recodifica. Los cortes caen en el fotograma de audio más cercano, a unos milisegundos de lo marcado. No se conservan las etiquetas ni la carátula.';

  @override
  String get audioEditorCutOutModeDescription =>
      'Elimina los segmentos seleccionados y exporta lo que queda.';

  @override
  String audioEditorUnsupportedFormat(String format) {
    return 'Los archivos $format no se pueden editar en este dispositivo. Puedes reproducir este archivo, pero no exportarlo.';
  }

  @override
  String get audioEditorPrevCutPoint => 'Punto de corte anterior';

  @override
  String get audioEditorNextCutPoint => 'Punto de corte siguiente';

  @override
  String get audioEditorStepBack => 'Paso atrás';

  @override
  String get audioEditorStepForward => 'Paso adelante';

  @override
  String audioEditorReencodeBanner(String format) {
    return 'El audio $format no se puede copiar tal cual, así que la exportación lo recodifica a AAC (.m4a).';
  }

  @override
  String get audioEditorReencodeNote =>
      'Este formato no se puede copiar, así que el audio exportado se recodifica a AAC. La calidad sigue siendo alta, pero no es idéntica bit a bit. Los cortes caen exactamente donde los marcas. No se conservan las etiquetas ni la carátula.';

  @override
  String get mediaViewerActionAbLoop => 'Repetición A-B';

  @override
  String abLoopStartMarkedMessage(String time) {
    return 'A establecido en $time. Toca de nuevo para establecer B.';
  }

  @override
  String abLoopStartedMessage(String start, String end) {
    return 'Repitiendo $start – $end';
  }

  @override
  String get abLoopClearedMessage => 'Repetición A-B desactivada';

  @override
  String get skinEditorPanelBackground => 'Fondo de los paneles del editor';

  @override
  String get skinFollowAppSkin => 'Seguir el tema de la app';

  @override
  String get fileSkinManagedByAppSkinTitle =>
      'El gestor de archivos sigue el tema de la app';

  @override
  String get fileSkinManagedByAppSkinDescription =>
      'Si cambias un ajuste preestablecido o un estilo, se guardará un tema independiente para el gestor de archivos y se desactivará «Seguir el tema de la app».';

  @override
  String get skinFileManagerIndependentTitle =>
      'El gestor de archivos usa un tema independiente';

  @override
  String get skinFileManagerIndependentDescription =>
      'Activa «Seguir el tema de la app» para aplicar este tema allí.';

  @override
  String get skinChooseOrCreateSkin => 'Elegir o crear un tema';

  @override
  String get skinSkinShortcutCustomDescription =>
      'Edita los colores y tokens compartidos de la app. Los ajustes del componente permanecen en esta página.';

  @override
  String get skinSkinShortcutPresetDescription =>
      'Explora los temas incluidos o crea uno personalizado a partir de este aspecto.';

  @override
  String get fileSkinComponentStyling => 'Estilo de los componentes';

  @override
  String get textEditorStyling => 'Estilo del editor';

  @override
  String get audioFilePropertiesSectionHeader => 'AUDIO';

  @override
  String get audioTagsSectionHeader => 'INFORMACIÓN DE LA PISTA';

  @override
  String get artistLabel => 'Artista';

  @override
  String get albumLabel => 'Álbum';

  @override
  String get yearLabel => 'Año';

  @override
  String get genreLabel => 'Género';

  @override
  String get audioTrackLabel => 'Pista';

  @override
  String get bitDepthLabel => 'Profundidad de bits';

  @override
  String get colorModeLabel => 'Modo de color';

  @override
  String get transparencyLabel => 'Transparencia';

  @override
  String get animationLabel => 'Animación';

  @override
  String get orientationLabel => 'Orientación';

  @override
  String get densityLabel => 'Densidad de píxeles';

  @override
  String get encodingLabel => 'Codificación';

  @override
  String get skinEditorInterfaceText => 'Texto de la interfaz del editor';

  @override
  String get equalizerTitle => 'Ecualizador';

  @override
  String get equalizerPresetCustom => 'Personalizado';

  @override
  String get equalizerPreampLabel => 'Preamplificación';

  @override
  String get equalizerPreventClippingTitle => 'Evitar saturación';

  @override
  String get equalizerPreventClippingSubtitle =>
      'Reduce el volumen general justo lo necesario para que las bandas realzadas no distorsionen';

  @override
  String get equalizerPresetFlat => 'Plano';

  @override
  String get equalizerPresetBassBoost => 'Refuerzo de graves';

  @override
  String get equalizerPresetTrebleBoost => 'Refuerzo de agudos';

  @override
  String get equalizerPresetVoice => 'Voz';

  @override
  String get equalizerPresetRock => 'Rock';

  @override
  String get equalizerPresetPop => 'Pop';

  @override
  String get equalizerPresetJazz => 'Jazz';

  @override
  String get equalizerPresetClassical => 'Clásica';

  @override
  String get equalizerPresetElectronic => 'Electrónica';

  @override
  String get equalizerPresetLoudness => 'Sonoridad';

  @override
  String get audioRecorder => 'Grabadora de audio';

  @override
  String get audioCapturedEncrypted => 'Audio guardado';

  @override
  String get audioMicPermissionRequiredMessage =>
      'Se requiere permiso de micrófono para grabar audio.';

  @override
  String get audioRecordingAllowMicrophone => 'Permitir micrófono';

  @override
  String get audioRecordingStartTooltip => 'Iniciar grabación';

  @override
  String get audioRecordingStopTooltip => 'Detener grabación';

  @override
  String get audioRecordingPauseTooltip => 'Pausar';

  @override
  String get audioRecordingResumeTooltip => 'Reanudar';

  @override
  String get audioRecordingDiscardTitle => '¿Descartar grabación?';

  @override
  String get audioRecordingDiscardMessage =>
      'Esta grabación sin guardar se eliminará de forma permanente.';

  @override
  String get skinAreaDashboard => 'Panel';

  @override
  String get skinAreaDrawer => 'Menú lateral';

  @override
  String get skinSharedPaletteTitle => 'Paleta compartida';

  @override
  String get skinPagesTitle => 'Colores de página';

  @override
  String get skinResetPageColors => 'Restablecer colores de página';

  @override
  String get inPlaceEditDone => 'Listo';

  @override
  String get inPlaceEditTitle => 'Organizar controles';

  @override
  String get inPlaceEditHint =>
      'Arrastra acciones entre barras o toca para organizar';

  @override
  String get inPlaceEditTopDock => 'Barra superior';

  @override
  String get inPlaceEditBottomDock => 'Barra inferior';

  @override
  String get inPlaceEditDragToRemove => 'Arrastra aquí para quitar';

  @override
  String get inPlaceEditAddToTop => 'Añadir a la barra superior';

  @override
  String get inPlaceEditAddToBottom => 'Añadir a la barra inferior';

  @override
  String get inPlaceEditEmptyDock => 'Suelta acciones aquí';

  @override
  String get inPlaceEditPlayerSettings => 'Ajustes del reproductor';

  @override
  String get inPlaceEditMoveToMore => 'Mover al menú Más';

  @override
  String get inPlaceEditMoveToAdvanced => 'Mover a Ajustes avanzados';

  @override
  String get inPlaceEditHideAction => 'Ocultar acción';

  @override
  String get inPlaceEditHidden => 'Oculto';

  @override
  String get textEditorAutoHideAppBarLabel =>
      'Ocultar automáticamente barra superior';

  @override
  String get textEditorCopyToMenuItem => 'Copiar a...';

  @override
  String get textEditorCopyToDialogTitle => 'Copiar a la carpeta';

  @override
  String get textEditorCopyHereButton => 'Copiar aquí';

  @override
  String get textEditorDuplicateMenuItem => 'Hacer una copia';

  @override
  String get textEditorCopiedSuccessfully => 'Copiado con éxito';

  @override
  String get textEditorSearchFilesHint => 'Filtrar archivos…';

  @override
  String get audioRecordingQualityLabel => 'Calidad de grabación de audio';

  @override
  String get audioRecordingQualityVoice => 'Voz';

  @override
  String get audioRecordingQualityStandard => 'Estándar';

  @override
  String get audioRecordingQualityHigh => 'Alta';

  @override
  String audioRecordingQualityDetails(String bitrate, String sampleRate) {
    return 'AAC · $bitrate kbps · $sampleRate kHz · mono';
  }

  @override
  String get audioEditorCompressTitle => 'Tamaño del archivo';

  @override
  String get audioEditorCompressOriginal => 'Original';

  @override
  String audioEditorCompressEstimate(String size) {
    return 'Tamaño estimado: unos $size';
  }

  @override
  String get audioEditorCompressNote =>
      'Recodifica a AAC con menor tasa de bits: archivo más pequeño, menor calidad. Los cortes caen exactamente donde los marcas. No se conservan las etiquetas ni la carátula.';

  @override
  String get entropyStepTitle => 'Añadir aleatoriedad';

  @override
  String get entropyIntro =>
      'Arrastra el dedo por el panel con trazos variados e impredecibles. Tus movimientos se mezclan con las claves de cifrado y las sales junto con el generador aleatorio seguro del dispositivo, sin sustituirlo nunca.';

  @override
  String get entropyPadHint => 'Dibuja aquí con el dedo';

  @override
  String get entropyPadSemantics =>
      'Panel de aleatoriedad. Desliza el dedo sobre él para recoger movimiento aleatorio.';

  @override
  String entropyProgress(int percent) {
    return 'Recogiendo aleatoriedad… $percent %';
  }

  @override
  String get entropyComplete =>
      'Aleatoriedad suficiente. Sigue moviendo el dedo para añadir más o continúa.';

  @override
  String get entropySkippedStatus =>
      'Omitido. Solo se usa el generador aleatorio seguro del dispositivo. Dibuja en el panel para volver a añadir aleatoriedad.';

  @override
  String get entropyPoolLabel => 'Reserva aleatoria';

  @override
  String get entropySkip => 'Omitir y usar solo el generador del dispositivo';

  @override
  String get entropyReviewLabel => 'Aleatoriedad';

  @override
  String get entropyReviewUserAdded =>
      'Movimiento táctil + generador del dispositivo';

  @override
  String get entropyReviewDeviceOnly => 'Solo generador del dispositivo';

  @override
  String get automationCaptureSectionHeader => 'Cámara y micrófono';

  @override
  String get automationAllowCaptureTitle =>
      'Permitir captura con cámara y micrófono';

  @override
  String get automationPermissionsSectionHeader => 'Permisos';

  @override
  String get automationPermissionsIntro =>
      'Son permisos de Android, así que se aplican a toda la app, no solo a esta bóveda. Solo se listan los que la configuración de esta bóveda puede usar, con su estado.';

  @override
  String get automationPermSetupNeededTitle => 'Configuración requerida';

  @override
  String get automationPermAlmostReadyTitle => 'Casi listo';

  @override
  String get automationPermReadyTitle => 'Listo';

  @override
  String get automationPermReadyMessage =>
      'Todo lo que necesita la automatización de esta bóveda está configurado.';

  @override
  String get automationPermGrantButton => 'Conceder';

  @override
  String get automationPermGranted => 'Concedido';

  @override
  String get automationPermTagRequired => 'Requerido';

  @override
  String get automationPermTagRecommended => 'Recomendado';

  @override
  String get automationPermTagOptional => 'Opcional';

  @override
  String get automationPermDeniedMessage =>
      'Permiso no concedido. Si Android no vuelve a preguntar, actívalo en los ajustes de la app.';

  @override
  String get automationPermSettingsOpenFailedMessage =>
      'No se pudieron abrir los ajustes de la aplicación. Ve a Ajustes > Aplicaciones > VaultExplorer > Permisos.';

  @override
  String get automationPermBatteryTitle => 'Uso de batería sin restricciones';

  @override
  String get automationPermBatteryDescription =>
      'Permite que la automatización desbloquee esta bóveda mientras VaultExplorer está completamente cerrado. Sin él, Android podría bloquear la acción.';

  @override
  String get automationPermNotificationsTitle => 'Notificaciones';

  @override
  String get automationPermNotificationsDescription =>
      'Muestra el progreso de importaciones, exportaciones y sincronización, así como el indicador mientras se realiza una grabación.';

  @override
  String get automationPermAllFilesTitle => 'Acceso a todos los archivos';

  @override
  String get automationPermAllFilesDescription =>
      'Permite que las acciones de importación y exportación usen rutas de archivo simples como /storage/emulated/0/…. No es necesario para enlaces content://.';

  @override
  String get automationPermCameraTitle => 'Cámara';

  @override
  String get automationPermCameraDescription =>
      'Fotos y vídeos capturados por la automatización.';

  @override
  String get automationPermMicrophoneTitle => 'Micrófono';

  @override
  String get automationPermMicrophoneDescription =>
      'Grabaciones de audio y sonido de vídeo. La captura de fotos y vídeos también lo comprueba.';

  @override
  String get automationPermOverlayDescription =>
      'Solo es necesario si tu aplicación de automatización inicia la captura de fotos o vídeos mediante Broadcast en Android 14+. No es necesario si apunta directamente a la actividad de captura.';

  @override
  String automationPermSetupNeededMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Faltan $count permisos necesarios. Algunas acciones de automatización fallarán hasta que se concedan.',
      one:
          'Falta 1 permiso necesario. Algunas acciones de automatización fallarán hasta que se conceda.',
    );
    return '$_temp0';
  }

  @override
  String automationPermAlmostReadyMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count ajustes recomendados están desactivados. La automatización funciona, pero puede ser menos fiable.',
      one:
          '1 ajuste recomendado está desactivado. La automatización funciona, pero puede ser menos fiable.',
    );
    return '$_temp0';
  }

  @override
  String get resetSizeOnLayoutChangeLabel =>
      'Restablecer tamaño al cambiar de diseño';

  @override
  String get resetSizeOnLayoutChangeDesc =>
      'Restablece el zoom de la lista y las columnas de cuadrícula/mosaico a sus valores predeterminados al cambiar de diseño';

  @override
  String get resetVaultThumbnailsTitle =>
      'Restablecer todas las bóvedas al valor predeterminado';

  @override
  String get resetVaultThumbnailsSubtitle =>
      'Hace que todas las bóvedas sigan los valores predeterminados de miniaturas de arriba, incluidas las que tienen ajustes propios.';

  @override
  String resetVaultThumbnailsConfirmMessage(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count bóvedas tienen sus propios ajustes de miniaturas. ¿Hacer que sigan el valor predeterminado?',
      one:
          '1 bóveda tiene sus propios ajustes de miniaturas. ¿Hacer que siga el valor predeterminado?',
    );
    return '$_temp0';
  }

  @override
  String resetVaultThumbnailsDone(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bóvedas siguen ahora el valor predeterminado',
      one: '1 bóveda sigue ahora el valor predeterminado',
    );
    return '$_temp0';
  }

  @override
  String get scanAdjustCornersTitle => 'Ajustar esquinas';

  @override
  String get scanResultTitle => 'Página escaneada';

  @override
  String get scanAutoDetectButton => 'Detectar automáticamente';

  @override
  String get scanFullImageButton => 'Imagen completa';

  @override
  String get scanFilterColor => 'Color';

  @override
  String get scanFilterGrayscale => 'Escala de grises';

  @override
  String get scanHintSearching => 'Apunta la cámara a un documento';

  @override
  String get scanHintFound => 'Documento detectado';

  @override
  String get scanNoDocumentFound =>
      'No se detectó ningún documento. Arrastra las esquinas para ajustarlas a la página.';

  @override
  String get scanProcessingFailed => 'No se pudo procesar esta página';

  @override
  String get scanDetectingEdges => 'Detectando bordes…';

  @override
  String get scanOutputPdf => 'PDF';

  @override
  String get scanOutputImages => 'Imágenes';

  @override
  String get scanPdfFailed => 'No se pudo crear el PDF';

  @override
  String get settingsSearchHint => 'Buscar en ajustes';

  @override
  String get settingsSearchClear => 'Borrar búsqueda';

  @override
  String get settingsSearchNoResults => 'No hay ajustes que coincidan';

  @override
  String get settingsSearchNoResultsHint =>
      'Prueba con otra palabra o revisa la ortografía.';

  @override
  String get settingsSearchUnavailable =>
      'Esta opción solo aparece cuando se activa un ajuste relacionado.';

  @override
  String createArchiveCompressingSubtitle(String count, String size) {
    return 'Comprimiendo $count ($size)';
  }

  @override
  String createArchiveInsufficientSpace(String required, String available) {
    return 'No hay suficiente espacio libre — se necesita $required, solo hay $available libre.';
  }

  @override
  String get createArchiveNameLabel => 'Nombre del archivo';

  @override
  String get createArchiveNameHint => 'archivo';

  @override
  String get createArchiveSelectFormatTooltip => 'Seleccionar formato';

  @override
  String get createArchivePasswordLabel => 'Contraseña (opcional)';

  @override
  String get createArchiveConfirmPasswordLabel => 'Confirmar contraseña';

  @override
  String get passphraseStrengthFair => 'Aceptable';

  @override
  String get createArchiveCompressionLevel => 'Nivel de compresión';

  @override
  String get createArchiveSplitVolumes => 'Dividir en volúmenes';

  @override
  String get createArchiveSplitVolumeNone => 'Ninguno';

  @override
  String get createArchiveCustomVolumeSizeLabel =>
      'Tamaño de volumen personalizado (MB)';

  @override
  String get createArchiveCustomVolumeSizeHint => 'p. ej., 50';

  @override
  String get archiveCompressionStoreTitle => 'Almacenar (0) — Sin compresión';

  @override
  String get archiveCompressionFastTitle => 'Rápido (1–3) — Rápido';

  @override
  String get archiveCompressionNormalTitle => 'Normal (5) — Equilibrado';

  @override
  String get archiveCompressionUltraTitle => 'Ultra (9) — Tamaño mínimo';

  @override
  String get fileAssocDocumentViewer => 'Visor de documentos integrado';

  @override
  String get archiveCompressionMethodLabel => 'Método de compresión';

  @override
  String get browserTabsEnabledTitle => 'Usar pestañas del gestor de archivos';

  @override
  String get browserTabsEnabledSubtitle =>
      'Mantén varias ubicaciones abiertas y cambia entre ellas.';

  @override
  String get browserTabNew => 'Nueva pestaña';

  @override
  String get browserTabClose => 'Cerrar pestaña';

  @override
  String get browserTabCloseOthers => 'Cerrar otras pestañas';

  @override
  String get browserTabDuplicate => 'Duplicar pestaña';

  @override
  String get browserTabMoveToOtherPane => 'Mover al otro panel';

  @override
  String get browserTabOpenInNewTab => 'Abrir en una pestaña nueva';

  @override
  String browserTabLimitReached(int max) {
    return 'Límite de pestañas alcanzado ($max)';
  }

  @override
  String get browserTabCloseToLeft => 'Cerrar pestañas a la izquierda';

  @override
  String get browserTabCloseToRight => 'Cerrar pestañas a la derecha';

  @override
  String get dualPaneEnabledTitle => 'Usar doble panel';

  @override
  String get dualPaneEnabledSubtitle =>
      'Muestra dos pestañas abiertas en paralelo cuando la pantalla tenga suficiente espacio. Requiere las pestañas del gestor de archivos.';

  @override
  String get pressBackAgainToExit => 'Pulsa atrás de nuevo para salir';

  @override
  String get tabEdgeSwipeLabel => 'Gesto de deslizamiento entre pestañas';

  @override
  String get tabSwipeBetweenTabsTitle => 'Deslizar entre pestañas';

  @override
  String get tabSwipeBetweenTabsOnDesc =>
      'Desliza hacia un lado en una carpeta para pasar a la pestaña siguiente o anterior.';

  @override
  String get tabSwipeBetweenTabsOffDesc =>
      'Las pestañas solo cambian desde la barra de pestañas. Los dos gestos de abajo funcionan entonces en cualquier parte de la pantalla.';

  @override
  String get tabSwipeRightOnFirstTab =>
      'Deslizar a la derecha en la primera pestaña';

  @override
  String get tabSwipeRightAnywhere =>
      'Deslizar a la derecha en cualquier parte';

  @override
  String get tabSwipeLeftOnLastTab =>
      'Deslizar a la izquierda en la última pestaña';

  @override
  String get tabSwipeLeftAnywhere =>
      'Deslizar a la izquierda en cualquier parte';

  @override
  String get tabSwipeActionNewTab => 'Abrir una pestaña nueva';

  @override
  String get tabSwipeActionOpenDrawer => 'Abrir el menú lateral';

  @override
  String get hideSidebarTooltip => 'Ocultar menú lateral';

  @override
  String get showSidebarTooltip => 'Mostrar menú lateral';

  @override
  String get tabSwipeActionLoopFirst => 'Ir en bucle a la primera pestaña';

  @override
  String get tabSwipeActionLoopLast => 'Ir en bucle a la última pestaña';

  @override
  String get tabSwipeActionNothing => 'No hacer nada';

  @override
  String get tabSwipeRightNothingDesc =>
      'El menú lateral se sigue abriendo desde el borde izquierdo de la pantalla y con el botón de menú.';

  @override
  String get tabSwipeRightLoopDesc =>
      'El menú lateral se abre desde el borde izquierdo de la pantalla o con el botón de menú. Con una sola pestaña, este gesto lo abre en su lugar.';

  @override
  String get tabSwipeNewTabsFromStripDesc =>
      'Las pestañas nuevas se siguen abriendo desde la barra de pestañas.';

  @override
  String get tabSwipePreviewFirstTab => 'Primera pestaña';

  @override
  String get tabSwipePreviewLastTab => 'Última pestaña';

  @override
  String get appBarAtBottomLabel => 'Mostrar la barra superior abajo';

  @override
  String get appBarAtBottomDesc =>
      'Mueve la barra superior de la parte alta de la pantalla a la parte baja, donde el pulgar llega con más facilidad.';

  @override
  String get sectionNavigation => 'Navegación';

  @override
  String get predictiveBackAnimationsLabel =>
      'Animaciones de retroceso predictivo';

  @override
  String get predictiveBackAnimationsDesc =>
      'Muestra vistas previas interactivas y animaciones al navegar hacia atrás.';

  @override
  String get selectByIconLabel => 'Seleccionar tocando el icono';

  @override
  String get selectByIconDesc =>
      'En la vista de lista, tocar el icono de un archivo o carpeta lo selecciona. Si está desactivado, tocar el icono no hace nada.';

  @override
  String get doubleClickToOpenLabel => 'Doble clic para abrir';

  @override
  String get doubleClickToOpenDesc =>
      'Un clic selecciona un elemento y un doble clic lo abre, como en un gestor de archivos de escritorio. Si está desactivado, un solo toque o clic lo abre.';

  @override
  String get showFileExtensionsLabel => 'Mostrar extensiones de archivo';

  @override
  String get showFileExtensionsDesc =>
      'Muestra la extensión al final de los nombres de archivo. Durante la búsqueda las extensiones siempre se muestran.';

  @override
  String get itemActionsMenuTitle => 'Acciones del elemento';

  @override
  String get itemActionsQuickRowHeader => 'Fila de acciones rápidas';

  @override
  String get itemActionsMenuListHeader => 'Lista del menú';

  @override
  String get itemActionsMoveToQuickRow => 'Mover a la fila de acciones rápidas';

  @override
  String get itemActionsMoveToMenuList => 'Mover a la lista del menú';

  @override
  String get skinEditStarted =>
      'El editor de aspecto está activado. Usa los botones flotantes en cualquier pantalla para elegir un color y cambiarlo.';

  @override
  String get skinEditSaved => 'Aspecto guardado';

  @override
  String get skinEditPickTooltip => 'Elegir un elemento para recolorear';

  @override
  String get skinEditPickStopTooltip =>
      'Dejar de elegir y usar la app con normalidad';

  @override
  String get skinEditDoneTooltip => 'Guardar y cerrar el editor de aspecto';

  @override
  String get skinEditHint =>
      'Toca cualquier elemento para cambiar su color. Vuelve a tocar el cuentagotas para usar la app con normalidad.';

  @override
  String get skinEditLayersTitle => 'Colores en este punto';

  @override
  String get skinEditAlsoUsedBy => 'El mismo color también lo usan';

  @override
  String get skinEditClosest =>
      'No hay coincidencia exacta para este color; este es el color del aspecto más cercano.';

  @override
  String get skinEditNoMatch =>
      'Este punto no usa directamente un color del aspecto. Elige un color de la lista.';

  @override
  String get skinEditAllColors => 'Todos los colores';

  @override
  String get skinEditBackToEditor => 'Volver al editor de color';

  @override
  String get skinEditStatusInherited => 'Heredado';

  @override
  String get skinEditReset => 'Restablecer';

  @override
  String get skinEditMoreOptions => 'Todos los colores y opciones';

  @override
  String get skinEditCollapse => 'Contraer panel';

  @override
  String get skinEditExpand => 'Expandir panel';

  @override
  String skinEditPageColors(String page) {
    return 'Colores de $page';
  }

  @override
  String get skinEditDockTop => 'Mover panel arriba';

  @override
  String get skinEditDockBottom => 'Mover panel abajo';

  @override
  String get skinEditEditorIndependent =>
      'El editor de texto usa sus propios colores, así que los cambios no se verán en él hasta que siga el aspecto de la app.';

  @override
  String get cameraKeepShootingTooltip =>
      'Seguir capturando después de cada toma';

  @override
  String get cameraSegmentLengthOff => 'Desactivado';

  @override
  String cameraSegmentLengthMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get cameraSegmentLengthTooltip =>
      'Dividir la grabación en partes que se van guardando';

  @override
  String get cameraFrameRateAuto => 'Automático';

  @override
  String get cameraSegmentSpaceMessage =>
      'No hay espacio suficiente en la bóveda. La grabación se detuvo; la parte que no se pudo guardar se conserva para revisarla.';

  @override
  String get audioSegmentedStopTitle => '¿Detener grabación?';

  @override
  String get audioSegmentedStopMessage =>
      'Las partes grabadas hasta ahora ya están guardadas en la bóveda. ¿Detener ahora y guardar el resto?';

  @override
  String get audioSegmentedStopAction => 'Detener y guardar';

  @override
  String get audioUnsavedPartsTitle => 'Algunas partes no se guardaron';

  @override
  String audioUnsavedPartsMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'No se pudieron guardar $count partes grabadas.',
      one: 'No se pudo guardar 1 parte grabada.',
    );
    return '$_temp0 Libera espacio y reintenta, o descártalas.';
  }

  @override
  String get segmentRetrySave => 'Reintentar';

  @override
  String get imageEditorActionAuto => 'Automático';

  @override
  String get imageEditorActionFlip => 'Voltear';

  @override
  String get imageEditorActionRotate => 'Girar';

  @override
  String get imageEditorActionColor => 'Color';

  @override
  String get imageEditorActionOpacity => 'Opacidad';

  @override
  String get imageEditorActionStyle => 'Estilo';

  @override
  String get imageEditorExportSave => 'Exportar / Guardar';

  @override
  String get imageEditorRevertOriginal => 'Revertir al original';

  @override
  String get imageEditorTuneImageToolLabel => 'Ajustar imagen';

  @override
  String get imageEditorLooksToolLabel => 'Estilos';

  @override
  String get imageEditorLookCurrent => 'Actual';

  @override
  String get imageEditorLookPortrait => 'Retrato';

  @override
  String get imageEditorLookDramatic => 'Dramático';

  @override
  String get imageEditorLookVintage => 'Vintage';

  @override
  String get imageEditorTuneAmbiance => 'Ambiente';

  @override
  String get imageEditorTuneWarmth => 'Calidez';

  @override
  String get imageEditorTuneShadows => 'Sombras';

  @override
  String get imageEditorCropAspectDin => 'DIN';

  @override
  String get imageEditorAngle => 'Ángulo';

  @override
  String get imageEditorTextPlaceholder =>
      'TOQUE DOS VECES PARA CAMBIAR EL TEXTO';

  @override
  String imageEditorPhotoLabel(int index) {
    return 'Foto $index';
  }

  @override
  String get cameraPauseRecordingTooltip => 'Pausar grabación';

  @override
  String get cameraResumeRecordingTooltip => 'Reanudar grabación';

  @override
  String get cameraSnapshotTooltip => 'Tomar una foto durante la grabación';

  @override
  String get cameraPauseFailedMessage =>
      'No se pudo pausar ni reanudar la grabación';

  @override
  String get floatingPlayerTitle => 'Reproductor de vídeo flotante';

  @override
  String get floatingPlayerSubtitle =>
      'Al cerrar el reproductor, el vídeo sigue en una ventana pequeña que puedes mover.';

  @override
  String get keepScreenOnPlaybackTitle =>
      'Mantener la pantalla encendida al reproducir';

  @override
  String get keepScreenOnImagesTitle =>
      'Mantener la pantalla encendida con imágenes';

  @override
  String get keepScreenOnImagesIdleTitle =>
      'Detener tras este tiempo sin tocar la pantalla';

  @override
  String get keepScreenOnImagesIdleNeverSubtitle =>
      'La pantalla sigue encendida mientras haya una imagen abierta, así que un bloqueo que espera al apagado de la pantalla no se activará';

  @override
  String get floatingPlayerExpandTooltip => 'Ampliar';

  @override
  String get floatingPlayerAudioOnly => 'Solo audio';

  @override
  String get masterLockTitle => 'Bloqueo maestro';

  @override
  String get masterLockInactiveSubtitle =>
      'Requiere una contraseña, un PIN o un patrón para abrir la app';

  @override
  String get masterLockChooseTitle => 'Elige cómo bloquear la app';

  @override
  String get masterLockBackupTitle => 'Añade un desbloqueo de respaldo';

  @override
  String get masterLockBackupMessage =>
      'El desbloqueo biométrico necesita una contraseña, PIN o patrón como respaldo. Configura uno también.';

  @override
  String get masterCredentialPassword => 'Contraseña';

  @override
  String get masterCredentialPattern => 'Patrón';

  @override
  String get masterCredentialSet => 'Configurado';

  @override
  String get masterCredentialNotSet => 'Sin configurar';

  @override
  String get duressMasterLockRequired =>
      'Debe haber un bloqueo maestro habilitado en Seguridad antes de configurar el desbloqueo bajo coacción.';

  @override
  String get skinTokenGroupSurface => 'Superficies';

  @override
  String get skinTokenGroupContent => 'Texto e iconos';

  @override
  String get skinTokenGroupBorder => 'Bordes';

  @override
  String get skinTokenGroupChrome => 'Barra superior';

  @override
  String get skinTokenGroupAction => 'Botones';

  @override
  String get skinTokenGroupControl => 'Interruptores y controles deslizantes';

  @override
  String get skinTokenGroupChoice => 'Chips y segmentos';

  @override
  String get skinTokenGroupSelection => 'Elementos seleccionados';

  @override
  String get skinTokenGroupOverlay => 'Menús, diálogos y paneles';

  @override
  String get skinTokenGroupFloating => 'Elementos flotantes';

  @override
  String get skinTokenSurfacePage => 'Fondo de página';

  @override
  String get skinTokenSurfaceCard => 'Tarjetas y filas';

  @override
  String get skinTokenSurfaceCardActive => 'Tarjeta activa';

  @override
  String get skinTokenSurfaceTile => 'Mosaicos y miniaturas';

  @override
  String get skinTokenSurfaceField => 'Campos de entrada';

  @override
  String get skinTokenContentPrimary => 'Texto principal';

  @override
  String get skinTokenContentSecondary => 'Texto secundario';

  @override
  String get skinTokenContentIcon => 'Iconos';

  @override
  String get skinTokenBorderDivider => 'Separadores';

  @override
  String get skinTokenBorderOutline => 'Contornos';

  @override
  String get skinTokenBorderFocus => 'Anillo de enfoque';

  @override
  String get skinTokenChromeOnTopBar => 'Texto e iconos de la barra superior';

  @override
  String get skinTokenActionPrimary => 'Botones rellenos';

  @override
  String get skinTokenActionOnPrimary => 'Etiqueta de botón relleno';

  @override
  String get skinTokenActionTonal => 'Botones con relieve';

  @override
  String get skinTokenActionOnTonal => 'Etiqueta de botón con relieve';

  @override
  String get skinTokenActionText => 'Botones de texto y con contorno';

  @override
  String get skinTokenControlActive => 'Control activado';

  @override
  String get skinTokenControlOnActive =>
      'Deslizador de interruptor y marca de verificación';

  @override
  String get skinTokenControlTrack => 'Carril del control';

  @override
  String get skinTokenControlInactive => 'Control desactivado';

  @override
  String get skinTokenChoiceBackground => 'Chip';

  @override
  String get skinTokenChoiceSelected => 'Chip seleccionado';

  @override
  String get skinTokenChoiceOnSelected => 'Etiqueta de chip seleccionado';

  @override
  String get skinTokenChoiceBorder => 'Borde de chip';

  @override
  String get skinTokenSelectionFill => 'Fila seleccionada';

  @override
  String get skinTokenSelectionOn => 'Texto e iconos de fila seleccionada';

  @override
  String get skinTokenOverlayMenu => 'Menús';

  @override
  String get skinTokenOverlayOnMenu => 'Texto de menú';

  @override
  String get skinTokenOverlayDialog => 'Diálogos';

  @override
  String get skinTokenOverlayOnDialog => 'Título del diálogo';

  @override
  String get skinTokenOverlaySheet => 'Hojas inferiores';

  @override
  String get skinTokenOverlayOnSheet => 'Texto de la hoja inferior';

  @override
  String get skinTokenOverlayScrim => 'Atenuación detrás de diálogos';

  @override
  String get skinTokenFloatingFab => 'Botón circular de añadir';

  @override
  String get skinTokenFloatingOnFab => 'Icono de botón circular de añadir';

  @override
  String get skinTokenFloatingToast => 'Píldora de mensaje';

  @override
  String get skinTokenFloatingOnToast => 'Texto de la píldora de mensaje';

  @override
  String get skinTokenFloatingTooltip => 'Información sobre herramientas';

  @override
  String get skinTokenFloatingOnTooltip =>
      'Texto de información sobre herramientas';

  @override
  String get skinTokenGroupAccent => 'Colores de énfasis';

  @override
  String get skinTokenGroupStatus => 'Estado y errores';

  @override
  String get skinTokenSurfacePanel => 'Paneles';

  @override
  String get skinTokenChromeBar => 'Barras y tiras de pestañas';

  @override
  String get skinTokenAccentPrimary => 'Énfasis';

  @override
  String get skinTokenAccentSecondary => 'Énfasis secundario';

  @override
  String get skinTokenAccentTertiary => 'Énfasis terciario';

  @override
  String get skinTokenAccentTertiaryContainer => 'Relleno de énfasis terciario';

  @override
  String get skinTokenAccentOnTertiaryContainer =>
      'Texto de relleno de énfasis terciario';

  @override
  String get skinTokenStatusDanger => 'Errores y eliminación';

  @override
  String get skinTokenStatusOnDanger => 'Texto sobre color de error';

  @override
  String get skinTokenStatusDangerContainer => 'Relleno de mensaje de error';

  @override
  String get skinTokenStatusOnDangerContainer => 'Texto de mensaje de error';

  @override
  String get skinTokenStatusInfo => 'Relleno de mensaje de información';

  @override
  String get skinTokenStatusOnInfo => 'Texto de mensaje de información';

  @override
  String get bookReaderOpenFailed => 'No se pudo abrir este libro';

  @override
  String get comicNoPages => 'No se encontraron imágenes en este cómic';

  @override
  String get comicPageLoadFailed => 'No se pudo cargar esta página';

  @override
  String get comicReadingDirectionRtl => 'Lectura de derecha a izquierda';

  @override
  String get comicReadingDirectionLtr => 'Lectura de izquierda a derecha';

  @override
  String get epubTextSize => 'Tamaño del texto';

  @override
  String get epubThemeOriginal => 'Original';

  @override
  String epubChapterFallbackTitle(int number) {
    return 'Capítulo $number';
  }

  @override
  String get bookReaderSettingsTitle => 'Ajustes del lector';

  @override
  String get bookReaderTextSection => 'Texto';

  @override
  String get bookReaderReadingModeTitle => 'Modo de lectura';

  @override
  String get bookReaderPageFlippingLabel => 'Pasar página';

  @override
  String get bookReaderColorModeLabel => 'Modo de color';

  @override
  String get bookReaderTextDirectionLabel => 'Dirección del texto';

  @override
  String get bookReaderTwoPageLandscapeLabel => 'Dos páginas en horizontal';

  @override
  String get bookReaderPageMarginsLabel => 'Márgenes de página';

  @override
  String get bookReaderFontFaceLabel => 'Tipografía';

  @override
  String get bookReaderFontPublisherDefault => 'Predeterminada de la editorial';

  @override
  String get bookReaderFontSerif => 'Serif';

  @override
  String get bookReaderFontSansSerif => 'Sans serif';

  @override
  String get bookReaderFontMonospace => 'Monoespaciada';

  @override
  String get bookReaderFontWeightLabel => 'Grosor de fuente';

  @override
  String get bookReaderLineSpacingLabel => 'Interlineado';

  @override
  String get bookReaderTextAlignmentLabel => 'Alineación del texto';

  @override
  String get bookReaderTextAlignLeft => 'Izquierda';

  @override
  String get bookReaderTextAlignJustified => 'Justificado';

  @override
  String get bookReaderTextAlignCenter => 'Centrado';

  @override
  String get bookReaderTextAlignRight => 'Derecha';

  @override
  String get comicReaderModeSinglePage => 'Página única';

  @override
  String get comicReaderModeTwoPageSpread => 'Doble página';

  @override
  String get vaultSyncBrowseAllButton => 'Explorar todos los elementos';

  @override
  String get vaultSyncExplorerTitle => 'Explorar ambos almacenamientos';

  @override
  String get vaultSyncExplorerEmptyTitle => 'Nada que mostrar';

  @override
  String get vaultSyncExplorerEmptyMessage =>
      'Ningún elemento de esta carpeta coincide con este filtro.';

  @override
  String get vaultSyncExplorerLoadFailedTitle => 'No se pudo leer esta carpeta';

  @override
  String get vaultSyncExplorerLoadFailedMessage =>
      'No se pudo listar uno de los dos almacenamientos. Asegúrate de que ambos estén desbloqueados y conectados, y reintenta.';

  @override
  String get vaultSyncFilterAll => 'Todos';

  @override
  String get vaultSyncFilterDifferences => 'Diferencias';

  @override
  String get vaultSyncFilterNewer => 'Copia más reciente';

  @override
  String get vaultSyncFilterConflicts => 'Necesita revisión';

  @override
  String get vaultSyncFilterDeletions => 'Eliminaciones';

  @override
  String get vaultSyncFilterNoMatchesMessage =>
      'Ningún elemento coincide con este filtro.';

  @override
  String get vaultSyncSortTooltip => 'Ordenar';

  @override
  String get vaultSyncSortPath => 'Ruta';

  @override
  String get vaultSyncSortSize => 'Más grandes primero';

  @override
  String get vaultSyncSortModified => 'Más recientes primero';

  @override
  String get vaultSyncSortStatus => 'Estado';

  @override
  String get vaultSyncStatusInSync => 'Sincronizado';

  @override
  String get vaultSyncStatusFolder => 'Carpeta';

  @override
  String vaultSyncDeletionsQueuedLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count eliminaciones',
      one: '1 eliminación',
    );
    return '$_temp0';
  }

  @override
  String vaultSyncConfirmDeletionsMessage(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '¿Eliminar $count elementos de forma permanente? No se puede deshacer.',
      one: '¿Eliminar 1 elemento de forma permanente? No se puede deshacer.',
    );
    return '$_temp0';
  }

  @override
  String get vaultSyncResultsStaleMessage =>
      'Los resultados pueden estar desactualizados tras eliminar. Vuelve a comparar para actualizarlos.';

  @override
  String vaultSyncSelectedCount(num count) {
    return '$count seleccionados';
  }

  @override
  String vaultSyncOpenCopyAction(String side) {
    return 'Abrir copia en $side';
  }

  @override
  String get vaultSyncOpenFolderAction => 'Abrir carpeta';

  @override
  String get vaultSyncShowInFolderAction => 'Mostrar en la carpeta';

  @override
  String get vaultSyncDeleteFromBothAction =>
      'Eliminar de ambos almacenamientos';

  @override
  String vaultSyncDeleteBothSidesLabel(String left, String right) {
    return '$left y $right';
  }

  @override
  String vaultSyncDeleteConfirmMessage(String where) {
    return 'Elimina de forma permanente estos elementos de $where, incluido el contenido de las carpetas. No se puede deshacer.';
  }

  @override
  String vaultSyncDeleteDoneMessage(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementos eliminados',
      one: '1 elemento eliminado',
    );
    return '$_temp0';
  }

  @override
  String vaultSyncDeletePartialMessage(int deleted, int failed) {
    return 'Se eliminaron $deleted, pero no se pudieron eliminar $failed';
  }

  @override
  String get vaultSyncCopyDoneMessage => 'Copiado';

  @override
  String get vaultSyncCopyFailedMessage =>
      'No se pudieron copiar algunos elementos. Consulta la lista de transferencias para ver los detalles.';

  @override
  String vaultSyncOpenFailedMessage(String name) {
    return 'No se pudo abrir $name';
  }

  @override
  String get vaultSyncDetailsNotOnThisSide => 'No está en este almacenamiento';

  @override
  String get vaultSyncDetailsFolder => 'Carpeta';

  @override
  String vaultSyncStatusNewerIn(String storage) {
    return 'Más reciente en $storage';
  }

  @override
  String vaultSyncBadgeOnlyIn(int count, String storage) {
    return '$count solo en $storage';
  }

  @override
  String vaultSyncBadgeNewerIn(int count, String storage) {
    return '$count más recientes en $storage';
  }

  @override
  String vaultSyncFolderOnlyInDetail(String storage) {
    return 'Carpeta — solo en $storage';
  }

  @override
  String get vaultSyncDirectionOneWay => 'Copia unidireccional';

  @override
  String get vaultSyncDirectionOneWaySubtitle =>
      'Copia archivos nuevos y actualizados en la dirección indicada; el origen no se modifica.';

  @override
  String get vaultSyncDirectionMirror => 'Sincronización espejo';

  @override
  String get vaultSyncDirectionMirrorSubtitle =>
      'Reemplaza el destino con una copia exacta; se eliminan los elementos que solo están allí.';

  @override
  String vaultSyncActionCopyTo(String storage) {
    return 'Copiar → $storage';
  }

  @override
  String vaultSyncCopyNowToAction(String storage) {
    return 'Copiar a $storage ahora';
  }

  @override
  String vaultSyncDeleteFromAction(String storage) {
    return 'Eliminar de $storage';
  }

  @override
  String vaultSyncPlanDeleteFrom(String storage) {
    return 'Eliminar de $storage al sincronizar';
  }

  @override
  String vaultSyncFilterOnlyIn(String storage) {
    return 'Solo en $storage';
  }

  @override
  String get vaultSyncChooseFirstStorage => 'Elige el primer almacenamiento';

  @override
  String get vaultSyncChooseSecondStorage => 'Elige el segundo almacenamiento';

  @override
  String get vaultSyncChangeButton => 'Cambiar';

  @override
  String get vaultSyncChooseButton => 'Elegir';

  @override
  String get vaultSyncChooseStorageTitle => 'Elige un almacenamiento';

  @override
  String get vaultSyncChooseStorageHint =>
      'Elige primero un almacenamiento y luego la carpeta que quieras comparar.';

  @override
  String get vaultSyncCurrentStorageBadge => 'Actual';

  @override
  String vaultSyncPickFolderTitle(String storage) {
    return 'Carpeta en $storage';
  }

  @override
  String get vaultSyncDirectionSectionTitle => 'Dirección';

  @override
  String get vaultSyncDirectionMirrorWarning => 'Elimina archivos';

  @override
  String get vaultSyncDirectionSourceLabel => 'Origen';

  @override
  String get vaultSyncDirectionTargetLabel => 'Destino';

  @override
  String get vaultSyncDirectionSwapButton => 'Intercambiar';

  @override
  String get vaultSyncDirectionRecommendedLabel => 'Recomendado';

  @override
  String get categoriesSectionTitle => 'Categorías';

  @override
  String get categoryShortcutsTitle => 'Accesos directos de categorías';

  @override
  String get categoryShortcutsEnable =>
      'Mostrar accesos directos de categorías';

  @override
  String get categoryShortcutsEnableSubtitle =>
      'Imágenes, videos, audios y documentos de todos tus almacenamientos, en el menú lateral';

  @override
  String get categoryShortcutsRestore =>
      'Restaurar accesos directos predeterminados';

  @override
  String get categorySourceAll => 'Todos los almacenamientos';

  @override
  String get categorySourceTooltip => 'Elegir origen';

  @override
  String get categoryFolderStructure =>
      'Mostrar estructura de carpetas original';

  @override
  String categoryScanning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Escaneando… $count carpetas revisadas',
      one: 'Escaneando… 1 carpeta revisada',
    );
    return '$_temp0';
  }

  @override
  String get categoryEmpty => 'No se encontró nada en esta categoría';

  @override
  String get categoryNoVaultsUnlocked => 'Ninguna bóveda está desbloqueada';

  @override
  String get categoryScanLimitReached =>
      'Los resultados pueden estar incompletos: la búsqueda se detuvo en su límite.';

  @override
  String get categoryShareOneSource =>
      'Elige archivos de un solo almacenamiento a la vez para compartirlos.';

  @override
  String categoryClipboardReady(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivos listos para pegar',
      one: '1 archivo listo para pegar',
    );
    return '$_temp0 — abre una carpeta para pegar';
  }

  @override
  String get categoryIndexInVaultsTitle =>
      'Guardar índice de categorías en las bóvedas';

  @override
  String get categoryIndexInVaultsSubtitle =>
      'Se guarda cifrado en la carpeta de configuración de cada bóveda al abrir una categoría, para que los archivos aparezcan al instante la próxima vez. No se guarda nada en tu teléfono.';

  @override
  String get categoryIndexClear => 'Borrar índices de categorías';

  @override
  String get categoryIndexClearSubtitle =>
      'Elimina el índice de cada bóveda desbloqueada';

  @override
  String get categoryIndexCleared => 'Índices de categorías borrados';

  @override
  String get lockFlushRefusedTitle => 'No se pudo escribir en el dispositivo';

  @override
  String lockFlushRefusedMessage(String name) {
    return '$name no se bloqueó porque el dispositivo no aceptó los últimos cambios. Siguen esperando en la app. Comprueba la conexión y reintenta, o bloquea de todos modos y descártalos.';
  }

  @override
  String get lockAnywayButton => 'Bloquear de todos modos';

  @override
  String vaultListingHiddenEntryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementos no se muestran',
      one: '1 elemento no se muestra',
      zero: 'No se muestra ningún elemento',
    );
    return '$_temp0';
  }

  @override
  String get vaultListingDetails => 'Detalles';

  @override
  String get vaultListingSymbolicLinksTitle => 'Accesos directos';

  @override
  String get vaultListingSymbolicLinksNote =>
      'Los accesos directos abren su destino al tocarlos. Los destinos relativos permanecen dentro de esta bóveda; los absolutos o rotos no se pueden abrir.';

  @override
  String get vaultListingHiddenEntriesTitle => 'Elementos no mostrados';

  @override
  String get vaultListingHiddenEntriesBody =>
      'Estos elementos existen en la bóveda, pero no se pudieron enumerar. Lo más habitual es que una aplicación de sincronización haya creado copias en conflicto (por ejemplo, «name (1)») o que una carga aún no haya terminado. Puedes resolver las copias en conflicto con Cryptomator en un ordenador. Aquí no se ha cambiado ni eliminado nada.';

  @override
  String get vaultListingTargetUnreadable => '(no se puede leer el destino)';

  @override
  String get vaultListingLinkTargetCopied => 'Destino del enlace copiado';

  @override
  String get galleryFilterTooltip => 'Filtrar';

  @override
  String get galleryFilterMenuOpen => 'Filtrar…';

  @override
  String get galleryFilterClearAll => 'Quitar filtros';

  @override
  String get galleryFilterClear => 'Borrar';

  @override
  String get galleryFilterMatchAny => 'Cualquiera';

  @override
  String get galleryFilterMatchAll => 'Todas';

  @override
  String get galleryFoldersMenu => 'Carpetas de la galería';

  @override
  String get galleryFoldersHint =>
      'Elige qué carpetas analiza la galería (subcarpetas incluidas). Si no eliges ninguna, se analiza todo el almacenamiento.';

  @override
  String galleryFilterShownOfTotal(int shown, int total) {
    return '$shown de $total mostrados';
  }

  @override
  String galleryFilterTotal(int count) {
    return 'Total: $count';
  }

  @override
  String galleryFilterIndexing(int done, int total) {
    return 'Leyendo detalles de las fotos: $done de $total. Las etiquetas, los lugares y las cámaras aparecen a medida que avanza.';
  }

  @override
  String get galleryFilterSearchHint =>
      'Buscar etiquetas, lugares, cámaras, carpetas…';

  @override
  String get galleryFilterTapHint =>
      'Toca para mostrar solo esto; mantén pulsado para ocultar.';

  @override
  String get galleryFilterGroupBy => 'Agrupar por';

  @override
  String galleryFilterShowAll(int count) {
    return 'Todos ($count)';
  }

  @override
  String get galleryFilterShowFewer => 'Menos';

  @override
  String get galleryGroupNone => 'Ninguno';

  @override
  String get galleryGroupDay => 'Día';

  @override
  String get galleryGroupMonth => 'Mes';

  @override
  String get galleryGroupYear => 'Año';

  @override
  String get galleryGroupFolder => 'Carpeta';

  @override
  String get galleryGroupType => 'Tipo';

  @override
  String get galleryGroupPlace => 'Lugar';

  @override
  String get galleryGroupCamera => 'Cámara';

  @override
  String get galleryFilterSectionType => 'Tipo';

  @override
  String get galleryFilterSectionTags => 'Etiquetas';

  @override
  String get galleryFilterSectionPlaces => 'Lugares';

  @override
  String get galleryFilterSectionCameras => 'Cámaras';

  @override
  String get galleryFilterSectionRating => 'Valoración';

  @override
  String get galleryFilterSectionSize => 'Tamaño de archivo';

  @override
  String get galleryFilterSectionFolders => 'Carpetas';

  @override
  String get galleryFilterSectionMissing => 'Faltantes';

  @override
  String get galleryTypePhotos => 'Fotos';

  @override
  String get galleryTypeVideos => 'Vídeos';

  @override
  String get galleryTypeAnimated => 'Animados';

  @override
  String get galleryOrientationLandscape => 'Horizontal';

  @override
  String get galleryOrientationPortrait => 'Vertical';

  @override
  String get galleryOrientationSquare => 'Cuadrada';

  @override
  String get gallerySizeSmall => 'Menos de 1 MB';

  @override
  String get gallerySizeMedium => '1 – 10 MB';

  @override
  String get gallerySizeLarge => 'Más de 10 MB';

  @override
  String get galleryMissingLocation => 'Sin ubicación';

  @override
  String get galleryMissingTags => 'Sin etiquetas';

  @override
  String get galleryMissingCamera => 'Sin datos de cámara';

  @override
  String get galleryMissingDateTaken => 'Sin fecha de captura';

  @override
  String galleryPlaceHintCity(int km) {
    return 'Ciudad más cercana, a menos de $km km';
  }

  @override
  String galleryPlaceHintCoordinates(int km) {
    return 'Ninguna ciudad a menos de $km km: agrupado por coordenadas';
  }

  @override
  String get cryptomatorBackupKeyFilesTitle =>
      'Copia de seguridad de los archivos de clave al desbloquear';

  @override
  String get cryptomatorBackupKeyFilesSubtitle =>
      'Guarda una copia de masterkey.cryptomator y vault.cryptomator junto a los originales, como Cryptomator en el ordenador. Se aplica desde el próximo desbloqueo. Las sesiones de solo lectura nunca escriben.';

  @override
  String get cryptomatorUpgradeTitle => 'Actualizar el formato de la bóveda';

  @override
  String get cryptomatorUpgradeSubtitle =>
      'Esta bóveda usa el formato 7, más antiguo.';

  @override
  String get cryptomatorUpgradeLockFirst =>
      'Bloquea la bóveda para actualizarla';

  @override
  String get cryptomatorUpgradeWarning =>
      'Al actualizar, esta bóveda pasa al formato 8. No se puede deshacer, y las versiones de Cryptomator anteriores a la 1.6 ya no podrán abrir la bóveda.\n\nSe conserva una copia del archivo de clave actual como masterkey.cryptomator.<id>.bkup. Si otra aplicación sincroniza esta bóveda, deja que termine de sincronizar antes.';

  @override
  String get cryptomatorUpgradeConfirm => 'Entiendo que no se puede deshacer';

  @override
  String get cryptomatorUpgradeAction => 'Actualizar';

  @override
  String get cryptomatorUpgradedMessage => 'Bóveda actualizada al formato 8';

  @override
  String get cryptomatorUpgradeUnlockedError => 'Bloquea primero la bóveda';

  @override
  String get cryptomatorConfigMissingWarning =>
      'Falta vault.cryptomator. Si otra app sincroniza esta bóveda, espera a que termine y reintenta. No actualices.';

  @override
  String get cryptomatorUpgradeFailedMessage =>
      'No se pudo actualizar la bóveda';

  @override
  String get newSymbolicLinkTitle => 'Nuevo enlace simbólico';

  @override
  String get symbolicLinkNameHint => 'Nombre del enlace';

  @override
  String get symbolicLinkTargetHint => 'Apunta a';

  @override
  String get symbolicLinkTargetHelper =>
      'Se guarda tal como se escribe. Los destinos relativos se resuelven dentro de esta bóveda al abrirlos; los absolutos no se siguen.';

  @override
  String get symbolicLinkTargetTooLong =>
      'El destino es demasiado largo (máximo 32 767 bytes)';

  @override
  String get symbolicLinkTargetInvalid =>
      'El destino no puede contener un carácter nulo';

  @override
  String get symbolicLinkNameTaken =>
      'Ya existe un archivo, una carpeta o un enlace con este nombre';

  @override
  String get deleteSymbolicLinkTitle => '¿Eliminar el enlace simbólico?';

  @override
  String deleteSymbolicLinkMessage(String name) {
    return '¿Eliminar el enlace \"$name\"? Solo se elimina el enlace, no aquello a lo que apunta.';
  }

  @override
  String get symbolicLinkRenameTitle => 'Renombrar enlace simbólico';

  @override
  String get symbolicLinkBrowseTarget => 'Explorar bóveda';

  @override
  String get symbolicLinkSelectTargetTitle =>
      'Elegir destino del acceso directo';

  @override
  String get symbolicLinkSelectThisFolder => 'Seleccionar esta carpeta';

  @override
  String get symbolicLinkPickerLoadError => 'No se pudo cargar esta carpeta';

  @override
  String get shortcutBadge => 'Acceso directo';

  @override
  String get emptyFolder => 'Esta carpeta está vacía';

  @override
  String get symbolicLinkTargetHelperRelative =>
      'Usa una ruta relativa dentro de este contenedor. El destino puede no existir; renombrar o eliminar el enlace no lo cambia.';

  @override
  String get symbolicLinkTargetOutsideVault =>
      'El destino debe ser una ruta relativa que permanezca dentro de este contenedor.';

  @override
  String get symbolicLinkPickerUnresolvable =>
      'No se puede crear un destino relativo desde aquí. Escribe el destino manualmente.';

  @override
  String get editMetadataAction => 'Editar metadatos';

  @override
  String get editTagsAction => 'Editar etiquetas';

  @override
  String get editDateTimeAction => 'Editar fecha y hora';

  @override
  String get removeMetadataAction => 'Eliminar metadatos';

  @override
  String get metadataFormatsNote =>
      'Las etiquetas, fechas y eliminaciones se escriben en imágenes JPEG, PNG y WebP, y las fechas en HEIC. Los demás archivos solo reciben una nueva fecha de modificación.';

  @override
  String get metadataReadOnlyMessage => 'Esta bóveda es de solo lectura';

  @override
  String get tagsAddHint => 'Añade etiquetas separadas por comas';

  @override
  String get tagsNoneYet => 'Aún no hay etiquetas';

  @override
  String get dateModeSet => 'Establecer';

  @override
  String get dateModeShift => 'Desplazar';

  @override
  String get dateModeFromModified => 'Desde la fecha de modificación';

  @override
  String get dateModeFromName => 'Desde el nombre del archivo';

  @override
  String get dateShiftLater => 'Más tarde';

  @override
  String get dateShiftEarlier => 'Antes';

  @override
  String get dateDaysLabel => 'Días';

  @override
  String get dateHoursLabel => 'Horas';

  @override
  String get dateMinutesLabel => 'Minutos';

  @override
  String get dateAlsoSetModified =>
      'Establecer también la fecha de modificación del archivo';

  @override
  String dateFromNameMatches(int matched, int total) {
    return '$matched de $total nombres de archivo contienen una fecha';
  }

  @override
  String get stripExifLabel => 'Exif (cámara, fecha, ubicación)';

  @override
  String get stripXmpLabel => 'XMP (etiquetas, valoración, datos de edición)';

  @override
  String get stripIptcLabel => 'IPTC / Photoshop (pies de foto, créditos)';

  @override
  String get stripCommentsLabel => 'Comentarios';

  @override
  String get stripIccLabel => 'Perfil de color (puede cambiar los colores)';

  @override
  String get stripKeepOrientationLabel => 'Mantener la orientación';

  @override
  String get stripKeepOrientationDesc =>
      'Sin ella, las fotos tomadas de lado pueden verse giradas';

  @override
  String get stripWarning =>
      'Esto reescribe los archivos y no se puede deshacer.';

  @override
  String metadataProgress(int done, int total) {
    return 'Actualizando $done de $total';
  }

  @override
  String metadataResultUpdated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivos actualizados',
      one: '1 archivo actualizado',
    );
    return '$_temp0';
  }

  @override
  String get metadataResultUnchanged => 'Nada que cambiar';

  @override
  String metadataResultSkipped(int count) {
    return '$count omitidos (no compatibles)';
  }

  @override
  String metadataResultFailed(int count) {
    return '$count fallidos';
  }

  @override
  String get showNoMediaFoldersLabel => 'Mostrar carpetas .nomedia';

  @override
  String get showNoMediaFoldersDesc =>
      'Incluye las carpetas marcadas con .nomedia, que las apps de galería suelen omitir';

  @override
  String get motionPhotoCopyNote =>
      'La copia editada es una imagen fija. El archivo original, sus metadatos EXIF y cualquier vídeo incrustado no cambian.';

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
      'Elimina los detalles de fotos guardados. El índice se reconstruye al explorar.';

  @override
  String get galleryMetadataIndexClearedMessage =>
      'Gallery metadata index cleared.';

  @override
  String get musicIndexClearAction => 'Clear saved music index';

  @override
  String get musicIndexClearConfirmTitle => 'Clear saved music index?';

  @override
  String get musicIndexClearConfirmMessage =>
      'Elimina los detalles de pistas guardados. El Modo de música reconstruye el índice la próxima vez que se abra.';

  @override
  String get musicIndexClearedMessage => 'Music index cleared.';

  @override
  String get clearSavedIndexButton => 'Clear index';

  @override
  String get appIndexClearedUnlockMessage =>
      'Copia del almacenamiento de la app borrada. Abre la bóveda con acceso de escritura para borrar la copia del índice que contiene.';

  @override
  String get savedIndexClearFailedMessage =>
      'Could not clear all saved index data.';

  @override
  String get libraryStorageReadOnly =>
      'Vault is read-only; the music index is not saved.';

  @override
  String get clearLocalStorageThumbnailCacheMessage =>
      'Elimina las miniaturas en caché de Almacenamiento local. Se regeneran al explorar los archivos multimedia.';

  @override
  String vcToolsDetectedFormat(String format) {
    return 'Formato detectado: $format';
  }

  @override
  String get vcToolsUnencryptedDetected =>
      'Parece que no está cifrado; esta herramienta necesita un contenedor cifrado';

  @override
  String get vcToolsAssumingVeraCrypt =>
      'No se detectó automáticamente; se supondrá que es VeraCrypt';

  @override
  String get vcToolsManualFormat => 'Establecer manualmente';

  @override
  String get vcToolsExpandInsufficientSpaceForSize =>
      'No hay suficiente espacio libre en el dispositivo para este tamaño.';

  @override
  String vcToolsNewSizePreview(String size) {
    return 'Nuevo tamaño: $size';
  }

  @override
  String vcToolsNewSizePreviewWithAdded(String size, String added) {
    return 'Nuevo tamaño: $size (+$added)';
  }

  @override
  String get vcToolsFileSize => 'Tamaño del archivo';

  @override
  String get vcToolsCurrentSize => 'Tamaño actual';

  @override
  String vcToolsFreeOnDevice(String size) {
    return 'Espacio libre en el dispositivo: $size';
  }

  @override
  String get vcToolsSetExactTotalInstead => 'Establecer el tamaño total exacto';

  @override
  String get vcToolsBitLockerDiskImageSizeHint =>
      'Para una imagen de disco (VHD/VHDX), introduce el nuevo tamaño total del disco virtual, no el tamaño del archivo.';

  @override
  String get vcToolsNewTotalSize => 'Nuevo tamaño total';

  @override
  String get vcToolsAddSize => 'Añadir';

  @override
  String vcToolsQuickAddGiB(String amount) {
    return '+$amount GiB';
  }

  @override
  String get vcToolsDoubleSize => 'Duplicar';

  @override
  String get vcToolsSizeMustExceedCurrent =>
      'El nuevo tamaño debe ser mayor que el tamaño actual.';

  @override
  String get vcToolsInsufficientFreeSpace =>
      'No hay suficiente espacio libre en el dispositivo.';

  @override
  String get vcToolsContainerSectionHeader => 'Contenedor';

  @override
  String get vcToolsCredentialsSectionHeader => 'Credenciales';

  @override
  String get vcToolsVolumeOptionsSectionHeader => 'Opciones del volumen';

  @override
  String get vcToolsDetectingFormat => 'Detectando…';

  @override
  String get indexesAndThumbnailsTitle => 'Índices y miniaturas';

  @override
  String get resetFileManagerSettingsTitle =>
      '¿Restablecer los ajustes del administrador de archivos?';

  @override
  String get resetFileManagerSettingsMessage =>
      'Restablece todas las opciones de esta pantalla a sus valores predeterminados, incluidas pestañas, diseño, barra de herramientas, cuadrícula, miniaturas, visor y tema. Los archivos, marcadores y opciones por carpeta no cambian.';

  @override
  String get dropImportOverlayLabel => 'Suelta para importar en esta carpeta';

  @override
  String dropImportSkippedItems(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'No se pueden importar $count elementos soltados',
      one: 'No se puede importar 1 elemento soltado',
    );
    return '$_temp0';
  }

  @override
  String get dropVaultOverlayLabel =>
      'Suelta un contenedor o una carpeta de bóveda para añadirlo';

  @override
  String get dropVaultUnsupported =>
      'Suelta archivos de contenedor o una sola carpeta de bóveda.';

  @override
  String get pathFieldHint => 'Escribe una ruta';

  @override
  String get editPathTooltip => 'Editar ruta';

  @override
  String get goToPathTooltip => 'Ir';

  @override
  String get pathOutsideStorage => 'Esa ruta está fuera de este almacenamiento';

  @override
  String pathNotFound(String path) {
    return 'Ruta no encontrada: $path';
  }

  @override
  String get browserTabOpenInNewWindow => 'Abrir en una ventana nueva';

  @override
  String get storageLocationLabel => 'Ubicación de almacenamiento';

  @override
  String get storageLocationPicked => 'Elegir ubicación';

  @override
  String get storageLocationAppStorage => 'Almacenamiento de la app';

  @override
  String get appStorageCreateNote =>
      'Se guarda en el almacenamiento privado de la app, al que solo ella puede acceder. Desinstalar la app o borrar sus datos lo elimina, así que haz copia de seguridad de lo importante.';

  @override
  String get vaultNameLabel => 'Nombre de la bóveda';

  @override
  String get vaultNameRequired => 'El nombre de la bóveda es obligatorio';

  @override
  String get moveToAppStorageTile => 'Mover al almacenamiento de la app';

  @override
  String get moveToAppStorageSubtitle =>
      'Mantén esta bóveda dentro del almacenamiento privado de la app';

  @override
  String get moveOutOfAppStorageTile => 'Sacar del almacenamiento de la app';

  @override
  String get moveOutOfAppStorageSubtitle =>
      'Guarda esta bóveda en una ubicación que elijas';

  @override
  String get relocateSaveChangesFirst =>
      'Guarda o descarta tus cambios antes de mover la bóveda.';

  @override
  String get relocateToAppStorageTitle => '¿Mover al almacenamiento de la app?';

  @override
  String get relocateToAppStorageBody =>
      'La bóveda se copia al almacenamiento privado de la app y se verifica byte a byte antes de nada. Tu contraseña guardada y los ajustes se trasladan con ella.';

  @override
  String get relocateFromAppStorageTitle =>
      '¿Sacar del almacenamiento de la app?';

  @override
  String get relocateFromAppStorageBody =>
      'Tú eliges dónde guardar la bóveda. Se copia allí y se verifica byte a byte antes de nada. Tu contraseña guardada y los ajustes se trasladan con ella.';

  @override
  String get appStorageRiskNote =>
      'Las bóvedas en el almacenamiento de la app se eliminan si desinstalas la app, borras sus datos o ejecutas el borrado de emergencia. Haz copia de seguridad de lo importante.';

  @override
  String get relocateDeleteOriginal =>
      'Eliminar el original cuando se verifique la copia';

  @override
  String get relocatePhaseCopying => 'Copiando y comprobando la bóveda…';

  @override
  String get relocatePhaseSwitching => 'Cambiando a la nueva ubicación…';

  @override
  String get relocatePhaseFinishing => 'Terminando…';

  @override
  String get relocatedToAppStorage =>
      'Bóveda movida al almacenamiento de la app.';

  @override
  String get relocatedFromAppStorage =>
      'Bóveda sacada del almacenamiento de la app.';

  @override
  String get relocateNoteBiometricsDropped =>
      'No se pudo trasladar el desbloqueo biométrico. Desbloquea con la contraseña y vuelve a configurar la biometría.';

  @override
  String get relocateNoteAutomationReset =>
      'Se restableció el acceso de automatización de esta bóveda. Actívalo de nuevo en sus ajustes de automatización.';

  @override
  String get relocateNoteOriginalLeftBehind =>
      'No se pudo eliminar el original y sigue en su ubicación anterior. Puedes eliminarlo tú mismo.';

  @override
  String get relocateErrorUnlocked => 'Bloquea la bóveda antes de moverla.';

  @override
  String get relocateErrorUnsupported =>
      'Este tipo de bóveda no se puede mover.';

  @override
  String get relocateErrorSplit =>
      'Los contenedores divididos no se pueden mover. Une primero las partes.';

  @override
  String get relocateErrorNotVaultFolder =>
      'Esta carpeta no contiene el archivo de configuración de una bóveda.';

  @override
  String get relocateErrorVerifyFailed =>
      'La copia no coincidía con el original y se descartó. No se cambió nada.';

  @override
  String get relocateErrorSwitchFailed =>
      'Se hizo la copia, pero la app no pudo cambiar a ella, así que se eliminó. No se cambió nada.';

  @override
  String relocateErrorGeneric(String details) {
    return 'No se pudo mover la bóveda. $details';
  }

  @override
  String get deleteAppStorageVaultTitle => '¿Eliminar esta bóveda?';

  @override
  String deleteAppStorageVaultBody(String name) {
    return '\"$name\" está dentro de la app, así que quitarla la elimina de forma permanente. No existe otra copia salvo que hayas hecho una de seguridad.';
  }

  @override
  String get deleteAppStorageVaultMoveOut => 'Sacarla en su lugar';

  @override
  String get deleteAppStorageVaultFailed => 'No se pudo eliminar la bóveda.';

  @override
  String get dateModeToModified => 'Modificación desde la fecha de captura';

  @override
  String get dateToModifiedNote =>
      'Establece la fecha de modificación de cada archivo con su fecha de captura. Los archivos sin ella se omiten. Los archivos en sí no cambian.';

  @override
  String get dashboardColumnFree => 'Espacio libre';

  @override
  String get dashboardColumnUsage => 'Uso';

  @override
  String get newTabBehaviorLabel => 'Al abrir una pestaña nueva';

  @override
  String get newTabBehaviorDuplicate => 'Duplicar la pestaña actual';

  @override
  String get newTabBehaviorDuplicateDesc =>
      'Abre una copia de la pestaña activa en el mismo lugar.';

  @override
  String get newTabBehaviorPrompt => 'Preguntar dónde abrir';

  @override
  String get newTabBehaviorPromptDesc =>
      'Muestra una lista de lugares disponibles para elegir.';

  @override
  String get newTabBehaviorSpecificStorage => 'Abrir una ubicación concreta';

  @override
  String get newTabBehaviorSpecificStorageDesc =>
      'Abre siempre la ubicación elegida abajo. Si no se puede abrir, se te pregunta.';

  @override
  String get newTabStorageLabel => 'Ubicación de las pestañas nuevas';

  @override
  String get newTabStorageUnavailable => 'Ubicación no disponible';

  @override
  String get containerOpenedReadOnlyNoWriteAccess =>
      'Abierto en solo lectura porque Android solo concedió acceso de lectura a este archivo.';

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
      'Algunas unidades aparecen en la lista pero no se pueden abrir. Leer un disco directamente requiere root o el grupo \"disk\" en Linux, o derechos de administrador en Windows.';

  @override
  String get driveInUseLabel => 'Mounted by the system';

  @override
  String get driveSystemLabel => 'System drive';

  @override
  String fileOpWinPercentComplete(int percent) {
    return '$percent% completado';
  }

  @override
  String fileOpWinFromTo(
    String verb,
    String items,
    String source,
    String destination,
  ) {
    return '$verb $items de $source a $destination';
  }

  @override
  String fileOpWinFrom(String verb, String items, String source) {
    return '$verb $items de $source';
  }

  @override
  String fileOpWinTo(String verb, String items, String destination) {
    return '$verb $items a $destination';
  }

  @override
  String fileOpWinSpeed(String speed) {
    return 'Velocidad: $speed/s';
  }

  @override
  String fileOpWinTimeRemaining(String time) {
    return 'Tiempo restante: $time';
  }

  @override
  String fileOpWinItemsRemaining(int count, String size) {
    return 'Elementos restantes: $count ($size)';
  }

  @override
  String fileOpWinItemsRemainingNoSize(int count) {
    return 'Elementos restantes: $count';
  }

  @override
  String get drawerArrangeTitle => 'Ordenar el menú lateral';

  @override
  String get drawerArrangeRestore => 'Restaurar orden predeterminado';

  @override
  String get drawerArrangeSettingsSubtitle =>
      'Elige el orden de las bóvedas, los marcadores, el almacenamiento y las categorías';

  @override
  String get backgroundRecordingVideoLabel => 'Grabando vídeo';

  @override
  String get backgroundRecordingAudioLabel => 'Grabando audio';

  @override
  String get backgroundRecordingMinimizeTooltip =>
      'Seguir grabando en segundo plano';

  @override
  String get backgroundRecordingReturnLabel => 'Volver a la grabadora';

  @override
  String get backgroundRecordingBusyMessage =>
      'Ya hay una grabación en curso. Debe detenerse antes de iniciar otra.';

  @override
  String get homeTitle => 'Home';

  @override
  String get homeArrangeTitle => 'Personalizar inicio';

  @override
  String get homeArrangeSettingsSubtitle =>
      'Mostrar, ocultar y reordenar las secciones de la página de inicio';

  @override
  String get homeArrangeRestore => 'Restaurar valores predeterminados';

  @override
  String get homeAllSectionsHiddenTitle => 'No hay nada que mostrar en inicio';

  @override
  String get homeAllSectionsHiddenMessage =>
      'Todas las secciones están ocultas. Personaliza inicio aquí o mantén pulsado Inicio en el menú lateral.';

  @override
  String get homeBookmarksEmptyMessage => 'Aún no hay marcadores';

  @override
  String get pdfViewerSecureSandboxFailed =>
      'No se pudo cargar el PDF en el entorno aislado seguro. No se puede mostrar el documento.';

  @override
  String get pdfViewerRendererCrashed =>
      'El renderizador de PDF se detuvo inesperadamente al procesar este documento. Se cerró el documento para proteger su bóveda.';

  @override
  String get quickCaptureSaveTargetTitle => '¿Dónde desea guardarlo?';

  @override
  String get quickCaptureSaveTargetVaultTitle => 'Bóveda';

  @override
  String get quickCaptureSaveTargetVaultSubtitle =>
      'Desbloquee una bóveda y guarde en ella.';

  @override
  String get quickCaptureSaveTargetAppStorageTitle =>
      'Almacenamiento de la app';

  @override
  String get quickCaptureSaveTargetAppStorageSubtitle =>
      'No requiere desbloqueo. Permanece cifrado dentro de la app hasta que lo mueva a una bóveda.';

  @override
  String get quickCaptureSaveTargetDeviceTitle => 'Carpeta del dispositivo';

  @override
  String quickCaptureSaveTargetDeviceSubtitle(String folder) {
    return 'Se guarda como un archivo normal sin cifrar en $folder. Otras apps y cualquiera que tenga el teléfono pueden verlo.';
  }

  @override
  String get quickCaptureSaveTargetDeviceUnusable =>
      'La carpeta elegida ya no se puede usar. Vuelva a elegirla en los ajustes de Captura rápida.';

  @override
  String get quickCaptureSavedToAppStorageToast =>
      'Guardado en el almacenamiento de la app. Muévalo a una bóveda cuando tenga tiempo.';

  @override
  String quickCaptureSavedToDeviceToast(String folder) {
    return 'Guardado en $folder';
  }

  @override
  String get quickCaptureSaveWithoutUnlockSection => 'Guardar sin desbloquear';

  @override
  String get quickCaptureInboxToggleTitle => 'Ofrecer almacenamiento de la app';

  @override
  String get quickCaptureInboxToggleSubtitle =>
      'Mantiene las capturas cifradas dentro de la app hasta que tenga tiempo de moverlas a una bóveda.';

  @override
  String get quickCaptureDeviceToggleTitle =>
      'Ofrecer una carpeta del dispositivo';

  @override
  String get quickCaptureDeviceToggleSubtitle =>
      'Guarda archivos sin cifrar que otras apps pueden ver. Solo para capturas que no le importe dejar sin protección.';

  @override
  String get quickCaptureDeviceFolderNotChosen => 'Ninguna carpeta elegida';

  @override
  String get quickCaptureDeviceFolderUnusable =>
      'No disponible. Vuelva a elegir la carpeta.';

  @override
  String get quickCaptureInboxEntryTitle => 'Capturas en espera';

  @override
  String get quickCaptureInboxEntryEmpty => 'No hay nada en espera';

  @override
  String quickCaptureInboxEntryCount(int count) {
    return 'Pendientes de mover a una bóveda: $count';
  }

  @override
  String get captureInboxIntro =>
      'Se guardaron sin desbloquear una bóveda. Permanecen cifradas dentro de la app hasta que las mueva a una bóveda.';

  @override
  String get captureInboxEmpty => 'No hay capturas en espera.';

  @override
  String get captureInboxMoveAll => 'Mover todo a una bóveda';

  @override
  String get captureInboxMoveOne => 'Mover a una bóveda';

  @override
  String get captureInboxPhoto => 'Foto';

  @override
  String get captureInboxUnreadableTitle => 'No se puede abrir';

  @override
  String get captureInboxUnreadableHint =>
      'Su clave ya no existe, así que solo se puede eliminar.';

  @override
  String get captureInboxDeleteTitle => '¿Eliminar esta captura?';

  @override
  String get captureInboxDeleteBody =>
      'Se borrará de forma permanente. No se puede deshacer.';

  @override
  String captureInboxMovedToast(String vault) {
    return 'Movido a $vault';
  }

  @override
  String get captureInboxMoveFailed =>
      'No se pudieron mover todas las capturas. Las restantes siguen aquí.';

  @override
  String get animatedThumbnailsLabel => 'Miniaturas animadas';

  @override
  String get animatedThumbnailsOffOption => 'Desactivado';

  @override
  String get animatedThumbnailsGifsOption => 'GIF';

  @override
  String get animatedThumbnailsGifsAndVideosOption => 'GIF y videos';

  @override
  String get quickCaptureDefaultTargetTitle => 'Al guardar';

  @override
  String get quickCaptureDefaultTargetAskTitle => 'Preguntar cada vez';

  @override
  String get quickCaptureDefaultTargetLastTitle => 'Igual que la última vez';

  @override
  String get quickCaptureDefaultTargetHint =>
      'Mantenga pulsado el botón ✓ para elegir otro lugar solo para una captura.';

  @override
  String get quickCaptureStashToggleTitle =>
      'Guardar en el almacenamiento de la app justo después de cada toma';

  @override
  String get quickCaptureStashToggleSubtitle =>
      'Sin revisión y sin preguntas: cada foto o vídeo terminado se guarda cifrado en el almacenamiento de la app al instante, para que pueda seguir disparando. Requiere el almacenamiento de la app.';

  @override
  String get quickCaptureStashSavedToast =>
      'Guardado en el almacenamiento de la app';

  @override
  String get actionVerifyHash => 'Verificar hash';

  @override
  String get actionAnalyzeDirectory => 'Analizar carpeta';

  @override
  String get fileOpDiskFullKept =>
      'Disco lleno — se conservaron los archivos ya copiados. Libere espacio y luego reanude.';

  @override
  String get fileOpDestinationFailing =>
      'El destino sigue rechazando las escrituras, por lo que se detuvo la transferencia. Se conservaron los archivos ya copiados.';

  @override
  String fileOpUnfinishedName(String name) {
    return '$name — sin finalizar';
  }

  @override
  String fileOpFilesDoneOfTotal(int done, int total) {
    return '$done de $total archivos completados';
  }

  @override
  String get transferStopLock => 'Se pausó al bloquear la bóveda';

  @override
  String get transferStopProcessEnded => 'Se interrumpió al cerrar la app';

  @override
  String get transferResumeButton => 'Reanudar';

  @override
  String get transferRetryFailedButton => 'Reintentar archivos fallidos';

  @override
  String transferUnlockToResume(String name) {
    return 'Desbloquee $name para reanudar';
  }

  @override
  String transferNamesHidden(String name) {
    return 'Los nombres de archivo permanecen ocultos hasta desbloquear $name';
  }

  @override
  String transferFilesSummary(int done, int failed, int pending) {
    return '$done completados · $failed fallidos · $pending en espera';
  }

  @override
  String get transferFileDone => 'Completado';

  @override
  String get transferFileFailed => 'Fallido';

  @override
  String get transferFilePending => 'En espera';

  @override
  String get transferFileRunning => 'Copiando';

  @override
  String get transferReasonSourceMissing => 'No se encontró el original';

  @override
  String get transferReasonUnreadableSource => 'No se pudo leer el original';

  @override
  String get transferReasonCopyFailed => 'No se pudo copiar';

  @override
  String get transferReasonDestinationWrite =>
      'No se pudo escribir en el destino';

  @override
  String get transferReasonDiskFull => 'No hay suficiente espacio';

  @override
  String get transferReasonParentFolder =>
      'No se pudo crear la carpeta del archivo';

  @override
  String get transferReasonUnexpected => 'Error inesperado';

  @override
  String get transferReasonMoveFailed => 'No se pudo mover';

  @override
  String get transferOriginalNotRemoved =>
      'Copiado, pero no se pudo eliminar el original';

  @override
  String get transferOriginalsKept =>
      'Los originales se conservan hasta que se haya copiado cada archivo';

  @override
  String get transferFileIncomplete =>
      'Archivo incompleto en el destino; se reemplazará al reanudar';

  @override
  String get transferDiscardTitle => '¿Descartar esta transferencia?';

  @override
  String get transferDiscardBody =>
      'Los archivos ya copiados permanecen donde están. No se copiará ni se eliminará nada más.';

  @override
  String get transferDiscardIncompleteBody =>
      'Los archivos ya copiados permanecen donde están. Algunos archivos en el destino están incompletos y no se limpiarán una vez que descarte esto. No se copiará ni se eliminará nada más.';

  @override
  String get transferDiscardConfirm => 'Descartar';

  @override
  String get transferReasonSourceChanged => 'Original modificado';

  @override
  String get transferReasonAccessDenied =>
      'Se necesita acceso al almacenamiento';

  @override
  String transferStorageUnavailable(String name) {
    return '$name no está disponible';
  }

  @override
  String get localTransferRecordsTitle =>
      'Reanudar copias locales tras reiniciar';

  @override
  String get localTransferRecordsSubtitle =>
      'Guardar un registro cifrado de las copias sin terminar entre carpetas del dispositivo';

  @override
  String get panicLevel2ShredAppVaultsTitle =>
      'El nivel 2 también destruye las bóvedas del almacenamiento de la app';

  @override
  String get panicLevel2ShredAppVaultsSubtitle =>
      'Desactivado: los archivos de las bóvedas permanecen en el dispositivo, pero la app los olvida. Activado: también se rellenan con ceros y se eliminan. El nivel 3 siempre las destruye.';

  @override
  String get mountAppStorageVaultTitle =>
      'Añadir una bóveda del almacenamiento de la app';

  @override
  String get mountAppStorageVaultSubtitle =>
      'Encuentra una bóveda del almacenamiento de la app con su contraseña';

  @override
  String get appStorageRecoverTitle => 'Bóveda del almacenamiento de la app';

  @override
  String get appStorageRecoverBody =>
      'Introduce una contraseña. Todas las bóvedas del almacenamiento de la app que abra se vuelven a añadir a tu lista. Si no se abre ninguna, no pasa nada y no se muestra nada.';

  @override
  String get appStorageRecoverAction => 'Buscar y añadir bóveda';

  @override
  String get appStorageRecoverSearching =>
      'Buscando en el almacenamiento de la app…';

  @override
  String get lockAppOnSessionLockTitle => 'Lock App When the Computer Locks';

  @override
  String get lockAppOnSessionLockSubtitle =>
      'Show the lock screen as soon as you lock your computer or it goes to sleep';

  @override
  String get screenLockOnlyAutoLockOptionSubtitleDesktop =>
      'Locks only when you lock your computer or it goes to sleep — not when the app is backgrounded';

  @override
  String get transferDiscardDeleteTitle => '¿Descartar esta eliminación?';

  @override
  String get transferDiscardDeleteBody =>
      'Los elementos ya eliminados siguen eliminados. No se eliminará nada más.';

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
  String get transferPickFolderAgain => 'Elige la carpeta de nuevo';

  @override
  String transferFolderAccessLost(String name) {
    return 'Se perdió el acceso a $name. Elige la carpeta de nuevo para continuar.';
  }

  @override
  String get transferFolderNotSame =>
      'Esa no es la carpeta a la que se copiaron los archivos.';

  @override
  String get autoSyncIncludeLabel =>
      'Sincronizar solo los elementos que coincidan';

  @override
  String get autoSyncIncludeHelper =>
      'Déjalo vacío para sincronizar todo. Un patrón por línea: *.pdf elige esos archivos en cualquier lugar; Photos elige todo lo que haya dentro de carpetas con ese nombre; Projects/2024 elige esa ruta desde la raíz de sincronización. La lista de omisión de abajo sigue teniendo prioridad.';

  @override
  String get autoSyncDeleteSourceAfterExportTitle =>
      'Eliminar archivos de la bóveda después de exportar';

  @override
  String get autoSyncDeleteSourceAfterExportSubtitle =>
      'Solo de bóveda a carpeta. Un archivo de la bóveda se elimina cuando la copia en la carpeta está confirmada y su SHA-256 coincide. La copia en la carpeta no está cifrada.';

  @override
  String get autoSyncDeleteAfterExportWarningTitle =>
      '¿Eliminar archivos de la bóveda?';

  @override
  String get autoSyncDeleteAfterExportWarningMessage =>
      'Con esto activado, cada archivo que esta regla copie fuera de la bóveda se elimina de la bóveda cuando la copia en la carpeta se verifica con SHA-256. La copia en la carpeta será la única que quede y VaultExplorer no la cifra. Continúa solo si quieres eliminar las copias de la bóveda.';

  @override
  String get autoSyncDeleteUnavailableWhileMoving =>
      'No se usa mientras los archivos de origen se eliminan después de copiarlos.';

  @override
  String get transferImportPickAgain =>
      'Elige los archivos de nuevo para importar el resto.';

  @override
  String get transferReasonInvalidName => 'Nombre no permitido aquí';

  @override
  String get transferArchiveRestart =>
      'Empieza de nuevo desde el principio. Puede quedar un archivo comprimido parcial.';

  @override
  String get transferExtractRestart =>
      'Empieza de nuevo desde el principio. Puede que algunos archivos ya estén extraídos.';

  @override
  String get transferArchiveRemovePartial =>
      'Quitar archivo comprimido parcial';

  @override
  String get transferArchiveRemoveConfirm =>
      '¿Eliminar este archivo comprimido? Se estaba escribiendo cuando la app se detuvo y puede estar incompleto.';

  @override
  String get dropImportCannotDropHere => 'No se pueden soltar archivos aquí.';

  @override
  String get sectionMessages => 'Mensajes';

  @override
  String get toastModeLabel => 'Mensajes emergentes';

  @override
  String get toastModeAll => 'Todos';

  @override
  String get toastModeAllDesc => 'Confirmaciones, avisos y errores';

  @override
  String get toastModeProblems => 'Solo problemas';

  @override
  String get toastModeProblemsDesc => 'Avisos y errores';

  @override
  String get toastModeOffDesc => 'Nada, ni siquiera errores';

  @override
  String get mountLocationTitle => 'Ubicación de montaje';

  @override
  String get mountLocationAutomatic => 'Automático';

  @override
  String get mountLocationAutomaticWindows =>
      'Una letra de unidad libre, desde Z: hacia abajo';

  @override
  String get mountLocationAutomaticLinux =>
      'Una carpeta en el directorio de datos de la app';

  @override
  String get mountLocationDriveLetter => 'Letra de unidad';

  @override
  String get mountLocationDriveLetterHint =>
      'La primera bóveda usa esta letra; las siguientes toman las letras libres que vienen después';

  @override
  String get mountLocationFolder => 'Carpeta';

  @override
  String get mountLocationFolderHint =>
      'Cada bóveda se monta como su propia subcarpeta de la carpeta que elija';

  @override
  String get mountFolderTitle => 'Carpeta de montaje';

  @override
  String get desktopExposeVaultWindowsTitle => 'Exponer como unidad o carpeta';

  @override
  String get desktopExposeVaultLinuxTitle => 'Exponer como carpeta';

  @override
  String get desktopExposeVaultSubtitle =>
      'Mostrar los archivos descifrados en el gestor de archivos del sistema mientras esté desbloqueada';

  @override
  String get desktopDefaultExposeTitle => 'Exponer bóvedas al desbloquear';

  @override
  String get desktopDefaultExposeWindowsSubtitle =>
      'Montar automáticamente las bóvedas como unidad o carpeta salvo ajuste por bóveda';

  @override
  String get desktopDefaultExposeLinuxSubtitle =>
      'Montar automáticamente las bóvedas como carpetas salvo ajuste por bóveda';

  @override
  String get mountLocationUseGlobalDefault => 'Usar predeterminado global';

  @override
  String mountLocationInheritSummary(String effective) {
    return 'Sigue los ajustes ($effective)';
  }

  @override
  String get mountLocationEffectiveAutoWindows =>
      'Automático (desde Z: hacia abajo)';

  @override
  String get mountLocationEffectiveAutoLinux => 'Carpeta predeterminada';

  @override
  String get mountLocationChooseFolder => 'Elegir carpeta…';

  @override
  String get desktopMountActiveAtLabel => 'Montado en';

  @override
  String desktopMountUnavailableBanner(String reason) {
    return 'Montaje del sistema no disponible: $reason';
  }

  @override
  String get desktopExposeFolderMenu => 'Exponer en gestor de archivos';

  @override
  String get desktopExposedFolderSettingsMenu =>
      'Ajustes de montaje del sistema';

  @override
  String get mirrorCacheSettingsTitle => 'Caché de almacenamiento';

  @override
  String get mirrorCacheSettingsSubtitle =>
      'Copias temporales de archivos externos';

  @override
  String get mirrorCacheExplain =>
      'Los archivos de carpetas en la nube y otras carpetas externas se copian aquí mientras se usan. Las tarjetas SD y las unidades USB se leen directamente.';

  @override
  String get mirrorCacheInUseTitle => 'En uso';

  @override
  String mirrorCacheInUseValue(String used, String limit) {
    return '$used de $limit';
  }

  @override
  String get mirrorCacheClearTitle => 'Borrar caché';

  @override
  String get mirrorCacheClearSubtitle =>
      'Los archivos se descargan de nuevo cuando hacen falta';

  @override
  String mirrorCacheClearedMessage(String size) {
    return 'Se liberaron $size';
  }

  @override
  String get mirrorCacheClearFailedMessage => 'No se pudo borrar la caché';

  @override
  String get mirrorCacheLimitSection => 'Límite de tamaño';

  @override
  String get mirrorCacheLimitAuto => 'Automático';

  @override
  String get mirrorCacheLimitAutoSubtitle => 'Se adapta al espacio libre';

  @override
  String get mirrorCacheLoadFailed => 'Información de caché no disponible';

  @override
  String get trayMenuNewWindow => 'Nueva ventana';

  @override
  String get sectionMusicPlayer => 'Reproductor de música';

  @override
  String get useWaveformTimelineTitle => 'Línea de tiempo con forma de onda';

  @override
  String get useAmbientBackgroundTitle => 'Fondo ambiental';

  @override
  String get useAmbientBackgroundSubtitle =>
      'Tiñe el fondo de los reproductores de música con colores de la carátula.';

  @override
  String get exposureLockConflictTitle =>
      'Se bloquea antes de que otras apps puedan usarla';

  @override
  String get exposureLockConflictMessage =>
      'Una bóveda configurada en «Inmediatamente» se bloquea en cuanto sales de esta app, y las demás apps solo pueden acceder a una bóveda expuesta mientras esta app está en segundo plano. «Solo bloqueo de pantalla» la mantiene disponible hasta que se apague la pantalla.';

  @override
  String get exposureLockConflictUseScreenLockOnly =>
      'Usar «Solo bloqueo de pantalla»';

  @override
  String get exposureLockConflictKeepImmediately => 'Mantener «Inmediatamente»';

  @override
  String get exposureLockConflictHint =>
      'Configurada en «Inmediatamente», esta bóveda se bloquea en cuanto sales de la app, así que otras apps no pueden usarla. «Solo bloqueo de pantalla» la mantiene disponible hasta que se apague la pantalla.';

  @override
  String get immediateAutoLockOptionSubtitleDesktop =>
      'Se bloquea cuando bloqueas el ordenador o entra en suspensión, y cuando vuelves a la app tras salir de ella';

  @override
  String get exposureLockConflictHintInherited =>
      'Esta bóveda sigue el bloqueo «Inmediatamente» de toda la app, así que se bloquea en cuanto sales de la app y otras apps no pueden usarla. «Solo bloqueo de pantalla» la mantiene disponible hasta que se apague la pantalla.';

  @override
  String get sectionReset => 'Restablecer';

  @override
  String get eraseAppDataTitle => 'Borrar todos los datos de la app';

  @override
  String get eraseAppDataSubtitle =>
      'Elimina de este equipo los ajustes, las contraseñas guardadas y la lista de bóvedas. Los archivos de las bóvedas se conservan.';

  @override
  String get eraseAppDataConfirmBody =>
      'Se eliminarán los ajustes, el bloqueo de la app, las contraseñas guardadas y la lista de bóvedas de esta cuenta de usuario. Los archivos de las bóvedas no se eliminan. Cierra antes cualquier otra copia de VaultExplorer en ejecución. La app se cerrará al terminar. No se puede deshacer.';

  @override
  String get eraseAppDataConfirmAction => 'Borrar y cerrar';

  @override
  String get eraseAppDataLockFirst =>
      'Bloquea todas las bóvedas antes de borrar los datos de la app.';

  @override
  String eraseAppDataFailed(String items) {
    return 'No se pudieron borrar algunos datos. Cierra VaultExplorer y elimínalos a mano:\n$items';
  }

  @override
  String get defaultFolderSetTitle =>
      'Establecer como carpeta de destino predeterminada';

  @override
  String get defaultFolderSetSubtitle =>
      'Esta carpeta se seleccionará automáticamente la próxima vez. Aun así, puedes elegir otra para una sola operación.';

  @override
  String get defaultFolderBadge => 'Predeterminada';

  @override
  String get chooseDifferentFolderButton => 'Elegir otra carpeta';

  @override
  String useDefaultFolderButton(String folder) {
    return 'Usar la carpeta predeterminada: $folder';
  }

  @override
  String get clearDefaultFolderButton => 'Quitar predeterminada';

  @override
  String get defaultFolderUnavailableMessage =>
      'La carpeta predeterminada ya no está disponible. Elige una carpeta de nuevo.';

  @override
  String get defaultFolderSheetTitle => 'Carpeta de destino';

  @override
  String defaultFolderSheetUseButton(String folder) {
    return 'Guardar en $folder';
  }

  @override
  String get qrImportDialogTitle => 'Importar código QR';

  @override
  String get qrImportDialogHint =>
      'Elige una imagen del código QR o pega una captura de pantalla con Ctrl+V.';

  @override
  String get qrImportChoosePicture => 'Elegir imagen…';

  @override
  String get qrImportPasteFromClipboard => 'Pegar del portapapeles';

  @override
  String get qrImportReading => 'Leyendo la imagen…';

  @override
  String get qrImportNoCodeFound =>
      'No se encontró ningún código QR en esa imagen. Prueba con una más nítida o más grande.';

  @override
  String get qrImportUnsupportedPicture =>
      'No se puede leer ese tipo de imagen. Usa PNG, JPEG o WebP.';

  @override
  String get qrImportClipboardEmpty =>
      'El portapapeles no contiene una imagen.';

  @override
  String get qrImportFailed => 'No se pudo leer esa imagen.';

  @override
  String get qrImportPictureTypes => 'Imágenes';

  @override
  String get authenticatorImportQrSubtitleDesktop =>
      'Desde una imagen o el portapapeles: un código individual o un código QR de transferencia de Google Authenticator';

  @override
  String get maskHideAfterTitle => 'Ocultar la bóveda al salir';

  @override
  String get maskHideAfterConfirmTitle =>
      '¿Mantener la bóveda abierta al salir?';

  @override
  String get maskHideAfterConfirmMessage =>
      'Cualquiera que use tu teléfono desbloqueado podrá abrir la bóveda durante este tiempo. Apagar la pantalla o mantener pulsado el título la oculta.';

  @override
  String get maskHideAfterConfirmButton => 'Mantener abierta';

  @override
  String get maskHideAfterLockConflictTitle =>
      'Las bóvedas se bloquean al salir';

  @override
  String maskHideAfterLockConflictMessage(String time) {
    return 'Sus pestañas se cierran en cuanto sales de la app, así que solo el almacenamiento local sigue visible. ¿Bloquear las bóvedas después de $time?';
  }

  @override
  String maskHideAfterLockConflictUse(String time) {
    return 'Bloquear tras $time';
  }

  @override
  String get credentialsSectionHeader => 'Autocompletar y llaves de acceso';

  @override
  String get credentialsAutofillTitle => 'Autocompletar';

  @override
  String get credentialsPasskeysTitle => 'Llaves de acceso';

  @override
  String get credentialsPasskeysSubtitle =>
      'Configurar en los ajustes de Android';

  @override
  String get credentialsKeyboardTitle => 'Teclado privado';

  @override
  String get credentialsStatusOn => 'Activado';

  @override
  String get credentialsStatusOff => 'Desactivado';

  @override
  String get credentialsVerifyTitle => 'Verificar antes de rellenar';

  @override
  String get credentialsKeyboardLettersTitle => 'Letras en el teclado privado';

  @override
  String get credentialsKeyboardLettersSubtitle =>
      'Añade una tecla ABC para escribir a mano';

  @override
  String get credentialsOpenFailed => 'No se pudo abrir Ajustes';

  @override
  String get fieldPasskey => 'Llave de acceso';

  @override
  String get credentialsAutoLockHint =>
      'El bloqueo “Inmediatamente” cierra las bóvedas antes de que puedan rellenar.';

  @override
  String get authenticatorTabCodes => 'Códigos';

  @override
  String get authenticatorTabItems => 'Todos';

  @override
  String get itemsFilterAll => 'Todos';

  @override
  String get itemsAllVaults => 'Todas las bóvedas';

  @override
  String get itemsSortRecentlyModified => 'Modificados recientemente';

  @override
  String get itemsEmptyStateTitle => 'Aún no hay elementos';

  @override
  String get itemsEmptyStateMessage =>
      'Aquí aparecen los inicios de sesión, notas, tarjetas y otros elementos seguros de tus bóvedas abiertas.';

  @override
  String get secureItemsTitle => 'Elementos seguros';

  @override
  String get customFieldsSectionLabel => 'Campos personalizados';

  @override
  String get addCustomField => 'Añadir campo personalizado';

  @override
  String get customFieldNameLabel => 'Nombre del campo';

  @override
  String get customFieldValueLabel => 'Valor';

  @override
  String get customFieldHideValue => 'Ocultar valor';

  @override
  String get customFieldNameRequired =>
      'Pon un nombre a cada campo personalizado.';

  @override
  String customFieldNameInUse(String name) {
    return 'Ya existe un campo llamado \"$name\".';
  }

  @override
  String get qrResultAuthenticatorCode => 'Código de autenticador';

  @override
  String get qrResultAuthenticatorExport => 'Exportación de autenticador';

  @override
  String get qrResultAgeFile => 'Archivo age';

  @override
  String get qrResultLink => 'Enlace';

  @override
  String get qrResultSms => 'SMS';

  @override
  String get qrResultWifi => 'Red Wi-Fi';

  @override
  String get qrResultContact => 'Contacto';

  @override
  String get qrResultText => 'Texto';

  @override
  String get qrActionCopyPassword => 'Copiar contraseña';

  @override
  String get qrActionSaveFile => 'Guardar archivo';

  @override
  String get qrNeedsVault => 'Desbloquea primero una bóveda';

  @override
  String get qrOpenFailed => 'Ninguna app puede abrirlo';

  @override
  String get qrSaveFailed => 'No se pudo guardar';

  @override
  String qrImportAccountsTitle(int count) {
    return 'Cuentas encontradas: $count';
  }

  @override
  String qrImportAccountsMessage(String vault) {
    return '¿Importar en «$vault»?';
  }

  @override
  String qrFileSaved(String name) {
    return '$name guardado';
  }

  @override
  String get decryptPromptTitle => 'Archivo cifrado';

  @override
  String get decryptPromptViewOnly => 'Solo ver';

  @override
  String get decryptPromptViewOnlyHint =>
      'Se descifra en memoria. No se crea ningún archivo.';

  @override
  String get decryptPromptDecryptHere => 'Descifrar aquí';

  @override
  String get decryptPromptDeleteEncrypted =>
      'Eliminar después el archivo cifrado';

  @override
  String get decryptPromptTooLarge =>
      'Demasiado grande para verlo sin guardarlo. Usa «Descifrar aquí».';

  @override
  String get decryptPromptFailed => 'No se pudo descifrar el archivo';

  @override
  String get decryptPromptDone => 'Archivo descifrado';

  @override
  String get otpQrWarning => 'Quien lo escanee podrá generar tus códigos.';

  @override
  String get otpQrShow => 'Mostrar';

  @override
  String get otpQrFailed => 'No se pudo crear el código QR';

  @override
  String get additionalWebsiteLabel => 'Sitio web adicional';

  @override
  String get addWebsiteButton => 'Añadir sitio web';

  @override
  String get passkeysSectionLabel => 'Llaves de acceso';

  @override
  String get passkeyRemovalHint =>
      'Las llaves de acceso quitadas se eliminan al guardar. No se puede deshacer.';

  @override
  String get attachmentsSectionLabel => 'Archivos adjuntos';

  @override
  String get attachFileButton => 'Adjuntar archivo';

  @override
  String attachmentsTooLarge(int limit) {
    return 'Un elemento admite hasta $limit MB de archivos.';
  }

  @override
  String attachmentReadFailed(String name) {
    return 'No se pudo leer $name.';
  }

  @override
  String get attachmentSaveCopy => 'Guardar una copia';

  @override
  String attachmentSaved(String name) {
    return '$name guardado';
  }

  @override
  String get attachmentSaveFailed => 'No se pudo guardar el archivo.';

  @override
  String get attachmentCopyTitle => '¿Guardar una copia sin cifrar?';

  @override
  String attachmentCopyMessage(String name) {
    return '$name se guardará fuera de la bóveda, donde no está cifrado. Se reemplazará cualquier archivo con el mismo nombre en esa carpeta.';
  }

  @override
  String passwordInterchangeAttachmentsOmitted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'No se incluyen $count archivos adjuntos: solo las exportaciones KeePass (.kdbx) admiten archivos.',
      one:
          'No se incluye 1 archivo adjunto: solo las exportaciones KeePass (.kdbx) admiten archivos.',
    );
    return '$_temp0';
  }

  @override
  String passwordInterchangePasskeysUnusable(int count) {
    return 'Llaves de acceso con las que esa aplicación no puede iniciar sesión (tipo de clave no compatible): $count. Consérvalas también en tu bóveda.';
  }

  @override
  String get passwordInterchangeExportPasswordOptional =>
      'Opcional. Déjalo vacío para exportar sin cifrado.';

  @override
  String passwordInterchangeCodesLeftOut(int count) {
    return 'Códigos omitidos porque esta aplicación no los admite: $count.';
  }

  @override
  String get passwordInterchangeShowQrCodes => 'Mostrar códigos QR';

  @override
  String get passwordInterchangeQrInstructions =>
      'En Google Authenticator, elige Transferir cuentas y luego Importar cuentas, y escanea cada código.';

  @override
  String get passwordInterchangeQrFailed =>
      'No se pudo generar este código QR.';

  @override
  String get textEditorEditSource => 'Editar código fuente';

  @override
  String get keyboardShortcutsTitle => 'Atajos de teclado';

  @override
  String get keyboardShortcutsSubtitle => 'Ver y reasignar atajos de teclado';

  @override
  String get keyboardShortcutsSearchHint => 'Buscar atajos o teclas';

  @override
  String get keyboardShortcutsFilterAll => 'Todos';

  @override
  String get keyboardShortcutsResetAll => 'Restablecer todo';

  @override
  String get keyboardShortcutsResetAllTitle => '¿Restablecer todos los atajos?';

  @override
  String get keyboardShortcutsResetAllMessage =>
      'Esto restaura cada atajo de teclado a su asignación predeterminada.';

  @override
  String get keyboardShortcutsResetOneTooltip =>
      'Restablecer al valor predeterminado';

  @override
  String get keyboardShortcutsModifiedLabel => 'Modificado';

  @override
  String get keyboardShortcutsUnboundLabel => 'Sin asignar';

  @override
  String get keyboardShortcutsFixedLabel => 'Fijo';

  @override
  String get keyboardShortcutsNoResults => 'No hay atajos coincidentes';

  @override
  String keyboardShortcutsConflictBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Se detectaron $count conflictos de atajos. Reasigna o borra las teclas resaltadas.',
      one:
          'Se detectó 1 conflicto de atajos. Reasigna o borra la tecla resaltada.',
    );
    return '$_temp0';
  }

  @override
  String keyboardShortcutsConflictTooltip(String other) {
    return 'En conflicto con $other';
  }

  @override
  String get keyboardShortcutsRebindPrompt => 'Pulsa una combinación de teclas';

  @override
  String get keyboardShortcutsRebindHint =>
      'Pulsa Esc para cancelar o usa un botón de abajo para borrar o restablecer.';

  @override
  String keyboardShortcutsCurrentLabel(String keys) {
    return 'Actual: $keys';
  }

  @override
  String keyboardShortcutsDefaultLabel(String keys) {
    return 'Predeterminado: $keys';
  }

  @override
  String get keyboardShortcutsClearButton => 'Borrar';

  @override
  String get keyboardShortcutsUseEscapeButton => 'Usar Esc';

  @override
  String get keyboardShortcutsReplaceButton => 'Reemplazar';

  @override
  String keyboardShortcutsAlreadyUsedMessage(
    String keys,
    String action,
    String group,
  ) {
    return '$keys ya está asignada a \"$action\" ($group). Reemplazarla la desvinculará allí.';
  }

  @override
  String keyboardShortcutsAlreadyUsedMultipleMessage(
    String keys,
    String others,
  ) {
    return '$keys ya está asignada a $others. Reemplazarla la desvinculará allí.';
  }

  @override
  String get keyboardShortcutsGroupApp => 'Aplicación y pestañas';

  @override
  String get keyboardShortcutsGroupFileBrowser => 'Gestor de archivos';

  @override
  String get keyboardShortcutsGroupMediaViewer => 'Visor multimedia';

  @override
  String get keyboardShortcutsGroupTextEditor => 'Editor de texto';

  @override
  String get keyboardShortcutsGroupPdfViewer => 'Visor PDF';

  @override
  String get keyboardShortcutsGroupComicReader => 'Lector de cómics y libros';

  @override
  String get keyboardShortcutsGroupImageEditor => 'Editor de imágenes';

  @override
  String get keyboardShortcutsGroupAuthenticator => 'Autenticador';

  @override
  String get shortcutAppOpenSettings => 'Abrir ajustes';

  @override
  String get shortcutAppShowShortcuts => 'Mostrar atajos de teclado';

  @override
  String get shortcutAppNewWindow => 'Nueva ventana';

  @override
  String get shortcutTabNew => 'Nueva pestaña';

  @override
  String get shortcutTabClose => 'Cerrar pestaña';

  @override
  String get shortcutTabNext => 'Pestaña siguiente';

  @override
  String get shortcutTabPrevious => 'Pestaña anterior';

  @override
  String get shortcutTabJump => 'Ir a la pestaña 1–8 / última pestaña';

  @override
  String get shortcutBrowserBack => 'Atrás';

  @override
  String get shortcutBrowserForward => 'Adelante';

  @override
  String get shortcutBrowserUp => 'Subir una carpeta';

  @override
  String get shortcutBrowserEditPath => 'Editar ruta';

  @override
  String get shortcutBrowserSearch => 'Buscar en la carpeta';

  @override
  String get shortcutBrowserRefresh => 'Actualizar';

  @override
  String get shortcutBrowserNewFolder => 'Nueva carpeta';

  @override
  String get shortcutBrowserSelectAll => 'Seleccionar todo';

  @override
  String get shortcutBrowserCopy => 'Copiar';

  @override
  String get shortcutBrowserCut => 'Cortar';

  @override
  String get shortcutBrowserPaste => 'Pegar';

  @override
  String get shortcutBrowserRename => 'Renombrar';

  @override
  String get shortcutBrowserDelete => 'Eliminar';

  @override
  String get shortcutBrowserOpen => 'Abrir elemento seleccionado';

  @override
  String get shortcutBrowserClearSelection => 'Limpiar selección';

  @override
  String get shortcutBrowserJumpFirst => 'Ir al primer elemento';

  @override
  String get shortcutBrowserJumpLast => 'Ir al último elemento';

  @override
  String get shortcutBrowserArrows =>
      'Mover selección (mantén Shift para ampliar)';

  @override
  String get shortcutBrowserTypeAhead => 'Ir al elemento por nombre';

  @override
  String get shortcutBrowserTypeAheadKey => 'Escribir letras';

  @override
  String get shortcutMediaPlayPause => 'Reproducir / pausar';

  @override
  String get shortcutMediaSeekBack => 'Retroceder 5 s / imagen anterior';

  @override
  String get shortcutMediaSeekForward => 'Avanzar 5 s / imagen siguiente';

  @override
  String get shortcutMediaSeekHint => 'Mantén Shift para saltar 30 s en vídeo';

  @override
  String get shortcutMediaSeekBack10 => 'Retroceder 10 s';

  @override
  String get shortcutMediaSeekForward10 => 'Avanzar 10 s';

  @override
  String get shortcutMediaVolumeUp => 'Subir volumen';

  @override
  String get shortcutMediaVolumeDown => 'Bajar volumen';

  @override
  String get shortcutMediaMute => 'Silenciar / activar sonido';

  @override
  String get shortcutMediaSpeedDown => 'Reproducción más lenta';

  @override
  String get shortcutMediaSpeedUp => 'Reproducción más rápida';

  @override
  String get shortcutMediaJumpStart => 'Ir al inicio';

  @override
  String get shortcutMediaJumpEnd => 'Ir al final';

  @override
  String get shortcutMediaSubtitles => 'Alternar subtítulos';

  @override
  String get shortcutMediaAbLoop => 'Bucle A-B';

  @override
  String get shortcutMediaNext => 'Archivo siguiente';

  @override
  String get shortcutMediaPrevious => 'Archivo anterior';

  @override
  String get shortcutMediaCopyImage => 'Copiar imagen al portapapeles';

  @override
  String get shortcutMediaRotate => 'Girar 90°';

  @override
  String get shortcutMediaFileInfo => 'Información del archivo';

  @override
  String get shortcutMediaBookmark => 'Marcador';

  @override
  String get shortcutMediaThumbnails => 'Carrusel de miniaturas';

  @override
  String get shortcutMediaOpenWith => 'Abrir con aplicación';

  @override
  String get shortcutMediaRename => 'Renombrar';

  @override
  String get shortcutMediaDelete => 'Eliminar';

  @override
  String get shortcutMediaToggleUi => 'Mostrar / ocultar controles';

  @override
  String get shortcutMediaFullscreen => 'Alternar pantalla completa';

  @override
  String get shortcutMediaClose => 'Cerrar carrusel / visor';

  @override
  String get shortcutMediaJumpPercent => 'Ir al 0%–90% del vídeo';

  @override
  String get shortcutEditorSave => 'Guardar';

  @override
  String get shortcutEditorFind => 'Buscar';

  @override
  String get shortcutEditorFindNext => 'Buscar siguiente (texto enriquecido)';

  @override
  String get shortcutEditorFindPrevious =>
      'Buscar anterior (texto enriquecido)';

  @override
  String get shortcutEditorGoToLine => 'Ir a la línea';

  @override
  String get shortcutEditorUndo => 'Deshacer';

  @override
  String get shortcutEditorRedo => 'Rehacer';

  @override
  String get shortcutEditorSelectAll => 'Seleccionar todo';

  @override
  String get shortcutEditorToggleComment => 'Alternar comentario';

  @override
  String get shortcutEditorWordWrap => 'Alternar ajuste de línea';

  @override
  String get shortcutEditorMoveLineUp => 'Mover línea hacia arriba';

  @override
  String get shortcutEditorMoveLineDown => 'Mover línea hacia abajo';

  @override
  String get shortcutEditorIndent => 'Aumentar sangría';

  @override
  String get shortcutEditorOutdent => 'Reducir sangría';

  @override
  String get shortcutEditorCloseTab => 'Cerrar pestaña';

  @override
  String get shortcutEditorNextTab => 'Pestaña siguiente';

  @override
  String get shortcutEditorPreviousTab => 'Pestaña anterior';

  @override
  String get shortcutPdfFind => 'Buscar';

  @override
  String get shortcutPdfFindNext => 'Buscar siguiente';

  @override
  String get shortcutPdfFindPrevious => 'Buscar anterior';

  @override
  String get shortcutPdfPrint => 'Imprimir';

  @override
  String get shortcutPdfZoomIn => 'Acercar';

  @override
  String get shortcutPdfZoomOut => 'Alejar';

  @override
  String get shortcutPdfFitZoom => 'Ajustar a la ventana';

  @override
  String get shortcutPdfCopy => 'Copiar selección';

  @override
  String get shortcutPdfSelectAll => 'Seleccionar todo';

  @override
  String get shortcutPdfPageNext => 'Pantalla siguiente';

  @override
  String get shortcutPdfPagePrevious => 'Pantalla anterior';

  @override
  String get shortcutPdfFirstPage => 'Primera página';

  @override
  String get shortcutPdfLastPage => 'Última página';

  @override
  String get shortcutPdfScroll => 'Desplazar verticalmente';

  @override
  String get shortcutPdfPanOrTurn => 'Mover o pasar página';

  @override
  String get shortcutPdfClose => 'Cerrar búsqueda o visor';

  @override
  String get shortcutComicNextPage => 'Página siguiente';

  @override
  String get shortcutComicPreviousPage => 'Página anterior';

  @override
  String get shortcutComicScrollDown => 'Desplazar hacia abajo';

  @override
  String get shortcutComicScrollUp => 'Desplazar hacia arriba';

  @override
  String get shortcutComicFirstPage => 'Primera página';

  @override
  String get shortcutComicLastPage => 'Última página';

  @override
  String get shortcutComicTurnDirection =>
      'Pasar página (sigue la dirección de lectura)';

  @override
  String get shortcutComicClose => 'Cerrar lector';

  @override
  String get shortcutImageEditorUndo => 'Deshacer';

  @override
  String get shortcutImageEditorSave => 'Guardar';

  @override
  String get shortcutImageEditorClose => 'Cancelar herramienta o cerrar';

  @override
  String get shortcutAuthSearch => 'Enfocar búsqueda';

  @override
  String get shortcutAuthRefresh => 'Actualizar';

  @override
  String get rootFolderFull =>
      'La carpeta principal está llena, aunque queda espacio libre. Elimina algunos archivos de ella o muévelos a una subcarpeta e inténtalo de nuevo.';

  @override
  String get externalReadCompatTitle =>
      'Modo de compatibilidad con apps externas';

  @override
  String get externalReadCompatSubtitle =>
      'Corrige pantallas negras o fallos de reproducción en apps externas en dispositivos donde falla la transmisión. Abre más lento: descifra primero todo el archivo, requiere espacio libre igual al tamaño del archivo + 256 MB y escribe una copia temporal desenlazada en el almacenamiento privado de la app (se borra al bloquear la bóveda).';

  @override
  String get externalReadCompatUpdateErrorMessage =>
      'No se pudo actualizar el modo de compatibilidad con apps externas';

  @override
  String get externalReadPrepareTitle => 'Preparando archivo…';

  @override
  String get externalReadPrepareStarting => 'Preparando…';

  @override
  String externalReadPrepareProgress(String done, String total) {
    return '$done de $total';
  }

  @override
  String get externalReadPrepareCancelling => 'Cancelando…';

  @override
  String get externalReadCacheTitle => 'Copias temporales';

  @override
  String get externalReadCacheSubtitle =>
      'Borra las copias en caché incluso con las bóvedas desbloqueadas. Las apps externas que estén leyendo una se detendrán y deberán volver a abrirla.';

  @override
  String get externalReadCacheClearButton => 'Borrar';

  @override
  String get externalReadCacheLoadFailed => 'Uso no disponible';

  @override
  String get textEditorDefaultEncodingLabel => 'Codificación predeterminada';

  @override
  String get textEditorDefaultEncodingDescription =>
      'Se usa para archivos sin BOM que no sean UTF-8 válido';

  @override
  String textEditorDefaultEncodingUnsupported(String encoding) {
    return '$encoding no es compatible en esta plataforma; se usará UTF-8';
  }

  @override
  String get textEditorEncodingSearchHint => 'Buscar codificaciones…';
}
