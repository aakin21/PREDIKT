class CommentModel {
  const CommentModel({
    required this.id,
    required this.eventId,
    required this.userId,
    required this.body,
    required this.likeCount,
    required this.isDeleted,
    required this.createdAt,
    this.parentId,
    this.username,
  });

  final String id;
  final String eventId;
  final String userId;
  final String? parentId;
  final String body;
  final int likeCount;
  final bool isDeleted;
  final DateTime createdAt;
  final String? username; // joined from users

  factory CommentModel.fromJson(Map<String, dynamic> j) => CommentModel(
        id:        j['id'] as String,
        eventId:   j['event_id'] as String,
        userId:    j['user_id'] as String,
        parentId:  j['parent_id'] as String?,
        body:      j['body'] as String,
        likeCount: j['like_count'] as int,
        isDeleted: j['is_deleted'] as bool,
        createdAt: DateTime.parse(j['created_at'] as String),
        username:  j['users']?['username'] as String?,
      );
}
