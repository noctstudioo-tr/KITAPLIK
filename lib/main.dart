
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:pdfx/pdfx.dart';

void main() {
  runApp(const KitaplikApp());
}

const Color wine = Color(0xFF1E030A);
const Color cream = Color(0xFFF4EED7);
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
  final TextEditingController searchController = TextEditingController();

  bool isPicking = false;

  List<PlatformFile> get filteredBooks {
    final query = searchController.text.toLowerCase().trim();

    if (query.isEmpty) return books;

    return books.where((book) {
      return book.name.toLowerCase().contains(query);
    }).toList();
  }

  Future<void> addBook() async {
    if (isPicking) return;

    setState(() => isPicking = true);

    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
        allowMultiple: false,
      );

      if (files.isEmpty) return;

      final file = files.first;

      if (file.path == null) {
        showMessage('Dosya yolu okunamadı.');
        return;
      }

      if (!mounted) return;

      setState(() {
        books.removeWhere((book) => book.path == file.path);
        books.add(file);
      });

      showMessage('Kitap eklendi.');
    } catch (e) {
      showMessage('Dosya açılamadı: $e');
    } finally {
      if (mounted) {
        setState(() => isPicking = false);
      }
    }
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: panel,
      ),
    );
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
    final visibleBooks = filteredBooks;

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
        centerTitle: false,
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Kendi kütüphanen.',
                    style: TextStyle(
                      color: cream,
                      fontSize: 27,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 7),
                  const Text(
                    'Kitaplarını ekle, istediğin yerde okumaya devam et.',
                    style: TextStyle(color: muted, fontSize: 13),
                  ),
                  const SizedBox(height: 24),
                  TextField(
                    controller: searchController,
                    style: const TextStyle(color: cream),
                    onChanged: (_) => setState(() {}),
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
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton.icon(
                      onPressed: isPicking ? null : addBook,
                      icon: isPicking
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: wine,
                              ),
                            )
                          : const Icon(Icons.add),
                      label: Text(
                        isPicking ? 'Dosya seçiliyor...' : 'PDF kitap ekle',
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: cream,
                        foregroundColor: wine,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
              child: Row(
                children: [
                  const Text(
                    'Kitaplarım',
                    style: TextStyle(
                      color: cream,
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${books.length} kitap',
                    style: const TextStyle(color: muted),
                  ),
                ],
              ),
            ),
            Expanded(
              child: visibleBooks.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(30),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.menu_book_rounded,
                              size: 54,
                              color: cream.withValues(alpha: 0.55),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              books.isEmpty
                                  ? 'Kütüphanen henüz boş.'
                                  : 'Aradığın kitap bulunamadı.',
                              style: const TextStyle(
                                color: cream,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Okumak istediğin PDF kitabı ekleyebilirsin.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: muted),
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                      itemCount: visibleBooks.length,
                      itemBuilder: (context, index) {
                        final book = visibleBooks[index];

                        return Card(
                          color: panel,
                          margin: const EdgeInsets.only(bottom: 10),
                          child: ListTile(
                            onTap: () => openBook(book),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            leading: const Icon(
                              Icons.picture_as_pdf,
                              color: cream,
                              size: 32,
                            ),
                            title: Text(
                              book.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: cream,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: const Text(
                              'PDF · Okumak için dokun',
                              style: TextStyle(color: muted),
                            ),
                            trailing: const Icon(
                              Icons.arrow_forward_ios,
                              color: muted,
                              size: 16,
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class PdfReaderScreen extends StatefulWidget {
  final String path;
  final String title;

  const PdfReaderScreen({
    super.key,
    required this.path,
    required this.title,
  });

  @override
  State<PdfReaderScreen> createState() => _PdfReaderScreenState();
}

class _PdfReaderScreenState extends State<PdfReaderScreen> {
  late final PdfControllerPinch pdfController;

  @override
  void initState() {
    super.initState();

    pdfController = PdfControllerPinch(
      document: PdfDocument.openFile(widget.path),
    );
  }

  @override
  void dispose() {
    pdfController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: wine,
        foregroundColor: cream,
        title: Text(
          widget.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 16),
        ),
      ),
      body: PdfViewPinch(
        controller: pdfController,
      ),
    );
  }
}
