import 'utils.dart';

class ContentItem {
  final String id;
  final String name;
  final String imagePath;
  final String? soundPath;
  final String? videoPath;
  final bool isVideo;
  final int minAge;

  ContentItem({
    required this.id,
    required this.name,
    required this.imagePath,
    this.soundPath,
    this.videoPath,
    this.isVideo = false,
    this.minAge = 1,
  });

  factory ContentItem.fromJson(Map<String, dynamic> json) {
    return ContentItem(
      id: json['id'] as String,
      name: json['name'] as String,
      imagePath: stripResPrefix(json['image'] as String),
      soundPath:
          json['sound'] != null ? stripResPrefix(json['sound'] as String) : null,
      videoPath:
          json['video'] != null ? stripResPrefix(json['video'] as String) : null,
      isVideo: json['is_video'] as bool? ?? false,
      minAge: json['min_age'] as int? ?? 1,
    );
  }

  ContentItem copyWith({
    String? id,
    String? name,
    String? imagePath,
    String? soundPath,
    String? videoPath,
    bool? isVideo,
    int? minAge,
  }) {
    return ContentItem(
      id: id ?? this.id,
      name: name ?? this.name,
      imagePath: imagePath ?? this.imagePath,
      soundPath: soundPath ?? this.soundPath,
      videoPath: videoPath ?? this.videoPath,
      isVideo: isVideo ?? this.isVideo,
      minAge: minAge ?? this.minAge,
    );
  }
}

