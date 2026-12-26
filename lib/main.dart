
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pdfx/pdfx.dart';
import 'package:epub_view/epub_view.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'book_catalog.dart';
const String supabaseProjectUrl =
        'https://vsqtsqufhiscfemrpfill.supabase.co';
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: supabaseProjectUrl,
    anonKey: 'sb_publishable_c8bHYoxmqwMIMJwRckLoBg_b-llS7ez',
  );

  runApp(const KitaplikApp());
}

const Color wine = Color(0xFF1E030A);
const Color cream = Color(0xFFF4EED7);
const Color muted = Color(0xFFB9AAA9);
const Color panel = Color(0xFF35121D);

class BookFile {
  final String name;
  final String path;

  const BookFile({required this.name, required this.path});

  Map<String, dynamic> toJson() => {
        'name': name,
        'path': path,
      };

  factory BookFile.fromJson(Map<String, dynamic> json) {
    return BookFile(
      name: json['name'] as String,
      path: json['path'] as String,
    );
  }

  bool get isEpub => name.toLowerCase().endsWith('.epub');
}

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
  final List<BookFile> books = [];
  final TextEditingController searchController = TextEditingController();

  int selectedTab = 0;
  bool isLoading = true;
  bool isPicking = false;
  Future<void> testSupabaseConnection() async {
  try {
    final result = await Supabase.instance.client
        .from('books')
        .select('id')
        .limit(1);

    if (!mounted) return;

    showMessage(
      'Supabase bağlantısı başarılı! ${result.length} kitap bulundu.',
    );
  } catch (e) {
    if (!mounted) return;

    showMessage('Ayarlı adres: $supabaseProjectUrl | Hata: $e');
  }
  }
  void initState() {
  super.initState();
  loadBooks();

  WidgetsBinding.instance.addPostFrameCallback((_) {
    testSupabaseConnection();
  });
  }

  Future<Directory> getBooksDirectory() async {
    final appDirectory = await getApplicationDocumentsDirectory();
    final directory = Directory('${appDirectory.path}/books');

    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }

    return directory;
  }

  Future<void> loadBooks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedBooks = prefs.getString('saved_books');

      if (savedBooks != null) {
        final List<dynamic> decoded = jsonDecode(savedBooks);

        final loadedBooks = decoded
            .map((item) => BookFile.fromJson(
                  Map<String, dynamic>.from(item),
                ))
            .where((book) => File(book.path).existsSync())
            .toList();

        if (!mounted) return;

        setState(() {
          books
            ..clear()
            ..addAll(loadedBooks);
        });

        await saveBooks();
      }
    } catch (e) {
      showMessage('Kitaplar yüklenirken bir sorun oluştu.');
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  Future<void> saveBooks() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      'saved_books',
      jsonEncode(books.map((book) => book.toJson()).toList()),
    );
  }

  Future<void> addBook() async {
    if (isPicking) return;

    setState(() => isPicking = true);

    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'epub'],
      );

      if (files.isEmpty) return;

      final selectedFile = files.first;

      if (selectedFile.path == null) {
        showMessage('Dosya okunamadı.');
        return;
      }

      final source = File(selectedFile.path!);

      if (!await source.exists()) {
        showMessage('Seçilen dosya bulunamadı.');
        return;
      }

      final directory = await getBooksDirectory();

      final safeName = selectedFile.name.replaceAll(
        RegExp(r'[^a-zA-Z0-9._-]'),
        '_',
      );

      final fileName =
          '${DateTime.now().microsecondsSinceEpoch}_$safeName';

      final destination = '${directory.path}/$fileName';

      await source.copy(destination);

      final newBook = BookFile(
        name: selectedFile.name,
        path: destination,
      );

      if (!mounted) return;

      setState(() {
        books.add(newBook);
      });

      await saveBooks();
      showMessage('Kitap kütüphanene eklendi.');
    } catch (e) {
      showMessage('Kitap eklenemedi: $e');
    } finally {
      if (mounted) {
        setState(() => isPicking = false);
      }
    }
  }

  List<BookFile> get filteredBooks {
    final query = searchController.text.toLowerCase().trim();

    if (query.isEmpty) return books;

    return books.where((book) {
      return book.name.toLowerCase().contains(query);
    }).toList();
  }

  List<CatalogBook> get filteredCatalog {
    final query = searchController.text.toLowerCase().trim();

    if (query.isEmpty) return bookCatalog;

    return bookCatalog.where((book) {
      return book.title.toLowerCase().contains(query) ||
          book.author.toLowerCase().contains(query) ||
          book.category.toLowerCase().contains(query);
    }).toList();
  }

  void openBook(BookFile book) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => book.isEpub
            ? EpubReaderScreen(
                path: book.path,
                title: book.name,
              )
            : PdfReaderScreen(
                path: book.path,
                title: book.name,
              ),
      ),
    );
  }

  void openCatalogBook(CatalogBook book) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CatalogDetailScreen(book: book),
      ),
    );
  }

  Future<void> deleteBook(BookFile book) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: panel,
        title: const Text(
          'Kitabı sil?',
          style: TextStyle(color: cream),
        ),
        content: const Text(
          'Bu kitap kütüphanenden ve uygulama depolamasından silinecek.',
          style: TextStyle(color: muted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Vazgeç'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Sil',
              style: TextStyle(color: cream),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      final file = File(book.path);

      if (await file.exists()) {
        await file.delete();
      }

      if (!mounted) return;

      setState(() {
        books.removeWhere((item) => item.path == book.path);
      });

      await saveBooks();
      showMessage('Kitap silindi.');
    } catch (e) {
      showMessage('Kitap silinemedi.');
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

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    selectedTab == 0
                        ? 'Yeni dünyalar keşfet.'
                        : 'Kendi kütüphanen.',
                    style: const TextStyle(
                      color: cream,
                      fontSize: 26,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    selectedTab == 0
                        ? 'Okumak için yeni bir kitap seç.'
                        : 'Kitaplarını ekle, okumaya devam et.',
                    style: const TextStyle(
                      color: muted,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: searchController,
                    style: const TextStyle(color: cream),
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: selectedTab == 0
                          ? 'Kitap, yazar veya kategori ara...'
                          : 'Kitaplarında ara...',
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
                ],
              ),
            ),
            Expanded(
              child: selectedTab == 0
                  ? buildDiscover()
                  : buildMyLibrary(),
            ),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: panel,
        indicatorColor: cream.withValues(alpha: 0.15),
        selectedIndex: selectedTab,
        onDestinationSelected: (index) {
          setState(() {
            selectedTab = index;
            searchController.clear();
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore),
            label: 'Keşfet',
          ),
          NavigationDestination(
            icon: Icon(Icons.library_books_outlined),
            selectedIcon: Icon(Icons.library_books),
            label: 'Kitaplığım',
          ),
        ],
      ),
    );
  }

  Widget buildDiscover() {
    final catalog = filteredCatalog;

    if (catalog.isEmpty) {
      return const Center(
        child: Text(
          'Aradığın kitap bulunamadı.',
          style: TextStyle(color: cream),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 4, 4, 16),
          child: Row(
            children: [
              const Text(
                'Türk Edebiyatı',
                style: TextStyle(
                  color: cream,
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Text(
                '${catalog.length} eser',
                style: const TextStyle(color: muted),
              ),
            ],
          ),
        ),
        ...catalog.map(
          (book) => Card(
            color: panel,
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              onTap: () => openCatalogBook(book),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 10,
              ),
              leading: Container(
                width: 48,
                height: 62,
                decoration: BoxDecoration(
                  color: wine,
                  borderRadius: BorderRadius.circular(7),
                  border: Border.all(
                    color: cream.withValues(alpha: 0.25),
                  ),
                ),
                child: const Icon(
                  Icons.menu_book_rounded,
                  color: cream,
                  size: 26,
                ),
              ),
              title: Text(
                book.title,
                style: const TextStyle(
                  color: cream,
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 5),
                child: Text(
                  '${book.author} · ${book.category}',
                  style: const TextStyle(
                    color: muted,
                    fontSize: 12,
                  ),
                ),
              ),
              trailing: const Icon(
                Icons.chevron_right,
                color: muted,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget buildMyLibrary() {
    final visibleBooks = filteredBooks;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
          child: SizedBox(
            width: double.infinity,
            height: 50,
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
                isPicking ? 'Dosya ekleniyor...' : 'Kitap ekle',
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
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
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
          child: isLoading
              ? const Center(
                  child: CircularProgressIndicator(color: cream),
                )
              : visibleBooks.isEmpty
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
                              'Okumak istediğin PDF veya EPUB kitabı ekleyebilirsin.',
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
                            leading: Icon(
                              book.isEpub
                                  ? Icons.menu_book_rounded
                                  : Icons.picture_as_pdf,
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
                            subtitle: Text(
                              '${book.isEpub ? 'EPUB' : 'PDF'} · Okumak için dokun',
                              style: const TextStyle(color: muted),
                            ),
                            trailing: IconButton(
                              icon: const Icon(
                                Icons.delete_outline,
                                color: muted,
                              ),
                              onPressed: () => deleteBook(book),
                            ),
                          ),
                        );
                      },
                    ),
        ),
      ],
    );
  }
}

