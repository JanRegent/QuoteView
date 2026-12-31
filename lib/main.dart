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

      final uri = Uri.base;
      controller.filterRowkey.value = uri.queryParameters['key'] ?? '';
      controller.filterQuote.value = uri.queryParameters['quote'] ?? '';
      controller.filterAuthor.value = uri.queryParameters['author'] ?? '';
      controller.filterBook.value = uri.queryParameters['book'] ?? '';
      controller.filterTags.value = uri.queryParameters['tags'] ?? '';
      controller.filterStars.value = uri.queryParameters['stars'] ?? '';
      controller.filterFavorite.value = uri.queryParameters['fav'] ?? '';

      if (controller.hasActiveFilters.value) {
        controller.searchImmediate();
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
