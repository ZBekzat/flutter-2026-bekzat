class CatalogueAuthor {
  const CatalogueAuthor({required this.name});
  final String name;
  factory CatalogueAuthor.fromJson(Map<String, dynamic> json) =>
      CatalogueAuthor(name: json['name'] as String? ?? 'Unknown author');
  Map<String, Object?> toJson() => {'name': name};
}

class CatalogueBook {
  const CatalogueBook({
    required this.key,
    required this.title,
    required this.author,
    this.year,
    this.coverId,
    this.subjects = const [],
  });
  final String key;
  final String title;
  final CatalogueAuthor author;
  final int? year;
  final int? coverId;
  final List<String> subjects;
  String get coverUrl => coverId == null
      ? ''
      : 'https://covers.openlibrary.org/b/id/$coverId-M.jpg';
  factory CatalogueBook.fromJson(Map<String, dynamic> json) {
    final authors = json['author_name'] as List<dynamic>? ?? const [];
    final nestedAuthor = json['author'];
    final subjects =
        (json['subject'] ?? json['subjects']) as List<dynamic>? ?? const [];
    return CatalogueBook(
      key: json['key'] as String? ?? '',
      title: json['title'] as String? ?? 'Untitled',
      author: nestedAuthor is Map<String, dynamic>
          ? CatalogueAuthor.fromJson(nestedAuthor)
          : CatalogueAuthor.fromJson({
              'name': authors.isEmpty ? null : authors.first as String?,
            }),
      year: ((json['first_publish_year'] ?? json['year']) as num?)?.toInt(),
      coverId: ((json['cover_i'] ?? json['coverId']) as num?)?.toInt(),
      subjects: subjects.whereType<String>().take(8).toList(growable: false),
    );
  }
  Map<String, Object?> toJson() => {
    'key': key,
    'title': title,
    'author': author.toJson(),
    'year': year,
    'coverId': coverId,
    'subjects': subjects,
  };
  CatalogueBook copyWith({
    String? key,
    String? title,
    CatalogueAuthor? author,
    int? year,
    int? coverId,
    List<String>? subjects,
  }) => CatalogueBook(
    key: key ?? this.key,
    title: title ?? this.title,
    author: author ?? this.author,
    year: year ?? this.year,
    coverId: coverId ?? this.coverId,
    subjects: subjects ?? this.subjects,
  );
}
