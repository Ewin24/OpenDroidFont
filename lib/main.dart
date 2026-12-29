import 'package:flutter/material.dart';

import 'l10n/app_localizations.dart';
import 'src/native_api.g.dart';
import 'src/probe_page.dart';

void main() => runApp(ProbeApp(api: NativeApi()));

class ProbeApp extends StatelessWidget {
  const ProbeApp({super.key, required this.api});
  final NativeApi api;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'OpenDroidFont',
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    theme: ThemeData(colorSchemeSeed: const Color(0xFF0B6E4F)),
    darkTheme: ThemeData(
      colorSchemeSeed: const Color(0xFF0B6E4F),
      brightness: Brightness.dark,
    ),
    home: ProbePage(api: api),
  );
}
