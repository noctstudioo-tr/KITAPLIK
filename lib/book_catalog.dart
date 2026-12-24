
class CatalogBook {
  final String id;
  final String title;
  final String author;
  final String category;
  final String description;
  final String sourceUrl;

  const CatalogBook({
    required this.id,
    required this.title,
    required this.author,
    required this.category,
    required this.description,
    required this.sourceUrl,
  });
}

const List<CatalogBook> bookCatalog = [
  CatalogBook(
    id: 'kasagi',
    title: 'Kaşağı',
    author: 'Ömer Seyfettin',
    category: 'Türk Edebiyatı',
    description: 'Çocukluk, kardeşlik ve vicdan üzerine etkileyici bir hikâye.',
    sourceUrl: 'https://tr.wikisource.org/wiki/Kaşağı',
  ),
  CatalogBook(
    id: 'falaka',
    title: 'Falaka',
    author: 'Ömer Seyfettin',
    category: 'Türk Edebiyatı',
    description: 'Çocukluk anıları ve eski eğitim anlayışı üzerine bir hikâye.',
    sourceUrl: 'https://tr.wikisource.org/wiki/Falaka',
  ),
  CatalogBook(
    id: 'pembe-incili-kaftan',
    title: 'Pembe İncili Kaftan',
    author: 'Ömer Seyfettin',
    category: 'Türk Edebiyatı',
    description: 'Onur, cesaret ve fedakârlık üzerine tarihî bir hikâye.',
    sourceUrl: 'https://tr.wikisource.org/wiki/Pembe_İncili_Kaftan',
  ),
  CatalogBook(
    id: 'forsa',
    title: 'Forsa',
    author: 'Ömer Seyfettin',
    category: 'Türk Edebiyatı',
    description: 'Özgürlük ve umut temasını işleyen bir hikâye.',
    sourceUrl: 'https://tr.wikisource.org/wiki/Forsa',
  ),
  CatalogBook(
    id: 'yuksek-okceler',
    title: 'Yüksek Ökçeler',
    author: 'Ömer Seyfettin',
    category: 'Türk Edebiyatı',
    description: 'İnsanların görünen yüzü ve gerçek karakterleri üzerine.',
    sourceUrl: 'https://tr.wikisource.org/wiki/Yüksek_Ökçeler',
  ),
  CatalogBook(
    id: 'perili-kosk',
    title: 'Perili Köşk',
    author: 'Ömer Seyfettin',
    category: 'Türk Edebiyatı',
    description: 'Gizem ve mizahı bir araya getiren kısa hikâye.',
    sourceUrl: 'https://tr.wikisource.org/wiki/Perili_Köşk',
  ),
  CatalogBook(
    id: 'diyet',
    title: 'Diyet',
    author: 'Ömer Seyfettin',
    category: 'Türk Edebiyatı',
    description: 'Onur, emek ve insanın kendi değerini koruması üzerine.',
    sourceUrl: 'https://tr.wikisource.org/wiki/Diyet',
  ),
  CatalogBook(
    id: 'basini-vermeyen-sehit',
    title: 'Başını Vermeyen Şehit',
    author: 'Ömer Seyfettin',
    category: 'Türk Edebiyatı',
    description: 'Cesaret ve inanç temalarını işleyen tarihî hikâye.',
    sourceUrl: 'https://tr.wikisource.org/wiki/Başını_Vermeyen_Şehit',
  ),
];
