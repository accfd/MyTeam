import 'package:flutter/material.dart';
import '../../../profile/views/screens/profile_screen.dart';
import '../../models/talent_member_model.dart';

class MemberDetailScreen extends StatelessWidget {
  final TalentMemberModel member;
  final String myUserId;

  const MemberDetailScreen({
    super.key,
    required this.member,
    required this.myUserId,
  });

  @override
  Widget build(BuildContext context) {
    return ProfileScreen(
      idPenggunaOverride: member.idPengguna,
      showAppBar: true,
      visitingMember: member,
    );
  }
}
