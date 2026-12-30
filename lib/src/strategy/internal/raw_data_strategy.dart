import '../nano_data_strategy.dart';

/// Internal implementation of [NanoDataStrategy] for raw un-enveloped arrays.
class RawDataStrategy extends NanoDataStrategy {
  /// Creates a [RawDataStrategy] instance.
  const RawDataStrategy();

  @override
  dynamic extractList(dynamic rawData) => rawData;

  @override
  NanoPaginationMeta extractMeta(
    dynamic rawData,
    Map<String, dynamic>? headers,
  ) {
    if (headers == null) return const NanoPaginationMeta();

    final totalStr =
        _header(headers, 'x-total-count') ?? _header(headers, 'x-total');
    final pageStr =
        _header(headers, 'x-page') ?? _header(headers, 'x-current-page');
    final pagesStr = _header(headers, 'x-total-pages');

    final totalCount = totalStr != null ? int.tryParse(totalStr) : null;
    final currentPage = pageStr != null ? int.tryParse(pageStr) : null;
    final totalPages = pagesStr != null ? int.tryParse(pagesStr) : null;

    final hasNext = (currentPage != null && totalPages != null)
        ? currentPage < totalPages
        : null;

    return NanoPaginationMeta(
      totalCount: totalCount,
      currentPage: currentPage,
      totalPages: totalPages,
      hasNext: hasNext,
    );
  }

  /// Reads the header [name]: clients such as Dio give a list of values.
  static String? _header(Map<String, dynamic> headers, String name) {
    final value = headers[name];
    return (value is List ? value.firstOrNull : value)?.toString();
  }
}
