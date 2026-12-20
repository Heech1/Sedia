/// Profil pemilik toko (satu akun = satu toko).
class UserProfile {
  const UserProfile({
    required this.uid,
    required this.ownerName,
    required this.storeName,
    required this.email,
    required this.createdAt,
  });

  final String uid;
  final String ownerName;
  final String storeName;
  final String email;
  final DateTime createdAt;

  /// Nama depan untuk sapaan ("Selamat pagi, Siti").
  String get firstName => ownerName.trim().split(' ').first;

  /// Inisial untuk avatar ("Siti Aminah" → "SA").
  String get initials {
    final parts = ownerName.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    return parts.take(2).map((p) => p[0].toUpperCase()).join();
  }

  UserProfile copyWith({String? ownerName, String? storeName}) => UserProfile(
    uid: uid,
    ownerName: ownerName ?? this.ownerName,
    storeName: storeName ?? this.storeName,
    email: email,
    createdAt: createdAt,
  );

  Map<String, Object?> toJson() => {
    'uid': uid,
    'ownerName': ownerName,
    'storeName': storeName,
    'email': email,
    'createdAt': createdAt.millisecondsSinceEpoch,
    'updatedAt': DateTime.now().millisecondsSinceEpoch,
  };

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
    uid: json['uid'] as String,
    ownerName: json['ownerName'] as String? ?? '',
    storeName: json['storeName'] as String? ?? '',
    email: json['email'] as String? ?? '',
    createdAt: DateTime.fromMillisecondsSinceEpoch((json['createdAt'] as num? ?? 0).toInt()),
  );
}
