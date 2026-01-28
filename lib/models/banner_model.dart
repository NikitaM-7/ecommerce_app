import 'dart:io';

class BannerModel {
  final String id;
  final File imageFile;
  final DateTime createdAt;
  final bool isActive;

  BannerModel({
    required this.id,
    required this.imageFile,
    DateTime? createdAt,
    this.isActive = true,
  }) : createdAt = createdAt ?? DateTime.now();

  /// Copy with (future updates / toggle active)
  BannerModel copyWith({
    String? id,
    File? imageFile,
    DateTime? createdAt,
    bool? isActive,
  }) {
    return BannerModel(
      id: id ?? this.id,
      imageFile: imageFile ?? this.imageFile,
      createdAt: createdAt ?? this.createdAt,
      isActive: isActive ?? this.isActive,
    );
  }
}
