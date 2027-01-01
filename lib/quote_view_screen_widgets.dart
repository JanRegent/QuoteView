part of 'quote_view_screen.dart';

extension _QuoteViewScreenWidgets on _QuoteViewScreenState {
  String _formatColumn(Object? value, int maxChars) {
    final singleLine = (value?.toString() ?? '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (singleLine.length <= maxChars) return singleLine;
    return '${singleLine.substring(0, maxChars - 1)}…';
  }

  // Odstraní diakritiku a převede na malá písmena (např. "Štěstí" -> "stesti")
  String _normalizeText(String input) {
    const src = 'áäčďéěëíňóöôřšťúůüýžÁÄČĎÉĚËÍŇÓÖÔŘŠŤÚŮÜÝŽľĺŕĽĹŔ';
    const dst = 'aacdeeeinooorstuuuyzAACDEEEINOOORSTUUUYZllrLLR';

    var res = input;
    for (var i = 0; i < src.length; i++) {
      res = res.replaceAll(src[i], dst[i]);
    }
    return res.toLowerCase();
  }

  // Zjistí, zda slovo z citátu odpovídá některému ze štítků:
  // - Ignoruje diakritiku i velikost písmen (štítek "stesti" obarví "štěstí", "štěstím" i "Štěstí")
  // - U delších slov porovnává kořen pro české skloňování a koncovky (např. "pravda" -> "pravd" obarví "pravdu", "pravdě", "pravdivý")
  bool _matchesAnyTag(String normalizedWord, List<String> normalizedTags) {
    for (final tag in normalizedTags) {
      if (tag.length <= 3) {
        // Krátké štítky (např. "čas", "sen") musí souhlasit celé (bez diakritiky),
        // aby se neobarvila náhodná nesouvisející slova
        if (normalizedWord == tag) return true;
      } else {
        // Delší štítky: odebereme poslední znak (koncovku, např. "laska" -> "lask")
        // a kontrolujeme, zda slovo v citátu začíná na tento kořen
        final stem = tag.substring(0, tag.length - 1);
        if (normalizedWord.startsWith(stem)) return true;
      }
    }
    return false;
  }

  // Vytvoří TextSpan strom, kde slova odpovídající štítkům v [rawTags] jsou červená a tučná
  List<TextSpan> _buildHighlightedSpans(
    String text,
    String rawTags,
    TextStyle baseStyle,
  ) {
    // Rozdělí tags podle čárek, středníků, mezer, hranatých závorek [ ] a uvozovek
    final normalizedTags = rawTags
        .split(RegExp(r'[,;\s\[\]"\x27]+'))
        .map((t) => _normalizeText(t.trim()))
        .where((t) => t.isNotEmpty)
        .toList();

    if (normalizedTags.isEmpty) {
      return [TextSpan(text: text, style: baseStyle)];
    }

    // Rozdělí text na slova (písmena včetně české diakritiky + čísla) a oddělovače (mezery, čárky, tečky),
    // aby interpunkce zůstala v původní barvě
    final tokenRegex = RegExp(
      r'([a-zA-Z0-9áčďéěëíňóöôřšťúůüýžľĺŕÁČĎÉĚËÍŇÓÖÔŘŠŤÚŮÜÝŽĽĹŔ]+|[^a-zA-Z0-9áčďéěëíňóöôřšťúůüýžľĺŕÁČĎÉĚËÍŇÓÖÔŘŠŤÚŮÜÝŽĽĹŔ]+)',
    );
    final matches = tokenRegex.allMatches(text);

    return matches.map((m) {
      final token = m.group(0)!;
      final normToken = _normalizeText(token);
      final isMatch = _matchesAnyTag(normToken, normalizedTags);

      return TextSpan(
        text: token,
        style: isMatch
            ? baseStyle.copyWith(color: Colors.red, fontWeight: FontWeight.bold)
            : baseStyle,
      );
    }).toList();
  }

  Widget _buildHeaderCell(
    String label,
    int flex,
    Signal<String> signal,
    TextEditingController textController,
    {bool showLoading = false}
  ) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4.0),
        child: Row(
          children: [
            Expanded(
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
                  suffixIcon: SignalBuilder(
                    builder: (_) => IconButton(
                      icon: const Icon(Icons.clear, size: 16),
                      onPressed: signal.value.isEmpty
                          ? null
                          : () {
                              textController.clear();
                              signal.value = '';
                            },
                    ),
                  ),
                ),
                onChanged: (v) => signal.value = v,
                onSubmitted: (_) => widget.controller.searchImmediate(
                  forceRefresh: true,
                ),
              ),
            ),
            if (showLoading)
              const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
          ],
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
            showLoading: c.showLoading.value,
          ),
          _buildHeaderCell(
            'Author',
            20,
            c.filterAuthor,
            _textControllers['author']!,
          ),
          _buildHeaderCell(
            'Book',
            20,
            c.filterBook,
            _textControllers['book']!,
          ),
          _buildHeaderCell(
            'Quote',
            50,
            c.filterQuote,
            _textControllers['quote']!,
          ),
          _buildHeaderCell(
            'Tags',
            10,
            c.filterTags,
            _textControllers['tags']!,
          ),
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
    String? highlightTags,
  }) {
    final display = _formatColumn(value, maxChars);
    final baseStyle = TextStyle(
      fontFamily: 'monospace',
      fontSize: 13,
      fontWeight: bold ? FontWeight.bold : FontWeight.normal,
    );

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
          child: highlightTags != null
              ? Text.rich(
                  TextSpan(
                    children: _buildHighlightedSpans(
                      display,
                      highlightTags,
                      baseStyle,
                    ),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.clip,
                )
              : Text(
                  display,
                  style: baseStyle,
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
      final hasFilters = widget.controller.hasActiveFilters.value;
      return Center(
        child: Text(
          hasFilters
              ? 'Nenalezeny žádné záznamy'
              : 'Vyberte uložené filtry pomocí Select',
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
                highlightTags: row.tags,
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
