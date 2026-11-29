import 'package:soundify/core/design_system/text_formatters.dart';

String libraryCount(int? total, int visible) => total == null
    ? 'تعداد در این صفحه: ${toPersianDigits(visible.toString())}'
    : 'تعداد: ${toPersianDigits(total.toString())}';
