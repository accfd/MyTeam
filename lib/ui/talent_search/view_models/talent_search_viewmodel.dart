import 'package:flutter/foundation.dart';
import '../../../data/services/storage_service.dart';
import '../../../data/model/talent_member_model.dart';
import '../../../data/services/talent_search_service.dart';

class TalentSearchViewModel extends ChangeNotifier {
  List<TalentMemberModel> _members = [];
  bool _isLoading = false;
  bool _hasSearched = false;
  String? _errorMessage;

  String? _activeFilterKeahlian;
  String? _activeFilterMinat;

  List<String> _dynamicKeahlian = [];
  List<String> _dynamicMinat = [];

  String _myUserId = '';
  bool _isDisposed = false;

  List<TalentMemberModel> get members => _members;
  bool get isLoading => _isLoading;
  bool get hasSearched => _hasSearched;
  String? get errorMessage => _errorMessage;

  String? get activeFilterKeahlian => _activeFilterKeahlian;
  String? get activeFilterMinat => _activeFilterMinat;

  List<String> get dynamicKeahlian => _dynamicKeahlian;
  List<String> get dynamicMinat => _dynamicMinat;

  String get myUserId => _myUserId;
  bool get hasActiveFilter =>
      _activeFilterKeahlian != null || _activeFilterMinat != null;

  Future<void> init() async {
    _myUserId = await StorageService.getUserId() ?? '';
    if (_isDisposed) return;
    await loadMembers();
  }

  Future<void> loadMembers({String? q, String? keahlian, String? minat}) async {
    if (_isDisposed) return;

    _isLoading = true;
    _errorMessage = null;
    _notifyListeners();

    try {
      final results = await TalentSearchService.searchMembers(
        q: q,
        keahlian: keahlian ?? _activeFilterKeahlian,
        minat: minat ?? _activeFilterMinat,
      );

      _members = _myUserId.isNotEmpty
          ? results.where((m) => m.idPengguna != _myUserId).toList()
          : results;

      if (_activeFilterKeahlian == null && _activeFilterMinat == null) {
        _rebuildFilterOptions(_members);
      }
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      _notifyListeners();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }

  void _notifyListeners() {
    if (!_isDisposed) notifyListeners();
  }

  void onSearch(String queryText) {
    final q = queryText.trim();
    _hasSearched = q.isNotEmpty || hasActiveFilter;
    loadMembers(
      q: q.isNotEmpty ? q : null,
      keahlian: _activeFilterKeahlian,
      minat: _activeFilterMinat,
    );
  }

  void toggleFilterKeahlian(String keahlian, String queryText) {
    if (_activeFilterKeahlian == keahlian) {
      _activeFilterKeahlian = null;
    } else {
      _activeFilterKeahlian = keahlian;
    }
    onSearch(queryText);
  }

  void toggleFilterMinat(String minat, String queryText) {
    if (_activeFilterMinat == minat) {
      _activeFilterMinat = null;
    } else {
      _activeFilterMinat = minat;
    }
    onSearch(queryText);
  }

  void clearFilters() {
    _activeFilterKeahlian = null;
    _activeFilterMinat = null;
    _hasSearched = false;
    loadMembers();
  }

  void _rebuildFilterOptions(List<TalentMemberModel> results) {
    final keahlianSet = <String>{};
    final minatSet = <String>{};

    for (final m in results) {
      keahlianSet.addAll(m.keahlian);
      minatSet.addAll(m.minat);
    }

    _dynamicKeahlian = keahlianSet.toList()..sort();
    _dynamicMinat = minatSet.toList()..sort();
  }
}
