import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../providers/admin_provider.dart';

class AdminScreen extends ConsumerStatefulWidget {
  const AdminScreen({super.key});

  @override
  ConsumerState<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends ConsumerState<AdminScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tab;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Paneli'),
        bottom: TabBar(
          controller: _tab,
          tabs: const [
            Tab(text: 'Eventler'),
            Tab(text: 'Öneriler'),
            Tab(text: 'Raporlar'),
          ],
          labelColor: AppColors.primary600,
          indicatorColor: AppColors.primary600,
        ),
      ),
      floatingActionButton: AnimatedBuilder(
        animation: _tab,
        builder: (_, __) => _tab.index == 0
            ? FloatingActionButton.extended(
                onPressed: () => _showCreateEventSheet(context),
                icon: const Icon(Icons.add),
                label: const Text('Yeni Event'),
                backgroundColor: AppColors.primary600,
              )
            : const SizedBox.shrink(),
      ),
      body: TabBarView(
        controller: _tab,
        children: const [
          _EventsTab(),
          _ProposalsTab(),
          _ReportsTab(),
        ],
      ),
    );
  }

  void _showCreateEventSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _CreateEventSheet(ref: ref),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// EVENTS TAB
// ─────────────────────────────────────────────────────────────────────────────
class _EventsTab extends ConsumerWidget {
  const _EventsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final eventsAsync = ref.watch(allEventsAdminProvider);
    final isLoading   = ref.watch(adminProvider).isLoading;

    return eventsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error:   (e, _) => Center(child: Text('Hata: $e')),
      data: (events) => ListView.builder(
        padding: const EdgeInsets.all(AppSpacing.lg),
        itemCount: events.length,
        itemBuilder: (_, i) {
          final e      = events[i];
          final status = e['status'] as String;
          final statusColor = {
            'open':      AppColors.success,
            'closed':    AppColors.warning,
            'resolved':  AppColors.primary600,
            'cancelled': AppColors.danger,
          }[status] ?? AppColors.textSecondaryLight;

          return Card(
            margin: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Expanded(
                      child: Text(e['title'] as String,
                          style: AppTextStyles.titleMedium,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(AppRadius.full),
                      ),
                      child: Text(status,
                          style: AppTextStyles.labelSmall.copyWith(color: statusColor)),
                    ),
                  ]),
                  const SizedBox(height: AppSpacing.md),
                  if (status == 'closed')
                    Row(children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: isLoading ? null : () =>
                              _resolveDialog(context, ref, e['id'] as String, 'yes'),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: AppColors.success),
                          ),
                          child: const Text('EVET', style: TextStyle(color: AppColors.success)),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: isLoading ? null : () =>
                              _resolveDialog(context, ref, e['id'] as String, 'no'),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: AppColors.danger),
                          ),
                          child: const Text('HAYIR', style: TextStyle(color: AppColors.danger)),
                        ),
                      ),
                    ]),
                  if (status == 'open' || status == 'closed')
                    TextButton.icon(
                      onPressed: isLoading ? null : () =>
                          _cancelDialog(context, ref, e['id'] as String),
                      icon: const Icon(Icons.cancel_outlined, color: AppColors.danger, size: 16),
                      label: const Text('İptal Et',
                          style: TextStyle(color: AppColors.danger)),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _resolveDialog(
      BuildContext context, WidgetRef ref, String id, String outcome) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Sonucu Onayla'),
        content: Text('Sonuç: ${outcome == "yes" ? "EVET" : "HAYIR"} olarak kaydedilsin mi?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('İptal')),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.primary600),
            child: const Text('Onayla'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      final ok = await ref.read(adminProvider.notifier).resolveEvent(id, outcome);
      if (!context.mounted) return;
      _showFeedback(context, ok, 'Event çözümlendi', ref.read(adminProvider).error);
    }
  }

  Future<void> _cancelDialog(
      BuildContext context, WidgetRef ref, String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Emin misin?'),
        content: const Text('Event iptal edilecek ve tüm bahisler iade edilecek.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Geri')),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            child: const Text('İptal Et'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      final ok = await ref.read(adminProvider.notifier).cancelEvent(id);
      if (!context.mounted) return;
      _showFeedback(context, ok, 'Event iptal edildi', ref.read(adminProvider).error);
    }
  }

  void _showFeedback(BuildContext ctx, bool ok, String successMsg, String? error) {
    ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
      content: Text(ok ? successMsg : (error ?? 'Hata')),
      backgroundColor: ok ? AppColors.success : AppColors.danger,
    ));
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// PROPOSALS TAB
// ─────────────────────────────────────────────────────────────────────────────
class _ProposalsTab extends ConsumerWidget {
  const _ProposalsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final proposalsAsync = ref.watch(pendingProposalsProvider);
    final isLoading      = ref.watch(adminProvider).isLoading;

