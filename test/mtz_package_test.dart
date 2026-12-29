import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opendroidfont/src/mtz_package.dart';

Uint8List fontBytes(String name) =>
    File('assets/fonts/$name').readAsBytesSync();

void main() {
  group('mtz package', () {
    final previews = [for (final n in previewNames) utf8.encode(n)];

    test('has the layout Themes expects and an untouched font', () {
      final font = fontBytes('Comfortaa-Variable.ttf');
      final zip = ZipDecoder().decodeBytes(
        buildMtz(
          font: font,
          title: 'Comfortaa',
          author: 'Someone',
          weights: [300, 700],
          previews: previews,
          license: 'OFL ©',
        ),
        verify: true,
      );
      expect(zip.files.map((f) => f.name), [
        'description.xml',
        'fonts/Roboto-Regular.ttf',
        ...previewNames,
        'LICENSE.txt',
      ]);
      expect(zip.findFile('fonts/Roboto-Regular.ttf')!.readBytes(), font);
      expect(utf8.decode(zip.findFile('LICENSE.txt')!.readBytes()!), 'OFL ©');
      expect(
        utf8.decode(zip.findFile('description.xml')!.readBytes()!),
        contains('<fontWeight>300,700</fontWeight>'),
      );
    });

    test('leaves the license out when not requested', () {
      final zip = ZipDecoder().decodeBytes(
        buildMtz(
          font: Uint8List(1),
          title: 't',
          author: 'a',
          weights: [400],
          previews: previews,
        ),
      );
      expect(zip.findFile('LICENSE.txt'), isNull);
    });

    test('font names cannot break out of the XML or the file name', () {
      final xml = themeDescription(
        title: 'A]]><x>\u0001',
        author: 'b',
        weights: [400],
      );
      expect(xml, contains('<title><![CDATA[A]]]]><![CDATA[><x>]]></title>'));
      expect(mtzFileName('../../Mi Fuente ñ/'), 'Mi-Fuente-ñ.mtz');
      expect(mtzFileName('///'), 'font.mtz');
    });
  });
}
