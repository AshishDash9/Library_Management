import 'package:cloud_firestore/cloud_firestore.dart';

class Book {
  String id;
  String title;
  String author;
  String category;
  bool isRead;
  double? rating;
  String review;
  String userId;
  Timestamp createdAt;

  Book({
    required this.id,
    required this.title,
    required this.author,
    required this.category,
    this.isRead = false,
    this.rating,
    this.review = '',
    required this.userId,
    Timestamp? createdAt,
  }) : createdAt = createdAt ?? Timestamp.now();

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'author': author,
      'category': category,
      'isRead': isRead,
      'rating': rating,
      'review': review,
      'userId': userId,
      'createdAt': createdAt,
    };
  }

  factory Book.fromMap(Map<String, dynamic> map, String id) {
    return Book(
      id: id,
      title: map['title'] ?? '',
      author: map['author'] ?? '',
      category: map['category'] ?? 'Uncategorized',
      isRead: map['isRead'] == true,
      rating: map['rating'] != null ? (map['rating'] as num).toDouble() : null,
      review: map['review'] ?? '',
      userId: map['userId'] ?? '',
      createdAt: map['createdAt'] ?? Timestamp.now(),
    );
  }
}
