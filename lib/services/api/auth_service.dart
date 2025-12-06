// lib/services/api/auth_service.dart
import 'package:dio/dio.dart';
import '../../models/auth_response.dart';
import '../../models/user.dart';
import 'api_client.dart';

class AuthService {
  final ApiClient _apiClient = ApiClient();
  
  Future<AuthResponse> login({
    required String email,
    required String password,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        '/auth/login',
        data: {
          'email': email,
          'password': password,
        },
        cancelToken: cancelToken,
      );
      
      final data = response.data;
      if (data == null) {
        return AuthResponse(
          message: 'No response data',
          success: false,
        );
      }
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        if (data['success'] == true) {
          return AuthResponse.fromJson(data);
        }
        return AuthResponse(
          message: data['message'] ?? 'Login failed',
          success: false,
        );
      }
      
      return AuthResponse(
        message: 'Server error: ${response.statusCode}',
        success: false,
      );
    } on DioException catch (e) {
      if (e.type == DioExceptionType.cancel) {
        return AuthResponse(
          message: 'Request cancelled',
          success: false,
        );
      }
      return AuthResponse(
        message: 'Connection error: ${e.message}',
        success: false,
      );
    } catch (e) {
      return AuthResponse(
        message: 'Unexpected error: $e',
        success: false,
      );
    }
  }
  
  Future<AuthResponse> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required String role,
    String? phone,
    String? program,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        '/auth/register',
        data: {
          'firstName': firstName,
          'lastName': lastName,
          'email': email,
          'password': password,
          'role': role,
          'phone': phone,
          'program': program,
        },
        cancelToken: cancelToken,
      );
      
      final data = response.data;
      if (data == null) {
        return AuthResponse(
          message: 'No response data',
          success: false,
        );
      }
      
      if (response.statusCode == 201) {
        if (data['success'] == true) {
          return AuthResponse.fromJson(data);
        }
        return AuthResponse(
          message: data['message'] ?? 'Registration failed',
          success: false,
        );
      }
      
      return AuthResponse(
        message: 'Server error: ${response.statusCode}',
        success: false,
      );
    } on DioException catch (e) {
      if (e.type == DioExceptionType.cancel) {
        return AuthResponse(
          message: 'Request cancelled',
          success: false,
        );
      }
      return AuthResponse(
        message: 'Connection error: ${e.message}',
        success: false,
      );
    } catch (e) {
      return AuthResponse(
        message: 'Unexpected error: $e',
        success: false,
      );
    }
  }
  
  Future<AuthResponse> logout({CancelToken? cancelToken}) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        '/auth/logout',
        cancelToken: cancelToken,
      );
      
      final data = response.data;
      if (data == null) {
        return AuthResponse(
          message: 'No response data',
          success: false,
        );
      }
      
      if (response.statusCode == 200) {
        if (data['success'] == true) {
          return AuthResponse.fromJson(data);
        }
        return AuthResponse(
          message: data['message'] ?? 'Logout failed',
          success: false,
        );
      }
      
      return AuthResponse(
        message: 'Server error: ${response.statusCode}',
        success: false,
      );
    } on DioException catch (e) {
      if (e.type == DioExceptionType.cancel) {
        return AuthResponse(
          message: 'Request cancelled',
          success: false,
        );
      }
      return AuthResponse(
        message: 'Connection error: ${e.message}',
        success: false,
      );
    } catch (e) {
      return AuthResponse(
        message: 'Unexpected error: $e',
        success: false,
      );
    }
  }
  
  Future<AuthResponse> refreshToken({
    required String token,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        '/auth/refresh',
        data: {'token': token},
        cancelToken: cancelToken,
      );
      
      final data = response.data;
      if (data == null) {
        return AuthResponse(
          message: 'No response data',
          success: false,
        );
      }
      
      if (response.statusCode == 200) {
        if (data['success'] == true) {
          return AuthResponse.fromJson(data);
        }
        return AuthResponse(
          message: data['message'] ?? 'Token refresh failed',
          success: false,
        );
      }
      
      return AuthResponse(
        message: 'Server error: ${response.statusCode}',
        success: false,
      );
    } on DioException catch (e) {
      if (e.type == DioExceptionType.cancel) {
        return AuthResponse(
          message: 'Request cancelled',
          success: false,
        );
      }
      return AuthResponse(
        message: 'Connection error: ${e.message}',
        success: false,
      );
    } catch (e) {
      return AuthResponse(
        message: 'Unexpected error: $e',
        success: false,
      );
    }
  }
  
  Future<AuthResponse> forgotPassword({
    required String email,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        '/auth/forgot-password',
        data: {'email': email},
        cancelToken: cancelToken,
      );
      
      final data = response.data;
      if (data == null) {
        return AuthResponse(
          message: 'No response data',
          success: false,
        );
      }
      
      if (response.statusCode == 200) {
        if (data['success'] == true) {
          return AuthResponse(
            message: data['message'] ?? 'Password reset email sent',
            success: true,
          );
        }
        return AuthResponse(
          message: data['message'] ?? 'Password reset failed',
          success: false,
        );
      }
      
      return AuthResponse(
        message: 'Server error: ${response.statusCode}',
        success: false,
      );
    } on DioException catch (e) {
      if (e.type == DioExceptionType.cancel) {
        return AuthResponse(
          message: 'Request cancelled',
          success: false,
        );
      }
      return AuthResponse(
        message: 'Connection error: ${e.message}',
        success: false,
      );
    } catch (e) {
      return AuthResponse(
        message: 'Unexpected error: $e',
        success: false,
      );
    }
  }
  
  Future<AuthResponse> resetPassword({
    required String token,
    required String newPassword,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        '/auth/reset-password',
        data: {
          'token': token,
          'newPassword': newPassword,
        },
        cancelToken: cancelToken,
      );
      
      final data = response.data;
      if (data == null) {
        return AuthResponse(
          message: 'No response data',
          success: false,
        );
      }
      
      if (response.statusCode == 200) {
        if (data['success'] == true) {
          return AuthResponse(
            message: data['message'] ?? 'Password reset successful',
            success: true,
          );
        }
        return AuthResponse(
          message: data['message'] ?? 'Password reset failed',
          success: false,
        );
      }
      
      return AuthResponse(
        message: 'Server error: ${response.statusCode}',
        success: false,
      );
    } on DioException catch (e) {
      if (e.type == DioExceptionType.cancel) {
        return AuthResponse(
          message: 'Request cancelled',
          success: false,
        );
      }
      return AuthResponse(
        message: 'Connection error: ${e.message}',
        success: false,
      );
    } catch (e) {
      return AuthResponse(
        message: 'Unexpected error: $e',
        success: false,
      );
    }
  }
  
  Future<User?> getCurrentUser({CancelToken? cancelToken}) async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        '/auth/me',
        cancelToken: cancelToken,
      );
      
      final data = response.data;
      if (data == null) {
        return null;
      }
      
      if (response.statusCode == 200) {
        if (data['success'] == true) {
          return User.fromJson(data['user']);
        }
      }
      
      return null;
    } catch (e) {
      return null;
    }
  }
}