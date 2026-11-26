extension StringPhoneExt on String? {
  String get hideMobile {
    final mobile = this;
    if (mobile == null) return '';
    if (mobile.length != 11) return mobile;
    return '${mobile.substring(0, 3)}****${mobile.substring(7)}';
  }
}
  /// 大数字转成中文单位：12345 → 1.2万，123000000 → 1.2亿。
extension IntExt on int? {
  String get formatCount {
    String trimZero(String value) =>
      value.endsWith('.0') ? value.substring(0, value.length - 2) : value;
      
    final count = this ?? 0;
    if (count >= 100000000) {
      return '${trimZero((count / 100000000).toStringAsFixed(1))}亿';
    }
    if (count >= 10000) {
      return '${trimZero((count / 10000).toStringAsFixed(1))}万';
    }
    return '$count';
  } 
}