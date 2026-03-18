import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../auth/providers/auth_provider.dart';
import '../../data/models/comment_model.dart';
import '../../providers/comments_provider.dart';

class CommentsSection extends ConsumerStatefulWidget {
  const CommentsSection({super.key, required this.eventId});
  final String eventId;

  @override
  ConsumerState<CommentsSection> createState() => _CommentsSectionState();
}

class _CommentsSectionState extends ConsumerState<CommentsSection> {
  final _ctrl       = TextEditingController();
  String? _replyTo; // comment id being replied to
  String? _replyUsername;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_ctrl.text.trim().isEmpty) return;
    await ref.read(commentNotifierProvider.notifier).post(
          eventId:  widget.eventId,
          body:     _ctrl.text,
          parentId: _replyTo,
        );
    _ctrl.clear();
    setState(() { _replyTo = null; _replyUsername = null; });
  }

  @override
  Widget build(BuildContext context) {
    final commentsAsync = ref.watch(commentsProvider(widget.eventId));
    final likedIds      = ref.watch(myLikedCommentIdsProvider(widget.eventId)).valueOrNull ?? {};
    final currentUser   = ref.watch(currentUserProvider);
    final isDark        = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Divider(),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Text('Yorumlar', style: AppTextStyles.titleMedium),
        ),
        const SizedBox(height: AppSpacing.sm),

        // Comment list
        commentsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error:   (e, _) => Text('Hata: $e'),
          data: (comments) {
            final topLevel = comments.where((c) => c.parentId == null).toList();
            if (topLevel.isEmpty) {
              return Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Text(
                  'Henüz yorum yok. İlk yorumu yap!',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                  ),
                ),
              );
            }
            return Column(
              children: topLevel.map((c) {
                final replies = comments.where((r) => r.parentId == c.id).toList();
                return _CommentTile(
                  comment: c,
                  replies: replies,
                  likedIds: likedIds,
                  currentUserId: currentUser?.id,
                  onReply: (id, username) => setState(() {
                    _replyTo = id;
                    _replyUsername = username;
                  }),
                );
              }).toList(),
            );
          },
        ),

        // Reply indicator
        if (_replyTo != null)
          Container(
            padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
            color: AppColors.primary50,
            child: Row(children: [
              Expanded(
                child: Text(
                  '@$_replyUsername yanıtlanıyor',
                  style: AppTextStyles.labelSmall.copyWith(color: AppColors.primary600),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, size: 16),
                onPressed: () => setState(() { _replyTo = null; _replyUsername = null; }),
              ),
            ]),
          ),

        // Input
        Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(children: [
            Expanded(
              child: TextField(
                controller: _ctrl,
                maxLength: 280,
                decoration: InputDecoration(
                  hintText: _replyTo != null ? 'Yanıt yaz...' : 'Yorum yaz...',
                  counterText: '',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg, vertical: AppSpacing.md),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            IconButton.filled(
              onPressed: _submit,
              icon: const Icon(Icons.send),
              style: IconButton.styleFrom(backgroundColor: AppColors.primary600),
            ),
          ]),
        ),
      ],
    );
  }
}

class _CommentTile extends ConsumerWidget {
  const _CommentTile({
    required this.comment,
    required this.replies,
    required this.likedIds,
    required this.currentUserId,
    required this.onReply,
  });

  final CommentModel comment;
  final List<CommentModel> replies;
  final Set<String> likedIds;
  final String? currentUserId;
  final void Function(String id, String? username) onReply;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark   = Theme.of(context).brightness == Brightness.dark;
    final isLiked  = likedIds.contains(comment.id);
    final isOwn    = currentUserId == comment.userId;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: AppColors.primary200,
              child: Text(
                (comment.username ?? '?').substring(0, 1).toUpperCase(),
                style: const TextStyle(fontSize: 12, color: AppColors.primary700),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Text(comment.username ?? 'Kullanıcı', style: AppTextStyles.labelLarge),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    _timeAgo(comment.createdAt),
                    style: AppTextStyles.labelSmall.copyWith(
                      color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                    ),
                  ),
                ]),
                const SizedBox(height: 2),
                Text(comment.body, style: AppTextStyles.bodyMedium),
                const SizedBox(height: AppSpacing.sm),
                Row(children: [
                  GestureDetector(
                    onTap: () => ref.read(commentNotifierProvider.notifier)
                        .toggleLike(comment.id, isLiked),
                    child: Row(children: [
                      Icon(
                        isLiked ? Icons.favorite : Icons.favorite_border,
                        size: 14,
                        color: isLiked ? AppColors.danger : AppColors.textSecondaryLight,
                      ),
                      const SizedBox(width: 4),
                      Text('${comment.likeCount}', style: AppTextStyles.labelSmall),
                    ]),
                  ),
                  const SizedBox(width: AppSpacing.lg),
                  GestureDetector(
                    onTap: () => onReply(comment.id, comment.username),
                    child: Text('Yanıtla',
                        style: AppTextStyles.labelSmall.copyWith(color: AppColors.primary600)),
                  ),
                  if (isOwn) ...[
                    const SizedBox(width: AppSpacing.lg),
                    GestureDetector(
                      onTap: () => ref.read(commentNotifierProvider.notifier)
                          .softDelete(comment.id),
                      child: Text('Sil',
                          style: AppTextStyles.labelSmall.copyWith(color: AppColors.danger)),
                    ),
                  ],
                ]),
              ]),
            ),
          ]),

          // Replies (1 level)
          if (replies.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(left: 40, top: AppSpacing.sm),
              child: Column(
                children: replies.map((r) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    CircleAvatar(
                      radius: 12,
                      backgroundColor: AppColors.primary50,
                      child: Text(
                        (r.username ?? '?').substring(0, 1).toUpperCase(),
                        style: const TextStyle(fontSize: 10, color: AppColors.primary600),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(r.username ?? 'Kullanıcı', style: AppTextStyles.labelLarge),
                      Text(r.body, style: AppTextStyles.bodyMedium),
                    ])),
                  ]),
                )).toList(),
              ),
            ),
        ],
      ),
    );
  }

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inDays > 0)    return '${diff.inDays}g';
    if (diff.inHours > 0)   return '${diff.inHours}s';
    if (diff.inMinutes > 0) return '${diff.inMinutes}dk';
    return 'şimdi';
  }
}
