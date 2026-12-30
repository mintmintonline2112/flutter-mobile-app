import 'api_client.dart';

/// Một trang dữ liệu từ server; [page] tính từ 0, [total] là số dòng của mọi trang.
class PageData<T> {
  PageData.fromJson(Json json, T Function(Json) fromJson)
    : items = (json['items'] as List).cast<Json>().map(fromJson).toList(),
      page = json['page'] as int,
      size = json['size'] as int,
      total = json['total'] as int;

  final List<T> items;
  final int page;
  final int size;
  final int total;

  int get pageCount => (total / size).ceil();
}
