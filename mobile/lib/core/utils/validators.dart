class Validators {
  Validators._();

  static String? required(String? v, [String field = 'This field']) =>
      (v == null || v.trim().isEmpty) ? '$field is required' : null;

  static String? phone(String? v) {
    if (v == null || v.trim().isEmpty) return 'Phone is required';
    final ok = RegExp(r'^\+?[0-9]{7,15}$').hasMatch(v.trim());
    return ok ? null : 'Enter a valid phone number';
  }

  static String? email(String? v) {
    if (v == null || v.trim().isEmpty) return 'Email is required';
    final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim());
    return ok ? null : 'Enter a valid email';
  }

  static String? password(String? v) {
    if (v == null || v.isEmpty) return 'Password is required';
    return v.length < 6 ? 'At least 6 characters' : null;
  }

  static String? otp(String? v) {
    if (v == null || v.isEmpty) return 'Enter the code';
    return v.length < 4 ? 'Code looks too short' : null;
  }
}
