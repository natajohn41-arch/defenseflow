// lib/services/api/room_service.dart
import 'package:dio/dio.dart';
import '../../models/room.dart';
import 'api_client.dart';
import '../../constants/app_constants.dart';

class RoomService {
  final ApiClient _apiClient = ApiClient();
  
  Future<List<Room>> getRooms({
    int page = 1,
    bool? available,
    String? building,
    int? minCapacity,
    CancelToken? cancelToken,
  }) async {
    try {
      final params = <String, dynamic>{
        'page': page,
        'limit': AppConstants.itemsPerPage,
      };
      
      if (available != null) {
        params['available'] = available;
      }
      
      if (building != null && building.isNotEmpty) {
        params['building'] = building;
      }
      
      if (minCapacity != null) {
        params['minCapacity'] = minCapacity;
      }
      
      final response = await _apiClient.get<List<dynamic>>(
        '/rooms',
        params: params,
        cancelToken: cancelToken,
      );
      
      final data = response.data;
      if (data == null) {
        return [];
      }
      
      if (response.statusCode == 200) {
        final List<dynamic> items = data;
        final List<Room> rooms = items
            .whereType<Map<String, dynamic>>()
            .map((json) => Room.fromJson(json))
            .toList();
        return rooms;
      }
      return [];
    } on DioException catch (e) {
      if (AppConstants.debugLogging) {
        print('❌ Error fetching rooms: ${e.message}');
      }
      return [];
    } catch (e) {
      if (AppConstants.debugLogging) {
        print('❌ Unexpected error fetching rooms: $e');
      }
      return [];
    }
  }
  
