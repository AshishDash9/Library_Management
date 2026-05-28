import 'package:flutter/material.dart';
import 'book.dart';
import 'book_list_page.dart';
import 'firestore_service.dart';

class BookListScreen extends StatelessWidget {
  final String uid;
  final String? category;
  final bool? showRead;

  const BookListScreen({
    super.key,
    required this.uid,
    this.category,
    this.showRead,
  });

  @override
  Widget build(BuildContext context) {
    final _firestoreService = FirestoreService();

    return Scaffold(
      backgroundColor: Colors.blueGrey[50],
      appBar: AppBar(
        title: Text(
          category ??
              (showRead == true
                  ? 'Read Books'
                  : showRead == false
                  ? 'Unread Books'
                  : 'All Books'),
        ),
      ),
      body: StreamBuilder<List<Book>>(
        stream: _firestoreService.booksStreamForUser(uid),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          var books = snapshot.data!;
          if (category != null) {
            books = books.where((b) => b.category == category).toList();
          } else if (showRead != null) {
            books = books.where((b) => b.isRead == showRead).toList();
          }

          if (books.isEmpty) {
            return const Center(child: Text('No books found.'));
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: books.length,
            itemBuilder: (context, index) {
              final book = books[index];
              return BookListPage(
                book: book,
                onDelete: () async {
                  await _firestoreService.deleteBook(book.id);
                },
              );
            },
          );
        },
      ),
    );
  }
}
