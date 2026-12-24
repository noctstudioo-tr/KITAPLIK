import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:epub_view/epub_view.dart';

void main() => runApp(const KitaplikApp());

const Color wine = Color(0xFF1E030A);
const Color wineLight = Color(0xFF3A111D);
const Color cream = Color(0xFFF4EFE7);
const Color muted = Color(0xFFB9AAA9);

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
          surface: wine,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

class Book {
  const Book(this.title, this.author, this.category,
      this.description, this.color);

  final String title, author, category, description;
  final Color color;
}

const books = <Book>[
  Book('Dönüşüm', 'Franz Kafka', 'Roman',
      'Gregor Samsa’nın sıra dışı hikâyesi.',
      Color(0xFF6B3C43)),
  Book('Kürk Mantolu Madonna', 'Sabahattin Ali', 'Roman',
      'Raif Efendi’nin aşk ve yalnızlık hikâyesi.',
      Color(0xFF8A6754)),
  Book('Simyacı', 'Paulo Coelho', 'Felsefe',
      'Kendi yolunu arayan bir çobanın yolculuğu.',
      Color(0xFF7B6842)),
  Book('1984', 'George Orwell', 'Distopya',
      'Gözetim ve özgürlük üzerine bir distopya.',
      Color(0xFF48545A)),
];

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final controller = TextEditingController();
  String query = '';
  String category = 'Tümü';

  final List<PlatformFile> myBooks = [];

  final categories = const [
    'Tümü', 'Roman', 'Felsefe', 'Distopya'
  ];

  List<Book> get filtered => books.where((book) {
    final q = query.toLowerCase();
    final matches = q.isEmpty ||
        book.title.toLowerCase().contains(q) ||
        book.author.toLowerCase().contains(q) ||
        book.category.toLowerCase().contains(q);

    return matches &&
        (category == 'Tümü' || book.category == category);
  }).toList();

  Future<void> addBook() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'epub'],
    );

    if (result == null || result.files.isEmpty) return;

    final file = result.files.single;

    if (file.path == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Dosya açılamadı.')),
      );
      return;
    }

    setState(() {
      myBooks.removeWhere((item) => item.path == file.path);
      myBooks.add(file);
    });
  }

  void openBook(PlatformFile file) {
    final path = file.path!;
    final extension = file.extension?.toLowerCase();

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => extension == 'pdf'
            ? PdfReaderScreen(path: path, title: file.name)
            : EpubReaderScreen(path: path, title: file.name),
      ),
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: header()),
          SliverToBoxAdapter(child: search()),
          SliverToBoxAdapter(child: intro()),
          SliverToBoxAdapter(child: filters()),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 14),
              child: Row(children: [
                const Text('Kitaplarım',
                    style: TextStyle(
                        color: cream,
                        fontSize: 22,
                        fontWeight: FontWeight.w600)),
                const Spacer(),
                TextButton.icon(
                  onPressed: addBook,
                  icon: const Icon(Icons.add, color: cream),
                  label: const Text('Kitap ekle',
                      style: TextStyle(color: cream)),
                ),
              ]),
            ),
          ),

          if (myBooks.isEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Material(
                  color: wineLight,
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    onTap: addBook,
                    borderRadius: BorderRadius.circular(16),
                    child: const Padding(
                      padding: EdgeInsets.all(22),
                      child: Row(children: [
                        Icon(Icons.add_circle_outline,
                            color: cream, size: 30),
                        SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Kendi kitaplarını ekle',
                                  style: TextStyle(
                                      color: cream,
                                      fontWeight: FontWeight.w600)),
                              SizedBox(height: 5),
                              Text('PDF ve EPUB dosyalarını aç.',
                                  style: TextStyle(
                                      color: muted, fontSize: 12)),
                            ],
                          ),
                        ),
                        Icon(Icons.arrow_forward_ios,
                            color: muted, size: 14),
                      ]),
                    ),
                  ),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              sliver: SliverList.separated(
                itemCount: myBooks.length,
                separatorBuilder: (_, __) =>
                    const SizedBox(height: 10),
                itemBuilder: (_, i) {
                  final file = myBooks[i];
                  return Material(
                    color: wineLight,
                    borderRadius: BorderRadius.circular(15),
                    child: ListTile(
                      onTap: () => openBook(file),
                      leading: Icon(
                        file.extension == 'pdf'
                            ? Icons.picture_as_pdf
                            : Icons.menu_book,
                        color: cream,
                      ),
                      title: Text(file.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: cream)),
                      subtitle: Text(
                        (file.extension ?? '').toUpperCase(),
                        style: const TextStyle(color: muted),
                      ),
                      trailing: const Icon(
                        Icons.arrow_forward_ios,
                        color: muted,
                        size: 14,
                      ),
                    ),
                  );
                },
              ),
            ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 30, 24, 14),
              child: Row(children: [
                const Text('Keşfet',
                    style: TextStyle(
                        color: cream,
                        fontSize: 22,
                        fontWeight: FontWeight.w600)),
                const Spacer(),
                Text('${filtered.length} kitap',
                    style: const TextStyle(color: muted)),
              ]),
            ),
          ),

          SliverPadding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 30),
            sliver: SliverList.separated(
              itemCount: filtered.length,
              separatorBuilder: (_, __) =>
                  const SizedBox(height: 12),
              itemBuilder: (_, i) =>
                  BookTile(book: filtered[i]),
            ),
          ),
        ],
      ),
    ),
  );

  Widget header() => Padding(
    padding: const EdgeInsets.fromLTRB(24, 22, 24, 26),
    child: Row(children: [
      Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: cream,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.menu_book,
            color: wine, size: 21),
      ),
      const SizedBox(width: 11),
      const Text('KİTAPLIK',
          style: TextStyle(
              color: cream,
              fontSize: 17,
              fontWeight: FontWeight.w700,
              letterSpacing: 2.2)),
    ]),
  );

  Widget search() => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 24),
    child: TextField(
      controller: controller,
      onChanged: (v) => setState(() => query = v.trim()),
      style: const TextStyle(color: cream),
      decoration: InputDecoration(
        hintText: 'Kitap, yazar veya konu ara',
        hintStyle: const TextStyle(color: muted),
        prefixIcon: const Icon(Icons.search, color: muted),
        filled: true,
        fillColor: wineLight,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
    ),
  );

  Widget intro() => const Padding(
    padding: EdgeInsets.fromLTRB(24, 34, 24, 8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Her kitabın\nbir dünyası var.',
            style: TextStyle(
                color: cream,
                fontSize: 34,
                height: 1.13,
                fontWeight: FontWeight.w600)),
        SizedBox(height: 12),
        Text('Merak ettiğin dünyayı keşfet.',
            style: TextStyle(color: muted)),
      ],
    ),
  );

  Widget filters() => SizedBox(
    height: 54,
    child: ListView.separated(
      padding: const EdgeInsets.fromLTRB(24, 14, 24, 0),
      scrollDirection: Axis.horizontal,
      itemCount: categories.length,
      separatorBuilder: (_, __) => const SizedBox(width: 8),
      itemBuilder: (_, i) {
        final value = categories[i];
        final selected = value == category;

        return ChoiceChip(
          label: Text(value),
          selected: selected,
          onSelected: (_) => setState(() => category = value),
          backgroundColor: wine,
          selectedColor: cream,
          labelStyle: TextStyle(
              color: selected ? wine : muted, fontSize: 12),
          side: BorderSide(
              color: selected ? cream : const Color(0xFF56313A)),
          showCheckmark: false,
        );
      },
    ),
  );
}

