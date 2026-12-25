import '../services/password_security.dart';

/// Offline user account created during registration with salted PBKDF2 hash.
class UserAccount {
  const UserAccount({
    required this.id,
    required this.name,
    required this.email,
    required this.salt,
    required this.iterations,
    required this.passwordDigest,
    required this.createdAtIso,
    this.failedAttempts = 0,
    this.lockedUntilIso,
  });

  final String id;
  final String name;
  final String email;
  final String salt;
  final int iterations;
  final String passwordDigest;
  final String createdAtIso;
  final int failedAttempts;
  final String? lockedUntilIso;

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

  bool isLockedAt(DateTime now) {
    if (lockedUntilIso == null) return false;
    final lockedUntil = DateTime.tryParse(lockedUntilIso!);
    if (lockedUntil == null) return false;
    return now.isBefore(lockedUntil);
  }

  int remainingLockSeconds(DateTime now) {
    if (lockedUntilIso == null) return 0;
    final lockedUntil = DateTime.tryParse(lockedUntilIso!);
    if (lockedUntil == null) return 0;
    final diff = lockedUntil.difference(now).inSeconds;
    return diff > 0 ? diff + 1 : 0;
  }

  bool verifyPassword(String candidatePassword) {
    return PasswordSecurity.verifyPassword(
      password: candidatePassword,
      salt: salt,
      iterations: iterations,
      expectedDigest: passwordDigest,
    );
  }

  UserAccount copyWith({
    int? failedAttempts,
    String? lockedUntilIso,
    bool clearLock = false,
  }) {
    return UserAccount(
      id: id,
      name: name,
      email: email,
      salt: salt,
      iterations: iterations,
      passwordDigest: passwordDigest,
      createdAtIso: createdAtIso,
      failedAttempts: failedAttempts ?? this.failedAttempts,
      lockedUntilIso: clearLock ? null : (lockedUntilIso ?? this.lockedUntilIso),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'salt': salt,
        'iterations': iterations,
        'passwordDigest': passwordDigest,
        'createdAtIso': createdAtIso,
        'failedAttempts': failedAttempts,
        'lockedUntilIso': lockedUntilIso,
      };

  factory UserAccount.fromJson(Map<String, dynamic> json) {
    return UserAccount(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      salt: (json['salt'] as String?) ?? '',
      iterations:
          (json['iterations'] as int?) ?? PasswordSecurity.defaultIterations,
      passwordDigest: json['passwordDigest'] as String,
      createdAtIso: json['createdAtIso'] as String,
      failedAttempts: (json['failedAttempts'] as int?) ?? 0,
      lockedUntilIso: json['lockedUntilIso'] as String?,
    );
  }
}

/// Persisted active login session with CSPRNG token and expiration timestamp.
class AuthSession {
  const AuthSession({
    required this.token,
    required this.userId,
    required this.email,
    required this.issuedAtIso,
    required this.expiresAtIso,
  });

  final String token;
  final String userId;
  final String email;
  final String issuedAtIso;
  final String expiresAtIso;

  bool isExpiredAt(DateTime now) {
    final expiry = DateTime.tryParse(expiresAtIso);
    if (expiry == null) return true;
    return !now.isBefore(expiry);
  }

  Map<String, dynamic> toJson() => {
        'token': token,
        'userId': userId,
        'email': email,
        'issuedAtIso': issuedAtIso,
        'expiresAtIso': expiresAtIso,
      };

  factory AuthSession.fromJson(Map<String, dynamic> json) {
    return AuthSession(
      token: json['token'] as String,
      userId: json['userId'] as String,
      email: json['email'] as String,
      issuedAtIso: json['issuedAtIso'] as String,
      expiresAtIso: json['expiresAtIso'] as String,
    );
  }
}
