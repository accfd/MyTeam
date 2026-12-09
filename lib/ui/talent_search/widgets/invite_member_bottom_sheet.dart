import 'package:flutter/material.dart';
import '../../../data/model/talent_member_model.dart';
import '../../../data/services/talent_search_service.dart';
import '../../../data/services/team_management_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/clay_widgets.dart';
import '../utils/invitation_message_validator.dart';

/// Bottom Sheet Undang ke Tim — mengikuti desain Stitch
/// ("MyTeam — Undang ke Tim" & "MyTeam — Undang ke Tim (Duplikat)")
class InviteMemberBottomSheet extends StatefulWidget {
  final TalentMemberModel member;

  const InviteMemberBottomSheet({super.key, required this.member});

  @override
  State<InviteMemberBottomSheet> createState() =>
      _InviteMemberBottomSheetState();
}

class _InviteMemberBottomSheetState extends State<InviteMemberBottomSheet> {
  final _msgCtrl = TextEditingController();
  List<Map<String, dynamic>> _myTeams = [];
  bool _loadingTeams = true;
  String? _teamsErrorMsg;
  String? _selectedTeamId;
  String? _selectedPosition;
  String? _messageError;
  String? _inlineError;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _loadMyTeams();
    _msgCtrl.addListener(() {
      final clearMessageError = _messageError != null &&
          validateInvitationMessage(_msgCtrl.text) == null;
      if (_inlineError != null || clearMessageError) {
        setState(() {
          _inlineError = null;
          if (clearMessageError) _messageError = null;
        });
      }
    });
  }

  @override
  void dispose() {
    _msgCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadMyTeams() async {
    setState(() {
      _loadingTeams = true;
      _teamsErrorMsg = null;
    });

    try {
      final teams = await TeamManagementService.getMyTeams();
      if (!mounted) return;

      final eligible = teams
          .where((t) => t.isOwner && t.statusTim.toLowerCase() != 'selesai')
          .toList();

      setState(() {
        _myTeams = eligible.map((t) {
          final isAlreadyMember = t.anggotaTim.any(
            (a) => a.idPengguna == widget.member.idPengguna,
          );

          return {
            'id_tim': t.idTim,
            'nama_tim': t.namaTim,
            'nama_kegiatan': t.namaKegiatan,
            'is_already_member': isAlreadyMember,
            'kebutuhan_tim': t.kebutuhanTim.map((k) {
              final terisiCount = t.anggotaTim
                  .where(
                    (a) =>
                        a.posisi.trim().toLowerCase() ==
                        k.posisiDibutuhkan.trim().toLowerCase(),
                  )
                  .length;
              return {
                'posisi_dibutuhkan': k.posisiDibutuhkan,
                'kuota': k.jumlahAnggotaDibutuhkan,
                'terisi': terisiCount,
              };
            }).toList(),
          };
        }).toList();

        if (_myTeams.isNotEmpty) {
          for (final team in _myTeams) {
            if (team['is_already_member'] != true) {
              _selectedTeamId = team['id_tim']?.toString();
              break;
            }
          }
          _selectedTeamId ??= _myTeams.first['id_tim']?.toString();
          _pickFirstAvailablePosition();
        }
        _loadingTeams = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _teamsErrorMsg = e.toString().replaceFirst('Exception: ', '');
        _loadingTeams = false;
      });
    }
  }

  void _pickFirstAvailablePosition() {
    _selectedPosition = null;
    for (final item in _allPositions) {
      final remaining = (item['remaining'] as int?) ?? 0;
      if (remaining > 0) {
        _selectedPosition = item['posisi']?.toString();
        break;
      }
    }
  }

  bool get _isSelectedTeamAlreadyMember {
    final team = _myTeams.where((item) => item['id_tim'] == _selectedTeamId);
    if (team.isEmpty) return false;
    return team.first['is_already_member'] == true;
  }

  List<Map<String, dynamic>> get _allPositions {
    final team = _myTeams.where((item) => item['id_tim'] == _selectedTeamId);
    if (team.isEmpty) return [];

    final needs = team.first['kebutuhan_tim'] as List<dynamic>? ?? [];
    return needs.map((item) {
      final pos = item['posisi_dibutuhkan']?.toString() ?? '';
      final kuota = (item['kuota'] as num?)?.toInt() ?? 1;
      final terisi = (item['terisi'] as num?)?.toInt() ?? 0;
      return {
        'posisi': pos,
        'remaining': (kuota - terisi).clamp(0, kuota),
      };
    }).where((m) => (m['posisi'] as String).isNotEmpty).toList();
  }

  Future<void> _sendInvitation() async {
    final msgError = validateInvitationMessage(_msgCtrl.text);
    setState(() {
      _inlineError = null;
      _messageError = msgError;
    });
    if (msgError != null) return;

    if (_isSelectedTeamAlreadyMember) {
      setState(() {
        _inlineError =
            'Mahasiswa ini sudah terdaftar sebagai anggota resmi di tim ini.';
      });
      return;
    }

    if (_selectedTeamId == null || _selectedPosition == null) {
      setState(() {
        _inlineError = 'Harap pilih tim dan posisi terlebih dahulu.';
      });
      return;
    }

    setState(() => _submitting = true);

    try {
      await TalentSearchService.inviteMember(
        idTim: _selectedTeamId!,
        idPengguna: widget.member.idPengguna,
        posisi: _selectedPosition!,
        pesanPengajuan: _msgCtrl.text.trim(),
      );

      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Undangan berhasil dikirim kepada ${widget.member.namaPengguna}!',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _inlineError = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final screenHeight = MediaQuery.sizeOf(context).height;

    return AnimatedPadding(
      padding: EdgeInsets.only(bottom: bottomInset),
      duration: const Duration(milliseconds: 180),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: screenHeight * 0.90,
        ),
        child: ClayBottomSheetContainer(
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            physics: const BouncingScrollPhysics(),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                  // Header
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Undang ke Tim',
                              style: AppTextStyles.headlineMd,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Kirim undangan kepada ${widget.member.namaPengguna}',
                              style: AppTextStyles.bodyMd.copyWith(
                                color: AppColors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      ClayIconButton(
                        icon: Icons.close_rounded,
                        size: 36,
                        iconSize: 18,
                        iconColor: AppColors.onSurfaceVariant,
                        onPressed:
                            _submitting ? null : () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  if (_loadingTeams)
                    const Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(
                        child:
                            CircularProgressIndicator(color: AppColors.primary),
                      ),
                    )
                  else if (_teamsErrorMsg != null)
                    Text(
                      _teamsErrorMsg!,
                      style: AppTextStyles.bodyMd.copyWith(
                        color: AppColors.statusDangerText,
                      ),
                    )
                  else if (_myTeams.isEmpty)
                    ClayInsetBox(
                      child: Column(
                        children: [
                          const Icon(
                            Icons.info_outline_rounded,
                            color: AppColors.textMuted,
                            size: 32,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Anda belum memiliki tim yang aktif.',
                            style: AppTextStyles.titleMd,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Buat tim terlebih dahulu di tab MyTeam untuk dapat mengundang anggota.',
                            style: AppTextStyles.bodyMd.copyWith(
                              color: AppColors.onSurfaceVariant,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    )
                  else ...[
                    // Field 1: Pilih Tim
                    Text('Pilih Tim', style: AppTextStyles.titleMd),
                    const SizedBox(height: 6),
                    ClayInsetBox(
                      borderRadius: 20,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 4,
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.groups_rounded,
                            size: 20,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: _selectedTeamId,
                                isExpanded: true,
                                icon: const Icon(
                                  Icons.expand_more_rounded,
                                  color: AppColors.onSurfaceVariant,
                                ),
                                style: AppTextStyles.bodyMd,
                                items: _myTeams.map((t) {
                                  return DropdownMenuItem<String>(
                                    value: t['id_tim']?.toString(),
                                    child: Text(
                                      t['nama_tim']?.toString() ?? 'Tim',
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  );
                                }).toList(),
                                onChanged: _submitting
                                    ? null
                                    : (val) {
                                        setState(() {
                                          _selectedTeamId = val;
                                          _inlineError = null;
                                          _pickFirstAvailablePosition();
                                        });
                                      },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Field 2: Pilih Posisi
                    Text('Pilih Posisi', style: AppTextStyles.titleMd),
                    const SizedBox(height: 8),
                    if (_allPositions.isEmpty)
                      ClayInsetBox(
                        child: Text(
                          'Semua posisi pada tim ini sudah terpenuhi.',
                          style: AppTextStyles.bodyMd.copyWith(
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                      )
                    else
                      ..._allPositions.map((p) {
                        final pos = p['posisi'] as String;
                        final remaining = p['remaining'] as int;
                        final isFull = remaining <= 0;
                        final isSelected = !isFull && _selectedPosition == pos;

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: isFull
                              ? Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceVariant,
                                    borderRadius: BorderRadius.circular(24),
                                    border:
                                        Border.all(color: AppColors.outline),
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            pos,
                                            style:
                                                AppTextStyles.labelLg.copyWith(
                                              color: AppColors.onSurfaceVariant,
                                            ),
                                          ),
                                          Text(
                                            'Kuota penuh',
                                            style:
                                                AppTextStyles.labelSm.copyWith(
                                              color: AppColors.onSurfaceVariant,
                                            ),
                                          ),
                                        ],
                                      ),
                                      ClayChip(
                                        label: 'Penuh',
                                        backgroundColor: AppColors.surface,
                                        textColor: AppColors.onSurfaceVariant,
                                      ),
                                    ],
                                  ),
                                )
                              : ClayCard(
                                  borderRadius: 24,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 12,
                                  ),
                                  borderColor: isSelected
                                      ? AppColors.primary
                                      : null,
                                  onTap: _submitting
                                      ? null
                                      : () => setState(() {
                                            _selectedPosition = pos;
                                            _inlineError = null;
                                          }),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            pos,
                                            style:
                                                AppTextStyles.labelLg.copyWith(
                                              color: AppColors.onSurface,
                                            ),
                                          ),
                                          Text(
                                            'Sisa kuota: $remaining',
                                            style:
                                                AppTextStyles.labelSm.copyWith(
                                              color: AppColors.primary,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                      Icon(
                                        isSelected
                                            ? Icons.check_circle_rounded
                                            : Icons
                                                .radio_button_unchecked_rounded,
                                        color: isSelected
                                            ? AppColors.primary
                                            : AppColors.outline,
                                        size: 22,
                                      ),
                                    ],
                                  ),
                                ),
                        );
                      }),

                    const SizedBox(height: 8),

                    // Field 3: Pesan Undangan
                    ClayTextField(
                      controller: _msgCtrl,
                      enabled: !_submitting,
                      label: 'Pesan Undangan',
                      hint:
                          'Tulis pesan ajakan untuk kandidat, misalnya peran dan jadwal diskusi tim...',
                      errorText: _messageError,
                      prefixIcon: Icons.edit_note_rounded,
                      maxLines: 3,
                    ),
                    const SizedBox(height: 14),

                    if (_inlineError != null || _isSelectedTeamAlreadyMember)
                      Container(
                        margin: const EdgeInsets.only(bottom: 14),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.error.withValues(alpha: 0.25),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: AppColors.error),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.error_rounded,
                              color: AppColors.onError,
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _inlineError ??
                                    'Mahasiswa ini sudah terdaftar sebagai anggota resmi di tim ini.',
                                style: AppTextStyles.labelSm.copyWith(
                                  color: AppColors.onError,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                    Row(
                      children: [
                        Expanded(
                          child: ClayButton(
                            label: 'Batal',
                            variant: ClayButtonVariant.secondary,
                            onPressed: _submitting
                                ? null
                                : () => Navigator.pop(context),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: ClayButton(
                            label: _submitting ? 'Mengirim...' : 'Kirim Undangan',
                            isLoading: _submitting,
                            onPressed: (_submitting ||
                                    _isSelectedTeamAlreadyMember ||
                                    _selectedPosition == null)
                                ? null
                                : _sendInvitation,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
          ),
        ),
      ),
    );
  }
}
