class MobileUtils {
  MobileUtils._();

  static String key(String mobile) {
    final digits = mobile.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length <= 10) return digits;
    return digits.substring(digits.length - 10);
  }
}