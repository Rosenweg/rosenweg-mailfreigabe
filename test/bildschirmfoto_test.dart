// SPDX-License-Identifier: GPL-3.0-or-later
//
// Bildschirmfotos mit den Vorfuehrdaten (Attrappe), nur auf Wunsch:
//   RW_FOTO=$HOME/Downloads flutter test test/bildschirmfoto_test.dart
// Laedt Roboto und die Material-Symbole aus dem Flutter-SDK, sonst zeigen
// Widget-Tests nur Kaesten. Muster: rosenweg-profil.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rosenweg_basis/rosenweg_basis.dart';
import 'package:rosenweg_mailfreigabe/app.dart';
import 'package:rosenweg_mailfreigabe/attrappe.dart';
import 'package:rosenweg_mailfreigabe/seiten/haupt.dart';

final ziel = Platform.environment['RW_FOTO'];

Future<void> schriften() async {
  final sdk = File(Platform.resolvedExecutable).parent.parent.parent.parent.parent.parent.path;
  final ordner = ['$sdk/artifacts/material_fonts', '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts']
      .map(Directory.new)
      .firstWhere((d) => d.existsSync(), orElse: () => Directory('/opt/homebrew/share/flutter/bin/cache/artifacts/material_fonts'));
  Future<void> laden(String familie, List<String> dateien) async {
    final l = FontLoader(familie);
    for (final d in dateien) {
      l.addFont(Future.value(ByteData.sublistView(File('${ordner.path}/$d').readAsBytesSync())));
    }
    await l.load();
  }

  await laden('Roboto', ['Roboto-Regular.ttf', 'Roboto-Medium.ttf', 'Roboto-Bold.ttf']);
  await laden('MaterialIcons', ['MaterialIcons-Regular.otf']);
}

Future<void> foto(WidgetTester t, String datei) async {
  final rb = t.renderObject<RenderRepaintBoundary>(find.byType(RepaintBoundary).first);
  final bild = await t.runAsync(() => rb.toImage(pixelRatio: 2));
  final png = await t.runAsync(() => bild!.toByteData(format: ui.ImageByteFormat.png));
  File('$ziel/$datei').writeAsBytesSync(png!.buffer.asUint8List());
}

void main() {
  setUp(() {
    Benachrichtigung.attrappe = [];
    AppVerweise.attrappe = const Stream.empty();
  });
  setUpAll(() async {
    Protokoll.nurKonsole = true;
    if (ziel != null) await schriften();
  });

  Future<void> zeigen(WidgetTester t, Size groesse, {Phase? phase}) async {
    t.view.physicalSize = groesse * 2;
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    final s = attrappeSitzung(appAngaben, Attrappe());
    await s.starten();
    if (phase != null) s.phase = phase;
    await t.pumpWidget(
      RepaintBoundary(
        child: RosenwegRahmen(
          sitzung: s,
          inhalt: (_) => Haupt(sitzung: s),
        ),
      ),
    );
    await t.runAsync(() => precacheImage(appAngaben.logo!, t.element(find.byType(MaterialApp))));
    await t.runAsync(
      () => precacheImage(const AssetImage('assets/logo/rosenweg-mailfreigabe-klein.png'), t.element(find.byType(MaterialApp))),
    );
    await t.pumpAndSettle();
  }

  testWidgets('Fotos', (t) async {
    await zeigen(t, const Size(412, 860));
    await foto(t, 'rosenweg-mailfreigabe-handy.png');
    await t.tap(
      find.descendant(
        of: find.ancestor(of: find.text('Einladung zur Ausschusssitzung am 9. Dezember'), matching: find.byType(Card)),
        matching: find.text('Freigeben'),
      ),
    );
    await t.pumpAndSettle();
    await foto(t, 'rosenweg-mailfreigabe-rueckfrage.png');
    await t.tap(find.text('Abbrechen'));
    await t.pumpAndSettle();
    (t.state(find.byType(Haupt)) as dynamic).oeffneZiel('mail/41');
    await t.pumpAndSettle();
    await foto(t, 'rosenweg-mailfreigabe-mail.png');
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    await t.tap(find.text('Alle Mails'));
    await t.pumpAndSettle();
    await foto(t, 'rosenweg-mailfreigabe-alle.png');
    await zeigen(t, const Size(1200, 800));
    await foto(t, 'rosenweg-mailfreigabe-station.png');
    await zeigen(t, const Size(412, 860), phase: Phase.abgemeldet);
    await foto(t, 'rosenweg-mailfreigabe-anmelden.png');
  }, skip: ziel == null);
}
