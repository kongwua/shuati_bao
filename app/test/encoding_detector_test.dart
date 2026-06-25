import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:gbk_codec/gbk_codec.dart';
import 'package:shuati_bao/core/encoding_detector.dart';

void main() {
  group('EncodingDetector', () {
    test('decodes UTF-8 bytes as UTF-8', () {
      final bytes = Uint8List.fromList(utf8.encode('一.选择题\n1. 题干\n答案：A'));
      final result = EncodingDetector.decode(bytes);
      expect(result.encoding, DetectedEncoding.utf8);
      expect(result.text, contains('题干'));
    });

    test('decodes GBK bytes as GBK', () {
      final text = '一.选择题\n1. 题干\n答案：A';
      final bytes = Uint8List.fromList(gbk_bytes.encode(text));
      final result = EncodingDetector.decode(bytes);
      expect(result.encoding, DetectedEncoding.gbk);
      expect(result.text, contains('题干'));
    });

    test('decodes fixture template.txt using correct encoding', () {
      final file = File('assets/fixtures/template.txt');
      final bytes = file.readAsBytesSync();
      final result = EncodingDetector.decode(bytes);
      expect(result.text, contains('选择题'));
    });
  });
}
