// lib/services/api/student_service.dart
import 'package:dio/dio.dart';
import '../../models/student.dart';
import 'api_client.dart';
import '../../constants/app_constants.dart';

class StudentService {
  final ApiClient _apiClient = ApiClient();
  
  Future<List<Student>> getStudents({
    int page = 1,
    String? program,
    String? level,
    CancelToken? cancelToken,
  }) async {
    try {
      final params = <String, dynamic>{
        'page': page,
        'limit': AppConstants.itemsPerPage,
      };
      
      if (program != null && program.isNotEmpty) {
        params['program'] = program;
      }
      
      if (level != null && level.isNotEmpty) {
        params['level'] = level;
      }
      
      final response = await _apiClient.get<List<dynamic>>(
        '/students',
        params: params,
        cancelToken: cancelToken,
      );
      
      final data = response.data;
      if (data == null) {
        return [];
      }
      
      if (response.statusCode == 200) {
        final List<dynamic> items = data;
        final List<Student> students = items
            .whereType<Map<String, dynamic>>()
            .map((json) => Student.fromJson(json))
            .toList();
        return students;
      }
      return [];
    } on DioException catch (e) {
      if (AppConstants.debugLogging) {
        print('❌ Error fetching students: ${e.message}');
      }
      return [];
    } catch (e) {
      if (AppConstants.debugLogging) {
        print('❌ Unexpected error fetching students: $e');
      }
      return [];
    }
  }
  
