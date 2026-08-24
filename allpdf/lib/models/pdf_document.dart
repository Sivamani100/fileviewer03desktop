import 'package:hive/hive.dart';

part 'pdf_document.g.dart';

@HiveType(typeId: 0)
class PDFDocument extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String filePath;

  @HiveField(3)
  int pages;

  @HiveField(4)
  DateTime dateAdded;

  @HiveField(5)
  int lastViewedPage;

  @HiveField(6)
  List<int> bookmarkedPages = [];

  @HiveField(7)
  String? thumbnail;

  @HiveField(8)
  DateTime? lastModified;

  @HiveField(9)
  int fileSize;

  PDFDocument({
    required this.id,
    required this.name,
    required this.filePath,
    this.pages = 0,
    DateTime? dateAdded,
    this.lastViewedPage = 0,
    List<int>? bookmarkedPages,
    this.thumbnail,
    this.lastModified,
    this.fileSize = 0,
  })  : bookmarkedPages = bookmarkedPages ?? [],
        dateAdded = dateAdded ?? DateTime.now();

  bool isBookmarked(int pageNumber) => bookmarkedPages.contains(pageNumber);

  void toggleBookmark(int pageNumber) {
    if (bookmarkedPages.contains(pageNumber)) {
      bookmarkedPages.remove(pageNumber);
    } else {
      bookmarkedPages.add(pageNumber);
    }
    save();
  }

  @override
  String toString() => 'PDFDocument(id: $id, name: $name, pages: $pages)';
}
