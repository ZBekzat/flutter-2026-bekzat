import 'package:flutter/foundation.dart';

@immutable
class Book {
  const Book({
    required this.id,
    required this.title,
    required this.author,
    required this.price,
    required this.coverColor,
    required this.category,
  });

  final String id;
  final String title;
  final String author;
  final double price;
  final int coverColor;
  final String category;

  @override
  bool operator ==(Object other) => other is Book && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
