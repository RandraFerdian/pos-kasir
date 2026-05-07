class UserModel {
  final int idUser;
  final String nama;
  final String username;
  final String role; 

  UserModel({
    required this.idUser,
    required this.nama,
    required this.username,
    required this.role,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      idUser: json['id_user'],
      nama: json['nama'],
      username: json['username'],
      role: json['role'],
    );
  }
}
