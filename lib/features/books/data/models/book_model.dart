// JSON model for Google Books API volume items.

import 'package:json_annotation/json_annotation.dart';
import 'package:bookbuddy/features/books/domain/entities/book.dart';

part 'book_model.g.dart';

@JsonSerializable()
class BookModel {
  final String id;
  @JsonKey(name: 'volumeInfo')
  final VolumeInfoModel volumeInfo;

  const BookModel({required this.id, required this.volumeInfo});

  factory BookModel.fromJson(Map<String, dynamic> json) =>
      _$BookModelFromJson(json);

  Map<String, dynamic> toJson() => _$BookModelToJson(this);

  Book toEntity() {
    return Book(
      id: id,
      title: volumeInfo.title,
      authors: volumeInfo.authors ?? ['Unknown Author'],
      description: volumeInfo.description,
      thumbnail: volumeInfo.imageLinks?.thumbnail,
      publishedDate: volumeInfo.publishedDate,
    );
  }

  factory BookModel.fromEntity(Book book) {
    return BookModel(
      id: book.id,
      volumeInfo: VolumeInfoModel(
        title: book.title,
        authors: book.authors,
        description: book.description,
        publishedDate: book.publishedDate,
        imageLinks: book.thumbnail != null
            ? ImageLinksModel(thumbnail: book.thumbnail)
            : null,
      ),
    );
  }
}

@JsonSerializable()
class VolumeInfoModel {
  final String title;
  final List<String>? authors;
  final String? description;
  final String? publishedDate;
  final ImageLinksModel? imageLinks;

  const VolumeInfoModel({
    required this.title,
    this.authors,
    this.description,
    this.publishedDate,
    this.imageLinks,
  });

  factory VolumeInfoModel.fromJson(Map<String, dynamic> json) =>
      _$VolumeInfoModelFromJson(json);

  Map<String, dynamic> toJson() => _$VolumeInfoModelToJson(this);
}

@JsonSerializable()
class ImageLinksModel {
  final String? thumbnail;

  const ImageLinksModel({this.thumbnail});

  factory ImageLinksModel.fromJson(Map<String, dynamic> json) =>
      _$ImageLinksModelFromJson(json);

  Map<String, dynamic> toJson() => _$ImageLinksModelToJson(this);
}
