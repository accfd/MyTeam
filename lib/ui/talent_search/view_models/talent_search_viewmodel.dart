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

  List<String> _dynamicProdi = [];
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

  List<String> get dynamicProdi => _dynamicProdi;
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

    final effectiveKeahlian = keahlian ?? _activeFilterKeahlian;
    final effectiveMinat = minat ?? _activeFilterMinat;
    final isDefaultQuery = (q == null || q.trim().isEmpty) &&
        effectiveKeahlian == null &&
        effectiveMinat == null;

    // Stale-While-Revalidate: tampilkan cache daftar anggota secara instan
    if (isDefaultQuery && _members.isEmpty) {
      final cached = await TalentSearchService.getCachedMembers();
      if (_isDisposed) return;
      if (cached != null && cached.isNotEmpty) {
        _members = _myUserId.isNotEmpty
            ? cached.where((m) => m.idPengguna != _myUserId).toList()
            : cached;
        _rebuildFilterOptions(_members);
        _errorMessage = null;
        _notifyListeners();
      }
    }

    if (_members.isEmpty || !isDefaultQuery) {
      _isLoading = true;
      _errorMessage = null;
      _notifyListeners();
    }

    try {
      final results = await TalentSearchService.searchMembers(
        q: q,
        keahlian: effectiveKeahlian,
        minat: effectiveMinat,
      );

      _members = _myUserId.isNotEmpty
          ? results.where((m) => m.idPengguna != _myUserId).toList()
          : results;
      _errorMessage = null;

      if (isDefaultQuery) {
        _rebuildFilterOptions(_members);
      }
    } catch (e) {
      if (_members.isEmpty) {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
      }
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

  void applyFilters({
    String? keahlian,
    String? minat,
    String queryText = '',
  }) {
    _activeFilterKeahlian = keahlian;
    _activeFilterMinat = minat;
    final q = queryText.trim();
    _hasSearched = q.isNotEmpty || hasActiveFilter;
    loadMembers(
      q: q.isNotEmpty ? q : null,
      keahlian: _activeFilterKeahlian,
      minat: _activeFilterMinat,
    );
  }

  void clearFilters() {
    _activeFilterKeahlian = null;
    _activeFilterMinat = null;
    _hasSearched = false;
    loadMembers();
  }

  void _rebuildFilterOptions(List<TalentMemberModel> results) {
    final prodiCounts = <String, int>{};
    final keahlianCounts = <String, int>{};
    final minatCounts = <String, int>{};

    void countValue(Map<String, int> target, String raw) {
      final clean = raw.trim();
      if (clean.isEmpty || clean == '-') return;
      target[clean] = (target[clean] ?? 0) + 1;
    }

    for (final m in results) {
      countValue(prodiCounts, m.programStudi);
      for (final k in m.keahlian) {
        countValue(keahlianCounts, k);
      }
      for (final mi in m.minat) {
        countValue(minatCounts, mi);
      }
    }

    List<String> sortByFrequency(Map<String, int> counts) {
      final entries = counts.entries.toList()
        ..sort((a, b) {
          final freqCompare = b.value.compareTo(a.value);
          if (freqCompare != 0) return freqCompare;
          return a.key.toLowerCase().compareTo(b.key.toLowerCase());
        });
      return entries.map((e) => e.key).toList();
    }

    _dynamicProdi = sortByFrequency(prodiCounts);
    _dynamicKeahlian = sortByFrequency(keahlianCounts);
    _dynamicMinat = sortByFrequency(minatCounts);
  }
}
