import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:myteam/data/model/team_model.dart';
import 'package:myteam/ui/team_management/widgets/team_card.dart';

void main() {
  testWidgets('TeamCard displays team info, owner badge, and pending count', (
    tester,
  ) async {
    var tapped = false;
    const team = TeamModel(
      idTim: 'tim_01',
      idPengguna: 'usr_01',
      namaTim: 'Garuda AI',
      namaKegiatan: 'Gemastik 2026',
      kategoriKegiatan: 'Lomba',
      deskripsi: 'Tim AI',
      statusTim: 'terbuka',
      isOwner: true,
      pendingApplicationsCount: 3,
      kebutuhanTim: [
        KebutuhanTimModel(
          posisiDibutuhkan: 'UI/UX',
          keahlianDibutuhkan: 'Figma',
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 180,
            height: 248,
            child: TeamCard(
              team: team,
              onTap: () => tapped = true,
            ),
          ),
        ),
      ),
    );

    expect(find.text('Garuda AI'), findsOneWidget);
    expect(find.text('Gemastik 2026'), findsOneWidget);
    expect(find.text('Pemilik'), findsOneWidget);
    expect(find.text('3 Pelamar'), findsOneWidget);

    await tester.tap(find.text('Garuda AI'));
    await tester.pump();
    expect(tapped, isTrue);
  });
}
