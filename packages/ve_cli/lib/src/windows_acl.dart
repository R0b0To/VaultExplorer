/// Enforces a private, user-only ACL on Windows runtime directories (including when `VE_CLI_RUNTIME_DIR`
/// points outside `%LOCALAPPDATA%`). Uses Win32 security APIs with SIDs so behavior is locale-independent
/// and avoids spawning `whoami`/`icacls` subprocesses on every CLI invocation.
library;

import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';

import 'protocol.dart';

const int _tokenQuery = 0x0008;
const int _tokenUser = 1;
const int _winLocalSystemSid = 22;
const int _winBuiltinAdministratorsSid = 26;
const int _seFileObject = 1;
const int _ownerSecurityInformation = 0x00000001;
const int _daclSecurityInformation = 0x00000004;
const int _protectedDaclSecurityInformation = 0x80000000;
const int _aclSizeInformation = 2;
const int _aclRevision = 2;
const int _accessAllowedAceType = 0;
const int _accessDeniedAceType = 1;
const int _systemAuditAceType = 2;
const int _systemAlarmAceType = 3;
const int _objectInheritAce = 0x01;
const int _containerInheritAce = 0x02;
const int _fileAllAccess = 0x001F01FF;
const int _securityMaxSidSize = 68;
const int _accessAllowedAceSidOffset = 8;
const int _aclHeaderSize = 8;
const int _errorSuccess = 0;

final class _AclSizeInfo extends Struct {
  @Uint32()
  external int aceCount;
  @Uint32()
  external int aceBytesInUse;
  @Uint32()
  external int aceBytesFree;
}

typedef _GetCurrentProcessNative = IntPtr Function();
typedef _GetCurrentProcessDart = int Function();
typedef _CloseHandleNative = Int32 Function(IntPtr);
typedef _CloseHandleDart = int Function(int);
typedef _LocalFreeNative = Pointer<Void> Function(Pointer<Void>);
typedef _LocalFreeDart = Pointer<Void> Function(Pointer<Void>);

typedef _OpenProcessTokenNative = Int32 Function(IntPtr, Uint32, Pointer<IntPtr>);
typedef _OpenProcessTokenDart = int Function(int, int, Pointer<IntPtr>);
typedef _GetTokenInfoNative = Int32 Function(IntPtr, Int32, Pointer<Void>, Uint32, Pointer<Uint32>);
typedef _GetTokenInfoDart = int Function(int, int, Pointer<Void>, int, Pointer<Uint32>);
typedef _CreateWellKnownSidNative = Int32 Function(Int32, Pointer<Void>, Pointer<Void>, Pointer<Uint32>);
typedef _CreateWellKnownSidDart = int Function(int, Pointer<Void>, Pointer<Void>, Pointer<Uint32>);
typedef _GetLengthSidNative = Uint32 Function(Pointer<Void>);
typedef _GetLengthSidDart = int Function(Pointer<Void>);
typedef _CopySidNative = Int32 Function(Uint32, Pointer<Void>, Pointer<Void>);
typedef _CopySidDart = int Function(int, Pointer<Void>, Pointer<Void>);
typedef _EqualSidNative = Int32 Function(Pointer<Void>, Pointer<Void>);
typedef _EqualSidDart = int Function(Pointer<Void>, Pointer<Void>);
typedef _GetNamedSecurityInfoNative = Uint32 Function(
  Pointer<Utf16>,
  Int32,
  Uint32,
  Pointer<Pointer<Void>>,
  Pointer<Pointer<Void>>,
  Pointer<Pointer<Void>>,
  Pointer<Pointer<Void>>,
  Pointer<Pointer<Void>>,
);
typedef _GetNamedSecurityInfoDart = int Function(
  Pointer<Utf16>,
  int,
  int,
  Pointer<Pointer<Void>>,
  Pointer<Pointer<Void>>,
  Pointer<Pointer<Void>>,
  Pointer<Pointer<Void>>,
  Pointer<Pointer<Void>>,
);
typedef _SetNamedSecurityInfoNative = Uint32 Function(
  Pointer<Utf16>,
  Int32,
  Uint32,
  Pointer<Void>,
  Pointer<Void>,
  Pointer<Void>,
  Pointer<Void>,
);
typedef _SetNamedSecurityInfoDart = int Function(
  Pointer<Utf16>,
  int,
  int,
  Pointer<Void>,
  Pointer<Void>,
  Pointer<Void>,
  Pointer<Void>,
);
typedef _GetAclInfoNative = Int32 Function(Pointer<Void>, Pointer<Void>, Uint32, Int32);
typedef _GetAclInfoDart = int Function(Pointer<Void>, Pointer<Void>, int, int);
typedef _GetAceNative = Int32 Function(Pointer<Void>, Uint32, Pointer<Pointer<Void>>);
typedef _GetAceDart = int Function(Pointer<Void>, int, Pointer<Pointer<Void>>);
typedef _InitializeAclNative = Int32 Function(Pointer<Void>, Uint32, Uint32);
typedef _InitializeAclDart = int Function(Pointer<Void>, int, int);
typedef _AddAccessAllowedAceExNative = Int32 Function(Pointer<Void>, Uint32, Uint32, Uint32, Pointer<Void>);
typedef _AddAccessAllowedAceExDart = int Function(Pointer<Void>, int, int, int, Pointer<Void>);

