import 'package:flutter/material.dart';
import '../../profile/widgets/profile_screen.dart';
import '../../../data/model/talent_member_model.dart';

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
