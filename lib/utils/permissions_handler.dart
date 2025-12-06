// lib/utils/permissions_handler.dart
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';

/// Gestionnaire centralisé des permissions de l'application
class PermissionsHandler {
  /// Demande la permission de stockage
  static Future<bool> requestStoragePermission() async {
    try {
      final status = await Permission.storage.request();
      return status.isGranted;
    } on PlatformException catch (e) {
      print('Erreur lors de la demande de permission stockage: $e');
      return false;
    }
  }
  
  /// Demande la permission de la caméra
  static Future<bool> requestCameraPermission() async {
    try {
      final status = await Permission.camera.request();
      return status.isGranted;
    } on PlatformException catch (e) {
      print('Erreur lors de la demande de permission caméra: $e');
      return false;
    }
  }
  
  /// Demande la permission des photos (spécifique iOS)
  static Future<bool> requestPhotosPermission() async {
    try {
      final status = await Permission.photos.request();
      return status.isGranted;
    } on PlatformException catch (e) {
      print('Erreur lors de la demande de permission photos: $e');
      return false;
    }
  }
  
  /// Vérifie si la permission de stockage est accordée
  static Future<bool> checkStoragePermission() async {
    final status = await Permission.storage.status;
    return status.isGranted;
  }
  
  /// Vérifie si la permission de la caméra est accordée
  static Future<bool> checkCameraPermission() async {
    final status = await Permission.camera.status;
    return status.isGranted;
  }
  
  /// Vérifie si la permission des photos est accordée
  static Future<bool> checkPhotosPermission() async {
    final status = await Permission.photos.status;
    return status.isGranted;
  }
  
  /// Ouvre les paramètres de l'application
  static Future<void> openAppSettings() async {
    try {
      await openAppSettings();
    } on PlatformException catch (e) {
      print('Erreur lors de l\'ouverture des paramètres: $e');
      rethrow;
    }
  }
  
  /// Demande toutes les permissions média nécessaires
  static Future<bool> requestAllMediaPermissions() async {
    try {
      final results = await Future.wait([
        requestStoragePermission(),
        requestPhotosPermission(),
      ]);
      return results.every((granted) => granted == true);
    } on PlatformException catch (e) {
      print('Erreur lors de la demande des permissions média: $e');
      return false;
    }
  }
  
  /// Vérifie si toutes les permissions média sont accordées
  static Future<bool> checkAllMediaPermissions() async {
    final results = await Future.wait([
      checkStoragePermission(),
      checkPhotosPermission(),
    ]);
    return results.every((granted) => granted == true);
  }
  
  /// Demande les permissions nécessaires pour uploader un fichier
  static Future<bool> requestFileUploadPermissions() async {
    return await requestAllMediaPermissions();
  }
  
  /// Demande les permissions nécessaires pour prendre une photo
  static Future<bool> requestCameraAndStoragePermissions() async {
    final results = await Future.wait([
      requestCameraPermission(),
      requestStoragePermission(),
    ]);
    return results.every((granted) => granted == true);
  }
}