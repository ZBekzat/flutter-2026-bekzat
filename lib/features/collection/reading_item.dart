class ReadingItem {
  const ReadingItem({
    this.id,
    required this.title,
    required this.author,
    this.description = '',
    this.status = 'Want to read',
    this.totalPages = 0,
    this.pagesRead = 0,
    this.rating = 0,
    this.review = '',
    this.dateAdded,
  });
  final String? id;
  final String title;
  final String author;
  final String description;
  final String status;
  final int totalPages;
  final int pagesRead;
  final int rating;
  final String review;
  final DateTime? dateAdded;
  int get pagesRemaining => (totalPages - pagesRead).clamp(0, totalPages);
  double get progress =>
      totalPages <= 0 ? 0 : (pagesRead / totalPages).clamp(0, 1);
  factory ReadingItem.fromJson(Map<String, dynamic> json) => ReadingItem(
    id: json['id']?.toString(),
    title: json['title'] as String? ?? '',
    author: json['author'] as String? ?? '',
    description: json['description'] as String? ?? '',
    status: json['status'] as String? ?? 'Want to read',
    totalPages: (json['totalPages'] as num?)?.toInt() ?? 0,
    pagesRead: (json['pagesRead'] as num?)?.toInt() ?? 0,
    rating: (json['rating'] as num?)?.toInt() ?? 0,
    review: json['review'] as String? ?? '',
    dateAdded: json['dateAdded'] == null
        ? null
        : DateTime.parse(json['dateAdded'] as String),
  );
  Map<String, Object?> toJson() => {
    'id': id,
    'title': title,
    'author': author,
    'description': description,
    'status': status,
    'totalPages': totalPages,
    'pagesRead': pagesRead,
    'rating': rating,
    'review': review,
    'dateAdded': dateAdded?.toIso8601String(),
  };
  ReadingItem copyWith({
    String? id,
    String? title,
    String? author,
    String? description,
    String? status,
    int? totalPages,
    int? pagesRead,
    int? rating,
    String? review,
    DateTime? dateAdded,
  }) => ReadingItem(
    id: id ?? this.id,
    title: title ?? this.title,
    author: author ?? this.author,
    description: description ?? this.description,
    status: status ?? this.status,
    totalPages: totalPages ?? this.totalPages,
    pagesRead: pagesRead ?? this.pagesRead,
    rating: rating ?? this.rating,
    review: review ?? this.review,
    dateAdded: dateAdded ?? this.dateAdded,
  );
}
