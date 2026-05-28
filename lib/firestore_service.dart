import 'package:cloud_firestore/cloud_firestore.dart';
import 'book.dart';

class FirestoreService {
  final CollectionReference _booksRef =
  FirebaseFirestore.instance.collection('books');

  Future<void> addBook(Book book) async {
    await _booksRef.add(book.toMap());
  }

  Future<void> updateBook(Book book) async {
    await _booksRef.doc(book.id).set(book.toMap(), SetOptions(merge: true));
  }

  Future<void> deleteBook(String id) async {
    await _booksRef.doc(id).delete();
  }

  Future<void> toggleReadStatus(Book book) async {
    await _booksRef.doc(book.id).update({'isRead': !book.isRead});
  }

  // ✅ Always stream all user books; filtering is done in the UI
  Stream<List<Book>> booksStreamForUser(String uid) {
    return _booksRef
        .where('userId', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
        .map((d) => Book.fromMap(d.data() as Map<String, dynamic>, d.id))
        .toList());
  }
}