  Future<Student?> getStudentById({
    required String id,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        '/students/$id',
        cancelToken: cancelToken,
      );
      
      final data = response.data;
      if (data == null) {
        return null;
      }
      
      if (response.statusCode == 200) {
        if (data['success'] == true) {
          return Student.fromJson(data['data']);
        }
      }
      return null;
    } on DioException catch (e) {
      if (AppConstants.debugLogging) {
        print('❌ Error fetching student: ${e.message}');
      }
      return null;
    } catch (e) {
      if (AppConstants.debugLogging) {
        print('❌ Unexpected error fetching student: $e');
      }
      return null;
    }
  }
  
  Future<Student?> createStudent({
    required Student student,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        '/students',
        data: student.toJson(),
        cancelToken: cancelToken,
      );
      
      final data = response.data;
      if (data == null) {
        return null;
      }
      
      if (response.statusCode == 201) {
        if (data['success'] == true) {
          return Student.fromJson(data['data']);
        }
      }
      return null;
    } on DioException catch (e) {
      if (AppConstants.debugLogging) {
        print('❌ Error creating student: ${e.message}');
      }
      return null;
    } catch (e) {
      if (AppConstants.debugLogging) {
        print('❌ Unexpected error creating student: $e');
      }
      return null;
    }
  }
  
  Future<bool> updateStudent({
    required String id,
    required Student student,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _apiClient.put<Map<String, dynamic>>(
        '/students/$id',
        data: student.toJson(),
        cancelToken: cancelToken,
      );
      
      final data = response.data;
      if (data == null) {
        return false;
      }
      
      return response.statusCode == 200 && data['success'] == true;
    } on DioException catch (e) {
      if (AppConstants.debugLogging) {
        print('❌ Error updating student: ${e.message}');
      }
      return false;
    } catch (e) {
      if (AppConstants.debugLogging) {
        print('❌ Unexpected error updating student: $e');
      }
      return false;
    }
  }
  
  Future<bool> deleteStudent({
    required String id,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _apiClient.delete<Map<String, dynamic>>(
        '/students/$id',
        cancelToken: cancelToken,
      );
      
      final data = response.data;
      if (data == null) {
        return false;
      }
      
      return response.statusCode == 200 && data['success'] == true;
    } on DioException catch (e) {
      if (AppConstants.debugLogging) {
        print('❌ Error deleting student: ${e.message}');
      }
      return false;
    } catch (e) {
      if (AppConstants.debugLogging) {
        print('❌ Unexpected error deleting student: $e');
      }
      return false;
    }
  }
  
  Future<List<Student>> searchStudents({
    required String query,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _apiClient.get<List<dynamic>>(
        '/students/search',
        params: {'q': query},
        cancelToken: cancelToken,
      );
      
      final data = response.data;
      if (data == null) {
        return [];
      }
      
      if (response.statusCode == 200) {
        final List<dynamic> items = data;
        final List<Student> students = items
            .whereType<Map<String, dynamic>>()
            .map((json) => Student.fromJson(json))
            .toList();
        return students;
      }
      return [];
    } on DioException catch (e) {
      if (AppConstants.debugLogging) {
        print('❌ Error searching students: ${e.message}');
      }
      return [];
    } catch (e) {
      if (AppConstants.debugLogging) {
        print('❌ Unexpected error searching students: $e');
      }
      return [];
    }
  }
  
  Future<bool> uploadProfilePicture({
    required String studentId,
    required String filePath,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _apiClient.uploadFile<Map<String, dynamic>>(
        '/students/$studentId/profile-picture',
        filePath,
        fieldName: 'profilePicture',
        cancelToken: cancelToken,
      );
      
      final data = response.data;
      if (data == null) {
        return false;
      }
      
      return response.statusCode == 200 && data['success'] == true;
    } on DioException catch (e) {
      if (AppConstants.debugLogging) {
        print('❌ Error uploading profile picture: ${e.message}');
      }
      return false;
    } catch (e) {
      if (AppConstants.debugLogging) {
        print('❌ Unexpected error uploading profile picture: $e');
      }
      return false;
    }
  }
  
  Future<List<Student>> getStudentsWithTheses({
    bool? hasThesis,
    int page = 1,
    CancelToken? cancelToken,
  }) async {
    try {
      final params = <String, dynamic>{
        'page': page,
        'limit': AppConstants.itemsPerPage,
      };
      
      if (hasThesis != null) {
        params['hasThesis'] = hasThesis;
      }
      
      final response = await _apiClient.get<List<dynamic>>(
        '/students/with-theses',
        params: params,
        cancelToken: cancelToken,
      );
      
      final data = response.data;
      if (data == null) {
        return [];
      }
      
      if (response.statusCode == 200) {
        final List<dynamic> items = data;
        final List<Student> students = items
            .whereType<Map<String, dynamic>>()
            .map((json) => Student.fromJson(json))
            .toList();
        return students;
      }
      return [];
    } on DioException catch (e) {
      if (AppConstants.debugLogging) {
        print('❌ Error fetching students with theses: ${e.message}');
      }
      return [];
    } catch (e) {
      if (AppConstants.debugLogging) {
        print('❌ Unexpected error fetching students with theses: $e');
      }
      return [];
    }
  }
  
  Future<List<Student>> getStudentsWithoutDefense({
    int page = 1,
    CancelToken? cancelToken,
  }) async {
    try {
      final params = <String, dynamic>{
        'page': page,
        'limit': AppConstants.itemsPerPage,
      };
      
      final response = await _apiClient.get<List<dynamic>>(
        '/students/without-defense',
        params: params,
        cancelToken: cancelToken,
      );
      
      final data = response.data;
      if (data == null) {
        return [];
      }
      
      if (response.statusCode == 200) {
        final List<dynamic> items = data;
        final List<Student> students = items
            .whereType<Map<String, dynamic>>()
            .map((json) => Student.fromJson(json))
            .toList();
        return students;
      }
      return [];
    } on DioException catch (e) {
      if (AppConstants.debugLogging) {
        print('❌ Error fetching students without defense: ${e.message}');
      }
      return [];
    } catch (e) {
      if (AppConstants.debugLogging) {
        print('❌ Unexpected error fetching students without defense: $e');
      }
      return [];
    }
  }
  
  Future<List<Student>> getStudentsBySupervisor({
    required String professorId,
    int page = 1,
    CancelToken? cancelToken,
  }) async {
    try {
      final params = <String, dynamic>{
        'page': page,
        'limit': AppConstants.itemsPerPage,
      };
      
      final response = await _apiClient.get<List<dynamic>>(
        '/students/supervisor/$professorId',
        params: params,
        cancelToken: cancelToken,
      );
      
      final data = response.data;
      if (data == null) {
        return [];
      }
      
      if (response.statusCode == 200) {
        final List<dynamic> items = data;
        final List<Student> students = items
            .whereType<Map<String, dynamic>>()
            .map((json) => Student.fromJson(json))
            .toList();
        return students;
      }
      return [];
    } on DioException catch (e) {
      if (AppConstants.debugLogging) {
        print('❌ Error fetching students by supervisor: ${e.message}');
      }
      return [];
    } catch (e) {
      if (AppConstants.debugLogging) {
        print('❌ Unexpected error fetching students by supervisor: $e');
      }
      return [];
    }
  }
}