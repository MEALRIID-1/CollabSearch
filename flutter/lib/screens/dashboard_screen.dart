import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';
import '../services/app_state.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Consumer<DashboardState>(builder: (_, state, __) {
      if (state.loading && state.data == null) return const LoadingWidget();
      if (state.data == null) return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Text('Impossible de charger le tableau de bord', style: TextStyle(color: AppColors.textSecondary)),
        const SizedBox(height: 12),
        ElevatedButton(onPressed: state.load, child: const Text('Réessayer')),
      ]));
      final d = state.data!;
      final stats = (d['stats'] as Map?)?.cast<String, dynamic>() ?? {};
      final activeProjects = (d['active_projects'] as List?) ?? [];
      final recentTasks = (d['recent_tasks'] as List?) ?? [];
      final upcomingMeetings = (d['upcoming_meetings'] as List?) ?? [];
      final weeklyActivity = (d['weekly_activity'] as List?) ?? [];
      return RefreshIndicator(
        onRefresh: state.load,
        color: AppColors.primary,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _Header(stats: stats),
            const SizedBox(height: 20),
            _StatCards(stats: stats),
            const SizedBox(height: 20),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(flex: 3, child: _ActivityChart(activity: weeklyActivity)),
              const SizedBox(width: 14),
              Expanded(flex: 2, child: _ProjectProgress(projects: activeProjects)),
            ]),
            const SizedBox(height: 20),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(child: _RecentTasks(tasks: recentTasks)),
              const SizedBox(width: 14),
              Expanded(child: _UpcomingMeetings(meetings: upcomingMeetings)),
            ]),
          ]),
        ),
      );
    });
  }
}

class _Header extends StatelessWidget {
  final Map<String, dynamic> stats;
  const _Header({required this.stats});
  @override
  Widget build(BuildContext context) {
    final user = context.read<AuthState>().currentUser;
    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Bonjour, ${user?['first_name'] ?? ''} 👋', style: const TextStyle(color: AppColors.textPrimary, fontSize: 22, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        const Text('Voici l\'aperçu de votre activité aujourd\'hui', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
      ]),
      GradientButton(label: 'Nouveau projet', icon: Icons.add_rounded, onTap: () => Navigator.of(context).pushNamed('/projects')),
    ]);
  }
}

class _StatCards extends StatelessWidget {
  final Map<String, dynamic> stats;
  const _StatCards({required this.stats});
  @override
  Widget build(BuildContext context) {
    final cards = [
      {'label': 'Projets actifs', 'value': '${stats['active_projects'] ?? 0}', 'icon': Icons.folder_rounded, 'color': AppColors.primary},
      {'label': 'En cours', 'value': '${stats['tasks_in_progress'] ?? 0}', 'icon': Icons.task_alt_rounded, 'color': AppColors.secondary},
      {'label': 'Réunions à venir', 'value': '${stats['meetings_this_week'] ?? 0}', 'icon': Icons.video_camera_front_rounded, 'color': AppColors.warning},
      {'label': 'Membres actifs', 'value': '${stats['active_members'] ?? 0}', 'icon': Icons.group_rounded, 'color': AppColors.info},
    ];
    return GridView.count(
      shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 4, childAspectRatio: 1.85, crossAxisSpacing: 12, mainAxisSpacing: 12,
      children: cards.map((c) {
        final color = c['color'] as Color;
        return AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(9)), child: Icon(c['icon'] as IconData, color: color, size: 18)),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(c['value'] as String, style: const TextStyle(color: AppColors.textPrimary, fontSize: 28, fontWeight: FontWeight.bold)),
            Text(c['label'] as String, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
          ]),
        ]));
      }).toList(),
    );
  }
}

