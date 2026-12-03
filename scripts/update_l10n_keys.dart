// tool/update_l10n_keys.dart
import 'dart:convert';
import 'dart:io';

/// Add your English keys and ARB metadata here.
/// Keys starting with '@' are metadata descriptions and are only added to app_en.arb.
///
/// Example:
///   'myKey': 'My English Value',
///   '@myKey': {
///     'description': 'Description for translators',
///   },
const Map<String, dynamic> enMetadataAndValues = {
  'fileOpDiskFullKept': "Disk full — the files already copied were kept. Free up space, then resume.",
  '@fileOpDiskFullKept': {
    'description': "Error shown when a copy or move stopped because the destination ran out of space; copied files are kept and the transfer can be resumed",
  },
  'fileOpDestinationFailing': "The destination keeps rejecting writes, so the transfer was stopped. Files already copied were kept.",
  '@fileOpDestinationFailing': {
    'description': "Error shown when several writes in a row failed although the destination still has free space",
  },
  'fileOpUnfinishedName': "{name} — not finished",
  '@fileOpUnfinishedName': {
    'description': "Title of a transfer that stopped before every file was copied; name is the item or item count",
    'placeholders': {
      'name': {
        'type': 'String',
      },
    },
  },
  'fileOpFilesDoneOfTotal': "{done} of {total} files done",
  '@fileOpFilesDoneOfTotal': {
    'description': "Progress summary of a transfer that did not finish",
    'placeholders': {
      'done': {
        'type': 'int',
      },
      'total': {
        'type': 'int',
      },
    },
  },
  'transferStopLock': "Paused when the vault was locked",
  '@transferStopLock': {
    'description': "Why a transfer stopped: the person locked a vault it was using",
  },
  'transferStopProcessEnded': "Interrupted when the app was closed",
  '@transferStopProcessEnded': {
    'description': "Why a transfer stopped: the app was closed or stopped while it was running",
  },
  'transferResumeButton': "Resume",
  '@transferResumeButton': {
    'description': "Button that continues an interrupted transfer; files already copied are not copied again",
  },
  'transferRetryFailedButton': "Retry failed files",
  '@transferRetryFailedButton': {
    'description': "Button that tries the files that failed in a transfer again, from the beginning of each file",
  },
  'transferUnlockToResume': "Unlock {name} to resume",
  '@transferUnlockToResume': {
    'description': "Hint shown instead of the resume button while a vault the transfer needs is locked",
    'placeholders': {
      'name': {
        'type': 'String',
      },
    },
  },
  'transferNamesHidden': "File names are hidden until {name} is unlocked",
  '@transferNamesHidden': {
    'description': "Shown in place of the file list of an interrupted transfer while its vault is locked, so names do not show outside the vault",
    'placeholders': {
      'name': {
        'type': 'String',
      },
    },
  },
  'transferFilesSummary': "{done} done · {failed} failed · {pending} waiting",
  '@transferFilesSummary': {
    'description': "Counts of files per state in a copy or move",
    'placeholders': {
      'done': {
        'type': 'int',
      },
      'failed': {
        'type': 'int',
      },
      'pending': {
        'type': 'int',
      },
    },
  },
  'transferFileDone': "Done",
  '@transferFileDone': {
    'description': "State of a file in a transfer: copied completely",
  },
  'transferFileFailed': "Failed",
  '@transferFileFailed': {
    'description': "State of a file in a transfer: could not be copied",
  },
  'transferFilePending': "Waiting",
  '@transferFilePending': {
    'description': "State of a file in a transfer: not copied yet",
  },
  'transferFileRunning': "Copying",
  '@transferFileRunning': {
    'description': "State of a file in a transfer: being copied now",
  },
  'transferReasonSourceMissing': "Original not found",
  '@transferReasonSourceMissing': {
    'description': "Why a file failed to copy: the original no longer exists",
  },
  'transferReasonUnreadableSource': "Original could not be read",
  '@transferReasonUnreadableSource': {
    'description': "Why a file failed to copy: the original cannot be read",
  },
  'transferReasonCopyFailed': "Could not copy",
  '@transferReasonCopyFailed': {
    'description': "Why a file failed to copy: generic copy error",
  },
  'transferReasonDestinationWrite': "Could not write to the destination",
  '@transferReasonDestinationWrite': {
    'description': "Why a file failed to copy: writing at the destination failed",
  },
  'transferReasonDiskFull': "Not enough space",
  '@transferReasonDiskFull': {
    'description': "Why a file failed to copy: the destination is full",
  },
  'transferReasonParentFolder': "Its folder could not be created",
  '@transferReasonParentFolder': {
    'description': "Why a file failed to copy: the folder it belongs to could not be created at the destination",
  },
  'transferReasonUnexpected': "Unexpected error",
  '@transferReasonUnexpected': {
    'description': "Why a file failed to copy: unknown error",
  },
  'transferReasonMoveFailed': "Could not move",
  '@transferReasonMoveFailed': {
    'description': "Why a file failed to move",
  },
  'transferOriginalNotRemoved': "Copied, but the original could not be removed",
  '@transferOriginalNotRemoved': {
    'description': "A file or folder was copied to the destination but the original could not be deleted after a move",
  },
  'transferOriginalsKept': "Originals are kept until every file has been copied",
  '@transferOriginalsKept': {
    'description': "Reassurance shown on a move that did not finish: nothing was deleted from the source that has not been copied",
  },
  'transferFileIncomplete': "Incomplete file at the destination, replaced when you resume",
  '@transferFileIncomplete': {
    'description': "Shown next to a file whose copy was cut short: a partly written file may still be at the destination and is replaced when the transfer is resumed",
  },
  'transferDiscardTitle': "Discard this transfer?",
  '@transferDiscardTitle': {
    'description': "Title of the confirmation shown before an unfinished transfer is removed from the list",
  },
  'transferDiscardBody': "Files already copied stay where they are. Nothing more will be copied or removed.",
  '@transferDiscardBody': {
    'description': "Explains what discarding an unfinished copy or move does",
  },
  'transferDiscardIncompleteBody': "Files already copied stay where they are. Some files at the destination are incomplete and are not cleaned up once you discard this. Nothing more will be copied or removed.",
  '@transferDiscardIncompleteBody': {
    'description': "Explains what discarding an unfinished copy or move does when partly written files may remain at the destination",
  },
  'transferDiscardConfirm': "Discard",
  '@transferDiscardConfirm': {
    'description': "Button that confirms removing an unfinished transfer from the list",
  },
};

