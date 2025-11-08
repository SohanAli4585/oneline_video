class Video {
  final String videoId;
  final String title;
  final String thumbnailUrl;
  final String publishedAt;

  Video({
    required this.videoId,
    required this.title,
    required this.thumbnailUrl,
    required this.publishedAt,
  });

  // Factory to create Video from JSON
  factory Video.fromJson(Map<String, dynamic> json) {
    return Video(
      videoId: json['id']['videoId'] ?? '',
      title: json['snippet']['title'] ?? '',
      thumbnailUrl: json['snippet']['thumbnails']['high']['url'] ?? '',
      publishedAt: json['snippet']['publishedAt'] ?? '',
    );
  }

  // Optional: safeTitle to limit length
  String get safeTitle {
    if (title.length > 60) {
      return '${title.substring(0, 57)}...';
    } else {
      return title;
    }
  }
}
