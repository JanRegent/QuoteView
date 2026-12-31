part of 'quote_view_screen.dart';

extension _QuoteViewScreenWidgets on _QuoteViewScreenState {
  String _formatColumn(Object? value, int maxChars) {
    final singleLine = (value?.toString() ?? '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (singleLine.length <= maxChars) return singleLine;
    return '${singleLine.substring(0, maxChars - 1)}…';
  }

  Widget _buildHeaderCell(
    String label,
    int flex,
    Signal<String> signal,
    TextEditingController textController,
  ) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4.0),
        child: TextField(
          controller: textController,
          style: const TextStyle(fontSize: 13),
          decoration: InputDecoration(
            labelText: label,
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 8,
              vertical: 8,
            ),
            border: const OutlineInputBorder(),
          ),
          onChanged: (v) => signal.value = v,
          onSubmitted: (_) => widget.controller.searchImmediate(),
        ),
      ),
    );
  }

  Widget _buildTableHeader() {
    final c = widget.controller;
    return Container(
      color: Colors.blue.withValues(alpha: 0.06),
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
      child: Row(
        children: [
          _buildHeaderCell(
            'RowKey',
            10,
            c.filterRowkey,
            _textControllers['rowkey']!,
          ),
          _buildHeaderCell(
            'Author',
            20,
            c.filterAuthor,
            _textControllers['author']!,
          ),
          _buildHeaderCell('Book', 20, c.filterBook, _textControllers['book']!),
          _buildHeaderCell(
            'Quote',
            50,
            c.filterQuote,
            _textControllers['quote']!,
          ),
          _buildHeaderCell('Tags', 10, c.filterTags, _textControllers['tags']!),
          _buildHeaderCell(
            'Stars',
            10,
            c.filterStars,
            _textControllers['stars']!,
          ),
          _buildHeaderCell(
            'Fav',
            10,
            c.filterFavorite,
            _textControllers['favorite']!,
          ),
        ],
      ),
    );
  }

  Widget _buildButtonCell({
    required Object? value,
    required int flex,
    required int maxChars,
    required VoidCallback onPressed,
    bool bold = false,
  }) {
    final display = _formatColumn(value, maxChars);
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2.0),
        child: TextButton(
          onPressed: display.isEmpty ? null : onPressed,
          style: TextButton.styleFrom(
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            minimumSize: const Size(0, 32),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Text(
            display,
            style: TextStyle(
              fontFamily: 'monospace',
              fontSize: 13,
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            ),
            maxLines: 1,
            overflow: TextOverflow.clip,
          ),
        ),
      ),
    );
  }

  Widget _buildTableBody({
    required List<SheetRow> rows,
    required bool isLoading,
    required String? errorMessage,
  }) {
    if (errorMessage != null) {
      return Center(
        child: Text(
          errorMessage,
          style: const TextStyle(color: Colors.red, fontSize: 16),
        ),
      );
    }

    if (rows.isEmpty && !isLoading) {
      return const Center(
        child: Text(
          'Zadejte alespoň jeden filtr do záhlaví tabulky a klikněte na Search',
        ),
      );
    }

    final c = widget.controller;
    return ListView.separated(
      separatorBuilder: (context, index) =>
          const Divider(color: Colors.blue, height: 1, thickness: 1),
      itemCount: rows.length,
      itemBuilder: (context, index) {
        final row = rows[index];
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 2.0),
          child: Row(
            children: [
              _buildButtonCell(
                value: row.rowkey,
                flex: 10,
                maxChars: 10,
                bold: true,
                onPressed: () => _showFullQuoteDialog(row),
              ),
              _buildButtonCell(
                value: row.author,
                flex: 20,
                maxChars: 20,
                onPressed: () =>
                    _applyQuickFilter('author', c.filterAuthor, row.author),
              ),
              _buildButtonCell(
                value: row.book,
                flex: 20,
                maxChars: 20,
                onPressed: () =>
                    _applyQuickFilter('book', c.filterBook, row.book),
              ),
              _buildButtonCell(
                value: row.quote,
                flex: 50,
                maxChars: 50,
                onPressed: () => _showFullQuoteDialog(row),
              ),
              _buildButtonCell(
                value: row.tags,
                flex: 10,
                maxChars: 10,
                onPressed: () =>
                    _applyQuickFilter('tags', c.filterTags, row.tags),
              ),
              _buildButtonCell(
                value: row.stars,
                flex: 10,
                maxChars: 10,
                onPressed: () =>
                    _applyQuickFilter('stars', c.filterStars, row.stars),
              ),
              _buildButtonCell(
                value: row.favorite,
                flex: 10,
                maxChars: 10,
                onPressed: () => _applyQuickFilter(
                  'favorite',
                  c.filterFavorite,
                  row.favorite,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
