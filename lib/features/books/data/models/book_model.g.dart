// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'book_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BookModel _$BookModelFromJson(Map<String, dynamic> json) => BookModel(
      id: json['id'] as String,
      volumeInfo:
          VolumeInfoModel.fromJson(json['volumeInfo'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$BookModelToJson(BookModel instance) => <String, dynamic>{
      'id': instance.id,
      'volumeInfo': instance.volumeInfo,
    };

VolumeInfoModel _$VolumeInfoModelFromJson(Map<String, dynamic> json) =>
    VolumeInfoModel(
      title: json['title'] as String,
      authors:
          (json['authors'] as List<dynamic>?)?.map((e) => e as String).toList(),
      description: json['description'] as String?,
      publishedDate: json['publishedDate'] as String?,
      imageLinks: json['imageLinks'] == null
          ? null
          : ImageLinksModel.fromJson(
              json['imageLinks'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$VolumeInfoModelToJson(VolumeInfoModel instance) =>
    <String, dynamic>{
      'title': instance.title,
      'authors': instance.authors,
      'description': instance.description,
      'publishedDate': instance.publishedDate,
      'imageLinks': instance.imageLinks,
    };

ImageLinksModel _$ImageLinksModelFromJson(Map<String, dynamic> json) =>
    ImageLinksModel(
      thumbnail: json['thumbnail'] as String?,
    );

Map<String, dynamic> _$ImageLinksModelToJson(ImageLinksModel instance) =>
    <String, dynamic>{
      'thumbnail': instance.thumbnail,
    };
