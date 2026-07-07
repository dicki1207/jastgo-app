class UserModel {
  final int id;
  final String name;
  final String? namaLengkap;
  final String email;
  final String? noHp;
  final String? alamat;
  final String role;

  UserModel({
    required this.id,
    required this.name,
    this.namaLengkap,
    required this.email,
    this.noHp,
    this.alamat,
    required this.role,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      name: json['name'] ?? '',
      namaLengkap: json['nama_lengkap'],
      email: json['email'] ?? '',
      noHp: json['no_hp'],
      alamat: json['alamat'],
      role: json['role'] ?? 'pengguna',
    );
  }
}
