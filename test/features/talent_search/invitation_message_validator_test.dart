import 'package:flutter_test/flutter_test.dart';
import 'package:myteam/features/talent_search/utils/invitation_message_validator.dart';

void main() {
  test('requires a non-empty invitation message with 20 characters', () {
    expect(validateInvitationMessage(null), 'Pesan ajakan wajib diisi');
    expect(validateInvitationMessage('   '), 'Pesan ajakan wajib diisi');
    expect(validateInvitationMessage('Ajak bergabung bersama'), isNull);
    expect(validateInvitationMessage('abcdefghijklmnopqrst'), isNull);
    expect(
      validateInvitationMessage('1234567890123456789'),
      'Pesan ajakan minimal 20 karakter',
    );
  });

  test('rejects messages containing only digits, including spaced digits', () {
    expect(
      validateInvitationMessage('12345678901234567890'),
      'Pesan ajakan tidak boleh hanya berisi angka',
    );
    expect(
      validateInvitationMessage('1234567890 1234567890'),
      'Pesan ajakan tidak boleh hanya berisi angka',
    );
    expect(validateInvitationMessage('Ajak bergabung 1234567890123'), isNull);
  });
}