class CatalogDetailScreen extends StatelessWidget {
  final CatalogBook book;

  const CatalogDetailScreen({
    super.key,
    required this.book,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: wine,
      appBar: AppBar(
        backgroundColor: wine,
        foregroundColor: cream,
        title: const Text('Kitap detayları'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 24),
            Container(
              width: 110,
              height: 150,
              decoration: BoxDecoration(
                color: panel,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: cream.withValues(alpha: 0.25),
                ),
              ),
              child: const Icon(
                Icons.menu_book_rounded,
                color: cream,
                size: 55,
              ),
            ),
            const SizedBox(height: 28),
            Text(
              book.title,
              style: const TextStyle(
                color: cream,
                fontSize: 27,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              book.author,
              style: const TextStyle(
                color: muted,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 7,
              ),
              decoration: BoxDecoration(
                color: panel,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                book.category,
                style: const TextStyle(color: cream),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              book.description,
              style: const TextStyle(
                color: cream,
                fontSize: 15,
                height: 1.6,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Kitap metni bir sonraki aşamada uygulama okuyucusuna eklenecek.',
              style: TextStyle(
                color: muted,
                fontSize: 13,
                height: 1.5,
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
      body: PdfViewPinch(controller: pdfController),
    );
  }
}

class EpubReaderScreen extends StatefulWidget {
  final String path;
  final String title;

  const EpubReaderScreen({
    super.key,
    required this.path,
    required this.title,
  });

  @override
  State<EpubReaderScreen> createState() => _EpubReaderScreenState();
}

class _EpubReaderScreenState extends State<EpubReaderScreen> {
  late final EpubController epubController;

  @override
  void initState() {
    super.initState();
    epubController = EpubController(
      document: EpubDocument.openFile(File(widget.path)),
    );
  }

  @override
  void dispose() {
    epubController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cream,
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
      drawer: Drawer(
        backgroundColor: panel,
        child: SafeArea(
          child: EpubViewTableOfContents(
            controller: epubController,
          ),
        ),
      ),
      body: SafeArea(
        child: EpubView(
          controller: epubController,
          onDocumentLoaded: (_) {
            if (!mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('EPUB yüklendi')),
            );
          },
          onDocumentError: (error) {
            if (!mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('EPUB açılamadı: $error'),
                backgroundColor: panel,
              ),
            );
          },
        ),
      ),
    );
  }
}
