// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get usbAttachPromptTitle => 'Mostrar aviso de conexão USB';

  @override
  String get usbAttachPromptSubtitle =>
      'Mostra o aviso do Android ao conectar uma unidade USB. “Montar Unidade USB” continua funcionando se desativado.';

  @override
  String get usbAttachPromptUpdateErrorMessage =>
      'Não foi possível atualizar a configuração de conexão USB.';

  @override
  String get cancel => 'Cancelar';

  @override
  String get close => 'Fechar';

  @override
  String get search => 'Pesquisar';

  @override
  String get goBack => 'Voltar';

  @override
  String xOfYCounter(int current, int total) {
    return '$current / $total';
  }

  @override
  String get pdfViewerGoToPageTitle => 'Ir para a página';

  @override
  String pdfViewerPageNumberHint(int pageCount) {
    return 'Número da página (1 - $pageCount)';
  }

  @override
  String get pdfViewerPageLabel => 'Página';

  @override
  String get pdfViewerGoButton => 'Ir';

  @override
  String get pdfViewerPrintTooltip => 'Imprimir documento';

  @override
  String get pdfViewerPrintFailed => 'Falha ao imprimir';

  @override
  String get pdfViewerLoadingDocument => 'Carregando documento…';

  @override
  String get pdfViewerCannotOpenTitle => 'Não foi possível abrir o PDF';

  @override
  String get pdfViewerEditUnavailable =>
      'A edição não está disponível para este documento';

  @override
  String get paste => 'Colar';

  @override
  String get clear => 'Limpar';

  @override
  String clipboardTooltipInteractive(String verb, int count) {
    return '$verb ($count) — Toque para detalhes, toque e segure para colar';
  }

  @override
  String clipboardTooltipViewOnly(String verb, int count) {
    return '$verb ($count) — Detalhes da área de transferência';
  }

  @override
  String clipboardSourceLabel(String source) {
    return 'Origem: $source';
  }

  @override
  String get clipboardDefaultSourceName => 'Cofre';

  @override
  String clipboardHeaderCount(String verb, num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens',
      one: '1 item',
    );
    return '$verb $_temp0';
  }

  @override
  String clipboardMoreItems(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count itens a mais',
      one: '+1 item a mais',
    );
    return '$_temp0';
  }

  @override
  String get advancedParametersTitle => 'Parâmetros avançados';

  @override
  String get encryptionAlgorithmLabel => 'Algoritmo de criptografia';

  @override
  String get hashAlgorithmLabel => 'Algoritmo de hash';

  @override
  String get clipboardVerbCopying => 'Copiando';

  @override
  String clipboardFromSourceSuffix(String source) {
    return ' de \"$source\"';
  }

  @override
  String get clipboardOpenContainerToPaste => 'Abra um contêiner para colar';

  @override
  String get keyfilesOptionalLabel => 'Arquivos-chave (opcional)';

  @override
  String get addFile => 'Adicionar arquivo';

  @override
  String get noKeyfilesAttached => 'Nenhum arquivo-chave anexado';

  @override
  String multiOpLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transferências',
      one: '1 transferência',
    );
    return '$_temp0';
  }

  @override
  String get thumbnailSizeResolutionLabel => 'Tamanho da miniatura (resolução)';

  @override
  String get jpegCompressionQualityLabel => 'Qualidade de compressão JPEG';

  @override
  String get done => 'Concluído';

  @override
  String get confirm => 'Confirmar';

  @override
  String get couldNotPickKeyfiles =>
      'Não foi possível selecionar os arquivos-chave';

  @override
  String get filesystemLabelEncryptedVault => 'este cofre criptografado';

  @override
  String get filesystemLabelThisContainer => 'este contêiner';

  @override
  String get nounFile => 'arquivo';

  @override
  String get nounFolder => 'pasta';

  @override
  String get nounFileCapitalized => 'Arquivo';

  @override
  String get nounFolderCapitalized => 'Pasta';

  @override
  String get unitBytes => 'bytes';

  @override
  String get unitCharacters => 'caracteres';

  @override
  String get validationEmptyName => 'O nome não pode ficar vazio.';

  @override
  String validationReservedNavName(String name, String noun) {
    return '\"$name\" é reservado e não pode ser usado como nome de $noun.';
  }

  @override
  String validationIllegalChar(String char, int position, String fsLabel) {
    return '\"$char\" na posição $position não é permitido em $fsLabel.';
  }

  @override
  String validationControlChar(int position, String code, String fsLabel) {
    return 'Posição $position: caractere de controle (código $code) não é permitido em $fsLabel.';
  }

  @override
  String validationReservedDeviceName(String name, String fsLabel) {
    return '\"$name\" é um nome de dispositivo reservado em $fsLabel (CON, PRN, AUX, NUL, COM0–9, LPT0–9), com ou sem extensão.';
  }

  @override
  String validationTrailingSpace(String noun, String fsLabel) {
    return 'Nomes de $noun não podem terminar com um espaço em $fsLabel';
  }

  @override
  String validationTrailingDot(String noun, String fsLabel) {
    return 'Nomes de $noun não podem terminar com um \".\" em $fsLabel';
  }

  @override
  String validationNameTooLong(
    int length,
    String unit,
    String fsLabel,
    int maxLength,
    String noun,
  ) {
    return 'Este nome tem $length $unit; $fsLabel permite no máximo $maxLength $unit por nome de $noun.';
  }

  @override
  String validationPathTooLong(int length, String fsLabel, int maxLength) {
    return 'O caminho completo tem $length caracteres; $fsLabel permite no máximo $maxLength.';
  }

  @override
  String conflictSameType(String noun, String name) {
    return 'Já existe aqui um $noun chamado \"$name\".';
  }

  @override
  String conflictCrossType(
    String existingNoun,
    String name,
    String candidateNoun,
  ) {
    return 'Já existe aqui um $existingNoun chamado \"$name\" — ele não pode compartilhar o nome com um $candidateNoun.';
  }

  @override
  String get readOnlyContainerWarning =>
      'Este contêiner está montado somente leitura.';

  @override
  String get protectHiddenVolumeToggleTitle => 'Proteger volume oculto';

  @override
  String get protectHiddenVolumeToggleSubtitle =>
      'Evitar danos causados pela gravação no volume externo';

  @override
  String deleteItemsTitle(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Excluir $count itens?',
      one: 'Excluir 1 item?',
    );
    return '$_temp0';
  }

  @override
  String get deleteFoldersWarning =>
      'Estes itens e todo o conteúdo das pastas serão excluídos permanentemente.';

  @override
  String get deleteFilesWarning =>
      'Estes itens serão excluídos permanentemente do volume.';

  @override
  String get delete => 'Excluir';

  @override
  String get remove => 'Remover';

  @override
  String get create => 'Criar';

  @override
  String get rename => 'Renomear';

  @override
  String renameMultipleTitle(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Renomear $count itens',
      one: 'Renomear 1 item',
    );
    return '$_temp0';
  }

  @override
  String get newFolderTitle => 'Nova pasta';

  @override
  String get newTextFileTitle => 'Novo arquivo de texto';

  @override
  String get folderNameHint => 'Nome da pasta';

  @override
  String get filenameHint => 'nomedoarquivo.txt';

  @override
  String get newNameHint => 'Novo nome';

  @override
  String get baseNameHint => 'Nome base';

  @override
  String couldntCreateItem(String name) {
    return 'Não foi possível criar \"$name\" — verifique se o contêiner ainda está montado';
  }

  @override
  String couldntCreateItemWriteFailed(String name) {
    return 'Couldn\'t create \"$name\" — writing to the container failed';
  }

  @override
  String couldntRenameSingle(String name) {
    return 'Não foi possível renomear \"$name\" — pode já existir um item com esse nome';
  }

  @override
  String couldntRenameMultiWithReason(num count, String reason) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Não foi possível renomear $count itens: $reason',
      one: 'Não foi possível renomear 1 item: $reason',
    );
    return '$_temp0';
  }

  @override
  String couldntRenameMultiNoReason(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Não foi possível renomear $count itens',
      one: 'Não foi possível renomear 1 item',
    );
    return '$_temp0';
  }

  @override
  String get hiddenVolumeErrorInvalidSize =>
      'Insira um tamanho oculto válido maior que 0';

  @override
  String get hiddenVolumeErrorTooLargeVsOuter =>
      'O tamanho do volume oculto deve ser menor que o do volume externo';

  @override
  String get hiddenVolumeErrorTooLargeForContainer =>
      'O tamanho do volume oculto é muito grande para o tamanho deste contêiner';

  @override
  String get hiddenVolumeErrorCredentialsRequired =>
      'Um volume oculto precisa de senha ou arquivo-chave próprios.';

  @override
  String get hiddenVolumeErrorCredentialsMustDiffer =>
      'As credenciais do volume oculto (senha, PIM, arquivos-chave) não podem ser iguais às do volume externo.';

  @override
  String get vaultItemTypePassword => 'Senha';

  @override
  String get vaultItemTypePaymentCard => 'Cartão de Pagamento';

  @override
  String get vaultItemTypeIdentity => 'Identidade';

  @override
  String get vaultItemTypeSecureNote => 'Nota Segura';

  @override
  String get vaultItemTypeBankAccount => 'Conta Bancária';

  @override
  String get vaultItemTypeSoftwareLicense => 'Licença de Software';

  @override
  String get fieldUsernameEmail => 'Usuário / E-mail';

  @override
  String get fieldPassword => 'Senha';

  @override
  String get fieldWebsiteUrl => 'URL do Site';

  @override
  String get fieldTotpSecret => 'Segredo TOTP (2FA)';

  @override
  String get fieldNotes => 'Notas';

  @override
  String get fieldCardholderName => 'Nome do Titular';

  @override
  String get fieldCardNumber => 'Número do Cartão';

  @override
  String get fieldExpiryMMYY => 'Validade (MM/AA)';

  @override
  String get fieldCvvCvc => 'CVV / CVC';

  @override
  String get fieldPin => 'PIN';

  @override
  String get fieldIssuingBank => 'Banco Emissor';

  @override
  String get fieldFullName => 'Nome Completo';

  @override
  String get fieldDateOfBirth => 'Data de Nascimento';

  @override
  String get fieldNationality => 'Nacionalidade';

  @override
  String get fieldPassportNumber => 'Número do Passaporte';

  @override
  String get fieldPassportExpiry => 'Validade do Passaporte';

  @override
  String get fieldNationalIdSsn => 'Identidade Nacional / CPF';

  @override
  String get fieldDriversLicense => 'Carteira de Motorista';

  @override
  String get fieldAddress => 'Endereço';

  @override
  String get fieldPhone => 'Telefone';

  @override
  String get fieldEmail => 'E-mail';

  @override
  String get fieldNote => 'Nota';

  @override
  String get fieldBankName => 'Nome do Banco';

  @override
  String get fieldAccountHolder => 'Titular da Conta';

  @override
  String get fieldAccountNumber => 'Número da Conta';

  @override
  String get fieldRoutingSortCode => 'Código de Roteamento / Código Bancário';

  @override
  String get fieldIban => 'IBAN';

  @override
  String get fieldSwiftBic => 'SWIFT / BIC';

  @override
  String get fieldAccountType => 'Tipo de Conta';

  @override
  String get fieldProductName => 'Nome do Produto';

  @override
  String get fieldLicenseKey => 'Chave de Licença';

  @override
  String get fieldRegisteredTo => 'Registrado Para';

  @override
  String get fieldPurchaseDate => 'Data de Compra';

  @override
  String get fieldExpiryRenewalDate => 'Data de Expiração / Renovação';

  @override
  String get fieldDownloadUrl => 'URL de Download';

  @override
  String get fieldRegistrationEmail => 'E-mail de Registro';

  @override
  String get titleRequired => 'O título é obrigatório';

  @override
  String newTypeTitle(String typeLabel) {
    return 'Novo $typeLabel';
  }

  @override
  String editItemTitle(String title) {
    return 'Editar $title';
  }

  @override
  String get save => 'Salvar';

  @override
  String typeNameHint(String typeLabel) {
    return 'Nome do $typeLabel';
  }

  @override
  String get titleSectionLabel => 'Título';

  @override
  String get fieldsSectionLabel => 'Campos';

  @override
  String get encryptedStorageHint =>
      'Todos os campos são armazenados criptografados dentro do contêiner.';

  @override
  String copiedSuffix(String fieldLabel) {
    return '$fieldLabel copiado';
  }

  @override
  String get copy => 'Copiar';

  @override
  String get failedToSaveCheckMounted =>
      'Falha ao salvar — verifique se o contêiner ainda está montado';

  @override
  String get discardChangesTitle => 'Descartar alterações?';

  @override
  String get discardChangesMessage =>
      'Suas alterações não salvas serão perdidas.';

  @override
  String get discard => 'Descartar';

  @override
  String get keepEditing => 'Continuar editando';

  @override
  String get deleteItemTitle => 'Excluir item?';

  @override
  String deleteItemMessage(String title) {
    return '\"$title\" será permanentemente excluído do cofre.';
  }

  @override
  String get removeFromBookmarks => 'Remover dos favoritos';

  @override
  String get edit => 'Editar';

  @override
  String labelCopiedToClipboard(String label) {
    return '$label copiado para a área de transferência';
  }

  @override
  String get noFieldsFilledIn =>
      'Nenhum campo preenchido.\nToque em Editar para adicionar detalhes.';

  @override
  String get sectionLabelDetails => 'Detalhes';

  @override
  String get sectionLabelInfo => 'Informações';

  @override
  String get metaLabelType => 'Tipo';

  @override
  String get metaLabelCreated => 'Criado';

  @override
  String get metaLabelModified => 'Modificado';

  @override
  String copyFieldTooltip(String fieldLabel) {
    return 'Copiar $fieldLabel';
  }

  @override
  String get readOnlyCantAddItemsTooltip =>
      'Somente leitura — não é possível adicionar itens';

  @override
  String get extractArchive => 'Extrair Arquivo Compactado';

  @override
  String get verbArchive => 'Compactar';

  @override
  String get verbArchived => 'Compactado';

  @override
  String get verbExtracted => 'Extraído';

  @override
  String get verbArchiving => 'Compactando';

  @override
  String get verbExtracting => 'Extraindo';

  @override
  String get fileOpExtractingArchive => 'Extraindo arquivo compactado…';

  @override
  String fileOpExtractingArchiveName(String name) {
    return 'Extraindo $name…';
  }

  @override
  String fileOpArchivingBytes(String bytes) {
    return 'Compactando… ($bytes)';
  }

  @override
  String get newItemTooltip => 'Novo item';

  @override
  String get camera => 'Câmera';

  @override
  String get importFiles => 'Importar Arquivos';

  @override
  String get importFolder => 'Importar Pasta';

  @override
  String get secureItem => 'Item Seguro';

  @override
  String get appNameVaultExplorer => 'Vault Explorer';

  @override
  String get appNameZipExplorer => 'Archive Explorer';

  @override
  String get archiveExplorerPermissionTitle =>
      'Acesso ao armazenamento necessário';

  @override
  String get archiveExplorerGrantAccess => 'Conceder Acesso';

  @override
  String get fileAssocInAppTextEditor => 'Editor de Texto Integrado';

  @override
  String get fileAssocInAppMediaViewer => 'Visualizador de Mídia Integrado';

  @override
  String fileAssocAppPrefix(String name) {
    return 'App: $name';
  }

  @override
  String get fileAssocExternalApp => 'App Externo';

  @override
  String get appSettingsTitle => 'Configurações do App';

  @override
  String get sectionSecurityPrivacy => 'Segurança e Privacidade';

  @override
  String get sectionAppearanceInterface => 'Aparência e Interface';

  @override
  String get sectionVaultFileHandling => 'Cofre e Gerenciamento de Arquivos';

  @override
  String get masterPasswordTitle => 'Senha Mestra';

  @override
  String get masterPasswordActiveSubtitle =>
      'Ativa — toque no interruptor para remover';

  @override
  String get newPasswordLabel => 'Nova Senha';

  @override
  String get masterPasswordFieldLabel => 'Senha mestra';

  @override
  String get confirmPasswordLabel => 'Confirmar senha';

  @override
  String get setPassword => 'Definir Senha';

  @override
  String get biometricUnlockTitle => 'Desbloqueio Biométrico';

  @override
  String get autoLockContainersTitle => 'Bloqueio Automático de Contêineres';

  @override
  String get autoLockContainersSubtitle =>
      'Bloquear automaticamente os cofres abertos após inatividade';

  @override
  String get autoLockTimeoutLabel => 'Tempo para Bloqueio Automático';

  @override
  String get immediately => 'Imediatamente';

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
  String get customDurationDialogTitle => 'Duração Personalizada';

  @override
  String get sessionOnlyVaultsTitle => 'Não salvar a lista de cofres';

  @override
  String get sessionOnlyVaultsSubtitle =>
      'Mantém os cofres adicionados ou abertos apenas até você fechar o app; nada que os identifique é gravado em disco';

  @override
  String get closeToTrayTitle => 'Fechar para a bandeja';

  @override
  String get closeToTraySubtitle =>
      'Ao fechar a janela, o app fica oculto na bandeja do sistema em vez de sair. Use o menu da bandeja para sair.';

  @override
  String get trayMenuShow => 'Mostrar VaultExplorer';

  @override
  String get trayMenuQuit => 'Sair';

  @override
  String get blockScreenshotsTitle => 'Bloquear Capturas de Tela';

  @override
  String get blockScreenshotsSubtitle =>
      'Impedir capturas de tela e ocultar a pré-visualização em apps recentes';

  @override
  String get blockScreenshotsSubtitleDesktop =>
      'Impedir capturas e gravações de tela';

  @override
  String get scramblePinPadTitle => 'Embaralhar Teclado PIN';

  @override
  String get scramblePinPadSubtitle =>
      'Embaralha os dígitos ao digitar o PIN para desbloquear';

  @override
  String get hidePatternTraceTitle => 'Ocultar Traçado do Padrão';

  @override
  String get hidePatternTraceSubtitle =>
      'Não mostra linhas nem pontos ao desenhar o padrão de desbloqueio';

  @override
  String get keepVaultsRunningInBackgroundTitle =>
      'Manter Cofres Ativos em Segundo Plano';

  @override
  String get keepVaultsRunningInBackgroundSubtitle =>
      'As chaves permanecem na memória até o bloqueio.';

  @override
  String get lightModeTitle => 'Modo Leve (Liberar Memória em Segundo Plano)';

  @override
  String get lightModeSubtitle =>
      'Libera memória fechando a interface do app depois que ele permanece em segundo plano pelo tempo escolhido. Reabrir leva um instante e as alterações não salvas são perdidas.';

  @override
  String get lightModeDelayLabel => 'Fechar a interface após';

  @override
  String get lightModeStatusReady =>
      'Pronto: a interface será fechada após o tempo escolhido em segundo plano.';

  @override
  String get lightModeStatusScreenLock =>
      'Inativo: um cofre desbloqueado se bloqueia após um período de inatividade, o que exige a interface. Defina o fechamento automático dele como “Nunca” ou “Apenas bloqueio de tela”, ou o bloqueio automático geral como “Apenas bloqueio de tela” ou “Imediatamente”.';

  @override
  String get lightModeStatusKeepRunning =>
      'Inativo: ative “Manter Cofres Ativos em Segundo Plano” (ou compartilhe um cofre com outros apps) para que os cofres desbloqueados continuem disponíveis.';

  @override
  String get lightModeStatusUsb => 'Inativo: um cofre USB está desbloqueado.';

  @override
  String get lightModeStatusBusy =>
      'Inativo no momento: há uma operação de arquivos, reprodução de mídia ou gravação em andamento.';

  @override
  String get memoryProfileTitle => 'Uso de memória';

  @override
  String get memoryProfileSubtitle =>
      'Níveis mais baixos liberam memória, mas recarregam as imagens com mais frequência. Automático escolhe um nível de acordo com o dispositivo.';

  @override
  String get memoryProfileAuto => 'Automático';

  @override
  String get memoryProfileLow => 'Baixo';

  @override
  String get memoryProfileBalanced => 'Equilibrado';

  @override
  String get memoryProfileHigh => 'Alto';

  @override
  String get notificationPermissionDeniedMessage =>
      'Permissão de notificações negada. Os cofres continuam abertos, mas sem notificação.';

  @override
  String get discreteModeTitle => 'Modo Disfarce';

  @override
  String get discreteModeActiveSubtitle =>
      'Ativo — o app atualmente aparece como \"Archive Explorer\"';

  @override
  String get discreteModeInactiveSubtitle =>
      'Disfarçar este app como um navegador de arquivos zip na tela inicial';

  @override
  String get enableDiscreteModeTitle => 'Ativar Modo Disfarce?';

  @override
  String get disableDiscreteModeTitle => 'Desativar Modo Disfarce?';

  @override
  String get enableDiscreteModeMessage =>
      'O ícone e o nome do app mudam para \"Archive Explorer\", um navegador e extrator de zip.\n\nPara abrir o cofre, mantenha o título pressionado por 2 segundos.';

  @override
  String get disableDiscreteModeMessage =>
      'O ícone e o nome voltam a \"Vault Explorer\".';

  @override
  String get enable => 'Ativar';

  @override
  String get disable => 'Desativar';

  @override
  String get discreteModeEnabledSnack =>
      'Modo Disfarce ativado. O app será fechado — reabra-o pelo novo ícone.';

  @override
  String get discreteModeDisabledSnack =>
      'Modo Disfarce desativado. O app será fechado — reabra-o pelo novo ícone.';

  @override
  String get failedToChangeDiscreteMode => 'Falha ao alterar o Modo Disfarce';

  @override
  String get cacheDerivedKeysTitle =>
      'Armazenar Chaves Derivadas em Cache por Padrão';

  @override
  String get cacheDerivedKeysSubtitle =>
      'Armazenar o material de chave derivada no Keystore para desbloqueios mais rápidos';

  @override
  String get appThemeLabel => 'Tema do App';

  @override
  String get systemDefault => 'Padrão do Sistema';

  @override
  String get lightTheme => 'Tema Claro';

  @override
  String get darkTheme => 'Tema Escuro';

  @override
  String get useMaterialYouTitle => 'Usar Material You';

  @override
  String get useMaterialYouSubtitle =>
      'Combinar as cores do app com seu papel de parede (Android 12+)';

  @override
  String get sortContainersByLabel => 'Ordenar Contêineres Por';

  @override
  String get autoOpenOnUnlockTitle => 'Abrir Automaticamente ao Desbloquear';

  @override
  String get autoOpenOnUnlockActiveSubtitle =>
      'Abrir automaticamente após desbloquear um cofre';

  @override
  String get autoOpenOnUnlockInactiveSubtitle =>
      'Apenas desbloquear o cofre e permanecer no painel';

  @override
  String get enableJsHtmlTitle => 'Ativar JavaScript no Visualizador HTML';

  @override
  String get jsEnabledSubtitle =>
      'JavaScript ativado para arquivos HTML locais';

  @override
  String get jsDisabledSubtitle =>
      'JavaScript desativado para arquivos HTML locais';

  @override
  String get fastStorageAccessTitle => 'Acesso Rápido ao Armazenamento';

  @override
  String get fastStorageAccessGrantedSubtitle =>
      'Acesso a Todos os Arquivos concedido (velocidade máxima)';

  @override
  String get fastStorageAccessNotGrantedSubtitle =>
      'Conceda Acesso a Todos os Arquivos nas Configurações do Sistema para velocidade ideal';

  @override
  String get showStorageLocationsTitle =>
      'Mostrar locais de armazenamento na barra lateral';

  @override
  String get showStorageLocationsSubtitle =>
      'Mostra Armazenamento local e os locais adicionados. O Armazenamento local exige acesso a todos os arquivos.';

  @override
  String get localStorageCardTitle => 'Armazenamento local';

  @override
  String get enableFastStorageAccessTitle =>
      'Ativar Acesso Rápido ao Armazenamento';

  @override
  String get enableFastStorageAccessMessage =>
      '“Acesso a todos os arquivos” ativa operações diretas com arquivos e acelera os cofres de pasta.';

  @override
  String get disableStorageAccessTitle => 'Desativar Acesso ao Armazenamento';

  @override
  String get disableStorageAccessMessage =>
      'O Android exige desativar “Acesso a todos os arquivos” nas Configurações do sistema. Abrir Configurações?';

  @override
  String get enableStoragePermissionLegacyTitle =>
      'Permitir Acesso ao Armazenamento';

  @override
  String get enableStoragePermissionLegacyMessage =>
      'A permissão de armazenamento ativa operações diretas com arquivos e acelera os cofres de pasta. O Android pedirá confirmação.';

  @override
  String get disableStoragePermissionLegacyMessage =>
      'O Android exige desativar a permissão de armazenamento nas Configurações do sistema. Abrir Configurações?';

  @override
  String get openSettings => 'Abrir Configurações';

  @override
  String get useThisPasswordButton => 'Usar esta senha';

  @override
  String get quickPasswordGeneratorSheetTitle => 'Gerador de senhas';

  @override
  String get androidFileProviderTitle => 'Provedor de Arquivos do Android';

  @override
  String get androidFileProviderSubtitle =>
      'Expor novos contêineres ao Seletor de Arquivos do Android por padrão';

  @override
  String get thumbnailCachingDefaultLabel => 'Cache de Miniaturas (padrão)';

  @override
  String get thumbnailQualityDefaultLabel =>
      'Qualidade das Miniaturas (padrão)';

  @override
  String get fileAssociationsHeader => 'Associações de Arquivos';

  @override
  String get noFileAssociationsYet => 'Nenhuma associação de arquivo salva.';

  @override
  String get defaultActionsHeader =>
      'Ações padrão ao abrir arquivos não convencionais:';

  @override
  String get removeAssociationTooltip => 'Remover associação';

  @override
  String get sectionBackupRestore => 'Backup';

  @override
  String get exportSettingsTitle => 'Exportar configurações';

  @override
  String get exportSettingsSubtitle =>
      'Salva as configurações do app, do gerenciador de arquivos, do player de mídia e do editor de texto em um arquivo. Temas opcionais.';

  @override
  String get importSettingsTitle => 'Importar configurações';

  @override
  String get importSettingsSubtitle =>
      'Restaurar a partir de um arquivo as configurações do app, do gerenciador de arquivos, do reprodutor multimídia e do editor de texto';

  @override
  String get importSettingsConfirmTitle => 'Importar configurações?';

  @override
  String get importSettingsConfirmMessage =>
      'Substitui as configurações do app. Temas e layout são mantidos. Não pode ser desfeito.';

  @override
  String get exportSettingsOnlyTitle => 'Somente configurações';

  @override
  String get exportSettingsOnlySubtitle =>
      'Configurações do app, do gerenciador de arquivos, do reprodutor multimídia e do editor de texto';

  @override
  String get exportSettingsWithSkinsTitle => 'Configurações e skins';

  @override
  String get exportSettingsWithSkinsSubtitle =>
      'Também salva suas skins personalizadas do app';

  @override
  String get importSettingsConfirmFullMessage =>
      'Substitui as configurações do app, do gerenciador de arquivos, do player de mídia e do editor de texto, incluindo o layout. Temas são mantidos. Não pode ser desfeito.';

  @override
  String get importSettingsConfirmFullSkinsMessage =>
      'Substitui as configurações do app, do gerenciador de arquivos, do player de mídia e do editor de texto, incluindo o layout, e adiciona os temas deste arquivo. Temas já existentes são substituídos. Não pode ser desfeito.';

  @override
  String get exportSettingsSuccessMessage => 'Configurações exportadas';

  @override
  String get importSettingsSuccessMessage => 'Configurações importadas';

  @override
  String get exportSettingsErrorMessage =>
      'Não foi possível exportar as configurações';

  @override
  String get importSettingsInvalidFileMessage =>
      'Esse arquivo não é uma exportação de configurações válida';

  @override
  String get sectionDebug => 'Depuração';

  @override
  String get debugLoggingTitle => 'Registro de depuração';

  @override
  String get debugLoggingSubtitle =>
      'Registrar logs de diagnóstico detalhados para operações de contêiner';

  @override
  String get logcatTitle => 'Logcat';

  @override
  String get logcatSubtitle => 'Ver e salvar logs do dispositivo';

  @override
  String logcatSavedMessage(String path) {
    return 'Log salvo em $path';
  }

  @override
  String get logcatSaveErrorMessage => 'Falha ao salvar o log';

  @override
  String get logcatCopiedMessage => 'Log copiado para a área de transferência';

  @override
  String get logcatUnavailableMessage =>
      'O Logcat não está disponível neste dispositivo';

  @override
  String get logcatEmptyMessage => 'Aguardando linhas de log…';

  @override
  String get logcatClearTooltip => 'Limpar log';

  @override
  String get logcatSaveTooltip => 'Salvar log';

  @override
  String get logcatFilterAppOnly => 'Somente App';

  @override
  String get logcatFilterAll => 'Todos os Logs';

  @override
  String get logcatSearchHint => 'Pesquisar logs…';

  @override
  String get logcatClearedMessage => 'Logs limpos';

  @override
  String get logcatCopyTooltip => 'Copiar log';

  @override
  String get retryButton => 'Tentar novamente';

  @override
  String get aboutAppTitle => 'Sobre o VaultExplorer';

  @override
  String get failedToSaveSettings => 'Falha ao salvar as configurações';

  @override
  String get masterPasswordSetSnack => 'Senha mestra definida';

  @override
  String get passwordCannotBeEmpty => 'A senha não pode ficar vazia';

  @override
  String get atLeast4CharsRequired => 'São necessários pelo menos 4 caracteres';

  @override
  String get passwordsDoNotMatch => 'As senhas não coincidem';

  @override
  String get failedToHashPassword =>
      'Falha ao gerar o hash da senha — tente novamente';

  @override
  String get languageLabel => 'Idioma';

  @override
  String get biometricNotAvailable =>
      'Biometria não disponível neste dispositivo';

  @override
  String get biometricsChangedFallbackMessage =>
      'A biometria do dispositivo mudou, então o desbloqueio biométrico foi desativado. Use sua senha.';

  @override
  String get unlockVaultExplorerReason => 'Desbloquear o VaultExplorer';

  @override
  String biometricErrorWithCode(String code) {
    return 'Erro biométrico: $code';
  }

  @override
  String tooManyFailedAttempts(num seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds segundos',
      one: '1 segundo',
    );
    return 'Muitas tentativas malsucedidas. Tente novamente em $_temp0.';
  }

  @override
  String get enterMasterPasswordPrompt => 'Digite sua senha mestra';

  @override
  String incorrectPasswordLockedFor(int seconds, num attempts) {
    String _temp0 = intl.Intl.pluralLogic(
      attempts,
      locale: localeName,
      other: '$attempts tentativas malsucedidas',
      one: '1 tentativa malsucedida',
    );
    return 'Senha incorreta. Bloqueado por ${seconds}s devido a $_temp0.';
  }

  @override
  String incorrectPasswordAttempts(num attempts) {
    String _temp0 = intl.Intl.pluralLogic(
      attempts,
      locale: localeName,
      other: '$attempts tentativas malsucedidas',
      one: '1 tentativa malsucedida',
    );
    return 'Senha incorreta ($_temp0).';
  }

  @override
  String get brandNameNoSpace => 'VaultExplorer';

  @override
  String get enterPasswordSubtitle => 'Digite sua senha mestra para continuar';

  @override
  String get masterPasswordFieldLabelTitleCase => 'Senha Mestra';

  @override
  String get unlock => 'Desbloquear';

  @override
  String get connectAtLeast4Dots => 'Conecte pelo menos 4 pontos';

  @override
  String get patternsDontMatch => 'Os padrões não coincidem — tente novamente';

  @override
  String get drawUnlockPatternTitle => 'Desenhar Padrão de Desbloqueio';

  @override
  String get confirmPatternTitle => 'Confirme seu padrão';

  @override
  String get drawSamePatternAgain => 'Desenhe o mesmo padrão novamente';

  @override
  String get enterAtLeast4Digits => 'Digite pelo menos 4 dígitos';

  @override
  String get pinsDontMatch => 'Os PINs não coincidem — tente novamente';

  @override
  String get createUnlockPinTitle => 'Crie seu PIN de desbloqueio';

  @override
  String get confirmPinTitle => 'Confirme seu PIN';

  @override
  String get enterSamePinAgain => 'Digite o mesmo PIN novamente';

  @override
  String get enterUnlockPinTitle => 'Digite o PIN de Desbloqueio';

  @override
  String get noPinConfiguredMessage =>
      'Nenhum PIN configurado. Digite a senha manualmente.';

  @override
  String pinLockedForSeconds(int seconds) {
    return 'Muitas tentativas malsucedidas. Bloqueado por ${seconds}s.';
  }

  @override
  String get initSecureCredsPinMessage =>
      'Configurando credenciais seguras. Desbloqueie manualmente uma vez para permitir o acesso por PIN.';

  @override
  String get setPinButton => 'Definir PIN';

  @override
  String get changePinButton => 'Alterar PIN';

  @override
  String get pinSetupRequiredBeforeSaving =>
      'Configure um PIN antes de salvar.';

  @override
  String get pinSetupRequiredAboveBeforeSaving =>
      'Configure um PIN acima antes de salvar.';

  @override
  String get verifyPinTitle => 'Verificar PIN';

  @override
  String get incorrectPinError => 'PIN incorreto';

  @override
  String get moreOptionsTooltip => 'Mais opções';

  @override
  String get containerAlreadyMounted => 'Este contêiner já está montado.';

  @override
  String get noVaultFolderFormatDetected =>
      'Nenhum masterkey.cryptomator, gocryptfs.conf ou cryfs.config nesta pasta.';

  @override
  String get savedContainerSettingsNotFound =>
      'As configurações salvas para este contêiner não puderam ser encontradas.';

  @override
  String couldNotUpdateContainerLocation(String error) {
    return 'Não foi possível atualizar o local do contêiner: $error';
  }

  @override
  String filePickerFailed(String error) {
    return 'Falha no seletor de arquivos: $error';
  }

  @override
  String get passwordOrKeyfilesRequired =>
      'Senha ou arquivos-chave necessários';

  @override
  String get incorrectPasswordOrInvalidVault =>
      'Senha incorreta ou cofre inválido';

  @override
  String get incorrectPasswordOrInvalidContainer =>
      'Senha incorreta ou contêiner inválido';

  @override
  String get decryptingLabel => 'Descriptografando…';

  @override
  String get loadingContainerFromStorage =>
      'Carregando contêiner… Contêineres grandes ou na nuvem podem demorar.';

  @override
  String luksKeyslotProgress(int attempted, int total) {
    return 'Tentando slot de chave $attempted de $total…';
  }

  @override
  String get luksKeyslotProgressUnknown => 'Tentando slot de chave…';

  @override
  String bitlockerCredentialProgress(int attempted, int total) {
    return 'Verificando credencial $attempted de $total…';
  }

  @override
  String get bitlockerCredentialProgressUnknown => 'Verificando credencial…';

  @override
  String veracryptAlgoProgress(String algo, String slotName) {
    return 'Tentando $algo ($slotName)…';
  }

  @override
  String get mountContainerTitle => 'Montar Contêiner';

  @override
  String formatContainerLabel(String format) {
    return 'Contêiner $format';
  }

  @override
  String formatVaultLabel(String format) {
    return 'Cofre $format';
  }

  @override
  String get encryptedContainerLabel => 'Contêiner Criptografado';

  @override
  String get tapToSelectVaultFolder =>
      'Toque para selecionar a pasta do cofre…';

  @override
  String get tapToSelectContainerFile =>
      'Toque para selecionar o arquivo contêiner…';

  @override
  String get containerMissingTitle => 'Contêiner Ausente';

  @override
  String get containerMissingExplanation =>
      'O contêiner foi movido ou excluído, ou seu armazenamento está desconectado.';

  @override
  String get retryButtonLabel => 'Tentar novamente';

  @override
  String get locateFileButtonLabel => 'Localizar Arquivo';

  @override
  String get usePasswordButtonLabel => 'Usar Senha';

  @override
  String get authenticateButtonLabel => 'Autenticar';

  @override
  String get usePasswordInsteadButtonLabel => 'Usar Senha em vez disso';

  @override
  String get usingSavedPasswordTooltip => 'Usando senha salva';

  @override
  String get luksKeyfileReplacesPasswordNote =>
      'Para contêineres LUKS, o arquivo-chave substitui a senha.';

  @override
  String get readOnlyModeContainerSubtitle =>
      'Montar sem permitir alterações neste contêiner';

  @override
  String get rememberContainerLabel => 'Lembrar contêiner';

  @override
  String get rememberContainerSubtitle =>
      'Fixar o contêiner no painel para acesso rápido';

  @override
  String get cancelUnlockButtonLabel => 'Cancelar Desbloqueio';

  @override
  String get biometricSubjectContainer => 'contêiner';

  @override
  String get biometricSubjectUsbDrive => 'unidade USB';

  @override
  String get usbNoSavedCredentialsMessage =>
      'Nenhuma senha salva encontrada. Digite-a manualmente.';

  @override
  String get decryptingDriveLabel => 'Descriptografando unidade…';

  @override
  String reconnectUsbDriveTitle(String label) {
    return 'Reconectar \"$label\"';
  }

  @override
  String get unlockUsbDriveTitle => 'Desbloquear Unidade USB';

  @override
  String get noUsbStorageDetectedTitle => 'Nenhum Armazenamento USB Detectado';

  @override
  String authenticateToUnlockPrompt(String subject) {
    return 'Autentique-se para desbloquear $subject';
  }

  @override
  String get noPatternConfiguredMessage =>
      'Nenhum padrão configurado. Digite a senha manualmente.';

  @override
  String patternLockedForSeconds(int seconds) {
    return 'Muitas tentativas malsucedidas. Bloqueado por ${seconds}s.';
  }

  @override
  String get initSecureCredsBiometricMessage =>
      'Configurando credenciais seguras. Desbloqueie manualmente uma vez para permitir o acesso biométrico.';

  @override
  String get initSecureCredsPatternMessage =>
      'Configurando credenciais seguras. Desbloqueie manualmente uma vez para permitir o acesso por padrão.';

  @override
  String get mountExistingContainerTitle => 'Montar contêiner existente';

  @override
  String get mountUsbDriveTitle => 'Montar Unidade USB';

  @override
  String get mountUsbDriveSubtitle =>
      'Desbloquear um contêiner em uma unidade flash OTG';

  @override
  String get formatUsbDriveTitle => 'Formatar unidade USB';

  @override
  String get formatUsbDriveSubtitle =>
      'Apagar uma unidade e criar um novo contêiner criptografado nela';

  @override
  String get createNewContainerTitle => 'Criar novo contêiner';

  @override
  String get lockBeforeRemovingWarning =>
      'Bloqueie o contêiner antes de removê-lo.';

  @override
  String get settingsTooltip => 'Configurações';

  @override
  String get addVaultFabLabel => 'Adicionar cofre';

  @override
  String removedLabelUndo(String label) {
    return '\"$label\" removido';
  }

  @override
  String get undo => 'Desfazer';

  @override
  String get pdfViewerNoSourceProvided => 'Nenhuma fonte de PDF fornecida.';

  @override
  String get pdfViewerFileEmpty => 'O arquivo PDF está vazio ou ilegível.';

  @override
  String get pdfViewerNoDocumentLoaded => 'Nenhum documento PDF carregado.';

  @override
  String get add => 'Adicionar';

  @override
  String get reset => 'Redefinir';

  @override
  String couldNotExpose(String name) {
    return 'Não foi possível expor \"$name\".';
  }

  @override
  String nowAvailableToOtherApps(String name) {
    return '\"$name\" agora está disponível para outros apps.';
  }

  @override
  String couldNotUnmount(String name) {
    return 'Não foi possível desmontar \"$name\".';
  }

  @override
  String pinnedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens fixados',
      one: '1 item fixado',
    );
    return '$_temp0';
  }

  @override
  String unpinnedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens desafixados',
      one: '1 item desafixado',
    );
    return '$_temp0';
  }

  @override
  String get readOnlyThumbnailWarning =>
      'Montagem somente leitura — as miniaturas aparecem, mas não são salvas no contêiner nesta sessão.';

  @override
  String failedLoadingFolder(String type) {
    return 'Falha ao carregar a pasta: $type';
  }

  @override
  String failedToReadArchive(String type) {
    return 'Falha ao ler o arquivo compactado: $type';
  }

  @override
  String get archivePasswordPromptTitle => 'Protegido por senha';

  @override
  String get archivePasswordPromptMessage =>
      'Arquivo protegido por senha. Digite a senha para visualizá-lo.';

  @override
  String get failedToReadFileFromArchive =>
      'Falha ao ler o arquivo do pacote compactado';

  @override
  String failedToExtractFile(String type) {
    return 'Falha ao extrair o arquivo: $type';
  }

  @override
  String get failedToReadSecureItem => 'Falha ao ler o item seguro';

  @override
  String get openFileDialogTitle => 'Abrir Arquivo';

  @override
  String chooseHowToOpen(String name) {
    return 'Escolha como abrir \"$name\":';
  }

  @override
  String get openAsEllipsis => 'Abrir Como…';

  @override
  String get chooseFileTypeToOpenAs =>
      'Escolha o tipo de arquivo para abrir como';

  @override
  String alwaysRememberChoiceExt(String ext) {
    return 'Sempre lembrar a escolha para arquivos .$ext';
  }

  @override
  String get alwaysRememberChoiceNoExt =>
      'Sempre lembrar a escolha para arquivos sem extensão';

  @override
  String get openAsDialogTitle => 'Abrir Como';

  @override
  String get mimeTypeText => 'Texto';

  @override
  String get mimeTypeImage => 'Imagem';

  @override
  String get mimeTypeVideo => 'Vídeo';

  @override
  String get mimeTypeAudio => 'Áudio';

  @override
  String get mimeTypeArchive => 'Arquivo Compactado';

  @override
  String get mimeTypeOther => 'Outro';

  @override
  String get scanningSubfoldersForMedia =>
      'Verificando subpastas em busca de mídia…';

  @override
  String get noMediaFilesFoundRecursive =>
      'Nenhum arquivo de mídia encontrado nesta pasta ou em suas subpastas';

  @override
  String failedToScanSubfolders(String error) {
    return 'Falha ao verificar subpastas: $error';
  }

  @override
  String scanningSubfoldersForMediaProgress(int count) {
    return 'Verificando subpastas em busca de mídia… $count verificadas';
  }

  @override
  String get mediaScanCancelled => 'Verificação de mídia cancelada';

  @override
  String get mediaScanLimitReached =>
      'A verificação parou após muitas pastas. Nenhuma mídia encontrada.';

  @override
  String get noAppFoundForFileType =>
      'Nenhum app encontrado para este tipo de arquivo';

  @override
  String couldNotOpenFile(String name) {
    return 'Não foi possível abrir \"$name\"';
  }

  @override
  String get couldNotShareFiles =>
      'Não foi possível compartilhar os arquivos selecionados';

  @override
  String get readOnlyCantMove =>
      'Contêiner somente leitura — não é possível mover itens.';

  @override
  String get readOnlyCantPaste =>
      'Contêiner somente leitura — não é possível colar itens.';

  @override
  String get clipboardSourceInvalid =>
      'A origem da área de transferência é inválida';

  @override
  String get crossContainerPasteNotConfigured =>
      'A colagem entre contêineres não está configurada.';

  @override
  String get crossContainerPasteRequiresBothMounted =>
      'Os dois contêineres devem permanecer montados para colar entre eles.';

  @override
  String get readOnlyCantDelete =>
      'Contêiner somente leitura — não é possível excluir itens.';

  @override
  String exportedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count arquivos exportados',
      one: '1 arquivo exportado',
    );
    return '$_temp0';
  }

  @override
  String get exportCancelledOrFailed => 'Exportação cancelada ou com falha';

  @override
  String get deleteOriginalTitle => 'Excluir original?';

  @override
  String get deleteOriginalFolderMessage =>
      'Importada. Excluir a pasta original do dispositivo?';

  @override
  String get deleteOriginalFilesMessage =>
      'Importados. Excluir os arquivos originais do dispositivo?';

  @override
  String get keepOriginal => 'Manter original';

  @override
  String get deleteOriginalButton => 'Excluir original';

  @override
  String deletedOriginalCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens originais excluídos',
      one: '1 item original excluído',
    );
    return '$_temp0';
  }

  @override
  String get couldNotDeleteOriginals =>
      'Não foi possível excluir o(s) original(is) com segurança';

  @override
  String get videoCapturedEncrypted => 'Vídeo salvo';

  @override
  String get photoCapturedEncrypted => 'Foto salva';

  @override
  String cameraCaptureFailed(String type) {
    return 'Falha na captura da câmera: $type';
  }

  @override
  String extractAllFilesToFolder(String folder) {
    return 'Extrair todos os arquivos para a pasta \"$folder\"?';
  }

  @override
  String get extract => 'Extrair';

  @override
  String extractedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count arquivos extraídos',
      one: '1 arquivo extraído',
    );
    return '$_temp0';
  }

  @override
  String failedToExtractGeneric(String type) {
    return 'Falha ao extrair: $type';
  }

  @override
  String get archiveSelectionAction => 'Compactar';

  @override
  String get createArchiveTitle => 'Criar arquivo compactado';

  @override
  String failedToArchiveGeneric(String type) {
    return 'Falha ao compactar: $type';
  }

  @override
  String get createArchiveEncryptFilenames => 'Criptografar nomes de arquivo';

  @override
  String get closeSearchTooltip => 'Fechar pesquisa';

  @override
  String get searchInThisFolderTooltip => 'Pesquisar nesta pasta';

  @override
  String get playMediaHereTooltip => 'Reproduzir mídia aqui';

  @override
  String get rootFolderLabel => 'Raiz';

  @override
  String folderPickerFailed(String error) {
    return 'Falha no seletor de pasta: $error';
  }

  @override
  String get addAVaultTitle => 'Adicionar um cofre';

  @override
  String get selectEmptyDestinationFolderFirst =>
      'Selecione primeiro uma pasta de destino vazia';

  @override
  String get passwordRequired => 'É necessária uma senha';

  @override
  String get vaultCreatedSuccessfully => 'Cofre criado com sucesso.';

  @override
  String get vaultCreationFailedEmptyFolder =>
      'Falha ao criar o cofre — a pasta deve estar vazia.';

  @override
  String get unknownErrorOccurred => 'Ocorreu um erro desconhecido';

  @override
  String get containerNameRequired => 'O nome do contêiner é obrigatório';

  @override
  String get enterValidSizeGreaterThanZero =>
      'Insira um tamanho válido maior que 0';

  @override
  String get passwordOrKeyfileRequired =>
      'É necessária uma senha ou pelo menos um arquivo-chave';

  @override
  String get standardVolumePasswordsDoNotMatch =>
      'As senhas do volume padrão não coincidem';

  @override
  String get hiddenVolumePasswordsDoNotMatch =>
      'As senhas do volume oculto não coincidem';

  @override
  String get containerFileCreatedSuccessfully =>
      'Arquivo contêiner criado com sucesso.';

  @override
  String get containerCreationCancelledOrFailed =>
      'Criação do contêiner cancelada ou com falha.';

  @override
  String insufficientSpaceForContainer(String needed, String available) {
    return 'Espaço livre insuficiente. Necessário: $needed; disponível: $available.';
  }

  @override
  String get vaultKindContainerFile => 'Arquivo Contêiner';

  @override
  String get vaultKindFolderVault => 'Cofre de Pasta';

  @override
  String get formatFileSystemLabel => 'Formatar Sistema de Arquivos';

  @override
  String get containerFormatLabel => 'Formato do Contêiner';

  @override
  String get fileNameLabel => 'Nome do Arquivo';

  @override
  String get containerSizeLabel => 'Tamanho do Contêiner';

  @override
  String get unitLabel => 'Unidade';

  @override
  String get passwordFieldLabel => 'Senha';

  @override
  String get confirmPasswordFieldLabelTitleCase => 'Confirmar Senha';

  @override
  String get hiddenVolumeHeader => 'Volume Oculto';

  @override
  String get createHiddenVolumeToggleTitle => 'Criar Volume Oculto';

  @override
  String get createInvisibleSecondaryVolume =>
      'Criar um volume secundário invisível';

  @override
  String get setOuterPasswordFirstToEnable =>
      'Defina a senha ou os arquivos-chave externos primeiro para ativar';

  @override
  String get hiddenPasswordLabel => 'Senha Oculta';

  @override
  String get confirmHiddenPasswordLabel => 'Confirmar Senha Oculta';

  @override
  String get hiddenSizeLabel => 'Tamanho Oculto';

  @override
  String get unitMbMegabytes => 'MB (Megabytes)';

  @override
  String get unitGbGigabytes => 'GB (Gigabytes)';

  @override
  String get hiddenFileSystemLabel => 'Sistema de Arquivos Oculto';

  @override
  String get vaultFormatLabel => 'Formato do Cofre';

  @override
  String get gocryptfsCipherLabel => 'Cifra de Conteúdo';

  @override
  String get gocryptfsNamesRandomIvOption => 'Aleatório por pasta (padrão)';

  @override
  String get gocryptfsNamesDeterministicOption =>
      'Determinístico (para pastas sincronizadas)';

  @override
  String get cryfsCipherLabel => 'Cifra de Conteúdo';

  @override
  String get cryfsBlockSizeLabel => 'Tamanho do Bloco';

  @override
  String get destinationFolderLabel => 'Pasta de Destino';

  @override
  String get selectEmptyFolderLabel => 'Selecione uma pasta vazia';

  @override
  String get tapToChooseVaultLocation =>
      'Toque para escolher onde o cofre será criado…';

  @override
  String get folderVaultLimitationsNote =>
      'Cofres de pasta não oferecem suporte a arquivos-chave, PIM, volumes ocultos nem cifras VeraCrypt/LUKS.';

  @override
  String get createVaultButton => 'Criar Cofre';

  @override
  String get createContainerButton => 'Criar Contêiner';

  @override
  String get vaultCreationInProgressWait =>
      'Criação do cofre em andamento. Aguarde.';

  @override
  String get containerCreationInProgressWait =>
      'Criação do contêiner em andamento. Aguarde.';

  @override
  String get createEncryptedVaultTitle => 'Criar Cofre Criptografado';

  @override
  String get createEncryptedContainerTitle => 'Criar Contêiner Criptografado';

  @override
  String get unitMbShort => 'MB';

  @override
  String get unitGbShort => 'GB';

  @override
  String get couldNotReadDriveCapacity =>
      'Não foi possível ler a capacidade da unidade — insira o tamanho manualmente.';

  @override
  String get selectUsbDriveFirst => 'Selecione uma unidade USB primeiro';

  @override
  String eraseDeviceTitle(String name) {
    return 'Apagar \"$name\"?';
  }

  @override
  String get eraseDeviceMessage =>
      'Apaga permanentemente tudo nesta unidade USB e o substitui por um novo contêiner criptografado. Não pode ser desfeito.';

  @override
  String get eraseAndCreateButton => 'Apagar e Criar';

  @override
  String get usbPermissionRequiredToContinue =>
      'A permissão USB é necessária para continuar';

  @override
  String get usbContainerCreatedSnack =>
      'Contêiner USB criado. Use \"Montar unidade USB\" para desbloqueá-lo.';

  @override
  String get usbContainerCreationFailed => 'Falha na criação do contêiner USB.';

  @override
  String get formattingErasesEverythingWarning =>
      'A formatação apaga tudo na unidade.';

  @override
  String get selectUsbDriveLabel => 'Selecionar Unidade USB';

  @override
  String get noUsbStorageDetected => 'Nenhum armazenamento USB detectado';

  @override
  String get connectOtgDriveToFormat => 'Conecte uma unidade OTG para formatar';

  @override
  String get refreshListButton => 'Atualizar lista';

  @override
  String get readyToFormat => 'Pronto para formatar';

  @override
  String get permissionRequired => 'Permissão necessária';

  @override
  String get readingDriveCapacity => 'Lendo a capacidade da unidade…';

  @override
  String get mustNotExceedDriveCapacity =>
      'Não deve exceder a capacidade real da unidade.';

  @override
  String get quickFormatTitle => 'Formatação Rápida';

  @override
  String get quickFormatDescription =>
      'Ignora o preenchimento com zeros. Mais rápido, mas os dados antigos não são apagados com segurança.';

  @override
  String get eraseAndCreateContainerButton => 'Apagar e Criar Contêiner';

  @override
  String get usbContainerCreationInProgressWait =>
      'Criação do contêiner em andamento. Aguarde.';

  @override
  String get formatUsbDriveScreenTitle => 'Formatar Unidade USB';

  @override
  String get playlistTransitionAnimationLabel =>
      'Animação de Transição da Lista de Reprodução';

  @override
  String get playlistTransitionSlideLabel => 'Deslizar (Padrão)';

  @override
  String get playlistTransitionFadeLabel => 'Esmaecer';

  @override
  String get playlistTransitionZoomLabel => 'Zoom e Escala';

  @override
  String get playlistTransitionDepthLabel => 'Pilha em Profundidade';

  @override
  String get playlistTransitionCubeLabel => 'Cubo 3D';

  @override
  String get playlistTransitionFlipLabel => 'Virada 3D';

  @override
  String get useBackupHeaderToggleTitle => 'Usar cabeçalho de backup';

  @override
  String get useBackupHeaderToggleSubtitle =>
      'Usa o cabeçalho de backup no fim do volume se o principal estiver danificado.';

  @override
  String get keepCurrentOption => 'Manter atual';

  @override
  String get toolExpandVolumeSubtitle =>
      'Aumenta um volume padrão, como o Volume Expander do desktop';

  @override
  String get luksToolsExpandNote =>
      'Faça backup do contêiner primeiro. Compatível com LUKS1 e LUKS2. NTFS e ext2/3/4 podem ser expandidos no local; FAT e exFAT não. O espaço adicionado pode ser preenchido com zeros criptografados. Um arquivo-chave substitui a senha.';

  @override
  String get bitlockerToolsExpandNote =>
      'Faça backup do contêiner primeiro. Isso reescreve os metadados do BitLocker para cobrir o espaço adicionado; teste antes em uma cópia. Funciona com volumes BitLocker totalmente criptografados (Windows 7 ou posterior), como arquivo bruto ou dentro de um VHD/VHDX fixo ou dinâmico. Em imagens de disco, informe o novo tamanho total; o disco virtual e sua última partição (MBR ou GPT) também crescem, então a partição BitLocker deve ser a última. BitLocker To Go e criptografia apenas do espaço usado não são compatíveis. O NTFS pode ser expandido no local; FAT e exFAT não. O espaço adicionado pode ser preenchido com zeros criptografados. Desbloqueie com a senha ou a chave de recuperação de 48 dígitos.';

  @override
  String get bitlockerToolsPasswordLabel => 'Senha ou chave de recuperação';

  @override
  String get toolHiddenInExistingTitle => 'Adicionar volume oculto';

  @override
  String get toolHiddenInExistingSubtitle =>
      'Criar um volume oculto dentro de um volume padrão existente';

  @override
  String get vcToolsNoContainer => 'Nenhum contêiner selecionado';

  @override
  String get vcToolsPasswordLabel => 'Senha do volume';

  @override
  String get vcToolsPimLabel => 'PIM (opcional)';

  @override
  String get vcToolsInitFreeSpace => 'Inicializar novo espaço';

  @override
  String get vcToolsInitFreeSpaceHint =>
      'Preenche o espaço adicionado com dados criptografados para que não se distinga do resto. Desative para uma expansão rápida.';

  @override
  String get vcToolsExpandAction => 'Expandir volume';

  @override
  String get vcToolsExpandNote =>
      'O contêiner é ampliado primeiro; depois o sistema de arquivos ocupa o novo espaço, quando possível (NTFS, ext2/3/4). FAT e exFAT não podem ser expandidos no local; o novo espaço fica não alocado. Faça backup antes.';

  @override
  String get vcToolsExpandDone => 'Volume expandido';

  @override
  String get vcToolsGrowFsToggle => 'Alargar também o sistema de ficheiros';

  @override
  String get vcToolsGrowFsToggleHint =>
      'Permite que volumes NTFS e ext2/3/4 usem o novo espaço imediatamente, sem reformatar.';

  @override
  String get vcToolsGrowFsOnlyAction => 'Alargar apenas o sistema de ficheiros';

  @override
  String get vcToolsFsGrown =>
      'Sistema de ficheiros alargado: o espaço adicionado está pronto a usar.';

  @override
  String get vcToolsFsAlreadyFills =>
      'O sistema de ficheiros já ocupa todo o volume.';

  @override
  String get vcToolsFsUnsupported =>
      'Este sistema de arquivos não pode ser expandido no local (FAT, exFAT). O novo espaço fica não alocado até você reformatar; faça backup dos arquivos antes.';

  @override
  String get vcToolsFsBusy =>
      'Ainda há arquivos abertos. Feche-os, bloqueie o volume e tente novamente “Alargar apenas o sistema de ficheiros”.';

  @override
  String get vcToolsFsNeedsCheck =>
      'O sistema de arquivos precisa ser verificado. Execute “Verificar e Reparar” e depois use “Alargar apenas o sistema de ficheiros”.';

  @override
  String get vcToolsFsFailed =>
      'Não foi possível expandir o sistema de arquivos. O volume em si foi expandido; execute “Verificar e Reparar” antes de usá-lo.';

  @override
  String get vcToolsAnalyzeAction => 'Verificar espaço livre';

  @override
  String get vcToolsMaxHidden => 'Maior volume oculto possível';

  @override
  String get vcToolsNoRoom =>
      'Sem espaço para um volume oculto: o fim do volume externo está em uso.';

  @override
  String get vcToolsHiddenSizeLabel => 'Tamanho do volume oculto (MiB)';

  @override
  String get vcToolsHiddenPasswordLabel => 'Senha do volume oculto';

  @override
  String get vcToolsHiddenConfirmLabel => 'Confirmar senha do volume oculto';

  @override
  String get vcToolsHiddenFsLabel => 'Sistema de arquivos do volume oculto';

  @override
  String get vcToolsQuickFormat => 'Formatação rápida';

  @override
  String get vcToolsCreateHiddenAction => 'Criar volume oculto';

  @override
  String get vcToolsHiddenDone => 'Volume oculto criado';

  @override
  String get vcToolsHiddenNote =>
      'O volume oculto usa o espaço livre no fim do volume externo. Ao gravar no volume externo, monte-o sempre com proteção do volume oculto, ou o volume oculto pode ser sobrescrito.';

  @override
  String get vcToolsPasswordsDiffer => 'As senhas não coincidem.';

  @override
  String get vcToolsInvalidSize => 'Insira um tamanho válido.';

  @override
  String get vcToolsCredentialsRequired =>
      'Insira a senha do volume ou adicione um arquivo de chave.';

  @override
  String get readOnlyModeLabel => 'Modo somente leitura';

  @override
  String get alwaysOpenReadOnlyLabel => 'Sempre somente leitura';

  @override
  String get changePasswordTitle => 'Alterar Senha';

  @override
  String get confirmNewPasswordLabel => 'Confirmar Nova Senha';

  @override
  String get mediaDiagnosticsTitle => 'Diagnóstico de Mídia';

  @override
  String get textEditorReadOnlyIndicatorLabel => 'Somente leitura';

  @override
  String get textEditorCaretScrubberLabel =>
      'Arraste para a esquerda ou direita para mover o cursor';

  @override
  String get textEditorFindTooltip => 'Localizar no arquivo';

  @override
  String get textEditorFindHint => 'Localizar';

  @override
  String get textEditorReplaceHint => 'Substituir';

  @override
  String get textEditorToggleReplaceTooltip => 'Alternar substituir';

  @override
  String get textEditorPreviousMatchTooltip => 'Ocorrência anterior';

  @override
  String get textEditorNextMatchTooltip => 'Próxima ocorrência';

  @override
  String get textEditorCaseSensitiveTooltip =>
      'Diferenciar maiúsculas/minúsculas';

  @override
  String get textEditorRegexTooltip => 'Usar expressão regular';

  @override
  String get textEditorCloseFindTooltip => 'Fechar busca';

  @override
  String get textEditorNoMatches => 'Nenhum resultado';

  @override
  String get textEditorReplaceAllButton => 'Substituir tudo';

  @override
  String get textEditorMoreActionsTooltip => 'Mais ações';

  @override
  String get textEditorGoToLineMenuItem => 'Ir para a linha…';

  @override
  String get textEditorGoToStartMenuItem => 'Ir para o início';

  @override
  String get textEditorGoToEndMenuItem => 'Ir para o fim';

  @override
  String get textEditorFormatDocumentMenuItem => 'Formatar documento';

  @override
  String get textEditorMinifyJsonMenuItem => 'Minificar JSON';

  @override
  String get textEditorFormatFailedMessage =>
      'Não foi possível formatar este arquivo — verifique primeiro se ele é válido';

  @override
  String get textEditorGoToLineDialogTitle => 'Ir para a linha';

  @override
  String get textEditorGoToLineFieldLabel => 'Número da linha';

  @override
  String textEditorGoToLineHelperText(int maxLine) {
    return '1–$maxLine';
  }

  @override
  String textEditorGoToLineInvalidNumber(int maxLine) {
    return 'Digite um número de linha entre 1 e $maxLine';
  }

  @override
  String get goToLineButton => 'Ir';

  @override
  String selectionBarSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens selecionados',
      one: '1 item selecionado',
    );
    return '$_temp0';
  }

  @override
  String get selectAll => 'Selecionar Tudo';

  @override
  String get deselectAll => 'Desmarcar Tudo';

  @override
  String get layoutModeMasonry => 'Mosaico';

  @override
  String get conflictResolutionTitle => 'Conflito de Arquivo';

  @override
  String get replaceExistingFile => 'Substituir arquivo existente';

  @override
  String get sortContainersModeManual => 'Manual (arraste para reordenar)';

  @override
  String get sortContainersModeUnlockStatus =>
      'Status de desbloqueio (desbloqueados primeiro)';

  @override
  String get sortContainersModeNameAZ => 'Nome (A–Z)';

  @override
  String get sortContainersModeNameZA => 'Nome (Z–A)';

  @override
  String get sortContainersModeNewest => 'Mais recentes primeiro';

  @override
  String get sortContainersModeOldest => 'Mais antigos primeiro';

  @override
  String get thumbnailCacheAppCacheLabel => 'Cache do app';

  @override
  String get thumbnailCacheAppCacheDesc =>
      'Criptografadas no cache do app. Rápido; limpo automaticamente quando falta espaço.';

  @override
  String get thumbnailCacheInContainerLabel => 'Dentro do contêiner';

  @override
  String get thumbnailCacheInContainerDesc =>
      'Armazenadas dentro do contêiner criptografado. Protegido, mas as gravações são mais lentas.';

  @override
  String get thumbnailCacheHiddenFolderLabel => 'Pasta oculta';

  @override
  String get thumbnailCacheHiddenFolderDesc =>
      'Armazenadas em uma pasta oculta .thumbcache na raiz. Não é limpa automaticamente.';

  @override
  String get thumbnailCacheDisabledLabel => 'Desativado';

  @override
  String get thumbnailCacheDisabledDesc =>
      'Sem cache em disco. As miniaturas são regeneradas a cada carregamento.';

  @override
  String get unlockContainerTitle => 'Desbloquear Contêiner';

  @override
  String get standardVolumeSlotName => 'Volume Padrão';

  @override
  String get passwordLabel => 'Senha';

  @override
  String get unlockVaultButtonLabel => 'Desbloquear Cofre';

  @override
  String get cryfsStorageAccessWarning =>
      'O CryFS usa milhares de pequenos arquivos de bloco. Sem o Acesso Direto ao Armazenamento, fica bem mais lento.';

  @override
  String get folderVaultStorageAccessWarning =>
      'O Acesso Direto ao Armazenamento está desativado. Cofres de pasta podem ficar mais lentos.';

  @override
  String get unlockDriveButton => 'Desbloquear Unidade';

  @override
  String get selectAllAction => 'Selecionar Tudo';

  @override
  String get clearSelectionAction => 'Limpar Seleção';

  @override
  String get clearSelectionTooltip => 'Limpar seleção';

  @override
  String get selectionOptionsTooltip => 'Opções de seleção';

  @override
  String get readOnlyContainerTooltip => 'Contêiner somente leitura';

  @override
  String get moveAction => 'Mover';

  @override
  String get renameAction => 'Renomear';

  @override
  String get exportToDeviceAction => 'Exportar para o dispositivo';

  @override
  String get openWithAppAction => 'Abrir com App';

  @override
  String get shareAction => 'Compartilhar';

  @override
  String get pinAction => 'Fixar';

  @override
  String get pinSelectedAction => 'Fixar selecionados';

  @override
  String get unpinAction => 'Desafixar';

  @override
  String get unpinSelectedAction => 'Desafixar selecionados';

  @override
  String get documentProviderSettingsMenu =>
      'Configurações do Provedor de Documentos';

  @override
  String get exposeAsDocumentProviderMenu =>
      'Expor como Provedor de Documentos';

  @override
  String get searchInThisFolderHint => 'Pesquisar nesta pasta…';

  @override
  String get clearTooltip => 'Limpar';

  @override
  String get backToDashboardTooltip => 'Voltar ao painel';

  @override
  String get cancelPasteButton => 'Cancelar colagem';

  @override
  String get cancelImportButton => 'Cancelar importação';

  @override
  String get continueButton => 'Continuar';

  @override
  String get skipButton => 'Ignorar';

  @override
  String get keepBothButton => 'Manter ambos';

  @override
  String get clearAllButton => 'Limpar tudo';

  @override
  String get autoMountWhenUnlocksTitle =>
      'Montar automaticamente ao desbloquear o contêiner';

  @override
  String get autoMountWhenUnlocksSubtitle =>
      'Expor esta pasta automaticamente novamente na próxima vez';

  @override
  String get unmountButton => 'Desmontar';

  @override
  String get filtersMenuItem => 'Filtros';

  @override
  String get sortOptionsTooltip => 'Opções de ordenação';

  @override
  String get layoutOptionsTooltip => 'Opções de layout';

  @override
  String get lockContainerTooltip => 'Bloquear contêiner';

  @override
  String get renameTooltip => 'Renomear';

  @override
  String get cancelUpdatingPasswordTooltip => 'Cancelar atualização da senha';

  @override
  String get unlockSettingsButton => 'Configurações de Desbloqueio';

  @override
  String get updateSavedCredentialsButton => 'Atualizar Credenciais Salvas';

  @override
  String get verifyCredentialsTitle => 'Verificar Credenciais';

  @override
  String get verifyButton => 'Verificar';

  @override
  String get displayNameTitle => 'Nome de Exibição';

  @override
  String get containerNameHint => 'Nome do contêiner';

  @override
  String get deleteFileDialogTitle => 'Excluir arquivo?';

  @override
  String get deleteFilePermanentWarning =>
      'Esta ação é permanente e não pode ser desfeita.';

  @override
  String get unsavedChangesTitle => 'Alterações Não Salvas';

  @override
  String get unsavedChangesMessage =>
      'Alterações não salvas. Salvar antes de fechar?';

  @override
  String get discardButton => 'Descartar';

  @override
  String get decryptingFileContent =>
      'Descriptografando o conteúdo do arquivo...';

  @override
  String get cannotOpenFile => 'Não é possível abrir o arquivo';

  @override
  String get changesSavedSuccessfully => 'Alterações salvas com sucesso';

  @override
  String saveFailedWithError(String error) {
    return 'Falha ao salvar: $error';
  }

  @override
  String linesCount(int count) {
    return 'Linhas: $count';
  }

  @override
  String charsCount(int count) {
    return 'Caracteres: $count';
  }

  @override
  String get textEditorDecryptFailedMessage =>
      'Falha ao descriptografar o arquivo do cofre.';

  @override
  String get textEditorInvalidTextFileMessage =>
      'O arquivo não parece ser um arquivo de texto válido.';

  @override
  String get textEditorWriteBackFailedMessage =>
      'Falha ao regravar o arquivo no cofre.';

  @override
  String get markdownViewerPreviewTooltip => 'Pré-visualizar';

  @override
  String get markdownEmptyPreviewMessage => 'Nada para pré-visualizar ainda.';

  @override
  String get backTooltip => 'Voltar';

  @override
  String get forwardTooltip => 'Avançar';

  @override
  String get reloadTooltip => 'Recarregar';

  @override
  String get optionsTooltip => 'Opções';

  @override
  String get htmlViewerErrorTitle => 'Não é possível exibir esta página';

  @override
  String get htmlViewerLoadFailedMessage => 'Falha ao carregar o arquivo';

  @override
  String get enableJavaScriptDialogTitle => 'Ativar JavaScript?';

  @override
  String get enableJavaScriptDialogMessage =>
      'A página poderá executar seus próprios scripts locais. Continua sem acesso à rede.';

  @override
  String get disableJavaScriptMenu => 'Desativar JavaScript';

  @override
  String get enableJavaScriptMenu => 'Ativar JavaScript';

  @override
  String get enterFullscreenMenu => 'Entrar em Tela Cheia';

  @override
  String get thisFolderMenu => 'Esta Pasta';

  @override
  String get allInclSubfoldersMenu => 'Tudo (Incl. Subpastas)';

  @override
  String get disableShuffleMenu => 'Desativar Aleatório';

  @override
  String get shufflePlaylistMenu => 'Reproduzir Lista Aleatoriamente';

  @override
  String get playlistOptionsTooltip => 'Opções da Lista de Reprodução';

  @override
  String get screenOrientationMenu => 'Orientação da Tela';

  @override
  String get playlistTransitionMenu => 'Transição da Lista de Reprodução';

  @override
  String get renameFileMenu => 'Renomear Arquivo';

  @override
  String get deleteFileMenu => 'Excluir Arquivo';

  @override
  String get thumbnailCarouselTooltip => 'Carrossel de Miniaturas';

  @override
  String get advancedSettingsTooltip => 'Configurações Avançadas';

  @override
  String get previousTooltip => 'Anterior';

  @override
  String get nextTooltip => 'Próximo';

  @override
  String get diagnosticsCopiedToClipboard =>
      'Diagnóstico copiado para a área de transferência';

  @override
  String get diagnosticsErrorLabel => 'Erro';

  @override
  String get diagnosticsStateBuffering => 'Armazenando em buffer';

  @override
  String get diagnosticsStatePlaying => 'Reproduzindo';

  @override
  String get diagnosticsStatePaused => 'Pausado';

  @override
  String get rotate90Label => 'Girar 90°';

  @override
  String get imageFitModeLabel => 'Modo de Ajuste da Imagem';

  @override
  String get slideshowDelayLabel => 'Atraso da Apresentação de Slides';

  @override
  String get playbackSpeedLabel => 'Velocidade de Reprodução';

  @override
  String get subtitlesLabel => 'Legendas';

  @override
  String get playbackSettingsTitle => 'Configurações de Reprodução';

  @override
  String get imageFitContain => 'Conter';

  @override
  String get imageFitWidth => 'Ajustar à Largura';

  @override
  String get imageFitHeight => 'Ajustar à Altura';

  @override
  String nSecondsDelay(int n) {
    return '$n segundos';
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
  String get sourceCodeTooltip => 'Código-fonte';

  @override
  String get donateTooltip => 'Doar';

  @override
  String get shareAppTooltip => 'Compartilhar App';

  @override
  String get resetToDefaultsTooltip => 'Redefinir para o padrão';

  @override
  String get staticLabel => 'Estático';

  @override
  String get unmuteTooltip => 'Ativar som';

  @override
  String get muteTooltip => 'Sem som';

  @override
  String get clearThumbnailCacheDialogTitle => 'Limpar Cache de Miniaturas?';

  @override
  String get clearThumbnailCacheDialogMessage =>
      'Exclui as miniaturas em cache deste cofre. Elas são recriadas ao navegar pelas mídias.';

  @override
  String get clearCacheButton => 'Limpar Cache';

  @override
  String get appCacheClearedUnlockMessage =>
      'Cache do app limpo. Desbloqueie o contêiner para limpar o cache interno.';

  @override
  String get allThumbnailCachesClearedMessage =>
      'Todos os caches de miniaturas foram limpos com sucesso.';

  @override
  String get appCacheClearedContainerFailedMessage =>
      'Cache do app limpo, mas falhou ao limpar dentro do contêiner.';

  @override
  String get failedToClearThumbnailCachesMessage =>
      'Falha ao limpar os caches de miniaturas.';

  @override
  String get authenticateToModifySettingsPrompt =>
      'Autentique-se para modificar as configurações';

  @override
  String get usbVaultSettingsTitle => 'Configurações do Cofre USB';

  @override
  String get vaultSettingsTitle => 'Configurações do Cofre';

  @override
  String get generalSectionHeader => 'Geral';

  @override
  String get securityCredentialsSectionHeader => 'Segurança e Credenciais';

  @override
  String get securityOptionsLockedTitle => 'Opções de Segurança Bloqueadas';

  @override
  String get authenticateOriginalCredentialsMessage =>
      'Autentique-se com as credenciais originais para alterar as configurações de segurança.';

  @override
  String get unlockCredentialsLabel => 'Credenciais de Desbloqueio';

  @override
  String get unavailableSuffixLabel => '(Indisponível)';

  @override
  String get patternSetupRequiredBeforeSaving =>
      'Configure um padrão antes de salvar.';

  @override
  String get changePatternButton => 'Alterar Padrão';

  @override
  String get setPatternButton => 'Definir Padrão';

  @override
  String get cacheDerivedKeyLabel => 'Armazenar Chave Derivada em Cache';

  @override
  String get cryfsSkipScryptKdfSubtitle =>
      'Ignorar o KDF scrypt do CryFS na próxima vez (chave mantida no Android Keystore)';

  @override
  String get reuseKeyMaterialKeystoreSubtitle =>
      'Reutilizar material de chave no Android Keystore';

  @override
  String nDays(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias',
      one: '1 dia',
    );
    return '$_temp0';
  }

  @override
  String get cacheDerivedKeyLifetimeTitle => 'Duração da chave em cache';

  @override
  String get cacheDerivedKeyLifetimeNever => 'Até eu desativar';

  @override
  String cacheDerivedKeyLifetimeExpiresOn(String date) {
    return 'Removida automaticamente em $date';
  }

  @override
  String get pinAlgorithmSkipAutoDetectSubtitle =>
      'Fixar algoritmo para pular a detecção automática ao desbloquear.';

  @override
  String get changeContainerPasswordTitle => 'Alterar Senha do Contêiner';

  @override
  String get bitlockerCredentialsChangeNotSupportedMessage =>
      'As credenciais do BitLocker não podem ser alteradas aqui. Use \"Gerenciar BitLocker\" no Windows.';

  @override
  String get systemIntegrationSectionHeader => 'Sistema e Integração';

  @override
  String get autoLockDurationLabel => 'Duração do Bloqueio Automático';

  @override
  String get neverAutoLockOptionSubtitle =>
      'Permanece aberto mesmo quando o app é bloqueado ou a tela se apaga';

  @override
  String get defaultAutoLockOptionSubtitle =>
      'Segue as configurações de bloqueio automático e de bloqueio de tela do app';

  @override
  String get exposeContentToFilePickerSubtitle =>
      'Expor o conteúdo ao Seletor de Arquivos do Sistema quando desbloqueado';

  @override
  String get thumbnailStorageSectionHeader => 'Armazenamento de Miniaturas';

  @override
  String get cacheModeLabel => 'Modo de Cache';

  @override
  String get useGlobalDefaultSubtitle => 'Usar padrão global';

  @override
  String get thumbnailQualityLabel => 'Qualidade das Miniaturas';

  @override
  String get clearThumbnailCacheTitle => 'Limpar Cache de Miniaturas';

  @override
  String get vaultInformationSectionHeader => 'Informações do Cofre';

  @override
  String get vaultInformationTileTitle => 'Ver Detalhes do Cofre';

  @override
  String get vaultInfoLocationLabel => 'Localização';

  @override
  String get vaultInfoRequiresUnlockTitle => 'Desbloqueio Necessário';

  @override
  String get vaultInfoRequiresUnlockMessage =>
      'Desbloqueie este cofre para ver seus detalhes técnicos.';

  @override
  String get vaultInfoLoadFailedTitle =>
      'Não Foi Possível Carregar as Informações do Cofre';

  @override
  String get vaultInfoLoadFailedMessage =>
      'Algo deu errado ao ler os detalhes deste cofre.';

  @override
  String get vaultInfoVolumeSizeLabel => 'Tamanho do Volume';

  @override
  String get vaultInfoFileSystemLabel => 'Sistema de Arquivos';

  @override
  String get vaultInfoReadOnlyLabel => 'Somente Leitura';

  @override
  String get vaultInfoLuksVersionLabel => 'Versão do LUKS';

  @override
  String get vaultInfoSectorSizeLabel => 'Tamanho do Setor';

  @override
  String get vaultInfoVaultFormatLabel => 'Formato do Cofre';

  @override
  String get vaultInfoCipherComboLabel => 'Combinação de Cifras';

  @override
  String get vaultInfoShorteningThresholdLabel =>
      'Limite de Encurtamento de Nome de Arquivo';

  @override
  String get vaultInfoFormatVersionLabel => 'Versão do Formato';

  @override
  String get vaultInfoContentCipherLabel => 'Cifra de Conteúdo';

  @override
  String get vaultInfoFilenameEncryptionLabel => 'Nomes de Arquivos';

  @override
  String get vaultInfoPlaintextNamesValue => 'Não criptografados';

  @override
  String get vaultInfoEncryptedNamesValue => 'Criptografados';

  @override
  String get vaultInfoBlockCipherLabel => 'Cifra de Bloco';

  @override
  String get vaultInfoCreatedWithVersionLabel => 'Criado Com';

  @override
  String get vaultInfoLastOpenedWithVersionLabel => 'Última Abertura Com';

  @override
  String get vaultInfoYesValue => 'Sim';

  @override
  String get vaultInfoNoValue => 'Não';

  @override
  String get vaultInfoBitlockerNote =>
      'Os metadados do cabeçalho do BitLocker não são analisados, então os detalhes de cifra e versão não estão disponíveis.';

  @override
  String get patternSetupRequiredAboveBeforeSaving =>
      'Configure um padrão acima antes de salvar.';

  @override
  String get passwordOrCacheDerivedKeyRequiredMessage =>
      'Este método de desbloqueio exige uma senha, ou \"Armazenar Chave Derivada em Cache\" com arquivos-chave.';

  @override
  String get saveConfigurationButton => 'Salvar Configuração';

  @override
  String get incorrectPatternError => 'Padrão incorreto';

  @override
  String get verifyPatternTitle => 'Verificar Padrão';

  @override
  String get verificationFailedError => 'Falha na verificação';

  @override
  String get incorrectCredentialsError => 'Credenciais incorretas';

  @override
  String get containerPasswordOptionalLabel =>
      'Senha do contêiner (opcional para apenas arquivo-chave)';

  @override
  String get pimOptionalLabel => 'PIM (opcional)';

  @override
  String get usbDriveLockedLabel => 'Unidade USB · Bloqueada';

  @override
  String get lockedContainerLabel => 'Contêiner bloqueado';

  @override
  String get operationInProgressWaitMessage =>
      'Uma operação está em andamento. Aguarde antes de bloquear.';

  @override
  String lockFailedMessage(String errorType) {
    return 'Falha ao bloquear: $errorType';
  }

  @override
  String get newPasswordOrKeyfilesRequired =>
      'É necessária uma nova senha ou arquivos-chave.';

  @override
  String get newPasswordsDoNotMatch => 'As novas senhas não coincidem.';

  @override
  String get passwordChangedSuccessfullyMessage =>
      'Senha alterada com sucesso.';

  @override
  String get failedToChangePasswordMessage =>
      'Falha ao alterar a senha. Verifique as credenciais antigas.';

  @override
  String get currentCredentialsSectionHeader => 'Credenciais Atuais';

  @override
  String get oldPasswordLabel => 'Senha Antiga';

  @override
  String get oldPimOptionalLabel => 'PIM Antigo (Opcional)';

  @override
  String get newCredentialsSectionHeader => 'Novas Credenciais';

  @override
  String get newPimOptionalLabel => 'Novo PIM (Opcional)';

  @override
  String get noContainersYetTitle => 'Nenhum contêiner ainda';

  @override
  String get dashboardEmptyStateMessage =>
      'Monte um contêiner VeraCrypt, conecte uma unidade USB ou crie um novo cofre.';

  @override
  String get sortFieldName => 'Nome';

  @override
  String get sortFieldSize => 'Tamanho';

  @override
  String get sortFieldType => 'Tipo';

  @override
  String get sortFieldDate => 'Data';

  @override
  String get layoutModeDetailedList => 'Lista Detalhada';

  @override
  String get layoutModeCompactList => 'Lista Compacta';

  @override
  String get layoutModeGalleryGrid => 'Grade de Galeria';

  @override
  String get galleryModeAction => 'Galeria';

  @override
  String get galleryModeTooltip => 'Modo galeria';

  @override
  String get optionsAction => 'Opções';

  @override
  String get optionsActionTooltip => 'Opções';

  @override
  String get dateToday => 'Hoje';

  @override
  String get dateYesterday => 'Ontem';

  @override
  String get dateEarlier => 'Anteriormente';

  @override
  String get readOnlyCantDeleteTooltip =>
      'Somente leitura — não é possível excluir';

  @override
  String get readOnlyCantMoveTooltip =>
      'Somente leitura — não é possível mover';

  @override
  String get readOnlyCantRenameTooltip =>
      'Somente leitura — não é possível renomear';

  @override
  String sizeCalculatingWithBytesLabel(String bytes) {
    return '$bytes (calculando…)';
  }

  @override
  String get sizeCalculatingLabel => 'calculando…';

  @override
  String get editSecureItemsToRenameMessage =>
      'Edite itens seguros para renomeá-los';

  @override
  String get vaultItemsCannotBeOpenedExternallyMessage =>
      'Itens do cofre não podem ser abertos em apps externos';

  @override
  String get itemsCannotBeSharedMessage =>
      'Esses itens não podem ser compartilhados com outros apps';

  @override
  String get mountedReadOnlyTooltip => 'Montado somente leitura';

  @override
  String get readOnlyBadgeAbbreviation => 'SL';

  @override
  String freeSpaceLabel(String bytes) {
    return '$bytes livres';
  }

  @override
  String get filteredLabel => 'filtrado';

  @override
  String statsFolderCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pastas',
      one: '1 pasta',
    );
    return '$_temp0';
  }

  @override
  String statsFileCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count arquivos',
      one: '1 arquivo',
    );
    return '$_temp0';
  }

  @override
  String get filterAllFilesOption => 'Todos os Arquivos';

  @override
  String get filterImagesOption => 'Imagens';

  @override
  String get filterVideosOption => 'Vídeos';

  @override
  String get filterAudioOption => 'Áudio';

  @override
  String get filterDocumentsOption => 'Documentos';

  @override
  String get folderExposedAsStorageExplanation =>
      'Esta pasta é exposta como local de armazenamento, então outros apps podem navegar pelos arquivos dela.';

  @override
  String conflictItemsAlreadyExistTitle(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens já existem',
      one: '1 item já existe',
    );
    return '$_temp0';
  }

  @override
  String get conflictResolutionSubtitle =>
      'Escolha uma ação para cada item ou aplique uma a todos.';

  @override
  String get skipAllChipLabel => 'Ignorar todos';

  @override
  String get overwriteAllChipLabel => 'Substituir todos';

  @override
  String get overwriteItemDropdownLabel => 'Substituir';

  @override
  String get overwriteFolderDropdownLabel => 'Substituir pasta';

  @override
  String get fileOpsTransfersInProgressTitle => 'Transferências em andamento';

  @override
  String get fileOpsRecentTransfersTitle => 'Transferências recentes';

  @override
  String get fileOpsNoRecentTransfersMessage => 'Nenhuma transferência recente';

  @override
  String get fileOpsNoRecentTransfersSubtitle =>
      'Cópias, movimentações e exclusões aparecerão aqui enquanto estiverem em execução.';

  @override
  String fileOpsShowDetailsLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get fileOpsDismissTooltip => 'Dispensar';

  @override
  String fileOpsItemsFailedLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens falharam:',
      one: '1 item falhou:',
    );
    return '$_temp0';
  }

  @override
  String fileOpsMoreItemsLabel(num count) {
    return '+ $count mais';
  }

  @override
  String get transferActivityTooltip => 'Transferências';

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
    return 'Erro ao ler o arquivo: $error';
  }

  @override
  String get archivePreviewNotAvailableMessage =>
      'Visualização não disponível para este tipo de arquivo.';

  @override
  String get avifFailedToRenderMessage => 'Falha ao renderizar AVIF';

  @override
  String get encryptedImageLoadFailedMessage =>
      'Falha ao carregar imagem criptografada';

  @override
  String encryptedImageLoadFailedWithReasonMessage(String error) {
    return 'Falha ao carregar imagem criptografada: $error';
  }

  @override
  String get imagePreviewTooLargeMessage =>
      'Esta imagem é muito grande para pré-visualização';

  @override
  String get imagePreviewOutOfMemoryMessage =>
      'Memória insuficiente para pré-visualizar esta imagem. Feche outros apps e tente novamente.';

  @override
  String get invalidOrCorruptedImageMessage =>
      'Formato de imagem inválido ou corrompido.';

  @override
  String mediaViewerPlaylistPositionLabel(num current, num total) {
    return '$current de $total';
  }

  @override
  String mediaViewerPlaylistPositionScanningLabel(num current, num total) {
    return '$current de $total  ·  verificando…';
  }

  @override
  String get mediaViewerScanningLabel => 'Verificando…';

  @override
  String get mediaFileDeletedMessage => 'Arquivo excluído com sucesso';

  @override
  String get mediaFileDeleteFailedMessage => 'Falha ao excluir o arquivo';

  @override
  String get mediaFileRenamedMessage => 'Arquivo renomeado com sucesso';

  @override
  String get aboutScreenTitle => 'Sobre';

  @override
  String get couldNotOpenLinkMessage => 'Não foi possível abrir o link';

  @override
  String get fileManagerSettingsTitle =>
      'Configurações do Gerenciador de Arquivos';

  @override
  String get showMediaThumbnailsLabel => 'Mostrar Miniaturas de Mídia';

  @override
  String get showMediaThumbnailsDesc =>
      'Mostra miniaturas de imagens e vídeos na visualização em lista';

  @override
  String get showFileNamesLabel => 'Mostrar Nomes de Arquivos';

  @override
  String get showFileNamesDesc =>
      'Exibir rótulos de texto sob os itens na visualização em grade';

  @override
  String get showBreadcrumbBarLabel => 'Mostrar Barra de Navegação';

  @override
  String get showBreadcrumbBarDesc =>
      'Barra de navegação de caminho na parte superior do navegador';

  @override
  String get showStatsBarLabel => 'Mostrar Barra de Estatísticas';

  @override
  String get showStatsBarDesc =>
      'Banner com contagem de arquivos e espaço livre';

  @override
  String get autoStartPlaylistModeLabel =>
      'Iniciar Modo de Lista Automaticamente';

  @override
  String get autoStartPlaylistModeDesc =>
      'Inicia no modo de playlist ao abrir um item de mídia';

  @override
  String get showPlaylistCarouselLabel =>
      'Mostrar Carrossel da Lista de Reprodução';

  @override
  String get pauseLabel => 'Pausar';

  @override
  String get playLabel => 'Reproduzir';

  @override
  String get emptyFolderTitle => 'Pasta Vazia';

  @override
  String get emptyFolderMessage =>
      'Use a ação Adicionar para criar arquivos ou importar do dispositivo.';

  @override
  String get noResultsTitle => 'Nenhum resultado';

  @override
  String noResultsForQueryMessage(String query) {
    return 'Nada nesta pasta corresponde a \"$query\".';
  }

  @override
  String get playlistScrollModeMenu => 'Modo de Rolagem da Lista de Reprodução';

  @override
  String get playlistScrollHorizontalLabel => 'Horizontal';

  @override
  String get playlistScrollVerticalPageLabel => 'Vertical Paginado';

  @override
  String get playlistScrollVerticalContinuousLabel => 'Vertical Contínuo';

  @override
  String get redoTooltip => 'Refazer';

  @override
  String get autosavingLabel => 'Salvando automaticamente…';

  @override
  String get savingLabel => 'Salvando…';

  @override
  String cameraDisconnectedError(String message) {
    return 'Câmera desconectada: $message';
  }

  @override
  String get unknownErrorFallback => 'erro desconhecido';

  @override
  String get panoramaModeWide => 'Amplo';

  @override
  String get panoramaStitching => 'A juntar imagens…';

  @override
  String panoramaShotCount(int count) {
    return 'Fotos: $count';
  }

  @override
  String get panoramaWaitingForMotionSensor =>
      'A aguardar o sensor de movimento…';

  @override
  String get panoramaStartSphereHint =>
      'Toque no obturador e aponte para cada ponto';

  @override
  String get panoramaStartWideHint =>
      'Toque no obturador e faça um movimento suave';

  @override
  String get panoramaHoldStillHint => 'Mantenha-se imóvel…';

  @override
  String get panoramaKeepVerticallyAlignedHint =>
      'Mantenha o alinhamento vertical';

  @override
  String get panoramaKeepLevelHint => 'Mantenha o telemóvel nivelado';

  @override
  String get panoramaAimAtDotOrHoldStillHint =>
      'Aponte para um ponto (ou fique imóvel para fotografar)';

  @override
  String get panoramaSlowDownHint => 'Abrande';

  @override
  String get panoramaAimAtDotHint => 'Aponte para um ponto';

  @override
  String panoramaFollowLineHint(String done) {
    return 'Siga a linha — toque em $done para terminar';
  }

  @override
  String get panoramaNoMotionSensorError =>
      'Este dispositivo não tem sensor de movimento para panoramas';

  @override
  String get panoramaRearCameraRequiredError =>
      'Os panoramas requerem a câmara traseira';

  @override
  String get panoramaNotEnoughPhotosError =>
      'Fotos insuficientes. Continue o movimento por mais algum tempo.';

  @override
  String get panoramaStitchFailedError => 'Não foi possível juntar o panorama';

  @override
  String get cameraPermissionsRequiredMessage =>
      'Permissões de câmera e microfone necessárias.';

  @override
  String cameraErrorMessage(String error) {
    return 'Erro na câmera: $error';
  }

  @override
  String get cameraPhotoCaptureFailedMessage => 'Falha ao capturar a foto';

  @override
  String get cameraRecordingFailedMessage => 'Falha na gravação';

  @override
  String cameraRecordingFailedWithReasonMessage(String error) {
    return 'Falha na gravação: $error';
  }

  @override
  String get cameraRecordingTooShortMessage =>
      'A gravação foi muito curta para ser salva';

  @override
  String get cameraCouldNotSaveRecordingMessage =>
      'Não foi possível salvar a gravação';

  @override
  String get cameraCouldNotSaveCaptureMessage =>
      'Não foi possível salvar a captura. Ela continua disponível para tentar novamente.';

  @override
  String get cameraNotEnoughVaultSpaceMessage =>
      'Espaço insuficiente no cofre. Libere espaço e tente novamente.';

  @override
  String cameraCouldNotSaveRecordingWithReasonMessage(String error) {
    return 'Não foi possível salvar a gravação: $error';
  }

  @override
  String get aboutApplicationSectionHeader => 'Aplicativo';

  @override
  String get aboutTagline =>
      'Gratuito · Código Aberto · Cofre Criptografado Offline';

  @override
  String get aboutVersionTitle => 'Versão';

  @override
  String aboutVersionSubtitle(String version) {
    return 'v$version';
  }

  @override
  String get aboutWhatsNewTitle => 'Novidades';

  @override
  String get aboutWhatsNewSubtitle =>
      'Veja as mudanças recentes e notas de versão';

  @override
  String get aboutPrivacySecurityTitle => 'Privacidade e Segurança';

  @override
  String get aboutPrivacySecuritySubtitleDesktop =>
      'Sem telemetria, a descriptografia ocorre na memória';

  @override
  String get aboutPrivacySheetSubtitleDesktop =>
      'Sem telemetria, descriptografia na memória e o que o sistema ainda pode manter';

  @override
  String get aboutPrivacySecuritySubtitle =>
      'Sem acesso à rede, a descriptografia ocorre na memória';

  @override
  String get aboutSupportedFormatsSectionHeader => 'Formatos Suportados';

  @override
  String get aboutVeraCryptLuksTitle => 'VeraCrypt e LUKS1/2';

  @override
  String get aboutVeraCryptLuksSubtitle =>
      'Volumes padrão e ocultos, PIM personalizado, arquivos-chave, xts-plain64, Argon2id/i';

  @override
  String get aboutBitLockerTitle => 'BitLocker e BitLocker To Go';

  @override
  String get aboutBitLockerSubtitle =>
      'Suporte a senhas de usuário e chave de recuperação numérica de 48 dígitos';

  @override
  String get aboutDirectoryVaultsTitle => 'Cofres de Pasta';

  @override
  String get aboutDirectoryVaultsSubtitle =>
      'Cryptomator (v7/v8 SIV_GCM e SIV_CTRMAC), gocryptfs (v2 AES-GCM, XChaCha20 e AES-SIV), CryFS (v0.10+, 21 cifras)';

  @override
  String get aboutVhdTitle => 'Discos Rígidos Virtuais (VHD / VHDX)';

  @override
  String get aboutVhdSubtitle =>
      'Tradução BAT para imagens de disco fixas e dinâmicas expansíveis';

  @override
  String get aboutNativeCoreEngineSectionHeader => 'Mecanismo Nativo Principal';

  @override
  String get aboutCompiledLibrariesTitle => 'Bibliotecas C++ Compiladas';

  @override
  String get aboutCompiledLibrariesBody =>
      '• BoringSSL (Criptografia por Hardware ARMv8 e SHA-2)\n• libavif e libgav1 (Decodificador Nativo de Imagem AVIF)\n• libarchive v3.8.9 (Mecanismo de Arquivos ZIP, 7-Zip, RAR e TAR)\n• ChaN FatFs v4.0.4 (FAT12/16/32 e exFAT)\n• Tuxera NTFS-3G e mkntfs embutido\n• e2fsprogs v1.47.4 libext2fs (ext2/ext3/ext4)\n• Dislocker Virtual I/O (BitLocker FVE / To Go)\n• VeraCrypt 1.26.29 (Twofish, Serpent, Camellia, Kuznyechik, Whirlpool, Streebog, BLAKE2s, Argon2id/i)\n• ZXing-C++ v3.1.1 (leitura de códigos QR)\n• cJSON v1.7.18 (metadados LUKS2 e Cryptomator)';

  @override
  String get aboutCommunitySectionHeader => 'Comunidade e Código Aberto';

  @override
  String get aboutReportIssueTitle => 'Relatar um Problema';

  @override
  String get aboutReportIssueSubtitle =>
      'Encontrou um bug? Envie um relato no GitHub';

  @override
  String get reportIssueSheetTitle => 'Reportar um Problema';

  @override
  String get reportIssueSheetSubtitle =>
      'Escolha a opção mais próxima — abre um formulário do GitHub preenchido';

  @override
  String get reportIssueBugTitle => 'Relatório de Bug';

  @override
  String get reportIssueContainerTitle => 'Problema de Contêiner/Cofre';

  @override
  String get reportIssueContainerSubtitle =>
      'Problema de desbloqueio, montagem ou específico do formato';

  @override
  String get reportIssueFeatureTitle => 'Solicitação de Recurso';

  @override
  String get reportIssueOtherTitle => 'Outra Coisa';

  @override
  String get reportIssueOtherSubtitle => 'Ver todos os modelos no GitHub';

  @override
  String get aboutContributorsTitle => 'Contribuidores';

  @override
  String get aboutContributorsSubtitle =>
      'Pessoas que ajudaram a construir o VaultExplorer';

  @override
  String get aboutLicensesTitle => 'Licenças de Código Aberto';

  @override
  String get aboutLicensesSubtitle =>
      'Bibliotecas de terceiros usadas neste app';

  @override
  String get aboutFooterMadeWithLove => 'Feito com ❤ pela privacidade.';

  @override
  String aboutShareText(String url) {
    return 'VaultExplorer — um cofre gratuito, de código aberto e offline para Android e desktop.\n\nArmazene senhas, notas e arquivos dentro de um contêiner criptografado (VeraCrypt, LUKS, BitLocker, Cryptomator, gocryptfs, CryFS).\n\n$url';
  }

  @override
  String get aboutShareLinkCopiedMessage =>
      'Link compartilhável copiado para a área de transferência';

  @override
  String get aboutPrivacySheetTitle => 'Privacidade e Segurança de Dados';

  @override
  String get aboutPrivacySheetSubtitle =>
      'Design de segurança 100% offline, com memória local';

  @override
  String get privacyPointNoNetworkTitle => 'Nenhum acesso à rede necessário';

  @override
  String get privacyPointNoNetworkBody =>
      'O VaultExplorer não solicita a permissão android.permission.INTERNET, então não pode usar nenhuma rede.';

  @override
  String get privacyPointNoNetworkBodyDesktop =>
      'O VaultExplorer não possui análise nem telemetria. A reprodução de mídia chega ao reprodutor integrado por uma conexão exclusivamente local neste computador, protegida por um token aleatório.';

  @override
  String get privacyPointNoDiskLeaksBodyDesktop =>
      'A descriptografia e a recriptografia acontecem na memória. Algumas ações colocam dados legíveis neste computador: exportar, abrir um arquivo em outro app e pré-visualizar um arquivo de dentro de um pacote compactado. As pré-visualizações de arquivos compactados usam uma pasta privada que só a sua conta pode abrir; ela é esvaziada quando você bloqueia o cofre ou fecha o app. Edições grandes em cofres CryFS ficam na memória ou em um arquivo temporário criptografado.';

  @override
  String get privacyPointSavedVaultsTitleDesktop => 'Lista de cofres salvos';

  @override
  String get privacyPointSavedVaultsBodyDesktop =>
      'Os nomes, caminhos e métodos de desbloqueio dos cofres que você escolhe lembrar ficam em um arquivo criptografado na pasta local de dados de aplicativos da sua conta, e não em Documentos nem em qualquer pasta sincronizada. Ative \"Não salvar a lista de cofres\" nas Configurações para mantê-los apenas na memória. Versões anteriores salvavam essa lista sem criptografia em Documentos; se essa pasta estiver sincronizada na nuvem, exclua o antigo arquivo containers_v2.json de lá.';

  @override
  String get privacyPointOsLimitsTitleDesktop =>
      'O que o sistema ainda pode manter';

  @override
  String get privacyPointOsLimitsBodyDesktop =>
      'Tudo o que você exportar, abrir em outro app, montar ou copiar para fora sai da proteção do VaultExplorer: o app de destino pode manter uma cópia, e o sistema operacional pode guardar listas de arquivos recentes, despejos de falha ou de memória e rastros de instalação. Use essas ações apenas para o que precisar.';

  @override
  String get privacyPointNoDiskLeaksTitle => 'Descriptografado na memória';

  @override
  String get privacyPointNoDiskLeaksBody =>
      'A descriptografia e a recriptografia acontecem na memória. As poucas operações que precisam de um arquivo temporário, como gravar vídeo ou exportar, o mantêm no armazenamento privado do app e o zeram ao terminar.';

  @override
  String get privacyPointNoAnalyticsTitle => 'Sem análises ou telemetria';

  @override
  String get privacyPointNoAnalyticsBody =>
      'Nenhum relatório de falhas, rastreamento de uso ou SDK de terceiros coleta dados sobre você ou seu dispositivo.';

  @override
  String get privacyPointKeystoreTitleDesktop =>
      'Os segredos ficam no armazenamento de credenciais do sistema';

  @override
  String get privacyPointKeystoreBodyDesktop =>
      'Senhas e chaves memorizadas são armazenadas com a proteção de credenciais do seu sistema operacional (Windows DPAPI ou o chaveiro do Linux), e não nos próprios arquivos do VaultExplorer.';

  @override
  String get privacyPointKeystoreTitle =>
      'Segredos permanecem no Android Keystore';

  @override
  String get privacyPointKeystoreBody =>
      'Senhas, padrões e chaves derivadas em cache lembrados são criptografados com AES-GCM usando uma chave do Android Keystore (com respaldo de hardware quando compatível).';

  @override
  String get privacyPointPosixTitle =>
      'Aceleração POSIX e Acesso ao Armazenamento';

  @override
  String get privacyPointPosixBody =>
      'Os arquivos dos cofres de pasta são lidos e gravados diretamente quando possível, sem passar pela camada SAF, mais lenta, do Android.';

  @override
  String get privacyPointScreenClipboardTitle =>
      'Proteção de Tela e Área de Transferência';

  @override
  String get privacyPointScreenClipboardBody =>
      'Bloqueio de prévia no alternador de tarefas, bloqueio opcional de capturas de tela (FLAG_SECURE), além de sanitização automática de área de transferência corrompida ao focar a janela. Senhas copiadas do Cofre de Itens são marcadas como sensíveis no Android 13+ e apagadas automaticamente após 30 segundos se não forem usadas.';

  @override
  String get privacyPointMaskModeTitle => 'Modo Disfarce';

  @override
  String get privacyPointMaskModeBody =>
      'Opcionalmente disfarça o app como um gerenciador de arquivos local funcional, com outro ícone e nome. Mantenha o título pressionado por 2 segundos para acessar seu cofre.';

  @override
  String get privacyPointExternalLinksTitle =>
      'Links externos abrem no navegador';

  @override
  String get privacyPointExternalLinksBody =>
      'Os links abrem no navegador padrão.';

  @override
  String get truncatedListingWarning =>
      'Mostrando os primeiros 50.000 itens — esta pasta tem mais arquivos.';

  @override
  String get masonryStyleLabel => 'Disposição do mosaico';

  @override
  String get masonryStyleRows => 'Linhas justificadas';

  @override
  String get masonryStyleColumns => 'Colunas';

  @override
  String get gridCornerStyleLabel => 'Cantos das miniaturas';

  @override
  String get gridCornerRoundedLabel => 'Arredondados';

  @override
  String get gridCornerSquareLabel => 'Quadrados';

  @override
  String get gridSpacingLabel => 'Espaçamento das miniaturas';

  @override
  String get gridSpacingNone => 'Nenhum';

  @override
  String gridSpacingValue(int value) {
    return '$value dp';
  }

  @override
  String get thumbnailAutoSizeLabel => 'Ajustar ao tamanho da célula';

  @override
  String thumbnailQualityAutoSummary(int quality) {
    return 'Tamanho automático · $quality% de qualidade';
  }

  @override
  String thumbnailQualitySummary(int size, int quality) {
    return '$size px · qualidade $quality%';
  }

  @override
  String get toolbarLayoutSectionHeader => 'Layout da Barra de Ferramentas';

  @override
  String get listViewOptionsSectionHeader => 'Opções de Visualização em Lista';

  @override
  String get detailedListViewColumnsSectionHeader =>
      'Colunas da Lista Detalhada';

  @override
  String get galleryGridViewSectionHeader => 'Visualização em Grade de Galeria';

  @override
  String get browserLayoutSectionHeader => 'Layout do Navegador';

  @override
  String get mediaViewerSectionHeader => 'Visualizador de Mídia';

  @override
  String get viewModeAction => 'Modo de exibição';

  @override
  String get sortAction => 'Ordenar';

  @override
  String get playMediaAction => 'Reproduzir mídia';

  @override
  String get libraryTabAlbums => 'Álbuns';

  @override
  String get libraryTabArtists => 'Artistas';

  @override
  String get libraryTabGenres => 'Gêneros';

  @override
  String get libraryTabTracks => 'Faixas';

  @override
  String get libraryTabFolders => 'Pastas';

  @override
  String get nowPlayingQueue => 'Fila de reprodução';

  @override
  String get nowPlayingShuffle => 'Ordem aleatória';

  @override
  String get nowPlayingRepeatOff => 'Repetição desativada';

  @override
  String get nowPlayingRepeatAll => 'Repetir tudo';

  @override
  String get nowPlayingRepeatOne => 'Repetir esta faixa';

  @override
  String get nowPlayingOpenViewer => 'Abrir no reprodutor de mídia';

  @override
  String get nowPlayingCollapse => 'Minimizar reprodutor';

  @override
  String libraryFolderCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pastas',
      one: '1 pasta',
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
      other: '$count arquivos de áudio até agora',
      one: '1 arquivo de áudio até agora',
    );
    return 'Examinando pastas... $_temp0';
  }

  @override
  String libraryScanReading(int read, int total) {
    return 'Lendo tags... $read de $total';
  }

  @override
  String get libraryScanStop => 'Parar';

  @override
  String get libraryEmptyTitle => 'Nenhuma música encontrada';

  @override
  String get libraryEmptyMessage =>
      'Nenhum arquivo de áudio neste cofre, ou as pastas deles não puderam ser lidas.';

  @override
  String get libraryNoResults => 'Nenhum resultado corresponde à sua pesquisa';

  @override
  String get libraryUnknownArtist => 'Artista desconhecido';

  @override
  String get libraryUnknownAlbum => 'Álbum desconhecido';

  @override
  String get libraryUnknownGenre => 'Gênero desconhecido';

  @override
  String get libraryVariousArtists => 'Vários artistas';

  @override
  String libraryTrackCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count faixas',
      one: '1 faixa',
    );
    return '$_temp0';
  }

  @override
  String libraryAlbumCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count álbuns',
      one: '1 álbum',
    );
    return '$_temp0';
  }

  @override
  String get libraryPlayAll => 'Reproduzir';

  @override
  String get libraryShuffleAll => 'Ordem aleatória';

  @override
  String get libraryMenuRescan => 'Procurar alterações';

  @override
  String get libraryMenuRebuild => 'Reler todas as tags';

  @override
  String get libraryMenuDeleteSaved => 'Excluir índice salvo';

  @override
  String get libraryMenuDeleteSavedDone => 'Índice salvo excluído';

  @override
  String get libraryIncompleteNote =>
      'Algumas pastas não puderam ser lidas, então arquivos removidos ainda podem aparecer.';

  @override
  String libraryReadFailuresNote(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count arquivos não puderam ser lidos',
      one: '1 arquivo não pôde ser lido',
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
  String get librarySortYear => 'Ano';

  @override
  String get librarySortRecentlyAdded => 'Adicionados recentemente';

  @override
  String get librarySortName => 'Nome';

  @override
  String get librarySortTrackCount => 'Número de faixas';

  @override
  String get librarySortLength => 'Duração';

  @override
  String get librarySortReverse => 'Ordem inversa';

  @override
  String get musicModeAction => 'Modo de música';

  @override
  String get musicModeMenuFolders => 'Pastas de música';

  @override
  String get musicModeMenuTurnOff => 'Desativar modo de música';

  @override
  String get libraryStorageInVault => 'Índice salvo dentro deste cofre';

  @override
  String get libraryStorageThisDevice =>
      'Índice salvo criptografado neste dispositivo';

  @override
  String get musicScopeMessage =>
      'Escolha o que o modo de música deve incluir.';

  @override
  String get musicScopeAll => 'Tudo neste local';

  @override
  String get musicScopeAllHint =>
      'Examina todas as pastas. Mais lento em locais com muitos arquivos.';

  @override
  String get musicScopeChoose => 'Apenas algumas pastas';

  @override
  String get musicScopeAddFolder => 'Adicionar uma pasta';

  @override
  String get musicScopeNoFolders => 'Nenhuma pasta selecionada ainda';

  @override
  String get musicScopeStart => 'Iniciar';

  @override
  String get musicScopePickerAdd => 'Adicionar esta pasta';

  @override
  String get musicScopePickerEmpty => 'Nenhuma subpasta aqui';

  @override
  String get musicScopePickerRoot => 'Nível superior';

  @override
  String get musicScopeRemoveFolder => 'Remover pasta';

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
      other: '$count gêneros',
      one: '1 gênero',
    );
    return '$_temp0';
  }

  @override
  String musicPlayPartialNote(num count, String source) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count faixas',
      one: '1 faixa',
    );
    return 'Reproduzindo $_temp0 de $source. As demais estão em outros locais.';
  }

  @override
  String get musicCoverChoose => 'Escolher uma imagem de capa';

  @override
  String get musicCoverRemove => 'Remover capa personalizada';

  @override
  String get musicCoverFailed => 'Essa imagem não pôde ser usada como capa';

  @override
  String get musicMiniPrevious => 'Anterior';

  @override
  String get musicMiniNext => 'Próxima';

  @override
  String get musicMiniPlay => 'Reproduzir';

  @override
  String get musicMiniPause => 'Pausar';

  @override
  String get musicMiniStop => 'Parar reprodução';

  @override
  String containerSpaceSummary(String free, String total) {
    return '$free livres / $total';
  }

  @override
  String volMountedSummary(int volId) {
    return 'Vol $volId · Montado';
  }

  @override
  String driveUsableCapacity(int mb) {
    return 'Capacidade utilizável da unidade: $mb MB. Não deve ser excedida.';
  }

  @override
  String get unlockMethodManualPassword => 'Senha Manual';

  @override
  String get unlockMethodRememberPassword => 'Lembrar Senha';

  @override
  String get unlockMethodBiometrics => 'Desbloqueio Biométrico';

  @override
  String get unlockMethodPattern => 'Desbloqueio por Padrão';

  @override
  String get unlockMethodPin => 'Desbloqueio por PIN';

  @override
  String get unlockMethodSubtitlePassword => 'Digitar a senha toda vez';

  @override
  String get unlockMethodSubtitleRememberPassword =>
      'Armazenada com segurança no Android Keystore';

  @override
  String get unlockMethodSubtitleBiometrics =>
      'Usar impressão digital ou rosto para desbloquear';

  @override
  String get unlockMethodSubtitlePattern =>
      'Desenhar um padrão para desbloquear';

  @override
  String get unlockMethodSubtitlePin => 'Digitar um PIN para desbloquear';

  @override
  String get videoDecoderUnavailableError =>
      'Decodificador de vídeo indisponível — conflito de codec de hardware';

  @override
  String get mediaStreamInitFailedError =>
      'Falha na inicialização do fluxo de mídia';

  @override
  String get invalidAvifImage => 'Imagem AVIF inválida';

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
  String get verbDeleted => 'Excluído';

  @override
  String get verbImporting => 'Importando';

  @override
  String get verbExporting => 'Exportando';

  @override
  String get verbMoving => 'Movendo';

  @override
  String get verbCopying => 'Copiando';

  @override
  String get verbDeleting => 'Excluindo';

  @override
  String fileOpItemsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String fileOpSummaryCount(num count, String verb) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens $verb',
      one: '1 item $verb',
    );
    return '$_temp0';
  }

  @override
  String fileOpSummarySkipped(num count) {
    return '$count ignorados';
  }

  @override
  String fileOpSummaryFailed(num count) {
    return '$count com falha';
  }

  @override
  String get statusCancelled => 'Cancelado';

  @override
  String get statusFailed => 'Falhou';

  @override
  String get statusCompleted => 'Concluído';

  @override
  String get fileOpCheckingSpace => 'Verificando espaço disponível…';

  @override
  String get fileOpResolvingConflicts => 'Resolvendo conflitos…';

  @override
  String fileOpNotEnoughSpace(String required, String free) {
    return 'Espaço insuficiente — necessário $required, apenas $free livres';
  }

  @override
  String get fileOpMoveFailed => 'Falha ao mover';

  @override
  String get fileOpCopyFailed => 'Falha ao copiar';

  @override
  String get fileOpDeleteFailed => 'Falha ao excluir';

  @override
  String get fileOpDiskFull => 'Disco cheio';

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
    return 'Movendo $name…';
  }

  @override
  String fileOpCopyingName(String name) {
    return 'Copiando $name…';
  }

  @override
  String get fileOpDeleting => 'Excluindo…';

  @override
  String fileOpDeletingName(String name) {
    return 'Excluindo $name…';
  }

  @override
  String fileOpDeletedSoFar(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens removidos',
      one: '1 item removido',
    );
    return '$_temp0';
  }

  @override
  String get searchInSubfoldersHint => 'Pesquisar em todas as subpastas…';

  @override
  String get deepSearchEnabledTooltip =>
      'Pesquisando subpastas — toque para pesquisar apenas na pasta atual';

  @override
  String get deepSearchDisabledTooltip =>
      'Pesquisando na pasta atual — toque para pesquisar subpastas';

  @override
  String get filterAction => 'Filtrar';

  @override
  String get bookmarkAction => 'Adicionar aos favoritos';

  @override
  String get unbookmarkAction => 'Remover dos favoritos';

  @override
  String get bookmarkSelectedAction => 'Adicionar selecionados aos favoritos';

  @override
  String get unbookmarkSelectedAction => 'Remover selecionados dos favoritos';

  @override
  String bookmarkedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens adicionados aos favoritos',
      one: '1 item adicionado aos favoritos',
    );
    return '$_temp0';
  }

  @override
  String unbookmarkedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens removidos dos favoritos',
      one: '1 item removido dos favoritos',
    );
    return '$_temp0';
  }

  @override
  String get showBookmarkBarLabel => 'Mostrar Barra de Favoritos';

  @override
  String get showBookmarkBarDesc =>
      'Exibir itens favoritos em uma barra ou barra lateral de favoritos';

  @override
  String get bookmarkBarSectionHeader => 'Barra de Favoritos';

  @override
  String get noBookmarksYet => 'Nenhum item adicionado aos favoritos ainda';

  @override
  String get reorderBookmarksTitle => 'Reorganizar Favoritos';

  @override
  String get drawerBookmarksSectionTitle => 'Favoritos';

  @override
  String get openAction => 'Abrir';

  @override
  String get bookmarkTargetMissing => 'O item favoritado não existe mais';

  @override
  String get navBarVaultsLabel => 'Cofres';

  @override
  String get navBarToolsLabel => 'Ferramentas';

  @override
  String get toolsSearchHint => 'Pesquisar ferramentas…';

  @override
  String get toolsSectionContainerUtilities => 'Utilitários de Contêiner';

  @override
  String get toolsSectionFileCryptography => 'Criptografia de Arquivos';

  @override
  String get toolsSectionStorageDiagnostics => 'Armazenamento e Diagnóstico';

  @override
  String get toolContainerSplitterTitle => 'Dividir e Unir';

  @override
  String get toolContainerSplitterSubtitle =>
      'Dividir um contêiner em partes, ou reuni-las';

  @override
  String get toolContainerRepairTitle => 'Verificar e Reparar';

  @override
  String get toolContainerRepairSubtitle =>
      'Diagnosticar problemas de cabeçalho ou sistema de arquivos';

  @override
  String get toolSingleFileCryptoTitle =>
      'Criptografar / Descriptografar Arquivos';

  @override
  String get toolSingleFileCryptoSubtitle =>
      'Proteger um ou mais arquivos sem um contêiner completo';

  @override
  String get toolStorageAnalyzerTitle => 'Analisador de Armazenamento';

  @override
  String get toolStorageAnalyzerSubtitle =>
      'Veja o que está ocupando espaço no armazenamento local ou em um cofre montado.';

  @override
  String get toolDuplicateFinderTitle => 'Localizador de Arquivos Duplicados';

  @override
  String get toolDuplicateFinderSubtitle =>
      'Encontre e remova arquivos duplicados idênticos byte a byte para recuperar espaço';

  @override
  String get toolHashVerifierTitle =>
      'Verificador de Checksum e Hash de Arquivos';

  @override
  String get toolHashVerifierSubtitle =>
      'Verifique se arquivos grandes não foram corrompidos usando checksums MD5/SHA';

  @override
  String get hashVerifierModeCompute => 'Calcular';

  @override
  String get hashVerifierModeVerify => 'Verificar';

  @override
  String get hashVerifierSelectSourceTitle => 'Selecionar Origem do Arquivo';

  @override
  String get hashVerifierAlgorithmsLabel => 'Algoritmos';

  @override
  String get hashVerifierNoAlgorithmSelected =>
      'Selecione pelo menos um algoritmo';

  @override
  String get hashVerifierFilesLabel => 'Arquivos para Hash';

  @override
  String hashVerifierComputeButton(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Calcular $count Hashes',
      one: 'Calcular Hash',
    );
    return '$_temp0';
  }

  @override
  String hashVerifierBatchProgressLabel(Object current, Object total) {
    return 'Arquivo $current de $total';
  }

  @override
  String get hashVerifierCancelledMessage => 'Cancelado.';

  @override
  String hashVerifierComputeErrorsMessage(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count arquivos falharam ao gerar hash',
      one: '1 arquivo falhou ao gerar hash',
    );
    return '$_temp0';
  }

  @override
  String get hashVerifierCopiedMessage =>
      'Copiado para a área de transferência';

  @override
  String get hashVerifierExportManifestButton => 'Exportar como Manifesto';

  @override
  String get hashVerifierExportAlgorithmLabel => 'Algoritmo do manifesto';

  @override
  String hashVerifierExportSuccessMessage(Object path) {
    return 'Salvo em $path';
  }

  @override
  String hashVerifierExportFailedMessage(Object error) {
    return 'Falha na exportação: $error';
  }

  @override
  String get hashVerifierLoadManifestButton => 'Carregar Manifesto';

  @override
  String get hashVerifierChangeManifestButton => 'Alterar';

  @override
  String get hashVerifierManifestLabel => 'Arquivo de Manifesto';

  @override
  String hashVerifierManifestEntryCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entradas',
      one: '1 entrada',
      zero: 'Nenhuma entrada',
    );
    return '$_temp0';
  }

  @override
  String get hashVerifierAutoAddFolderButton =>
      'Adicionar Todos os Arquivos Desta Pasta';

  @override
  String get hashVerifierAddFilesToVerifyButton =>
      'Adicionar Arquivos para Verificar';

  @override
  String get hashVerifierVerifyAllButton => 'Verificar Tudo';

  @override
  String hashVerifierVerifyProgressLabel(Object current, Object total) {
    return 'Verificando arquivo $current de $total';
  }

  @override
  String hashVerifierSummaryMessage(
    Object ok,
    Object mismatch,
    Object missing,
  ) {
    return '$ok correspondem, $mismatch não correspondem, $missing ausentes';
  }

  @override
  String get hashVerifierStatusMatch => 'Corresponde';

  @override
  String get hashVerifierStatusMismatch => 'Não corresponde';

  @override
  String get hashVerifierStatusMissing => 'Arquivo não adicionado';

  @override
  String get hashVerifierStatusPending => 'Ainda não verificado';

  @override
  String get hashVerifierExpectedLabel => 'Esperado';

  @override
  String get hashVerifierActualLabel => 'Real';

  @override
  String hashVerifierExtraFilesLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count arquivos extras não listados no manifesto',
      one: '1 arquivo extra não listado no manifesto',
    );
    return '$_temp0';
  }

  @override
  String get hashVerifierNoManifestLoadedMessage =>
      'Carregue um arquivo de manifesto para começar';

  @override
  String get hashVerifierManifestParseEmptyMessage =>
      'Nenhuma entrada de checksum encontrada neste arquivo';

  @override
  String hashVerifierLoadManifestFailedMessage(Object error) {
    return 'Não foi possível ler o manifesto: $error';
  }

  @override
  String hashVerifierAutoAddedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count arquivos adicionados da pasta do cofre',
      one: '1 arquivo adicionado da pasta do cofre',
      zero: 'Nenhum arquivo novo encontrado',
    );
    return '$_temp0';
  }

  @override
  String get hashVerifierModeVault => 'Cofre';

  @override
  String get hashVerifierVaultPickerLabel => 'Cofre';

  @override
  String get hashVerifierVaultNoVaultsMessage =>
      'Nenhum cofre está montado no momento';

  @override
  String get hashVerifierCheckEntireVaultButton => 'Verificar Cofre Inteiro';

  @override
  String get hashVerifierVaultScanningLabel => 'Verificando cofre…';

  @override
  String hashVerifierVaultFilesDiscoveredLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count arquivos encontrados',
      one: '1 arquivo encontrado',
      zero: 'Nenhum arquivo encontrado ainda',
    );
    return '$_temp0';
  }

  @override
  String get hashVerifierVaultConfirmTitle => 'Verificar todo o cofre?';

  @override
  String hashVerifierVaultConfirmFilesLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count arquivos',
      one: '1 arquivo',
    );
    return '$_temp0';
  }

  @override
  String get hashVerifierVaultStartButton => 'Iniciar Verificação';

  @override
  String hashVerifierVaultHashingProgressLabel(Object current, Object total) {
    return 'Verificando $current / $total';
  }

  @override
  String get hashVerifierVaultCompleteTitle => 'Verificação do Cofre Concluída';

  @override
  String hashVerifierVaultCompleteFilesLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count arquivos verificados',
      one: '1 arquivo verificado',
    );
    return '$_temp0';
  }

  @override
  String hashVerifierVaultCompleteBytesLabel(Object size) {
    return '$size processados';
  }

  @override
  String hashVerifierVaultCompleteSucceededLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count com sucesso',
      one: '1 com sucesso',
    );
    return '$_temp0';
  }

  @override
  String hashVerifierVaultCompleteFailedLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count com falha',
      one: '1 com falha',
      zero: '0 com falha',
    );
    return '$_temp0';
  }

  @override
  String hashVerifierVaultElapsedLabel(Object time) {
    return 'Tempo decorrido: $time';
  }

  @override
  String get hashVerifierVaultCancelledMessage =>
      'Verificação do cofre cancelada.';

  @override
  String hashVerifierVaultFailedMessage(Object error) {
    return 'Falha na verificação do cofre: $error';
  }

  @override
  String get hashVerifierVaultNewCheckButton => 'Nova Verificação';

  @override
  String get hashVerifierVaultActionComputeTitle => 'Calcular Cofre Inteiro';

  @override
  String get hashVerifierVaultActionVerifyTitle => 'Verificar Cofre Inteiro';

  @override
  String get hashVerifierVaultVerifyRequiresVaultManifestMessage =>
      'Verificar um cofre inteiro exige um manifesto de dentro de um cofre.';

  @override
  String get duplicateFinderTargetLabel => 'Cofre de Destino';

  @override
  String get duplicateFinderTargetAllVaults => 'Todos os Cofres Abertos';

  @override
  String get duplicateFinderStartScan => 'Iniciar Verificação';

  @override
  String get duplicateFinderCancelScan => 'Cancelar Verificação';

  @override
  String get duplicateFinderRescan => 'Verificar Novamente';

  @override
  String get duplicateFinderScanningStage1 =>
      'Etapa 1: Indexando e agrupando por tamanho...';

  @override
  String get duplicateFinderScanningStage2 =>
      'Etapa 2: Verificando cabeçalhos parciais dos arquivos...';

  @override
  String get duplicateFinderScanningStage3 =>
      'Etapa 3: Verificando hashes completos de bytes...';

  @override
  String get duplicateFinderNoDuplicatesTitle =>
      'Nenhum Arquivo Duplicado Encontrado';

  @override
  String get duplicateFinderNoDuplicatesMessage =>
      'Nenhum duplicado — todos os arquivos verificados são únicos.';

  @override
  String get duplicateFinderSelectRedundant => 'Selecionar Redundantes';

  @override
  String get duplicateFinderSelectAll => 'Selecionar Tudo';

  @override
  String get duplicateFinderOriginalLabel => 'Original';

  @override
  String get duplicateFinderDuplicateLabel => 'Duplicado';

  @override
  String get duplicateFinderConfirmDeleteTitle =>
      'Excluir Arquivos Duplicados?';

  @override
  String get duplicateFinderSearchHint =>
      'Pesquisar duplicados por nome de arquivo ou caminho...';

  @override
  String get toolNotImplementedYetMessage =>
      'Ainda não disponível — chegará em uma atualização futura.';

  @override
  String get splitJoinModeSplit => 'Dividir';

  @override
  String get splitJoinModeJoin => 'Unir';

  @override
  String get splitSourceFileLabel => 'Arquivo de Origem';

  @override
  String get splitChunkSizeLabel => 'Tamanho da Parte';

  @override
  String get splitChunkSizeCustomLabel => 'Tamanho personalizado (MB)';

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
  String get splitContainerButton => 'Dividir Contêiner';

  @override
  String get joinFirstPartLabel => 'Primeira Parte';

  @override
  String get joinOutputFileNameLabel => 'Nome do Arquivo de Saída';

  @override
  String get joinContainerButton => 'Unir Arquivos';

  @override
  String get chooseFileButton => 'Escolher Arquivo';

  @override
  String get chooseFolderButton => 'Escolher Pasta';

  @override
  String get noFileSelectedLabel => 'Nenhum arquivo selecionado';

  @override
  String get noFolderSelectedLabel => 'Nenhuma pasta selecionada';

  @override
  String splitJoinOperationProgress(String done, String total) {
    return '$done / $total';
  }

  @override
  String get splitContainerSuccessMessage => 'Contêiner dividido com sucesso';

  @override
  String get joinContainerSuccessMessage => 'Arquivos unidos com sucesso';

  @override
  String get cryptoDirectionEncrypt => 'Criptografar';

  @override
  String get cryptoDirectionDecrypt => 'Descriptografar';

  @override
  String get singleFileCryptoInputFileLabel => 'Arquivos de Entrada';

  @override
  String get singleFileCryptoCipherLabel => 'Cifra';

  @override
  String get singleFileCryptoDeleteOriginalLabel =>
      'Excluir arquivos originais após a criptografia';

  @override
  String get agePassphraseOnly =>
      'Arquivos age são protegidos apenas por uma frase secreta. Arquivos-chave não podem ser usados.';

  @override
  String get ageNotPassphraseError =>
      'Este arquivo age foi criptografado para uma chave pública, não com uma frase secreta, e não pode ser aberto aqui.';

  @override
  String get ageWorkFactorError =>
      'O fator de trabalho da senha deste arquivo age é maior do que este aplicativo suporta.';

  @override
  String get qrBackupButton => 'Backup em papel (QR / PDF)';

  @override
  String get qrBackupTitle => 'Backup em papel';

  @override
  String get qrBackupHint =>
      'Este código contém o arquivo criptografado, não a frase secreta. Salve ou imprima, e guarde a frase secreta em outro lugar.';

  @override
  String get qrBackupFailedError =>
      'Não foi possível criar o código QR. Um código comporta no máximo cerca de 1,9 KiB, então o arquivo pode ser grande demais.';

  @override
  String get qrNotAgeError => 'Esse código QR não contém um arquivo age.';

  @override
  String get cryptoAddTextButton => 'Adicionar Texto';

  @override
  String get cryptoPasteTextButton => 'Colar Texto';

  @override
  String get cryptoTextFieldLabel => 'Texto para criptografar';

  @override
  String get cryptoPasteFieldLabel => 'Texto criptografado';

  @override
  String get cryptoTextNameLabel => 'Nome';

  @override
  String get cryptoRemoveTextTooltip => 'Remover texto';

  @override
  String get cryptoTextMemoryNote =>
      'Fica na memória. Apenas o resultado criptografado é salvo.';

  @override
  String cryptoItemsSelectedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens selecionados',
      one: '1 item selecionado',
    );
    return '$_temp0';
  }

  @override
  String get cryptoEncryptTextButton => 'Criptografar Texto';

  @override
  String get cryptoDecryptTextButton => 'Descriptografar Texto';

  @override
  String cryptoEncryptItemsButton(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Criptografar $count Itens',
      one: 'Criptografar 1 Item',
    );
    return '$_temp0';
  }

  @override
  String cryptoDecryptItemsButton(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Descriptografar $count Itens',
      one: 'Descriptografar 1 Item',
    );
    return '$_temp0';
  }

  @override
  String get cryptoShowOnScreenLabel => 'Mostrar na tela sem salvar';

  @override
  String get cryptoDecryptAndShowButton => 'Descriptografar e Mostrar';

  @override
  String get cryptoEmptyTextError => 'Primeiro digite ou cole um texto.';

  @override
  String get cryptoNotArmoredError =>
      'Este não é um bloco de texto age completo. Inclua as linhas BEGIN e END.';

  @override
  String get cryptoViewTooLargeError =>
      'Grande demais para mostrar. Desative “Mostrar na tela” para salvar como arquivo.';

  @override
  String get cryptoCopiedMessage => 'Copiado';

  @override
  String cryptoPaperSizeFits(Object size, Object max) {
    return '$size de $max bytes: cabe em um backup em papel';
  }

  @override
  String cryptoPaperSizeOver(Object size, Object max) {
    return '$size de $max bytes: longo demais para um backup em papel';
  }

  @override
  String get cryptoCipherNoteVxenc =>
      'Abre apenas no VaultExplorer. Aceita arquivos-chave.';

  @override
  String get cryptoCipherNoteAesCrypt =>
      'Formato AES Crypt (.aes). Outros apps AES Crypt podem abri-lo se você não usar arquivos-chave.';

  @override
  String get cryptoCipherNoteAge =>
      'Formato padrão age: também abre com age, rage e outras ferramentas age. Pode ser impresso como backup em papel.';

  @override
  String get paperBackupTitleLabel => 'Título';

  @override
  String get paperBackupNotesLabel => 'Observações';

  @override
  String get paperBackupClearTextWarning =>
      'O título e as observações são impressos sem criptografia. Não escreva neles o segredo nem a frase secreta.';

  @override
  String get paperBackupDefaultTitle => 'Backup de texto criptografado';

  @override
  String get paperBackupCopyText => 'Copiar Texto';

  @override
  String get paperBackupSaveImage => 'Salvar PNG';

  @override
  String get paperBackupSavePdf => 'Salvar PDF';

  @override
  String get paperBackupPdfSaved => 'PDF salvo';

  @override
  String get paperBackupInstructions =>
      'Para recuperar: escaneie o código com o VaultExplorer (Descriptografar e depois Escanear código QR) ou digite o bloco abaixo em um arquivo de texto exatamente como impresso. Abra-o com sua frase secreta no VaultExplorer ou com a ferramenta age: age -d backup.age';

  @override
  String singleFileCryptoEncryptButton(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Criptografar $count Arquivos',
      one: 'Criptografar Arquivo',
    );
    return '$_temp0';
  }

  @override
  String singleFileCryptoDecryptButton(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Descriptografar $count Arquivos',
      one: 'Descriptografar Arquivo',
    );
    return '$_temp0';
  }

  @override
  String singleFileCryptoSuccessMessage(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Concluído — $count arquivos processados',
      one: 'Concluído',
    );
    return '$_temp0';
  }

  @override
  String singleFileCryptoPartialFailureMessage(
    Object succeeded,
    Object total,
    Object failed,
  ) {
    return '$succeeded de $total arquivos processados — $failed falharam';
  }

  @override
  String get singleFileCryptoAddFilesButton => 'Adicionar Arquivos';

  @override
  String get singleFileCryptoClearFilesButton => 'Limpar';

  @override
  String singleFileCryptoFilesQueuedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count arquivos selecionados',
      one: '1 arquivo selecionado',
      zero: 'Nenhum arquivo selecionado',
    );
    return '$_temp0';
  }

  @override
  String singleFileCryptoBatchProgressLabel(Object current, Object total) {
    return 'Arquivo $current de $total';
  }

  @override
  String get repairTargetStepTitle => 'Escolha um Alvo';

  @override
  String get repairTargetUnmountedFileOption => 'Arquivo Não Montado';

  @override
  String get repairTargetUnmountedFileSubtitle =>
      'Restaurar um cabeçalho de backup em um contêiner que você não abriu';

  @override
  String get repairTargetMountedVolumeSubtitle =>
      'Executar uma verificação do sistema de arquivos em um cofre já aberto';

  @override
  String get repairNoMountedVolumes => 'Nenhum cofre está montado no momento';

  @override
  String get repairScanButton => 'Executar Verificação de Diagnóstico';

  @override
  String get repairDiagnosisHealthy => 'Nenhum problema encontrado';

  @override
  String get repairDiagnosisHeaderCorrupted => 'Cabeçalho Corrompido';

  @override
  String get repairDiagnosisFilesystemDirty =>
      'Sistema de Arquivos Instável / Desmontagem Incorreta';

  @override
  String get repairRestoreBackupHeaderButton => 'Restaurar Cabeçalho de Backup';

  @override
  String get repairRunFilesystemCheckButton =>
      'Executar Verificação e Correção do Sistema de Arquivos';

  @override
  String get repairActionSucceededMessage => 'Reparo concluído com sucesso';

  @override
  String get repairActionFailedMessage =>
      'A ação de reparo não foi bem-sucedida';

  @override
  String get storageAnalyzerTargetLabel => 'Volume';

  @override
  String get storageAnalyzerNoTargetsTitle => 'Nada para Analisar';

  @override
  String get storageAnalyzerNoTargetsMessage =>
      'Abra o Armazenamento local ou monte um cofre primeiro.';

  @override
  String storageAnalyzerUsedOfTotal(String used, String total) {
    return '$used de $total usados';
  }

  @override
  String get storageAnalyzerBreakdownHeader => 'Por Tipo de Arquivo';

  @override
  String get storageAnalyzerScanningMessage => 'Verificando volume…';

  @override
  String storageAnalyzerScanTruncatedNotice(String count) {
    return 'A verificação parou após $count arquivos — os resultados podem estar incompletos.';
  }

  @override
  String get storageAnalyzerNoFilesFound => 'Nenhum arquivo encontrado';

  @override
  String get storageCategoryImages => 'Imagens';

  @override
  String get storageCategoryVideos => 'Vídeos';

  @override
  String get storageCategoryAudio => 'Áudio';

  @override
  String get storageCategoryArchives => 'Arquivos Compactados';

  @override
  String get storageAnalyzerTabMap => 'Mapa';

  @override
  String get storageAnalyzerTabFolders => 'Pastas';

  @override
  String get storageAnalyzerTabTypes => 'Tipos';

  @override
  String get storageAnalyzerTabCleanup => 'Limpeza';

  @override
  String storageAnalyzerFreeSpace(String free) {
    return '$free livre';
  }

  @override
  String storageAnalyzerFileCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count arquivos',
      one: '1 arquivo',
    );
    return '$_temp0';
  }

  @override
  String storageAnalyzerItemCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String storageAnalyzerContentSize(String size) {
    return 'Conteúdo do cofre: $size';
  }

  @override
  String storageAnalyzerScanProgress(String files, String size) {
    return '$files arquivos · $size até agora';
  }

  @override
  String get storageAnalyzerPartialNotice =>
      'Algumas pastas não puderam ser lidas por completo, então os totais podem estar abaixo do real.';

  @override
  String get storageAnalyzerStaleNotice =>
      'Este volume foi alterado desde a verificação.';

  @override
  String get storageAnalyzerUpOneLevel => 'Um nível acima';

  @override
  String get storageAnalyzerEmptyFolder => 'Esta pasta está vazia.';

  @override
  String get storageAnalyzerMapHint =>
      'Toque em uma pasta para abri-la. Mantenha pressionado para selecionar.';

  @override
  String get storageAnalyzerSortFiles => 'Contagem de arquivos';

  @override
  String get storageAnalyzerAllTypes => 'Todos os tipos';

  @override
  String storageAnalyzerLargestOfType(String type) {
    return 'Maiores arquivos · $type';
  }

  @override
  String get storageAnalyzerCleanupHeader => 'Sugestões';

  @override
  String get storageAnalyzerCleanupLarge => 'Arquivos grandes';

  @override
  String get storageAnalyzerCleanupStale => 'Não modificado há mais de um ano';

  @override
  String get storageAnalyzerCleanupTemp =>
      'Arquivos temporários e desnecessários';

  @override
  String get storageAnalyzerCleanupEmpty => 'Pastas vazias';

  @override
  String get storageAnalyzerCleanupReview => 'Revisar';

  @override
  String get storageAnalyzerCleanupNothing =>
      'Nada óbvio para limpar. Este volume parece organizado.';

  @override
  String get storageAnalyzerBiggestFiles => 'Maiores arquivos';

  @override
  String get storageAnalyzerBiggestFilesSubtitle =>
      'Navegue pelos maiores arquivos neste volume';

  @override
  String get storageAnalyzerAllSuggestions => 'Todas as sugestões';

  @override
  String storageAnalyzerSelectedSummary(int count, String size) {
    return '$count selecionados · $size';
  }

  @override
  String storageAnalyzerDeleteFilesMessage(String size) {
    return 'Exclui permanentemente os itens selecionados e libera $size. Não pode ser desfeito.';
  }

  @override
  String storageAnalyzerDeleteFoldersMessage(String files, String size) {
    return 'Exclui permanentemente os itens selecionados ($files arquivos, incluindo o conteúdo das pastas) e libera $size. Não pode ser desfeito.';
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
    return '$deleted excluídos, mas $failed não puderam ser excluídos. $size liberados.';
  }

  @override
  String get storageAnalyzerDeleteNone => 'Nada foi excluído.';

  @override
  String get storageAnalyzerDeleteError =>
      'Não foi possível excluir os itens selecionados.';

  @override
  String get storageAnalyzerRescanFolder => 'Verificar esta pasta novamente';

  @override
  String get storageAnalyzerSelectAction => 'Selecionar';

  @override
  String get storageAnalyzerSelectAllHere => 'Selecionar tudo nesta pasta';

  @override
  String get storageAnalyzerOpenFolder => 'Abrir pasta';

  @override
  String get keyfilePassphraseGeneratorTitle =>
      'Gerador de Arquivo-chave e Frase-senha';

  @override
  String get keyfilePassphraseGeneratorSubtitle =>
      'Gere frases-senha Diceware, senhas personalizadas e arquivos-chave de alta entropia';

  @override
  String get tabPassphrase => 'Frase-senha';

  @override
  String get tabKeyfile => 'Arquivo-chave';

  @override
  String get modeDiceware => 'Frase-senha Diceware';

  @override
  String get modeCustomPassword => 'Senha Personalizada';

  @override
  String get keyfileTypeBinary => 'Arquivo-chave Binário (.key)';

  @override
  String get keyfileTypeImage => 'Arquivo-chave de Imagem de Ruído (.png)';

  @override
  String get copyPassphraseSuccess =>
      'Frase-senha copiada para a área de transferência sensível';

  @override
  String get copyFingerprintSuccess =>
      'Impressão digital SHA-256 copiada para a área de transferência';

  @override
  String get saveKeyfileToVault => 'Salvar em Cofre Montado';

  @override
  String get exportKeyfileToStorage =>
      'Exportar para Armazenamento do Dispositivo';

  @override
  String get keyfileNoOpenVaultsMessage =>
      'Nenhum cofre aberto disponível. Monte um cofre primeiro.';

  @override
  String get keyfileSelectDestinationVaultTitle =>
      'Selecionar Cofre de Destino';

  @override
  String keyfileVolumeIdLabel(Object volId) {
    return 'ID do Volume: $volId';
  }

  @override
  String keyfileExportSuccessMessage(Object path) {
    return 'Arquivo-chave exportado para $path';
  }

  @override
  String keyfileSavedToVaultMessage(Object vaultName, Object path) {
    return 'Arquivo-chave salvo em $vaultName: $path';
  }

  @override
  String get keyfileWriteFailedMessage =>
      'Falha ao gravar o arquivo-chave no cofre';

  @override
  String keyfileSaveErrorMessage(Object error) {
    return 'Erro ao salvar no cofre: $error';
  }

  @override
  String get passphraseGeneratedSecretLabel => 'Segredo Gerado';

  @override
  String get copyToClipboardTooltip => 'Copiar para a Área de Transferência';

  @override
  String get generateNewTooltip => 'Gerar Novo';

  @override
  String get passphraseStrengthWeak => 'Fraca';

  @override
  String get passphraseStrengthGood => 'Boa';

  @override
  String get passphraseStrengthStrong => 'Forte';

  @override
  String get passphraseStrengthUnbreakable => 'Inquebrável';

  @override
  String get passphraseCrackTimeInstant => '< 1 segundo';

  @override
  String get passphraseCrackTimeShort => 'Alguns dias / meses';

  @override
  String get passphraseCrackTimeCenturies => 'Vários séculos';

  @override
  String get passphraseCrackTimeMillionsOfYears => 'Milhões de anos';

  @override
  String passphraseStrengthLabel(Object label) {
    return 'Força: $label';
  }

  @override
  String passphraseEntropyBitsLabel(Object bits) {
    return '$bits bits de entropia';
  }

  @override
  String passphraseCrackTimeLabel(Object crackTime) {
    return 'Tempo estimado para quebrar: $crackTime';
  }

  @override
  String get dicewareOptionsTitle => 'Opções Diceware EFF';

  @override
  String dicewareWordCountLabel(Object count) {
    return 'Número de Palavras: $count palavras';
  }

  @override
  String dicewareWordCountBitsLabel(Object bits) {
    return '$bits bits';
  }

  @override
  String dicewareWordCountSliderLabel(Object count) {
    return '$count palavras';
  }

  @override
  String get dicewareWordSeparatorLabel => 'Separador de Palavras';

  @override
  String get dicewareSeparatorHyphen => 'Hífen ( - )';

  @override
  String get dicewareSeparatorSpace => 'Espaço (   )';

  @override
  String get dicewareSeparatorUnderscore => 'Sublinhado ( _ )';

  @override
  String get dicewareSeparatorDot => 'Ponto ( . )';

  @override
  String get dicewareSeparatorSlash => 'Barra ( / )';

  @override
  String get dicewareWordCasingLabel => 'Capitalização das Palavras';

  @override
  String get dicewareCasingLowercase => 'minúsculas';

  @override
  String get dicewareCasingTitleCase => 'Primeira Letra Maiúscula';

  @override
  String get dicewareCasingUppercase => 'MAIÚSCULAS';

  @override
  String get dicewareAppendDigitLabel => 'Adicionar Dígito Aleatório (0-9)';

  @override
  String get dicewareAppendSymbolLabel =>
      'Adicionar Símbolo Aleatório (!@#\$%)';

  @override
  String get customPasswordOptionsTitle => 'Opções de Senha Personalizada';

  @override
  String customPasswordLengthLabel(Object length) {
    return 'Comprimento: $length caracteres';
  }

  @override
  String customPasswordLengthSliderLabel(Object length) {
    return '$length caracteres';
  }

  @override
  String get customPasswordUppercaseLabel => 'Letras Maiúsculas (A-Z)';

  @override
  String get customPasswordLowercaseLabel => 'Letras Minúsculas (a-z)';

  @override
  String get customPasswordNumbersLabel => 'Números (0-9)';

  @override
  String get customPasswordSymbolsLabel => 'Símbolos (!@#\$%^&*)';

  @override
  String get customPasswordExcludeAmbiguousLabel =>
      'Excluir Ambíguos (1, l, I, 0, O)';

  @override
  String get keyfileBinarySizeTitle => 'Tamanho do Arquivo-chave Binário';

  @override
  String get keyfileImageResolutionTitle => 'Resolução da Imagem de Ruído';

  @override
  String get keyfilePresetBytes64 => '64 Bytes (Padrão VeraCrypt)';

  @override
  String get keyfilePresetBytes256 => '256 Bytes';

  @override
  String get keyfilePresetBytes2048 => '2 KB';

  @override
  String get keyfilePresetBytes64kb => '64 KB';

  @override
  String get keyfilePresetBytes1mb => '1 MB (Limite Máximo)';

  @override
  String get keyfilePresetRes64 => '64 x 64 pixels (~16 KB)';

  @override
  String get keyfilePresetRes256 => '256 x 256 pixels (~256 KB)';

  @override
  String get keyfilePresetRes512 => '512 x 512 pixels (~1 MB)';

  @override
  String get keyfileGenerateNewTooltip => 'Gerar Novo Arquivo-chave';

  @override
  String keyfileSizeLabel(Object size) {
    return 'Tamanho: $size';
  }

  @override
  String get keyfileFingerprintLabel => 'Impressão Digital SHA-256';

  @override
  String get keyfileCopyFingerprintTooltip => 'Copiar Impressão Digital';

  @override
  String get duplicateFinderNoVaultsTitle => 'Nenhum Cofre Montado';

  @override
  String get duplicateFinderNoVaultsMessage =>
      'Monte pelo menos um cofre para procurar duplicados.';

  @override
  String duplicateFinderConfirmDeleteMessage(Object count, Object size) {
    return 'Excluir permanentemente $count arquivo(s) duplicado(s) ($size) dos seus cofres? Não pode ser desfeito.';
  }

  @override
  String get duplicateFinderDeletePermanentlyButton =>
      'Excluir Permanentemente';

  @override
  String duplicateFinderDeleteSuccessMessage(Object count) {
    return '$count arquivo(s) duplicado(s) excluído(s) com sucesso.';
  }

  @override
  String get duplicateFinderIntroTitle =>
      'Localizador de 3 Estágios por Correspondência de Bytes';

  @override
  String get duplicateFinderStagesDescription =>
      '• Estágio 1: Agrupamento por Tamanho (varredura instantânea de metadados)\n• Estágio 2: Verificação Parcial de Cabeçalho (cabeçalho SHA-256 de 16 KB)\n• Estágio 3: Verificação Completa de Hash (correspondência exata de bytes SHA-256)';

  @override
  String get duplicateFinderScanningVaultFallback => 'Verificando cofre...';

  @override
  String duplicateFinderProcessingFileLabel(Object fileName) {
    return 'Processando: $fileName';
  }

  @override
  String duplicateFinderScanStatsLabel(
    Object scanned,
    Object groups,
    Object saved,
  ) {
    return 'Arquivos verificados: $scanned | Duplicados encontrados: $groups grupos ($saved)';
  }

  @override
  String duplicateFinderGroupsFoundLabel(Object count) {
    return '$count Grupos de Duplicados Encontrados';
  }

  @override
  String duplicateFinderGroupsSummaryLabel(Object copies, Object saved) {
    return '$copies cópias encontradas • Economize $saved de espaço de armazenamento';
  }

  @override
  String duplicateFinderVaultsSelectedLabel(Object count) {
    return '$count cofres selecionados';
  }

  @override
  String duplicateFinderGroupTitleLabel(
    Object groupIndex,
    Object size,
    Object count,
  ) {
    return 'Grupo $groupIndex: $size ($count cópias encontradas)';
  }

  @override
  String duplicateFinderRecoverableSpaceLabel(Object size) {
    return 'Espaço recuperável: $size';
  }

  @override
  String get duplicateFinderPreviewFileTooltip => 'Visualizar Arquivo';

  @override
  String duplicateFinderPreviewFailedMessage(Object fileName) {
    return 'Não foi possível abrir a visualização do arquivo $fileName';
  }

  @override
  String duplicateFinderPreviewErrorMessage(Object error) {
    return 'Erro ao visualizar o arquivo: $error';
  }

  @override
  String duplicateFinderFilesSelectedLabel(Object count) {
    return '$count arquivos selecionados';
  }

  @override
  String duplicateFinderBytesToBeFreedLabel(Object size) {
    return '$size a serem liberados';
  }

  @override
  String duplicateFinderDeleteSelectedButton(Object count) {
    return 'Excluir Selecionados ($count)';
  }

  @override
  String get vaultBrowserRootFolderLabel => 'Pasta Raiz';

  @override
  String vaultFilePickerTitle(Object vaultName) {
    return 'Selecionar Arquivos ($vaultName)';
  }

  @override
  String get vaultFilePickerEmptyMessage => 'A pasta está vazia';

  @override
  String vaultFilePickerConfirmButton(Object count) {
    return 'Selecionar $count Arquivo(s)';
  }

  @override
  String vaultFolderPickerTitle(Object vaultName) {
    return 'Selecionar Pasta ($vaultName)';
  }

  @override
  String get vaultFolderPickerEmptyMessage => 'Nenhuma subpasta aqui';

  @override
  String get vaultFolderPickerConfirmRootButton => 'Selecionar Pasta Raiz';

  @override
  String vaultFolderPickerConfirmNamedButton(Object folderName) {
    return 'Selecionar \"$folderName\"';
  }

  @override
  String get singleFileCryptoSelectInputTitle =>
      'Selecionar Arquivos de Entrada';

  @override
  String get singleFileCryptoFromDeviceTitle =>
      'Do Armazenamento do Dispositivo';

  @override
  String get singleFileCryptoFromDeviceSubtitle =>
      'Escolher arquivos do dispositivo usando o seletor de arquivos do sistema';

  @override
  String get singleFileCryptoFromVaultTitle => 'De Cofre Montado';

  @override
  String get singleFileCryptoFromVaultSubtitle =>
      'Escolher arquivos de um contêiner criptografado aberto';

  @override
  String get singleFileCryptoSelectDestinationTitle =>
      'Selecionar Pasta de Destino';

  @override
  String get singleFileCryptoDeviceFolderTitle =>
      'Pasta de Armazenamento do Dispositivo';

  @override
  String get singleFileCryptoDeviceFolderSubtitle =>
      'Salvar a saída em uma pasta no armazenamento do dispositivo';

  @override
  String get singleFileCryptoVaultFolderTitle => 'Pasta de Cofre Montado';

  @override
  String get singleFileCryptoVaultFolderSubtitle =>
      'Salvar a saída dentro de um contêiner criptografado aberto';

  @override
  String get toolsSectionBackupSync => 'Backup e Sincronização';

  @override
  String get toolVaultSyncTitle => 'Sincronização de Cofres';

  @override
  String get toolVaultSyncSubtitle =>
      'Comparar dois cofres e copiar o que estiver faltando ou mais recente';

  @override
  String get vaultSyncTapToSelect => 'Toque para selecionar um cofre e pasta';

  @override
  String get vaultSyncSwapTooltip => 'Trocar os dois armazenamentos';

  @override
  String get vaultSyncIntroTitle => 'Comparar Dois Cofres';

  @override
  String get vaultSyncCompareButton => 'Comparar';

  @override
  String get vaultSyncComparingLabel => 'Comparando cofres…';

  @override
  String get vaultSyncScanFailedTitle => 'Não foi possível ler uma pasta';

  @override
  String get vaultSyncScanFailedMessage =>
      'Uma pasta do cofre não pôde ser lida, então a comparação foi interrompida. Nada foi alterado. Bloqueie e desbloqueie o cofre e compare novamente.';

  @override
  String vaultSyncCompareStatsLabel(Object dirs, Object entries) {
    return 'Pastas verificadas: $dirs | Diferenças encontradas: $entries';
  }

  @override
  String get vaultSyncInSyncTitle => 'Já Sincronizado';

  @override
  String vaultSyncInSyncMessage(Object count) {
    return 'Todos os $count arquivos correspondentes são idênticos em ambos os lados.';
  }

  @override
  String get vaultSyncRecompareButton => 'Comparar Novamente';

  @override
  String vaultSyncDifferencesFoundLabel(Object count) {
    return '$count Diferenças Encontradas';
  }

  @override
  String vaultSyncInSyncCountLabel(Object count) {
    return '$count arquivos já correspondem em ambos os lados';
  }

  @override
  String vaultSyncBadgeConflicts(Object count) {
    return '$count precisam de revisão';
  }

  @override
  String get vaultSyncDirectionLabel => 'Direção da Sincronização';

  @override
  String get vaultSyncDirectionTwoWay => 'Bidirecional';

  @override
  String get vaultSyncDirectionTwoWaySubtitle =>
      'Copia arquivos ausentes e versões mais recentes para o outro lado.';

  @override
  String get vaultSyncStatusConflict => 'Requer Revisão';

  @override
  String get vaultSyncStatusTypeMismatch => 'Incompatibilidade de Tipo';

  @override
  String get vaultSyncTypeMismatchTooltip =>
      'Arquivo de um lado, pasta do outro — resolva no navegador de arquivos';

  @override
  String get vaultSyncChangeActionTooltip => 'Alterar ação de sincronização';

  @override
  String vaultSyncChangesQueuedLabel(Object count) {
    return '$count alterações na fila';
  }

  @override
  String get vaultSyncSyncNowButton => 'Sincronizar Agora';

  @override
  String get vaultSyncConfirmTitle => 'Iniciar Sincronização?';

  @override
  String vaultSyncConfirmMessage(Object count, Object bytes) {
    return 'Copia $count itens ($bytes) entre os dois lados. Arquivos com o mesmo nome são sobrescritos.';
  }

  @override
  String vaultSyncPickLocationTitle(Object side) {
    return 'Selecionar Cofre e Pasta ($side)';
  }

  @override
  String get vaultSyncOverlapWarning =>
      'As pastas não podem ser iguais nem estar aninhadas.';

  @override
  String vaultSyncPlaintextWarning(Object targets) {
    return 'Arquivos copiados de um cofre para $targets são armazenados sem criptografia.';
  }

  @override
  String get vaultSyncTargetKindVault => 'Cofre criptografado';

  @override
  String get vaultSyncTargetKindDevice =>
      'Armazenamento do dispositivo · sem criptografia';

  @override
  String get vaultSyncTargetKindProvider =>
      'Provedor de documentos · sem criptografia';

  @override
  String get vaultSyncEnableLocalStorageTooltip =>
      'Ativar acesso ao armazenamento local';

  @override
  String get vaultSyncNoStoragesTitle =>
      'Ainda não há armazenamento para sincronizar';

  @override
  String get vaultSyncNoStoragesMessage =>
      'Adicione uma pasta ou provedor com +, ou monte um cofre.';

  @override
  String get vaultSyncReadOnlyBadge => 'Somente leitura';

  @override
  String get vaultSyncReadOnlyTooltip =>
      'Cofre somente leitura — não é possível copiar arquivos para ele';

  @override
  String get vaultSyncSyncingButton => 'Sincronizando…';

  @override
  String get vaultSyncNotEnoughSpaceTitle => 'Espaço Insuficiente';

  @override
  String vaultSyncNotEnoughSpaceMessage(
    Object side,
    Object required,
    Object free,
  ) {
    return 'Espaço insuficiente em $side: necessário $required, livre $free.';
  }

  @override
  String get removeMasterPasswordTitle => 'Remover Senha Mestra';

  @override
  String get confirmRemoveMasterPasswordMessage =>
      'Digite sua Senha Mestra atual para confirmar a remoção:';

  @override
  String get incorrectPassword => 'Senha incorreta';

  @override
  String get rememberPerFolderLayoutLabel =>
      'Lembrar layout e ordenação por pasta';

  @override
  String get rememberPerFolderLayoutDesc =>
      'Salva o layout (lista, grade, mosaico) e a ordenação por pasta';

  @override
  String get defaultFolderLayoutLabel => 'Layout padrão da pasta';

  @override
  String get fileInfoAction => 'Info';

  @override
  String get goToLocationAction => 'Ir para o local';

  @override
  String get copyPathAction => 'Copiar caminho';

  @override
  String get automationTileTitle => 'Automação';

  @override
  String get automationTileSubtitle =>
      'Permitir que a automação desbloqueie, bloqueie, importe ou exporte arquivos deste cofre';

  @override
  String get automationScreenTitle => 'Automação (Tasker / MacroDroid)';

  @override
  String get automationUsbUnsupportedMessage =>
      'A automação ainda não está disponível para cofres conectados via USB.';

  @override
  String get automationThisVaultSectionHeader => 'Este cofre';

  @override
  String get automationAccessLabel => 'Acesso à automação';

  @override
  String get automationPasswordSectionHeader => 'Senha de automação';

  @override
  String get automationPasswordStoredHint =>
      'Há uma senha salva para UNLOCK_VAULT sem supervisão. Salve uma nova para substituí-la ou salve vazio para apagá-la. A automação também pode enviar uma senha no broadcast.';

  @override
  String get automationPasswordNotStoredHint =>
      'Opcional. Sem ela, a automação precisa enviar uma senha em cada broadcast UNLOCK_VAULT.';

  @override
  String get automationNewPasswordFieldLabel => 'Nova senha';

  @override
  String get automationPasswordFieldLabel => 'Senha';

  @override
  String get automationClearPasswordButton => 'Apagar senha armazenada';

  @override
  String get automationSavePasswordButton => 'Salvar senha';

  @override
  String get automationTokenSectionHeader => 'Token de API';

  @override
  String get automationTokenDescription =>
      'Compartilhado por todos os cofres com acesso de automação. Enviado de volta em cada broadcast; um token errado ou ausente é ignorado silenciosamente.';

  @override
  String get automationRegenerateTokenButton => 'Regenerar token';

  @override
  String get automationRegenerateTokenDialogTitle => 'Regenerar token?';

  @override
  String get automationRegenerateTokenDialogMessage =>
      'Perfis do Tasker e macros do MacroDroid que usam o token atual deixam de funcionar silenciosamente até você atualizá-los.';

  @override
  String get automationRegenerateConfirmLabel => 'Regenerar';

  @override
  String get automationTokenRegeneratedMessage => 'Token regenerado.';

  @override
  String get automationRegenerateTokenFailedMessage =>
      'Não foi possível regenerar o token.';

  @override
  String get automationUpdateSettingsFailedMessage =>
      'Não foi possível atualizar as configurações de automação.';

  @override
  String get automationSavePasswordFailedMessage =>
      'Não foi possível salvar a senha de automação.';

  @override
  String get automationPasswordClearedMessage => 'Senha de automação apagada.';

  @override
  String get automationPasswordSavedMessage => 'Senha de automação salva.';

  @override
  String get automationConfigSectionHeader => 'Strings de configuração';

  @override
  String get automationConfigIntro =>
      'Toque em um valor para copiá-lo. No Tasker, use \"Send Intent\"; no MacroDroid, use \"Intent\" com Intent Type definido como Broadcast. Activity ou Service falham com \"unable to find explicit activity class\".';

  @override
  String get automationConfigPackageLabel => 'Nome do pacote';

  @override
  String get automationConfigClassLabel => 'Classe do receptor';

  @override
  String get automationConfigVaultUriLabel => 'URI deste cofre';

  @override
  String get automationConfigActionsSectionHeader => 'Ações de transmissão';

  @override
  String get automationActionUnlockLabel => 'Desbloquear cofre';

  @override
  String get automationActionLockLabel => 'Bloquear cofre';

  @override
  String get automationActionImportLabel => 'Importar arquivo';

  @override
  String get automationActionExportLabel => 'Exportar arquivo';

  @override
  String get automationActionWipeLabel => 'Apagar arquivo';

  @override
  String get automationActionEmergencyLockLabel =>
      'Bloqueio de emergência (Nível 1)';

  @override
  String get automationActionEmergencyPurgeLabel => 'Limpeza de emergência';

  @override
  String get automationTierOffLabel => 'Desativado';

  @override
  String get automationTierOffSubtitle =>
      'A automação não pode acessar este cofre';

  @override
  String get automationTierLifecycleLabel => 'Somente desbloquear / bloquear';

  @override
  String get automationTierLifecycleSubtitle =>
      'A automação pode desbloquear e bloquear este cofre, nada além disso';

  @override
  String get automationTierFullLabel =>
      'Desbloquear / bloquear + importação-exportação de arquivos + sincronização';

  @override
  String get automationTierFullSubtitle =>
      'A automação também pode sincronizar pastas e importar ou exportar arquivos enquanto este cofre estiver desbloqueado';

  @override
  String get automationTutorialLinkLabel =>
      'Ler o tutorial completo passo a passo';

  @override
  String get showHiddenFilesLabel => 'Mostrar Arquivos Ocultos';

  @override
  String get showHiddenFilesDesc =>
      'Exibir arquivos ocultos (dotfiles) e pastas do sistema';

  @override
  String get dontAskAgain => 'Não perguntar novamente';

  @override
  String get deleteAfterImportLabel => 'Excluir arquivos após a importação';

  @override
  String get deleteAfterImportModeAsk => 'Perguntar sempre';

  @override
  String get deleteAfterImportModeAskSubtitle =>
      'Perguntar se deseja excluir os arquivos originais após a importação';

  @override
  String get deleteAfterImportModeKeep => 'Manter originais (não excluir)';

  @override
  String get deleteAfterImportModeKeepSubtitle =>
      'Nunca excluir os arquivos originais e não perguntar';

  @override
  String get deleteAfterImportModeDelete => 'Excluir originais automaticamente';

  @override
  String get deleteAfterImportModeDeleteSubtitle =>
      'Excluir automaticamente os arquivos originais do dispositivo após a importação';

  @override
  String get deleteAfterImportVaultSettingLabel =>
      'Excluir arquivos após a importação neste cofre';

  @override
  String get deleteAfterImportInheritGlobal => 'Herdar padrão global';

  @override
  String deleteAfterImportInheritGlobalSubtitle(String mode) {
    return 'Usando o padrão global: $mode';
  }

  @override
  String get deleteAfterImportVaultAsk => 'Perguntar sempre';

  @override
  String get deleteAfterImportVaultKeep =>
      'Sempre manter os arquivos de origem';

  @override
  String get deleteAfterImportVaultDelete =>
      'Sempre excluir os arquivos de origem';

  @override
  String get wizardBackButton => 'Voltar';

  @override
  String get wizardNextButton => 'Próximo';

  @override
  String get wizardStepBasicInfoTitle => 'Informações Básicas';

  @override
  String get wizardStepReviewTitle => 'Revisão';

  @override
  String get wizardCreateTypePrompt => 'O que você gostaria de criar?';

  @override
  String get wizardChooseFormatPrompt => 'Escolha um formato de contêiner';

  @override
  String get wizardEncryptionDetailsRowTitle => 'Detalhes de Criptografia';

  @override
  String get wizardSummaryTitle => 'Resumo';

  @override
  String get wizardSummaryPasswordLabel => 'Senha';

  @override
  String get wizardPasswordSetValue => 'Definida';

  @override
  String get wizardPasswordNotSetValue =>
      'Não definida (usando arquivos-chave)';

  @override
  String get wizardSummaryKeyfilesLabel => 'Arquivos-chave';

  @override
  String get wizardSummaryPimDefaultValue => 'Padrão';

  @override
  String get wizardSummaryPimLabel => 'PIM';

  @override
  String get wizardSummaryDriveLabel => 'Unidade USB';

  @override
  String get sectionKeyStorageIntegration =>
      'Armazenamento de Chaves e Acesso ao Sistema';

  @override
  String get advancedOptionsTitle => 'Opções Avançadas';

  @override
  String get audioTrackTitle => 'Faixa de Áudio';

  @override
  String get noAudioTracksAvailable => 'Nenhuma faixa de áudio disponível';

  @override
  String trackNumberLabel(int number) {
    return 'Faixa $number';
  }

  @override
  String subtitleTrackNumberLabel(int number) {
    return 'Legenda $number';
  }

  @override
  String get offLabel => 'Desativado';

  @override
  String get externalSubtitlesLabel => 'Legendas Externas (.srt/.vtt)';

  @override
  String get subtitleSizeSmall => 'P';

  @override
  String get subtitleSizeMedium => 'M';

  @override
  String get subtitleSizeLarge => 'G';

  @override
  String get subtitleSizeExtraLarge => 'XG';

  @override
  String get subtitlePositionLabel => 'Posição';

  @override
  String get subtitlePositionBottom => 'Inferior';

  @override
  String get subtitlePositionLower => 'Inferior baixo';

  @override
  String get subtitlePositionCenter => 'Centro';

  @override
  String get subtitlePositionTop => 'Superior';

  @override
  String get editImageAction => 'Editar Imagem';

  @override
  String get imageEditorUnsupportedFormatMessage =>
      'Este formato de imagem não é compatível com edição.';

  @override
  String get cropToolLabel => 'Cortar';

  @override
  String get drawToolLabel => 'Desenhar';

  @override
  String get textToolLabel => 'Texto';

  @override
  String get redactToolLabel => 'Ocultar';

  @override
  String get rotateRightTooltip => 'Girar à direita';

  @override
  String get cropAspectFreeLabel => 'Livre';

  @override
  String get cropAspectSquareLabel => 'Quadrado';

  @override
  String get cropAspectOriginalLabel => 'Original';

  @override
  String get resetImageTooltip => 'Restaurar original';

  @override
  String get resetImageConfirmTitle => 'Redefinir imagem?';

  @override
  String get resetImageConfirmMessage =>
      'Descarta todas as alterações de corte e desenho desta sessão.';

  @override
  String get addTextAnnotationTitle => 'Adicionar texto';

  @override
  String get addTextAnnotationHint => 'Digite algo…';

  @override
  String get saveImageSheetTitle => 'Salvar alterações';

  @override
  String get saveAsNewFileOption => 'Salvar como novo arquivo';

  @override
  String get overwriteOriginalOption => 'Substituir original';

  @override
  String get newFileNameLabel => 'Nome do arquivo';

  @override
  String get imageEditorPngNoteMessage =>
      'As imagens editadas são salvas como PNG.';

  @override
  String get imageSavedMessage => 'Imagem salva';

  @override
  String imageSaveFailedMessage(String error) {
    return 'Não foi possível salvar a imagem: $error';
  }

  @override
  String get advancedRenameButton => 'Avançado';

  @override
  String get advancedRenameBatchTitle => 'Renomeação em Lote';

  @override
  String get advancedRenameRulesTab => 'Regras';

  @override
  String advancedRenamePreviewTab(int count) {
    return 'Pré-visualização ($count)';
  }

  @override
  String get advancedRenameSearchReplaceTitle => 'Localizar e Substituir';

  @override
  String get advancedRenameFindTextLabel => 'Localizar texto';

  @override
  String get advancedRenameFindTextHint =>
      'Digite o texto ou padrão a corresponder...';

  @override
  String get advancedRenameReplaceWithLabel => 'Substituir por';

  @override
  String get advancedRenameReplaceWithHint => 'Novo texto ou variáveis...';

  @override
  String get advancedRenameInsertVariableTooltip =>
      'Inserir token de variável dinâmica';

  @override
  String get advancedRenameDateTimeTokens => 'TOKENS DE DATA E HORA';

  @override
  String advancedRenameStandardDate(String token) {
    return 'Data padrão ($token)';
  }

  @override
  String advancedRenameYearFourDigit(String token) {
    return 'Ano com 4 dígitos ($token)';
  }

  @override
  String advancedRenameMonth(String token) {
    return 'Mês ($token)';
  }

  @override
  String advancedRenameDayOfMonth(String token) {
    return 'Dia do mês ($token)';
  }

  @override
  String advancedRenameTime(String token) {
    return 'Hora ($token)';
  }

  @override
  String get advancedRenameDynamicIdentifiers => 'IDENTIFICADORES DINÂMICOS';

  @override
  String advancedRenameUniqueUuid(String token) {
    return 'UUID v4 único ($token)';
  }

  @override
  String get advancedRenameRandomAlphanumeric =>
      'Alfanumérico aleatório (8 caracteres)';

  @override
  String get advancedRenameRandomDigits => 'Dígitos aleatórios (6 dígitos)';

  @override
  String get advancedRenameEmbeddedCounter => 'CONTADOR INCORPORADO';

  @override
  String advancedRenamePaddedCounter(String token) {
    return 'Contador preenchido ($token)';
  }

  @override
  String get advancedRenameRegex => 'Regex';

  @override
  String get advancedRenameMatchCase => 'Diferenciar maiúsculas/minúsculas';

  @override
  String get advancedRenameAllOccurrences => 'Todas as ocorrências';

  @override
  String get advancedRenameScopeFormatting => 'Escopo e Formatação';

  @override
  String get advancedRenameApplyChangesTo => 'Aplicar alterações a';

  @override
  String get advancedRenameFilename => 'Nome do arquivo';

  @override
  String get advancedRenameExtension => 'Extensão';

  @override
  String get advancedRenameBoth => 'Ambos';

  @override
  String get advancedRenameCaseTransformation =>
      'Transformação de Maiúsculas/Minúsculas';

  @override
  String get advancedRenameNoChange => 'Sem alteração';

  @override
  String get advancedRenameTitleCase => 'Iniciais Maiúsculas';

  @override
  String get advancedRenameCapitalize => 'Capitalizar';

  @override
  String get advancedRenameSequentialCounter => 'Contador Sequencial';

  @override
  String get advancedRenameCounterDescription =>
      'Acrescenta números ordenados no início ou no fim';

  @override
  String get advancedRenameSuffix => 'Sufixo (fim)';

  @override
  String get advancedRenamePrefix => 'Prefixo (início)';

  @override
  String get advancedRenameStartAt => 'Começar em';

  @override
  String get advancedRenameDigits => 'Dígitos';

  @override
  String get advancedRenameDigitsHint => 'ex.: 2 (01)';

  @override
  String get advancedRenameSeparator => 'Separador';

  @override
  String get advancedRenameSeparatorHint => '_ ou -';

  @override
  String get advancedRenameLivePreview => 'Pré-visualização ao vivo';

  @override
  String get advancedRenameDeselect => 'Desmarcar';

  @override
  String get advancedRenameSelectAll => 'Selecionar tudo';

  @override
  String get advancedRenameNoFilesSelected => 'Nenhum arquivo selecionado';

  @override
  String get advancedRenameNameConflictDetected => 'Conflito de nome detectado';

  @override
  String get advancedRenameCheckPreviewToFix =>
      'Verifique a aba Pré-visualização para corrigir';

  @override
  String get advancedRenameReadyToRename => 'Pronto para renomear';

  @override
  String get advancedRenameErrorsDetected => 'Erros detectados';

  @override
  String advancedRenameApply(int count) {
    return 'Aplicar ($count)';
  }

  @override
  String get advancedRenameNameCollisionWithinBatch =>
      'Conflito de nome dentro do lote.';

  @override
  String get advancedRenameCollidesWithUnselectedFile =>
      'Conflita com um arquivo não selecionado.';

  @override
  String advancedRenameReadyCount(int valid, int total) {
    return '$valid prontos para renomear (de $total no total)';
  }

  @override
  String advancedRenameReadyOfTotal(int valid, int total) {
    return '$valid de $total prontos';
  }

  @override
  String advancedRenameRenamedItems(int succeeded, int failed) {
    return '$succeeded itens renomeados ($failed falharam).';
  }

  @override
  String advancedRenameSuccessfullyRenamed(int count) {
    return '$count itens renomeados com sucesso.';
  }

  @override
  String get advancedRenameMonthsFull =>
      'janeiro|fevereiro|março|abril|maio|junho|julho|agosto|setembro|outubro|novembro|dezembro';

  @override
  String get advancedRenameMonthsAbbr =>
      'jan|fev|mar|abr|mai|jun|jul|ago|set|out|nov|dez';

  @override
  String get advancedRenameDaysFull =>
      'segunda-feira|terça-feira|quarta-feira|quinta-feira|sexta-feira|sábado|domingo';

  @override
  String get advancedRenameDaysAbbr => 'seg|ter|qua|qui|sex|sáb|dom';

  @override
  String get advancedRenameResolveConflicts =>
      'Resolva os conflitos de nome antes de aplicar';

  @override
  String advancedRenameChangedCount(int changed, int total) {
    return '$changed de $total';
  }

  @override
  String get automationKeyfilesPimSectionHeader => 'Arquivos-chave e PIM';

  @override
  String get automationKeyfilesPimDescription =>
      'Armazenado junto com a senha de automação e usado da mesma forma em UNLOCK_VAULT, para cofres VeraCrypt/LUKS que exigem arquivo-chave ou PIM não padrão.';

  @override
  String get automationSavePimButton => 'Salvar PIM';

  @override
  String get automationCameraDescription =>
      'Permite que a automação acione TAKE_PHOTO / START_RECORDING / STOP_RECORDING / START_AUDIO_RECORDING / STOP_AUDIO_RECORDING neste cofre. Desativado por padrão, mesmo com acesso total: uma foto não exige nenhum indicador na tela, então esta é uma permissão separada.';

  @override
  String get automationOverlayPermissionTitle => 'Sobrepor a outros apps';

  @override
  String get automationPimSavedMessage => 'PIM salvo';

  @override
  String get automationActionImportFolderLabel => 'Importar pasta';

  @override
  String get automationActionExportFolderLabel => 'Exportar pasta';

  @override
  String get automationActionTakePhotoLabel => 'Tirar foto';

  @override
  String get automationActionStartAudioRecordingLabel =>
      'Iniciar gravação de áudio';

  @override
  String get automationActionStopAudioRecordingLabel =>
      'Parar gravação de áudio';

  @override
  String get filePropertiesSectionHeader => 'PROPRIEDADES DO ARQUIVO';

  @override
  String get fullPathLabel => 'Caminho completo';

  @override
  String get modifiedLabel => 'Modificado';

  @override
  String get vaultLabel => 'Cofre';

  @override
  String get mediaDimensionsSectionHeader => 'MÍDIA E DIMENSÕES';

  @override
  String get resolutionLabel => 'Resolução';

  @override
  String get aspectRatioLabel => 'Proporção';

  @override
  String get formatLabel => 'Formato';

  @override
  String get exifCameraDataSectionHeader => 'DADOS EXIF E DA CÂMERA';

  @override
  String get cameraLabel => 'Câmera';

  @override
  String get lensLabel => 'Lente';

  @override
  String get dateTakenLabel => 'Data da captura';

  @override
  String get shutterSpeedLabel => 'Velocidade do obturador';

  @override
  String get apertureLabel => 'Abertura';

  @override
  String get isoLabel => 'ISO';

  @override
  String get focalLengthLabel => 'Distância focal';

  @override
  String get flashLabel => 'Flash';

  @override
  String get softwareLabel => 'Software';

  @override
  String get gpsLocationLabel => 'Localização GPS';

  @override
  String get integrityChecksumSectionHeader => 'INTEGRIDADE E CHECKSUM';

  @override
  String get computingHashMessage => 'Calculando hash…';

  @override
  String get copyDiagnosticsButton => 'Copiar diagnóstico';

  @override
  String get hwAcceleratedBadge => 'ACELERADO POR HW';

  @override
  String get swDecoderBadge => 'DECODIFICADOR SW';

  @override
  String get videoDecoderHardwareSection => 'DECODIFICADOR DE VÍDEO E HARDWARE';

  @override
  String get decoderNameLabel => 'Nome do decodificador';

  @override
  String get accelerationLabel => 'Aceleração';

  @override
  String get hardwareGpuDirect => 'Hardware (GPU direta)';

  @override
  String get softwareCpuFallback => 'Software (fallback de CPU)';

  @override
  String get unknownValue => 'Desconhecido';

  @override
  String get framerateLabel => 'Taxa de quadros';

  @override
  String get variableOrUnknown => 'Variável / Desconhecido';

  @override
  String get videoCodecLabel => 'Codec de vídeo';

  @override
  String get autoDetected => 'Detectado automaticamente';

  @override
  String get colorFormatLabel => 'Formato de cor';

  @override
  String get initLatencyLabel => 'Latência de inicialização';

  @override
  String get audioEngineSection => 'MOTOR DE ÁUDIO';

  @override
  String get audioDecoderLabel => 'Decodificador de áudio';

  @override
  String get audioCodecLabel => 'Codec de áudio';

  @override
  String get pipelineHealthSection => 'PIPELINE E ESTADO';

  @override
  String get playbackStateLabel => 'Estado de reprodução';

  @override
  String get decryptedBufferLabel => 'Buffer descriptografado';

  @override
  String secondsCached(String seconds) {
    return '$seconds s em cache';
  }

  @override
  String get droppedFramesLabel => 'Quadros descartados';

  @override
  String nFrames(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count quadros',
      one: '1 quadro',
    );
    return '$_temp0';
  }

  @override
  String get sourceStorageLabel => 'Armazenamento de origem';

  @override
  String directJniStreamSource(int volId) {
    return 'Fluxo JNI C++ direto (volId=$volId)';
  }

  @override
  String get filesTabLabel => 'Arquivos';

  @override
  String get filesPermissionMessage =>
      'Permita acesso para navegar pelos arquivos no seu dispositivo.';

  @override
  String get filesEmptyMessage => 'Esta pasta está vazia.';

  @override
  String get filesDeleteFailed => 'Não foi possível excluir';

  @override
  String get toolHeaderBackupTitle => 'Backup de cabeçalho';

  @override
  String get toolHeaderBackupSubtitle =>
      'Fazer backup ou restaurar cabeçalhos de contêineres e configurações de cofres';

  @override
  String get headerBackupModeExport => 'Salvar backup';

  @override
  String get headerBackupModeRestore => 'Restaurar backup';

  @override
  String get headerBackupPickExportTarget =>
      'Escolha o que você deseja fazer backup.';

  @override
  String get headerBackupPickRestoreTarget =>
      'Escolha onde deseja restaurar o backup.';

  @override
  String get headerBackupTargetContainerSubtitle => 'VeraCrypt, LUKS1 ou LUKS2';

  @override
  String get headerBackupTargetFolderSubtitle =>
      'gocryptfs, CryFS ou Cryptomator';

  @override
  String get headerBackupExportInfoBanner =>
      'O cabeçalho de um contêiner guarda o material de chaves. Se for perdido (setores defeituosos, gravação com falha), os dados ficam irrecuperáveis mesmo que estejam intactos. Cofres de pasta guardam isso em um pequeno arquivo de configuração na raiz. Guarde o backup separado do contêiner.';

  @override
  String get headerBackupRestoreInfoBanner =>
      'Restaurar sobrescreve o cabeçalho (ou arquivo de configuração) do destino com o backup. O backup é verificado antes para este formato, mas confirme que escolheu o destino certo.';

  @override
  String headerBackupUnhealthyExportWarning(String diagnosis) {
    return 'Este contêiner não está íntegro ($diagnosis); o backup terá o mesmo problema. Execute “Verificar e Reparar” primeiro, ou faça o backup mesmo assim se for sua única chance.';
  }

  @override
  String get headerBackupBackUpAnyway => 'Fazer backup mesmo assim';

  @override
  String get headerBackupExportHeader => 'Exportar cabeçalho';

  @override
  String get headerBackupSavedBanner =>
      'Backup salvo. Guarde-o separado do contêiner.';

  @override
  String get headerBackupSaveBackupFile => 'Salvar arquivo de backup';

  @override
  String get headerBackupPickBackupFile => 'Escolher arquivo de backup';

  @override
  String get headerBackupMismatchFolderVaultError =>
      'Este backup é de um cofre de pasta, mas o destino é um arquivo de contêiner.';

  @override
  String get headerBackupMismatchContainerFileError =>
      'Este backup é de um arquivo de contêiner, mas o destino é um cofre de pasta.';

  @override
  String get headerBackupRestoredSuccess => 'Cabeçalho restaurado.';

  @override
  String get headerBackupRestore => 'Restaurar';

  @override
  String headerBackupBackedUpAt(String date) {
    return 'backup feito em $date';
  }

  @override
  String get headerBackupLogIdle =>
      'A saída do log do console permanece inativa...';

  @override
  String get compositeCreateScreenTitle => 'Criar contêiner composto';

  @override
  String get compositeProcessingStatus => 'Processando…';

  @override
  String compositeCarrierFilesCountHeader(int count) {
    return 'Arquivos portadores ($count)';
  }

  @override
  String get compositeAddCarrierFilesTitle => 'Adicionar arquivos portadores';

  @override
  String get compositeAddCarrierFilesSubtitle =>
      'Escolha imagens, vídeos, áudios ou documentos';

  @override
  String get compositeBrowseButtonLabel => 'Procurar';

  @override
  String compositeCarrierAllocatableSubtitle(String format, String size) {
    return '$format • Alocável: $size';
  }

  @override
  String get compositeCarrierAnalyzingStatus => 'Analisando…';

  @override
  String get compositeTotalUsableCapacityHeader => 'Capacidade útil total';

  @override
  String compositeCapacityDistributedSubtitle(int count) {
    return 'Distribuída em $count arquivos (alinhada a setores de 512 B)';
  }

  @override
  String get compositePimFieldLabel =>
      'PIM (Multiplicador de Iteração Pessoal)';

  @override
  String get compositeRememberContainerTitle => 'Lembrar este contêiner';

  @override
  String get compositeRememberContainerSubtitle =>
      'Fixe no painel para não precisar escolher esses arquivos de novo. Quais arquivos estão vinculados fica armazenado criptografado neste dispositivo.';

  @override
  String get compositeEncryptionAndFilesystemHeader =>
      'Criptografia e sistema de arquivos';

  @override
  String get compositeEncryptionAlgorithmLabel => 'Algoritmo de criptografia';

  @override
  String get compositeHashAlgorithmLabel => 'Algoritmo de hash (KDF)';

  @override
  String get compositeFilesystemTypeLabel => 'Tipo de sistema de arquivos';

  @override
  String get compositeQuickFormatTitle => 'Formatação rápida';

  @override
  String get compositeQuickFormatSubtitle =>
      'Pula o preenchimento com zeros do espaço alocado no portador';

  @override
  String get compositeCreateContainerButton => 'Criar contêiner';

  @override
  String get compositeCreateSuccessMessage =>
      'Contêiner composto criado com sucesso!';

  @override
  String compositeDefaultContainerName(int count) {
    return 'Contêiner composto ($count arquivos)';
  }

  @override
  String get compositeAlreadyHaveUnlockPrompt =>
      'Já possui um contêiner composto? Desbloquear e montar';

  @override
  String compositeBadgeMultipleCarriers(int count) {
    return 'Composto ($count portadores)';
  }

  @override
  String get compositeBadgeSingleCarrier => 'Portador composto (1 selecionado)';

  @override
  String get compositeBadgeDefault => 'Contêiner composto';

  @override
  String get compositeSingleCarrierWarningBanner =>
      'Portador composto detectado. Todos os arquivos portadores são necessários para desbloquear.';

  @override
  String get compositeCarriersMissingTitle => 'Portadores compostos ausentes';

  @override
  String get compositeCarriersMissingExplanation =>
      'Um ou mais arquivos portadores foram movidos ou estão inacessíveis.';

  @override
  String get compositeRelocateCarriersButton => 'Reubicar arquivos portadores';

  @override
  String get generateStrongPasswordTooltip => 'Gerar senha forte';

  @override
  String get cryfsBlockSizeDefaultLabel => '32 KiB (padrão)';

  @override
  String get hiddenVolumeConfiguredInNextStepNotice =>
      'Os parâmetros do volume oculto são definidos na próxima etapa.';

  @override
  String get hiddenVolumeExplanationBanner =>
      'Um volume oculto fica no espaço livre do volume externo. A senha e os arquivos-chave DEVEM ser diferentes dos do volume externo.';

  @override
  String get hiddenVolumeCredentialsSectionHeader =>
      'Credenciais do volume oculto';

  @override
  String get hiddenVolumeSizeAndFormatSectionHeader =>
      'Tamanho e formato do volume oculto';

  @override
  String get shareSheetIntegrationTitle =>
      'Integração com menu de compartilhamento';

  @override
  String get shareSheetIntegrationSubtitle =>
      'Permite que outros apps compartilhem arquivos com um cofre pelo menu Compartilhar do Android.';

  @override
  String get shareSheetIntegrationUpdateErrorMessage =>
      'Não foi possível atualizar a integração com o menu de compartilhamento.';

  @override
  String get autoLockOnShareImportTitle =>
      'Bloqueio automático após importação';

  @override
  String get autoLockOnShareImportSubtitle =>
      'Bloqueia de novo um cofre que foi desbloqueado apenas para importar um arquivo compartilhado';

  @override
  String get shareImportExpiredMessage =>
      'Nada para importar — a solicitação de compartilhamento expirou.';

  @override
  String get sharedFileDefaultDisplayName => 'Arquivo compartilhado';

  @override
  String importingSharedFilesMessage(int count, String destination) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importando $count arquivos para $destination',
      one: 'Importando 1 arquivo para $destination',
    );
    return '$_temp0';
  }

  @override
  String sharedFileSavedMessage(int count, String destination) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count arquivos salvos em $destination',
      one: '1 arquivo salvo em $destination',
    );
    return '$_temp0';
  }

  @override
  String get sharedFileSaveFailedMessage =>
      'Não foi possível salvar o arquivo compartilhado.';

  @override
  String get saveToVaultTitle => 'Salvar no cofre';

  @override
  String get noVaultsAvailableAddFromDashboardPrompt =>
      'Nenhum cofre ainda. Adicione um no painel primeiro.';

  @override
  String get vaultStatusUnlocked => 'Desbloqueado';

  @override
  String get vaultStatusLocked => 'Bloqueado';

  @override
  String get compositeCarrierGrowthSectionHeader => 'Furtividade e capacidade';

  @override
  String get compositeCarrierGrowthSliderTitle =>
      'Crescimento dos arquivos portadores';

  @override
  String compositeCarrierGrowthPercentLabel(int percent) {
    return '+$percent% por arquivo';
  }

  @override
  String get compositeCarrierGrowthUltraStealthDesc =>
      'Ultra furtivo (~5%): Os arquivos mal aumentam de tamanho. Totalmente indistinguível da variação natural do sensor da câmera.';

  @override
  String get compositeCarrierGrowthRecommendedDesc =>
      'Recomendado (~10%): Equilibra furtividade com boa capacidade utilizável do cofre.';

  @override
  String get compositeCarrierGrowthHighCapacityDesc =>
      'Alta capacidade (~20%+): Maximiza o espaço do cofre, mas os arquivos portadores aumentam visivelmente.';

  @override
  String get emergencyPanicTitle => 'Pânico de Emergência e Coação';

  @override
  String get emergencyPanicSubtitle =>
      'Gatilhos de pânico, bloco de Configurações Rápidas, PanicKit e desbloqueio por coação';

  @override
  String get sectionPanicTiers => 'Nível de Limpeza de Pânico';

  @override
  String get panicTierSessionLabel => 'Nível 1: Limpeza de Sessão';

  @override
  String get panicTierSessionSubtitle =>
      'Desmonta cofres, zera a memória e apaga as senhas lembradas';

  @override
  String get panicTierCredentialLabel => 'Nível 2: Limpeza de Credenciais';

  @override
  String get panicTierCredentialSubtitle =>
      'Apaga a lista de cofres, redefine o bloqueio mestre e as configurações e limpa o Keystore';

  @override
  String get panicTierNuclearLabel => 'Nível 3: Limpeza Total (Nuclear)';

  @override
  String get panicTierNuclearSubtitle =>
      'Preenche com zeros e destrói todo o armazenamento do app e solicita a desinstalação';

  @override
  String get panicQuickTileTitle => 'Bloco de Configurações Rápidas';

  @override
  String get panicQuickTileSubtitle =>
      'Ativa o bloco das Configurações Rápidas para disparar imediatamente o nível configurado';

  @override
  String get triggerPanicNowTitle => 'Disparar Pânico Agora';

  @override
  String get triggerPanicNowSubtitle =>
      'Executa imediatamente o nível de limpeza de pânico configurado';

  @override
  String get triggerPanicConfirmTitle => 'Disparar Pânico de Emergência?';

  @override
  String triggerPanicConfirmMessage(String tier) {
    return 'Executa $tier imediatamente. Contêineres abertos e credenciais são apagados conforme este nível.';
  }

  @override
  String get triggerPanicButton => 'Disparar Pânico';

  @override
  String get sectionPanicBootTrigger => 'Apagar ao reiniciar';

  @override
  String get panicBootTriggerLevelLabel => 'Nível a executar ao reiniciar';

  @override
  String get panicBootTriggerArmTitle => 'Armar para o próximo reinício';

  @override
  String panicBootTriggerArmedSubtitle(Object tier) {
    return 'Armado — $tier é executado na próxima inicialização e depois é desarmado';
  }

  @override
  String get panicBootTriggerDisarmedSubtitle =>
      'Desativado — o reinício do dispositivo funcionará normalmente';

  @override
  String get panicBootTriggerConfirmTitle => 'Armar limpeza ao reiniciar?';

  @override
  String panicBootTriggerConfirmMessage(Object tier) {
    return 'Na próxima inicialização — inclusive uma reinicialização normal ou atualização automática — $tier é executado automaticamente antes de você abrir o app. Dispara uma vez e depois é desarmado.';
  }

  @override
  String get panicBootTriggerArmButton => 'Armar';

  @override
  String get panicBootTriggerArmedSuccessMessage =>
      'Acionador de inicialização armado';

  @override
  String get panicBootTriggerDisarmedSuccessMessage =>
      'Acionador de inicialização desarmado';

  @override
  String get sectionPanicKit => 'Respondente PanicKit';

  @override
  String get panicKitEnableSubtitle =>
      'Permite que apps de pânico pareados (ex.: Ripple, Wasted) acionem o pânico';

  @override
  String get panicKitEnforcePairingTitle => 'Exigir Pareamento de Apps';

  @override
  String get panicKitEnforcePairingSubtitle =>
      'Verifica a identidade do pacote e o resumo SHA-256 do certificado a cada acionamento';

  @override
  String get panicKitPairedAppLabel => 'App de Disparo Pareado';

  @override
  String get panicKitNoAppPaired => 'Nenhum app de disparo pareado';

  @override
  String get panicKitUnpairButton => 'Desparear';

  @override
  String get panicKitUnpairSuccess => 'Disparador PanicKit despareado';

  @override
  String get sectionDuressUnlock => 'Coação no Bloqueio Mestre';

  @override
  String get duressPasswordTitle => 'Senha de Coação';

  @override
  String get duressPasswordConfiguredSubtitle =>
      'Ativa — inserir esta senha na tela de bloqueio aciona a ação de coação';

  @override
  String get duressPasswordNotConfiguredSubtitle =>
      'Defina uma senha diferente na tela de bloqueio para acionar ações de emergência';

  @override
  String get removeDuressPasswordButton => 'Remover Senha de Coação';

  @override
  String get duressPasswordSetSuccess => 'Senha de coação configurada';

  @override
  String get duressPasswordRemovedSuccess => 'Senha de coação removida';

  @override
  String get duressPinConfiguredTitle => 'PIN de Coação';

  @override
  String get duressPinConfiguredSubtitle =>
      'Ativo — inserir este PIN no teclado aciona a ação de coação';

  @override
  String get duressPinNotConfiguredSubtitle =>
      'Defina um PIN diferente no teclado para acionar ações de emergência';

  @override
  String get removeDuressPinButton => 'Remover PIN de Coação';

  @override
  String get duressPinSetSuccess => 'PIN de coação configurado';

  @override
  String get duressPinRemovedSuccess => 'PIN de coação removido';

  @override
  String get duressPatternTitle => 'Padrão de Coação';

  @override
  String get duressPatternConfiguredSubtitle =>
      'Ativo — desenhar este padrão aciona a ação de coação';

  @override
  String get duressPatternNotConfiguredSubtitle =>
      'Desenhe um padrão diferente na tela de bloqueio para acionar ações de emergência';

  @override
  String get removeDuressPatternButton => 'Remover Padrão de Coação';

  @override
  String get duressPatternSetSuccess => 'Padrão de coação configurado';

  @override
  String get duressPatternRemovedSuccess => 'Padrão de coação removido';

  @override
  String get duressMatchesMasterPasswordError =>
      'A senha de coação não pode coincidir com a senha mestre';

  @override
  String get duressMatchesMasterPinError =>
      'Não pode coincidir com o PIN mestre';

  @override
  String get duressMatchesMasterPatternError =>
      'Não pode coincidir com o padrão mestre';

  @override
  String get masterMatchesDuressPasswordError =>
      'A senha mestre não pode coincidir com a senha de coação';

  @override
  String get masterMatchesDuressPinError =>
      'Não pode coincidir com o PIN de coação';

  @override
  String get masterMatchesDuressPatternError =>
      'Não pode coincidir com o padrão de coação';

  @override
  String get toolCompositeContainerTitle => 'Contêiner composto';

  @override
  String get toolCompositeContainerSubtitle =>
      'Incorporar e montar um cofre criptografado em vários arquivos de mídia';

  @override
  String get compositePasswordChangeNotSupportedMessage =>
      'A alteração de senha não é suportada para contêineres compostos';

  @override
  String get compositeNoCarrierFilesFoundError =>
      'Nenhum arquivo transportador encontrado para o contêiner composto';

  @override
  String get compositeIncorrectCredentialsOrCarrierMismatchError =>
      'Credenciais incorretas ou incompatibilidade no conjunto de transportadores';

  @override
  String get incorrectCredentialsOrInvalidContainer =>
      'Credenciais incorretas ou contêiner inválido';

  @override
  String get repairTargetFolderVaultOption => 'Cofre de pasta';

  @override
  String get repairTargetFolderVaultSubtitle =>
      'gocryptfs, CryFS ou Cryptomator';

  @override
  String get repairFolderVaultHealthyDeepScan =>
      'Nenhum problema encontrado -- conteúdo de todos os arquivos verificado.';

  @override
  String get repairFolderVaultHealthyStructureOnly =>
      'Nenhum problema estrutural. Execute uma verificação profunda com a senha para verificar também o conteúdo dos arquivos.';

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
      ' (apenas estrutura -- execute verificação profunda para checagem completa)';

  @override
  String get repairDeepScanWithPasswordButton =>
      'Verificação profunda com senha';

  @override
  String repairFolderVaultSummary(
    Object fixed,
    Object recovered,
    Object removed,
  ) {
    return 'Resumo do reparo: $fixed corrigidos, $recovered recuperados em /LOST+FOUND, $removed limpos.';
  }

  @override
  String get repairAndRecoverVaultButton => 'Reparar e recuperar cofre';

  @override
  String get repairScanAgainButton => 'Escanear novamente';

  @override
  String panicPurgeCompletedMessage(Object count) {
    return 'Purga de pânico concluída ($count bloqueados).';
  }

  @override
  String get usbPermissionRequiredError => 'Permissão USB necessária';

  @override
  String get logcatScrollToBottomTooltip => 'Rolar até o final';

  @override
  String logcatLinesCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count linhas',
      one: '1 linha',
    );
    return '$_temp0';
  }

  @override
  String get compositeSpaceTooSmallError =>
      'Espaço alocável muito pequeno (mínimo de 300 KB necessário)';

  @override
  String get compositeInitializingStatusMessage =>
      'Inicializando volume composto VeraCrypt…';

  @override
  String get compositeCreationFailedError =>
      'Falha ao criar contêiner composto';

  @override
  String get compositeSelectCarriersFirstError =>
      'Selecione os arquivos transportadores primeiro';

  @override
  String get compositePasswordOrKeyfileRequiredError =>
      'Senha ou arquivo chave é necessário';

  @override
  String get compositeMountingStatusMessage => 'Montando volume composto…';

  @override
  String get compositeAuthFailedOrCarrierMismatchError =>
      'Falha na autenticação ou incompatibilidade dos arquivos transportadores';

  @override
  String get layoutModeColumnedList => 'Lista colunada';

  @override
  String get longFileNameDisplayLabel => 'Nomes de arquivo longos';

  @override
  String get longFileNameEllipsizeStartLabel => 'Reticências no início';

  @override
  String get longFileNameEllipsizeStartDesc =>
      'Corta o início dos nomes longos; o fim e a extensão continuam visíveis.';

  @override
  String get longFileNameEllipsizeMiddleLabel => 'Reticências no meio';

  @override
  String get longFileNameEllipsizeMiddleDesc =>
      'Corta o meio dos nomes longos; o início e a extensão continuam visíveis.';

  @override
  String get longFileNameEllipsizeEndLabel => 'Reticências no fim';

  @override
  String get longFileNameEllipsizeEndDesc =>
      'Corta o fim dos nomes longos; o início continua visível.';

  @override
  String get longFileNameMarqueeLabel => 'Rolagem (Letreiro)';

  @override
  String get longFileNameMarqueeDesc =>
      'Rola o nome completo de um lado para o outro.';

  @override
  String get showItemActionsMenuLabel => 'Mostrar menu de 3 pontos nos itens';

  @override
  String get showItemActionsMenuDesc =>
      'Mostra um menu de 3 pontos em arquivos e pastas nas visualizações de lista, grade e mosaico';

  @override
  String get gridAspectRatioLabel => 'Proporção da grade';

  @override
  String get gridAspectSquareLabel => '1:1 (Quadrado)';

  @override
  String get gridAspectLandscapeLabel => '16:9 (Paisagem)';

  @override
  String get gridAspectPortraitLabel => '9:16 (Retrato)';

  @override
  String get autoHideAppBarLabel => 'Ocultar barra superior ao rolar';

  @override
  String get autoHideAppBarDesc =>
      'Oculta a barra superior ao rolar para baixo';

  @override
  String get autoHideToolbarLabel =>
      'Ocultar barra de ferramentas automaticamente ao rolar';

  @override
  String get autoHideToolbarDesc =>
      'Oculta a barra de ferramentas inferior ao rolar para baixo';

  @override
  String get autoHideBreadcrumbBarLabel =>
      'Ocultar barra de caminho automaticamente ao rolar';

  @override
  String get autoHideBreadcrumbBarDesc =>
      'Oculta a barra de caminho ao rolar para baixo';

  @override
  String get useFabForToolbarLabel =>
      'Usar botão flutuante para barra de ferramentas';

  @override
  String get useFabForToolbarDesc =>
      'Substitui a barra inferior por um botão flutuante';

  @override
  String get bottomSelectionBarLabel =>
      'Mostrar barra de seleção na parte inferior';

  @override
  String get bottomSelectionBarDesc =>
      'Exibir a barra de ferramentas de seleção na parte inferior em vez do topo';

  @override
  String get clipboardFabTapToPaste => 'Toque para colar, segure para detalhes';

  @override
  String get storageLocationsTitle => 'Locais de armazenamento';

  @override
  String get addStorageLocationTitle => 'Adicionar local de armazenamento';

  @override
  String get renameStorageLocationTitle => 'Renomear local';

  @override
  String get removeStorageLocationTitle => 'Remover local';

  @override
  String removeStorageLocationConfirm(String name) {
    return 'Remover \"$name\" dos locais de armazenamento? Os arquivos dele não são excluídos.';
  }

  @override
  String get storageLocationSelfReferenceError =>
      'Este é o armazenamento de cofres do próprio app e não pode ser adicionado como local externo. Abra-o pela lista de cofres.';

  @override
  String get internalStorageSubtitle => 'Armazenamento interno';

  @override
  String get mediaViewerActionPlayPause => 'Reproduzir / Pausar';

  @override
  String get mediaViewerActionPlaybackMode => 'Modo de reprodução';

  @override
  String get mediaViewerActionBookmark => 'Marcador';

  @override
  String get mediaViewerActionDiagnostics => 'Diagnóstico';

  @override
  String get mediaViewerCustomizeControls => 'Personalizar controles...';

  @override
  String get mediaPlayerControlsTitle => 'Controles do reprodutor multimídia';

  @override
  String get resumePlaybackTitle => 'Retomar reprodução';

  @override
  String get resumePlaybackAskEveryTime => 'Perguntar sempre';

  @override
  String get resumePlaybackNever => 'Nunca';

  @override
  String get resumePlaybackAlways => 'Sempre';

  @override
  String get resumePlaybackPromptTitle => 'Retomar reprodução?';

  @override
  String resumePlaybackPromptMessage(String position) {
    return 'Continuar de $position?';
  }

  @override
  String get resumePlaybackStartOver => 'Começar do início';

  @override
  String get resumePlaybackResume => 'Retomar';

  @override
  String get pictureInPictureTitle => 'Imagem em imagem automática';

  @override
  String get pictureInPictureAction => 'Imagem em imagem';

  @override
  String get mediaViewerActionLockControls => 'Bloquear controles';

  @override
  String get mediaViewerHoldToUnlock => 'Mantenha pressionado para desbloquear';

  @override
  String get keepAudioPlayingTitle => 'Continuar a reproduzir áudio ao fechar';

  @override
  String get mediaControlsResetSuccess =>
      'Controles multimídia redefinidos para os padrões';

  @override
  String get playbackAndDisplayHeader => 'Reprodução e exibição';

  @override
  String get showProgressBarTitle => 'Mostrar barra de progresso (scrubber)';

  @override
  String get scrubPreviewStyleTitle => 'Estilo da pré-visualização ao arrastar';

  @override
  String get scrubPreviewMiniBoxLabel => 'Caixa pequena';

  @override
  String get scrubPreviewMiniBoxDesc =>
      'Miniatura pequena acima da barra de progresso';

  @override
  String get scrubPreviewFullscreenLabel => 'Tela cheia';

  @override
  String get scrubPreviewFullscreenDesc =>
      'Um quadro grande preenche a tela ao arrastar a barra de progresso';

  @override
  String get showTransportControlsOnPhotosTitle =>
      'Mostrar controles de reprodução nas fotos';

  @override
  String get statusBadgeTitle => 'Distintivo de status';

  @override
  String get statusBadgeSubtitle =>
      'Mostra a contagem regressiva da apresentação enquanto ela está em reprodução';

  @override
  String get topBarActionsHeader => 'Ações da barra superior';

  @override
  String get topBarActionsEmptyHint =>
      'Arraste ações aqui para fixar na barra superior';

  @override
  String get bottomDockActionsHeader => 'Ações do dock inferior';

  @override
  String get bottomDockActionsEmptyHint =>
      'Arraste ações aqui para fixar no dock inferior';

  @override
  String get moreMenuActionsHeader => 'Ações do menu Mais (•••)';

  @override
  String get moreMenuActionsEmptyHint =>
      'Arraste ações aqui para o menu suspenso da barra superior';

  @override
  String get advancedSettingsActionsHeader =>
      'Ações de configurações avançadas (excedente)';

  @override
  String get advancedSettingsActionsEmptyHint =>
      'Arraste ações aqui para a folha de configurações avançadas';

  @override
  String get moveToAdvancedSettingsTooltip =>
      'Mover para configurações avançadas';

  @override
  String get vaultsSectionTitle => 'Cofres';

  @override
  String get lockVaultTooltip => 'Bloquear cofre';

  @override
  String get lockAllVaultsTitle => 'Bloquear tudo';

  @override
  String get contentsLabel => 'Conteúdo';

  @override
  String get totalSizeLabel => 'Tamanho total';

  @override
  String folderItemCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens',
      one: '1 item',
      zero: 'Vazio',
    );
    return '$_temp0';
  }

  @override
  String get calculatingFolderStats => 'Calculando…';

  @override
  String get videoGesturesHeader => 'Gestos de vídeo e zoom';

  @override
  String get swipeToSeekTitle => 'Deslizar para buscar';

  @override
  String get swipeToDismissTitle => 'Deslizar para fechar';

  @override
  String get edgeSwipeBrightnessTitle => 'Gesto de deslize para brilho';

  @override
  String get edgeSwipeBrightnessSubtitle =>
      'Deslize perto da borda esquerda para ajustar o brilho da tela';

  @override
  String get edgeSwipeVolumeTitle => 'Gesto de deslize para volume';

  @override
  String get edgeSwipeVolumeSubtitle =>
      'Deslize perto da borda direita para ajustar o volume';

  @override
  String get edgeSwipeHudTitle => 'Mostrar indicador de gestos';

  @override
  String get edgeSwipeWidthTitle => 'Largura da zona de borda';

  @override
  String get pinchZoomOutTitle => 'Permitir zoom out';

  @override
  String get minZoomTitle => 'Nível mínimo de zoom';

  @override
  String get holdSpeedMultiplierTitle => 'Velocidade ao manter pressionado';

  @override
  String get defaultAspectRatioTitle => 'Proporção padrão';

  @override
  String get aspectRatioModeLabel => 'Proporção';

  @override
  String get aspectRatioBestFit => 'Melhor ajuste';

  @override
  String get aspectRatioFill => 'Preencher';

  @override
  String get aspectRatio16x9 => '16:9';

  @override
  String get aspectRatio4x3 => '4:3';

  @override
  String get aspectRatioCentre => 'Centro';

  @override
  String get autoSyncMenuAction => 'Sincronização automática…';

  @override
  String get autoSyncSheetTitle => 'Sincronização automática';

  @override
  String get autoSyncSheetIntro =>
      'Mantém esta pasta e outra sincronizadas. Se um arquivo mudou nos dois lados, as duas versões são mantidas, a menos que você escolha outra opção.';

  @override
  String get autoSyncTargetSection => 'Sincronizar com';

  @override
  String get autoSyncChooseFolder => 'Escolher uma pasta';

  @override
  String get autoSyncTargetNotSetHere =>
      'Esta regra foi configurada em outro dispositivo. Escolha a pasta a usar aqui.';

  @override
  String get autoSyncPickerSideLabel => 'Destino de sincronização';

  @override
  String get autoSyncDirectionSection => 'Direção';

  @override
  String get autoSyncDirectionTwoWay => 'Nos dois sentidos';

  @override
  String get autoSyncDirectionTwoWayHint =>
      'As alterações de qualquer lado são copiadas para o outro.';

  @override
  String get autoSyncDirectionVaultToTarget => 'Cofre para pasta';

  @override
  String get autoSyncDirectionVaultToTargetHint =>
      'Backup: a pasta acompanha o cofre. Alterações na pasta não são copiadas de volta.';

  @override
  String get autoSyncDirectionTargetToVault => 'Pasta para cofre';

  @override
  String get autoSyncDirectionTargetToVaultHint =>
      'Importação: o cofre acompanha a pasta. Alterações no cofre não são copiadas de volta.';

  @override
  String get autoSyncConflictSection => 'Se os dois lados alteraram um arquivo';

  @override
  String get autoSyncConflictKeepBoth => 'Manter as duas versões';

  @override
  String get autoSyncConflictKeepBothHint =>
      'A outra versão é mantida como uma cópia renomeada nos dois lados.';

  @override
  String get autoSyncConflictKeepNewer => 'Manter a mais recente';

  @override
  String get autoSyncConflictKeepNewerHint =>
      'Mantém as duas se não for possível saber qual é a mais recente.';

  @override
  String get autoSyncConflictVaultWins => 'A versão do cofre prevalece';

  @override
  String get autoSyncConflictVaultWinsHint =>
      'A versão da pasta é substituída.';

  @override
  String get autoSyncConflictTargetWins => 'A versão da pasta prevalece';

  @override
  String get autoSyncConflictTargetWinsHint =>
      'A versão do cofre é substituída.';

  @override
  String get autoSyncOptionsSection => 'Opções';

  @override
  String get autoSyncOnUnlockTitle => 'Sincronizar ao desbloquear o cofre';

  @override
  String get autoSyncLiveTitle => 'Manter sincronizado enquanto desbloqueado';

  @override
  String get autoSyncLiveSubtitle =>
      'Verifica alterações periodicamente enquanto o cofre está aberto. Nem toda alteração é detectada na hora.';

  @override
  String get autoSyncDeleteTitle => 'Copiar também as exclusões';

  @override
  String get autoSyncDeleteSubtitle =>
      'Excluir um arquivo de um lado o exclui do outro. As exclusões são pausadas se uma pasta parecer inesperadamente vazia.';

  @override
  String get autoSyncDeleteSourceAfterImportTitle =>
      'Excluir arquivos de origem após importar';

  @override
  String get autoSyncDeleteSourceAfterImportSubtitle =>
      'Somente de pasta para cofre. Um arquivo de origem é excluído depois que a cópia no cofre é confirmada e o SHA-256 confere.';

  @override
  String get autoSyncIgnoreLabel =>
      'Ignorar arquivos e pastas que correspondam a';

  @override
  String get autoSyncIgnoreHelper =>
      'Um padrão por linha: *.tmp corresponde a nomes em qualquer lugar; node_modules ignora essa pasta em qualquer lugar; Projects/old ignora esse caminho a partir da raiz da sincronização.';

  @override
  String get autoSyncNeverSynced => 'Ainda não sincronizado';

  @override
  String autoSyncLastSynced(String time) {
    return 'Última sincronização: $time';
  }

  @override
  String autoSyncReportSummary(int copied, int deleted, int kept) {
    return '$copied copiados · $deleted excluídos · $kept conflitos mantidos';
  }

  @override
  String autoSyncReportFailed(int count) {
    return 'Arquivos que não puderam ser sincronizados: $count';
  }

  @override
  String get autoSyncReportDeletionsPaused =>
      'Exclusões pausadas: uma pasta parecia inesperadamente vazia ou arquivos demais seriam excluídos.';

  @override
  String get autoSyncReportIncomplete =>
      'Não foi possível ler uma parte de uma pasta, então esses arquivos foram deixados como estavam.';

  @override
  String get autoSyncSyncNow => 'Sincronizar agora';

  @override
  String get autoSyncRemove => 'Remover a sincronização automática';

  @override
  String get autoSyncRemoveTitle => 'Remover a sincronização automática?';

  @override
  String get autoSyncRemoveMessage =>
      'A sincronização desta pasta será interrompida. Os arquivos das duas pastas permanecem como estão.';

  @override
  String get autoSyncSaved => 'Sincronização automática salva';

  @override
  String get autoSyncStarted => 'Sincronização iniciada';

  @override
  String get autoSyncRemoved => 'Sincronização automática removida';

  @override
  String get autoSyncSaveFailed =>
      'Não foi possível salvar as configurações de sincronização automática';

  @override
  String get autoSyncUnavailable =>
      'A sincronização não está disponível para este cofre no momento.';

  @override
  String get autoSyncProblemNoTarget => 'Escolha uma pasta para sincronizar.';

  @override
  String get autoSyncProblemOverlapsTarget =>
      'A pasta de sincronização não pode ficar dentro desta pasta nem conter esta pasta.';

  @override
  String get autoSyncProblemOverlapsOtherRule =>
      'Esta pasta, ou uma acima ou dentro dela, já tem sincronização automática.';

  @override
  String get autoSyncProblemTargetIsVault =>
      'Esta pasta contém os dados criptografados de um cofre. Desbloqueie esse cofre e escolha-o na lista de cofres.';

  @override
  String get autoSyncReadOnlyNotice =>
      'Este cofre é somente leitura, então a sincronização automática não pode ser salva.';

  @override
  String get autoSyncConfigUnreadable =>
      'Não foi possível ler as configurações de sincronização automática deste cofre.';

  @override
  String autoSyncBannerRunning(String target, int done, int total) {
    return 'Sincronizando com $target · $done de $total';
  }

  @override
  String get autoSyncBannerAttention =>
      'Algumas pastas não foram totalmente sincronizadas. Veja os detalhes nas configurações de sincronização automática da pasta.';

  @override
  String autoSyncAttentionOne(String folder) {
    return 'Sincronização incompleta: $folder';
  }

  @override
  String autoSyncAttentionMany(int count) {
    return 'Pastas não totalmente sincronizadas: $count';
  }

  @override
  String get autoSyncReviewAction => 'Revisar';

  @override
  String get autoSyncNotificationTitle => 'Sincronizando pastas';

  @override
  String autoSyncNotificationProgress(int done, int total) {
    return '$done de $total arquivos';
  }

  @override
  String get quickCaptureSettingsTitle => 'Captura Rápida';

  @override
  String get quickCaptureSettingsSubtitle =>
      'Bloco de Configurações Rápidas e atalho na tela inicial para capturar diretamente para um cofre';

  @override
  String get quickCaptureTileToggleSubtitle =>
      'Abre a câmera direto das Configurações rápidas, sem pedir PIN ou padrão. Você ainda escolhe e desbloqueia um cofre antes de salvar.';

  @override
  String get quickCaptureAddShortcutTitle => 'Adicionar à Tela Inicial';

  @override
  String get quickCaptureAddShortcutSubtitle =>
      'Fixa um ícone de Captura Rápida na sua tela inicial, se o seu launcher for compatível';

  @override
  String get quickCaptureShortcutRequestedMessage =>
      'Solicitado — verifique sua tela inicial';

  @override
  String get quickCaptureShortcutUnsupportedMessage =>
      'Seu launcher não é compatível com a fixação de atalhos';

  @override
  String quickCaptureSavedToast(String name, String destination) {
    return '$name salvo em $destination';
  }

  @override
  String get appLockBehaviorTitle => 'Comportamento do bloqueio do app';

  @override
  String get lockAppOnScreenOffTitle => 'Bloquear o app ao desligar a tela';

  @override
  String get lockAppOnScreenOffSubtitle =>
      'Mostra a tela de bloqueio assim que a tela se apaga';

  @override
  String get settingsHubStorageSubtitle =>
      'Acesso ao armazenamento, serviço em segundo plano e partilha';

  @override
  String get settingsHubFileHandlingSubtitle =>
      'Abertura automática, miniaturas e associações de ficheiros';

  @override
  String get settingsHubAdvancedSubtitle =>
      'Cópia de definições, registos de depuração e logcat';

  @override
  String get toolPasswordInterchangeTitle => 'Importar / Exportar senhas';

  @override
  String get toolPasswordInterchangeSubtitle =>
      'Mova logins, cartões e notas de ou para o KeePass, Bitwarden e outros gerenciadores de senhas';

  @override
  String get toolsSectionPasswordManager => 'Gerenciador de senhas';

  @override
  String get passwordInterchangeExportTab => 'Exportar';

  @override
  String get passwordInterchangeImportTab => 'Importar';

  @override
  String get passwordInterchangeSourceHeader => 'De';

  @override
  String get passwordInterchangeChooseFolder => 'Escolha uma pasta do cofre';

  @override
  String get passwordInterchangeIncludeSubfolders => 'Incluir subpastas';

  @override
  String get passwordInterchangeFormatLabel => 'Formato do arquivo';

  @override
  String get passwordInterchangeConfirmPassword => 'Confirmar senha';

  @override
  String get passwordInterchangePasswordsDontMatch => 'As senhas não coincidem';

  @override
  String get passwordInterchangeRunExport => 'Exportar';

  @override
  String passwordInterchangeExportReady(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens prontos para exportar',
      one: '1 item pronto para exportar',
    );
    return '$_temp0';
  }

  @override
  String get passwordInterchangeSaveToDevice => 'Salvar no dispositivo…';

  @override
  String get passwordInterchangeSaved => 'Salvo.';

  @override
  String get passwordInterchangeFileHeader => 'Arquivo';

  @override
  String get passwordInterchangeChooseFile => 'Escolha um arquivo…';

  @override
  String get passwordInterchangeReadFile => 'Ler arquivo';

  @override
  String passwordInterchangeFoundItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens encontrados',
      one: '1 item encontrado',
    );
    return '$_temp0';
  }

  @override
  String get passwordInterchangeSelectAll => 'Selecionar tudo';

  @override
  String get passwordInterchangeSelectNone => 'Limpar seleção';

  @override
  String passwordInterchangeWarningsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Não foi possível ler $count linhas',
      one: 'Não foi possível ler 1 linha',
    );
    return '$_temp0';
  }

  @override
  String get passwordInterchangeDestinationHeader => 'Salvar em';

  @override
  String get passwordInterchangeMirrorFolders => 'Recriar pastas';

  @override
  String passwordInterchangeRunImport(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importar $count itens',
      one: 'Importar 1 item',
    );
    return '$_temp0';
  }

  @override
  String passwordInterchangeImportedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens importados',
      one: '1 item importado',
    );
    return '$_temp0';
  }

  @override
  String passwordInterchangeSkippedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens foram ignorados',
      one: '1 item foi ignorado',
    );
    return '$_temp0';
  }

  @override
  String autoLockIndicatorLocksAfter(String duration) {
    return 'Bloqueio por inatividade: $duration';
  }

  @override
  String autoLockIndicatorLocksAfterTooltip(String duration) {
    return 'Bloqueia após $duration de inatividade (reinicia ao usar o app)';
  }

  @override
  String get badgeExperimental => 'Experimental';

  @override
  String get createCompositeHintPrompt =>
      'Ocultar um cofre anexando suas partes a outros arquivos?';

  @override
  String get createCompositeHintAction => 'Abrir assistente composto';

  @override
  String get plainDiskImageNotice =>
      'Imagem de disco sem criptografia — não é preciso senha para montá-la.';

  @override
  String storageLocationUnavailable(String name) {
    return 'O local de armazenamento \"$name\" está indisponível ou desconectado.';
  }

  @override
  String get fieldIssuer => 'Emissor';

  @override
  String get fieldAuthenticatorAccount => 'Conta';

  @override
  String get fieldSecretKey => 'Chave secreta';

  @override
  String get fieldTotpAlgorithm => 'Algoritmo (padrão: SHA1)';

  @override
  String get fieldTotpDigits => 'Dígitos (padrão: 6)';

  @override
  String get fieldTotpPeriod =>
      'Intervalo de atualização, segundos (padrão: 30)';

  @override
  String get authenticatorScreenTitle => 'Autenticador';

  @override
  String get authenticatorEmptyStateTitle =>
      'Nenhum código de autenticador ainda';

  @override
  String get authenticatorEmptyStateMessage =>
      'Adicione um segredo TOTP a um item de senha, ou crie um item Autenticador, em qualquer cofre desbloqueado para ver os códigos em tempo real aqui.';

  @override
  String get authenticatorNoVaultsUnlockedMessage =>
      'Desbloqueie um cofre para ver aqui os itens e códigos.';

  @override
  String get authenticatorCodeLabel => 'Código';

  @override
  String get authenticatorInvalidSecretError => 'Segredo inválido';

  @override
  String get authenticatorAddButtonTooltip => 'Adicionar autenticador';

  @override
  String get authenticatorChooseVaultTitle => 'Escolha um cofre';

  @override
  String get authenticatorOpenItemTooltip => 'Abrir item';

  @override
  String get authenticatorNextCodeLabel => 'Próximo código';

  @override
  String get authenticatorNextCodePrefix => 'Próximo';

  @override
  String get authenticatorCopyNextCodeTooltip => 'Copiar próximo código';

  @override
  String get authenticatorSettingsTitle => 'Configurações de itens seguros';

  @override
  String get authenticatorEnableTitle => 'Ativar itens seguros';

  @override
  String get authenticatorEnableSubtitle =>
      'Procurar itens seguros e códigos 2FA nos cofres abertos';

  @override
  String get authenticatorShowCodesTitle => 'Mostrar códigos de verificação';

  @override
  String get authenticatorShowCodesSubtitle =>
      'Exibir dígitos abertamente em vez de mascará-los por privacidade';

  @override
  String get authenticatorSearchPlacementLabel =>
      'Posição da barra de pesquisa';

  @override
  String get authenticatorPlacementBottom => 'Inferior';

  @override
  String get authenticatorPlacementTop => 'Superior';

  @override
  String get authenticatorInterchangeSection => 'Importar e exportar';

  @override
  String get scanQrCodeTooltip => 'Escanear código QR';

  @override
  String get qrScannerTitle => 'Escanear código QR';

  @override
  String get qrScannerHint => 'Alinhe o código QR dentro do quadro';

  @override
  String get qrCodeScannedSuccess => 'Código QR escaneado com sucesso';

  @override
  String get invalidQrCodeError => 'Código QR 2FA inválido';

  @override
  String get immediateAutoLockOptionSubtitle =>
      'Bloqueia assim que a tela desliga ou o aplicativo vai para segundo plano';

  @override
  String get autoLockIndicatorLocksImmediately => 'Bloqueio imediato';

  @override
  String get quickActionLockModeLeaveAsFoundLabel => 'Deixar como estava';

  @override
  String get quickActionLockModeLeaveAsFoundSubtitle =>
      'Bloquear apenas se o cofre estava bloqueado antes de salvar';

  @override
  String get quickActionLockModeAlwaysLockLabel => 'Bloquear sempre';

  @override
  String get quickActionLockModeAlwaysLockSubtitle =>
      'Bloquear o cofre imediatamente após salvar';

  @override
  String get quickActionLockModeLeaveOpenLabel => 'Manter desbloqueado';

  @override
  String get quickActionLockModeLeaveOpenSubtitle =>
      'Deixar o cofre aberto e seguir os temporizadores de bloqueio automático';

  @override
  String get textEditorThemeMenuItem => 'Aparência do editor…';

  @override
  String get textEditorThemeSheetTitle => 'Aparência do editor';

  @override
  String get textEditorBackgroundSectionTitle => 'Plano de fundo';

  @override
  String get textEditorSyntaxThemeSectionTitle => 'Tema de sintaxe';

  @override
  String get textEditorBackgroundMatchTheme => 'Igual ao tema';

  @override
  String get textEditorBackgroundAmoledBlack => 'Preto AMOLED';

  @override
  String get textEditorBackgroundDarkSlate => 'Ardósia escura';

  @override
  String get textEditorBackgroundClassicLight => 'Claro clássico';

  @override
  String get textEditorBackgroundSepia => 'Sépia';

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
  String get textEditorRelativeLineNumbersLabel => 'Números de linha relativos';

  @override
  String get textEditorRelativeLineNumbersDescription =>
      'Exibir a distância de cada linha em relação ao cursor em vez do número absoluto';

  @override
  String get textEditorAutoSaveLabel => 'Salvamento automático';

  @override
  String get textEditorShowLineNumbersLabel => 'Mostrar números de linha';

  @override
  String get textEditorShowAccessoryBarLabel =>
      'Mostrar barra de atalhos do teclado';

  @override
  String textEditorFontSizeLabel(int size) {
    return 'Tamanho da fonte: $size pt';
  }

  @override
  String get textEditorCustomizeKeyBarLabel =>
      'Personalizar símbolos de atalho';

  @override
  String get textEditorCustomizeKeyBarDescription =>
      'Editar e reordenar os símbolos exibidos';

  @override
  String get textEditorCustomizeKeyBarTitle => 'Personalizar símbolos';

  @override
  String get textEditorCustomizeKeyBarHint => 'Símbolos separados por espaço';

  @override
  String get textEditorSaveAsMenuItem => 'Salvar como…';

  @override
  String get textEditorSaveAsDialogTitle => 'Salvar como';

  @override
  String get textEditorSaveAsButton => 'Salvar como';

  @override
  String get textEditorFileAlreadyExistsError =>
      'Já existe um arquivo com esse nome aqui';

  @override
  String get textEditorProjectFilesTitle => 'Arquivos do projeto';

  @override
  String get textEditorResetToDefault => 'Restaurar padrões';

  @override
  String get textEditorLivePreviewTitle => 'Pré-visualização ao vivo';

  @override
  String get textEditorReadOnly => 'Somente leitura';

  @override
  String get selectImageTitle => 'Selecionar imagem';

  @override
  String get noImagesFoundMessage => 'Nenhuma imagem encontrada nesta pasta.';

  @override
  String get textEditorShowSymbolsBarLabel => 'Mostrar barra de símbolos';

  @override
  String get textEditorShowSymbolsBarDescription =>
      'Mostrar atalhos de caracteres e pontuação';

  @override
  String get textEditorShowActionsBarLabel => 'Mostrar barra de ações';

  @override
  String get textEditorCustomizeActionsLabel => 'Personalizar botões de ação';

  @override
  String get textEditorCustomizeActionsTitle => 'Personalizar ações';

  @override
  String get actionRedo => 'Refazer';

  @override
  String get actionCursorLeft => 'Mover cursor para a esquerda';

  @override
  String get actionCursorRight => 'Mover cursor para a direita';

  @override
  String get actionSelectWord => 'Selecionar palavra';

  @override
  String get actionCut => 'Recortar';

  @override
  String get actionFind => 'Localizar e substituir';

  @override
  String get actionWordWrap => 'Quebra de linha';

  @override
  String get actionGoToLine => 'Ir para linha';

  @override
  String get actionGoToStart => 'Ir para o início';

  @override
  String get actionGoToEnd => 'Ir para o fim';

  @override
  String get actionIndent => 'Aumentar recuo';

  @override
  String get actionOutdent => 'Diminuir recuo';

  @override
  String get actionFormat => 'Formatar código';

  @override
  String get actionReadOnly => 'Somente leitura';

  @override
  String get screenLockOnlyAutoLockOption => 'Apenas bloqueio de tela';

  @override
  String get screenLockOnlyAutoLockOptionSubtitle =>
      'Bloqueia apenas quando a tela se apaga — não quando o app fica em segundo plano';

  @override
  String get authenticatorScanQrSubtitle =>
      'Escanear um código único ou código QR de transferência do Google Authenticator';

  @override
  String get authenticatorImportBackupsSubtitle =>
      'Importar de backups do Aegis, 2FAS, Bitwarden, Ente, Proton ou andOTP';

  @override
  String authenticatorGoogleAuthImportSuccess(int count) {
    return '$count conta(s) importada(s) do Google Authenticator';
  }

  @override
  String get authenticatorMultiQrTitle => 'Códigos QR adicionais detectados';

  @override
  String get authenticatorMultiQrMessage =>
      'O Google Authenticator dividiu esta exportação em vários códigos QR. Escanear o próximo?';

  @override
  String get authenticatorScanNextQr => 'Digitalizar próximo';

  @override
  String authenticatorGoogleAuthImportError(String error) {
    return 'Falha ao importar o QR do Google Authenticator: $error';
  }

  @override
  String get passwordInterchangeOptionalPasswordHelper =>
      'Necessário apenas se este backup estiver protegido por senha';

  @override
  String authenticatorSingleAccountImportedHint(String title) {
    return 'Preenchido com a primeira conta ($title). Para importar todas, escaneie na tela Itens seguros.';
  }

  @override
  String get authenticatorHotpReadOnlyError =>
      'Cofre somente leitura — o contador HOTP não pode avançar.';

  @override
  String get authenticatorHotpSaveError =>
      'Não foi possível salvar o novo contador HOTP.';

  @override
  String get authenticatorGenerateNextCode => 'Gerar próximo código';

  @override
  String get actionSelectAll => 'Selecionar tudo';

  @override
  String get textEditorSelectAllMenuItem => 'Selecionar tudo';

  @override
  String get textEditorShowCaretScrubberLabel =>
      'Mostrar barra de navegação do cursor';

  @override
  String get textEditorShowCaretScrubberDescription =>
      'Faixa de arrasto para movimento preciso do cursor';

  @override
  String get textEditorShowStatusBarLabel => 'Mostrar barra de status';

  @override
  String textEditorCursorPosition(int line, int column) {
    return 'Lin $line, Col $column';
  }

  @override
  String get textEditorNewFileTooltip => 'Novo arquivo';

  @override
  String get textEditorCloseOtherTabs => 'Fechar as outras';

  @override
  String get textEditorCloseAllTabs => 'Fechar tudo';

  @override
  String get textEditorRevertToSaved => 'Reverter para o salvo';

  @override
  String get textEditorRevertDialogTitle => 'Descartar alterações?';

  @override
  String get textEditorRevertDialogMessage =>
      'Descartar as edições não salvas e recarregar o arquivo do cofre?';

  @override
  String get revertButton => 'Reverter';

  @override
  String get textEditorNewFolderTooltip => 'Nova pasta';

  @override
  String get textEditorNewFolderFieldLabel => 'Nome da pasta';

  @override
  String get textEditorRenameMenuItem => 'Renomear';

  @override
  String get textEditorRenameDialogTitle => 'Renomear';

  @override
  String get textEditorMoveToMenuItem => 'Mover para...';

  @override
  String get textEditorMoveToDialogTitle => 'Mover para a pasta';

  @override
  String get textEditorMoveHereButton => 'Mover para cá';

  @override
  String textEditorDeleteConfirmTitle(String name) {
    return 'Excluir $name?';
  }

  @override
  String textEditorDeleteConfirmMessage(String name) {
    return 'Excluir \"$name\"? Não pode ser desfeito.';
  }

  @override
  String get videoEditorEditAction => 'Editar vídeo';

  @override
  String get videoEditorExportAction => 'Exportar';

  @override
  String get videoEditorTimelineLabel => 'Linha do tempo do vídeo';

  @override
  String get videoEditorSetStart => 'Definir início';

  @override
  String get videoEditorSetEnd => 'Definir fim';

  @override
  String get videoEditorAddSegment => 'Adicionar';

  @override
  String get videoEditorSplit => 'Dividir';

  @override
  String get videoEditorModeKeep => 'Manter';

  @override
  String get videoEditorModeCutOut => 'Cortar';

  @override
  String get videoEditorNoSegments =>
      'Nenhum segmento ainda. Mova o indicador de reprodução e toque em Adicionar.';

  @override
  String videoEditorOutputSummary(int count, String duration) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Saída: $count clipes · $duration',
      one: 'Saída: 1 clipe · $duration',
    );
    return '$_temp0';
  }

  @override
  String get videoEditorBoundaryInvalid =>
      'Isso deixaria o segmento muito curto.';

  @override
  String get videoEditorNoRoom => 'Não há espaço para um segmento aqui.';

  @override
  String get videoEditorNothingToExport => 'Nada para exportar.';

  @override
  String get videoEditorReadOnly =>
      'Este cofre é somente leitura, portanto o vídeo editado não pode ser salvo.';

  @override
  String videoEditorLoadFailed(String message) {
    return 'Não foi possível abrir este vídeo: $message';
  }

  @override
  String get videoEditorZoomIn => 'Aproximar';

  @override
  String get videoEditorZoomOut => 'Afastar';

  @override
  String get videoEditorZoomFit => 'Ajustar à tela';

  @override
  String get videoEditorPrevFrame => 'Quadro anterior';

  @override
  String get videoEditorNextFrame => 'Próximo quadro';

  @override
  String get videoEditorPrevKeyframe => 'Quadro-chave anterior';

  @override
  String get videoEditorNextKeyframe => 'Próximo quadro-chave';

  @override
  String get videoEditorExporting => 'Exportando vídeo';

  @override
  String videoEditorCutting(int current, int total) {
    return 'Cortando clipe $current de $total';
  }

  @override
  String get videoEditorCuttingOne => 'Cortando…';

  @override
  String get videoEditorSaving => 'Salvando…';

  @override
  String videoEditorSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vídeos salvos',
      one: '1 vídeo salvo',
    );
    return '$_temp0';
  }

  @override
  String get videoEditorAudioDropped =>
      'Algumas faixas de áudio não puderam ser copiadas.';

  @override
  String videoEditorExportFailed(String message) {
    return 'Falha na exportação: $message';
  }

  @override
  String get videoEditorExportCancelled => 'Exportação cancelada';

  @override
  String get videoEditorExportTitle => 'Exportar';

  @override
  String videoEditorExportSummary(int count, String duration) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count clipes · $duration',
      one: '1 clipe · $duration',
    );
    return '$_temp0';
  }

  @override
  String get videoEditorExportMerge => 'Mesclar em um único vídeo';

  @override
  String get videoEditorExportSeparate => 'Salvar como vídeos separados';

  @override
  String get videoEditorLosslessNote =>
      'Os cortes são sem perdas: nada é recodificado. Cada clipe começa no quadro-chave anterior ao ponto inicial e termina no quadro-chave após o ponto final. As barras sob a linha do tempo mostram o que será salvo.';

  @override
  String get videoEditorAnalyzing => 'Analisando vídeo…';

  @override
  String get videoEditorDiscardTitle => 'Descartar edições?';

  @override
  String get videoEditorDiscardMessage =>
      'Alterações não salvas. Descartá-las?';

  @override
  String get videoEditorDiscardAction => 'Descartar';

  @override
  String get videoEditorPreviewCut => 'Pré-visualizar corte';

  @override
  String get videoEditorSegments => 'Segmentos';

  @override
  String get videoEditorReplaceOriginal => 'Substituir vídeo original';

  @override
  String get videoEditorCustomFileName => 'Nome do arquivo de saída';

  @override
  String get videoEditorSubtitlesWarning =>
      'Faixas de legenda incorporadas não podem ser mantidas em uma exportação sem perdas.';

  @override
  String get videoEditorRemoveSection => 'Remover seção';

  @override
  String get fileSkinScreenTitle => 'Tema do Gerenciador de Arquivos';

  @override
  String get fileSkinSectionHeader => 'Aparência';

  @override
  String get fileSkinEntryTitle => 'Tema';

  @override
  String get fileSkinPreviewHeader => 'Pré-visualização';

  @override
  String get fileSkinPresetsHeader => 'Temas';

  @override
  String get fileSkinFoldersHeader => 'Pastas';

  @override
  String get fileSkinTextHeader => 'Texto';

  @override
  String get fileSkinIconStyleLabel => 'Estilo do ícone';

  @override
  String get fileSkinContainerLabel => 'Fundo do ícone';

  @override
  String get fileSkinIconColorLabel => 'Cor do ícone';

  @override
  String get fileSkinCustomIconColorLabel => 'Cor de ícone personalizada';

  @override
  String get fileSkinNameColorLabel => 'Cor do nome';

  @override
  String get fileSkinDetailsColorLabel => 'Cor dos detalhes';

  @override
  String get fileSkinMonospaceLabel => 'Nomes em fonte monoespaçada';

  @override
  String get fileSkinMonospaceDesc =>
      'Usar uma fonte de largura fixa nos nomes de arquivos e pastas';

  @override
  String get fileSkinIconFamilyDefault => 'Padrão';

  @override
  String get fileSkinIconFamilyRounded => 'Arredondado';

  @override
  String get fileSkinIconFamilySharp => 'Angular';

  @override
  String get fileSkinContainerFilled => 'Preenchido';

  @override
  String get fileSkinContainerOutlined => 'Contorno';

  @override
  String get fileSkinContainerNone => 'Nenhum';

  @override
  String get fileSkinColorAuto => 'Automático';

  @override
  String get fileSkinColorAccent => 'Destaque do tema';

  @override
  String get fileSkinColorNeutral => 'Neutro';

  @override
  String get fileSkinColorCustom => 'Personalizado';

  @override
  String get fileSkinColorDefault => 'Padrão';

  @override
  String get fileSkinPresetClassic => 'Clássico';

  @override
  String get fileSkinPresetMinimalOutline => 'Contorno minimalista';

  @override
  String get fileSkinPresetFrames => 'Molduras';

  @override
  String get fileSkinPresetVivid => 'Vívido';

  @override
  String get fileSkinPresetTerminal => 'Terminal';

  @override
  String get fileSkinPresetCustom => 'Personalizado';

  @override
  String get compositeArchiveCarrierBlockingWarning =>
      'Remova o arquivo compactado para continuar. Arquivos compactados não podem ser portadores compostos, pois adicionar um cofre pode corrompê-los.';

  @override
  String get compositeArchiveCarrierRowWarning =>
      'Arquivo compactado não compatível: remova-o da seleção.';

  @override
  String get videoEditorKeepModeDescription =>
      'Exporte os segmentos selecionados e descarte o restante.';

  @override
  String get videoEditorCutOutModeDescription =>
      'Remova os segmentos selecionados e exporte o restante do vídeo.';

  @override
  String get tapEdgesToNavigateTitle => 'Toque nas bordas para navegar';

  @override
  String get doubleTapPlayPauseTitle => 'Toque duplo para reproduzir/pausar';

  @override
  String get doubleTapSkipTitle => 'Toque duplo para pular';

  @override
  String get doubleTapSkipDurationTitle => 'Tempo de salto';

  @override
  String get loopPlaylistTitle => 'Repetir lista de reprodução';

  @override
  String get showFileNamesInMediaNotificationTitle =>
      'Mostrar nomes dos arquivos nas notificações de mídia';

  @override
  String get showFileNamesInMediaNotificationSubtitle =>
      'Exibe nomes de arquivos descriptografados na notificação, na tela de bloqueio e em dispositivos conectados.';

  @override
  String get textEditorEncodingTooltip => 'Codificação de texto';

  @override
  String get textEditorEncodingEncodeError =>
      'Alguns caracteres não podem ser salvos com esta codificação.';

  @override
  String get textEditorShowTabBarLabel => 'Mostrar abas do editor';

  @override
  String get textEditorAutoHideTabBarLabel => 'Ocultar abas ao rolar';

  @override
  String get textEditorAutoHideTabBarDescription =>
      'Ocultar a barra de abas ao rolar para baixo e mostrá-la novamente ao rolar para cima.';

  @override
  String get lockWaitingForOperationsMessage =>
      'A aguardar que as operações em curso terminem antes de bloquear…';

  @override
  String get mirrorSyncActivityLabel =>
      'Salvando alterações do cofre no armazenamento';

  @override
  String get seekGestureSensitivityTitle => 'Sensibilidade do gesto de busca';

  @override
  String get volumeGestureSensitivityTitle =>
      'Sensibilidade do gesto de volume';

  @override
  String get brightnessGestureSensitivityTitle =>
      'Sensibilidade do gesto de brilho';

  @override
  String get thumbnailSettingsHeader => 'Geração de miniaturas';

  @override
  String get thumbnailGenerationStrategyTitle =>
      'Estratégia do quadro da miniatura';

  @override
  String get thumbnailFirstFrameOption => 'Primeiro quadro';

  @override
  String get thumbnailPercentageFrameOption => 'Quadro em uma posição';

  @override
  String get thumbnailHybridOption => 'Híbrido (ignorar início em branco)';

  @override
  String get thumbnailFramePositionTitle => 'Posição preferida do quadro';

  @override
  String get volumeBoostHeader => 'Aumento de volume';

  @override
  String get volumeBoostTitle => 'Ativar aumento de volume';

  @override
  String get volumeBoostGainTitle => 'Nível de aumento';

  @override
  String get decoderSelectionHeader => 'Seleção do decodificador';

  @override
  String get videoDecoderTitle => 'Decodificador de vídeo';

  @override
  String get audioDecoderTitle => 'Decodificador de áudio';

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
      'Excluir arquivos da raiz do armazenamento local?';

  @override
  String get autoSyncLocalRootDeleteWarningMessage =>
      'Esta sincronização unidirecional verifica toda a raiz do armazenamento local. Com \"Excluir arquivos de origem após importar\" ativado, arquivos copiados para o cofre e verificados por SHA-256 são removidos do dispositivo. Continue somente se quiser excluir esses originais.';

  @override
  String get autoSyncLocalRootDeleteWarningConfirm => 'Entendi';

  @override
  String get autoSyncScheduledTitle =>
      'Executar diariamente com o cofre bloqueado';

  @override
  String get autoSyncScheduledSubtitle =>
      'Roda em segundo plano com o app fechado. O Android pode atrasá-la ou interromper uma execução longa. O cofre é bloqueado de novo ao terminar.';

  @override
  String get autoSyncScheduledSetupRequired =>
      'Requer acesso de automação completa e uma palavra-passe do cofre guardada.';

  @override
  String get autoSyncScheduledConfigure => 'Configurar acesso em segundo plano';

  @override
  String get autoSyncScheduleWarningTitle => 'Ativar a sincronização agendada?';

  @override
  String get autoSyncScheduleWarningMessage =>
      'O app desbloqueia este cofre em segundo plano uma vez por dia e o bloqueia após a sincronização. O Android pode atrasar as execuções. Com a exclusão após importar ativada, um arquivo de origem só é removido depois que a cópia no cofre é confirmada e o tamanho e o SHA-256 conferem.';

  @override
  String get autoSyncScheduleEnable => 'Ativar agendamento';

  @override
  String get autoSyncScheduleNotificationRequired =>
      'Permita notificações para que o Android mostre “Syncing vault...” durante a sincronização em segundo plano.';

  @override
  String get autoSyncScheduleFailed =>
      'Regra guardada, mas não foi possível ativar a sincronização agendada.';

  @override
  String get autoSyncSavedScheduled => 'Regra e agendamento diário guardados.';

  @override
  String get autoSyncScheduledTimeTitle => 'Horário de execução diário';

  @override
  String get autoSyncScheduledTimeSubtitle =>
      'Hora local do dispositivo. Para testar, escolha um horário um ou dois minutos à frente; o Android pode executá-la mais tarde.';

  @override
  String get autoSyncExactAlarmAccessTitle =>
      'Permitir alarmes exatos para a sincronização diária?';

  @override
  String get autoSyncExactAlarmAccessMessage =>
      'O Android exige acesso a \"Alarmes e lembretes\" para iniciar uma sincronização diária com o app fechado. Permita na próxima tela, volte aqui e ative a sincronização agendada novamente.';

  @override
  String get autoSyncExactAlarmAccessOpen => 'Abrir configurações';

  @override
  String get autoSyncExactAlarmAccessUnavailable =>
      'Não foi possível abrir as configurações de alarme do Android. Ative “Alarmes e lembretes” para o Vault Explorer manualmente e tente novamente.';

  @override
  String get localStoragePermissionTitle =>
      'Permitir acesso ao armazenamento local';

  @override
  String get localStorageGrantAccess => 'Conceder acesso';

  @override
  String get hideStorageLocationsTitle => 'Ocultar locais de armazenamento?';

  @override
  String get hideStorageLocationsPrompt =>
      'O acesso a todos os arquivos não foi concedido. Ocultar o Armazenamento local e os locais adicionados da barra lateral? Você pode mostrá-los de novo em Configurações.';

  @override
  String get hide => 'Ocultar';

  @override
  String get adjustmentsSheetTitle => 'Ajustes';

  @override
  String get adjustmentBrightness => 'Brilho';

  @override
  String get adjustmentContrast => 'Contraste';

  @override
  String get adjustmentSaturation => 'Saturação';

  @override
  String get adjustmentHue => 'Matiz';

  @override
  String get adjustmentGamma => 'Gama';

  @override
  String get adjustmentsApplyToAll => 'Aplicar a todos os arquivos';

  @override
  String get adjustmentsCompareHold => 'Mantenha pressionado para comparar';

  @override
  String get adjustmentPresetVivid => 'Vívido';

  @override
  String get adjustmentPresetBlackAndWhite => 'P&B';

  @override
  String get adjustmentPresetWarm => 'Quente';

  @override
  String get adjustmentPresetCool => 'Frio';

  @override
  String get videoFilePropertiesSectionHeader => 'VÍDEO E ÁUDIO';

  @override
  String get durationLabel => 'Duração';

  @override
  String get rotationLabel => 'Rotação';

  @override
  String get videoBitrateLabel => 'Taxa de bits do vídeo';

  @override
  String get audioBitrateLabel => 'Taxa de bits do áudio';

  @override
  String get sampleRateLabel => 'Taxa de amostragem';

  @override
  String get audioChannelsLabel => 'Canais de áudio';

  @override
  String get subtitleTracksLabel => 'Faixas de legenda';

  @override
  String get skinActionAccent => 'Destaque de ação';

  @override
  String get skinEmphasisForActionIconsActiveControlsProgressAndLinks =>
      'Ênfase para ícones de ação, controles ativos, progresso e links.';

  @override
  String get skinTextAndIconsOnAccentButtons =>
      'Texto e ícones em botões de destaque';

  @override
  String get skinForegroundForButtonsFilledWithTheActionAccentColor =>
      'Primeiro plano para botões preenchidos com a cor de destaque de ação.';

  @override
  String get skinSelectionAndIconTileBackground =>
      'Fundo de seleção e blocos de ícones';

  @override
  String get skinSelectedFilesAndVaultFormat076e52 =>
      'Arquivos selecionados e blocos de formato do cofre usam esta cor. O botão flutuante tem sua própria configuração.';

  @override
  String get skinTextAndIconsOnSelectionColors =>
      'Texto e ícones em cores de seleção';

  @override
  String get skinForegroundForIconTilesAndOtherPrimaryContainerSurfaces =>
      'Primeiro plano para blocos de ícones e outras superfícies de contêiner primário.';

  @override
  String get skinSteadyMainAccent => 'Destaque principal fixo';

  @override
  String get skinAPrimaryAccentThatStaysTheSameInLightAndDarkSurfaces =>
      'Um destaque primário que permanece o mesmo em superfícies claras e escuras.';

  @override
  String get skinMutedSteadyMainAccent => 'Destaque principal fixo suave';

  @override
  String get skinASofterVersionOfTheSteadyPrimaryAccent =>
      'Uma versão mais suave do destaque primário fixo.';

  @override
  String get skinTextOnSteadyMainAccent => 'Texto no destaque principal fixo';

  @override
  String get skinForegroundForPrimaryFixedColors =>
      'Primeiro plano para cores primárias fixas.';

  @override
  String get skinMutedTextOnSteadyMainAccent =>
      'Texto suave no destaque principal fixo';

  @override
  String get skinSecondaryForegroundForPrimaryFixedColors =>
      'Primeiro plano secundário para cores primárias fixas.';

  @override
  String get skinSecondaryAccent => 'Destaque secundário';

  @override
  String get skinSupportingActionsAndLessProminentHighlights =>
      'Ações de suporte e destaques menos visíveis.';

  @override
  String get skinTextOnSecondaryAccent => 'Texto no destaque secundário';

  @override
  String get skinLabelsAndIconsOnSecondaryColoredAreas =>
      'Rótulos e ícones em áreas de cor secundária.';

  @override
  String get skinSecondaryBackground => 'Fundo secundário';

  @override
  String get skinSoftFillForSupportingContent =>
      'Preenchimento suave para conteúdo de suporte.';

  @override
  String get skinTextOnSecondaryBackgrounds => 'Texto em fundos secundários';

  @override
  String get skinForegroundForSecondaryContainers =>
      'Primeiro plano para contêineres secundários.';

  @override
  String get skinSteadySecondaryAccent => 'Destaque secundário fixo';

  @override
  String get skinASecondaryAccentThatStaysTheSameAcrossSurfaces =>
      'Um destaque secundário que permanece o mesmo em todas as superfícies.';

  @override
  String get skinMutedSteadySecondaryAccent => 'Destaque secundário fixo suave';

  @override
  String get skinASofterVersionOfTheSteadySecondaryAccent =>
      'Uma versão mais suave do destaque secundário fixo.';

  @override
  String get skinTextOnSteadySecondaryAccent =>
      'Texto no destaque secundário fixo';

  @override
  String get skinForegroundForSecondaryFixedColors =>
      'Primeiro plano para cores secundárias fixas.';

  @override
  String get skinMutedTextOnSteadySecondaryAccent =>
      'Texto suave no destaque secundário fixo';

  @override
  String get skinSecondaryForegroundForSecondaryFixedColors =>
      'Primeiro plano secundário para cores secundárias fixas.';

  @override
  String get skinExtraAccentColor => 'Cor de destaque adicional';

  @override
  String get skinDecorativeHighlightsAndContrastingAccents =>
      'Destaques decorativos e acentos de contraste.';

  @override
  String get skinTextOnExtraAccent => 'Texto no destaque adicional';

  @override
  String get skinLabelsAndIconsOnTertiaryColoredAreas =>
      'Rótulos e ícones em áreas de cor terciária.';

  @override
  String get skinExtraAccentBackground => 'Fundo de destaque adicional';

  @override
  String get skinSoftFillForTertiaryContent =>
      'Preenchimento suave para conteúdo terciário.';

  @override
  String get skinTextOnExtraAccentBackgrounds =>
      'Texto em fundos de destaque adicional';

  @override
  String get skinForegroundForTertiaryContainers =>
      'Primeiro plano para contêineres terciários.';

  @override
  String get skinSteadyExtraAccent => 'Destaque adicional fixo';

  @override
  String get skinATertiaryAccentThatStaysTheSameAcrossSurfaces =>
      'Um destaque terciário que permanece o mesmo em todas as superfícies.';

  @override
  String get skinMutedSteadyExtraAccent => 'Destaque adicional fixo suave';

  @override
  String get skinASofterVersionOfTheSteadyTertiaryAccent =>
      'Uma versão mais suave do destaque terciário fixo.';

  @override
  String get skinTextOnSteadyExtraAccent => 'Texto no destaque adicional fixo';

  @override
  String get skinForegroundForTertiaryFixedColors =>
      'Primeiro plano para cores terciárias fixas.';

  @override
  String get skinMutedTextOnSteadyExtraAccent =>
      'Texto suave no destaque adicional fixo';

  @override
  String get skinSecondaryForegroundForTertiaryFixedColors =>
      'Primeiro plano secundário para cores terciárias fixas.';

  @override
  String get skinErrorColor => 'Cor de erro';

  @override
  String get skinErrorsDestructiveActionsAndInvalidInput =>
      'Erros, ações destrutivas e entradas inválidas.';

  @override
  String get skinTextOnErrorColor => 'Texto na cor de erro';

  @override
  String get skinLabelsAndIconsOnErrorColoredAreas =>
      'Rótulos e ícones em áreas de cor de erro.';

  @override
  String get skinErrorBackground => 'Fundo de erro';

  @override
  String get skinSoftFillBehindErrorMessages =>
      'Preenchimento suave atrás de mensagens de erro.';

  @override
  String get skinTextOnErrorBackgrounds => 'Texto em fundos de erro';

  @override
  String get skinForegroundForErrorContainers =>
      'Primeiro plano para contêineres de erro.';

  @override
  String get skinPageBackground => 'Fundo da página';

  @override
  String get skinTheMainBackgroundBehindAppContent =>
      'O fundo principal atrás do conteúdo do aplicativo.';

  @override
  String get skinMainTextAndIcons => 'Texto e ícones principais';

  @override
  String get skinPrimaryContentDrawnOnPageAndCardBackgrounds =>
      'Conteúdo primário desenhado em fundos de página e cartão.';

  @override
  String get skinDimmedBackground => 'Fundo esmaecido';

  @override
  String get skinTheDarkestNeutralSurfaceLayer =>
      'A camada de superfície neutra mais escura.';

  @override
  String get skinBrightBackground => 'Fundo claro';

  @override
  String get skinTheLightestNeutralSurfaceLayer =>
      'A camada de superfície neutra mais clara.';

  @override
  String get skinDeepestCardLayer => 'Camada de cartão mais profunda';

  @override
  String get skinTheLowestAndQuietestSurfaceContainer =>
      'O contêiner de superfície mais baixo e discreto.';

  @override
  String get skinLowCardLayer => 'Camada de cartão baixa';

  @override
  String get skinSubtleCardsAndRecessedAreas =>
      'Cartões sutis e áreas recuadas.';

  @override
  String get skinStandardCardLayer => 'Camada de cartão padrão';

  @override
  String get skinCommonCardsAndGroupedContent =>
      'Cartões comuns e conteúdo agrupado.';

  @override
  String get skinRaisedCardLayer => 'Camada de cartão elevada';

  @override
  String get skinRaisedCardsMenusAndAppBars =>
      'Cartões elevados, menus e barras de aplicativos.';

  @override
  String get skinTopCardLayer => 'Camada de cartão superior';

  @override
  String get skinProminentPanelsAndSelectedSurfaces =>
      'Painéis destacados e superfícies selecionadas.';

  @override
  String get skinSecondaryTextAndIcons => 'Texto e ícones secundários';

  @override
  String get skinDetailsHintsAndSupportingLabels =>
      'Detalhes, dicas e rótulos de suporte.';

  @override
  String get skinStrongBorder => 'Borda destacada';

  @override
  String get skinVisibleBordersAndSeparators =>
      'Bordas e separadores visíveis.';

  @override
  String get skinSubtleBorder => 'Borda sutil';

  @override
  String get skinQuietOutlinesAndLowEmphasisSeparators =>
      'Contornos discretos e separadores de baixa ênfase.';

  @override
  String get skinShadowTint => 'Tom de sombra';

  @override
  String get skinTintUsedByElevatedSurfaces =>
      'Tom usado por superfícies elevadas.';

  @override
  String get skinModalBackdrop => 'Pano de fundo modal';

  @override
  String get skinTintBehindDialogsAndModalSheets =>
      'Tom atrás de caixas de diálogo e painéis modais.';

  @override
  String get skinInvertedSurface => 'Superfície invertida';

  @override
  String get skinAContrastingSurfaceForInverseElements =>
      'Uma superfície contrastante para elementos inversos.';

  @override
  String get skinTextOnInvertedSurfaces => 'Texto em superfícies invertidas';

  @override
  String get skinForegroundUsedOverInverseSurfaces =>
      'Primeiro plano usado sobre superfícies inversas.';

  @override
  String get skinInvertedMainAccent => 'Destaque principal invertido';

  @override
  String get skinPrimaryAccentUsedOnInverseSurfaces =>
      'Destaque primário usado em superfícies inversas.';

  @override
  String get skinElevationTint => 'Tom de elevação';

  @override
  String get skinTintAppliedToElevatedSurfaces =>
      'Tom aplicado a superfícies elevadas.';

  @override
  String get skinSuccessColor => 'Cor de sucesso';

  @override
  String get skinCompletedActionsAndPositiveStatus =>
      'Ações concluídas e status positivo.';

  @override
  String get skinTextOnSuccessColor => 'Texto na cor de sucesso';

  @override
  String get skinForegroundForSuccessColoredContent =>
      'Primeiro plano para conteúdo com cor de sucesso.';

  @override
  String get skinSuccessBackground => 'Fundo de sucesso';

  @override
  String get skinSoftFillBehindPositiveStatusMessages =>
      'Preenchimento suave atrás de mensagens de status positivo.';

  @override
  String get skinTextOnSuccessBackgrounds => 'Texto em fundos de sucesso';

  @override
  String get skinForegroundForSuccessContainers =>
      'Primeiro plano para contêineres de sucesso.';

  @override
  String get skinWarningColor => 'Cor de aviso';

  @override
  String get skinCautionAttentionAndPendingStatus =>
      'Cuidado, atenção e status pendente.';

  @override
  String get skinTextOnWarningColor => 'Texto na cor de aviso';

  @override
  String get skinForegroundForWarningColoredContent =>
      'Primeiro plano para conteúdo com cor de aviso.';

  @override
  String get skinWarningBackground => 'Fundo de aviso';

  @override
  String get skinSoftFillBehindWarningMessages =>
      'Preenchimento suave atrás de mensagens de aviso.';

  @override
  String get skinTextOnWarningBackgrounds => 'Texto em fundos de aviso';

  @override
  String get skinForegroundForWarningContainers =>
      'Primeiro plano para contêineres de aviso.';

  @override
  String get skinBookmarkColor => 'Cor do favorito';

  @override
  String get skinSavedAndBookmarkedItems => 'Itens salvos e marcados.';

  @override
  String get skinMainActions => 'Ações principais';

  @override
  String get skinPrimaryButtonsSelectionsAndFixedPrimaryAccents =>
      'Botões primários, seleções e destaques primários fixos.';

  @override
  String get skinSupportingAccents => 'Destaques de suporte';

  @override
  String get skinSecondaryAndTertiaryHighlightsAndTheirTextColors =>
      'Destaques secundários e terciários e suas cores de texto.';

  @override
  String get skinErrorMessagesAndDestructiveOrInvalidStates =>
      'Mensagens de erro e estados destrutivos ou inválidos.';

  @override
  String get skinPagesCardsAndText => 'Páginas, cartões e texto';

  @override
  String get skinAppBackgroundsCardsMenusAndForegroundText =>
      'Fundos de app, cartões, menus e texto em primeiro plano.';

  @override
  String get skinBordersAndOverlays => 'Bordas e sobreposições';

  @override
  String get skinOutlinesShadowsAndModalBackdrops =>
      'Contornos, sombras e panos de fundo modais.';

  @override
  String get skinCustomizeSkin => 'Personalizar skin';

  @override
  String get skinLight => 'Claro';

  @override
  String get skinDark => 'Escuro';

  @override
  String get skinEditor => 'Editor';

  @override
  String get skinSkinDetails => 'Detalhes da skin';

  @override
  String get skinSkinName => 'Nome da skin';

  @override
  String get skinMyCustomSkin => 'Minha skin personalizada';

  @override
  String get skinLightColors => 'Cores claras';

  @override
  String get skinDarkColors => 'Cores escuras';

  @override
  String get skinPageAndActions => 'Página e ações';

  @override
  String get skinAppBar => 'Barra do app';

  @override
  String get skinTitleAndIcons => 'Título e ícones';

  @override
  String get skinFloatingActionButton => 'Botão de ação flutuante';

  @override
  String get skinButtonFill => 'Preenchimento do botão';

  @override
  String get skinButtonIcon => 'Ícone do botão';

  @override
  String get skinFineTuneAppColors => 'Ajustar cores do aplicativo';

  @override
  String get skinStatusAndBookmarkColors => 'Cores de status e favoritos';

  @override
  String get skinTheCustomSkinIsActive971ce3 =>
      'A skin personalizada fica ativa imediatamente, enquanto o Gerenciador de Arquivos e o Editor estão configurados para seguir a skin do app.';

  @override
  String get skinEditorBackground => 'Fundo do editor';

  @override
  String get skinEditorLineNumbers => 'Números de linha do editor';

  @override
  String get skinEditorTextColor => 'Cor do texto do código';

  @override
  String get skinEditorCursor => 'Cursor do editor';

  @override
  String get skinEditorSelectionHighlight => 'Destaque de seleção do editor';

  @override
  String get skinEditorKeywords => 'Palavras-chave';

  @override
  String get skinEditorTypes => 'Tipos e classes';

  @override
  String get skinEditorStrings => 'Strings';

  @override
  String get skinEditorNumbers => 'Números e valores';

  @override
  String get skinEditorFunctions => 'Funções e métodos';

  @override
  String get skinEditorComments => 'Comentários';

  @override
  String get textEditorColorsSectionTitle => 'Cores e fonte do editor';

  @override
  String get textEditorSyntaxColorsSectionTitle =>
      'Cores dos elementos de sintaxe';

  @override
  String get textEditorColorsCustomized => 'Cores personalizadas ativas';

  @override
  String get textEditorFollowAppSkinNotice =>
      'As cores do editor seguem o tema ativo do aplicativo.';

  @override
  String get textEditorCustomizeColorsIndependently =>
      'Personalizar cores de forma independente';

  @override
  String get textEditorDefaultFromTheme => 'Padrão (do tema)';

  @override
  String get skinFileManager => 'Gerenciador de arquivos';

  @override
  String get skinDetailsTextColor => 'Cor do texto de detalhes';

  @override
  String get skinUseTheAppSSupportingTextColor =>
      'Usar a cor de texto de suporte do app';

  @override
  String get skinCustomColor => 'Cor personalizada';

  @override
  String get skinMonospaceFileNames => 'Nomes de arquivos com espaçamento fixo';

  @override
  String get skinBackgroundBehindTheIcon => 'Fundo atrás do ícone';

  @override
  String get skinIconColorSource => 'Origem da cor do ícone';

  @override
  String get skinUseTheAppSMainTextColor =>
      'Usar a cor de texto principal do app';

  @override
  String get skinTextEditor => 'Editor de texto';

  @override
  String get skinEditorBackgroundTemplate => 'Modelo de fundo do editor';

  @override
  String get skinSyntaxTemplate => 'Modelo de sintaxe';

  @override
  String get skinDefaultVaultExplorerIcons => 'Ícones padrão do Vault Explorer';

  @override
  String get skinSolidIcons => 'Ícones sólidos';

  @override
  String get skinRoundedIcons => 'Ícones arredondados';

  @override
  String get skinOutlineIcons => 'Ícones de contorno';

  @override
  String get skinSquareCornerIcons => 'Ícones de cantos retos';

  @override
  String get skinTintedTileBehindTheIcon => 'Bloco colorido atrás do ícone';

  @override
  String get skinOutlinedTileBehindTheIcon =>
      'Bloco com contorno atrás do ícone';

  @override
  String get skinNoTile => 'Sem bloco';

  @override
  String get skinAutomaticFileTypeOrFolderColor =>
      'Automático (tipo de arquivo ou cor da pasta)';

  @override
  String get skinUseTheMainAppAccent => 'Usar o destaque principal do app';

  @override
  String get skinUseAMutedNeutralColor => 'Usar uma cor neutra suave';

  @override
  String get skinChooseAColorBelow => 'Escolha uma cor abaixo';

  @override
  String get skinUseTheSyntaxThemeBackground =>
      'Usar o fundo do tema de sintaxe';

  @override
  String get skinPureBlack => 'Preto puro';

  @override
  String get skinDarkSlate => 'Ardósia escura';

  @override
  String get skinCleanWhite => 'Branco limpo';

  @override
  String get skinWarmSepia => 'Sépia quente';

  @override
  String get skinAutomaticMatchLightOrDarkMode =>
      'Automático (corresponder ao modo claro ou escuro)';

  @override
  String get skinRemoveSkin => 'Remover skin?';

  @override
  String get skinAppSkin => 'Skin do app';

  @override
  String get skinImportSkins => 'Importar skins';

  @override
  String get skinExportSkins => 'Exportar skins';

  @override
  String get skinChooseACoordinatedLookForTheAppFileManagerAndEditor =>
      'Escolha uma aparência coordenada para o app, gerenciador de arquivos e editor. ';

  @override
  String get skinLightAndDarkSystemThemesUseMatchingPaletteVariants =>
      'Os temas de sistema claro e escuro usam variantes de paleta correspondentes.';

  @override
  String get skinEditCurrentSkin => 'Editar skin atual';

  @override
  String get skinCreateASkinFromThisLook =>
      'Criar uma skin a partir deste visual';

  @override
  String get skinYourSkins => 'Suas skins';

  @override
  String get skinCustomAppFileManagerAndEditorColors =>
      'Cores personalizadas do app, gerenciador de arquivos e editor';

  @override
  String get skinMaterialColorsWithLightAndDarkVariants =>
      'Cores do Material com variantes clara e escura';

  @override
  String get skinTrueBlackEditorAndDarkf97e8f =>
      'Editor preto puro e superfícies escuras do app com a paleta de destaques OLED';

  @override
  String get skinYourEditableAppFileManagerAndEditorColors =>
      'Suas cores editáveis do app, gerenciador de arquivos e editor';

  @override
  String get skinSkinActions => 'Ações da skin';

  @override
  String get skinEditSkin => 'Editar skin';

  @override
  String get skinExportSkin => 'Exportar skin';

  @override
  String get skinRemoveSkinf09101 => 'Remover skin';

  @override
  String get skinDragAroundTheRingTo868d62 =>
      'Arraste pelo anel para escolher uma matiz e mova para dentro para ajustar o tom.';

  @override
  String get skinQuickColors => 'Cores rápidas';

  @override
  String get skinEnterAnExactColor => 'Inserir uma cor exata';

  @override
  String get skinOptionalRGBOrARGBValue => 'Valor RGB ou ARGB opcional';

  @override
  String get skinRGBARGB => 'RGB / ARGB';

  @override
  String get skinUseThisValue => 'Usar este valor';

  @override
  String get skinDefaultLightDark => 'Padrão Claro / Escuro';

  @override
  String get skinOLEDPureBlack => 'OLED Preto puro';

  @override
  String get skinCustomSkin => 'Skin personalizada';

  @override
  String skinImportSucceeded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# skins importadas.',
      one: '1 skin importada.',
    );
    return '$_temp0';
  }

  @override
  String skinImportFailed(String error) {
    return 'Não foi possível importar a skin: $error';
  }

  @override
  String skinExportFailed(String error) {
    return 'Não foi possível exportar a skin: $error';
  }

  @override
  String skinRemoveConfirmation(String skin) {
    return '“$skin” será removida das suas skins salvas.';
  }

  @override
  String skinIconColorForItem(String item) {
    return 'Cor do ícone de $item';
  }

  @override
  String skinNameColorForItem(String item) {
    return 'Cor do nome de $item';
  }

  @override
  String get skinExportedSingle => 'Skin exportada.';

  @override
  String get skinExportedMultiple => 'Skins exportadas.';

  @override
  String get skinExportSkinsOnly => 'Somente skins';

  @override
  String get skinExportSkinsOnlySubtitle =>
      'Cores e estilos de ícones. Seguro para compartilhar.';

  @override
  String get skinExportSkinsAndInterface => 'Skins e interface';

  @override
  String get skinExportSkinsAndInterfaceSubtitle =>
      'Também salva o modo de tema, o layout da barra de ferramentas e da grade, a aparência do editor e o layout do visualizador de mídia. Para seus próprios backups.';

  @override
  String get skinAppearanceExported => 'Skins e interface exportadas.';

  @override
  String get skinImportInterfaceTitle =>
      'Aplicar as configurações da interface?';

  @override
  String get skinImportInterfaceMessage =>
      'Este arquivo também contém configurações da interface. Aplicá-las substitui o modo de tema, o layout da barra de ferramentas e da grade, a aparência do editor e o layout do visualizador de mídia atuais.';

  @override
  String get skinImportInterfaceApply => 'Aplicar';

  @override
  String get skinInterfaceApplied => 'Configurações da interface aplicadas.';

  @override
  String get automationBatterySettingsOpenFailedMessage =>
      'Não foi possível abrir as configurações do aplicativo. Vá para Configurações > Aplicativos > VaultExplorer > Bateria e escolha «Sem restrições».';

  @override
  String get apkOpenPackageInstaller => 'Instalador de pacotes';

  @override
  String get apkOpenAsZip => 'Abrir como ZIP';

  @override
  String get audioEditorEditAction => 'Editar áudio';

  @override
  String get audioEditorTimelineLabel => 'Linha do tempo do áudio';

  @override
  String get audioEditorAnalyzing => 'Lendo áudio…';

  @override
  String audioEditorLoadFailed(String message) {
    return 'Não foi possível abrir este arquivo de áudio: $message';
  }

  @override
  String get audioEditorReadOnly =>
      'Este cofre é somente leitura, então o áudio editado não pode ser salvo.';

  @override
  String get audioEditorExporting => 'Exportando áudio';

  @override
  String audioEditorSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count arquivos de áudio salvos',
      one: '1 arquivo de áudio salvo',
    );
    return '$_temp0';
  }

  @override
  String get audioEditorExportMerge => 'Mesclar em um único arquivo';

  @override
  String get audioEditorExportSeparate => 'Salvar como arquivos separados';

  @override
  String get audioEditorReplaceOriginal => 'Substituir áudio original';

  @override
  String get audioEditorLosslessNote =>
      'Os cortes são sem perdas: o áudio é copiado, não recodificado. Os cortes caem no quadro de áudio mais próximo, a poucos milissegundos do ponto definido. Tags e capa não são mantidas.';

  @override
  String get audioEditorCutOutModeDescription =>
      'Remova os segmentos selecionados e exporte o que sobrar.';

  @override
  String audioEditorUnsupportedFormat(String format) {
    return 'Arquivos $format não podem ser editados neste dispositivo. Você pode reproduzir este arquivo, mas não exportá-lo.';
  }

  @override
  String get audioEditorPrevCutPoint => 'Ponto de corte anterior';

  @override
  String get audioEditorNextCutPoint => 'Próximo ponto de corte';

  @override
  String get audioEditorStepBack => 'Passo atrás';

  @override
  String get audioEditorStepForward => 'Passo à frente';

  @override
  String audioEditorReencodeBanner(String format) {
    return 'O áudio $format não pode ser copiado como está, então a exportação o recodifica para AAC (.m4a).';
  }

  @override
  String get audioEditorReencodeNote =>
      'Este formato não pode ser copiado, então o áudio exportado é recodificado para AAC. A qualidade continua alta, mas não é idêntica bit a bit. Os cortes caem exatamente onde você os define. Tags e capa não são mantidas.';

  @override
  String get mediaViewerActionAbLoop => 'Repetição A-B';

  @override
  String abLoopStartMarkedMessage(String time) {
    return 'A definido em $time. Toque novamente para definir B.';
  }

  @override
  String abLoopStartedMessage(String start, String end) {
    return 'Repetindo $start – $end';
  }

  @override
  String get abLoopClearedMessage => 'Repetição A-B desativada';

  @override
  String get skinEditorPanelBackground => 'Fundo dos painéis do editor';

  @override
  String get skinFollowAppSkin => 'Seguir o tema do app';

  @override
  String get fileSkinManagedByAppSkinTitle =>
      'O gerenciador de arquivos segue o tema do app';

  @override
  String get fileSkinManagedByAppSkinDescription =>
      'Alterar uma predefinição ou um estilo abaixo salva um tema independente para o gerenciador de arquivos e desativa “Seguir o tema do app”.';

  @override
  String get skinFileManagerIndependentTitle =>
      'O gerenciador de arquivos usa um tema independente';

  @override
  String get skinFileManagerIndependentDescription =>
      'Ative “Seguir o tema do app” para aplicar este tema nele.';

  @override
  String get skinChooseOrCreateSkin => 'Escolher ou criar um tema';

  @override
  String get skinSkinShortcutCustomDescription =>
      'Edite cores e tokens compartilhados do app. As substituições do componente ficam nesta página.';

  @override
  String get skinSkinShortcutPresetDescription =>
      'Explore os temas integrados ou crie um tema personalizado a partir deste visual.';

  @override
  String get fileSkinComponentStyling => 'Estilo dos componentes';

  @override
  String get textEditorStyling => 'Estilo do editor';

  @override
  String get audioFilePropertiesSectionHeader => 'ÁUDIO';

  @override
  String get audioTagsSectionHeader => 'INFORMAÇÕES DA FAIXA';

  @override
  String get artistLabel => 'Artista';

  @override
  String get albumLabel => 'Álbum';

  @override
  String get yearLabel => 'Ano';

  @override
  String get genreLabel => 'Gênero';

  @override
  String get audioTrackLabel => 'Faixa';

  @override
  String get bitDepthLabel => 'Profundidade de bits';

  @override
  String get colorModeLabel => 'Modo de cor';

  @override
  String get transparencyLabel => 'Transparência';

  @override
  String get animationLabel => 'Animação';

  @override
  String get orientationLabel => 'Orientação';

  @override
  String get densityLabel => 'Densidade de pixels';

  @override
  String get encodingLabel => 'Codificação';

  @override
  String get skinEditorInterfaceText => 'Texto da interface do editor';

  @override
  String get equalizerTitle => 'Equalizador';

  @override
  String get equalizerPresetCustom => 'Personalizado';

  @override
  String get equalizerPreampLabel => 'Pré-amplificação';

  @override
  String get equalizerPreventClippingTitle => 'Evitar distorção';

  @override
  String get equalizerPreventClippingSubtitle =>
      'Reduz o volume geral apenas o necessário para que as bandas realçadas não distorçam';

  @override
  String get equalizerPresetFlat => 'Plano';

  @override
  String get equalizerPresetBassBoost => 'Reforço de graves';

  @override
  String get equalizerPresetTrebleBoost => 'Reforço de agudos';

  @override
  String get equalizerPresetVoice => 'Voz';

  @override
  String get equalizerPresetRock => 'Rock';

  @override
  String get equalizerPresetPop => 'Pop';

  @override
  String get equalizerPresetJazz => 'Jazz';

  @override
  String get equalizerPresetClassical => 'Clássica';

  @override
  String get equalizerPresetElectronic => 'Eletrônica';

  @override
  String get equalizerPresetLoudness => 'Loudness';

  @override
  String get audioRecorder => 'Gravador de áudio';

  @override
  String get audioCapturedEncrypted => 'Áudio salvo';

  @override
  String get audioMicPermissionRequiredMessage =>
      'A permissão de microfone é necessária para gravar áudio.';

  @override
  String get audioRecordingAllowMicrophone => 'Permitir microfone';

  @override
  String get audioRecordingStartTooltip => 'Iniciar gravação';

  @override
  String get audioRecordingStopTooltip => 'Parar gravação';

  @override
  String get audioRecordingPauseTooltip => 'Pausar';

  @override
  String get audioRecordingResumeTooltip => 'Retomar';

  @override
  String get audioRecordingDiscardTitle => 'Descartar gravação?';

  @override
  String get audioRecordingDiscardMessage =>
      'Esta gravação não salva será excluída permanentemente.';

  @override
  String get skinAreaDashboard => 'Painel';

  @override
  String get skinAreaDrawer => 'Menu lateral';

  @override
  String get skinSharedPaletteTitle => 'Paleta compartilhada';

  @override
  String get skinPagesTitle => 'Cores da página';

  @override
  String get skinResetPageColors => 'Redefinir cores da página';

  @override
  String get inPlaceEditDone => 'Concluído';

  @override
  String get inPlaceEditTitle => 'Organizar controles';

  @override
  String get inPlaceEditHint =>
      'Arraste ações entre as barras ou toque para organizar';

  @override
  String get inPlaceEditTopDock => 'Barra superior';

  @override
  String get inPlaceEditBottomDock => 'Barra inferior';

  @override
  String get inPlaceEditDragToRemove => 'Arraste aqui para remover';

  @override
  String get inPlaceEditAddToTop => 'Adicionar à barra superior';

  @override
  String get inPlaceEditAddToBottom => 'Adicionar à barra inferior';

  @override
  String get inPlaceEditEmptyDock => 'Solte as ações aqui';

  @override
  String get inPlaceEditPlayerSettings => 'Configurações do reprodutor';

  @override
  String get inPlaceEditMoveToMore => 'Mover para o menu Mais';

  @override
  String get inPlaceEditMoveToAdvanced => 'Mover para Configurações avançadas';

  @override
  String get inPlaceEditHideAction => 'Ocultar ação';

  @override
  String get inPlaceEditHidden => 'Oculto';

  @override
  String get textEditorAutoHideAppBarLabel =>
      'Ocultar automaticamente a barra superior';

  @override
  String get textEditorCopyToMenuItem => 'Copiar para...';

  @override
  String get textEditorCopyToDialogTitle => 'Copiar para a pasta';

  @override
  String get textEditorCopyHereButton => 'Copiar aqui';

  @override
  String get textEditorDuplicateMenuItem => 'Fazer uma cópia';

  @override
  String get textEditorCopiedSuccessfully => 'Copiado com sucesso';

  @override
  String get textEditorSearchFilesHint => 'Filtrar arquivos…';

  @override
  String get audioRecordingQualityLabel => 'Qualidade da gravação de áudio';

  @override
  String get audioRecordingQualityVoice => 'Voz';

  @override
  String get audioRecordingQualityStandard => 'Padrão';

  @override
  String get audioRecordingQualityHigh => 'Alta';

  @override
  String audioRecordingQualityDetails(String bitrate, String sampleRate) {
    return 'AAC · $bitrate kbps · $sampleRate kHz · mono';
  }

  @override
  String get audioEditorCompressTitle => 'Tamanho do arquivo';

  @override
  String get audioEditorCompressOriginal => 'Original';

  @override
  String audioEditorCompressEstimate(String size) {
    return 'Tamanho estimado: cerca de $size';
  }

  @override
  String get audioEditorCompressNote =>
      'Recodifica para AAC com bitrate menor: arquivo menor, qualidade reduzida. Os cortes caem exatamente onde você os define. Tags e capa não são mantidas.';

  @override
  String get entropyStepTitle => 'Adicionar Aleatoriedade';

  @override
  String get entropyIntro =>
      'Arraste o dedo pelo pad com traços variados e imprevisíveis. Seus movimentos são misturados às chaves de criptografia e aos salts junto com o gerador aleatório seguro do dispositivo, sem nunca substituí-lo.';

  @override
  String get entropyPadHint => 'Desenhe aqui com o dedo';

  @override
  String get entropyPadSemantics =>
      'Área de aleatoriedade. Deslize o dedo sobre ela para coletar movimento aleatório.';

  @override
  String entropyProgress(int percent) {
    return 'Coletando aleatoriedade… $percent%';
  }

  @override
  String get entropyComplete =>
      'Aleatoriedade suficiente. Continue se movendo para adicionar mais ou prossiga.';

  @override
  String get entropySkippedStatus =>
      'Ignorado. Apenas o gerador aleatório seguro do dispositivo é usado. Desenhe no pad para adicionar aleatoriedade novamente.';

  @override
  String get entropyPoolLabel => 'Pool Aleatório';

  @override
  String get entropySkip => 'Ignorar e usar somente o gerador do dispositivo';

  @override
  String get entropyReviewLabel => 'Aleatoriedade';

  @override
  String get entropyReviewUserAdded =>
      'Movimento do toque + gerador do dispositivo';

  @override
  String get entropyReviewDeviceOnly => 'Somente gerador do dispositivo';

  @override
  String get automationCaptureSectionHeader => 'Câmera e microfone';

  @override
  String get automationAllowCaptureTitle =>
      'Permitir captura de câmera e microfone';

  @override
  String get automationPermissionsSectionHeader => 'Permissões';

  @override
  String get automationPermissionsIntro =>
      'São permissões do Android, então valem para o app inteiro, não só para este cofre. Apenas as que a configuração deste cofre pode usar são listadas, com o status de cada uma.';

  @override
  String get automationPermSetupNeededTitle => 'Configuração necessária';

  @override
  String get automationPermAlmostReadyTitle => 'Quase pronto';

  @override
  String get automationPermReadyTitle => 'Pronto';

  @override
  String get automationPermReadyMessage =>
      'Tudo o que a automação deste cofre precisa está configurado.';

  @override
  String get automationPermGrantButton => 'Conceder';

  @override
  String get automationPermGranted => 'Concedido';

  @override
  String get automationPermTagRequired => 'Obrigatório';

  @override
  String get automationPermTagRecommended => 'Recomendado';

  @override
  String get automationPermTagOptional => 'Opcional';

  @override
  String get automationPermDeniedMessage =>
      'Permissão não concedida. Se o Android não perguntar de novo, ative nas configurações do app.';

  @override
  String get automationPermSettingsOpenFailedMessage =>
      'Não foi possível abrir as configurações do app. Abra Configurações > Apps > VaultExplorer > Permissões.';

  @override
  String get automationPermBatteryTitle => 'Uso irrestrito da bateria';

  @override
  String get automationPermBatteryDescription =>
      'Permite que a automação desbloqueie este cofre enquanto o VaultExplorer estiver totalmente fechado. Sem isso, o Android pode bloquear a ação.';

  @override
  String get automationPermNotificationsTitle => 'Notificações';

  @override
  String get automationPermNotificationsDescription =>
      'Exibe o progresso de importações, exportações e sincronização, além do indicador enquanto uma gravação estiver em andamento.';

  @override
  String get automationPermAllFilesTitle => 'Acesso a todos os arquivos';

  @override
  String get automationPermAllFilesDescription =>
      'Permite que ações de importação e exportação usem caminhos de arquivo simples como /storage/emulated/0/…. Não é necessário para links content://.';

  @override
  String get automationPermCameraTitle => 'Câmera';

  @override
  String get automationPermCameraDescription =>
      'Fotos e vídeos capturados pela automação.';

  @override
  String get automationPermMicrophoneTitle => 'Microfone';

  @override
  String get automationPermMicrophoneDescription =>
      'Gravações de áudio e som de vídeo. A captura de fotos e vídeos também verifica essa permissão.';

  @override
  String get automationPermOverlayDescription =>
      'Necessário apenas se o seu app de automação iniciar a captura de fotos ou vídeos por Broadcast no Android 14+. Não é necessário ao direcionar a atividade de captura diretamente.';

  @override
  String automationPermSetupNeededMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Faltam $count permissões necessárias. Algumas ações de automação falham até que sejam concedidas.',
      one:
          'Falta 1 permissão necessária. Algumas ações de automação falham até que seja concedida.',
    );
    return '$_temp0';
  }

  @override
  String automationPermAlmostReadyMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count configurações recomendadas estão desativadas. A automação funciona, mas pode ser menos confiável.',
      one:
          '1 configuração recomendada está desativada. A automação funciona, mas pode ser menos confiável.',
    );
    return '$_temp0';
  }

  @override
  String get resetSizeOnLayoutChangeLabel =>
      'Redefinir tamanho ao mudar de layout';

  @override
  String get resetSizeOnLayoutChangeDesc =>
      'Redefine o zoom da lista e as colunas de grade/mosaico para o padrão ao trocar de layout';

  @override
  String get resetVaultThumbnailsTitle =>
      'Redefinir todos os cofres para o padrão';

  @override
  String get resetVaultThumbnailsSubtitle =>
      'Faz todos os cofres seguirem os padrões de miniaturas acima, inclusive os cofres com configurações próprias.';

  @override
  String resetVaultThumbnailsConfirmMessage(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count cofres têm configurações de miniatura próprias. Fazê-los seguir o padrão?',
      one:
          '1 cofre tem configurações de miniatura próprias. Fazê-lo seguir o padrão?',
    );
    return '$_temp0';
  }

  @override
  String resetVaultThumbnailsDone(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cofres agora seguem o padrão',
      one: '1 cofre agora segue o padrão',
    );
    return '$_temp0';
  }

  @override
  String get scanAdjustCornersTitle => 'Ajustar cantos';

  @override
  String get scanResultTitle => 'Página escaneada';

  @override
  String get scanAutoDetectButton => 'Detectar automaticamente';

  @override
  String get scanFullImageButton => 'Imagem inteira';

  @override
  String get scanFilterColor => 'Cor';

  @override
  String get scanFilterGrayscale => 'Tons de cinza';

  @override
  String get scanHintSearching => 'Aponte a câmera para um documento';

  @override
  String get scanHintFound => 'Documento detectado';

  @override
  String get scanNoDocumentFound =>
      'Nenhum documento detectado. Arraste os cantos para ajustá-los à página.';

  @override
  String get scanProcessingFailed => 'Não foi possível processar esta página';

  @override
  String get scanDetectingEdges => 'Detectando bordas…';

  @override
  String get scanOutputPdf => 'PDF';

  @override
  String get scanOutputImages => 'Imagens';

  @override
  String get scanPdfFailed => 'Não foi possível criar o PDF';

  @override
  String get settingsSearchHint => 'Pesquisar nas configurações';

  @override
  String get settingsSearchClear => 'Limpar pesquisa';

  @override
  String get settingsSearchNoResults => 'Nenhuma configuração correspondente';

  @override
  String get settingsSearchNoResultsHint =>
      'Tente outra palavra ou verifique a ortografia.';

  @override
  String get settingsSearchUnavailable =>
      'Esta opção só aparece quando uma configuração relacionada está ativada.';

  @override
  String createArchiveCompressingSubtitle(String count, String size) {
    return 'Compactando $count ($size)';
  }

  @override
  String createArchiveInsufficientSpace(String required, String available) {
    return 'Espaço livre insuficiente — necessário $required, apenas $available livre.';
  }

  @override
  String get createArchiveNameLabel => 'Nome do arquivo';

  @override
  String get createArchiveNameHint => 'arquivo';

  @override
  String get createArchiveSelectFormatTooltip => 'Selecionar formato';

  @override
  String get createArchivePasswordLabel => 'Senha (opcional)';

  @override
  String get createArchiveConfirmPasswordLabel => 'Confirmar senha';

  @override
  String get passphraseStrengthFair => 'Razoável';

  @override
  String get createArchiveCompressionLevel => 'Nível de compactação';

  @override
  String get createArchiveSplitVolumes => 'Dividir em volumes';

  @override
  String get createArchiveSplitVolumeNone => 'Nenhum';

  @override
  String get createArchiveCustomVolumeSizeLabel =>
      'Tamanho de volume personalizado (MB)';

  @override
  String get createArchiveCustomVolumeSizeHint => 'ex.: 50';

  @override
  String get archiveCompressionStoreTitle => 'Armazenar (0) — Sem compactação';

  @override
  String get archiveCompressionFastTitle => 'Rápido (1–3) — Rápido';

  @override
  String get archiveCompressionNormalTitle => 'Normal (5) — Equilibrado';

  @override
  String get archiveCompressionUltraTitle => 'Ultra (9) — Menor tamanho';

  @override
  String get fileAssocDocumentViewer => 'Visualizador de Documentos Integrado';

  @override
  String get archiveCompressionMethodLabel => 'Método de compactação';

  @override
  String get browserTabsEnabledTitle => 'Usar abas do gerenciador de arquivos';

  @override
  String get browserTabsEnabledSubtitle =>
      'Mantenha vários locais abertos e alterne entre eles.';

  @override
  String get browserTabNew => 'Nova aba';

  @override
  String get browserTabClose => 'Fechar aba';

  @override
  String get browserTabCloseOthers => 'Fechar outras abas';

  @override
  String get browserTabDuplicate => 'Duplicar aba';

  @override
  String get browserTabMoveToOtherPane => 'Mover para o outro painel';

  @override
  String get browserTabOpenInNewTab => 'Abrir em nova aba';

  @override
  String browserTabLimitReached(int max) {
    return 'Limite de abas atingido ($max)';
  }

  @override
  String get browserTabCloseToLeft => 'Fechar abas à esquerda';

  @override
  String get browserTabCloseToRight => 'Fechar abas à direita';

  @override
  String get dualPaneEnabledTitle => 'Usar painel duplo';

  @override
  String get dualPaneEnabledSubtitle =>
      'Mostra duas abas abertas lado a lado quando a tela tiver espaço suficiente. Requer as abas do gerenciador de arquivos.';

  @override
  String get pressBackAgainToExit => 'Pressione voltar novamente para sair';

  @override
  String get tabEdgeSwipeLabel => 'Gesto de deslizar entre abas';

  @override
  String get tabSwipeBetweenTabsTitle => 'Deslizar entre abas';

  @override
  String get tabSwipeBetweenTabsOnDesc =>
      'Deslize para o lado em uma pasta para ir à aba seguinte ou anterior.';

  @override
  String get tabSwipeBetweenTabsOffDesc =>
      'As abas só mudam pela barra de abas. Os dois gestos abaixo passam a funcionar em qualquer lugar da tela.';

  @override
  String get tabSwipeRightOnFirstTab =>
      'Deslizar para a direita na primeira aba';

  @override
  String get tabSwipeRightAnywhere =>
      'Deslizar para a direita em qualquer lugar';

  @override
  String get tabSwipeLeftOnLastTab => 'Deslizar para a esquerda na última aba';

  @override
  String get tabSwipeLeftAnywhere =>
      'Deslizar para a esquerda em qualquer lugar';

  @override
  String get tabSwipeActionNewTab => 'Abrir uma nova aba';

  @override
  String get tabSwipeActionOpenDrawer => 'Abrir o menu lateral';

  @override
  String get hideSidebarTooltip => 'Ocultar menu lateral';

  @override
  String get showSidebarTooltip => 'Mostrar menu lateral';

  @override
  String get tabSwipeActionLoopFirst => 'Voltar em loop à primeira aba';

  @override
  String get tabSwipeActionLoopLast => 'Ir em loop à última aba';

  @override
  String get tabSwipeActionNothing => 'Não fazer nada';

  @override
  String get tabSwipeRightNothingDesc =>
      'O menu lateral continua abrindo pela borda esquerda da tela e pelo botão de menu.';

  @override
  String get tabSwipeRightLoopDesc =>
      'O menu lateral abre pela borda esquerda da tela ou pelo botão de menu. Com uma única aba, este gesto o abre no lugar.';

  @override
  String get tabSwipeNewTabsFromStripDesc =>
      'Novas abas continuam abrindo pela barra de abas.';

  @override
  String get tabSwipePreviewFirstTab => 'Primeira aba';

  @override
  String get tabSwipePreviewLastTab => 'Última aba';

  @override
  String get appBarAtBottomLabel => 'Mostrar barra superior embaixo';

  @override
  String get appBarAtBottomDesc =>
      'Move a barra superior do alto da tela para a parte de baixo, onde o polegar alcança com mais facilidade.';

  @override
  String get sectionNavigation => 'Navegação';

  @override
  String get predictiveBackAnimationsLabel => 'Animações de Voltar preditivo';

  @override
  String get predictiveBackAnimationsDesc =>
      'Mostra visualizações interativas e animações ao navegar para trás.';

  @override
  String get selectByIconLabel => 'Selecionar tocando no ícone';

  @override
  String get selectByIconDesc =>
      'Na visualização em lista, tocar no ícone de um arquivo ou pasta o seleciona. Desativado, tocar no ícone não faz nada.';

  @override
  String get doubleClickToOpenLabel => 'Clique duplo para abrir';

  @override
  String get doubleClickToOpenDesc =>
      'Um clique seleciona um item e um clique duplo o abre, como em um gerenciador de arquivos de desktop. Se desativado, um único toque ou clique o abre.';

  @override
  String get showFileExtensionsLabel => 'Mostrar extensões de arquivo';

  @override
  String get showFileExtensionsDesc =>
      'Mostra a extensão no final dos nomes de arquivo. Durante a pesquisa, as extensões são sempre mostradas.';

  @override
  String get itemActionsMenuTitle => 'Ações do item';

  @override
  String get itemActionsQuickRowHeader => 'Linha de ações rápidas';

  @override
  String get itemActionsMenuListHeader => 'Lista do menu';

  @override
  String get itemActionsMoveToQuickRow => 'Mover para a linha de ações rápidas';

  @override
  String get itemActionsMoveToMenuList => 'Mover para a lista do menu';

  @override
  String get skinEditStarted =>
      'O editor de skins está ativo. Use os botões flutuantes em qualquer tela para escolher uma cor e alterá-la.';

  @override
  String get skinEditSaved => 'Skin salva';

  @override
  String get skinEditPickTooltip => 'Escolher um elemento para recolorir';

  @override
  String get skinEditPickStopTooltip =>
      'Parar de escolher e usar o app normalmente';

  @override
  String get skinEditDoneTooltip => 'Salvar e fechar o editor de skins';

  @override
  String get skinEditHint =>
      'Toque em qualquer elemento para mudar sua cor. Toque no conta-gotas novamente para usar o app normalmente.';

  @override
  String get skinEditLayersTitle => 'Cores neste ponto';

  @override
  String get skinEditAlsoUsedBy => 'A mesma cor também é usada por';

  @override
  String get skinEditClosest =>
      'Não há correspondência exata para esta cor; esta é a cor da skin mais próxima.';

  @override
  String get skinEditNoMatch =>
      'Este ponto não usa diretamente uma cor da skin. Escolha uma cor na lista.';

  @override
  String get skinEditAllColors => 'Todas as cores';

  @override
  String get skinEditBackToEditor => 'Voltar ao editor de cores';

  @override
  String get skinEditStatusInherited => 'Herdada';

  @override
  String get skinEditReset => 'Redefinir';

  @override
  String get skinEditMoreOptions => 'Todas as cores e opções';

  @override
  String get skinEditCollapse => 'Recolher painel';

  @override
  String get skinEditExpand => 'Expandir painel';

  @override
  String skinEditPageColors(String page) {
    return 'Cores de $page';
  }

  @override
  String get skinEditDockTop => 'Mover painel para cima';

  @override
  String get skinEditDockBottom => 'Mover painel para baixo';

  @override
  String get skinEditEditorIndependent =>
      'O editor de texto usa cores próprias, então as alterações não aparecerão nele até que siga a skin do app.';

  @override
  String get cameraKeepShootingTooltip =>
      'Continuar capturando após cada disparo';

  @override
  String get cameraSegmentLengthOff => 'Desativado';

  @override
  String cameraSegmentLengthMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get cameraSegmentLengthTooltip =>
      'Dividir a gravação em partes salvas continuamente';

  @override
  String get cameraFrameRateAuto => 'Automático';

  @override
  String get cameraSegmentSpaceMessage =>
      'Espaço insuficiente no cofre. A gravação foi interrompida; a parte que não pôde ser salva é mantida para revisão.';

  @override
  String get audioSegmentedStopTitle => 'Parar gravação?';

  @override
  String get audioSegmentedStopMessage =>
      'As partes gravadas até agora já estão salvas no cofre. Parar agora e salvar o restante?';

  @override
  String get audioSegmentedStopAction => 'Parar e salvar';

  @override
  String get audioUnsavedPartsTitle => 'Algumas partes não foram salvas';

  @override
  String audioUnsavedPartsMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count partes gravadas não puderam ser salvas.',
      one: '1 parte gravada não pôde ser salva.',
    );
    return '$_temp0 Libere espaço e tente novamente, ou descarte-as.';
  }

  @override
  String get segmentRetrySave => 'Tentar novamente';

  @override
  String get imageEditorActionAuto => 'Automático';

  @override
  String get imageEditorActionFlip => 'Virar';

  @override
  String get imageEditorActionRotate => 'Girar';

  @override
  String get imageEditorActionColor => 'Cor';

  @override
  String get imageEditorActionOpacity => 'Opacidade';

  @override
  String get imageEditorActionStyle => 'Estilo';

  @override
  String get imageEditorExportSave => 'Exportar / Salvar';

  @override
  String get imageEditorRevertOriginal => 'Reverter para o original';

  @override
  String get imageEditorTuneImageToolLabel => 'Ajustar imagem';

  @override
  String get imageEditorLooksToolLabel => 'Estilos';

  @override
  String get imageEditorLookCurrent => 'Atual';

  @override
  String get imageEditorLookPortrait => 'Retrato';

  @override
  String get imageEditorLookDramatic => 'Dramático';

  @override
  String get imageEditorLookVintage => 'Vintage';

  @override
  String get imageEditorTuneAmbiance => 'Ambiência';

  @override
  String get imageEditorTuneWarmth => 'Calor';

  @override
  String get imageEditorTuneShadows => 'Sombras';

  @override
  String get imageEditorCropAspectDin => 'DIN';

  @override
  String get imageEditorAngle => 'Ângulo';

  @override
  String get imageEditorTextPlaceholder =>
      'TOQUE DUAS VEZES PARA ALTERAR O TEXTO';

  @override
  String imageEditorPhotoLabel(int index) {
    return 'Foto $index';
  }

  @override
  String get cameraPauseRecordingTooltip => 'Pausar gravação';

  @override
  String get cameraResumeRecordingTooltip => 'Retomar gravação';

  @override
  String get cameraSnapshotTooltip => 'Tirar uma foto durante a gravação';

  @override
  String get cameraPauseFailedMessage =>
      'Não foi possível pausar ou retomar a gravação';

  @override
  String get floatingPlayerTitle => 'Reprodutor de vídeo flutuante';

  @override
  String get floatingPlayerSubtitle =>
      'Ao fechar o reprodutor, o vídeo continua numa janela pequena que pode mover.';

  @override
  String get keepScreenOnPlaybackTitle =>
      'Manter a tela ligada durante a reprodução';

  @override
  String get keepScreenOnImagesTitle => 'Manter a tela ligada para imagens';

  @override
  String get keepScreenOnImagesIdleTitle => 'Parar após este tempo sem toque';

  @override
  String get keepScreenOnImagesIdleNeverSubtitle =>
      'A tela fica ligada enquanto uma imagem estiver aberta, então um bloqueio que espera a tela desligar não será acionado';

  @override
  String get floatingPlayerExpandTooltip => 'Expandir';

  @override
  String get floatingPlayerAudioOnly => 'Somente áudio';

  @override
  String get masterLockTitle => 'Bloqueio Mestre';

  @override
  String get masterLockInactiveSubtitle =>
      'Exigir uma senha, PIN ou padrão para abrir o app';

  @override
  String get masterLockChooseTitle => 'Escolha como bloquear o app';

  @override
  String get masterLockBackupTitle => 'Adicione um desbloqueio de backup';

  @override
  String get masterLockBackupMessage =>
      'O desbloqueio biométrico precisa de uma senha, PIN ou padrão como alternativa. Configure um também.';

  @override
  String get masterCredentialPassword => 'Senha';

  @override
  String get masterCredentialPattern => 'Padrão';

  @override
  String get masterCredentialSet => 'Configurado';

  @override
  String get masterCredentialNotSet => 'Não configurado';

  @override
  String get duressMasterLockRequired =>
      'Um Bloqueio Mestre deve ser ativado na Segurança do App antes de configurar o desbloqueio por coação.';

  @override
  String get skinTokenGroupSurface => 'Superfícies';

  @override
  String get skinTokenGroupContent => 'Texto e ícones';

  @override
  String get skinTokenGroupBorder => 'Bordas';

  @override
  String get skinTokenGroupChrome => 'Barra superior';

  @override
  String get skinTokenGroupAction => 'Botões';

  @override
  String get skinTokenGroupControl => 'Interruptores e controles deslizantes';

  @override
  String get skinTokenGroupChoice => 'Chips e segmentos';

  @override
  String get skinTokenGroupSelection => 'Itens selecionados';

  @override
  String get skinTokenGroupOverlay => 'Menus, diálogos e painéis';

  @override
  String get skinTokenGroupFloating => 'Elementos flutuantes';

  @override
  String get skinTokenSurfacePage => 'Fundo da página';

  @override
  String get skinTokenSurfaceCard => 'Cartões e linhas';

  @override
  String get skinTokenSurfaceCardActive => 'Cartão ativo';

  @override
  String get skinTokenSurfaceTile => 'Blocos e miniaturas';

  @override
  String get skinTokenSurfaceField => 'Campos de entrada';

  @override
  String get skinTokenContentPrimary => 'Texto principal';

  @override
  String get skinTokenContentSecondary => 'Texto secundário';

  @override
  String get skinTokenContentIcon => 'Ícones';

  @override
  String get skinTokenBorderDivider => 'Divisores';

  @override
  String get skinTokenBorderOutline => 'Contornos';

  @override
  String get skinTokenBorderFocus => 'Anel de foco';

  @override
  String get skinTokenChromeOnTopBar => 'Texto e ícones da barra superior';

  @override
  String get skinTokenActionPrimary => 'Botões preenchidos';

  @override
  String get skinTokenActionOnPrimary => 'Rótulo do botão preenchido';

  @override
  String get skinTokenActionTonal => 'Botões elevados';

  @override
  String get skinTokenActionOnTonal => 'Rótulo do botão elevado';

  @override
  String get skinTokenActionText => 'Botões de texto e com contorno';

  @override
  String get skinTokenControlActive => 'Controle ativado';

  @override
  String get skinTokenControlOnActive => 'Cursor do interruptor e marcação';

  @override
  String get skinTokenControlTrack => 'Trilho de controle';

  @override
  String get skinTokenControlInactive => 'Controle desativado';

  @override
  String get skinTokenChoiceBackground => 'Chip';

  @override
  String get skinTokenChoiceSelected => 'Chip selecionado';

  @override
  String get skinTokenChoiceOnSelected => 'Rótulo do chip selecionado';

  @override
  String get skinTokenChoiceBorder => 'Borda do chip';

  @override
  String get skinTokenSelectionFill => 'Linha selecionada';

  @override
  String get skinTokenSelectionOn => 'Texto e ícones da linha selecionada';

  @override
  String get skinTokenOverlayMenu => 'Menus';

  @override
  String get skinTokenOverlayOnMenu => 'Texto do menu';

  @override
  String get skinTokenOverlayDialog => 'Diálogos';

  @override
  String get skinTokenOverlayOnDialog => 'Título do diálogo';

  @override
  String get skinTokenOverlaySheet => 'Painéis inferiores';

  @override
  String get skinTokenOverlayOnSheet => 'Texto do painel inferior';

  @override
  String get skinTokenOverlayScrim => 'Escurecimento atrás de diálogos';

  @override
  String get skinTokenFloatingFab => 'Botão redondo de adicionar';

  @override
  String get skinTokenFloatingOnFab => 'Ícone do botão redondo de adicionar';

  @override
  String get skinTokenFloatingToast => 'Pílula de mensagem';

  @override
  String get skinTokenFloatingOnToast => 'Texto da pílula de mensagem';

  @override
  String get skinTokenFloatingTooltip => 'Dicas de ferramentas';

  @override
  String get skinTokenFloatingOnTooltip => 'Texto da dica de ferramenta';

  @override
  String get skinTokenGroupAccent => 'Cores de destaque';

  @override
  String get skinTokenGroupStatus => 'Status e erros';

  @override
  String get skinTokenSurfacePanel => 'Painéis';

  @override
  String get skinTokenChromeBar => 'Barras e abas';

  @override
  String get skinTokenAccentPrimary => 'Destaque';

  @override
  String get skinTokenAccentSecondary => 'Destaque secundário';

  @override
  String get skinTokenAccentTertiary => 'Destaque terciário';

  @override
  String get skinTokenAccentTertiaryContainer =>
      'Preenchimento de destaque terciário';

  @override
  String get skinTokenAccentOnTertiaryContainer =>
      'Texto do preenchimento de destaque terciário';

  @override
  String get skinTokenStatusDanger => 'Erros e exclusão';

  @override
  String get skinTokenStatusOnDanger => 'Texto na cor de erro';

  @override
  String get skinTokenStatusDangerContainer =>
      'Preenchimento de mensagem de erro';

  @override
  String get skinTokenStatusOnDangerContainer => 'Texto da mensagem de erro';

  @override
  String get skinTokenStatusInfo => 'Preenchimento de mensagem informativa';

  @override
  String get skinTokenStatusOnInfo => 'Texto da mensagem informativa';

  @override
  String get bookReaderOpenFailed => 'Não foi possível abrir este livro';

  @override
  String get comicNoPages => 'Nenhuma imagem encontrada neste quadrinho';

  @override
  String get comicPageLoadFailed => 'Não foi possível carregar esta página';

  @override
  String get comicReadingDirectionRtl => 'Leitura da direita para a esquerda';

  @override
  String get comicReadingDirectionLtr => 'Leitura da esquerda para a direita';

  @override
  String get epubTextSize => 'Tamanho do texto';

  @override
  String get epubThemeOriginal => 'Original';

  @override
  String epubChapterFallbackTitle(int number) {
    return 'Capítulo $number';
  }

  @override
  String get bookReaderSettingsTitle => 'Configurações do leitor';

  @override
  String get bookReaderTextSection => 'Texto';

  @override
  String get bookReaderReadingModeTitle => 'Modo de leitura';

  @override
  String get bookReaderPageFlippingLabel => 'Virar páginas';

  @override
  String get bookReaderColorModeLabel => 'Modo de cor';

  @override
  String get bookReaderTextDirectionLabel => 'Direção do texto';

  @override
  String get bookReaderTwoPageLandscapeLabel => 'Duas páginas na horizontal';

  @override
  String get bookReaderPageMarginsLabel => 'Margens da página';

  @override
  String get bookReaderFontFaceLabel => 'Fonte';

  @override
  String get bookReaderFontPublisherDefault => 'Padrão da editora';

  @override
  String get bookReaderFontSerif => 'Serifada';

  @override
  String get bookReaderFontSansSerif => 'Sem serifa';

  @override
  String get bookReaderFontMonospace => 'Monoespaçada';

  @override
  String get bookReaderFontWeightLabel => 'Espessura da fonte';

  @override
  String get bookReaderLineSpacingLabel => 'Espaçamento entre linhas';

  @override
  String get bookReaderTextAlignmentLabel => 'Alinhamento do texto';

  @override
  String get bookReaderTextAlignLeft => 'Esquerda';

  @override
  String get bookReaderTextAlignJustified => 'Justificado';

  @override
  String get bookReaderTextAlignCenter => 'Centralizado';

  @override
  String get bookReaderTextAlignRight => 'Direita';

  @override
  String get comicReaderModeSinglePage => 'Página única';

  @override
  String get comicReaderModeTwoPageSpread => 'Duas páginas';

  @override
  String get vaultSyncBrowseAllButton => 'Explorar todos os itens';

  @override
  String get vaultSyncExplorerTitle => 'Explorar os dois armazenamentos';

  @override
  String get vaultSyncExplorerEmptyTitle => 'Nada para mostrar';

  @override
  String get vaultSyncExplorerEmptyMessage =>
      'Nenhum item desta pasta corresponde a este filtro.';

  @override
  String get vaultSyncExplorerLoadFailedTitle =>
      'Não foi possível ler esta pasta';

  @override
  String get vaultSyncExplorerLoadFailedMessage =>
      'Um dos dois armazenamentos não pôde ser listado. Verifique se ambos estão desbloqueados e conectados e tente novamente.';

  @override
  String get vaultSyncFilterAll => 'Todos';

  @override
  String get vaultSyncFilterDifferences => 'Diferenças';

  @override
  String get vaultSyncFilterNewer => 'Cópia mais recente';

  @override
  String get vaultSyncFilterConflicts => 'Requer revisão';

  @override
  String get vaultSyncFilterDeletions => 'Exclusões';

  @override
  String get vaultSyncFilterNoMatchesMessage =>
      'Nenhum item corresponde a este filtro.';

  @override
  String get vaultSyncSortTooltip => 'Ordenar';

  @override
  String get vaultSyncSortPath => 'Caminho';

  @override
  String get vaultSyncSortSize => 'Maiores primeiro';

  @override
  String get vaultSyncSortModified => 'Mais recentes primeiro';

  @override
  String get vaultSyncSortStatus => 'Status';

  @override
  String get vaultSyncStatusInSync => 'Sincronizado';

  @override
  String get vaultSyncStatusFolder => 'Pasta';

  @override
  String vaultSyncDeletionsQueuedLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count exclusões',
      one: '1 exclusão',
    );
    return '$_temp0';
  }

  @override
  String vaultSyncConfirmDeletionsMessage(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Excluir $count itens permanentemente? Não pode ser desfeito.',
      one: 'Excluir 1 item permanentemente? Não pode ser desfeito.',
    );
    return '$_temp0';
  }

  @override
  String get vaultSyncResultsStaleMessage =>
      'Os resultados podem estar desatualizados após excluir. Compare novamente para atualizar.';

  @override
  String vaultSyncSelectedCount(num count) {
    return '$count selecionados';
  }

  @override
  String vaultSyncOpenCopyAction(String side) {
    return 'Abrir cópia em $side';
  }

  @override
  String get vaultSyncOpenFolderAction => 'Abrir pasta';

  @override
  String get vaultSyncShowInFolderAction => 'Mostrar na pasta';

  @override
  String get vaultSyncDeleteFromBothAction => 'Excluir dos dois armazenamentos';

  @override
  String vaultSyncDeleteBothSidesLabel(String left, String right) {
    return '$left e $right';
  }

  @override
  String vaultSyncDeleteConfirmMessage(String where) {
    return 'Exclui permanentemente estes itens de $where, incluindo o conteúdo das pastas. Não pode ser desfeito.';
  }

  @override
  String vaultSyncDeleteDoneMessage(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens excluídos',
      one: '1 item excluído',
    );
    return '$_temp0';
  }

  @override
  String vaultSyncDeletePartialMessage(int deleted, int failed) {
    return '$deleted excluídos, mas $failed não puderam ser excluídos';
  }

  @override
  String get vaultSyncCopyDoneMessage => 'Copiado';

  @override
  String get vaultSyncCopyFailedMessage =>
      'Alguns itens não puderam ser copiados. Veja a lista de transferências para detalhes.';

  @override
  String vaultSyncOpenFailedMessage(String name) {
    return 'Não foi possível abrir $name';
  }

  @override
  String get vaultSyncDetailsNotOnThisSide => 'Não está neste armazenamento';

  @override
  String get vaultSyncDetailsFolder => 'Pasta';

  @override
  String vaultSyncStatusNewerIn(String storage) {
    return 'Mais recente em $storage';
  }

  @override
  String vaultSyncBadgeOnlyIn(int count, String storage) {
    return '$count somente em $storage';
  }

  @override
  String vaultSyncBadgeNewerIn(int count, String storage) {
    return '$count mais recentes em $storage';
  }

  @override
  String vaultSyncFolderOnlyInDetail(String storage) {
    return 'Pasta — somente em $storage';
  }

  @override
  String get vaultSyncDirectionOneWay => 'Cópia unidirecional';

  @override
  String get vaultSyncDirectionOneWaySubtitle =>
      'Copia arquivos novos e atualizados na direção indicada; a origem não é alterada.';

  @override
  String get vaultSyncDirectionMirror => 'Sincronização espelhada';

  @override
  String get vaultSyncDirectionMirrorSubtitle =>
      'Substitui o destino por uma cópia exata; itens que só existem no destino são excluídos.';

  @override
  String vaultSyncActionCopyTo(String storage) {
    return 'Copiar → $storage';
  }

  @override
  String vaultSyncCopyNowToAction(String storage) {
    return 'Copiar para $storage agora';
  }

  @override
  String vaultSyncDeleteFromAction(String storage) {
    return 'Excluir de $storage';
  }

  @override
  String vaultSyncPlanDeleteFrom(String storage) {
    return 'Excluir de $storage ao sincronizar';
  }

  @override
  String vaultSyncFilterOnlyIn(String storage) {
    return 'Somente em $storage';
  }

  @override
  String get vaultSyncChooseFirstStorage => 'Escolha o primeiro armazenamento';

  @override
  String get vaultSyncChooseSecondStorage => 'Escolha o segundo armazenamento';

  @override
  String get vaultSyncChangeButton => 'Alterar';

  @override
  String get vaultSyncChooseButton => 'Escolher';

  @override
  String get vaultSyncChooseStorageTitle => 'Escolha um armazenamento';

  @override
  String get vaultSyncChooseStorageHint =>
      'Escolha primeiro um armazenamento e depois a pasta dentro dele para comparar.';

  @override
  String get vaultSyncCurrentStorageBadge => 'Atual';

  @override
  String vaultSyncPickFolderTitle(String storage) {
    return 'Pasta em $storage';
  }

  @override
  String get vaultSyncDirectionSectionTitle => 'Direção';

  @override
  String get vaultSyncDirectionMirrorWarning => 'Exclui arquivos';

  @override
  String get vaultSyncDirectionSourceLabel => 'Origem';

  @override
  String get vaultSyncDirectionTargetLabel => 'Destino';

  @override
  String get vaultSyncDirectionSwapButton => 'Inverter';

  @override
  String get vaultSyncDirectionRecommendedLabel => 'Recomendado';

  @override
  String get categoriesSectionTitle => 'Categorias';

  @override
  String get categoryShortcutsTitle => 'Atalhos de categoria';

  @override
  String get categoryShortcutsEnable => 'Mostrar atalhos de categoria';

  @override
  String get categoryShortcutsEnableSubtitle =>
      'Imagens, vídeos, áudios e documentos de todos os armazenamentos, no menu lateral';

  @override
  String get categoryShortcutsRestore => 'Restaurar atalhos padrão';

  @override
  String get categorySourceAll => 'Todos os armazenamentos';

  @override
  String get categorySourceTooltip => 'Escolher origem';

  @override
  String get categoryFolderStructure => 'Exibir estrutura original de pastas';

  @override
  String categoryScanning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Verificando… $count pastas verificadas',
      one: 'Verificando… 1 pasta verificada',
    );
    return '$_temp0';
  }

  @override
  String get categoryEmpty => 'Nada encontrado nesta categoria';

  @override
  String get categoryNoVaultsUnlocked => 'Nenhum cofre está desbloqueado';

  @override
  String get categoryScanLimitReached =>
      'Os resultados podem estar incompletos — a verificação atingiu seu limite.';

  @override
  String get categoryShareOneSource =>
      'Escolha arquivos de apenas um armazenamento por vez para compartilhá-los.';

  @override
  String categoryClipboardReady(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count arquivos prontos para colar',
      one: '1 arquivo pronto para colar',
    );
    return '$_temp0 — abra uma pasta para colar';
  }

  @override
  String get categoryIndexInVaultsTitle =>
      'Manter índice de categorias nos cofres';

  @override
  String get categoryIndexInVaultsSubtitle =>
      'Salvo criptografado na pasta de configuração de cada cofre ao abrir uma categoria, para que os arquivos apareçam na hora da próxima vez. Nada é salvo no celular.';

  @override
  String get categoryIndexClear => 'Limpar índices de categoria';

  @override
  String get categoryIndexClearSubtitle =>
      'Remove o índice de cada cofre desbloqueado';

  @override
  String get categoryIndexCleared => 'Índices de categoria limpos';

  @override
  String get lockFlushRefusedTitle => 'Não foi possível gravar no dispositivo';

  @override
  String lockFlushRefusedMessage(String name) {
    return '$name não foi bloqueado porque o dispositivo não aceitou as últimas alterações. Elas ainda estão aguardando no app. Verifique a conexão e tente novamente, ou bloqueie mesmo assim e descarte-as.';
  }

  @override
  String get lockAnywayButton => 'Bloquear mesmo assim';

  @override
  String vaultListingHiddenEntryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entradas não são exibidas',
      one: '1 entrada não é exibida',
      zero: 'Nenhuma entrada é exibida',
    );
    return '$_temp0';
  }

  @override
  String get vaultListingDetails => 'Detalhes';

  @override
  String get vaultListingSymbolicLinksTitle => 'Atalhos';

  @override
  String get vaultListingSymbolicLinksNote =>
      'Atalhos abrem o destino ao serem tocados. Destinos relativos ficam dentro deste cofre; destinos absolutos ou quebrados não podem ser abertos.';

  @override
  String get vaultListingHiddenEntriesTitle => 'Entradas não exibidas';

  @override
  String get vaultListingHiddenEntriesBody =>
      'Estas entradas existem no cofre, mas não puderam ser listadas. Isso costuma acontecer quando um app de sincronização cria cópias em conflito (por exemplo, \"name (1)\") ou quando um envio ainda não terminou. O Cryptomator em um computador pode resolver cópias em conflito. Nada foi alterado nem excluído aqui.';

  @override
  String get vaultListingTargetUnreadable => '(destino ilegível)';

  @override
  String get vaultListingLinkTargetCopied => 'Destino do link copiado';

  @override
  String get galleryFilterTooltip => 'Filtrar';

  @override
  String get galleryFilterMenuOpen => 'Filtrar…';

  @override
  String get galleryFilterClearAll => 'Limpar filtros';

  @override
  String get galleryFilterClear => 'Limpar';

  @override
  String get galleryFilterMatchAny => 'Qualquer';

  @override
  String get galleryFilterMatchAll => 'Todas';

  @override
  String get galleryFoldersMenu => 'Pastas da galeria';

  @override
  String get galleryFoldersHint =>
      'Escolha quais pastas a galeria verifica (subpastas incluídas). Sem nenhuma escolhida, todo o armazenamento é verificado.';

  @override
  String galleryFilterShownOfTotal(int shown, int total) {
    return '$shown de $total exibidos';
  }

  @override
  String galleryFilterTotal(int count) {
    return 'Total: $count';
  }

  @override
  String galleryFilterIndexing(int done, int total) {
    return 'Lendo detalhes das fotos: $done de $total. Tags, locais e câmeras aparecem à medida que avança.';
  }

  @override
  String get galleryFilterSearchHint =>
      'Pesquisar tags, locais, câmeras, pastas…';

  @override
  String get galleryFilterTapHint =>
      'Toque para mostrar só isso; mantenha pressionado para ocultar.';

  @override
  String get galleryFilterGroupBy => 'Agrupar por';

  @override
  String galleryFilterShowAll(int count) {
    return 'Todos ($count)';
  }

  @override
  String get galleryFilterShowFewer => 'Menos';

  @override
  String get galleryGroupNone => 'Nenhum';

  @override
  String get galleryGroupDay => 'Dia';

  @override
  String get galleryGroupMonth => 'Mês';

  @override
  String get galleryGroupYear => 'Ano';

  @override
  String get galleryGroupFolder => 'Pasta';

  @override
  String get galleryGroupType => 'Tipo';

  @override
  String get galleryGroupPlace => 'Local';

  @override
  String get galleryGroupCamera => 'Câmera';

  @override
  String get galleryFilterSectionType => 'Tipo';

  @override
  String get galleryFilterSectionTags => 'Tags';

  @override
  String get galleryFilterSectionPlaces => 'Locais';

  @override
  String get galleryFilterSectionCameras => 'Câmeras';

  @override
  String get galleryFilterSectionRating => 'Avaliação';

  @override
  String get galleryFilterSectionSize => 'Tamanho do arquivo';

  @override
  String get galleryFilterSectionFolders => 'Pastas';

  @override
  String get galleryFilterSectionMissing => 'Ausentes';

  @override
  String get galleryTypePhotos => 'Fotos';

  @override
  String get galleryTypeVideos => 'Vídeos';

  @override
  String get galleryTypeAnimated => 'Animados';

  @override
  String get galleryOrientationLandscape => 'Paisagem';

  @override
  String get galleryOrientationPortrait => 'Retrato';

  @override
  String get galleryOrientationSquare => 'Quadrada';

  @override
  String get gallerySizeSmall => 'Menos de 1 MB';

  @override
  String get gallerySizeMedium => '1 – 10 MB';

  @override
  String get gallerySizeLarge => 'Mais de 10 MB';

  @override
  String get galleryMissingLocation => 'Sem local';

  @override
  String get galleryMissingTags => 'Sem tags';

  @override
  String get galleryMissingCamera => 'Sem dados da câmera';

  @override
  String get galleryMissingDateTaken => 'Sem data de captura';

  @override
  String galleryPlaceHintCity(int km) {
    return 'Cidade mais próxima, em até $km km';
  }

  @override
  String galleryPlaceHintCoordinates(int km) {
    return 'Nenhuma cidade em até $km km: agrupado por coordenadas';
  }

  @override
  String get cryptomatorBackupKeyFilesTitle =>
      'Fazer backup dos arquivos de chave ao desbloquear';

  @override
  String get cryptomatorBackupKeyFilesSubtitle =>
      'Mantém uma cópia de masterkey.cryptomator e vault.cryptomator ao lado dos originais, como o Cryptomator no computador. Vale a partir do próximo desbloqueio. Sessões somente leitura nunca gravam.';

  @override
  String get cryptomatorUpgradeTitle => 'Atualizar o formato do cofre';

  @override
  String get cryptomatorUpgradeSubtitle =>
      'Este cofre usa o formato 7, mais antigo.';

  @override
  String get cryptomatorUpgradeLockFirst => 'Bloqueie o cofre para atualizá-lo';

  @override
  String get cryptomatorUpgradeWarning =>
      'A atualização converte este cofre para o formato 8. Não é possível desfazê-la, e versões do Cryptomator anteriores à 1.6 não conseguirão mais abrir o cofre.\n\nUma cópia do arquivo de chave atual é mantida como masterkey.cryptomator.<id>.bkup. Se outro aplicativo sincroniza este cofre, deixe-o terminar a sincronização antes.';

  @override
  String get cryptomatorUpgradeConfirm => 'Entendo que não é possível desfazer';

  @override
  String get cryptomatorUpgradeAction => 'Atualizar';

  @override
  String get cryptomatorUpgradedMessage => 'Cofre atualizado para o formato 8';

  @override
  String get cryptomatorUpgradeUnlockedError => 'Bloqueie o cofre primeiro';

  @override
  String get cryptomatorConfigMissingWarning =>
      'vault.cryptomator está ausente. Se outro app sincroniza este cofre, aguarde o término e tente novamente. Não faça upgrade.';

  @override
  String get cryptomatorUpgradeFailedMessage =>
      'Não foi possível atualizar o cofre';

  @override
  String get newSymbolicLinkTitle => 'Novo link simbólico';

  @override
  String get symbolicLinkNameHint => 'Nome do link';

  @override
  String get symbolicLinkTargetHint => 'Aponta para';

  @override
  String get symbolicLinkTargetHelper =>
      'Armazenado como escrito. Destinos relativos são resolvidos dentro deste cofre ao abrir; destinos absolutos não são seguidos.';

  @override
  String get symbolicLinkTargetTooLong =>
      'O destino é longo demais (máximo de 32.767 bytes)';

  @override
  String get symbolicLinkTargetInvalid =>
      'O destino não pode conter um caractere nulo';

  @override
  String get symbolicLinkNameTaken =>
      'Já existe um arquivo, uma pasta ou um link com este nome';

  @override
  String get deleteSymbolicLinkTitle => 'Excluir o link simbólico?';

  @override
  String deleteSymbolicLinkMessage(String name) {
    return 'Excluir o link \"$name\"? Apenas o link é removido, não o destino dele.';
  }

  @override
  String get symbolicLinkRenameTitle => 'Renomear link simbólico';

  @override
  String get symbolicLinkBrowseTarget => 'Explorar cofre';

  @override
  String get symbolicLinkSelectTargetTitle => 'Escolher destino do atalho';

  @override
  String get symbolicLinkSelectThisFolder => 'Selecionar esta pasta';

  @override
  String get symbolicLinkPickerLoadError =>
      'Não foi possível carregar esta pasta';

  @override
  String get shortcutBadge => 'Atalho';

  @override
  String get emptyFolder => 'Esta pasta está vazia';

  @override
  String get symbolicLinkTargetHelperRelative =>
      'Use um caminho relativo dentro deste contêiner. O destino pode não existir; renomear ou excluir o link não o altera.';

  @override
  String get symbolicLinkTargetOutsideVault =>
      'O destino deve ser um caminho relativo que permaneça dentro deste contêiner.';

  @override
  String get symbolicLinkPickerUnresolvable =>
      'Não é possível criar um destino relativo a partir daqui. Digite o destino.';

  @override
  String get editMetadataAction => 'Editar metadados';

  @override
  String get editTagsAction => 'Editar etiquetas';

  @override
  String get editDateTimeAction => 'Editar data e hora';

  @override
  String get removeMetadataAction => 'Remover metadados';

  @override
  String get metadataFormatsNote =>
      'Tags, datas e remoções são gravadas em imagens JPEG, PNG e WebP, e as datas em HEIC. Outros arquivos recebem apenas uma nova data de modificação.';

  @override
  String get metadataReadOnlyMessage => 'Este cofre é somente leitura';

  @override
  String get tagsAddHint => 'Adicione etiquetas separadas por vírgulas';

  @override
  String get tagsNoneYet => 'Ainda sem etiquetas';

  @override
  String get dateModeSet => 'Definir';

  @override
  String get dateModeShift => 'Deslocar';

  @override
  String get dateModeFromModified => 'Da data de modificação';

  @override
  String get dateModeFromName => 'Do nome do arquivo';

  @override
  String get dateShiftLater => 'Mais tarde';

  @override
  String get dateShiftEarlier => 'Mais cedo';

  @override
  String get dateDaysLabel => 'Dias';

  @override
  String get dateHoursLabel => 'Horas';

  @override
  String get dateMinutesLabel => 'Minutos';

  @override
  String get dateAlsoSetModified =>
      'Definir também a data de modificação do arquivo';

  @override
  String dateFromNameMatches(int matched, int total) {
    return '$matched de $total nomes de arquivo contêm uma data';
  }

  @override
  String get stripExifLabel => 'Exif (câmera, data, local)';

  @override
  String get stripXmpLabel => 'XMP (etiquetas, avaliação, dados de edição)';

  @override
  String get stripIptcLabel => 'IPTC / Photoshop (legendas, créditos)';

  @override
  String get stripCommentsLabel => 'Comentários';

  @override
  String get stripIccLabel => 'Perfil de cor (pode alterar as cores)';

  @override
  String get stripKeepOrientationLabel => 'Manter a orientação';

  @override
  String get stripKeepOrientationDesc =>
      'Sem ela, fotos tiradas de lado podem aparecer giradas';

  @override
  String get stripWarning =>
      'Isto reescreve os arquivos e não pode ser desfeito.';

  @override
  String metadataProgress(int done, int total) {
    return 'Atualizando $done de $total';
  }

  @override
  String metadataResultUpdated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count arquivos atualizados',
      one: '1 arquivo atualizado',
    );
    return '$_temp0';
  }

  @override
  String get metadataResultUnchanged => 'Nada a alterar';

  @override
  String metadataResultSkipped(int count) {
    return '$count ignorados (não compatíveis)';
  }

  @override
  String metadataResultFailed(int count) {
    return '$count com falha';
  }

  @override
  String get showNoMediaFoldersLabel => 'Mostrar pastas .nomedia';

  @override
  String get showNoMediaFoldersDesc =>
      'Inclui pastas marcadas com .nomedia, que os apps de galeria normalmente ignoram';

  @override
  String get motionPhotoCopyNote =>
      'A cópia editada é uma imagem estática. O arquivo original, seus metadados EXIF e qualquer vídeo incorporado não mudam.';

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
      'Exclui os detalhes de fotos salvos. O índice é recriado enquanto você navega.';

  @override
  String get galleryMetadataIndexClearedMessage =>
      'Gallery metadata index cleared.';

  @override
  String get musicIndexClearAction => 'Clear saved music index';

  @override
  String get musicIndexClearConfirmTitle => 'Clear saved music index?';

  @override
  String get musicIndexClearConfirmMessage =>
      'Exclui os detalhes de faixas salvos. O Modo de música recria o índice na próxima vez que for aberto.';

  @override
  String get musicIndexClearedMessage => 'Music index cleared.';

  @override
  String get clearSavedIndexButton => 'Clear index';

  @override
  String get appIndexClearedUnlockMessage =>
      'Cópia no armazenamento do app apagada. Abra o cofre com acesso de gravação para apagar a cópia do índice dentro dele.';

  @override
  String get savedIndexClearFailedMessage =>
      'Could not clear all saved index data.';

  @override
  String get libraryStorageReadOnly =>
      'Vault is read-only; the music index is not saved.';

  @override
  String get clearLocalStorageThumbnailCacheMessage =>
      'Exclui as miniaturas em cache do Armazenamento local. Elas são recriadas ao navegar pelas mídias.';

  @override
  String vcToolsDetectedFormat(String format) {
    return 'Formato detetado: $format';
  }

  @override
  String get vcToolsUnencryptedDetected =>
      'Parece não estar encriptado; esta ferramenta requer um contentor encriptado';

  @override
  String get vcToolsAssumingVeraCrypt =>
      'Não detetado automaticamente; a assumir VeraCrypt';

  @override
  String get vcToolsManualFormat => 'Definir manualmente';

  @override
  String get vcToolsExpandInsufficientSpaceForSize =>
      'Espaço livre insuficiente no dispositivo para este tamanho.';

  @override
  String vcToolsNewSizePreview(String size) {
    return 'Novo tamanho: $size';
  }

  @override
  String vcToolsNewSizePreviewWithAdded(String size, String added) {
    return 'Novo tamanho: $size (+$added)';
  }

  @override
  String get vcToolsFileSize => 'Tamanho do ficheiro';

  @override
  String get vcToolsCurrentSize => 'Tamanho atual';

  @override
  String vcToolsFreeOnDevice(String size) {
    return 'Espaço livre no dispositivo: $size';
  }

  @override
  String get vcToolsSetExactTotalInstead =>
      'Definir antes o tamanho total exato';

  @override
  String get vcToolsBitLockerDiskImageSizeHint =>
      'Para uma imagem de disco (VHD/VHDX), introduza o novo tamanho total do disco virtual, não o tamanho do ficheiro.';

  @override
  String get vcToolsNewTotalSize => 'Novo tamanho total';

  @override
  String get vcToolsAddSize => 'Adicionar';

  @override
  String vcToolsQuickAddGiB(String amount) {
    return '+$amount GiB';
  }

  @override
  String get vcToolsDoubleSize => 'Duplicar';

  @override
  String get vcToolsSizeMustExceedCurrent =>
      'O novo tamanho tem de ser maior do que o tamanho atual.';

  @override
  String get vcToolsInsufficientFreeSpace =>
      'Espaço livre insuficiente no dispositivo.';

  @override
  String get vcToolsContainerSectionHeader => 'Contentor';

  @override
  String get vcToolsCredentialsSectionHeader => 'Credenciais';

  @override
  String get vcToolsVolumeOptionsSectionHeader => 'Opções do volume';

  @override
  String get vcToolsDetectingFormat => 'A detetar…';

  @override
  String get indexesAndThumbnailsTitle => 'Índices e miniaturas';

  @override
  String get resetFileManagerSettingsTitle =>
      'Redefinir as configurações do gerenciador de arquivos?';

  @override
  String get resetFileManagerSettingsMessage =>
      'Redefine todas as opções desta tela para o padrão, incluindo abas, layout, barra de ferramentas, grade, miniaturas, visualizador e tema. Arquivos, favoritos e escolhas por pasta não mudam.';

  @override
  String get dropImportOverlayLabel => 'Solte para importar para esta pasta';

  @override
  String dropImportSkippedItems(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens soltos não podem ser importados',
      one: '1 item solto não pode ser importado',
    );
    return '$_temp0';
  }

  @override
  String get dropVaultOverlayLabel =>
      'Solte um contêiner ou uma pasta de cofre para adicioná-lo';

  @override
  String get dropVaultUnsupported =>
      'Solte arquivos de contêiner ou apenas uma pasta de cofre.';

  @override
  String get pathFieldHint => 'Digite um caminho';

  @override
  String get editPathTooltip => 'Editar caminho';

  @override
  String get goToPathTooltip => 'Ir';

  @override
  String get pathOutsideStorage => 'Esse caminho está fora deste armazenamento';

  @override
  String pathNotFound(String path) {
    return 'Caminho não encontrado: $path';
  }

  @override
  String get browserTabOpenInNewWindow => 'Abrir em nova janela';

  @override
  String get storageLocationLabel => 'Local de armazenamento';

  @override
  String get storageLocationPicked => 'Escolher local';

  @override
  String get storageLocationAppStorage => 'Armazenamento do app';

  @override
  String get appStorageCreateNote =>
      'Fica no armazenamento privado do app, que só ele acessa. Desinstalar o app ou limpar seus dados o exclui, então faça backup de tudo que for importante.';

  @override
  String get vaultNameLabel => 'Nome do cofre';

  @override
  String get vaultNameRequired => 'O nome do cofre é obrigatório';

  @override
  String get moveToAppStorageTile => 'Mover para o armazenamento do app';

  @override
  String get moveToAppStorageSubtitle =>
      'Mantenha este cofre dentro do armazenamento privado do app';

  @override
  String get moveOutOfAppStorageTile => 'Tirar do armazenamento do app';

  @override
  String get moveOutOfAppStorageSubtitle =>
      'Salve este cofre em um local que você escolher';

  @override
  String get relocateSaveChangesFirst =>
      'Salve ou descarte suas alterações antes de mover o cofre.';

  @override
  String get relocateToAppStorageTitle => 'Mover para o armazenamento do app?';

  @override
  String get relocateToAppStorageBody =>
      'O cofre é copiado para o armazenamento privado do app e verificado byte a byte primeiro. Sua senha salva e as configurações vão junto.';

  @override
  String get relocateFromAppStorageTitle => 'Tirar do armazenamento do app?';

  @override
  String get relocateFromAppStorageBody =>
      'Você escolhe onde salvar o cofre. Ele é copiado para lá e verificado byte a byte primeiro. Sua senha salva e as configurações vão junto.';

  @override
  String get appStorageRiskNote =>
      'Cofres no armazenamento do app são excluídos se você desinstalar o app, limpar seus dados ou executar a limpeza de emergência. Faça backup de tudo que for importante.';

  @override
  String get relocateDeleteOriginal =>
      'Excluir o original depois que a cópia for verificada';

  @override
  String get relocatePhaseCopying => 'Copiando e verificando o cofre…';

  @override
  String get relocatePhaseSwitching => 'Mudando para o novo local…';

  @override
  String get relocatePhaseFinishing => 'Finalizando…';

  @override
  String get relocatedToAppStorage =>
      'Cofre movido para o armazenamento do app.';

  @override
  String get relocatedFromAppStorage =>
      'Cofre retirado do armazenamento do app.';

  @override
  String get relocateNoteBiometricsDropped =>
      'Não foi possível transferir o desbloqueio biométrico. Desbloqueie com a senha e configure a biometria novamente.';

  @override
  String get relocateNoteAutomationReset =>
      'O acesso de automação deste cofre foi redefinido. Ative-o novamente nas configurações de automação dele.';

  @override
  String get relocateNoteOriginalLeftBehind =>
      'Não foi possível excluir o original, que continua no local antigo. Você mesmo pode excluí-lo.';

  @override
  String get relocateErrorUnlocked => 'Bloqueie o cofre antes de movê-lo.';

  @override
  String get relocateErrorUnsupported =>
      'Este tipo de cofre não pode ser movido.';

  @override
  String get relocateErrorSplit =>
      'Contêineres divididos não podem ser movidos. Una as partes primeiro.';

  @override
  String get relocateErrorNotVaultFolder =>
      'Esta pasta não contém o arquivo de configuração de um cofre.';

  @override
  String get relocateErrorVerifyFailed =>
      'A cópia não correspondia ao original e foi descartada. Nada mudou.';

  @override
  String get relocateErrorSwitchFailed =>
      'A cópia foi feita, mas o app não conseguiu passar a usá-la, então ela foi removida. Nada mudou.';

  @override
  String relocateErrorGeneric(String details) {
    return 'Não foi possível mover o cofre. $details';
  }

  @override
  String get deleteAppStorageVaultTitle => 'Excluir este cofre?';

  @override
  String deleteAppStorageVaultBody(String name) {
    return '\"$name\" está armazenado dentro do app, então removê-lo o exclui permanentemente. Não existe outra cópia, a menos que você tenha feito um backup.';
  }

  @override
  String get deleteAppStorageVaultMoveOut => 'Tirar do app em vez disso';

  @override
  String get deleteAppStorageVaultFailed => 'Não foi possível excluir o cofre.';

  @override
  String get dateModeToModified => 'Modificação a partir da data da captura';

  @override
  String get dateToModifiedNote =>
      'Define a data de modificação de cada arquivo como a data em que foi tirado. Arquivos sem essa data são ignorados. Os arquivos em si não são alterados.';

  @override
  String get dashboardColumnFree => 'Espaço livre';

  @override
  String get dashboardColumnUsage => 'Uso';

  @override
  String get newTabBehaviorLabel => 'Ao abrir uma nova aba';

  @override
  String get newTabBehaviorDuplicate => 'Duplicar a aba atual';

  @override
  String get newTabBehaviorDuplicateDesc =>
      'Abre uma cópia da aba em primeiro plano no mesmo local.';

  @override
  String get newTabBehaviorPrompt => 'Perguntar onde abrir';

  @override
  String get newTabBehaviorPromptDesc =>
      'Mostra uma lista de locais disponíveis para escolher.';

  @override
  String get newTabBehaviorSpecificStorage => 'Abrir um local específico';

  @override
  String get newTabBehaviorSpecificStorageDesc =>
      'Sempre abre o local escolhido abaixo. Se não for possível abri-lo, você será perguntado.';

  @override
  String get newTabStorageLabel => 'Local das novas abas';

  @override
  String get newTabStorageUnavailable => 'Local indisponível';

  @override
  String get containerOpenedReadOnlyNoWriteAccess =>
      'Aberto somente para leitura porque o Android concedeu apenas acesso de leitura a este arquivo.';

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
      'Alguns drives aparecem na lista, mas não podem ser abertos. Ler um disco diretamente exige root ou o grupo \"disk\" no Linux, ou direitos de administrador no Windows.';

  @override
  String get driveInUseLabel => 'Mounted by the system';

  @override
  String get driveSystemLabel => 'System drive';

  @override
  String fileOpWinPercentComplete(int percent) {
    return '$percent% concluído';
  }

  @override
  String fileOpWinFromTo(
    String verb,
    String items,
    String source,
    String destination,
  ) {
    return '$verb $items de $source para $destination';
  }

  @override
  String fileOpWinFrom(String verb, String items, String source) {
    return '$verb $items de $source';
  }

  @override
  String fileOpWinTo(String verb, String items, String destination) {
    return '$verb $items para $destination';
  }

  @override
  String fileOpWinSpeed(String speed) {
    return 'Velocidade: $speed/s';
  }

  @override
  String fileOpWinTimeRemaining(String time) {
    return 'Tempo restante: $time';
  }

  @override
  String fileOpWinItemsRemaining(int count, String size) {
    return 'Itens restantes: $count ($size)';
  }

  @override
  String fileOpWinItemsRemainingNoSize(int count) {
    return 'Itens restantes: $count';
  }

  @override
  String get drawerArrangeTitle => 'Organizar o menu lateral';

  @override
  String get drawerArrangeRestore => 'Restaurar ordem padrão';

  @override
  String get drawerArrangeSettingsSubtitle =>
      'Escolha a ordem de cofres, favoritos, armazenamento e categorias';

  @override
  String get backgroundRecordingVideoLabel => 'Gravando vídeo';

  @override
  String get backgroundRecordingAudioLabel => 'Gravando áudio';

  @override
  String get backgroundRecordingMinimizeTooltip =>
      'Continuar gravando em segundo plano';

  @override
  String get backgroundRecordingReturnLabel => 'Voltar ao gravador';

  @override
  String get backgroundRecordingBusyMessage =>
      'Já há uma gravação em andamento. Pare-a antes de iniciar outra.';

  @override
  String get homeTitle => 'Home';

  @override
  String get homeArrangeTitle => 'Personalizar início';

  @override
  String get homeArrangeSettingsSubtitle =>
      'Mostrar, ocultar e reordenar as seções da página inicial';

  @override
  String get homeArrangeRestore => 'Restaurar padrões';

  @override
  String get homeAllSectionsHiddenTitle => 'Nada exibido no início';

  @override
  String get homeAllSectionsHiddenMessage =>
      'Todas as seções estão ocultas. Personalize o início aqui ou mantenha Início pressionado no menu lateral.';

  @override
  String get homeBookmarksEmptyMessage => 'Nenhum favorito ainda';

  @override
  String get pdfViewerSecureSandboxFailed =>
      'Falha ao carregar o PDF na sandbox segura. Não é possível exibir o documento.';

  @override
  String get pdfViewerRendererCrashed =>
      'O renderizador de PDF parou inesperadamente ao processar este documento. O documento foi fechado para proteger o seu cofre.';

  @override
  String get quickCaptureSaveTargetTitle => 'Onde salvar isto?';

  @override
  String get quickCaptureSaveTargetVaultTitle => 'Cofre';

  @override
  String get quickCaptureSaveTargetVaultSubtitle =>
      'Desbloqueie um cofre e salve nele.';

  @override
  String get quickCaptureSaveTargetAppStorageTitle => 'Armazenamento do app';

  @override
  String get quickCaptureSaveTargetAppStorageSubtitle =>
      'Não precisa desbloquear. Permanece criptografado dentro do app até você movê-lo para um cofre.';

  @override
  String get quickCaptureSaveTargetDeviceTitle => 'Pasta do dispositivo';

  @override
  String quickCaptureSaveTargetDeviceSubtitle(String folder) {
    return 'Salvo como um arquivo comum, sem criptografia, em $folder. Outros apps e qualquer pessoa com o telefone na mão podem vê-lo.';
  }

  @override
  String get quickCaptureSaveTargetDeviceUnusable =>
      'A pasta escolhida não pode mais ser usada. Escolha-a novamente nas configurações de Captura Rápida.';

  @override
  String get quickCaptureSavedToAppStorageToast =>
      'Salvo no armazenamento do app. Mova para um cofre quando tiver tempo.';

  @override
  String quickCaptureSavedToDeviceToast(String folder) {
    return 'Salvo em $folder';
  }

  @override
  String get quickCaptureSaveWithoutUnlockSection => 'Salvar sem desbloquear';

  @override
  String get quickCaptureInboxToggleTitle => 'Oferecer armazenamento do app';

  @override
  String get quickCaptureInboxToggleSubtitle =>
      'Mantém as capturas criptografadas dentro do app até você ter tempo de movê-las para um cofre.';

  @override
  String get quickCaptureDeviceToggleTitle =>
      'Oferecer uma pasta do dispositivo';

  @override
  String get quickCaptureDeviceToggleSubtitle =>
      'Salva arquivos sem criptografia que outros apps podem ver. Apenas para capturas que você aceita deixar sem proteção.';

  @override
  String get quickCaptureDeviceFolderNotChosen => 'Nenhuma pasta escolhida';

  @override
  String get quickCaptureDeviceFolderUnusable =>
      'Indisponível. Escolha a pasta novamente.';

  @override
  String get quickCaptureInboxEntryTitle => 'Capturas em espera';

  @override
  String get quickCaptureInboxEntryEmpty => 'Nada em espera';

  @override
  String quickCaptureInboxEntryCount(int count) {
    return 'Aguardando mover para um cofre: $count';
  }

  @override
  String get captureInboxIntro =>
      'Estas foram salvas sem desbloquear um cofre. Permanecem criptografadas dentro do app até você movê-las para um cofre.';

  @override
  String get captureInboxEmpty => 'Nenhuma captura em espera.';

  @override
  String get captureInboxMoveAll => 'Mover tudo para um cofre';

  @override
  String get captureInboxMoveOne => 'Mover para um cofre';

  @override
  String get captureInboxPhoto => 'Foto';

  @override
  String get captureInboxUnreadableTitle => 'Não é possível abrir';

  @override
  String get captureInboxUnreadableHint =>
      'A chave dela não existe mais, então ela só pode ser excluída.';

  @override
  String get captureInboxDeleteTitle => 'Excluir esta captura?';

  @override
  String get captureInboxDeleteBody =>
      'Ela será apagada permanentemente. Isso não pode ser desfeito.';

  @override
  String captureInboxMovedToast(String vault) {
    return 'Movido para $vault';
  }

  @override
  String get captureInboxMoveFailed =>
      'Não foi possível mover todas as capturas. As restantes continuam aqui.';

  @override
  String get animatedThumbnailsLabel => 'Miniaturas animadas';

  @override
  String get animatedThumbnailsOffOption => 'Desativado';

  @override
  String get animatedThumbnailsGifsOption => 'GIFs';

  @override
  String get animatedThumbnailsGifsAndVideosOption => 'GIFs e vídeos';

  @override
  String get quickCaptureDefaultTargetTitle => 'Ao salvar';

  @override
  String get quickCaptureDefaultTargetAskTitle => 'Perguntar sempre';

  @override
  String get quickCaptureDefaultTargetLastTitle => 'Igual à última vez';

  @override
  String get quickCaptureDefaultTargetHint =>
      'Mantenha o botão ✓ pressionado para escolher outro lugar só para uma captura.';

  @override
  String get quickCaptureStashToggleTitle =>
      'Salvar no armazenamento do app logo após cada foto';

  @override
  String get quickCaptureStashToggleSubtitle =>
      'Sem revisão e sem perguntas: cada foto ou vídeo concluído é criptografado e guardado no armazenamento do app na hora, para você continuar fotografando. Requer o armazenamento do app.';

  @override
  String get quickCaptureStashSavedToast => 'Salvo no armazenamento do app';

  @override
  String get actionVerifyHash => 'Verificar hash';

  @override
  String get actionAnalyzeDirectory => 'Analisar pasta';

  @override
  String get fileOpDiskFullKept =>
      'Disco cheio — os arquivos já copiados foram mantidos. Libere espaço e depois retome.';

  @override
  String get fileOpDestinationFailing =>
      'O destino continua rejeitando gravações, por isso a transferência foi interrompida. Os arquivos já copiados foram mantidos.';

  @override
  String fileOpUnfinishedName(String name) {
    return '$name — não concluído';
  }

  @override
  String fileOpFilesDoneOfTotal(int done, int total) {
    return '$done de $total arquivos concluídos';
  }

  @override
  String get transferStopLock => 'Pausada quando o cofre foi bloqueado';

  @override
  String get transferStopProcessEnded =>
      'Interrompida quando o app foi fechado';

  @override
  String get transferResumeButton => 'Retomar';

  @override
  String get transferRetryFailedButton => 'Tentar novamente arquivos com falha';

  @override
  String transferUnlockToResume(String name) {
    return 'Desbloqueie $name para retomar';
  }

  @override
  String transferNamesHidden(String name) {
    return 'Os nomes dos arquivos ficam ocultos até $name ser desbloqueado';
  }

  @override
  String transferFilesSummary(int done, int failed, int pending) {
    return '$done concluídos · $failed com falha · $pending aguardando';
  }

  @override
  String get transferFileDone => 'Concluído';

  @override
  String get transferFileFailed => 'Falha';

  @override
  String get transferFilePending => 'Aguardando';

  @override
  String get transferFileRunning => 'Copiando';

  @override
  String get transferReasonSourceMissing => 'Original não encontrado';

  @override
  String get transferReasonUnreadableSource =>
      'Não foi possível ler o original';

  @override
  String get transferReasonCopyFailed => 'Não foi possível copiar';

  @override
  String get transferReasonDestinationWrite =>
      'Não foi possível gravar no destino';

  @override
  String get transferReasonDiskFull => 'Espaço insuficiente';

  @override
  String get transferReasonParentFolder =>
      'Não foi possível criar a pasta do arquivo';

  @override
  String get transferReasonUnexpected => 'Erro inesperado';

  @override
  String get transferReasonMoveFailed => 'Não foi possível mover';

  @override
  String get transferOriginalNotRemoved =>
      'Copiado, mas não foi possível remover o original';

  @override
  String get transferOriginalsKept =>
      'Os originais são mantidos até que cada arquivo tenha sido copiado';

  @override
  String get transferFileIncomplete =>
      'Arquivo incompleto no destino, substituído quando você retomar';

  @override
  String get transferDiscardTitle => 'Descartar esta transferência?';

  @override
  String get transferDiscardBody =>
      'Os arquivos já copiados permanecem onde estão. Nada mais será copiado nem removido.';

  @override
  String get transferDiscardIncompleteBody =>
      'Os arquivos já copiados permanecem onde estão. Alguns arquivos no destino estão incompletos e não serão limpos depois que você descartar isto. Nada mais será copiado nem removido.';

  @override
  String get transferDiscardConfirm => 'Descartar';

  @override
  String get transferReasonSourceChanged => 'Original alterado';

  @override
  String get transferReasonAccessDenied => 'Acesso ao armazenamento necessário';

  @override
  String transferStorageUnavailable(String name) {
    return '$name não está disponível';
  }

  @override
  String get localTransferRecordsTitle =>
      'Retomar cópias locais após reiniciar';

  @override
  String get localTransferRecordsSubtitle =>
      'Guardar um registro criptografado das cópias inacabadas entre pastas do dispositivo';

  @override
  String get panicLevel2ShredAppVaultsTitle =>
      'O nível 2 também destrói os cofres do armazenamento do app';

  @override
  String get panicLevel2ShredAppVaultsSubtitle =>
      'Desativado: os arquivos dos cofres continuam no dispositivo, mas o app os esquece. Ativado: eles também são preenchidos com zeros e excluídos. O nível 3 sempre os destrói.';

  @override
  String get mountAppStorageVaultTitle =>
      'Adicionar um cofre do armazenamento do app';

  @override
  String get mountAppStorageVaultSubtitle =>
      'Encontre um cofre no armazenamento do app pela senha dele';

  @override
  String get appStorageRecoverTitle => 'Cofre do armazenamento do app';

  @override
  String get appStorageRecoverBody =>
      'Digite uma senha. Todo cofre do armazenamento do app que ela abrir é adicionado de volta à sua lista. Se nenhum abrir, nada acontece e nada é exibido.';

  @override
  String get appStorageRecoverAction => 'Procurar e adicionar cofre';

  @override
  String get appStorageRecoverSearching =>
      'Pesquisando no armazenamento do app…';

  @override
  String get lockAppOnSessionLockTitle => 'Lock App When the Computer Locks';

  @override
  String get lockAppOnSessionLockSubtitle =>
      'Show the lock screen as soon as you lock your computer or it goes to sleep';

  @override
  String get screenLockOnlyAutoLockOptionSubtitleDesktop =>
      'Locks only when you lock your computer or it goes to sleep — not when the app is backgrounded';

  @override
  String get transferDiscardDeleteTitle => 'Descartar esta exclusão?';

  @override
  String get transferDiscardDeleteBody =>
      'Os itens já excluídos continuam excluídos. Nada mais será excluído.';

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
  String get transferPickFolderAgain => 'Escolha a pasta novamente';

  @override
  String transferFolderAccessLost(String name) {
    return 'O acesso a $name foi perdido. Escolha a pasta novamente para continuar.';
  }

  @override
  String get transferFolderNotSame =>
      'Essa não é a pasta para onde os arquivos foram copiados.';

  @override
  String get autoSyncIncludeLabel =>
      'Sincronizar apenas os itens correspondentes';

  @override
  String get autoSyncIncludeHelper =>
      'Deixe vazio para sincronizar tudo. Um padrão por linha: *.pdf escolhe esses arquivos em qualquer lugar; Photos escolhe tudo o que estiver em pastas com esse nome; Projects/2024 escolhe esse caminho a partir da raiz da sincronização. A lista de exclusão abaixo continua tendo prioridade.';

  @override
  String get autoSyncDeleteSourceAfterExportTitle =>
      'Excluir arquivos do cofre após exportar';

  @override
  String get autoSyncDeleteSourceAfterExportSubtitle =>
      'Somente de cofre para pasta. Um arquivo do cofre é excluído depois que a cópia na pasta é confirmada e o SHA-256 confere. A cópia na pasta não é criptografada.';

  @override
  String get autoSyncDeleteAfterExportWarningTitle =>
      'Remover arquivos do cofre?';

  @override
  String get autoSyncDeleteAfterExportWarningMessage =>
      'Com esta opção ativada, cada arquivo que esta regra copiar para fora do cofre é excluído do cofre depois que a cópia na pasta for verificada por SHA-256. A cópia na pasta passa a ser a única, e o VaultExplorer não a criptografa. Continue somente se quiser remover as cópias do cofre.';

  @override
  String get autoSyncDeleteUnavailableWhileMoving =>
      'Não usado enquanto os arquivos de origem são excluídos após a cópia.';

  @override
  String get transferImportPickAgain =>
      'Escolha os arquivos novamente para importar o restante.';

  @override
  String get transferReasonInvalidName => 'Nome não permitido aqui';

  @override
  String get transferArchiveRestart =>
      'Recomeça do início. Pode ficar um arquivo compactado parcial.';

  @override
  String get transferExtractRestart =>
      'Recomeça do início. Alguns arquivos podem já ter sido extraídos.';

  @override
  String get transferArchiveRemovePartial =>
      'Remover arquivo compactado parcial';

  @override
  String get transferArchiveRemoveConfirm =>
      'Excluir este arquivo compactado? Ele estava sendo gravado quando o app parou e pode estar incompleto.';

  @override
  String get dropImportCannotDropHere => 'Não é possível soltar arquivos aqui.';

  @override
  String get sectionMessages => 'Mensagens';

  @override
  String get toastModeLabel => 'Mensagens pop-up';

  @override
  String get toastModeAll => 'Todas';

  @override
  String get toastModeAllDesc => 'Confirmações, avisos e erros';

  @override
  String get toastModeProblems => 'Só problemas';

  @override
  String get toastModeProblemsDesc => 'Avisos e erros';

  @override
  String get toastModeOffDesc => 'Nenhuma, nem erros';

  @override
  String get mountLocationTitle => 'Local de montagem';

  @override
  String get mountLocationAutomatic => 'Automático';

  @override
  String get mountLocationAutomaticWindows =>
      'Uma letra de unidade livre, de Z: para baixo';

  @override
  String get mountLocationAutomaticLinux =>
      'Uma pasta no diretório de dados do app';

  @override
  String get mountLocationDriveLetter => 'Letra da unidade';

  @override
  String get mountLocationDriveLetterHint =>
      'O primeiro cofre recebe esta letra; os seguintes usam as letras livres depois dela';

  @override
  String get mountLocationFolder => 'Pasta';

  @override
  String get mountLocationFolderHint =>
      'Cada cofre é montado como uma subpasta própria da pasta escolhida';

  @override
  String get mountFolderTitle => 'Pasta de montagem';

  @override
  String get desktopExposeVaultWindowsTitle => 'Expor como unidade ou pasta';

  @override
  String get desktopExposeVaultLinuxTitle => 'Expor como pasta';

  @override
  String get desktopExposeVaultSubtitle =>
      'Disponibilizar os arquivos descriptografados no gerenciador de arquivos do sistema enquanto desbloqueado';

  @override
  String get desktopDefaultExposeTitle => 'Expor cofres ao desbloquear';

  @override
  String get desktopDefaultExposeWindowsSubtitle =>
      'Montar cofres automaticamente como unidade ou pasta, salvo configuração por cofre';

  @override
  String get desktopDefaultExposeLinuxSubtitle =>
      'Montar cofres automaticamente como pastas, salvo configuração por cofre';

  @override
  String get mountLocationUseGlobalDefault => 'Usar padrão global';

  @override
  String mountLocationInheritSummary(String effective) {
    return 'Segue as configurações ($effective)';
  }

  @override
  String get mountLocationEffectiveAutoWindows =>
      'Automático (de Z: para baixo)';

  @override
  String get mountLocationEffectiveAutoLinux => 'Pasta padrão do app';

  @override
  String get mountLocationChooseFolder => 'Escolher pasta…';

  @override
  String get desktopMountActiveAtLabel => 'Montado em';

  @override
  String desktopMountUnavailableBanner(String reason) {
    return 'Montagem do sistema indisponível: $reason';
  }

  @override
  String get desktopExposeFolderMenu => 'Expor no gerenciador de arquivos';

  @override
  String get desktopExposedFolderSettingsMenu => 'Configurações de montagem';

  @override
  String get mirrorCacheSettingsTitle => 'Cache de armazenamento';

  @override
  String get mirrorCacheSettingsSubtitle =>
      'Cópias temporárias de arquivos externos';

  @override
  String get mirrorCacheExplain =>
      'Arquivos de pastas na nuvem e outras pastas externas são copiados aqui enquanto estão em uso. Cartões SD e unidades USB são lidos diretamente.';

  @override
  String get mirrorCacheInUseTitle => 'Em uso';

  @override
  String mirrorCacheInUseValue(String used, String limit) {
    return '$used de $limit';
  }

  @override
  String get mirrorCacheClearTitle => 'Limpar cache';

  @override
  String get mirrorCacheClearSubtitle =>
      'Os arquivos são baixados novamente quando necessário';

  @override
  String mirrorCacheClearedMessage(String size) {
    return '$size liberados';
  }

  @override
  String get mirrorCacheClearFailedMessage => 'Não foi possível limpar o cache';

  @override
  String get mirrorCacheLimitSection => 'Limite de tamanho';

  @override
  String get mirrorCacheLimitAuto => 'Automático';

  @override
  String get mirrorCacheLimitAutoSubtitle => 'Ajusta-se ao espaço livre';

  @override
  String get mirrorCacheLoadFailed => 'Informações do cache indisponíveis';

  @override
  String get trayMenuNewWindow => 'Nova janela';

  @override
  String get sectionMusicPlayer => 'Reprodutor de música';

  @override
  String get useWaveformTimelineTitle => 'Linha do tempo em forma de onda';

  @override
  String get useAmbientBackgroundTitle => 'Fundo ambiente';

  @override
  String get useAmbientBackgroundSubtitle =>
      'Tinge o fundo dos reprodutores de música com as cores da capa.';

  @override
  String get exposureLockConflictTitle =>
      'Bloqueia antes que outros apps possam usá-lo';

  @override
  String get exposureLockConflictMessage =>
      'Um cofre definido como «Imediatamente» é bloqueado assim que você sai deste app, e outros apps só alcançam um cofre exposto enquanto este app está em segundo plano. «Apenas bloqueio de tela» o mantém disponível até a tela desligar.';

  @override
  String get exposureLockConflictUseScreenLockOnly =>
      'Usar «Apenas bloqueio de tela»';

  @override
  String get exposureLockConflictKeepImmediately => 'Manter «Imediatamente»';

  @override
  String get exposureLockConflictHint =>
      'Definido como «Imediatamente», este cofre é bloqueado assim que você sai do app, então outros apps não podem usá-lo. «Apenas bloqueio de tela» o mantém disponível até a tela desligar.';

  @override
  String get immediateAutoLockOptionSubtitleDesktop =>
      'Bloqueia quando você bloqueia o computador ou ele entra em suspensão, e quando você volta ao app depois de sair dele';

  @override
  String get exposureLockConflictHintInherited =>
      'Este cofre segue o bloqueio «Imediatamente» de todo o app, então é bloqueado assim que você sai do app e outros apps não podem usá-lo. «Apenas bloqueio de tela» o mantém disponível até a tela desligar.';

  @override
  String get sectionReset => 'Redefinir';

  @override
  String get eraseAppDataTitle => 'Apagar todos os dados do app';

  @override
  String get eraseAppDataSubtitle =>
      'Exclui deste computador as configurações, as senhas salvas e a lista de cofres. Os arquivos dos cofres são mantidos.';

  @override
  String get eraseAppDataConfirmBody =>
      'As configurações, o bloqueio do app, as senhas salvas e a lista de cofres desta conta de usuário serão excluídos. Os arquivos dos cofres não são excluídos. Feche antes qualquer outra cópia do VaultExplorer em execução. O app fecha ao terminar. Não é possível desfazer.';

  @override
  String get eraseAppDataConfirmAction => 'Apagar e fechar';

  @override
  String get eraseAppDataLockFirst =>
      'Bloqueie todos os cofres antes de apagar os dados do app.';

  @override
  String eraseAppDataFailed(String items) {
    return 'Não foi possível apagar alguns dados. Feche o VaultExplorer e remova-os manualmente:\n$items';
  }

  @override
  String get defaultFolderSetTitle => 'Definir como pasta de destino padrão';

  @override
  String get defaultFolderSetSubtitle =>
      'Esta pasta será selecionada automaticamente da próxima vez. Você ainda pode escolher outra para uma única operação.';

  @override
  String get defaultFolderBadge => 'Padrão';

  @override
  String get chooseDifferentFolderButton => 'Escolher outra pasta';

  @override
  String useDefaultFolderButton(String folder) {
    return 'Usar a pasta padrão: $folder';
  }

  @override
  String get clearDefaultFolderButton => 'Limpar padrão';

  @override
  String get defaultFolderUnavailableMessage =>
      'A pasta padrão não está mais disponível. Escolha uma pasta novamente.';

  @override
  String get defaultFolderSheetTitle => 'Pasta de Destino';

  @override
  String defaultFolderSheetUseButton(String folder) {
    return 'Salvar em $folder';
  }

  @override
  String get qrImportDialogTitle => 'Importar código QR';

  @override
  String get qrImportDialogHint =>
      'Escolha uma imagem do código QR ou cole uma captura de tela com Ctrl+V.';

  @override
  String get qrImportChoosePicture => 'Escolher imagem…';

  @override
  String get qrImportPasteFromClipboard => 'Colar da área de transferência';

  @override
  String get qrImportReading => 'Lendo a imagem…';

  @override
  String get qrImportNoCodeFound =>
      'Nenhum código QR foi encontrado nessa imagem. Tente uma mais nítida ou maior.';

  @override
  String get qrImportUnsupportedPicture =>
      'Esse tipo de imagem não pode ser lido. Use PNG, JPEG ou WebP.';

  @override
  String get qrImportClipboardEmpty =>
      'A área de transferência não contém uma imagem.';

  @override
  String get qrImportFailed => 'Não foi possível ler essa imagem.';

  @override
  String get qrImportPictureTypes => 'Imagens';

  @override
  String get authenticatorImportQrSubtitleDesktop =>
      'De uma imagem ou da área de transferência: um código único ou um QR code de transferência do Google Authenticator';

  @override
  String get maskHideAfterTitle => 'Ocultar cofre após sair';

  @override
  String get maskHideAfterConfirmTitle => 'Manter o cofre aberto após sair?';

  @override
  String get maskHideAfterConfirmMessage =>
      'Qualquer pessoa que use seu telefone desbloqueado pode abrir o cofre durante esse tempo. Desligar a tela ou manter o título pressionado o oculta.';

  @override
  String get maskHideAfterConfirmButton => 'Manter aberto';

  @override
  String get maskHideAfterLockConflictTitle => 'Os cofres bloqueiam ao sair';

  @override
  String maskHideAfterLockConflictMessage(String time) {
    return 'As abas deles fecham assim que você sai do app, então só o armazenamento local continua visível. Bloquear os cofres após $time?';
  }

  @override
  String maskHideAfterLockConflictUse(String time) {
    return 'Bloquear após $time';
  }

  @override
  String get credentialsSectionHeader => 'Preenchimento e chaves';

  @override
  String get credentialsAutofillTitle => 'Preenchimento automático';

  @override
  String get credentialsPasskeysTitle => 'Chaves de acesso';

  @override
  String get credentialsPasskeysSubtitle => 'Definir nos ajustes do Android';

  @override
  String get credentialsKeyboardTitle => 'Teclado privado';

  @override
  String get credentialsStatusOn => 'Ativado';

  @override
  String get credentialsStatusOff => 'Desativado';

  @override
  String get credentialsVerifyTitle => 'Verificar antes de preencher';

  @override
  String get credentialsKeyboardLettersTitle => 'Letras no teclado privado';

  @override
  String get credentialsKeyboardLettersSubtitle =>
      'Adiciona uma tecla ABC para digitar manualmente';

  @override
  String get credentialsOpenFailed => 'Não foi possível abrir';

  @override
  String get fieldPasskey => 'Chave de acesso';

  @override
  String get credentialsAutoLockHint =>
      'O bloqueio “Imediatamente” fecha os cofres antes do preenchimento.';

  @override
  String get authenticatorTabCodes => 'Códigos';

  @override
  String get authenticatorTabItems => 'Todos';

  @override
  String get itemsFilterAll => 'Todos';

  @override
  String get itemsAllVaults => 'Todos os cofres';

  @override
  String get itemsSortRecentlyModified => 'Modificados recentemente';

  @override
  String get itemsEmptyStateTitle => 'Ainda não há itens';

  @override
  String get itemsEmptyStateMessage =>
      'Logins, notas, cartões e outros itens seguros dos cofres abertos aparecem aqui.';

  @override
  String get secureItemsTitle => 'Itens seguros';

  @override
  String get customFieldsSectionLabel => 'Campos personalizados';

  @override
  String get addCustomField => 'Adicionar campo personalizado';

  @override
  String get customFieldNameLabel => 'Nome do campo';

  @override
  String get customFieldValueLabel => 'Valor';

  @override
  String get customFieldHideValue => 'Ocultar valor';

  @override
  String get customFieldNameRequired =>
      'Dê um nome a cada campo personalizado.';

  @override
  String customFieldNameInUse(String name) {
    return 'Já existe um campo chamado \"$name\".';
  }

  @override
  String get qrResultAuthenticatorCode => 'Código de autenticação';

  @override
  String get qrResultAuthenticatorExport => 'Exportação do autenticador';

  @override
  String get qrResultAgeFile => 'Arquivo age';

  @override
  String get qrResultLink => 'Link';

  @override
  String get qrResultSms => 'SMS';

  @override
  String get qrResultWifi => 'Rede Wi-Fi';

  @override
  String get qrResultContact => 'Contato';

  @override
  String get qrResultText => 'Texto';

  @override
  String get qrActionCopyPassword => 'Copiar senha';

  @override
  String get qrActionSaveFile => 'Salvar arquivo';

  @override
  String get qrNeedsVault => 'Desbloqueie um cofre primeiro';

  @override
  String get qrOpenFailed => 'Nenhum app consegue abrir';

  @override
  String get qrSaveFailed => 'Não foi possível salvar';

  @override
  String qrImportAccountsTitle(int count) {
    return 'Contas encontradas: $count';
  }

  @override
  String qrImportAccountsMessage(String vault) {
    return 'Importar para «$vault»?';
  }

  @override
  String qrFileSaved(String name) {
    return '$name salvo';
  }

  @override
  String get decryptPromptTitle => 'Arquivo criptografado';

  @override
  String get decryptPromptViewOnly => 'Apenas visualizar';

  @override
  String get decryptPromptViewOnlyHint =>
      'Descriptografado na memória. Nenhum arquivo é criado.';

  @override
  String get decryptPromptDecryptHere => 'Descriptografar aqui';

  @override
  String get decryptPromptDeleteEncrypted =>
      'Excluir depois o arquivo criptografado';

  @override
  String get decryptPromptTooLarge =>
      'Grande demais para visualizar sem salvar. Use “Descriptografar aqui”.';

  @override
  String get decryptPromptFailed =>
      'Não foi possível descriptografar o arquivo';

  @override
  String get decryptPromptDone => 'Arquivo descriptografado';

  @override
  String get otpQrWarning => 'Quem o escanear poderá gerar seus códigos.';

  @override
  String get otpQrShow => 'Mostrar';

  @override
  String get otpQrFailed => 'Não foi possível criar o código QR';

  @override
  String get additionalWebsiteLabel => 'Site adicional';

  @override
  String get addWebsiteButton => 'Adicionar site';

  @override
  String get passkeysSectionLabel => 'Chaves de acesso';

  @override
  String get passkeyRemovalHint =>
      'As chaves de acesso removidas são excluídas ao salvar. Não é possível desfazer.';

  @override
  String get attachmentsSectionLabel => 'Anexos';

  @override
  String get attachFileButton => 'Anexar arquivo';

  @override
  String attachmentsTooLarge(int limit) {
    return 'Um item pode ter até $limit MB de arquivos.';
  }

  @override
  String attachmentReadFailed(String name) {
    return 'Não foi possível ler $name.';
  }

  @override
  String get attachmentSaveCopy => 'Salvar uma cópia';

  @override
  String attachmentSaved(String name) {
    return '$name salvo';
  }

  @override
  String get attachmentSaveFailed => 'Não foi possível salvar o arquivo.';

  @override
  String get attachmentCopyTitle => 'Salvar uma cópia sem criptografia?';

  @override
  String attachmentCopyMessage(String name) {
    return '$name será salvo fora do cofre, sem criptografia. Um arquivo com o mesmo nome nessa pasta será substituído.';
  }

  @override
  String passwordInterchangeAttachmentsOmitted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count anexos não foram incluídos: só exportações KeePass (.kdbx) podem conter arquivos.',
      one:
          '1 anexo não foi incluído: só exportações KeePass (.kdbx) podem conter arquivos.',
    );
    return '$_temp0';
  }

  @override
  String passwordInterchangePasskeysUnusable(int count) {
    return 'Chaves de acesso com as quais esse app não consegue entrar (tipo de chave não compatível): $count. Mantenha-as também no seu cofre.';
  }

  @override
  String get passwordInterchangeExportPasswordOptional =>
      'Opcional. Deixe em branco para exportar sem criptografia.';

  @override
  String passwordInterchangeCodesLeftOut(int count) {
    return 'Códigos deixados de fora porque este app não os aceita: $count.';
  }

  @override
  String get passwordInterchangeShowQrCodes => 'Mostrar códigos QR';

  @override
  String get passwordInterchangeQrInstructions =>
      'No Google Authenticator, escolha Transferir contas e depois Importar contas, e leia cada código.';

  @override
  String get passwordInterchangeQrFailed =>
      'Não foi possível gerar este código QR.';

  @override
  String get textEditorEditSource => 'Editar código-fonte';

  @override
  String get keyboardShortcutsTitle => 'Atalhos de teclado';

  @override
  String get keyboardShortcutsSubtitle => 'Ver e reatribuir atalhos de teclado';

  @override
  String get keyboardShortcutsSearchHint => 'Pesquisar atalhos ou teclas';

  @override
  String get keyboardShortcutsFilterAll => 'Todos';

  @override
  String get keyboardShortcutsResetAll => 'Redefinir tudo';

  @override
  String get keyboardShortcutsResetAllTitle => 'Redefinir todos os atalhos?';

  @override
  String get keyboardShortcutsResetAllMessage =>
      'Isso restaura cada atalho de teclado para a combinação padrão.';

  @override
  String get keyboardShortcutsResetOneTooltip => 'Restaurar padrão';

  @override
  String get keyboardShortcutsModifiedLabel => 'Modificado';

  @override
  String get keyboardShortcutsUnboundLabel => 'Não atribuído';

  @override
  String get keyboardShortcutsFixedLabel => 'Fixo';

  @override
  String get keyboardShortcutsNoResults => 'Nenhum atalho correspondente';

  @override
  String keyboardShortcutsConflictBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count conflitos de atalho detectados. Reatribua ou limpe as teclas destacadas.',
      one:
          '1 conflito de atalho detectado. Reatribua ou limpe a tecla destacada.',
    );
    return '$_temp0';
  }

  @override
  String keyboardShortcutsConflictTooltip(String other) {
    return 'Em conflito com $other';
  }

  @override
  String get keyboardShortcutsRebindPrompt =>
      'Pressione uma combinação de teclas';

  @override
  String get keyboardShortcutsRebindHint =>
      'Pressione Esc para cancelar ou use um botão abaixo para limpar ou redefinir.';

  @override
  String keyboardShortcutsCurrentLabel(String keys) {
    return 'Atual: $keys';
  }

  @override
  String keyboardShortcutsDefaultLabel(String keys) {
    return 'Padrão: $keys';
  }

  @override
  String get keyboardShortcutsClearButton => 'Limpar';

  @override
  String get keyboardShortcutsUseEscapeButton => 'Usar Esc';

  @override
  String get keyboardShortcutsReplaceButton => 'Substituir';

  @override
  String keyboardShortcutsAlreadyUsedMessage(
    String keys,
    String action,
    String group,
  ) {
    return '$keys já está em uso por \"$action\" ($group). Substituir irá desvincular lá.';
  }

  @override
  String keyboardShortcutsAlreadyUsedMultipleMessage(
    String keys,
    String others,
  ) {
    return '$keys já está em uso por $others. Substituir irá desvincular lá.';
  }

  @override
  String get keyboardShortcutsGroupApp => 'Aplicativo e abas';

  @override
  String get keyboardShortcutsGroupFileBrowser => 'Gerenciador de arquivos';

  @override
  String get keyboardShortcutsGroupMediaViewer => 'Visualizador de mídia';

  @override
  String get keyboardShortcutsGroupTextEditor => 'Editor de texto';

  @override
  String get keyboardShortcutsGroupPdfViewer => 'Visualizador de PDF';

  @override
  String get keyboardShortcutsGroupComicReader =>
      'Leitor de quadrinhos e livros';

  @override
  String get keyboardShortcutsGroupImageEditor => 'Editor de imagens';

  @override
  String get keyboardShortcutsGroupAuthenticator => 'Autenticador';

  @override
  String get shortcutAppOpenSettings => 'Abrir configurações';

  @override
  String get shortcutAppShowShortcuts => 'Mostrar atalhos de teclado';

  @override
  String get shortcutAppNewWindow => 'Nova janela';

  @override
  String get shortcutTabNew => 'Nova aba';

  @override
  String get shortcutTabClose => 'Fechar aba';

  @override
  String get shortcutTabNext => 'Próxima aba';

  @override
  String get shortcutTabPrevious => 'Aba anterior';

  @override
  String get shortcutTabJump => 'Ir para a aba 1–8 / última aba';

  @override
  String get shortcutBrowserBack => 'Voltar';

  @override
  String get shortcutBrowserForward => 'Avançar';

  @override
  String get shortcutBrowserUp => 'Subir uma pasta';

  @override
  String get shortcutBrowserEditPath => 'Editar caminho';

  @override
  String get shortcutBrowserSearch => 'Pesquisar na pasta';

  @override
  String get shortcutBrowserRefresh => 'Atualizar';

  @override
  String get shortcutBrowserNewFolder => 'Nova pasta';

  @override
  String get shortcutBrowserSelectAll => 'Selecionar tudo';

  @override
  String get shortcutBrowserCopy => 'Copiar';

  @override
  String get shortcutBrowserCut => 'Recortar';

  @override
  String get shortcutBrowserPaste => 'Colar';

  @override
  String get shortcutBrowserRename => 'Renomear';

  @override
  String get shortcutBrowserDelete => 'Excluir';

  @override
  String get shortcutBrowserOpen => 'Abrir item selecionado';

  @override
  String get shortcutBrowserClearSelection => 'Limpar seleção';

  @override
  String get shortcutBrowserJumpFirst => 'Ir para o primeiro item';

  @override
  String get shortcutBrowserJumpLast => 'Ir para o último item';

  @override
  String get shortcutBrowserArrows =>
      'Mover seleção (segure Shift para estender)';

  @override
  String get shortcutBrowserTypeAhead => 'Ir para item pelo nome';

  @override
  String get shortcutBrowserTypeAheadKey => 'Digitar letras';

  @override
  String get shortcutMediaPlayPause => 'Reproduzir / pausar';

  @override
  String get shortcutMediaSeekBack => 'Voltar 5 s / imagem anterior';

  @override
  String get shortcutMediaSeekForward => 'Avançar 5 s / próxima imagem';

  @override
  String get shortcutMediaSeekHint =>
      'Segure Shift para avançar/voltar 30 s no vídeo';

  @override
  String get shortcutMediaSeekBack10 => 'Voltar 10 s';

  @override
  String get shortcutMediaSeekForward10 => 'Avançar 10 s';

  @override
  String get shortcutMediaVolumeUp => 'Aumentar volume';

  @override
  String get shortcutMediaVolumeDown => 'Diminuir volume';

  @override
  String get shortcutMediaMute => 'Silenciar / ativar som';

  @override
  String get shortcutMediaSpeedDown => 'Reprodução mais lenta';

  @override
  String get shortcutMediaSpeedUp => 'Reprodução mais rápida';

  @override
  String get shortcutMediaJumpStart => 'Ir para o início';

  @override
  String get shortcutMediaJumpEnd => 'Ir para o fim';

  @override
  String get shortcutMediaSubtitles => 'Alternar legendas';

  @override
  String get shortcutMediaAbLoop => 'Repetição A-B';

  @override
  String get shortcutMediaNext => 'Próximo arquivo';

  @override
  String get shortcutMediaPrevious => 'Arquivo anterior';

  @override
  String get shortcutMediaCopyImage =>
      'Copiar imagem para a área de transferência';

  @override
  String get shortcutMediaRotate => 'Girar 90°';

  @override
  String get shortcutMediaFileInfo => 'Informações do arquivo';

  @override
  String get shortcutMediaBookmark => 'Favorito';

  @override
  String get shortcutMediaThumbnails => 'Carrossel de miniaturas';

  @override
  String get shortcutMediaOpenWith => 'Abrir com aplicativo';

  @override
  String get shortcutMediaRename => 'Renomear';

  @override
  String get shortcutMediaDelete => 'Excluir';

  @override
  String get shortcutMediaToggleUi => 'Mostrar / ocultar controles';

  @override
  String get shortcutMediaFullscreen => 'Alternar tela cheia';

  @override
  String get shortcutMediaClose => 'Fechar carrossel / visualizador';

  @override
  String get shortcutMediaJumpPercent => 'Ir para 0%–90% do vídeo';

  @override
  String get shortcutEditorSave => 'Salvar';

  @override
  String get shortcutEditorFind => 'Localizar';

  @override
  String get shortcutEditorFindNext => 'Localizar próximo (texto formatado)';

  @override
  String get shortcutEditorFindPrevious =>
      'Localizar anterior (texto formatado)';

  @override
  String get shortcutEditorGoToLine => 'Ir para a linha';

  @override
  String get shortcutEditorUndo => 'Desfazer';

  @override
  String get shortcutEditorRedo => 'Refazer';

  @override
  String get shortcutEditorSelectAll => 'Selecionar tudo';

  @override
  String get shortcutEditorToggleComment => 'Alternar comentário';

  @override
  String get shortcutEditorWordWrap => 'Alternar quebra de linha';

  @override
  String get shortcutEditorMoveLineUp => 'Mover linha para cima';

  @override
  String get shortcutEditorMoveLineDown => 'Mover linha para baixo';

  @override
  String get shortcutEditorIndent => 'Aumentar recuo';

  @override
  String get shortcutEditorOutdent => 'Diminuir recuo';

  @override
  String get shortcutEditorCloseTab => 'Fechar aba';

  @override
  String get shortcutEditorNextTab => 'Próxima aba';

  @override
  String get shortcutEditorPreviousTab => 'Aba anterior';

  @override
  String get shortcutPdfFind => 'Localizar';

  @override
  String get shortcutPdfFindNext => 'Localizar próximo';

  @override
  String get shortcutPdfFindPrevious => 'Localizar anterior';

  @override
  String get shortcutPdfPrint => 'Imprimir';

  @override
  String get shortcutPdfZoomIn => 'Ampliar';

  @override
  String get shortcutPdfZoomOut => 'Reduzir';

  @override
  String get shortcutPdfFitZoom => 'Ajustar à janela';

  @override
  String get shortcutPdfCopy => 'Copiar seleção';

  @override
  String get shortcutPdfSelectAll => 'Selecionar tudo';

  @override
  String get shortcutPdfPageNext => 'Próxima tela';

  @override
  String get shortcutPdfPagePrevious => 'Tela anterior';

  @override
  String get shortcutPdfFirstPage => 'Primeira página';

  @override
  String get shortcutPdfLastPage => 'Última página';

  @override
  String get shortcutPdfScroll => 'Rolar verticalmente';

  @override
  String get shortcutPdfPanOrTurn => 'Mover ou virar página';

  @override
  String get shortcutPdfClose => 'Fechar pesquisa ou visualizador';

  @override
  String get shortcutComicNextPage => 'Próxima página';

  @override
  String get shortcutComicPreviousPage => 'Página anterior';

  @override
  String get shortcutComicScrollDown => 'Rolar para baixo';

  @override
  String get shortcutComicScrollUp => 'Rolar para cima';

  @override
  String get shortcutComicFirstPage => 'Primeira página';

  @override
  String get shortcutComicLastPage => 'Última página';

  @override
  String get shortcutComicTurnDirection =>
      'Virar página (segue a direção de leitura)';

  @override
  String get shortcutComicClose => 'Fechar leitor';

  @override
  String get shortcutImageEditorUndo => 'Desfazer';

  @override
  String get shortcutImageEditorSave => 'Salvar';

  @override
  String get shortcutImageEditorClose => 'Cancelar ferramenta ou fechar';

  @override
  String get shortcutAuthSearch => 'Focar pesquisa';

  @override
  String get shortcutAuthRefresh => 'Atualizar';

  @override
  String get rootFolderFull =>
      'A pasta principal está cheia, embora ainda haja espaço livre. Exclua alguns arquivos dela ou mova-os para uma subpasta e tente novamente.';

  @override
  String get externalReadCompatTitle =>
      'Modo de compatibilidade com apps externos';

  @override
  String get externalReadCompatSubtitle =>
      'Corrige telas pretas ou falhas de reprodução em apps externos em dispositivos nos quais o streaming falha. Abertura mais lenta: descriptografa o arquivo inteiro primeiro, exige espaço livre igual ao tamanho do arquivo + 256 MB e grava uma cópia temporária desvinculada no armazenamento privado do app (apagada ao bloquear o cofre).';

  @override
  String get externalReadCompatUpdateErrorMessage =>
      'Não foi possível atualizar o modo de compatibilidade com apps externos';

  @override
  String get externalReadPrepareTitle => 'Preparando arquivo…';

  @override
  String get externalReadPrepareStarting => 'Preparando…';

  @override
  String externalReadPrepareProgress(String done, String total) {
    return '$done de $total';
  }

  @override
  String get externalReadPrepareCancelling => 'Cancelando…';

  @override
  String get externalReadCacheTitle => 'Cópias temporárias';

  @override
  String get externalReadCacheSubtitle =>
      'Apaga as cópias em cache mesmo com os cofres desbloqueados. Apps externos que estiverem lendo uma cópia vão parar e precisarão abri-la novamente.';

  @override
  String get externalReadCacheClearButton => 'Limpar';

  @override
  String get externalReadCacheLoadFailed => 'Uso indisponível';

  @override
  String get textEditorDefaultEncodingLabel => 'Codificação padrão';

  @override
  String get textEditorDefaultEncodingDescription =>
      'Usada em arquivos sem BOM que não sejam UTF-8 válido';

  @override
  String textEditorDefaultEncodingUnsupported(String encoding) {
    return '$encoding não é compatível nesta plataforma; usando UTF-8';
  }

  @override
  String get textEditorEncodingSearchHint => 'Pesquisar codificações…';
}
