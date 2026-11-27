class LibraryBookModel {
  final String id;
  final String title;
  final String? author;
  final String? isbn;
  final String? barcode;
  final String? accessionNumber;
  final String? publisher;
  final String? category;
  final String? edition;
  final String? language;
  final String? rackNumber;
  final String? shelfLocation;
  final String? coverImageUrl;
  final String? description;
  final double price;
  final int totalCopies;
  final int availableCopies;

  const LibraryBookModel({
    required this.id,
    required this.title,
    this.author,
    this.isbn,
    this.barcode,
    this.accessionNumber,
    this.publisher,
    this.category,
    this.edition,
    this.language,
    this.rackNumber,
    this.shelfLocation,
    this.coverImageUrl,
    this.description,
    this.price = 0.0,
    this.totalCopies = 1,
    this.availableCopies = 1,
  });

  bool get isInStock => availableCopies > 0;

  factory LibraryBookModel.fromJson(Map<String, dynamic> json) {
    return LibraryBookModel(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? 'Untitled',
      author: json['author']?.toString(),
      isbn: json['isbn']?.toString(),
      barcode: json['barcode']?.toString(),
      accessionNumber: json['accession_number']?.toString(),
      publisher: json['publisher']?.toString(),
      category: json['category']?.toString() ?? 'General',
      edition: json['edition']?.toString(),
      language: json['language']?.toString() ?? 'English',
      rackNumber: json['rack_number']?.toString(),
      shelfLocation: json['shelf_location']?.toString(),
      coverImageUrl: json['cover_image_url']?.toString(),
      description: json['description']?.toString(),
      price: double.tryParse(json['price']?.toString() ?? '0') ?? 0.0,
      totalCopies: int.tryParse(json['total_copies']?.toString() ?? '1') ?? 1,
      availableCopies: int.tryParse(json['available_copies']?.toString() ?? '1') ?? 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'author': author,
      'isbn': isbn,
      'barcode': barcode,
      'accession_number': accessionNumber,
      'publisher': publisher,
      'category': category,
      'edition': edition,
      'language': language,
      'rack_number': rackNumber,
      'shelf_location': shelfLocation,
      'cover_image_url': coverImageUrl,
      'description': description,
      'price': price,
      'total_copies': totalCopies,
      'available_copies': availableCopies,
    };
  }
}
