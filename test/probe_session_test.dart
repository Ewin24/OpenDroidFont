import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:opendroidfont/src/native_api.g.dart';
import 'package:opendroidfont/src/probe_session.dart';

SystemFontCheck check(double similarity, {String? sha}) => SystemFontCheck(
  probes: [
    RenderProbe(name: 'default', similarity: similarity, fingerprint: 'f'),
  ],
  themeFontSha256: sha,
);

DeviceInfo device({
  String brand = 'Redmi',
  String build = 'OS2.0.6.0.VNFMIXM',
  String? region = 'CO',
}) => DeviceInfo(
  manufacturer: brand == 'Redmi' ? 'Xiaomi' : brand,
  brand: brand,
  model: 'm',
  device: 'd',
  androidVersion: '15',
  sdkInt: 35,
  securityPatch: '2026-01-01',
  buildIncremental: build,
  region: region,
);

void main() {
  group('detection', () {
    DetectedState detect(
      SystemFontCheck current, {
      SystemFontCheck? baseline,
      DetectedState? previous,
    }) => detectState(
      baseline: baseline ?? check(0.3),
      current: current,
      fontSha256: 'sha',
      previous: previous,
    );

    test('compares the drawing', () {
      expect(detect(check(0.99)), DetectedState.applied);
      expect(detect(check(0.3)), DetectedState.notApplied);
    });

    test('reports a revert only after having detected the font', () {
      expect(
        detect(check(0.3), previous: DetectedState.applied),
        DetectedState.reverted,
      );
      expect(
        detect(check(0.3), previous: DetectedState.notApplied),
        DetectedState.notApplied,
      );
    });

    test('is inconclusive when the system already looked like the font', () {
      expect(detect(check(1), baseline: check(1)), DetectedState.inconclusive);
    });

    test('trusts an exact theme file over the drawing', () {
      expect(
        detect(check(0.3, sha: 'sha'), baseline: check(1)),
        DetectedState.applied,
      );
    });
  });

  group('session', () {
    late Directory dir;
    setUp(() => dir = Directory.systemTemp.createTempSync('odf'));
    tearDown(() => dir.deleteSync(recursive: true));

    ProbeSession session() => ProbeSession(
      title: 'Pacifico',
      fontPath: '/font',
      fontSha256: 'sha',
      weights: [400],
      isVariable: false,
      licenseIncluded: true,
      createdAt: DateTime.utc(2026),
      baseline: check(0.3),
    );

    test('survives a restart and shows up in the report', () async {
      final store = SessionStore(File('${dir.path}/s.json'));
      expect(await store.load(), isNull);
      final original = session()
        ..observe(check(1), DateTime.utc(2026)).answer = TesterAnswer.applied
        ..observe(check(0.3), DateTime.utc(2026, 1, 2));
      await store.save(original);
      final loaded = (await store.load())!;
      expect(loaded.toJson(), original.toJson());
      expect(loaded.observations.last.state, DetectedState.reverted);
      final report = buildReport(device(), loaded);
      expect(report, contains('ROM: Global (MI) | Region: CO'));
      expect(report, contains('detected=applied tester=applied'));
      expect(report, contains('detected=reverted tester=-'));
    });

    test('keeps an unreadable file instead of losing it', () async {
      final file = File('${dir.path}/s.json')..writeAsStringSync('{broken');
      expect(await SessionStore(file).load(), isNull);
      expect(File('${file.path}.bad').existsSync(), isTrue);
    });
  });
}
