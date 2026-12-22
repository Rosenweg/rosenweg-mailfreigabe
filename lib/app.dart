// SPDX-License-Identifier: GPL-3.0-or-later
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:rosenweg_basis/rosenweg_basis.dart';

/// Angaben der App fuer rosenweg_basis.
///
/// kennung = applicationId (Android) = Bundle-ID (iOS/macOS) = GTK-ID (Linux)
/// = Schema des Ruecksprungs (ch.rosenweg4303.mailfreigabe:/anmeldung, in Authentik
/// bei rosenweg-apps eintragen) = Paket im App-Katalog (/apps, Updater).
const appAngaben = RosenwegApp(
  kennung: 'ch.rosenweg4303.mailfreigabe',
  name: 'Rosenweg Mail-Freigabe',
  ordner: 'rosenweg-mailfreigabe',
  beschreibung: 'Mails der Verwaltung prüfen und freigeben – mit Benachrichtigung, sobald eine wartet.',
  quelle: 'https://github.com/Rosenweg/rosenweg-mailfreigabe',
  logo: AssetImage('assets/logo/rosenweg-mailfreigabe-512.png'),
  // Farbe des Anmeldeschirms wie der Logo-Grund (assets/logo/erzeugen.sh GRUPPE);
  // neue-app.sh setzt sie aus werkzeug/logo/flutter-apps.txt
  // Zwei Stufen (Entscheid Stefan 02.12.2026): Freigeber nach Freigabe-Regel blau, Technik und
  // Praesident gruen (sie sehen und geben alle Mails frei, GET /api/verwaltung-mail-queue/zur-freigabe).
  gruppe: RosenwegGruppe.verwaltung,
  farbGruppen: {RosenwegGruppe.technik},
);

/// --dart-define=RW_ATTRAPPE=1: ohne Anmeldung und ohne Server, mit
/// erfundenen Vorfuehrdaten (Entwicklung, Bildschirmfotos, Tests).
const attrappe = bool.fromEnvironment('RW_ATTRAPPE');

/// Zaehlt Push-Meldungen bei offener App (main.dart, `RosenwegPush.beiNachricht`):
/// die Hauptseite laedt dann neu.
final neueDaten = ValueNotifier<int>(0);
