int calculateReadingTime(String content) {
  final words = content.trim().split(RegExp(r'\s+'));
  final wordCount = words.where((w) => w.isNotEmpty).length;
  const wordsPerMinute = 200;
  final minutes = (wordCount / wordsPerMinute).ceil();
  return minutes < 1 ? 1 : minutes;
}
