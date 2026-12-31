class SheetRow {
  final String rowkey;
  final String quote;
  final String author;
  final String book;
  final String tags;
  final String stars;
  final String favorite;

  const SheetRow({
    required this.rowkey,
    required this.quote,
    required this.author,
    required this.book,
    required this.tags,
    required this.stars,
    required this.favorite,
  });

  factory SheetRow.fromMap(Map<String, dynamic> map) {
    return SheetRow(
      rowkey: map['rowkey']?.toString() ?? '',
      quote: map['quote']?.toString() ?? '',
      author: map['author']?.toString() ?? '',
      book: map['book']?.toString() ?? '',
      tags: map['tags']?.toString() ?? '',
      stars: map['stars']?.toString() ?? '',
      favorite: map['favorite']?.toString() ?? '',
    );
  }
}