/// Add translations for each supported language here.
/// If a translation for a key is omitted, it falls back to the English value.
const Map<String, Map<String, String>> localizedValues = {
  'ar': {
    'fileOpDiskFullKept': "القرص ممتلئ — تم الاحتفاظ بالملفات التي نُسخت بالفعل. أفرغ مساحة، ثم استأنف.",
    'fileOpDestinationFailing': "تستمر الوجهة في رفض عمليات الكتابة، لذا توقّف النقل. تم الاحتفاظ بالملفات التي نُسخت بالفعل.",
    'fileOpUnfinishedName': "{name} — غير مكتمل",
    'fileOpFilesDoneOfTotal': "اكتمل {done} من {total} من الملفات",
    'transferStopLock': "توقّف مؤقتًا عند قفل الخزنة",
    'transferStopProcessEnded': "انقطع عند إغلاق التطبيق",
    'transferResumeButton': "استئناف",
    'transferRetryFailedButton': "إعادة محاولة الملفات الفاشلة",
    'transferUnlockToResume': "افتح قفل {name} للاستئناف",
    'transferNamesHidden': "أسماء الملفات مخفية حتى يتم فتح قفل {name}",
    'transferFilesSummary': "{done} مكتمل · {failed} فشل · {pending} قيد الانتظار",
    'transferFileDone': "مكتمل",
    'transferFileFailed': "فشل",
    'transferFilePending': "قيد الانتظار",
    'transferFileRunning': "جارٍ النسخ",
    'transferReasonSourceMissing': "لم يُعثر على الملف الأصلي",
    'transferReasonUnreadableSource': "تعذّرت قراءة الملف الأصلي",
    'transferReasonCopyFailed': "تعذّر النسخ",
    'transferReasonDestinationWrite': "تعذّرت الكتابة في الوجهة",
    'transferReasonDiskFull': "لا توجد مساحة كافية",
    'transferReasonParentFolder': "تعذّر إنشاء المجلد الخاص به",
    'transferReasonUnexpected': "خطأ غير متوقّع",
    'transferReasonMoveFailed': "تعذّر النقل",
    'transferOriginalNotRemoved': "تم النسخ، ولكن تعذّرت إزالة الأصل",
    'transferOriginalsKept': "تُحفظ الملفات الأصلية حتى يتم نسخ كل ملف",
    'transferFileIncomplete': "ملف غير مكتمل في الوجهة، يُستبدل عند الاستئناف",
    'transferDiscardTitle': "تجاهل هذا النقل؟",
    'transferDiscardBody': "تبقى الملفات التي نُسخت بالفعل في مكانها. ولن يُنسخ أو يُزال أي شيء آخر.",
    'transferDiscardIncompleteBody': "تبقى الملفات التي نُسخت بالفعل في مكانها. بعض الملفات في الوجهة غير مكتملة ولن يتم تنظيفها بمجرد تجاهل هذا النقل. ولن يُنسخ أو يُزال أي شيء آخر.",
    'transferDiscardConfirm': "تجاهل",
  },
  'de': {
    'fileOpDiskFullKept': "Datenträger voll — die bereits kopierten Dateien wurden behalten. Geben Sie Speicherplatz frei und setzen Sie die Übertragung dann fort.",
    'fileOpDestinationFailing': "Das Ziel lehnt Schreibvorgänge wiederholt ab, daher wurde die Übertragung gestoppt. Bereits kopierte Dateien wurden behalten.",
    'fileOpUnfinishedName': "{name} — nicht abgeschlossen",
    'fileOpFilesDoneOfTotal': "{done} von {total} Dateien fertig",
    'transferStopLock': "Pausiert, als der Tresor gesperrt wurde",
    'transferStopProcessEnded': "Unterbrochen, als die App geschlossen wurde",
    'transferResumeButton': "Fortsetzen",
    'transferRetryFailedButton': "Fehlgeschlagene Dateien wiederholen",
    'transferUnlockToResume': "{name} zum Fortsetzen entsperren",
    'transferNamesHidden': "Dateinamen sind ausgeblendet, bis {name} entsperrt ist",
    'transferFilesSummary': "{done} fertig · {failed} fehlgeschlagen · {pending} ausstehend",
    'transferFileDone': "Fertig",
    'transferFileFailed': "Fehlgeschlagen",
    'transferFilePending': "Ausstehend",
    'transferFileRunning': "Wird kopiert",
    'transferReasonSourceMissing': "Original nicht gefunden",
    'transferReasonUnreadableSource': "Original konnte nicht gelesen werden",
    'transferReasonCopyFailed': "Konnte nicht kopiert werden",
    'transferReasonDestinationWrite': "Schreiben am Zielort fehlgeschlagen",
    'transferReasonDiskFull': "Nicht genügend Speicherplatz",
    'transferReasonParentFolder': "Der zugehörige Ordner konnte nicht erstellt werden",
    'transferReasonUnexpected': "Unerwarteter Fehler",
    'transferReasonMoveFailed': "Konnte nicht verschoben werden",
    'transferOriginalNotRemoved': "Kopiert, aber das Original konnte nicht entfernt werden",
    'transferOriginalsKept': "Originale werden behalten, bis jede Datei kopiert wurde",
    'transferFileIncomplete': "Unvollständige Datei am Zielort, wird beim Fortsetzen ersetzt",
    'transferDiscardTitle': "Diese Übertragung verwerfen?",
    'transferDiscardBody': "Bereits kopierte Dateien bleiben dort, wo sie sind. Es wird nichts weiter kopiert oder entfernt.",
    'transferDiscardIncompleteBody': "Bereits kopierte Dateien bleiben dort, wo sie sind. Einige Dateien am Zielort sind unvollständig und werden nicht bereinigt, sobald Sie diese Übertragung verwerfen. Es wird nichts weiter kopiert oder entfernt.",
    'transferDiscardConfirm': "Verwerfen",
  },
  'es': {
    'fileOpDiskFullKept': "Disco lleno — se conservaron los archivos ya copiados. Libere espacio y luego reanude.",
    'fileOpDestinationFailing': "El destino sigue rechazando las escrituras, por lo que se detuvo la transferencia. Se conservaron los archivos ya copiados.",
    'fileOpUnfinishedName': "{name} — sin finalizar",
    'fileOpFilesDoneOfTotal': "{done} de {total} archivos completados",
    'transferStopLock': "Se pausó al bloquear la bóveda",
    'transferStopProcessEnded': "Se interrumpió al cerrar la app",
    'transferResumeButton': "Reanudar",
    'transferRetryFailedButton': "Reintentar archivos fallidos",
    'transferUnlockToResume': "Desbloquee {name} para reanudar",
    'transferNamesHidden': "Los nombres de archivo permanecen ocultos hasta desbloquear {name}",
    'transferFilesSummary': "{done} completados · {failed} fallidos · {pending} en espera",
    'transferFileDone': "Completado",
    'transferFileFailed': "Fallido",
    'transferFilePending': "En espera",
    'transferFileRunning': "Copiando",
    'transferReasonSourceMissing': "No se encontró el original",
    'transferReasonUnreadableSource': "No se pudo leer el original",
    'transferReasonCopyFailed': "No se pudo copiar",
    'transferReasonDestinationWrite': "No se pudo escribir en el destino",
    'transferReasonDiskFull': "No hay suficiente espacio",
    'transferReasonParentFolder': "No se pudo crear la carpeta del archivo",
    'transferReasonUnexpected': "Error inesperado",
    'transferReasonMoveFailed': "No se pudo mover",
    'transferOriginalNotRemoved': "Copiado, pero no se pudo eliminar el original",
    'transferOriginalsKept': "Los originales se conservan hasta que se haya copiado cada archivo",
    'transferFileIncomplete': "Archivo incompleto en el destino; se reemplazará al reanudar",
    'transferDiscardTitle': "¿Descartar esta transferencia?",
    'transferDiscardBody': "Los archivos ya copiados permanecen donde están. No se copiará ni se eliminará nada más.",
    'transferDiscardIncompleteBody': "Los archivos ya copiados permanecen donde están. Algunos archivos en el destino están incompletos y no se limpiarán una vez que descarte esto. No se copiará ni se eliminará nada más.",
    'transferDiscardConfirm': "Descartar",
  },
  'fr': {
    'fileOpDiskFullKept': "Disque plein — les fichiers déjà copiés ont été conservés. Libérez de l'espace, puis reprenez.",
    'fileOpDestinationFailing': "La destination continue de refuser les écritures ; le transfert a donc été arrêté. Les fichiers déjà copiés ont été conservés.",
    'fileOpUnfinishedName': "{name} — non terminé",
    'fileOpFilesDoneOfTotal': "{done} fichiers sur {total} terminés",
    'transferStopLock': "Mis en pause lors du verrouillage du coffre",
    'transferStopProcessEnded': "Interrompu lors de la fermeture de l'application",
    'transferResumeButton': "Reprendre",
    'transferRetryFailedButton': "Réessayer les fichiers en échec",
    'transferUnlockToResume': "Déverrouillez {name} pour reprendre",
    'transferNamesHidden': "Les noms de fichiers sont masqués jusqu'au déverrouillage de {name}",
    'transferFilesSummary': "{done} terminés · {failed} en échec · {pending} en attente",
    'transferFileDone': "Terminé",
    'transferFileFailed': "Échec",
    'transferFilePending': "En attente",
    'transferFileRunning': "Copie en cours",
    'transferReasonSourceMissing': "Original introuvable",
    'transferReasonUnreadableSource': "Impossible de lire l'original",
    'transferReasonCopyFailed': "Impossible de copier",
    'transferReasonDestinationWrite': "Impossible d'écrire dans la destination",
    'transferReasonDiskFull': "Espace insuffisant",
    'transferReasonParentFolder': "Impossible de créer son dossier",
    'transferReasonUnexpected': "Erreur inattendue",
    'transferReasonMoveFailed': "Impossible de déplacer",
    'transferOriginalNotRemoved': "Copié, mais l'original n'a pas pu être supprimé",
    'transferOriginalsKept': "Les originaux sont conservés jusqu'à ce que chaque fichier ait été copié",
    'transferFileIncomplete': "Fichier incomplet dans la destination, remplacé à la reprise",
    'transferDiscardTitle': "Abandonner ce transfert ?",
    'transferDiscardBody': "Les fichiers déjà copiés restent là où ils se trouvent. Rien de plus ne sera copié ni supprimé.",
    'transferDiscardIncompleteBody': "Les fichiers déjà copiés restent là où ils se trouvent. Certains fichiers dans la destination sont incomplets et ne seront pas nettoyés une fois le transfert abandonné. Rien de plus ne sera copié ni supprimé.",
    'transferDiscardConfirm': "Abandonner",
  },
  'it': {
    'fileOpDiskFullKept': "Disco pieno — i file già copiati sono stati mantenuti. Libera spazio, poi riprendi.",
    'fileOpDestinationFailing': "La destinazione continua a rifiutare le scritture, quindi il trasferimento è stato interrotto. I file già copiati sono stati mantenuti.",
    'fileOpUnfinishedName': "{name} — non completato",
    'fileOpFilesDoneOfTotal': "{done} di {total} file completati",
    'transferStopLock': "In pausa al blocco del vault",
    'transferStopProcessEnded': "Interrotto alla chiusura dell'app",
    'transferResumeButton': "Riprendi",
    'transferRetryFailedButton': "Riprova i file non riusciti",
    'transferUnlockToResume': "Sblocca {name} per riprendere",
    'transferNamesHidden': "I nomi dei file sono nascosti finché {name} non viene sbloccato",
    'transferFilesSummary': "{done} completati · {failed} non riusciti · {pending} in attesa",
    'transferFileDone': "Completato",
    'transferFileFailed': "Non riuscito",
    'transferFilePending': "In attesa",
    'transferFileRunning': "Copia in corso",
    'transferReasonSourceMissing': "Originale non trovato",
    'transferReasonUnreadableSource': "Impossibile leggere l'originale",
    'transferReasonCopyFailed': "Impossibile copiare",
    'transferReasonDestinationWrite': "Impossibile scrivere nella destinazione",
    'transferReasonDiskFull': "Spazio insufficiente",
    'transferReasonParentFolder': "Impossibile creare la sua cartella",
    'transferReasonUnexpected': "Errore imprevisto",
    'transferReasonMoveFailed': "Impossibile spostare",
    'transferOriginalNotRemoved': "Copiato, ma non è stato possibile rimuovere l'originale",
    'transferOriginalsKept': "Gli originali vengono mantenuti finché non è stato copiato ogni file",
    'transferFileIncomplete': "File incompleto nella destinazione, sostituito quando riprendi",
    'transferDiscardTitle': "Scartare questo trasferimento?",
    'transferDiscardBody': "I file già copiati restano dove sono. Non verrà copiato né rimosso altro.",
    'transferDiscardIncompleteBody': "I file già copiati restano dove sono. Alcuni file nella destinazione sono incompleti e non verranno ripuliti una volta scartato questo trasferimento. Non verrà copiato né rimosso altro.",
    'transferDiscardConfirm': "Scarta",
  },
  'ja': {
    'fileOpDiskFullKept': "ディスクの空き容量が不足しています — すでにコピーされたファイルは保持されています。空き容量を増やしてから再開してください。",
    'fileOpDestinationFailing': "保存先への書き込みが繰り返し拒否されたため、転送を停止しました。すでにコピーされたファイルは保持されています。",
    'fileOpUnfinishedName': "{name} — 未完了",
    'fileOpFilesDoneOfTotal': "{total} 件中 {done} 件のファイルが完了",
    'transferStopLock': "保管庫のロック時に一時停止しました",
    'transferStopProcessEnded': "アプリを閉じたため中断されました",
    'transferResumeButton': "再開",
    'transferRetryFailedButton': "失敗したファイルを再試行",
    'transferUnlockToResume': "再開するには {name} のロックを解除してください",
    'transferNamesHidden': "{name} のロックを解除するまでファイル名は非表示になります",
    'transferFilesSummary': "{done} 件完了 · {failed} 件失敗 · {pending} 件待機中",
    'transferFileDone': "完了",
    'transferFileFailed': "失敗",
    'transferFilePending': "待機中",
    'transferFileRunning': "コピー中",
    'transferReasonSourceMissing': "元のファイルが見つかりません",
    'transferReasonUnreadableSource': "元のファイルを読み取れませんでした",
    'transferReasonCopyFailed': "コピーできませんでした",
    'transferReasonDestinationWrite': "保存先に書き込めませんでした",
    'transferReasonDiskFull': "空き容量が不足しています",
    'transferReasonParentFolder': "所属するフォルダを作成できませんでした",
    'transferReasonUnexpected': "予期しないエラー",
    'transferReasonMoveFailed': "移動できませんでした",
    'transferOriginalNotRemoved': "コピーされましたが、元の項目を削除できませんでした",
    'transferOriginalsKept': "すべてのファイルがコピーされるまで元のファイルは保持されます",
    'transferFileIncomplete': "保存先に不完全なファイルがあり、再開時に置き換えられます",
    'transferDiscardTitle': "この転送を破棄しますか？",
    'transferDiscardBody': "すでにコピーされたファイルはそのまま残ります。これ以上コピーや削除は行われません。",
    'transferDiscardIncompleteBody': "すでにコピーされたファイルはそのまま残ります。保存先の一部のファイルは不完全であり、これを破棄すると自動的には整理されません。これ以上コピーや削除は行われません。",
    'transferDiscardConfirm': "破棄",
  },
  'ko': {
    'fileOpDiskFullKept': "디스크 공간이 부족합니다 — 이미 복사된 파일은 유지되었습니다. 공간을 확보한 다음 재개하세요.",
    'fileOpDestinationFailing': "대상이 쓰기를 계속 거부하여 전송이 중지되었습니다. 이미 복사된 파일은 유지되었습니다.",
    'fileOpUnfinishedName': "{name} — 완료되지 않음",
    'fileOpFilesDoneOfTotal': "파일 {total}개 중 {done}개 완료",
    'transferStopLock': "볼트가 잠겨 일시 중지됨",
    'transferStopProcessEnded': "앱이 닫혀 중단됨",
    'transferResumeButton': "재개",
    'transferRetryFailedButton': "실패한 파일 다시 시도",
    'transferUnlockToResume': "재개하려면 {name}의 잠금을 해제하세요",
    'transferNamesHidden': "{name}의 잠금이 해제될 때까지 파일 이름이 숨겨집니다",
    'transferFilesSummary': "완료 {done} · 실패 {failed} · 대기 {pending}",
    'transferFileDone': "완료",
    'transferFileFailed': "실패",
    'transferFilePending': "대기 중",
    'transferFileRunning': "복사 중",
    'transferReasonSourceMissing': "원본을 찾을 수 없음",
    'transferReasonUnreadableSource': "원본을 읽을 수 없음",
    'transferReasonCopyFailed': "복사할 수 없음",
    'transferReasonDestinationWrite': "대상에 쓸 수 없음",
    'transferReasonDiskFull': "공간이 부족함",
    'transferReasonParentFolder': "해당 폴더를 만들 수 없음",
    'transferReasonUnexpected': "예기치 않은 오류",
    'transferReasonMoveFailed': "이동할 수 없음",
    'transferOriginalNotRemoved': "복사되었으나 원본을 제거할 수 없음",
    'transferOriginalsKept': "모든 파일이 복사될 때까지 원본이 유지됩니다",
    'transferFileIncomplete': "대상에 불완전한 파일이 있으며 재개 시 교체됩니다",
    'transferDiscardTitle': "이 전송을 버리시겠습니까?",
    'transferDiscardBody': "이미 복사된 파일은 그대로 유지됩니다. 더 이상 복사하거나 제거하지 않습니다.",
    'transferDiscardIncompleteBody': "이미 복사된 파일은 그대로 유지됩니다. 대상의 일부 파일은 불완전한 상태이며, 이를 버리면 자동으로 정리되지 않습니다. 더 이상 복사하거나 제거하지 않습니다.",
    'transferDiscardConfirm': "버리기",
  },
  'pt': {
    'fileOpDiskFullKept': "Disco cheio — os arquivos já copiados foram mantidos. Libere espaço e depois retome.",
    'fileOpDestinationFailing': "O destino continua rejeitando gravações, por isso a transferência foi interrompida. Os arquivos já copiados foram mantidos.",
    'fileOpUnfinishedName': "{name} — não concluído",
    'fileOpFilesDoneOfTotal': "{done} de {total} arquivos concluídos",
    'transferStopLock': "Pausada quando o cofre foi bloqueado",
    'transferStopProcessEnded': "Interrompida quando o app foi fechado",
    'transferResumeButton': "Retomar",
    'transferRetryFailedButton': "Tentar novamente arquivos com falha",
    'transferUnlockToResume': "Desbloqueie {name} para retomar",
    'transferNamesHidden': "Os nomes dos arquivos ficam ocultos até {name} ser desbloqueado",
    'transferFilesSummary': "{done} concluídos · {failed} com falha · {pending} aguardando",
    'transferFileDone': "Concluído",
    'transferFileFailed': "Falha",
    'transferFilePending': "Aguardando",
    'transferFileRunning': "Copiando",
    'transferReasonSourceMissing': "Original não encontrado",
    'transferReasonUnreadableSource': "Não foi possível ler o original",
    'transferReasonCopyFailed': "Não foi possível copiar",
    'transferReasonDestinationWrite': "Não foi possível gravar no destino",
    'transferReasonDiskFull': "Espaço insuficiente",
    'transferReasonParentFolder': "Não foi possível criar a pasta do arquivo",
    'transferReasonUnexpected': "Erro inesperado",
    'transferReasonMoveFailed': "Não foi possível mover",
    'transferOriginalNotRemoved': "Copiado, mas não foi possível remover o original",
    'transferOriginalsKept': "Os originais são mantidos até que cada arquivo tenha sido copiado",
    'transferFileIncomplete': "Arquivo incompleto no destino, substituído quando você retomar",
    'transferDiscardTitle': "Descartar esta transferência?",
    'transferDiscardBody': "Os arquivos já copiados permanecem onde estão. Nada mais será copiado nem removido.",
    'transferDiscardIncompleteBody': "Os arquivos já copiados permanecem onde estão. Alguns arquivos no destino estão incompletos e não serão limpos depois que você descartar isto. Nada mais será copiado nem removido.",
    'transferDiscardConfirm': "Descartar",
  },
  'tr': {
    'fileOpDiskFullKept': "Disk dolu — zaten kopyalanan dosyalar korundu. Yer açın, ardından devam edin.",
    'fileOpDestinationFailing': "Hedef yazma işlemlerini reddetmeye devam ettiği için aktarım durduruldu. Zaten kopyalanan dosyalar korundu.",
    'fileOpUnfinishedName': "{name} — tamamlanmadı",
    'fileOpFilesDoneOfTotal': "{done} / {total} dosya tamamlandı",
    'transferStopLock': "Kasa kilitlendiğinde duraklatıldı",
    'transferStopProcessEnded': "Uygulama kapatıldığında kesintiye uğradı",
    'transferResumeButton': "Devam et",
    'transferRetryFailedButton': "Başarısız dosyaları yeniden dene",
    'transferUnlockToResume': "Devam etmek için {name} kilidini açın",
    'transferNamesHidden': "{name} kilidi açılana kadar dosya adları gizlenir",
    'transferFilesSummary': "{done} tamamlandı · {failed} başarısız · {pending} bekliyor",
    'transferFileDone': "Tamamlandı",
    'transferFileFailed': "Başarısız",
    'transferFilePending': "Bekliyor",
    'transferFileRunning': "Kopyalanıyor",
    'transferReasonSourceMissing': "Orijinal bulunamadı",
    'transferReasonUnreadableSource': "Orijinal okunamadı",
    'transferReasonCopyFailed': "Kopyalanamadı",
    'transferReasonDestinationWrite': "Hedefe yazılamadı",
    'transferReasonDiskFull': "Yeterli alan yok",
    'transferReasonParentFolder': "Klasörü oluşturulamadı",
    'transferReasonUnexpected': "Beklenmeyen hata",
    'transferReasonMoveFailed': "Taşınamadı",
    'transferOriginalNotRemoved': "Kopyalandı, ancak orijinali kaldırılamadı",
    'transferOriginalsKept': "Her dosya kopyalanana kadar orijinaller korunur",
    'transferFileIncomplete': "Hedefte eksik dosya var, devam ettiğinizde değiştirilir",
    'transferDiscardTitle': "Bu aktarımdan vazgeçilsin mi?",
    'transferDiscardBody': "Zaten kopyalanan dosyalar oldukları yerde kalır. Başka hiçbir şey kopyalanmaz veya kaldırılmaz.",
    'transferDiscardIncompleteBody': "Zaten kopyalanan dosyalar oldukları yerde kalır. Hedefteki bazı dosyalar eksiktir ve bundan vazgeçtiğinizde temizlenmez. Başka hiçbir şey kopyalanmaz veya kaldırılmaz.",
    'transferDiscardConfirm': "Vazgeç",
  },
  'uk': {
    'fileOpDiskFullKept': "Диск заповнено — уже скопійовані файли збережено. Звільніть місце, а потім продовжте.",
    'fileOpDestinationFailing': "Призначення постійно відхиляє запис, тому передавання зупинено. Уже скопійовані файли збережено.",
    'fileOpUnfinishedName': "{name} — не завершено",
    'fileOpFilesDoneOfTotal': "Виконано файлів: {done} з {total}",
    'transferStopLock': "Призупинено під час блокування сховища",
    'transferStopProcessEnded': "Перервано під час закриття застосунку",
    'transferResumeButton': "Продовжити",
    'transferRetryFailedButton': "Повторити невдалі файли",
    'transferUnlockToResume': "Розблокуйте {name}, щоб продовжити",
    'transferNamesHidden': "Імена файлів приховано, доки {name} не розблоковано",
    'transferFilesSummary': "Виконано: {done} · Не вдалося: {failed} · Очікує: {pending}",
    'transferFileDone': "Виконано",
    'transferFileFailed': "Не вдалося",
    'transferFilePending': "Очікує",
    'transferFileRunning': "Копіюється",
    'transferReasonSourceMissing': "Оригінал не знайдено",
    'transferReasonUnreadableSource': "Не вдалося прочитати оригінал",
    'transferReasonCopyFailed': "Не вдалося скопіювати",
    'transferReasonDestinationWrite': "Не вдалося записати в місце призначення",
    'transferReasonDiskFull': "Недостатньо місця",
    'transferReasonParentFolder': "Не вдалося створити його папку",
    'transferReasonUnexpected': "Неочікувана помилка",
    'transferReasonMoveFailed': "Не вдалося перемістити",
    'transferOriginalNotRemoved': "Скопійовано, але не вдалося видалити оригінал",
    'transferOriginalsKept': "Оригінали зберігаються, доки не буде скопійовано кожен файл",
    'transferFileIncomplete': "Неповний файл у місці призначення; його буде замінено, коли ви продовжите",
    'transferDiscardTitle': "Прибрати це передавання?",
    'transferDiscardBody': "Уже скопійовані файли залишаться на місці. Більше нічого не копіюватиметься й не видалятиметься.",
    'transferDiscardIncompleteBody': "Уже скопійовані файли залишаться на місці. Деякі файли в місці призначення є неповними та не будуть очищені після того, як ви приберете це передавання. Більше нічого не копіюватиметься й не видалятиметься.",
    'transferDiscardConfirm': "Прибрати",
  },
  'zh': {
    'fileOpDiskFullKept': "磁盘已满 — 已复制的文件已保留。请释放空间，然后继续。",
    'fileOpDestinationFailing': "目标位置持续拒绝写入，因此传输已停止。已复制的文件已保留。",
    'fileOpUnfinishedName': "{name} — 未完成",
    'fileOpFilesDoneOfTotal': "已完成 {done} / {total} 个文件",
    'transferStopLock': "锁定保险库时已暂停",
    'transferStopProcessEnded': "关闭应用时已中断",
    'transferResumeButton': "继续",
    'transferRetryFailedButton': "重试失败的文件",
    'transferUnlockToResume': "解锁 {name} 以继续",
    'transferNamesHidden': "解锁 {name} 前将隐藏文件名",
    'transferFilesSummary': "{done} 已完成 · {failed} 失败 · {pending} 等待中",
    'transferFileDone': "已完成",
    'transferFileFailed': "失败",
    'transferFilePending': "等待中",
    'transferFileRunning': "正在复制",
    'transferReasonSourceMissing': "找不到原始文件",
    'transferReasonUnreadableSource': "无法读取原始文件",
    'transferReasonCopyFailed': "无法复制",
    'transferReasonDestinationWrite': "无法写入目标位置",
    'transferReasonDiskFull': "空间不足",
    'transferReasonParentFolder': "无法创建其所在文件夹",
    'transferReasonUnexpected': "意外错误",
    'transferReasonMoveFailed': "无法移动",
    'transferOriginalNotRemoved': "已复制，但无法移除原始项目",
    'transferOriginalsKept': "在所有文件都复制完成前，原始文件都会保留",
    'transferFileIncomplete': "目标位置存在不完整的文件，继续时将被替换",
    'transferDiscardTitle': "放弃此传输？",
    'transferDiscardBody': "已复制的文件将保留在原位。不会再复制或移除任何内容。",
    'transferDiscardIncompleteBody': "已复制的文件将保留在原位。目标位置中的部分文件不完整，放弃此传输后也不会被清理。不会再复制或移除任何内容。",
    'transferDiscardConfirm': "放弃",
  },
};