  Future<Room?> getRoomById({
    required String id,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        '/rooms/$id',
        cancelToken: cancelToken,
      );
      
      final data = response.data;
      if (data == null) {
        return null;
      }
      
      if (response.statusCode == 200) {
        if (data['success'] == true) {
          return Room.fromJson(data['data']);
        }
      }
      return null;
    } on DioException catch (e) {
      if (AppConstants.debugLogging) {
        print('❌ Error fetching room: ${e.message}');
      }
      return null;
    } catch (e) {
      if (AppConstants.debugLogging) {
        print('❌ Unexpected error fetching room: $e');
      }
      return null;
    }
  }
  
  Future<List<Room>> getAvailableRooms({
    required DateTime date,
    required int duration,
    int? capacity,
    List<String>? requiredEquipment,
    CancelToken? cancelToken,
  }) async {
    try {
      final params = <String, dynamic>{
        'date': date.toIso8601String(),
        'duration': duration,
      };
      
      if (capacity != null) {
        params['capacity'] = capacity;
      }
      
      if (requiredEquipment != null && requiredEquipment.isNotEmpty) {
        params['equipment'] = requiredEquipment.join(',');
      }
      
      final response = await _apiClient.get<List<dynamic>>(
        '/rooms/available',
        params: params,
        cancelToken: cancelToken,
      );
      
      final data = response.data;
      if (data == null) {
        return [];
      }
      
      if (response.statusCode == 200) {
        final List<dynamic> items = data;
        final List<Room> rooms = items
            .whereType<Map<String, dynamic>>()
            .map((json) => Room.fromJson(json))
            .toList();
        return rooms;
      }
      return [];
    } on DioException catch (e) {
      if (AppConstants.debugLogging) {
        print('❌ Error fetching available rooms: ${e.message}');
      }
      return [];
    } catch (e) {
      if (AppConstants.debugLogging) {
        print('❌ Unexpected error fetching available rooms: $e');
      }
      return [];
    }
  }
  
  Future<Room?> createRoom({
    required Room room,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        '/rooms',
        data: room.toJson(),
        cancelToken: cancelToken,
      );
      
      final data = response.data;
      if (data == null) {
        return null;
      }
      
      if (response.statusCode == 201) {
        if (data['success'] == true) {
          return Room.fromJson(data['data']);
        }
      }
      return null;
    } on DioException catch (e) {
      if (AppConstants.debugLogging) {
        print('❌ Error creating room: ${e.message}');
      }
      return null;
    } catch (e) {
      if (AppConstants.debugLogging) {
        print('❌ Unexpected error creating room: $e');
      }
      return null;
    }
  }
  
  Future<bool> updateRoom({
    required String id,
    required Room room,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _apiClient.put<Map<String, dynamic>>(
        '/rooms/$id',
        data: room.toJson(),
        cancelToken: cancelToken,
      );
      
      final data = response.data;
      if (data == null) {
        return false;
      }
      
      return response.statusCode == 200 && data['success'] == true;
    } on DioException catch (e) {
      if (AppConstants.debugLogging) {
        print('❌ Error updating room: ${e.message}');
      }
      return false;
    } catch (e) {
      if (AppConstants.debugLogging) {
        print('❌ Unexpected error updating room: $e');
      }
      return false;
    }
  }
  
  Future<bool> deleteRoom({
    required String id,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _apiClient.delete<Map<String, dynamic>>(
        '/rooms/$id',
        cancelToken: cancelToken,
      );
      
      final data = response.data;
      if (data == null) {
        return false;
      }
      
      return response.statusCode == 200 && data['success'] == true;
    } on DioException catch (e) {
      if (AppConstants.debugLogging) {
        print('❌ Error deleting room: ${e.message}');
      }
      return false;
    } catch (e) {
      if (AppConstants.debugLogging) {
        print('❌ Unexpected error deleting room: $e');
      }
      return false;
    }
  }
  
  Future<List<Room>> searchRooms({
    required String query,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _apiClient.get<List<dynamic>>(
        '/rooms/search',
        params: {'q': query},
        cancelToken: cancelToken,
      );
      
      final data = response.data;
      if (data == null) {
        return [];
      }
      
      if (response.statusCode == 200) {
        final List<dynamic> items = data;
        final List<Room> rooms = items
            .whereType<Map<String, dynamic>>()
            .map((json) => Room.fromJson(json))
            .toList();
        return rooms;
      }
      return [];
    } on DioException catch (e) {
      if (AppConstants.debugLogging) {
        print('❌ Error searching rooms: ${e.message}');
      }
      return [];
    } catch (e) {
      if (AppConstants.debugLogging) {
        print('❌ Unexpected error searching rooms: $e');
      }
      return [];
    }
  }
  
  Future<List<Room>> getRoomsByBuilding({
    required String building,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _apiClient.get<List<dynamic>>(
        '/rooms/building/$building',
        cancelToken: cancelToken,
      );
      
      final data = response.data;
      if (data == null) {
        return [];
      }
      
      if (response.statusCode == 200) {
        final List<dynamic> items = data;
        final List<Room> rooms = items
            .whereType<Map<String, dynamic>>()
            .map((json) => Room.fromJson(json))
            .toList();
        return rooms;
      }
      return [];
    } on DioException catch (e) {
      if (AppConstants.debugLogging) {
        print('❌ Error fetching rooms by building: ${e.message}');
      }
      return [];
    } catch (e) {
      if (AppConstants.debugLogging) {
        print('❌ Unexpected error fetching rooms by building: $e');
      }
      return [];
    }
  }
  
  Future<List<Room>> getRoomsByEquipment({
    required String equipment,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _apiClient.get<List<dynamic>>(
        '/rooms/equipment/$equipment',
        cancelToken: cancelToken,
      );
      
      final data = response.data;
      if (data == null) {
        return [];
      }
      
      if (response.statusCode == 200) {
        final List<dynamic> items = data;
        final List<Room> rooms = items
            .whereType<Map<String, dynamic>>()
            .map((json) => Room.fromJson(json))
            .toList();
        return rooms;
      }
      return [];
    } on DioException catch (e) {
      if (AppConstants.debugLogging) {
        print('❌ Error fetching rooms by equipment: ${e.message}');
      }
      return [];
    } catch (e) {
      if (AppConstants.debugLogging) {
        print('❌ Unexpected error fetching rooms by equipment: $e');
      }
      return [];
    }
  }
  
  Future<bool> checkRoomAvailability({
    required String roomId,
    required DateTime date,
    required int duration,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        '/rooms/$roomId/availability',
        params: {
          'date': date.toIso8601String(),
          'duration': duration,
        },
        cancelToken: cancelToken,
      );
      
      final data = response.data;
      if (data == null) {
        return false;
      }
      
      return response.statusCode == 200 && data['available'] == true;
    } on DioException catch (e) {
      if (AppConstants.debugLogging) {
        print('❌ Error checking room availability: ${e.message}');
      }
      return false;
    } catch (e) {
      if (AppConstants.debugLogging) {
        print('❌ Unexpected error checking room availability: $e');
      }
      return false;
    }
  }
  
  Future<bool> updateRoomAvailability({
    required String roomId,
    required bool isAvailable,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _apiClient.patch<Map<String, dynamic>>(
        '/rooms/$roomId/availability',
        data: {'isAvailable': isAvailable},
        cancelToken: cancelToken,
      );
      
      final data = response.data;
      if (data == null) {
        return false;
      }
      
      return response.statusCode == 200 && data['success'] == true;
    } on DioException catch (e) {
      if (AppConstants.debugLogging) {
        print('❌ Error updating room availability: ${e.message}');
      }
      return false;
    } catch (e) {
      if (AppConstants.debugLogging) {
        print('❌ Unexpected error updating room availability: $e');
      }
      return false;
    }
  }
  
  Future<bool> uploadRoomPhoto({
    required String roomId,
    required String filePath,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _apiClient.uploadFile<Map<String, dynamic>>(
        '/rooms/$roomId/photo',
        filePath,
        fieldName: 'photo',
        cancelToken: cancelToken,
      );
      
      final data = response.data;
      if (data == null) {
        return false;
      }
      
      return response.statusCode == 200 && data['success'] == true;
    } on DioException catch (e) {
      if (AppConstants.debugLogging) {
        print('❌ Error uploading room photo: ${e.message}');
      }
      return false;
    } catch (e) {
      if (AppConstants.debugLogging) {
        print('❌ Unexpected error uploading room photo: $e');
      }
      return false;
    }
  }
}