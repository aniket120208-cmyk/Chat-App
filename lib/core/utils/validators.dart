class Validators {
  Validators._();

  static String? name(String? value) {
    final input = value?.trim() ?? '';
    if (input.isEmpty) return 'Name is required';
    if (input.length < 2) return 'Name must be at least 2 characters';
    if (input.length > 100) return 'Name must be at most 100 characters';
    return null;
  }

  static String? mobile(String? value) {
    final input = value?.trim() ?? '';
    if (input.isEmpty) return 'Mobile number is required';
    if (!RegExp(r'^\+?[0-9]{10,15}$').hasMatch(input)) {
      return 'Enter a valid mobile number';
    }
    return null;
  }

  static String? email(String? value) {
    final input = value?.trim() ?? '';
    if (input.isEmpty) return 'Email is required';
    if (!RegExp(r'^[\w\.\-+]+@([\w\-]+\.)+[\w\-]{2,}$').hasMatch(input)) {
      return 'Enter a valid email address';
    }
    return null;
  }

  static String? password(String? value) {
    final input = value ?? '';
    if (input.isEmpty) return 'Password is required';
    if (input.length < 8) return 'Password must be at least 8 characters';
    if (!RegExp(r'[A-Za-z]').hasMatch(input)) {
      return 'Password must contain a letter';
    }
    if (!RegExp(r'[0-9]').hasMatch(input)) {
      return 'Password must contain a number';
    }
    return null;
  }

  static String? loginPassword(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    return null;
  }

  static String? message(String? value) {
    if (value == null || value.trim().isEmpty) return 'Message cannot be empty';
    return null;
  }
}