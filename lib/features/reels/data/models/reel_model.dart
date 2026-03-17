import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:reel_assignment/features/reels/domain/entities/reel_entity.dart';

class ReelModel {
  const ReelModel({
    required this.id,
    required this.videoUrl,
    required this.username,
    required this.description,
    required this.likes,
    required this.profileImageUrl,
    this.musicName,
  });

  final String id;
  final String videoUrl;
  final String username;
  final String description;
  final int likes;
  final String profileImageUrl;
  final String? musicName;

  factory ReelModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return ReelModel(
      id: doc.id,
      videoUrl: data['video_url'] as String? ?? '',
      username: data['username'] as String? ?? '',
      description: data['description'] as String? ?? '',
      likes: data['likes'] as int? ?? 0,
      profileImageUrl: data['profile_image_url'] as String? ?? '',
      musicName: data['music_name'] as String?,
    );
  }

  ReelEntity toEntity() => ReelEntity(
    id: id,
    videoUrl: videoUrl,
    username: username,
    description: description,
    likes: likes,
    profileImageUrl: profileImageUrl,
    musicName: musicName,
  );
}
