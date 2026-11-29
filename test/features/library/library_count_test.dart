import 'package:flutter_test/flutter_test.dart';
import 'package:soundify/features/library/presentation/widgets/library_count.dart';

void main() {
  test('Library distinguishes total and current page counts', () {
    expect(libraryCount(42, 20), 'تعداد: ۴۲');
    expect(libraryCount(null, 20), 'تعداد در این صفحه: ۲۰');
  });
}
