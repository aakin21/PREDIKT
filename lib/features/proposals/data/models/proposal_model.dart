class ProposalModel {
  const ProposalModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.status,
    required this.upvoteCount,
    required this.createdAt,
    this.description,
    this.adminNote,
  });

  final String id;
  final String userId;
  final String title;
  final String? description;
  final String status;
  final int upvoteCount;
  final String? adminNote;
  final DateTime createdAt;

  bool get isPending  => status == 'pending';
  bool get isApproved => status == 'approved';
  bool get isRejected => status == 'rejected';

  factory ProposalModel.fromJson(Map<String, dynamic> j) => ProposalModel(
        id:           j['id'] as String,
        userId:       j['user_id'] as String,
        title:        j['title'] as String,
        description:  j['description'] as String?,
        status:       j['status'] as String,
        upvoteCount:  j['upvote_count'] as int,
        adminNote:    j['admin_note'] as String?,
        createdAt:    DateTime.parse(j['created_at'] as String),
      );
}
