import 'dart:convert';

/// Offline user account created during registration.
class UserAccount {
  const UserAccount({
    required this.id,
    required this.name,
    required this.email,
    required this.passwordDigest,
    required this.createdAtIso,
  });

  final String id;
  final String name;
  final String email;
  final String passwordDigest;
  final String createdAtIso;

  /// First name or full name for friendly greetings.
  String get firstName {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'Learner';
    return trimmed.split(RegExp(r'\s+')).first;
  }

  /// Up to two uppercase initials for the profile avatar.
  String get initials {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'G';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  /// Deterministic pure-Dart salted digest so plain passwords are not stored raw.
  static String hashPassword({
    required String email,
    required String password,
  }) {
    final input = utf8.encode('${email.trim().toLowerCase()}::$password');
    var h1 = 0x811c9dc5;
    var h2 = 0x9e3779b9;
    for (final byte in input) {
      h1 ^= byte;
      h1 = (h1 * 0x01000193) & 0xffffffff;
      h2 = ((h2 << 5) + h2 + byte) & 0xffffffff;
    }
    return '${h1.toRadixString(16).padLeft(8, '0')}'
        '${h2.toRadixString(16).padLeft(8, '0')}';
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'passwordDigest': passwordDigest,
        'createdAtIso': createdAtIso,
      };

  factory UserAccount.fromJson(Map<String, dynamic> json) {
    return UserAccount(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      passwordDigest: json['passwordDigest'] as String,
      createdAtIso: json['createdAtIso'] as String,
    );
  }
}
