// lib/services/api/defense_service.dart
import 'package:dio/dio.dart';
import '../../models/defense.dart';
import '../../models/defense_status.dart';
import 'api_client.dart';
import '../../constants/app_constants.dart';

class DefenseService {
  final ApiClient _apiClient = ApiClient();
  
  Future<List<Defense>> getDefenses({
    int page = 1,
    DateTime? date,
    String? status,
    CancelToken? cancelToken,
  }) async {
    try {
      final params = <String, dynamic>{
        'page': page,
        'limit': AppConstants.itemsPerPage,
      };
      
      if (date != null) {
        params['date'] = date.toIso8601String();
      }
      
      if (status != null && status.isNotEmpty) {
        params['status'] = status;
      }
      
      final response = await _apiClient.get<List<dynamic>>(
        '/defenses',
        params: params,
        cancelToken: cancelToken,
      );
      
      final data = response.data;
      if (data == null) {
        return [];
      }
      
      if (response.statusCode == 200) {
        final List<dynamic> items = data;
        final List<Defense> defenses = items
            .whereType<Map<String, dynamic>>()
            .map((json) => Defense.fromJson(json))
            .toList();
        return defenses;
      }
      return [];
    } on DioException catch (e) {
      if (AppConstants.debugLogging) {
        print('❌ Error fetching defenses: ${e.message}');
      }
      return [];
    } catch (e) {
      if (AppConstants.debugLogging) {
        print('❌ Unexpected error fetching defenses: $e');
      }
      return [];
    }
  }
  
