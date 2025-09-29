import 'dart:async';
import 'package:flutter/material.dart';

void main() {
runApp(const LibraryApp());
}

/* ===========================
Models & Library Logic
=========================== */

// Abstract Person
abstract class Person {
final String id;
final String name;
Person(this.id, this.name);
}

// Borrowable interface
abstract class Borrowable {
Future<void> borrow(String memberId, String bookId);
Future<void> returnBook(String memberId, String bookId);
}

// Book model
class Book {
final String id;
final String title;
final String author;
final String genre;
bool isIssued;

Book({
required this.id,
required this.title,
required this.author,
this.genre = 'General',
this.isIssued = false,
});

Book.fromMap(Map<String, dynamic> m)
: id = m['id'],
title = m['title'],
author = m['author'],
genre = m['genre'] ?? 'General',
isIssued = m['isIssued'] ?? false;

factory Book.safeCreate(String id,
{required String title, required String author, String? genre}) {
final t = title.trim().isEmpty ? 'Untitled Book' : title;
return Book(id: id, title: t, author: author, genre: genre ?? 'General');
}
}

// Member model
class Member extends Person {
final String role;
Member({required String id, required String name, this.role = 'member'})
: super(id, name);
}

// Borrow record
class BorrowRecord {
final String memberId;
final String bookId;
final DateTime timestamp;
final bool isReturn;

BorrowRecord({
required this.memberId,
required this.bookId,
required this.timestamp,
this.isReturn = false,
});
}

// Library class implementing Borrowable
class Library implements Borrowable {
final List<Book> books = [];
final List<Member> members = [];
final Map<String, List<String>> borrowMap = {};
final List<BorrowRecord> history = [];

static int totalBooksIssued = 0;

void addBook(Book book) {
books.add(book);
}

void addMember(Member m) {
members.add(m);
}

List<Book> searchBooks({String? title, String? author, String? genre}) {
return books.where((b) {
final byTitle = title == null ||
title.trim().isEmpty ||
b.title.toLowerCase().contains(title.toLowerCase());
final byAuthor = author == null ||
author.trim().isEmpty ||
b.author.toLowerCase().contains(author.toLowerCase());
final byGenre = genre == null ||
genre.trim().isEmpty ||
b.genre.toLowerCase().contains(genre.toLowerCase());
return byTitle && byAuthor && byGenre;
}).toList();
}

@override
Future<void> borrow(String memberId, String bookId) async {
final book = books.firstWhere((b) => b.id == bookId,
orElse: () => throw Exception('Book not found'));
if (book.isIssued) {
throw Exception('Book already issued');
}

    await Future.delayed(const Duration(milliseconds: 800));

    book.isIssued = true;
    borrowMap.putIfAbsent(memberId, () => []);
    borrowMap[memberId]!.add(bookId);

    history.add(BorrowRecord(
        memberId: memberId,
        bookId: bookId,
        timestamp: DateTime.now(),
        isReturn: false));

    Library.totalBooksIssued += 1;
}

@override
Future<void> returnBook(String memberId, String bookId) async {
final book = books.firstWhere((b) => b.id == bookId,
orElse: () => throw Exception('Book not found'));

    if (!book.isIssued) {
      throw Exception('Book is not issued currently');
    }

    await Future.delayed(const Duration(milliseconds: 600));

    book.isIssued = false;
    final list = borrowMap[memberId];
    list?.remove(bookId);
    if (list != null && list.isEmpty) {
      borrowMap.remove(memberId);
    }

    history.add(BorrowRecord(
        memberId: memberId,
        bookId: bookId,
        timestamp: DateTime.now(),
        isReturn: true));
}

List<Book> currentBorrowedBooks(String memberId) {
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
title: 'Library Assessment',
theme: ThemeData(primarySwatch: Colors.indigo),
home: const RoleSelectionScreen(),
);
}
}

class RoleSelectionScreen extends StatefulWidget {
const RoleSelectionScreen({super.key});

@override
State<RoleSelectionScreen> createState() => _RoleSelectionScreenState();
}

