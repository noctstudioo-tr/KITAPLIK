
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:pdfrx/pdfrx.dart';

void main() {
  runApp(const KitaplikApp());
}

const Color wine = Color(0xFF1E030A);
const Color cream = Color(0xFFF4EFE7);
const Color muted = Color(0xFFB9AAA9);
const Color panel = Color(0xFF35121D);

class KitaplikApp extends StatelessWidget {
  const KitaplikApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'KİTAPLIK',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: wine,
        colorScheme: ColorScheme.fromSeed(
          seedColor: wine,
          brightness: Brightness.dark,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<PlatformFile> books = [];
  final TextEditingController searchController =
      TextEditingController();

  Future<void> addBook() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );

    if (result == null || result.files.isEmpty) return;

    final file = result.files.single;

    if (file.path == null) return;

    setState(() {
      books.removeWhere((book) => book.path == file.path);
      books.add(file);
    });
  }

  void openBook(PlatformFile book) {
    if (book.path == null) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PdfReaderScreen(
          path: book.path!,
          title: book.name,
        ),
      ),
    );
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = searchController.text.toLowerCase();

    final filteredBooks = books.where((book) {
      return book.name.toLowerCase().contains(query);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: wine,
        title: const Text(
          'KİTAPLIK',
          style: TextStyle(
            color: cream,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
        actions: [
          IconButton(
            onPressed: addBook,
            icon: const Icon(Icons.add, color: cream),
            tooltip: 'PDF kitap ekle',
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Her kitabın bir dünyası var.',
                style: TextStyle(
                  color: cream,
                  fontSize: 28,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 9),
              const Text(
                'Kendi dijital kütüphaneni oluştur.',
                style: TextStyle(color: muted, fontSize: 14),
              ),
              const SizedBox(height: 25),
              TextField(
                controller: searchController,
                onChanged: (_) => setState(() {}),
                style: const TextStyle(color: cream),
                decoration: InputDecoration(
                  hintText: 'Kitaplarında ara...',
                  hintStyle: const TextStyle(color: muted),
                  prefixIcon: const Icon(
                    Icons.search,
                    color: muted,
                  ),
                  filled: true,
                  fillColor: panel,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 30),
              Row(
                children: [
                  const Text(
                    'Kitaplarım',
                    style: TextStyle(
                      color: cream,
                      fontSize: 21,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${filteredBooks.length} kitap',
                    style: const TextStyle(color: muted),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Expanded(
                child: filteredBooks.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.menu_book_outlined,
                              color: muted,
                              size: 58,
                            ),
                            const SizedBox(height: 18),
                            Text(
                              books.isEmpty
                                  ? 'Kütüphanen henüz boş.'
                                  : 'Kitap bulunamadı.',
                              style: const TextStyle(
                                color: cream,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 9),
                            const Text(
                              'PDF kitap ekleyerek okumaya başla.',
                              style: TextStyle(color: muted),
                            ),
                            const SizedBox(height: 20),
                            ElevatedButton.icon(
                              onPressed: addBook,
                              icon: const Icon(Icons.add),
                              label: const Text('Kitap ekle'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: cream,
                                foregroundColor: wine,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        itemCount: filteredBooks.length,
                        itemBuilder: (context, index) {
                          final book = filteredBooks[index];

                          return Card(
                            color: panel,
                            margin: const EdgeInsets.only(bottom: 12),
                            child: ListTile(
                              onTap: () => openBook(book),
                              contentPadding:
                                  const EdgeInsets.all(12),
                              leading: const Icon(
                                Icons.menu_book,
                                color: cream,
                                size: 32,
                              ),
                              title: Text(
                                book.name,
                                style: const TextStyle(
                                  color: cream,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: const Text(
                                'PDF • Okumaya hazır',
                                style: TextStyle(color: muted),
                              ),
                              trailing: const Icon(
                                Icons.arrow_forward_ios,
                                color: muted,
                                size: 15,
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PdfReaderScreen extends StatelessWidget {
  const PdfReaderScreen({
    super.key,
    required this.path,
    required this.title,
  });

  final String path;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          title,
          style: const TextStyle(color: cream, fontSize: 16),
        ),
        backgroundColor: wine,
      ),
      body: PdfViewer.file(File(path)),
    );
  }
}
