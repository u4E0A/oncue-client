import 'dart:convert';
import 'dart:ffi';
import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;

import 'secure_token_store.dart';

const int _lptr = 0x0040;
const int _cryptProtectUiForbidden = 0x00000001;

final class _DataBlob extends Struct {
  @Uint32()
  external int cbData;

  external Pointer<Uint8> pbData;
}

typedef _LocalAllocNative = Pointer<Void> Function(Uint32 uFlags, IntPtr dwBytes);
typedef _LocalAllocDart = Pointer<Void> Function(int uFlags, int dwBytes);

typedef _LocalFreeNative = Pointer<Void> Function(Pointer<Void> hMem);
typedef _LocalFreeDart = Pointer<Void> Function(Pointer<Void> hMem);

typedef _CryptProtectDataNative = Int32 Function(
  Pointer<_DataBlob> pDataIn,
  Pointer<Void> szDataDescr,
  Pointer<_DataBlob> pOptionalEntropy,
  Pointer<Void> pvReserved,
  Pointer<Void> pPromptStruct,
  Uint32 dwFlags,
  Pointer<_DataBlob> pDataOut,
);
typedef _CryptProtectDataDart = int Function(
  Pointer<_DataBlob> pDataIn,
  Pointer<Void> szDataDescr,
  Pointer<_DataBlob> pOptionalEntropy,
  Pointer<Void> pvReserved,
  Pointer<Void> pPromptStruct,
  int dwFlags,
  Pointer<_DataBlob> pDataOut,
);

typedef _CryptUnprotectDataNative = Int32 Function(
  Pointer<_DataBlob> pDataIn,
  Pointer<Pointer<Void>> ppszDataDescr,
  Pointer<_DataBlob> pOptionalEntropy,
  Pointer<Void> pvReserved,
  Pointer<Void> pPromptStruct,
  Uint32 dwFlags,
  Pointer<_DataBlob> pDataOut,
);
typedef _CryptUnprotectDataDart = int Function(
  Pointer<_DataBlob> pDataIn,
  Pointer<Pointer<Void>> ppszDataDescr,
  Pointer<_DataBlob> pOptionalEntropy,
  Pointer<Void> pvReserved,
  Pointer<Void> pPromptStruct,
  int dwFlags,
  Pointer<_DataBlob> pDataOut,
);

class _Win32Dpapi {
  _Win32Dpapi()
    : _kernel32 = DynamicLibrary.open('kernel32.dll'),
      _crypt32 = DynamicLibrary.open('crypt32.dll') {
    _localAlloc = _kernel32
        .lookupFunction<_LocalAllocNative, _LocalAllocDart>('LocalAlloc');
    _localFree = _kernel32
        .lookupFunction<_LocalFreeNative, _LocalFreeDart>('LocalFree');
    _cryptProtectData = _crypt32
        .lookupFunction<_CryptProtectDataNative, _CryptProtectDataDart>(
          'CryptProtectData',
        );
    _cryptUnprotectData = _crypt32
        .lookupFunction<_CryptUnprotectDataNative, _CryptUnprotectDataDart>(
          'CryptUnprotectData',
        );
  }

  final DynamicLibrary _kernel32;
  final DynamicLibrary _crypt32;
  late final _LocalAllocDart _localAlloc;
  late final _LocalFreeDart _localFree;
  late final _CryptProtectDataDart _cryptProtectData;
  late final _CryptUnprotectDataDart _cryptUnprotectData;

  Pointer<Uint8> _allocBytes(Uint8List bytes) {
    final len = bytes.isEmpty ? 1 : bytes.length;
    final ptr = _localAlloc(_lptr, len).cast<Uint8>();
    if (ptr == nullptr) {
      throw const OSError('LocalAlloc failed for DPAPI buffer');
    }
    if (bytes.isNotEmpty) {
      ptr.asTypedList(bytes.length).setAll(0, bytes);
    }
    return ptr;
  }

  Pointer<_DataBlob> _allocBlobStruct() {
    final ptr = _localAlloc(_lptr, sizeOf<_DataBlob>()).cast<_DataBlob>();
    if (ptr == nullptr) {
      throw const OSError('LocalAlloc failed for DATA_BLOB');
    }
    return ptr;
  }

  Uint8List protect(Uint8List plaintext) {
    Pointer<Uint8> inBuf = nullptr;
    Pointer<_DataBlob> inBlob = nullptr;
    Pointer<_DataBlob> outBlob = nullptr;
    try {
      inBuf = _allocBytes(plaintext);
      inBlob = _allocBlobStruct();
      outBlob = _allocBlobStruct();
      inBlob.ref
        ..cbData = plaintext.length
        ..pbData = inBuf;
      final ok = _cryptProtectData(
        inBlob,
        nullptr,
        nullptr,
        nullptr,
        nullptr,
        _cryptProtectUiForbidden,
        outBlob,
      );
      if (ok == 0) {
        throw const OSError('CryptProtectData failed');
      }
      final outLen = outBlob.ref.cbData;
      final outPtr = outBlob.ref.pbData;
      if (outLen <= 0 || outPtr == nullptr) {
        return Uint8List(0);
      }
      return Uint8List.fromList(outPtr.asTypedList(outLen));
    } finally {
      if (outBlob != nullptr && outBlob.ref.pbData != nullptr) {
        _localFree(outBlob.ref.pbData.cast<Void>());
      }
      if (outBlob != nullptr) _localFree(outBlob.cast<Void>());
      if (inBlob != nullptr) _localFree(inBlob.cast<Void>());
      if (inBuf != nullptr) _localFree(inBuf.cast<Void>());
    }
  }