    return proposalsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error:   (e, _) => Center(child: Text('Hata: $e')),
      data: (proposals) {
        if (proposals.isEmpty) {
          return const Center(child: Text('Bekleyen öneri yok'));
        }
        return ListView.builder(
          padding: const EdgeInsets.all(AppSpacing.lg),
          itemCount: proposals.length,
          itemBuilder: (_, i) {
            final p = proposals[i];
            return Card(
              margin: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Expanded(child: Text(p.title, style: AppTextStyles.titleMedium)),
                      Row(children: [
                        const Icon(Icons.thumb_up, size: 14, color: AppColors.primary600),
                        const SizedBox(width: 4),
                        Text('${p.upvoteCount}', style: AppTextStyles.labelSmall),
                      ]),
                    ]),
                    if (p.description != null) ...[
                      const SizedBox(height: AppSpacing.sm),
                      Text(p.description!, style: AppTextStyles.bodyMedium,
                          maxLines: 3, overflow: TextOverflow.ellipsis),
                    ],
                    const SizedBox(height: AppSpacing.md),
                    Row(children: [
                      Expanded(
                        child: FilledButton(
                          onPressed: isLoading ? null : () async {
                            final ok = await ref.read(adminProvider.notifier).approveProposal(p.id);
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                              content: Text(ok ? 'Onaylandı! +100 coin gönderildi' : (ref.read(adminProvider).error ?? 'Hata')),
                              backgroundColor: ok ? AppColors.success : AppColors.danger,
                            ));
                          },
                          style: FilledButton.styleFrom(backgroundColor: AppColors.success),
                          child: const Text('Onayla'),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: isLoading ? null : () => _rejectDialog(context, ref, p.id),
                          style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: AppColors.danger)),
                          child: const Text('Reddet',
                              style: TextStyle(color: AppColors.danger)),
                        ),
                      ),
                    ]),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _rejectDialog(BuildContext context, WidgetRef ref, String id) async {
    final noteCtrl = TextEditingController();
    final confirm  = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Reddet'),
        content: TextField(
          controller: noteCtrl,
          decoration: const InputDecoration(labelText: 'Admin notu (opsiyonel)'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('İptal')),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            child: const Text('Reddet'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      final ok = await ref.read(adminProvider.notifier)
          .rejectProposal(id, note: noteCtrl.text.isEmpty ? null : noteCtrl.text);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(ok ? 'Reddedildi' : (ref.read(adminProvider).error ?? 'Hata')),
        backgroundColor: ok ? AppColors.warning : AppColors.danger,
      ));
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// REPORTS TAB
// ─────────────────────────────────────────────────────────────────────────────
class _ReportsTab extends ConsumerWidget {
  const _ReportsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reportsAsync = ref.watch(unreviewedReportsProvider);
    final isLoading    = ref.watch(adminProvider).isLoading;

    return reportsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error:   (e, _) => Center(child: Text('Hata: $e')),
      data: (reports) {
        if (reports.isEmpty) {
          return const Center(child: Text('İncelenmemiş rapor yok'));
        }
        return ListView.builder(
          padding: const EdgeInsets.all(AppSpacing.lg),
          itemCount: reports.length,
          itemBuilder: (_, i) {
            final r = reports[i];
            return Card(
              margin: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: ListTile(
                leading: const Icon(Icons.flag_outlined, color: AppColors.danger),
                title: Text(
                  '${r['target_type']} — ${(r['target_id'] as String).substring(0, 8)}...',
                  style: AppTextStyles.titleMedium,
                ),
                subtitle: Text(r['reason'] as String? ?? 'Sebep belirtilmemiş',
                    style: AppTextStyles.bodyMedium),
                trailing: IconButton(
                  icon: const Icon(Icons.check_circle_outline, color: AppColors.success),
                  onPressed: isLoading ? null : () async {
                    final ok = await ref.read(adminProvider.notifier)
                        .markReportReviewed(r['id'] as String);
                    if (!context.mounted) return;
                    if (ok) ref.invalidate(unreviewedReportsProvider);
                  },
                ),
              ),
            );
          },
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// CREATE EVENT SHEET
// ─────────────────────────────────────────────────────────────────────────────
class _CreateEventSheet extends StatefulWidget {
  const _CreateEventSheet({required this.ref});
  final WidgetRef ref;

  @override
  State<_CreateEventSheet> createState() => _CreateEventSheetState();
}

class _CreateEventSheetState extends State<_CreateEventSheet> {
  final _titleCtrl = TextEditingController();
  final _descCtrl  = TextEditingController();
  String _category = 'other';
  DateTime _closesAt = DateTime.now().add(const Duration(days: 7));
  bool _loading = false;

  static const _categories = [
    ('sports',        'Spor'),
    ('politics',      'Siyaset'),
    ('entertainment', 'Eğlence'),
    ('technology',    'Teknoloji'),
    ('finance',       'Finans'),
    ('other',         'Diğer'),
  ];

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_titleCtrl.text.trim().isEmpty) return;
    setState(() => _loading = true);
    final ok = await widget.ref.read(adminProvider.notifier).createEvent(
          title:       _titleCtrl.text,
          description: _descCtrl.text,
          category:    _category,
          closesAt:    _closesAt,
        );
    if (!mounted) return;
    setState(() => _loading = false);
    if (ok) {
      Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(widget.ref.read(adminProvider).error ?? 'Hata'),
        backgroundColor: AppColors.danger,
      ));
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
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Yeni Event Oluştur', style: AppTextStyles.headlineSmall),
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
                  labelText: 'Açıklama',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppSpacing.sm)),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              DropdownButtonFormField<String>(
                value: _category,
                decoration: InputDecoration(
                  labelText: 'Kategori',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppSpacing.sm)),
                ),
                items: _categories.map((c) => DropdownMenuItem(
                  value: c.$1,
                  child: Text(c.$2),
                )).toList(),
                onChanged: (v) => setState(() => _category = v!),
              ),
              const SizedBox(height: AppSpacing.lg),

              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Kapanış tarihi'),
                subtitle: Text(
                  '${_closesAt.day}.${_closesAt.month}.${_closesAt.year} '
                  '${_closesAt.hour.toString().padLeft(2, "0")}:'
                  '${_closesAt.minute.toString().padLeft(2, "0")}',
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.edit_calendar),
                  onPressed: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: _closesAt,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (date == null || !mounted) return;
                    final time = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay.fromDateTime(_closesAt),
                    );
                    if (time == null) return;
                    setState(() => _closesAt = DateTime(
                      date.year, date.month, date.day, time.hour, time.minute,
                    ));
                  },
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
                    : const Text('Oluştur', style: AppTextStyles.labelLarge),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
          ),
        ),
      ),
    );
  }
}
