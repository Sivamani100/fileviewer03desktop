// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pdf_document.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class PDFDocumentAdapter extends TypeAdapter<PDFDocument> {
  @override
  final int typeId = 0;

  @override
  PDFDocument read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PDFDocument(
      id: fields[0] as String,
      name: fields[1] as String,
      filePath: fields[2] as String,
      pages: fields[3] as int? ?? 0,
      dateAdded: fields[4] as DateTime?,
      lastViewedPage: fields[5] as int? ?? 0,
      bookmarkedPages: (fields[6] as List?)?.cast<int>() ?? [],
      thumbnail: fields[7] as String?,
      lastModified: fields[8] as DateTime?,
      fileSize: fields[9] as int? ?? 0,
    );
  }

  @override
  void write(BinaryWriter writer, PDFDocument obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.filePath)
      ..writeByte(3)
      ..write(obj.pages)
      ..writeByte(4)
      ..write(obj.dateAdded)
      ..writeByte(5)
      ..write(obj.lastViewedPage)
      ..writeByte(6)
      ..write(obj.bookmarkedPages)
      ..writeByte(7)
      ..write(obj.thumbnail)
      ..writeByte(8)
      ..write(obj.lastModified)
      ..writeByte(9)
      ..write(obj.fileSize);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PDFDocumentAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
