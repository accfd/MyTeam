/// Model immutable data akun & autentikasi pengguna MyTeam.
class UserModel {
  final String idPengguna;
  final String nim;
  final String namaPengguna;
  final String? fotoProfil;
  final String token;

  const UserModel({
    required this.idPengguna,
    required this.nim,
    required this.namaPengguna,
    this.fotoProfil,
    required this.token,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>? ?? json;
    final pengguna = data['pengguna'] as Map<String, dynamic>?;

    if (pengguna != null) {
      return UserModel(
        idPengguna: pengguna['id_pengguna']?.toString() ?? '',
        nim: pengguna['nim']?.toString() ?? '',
        namaPengguna: pengguna['nama_pengguna']?.toString() ?? '',
        fotoProfil: pengguna['foto_profil']?.toString(),
        token: data['token']?.toString() ?? '',
      );
    }

    return UserModel(
      idPengguna: data['id_pengguna']?.toString() ?? '',
      nim: data['nim']?.toString() ?? '',
      namaPengguna: data['nama_pengguna']?.toString() ?? '',
      fotoProfil: data['foto_profil']?.toString(),
      token: data['token']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id_pengguna': idPengguna,
        'nim': nim,
        'nama_pengguna': namaPengguna,
        'foto_profil': fotoProfil,
        'token': token,
      };
}