class _RoleSelectionScreenState extends State<RoleSelectionScreen> {
final Library library = Library();

@override
void initState() {
super.initState();
library.addBook(Book(
id: 'B1',
title: 'Flutter for Beginners',
author: 'A. Dev',
genre: 'Technology'));
library.addBook(Book(
id: 'B2', title: 'Dart Up & Running', author: 'B. Coder', genre: 'Tech'));
library.addBook(Book(
id: 'B3', title: 'Algorithms', author: 'C. Algo', genre: 'CS'));
library.addMember(Member(id: 'M1', name: 'Admin User', role: 'admin'));
library.addMember(Member(id: 'M2', name: 'John Doe', role: 'member'));
}

@override
Widget build(BuildContext context) {
return Scaffold(
appBar: AppBar(title: const Text('Library Assessment')),
body: Padding(
padding: const EdgeInsets.all(16.0),
child: Column(children: [
const Text('Select role to continue:', style: TextStyle(fontSize: 18)),
const SizedBox(height: 20),
ElevatedButton.icon(
icon: const Icon(Icons.admin_panel_settings),
label: const Text('Continue as Admin'),
onPressed: () {
Navigator.push(
context,
MaterialPageRoute(
builder: (_) => AdminDashboard(library: library)));
}),
const SizedBox(height: 12),
ElevatedButton.icon(
icon: const Icon(Icons.person),
label: const Text('Continue as Member'),
onPressed: () {
Navigator.push(
context,
MaterialPageRoute(
builder: (_) => MemberLogin(library: library)));
}),
]),
),
);
}
}

/* ---------- Admin UI ---------- */

class AdminDashboard extends StatelessWidget {
final Library library;
const AdminDashboard({required this.library, super.key});

@override
Widget build(BuildContext context) {
final books = library.books;
final members = library.members;
return Scaffold(
appBar: AppBar(title: const Text('Admin Dashboard')),
body: Column(children: [
Row(children: [
ElevatedButton(
onPressed: () {
Navigator.push(context,
MaterialPageRoute(builder: (_) => AddBookScreen(library: library)))
.then((_) {});
},
child: const Text('Add Book')),
const SizedBox(width: 10),
ElevatedButton(
onPressed: () {
Navigator.push(context,
MaterialPageRoute(builder: (_) => AddMemberScreen(library: library)))
.then((_) {});
},
child: const Text('Add Member')),
]),
Text('Total books: ${books.length}'),
Text('Total members: ${members.length}'),
Text('Total ever issued: ${Library.totalBooksIssued}'),
]),
);
}
}

/* Add Book Screen */
class AddBookScreen extends StatefulWidget {
final Library library;
const AddBookScreen({required this.library, super.key});

@override
State<AddBookScreen> createState() => _AddBookScreenState();
}

class _AddBookScreenState extends State<AddBookScreen> {
final _formKey = GlobalKey<FormState>();
final _titleCtl = TextEditingController();
final _authorCtl = TextEditingController();

void _save() {
if (_formKey.currentState!.validate()) {
final id = 'B${widget.library.books.length + 1}';
final book =
Book.safeCreate(id, title: _titleCtl.text, author: _authorCtl.text);
widget.library.addBook(book);
if (!mounted) return;
ScaffoldMessenger.of(context)
.showSnackBar(const SnackBar(content: Text('Book added')));
Navigator.pop(context);
}
}

@override
Widget build(BuildContext context) {
return Scaffold(
appBar: AppBar(title: const Text('Add Book')),
body: Padding(
padding: const EdgeInsets.all(12.0),
child: Form(
key: _formKey,
child: Column(children: [
TextFormField(
controller: _titleCtl,
decoration: const InputDecoration(labelText: 'Title'),
validator: (v) =>
(v == null || v.trim().isEmpty) ? 'Required' : null),
TextFormField(
controller: _authorCtl,
decoration: const InputDecoration(labelText: 'Author'),
validator: (v) =>
(v == null || v.trim().isEmpty) ? 'Required' : null),
const SizedBox(height: 12),
ElevatedButton(onPressed: _save, child: const Text('Save')),
]),
),
));
}
}

/* Add Member Screen */
class AddMemberScreen extends StatefulWidget {
final Library library;
const AddMemberScreen({required this.library, super.key});

@override
State<AddMemberScreen> createState() => _AddMemberScreenState();
}

