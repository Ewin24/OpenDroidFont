import 'dart:async';
import 'dart:io';
import 'dart:isolate';

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

import '../l10n/app_localizations.dart';
import 'device_rules.dart';
import 'font_metadata.dart';
import 'mtz_package.dart';
import 'native_api.g.dart';
import 'probe_session.dart';

const _bundled = {
  'Comfortaa': (
    'assets/fonts/Comfortaa-Variable.ttf',
    'assets/fonts/Comfortaa-OFL.txt',
  ),
  'Pacifico': (
    'assets/fonts/Pacifico-Regular.ttf',
    'assets/fonts/Pacifico-OFL.txt',
  ),
};

class _Font {
  _Font(
    this.bytes,
    this.meta,
    this.license,
    this.previewFamily, {
    required this.bundled,
  });
  final Uint8List bytes;
  final FontMetadata meta;
  final String? license;
  final String previewFamily;
  final bool bundled;
}

class ProbePage extends StatefulWidget {
  const ProbePage({super.key, required this.api});
  final NativeApi api;

  @override
  State<ProbePage> createState() => _ProbePageState();
}

class _ProbePageState extends State<ProbePage> with WidgetsBindingObserver {
  DeviceInfo? _device;
  SessionStore? _store;
  ProbeSession? _session;
  _Font? _font;
  bool _rightsConfirmed = false;
  bool _includeLicense = true;
  bool _busy = false;
  bool _checkOnResume = false;
  int _loadedFonts = 0;

