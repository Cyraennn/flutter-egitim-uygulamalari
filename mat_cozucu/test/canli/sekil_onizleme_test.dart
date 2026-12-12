// Canlı denemenin yazdığı çözümlerdeki şekilleri PNG'ye çizer (göz kontrolü).
// flutter test test/canli/sekil_onizleme_test.dart --update-goldens
//   --dart-define=CIKTI_KLASORU=...
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mat_cozucu/models/cozum.dart';
import 'package:mat_cozucu/widgets/kareli_kagit.dart';
import 'package:mat_cozucu/widgets/sekil_cizimi.dart';

const _cikti = String.fromEnvironment('CIKTI_KLASORU');

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);
  final dosyalar = _cikti.isEmpty
      ? <File>[]
      : Directory(_cikti)
            .listSync()
            .whereType<File>()
            .where((f) => f.path.endsWith('.json'))
            .toList();
  for (final f in dosyalar) {
    testWidgets('önizleme: ${f.uri.pathSegments.last}', (t) async {
      t.view.physicalSize = const Size(1080, 1500);
      t.view.devicePixelRatio = 3;
      addTearDown(t.view.reset);
      final c = Cozum.fromJson(jsonDecode(f.readAsStringSync()));
      expect(c.sekil, isNotNull, reason: 'şekil gelmedi');
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: KareliKagit(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: SekilCizimi(c.sekil!),
              ),
            ),
          ),
        ),
      );
      while (t.takeException() != null) {}
      await expectLater(
        find.byType(SekilCizimi),
        matchesGoldenFile(Uri.file('${f.path}.png')),
      );
    });
  }
}
