import 'package:flutter/material.dart';

void main() {
  runApp(const LibraryApp());
}

/* ===========================
   Models
   =========================== */
class Book {
  final String id;
  final String title;
  final String author;
  bool isIssued;

  Book({
    required this.id,
    required this.title,
    required this.author,
    this.isIssued = false,
  });
}

class Member {
  final String id;
  final String name;
  Member({required this.id, required this.name});
}

/* ===========================
   Library Logic
   =========================== */
class Library {
  final List<Book> books = [];
  final List<Member> members = [];
  final Map<String, List<String>> borrowMap = {};

  void addBook(Book b) {
    books.add(b);
  }

  void addMember(Member m) {
    members.add(m);
  }

  void borrow(String memberId, String bookId) {
    final book = books.firstWhere((b) => b.id == bookId);
    if (!book.isIssued) {
      book.isIssued = true;
      borrowMap.putIfAbsent(memberId, () => []);
      borrowMap[memberId]!.add(bookId);
    }
  }

  void returnBook(String memberId, String bookId) {
    final book = books.firstWhere((b) => b.id == bookId);
    if (book.isIssued) {
      book.isIssued = false;
      borrowMap[memberId]?.remove(bookId);
    }
  }

  List<Book> borrowedBooks(String memberId) {
    final ids = borrowMap[memberId] ?? [];
    return ids.map((id) => books.firstWhere((b) => b.id == id)).toList();
  }
}

/* ===========================
   Flutter UI
   =========================== */
class LibraryApp extends StatelessWidget {
  const LibraryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Library App',
      theme: ThemeData(primarySwatch: Colors.indigo),
      home: RoleSelectionScreen(),
    );
  }
}

class RoleSelectionScreen extends StatelessWidget {
  final Library library = Library();

  RoleSelectionScreen({super.key}) {
    /* ------------------------------
       Default Malayalam Classics
       ------------------------------ */
    library.addBook(Book(id: "M1", title: "Randamoozham", author: "M.T. Vasudevan Nair"));
    library.addBook(Book(id: "M2", title: "Kayar", author: "Thakazhi Sivasankara Pillai"));
    library.addBook(Book(id: "M3", title: "Chemmeen", author: "Thakazhi Sivasankara Pillai"));
    library.addBook(Book(id: "M4", title: "Naalukettu", author: "M.T. Vasudevan Nair"));
    library.addBook(Book(id: "M5", title: "Khasakkinte Ithihasam", author: "O.V. Vijayan"));
    library.addBook(Book(id: "M6", title: "Randidangazhi", author: "Thakazhi Sivasankara Pillai"));
    library.addBook(Book(id: "M7", title: "Balyakalasakhi", author: "Vaikom Muhammad Basheer"));
    library.addBook(Book(id: "M8", title: "Pathummayude Aadu", author: "Vaikom Muhammad Basheer"));
    library.addBook(Book(id: "M9", title: "Enippadikal", author: "Thakazhi Sivasankara Pillai"));
    library.addBook(Book(id: "M10", title: "Aarachar", author: "K.R. Meera"));

    /* ------------------------------
       Malayalam Contemporary
       ------------------------------ */
    library.addBook(Book(id: "M11", title: "Sugandhi Enna Andal Devanayaki", author: "T.D. Ramakrishnan"));
    library.addBook(Book(id: "M12", title: "Manushyanu Oru Aamukham", author: "Subhash Chandran"));
    library.addBook(Book(id: "M13", title: "Meesha", author: "S. Hareesh"));
    library.addBook(Book(id: "M14", title: "Mayyazhippuzhayude Theerangalil", author: "M. Mukundan"));
    library.addBook(Book(id: "M15", title: "Pravasiyude Kurippukal", author: "Paul Zacharia"));

    /* ------------------------------
       English World Classics
       ------------------------------ */
    library.addBook(Book(id: "E1", title: "Pride and Prejudice", author: "Jane Austen"));
    library.addBook(Book(id: "E2", title: "1984", author: "George Orwell"));
    library.addBook(Book(id: "E3", title: "To Kill a Mockingbird", author: "Harper Lee"));
    library.addBook(Book(id: "E4", title: "The Great Gatsby", author: "F. Scott Fitzgerald"));
    library.addBook(Book(id: "E5", title: "Wuthering Heights", author: "Emily Brontë"));
    library.addBook(Book(id: "E6", title: "Jane Eyre", author: "Charlotte Brontë"));
    library.addBook(Book(id: "E7", title: "Moby-Dick", author: "Herman Melville"));
    library.addBook(Book(id: "E8", title: "Crime and Punishment", author: "Fyodor Dostoevsky"));
    library.addBook(Book(id: "E9", title: "The Catcher in the Rye", author: "J.D. Salinger"));
    library.addBook(Book(id: "E10", title: "War and Peace", author: "Leo Tolstoy"));

    /* ------------------------------
       English Modern / Popular
       ------------------------------ */
    library.addBook(Book(id: "E11", title: "The Alchemist", author: "Paulo Coelho"));
    library.addBook(Book(id: "E12", title: "The Kite Runner", author: "Khaled Hosseini"));
    library.addBook(Book(id: "E13", title: "A Thousand Splendid Suns", author: "Khaled Hosseini"));
    library.addBook(Book(id: "E14", title: "Life of Pi", author: "Yann Martel"));
    library.addBook(Book(id: "E15", title: "The God of Small Things", author: "Arundhati Roy"));
    library.addBook(Book(id: "E16", title: "Midnight’s Children", author: "Salman Rushdie"));
    library.addBook(Book(id: "E17", title: "The Book Thief", author: "Markus Zusak"));
    library.addBook(Book(id: "E18", title: "Harry Potter Series", author: "J.K. Rowling"));
    library.addBook(Book(id: "E19", title: "The Lord of the Rings", author: "J.R.R. Tolkien"));
    library.addBook(Book(id: "E20", title: "The Hunger Games", author: "Suzanne Collins"));

    /* ------------------------------
       Default Members
       ------------------------------ */
    library.addMember(Member(id: "U1", name: "John"));
    library.addMember(Member(id: "U2", name: "Alice"));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Library App")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              child: const Text("Continue as Admin"),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => AdminScreen(library: library)),
                );
              },
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              child: const Text("Continue as Member"),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => MemberScreen(library: library)),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

