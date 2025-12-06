// lib/constants/color_palette.dart
import 'package:flutter/material.dart';

class ColorPalette {
  // Primary colors
  static const Color primary = Color(0xFF1E88E5);
  static const Color primaryLight = Color(0xFF6AB7FF);
  static const Color primaryDark = Color(0xFF005CB2);
  
  // Secondary colors
  static const Color secondary = Color(0xFF26A69A);
  static const Color secondaryLight = Color(0xFF64D8CB);
  static const Color secondaryDark = Color(0xFF00766C);
  
  // Accent colors (alias pour Material 3)
  static const Color accent = secondary;
  static const Color accentLight = secondaryLight;
  static const Color accentDark = secondaryDark;
  
  // Status colors
  static const Color statusScheduled = Color(0xFF2196F3); // Blue
  static const Color statusInProgress = Color(0xFFFF9800); // Orange
  static const Color statusCompleted = Color(0xFF4CAF50); // Green
  static const Color statusCancelled = Color(0xFFF44336); // Red
  static const Color statusDelayed = Color(0xFF9C27B0); // Purple
  static const Color statusPending = Color(0xFF9E9E9E); // Grey
  
  // Semantic colors
  static const Color success = Color(0xFF4CAF50);
  static const Color successLight = Color(0xFFE8F5E9);
  static const Color warning = Color(0xFFFF9800);
  static const Color warningLight = Color(0xFFFFF3E0);
  static const Color error = Color(0xFFF44336);
  static const Color errorLight = Color(0xFFFFEBEE);
  static const Color info = Color(0xFF2196F3);
  static const Color infoLight = Color(0xFFE3F2FD);
  
  // Neutral colors
  static const Color background = Color(0xFFF5F5F5);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color outline = Color(0xFFE0E0E0);
  static const Color divider = Color(0xFFEEEEEE);
  
  // Text colors
  static const Color textPrimary = Color(0xFF212121);
  static const Color textSecondary = Color(0xFF757575);
  static const Color textDisabled = Color(0xFF9E9E9E);
  static const Color textOnPrimary = Colors.white;
  static const Color textOnSecondary = Colors.white;
  static const Color textOnError = Colors.white;
  
  // Input colors
  static const Color inputBackground = surface;
  static const Color inputBorder = outline;
  static const Color inputFocusedBorder = primary;
  static const Color inputErrorBorder = error;
  
  // Additional colors
  static const Color chipBackground = Color(0xFFE3F2FD);
  static const Color chipBorder = Color(0xFFBDBDBD);
  static const Color avatarBackground = Color(0xFFBBDEFB);
  static const Color cardShadow = Color(0x1A000000);
  
  // App-specific colors
  static const Color defenseCardHeader = Color(0xFF1976D2);
  static const Color defenseCardHeaderLight = Color(0xFFE3F2FD);
  static const Color roomAvailable = Color(0xFFE8F5E9);
  static const Color roomUnavailable = Color(0xFFFFEBEE);
  static const Color roomOccupied = Color(0xFFFFF3E0);
  static const Color juryPresident = Color(0xFFFFF3E0);
  static const Color juryMember = Color(0xFFE3F2FD);
  
  // Student status
  static const Color studentActive = success;
  static const Color studentGraduated = Color(0xFF2196F3);
  static const Color studentInactive = textDisabled;
  
  // Thesis status
  static const Color thesisDraft = Color(0xFF9E9E9E);
  static const Color thesisSubmitted = Color(0xFF2196F3);
  static const Color thesisValidated = Color(0xFF4CAF50);
  static const Color thesisDefended = Color(0xFF9C27B0);
  
  // Gradient colors
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, primaryDark],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient secondaryGradient = LinearGradient(
    colors: [secondary, secondaryDark],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  // Status background colors (light versions)
  static const Color statusScheduledLight = Color(0xFFE3F2FD);
  static const Color statusInProgressLight = Color(0xFFFFF3E0);
  static const Color statusCompletedLight = Color(0xFFE8F5E9);
  static const Color statusCancelledLight = Color(0xFFFFEBEE);
  static const Color statusDelayedLight = Color(0xFFF3E5F5);
  static const Color statusPendingLight = Color(0xFFF5F5F5);
  
  // Dark theme colors
  static const Color darkBackground = Color(0xFF121212);
  static const Color darkSurface = Color(0xFF1E1E1E);
  static const Color darkOutline = Color(0xFF333333);
  static const Color darkTextPrimary = Colors.white;
  static const Color darkTextSecondary = Color(0xFFB0B0B0);
  static const Color darkDivider = Color(0xFF333333);
  
  // Helper methods
  static Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'scheduled':
      case 'planifiée':
        return statusScheduled;
      case 'in_progress':
      case 'en_cours':
        return statusInProgress;
      case 'completed':
      case 'terminée':
      case 'validé':
        return statusCompleted;
      case 'cancelled':
      case 'annulée':
        return statusCancelled;
      case 'delayed':
      case 'reportée':
        return statusDelayed;
      case 'pending':
      case 'en_attente':
        return statusPending;
      default:
        return textDisabled;
    }
  }
  
  static Color getStatusLightColor(String status) {
    switch (status.toLowerCase()) {
      case 'scheduled':
      case 'planifiée':
        return statusScheduledLight;
      case 'in_progress':
      case 'en_cours':
        return statusInProgressLight;
      case 'completed':
      case 'terminée':
      case 'validé':
        return statusCompletedLight;
      case 'cancelled':
      case 'annulée':
        return statusCancelledLight;
      case 'delayed':
      case 'reportée':
        return statusDelayedLight;
      case 'pending':
      case 'en_attente':
        return statusPendingLight;
      default:
        return background;
    }
  }
}