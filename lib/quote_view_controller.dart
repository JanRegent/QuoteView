import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:signals_flutter/signals_flutter.dart';

import 'sheetrow_model.dart';

class QuoteViewController {
  final String apiUrl;
  final String apiKey;

  final visibleRows = listSignal<SheetRow>([]);
  final totalMatchedCount = signal<int>(0);
  final isLoading = signal<bool>(false);
  final errorMessage = signal<String?>(null);

  final filterRowkey = signal('');
  final filterQuote = signal('');
  final filterAuthor = signal('');
  final filterBook = signal('');
  final filterTags = signal('');
  final filterStars = signal('');
  final filterFavorite = signal('');

  late final Computed<bool> hasActiveFilters;
  List<SheetRow>? _allRows;

  QuoteViewController({required this.apiUrl, required this.apiKey}) {
    hasActiveFilters = computed(
      () => [
        filterRowkey.value,
        filterQuote.value,
        filterAuthor.value,
        filterBook.value,
        filterTags.value,
        filterStars.value,
        filterFavorite.value,
      ].any((f) => f.trim().isNotEmpty),
    );
  }

  String _normalize(Object? input) {
    final text = input?.toString() ?? '';
    if (text.isEmpty) return '';

    const src = 'áäčďéěëíňóöôřšťúůüýžÁÄČĎÉĚËÍŇÓÖÔŘŠŤÚŮÜÝŽľĺŕĽĹŔ';
    const dst = 'aacdeeeinooorstuuuyzAACDEEEINOOORSTUUUYZllrLLR';

    var res = text;
    for (var i = 0; i < src.length; i++) {
      res = res.replaceAll(src[i], dst[i]);
    }
    return res.toLowerCase();
  }

  bool _matches(Object? fieldValue, String rawFilter) {
    final query = _normalize(rawFilter.trim());
    if (query.isEmpty) return true;
    return _normalize(fieldValue).contains(query);
  }

  Future<List<SheetRow>> _fetchAllRows() async {
    final loaded = <SheetRow>[];
    var offset = 0;
    const pageSize = 1000;

    while (true) {
      final uri = Uri.parse(apiUrl).replace(
        queryParameters: {
          'select': '*',
          'limit': '$pageSize',
          'offset': '$offset',
        },
      );

      final response = await http.get(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'apikey': apiKey,
          'Authorization': 'Bearer $apiKey',
        },
      );

      if (response.statusCode != 200) {
        throw Exception('Chyba serveru: ${response.statusCode}');
      }

      final data = jsonDecode(response.body) as List<dynamic>;
      loaded.addAll(
        data.map((e) => SheetRow.fromMap(e as Map<String, dynamic>)),
      );

      if (data.length < pageSize) break;
      offset += pageSize;
    }

    return loaded;
  }

  Future<void> searchImmediate() async {
    if (!hasActiveFilters.value) return;

    isLoading.value = true;
    errorMessage.value = null;

    try {
      _allRows ??= await _fetchAllRows();

      final matched = _allRows!.where((row) {
        return _matches(row.rowkey, filterRowkey.value) &&
            _matches(row.quote, filterQuote.value) &&
            _matches(row.author, filterAuthor.value) &&
            _matches(row.book, filterBook.value) &&
            _matches(row.tags, filterTags.value) &&
            _matches(row.stars, filterStars.value) &&
            _matches(row.favorite, filterFavorite.value);
      }).toList();

      totalMatchedCount.value = matched.length;

      if (matched.length > 100) {
        visibleRows.value = [];
        errorMessage.value =
            'Nalezeno ${matched.length} záznamů (limit je 100). Upřesněte prosím filtr.';
      } else {
        visibleRows.value = matched;
      }
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }

  void resetFilters() {
    filterRowkey.value = '';
    filterQuote.value = '';
    filterAuthor.value = '';
    filterBook.value = '';
    filterTags.value = '';
    filterStars.value = '';
    filterFavorite.value = '';
    visibleRows.value = [];
    totalMatchedCount.value = 0;
    errorMessage.value = null;
  }
}
