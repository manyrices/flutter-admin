class PageList {
  int pageIndex;
  int pageSize;
  String? name;
  String? nickname;

  PageList({
    required this.pageIndex,
    required this.pageSize,
    this.name,
    this.nickname,
  });
}

class ResponsePageList<T> {
  ResponsePageList({
    required this.pageIndex,
    required this.pageSize,
    required this.total,
    required this.totalPages,
    required this.list,
  });

  final int? pageIndex;
  final int? pageSize;
  final int? total;
  final int? totalPages;
  final List<T> list;

  factory ResponsePageList.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic> json) itemFromJson,
  ) {
    return ResponsePageList(
      pageIndex: json['pageIndex'] as int,
      pageSize: json['pageSize'] as int,
      total: json['total'] as int,
      totalPages: json['totalPages'] as int,
      list: (json['list'] as List<dynamic>)
          .map((e) => itemFromJson(e))
          .toList(),
    );
  }
}
