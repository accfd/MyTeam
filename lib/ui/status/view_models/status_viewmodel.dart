import 'package:flutter/material.dart';
import '../../../data/model/invitation_model.dart';
import '../../../data/services/status_service.dart';

class StatusViewModel extends ChangeNotifier {
  List<InvitationModel> _invitations = [];
  bool _isLoadingInvitations = true;
  String? _errorInvitations;
  final Set<String> _processingIds = {};

  List<InvitationModel> get invitations => _invitations;
  bool get isLoadingInvitations => _isLoadingInvitations;
  String? get errorInvitations => _errorInvitations;
  bool isProcessing(String id) => _processingIds.contains(id);

  int get pendingInvitationsCount =>
      _invitations.where((i) => i.isMenunggu).length;

  List<Map<String, dynamic>> _sentInvitations = [];
  bool _isLoadingSentInvitations = true;
  String? _errorSentInvitations;
  String _activeSentInvitationFilter = 'semua';
  bool _isDisposed = false;

  List<Map<String, dynamic>> get sentInvitations => _sentInvitations;
  bool get isLoadingSentInvitations => _isLoadingSentInvitations;
  String? get errorSentInvitations => _errorSentInvitations;
  String get activeSentInvitationFilter => _activeSentInvitationFilter;
  List<Map<String, dynamic>> get filteredSentInvitations {
    if (_activeSentInvitationFilter == 'semua') return _sentInvitations;
    return _sentInvitations
        .where(
          (invitation) =>
              invitation['status_pengajuan']?.toString().toLowerCase() ==
              _activeSentInvitationFilter,
        )
        .toList();
  }

  int get pendingSentInvitationsCount => _countSentInvitations('menunggu');
  int get acceptedSentInvitationsCount => _countSentInvitations('diterima');
  int get rejectedSentInvitationsCount => _countSentInvitations('ditolak');

  int _countSentInvitations(String status) => _sentInvitations
      .where(
        (invitation) =>
            invitation['status_pengajuan']?.toString().toLowerCase() == status,
      )
      .length;

  Future<void> loadAll() async {
    await Future.wait([loadInvitations(), loadSentInvitations()]);
  }

  Future<void> loadInvitations() async {
    if (_isDisposed) return;

    _isLoadingInvitations = true;
    _errorInvitations = null;
    _notifyListeners();

    try {
      _invitations = await StatusService.getReceivedInvitations();
      _isLoadingInvitations = false;
      _notifyListeners();
    } catch (e) {
      _errorInvitations = e.toString().replaceFirst('Exception: ', '');
      _isLoadingInvitations = false;
      _notifyListeners();
    }
  }

  Future<String> respondInvitation({
    required String idUndangan,
    required String status,
    String? catatanRespon,
  }) async {
    if (_processingIds.contains(idUndangan)) return '';
    _processingIds.add(idUndangan);
    _notifyListeners();

    try {
      final res = await StatusService.respondInvitation(
        idPengajuanAnggota: idUndangan,
        status: status,
        catatanRespon: catatanRespon,
      );
      _processingIds.remove(idUndangan);
      await loadInvitations();
      return res['message']?.toString() ?? 'Berhasil merespons undangan.';
    } catch (e) {
      _processingIds.remove(idUndangan);
      _notifyListeners();
      rethrow;
    }
  }

  Future<void> loadSentInvitations() async {
    if (_isDisposed) return;

    _isLoadingSentInvitations = true;
    _errorSentInvitations = null;
    _notifyListeners();

    try {
      _sentInvitations = await StatusService.getSentInvitations();
      _isLoadingSentInvitations = false;
      _notifyListeners();
    } catch (e) {
      _errorSentInvitations = e.toString().replaceFirst('Exception: ', '');
      _isLoadingSentInvitations = false;
      _notifyListeners();
    }
  }

  void setSentInvitationFilter(String filterKey) {
    if (_activeSentInvitationFilter == filterKey) return;
    _activeSentInvitationFilter = filterKey;
    _notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }

  void _notifyListeners() {
    if (!_isDisposed) notifyListeners();
  }
}