class _ActivityChart extends StatelessWidget {
  final List activity;
  const _ActivityChart({required this.activity});
  @override
  Widget build(BuildContext context) {
    const days = ['Dim', 'Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam'];
    final bars = List.generate(7, (i) {
      final e = activity.firstWhere((a) => int.tryParse(a['day']?.toString() ?? '') == i, orElse: () => null);
      final created = (e?['created'] as num?)?.toDouble() ?? 0;
      final completed = (e?['completed'] as num?)?.toDouble() ?? 0;
      return BarChartGroupData(x: i, barsSpace: 3, barRods: [
        BarChartRodData(toY: created < 0.5 ? 0.5 : created, color: AppColors.primary, width: 7, borderRadius: BorderRadius.circular(4)),
        BarChartRodData(toY: completed < 0.2 ? 0.2 : completed, color: AppColors.secondary, width: 7, borderRadius: BorderRadius.circular(4)),
      ]);
    });
    return AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const SectionHeader(title: 'Activité hebdomadaire'),
      const SizedBox(height: 18),
      SizedBox(height: 180, child: BarChart(BarChartData(
        alignment: BarChartAlignment.spaceAround, maxY: 20,
        barTouchData: BarTouchData(enabled: false),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 30, getTitlesWidget: (v, _) => Text('${v.toInt()}', style: const TextStyle(color: AppColors.textMuted, fontSize: 9)))),
          bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, getTitlesWidget: (v, _) => Text(days[v.toInt()], style: const TextStyle(color: AppColors.textMuted, fontSize: 10)))),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        gridData: FlGridData(show: true, drawVerticalLine: false, getDrawingHorizontalLine: (_) => const FlLine(color: AppColors.border, strokeWidth: 1)),
        borderData: FlBorderData(show: false), barGroups: bars,
      ))),
      const SizedBox(height: 12),
      Row(children: [
        _leg(AppColors.primary, 'Créées'),
        const SizedBox(width: 16),
        _leg(AppColors.secondary, 'Terminées'),
      ]),
    ]));
  }
  Widget _leg(Color c, String l) => Row(children: [Container(width: 10, height: 10, decoration: BoxDecoration(color: c, shape: BoxShape.circle)), const SizedBox(width: 6), Text(l, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12))]);
}

class _ProjectProgress extends StatelessWidget {
  final List projects;
  const _ProjectProgress({required this.projects});
  @override
  Widget build(BuildContext context) => AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const SectionHeader(title: 'Projets en cours'),
    const SizedBox(height: 14),
    if (projects.isEmpty) const Text('Aucun projet actif', style: TextStyle(color: AppColors.textMuted, fontSize: 12))
    else ...projects.map((p) {
      final progress = (p['progress'] as num?)?.toDouble() ?? 0.0;
      final color = hexToColor(p['color'] as String? ?? '#6366F1');
      return Padding(padding: const EdgeInsets.only(bottom: 14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Expanded(child: Text(p['name'] ?? '', style: const TextStyle(color: AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w500), overflow: TextOverflow.ellipsis)),
          Text('${(progress * 100).toInt()}%', style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600)),
        ]),
        const SizedBox(height: 6),
        ProgressBar(value: progress, color: color),
      ]));
    }),
  ]));
}

class _RecentTasks extends StatelessWidget {
  final List tasks;
  const _RecentTasks({required this.tasks});
  @override
  Widget build(BuildContext context) => AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const SectionHeader(title: 'Tâches récentes'),
    const SizedBox(height: 10),
    if (tasks.isEmpty) const EmptyWidget(message: 'Aucune tâche', icon: Icons.task_alt_outlined)
    else ...tasks.map((t) {
      final assignee = t['assignee_name'] as String? ?? '';
      final initials = assignee.length >= 2 ? assignee.split(' ').map((w) => w.isNotEmpty ? w[0] : '').take(2).join().toUpperCase() : 'NA';
      return Padding(padding: const EdgeInsets.symmetric(vertical: 7), child: Row(children: [
        AvatarWidget(initials: initials, colorHex: t['avatar_color'] as String? ?? '#6366F1', size: 30),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(t['title'] ?? '', style: const TextStyle(color: AppColors.textPrimary, fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis),
          Text(t['project_name'] ?? '', style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
        ])),
        TaskStatusBadge(status: t['status'] ?? ''),
      ]));
    }),
  ]));
}

class _UpcomingMeetings extends StatelessWidget {
  final List meetings;
  const _UpcomingMeetings({required this.meetings});
  @override
  Widget build(BuildContext context) => AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const SectionHeader(title: 'Réunions à venir'),
    const SizedBox(height: 10),
    if (meetings.isEmpty) const EmptyWidget(message: 'Aucune réunion planifiée', icon: Icons.video_camera_front_outlined)
    else ...meetings.map((m) => Padding(padding: const EdgeInsets.symmetric(vertical: 7), child: Row(children: [
      Container(width: 46, height: 46,
        decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.15), borderRadius: BorderRadius.circular(10)),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text(m['time'] ?? '', style: const TextStyle(color: AppColors.primary, fontSize: 11, fontWeight: FontWeight.bold)),
        ])),
      const SizedBox(width: 10),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(m['title'] ?? '', style: const TextStyle(color: AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w500), maxLines: 1, overflow: TextOverflow.ellipsis),
        Text('${m['date'] ?? ''} · ${m['duration'] ?? ''}', style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
      ])),
      StatusBadge(label: m['type'] ?? '', color: AppColors.info),
    ]))),
  ]));
}