  AppLocalizations get _l => AppLocalizations.of(context)!;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_run(_start));
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _checkOnResume) {
      _checkOnResume = false;
      unawaited(_run(_check));
    }
  }

  /// Runs one action at a time and turns failures into a visible message.
  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } on Object catch (error) {
      if (mounted) _say(_message(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _message(Object error) => switch (error) {
    FontException(error: FontError.damaged) => _l.errorDamaged,
    FontException(error: FontError.collection) => _l.errorCollection,
    FontException(error: FontError.tooLarge) ||
    PlatformException(code: 'too_large') => _l.errorTooLarge,
    PlatformException(code: 'unsupported_android') => _l.errorAndroid,
    PlatformException(:final message, :final code) => _l.errorGeneric(
      message ?? code,
    ),
    _ => _l.errorGeneric('$error'),
  };

  void _say(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Future<void> _start() async {
    _device = await widget.api.getDeviceInfo();
    final dir = await getApplicationSupportDirectory();
    _store = SessionStore(File('${dir.path}/session.json'));
    _session = await _store!.load();
    await _useBundled(_bundled.keys.first);
    if (_session != null) await _check();
  }

  Future<void> _useBundled(String name) async {
    final (fontAsset, licenseAsset) = _bundled[name]!;
    final data = await rootBundle.load(fontAsset);
    await _useFont(
      Uint8List.sublistView(data),
      license: await rootBundle.loadString(licenseAsset),
    );
  }

  Future<void> _pick() async {
    final picked = await widget.api.pickFontFile(maxFontBytes);
    if (picked != null) await _useFont(await File(picked.path).readAsBytes());
  }

  Future<void> _useFont(Uint8List bytes, {String? license}) async {
    final meta = FontMetadata.parse(bytes);
    final family = 'preview-${_loadedFonts++}';
    await (FontLoader(
      family,
    )..addFont(Future.value(ByteData.sublistView(bytes)))).load();
    final declared = [
      meta.copyright,
      meta.license,
      meta.licenseUrl,
    ].nonNulls.join('\n\n');
    if (!mounted) return;
    setState(() {
      _rightsConfirmed = false;
      _font = _Font(
        bytes,
        meta,
        license ?? (declared.isEmpty ? null : declared),
        family,
        bundled: license != null,
      );
    });
  }

  Future<void> _create() async {
    final font = _font!;
    final meta = font.meta;
    final fileName = mtzFileName(meta.family);
    final dir = await getApplicationSupportDirectory();
    final fontFile = File('${dir.path}/probe-font');
    await fontFile.writeAsBytes(font.bytes, flush: true);

    final previews = await widget.api.renderPreviews(
      fontFile.path,
      meta.family,
      meta.weights,
      meta.isVariable,
    );
    // Captured before applying, to tell a real change from a lookalike.
    final baseline = await widget.api.checkSystemFont(
      fontFile.path,
      meta.isVariable,
    );
    final license = _includeLicense ? font.license : null;
    final mtz = await _package(font.bytes, meta, previews, license);
    final temp = File('${(await getTemporaryDirectory()).path}/package.mtz');
    await temp.writeAsBytes(mtz);
    try {
      await widget.api.saveToDownloads(temp.path, fileName);
    } finally {
      await temp.delete();
    }

    final session = ProbeSession(
      title: meta.family,
      fontPath: fontFile.path,
      fontSha256: sha256.convert(font.bytes).toString(),
      weights: meta.weights,
      isVariable: meta.isVariable,
      licenseIncluded: license != null,
      createdAt: DateTime.now(),
      baseline: baseline,
    );
    await _store!.save(session);
    if (!mounted) return;
    setState(() => _session = session);
    _say(_l.created(fileName));
  }

  // Static so the isolate closure does not capture this State.
  static Future<Uint8List> _package(
    Uint8List font,
    FontMetadata meta,
    List<Uint8List> previews,
    String? license,
  ) => Isolate.run(
    () => buildMtz(
      font: font,
      title: meta.family,
      author: meta.designer ?? meta.family,
      weights: meta.weights,
      previews: previews,
      license: license,
    ),
  );

  Future<void> _openThemes() async {
    _checkOnResume = await widget.api.openThemes();
    if (!_checkOnResume && mounted) _say(_l.themesMissing);
  }

  Future<void> _check() async {
    final session = _session!;
    final check = await widget.api.checkSystemFont(
      session.fontPath,
      session.isVariable,
    );
    session.observe(check, DateTime.now());
    await _store!.save(session);
  }

  Future<void> _answer(TesterAnswer answer) async {
    _session!.observations.last.answer = answer;
    await _store!.save(_session!);
  }

  @override
  Widget build(BuildContext context) {
    final device = _device;
    final font = _font;
    final session = _session;
    return Scaffold(
      appBar: AppBar(
        title: const Text('OpenDroidFont'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: _busy
              ? const LinearProgressIndicator()
              : const SizedBox(height: 4),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(_l.subtitle, style: Theme.of(context).textTheme.titleMedium),
              if (device != null) _deviceSection(device),
              if (font != null) _fontSection(font),
              if (font != null)
                _Section(_l.createTitle, [
                  FilledButton(
                    onPressed: _busy || !(font.bundled || _rightsConfirmed)
                        ? null
                        : () => _run(_create),
                    child: Text(_l.createButton),
                  ),
                ]),
              if (session != null) ...[
                _applySection(session),
                _checkSection(session),
              ],
              if (device != null) _reportSection(buildReport(device, session)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _deviceSection(DeviceInfo device) => _Section(_l.deviceTitle, [
    Text(isXiaomi(device) ? _l.deviceXiaomi : _l.deviceOther),
    Text('${device.manufacturer} ${device.model}'),
    Text(
      '${_l.deviceSystem}: Android ${device.androidVersion}, '
      '${device.hyperOsVersion ?? device.miuiVersion ?? device.buildIncremental}',
    ),
    if (isXiaomi(device)) ...[
      Text('ROM: ${romLabel(romMarket(device.buildIncremental))}'),
      Text('${_l.deviceRegion}: ${device.region ?? '-'}'),
      Text('${_l.deviceThemes}: ${device.themeManagerVersion ?? _l.notFound}'),
    ],
    if (fontsTabMayBeHidden(device)) _Notice(_l.fontsTabHidden),
  ]);

  Widget _fontSection(_Font font) => _Section(_l.fontTitle, [
    Wrap(
      spacing: 8,
      children: [
        for (final name in _bundled.keys)
          ChoiceChip(
            label: Text(name),
            selected: font.bundled && font.meta.family.startsWith(name),
            onSelected: _busy ? null : (_) => _run(() => _useBundled(name)),
          ),
      ],
    ),
    OutlinedButton(
      onPressed: _busy ? null : () => _run(_pick),
      child: Text(_l.fontPick),
    ),
    Text(
      '${font.meta.family} · '
      '${font.meta.isVariable ? _l.fontVariable : _l.fontStatic} · '
      '${font.meta.weights.join(', ')}',
    ),
    Text(
      _l.sampleText,
      style: TextStyle(fontFamily: font.previewFamily, fontSize: 24),
    ),
    if (font.license == null)
      _Notice(_l.fontNoLicense)
    else
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(_l.includeLicense),
        subtitle: Text(_l.includeLicenseHint),
        value: _includeLicense,
        onChanged: (value) => setState(() => _includeLicense = value),
      ),
    if (!font.bundled)
      CheckboxListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(_l.fontRights),
        value: _rightsConfirmed,
        onChanged: (value) => setState(() => _rightsConfirmed = value!),
      ),
  ]);

  Widget _applySection(ProbeSession session) => _Section(_l.applyTitle, [
    _Notice(_l.beforeApply),
    for (final (index, step) in [
      _l.step1,
      _l.step2,
      _l.step3(mtzFileName(session.title)),
      _l.step4(session.title),
      _l.step5,
    ].indexed)
      Text('${index + 1}. $step'),
    Text(_l.stepsNote),
    FilledButton(
      onPressed: _busy ? null : () => _run(_openThemes),
      child: Text(_l.openThemes),
    ),
  ]);

  Widget _checkSection(ProbeSession session) {
    final last = session.observations.lastOrNull;
    return _Section(_l.checkTitle, [
      if (last != null) ...[
        Semantics(
          liveRegion: true,
          child: Text(switch (last.state) {
            DetectedState.applied => _l.stateApplied,
            DetectedState.notApplied => _l.stateNotApplied,
            DetectedState.reverted => _l.stateReverted,
            DetectedState.inconclusive => _l.stateInconclusive,
          }, style: Theme.of(context).textTheme.titleMedium),
        ),
        Text(_l.askTester),
        Wrap(
          spacing: 8,
          children: [
            for (final (answer, label) in [
              (TesterAnswer.applied, _l.answerApplied),
              (TesterAnswer.notApplied, _l.answerNotApplied),
              (TesterAnswer.rejected, _l.answerRejected),
            ])
              ChoiceChip(
                label: Text(label),
                selected: last.answer == answer,
                onSelected: _busy ? null : (_) => _run(() => _answer(answer)),
              ),
          ],
        ),
        if (last.answer == TesterAnswer.rejected) _Notice(_l.rejectedHelp),
        Text(_l.restartHint),
      ],
      OutlinedButton(
        onPressed: _busy ? null : () => _run(_check),
        child: Text(_l.checkButton),
      ),
    ]);
  }

  Widget _reportSection(String report) => _Section(_l.reportTitle, [
    Text(_l.reportNote),
    SelectableText(report, style: Theme.of(context).textTheme.bodySmall),
    OutlinedButton(
      onPressed: () async {
        await Clipboard.setData(ClipboardData(text: report));
        if (mounted) _say(_l.copied);
      },
      child: Text(_l.copyReport),
    ),
  ]);
}

class _Section extends StatelessWidget {
  const _Section(this.title, this.children);
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Semantics(
          header: true,
          child: Text(title, style: Theme.of(context).textTheme.titleLarge),
        ),
        ...children,
      ],
    ),
  );
}

class _Notice extends StatelessWidget {
  const _Notice(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Card.filled(
    margin: EdgeInsets.zero,
    child: Padding(padding: const EdgeInsets.all(12), child: Text(text)),
  );
}
