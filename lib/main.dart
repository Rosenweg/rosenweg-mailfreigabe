// SPDX-License-Identifier: GPL-3.0-or-later
import 'package:rosenweg_basis/rosenweg_basis.dart';

import 'abfrage.dart';
import 'app.dart';
import 'attrappe.dart';
import 'seiten/haupt.dart';

/// Abfrage im Hintergrund (Android WorkManager, iOS BGAppRefreshTask): eigener
/// Isolate, meldet still mit der bestehenden Anmeldung an, nie auf geteilten
/// Telefonen. Meldet "Neue Mail wartet auf Freigabe".
@pragma('vm:entry-point')
void hintergrund() => HintergrundAbfrage.ausfuehren(appAngaben, mailAbfrage);

/// rosenwegStarten (rosenweg_basis): Logdatei, Fehlerfang, Anmeldung
/// (Anmeldeschirm mit Karte, QR, Konto in der Gruppenfarbe Technik; an
/// Stationen still per Kerberos; auf geteilten Telefonen ueber Rosenweg
/// Geraet) und der Updater (aus auf Rosenweg-Stationen und mit Rosenweg
/// Geraet). Erst danach kommt [Haupt].
///
/// Die Abfrage im Hintergrund meldet erst [Haupt] beim System an, also nach
/// der Anmeldung; "Abmelden" meldet sie wieder ab.
///
/// push: Meldungen ueber FCM, sonst eigene Verbindung (rosenweg_basis
/// docs/push.md). Der Server meldet jede Mail, die neu auf Freigabe wartet
/// oder erledigt ist (`art: mail`); die Meldung stoesst [mailAbfrage] sofort
/// an, bei offener App laedt die Liste neu ([neueDaten]). Ohne beides bleibt
/// die Abfrage alle 15 Minuten. In der Attrappe nie.
void main() => rosenwegStarten(
  appAngaben,
  (sitzung) => Haupt(sitzung: sitzung, hintergrund: attrappe ? null : () => HintergrundAbfrage.anmelden(appAngaben, hintergrund)),
  sitzung: attrappe ? attrappeSitzung(appAngaben) : null,
  push: attrappe ? null : RosenwegPush(beiNachricht: (_) => neueDaten.value++),
);
