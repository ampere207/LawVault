import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as c;
import 'package:cryptography/cryptography.dart';

/// Encrypted container for a queued capture file (spec §12.3: files in the queue are encrypted at rest).
///
/// Layout `LVQ1`: 8-byte header (`LVQ1` + plaintext chunk size, u32 BE), then one record per plaintext chunk:
/// 12-byte random nonce ‖ AES-256-GCM ciphertext ‖ 16-byte tag. The chunk index (u64 BE) is the AAD, so chunks
/// cannot be reordered or swapped between positions. Plaintext offset → chunk is arithmetic, which lets an
/// interrupted tus upload resume from any server offset without decrypting the whole file.
class QueueCipher {
  QueueCipher(this._key, {this.chunkSize = 1 << 20});

  final SecretKey _key;
  final int chunkSize;
  static final _aes = AesGcm.with256bits();
  static const List<int> _magic = [0x4C, 0x56, 0x51, 0x31]; // LVQ1
  static const _header = 8;
  static const int _overhead = 12 + 16;

  int get _record => chunkSize + _overhead;

  static Uint8List _aad(int index) =>
      (ByteData(8)..setUint64(0, index)).buffer.asUint8List();

  static Uint8List randomKey() {
    final r = Random.secure();
    return Uint8List.fromList(List<int>.generate(32, (_) => r.nextInt(256)));
  }

  /// Encrypts [src] into [dst] in one pass and returns the plaintext SHA-256 (lowercase hex) and size.
  Future<({String sha256, int size})> seal(
    File src,
    File dst, {
    void Function(int bytes)? onProgress,
  }) async {
    final digest = _Sink();
    final hash = c.sha256.startChunkedConversion(digest);
    final out = dst.openWrite();
    final header = ByteData(_header)..setUint32(4, chunkSize);
    for (var i = 0; i < 4; i++) {
      header.setUint8(i, _magic[i]);
    }
    out.add(header.buffer.asUint8List());
    var index = 0;
    var size = 0;
    final pending = BytesBuilder(copy: false);

    Future<void> flush(Uint8List plain) async {
      final box = await _aes.encrypt(
        plain,
        secretKey: _key,
        nonce: _aes.newNonce(),
        aad: _aad(index++),
      );
      out
        ..add(box.nonce)
        ..add(box.cipherText)
        ..add(box.mac.bytes);
    }

    try {
      await for (final piece in src.openRead()) {
        hash.add(piece);
        size += piece.length;
        pending.add(piece);
        while (pending.length >= chunkSize) {
          final all = pending.takeBytes();
          await flush(Uint8List.sublistView(all, 0, chunkSize));
          if (all.length > chunkSize) {
            pending.add(Uint8List.sublistView(all, chunkSize));
          }
        }
        onProgress?.call(size);
      }
      if (pending.isNotEmpty) await flush(pending.takeBytes());
    } finally {
      await out.close();
    }
    hash.close();
    return (sha256: digest.value.toString(), size: size);
  }

  /// Plaintext bytes [offset, offset+length) of an LVQ1 file, verifying every chunk it touches.
  Future<Uint8List> read(File enc, int offset, int length) async {
    final raf = await enc.open();
    try {
      final head = await raf.read(_header);
      if (head.length < _header ||
          !List.generate(4, (i) => head[i] == _magic[i]).every((x) => x) ||
          ByteData.sublistView(head).getUint32(4) != chunkSize) {
        throw const FileSystemException('not an LVQ1 file for this chunk size');
      }
      final out = BytesBuilder(copy: false);
      var pos = offset;
      final end = offset + length;
      while (pos < end) {
        final index = pos ~/ chunkSize;
        await raf.setPosition(_header + index * _record);
        final rec = await raf.read(_record);
        if (rec.length <= _overhead) break;
        final plain = await _aes.decrypt(
          SecretBox(
            Uint8List.sublistView(rec, 12, rec.length - 16),
            nonce: Uint8List.sublistView(rec, 0, 12),
            mac: Mac(Uint8List.sublistView(rec, rec.length - 16)),
          ),
          secretKey: _key,
          aad: _aad(index),
        );
        final from = pos - index * chunkSize;
        final to = min(plain.length, end - index * chunkSize);
        if (from >= to) break;
        out.add(Uint8List.sublistView(Uint8List.fromList(plain), from, to));
        pos = index * chunkSize + to;
      }
      return out.takeBytes();
    } finally {
      await raf.close();
    }
  }
}

class _Sink implements Sink<c.Digest> {
  late c.Digest value;
  @override
  void add(c.Digest data) => value = data;
  @override
  void close() {}
}
