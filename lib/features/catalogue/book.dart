import '../../core/api/json_field.dart';
import 'edition.dart';

class Book {
  const Book({
    required this.key,
    required this.title,
    this.author,
    this.year,
    this.edition,
  });
  final String key;
  final String title;
  final String? author;
  final int? year;
  final Edition? edition;
  Uri get link => Uri.https('openlibrary.org', key);

  factory Book.fromJson(Map<String, dynamic> json) {
    final editions = field<Map<String, dynamic>?>(json, 'editions');
    final first = editions == null
        ? null
        : field<List>(editions, 'docs').firstOrNull;
    if (first != null && first is! Map<String, dynamic>) {
      throw const FormatException('editions.docs: expected an edition');
    }
    final author = field<List?>(json, 'author_name')?.firstOrNull;
    if (author != null && author is! String) {
      throw const FormatException('author_name: expected a name');
    }
    return Book(
      key: field<String>(json, 'key'),
      title: field<String>(json, 'title'),
      author: author as String?,
      year: field<num?>(json, 'first_publish_year')?.toInt(),
      edition: first == null
          ? null
          : Edition.fromJson(first as Map<String, dynamic>),
    );
  }
  Map<String, dynamic> toJson() => {
    'key': key,
    'title': title,
    'author_name': [?author],
    'first_publish_year': year,
    'editions': {
      'docs': [?edition?.toJson()],
    },
  };
  Book copyWith({
    String? key,
    String? title,
    String? author,
    int? year,
    Edition? edition,
  }) => Book(
    key: key ?? this.key,
    title: title ?? this.title,
    author: author ?? this.author,
    year: year ?? this.year,
    edition: edition ?? this.edition,
  );
}
