class BasePagination<T> {
  final List<T> data;
  final int total;
  final int limit;
  final int offset;

  const BasePagination({
    required this.data,
    required this.total,
    required this.limit,
    required this.offset,
  });
}
