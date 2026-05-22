// Basic smoke test for app constants.

import 'package:flutter_test/flutter_test.dart';
import 'package:bookbuddy/core/constants/app_constants.dart';

void main() {
  test('default query is programming', () {
    expect(AppConstants.defaultQuery, 'programming');
  });
}
