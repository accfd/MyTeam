import '../../../../core/utils/validators.dart';

String? validateInvitationMessage(String? value) {
  final lengthError = Validators.validateMinLength(value, 'Pesan ajakan', 20);
  if (lengthError != null) return lengthError;

  final digitsOnlyMessage = value!.trim().replaceAll(RegExp(r'\s'), '');
  if (RegExp(r'^\d+$').hasMatch(digitsOnlyMessage)) {
    return 'Pesan ajakan tidak boleh hanya berisi angka';
  }

  return null;
}