class _WinSecurity {
  _WinSecurity()
      : _kernel32 = DynamicLibrary.open('kernel32.dll'),
        _advapi32 = DynamicLibrary.open('advapi32.dll') {
    getCurrentProcess = _kernel32.lookupFunction<_GetCurrentProcessNative, _GetCurrentProcessDart>('GetCurrentProcess');
    closeHandle = _kernel32.lookupFunction<_CloseHandleNative, _CloseHandleDart>('CloseHandle');
    localFree = _kernel32.lookupFunction<_LocalFreeNative, _LocalFreeDart>('LocalFree');
    openProcessToken = _advapi32.lookupFunction<_OpenProcessTokenNative, _OpenProcessTokenDart>('OpenProcessToken');
    getTokenInformation = _advapi32.lookupFunction<_GetTokenInfoNative, _GetTokenInfoDart>('GetTokenInformation');
    createWellKnownSid =
        _advapi32.lookupFunction<_CreateWellKnownSidNative, _CreateWellKnownSidDart>('CreateWellKnownSid');
    getLengthSid = _advapi32.lookupFunction<_GetLengthSidNative, _GetLengthSidDart>('GetLengthSid');
    copySid = _advapi32.lookupFunction<_CopySidNative, _CopySidDart>('CopySid');
    equalSid = _advapi32.lookupFunction<_EqualSidNative, _EqualSidDart>('EqualSid');
    getNamedSecurityInfoW =
        _advapi32.lookupFunction<_GetNamedSecurityInfoNative, _GetNamedSecurityInfoDart>('GetNamedSecurityInfoW');
    setNamedSecurityInfoW =
        _advapi32.lookupFunction<_SetNamedSecurityInfoNative, _SetNamedSecurityInfoDart>('SetNamedSecurityInfoW');
    getAclInformation = _advapi32.lookupFunction<_GetAclInfoNative, _GetAclInfoDart>('GetAclInformation');
    getAce = _advapi32.lookupFunction<_GetAceNative, _GetAceDart>('GetAce');
    initializeAcl = _advapi32.lookupFunction<_InitializeAclNative, _InitializeAclDart>('InitializeAcl');
    addAccessAllowedAceEx =
        _advapi32.lookupFunction<_AddAccessAllowedAceExNative, _AddAccessAllowedAceExDart>('AddAccessAllowedAceEx');
  }

  final DynamicLibrary _kernel32;
  final DynamicLibrary _advapi32;

