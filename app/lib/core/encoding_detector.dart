import 'dart:convert';
import 'dart:typed_data';

import 'package:gbk_codec/gbk_codec.dart';

import 'errors.dart';

enum DetectedEncoding {
  utf8,
  gbk,
  latin1,
}

class DecodedText {
  final String text;
  final DetectedEncoding encoding;

  const DecodedText(this.text, this.encoding);
}

class EncodingDetector {
  static DecodedText decode(Uint8List bytes) {
    if (bytes.isEmpty) {
      return const DecodedText('', DetectedEncoding.utf8);
    }

    // 1. Try strict UTF-8 first.
    try {
      final text = utf8.decode(bytes, allowMalformed: false);
      return DecodedText(text, DetectedEncoding.utf8);
    } on FormatException {
      // fallthrough
    }

    // 2. Try GBK (covers GB2312 as well).
    try {
      final text = gbk_bytes.decode(bytes);
      if (_looksLikeText(text)) {
        return DecodedText(text, DetectedEncoding.gbk);
      }
    } catch (_) {
      // fallthrough
    }

    // 3. Last resort: latin1 (1:1 byte mapping). It will never throw but may
    //    produce gibberish. Callers should warn users when this happens.
    final text = latin1.decode(bytes);
    if (_looksLikeText(text)) {
      return DecodedText(text, DetectedEncoding.latin1);
    }

    throw const AppException('无法识别文件编码，请将题库另存为 UTF-8 后重新导入。');
  }

  /// A simple heuristic: if decoding produced many replacement characters or
  /// control characters, the encoding is probably wrong.
  static bool _looksLikeText(String text) {
    if (text.isEmpty) return true;
    final replacementCount = '\uFFFD'.allMatches(text).length;
    return replacementCount < text.length * 0.01;
  }
}