class BookTile extends StatelessWidget {
  const BookTile({super.key, required this.book});
  final Book book;

  @override
  Widget build(BuildContext context) => Material(
    color: wineLight,
    borderRadius: BorderRadius.circular(17),
    child: InkWell(
      borderRadius: BorderRadius.circular(17),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => BookDetailScreen(book: book),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(13),
        child: Row(children: [
          Container(
            width: 66,
            height: 88,
            decoration: BoxDecoration(
              color: book.color,
              borderRadius: BorderRadius.circular(9),
            ),
            child: const Icon(Icons.auto_stories,
                color: cream, size: 27),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(book.category.toUpperCase(),
                    style: const TextStyle(
                        color: muted,
                        fontSize: 9,
                        letterSpacing: 1.4)),
                const SizedBox(height: 6),
                Text(book.title,
                    style: const TextStyle(
                        color: cream,
                        fontSize: 16,
                        fontWeight: FontWeight.w600)),
                const SizedBox(height: 5),
                Text(book.author,
                    style: const TextStyle(
                        color: muted, fontSize: 12)),
              ],
            ),
          ),
          const Icon(Icons.arrow_forward_ios,
              color: muted, size: 14),
        ]),
      ),
    ),
  );
}

class BookDetailScreen extends StatelessWidget {
  const BookDetailScreen({super.key, required this.book});
  final Book book;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      backgroundColor: wine,
      foregroundColor: cream,
      title: const Text('Kitap detayı'),
    ),
    body: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 142,
              height: 190,
              decoration: BoxDecoration(
                color: book.color,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.auto_stories,
                  color: cream, size: 52),
            ),
          ),
          const SizedBox(height: 30),
          Text(book.category.toUpperCase(),
              style: const TextStyle(color: muted)),
          const SizedBox(height: 8),
          Text(book.title,
              style: const TextStyle(
                  color: cream,
                  fontSize: 28,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Text(book.author,
              style: const TextStyle(color: muted)),
          const SizedBox(height: 22),
          const Divider(color: wineLight),
          const SizedBox(height: 16),
          Text(book.description,
              style: const TextStyle(
                  color: cream, height: 1.7)),
        ],
      ),
    ),
  );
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
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      backgroundColor: wine,
      foregroundColor: cream,
      title: Text(title, maxLines: 1,
          overflow: TextOverflow.ellipsis),
    ),
    body: PdfViewer.file(path),
  );
}

class EpubReaderScreen extends StatefulWidget {
  const EpubReaderScreen({
    super.key,
    required this.path,
    required this.title,
  });

  final String path;
  final String title;

  @override
  State<EpubReaderScreen> createState() =>
      _EpubReaderScreenState();
}

class _EpubReaderScreenState extends State<EpubReaderScreen> {
  late final EpubController epubController;

  @override
  void initState() {
    super.initState();
    epubController = EpubController(
      document: EpubDocument.openFile(widget.path),
    );
  }

  @override
  void dispose() {
    epubController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      backgroundColor: wine,
      foregroundColor: cream,
      title: Text(widget.title,
          maxLines: 1, overflow: TextOverflow.ellipsis),
    ),
    body: EpubView(controller: epubController),
  );
}
