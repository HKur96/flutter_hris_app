class BasePagination<T> {
  final List<T> data;

  /// [total] is the total number of items in the dataset.
  final int total;

  /// [limit] is the number of items to return per page.
  final int limit;

  /// [currentPage] is the current page number.
  final int currentPage;

  /// [totalPage] is the total number of pages.
  final int totalPage;

  /// [count] is the number of items in the current page.
  final int count;

  const BasePagination({
    required this.data,
    required this.total,
    required this.limit,
    required this.currentPage,
    required this.totalPage,
    required this.count,
  });
}
