import 'package:flutter_test/flutter_test.dart';
import 'package:opendroidfont/src/device_rules.dart';
import 'package:opendroidfont/src/native_api.g.dart';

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
  group('device rules', () {
    test('recognizes Xiaomi brands', () {
      expect(isXiaomi(device()), isTrue);
      expect(isXiaomi(device(brand: 'samsung')), isFalse);
    });

    test('reads the ROM market from the build', () {
      expect(romMarket('OS4.0.6.0.XHPCNXM'), 'CN');
      expect(romMarket('V14.0.6.0.TLFMIXM'), 'MI');
      expect(romMarket('S928BXXU4AXL1'), isNull);
    });

    test('warns about a hidden Fonts tab only where it may happen', () {
      expect(fontsTabMayBeHidden(device()), isTrue);
      expect(fontsTabMayBeHidden(device(region: 'in')), isFalse);
      expect(fontsTabMayBeHidden(device(build: 'OS4.0.6.0.XHPCNXM')), isFalse);
      expect(fontsTabMayBeHidden(device(brand: 'samsung')), isFalse);
    });
  });
}
