import 'package:flutter/material.dart';
import 'book.dart';
import 'firestore_service.dart';

class AddBookScreen extends StatefulWidget {
  final Book? editBook;
  final String uid;

  const AddBookScreen({super.key, required this.uid, this.editBook});

  @override
  State<AddBookScreen> createState() => _AddBookScreenState();
}

class _AddBookScreenState extends State<AddBookScreen> {
  final _titleController = TextEditingController();
  final _authorController = TextEditingController();
  String? _selectedCategory;
  bool _isRead = false;
  double _rating = 0;
  final _reviewController = TextEditingController();
  final List<String> _categories = [
    'Fiction',
    'Science',
    'Drama',
    'History',
    'Poetry',
    'Biography'
  ];
  bool _isLoading = false;
  final _firestoreService = FirestoreService();

  @override
  void initState(){
    super.initState();
    if (widget.editBook != null) {
      final b = widget.editBook!;
      _titleController.text = b.title;
      _authorController.text = b.author;
      _selectedCategory = b.category;
      _isRead = b.isRead;
      _rating = b.rating ?? 0;
      _reviewController.text = b.review;
    }
  }

  Future<void> _openReviewDialog() async {
    double tempRating = _rating;
    TextEditingController tempController =
    TextEditingController(text: _reviewController.text);

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Add Review'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: tempController,
                decoration: const InputDecoration(labelText: 'Review'),
                maxLines: 3,
              ),
              const SizedBox(height: 10),
              Wrap(
                alignment: WrapAlignment.center,
                children: List.generate(5, (i) {
                  return IconButton(
                    icon: Icon(
                      i < tempRating ? Icons.star : Icons.star_border,
                      color: Colors.amber,
                      size: 32,
                    ),
                    onPressed: () => setState(() => tempRating = i + 1),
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
              onPressed: () {
                setState(() {
                  _rating = tempRating;
                  _reviewController.text = tempController.text;
                });
                Navigator.pop(ctx);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveBook() async {
    if (_titleController.text.trim().isEmpty ||
        _authorController.text.trim().isEmpty ||
        _selectedCategory == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Please fill all fields')));
      return;
    }

    if (_isRead && _reviewController.text.isEmpty) {
      await _openReviewDialog();
    }

    setState(() => _isLoading = true);

    try {
      if (widget.editBook != null) {
        Book updated = widget.editBook!;
        updated.title = _titleController.text.trim();
        updated.author = _authorController.text.trim();
        updated.category = _selectedCategory!;
        updated.isRead = _isRead;
        updated.rating = _rating;
        updated.review = _reviewController.text.trim();
        await _firestoreService.updateBook(updated);
      } else {
        Book newBook = Book(
          id: '',
          title: _titleController.text.trim(),
          author: _authorController.text.trim(),
          category: _selectedCategory!,
          isRead: _isRead,
          rating: _rating,
          review: _reviewController.text.trim(),
          userId: widget.uid,
        );
        await _firestoreService.addBook(newBook);
      }
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.editBook != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Book' : 'Add Book'),
        backgroundColor: Colors.blue.shade600,
        elevation: 2,
      ),
      body: Stack(
        children: [

          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/images/book_bg.jpg'),
                fit: BoxFit.cover,
                opacity: 0.15,
              ),
            ),
          ),

          // its Foreground content of add or edit books dialogs
          SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Card(
                color: Colors.white.withOpacity(0.85),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 6,
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    children: [
                      TextField(
                        controller: _titleController,
                        decoration: InputDecoration(
                          labelText: 'Book Title',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          prefixIcon:
                          Icon(Icons.book, color: Colors.blue.shade600),
                        ),
                      ),
                      const SizedBox(height: 15),
                      TextField(
                        controller: _authorController,
                        decoration: InputDecoration(
                          labelText: 'Author',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          prefixIcon:
                          Icon(Icons.person, color: Colors.blue.shade600),
                        ),
                      ),
                      const SizedBox(height: 15),
                      DropdownButtonFormField<String>(
                        value: _selectedCategory,
                        items: _categories
                            .map((categori) => DropdownMenuItem(
                          value: categori,
                          child: Text(categori),
                        ))
                            .toList(),
                        onChanged: (v) => setState(() => _selectedCategory = v),
                        decoration: InputDecoration(
                          labelText: 'Category',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          prefixIcon: Icon(Icons.category,
                              color: Colors.blue.shade600),
                        ),
                      ),
                      const SizedBox(height: 15),
                      //mark as read icon toggle action
                      SwitchListTile(
                        title: const Text('Mark as Read'),
                        value: _isRead,
                        activeColor: Colors.blue.shade600,
                        onChanged: (v) async {
                          setState(() => _isRead = v);
                          if (v) await _openReviewDialog();
                        },
                      ),
                      const SizedBox(height: 25),
                      _isLoading
                          ? const CircularProgressIndicator()
                          : SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _saveBook,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue.shade600,
                            padding: const EdgeInsets.symmetric(
                                vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            isEditing ? 'Update Book' : 'Add Book',
                            style: const TextStyle(
                              fontSize: 16,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
