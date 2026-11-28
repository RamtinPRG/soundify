enum MusicCategory {
  featured('آهنگ‌های منتخب', 'منتخب‌ها'),
  latest('تازه‌ترین آهنگ‌ها', 'تازه‌ها'),
  shortest('آهنگ‌های کوتاه‌تر', 'کوتاه‌ترها'),
  longest('آهنگ‌های طولانی‌تر', 'طولانی‌ترها'),
  all('همه آهنگ‌ها', 'همه آهنگ‌ها');

  const MusicCategory(this.title, this.shortTitle);

  final String title;
  final String shortTitle;

  static MusicCategory? fromSlug(String? slug) {
    for (final category in values) {
      if (category.name == slug) {
        return category;
      }
    }

    return null;
  }
}
