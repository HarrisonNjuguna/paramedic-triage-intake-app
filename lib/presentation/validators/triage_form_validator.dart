class TriageFormValidator {
  static String? validatePatientName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Patient name is required';
    }
    if (value.trim().length < 2) {
      return 'Enter at least 2 characters';
    }
    return null;
  }

  static String? validateCondition(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Condition description is required';
    }
    if (value.trim().length < 5) {
      return 'Provide more detail (min 5 characters)';
    }
    return null;
  }

  static String? validatePriority(int? value) {
    if (value == null) {
      return 'Priority level must be selected';
    }
    if (value < 1 || value > 5) {
      return 'Priority must be between 1 and 5';
    }
    return null;
  }
}
