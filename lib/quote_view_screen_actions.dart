part of 'quote_view_screen.dart';

extension _QuoteViewScreenActions on _QuoteViewScreenState {
  void _showSelectDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Vyberte uložené filtry z IndexedDB'),
        content: SizedBox(
          width: 700,
          height: 500,
          child: FutureBuilder<Map<String, String>>(
            future: widget.controller.loadStoredFilters(),
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(
                  child: Text(
                    snapshot.error.toString().replaceFirst('Exception: ', ''),
                    style: const TextStyle(color: Colors.red),
                  ),
                );
              }
              final filters = snapshot.data ?? {};
              if (filters.values.every((value) => value.trim().isEmpty)) {
                return const Center(child: Text('IndexedDB neobsahuje data'));
              }
              final summary = filters.entries
                  .where((entry) => entry.value.trim().isNotEmpty)
                  .map((entry) => '${entry.key}: ${entry.value}')
                  .join(' | ');
              return ListView(
                children: [
                  ListTile(
                    title: const Text('Uložené filtry'),
                    subtitle: Text(
                      summary,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                    onTap: () {
                      _setFiltersFromMap(filters);
                      Navigator.of(context).pop();
                      widget.controller.searchImmediate(forceRefresh: true);
                    },
                  ),
                ],
              );
            },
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

  void _setFiltersFromMap(Map<String, String> values) {
    widget.controller.resetFilters();
    for (var c in _textControllers.values) {
      c.clear();
    }

    final signals = <String, Signal<String>>{
      'rowkey': widget.controller.filterRowkey,
      'author': widget.controller.filterAuthor,
      'book': widget.controller.filterBook,
      'quote': widget.controller.filterQuote,
      'tags': widget.controller.filterTags,
      'stars': widget.controller.filterStars,
      'favorite': widget.controller.filterFavorite,
    };

    for (final entry in values.entries) {
      final value = entry.value.trim();
      if (value.isEmpty) continue;
      _textControllers[entry.key]?.text = value;
      signals[entry.key]?.value = value;
    }
  }

  void _onSavePressed() async {
    final c = widget.controller;
    await c.saveData();
    if (!mounted) return;
    final msg = c.errorMessage.value;
    if (msg != null && msg.contains('uložen')) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg), backgroundColor: Colors.green),
      );
    } else if (msg != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg), backgroundColor: Colors.red),
      );
    }
  }

  void _onResetPressed() {
    widget.controller.resetFilters();
    for (var c in _textControllers.values) {
      c.clear();
    }
  }

  void _applyQuickFilter(String key, Signal<String> signal, Object? value) {
    // Odstraní případné hranaté závorky (např. "[Toto]" -> "Toto") a mezery
    final text = (value?.toString() ?? '')
        .replaceAll(RegExp(r'[\[\]]'), '')
        .trim();
    if (text.isEmpty) return;

    _textControllers[key]?.text = text;
    signal.value = text;
    widget.controller.searchImmediate();
  }

  void _showFullQuoteDialog(SheetRow initialRow) {
    final rows = widget.controller.visibleRows.value;
    int currentIndex = rows.indexOf(initialRow);
    if (currentIndex < 0) currentIndex = 0;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          final row = rows.isNotEmpty ? rows[currentIndex] : initialRow;
          final hasPrev = currentIndex > 0;
          final hasNext = currentIndex < rows.length - 1;

          return AlertDialog(
            title: Row(
              children: [
                Expanded(
                  child: Text('${row.rowkey} | ${row.author} – ${row.book}'),
                ),
                if (rows.isNotEmpty)
                  Text(
                    '${currentIndex + 1} / ${rows.length}',
                    style: const TextStyle(fontSize: 13, color: Colors.grey),
                  ),
              ],
            ),
            content: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  SelectableText.rich(
                    TextSpan(
                      children: _buildHighlightedSpans(
                        row.quote,
                        row.tags,
                        const TextStyle(fontSize: 20, color: Colors.black87),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Tags: ${row.tags} \nStars: ${row.stars} \nFav: ${row.favorite}',
                    style: const TextStyle(fontSize: 12, color: Colors.black),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton.icon(
                onPressed: hasPrev
                    ? () => setDialogState(() => currentIndex--)
                    : null,
                icon: const Icon(Icons.arrow_back, size: 18),
                label: const Text('Předchozí'),
              ),
              TextButton.icon(
                onPressed: hasNext
                    ? () => setDialogState(() => currentIndex++)
                    : null,
                icon: const Icon(Icons.arrow_forward, size: 18),
                label: const Text('Další'),
              ),
              const SizedBox(width: 12),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Zavřít'),
              ),
            ],
          );
        },
      ),
    );
  }
}
