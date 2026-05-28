import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'book_list_screen.dart';
import 'add_book_screen.dart';
import 'book.dart';
import 'firestore_service.dart';

class CategoryScreen extends StatefulWidget {
  final String uid;
  const CategoryScreen({super.key, required this.uid});

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  final _categories = [
    'Fiction',
    'Science',
    'Drama',
    'History',
    'Poetry',
    'Biography'
  ];
  final _searchController = TextEditingController();
  final _firestoreService = FirestoreService();

  void _logout() async {
    await FirebaseAuth.instance.signOut();
  }

  void _navigateToList({String? category, bool? showRead}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BookListScreen(
          uid: widget.uid,
          category: category,
          showRead: showRead,
        ),
      ),
    );
  }

  List<Book> _filterBooks(List<Book> books, String query) {
    if (query.isEmpty) return books;
    final lowerQuery = query.toLowerCase();
    return books.where((b) {
      return b.title.toLowerCase().contains(lowerQuery) ||
          b.author.toLowerCase().contains(lowerQuery) ||
          b.review.toLowerCase().contains(lowerQuery);
    }).toList();
  }

  Widget _summaryCard(String title, int count, Color color, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 6),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [color.withOpacity(0.8), color.withOpacity(0.5)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.3),
                blurRadius: 6,
                offset: const Offset(2, 3),
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(vertical: 18),
          child: Column(
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '$count',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontSize: 22,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'My Library',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: _logout,
            tooltip: 'Logout',
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF2E8BC0), Color(0xFF145DA0), Color(0xFF0C2D48)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: StreamBuilder<List<Book>>(
            stream: _firestoreService.booksStreamForUser(widget.uid),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator(color: Colors.white));
              }

              final allBooks = snapshot.data!;
              final filteredBooks = _filterBooks(allBooks, _searchController.text);
              final totalBooks = allBooks.length;
              final readBooks = allBooks.where((b) => b.isRead).length;
              final unreadBooks = totalBooks - readBooks;

              return Column(
                children: [
                  // 🔍 Search Bar
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.white.withOpacity(0.2)),
                      ),
                      child: TextField(
                        controller: _searchController,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          hintText: 'Search your books...',
                          hintStyle: TextStyle(color: Colors.white.withOpacity(0.7)),
                          prefixIcon: const Icon(Icons.search, color: Colors.white),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                  ),

                  // 📊 Summary Row
                  if (_searchController.text.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      child: Row(
                        children: [
                          _summaryCard('Total', totalBooks, Colors.blueAccent, () => _navigateToList()),
                          _summaryCard('Read', readBooks, Colors.green, () => _navigateToList(showRead: true)),
                          _summaryCard('Unread', unreadBooks, Colors.redAccent, () => _navigateToList(showRead: false)),
                        ],
                      ),
                    ),

                  const SizedBox(height: 10),

                  //  Category or Search Results
                  Expanded(
                    child: _searchController.text.isNotEmpty
                        ? (filteredBooks.isEmpty
                        ? const Center(
                      child: Text('No books found.', style: TextStyle(color: Colors.white70)),
                    )
                        : ListView.builder(
                      itemCount: filteredBooks.length,
                      itemBuilder: (context, index) {
                        final book = filteredBooks[index];
                        return Card(
                          color: Colors.white.withOpacity(0.1),
                          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: ListTile(
                            leading: Icon(
                              book.isRead ? Icons.check_circle : Icons.menu_book_outlined,
                              color: book.isRead ? Colors.greenAccent : Colors.white,
                            ),
                            title: Text(
                              book.title,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, color: Colors.white),
                            ),
                            subtitle: Text(
                              '${book.author} • ${book.category}',
                              style: const TextStyle(color: Colors.white70),
                            ),
                            onTap: () => _navigateToList(category: book.category),
                          ),
                        );
                      },
                    ))
                        : ListView(
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(left: 18, top: 10, bottom: 6),
                          child: Text(
                            'Book Categories',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        ..._categories.map(
                              (cat) => Card(
                            color: Colors.white.withOpacity(0.12),
                            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: ListTile(
                              leading: const Icon(Icons.menu_book_rounded,
                                  color: Colors.lightBlueAccent),
                              title: Text(
                                cat,
                                style: const TextStyle(
                                    color: Colors.white, fontWeight: FontWeight.w500),
                              ),
                              trailing: const Icon(
                                Icons.arrow_forward_ios_rounded,
                                size: 16,
                                color: Colors.white70,
                              ),
                              onTap: () => _navigateToList(category: cat),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.lightBlueAccent,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => AddBookScreen(uid: widget.uid)),
          );
        },
        child: const Icon(Icons.add, size: 28, color: Colors.white),
      ),
    );
  }
}
