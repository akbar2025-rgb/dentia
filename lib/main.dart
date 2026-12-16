import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'screens/konsultasi_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const SistemPakarGigiApp());
}

class SistemPakarGigiApp extends StatelessWidget {
  const SistemPakarGigiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sistem Pakar Gigi',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      locale: const Locale('id'),
      supportedLocales: const [Locale('id')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const KonsultasiScreen(),
    );
  }
}
