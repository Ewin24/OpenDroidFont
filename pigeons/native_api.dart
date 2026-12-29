// Regenerate with: dart run pigeon --input pigeons/native_api.dart
import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    dartOut: 'lib/src/native_api.g.dart',
    kotlinOut: 'android/app/src/main/kotlin/dev/opendroidfont/NativeApi.g.kt',
    kotlinOptions: KotlinOptions(package: 'dev.opendroidfont'),
    dartPackageName: 'opendroidfont',
  ),
)
class DeviceInfo {
  late String manufacturer;
  late String brand;
  late String model;
  late String device;
  late String androidVersion;
  late int sdkInt;
  late String securityPatch;
  late String buildIncremental;
  String? hyperOsVersion;
  String? miuiVersion;
  String? region;
  String? themeManagerVersion;
  String? themeStoreVersion;
}

class PickedFile {
  late String path;
  late String name;
}

/// How closely one way of drawing system text matches the chosen font.
class RenderProbe {
  late String name;

  /// 0 (nothing in common) to 1 (identical pixels).
  late double similarity;

  /// Hash of the system text alone, to notice any font change.
  late String fingerprint;
}

class SystemFontCheck {
  late List<RenderProbe> probes;

  /// SHA-256 of the font file Themes left in place, if it can be read.
  String? themeFontSha256;
}

@HostApi()
abstract class NativeApi {
  DeviceInfo getDeviceInfo();

  /// Copies the chosen file into the app cache. Returns null if cancelled.
  @asyncCallback
  PickedFile? pickFontFile(int maxBytes);

  /// Four 1080x1920 JPEG cards followed by one 285x74 PNG thumbnail.
  @asyncCallback
  List<Uint8List> renderPreviews(
    String fontPath,
    String title,
    List<int> weights,
    bool variable,
  );

  /// Returns the content URI of the file created in Downloads.
  @asyncCallback
  String saveToDownloads(String sourcePath, String displayName);

  /// Returns false when no Themes app can be opened.
  bool openThemes();

  @asyncCallback
  SystemFontCheck checkSystemFont(String fontPath, bool variable);
}
