import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../data/models/proposal_model.dart';
import '../../providers/proposals_provider.dart';

class ProposalsScreen extends ConsumerWidget {
  const ProposalsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final proposalsAsync = ref.watch(proposalsProvider);
    final votedIds       = ref.watch(myVotedProposalIdsProvider).valueOrNull ?? {};

    return Scaffold(
      appBar: AppBar(title: const Text('Öneriler')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showNewProposalSheet(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('Öneri Sun'),
        backgroundColor: AppColors.primary600,
      ),
      body: proposalsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error:   (e, _) => Center(child: Text('Hata: $e')),
        data: (proposals) {
          if (proposals.isEmpty) {
            return const Center(child: Text('Henüz öneri yok'));
          }
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(proposalsProvider),
            child: ListView.builder(
              padding: const EdgeInsets.only(bottom: 80),
              itemCount: proposals.length,
              itemBuilder: (_, i) => _ProposalCard(
                proposal: proposals[i],
                isVoted: votedIds.contains(proposals[i].id),
              ),
            ),
          );
        },
      ),
    );
  }

  void _showNewProposalSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _NewProposalSheet(ref: ref),
    );
  }
}

class _ProposalCard extends ConsumerWidget {
  const _ProposalCard({required this.proposal, required this.isVoted});
  final ProposalModel proposal;
  final bool isVoted;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark     = Theme.of(context).brightness == Brightness.dark;
    final notifier   = ref.read(proposalNotifierProvider.notifier);
    final isLoading  = ref.watch(proposalNotifierProvider).isLoading;

    Color statusColor;
    String statusLabel;
    switch (proposal.status) {
      case 'approved': statusColor = AppColors.success; statusLabel = 'Onaylandı'; break;
      case 'rejected': statusColor = AppColors.danger;  statusLabel = 'Reddedildi'; break;
      default:         statusColor = AppColors.warning;  statusLabel = 'Bekliyor';
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 2),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.12),
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
              child: Text(statusLabel,
                  style: AppTextStyles.labelSmall.copyWith(color: statusColor)),
            ),
            const Spacer(),
            Text(
              '${proposal.upvoteCount} oy',
              style: AppTextStyles.labelSmall.copyWith(
                color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
              ),
            ),
          ]),
          const SizedBox(height: AppSpacing.sm),
          Text(proposal.title, style: AppTextStyles.titleMedium),
          if (proposal.description != null && proposal.description!.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              proposal.description!,
              style: AppTextStyles.bodyMedium.copyWith(
                color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          if (proposal.adminNote != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Admin notu: ${proposal.adminNote}',
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.warning),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          if (proposal.isPending)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: isLoading
                    ? null
                    : () async {
                        try {
                          if (isVoted) {
                            await notifier.unvote(proposal.id);
                          } else {
                            await notifier.vote(proposal.id);
                          }
                          ref.invalidate(myVotedProposalIdsProvider);
                        } catch (e) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(e.toString().replaceAll('Exception: ', '')),
                                  backgroundColor: AppColors.danger),
                            );
                          }
                        }
                      },
                icon: Icon(
                  isVoted ? Icons.thumb_up : Icons.thumb_up_outlined,
                  size: 16,
                  color: isVoted ? AppColors.primary600 : null,
                ),
                label: Text(isVoted ? 'Oyunu Geri Al' : 'Oy Ver'),
              ),
            ),
        ],
      ),
    );
  }
}

class _NewProposalSheet extends StatefulWidget {
  const _NewProposalSheet({required this.ref});
  final WidgetRef ref;

  @override
  State<_NewProposalSheet> createState() => _NewProposalSheetState();
}

class _NewProposalSheetState extends State<_NewProposalSheet> {
  final _titleCtrl = TextEditingController();
  final _descCtrl  = TextEditingController();
  bool _loading    = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_titleCtrl.text.trim().isEmpty) return;
    setState(() => _loading = true);
    try {
      await widget.ref.read(proposalNotifierProvider.notifier).submit(
            title:       _titleCtrl.text,
            description: _descCtrl.text.isEmpty ? null : _descCtrl.text,
          );
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()), backgroundColor: AppColors.danger),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
        ),
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Yeni Öneri', style: AppTextStyles.headlineSmall),
            const SizedBox(height: AppSpacing.xl),
            TextField(
              controller: _titleCtrl,
              decoration: InputDecoration(
                labelText: 'Başlık *',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppSpacing.sm)),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            TextField(
              controller: _descCtrl,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: 'Açıklama (opsiyonel)',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppSpacing.sm)),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            FilledButton(
              onPressed: _loading ? null : _submit,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary600,
                minimumSize: const Size.fromHeight(52),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppSpacing.sm)),
              ),
              child: _loading
                  ? const SizedBox(height: 20, width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Text('Gönder', style: AppTextStyles.labelLarge),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
        ),
      ),
    );
  }
}
