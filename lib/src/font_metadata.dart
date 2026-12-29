import 'dart:convert';
import 'dart:typed_data';

const maxFontBytes = 50 * 1024 * 1024;

enum FontError { damaged, collection, tooLarge }

class FontException implements Exception {
  const FontException(this.error);
  final FontError error;

  @override
  String toString() => 'FontException: ${error.name}';
}

class FontMetadata {
  const FontMetadata({
    required this.family,
    required this.weights,
    required this.isVariable,
    this.designer,
    this.copyright,
    this.license,
    this.licenseUrl,
  });

  /// Reads an untrusted TTF or OTF. Every offset is bounds-checked: anything
  /// out of range surfaces as [FontError.damaged].
  factory FontMetadata.parse(Uint8List bytes) {
    if (bytes.length > maxFontBytes) {
      throw const FontException(FontError.tooLarge);
    }
    try {
      return _parse(bytes);
    } on RangeError {
      throw const FontException(FontError.damaged);
    }
  }

  final String family;

  /// Weight stops for `<fontWeight>`, ascending and never empty.
  final List<int> weights;

  /// True only when the font has a weight axis.
  final bool isVariable;
  final String? designer;
  final String? copyright;
  final String? license;
  final String? licenseUrl;

  static FontMetadata _parse(Uint8List bytes) {
    final data = ByteData.sublistView(bytes);
    final magic = data.getUint32(0);
    if (magic == 0x74746366) throw const FontException(FontError.collection);
    // TrueType, "true" (Apple TrueType) and "OTTO" (CFF outlines).
    if (magic != 0x00010000 && magic != 0x74727565 && magic != 0x4F54544F) {
      throw const FontException(FontError.damaged);
    }

    final tables = <String, ByteData>{};
    final count = data.getUint16(4);
    for (var i = 0; i < count; i++) {
      final record = 12 + i * 16;
      final tag = latin1.decode(
        Uint8List.sublistView(bytes, record, record + 4),
      );
      final offset = data.getUint32(record + 8);
      final length = data.getUint32(record + 12);
      tables[tag] = ByteData.sublistView(bytes, offset, offset + length);
    }

    final hasOutlines = ['glyf', 'CFF ', 'CFF2'].any(tables.containsKey);
    final name = tables['name'];
    if (name == null || !tables.containsKey('cmap') || !hasOutlines) {
      throw const FontException(FontError.damaged);
    }

    final names = _names(name);
    final family = names[16] ?? names[1];
    if (family == null) throw const FontException(FontError.damaged);

    final axisWeights = tables['fvar'] == null
        ? null
        : _weightAxis(tables['fvar']!);
    final os2 = tables['OS/2'];
    final staticWeight = os2 == null ? 400 : os2.getUint16(4);
    return FontMetadata(
      family: family,
      weights:
          axisWeights ??
          [staticWeight >= 1 && staticWeight <= 1000 ? staticWeight : 400],
      isVariable: axisWeights != null,
      designer: names[9] ?? names[8],
      copyright: names[0],
      license: names[13],
      licenseUrl: names[14],
    );
  }

  /// Name records by ID, preferring English over other languages.
  static Map<int, String> _names(ByteData table) {
    final result = <int, String>{};
    final english = <int>{};
    final count = table.getUint16(2);
    final storage = table.getUint16(4);
    for (var i = 0; i < count; i++) {
      final record = 6 + i * 12;
      final platform = table.getUint16(record);
      if (platform != 3 && platform != 1 && platform != 0) continue;
      final language = table.getUint16(record + 4);
      final id = table.getUint16(record + 6);
      final isEnglish = platform == 3 && language == 0x409;
      if (english.contains(id) || (result.containsKey(id) && !isEnglish)) {
        continue;
      }

      final length = table.getUint16(record + 8);
      final start = storage + table.getUint16(record + 10);
      final raw = Uint8List.sublistView(table, start, start + length);
      final text = platform == 1
          ? latin1.decode(raw)
          : String.fromCharCodes([
              for (var j = 0; j + 1 < raw.length; j += 2)
                raw[j] << 8 | raw[j + 1],
            ]);
      if (text.trim().isEmpty) continue;
      result[id] = text.trim();
      if (isEnglish) english.add(id);
    }
    return result;
  }

  /// Named weights of the `wght` axis, or null when the font has no such axis.
  static List<int>? _weightAxis(ByteData table) {
    final axesOffset = table.getUint16(4);
    final axisCount = table.getUint16(8);
    final axisSize = table.getUint16(10);
    final instanceCount = table.getUint16(12);
    final instanceSize = table.getUint16(14);
    for (var axis = 0; axis < axisCount; axis++) {
      final at = axesOffset + axis * axisSize;
      if (table.getUint32(at) != 0x77676874) continue; // 'wght'
      final min = (table.getInt32(at + 4) / 65536).ceil();
      final max = (table.getInt32(at + 12) / 65536).floor();
      final instances = axesOffset + axisCount * axisSize;
      final weights = <int>{
        for (var i = 0; i < instanceCount; i++)
          (table.getInt32(instances + i * instanceSize + 4 + axis * 4) / 65536)
              .round(),
      };
      if (weights.isEmpty) {
        weights.addAll([
          for (var w = 100; w <= 900; w += 100)
            if (w >= min && w <= max) w,
        ]);
      }
      final valid = weights.where((w) => w >= 1 && w <= 1000).toList()..sort();
      return valid.isEmpty ? [400] : valid;
    }
    return null;
  }
}
