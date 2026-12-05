import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import '../../config/api_endpoints.dart';
import '../model/platform_upload_file.dart';
import '../model/team_model.dart';
import '../../utils/result.dart';
import 'api_client.dart';

/// Stateless service untuk endpoint manajemen tim (`/teams` & multipart upload).
class TeamService {
  const TeamService(this._apiClient);

  final DataApiClient _apiClient;

  Future<Result<List<TeamModel>>> getMyTeams() async {
    final result = await _apiClient.get(ApiEndpoints.myTeams);
    if (result is Error<Map<String, dynamic>>) {
      return Result.error(result.error);
    }
    final list = (result.asOk.value['data'] as List<dynamic>? ?? [])
        .map((e) => TeamModel.fromJson(e as Map<String, dynamic>))
        .toList();
    return Result.ok(list);
  }

  Future<Result<TeamModel>> getTeamDetail(String idTim) async {
    final result = await _apiClient.get('${ApiEndpoints.teams}/$idTim');
    if (result is Error<Map<String, dynamic>>) {
      return Result.error(result.error);
    }
    return Result.ok(
      TeamModel.fromJson(result.asOk.value['data'] as Map<String, dynamic>),
    );
  }

  Future<Result<TeamModel>> createTeam({
    required String namaTim,
    required String namaKegiatan,
    required String kategoriKegiatan,
    required String deskripsi,
    required List<KebutuhanTimModel> kebutuhan,
    List<PlatformUploadFile>? dokumenFiles,
  }) async {
    return _sendMultipart(
      endpoint: ApiEndpoints.teams,
      fields: {
        'nama_tim': namaTim,
        'nama_kegiatan': namaKegiatan,
        'kategori_kegiatan': kategoriKegiatan,
        'deskripsi': deskripsi,
        'kebutuhan': jsonEncode(kebutuhan.map((e) => e.toJson()).toList()),
      },
      dokumenFiles: dokumenFiles,
    );
  }

  Future<Result<TeamModel>> updateTeam({
    required String idTim,
    required String namaTim,
    required String namaKegiatan,
    required String deskripsi,
    required String statusTim,
    required List<KebutuhanTimModel> kebutuhan,
    List<PlatformUploadFile>? dokumenFiles,
    List<String>? deletedDokumenIds,
  }) async {
    return _sendMultipart(
      endpoint: '${ApiEndpoints.teams}/$idTim/update',
      fields: {
        '_method': 'PUT',
        'nama_tim': namaTim,
        'nama_kegiatan': namaKegiatan,
        'deskripsi': deskripsi,
        'status_tim': statusTim,
        'kebutuhan': jsonEncode(kebutuhan.map((e) => e.toJson()).toList()),
        if (deletedDokumenIds != null && deletedDokumenIds.isNotEmpty)
          'deleted_dokumen_ids': jsonEncode(deletedDokumenIds),
      },
      dokumenFiles: dokumenFiles,
    );
  }

  Future<Result<void>> deleteTeam(String idTim) async {
    final result = await _apiClient.delete('${ApiEndpoints.teams}/$idTim');
    if (result is Error<Map<String, dynamic>>) {
      return Result.error(result.error);
    }
    return const Result.ok(null);
  }

  Future<Result<TeamModel>> _sendMultipart({
    required String endpoint,
    required Map<String, String> fields,
    List<PlatformUploadFile>? dokumenFiles,
  }) async {
    try {
      final request = http.MultipartRequest(
        'POST',
        _apiClient.buildUri(endpoint),
      );
      request.headers.addAll(await _apiClient.authHeaders());
      final userId = await _apiClient.getUserId();
      if (userId != null && userId.isNotEmpty) {
        request.fields['id_pengguna'] = userId;
      }
      request.fields.addAll(fields);
      _attachDocuments(request, dokumenFiles);

      final streamed = await request.send().timeout(
        const Duration(seconds: 30),
        onTimeout: () => throw Exception(
          'Koneksi ke server timeout. Periksa koneksi internet Anda.',
        ),
      );
      final response = await http.Response.fromStream(streamed);
      final data = jsonDecode(response.body);
      if ((response.statusCode == 200 || response.statusCode == 201) &&
          data is Map<String, dynamic> &&
          data['success'] == true) {
        return Result.ok(
          TeamModel.fromJson(data['data'] as Map<String, dynamic>),
        );
      }
      final msg = (data is Map ? data['message'] : null)?.toString() ??
          'Gagal memproses data tim (HTTP ${response.statusCode}).';
      return Result.error(Exception(msg));
    } catch (e) {
      return Result.error(e is Exception ? e : Exception(e.toString()));
    }
  }

  void _attachDocuments(
    http.MultipartRequest request,
    List<PlatformUploadFile>? files,
  ) {
    if (files == null || files.isEmpty) return;
    for (int i = 0; i < files.length; i++) {
      final f = files[i];
      final ext = f.name.split('.').last.toLowerCase();
      final mimeType = switch (ext) {
        'pdf' => MediaType('application', 'pdf'),
        'png' => MediaType('image', 'png'),
        'jpg' || 'jpeg' => MediaType('image', 'jpeg'),
        'webp' => MediaType('image', 'webp'),
        _ => MediaType('application', 'octet-stream'),
      };
      request.files.add(
        http.MultipartFile.fromBytes(
          'dokumen_pendukung',
          f.bytes,
          filename: f.name,
          contentType: mimeType,
        ),
      );
      request.fields['jenis_dokumen[$i]'] = f.jenis;
    }
  }
}
