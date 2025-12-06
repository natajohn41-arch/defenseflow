// lib/utils/validators.dart
/// Classe utilitaire pour la validation des formulaires
class Validators {
  /// Valide une adresse email
  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'L\'email est requis';
    }
    
    const emailPattern = r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$';
    final emailRegex = RegExp(emailPattern);
    
    if (!emailRegex.hasMatch(value.trim())) {
      return 'Veuillez entrer un email valide';
    }
    
    return null;
  }

  /// Valide un mot de passe
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Le mot de passe est requis';
    }
    
    if (value.length < 8) { // Augmenté à 8 caractères pour plus de sécurité
      return 'Le mot de passe doit contenir au moins 8 caractères';
    }
    
    // Optionnel: Vérification de la complexité du mot de passe
    // if (!value.contains(RegExp(r'[A-Z]'))) {
    //   return 'Le mot de passe doit contenir au moins une majuscule';
    // }
    
    return null;
  }

  /// Valide un champ requis
  static String? validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName est requis';
    }
    return null;
  }

  /// Valide un numéro de téléphone
  static String? validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    
    // Supprime les espaces et caractères spéciaux pour la validation
    final cleanedValue = value.replaceAll(RegExp(r'[\s+\-()]'), '');
    
    if (cleanedValue.length < 8 || cleanedValue.length > 15) {
      return 'Le numéro doit contenir entre 8 et 15 chiffres';
    }
    
    if (!RegExp(r'^[0-9]+$').hasMatch(cleanedValue)) {
      return 'Le numéro doit contenir uniquement des chiffres';
    }
    
    return null;
  }

  /// Valide un numéro étudiant
  static String? validateStudentNumber(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Le numéro étudiant est requis';
    }
    
    final cleanedValue = value.trim();
    
    if (cleanedValue.length < 5 || cleanedValue.length > 20) {
      return 'Le numéro étudiant doit contenir entre 5 et 20 caractères';
    }
    
    // Format typique: AA12345 ou 20230001
    if (!RegExp(r'^[A-Za-z0-9\-_]+$').hasMatch(cleanedValue)) {
      return 'Caractères autorisés: lettres, chiffres, tirets et underscores';
    }
    
    return null;
  }

  /// Valide une longueur minimale
  static String? validateMinLength(String? value, int minLength, String fieldName) {
    if (value == null || value.trim().isEmpty) return null;
    
    if (value.trim().length < minLength) {
      return '$fieldName doit contenir au moins $minLength caractères';
    }
    
    return null;
  }

  /// Valide une longueur maximale
  static String? validateMaxLength(String? value, int maxLength, String fieldName) {
    if (value == null) return null;
    
    if (value.length > maxLength) {
      return '$fieldName ne doit pas dépasser $maxLength caractères';
    }
    
    return null;
  }

  /// Valide la confirmation du mot de passe
  static String? validateConfirmPassword(String? password, String? confirmPassword) {
    if (confirmPassword == null || confirmPassword.isEmpty) {
      return 'Veuillez confirmer le mot de passe';
    }
    
    if (password != confirmPassword) {
      return 'Les mots de passe ne correspondent pas';
    }
    
    return null;
  }

  /// Valide une date
  static String? validateDate(DateTime? date, {bool isRequired = true}) {
    if (isRequired && date == null) {
      return 'La date est requise';
    }
    
    if (date != null && date.isAfter(DateTime.now())) {
      return 'La date ne peut pas être dans le futur';
    }
    
    return null;
  }

  /// Valide une note académique (0-20)
  static String? validateGrade(double? grade) {
    if (grade == null) return 'La note est requise';
    
    if (grade < 0 || grade > 20) {
      return 'La note doit être comprise entre 0 et 20';
    }
    
    return null;
  }

  /// Valide une date de naissance
  static String? validateBirthDate(DateTime? date) {
    if (date == null) return 'La date de naissance est requise';
    
    if (date.isAfter(DateTime.now())) {
      return 'La date de naissance ne peut pas être dans le futur';
    }
    
    final age = DateTime.now().difference(date).inDays ~/ 365;
    if (age < 16) {
      return 'L\'étudiant doit avoir au moins 16 ans';
    }
    
    if (age > 100) {
      return 'Veuillez vérifier la date de naissance';
    }
    
    return null;
  }

  /// Valide une date de soutenance
  static String? validateDefenseDate(DateTime? date) {
    if (date == null) return 'La date de soutenance est requise';
    
    if (date.isBefore(DateTime.now())) {
      return 'La soutenance doit être planifiée dans le futur';
    }
    
    return null;
  }

  /// Valide une durée (en minutes)
  static String? validateDuration(int? minutes) {
    if (minutes == null) return 'La durée est requise';
    
    if (minutes < 15) {
      return 'La durée minimale est de 15 minutes';
    }
    
    if (minutes > 240) {
      return 'La durée maximale est de 4 heures (240 minutes)';
    }
    
    return null;
  }

  /// Valide une capacité de salle
  static String? validateRoomCapacity(int? capacity) {
    if (capacity == null) return 'La capacité est requise';
    
    if (capacity <= 0) {
      return 'La capacité doit être supérieure à 0';
    }
    
    if (capacity > 500) {
      return 'La capacité maximale est de 500 personnes';
    }
    
    return null;
  }

  /// Validation combinée pour plusieurs champs
  static String? validateMultiple(List<String? Function()> validations) {
    for (final validation in validations) {
      final error = validation();
      if (error != null) return error;
    }
    return null;
  }
}