import 'dart:convert';
import '../../config/api_endpoints.dart';
import 'legacy_api_client.dart';
import '../model/invitation_model.dart';

class StatusService {
  static Future<List<InvitationModel>> getReceivedInvitations() async {
    final resp = await ApiClient.get(ApiEndpoints.receivedInvitations);
    final json = jsonDecode(resp.body) as Map<String, dynamic>;
    if (resp.statusCode == 200 && json['success'] == true) {
      final list = json['data'] as List<dynamic>? ?? [];
      return list
          .map((e) => InvitationModel.fromJson(e as Map<String, dynamic>))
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
    return {
      'status_pengajuan': json['data']?['status_pengajuan'],
      'message': json['message'] ?? 'Berhasil menanggapi undangan.',
    };
  }

  static Future<List<Map<String, dynamic>>> getSentInvitations() async {
    final resp = await ApiClient.get(ApiEndpoints.sentInvitations);
    final json = jsonDecode(resp.body) as Map<String, dynamic>;
    if (resp.statusCode == 200 && json['success'] == true) {
      return (json['data'] as List<dynamic>? ?? [])
          .map((item) => item as Map<String, dynamic>)
          .toList();
    }
    throw Exception(json['message'] ?? 'Gagal memuat undangan terkirim.');
  }
}
