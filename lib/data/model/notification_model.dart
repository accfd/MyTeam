/// Model notifikasi lintas modul (FR-07, FR-12, FR-20, FR-25).
class NotificationModel {
  final String idNotifikasi;
  final String jenisNotifikasi;
  final String pesanNotifikasi;
  final String waktuNotifikasi;
  final bool statusDibaca;
  final String? idTim;
  final String? namaTim;
  final String? namaKegiatan;
  final String? idPengajuanBergabungTim;
  final String? idPengajuanAnggota;
  final String? judulCustom;

  const NotificationModel({
    required this.idNotifikasi,
    required this.jenisNotifikasi,
    required this.pesanNotifikasi,
    required this.waktuNotifikasi,
    required this.statusDibaca,
    this.idTim,
    this.namaTim,
    this.namaKegiatan,
    this.idPengajuanBergabungTim,
    this.idPengajuanAnggota,
    this.judulCustom,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    final readValue = json['status_dibaca'] ?? json['dibaca'];
    final isRead = readValue == true || readValue == 1;
    return NotificationModel(
      idNotifikasi: json['id_notifikasi']?.toString() ?? '',
      jenisNotifikasi:
          (json['tipe'] ?? json['jenis_notifikasi'])?.toString() ?? '',
      pesanNotifikasi:
          (json['pesan'] ?? json['pesan_notifikasi'])?.toString() ?? '',
      waktuNotifikasi:
          (json['created_at'] ?? json['waktu_notifikasi'])?.toString() ?? '',
      statusDibaca: isRead,
      idTim: json['id_tim']?.toString(),
      namaTim: json['nama_tim']?.toString(),
      namaKegiatan: json['nama_kegiatan']?.toString(),
      idPengajuanBergabungTim: json['id_pengajuan_bergabung_tim']?.toString(),
      idPengajuanAnggota: json['id_pengajuan_anggota']?.toString(),
      judulCustom: json['judul']?.toString(),
    );
  }

  NotificationModel copyWith({bool? statusDibaca}) {
    return NotificationModel(
      idNotifikasi: idNotifikasi,
      jenisNotifikasi: jenisNotifikasi,
      pesanNotifikasi: pesanNotifikasi,
      waktuNotifikasi: waktuNotifikasi,
      statusDibaca: statusDibaca ?? this.statusDibaca,
      idTim: idTim,
      namaTim: namaTim,
      namaKegiatan: namaKegiatan,
      idPengajuanBergabungTim: idPengajuanBergabungTim,
      idPengajuanAnggota: idPengajuanAnggota,
      judulCustom: judulCustom,
    );
  }
}
