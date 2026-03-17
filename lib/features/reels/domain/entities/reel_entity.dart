class ReelEntity {
  const ReelEntity({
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
}
