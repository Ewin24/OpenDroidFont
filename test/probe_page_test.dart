import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opendroidfont/main.dart';
import 'package:opendroidfont/src/native_api.g.dart';

class FakeApi implements NativeApi {
  double similarity = 0.2;
  Uint8List? saved;
  String? savedName;

  @override
  Future<DeviceInfo> getDeviceInfo() async => DeviceInfo(
    manufacturer: 'Xiaomi',
    brand: 'Redmi',
    model: 'Note',
    device: 'note',
    androidVersion: '15',
    sdkInt: 35,
    securityPatch: '2026-01-01',
    buildIncremental: 'OS2.0.6.0.VNFMIXM',
    region: 'CO',
  );

  @override
  Future<List<Uint8List>> renderPreviews(
    String fontPath,
    String title,
    List<int> weights,
    bool variable,
  ) async => List.generate(5, (_) => Uint8List(1));

  @override
  Future<String> saveToDownloads(String sourcePath, String displayName) async {
    saved = File(sourcePath).readAsBytesSync();
    savedName = displayName;
    return 'content://x';
  }

  @override
  Future<bool> openThemes() async => true;

  @override
  Future<SystemFontCheck> checkSystemFont(
    String fontPath,
    bool variable,
  ) async => SystemFontCheck(
    probes: [
      RenderProbe(name: 'default', similarity: similarity, fingerprint: 'f'),
    ],
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('create, open Themes, detect on return, then notice a revert', (
    tester,
  ) async {
    final dir = Directory.systemTemp.createTempSync('odf');
    addTearDown(() => dir.deleteSync(recursive: true));
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (_) async => dir.path,
    );
    tester.platformDispatcher.localesTestValue = [const Locale('es')];
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearAllTestValues);

    final busy = find.byType(LinearProgressIndicator);
    // Real file and isolate work only advances inside runAsync.
    Future<void> settle(Finder expected) async {
      for (
        var i = 0;
        i < 100 && (expected.evaluate().isEmpty || busy.evaluate().isNotEmpty);
        i++
      ) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(expected, findsOneWidget);
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump(const Duration(milliseconds: 400));
    }

    Future<void> tap(String label) async {
      await tester.ensureVisible(find.text(label));
      await tester.pump();
      await tester.tap(find.text(label));
      await tester.pump();
    }

    final api = FakeApi();
    await tester.pumpWidget(ProbeApp(api: api));
    await settle(find.text('Crear y guardar en Descargas'));
    expect(find.textContaining('puede estar oculta'), findsOneWidget);

    await tap('Crear y guardar en Descargas');
    await settle(find.text('Abrir Temas'));
    expect(api.savedName, startsWith('Comfortaa'));
    final names = ZipDecoder().decodeBytes(api.saved!).files.map((f) => f.name);
    expect(
      names,
      containsAll([
        'description.xml',
        'fonts/Roboto-Regular.ttf',
        'LICENSE.txt',
      ]),
    );

    await tap('Abrir Temas');
    await tester.pump();
    api.similarity = 1;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await settle(find.text('Detectada como aplicada'));

    await tap('Xiaomi la rechazó (402)');
    await settle(find.textContaining('no autorizaron el paquete'));

    api.similarity = 0.2;
    await tap('Comprobar de nuevo');
    await settle(find.textContaining('La fuente se revirtió'));
    expect(tester.takeException(), isNull);
  });
}
