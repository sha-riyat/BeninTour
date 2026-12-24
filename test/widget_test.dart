import 'package:benin_tour/core/config/app_constants.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('AppConstants exposes Benin Tour metadata', () {
    expect(AppConstants.appName, 'Benin Tour');
    expect(AppConstants.packageName, 'com.benintour.app');
    expect(AppConstants.beninGreetings.length, greaterThanOrEqualTo(5));
  });
}
