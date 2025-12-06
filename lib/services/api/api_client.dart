// lib/services/api/api_client.dart
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../constants/app_constants.dart';

class ApiClient {
  late Dio _dio;
  static final ApiClient _instance = ApiClient._internal();
  
  factory ApiClient() => _instance;
  
  ApiClient._internal() {
    _initializeDio();
  }
  
  void _initializeDio() {
    _dio = Dio(
      BaseOptions(
        baseUrl: AppConstants.baseUrl,
        connectTimeout: Duration(seconds: AppConstants.timeoutSeconds),
        receiveTimeout: Duration(seconds: AppConstants.timeoutSeconds),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );
    
    // Add interceptors
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          try {
            // Add authorization token
            final prefs = await SharedPreferences.getInstance();
            final token = prefs.getString(AppConstants.authTokenKey);
            if (token != null && token.isNotEmpty) {
              options.headers['Authorization'] = 'Bearer $token';
            }
            
            // Log request in debug mode
            if (AppConstants.debugLogging) {
              print('🌐 API Request: ${options.method} ${options.uri}');
              if (options.data != null) {
                final data = options.data;
                if (data is Map || data is List) {
                  print('📦 Request Data: ${jsonEncode(data)}');
                } else if (data is FormData) {
                  print('📦 Form Data: ${data.fields}');
                } else {
                  print('📦 Request Data: $data');
                }
              }
            }
            
            return handler.next(options);
          } catch (e) {
            if (AppConstants.debugLogging) {
              print('❌ Error in request interceptor: $e');
            }
            return handler.next(options);
          }
        },
        onResponse: (response, handler) async {
          try {
            // Log response in debug mode
            if (AppConstants.debugLogging) {
              print('✅ API Response: ${response.statusCode} ${response.requestOptions.path}');
              if (response.data != null) {
                final data = response.data;
                if (data is Map || data is List) {
                  print('📥 Response Data: ${jsonEncode(data)}');
                } else {
                  print('📥 Response Data: $data');
                }
              }
            }
            
            return handler.next(response);
          } catch (e) {
            if (AppConstants.debugLogging) {
              print('❌ Error in response interceptor: $e');
            }
            return handler.next(response);
          }
        },
        onError: (error, handler) async {
          try {
            // Log error in debug mode
            if (AppConstants.debugLogging) {
              print('❌ API Error: ${error.type}');
              print('📛 Error Message: ${error.message}');
              if (error.response != null) {
                print('🚫 Status Code: ${error.response!.statusCode}');
                if (error.response!.data != null) {
                  print('📄 Error Data: ${error.response!.data}');
                }
              }
            }
            
            // Handle token expiration (401 Unauthorized)
            if (error.response?.statusCode == 401) {
              // Clear auth data
              final prefs = await SharedPreferences.getInstance();
              await prefs.remove(AppConstants.authTokenKey);
              await prefs.remove(AppConstants.userDataKey);
              
              // You could trigger a logout event here
              if (AppConstants.debugLogging) {
                print('🔒 Session expired - User logged out');
              }
            }
            
            // Handle server errors (500+)
            if (error.response?.statusCode != null && 
                error.response!.statusCode! >= 500) {
              if (AppConstants.debugLogging) {
                print('🚨 Server Error: ${error.response!.statusCode}');
              }
            }
            
            return handler.next(error);
          } catch (e) {
            if (AppConstants.debugLogging) {
              print('❌ Error in error interceptor: $e');
            }
            return handler.next(error);
          }
        },
      ),
    );
    
    // Add logging in debug mode
    if (AppConstants.debugLogging) {
      _dio.interceptors.add(
        LogInterceptor(
          request: true,
          requestHeader: true,
          requestBody: true,
          responseHeader: true,
          responseBody: true,
          error: true,
          logPrint: (object) {
            if (AppConstants.debugLogging) {
              print(object);
            }
          },
        ),
      );
    }
  }
  
  // GET request
  Future<Response<T>> get<T>(
    String endpoint, {
    Map<String, dynamic>? params,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      return await _dio.get<T>(
        endpoint,
        queryParameters: params,
        options: options,
        cancelToken: cancelToken,
      );
    } catch (e) {
      // Return a mock response for development
      if (AppConstants.isDevelopment) {
        return Response<T>(
          data: _mockResponse(endpoint, 'GET', params) as T?,
          statusCode: 200,
          requestOptions: RequestOptions(
            path: endpoint,
            method: 'GET',
          ),
        );
      }
      rethrow;
    }
  }
  
  // POST request
  Future<Response<T>> post<T>(
    String endpoint, {
    dynamic data,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      return await _dio.post<T>(
        endpoint,
        data: data,
        options: options,
        cancelToken: cancelToken,
      );
    } catch (e) {
      // Return a mock response for development
      if (AppConstants.isDevelopment) {
        return Response<T>(
          data: _mockResponse(endpoint, 'POST', null, data) as T?,
          statusCode: 200,
          requestOptions: RequestOptions(
            path: endpoint,
            method: 'POST',
          ),
        );
      }
      rethrow;
    }
  }
  
  // PUT request
  Future<Response<T>> put<T>(
    String endpoint, {
    dynamic data,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      return await _dio.put<T>(
        endpoint,
        data: data,
        options: options,
        cancelToken: cancelToken,
      );
    } catch (e) {
      // Return a mock response for development
      if (AppConstants.isDevelopment) {
        return Response<T>(
          data: _mockResponse(endpoint, 'PUT', null, data) as T?,
          statusCode: 200,
          requestOptions: RequestOptions(
            path: endpoint,
            method: 'PUT',
          ),
        );
      }
      rethrow;
    }
  }
  
  // PATCH request
  Future<Response<T>> patch<T>(
    String endpoint, {
    dynamic data,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      return await _dio.patch<T>(
        endpoint,
        data: data,
        options: options,
        cancelToken: cancelToken,
      );
    } catch (e) {
      // Return a mock response for development
      if (AppConstants.isDevelopment) {
        return Response<T>(
          data: _mockResponse(endpoint, 'PATCH', null, data) as T?,
          statusCode: 200,
          requestOptions: RequestOptions(
            path: endpoint,
            method: 'PATCH',
          ),
        );
      }
      rethrow;
    }
  }
  
  // DELETE request
  Future<Response<T>> delete<T>(
    String endpoint, {
    dynamic data,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      return await _dio.delete<T>(
        endpoint,
        data: data,
        options: options,
        cancelToken: cancelToken,
      );
    } catch (e) {
      // Return a mock response for development
      if (AppConstants.isDevelopment) {
        return Response<T>(
          data: _mockResponse(endpoint, 'DELETE') as T?,
          statusCode: 200,
          requestOptions: RequestOptions(
            path: endpoint,
            method: 'DELETE',
          ),
        );
      }
      rethrow;
    }
  }
  
  // Upload file
  Future<Response<T>> uploadFile<T>(
    String endpoint,
    String filePath, {
    String fieldName = 'file',
    Map<String, dynamic>? data,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      final formData = FormData.fromMap({
        ...?data,
        fieldName: await MultipartFile.fromFile(filePath),
      });
      
      return await _dio.post<T>(
        endpoint,
        data: formData,
        options: options ??
            Options(
              headers: {
                'Content-Type': 'multipart/form-data',
              },
            ),
        cancelToken: cancelToken,
      );
    } catch (e) {
      // Return a mock response for development
      if (AppConstants.isDevelopment) {
        return Response<T>(
          data: _mockResponse(endpoint, 'UPLOAD') as T?,
          statusCode: 200,
          requestOptions: RequestOptions(
            path: endpoint,
            method: 'POST',
          ),
        );
      }
      rethrow;
    }
  }
  
  // Download file
  Future<Response> downloadFile(
    String endpoint,
    String savePath, {
    Map<String, dynamic>? params,
    Options? options,
    CancelToken? cancelToken,
    void Function(int, int)? onReceiveProgress,
  }) async {
    try {
      return await _dio.download(
        endpoint,
        savePath,
        queryParameters: params,
        options: options,
        cancelToken: cancelToken,
        onReceiveProgress: onReceiveProgress,
      );
    } catch (e) {
      // Return a mock response for development
      if (AppConstants.isDevelopment) {
        return Response(
          data: null,
          statusCode: 200,
          requestOptions: RequestOptions(
            path: endpoint,
            method: 'GET',
          ),
        );
      }
      rethrow;
    }
  }
  
  // Mock response for development
  dynamic _mockResponse(
    String endpoint,
    String method, [
    Map<String, dynamic>? params,
    dynamic data,
  ]) {
    // Generate mock data based on endpoint
    Map<String, dynamic> mockData = {};
    
    if (endpoint.contains('/students')) {
      if (method == 'GET') {
        mockData = {
          'data': [
            {
              'id': '1',
              'firstName': 'Jean',
              'lastName': 'Dupont',
              'email': 'jean.dupont@eneam.bj',
              'studentNumber': 'ETU001',
              'phone': '+229 01 02 03 04',
              'program': 'Informatique',
              'level': 'Licence 3',
              'promotionYear': 2024,
              'averageGrade': 15.5,
              'profilePictureUrl': null,
              'createdAt': DateTime.now().toIso8601String(),
              'updatedAt': DateTime.now().toIso8601String(),
            }
          ],
          'pagination': {
            'page': 1,
            'limit': 20,
            'total': 50,
            'totalPages': 3,
          },
          'message': 'Mock data for development',
          'success': true,
        };
      } else if (method == 'POST') {
        mockData = {
          'data': data,
          'message': 'Student created successfully (mock)',
          'success': true,
        };
      }
    } else if (endpoint.contains('/auth')) {
      mockData = {
        'user': {
          'id': '1',
          'firstName': 'Admin',
          'lastName': 'User',
          'email': 'admin@eneam.bj',
          'role': 'admin',
          'profilePictureUrl': null,
          'createdAt': DateTime.now().toIso8601String(),
          'updatedAt': DateTime.now().toIso8601String(),
        },
        'token': 'mock-jwt-token-for-development',
        'message': 'Login successful (mock)',
        'success': true,
      };
    } else if (endpoint.contains('/defenses')) {
      mockData = {
        'data': [
          {
            'id': '1',
            'thesisTitle': 'Système de gestion des soutenances',
            'scheduledDate': DateTime.now().add(const Duration(days: 7)).toIso8601String(),
            'studentId': '1',
            'roomId': '1',
            'juryIds': ['1', '2', '3'],
            'duration': 90,
            'defenseType': 'Licence',
            'status': 'scheduled',
          }
        ],
        'message': 'Mock defenses data',
        'success': true,
      };
    } else if (endpoint.contains('/rooms')) {
      mockData = {
        'data': [
          {
            'id': '1',
            'name': 'Salle 101',
            'building': 'Bâtiment A',
            'capacity': 50,
            'equipment': ['Projecteur', 'Tableau blanc', 'WiFi'],
            'isAvailable': true,
            'photoUrl': null,
            'description': 'Salle de conférence principale',
          }
        ],
        'message': 'Mock rooms data',
        'success': true,
      };
    } else {
      mockData = {
        'data': data,
        'message': 'Mock response for $endpoint',
        'success': true,
      };
    }
    
    return mockData;
  }
  
  // Cancel token for cancelling requests
  CancelToken createCancelToken() {
    return CancelToken();
  }
  
  // Update base URL (useful for testing)
  void updateBaseUrl(String newBaseUrl) {
    _dio.options.baseUrl = newBaseUrl;
    if (AppConstants.debugLogging) {
      print('🔄 Base URL updated to: $newBaseUrl');
    }
  }
  
  // Clear interceptors (for testing)
  void clearInterceptors() {
    _dio.interceptors.clear();
    if (AppConstants.debugLogging) {
      print('🧹 Interceptors cleared');
    }
  }
  
  // Get current base URL
  String get baseUrl => _dio.options.baseUrl;
  
  // Check if connected to internet (simplified version)
  Future<bool> checkConnection() async {
    try {
      // Try a simple request to check connection
      await _dio.get('/health', options: Options(
        receiveTimeout: const Duration(seconds: 5),
      ));
      return true;
    } catch (e) {
      return false;
    }
  }
  
  // Set authorization header manually
  void setAuthorizationToken(String token) {
    _dio.options.headers['Authorization'] = 'Bearer $token';
  }
  
  // Clear authorization header
  void clearAuthorizationToken() {
    _dio.options.headers.remove('Authorization');
  }
  
  // Clear all headers
  void clearAllHeaders() {
    _dio.options.headers.clear();
    _dio.options.headers['Content-Type'] = 'application/json';
    _dio.options.headers['Accept'] = 'application/json';
  }
  
  // Retry request with exponential backoff
  Future<Response<T>> retryRequest<T>(
    Future<Response<T>> Function() request,
    {int maxRetries = 3}
  ) async {
    int retryCount = 0;
    
    while (retryCount < maxRetries) {
      try {
        return await request();
      } catch (e) {
        retryCount++;
        if (retryCount >= maxRetries) {
          rethrow;
        }
        // Exponential backoff
        await Future.delayed(Duration(seconds: 2 * retryCount));
        if (AppConstants.debugLogging) {
          print('🔄 Retrying request ($retryCount/$maxRetries)');
        }
      }
    }
    
    throw DioException(
      requestOptions: RequestOptions(path: ''),
      error: 'Max retries exceeded',
    );
  }
}