/* ---------- Admin Screen ---------- */
class AdminScreen extends StatefulWidget {
  final Library library;
  const AdminScreen({super.key, required this.library});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  final _titleCtl = TextEditingController();
  final _authorCtl = TextEditingController();

  void _addBook() {
    if (_titleCtl.text.trim().isEmpty || _authorCtl.text.trim().isEmpty) return;
    final id = "B${widget.library.books.length + 1}";
    widget.library.addBook(
        Book(id: id, title: _titleCtl.text.trim(), author: _authorCtl.text.trim()));
    _titleCtl.clear();
    _authorCtl.clear();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Admin Dashboard")),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: TextField(
              controller: _titleCtl,
              decoration: const InputDecoration(labelText: "Book Title"),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: TextField(
              controller: _authorCtl,
              decoration: const InputDecoration(labelText: "Author"),
            ),
          ),
          ElevatedButton(onPressed: _addBook, child: const Text("Add Book")),
          const Divider(),
          const Text("Books List:"),
          Expanded(
            child: ListView.builder(
              itemCount: widget.library.books.length,
              itemBuilder: (c, i) {
                final b = widget.library.books[i];
                return ListTile(
                  title: Text(b.title),
                  subtitle: Text("by ${b.author}"),
                  trailing: b.isIssued
                      ? const Text("Issued",
                      style: TextStyle(color: Colors.red))
                      : const Text("Available",
                      style: TextStyle(color: Colors.green)),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/* ---------- Member Screen ---------- */
class MemberScreen extends StatefulWidget {
  final Library library;
  const MemberScreen({super.key, required this.library});

  @override
  State<MemberScreen> createState() => _MemberScreenState();
}

class _MemberScreenState extends State<MemberScreen> {
  String memberId = "U1"; // fixed for demo
  String searchQuery = "";

  @override
  Widget build(BuildContext context) {
    final borrowed = widget.library.borrowedBooks(memberId);

    // Filter books based on search
    final booksToShow = widget.library.books.where((b) {
      final query = searchQuery.toLowerCase();
      return b.title.toLowerCase().contains(query) ||
          b.author.toLowerCase().contains(query);
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text("Member Dashboard")),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: TextField(
              decoration: const InputDecoration(
                labelText: "Search by title or author",
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (value) {
                setState(() {
                  searchQuery = value;
                });
              },
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: booksToShow.length,
              itemBuilder: (c, i) {
                final b = booksToShow[i];
                final isBorrowedByMe = borrowed.any((bb) => bb.id == b.id);

                return ListTile(
                  title: Text(b.title),
                  subtitle: Text("by ${b.author}"),
                  trailing: isBorrowedByMe
                      ? ElevatedButton(
                    onPressed: () {
                      setState(() {
                        widget.library.returnBook(memberId, b.id);
                      });
                    },
                    child: const Text("Return"),
                  )
                      : (!b.isIssued
                      ? ElevatedButton(
                    onPressed: () {
                      setState(() {
                        widget.library.borrow(memberId, b.id);
                      });
                    },
                    child: const Text("Borrow"),
                  )
                      : const Text("Issued")),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}