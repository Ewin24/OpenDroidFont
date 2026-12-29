import 'dart:convert';
import 'dart:io';

import 'device_rules.dart';
import 'native_api.g.dart';

enum DetectedState { applied, notApplied, reverted, inconclusive }

/// What the tester saw in Settings: the ground truth for the detector.
enum TesterAnswer { applied, notApplied, rejected }

// Calibration knob: tune with the similarities collected on real phones.
const appliedSimilarity = 0.97;

DetectedState detectState({
  required SystemFontCheck baseline,
  required SystemFontCheck current,
  required String fontSha256,
  DetectedState? previous,
}) {
  // An exact file match beats any drawing comparison.
  if (current.themeFontSha256 == fontSha256) return DetectedState.applied;
  bool matches(RenderProbe p) => p.similarity >= appliedSimilarity;
  // A probe that already matched before applying proves nothing.
  final useful = {
    for (final p in baseline.probes)
      if (!matches(p)) p.name,
  };
  final probes = current.probes.where((p) => useful.contains(p.name)).toList();
  if (probes.isEmpty) return DetectedState.inconclusive;
  if (probes.any(matches)) return DetectedState.applied;
  return previous == DetectedState.applied || previous == DetectedState.reverted
      ? DetectedState.reverted
      : DetectedState.notApplied;
}

class Observation {
  Observation({
    required this.at,
    required this.state,
    required this.check,
    this.answer,
  });

  factory Observation.fromJson(Map<String, dynamic> json) => Observation(
    at: DateTime.parse(json['at'] as String),
    state: DetectedState.values.byName(json['state'] as String),
    check: _checkFromJson(json['check'] as Map<String, dynamic>),
    answer: json['answer'] == null
        ? null
        : TesterAnswer.values.byName(json['answer'] as String),
  );

  final DateTime at;
  final DetectedState state;
  final SystemFontCheck check;
  TesterAnswer? answer;

  Map<String, dynamic> toJson() => {
    'at': at.toIso8601String(),
    'state': state.name,
    'check': _checkToJson(check),
    'answer': answer?.name,
  };
}

/// One package under test, kept across restarts for the 24 h and 7 day checks.
class ProbeSession {
  ProbeSession({
    required this.title,
    required this.fontPath,
    required this.fontSha256,
    required this.weights,
    required this.isVariable,
    required this.licenseIncluded,
    required this.createdAt,
    required this.baseline,
    List<Observation>? observations,
  }) : observations = observations ?? [];

  factory ProbeSession.fromJson(Map<String, dynamic> json) => ProbeSession(
    title: json['title'] as String,
    fontPath: json['fontPath'] as String,
    fontSha256: json['fontSha256'] as String,
    weights: (json['weights'] as List).cast<int>(),
    isVariable: json['isVariable'] as bool,
    licenseIncluded: json['licenseIncluded'] as bool,
    createdAt: DateTime.parse(json['createdAt'] as String),
    baseline: _checkFromJson(json['baseline'] as Map<String, dynamic>),
    observations: [
      for (final o in json['observations'] as List)
        Observation.fromJson(o as Map<String, dynamic>),
    ],
  );

  final String title;
  final String fontPath;
  final String fontSha256;
  final List<int> weights;
  final bool isVariable;
  final bool licenseIncluded;
  final DateTime createdAt;
  final SystemFontCheck baseline;
  final List<Observation> observations;

  Observation observe(SystemFontCheck check, DateTime at) {
    final observation = Observation(
      at: at,
      check: check,
      state: detectState(
        baseline: baseline,
        current: check,
        fontSha256: fontSha256,
        previous: observations.lastOrNull?.state,
      ),
    );
    observations.add(observation);
    return observation;
  }

  Map<String, dynamic> toJson() => {
    'title': title,
    'fontPath': fontPath,
    'fontSha256': fontSha256,
    'weights': weights,
    'isVariable': isVariable,
    'licenseIncluded': licenseIncluded,
    'createdAt': createdAt.toIso8601String(),
    'baseline': _checkToJson(baseline),
    'observations': [for (final o in observations) o.toJson()],
  };
}

class SessionStore {
  SessionStore(this.file);
  final File file;

  Future<ProbeSession?> load() async {
    if (!await file.exists()) return null;
    try {
      return ProbeSession.fromJson(
        jsonDecode(await file.readAsString()) as Map<String, dynamic>,
      );
    } on Object {
      // Keep unreadable evidence for inspection instead of overwriting it.
      await file.rename('${file.path}.bad');
      return null;
    }
  }

  Future<void> save(ProbeSession session) async {
    final temp = File('${file.path}.tmp');
    await temp.writeAsString(jsonEncode(session.toJson()), flush: true);
    await temp.rename(file.path);
  }
}

/// Plain text the tester reads in full before copying it.
String buildReport(DeviceInfo device, ProbeSession? session) {
  final lines = [
    'OpenDroidFont phase 0 report',
    'Device: ${device.manufacturer} ${device.model} (${device.device})',
    'Android: ${device.androidVersion} (API ${device.sdkInt}), patch ${device.securityPatch}',
    'HyperOS: ${device.hyperOsVersion ?? '-'} | MIUI: ${device.miuiVersion ?? '-'}',
    'Build: ${device.buildIncremental}',
    'ROM: ${romLabel(romMarket(device.buildIncremental))} | Region: ${device.region ?? '-'}',
    'Themes: ${device.themeManagerVersion ?? '-'} | Theme store: ${device.themeStoreVersion ?? '-'}',
  ];
  if (session != null) {
    lines.addAll([
      '',
      'Font: ${session.title} (${session.isVariable ? 'variable' : 'static'}, '
          'weights ${session.weights.join(',')})',
      'License file in package: ${session.licenseIncluded ? 'yes' : 'no'}',
      'Created: ${session.createdAt.toIso8601String()}',
      'Baseline: ${_describe(session.baseline, session)}',
      for (final o in session.observations)
        '${o.at.toIso8601String()} detected=${o.state.name} '
            'tester=${o.answer?.name ?? '-'} ${_describe(o.check, session)}',
    ]);
  }
  return lines.join('\n');
}

String _describe(SystemFontCheck check, ProbeSession session) {
  final file = switch (check.themeFontSha256) {
    null => 'unreadable',
    final sha when sha == session.fontSha256 => 'match',
    _ => 'other',
  };
  return [
    for (final p in check.probes)
      '${p.name}=${p.similarity.toStringAsFixed(3)}/${p.fingerprint}',
    'themeFile=$file',
  ].join(' ');
}

Map<String, dynamic> _checkToJson(SystemFontCheck check) => {
  'themeFontSha256': check.themeFontSha256,
  'probes': [
    for (final p in check.probes)
      {
        'name': p.name,
        'similarity': p.similarity,
        'fingerprint': p.fingerprint,
      },
  ],
};

SystemFontCheck _checkFromJson(Map<String, dynamic> json) => SystemFontCheck(
  themeFontSha256: json['themeFontSha256'] as String?,
  probes: [
    for (final p in (json['probes'] as List).cast<Map<String, dynamic>>())
      RenderProbe(
        name: p['name'] as String,
        similarity: (p['similarity'] as num).toDouble(),
        fingerprint: p['fingerprint'] as String,
      ),
  ],
);
