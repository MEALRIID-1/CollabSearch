import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';
import '../services/app_state.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});
  @override
  Widget build(BuildContext context) => Consumer<HistoryState>(builder: (_, state, __) => SingleChildScrollView(
    padding: const EdgeInsets.all(20),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const PageHeader(title: 'Historique', subtitle: 'Activité récente de l\'équipe'),
      const SizedBox(height: 24),
      if (state.loading && state.events.isEmpty) const LoadingWidget()
      else Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(flex: 2, child: _Timeline(events: state.events)),
        const SizedBox(width: 14),
        Expanded(child: _Summary(stats: state.stats)),
      ]),
    ]),
  ));
}

class _Timeline extends StatelessWidget {
  final List events;
  const _Timeline({required this.events});

  @override
  Widget build(BuildContext context) => AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const SectionHeader(title: 'Fil d\'activité'),
    const SizedBox(height: 16),
    if (events.isEmpty) const EmptyWidget(message: 'Aucune activité', icon: Icons.history_outlined)
    else ...events.asMap().entries.map((e) {
      final ev = e.value;
      final isLast = e.key == events.length - 1;
      final initials = '${ev['first_name']?[0] ?? ''}${ev['last_name']?[0] ?? ''}'.toUpperCase();
      return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Column(children: [
          AvatarWidget(initials: initials, colorHex: ev['avatar_color'] as String? ?? '#6366F1', size: 34),
          if (!isLast) Container(width: 2, height: 38, margin: const EdgeInsets.symmetric(vertical: 2), color: AppColors.border),
        ]),
        const SizedBox(width: 12),
        Expanded(child: Padding(padding: EdgeInsets.only(bottom: isLast ? 0 : 8, top: 5), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          RichText(text: TextSpan(children: [
            TextSpan(text: '${ev['first_name'] ?? ''} ${ev['last_name'] ?? ''}', style: const TextStyle(color: AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w600)),
            TextSpan(text: ' ${ev['action'] ?? ''} ', style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
            TextSpan(text: ev['entity_name'] ?? '', style: const TextStyle(color: AppColors.primary, fontSize: 13, fontWeight: FontWeight.w500)),
          ])),
          const SizedBox(height: 4),
          Row(children: [
            _typeBadge(ev['entity_type'] ?? ''),
            const SizedBox(width: 8),
            Text(_timeAgo(ev['created_at'] ?? ''), style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
          ]),
        ]))),
      ]);
    }),
  ]));

  Widget _typeBadge(String type) {
    Color c; IconData icon; String label;
    switch (type) {
      case 'project': c = AppColors.primary; icon = Icons.folder_rounded; label = 'Projet'; break;
      case 'task': c = AppColors.secondary; icon = Icons.task_alt_rounded; label = 'Tâche'; break;
      case 'meeting': c = AppColors.info; icon = Icons.video_camera_front_rounded; label = 'Réunion'; break;
      case 'document': c = AppColors.warning; icon = Icons.description_rounded; label = 'Document'; break;
      default: c = AppColors.textMuted; icon = Icons.group_rounded; label = 'Équipe';
    }
    return Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3), decoration: BoxDecoration(color: c.withOpacity(0.15), borderRadius: BorderRadius.circular(12)), child: Row(mainAxisSize: MainAxisSize.min, children: [Icon(icon, color: c, size: 10), const SizedBox(width: 4), Text(label, style: TextStyle(color: c, fontSize: 10, fontWeight: FontWeight.w600))]));
  }

  String _timeAgo(String raw) {
    if (raw.isEmpty) return '';
    try {
      final dt = DateTime.parse(raw);
      final diff = DateTime.now().difference(dt);
      if (diff.inMinutes < 1) return 'À l\'instant';
      if (diff.inMinutes < 60) return 'Il y a ${diff.inMinutes} min';
      if (diff.inHours < 24) return 'Il y a ${diff.inHours}h';
      if (diff.inDays < 7) return 'Il y a ${diff.inDays}j';
      return '${dt.day}/${dt.month}/${dt.year}';
    } catch (_) { return raw; }
  }
}

class _Summary extends StatelessWidget {
  final Map<String, dynamic>? stats;
  const _Summary({this.stats});

  @override
  Widget build(BuildContext context) {
    final entityStats = (stats?['entity_stats'] as List?) ?? [];
    final topMembers = (stats?['top_members'] as List?) ?? [];
    return Column(children: [
      AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Résumé 30 jours', style: TextStyle(color: AppColors.textPrimary, fontSize: 14, fontWeight: FontWeight.w600)),
        const SizedBox(height: 14),
        if (entityStats.isEmpty) const Text('Aucune activité', style: TextStyle(color: AppColors.textMuted, fontSize: 12))
        else ...entityStats.map((s) {
          final t = s['entity_type'] as String? ?? '';
          final colors = {'project': AppColors.primary, 'task': AppColors.secondary, 'meeting': AppColors.info, 'document': AppColors.warning};
          final icons = {'project': Icons.folder_rounded, 'task': Icons.task_alt_rounded, 'meeting': Icons.video_camera_front_rounded, 'document': Icons.description_rounded};
          final labels = {'project': 'Projets', 'task': 'Tâches', 'meeting': 'Réunions', 'document': 'Documents'};
          final c = colors[t] ?? AppColors.textMuted;
          return Padding(padding: const EdgeInsets.only(bottom: 10), child: Row(children: [
            Container(padding: const EdgeInsets.all(6), decoration: BoxDecoration(color: c.withOpacity(0.15), borderRadius: BorderRadius.circular(6)), child: Icon(icons[t] ?? Icons.group_rounded, color: c, size: 13)),
            const SizedBox(width: 10),
            Expanded(child: Text(labels[t] ?? 'Autre', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12))),
            Text('${s['count'] ?? 0}', style: TextStyle(color: c, fontSize: 16, fontWeight: FontWeight.bold)),
          ]));
        }),
      ])),
      const SizedBox(height: 12),
      AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Top membres', style: TextStyle(color: AppColors.textPrimary, fontSize: 14, fontWeight: FontWeight.w600)),
        const SizedBox(height: 14),
        if (topMembers.isEmpty) const Text('Aucune donnée', style: TextStyle(color: AppColors.textMuted, fontSize: 12))
        else ...topMembers.asMap().entries.map((e) {
          final m = e.value;
          final medals = ['🥇', '🥈', '🥉'];
          final initials = '${m['first_name']?[0] ?? ''}${m['last_name']?[0] ?? ''}'.toUpperCase();
          return Padding(padding: const EdgeInsets.only(bottom: 10), child: Row(children: [
            Text(e.key < 3 ? medals[e.key] : '  ', style: const TextStyle(fontSize: 14)),
            const SizedBox(width: 8),
            AvatarWidget(initials: initials, colorHex: m['avatar_color'] as String? ?? '#6366F1', size: 30),
            const SizedBox(width: 8),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${m['first_name'] ?? ''} ${m['last_name'] ?? ''}', style: const TextStyle(color: AppColors.textPrimary, fontSize: 12, fontWeight: FontWeight.w500)),
              Text('${m['action_count']} actions', style: const TextStyle(color: AppColors.textMuted, fontSize: 10)),
            ])),
            Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3), decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.15), borderRadius: BorderRadius.circular(12)), child: Text('${(m['action_count'] as num? ?? 0) * 5}pts', style: const TextStyle(color: AppColors.primary, fontSize: 10, fontWeight: FontWeight.w600))),
          ]));
        }),
      ])),
    ]);
  }
}
