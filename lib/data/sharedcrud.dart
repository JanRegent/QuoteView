import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

class SharedCrud {
  final String apiUrl;
  final String apiKey;

  static const String _legacyRowsKey = 'quoteview_sheetrows';
  static const String _filtersKey = 'quoteview_filters';
  static const String _databaseName = 'quoteview';
  static const String _storeName = 'sheetrows';

  SharedCrud({this.apiUrl = '', this.apiKey = ''});

  Future<void> deleteLegacyRowsKey() async {
    final db = await _openDatabase();
    try {
      final transaction = db.transaction(_storeName.toJS, 'readwrite');
      final store = transaction.objectStore(_storeName);
      await _requestFuture(store.delete(_legacyRowsKey.toJS));
    } finally {
      db.close();
    }
  }

  Future<Map<String, String>> loadFilters() async {
    final db = await _openDatabase();
    String? raw;
    try {
      raw = await _getRaw(db, _filtersKey);
    } finally {
      db.close();
    }
    if (raw == null || raw.isEmpty) return {};

    final data = jsonDecode(raw) as Map<String, dynamic>;
    return data.map((key, value) => MapEntry(key, value?.toString() ?? ''));
  }

  Future<void> saveFilters(Map<String, String> filters) async {
    final encoded = jsonEncode(filters);
    final db = await _openDatabase();
    try {
      final transaction = db.transaction(_storeName.toJS, 'readwrite');
      final store = transaction.objectStore(_storeName);
      await _requestFuture(store.put(encoded.toJS, _filtersKey.toJS));
    } finally {
      db.close();
    }
  }

  Future<web.IDBDatabase> _openDatabase() async {
    final request = web.window.indexedDB.open(_databaseName, 1);
    request.onupgradeneeded = (web.IDBVersionChangeEvent event) {
      final db =
          (event.target as web.IDBOpenDBRequest).result as web.IDBDatabase;
      if (!db.objectStoreNames.contains(_storeName)) {
        db.createObjectStore(_storeName);
      }
    }.toJS;
    return _requestFuture(request);
  }

  Future<String?> _getRaw(web.IDBDatabase db, String key) async {
    final transaction = db.transaction(_storeName.toJS, 'readonly');
    final store = transaction.objectStore(_storeName);
    final result = await _requestFuture(store.get(key.toJS));
    if (result == null) return null;
    return (result as JSString).toDart;
  }

}

Future<T> _requestFuture<T extends JSAny?>(web.IDBRequest request) {
  final completer = Completer<T>();
  request.onsuccess = (web.Event event) {
    completer.complete(request.result as T);
  }.toJS;
  request.onerror = (web.Event event) {
    completer.completeError(
      request.error ?? Exception('IndexedDB request failed'),
    );
  }.toJS;
  return completer.future;
}