  late final _GetCurrentProcessDart getCurrentProcess;
  late final _CloseHandleDart closeHandle;
  late final _LocalFreeDart localFree;
  late final _OpenProcessTokenDart openProcessToken;
  late final _GetTokenInfoDart getTokenInformation;
  late final _CreateWellKnownSidDart createWellKnownSid;
  late final _GetLengthSidDart getLengthSid;
  late final _CopySidDart copySid;
  late final _EqualSidDart equalSid;
  late final _GetNamedSecurityInfoDart getNamedSecurityInfoW;
  late final _SetNamedSecurityInfoDart setNamedSecurityInfoW;
  late final _GetAclInfoDart getAclInformation;
  late final _GetAceDart getAce;
  late final _InitializeAclDart initializeAcl;
  late final _AddAccessAllowedAceExDart addAccessAllowedAceEx;

  bool isAllowedSid(Pointer<Void> sid, List<Pointer<Void>> allowed) =>
      allowed.any((candidate) => equalSid(sid, candidate) != 0);

  ({bool trustedOwner, bool privateDacl}) inspect(Pointer<Utf16> pathPtr, List<Pointer<Void>> allowed) {
    final ownerOut = calloc<Pointer<Void>>();
    final daclOut = calloc<Pointer<Void>>();
    final sdOut = calloc<Pointer<Void>>();
    try {
      final rc = getNamedSecurityInfoW(
        pathPtr,
        _seFileObject,
        _ownerSecurityInformation | _daclSecurityInformation,
        ownerOut,
        nullptr,
        daclOut,
        nullptr,
        sdOut,
      );
      if (rc != _errorSuccess) return (trustedOwner: false, privateDacl: false);
      final owner = ownerOut.value;
      final dacl = daclOut.value;
      if (owner == nullptr || !isAllowedSid(owner, allowed)) {
        return (trustedOwner: false, privateDacl: false);
      }
      if (dacl == nullptr) {
        // A NULL DACL grants full access to Everyone.
        return (trustedOwner: true, privateDacl: false);
      }
      final info = calloc<_AclSizeInfo>();
      final aceOut = calloc<Pointer<Void>>();
      try {
        if (getAclInformation(dacl, info.cast(), sizeOf<_AclSizeInfo>(), _aclSizeInformation) == 0) {
          return (trustedOwner: true, privateDacl: false);
        }
        for (var i = 0; i < info.ref.aceCount; i++) {
          if (getAce(dacl, i, aceOut) == 0) return (trustedOwner: true, privateDacl: false);
          final ace = aceOut.value.cast<Uint8>();
          final type = ace[0];
          if (type == _accessDeniedAceType || type == _systemAuditAceType || type == _systemAlarmAceType) {
            continue;
          }
          if (type != _accessAllowedAceType) {
            // Unknown or object/callback allow ACE: treat as non-private and replace.
            return (trustedOwner: true, privateDacl: false);
          }
          final sid = (ace + _accessAllowedAceSidOffset).cast<Void>();
          if (!isAllowedSid(sid, allowed)) return (trustedOwner: true, privateDacl: false);
        }
        return (trustedOwner: true, privateDacl: true);
      } finally {
        calloc.free(info);
        calloc.free(aceOut);
      }
    } finally {
      if (sdOut.value != nullptr) localFree(sdOut.value);
      calloc.free(ownerOut);
      calloc.free(daclOut);
      calloc.free(sdOut);
    }
  }

  bool applyProtectedDacl(Pointer<Utf16> pathPtr, List<Pointer<Void>> allowed) {
    final unique = <Pointer<Void>>[];
    for (final sid in allowed) {
      if (!isAllowedSid(sid, unique)) unique.add(sid);
    }
    var aclSize = _aclHeaderSize;
    for (final sid in unique) {
      aclSize += _accessAllowedAceSidOffset + getLengthSid(sid);
    }
    final newDacl = calloc<Uint8>(aclSize).cast<Void>();
    try {
      if (initializeAcl(newDacl, aclSize, _aclRevision) == 0) return false;
      for (final sid in unique) {
        if (addAccessAllowedAceEx(
              newDacl,
              _aclRevision,
              _objectInheritAce | _containerInheritAce,
              _fileAllAccess,
              sid,
            ) ==
            0) {
          return false;
        }
      }
      final rc = setNamedSecurityInfoW(
        pathPtr,
        _seFileObject,
        _daclSecurityInformation | _protectedDaclSecurityInformation,
        nullptr,
        nullptr,
        newDacl,
        nullptr,
      );
      return rc == _errorSuccess;
    } finally {
      calloc.free(newDacl);
    }
  }

