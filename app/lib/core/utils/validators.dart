class Validators {
  static const minReasonLength = 5;

  const Validators._();

  static bool isValidEmail(String value) {
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value.trim());
  }

  static bool isValidReason(String value) {
    return value.trim().length >= minReasonLength;
  }
}
