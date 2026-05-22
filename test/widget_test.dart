// Basic smoke test for app constants.

import 'package:flutter_test/flutter_test.dart';
import 'package:bookbuddy/core/constants/app_constants.dart';

void main() {
  test('recent viewed limit is 10', () {
    expect(AppConstants.maxRecentViewed, 10);
  });
}
