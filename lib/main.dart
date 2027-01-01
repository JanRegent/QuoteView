import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;

import 'quote_view_controller.dart';
import 'quote_view_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    final configResponse = await http.get(Uri.parse('config.json'));
    if (configResponse.statusCode == 200) {
      final config = jsonDecode(configResponse.body);

      final controller = QuoteViewController(
        apiUrl: config['apiUrl'],
        apiKey: config['apiKey'],
      );

      await controller.deleteLegacyRowsKey();
      await controller.loadSavedFilters();
      final uri = Uri.base;
      if (uri.queryParameters.containsKey('key')) {
        controller.filterRowkey.value = uri.queryParameters['key'] ?? '';
      }
      if (uri.queryParameters.containsKey('quote')) {
        controller.filterQuote.value = uri.queryParameters['quote'] ?? '';
      }
      if (uri.queryParameters.containsKey('author')) {
        controller.filterAuthor.value = uri.queryParameters['author'] ?? '';
      }
      if (uri.queryParameters.containsKey('book')) {
        controller.filterBook.value = uri.queryParameters['book'] ?? '';
      }
      if (uri.queryParameters.containsKey('tags')) {
        controller.filterTags.value = uri.queryParameters['tags'] ?? '';
      }
      if (uri.queryParameters.containsKey('stars')) {
        controller.filterStars.value = uri.queryParameters['stars'] ?? '';
      }
      if (uri.queryParameters.containsKey('fav')) {
        controller.filterFavorite.value = uri.queryParameters['fav'] ?? '';
      }

      if (controller.hasActiveFilters.value) {
        controller.searchImmediate(showLoadingIndicator: false);
      }

      runApp(MaterialApp(home: QuoteViewScreen(controller: controller)));
    } else {
      runApp(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: Text('Error loading config: ${configResponse.statusCode}'),
            ),
          ),
        ),
      );
    }
  } catch (e) {
    runApp(
      MaterialApp(
        home: Scaffold(body: Center(child: Text('Error: $e'))),
      ),
    );
  }
}
