import '../../config/api_endpoints.dart';
import '../model/feed_team_model.dart';
import '../model/team_application_model.dart';
import '../../utils/result.dart';
import '../services/api_client.dart';

abstract interface class ApplicationRepository {
  Future<Result<List<FeedTeamModel>>> getFeed({
    String? search,
    String? kategori,
    String? keahlian,
  });

  Future<Result<TeamApplicationsResult>> getTeamApplications(
    String idTim, {
    String? status,
  });

  Future<Result<void>> respondToApplication({
    required String idPengajuan,
    required String statusPengajuan,
    String? catatanRespon,
  });
}

class ApplicationRepositoryRemote implements ApplicationRepository {
  ApplicationRepositoryRemote({required DataApiClient apiClient})
      : _apiClient = apiClient;

  final DataApiClient _apiClient;

  @override
  Future<Result<List<FeedTeamModel>>> getFeed({
    String? search,
    String? kategori,
    String? keahlian,
  }) async {
    final query = <String, dynamic>{};
    if (search != null && search.trim().isNotEmpty) {
      query['search'] = search.trim();
    }
    if (kategori != null && kategori != 'Semua' && kategori.trim().isNotEmpty) {
      query['kategori'] = kategori.trim();
    }
    if (keahlian != null && keahlian.trim().isNotEmpty) {
      query['keahlian'] = keahlian.trim();
    }
    final result = await _apiClient.get(
      ApiEndpoints.feed,
      queryParams: query.isEmpty ? null : query,
    );
    if (result is Error<Map<String, dynamic>>) {
      return Result.error(result.error);
    }
    final list = (result.asOk.value['data'] as List<dynamic>? ?? [])
        .map((e) => FeedTeamModel.fromJson(e as Map<String, dynamic>))
        .toList();
    return Result.ok(list);
  }

  @override
  Future<Result<TeamApplicationsResult>> getTeamApplications(
    String idTim, {
    String? status,
  }) async {
    final query = (status != null && status != 'Semua')
        ? {'status': status.toLowerCase()}
        : null;
    final result = await _apiClient.get(
      ApiEndpoints.teamApplications(idTim),
      queryParams: query,
    );
    if (result is Error<Map<String, dynamic>>) {
      return Result.error(result.error);
    }
    return Result.ok(TeamApplicationsResult.fromJson(result.asOk.value));
  }

  @override
  Future<Result<void>> respondToApplication({
    required String idPengajuan,
    required String statusPengajuan,
    String? catatanRespon,
  }) async {
    final trimmedNote = catatanRespon?.trim() ?? '';
    final result = await _apiClient.patch(
      '${ApiEndpoints.joinTeamDetail(idPengajuan)}/status',
      body: {
        'status_pengajuan': statusPengajuan,
        if (trimmedNote.isNotEmpty)
          'catatan_respon': trimmedNote.length > 300
              ? trimmedNote.substring(0, 300)
              : trimmedNote,
      },
    );
    if (result is Error<Map<String, dynamic>>) {
      return Result.error(result.error);
    }
    return const Result.ok(null);
  }
}
