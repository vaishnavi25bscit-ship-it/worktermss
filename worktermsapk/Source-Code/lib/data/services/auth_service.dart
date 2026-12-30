import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:workterms/core/utils/validators.dart';
import 'package:workterms/data/models/user_account.dart';

class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Local, privacy-first authentication.
///
/// Accounts never leave the device. Passwords are salted and stretched with
/// 12,000 rounds of HMAC-SHA256 before being stored, and the plain password is
/// never written to disk or logs.
class AuthService {
  AuthService(this._prefs);

  final SharedPreferences _prefs;

  static const String _usersKey = 'workterms.auth.users.v1';
  static const String _sessionKey = 'workterms.auth.session.v1';
  static const int _iterations = 12000;

  List<_StoredUser> _loadUsers() {
    final String? raw = _prefs.getString(_usersKey);
    if (raw == null || raw.isEmpty) return <_StoredUser>[];
    try {
      final List<dynamic> decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((dynamic item) => _StoredUser.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return <_StoredUser>[];
    }
  }

  Future<void> _saveUsers(List<_StoredUser> users) async {
    await _prefs.setString(
      _usersKey,
      jsonEncode(users.map((_StoredUser u) => u.toJson()).toList()),
    );
  }

  Future<UserAccount> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final String cleanName = name.trim().replaceAll(RegExp(r'\s+'), ' ');
    final String cleanEmail = email.trim().toLowerCase();
    final String? nameError = Validators.name(cleanName);
    if (nameError != null) throw AuthException(nameError);
    final String? emailError = Validators.email(cleanEmail);
    if (emailError != null) throw AuthException(emailError);
    final String? passwordError = Validators.password(password);
    if (passwordError != null) throw AuthException(passwordError);
    final List<_StoredUser> users = _loadUsers();

    if (users.any((_StoredUser u) => u.email == cleanEmail)) {
      throw const AuthException(
        'An account with this email already exists. Try signing in instead.',
      );
    }

    final String salt = _generateSalt();
    final String hash = _stretchPassword(password, salt, _iterations);
    final _StoredUser user = _StoredUser(
      id: 'u_${DateTime.now().microsecondsSinceEpoch}',
      name: cleanName,
      email: cleanEmail,
      salt: salt,
      passwordHash: hash,
      iterations: _iterations,
      createdAt: DateTime.now().toUtc(),
    );
    users.add(user);
    await _saveUsers(users);
    await _prefs.setString(_sessionKey, user.id);
    return user.toAccount();
  }

  Future<UserAccount> login({
    required String email,
    required String password,
  }) async {
    final String cleanEmail = email.trim().toLowerCase();
    final List<_StoredUser> users = _loadUsers();
    final int index = users.indexWhere((_StoredUser u) => u.email == cleanEmail);

    if (cleanEmail.isEmpty || password.isEmpty || index == -1) {
      // Use the same generic message for unknown email and wrong password so
      // the login form does not reveal which emails are registered.
      throw const AuthException('Incorrect email or password. Please try again.');
    }

    final _StoredUser user = users[index];
    final String candidate = _stretchPassword(
      password,
      user.salt,
      user.iterations,
    );
    if (!_constantTimeEquals(candidate, user.passwordHash)) {
      throw const AuthException('Incorrect email or password. Please try again.');
    }

    await _prefs.setString(_sessionKey, user.id);
    return user.toAccount();
  }

  UserAccount? currentUser() {
    final String? id = _prefs.getString(_sessionKey);
    if (id == null) return null;
    for (final _StoredUser user in _loadUsers()) {
      if (user.id == id) return user.toAccount();
    }
    return null;
  }

  /// Updates the signed-in learner's name and email after checking for clashes.
  Future<UserAccount> updateProfile({
    required String userId,
    required String name,
    required String email,
  }) async {
    final String cleanName = name.trim().replaceAll(RegExp(r'\s+'), ' ');
    final String cleanEmail = email.trim().toLowerCase();
    final String? nameError = Validators.name(cleanName);
    if (nameError != null) throw AuthException(nameError);
    final String? emailError = Validators.email(cleanEmail);
    if (emailError != null) throw AuthException(emailError);
    final List<_StoredUser> users = _loadUsers();
    final int index = users.indexWhere((_StoredUser u) => u.id == userId);
    if (index == -1) {
      throw const AuthException('Your account could not be found. Please sign in again.');
    }
    final bool emailTaken = users.any(
      (_StoredUser u) => u.id != userId && u.email == cleanEmail,
    );
    if (emailTaken) {
      throw const AuthException(
        'That email is already used by another account on this device.',
      );
    }
    final _StoredUser updated = users[index].copyWith(
      name: cleanName,
      email: cleanEmail,
    );
    users[index] = updated;
    await _saveUsers(users);
    return updated.toAccount();
  }

  Future<void> logout() => _prefs.remove(_sessionKey);

  String _generateSalt() {
    final Random secure = Random.secure();
    final List<int> bytes = List<int>.generate(16, (_) => secure.nextInt(256));
    return base64UrlEncode(bytes);
  }

  String _stretchPassword(String password, String salt, int iterations) {
    final Hmac hmac = Hmac(sha256, utf8.encode(password));
    final List<int> saltBytes = utf8.encode(salt);
    List<int> block = hmac.convert(<int>[...saltBytes, 0, 0, 0, 1]).bytes;
    final List<int> result = List<int>.from(block);
    for (int i = 1; i < iterations; i++) {
      block = hmac.convert(block).bytes;
      for (int j = 0; j < result.length; j++) {
        result[j] ^= block[j];
      }
    }
    return base64UrlEncode(result);
  }

  bool _constantTimeEquals(String a, String b) {
    if (a.length != b.length) return false;
    int diff = 0;
    for (int i = 0; i < a.length; i++) {
      diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return diff == 0;
  }
}

class _StoredUser {
  const _StoredUser({
    required this.id,
    required this.name,
    required this.email,
    required this.salt,
    required this.passwordHash,
    required this.iterations,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String email;
  final String salt;
  final String passwordHash;
  final int iterations;
  final DateTime createdAt;

  UserAccount toAccount() => UserAccount(
        id: id,
        name: name,
        email: email,
        createdAt: createdAt,
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'email': email,
        'salt': salt,
        'passwordHash': passwordHash,
        'iterations': iterations,
        'createdAt': createdAt.toIso8601String(),
      };

  _StoredUser copyWith({String? name, String? email}) => _StoredUser(
        id: id,
        name: name ?? this.name,
        email: email ?? this.email,
        salt: salt,
        passwordHash: passwordHash,
        iterations: iterations,
        createdAt: createdAt,
      );

  factory _StoredUser.fromJson(Map<String, dynamic> json) => _StoredUser(
        id: json['id'] as String,
        name: json['name'] as String,
        email: json['email'] as String,
        salt: json['salt'] as String,
        passwordHash: json['passwordHash'] as String,
        iterations: json['iterations'] as int? ?? 12000,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}