class _AddMemberScreenState extends State<AddMemberScreen> {
final _formKey = GlobalKey<FormState>();
final _nameCtl = TextEditingController();
String _role = 'member';

void _save() {
if (_formKey.currentState!.validate()) {
final id = 'M${widget.library.members.length + 1}';
final member = Member(id: id, name: _nameCtl.text, role: _role);
widget.library.addMember(member);
if (!mounted) return;
ScaffoldMessenger.of(context)
.showSnackBar(const SnackBar(content: Text('Member added')));
Navigator.pop(context);
}
}

@override
Widget build(BuildContext context) {
return Scaffold(
appBar: AppBar(title: const Text('Add Member')),
body: Padding(
padding: const EdgeInsets.all(12.0),
child: Form(
key: _formKey,
child: Column(children: [
TextFormField(
controller: _nameCtl,
decoration: const InputDecoration(labelText: 'Name'),
validator: (v) =>
(v == null || v.trim().isEmpty) ? 'Required' : null),
const SizedBox(height: 8),
DropdownButtonFormField<String>(
initialValue: _role, // ✅ fixed
items: const [
DropdownMenuItem(value: 'member', child: Text('Member')),
DropdownMenuItem(value: 'admin', child: Text('Admin')),
],
onChanged: (v) => setState(() => _role = v ?? 'member'),
decoration: const InputDecoration(labelText: 'Role'),
),
const SizedBox(height: 12),
ElevatedButton(onPressed: _save, child: const Text('Save')),
]),
),
));
}
}

/* Member Login */
class MemberLogin extends StatelessWidget {
final Library library;
const MemberLogin({required this.library, super.key});

@override
Widget build(BuildContext context) {
return Scaffold(
appBar: AppBar(title: const Text('Select Member')),
body: DropdownButtonFormField<String>(
initialValue: null,
items: library.members
.map((m) => DropdownMenuItem(value: m.id, child: Text(m.name)))
.toList(),
onChanged: (v) {
if (v != null) {
Navigator.push(
context,
MaterialPageRoute(
builder: (_) =>
MemberDashboard(library: library, memberId: v)));
}
},
));
}
}

/* Member Dashboard */
class MemberDashboard extends StatefulWidget {
final Library library;
final String memberId;
const MemberDashboard(
{required this.library, required this.memberId, super.key});

@override
State<MemberDashboard> createState() => _MemberDashboardState();
}

class _MemberDashboardState extends State<MemberDashboard> {
late Library lib;
late String memberId;

@override
void initState() {
super.initState();
lib = widget.library;
memberId = widget.memberId;
}

Future<void> _borrowBook(Book book) async {
try {
await lib.borrow(memberId, book.id);
if (!mounted) return;
setState(() {});
ScaffoldMessenger.of(context)
.showSnackBar(const SnackBar(content: Text('Book borrowed')));
} catch (e) {
if (!mounted) return;
ScaffoldMessenger.of(context)
.showSnackBar(SnackBar(content: Text('Error: $e')));
}
}

Future<void> _returnBook(Book book) async {
try {
await lib.returnBook(memberId, book.id);
if (!mounted) return;
setState(() {});
ScaffoldMessenger.of(context)
.showSnackBar(const SnackBar(content: Text('Book returned')));
} catch (e) {
if (!mounted) return;
ScaffoldMessenger.of(context)
.showSnackBar(SnackBar(content: Text('Error: $e')));
}
}

@override
Widget build(BuildContext context) {
final borrowed = lib.currentBorrowedBooks(memberId);

    return Scaffold(
      appBar: AppBar(title: const Text('Member Dashboard')),
      body: ListView.builder(
        itemCount: lib.books.length,
        itemBuilder: (c, i) {
          final b = lib.books[i];
          final isBorrowedByMe = borrowed.any((bb) => bb.id == b.id);
          return ListTile(
            title: Text(b.title),
            subtitle: Text('by ${b.author}'),
            trailing: isBorrowedByMe
                ? ElevatedButton(
                    onPressed: () => _returnBook(b),
                    child: const Text('Return'))
                : (!b.isIssued
                    ? ElevatedButton(
                        onPressed: () => _borrowBook(b),
                        child: const Text('Borrow'))
                    : const Text('Issued')),
          );
        },
      ),
    );
}
}
#   l i b r a r y - - - a p p  
 