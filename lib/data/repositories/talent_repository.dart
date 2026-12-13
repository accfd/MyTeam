import '../../config/api_endpoints.dart';
import '../model/invitation_model.dart';
import '../model/talent_member_model.dart';
import '../../utils/result.dart';
import '../services/api_client.dart';

abstract interface class TalentRepository {
  Future<Result<List<TalentMemberModel>>> searchMembers({
    String? keyword,
    String? keahlian,
    String? minat,
  });

  Future<Result<List<InvitationModel>>> getReceivedInvitations();

  Future<Result<void>> respondInvitation({
    required String idPengajuanAnggota,
    required String statusPengajuan,
    String? catatanRespon,
  });
}

class TalentRepositoryRemote implements TalentRepository {
  TalentRepositoryRemote({required DataApiClient apiClient})
      : _apiClient = apiClient;

  final DataApiClient _apiClient;

  @override
  Future<Result<List<TalentMemberModel>>> searchMembers({
    String? keyword,
    String? keahlian,
    String? minat,
  }) async {
    final query = <String, dynamic>{};
    if (keyword != null && keyword.trim().isNotEmpty) {
      query['keyword'] = keyword.trim();
    }
    if (keahlian != null && keahlian.trim().isNotEmpty) {
      query['keahlian'] = keahlian.trim();
    }
    if (minat != null && minat.trim().isNotEmpty) {
      query['minat'] = minat.trim();
    }
    final result = await _apiClient.get(
      ApiEndpoints.searchMembers,
      queryParams: query.isEmpty ? null : query,
    );
    if (result is Error<Map<String, dynamic>>) {
      return Result.error(result.error);
    }
    final list = (result.asOk.value['data'] as List<dynamic>? ?? [])
        .map((e) => TalentMemberModel.fromJson(e as Map<String, dynamic>))
        .toList();
    return Result.ok(list);
  }

  @override
  Future<Result<List<InvitationModel>>> getReceivedInvitations() async {
    final result = await _apiClient.get(ApiEndpoints.receivedInvitations);
    if (result is Error<Map<String, dynamic>>) {
      return Result.error(result.error);
    }
    final list = (result.asOk.value['data'] as List<dynamic>? ?? [])
        .map((e) => InvitationModel.fromJson(e as Map<String, dynamic>))
        .toList();
    return Result.ok(list);
  }

  @override
  Future<Result<void>> respondInvitation({
    required String idPengajuanAnggota,
    required String statusPengajuan,
    String? catatanRespon,
  }) async {
    final trimmedNote = catatanRespon?.trim() ?? '';
    final result = await _apiClient.patch(
      ApiEndpoints.invitationStatus(idPengajuanAnggota),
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
