import 'dart:convert';
import '../../config/api_endpoints.dart';
import 'legacy_api_client.dart';
import 'local_cache_service.dart';
import '../model/talent_member_model.dart';

class TalentSearchService {
  static Future<List<TalentMemberModel>> searchMembers({
    String? q,
    String? keahlian,
    String? minat,
    int page = 1,
    int limit = 20,
  }) async {
    final params = <String, dynamic>{'page': page, 'limit': limit};
    if (q != null && q.isNotEmpty) params['q'] = q;
    if (keahlian != null && keahlian.isNotEmpty) params['keahlian'] = keahlian;
    if (minat != null && minat.isNotEmpty) params['minat'] = minat;

    final resp = await ApiClient.get(
      ApiEndpoints.searchMembers,
      queryParams: params,
    );
    final json = jsonDecode(resp.body) as Map<String, dynamic>;
    if (resp.statusCode == 200 && json['success'] == true) {
      final isDefault = (q == null || q.isEmpty) &&
          (keahlian == null || keahlian.isEmpty) &&
          (minat == null || minat.isEmpty) &&
          page == 1;
      if (isDefault) {
        await LocalCacheService.instance
            .write('members_search_default', resp.body);
      }
      final data = json['data'] as List<dynamic>;
      return data
          .map((e) => TalentMemberModel.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    throw Exception(json['message'] ?? 'Gagal memuat data anggota.');
  }

  static Future<List<TalentMemberModel>?> getCachedMembers() async {
    try {
      final raw =
          await LocalCacheService.instance.read('members_search_default');
      if (raw == null || raw.isEmpty) return null;
      final json = jsonDecode(raw) as Map<String, dynamic>;
      if (json['success'] == true && json['data'] is List) {
        return (json['data'] as List<dynamic>)
            .map((e) => TalentMemberModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  static Future<Map<String, dynamic>> getMemberDetail(String idPengguna) async {
    final resp = await ApiClient.get(
      '${ApiEndpoints.profileDetail}/$idPengguna',
    );
    final json = jsonDecode(resp.body) as Map<String, dynamic>;
    if (resp.statusCode == 200 && json['success'] == true) {
      return json['data'] as Map<String, dynamic>;
    }
    throw Exception(json['message'] ?? 'Gagal memuat detail profil.');
  }

  static Future<Map<String, dynamic>> inviteMember({
    required String idTim,
    required String idPengguna,
    required String posisi,
    required String pesanPengajuan,
  }) async {
    final resp = await ApiClient.post(
      ApiEndpoints.inviteMember,
      body: {
        'id_tim': idTim,
        'id_pengguna': idPengguna,
        'posisi': posisi,
        'pesan_pengajuan': pesanPengajuan,
      },
    );
    final json = jsonDecode(resp.body) as Map<String, dynamic>;
    if ((resp.statusCode == 200 || resp.statusCode == 201) &&
        json['success'] == true) {
      return json['data'] as Map<String, dynamic>;
    }
    throw Exception(json['message'] ?? 'Gagal mengirim undangan.');
  }

  static Future<List<Map<String, dynamic>>> getReceivedInvitations() async {
    final resp = await ApiClient.get(ApiEndpoints.receivedInvitations);
    final json = jsonDecode(resp.body) as Map<String, dynamic>;
    if (resp.statusCode == 200 && json['success'] == true) {
      return (json['data'] as List<dynamic>)
          .map((e) => e as Map<String, dynamic>)
          .toList();
    }
    throw Exception(json['message'] ?? 'Gagal memuat daftar undangan.');
  }

  static Future<Map<String, dynamic>> respondInvitation({
    required String idPengajuanAnggota,
    required String status,
    String? catatanRespon,
  }) async {
    final trimmedNote = catatanRespon?.trim() ?? '';
    final resp = await ApiClient.patch(
      ApiEndpoints.invitationStatus(idPengajuanAnggota),
      body: {
        'status_pengajuan': status,
        if (trimmedNote.isNotEmpty)
          'catatan_respon': trimmedNote.length > 300
              ? trimmedNote.substring(0, 300)
              : trimmedNote,
      },
    );
    final json = jsonDecode(resp.body) as Map<String, dynamic>;
    if (resp.statusCode != 200 || json['success'] != true) {
      throw Exception(json['message'] ?? 'Gagal memperbarui status undangan.');
    }

    final data = json['data'];
    if (data is! Map<String, dynamic> ||
        !['diterima', 'ditolak'].contains(data['status_pengajuan'])) {
      throw Exception('Respons status undangan dari server tidak valid.');
    }
    final message = json['message'];
    if (message is! String || message.isEmpty) {
      throw Exception('Pesan respons undangan dari server tidak tersedia.');
    }

    return {'status_pengajuan': data['status_pengajuan'], 'message': message};
  }

  static Future<List<Map<String, dynamic>>> getSentInvitations() async {
    final resp = await ApiClient.get(ApiEndpoints.sentInvitations);
    final json = jsonDecode(resp.body) as Map<String, dynamic>;
    if (resp.statusCode == 200 && json['success'] == true) {
      return (json['data'] as List<dynamic>)
          .map((e) => e as Map<String, dynamic>)
          .toList();
    }
    throw Exception(
      json['message'] ?? 'Gagal memuat daftar undangan terkirim.',
    );
  }
}
