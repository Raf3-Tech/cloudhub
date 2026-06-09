class Validators {
  Validators._();

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) return 'Email is required';
    final re = RegExp(r'^[\w.+\-]+@[\w\-]+\.[a-zA-Z]{2,}$');
    if (!re.hasMatch(value.trim())) return 'Please enter a valid email address';
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    if (value.length < 8) return 'Password must be at least 8 characters';
    return null;
  }

  static String? required(String? value, {String field = 'This field'}) {
    if (value == null || value.trim().isEmpty) return '$field is required';
    return null;
  }

  static String? minLength(String? value, int min, {String field = 'This field'}) {
    if (value == null || value.trim().length < min) {
      return '$field must be at least $min characters';
    }
    return null;
  }

  static String? slug(String? value) {
    if (value == null || value.trim().isEmpty) return 'Slug is required';
    final re = RegExp(r'^[a-z0-9]+(?:-[a-z0-9]+)*$');
    if (!re.hasMatch(value.trim())) {
      return 'Slug must be lowercase letters, numbers, and hyphens only';
    }
    return null;
  }

  static String? domain(String? value) {
    if (value == null || value.trim().isEmpty) return 'Domain is required';
    final re = RegExp(r'^([a-zA-Z0-9\-]+\.)+[a-zA-Z]{2,}$');
    if (!re.hasMatch(value.trim())) return 'Please enter a valid domain name';
    return null;
  }
}
