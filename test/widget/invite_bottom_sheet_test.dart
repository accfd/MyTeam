import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:myteam/ui/core/widgets/clay_widgets.dart';
import 'package:myteam/ui/talent_search/utils/invitation_message_validator.dart';

void main() {
  testWidgets(
    'ClayBottomSheetContainer with scrollable ClayTextField does not overflow when keyboard is open',
    (WidgetTester tester) async {
      final controller = TextEditingController(text: 'ayo bergabung');
      addTearDown(controller.dispose);

      String? messageError;

      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(360, 720),
              viewInsets: EdgeInsets.only(bottom: 320),
            ),
            child: Scaffold(
              body: Align(
                alignment: Alignment.bottomCenter,
                child: StatefulBuilder(
                  builder: (context, setState) {
                    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
                    final screenHeight = MediaQuery.sizeOf(context).height;

                    return AnimatedPadding(
                      padding: EdgeInsets.only(bottom: bottomInset),
                      duration: Duration.zero,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxHeight: screenHeight * 0.90,
                        ),
                        child: ClayBottomSheetContainer(
                          child: SingleChildScrollView(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 180),
                                ClayTextField(
                                  controller: controller,
                                  label: 'Pesan Undangan',
                                  errorText: messageError,
                                  prefixIcon: Icons.edit_note_rounded,
                                  maxLines: 3,
                                  onChanged: (val) {
                                    if (messageError != null &&
                                        validateInvitationMessage(val) ==
                                            null) {
                                      setState(() => messageError = null);
                                    }
                                  },
                                ),
                                const SizedBox(height: 14),
                                ClayButton(
                                  label: 'Kirim Undangan',
                                  onPressed: () {
                                    setState(() {
                                      messageError = validateInvitationMessage(
                                        controller.text,
                                      );
                                    });
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Zero overflow exception & error hidden initially despite < 20 chars.
      expect(tester.takeException(), isNull);
      expect(find.text('Pesan ajakan minimal 20 karakter'), findsNothing);

      // Press submit while < 20 chars -> error appears.
      await tester.ensureVisible(find.text('Kirim Undangan'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Kirim Undangan'));
      await tester.pumpAndSettle();
      expect(find.text('Pesan ajakan minimal 20 karakter'), findsOneWidget);

      // Type valid >= 20 char message -> error disappears automatically.
      await tester.enterText(
        find.byType(TextField),
        'ayo bergabung ke tim kami untuk mengisi posisi web developer!',
      );
      await tester.pumpAndSettle();
      expect(find.text('Pesan ajakan minimal 20 karakter'), findsNothing);
    },
  );
}
