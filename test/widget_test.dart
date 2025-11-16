import 'package:benin_tour/core/config/app_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('AppConfig exposes the correct application name', () {
    expect(AppConfig.appName, 'Benin Tour');
  });
}
