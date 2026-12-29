import 'native_api.g.dart';

bool isXiaomi(DeviceInfo info) => {
  info.manufacturer.toLowerCase(),
  info.brand.toLowerCase(),
}.any(const {'xiaomi', 'redmi', 'poco'}.contains);

/// ROM market from the build, for example `CN` in `OS4.0.6.0.XHPCNXM` and
/// `MI` (global) in `V14.0.6.0.TLFMIXM`. Null when the build has another shape.
String? romMarket(String buildIncremental) => RegExp(
  r'\.[A-Z0-9]{3}([A-Z]{2})[A-Z0-9]{2}$',
).firstMatch(buildIncremental)?.group(1);

String romLabel(String? market) => switch (market) {
  null => '?',
  'CN' => 'China (CN)',
  'MI' => 'Global (MI)',
  _ => market,
};

/// iFont reports the Fonts tab as visible in India and Indonesia; the only
/// verified device runs a China ROM. Elsewhere it may be hidden.
bool fontsTabMayBeHidden(DeviceInfo info) =>
    isXiaomi(info) &&
    romMarket(info.buildIncremental) != 'CN' &&
    !const {'CN', 'IN', 'ID'}.contains(info.region?.toUpperCase());
