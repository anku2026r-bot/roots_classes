class HomeBannerModel {
  final String id;
  final String title;
  final String subtitle;

  /// The finished artwork, about four times as wide as it is tall. The words
  /// are part of the picture.
  final String? imageUrl;

  const HomeBannerModel({
    required this.id,
    required this.title,
    this.subtitle = '',
    this.imageUrl,
  });

  factory HomeBannerModel.fromJson(Map<String, dynamic> json) {
    final image = (json['image'] ?? json['desktopImage'] ?? '').toString();
    return HomeBannerModel(
      id: (json['_id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      subtitle: (json['subtitle'] ?? '').toString(),
      imageUrl: image.startsWith('http') ? image : null,
    );
  }
}