  Uint8List unprotect(Uint8List ciphertext) {
    Pointer<Uint8> inBuf = nullptr;
    Pointer<_DataBlob> inBlob = nullptr;
    Pointer<_DataBlob> outBlob = nullptr;
    try {
      inBuf = _allocBytes(ciphertext);
      inBlob = _allocBlobStruct();
      outBlob = _allocBlobStruct();
      inBlob.ref
        ..cbData = ciphertext.length
        ..pbData = inBuf;
      final ok = _cryptUnprotectData(
        inBlob,
        nullptr,
        nullptr,
        nullptr,
        nullptr,
        _cryptProtectUiForbidden,
        outBlob,
      );
      if (ok == 0) {
        throw const OSError('CryptUnprotectData failed');
      }
      final outLen = outBlob.ref.cbData;
      final outPtr = outBlob.ref.pbData;
      if (outLen <= 0 || outPtr == nullptr) {
        return Uint8List(0);
      }
      return Uint8List.fromList(outPtr.asTypedList(outLen));
    } finally {
      if (outBlob != nullptr && outBlob.ref.pbData != nullptr) {
        _localFree(outBlob.ref.pbData.cast<Void>());
      }
      if (outBlob != nullptr) _localFree(outBlob.cast<Void>());
      if (inBlob != nullptr) _localFree(inBlob.cast<Void>());
      if (inBuf != nullptr) _localFree(inBuf.cast<Void>());
    }
  }
}

/// Zero-system-residue Windows portable [TokenStore] backed by Win32 DPAPI.
///
/// Encrypted token blobs are stored per server instance strictly inside
/// `<dataDir>/tokens.dpapi.json` with atomic rename writes; neither `%APPDATA%`
/// nor Windows Credential Manager is touched.
class PortableWindowsTokenStore implements TokenStore {
  PortableWindowsTokenStore(
    this.dataDir, {
    Uint8List Function(Uint8List plaintext)? encryptBytes,
    Uint8List Function(Uint8List ciphertext)? decryptBytes,
  }) : _file = File(p.join(dataDir.path, fileName)),
       _encrypt = encryptBytes ?? _defaultDpapi.protect,
       _decrypt = decryptBytes ?? _defaultDpapi.unprotect;

  static const String fileName = 'tokens.dpapi.json';
  static final _Win32Dpapi _defaultDpapi = _Win32Dpapi();

  final Directory dataDir;
  final File _file;
  final Uint8List Function(Uint8List plaintext) _encrypt;
  final Uint8List Function(Uint8List ciphertext) _decrypt;
  Future<void> _writeChain = Future<void>.value();

  Map<String, String> _readMap() {
    try {
      if (!_file.existsSync()) return <String, String>{};
      final raw = _file.readAsStringSync();
      if (raw.trim().isEmpty) return <String, String>{};
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return <String, String>{};
      final out = <String, String>{};
      decoded.forEach((key, value) {
        if (key is String && value is String && value.isNotEmpty) {
          out[key] = value;
        }
      });
      return out;
    } catch (_) {
      return <String, String>{};
    }
  }

  void _writeMap(Map<String, String> map) {
    if (!dataDir.existsSync()) {
      dataDir.createSync(recursive: true);
    }
    if (map.isEmpty) {
      if (_file.existsSync()) {
        _file.deleteSync();
      }
      return;
    }
    final tmp = File('${_file.path}.tmp');
    tmp.writeAsStringSync(jsonEncode(map), flush: true);
    if (_file.existsSync()) {
      try {
        _file.deleteSync();
      } catch (_) {}
    }
    tmp.renameSync(_file.path);
  }

  Future<void> _serialized(Future<void> Function() action) {
    final next = _writeChain.then((_) => action());
    _writeChain = next.catchError((_) {});
    return next;
  }

  @override
  Future<String?> readToken(String instanceId) async {
    await _writeChain;
    final encoded = _readMap()[instanceId];
    if (encoded == null || encoded.isEmpty) return null;
    try {
      final cipherBytes = base64Decode(encoded);
      final plainBytes = _decrypt(cipherBytes);
      final token = utf8.decode(plainBytes);
      return token.isEmpty ? null : token;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> writeToken(String instanceId, String token) {
    return _serialized(() async {
      final map = _readMap();
      final cipherBytes = _encrypt(Uint8List.fromList(utf8.encode(token)));
      map[instanceId] = base64Encode(cipherBytes);
      _writeMap(map);
    });
  }

  @override
  Future<void> deleteToken(String instanceId) {
    return _serialized(() async {
      final map = _readMap();
      if (!map.containsKey(instanceId)) return;
      map.remove(instanceId);
      _writeMap(map);
    });
  }
}