  Pointer<Void> currentUserSid() {
    final tokenOut = calloc<IntPtr>();
    final lenOut = calloc<Uint32>();
    try {
      if (openProcessToken(getCurrentProcess(), _tokenQuery, tokenOut) == 0) {
        throw ApiError(ResultCode.error, 'Cannot inspect the current Windows user token');
      }
      final token = tokenOut.value;
      try {
        getTokenInformation(token, _tokenUser, nullptr, 0, lenOut);
        final needed = lenOut.value;
        if (needed == 0) {
          throw ApiError(ResultCode.error, 'Cannot read the current Windows user SID');
        }
        final buf = calloc<Uint8>(needed);
        try {
          if (getTokenInformation(token, _tokenUser, buf.cast(), needed, lenOut) == 0) {
            throw ApiError(ResultCode.error, 'Cannot read the current Windows user SID');
          }
          // TOKEN_USER starts with PSID User.Sid.
          final sidPtr = buf.cast<Pointer<Void>>().value;
          final sidLen = getLengthSid(sidPtr);
          final copy = calloc<Uint8>(sidLen).cast<Void>();
          if (copySid(sidLen, copy, sidPtr) == 0) {
            calloc.free(copy);
            throw ApiError(ResultCode.error, 'Cannot copy the current Windows user SID');
          }
          return copy;
        } finally {
          calloc.free(buf);
        }
      } finally {
        closeHandle(token);
      }
    } finally {
      calloc.free(tokenOut);
      calloc.free(lenOut);
    }
  }

  Pointer<Void> wellKnownSid(int kind) {
    final sizeOut = calloc<Uint32>()..value = _securityMaxSidSize;
    final sid = calloc<Uint8>(_securityMaxSidSize).cast<Void>();
    try {
      if (createWellKnownSid(kind, nullptr, sid, sizeOut) == 0) {
        calloc.free(sid);
        throw ApiError(ResultCode.error, 'Cannot build Windows well-known SID $kind');
      }
      return sid;
    } finally {
      calloc.free(sizeOut);
    }
  }
}

_WinSecurity? _winSecurity;

/// Ensures [directory] is owned by the current user, SYSTEM, or Administrators, and that its DACL
/// only grants access to those SIDs (with inheritance disabled and OI|CI set so files like `agent.key`
/// are born private). Throws [ApiError] if it cannot verify or enforce this (e.g. owned by another user
/// or on a filesystem without ACLs).
void ensurePrivateWindowsDirectory(String directory) {
  if (!Platform.isWindows) return;
  final sec = _winSecurity ??= _WinSecurity();
  final userSid = sec.currentUserSid();
  final systemSid = sec.wellKnownSid(_winLocalSystemSid);
  final adminsSid = sec.wellKnownSid(_winBuiltinAdministratorsSid);
  final pathPtr = directory.toNativeUtf16();
  final allowed = [userSid, systemSid, adminsSid];
  try {
    final before = sec.inspect(pathPtr, allowed);
    if (!before.trustedOwner) {
      throw ApiError(ResultCode.error, 'Cannot make $directory private to this user');
    }
    if (before.privateDacl) return;
    if (!sec.applyProtectedDacl(pathPtr, allowed)) {
      throw ApiError(ResultCode.error, 'Cannot make $directory private to this user');
    }
    final after = sec.inspect(pathPtr, allowed);
    if (!after.trustedOwner || !after.privateDacl) {
      throw ApiError(ResultCode.error, 'Cannot make $directory private to this user');
    }
  } finally {
    calloc.free(pathPtr);
    calloc.free(userSid);
    calloc.free(systemSid);
    calloc.free(adminsSid);
  }
}
