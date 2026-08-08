import 'package:equatable/equatable.dart';

class VideoSearchResult extends Equatable {
  const VideoSearchResult({required this.id, required this.title, required this.description, required this.thumbnailUrl});
  final String id;
  final String title;
  final String description;
  final String thumbnailUrl;
  factory VideoSearchResult.fromJson(Map<String, Object?> json) => VideoSearchResult(id: json['videoId'] as String? ?? '', title: json['title'] as String? ?? '', description: json['description'] as String? ?? '', thumbnailUrl: json['thumbnail'] as String? ?? '');
  @override List<Object> get props => [id, title, description, thumbnailUrl];
}