void main() async {
  if (enMetadataAndValues.isEmpty) {
    print('No keys defined in "enMetadataAndValues". Nothing to update.');
    return;
  }

  final l10nDir = _findL10nDirectory();
  if (l10nDir == null) {
    stderr.writeln('Error: Could not find directory containing app_en.arb.');
    exit(1);
  }

  print('Targeting l10n directory: ${l10nDir.path}');

  // 1. Update primary language: app_en.arb
  final enFile = File('${l10nDir.path}/app_en.arb');
  if (enFile.existsSync()) {
    _updateArb(enFile, enMetadataAndValues);
    print('Updated: app_en.arb');
  } else {
    stderr.writeln('Error: Main language file app_en.arb not found in ${l10nDir.path}');
    exit(1);
  }

  // 2. Update secondary languages configured in localizedValues
  for (final lang in localizedValues.keys) {
    final file = File('${l10nDir.path}/app_$lang.arb');
    if (!file.existsSync()) {
      print('Notice: app_$lang.arb not found at ${file.path}, skipping.');
      continue;
    }

    final translations = localizedValues[lang] ?? {};
    final Map<String, dynamic> toInsert = {};

    for (final entry in enMetadataAndValues.entries) {
      if (entry.key.startsWith('@')) continue; // Metadata belongs only in app_en.arb
      toInsert[entry.key] = translations[entry.key] ?? entry.value;
    }
    for (final extra in translations.entries) {
      toInsert.putIfAbsent(extra.key, () => extra.value);
    }

    _updateArb(file, toInsert);
    print('Updated: app_$lang.arb');
  }

  print('\nARB files updated successfully.');
  print('Run "flutter gen-l10n" to regenerate localization Dart bindings.');
}

Directory? _findL10nDirectory() {
  final candidates = [
    Directory('lib/l10n'),
    Directory('l10n'),
    Directory('../lib/l10n'),
  ];
  for (final dir in candidates) {
    if (dir.existsSync() && File('${dir.path}/app_en.arb').existsSync()) {
      return dir;
    }
  }
  return null;
}

void _updateArb(File file, Map<String, dynamic> newEntries) {
  final content = file.readAsStringSync();
  final Map<String, dynamic> jsonMap = json.decode(content);

  bool modified = false;
  for (final entry in newEntries.entries) {
    if (jsonMap[entry.key] != entry.value) {
      jsonMap[entry.key] = entry.value;
      modified = true;
    }
  }

  if (modified) {
    const encoder = JsonEncoder.withIndent('  ');
    file.writeAsStringSync('${encoder.convert(jsonMap)}\n');
  }
}