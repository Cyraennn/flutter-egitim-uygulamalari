import 'package:flutter/material.dart';

import 'screens/ana_ekran.dart';
import 'tema.dart';

void main() => runApp(const CozBakalimApp());

class CozBakalimApp extends StatelessWidget {
  const CozBakalimApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Çöz Bakalım',
      debugShowCheckedModeBanner: false,
      theme: uygulamaTemasi(),
      home: const AnaEkran(),
    );
  }
}
