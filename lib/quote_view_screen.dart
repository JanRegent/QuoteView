import 'package:material_ui/material_ui.dart';
import 'package:signals_flutter/signals_flutter.dart';

import 'quote_view_controller.dart';
import 'sheetrow_model.dart';

part 'quote_view_screen_widgets.dart';
part 'quote_view_screen_actions.dart';

class QuoteViewScreen extends StatefulWidget {
  final QuoteViewController controller;
  const QuoteViewScreen({super.key, required this.controller});

  @override
  State<QuoteViewScreen> createState() => _QuoteViewScreenState();
}

class _QuoteViewScreenState extends State<QuoteViewScreen> {
  late final Map<String, TextEditingController> _textControllers;

  @override
  void initState() {
    super.initState();
    _textControllers = {
      'rowkey': TextEditingController(
        text: widget.controller.filterRowkey.value,
      ),
      'author': TextEditingController(
        text: widget.controller.filterAuthor.value,
      ),
      'book': TextEditingController(text: widget.controller.filterBook.value),
      'quote': TextEditingController(text: widget.controller.filterQuote.value),
      'tags': TextEditingController(text: widget.controller.filterTags.value),
      'stars': TextEditingController(text: widget.controller.filterStars.value),
      'favorite': TextEditingController(
        text: widget.controller.filterFavorite.value,
      ),
    };
  }

  @override
  void dispose() {
    for (var c in _textControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;

    return Scaffold(
      appBar: AppBar(
        title: const Text('QuoteView (Read-Only)'),
        actions: [
          TextButton(
            onPressed: _showSelectDialog,
            child: const Text('Select'),
          ),
          SignalBuilder(
            builder: (context) => TextButton(
              onPressed: (!c.hasActiveFilters.value || c.isLoading.value)
                  ? null
                  : _onSavePressed,
              child: const Text('Save'),
            ),
          ),
          const SizedBox(width: 10),
          SignalBuilder(
            builder: (context) => ElevatedButton(
              onPressed: (!c.hasActiveFilters.value && c.visibleRows.isEmpty)
                  ? null
                  : _onResetPressed,
              child: const Text('Reset'),
            ),
          ),
          const SizedBox(width: 20),
        ],
      ),
      body: Column(
        children: [
          SignalBuilder(
            builder: (context) => Column(
              children: [
                _buildTableHeader(),
                const Divider(
                  color: Colors.blue,
                  height: 2,
                  thickness: 2,
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4.0),
                  child: Text(
                    'Zobrazeno ${c.visibleRows.length} z ${c.totalMatchedCount.value} záznamů',
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SignalBuilder(
              builder: (context) => _buildTableBody(
                rows: c.visibleRows.value,
                isLoading: c.isLoading.value,
                errorMessage: c.errorMessage.value,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