  Future<Defense?> getDefenseById({
    required String id,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        '/defenses/$id',
        cancelToken: cancelToken,
      );
      
      final data = response.data;
      if (data == null) {
        return null;
      }
      
      if (response.statusCode == 200) {
        if (data['success'] == true) {
          return Defense.fromJson(data['data']);
        }
      }
      return null;
    } on DioException catch (e) {
      if (AppConstants.debugLogging) {
        print('❌ Error fetching defense: ${e.message}');
      }
      return null;
    } catch (e) {
      if (AppConstants.debugLogging) {
        print('❌ Unexpected error fetching defense: $e');
      }
      return null;
    }
  }
  
  Future<List<Defense>> getDefensesByDate({
    required DateTime date,
    CancelToken? cancelToken,
  }) async {
    try {
      final formattedDate = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
      
      final response = await _apiClient.get<List<dynamic>>(
        '/defenses/date/$formattedDate',
        cancelToken: cancelToken,
      );
      
      final data = response.data;
      if (data == null) {
        return [];
      }
      
      if (response.statusCode == 200) {
        final List<dynamic> items = data;
        final List<Defense> defenses = items
            .whereType<Map<String, dynamic>>()
            .map((json) => Defense.fromJson(json))
            .toList();
        return defenses;
      }
      return [];
    } on DioException catch (e) {
      if (AppConstants.debugLogging) {
        print('❌ Error fetching defenses by date: ${e.message}');
      }
      return [];
    } catch (e) {
      if (AppConstants.debugLogging) {
        print('❌ Unexpected error fetching defenses by date: $e');
      }
      return [];
    }
  }
  
  Future<Defense?> createDefense({
    required Defense defense,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        '/defenses',
        data: defense.toJson(),
        cancelToken: cancelToken,
      );
      
      final data = response.data;
      if (data == null) {
        return null;
      }
      
      if (response.statusCode == 201) {
        if (data['success'] == true) {
          return Defense.fromJson(data['data']);
        }
      }
      return null;
    } on DioException catch (e) {
      if (AppConstants.debugLogging) {
        print('❌ Error creating defense: ${e.message}');
      }
      return null;
    } catch (e) {
      if (AppConstants.debugLogging) {
        print('❌ Unexpected error creating defense: $e');
      }
      return null;
    }
  }
  
  Future<bool> updateDefense({
    required String id,
    required Defense defense,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _apiClient.put<Map<String, dynamic>>(
        '/defenses/$id',
        data: defense.toJson(),
        cancelToken: cancelToken,
      );
      
      final data = response.data;
      if (data == null) {
        return false;
      }
      
      return response.statusCode == 200 && data['success'] == true;
    } on DioException catch (e) {
      if (AppConstants.debugLogging) {
        print('❌ Error updating defense: ${e.message}');
      }
      return false;
    } catch (e) {
      if (AppConstants.debugLogging) {
        print('❌ Unexpected error updating defense: $e');
      }
      return false;
    }
  }
  
  Future<bool> deleteDefense({
    required String id,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _apiClient.delete<Map<String, dynamic>>(
        '/defenses/$id',
        cancelToken: cancelToken,
      );
      
      final data = response.data;
      if (data == null) {
        return false;
      }
      
      return response.statusCode == 200 && data['success'] == true;
    } on DioException catch (e) {
      if (AppConstants.debugLogging) {
        print('❌ Error deleting defense: ${e.message}');
      }
      return false;
    } catch (e) {
      if (AppConstants.debugLogging) {
        print('❌ Unexpected error deleting defense: $e');
      }
      return false;
    }
  }
  
  Future<List<Defense>> searchDefenses({
    required String query,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _apiClient.get<List<dynamic>>(
        '/defenses/search',
        params: {'q': query},
        cancelToken: cancelToken,
      );
      
      final data = response.data;
      if (data == null) {
        return [];
      }
      
      if (response.statusCode == 200) {
        final List<dynamic> items = data;
        final List<Defense> defenses = items
            .whereType<Map<String, dynamic>>()
            .map((json) => Defense.fromJson(json))
            .toList();
        return defenses;
      }
      return [];
    } on DioException catch (e) {
      if (AppConstants.debugLogging) {
        print('❌ Error searching defenses: ${e.message}');
      }
      return [];
    } catch (e) {
      if (AppConstants.debugLogging) {
        print('❌ Unexpected error searching defenses: $e');
      }
      return [];
    }
  }
  
  Future<List<Defense>> getDefensesByStudent({
    required String studentId,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _apiClient.get<List<dynamic>>(
        '/defenses/student/$studentId',
        cancelToken: cancelToken,
      );
      
      final data = response.data;
      if (data == null) {
        return [];
      }
      
      if (response.statusCode == 200) {
        final List<dynamic> items = data;
        final List<Defense> defenses = items
            .whereType<Map<String, dynamic>>()
            .map((json) => Defense.fromJson(json))
            .toList();
        return defenses;
      }
      return [];
    } on DioException catch (e) {
      if (AppConstants.debugLogging) {
        print('❌ Error fetching student defenses: ${e.message}');
      }
      return [];
    } catch (e) {
      if (AppConstants.debugLogging) {
        print('❌ Unexpected error fetching student defenses: $e');
      }
      return [];
    }
  }
  
  Future<List<Defense>> getDefensesByJury({
    required String professorId,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _apiClient.get<List<dynamic>>(
        '/defenses/jury/$professorId',
        cancelToken: cancelToken,
      );
      
      final data = response.data;
      if (data == null) {
        return [];
      }
      
      if (response.statusCode == 200) {
        final List<dynamic> items = data;
        final List<Defense> defenses = items
            .whereType<Map<String, dynamic>>()
            .map((json) => Defense.fromJson(json))
            .toList();
        return defenses;
      }
      return [];
    } on DioException catch (e) {
      if (AppConstants.debugLogging) {
        print('❌ Error fetching jury defenses: ${e.message}');
      }
      return [];
    } catch (e) {
      if (AppConstants.debugLogging) {
        print('❌ Unexpected error fetching jury defenses: $e');
      }
      return [];
    }
  }
  
  Future<bool> updateDefenseStatus({
    required String id,
    required DefenseStatus status,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _apiClient.patch<Map<String, dynamic>>(
        '/defenses/$id/status',
        data: {'status': status.name},
        cancelToken: cancelToken,
      );
      
      final data = response.data;
      if (data == null) {
        return false;
      }
      
      return response.statusCode == 200 && data['success'] == true;
    } on DioException catch (e) {
      if (AppConstants.debugLogging) {
        print('❌ Error updating defense status: ${e.message}');
      }
      return false;
    } catch (e) {
      if (AppConstants.debugLogging) {
        print('❌ Unexpected error updating defense status: $e');
      }
      return false;
    }
  }
  
  Future<bool> assignJury({
    required String defenseId,
    required String professorId,
    required String role,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        '/defenses/$defenseId/jury',
        data: {
          'professorId': professorId,
          'role': role,
        },
        cancelToken: cancelToken,
      );
      
      final data = response.data;
      if (data == null) {
        return false;
      }
      
      return response.statusCode == 200 && data['success'] == true;
    } on DioException catch (e) {
      if (AppConstants.debugLogging) {
        print('❌ Error assigning jury: ${e.message}');
      }
      return false;
    } catch (e) {
      if (AppConstants.debugLogging) {
        print('❌ Unexpected error assigning jury: $e');
      }
      return false;
    }
  }
  
  Future<bool> removeJury({
    required String defenseId,
    required String professorId,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _apiClient.delete<Map<String, dynamic>>(
        '/defenses/$defenseId/jury/$professorId',
        cancelToken: cancelToken,
      );
      
      final data = response.data;
      if (data == null) {
        return false;
      }
      
      return response.statusCode == 200 && data['success'] == true;
    } on DioException catch (e) {
      if (AppConstants.debugLogging) {
        print('❌ Error removing jury: ${e.message}');
      }
      return false;
    } catch (e) {
      if (AppConstants.debugLogging) {
        print('❌ Unexpected error removing jury: $e');
      }
      return false;
    }
  }
  
  Future<bool> uploadDefenseFile({
    required String defenseId,
    required String filePath,
    String fieldName = 'file',
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _apiClient.uploadFile<Map<String, dynamic>>(
        '/defenses/$defenseId/files',
        filePath,
        fieldName: fieldName,
        cancelToken: cancelToken,
      );
      
      final data = response.data;
      if (data == null) {
        return false;
      }
      
      return response.statusCode == 200 && data['success'] == true;
    } on DioException catch (e) {
      if (AppConstants.debugLogging) {
        print('❌ Error uploading defense file: ${e.message}');
      }
      return false;
    } catch (e) {
      if (AppConstants.debugLogging) {
        print('❌ Unexpected error uploading defense file: $e');
      }
      return false;
    }
  }
}