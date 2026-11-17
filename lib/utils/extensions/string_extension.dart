extension StringPhoneExt on String? {
  String get hideMobile {
    final mobile = this;
    if (mobile == null) return '';
    if (mobile.length != 11) return mobile;
    return '${mobile.substring(0, 3)}****${mobile.substring(7)}';
  }
}