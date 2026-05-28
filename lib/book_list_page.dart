import 'package:flutter/material.dart';
import 'book.dart';
import 'add_book_screen.dart';
import 'firestore_service.dart';

class BookListPage extends StatelessWidget {
  final Book book;
  final VoidCallback onDelete;
  final FirestoreService _firestoreService = FirestoreService();

  BookListPage({
    super.key,
    required this.book,
    required this.onDelete,
  });

  Future<void> _toggleRead(BuildContext context) async {
    if (!book.isRead) {
      double rating = 0;
      TextEditingController reviewController = TextEditingController();

      await showDialog(
        context: context,
        builder: (ctx) {
          return StatefulBuilder(
            builder: (context, setState) => AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              title: const Text('Add Review'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: reviewController,
                    decoration: const InputDecoration(
                      labelText: 'Review',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    alignment: WrapAlignment.center,
                    children: List.generate(5, (i) {
                      return IconButton(
                        icon: Icon(
                          i < rating ? Icons.star : Icons.star_border,
                          color: Colors.amber,
                          size: 32,
                        ),
                        onPressed: () => setState(() => rating = i + 1),
                      );
                    }),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Save'),
                ),
              ],
            ),
          );
        },
      );

      await _firestoreService.updateBook(Book(
        id: book.id,
        title: book.title,
        author: book.author,
        category: book.category,
        isRead: true,
        rating: rating,
        review: reviewController.text,
        userId: book.userId,
        createdAt: book.createdAt,
      ));
    } else {
      await _firestoreService.toggleReadStatus(book);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        title: Text(
          book.title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${book.author} • ${book.category}'),
            if (book.review.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  '"${book.review}"',
                  style: const TextStyle(fontStyle: FontStyle.italic, fontSize: 13),
                ),
              ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit, color: Colors.blueAccent),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AddBookScreen(uid: book.userId, editBook: book),
                  ),
                );
              },
            ),
            IconButton(
              icon: Icon(
                book.isRead ? Icons.check_circle : Icons.book_outlined,
                color: book.isRead ? Colors.green : Colors.grey,
              ),
              onPressed: () => _toggleRead(context),
            ),
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.redAccent),
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}
