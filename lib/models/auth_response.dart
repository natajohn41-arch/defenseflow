import 'user.dart';

class AuthResponse {
  final User? user;
  final String? token;
  final String? refreshToken;
  final String? message;
  final bool success;
  final DateTime? expiresAt;

  AuthResponse({
    this.user,
    this.token,
    this.refreshToken,
    this.message,
    required this.success,
    this.expiresAt,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    try {
      return AuthResponse(
        user: json['user'] != null ? User.fromJson(json['user']) : null,
        token: json['token']?.toString() ?? json['access_token']?.toString(),
        refreshToken: json['refreshToken']?.toString() ?? json['refresh_token']?.toString(),
        message: json['message']?.toString(),
        success: json['success'] as bool? ?? false,
        expiresAt: json['expiresAt'] != null 
            ? DateTime.tryParse(json['expiresAt'].toString())
            : json['expires_at'] != null
                ? DateTime.tryParse(json['expires_at'].toString())
                : null,
      );
    } catch (e) {
      return AuthResponse(
        user: null,
        token: null,
        message: 'Erreur parsing réponse: $e',
        success: false,
      );
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'user': user?.toJson(),
      'token': token,
      'refreshToken': refreshToken,
      'message': message,
      'success': success,
      'expiresAt': expiresAt?.toIso8601String(),
    };
  }

  bool get hasToken => token != null && token!.isNotEmpty;
  
  bool get hasRefreshToken => refreshToken != null && refreshToken!.isNotEmpty;
  
  bool get isExpired {
    if (expiresAt == null) return false;
    return DateTime.now().isAfter(expiresAt!);
  }

  @override
  String toString() {
    return 'AuthResponse(success: $success, user: ${user?.email}, hasToken: $hasToken)';
  }
}