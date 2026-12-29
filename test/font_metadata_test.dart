import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:opendroidfont/src/font_metadata.dart';

Uint8List fontBytes(String name) =>
    File('assets/fonts/$name').readAsBytesSync();

Matcher fails(FontError error) =>
    throwsA(isA<FontException>().having((e) => e.error, 'error', error));

void main() {
  group('font metadata', () {
    test('reads a variable font', () {
      final font = FontMetadata.parse(fontBytes('Comfortaa-Variable.ttf'));
      expect(font.family, startsWith('Comfortaa'));
      expect(font.isVariable, isTrue);
      expect(font.weights, [300, 400, 500, 600, 700]);
      expect(font.license, contains('SIL Open Font License'));
    });

    test('reads a static font', () {
      final font = FontMetadata.parse(fontBytes('Pacifico-Regular.ttf'));
      expect(font.family, 'Pacifico');
      expect(font.isVariable, isFalse);
      expect(font.weights, [400]);
    });

    test('rejects collections, garbage and every truncation', () {
      expect(
        () => FontMetadata.parse(
          Uint8List.fromList(ascii.encode('ttcf00000000')),
        ),
        fails(FontError.collection),
      );
      expect(() => FontMetadata.parse(Uint8List(0)), fails(FontError.damaged));
      expect(
        () =>
            FontMetadata.parse(Uint8List.fromList(ascii.encode('not a font'))),
        fails(FontError.damaged),
      );
      final font = fontBytes('Pacifico-Regular.ttf');
      for (var length = 4; length < font.length - 4; length += 4999) {
        expect(
          () => FontMetadata.parse(Uint8List.sublistView(font, 0, length)),
          fails(FontError.damaged),
        );
      }
    });

    test('rejects files over the size limit', () {
      expect(
        () => FontMetadata.parse(Uint8List(maxFontBytes + 1)),
        fails(FontError.tooLarge),
      );
    });
  });
}
