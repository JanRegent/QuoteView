part of 'quote_view_screen.dart';

extension _QuoteViewScreenActions on _QuoteViewScreenState {
  void _onResetPressed() {
    widget.controller.resetFilters();
    for (var c in _textControllers.values) {
      c.clear();
    }
  }

  void _applyQuickFilter(String key, Signal<String> signal, Object? value) {
    final text = (value?.toString() ?? '').trim();
    if (text.isEmpty) return;
    _textControllers[key]?.text = text;
    signal.value = text;
    widget.controller.searchImmediate();
  }

  void _showFullQuoteDialog(SheetRow row) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${row.rowkey} | ${row.author} – ${row.book}'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              SelectableText(row.quote, style: const TextStyle(fontSize: 15)),
              const SizedBox(height: 16),
              Text(
                'Tags: ${row.tags} | Stars: ${row.stars} | Fav: ${row.favorite}',
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Zavřít'),
          ),
        ],
      ),
    );
  }
}
