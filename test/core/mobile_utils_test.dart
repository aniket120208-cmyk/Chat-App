import 'package:chat_app1/core/utils/mobile_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('uses the last 10 digits as the key', () {
    expect(MobileUtils.key('9876543210'), '9876543210');
    expect(MobileUtils.key('+919876543210'), '9876543210');
    expect(MobileUtils.key('919876543210'), '9876543210');
  });

  test('different numbers produce different keys', () {
    expect(
      MobileUtils.key('9876543210') == MobileUtils.key('9876543211'),
      isFalse,
    );
  });
}
