import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';
import '../services/app_state.dart';

class ProjectsScreen extends StatelessWidget {
  const ProjectsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Consumer<ProjectsState>(builder: (_, state, __) {
      const filters = ['Tous', 'En cours', 'En attente', 'Terminé'];
      return Column(children: [
        Padding(padding: const EdgeInsets.fromLTRB(20, 20, 20, 12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          PageHeader(
            title: 'Projets',
            subtitle: 'Gérez et suivez tous vos projets (${state.projects.length})',
            action: GradientButton(label: 'Nouveau projet', icon: Icons.add_rounded, onTap: () => _showCreate(context)),
          ),
          const SizedBox(height: 16),
          Row(children: filters.map((f) => Padding(padding: const EdgeInsets.only(right: 8), child: GestureDetector(
            onTap: () => state.setFilter(f),
            child: AnimatedContainer(duration: const Duration(milliseconds: 150),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: state.filter == f ? AppColors.primary : AppColors.bgCard,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: state.filter == f ? AppColors.primary : AppColors.border),
              ),
              child: Text(f, style: TextStyle(color: state.filter == f ? Colors.white : AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w500)),
            ),
          ))).toList()),
        ])),
        Expanded(child: state.loading
          ? const LoadingWidget()
          : RefreshIndicator(
              onRefresh: state.load,
              color: AppColors.primary,
              child: state.projects.isEmpty
                ? const EmptyWidget(message: 'Aucun projet trouvé', icon: Icons.folder_off_outlined)
                : GridView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 1.5, crossAxisSpacing: 14, mainAxisSpacing: 14),
                    itemCount: state.projects.length,
                    itemBuilder: (_, i) => _ProjectCard(project: state.projects[i], state: state),
                  ),
            )),
      ]);
    });
  }

  void _showCreate(BuildContext context) => showDialog(context: context, builder: (_) => _ProjectDialog());
}

class _ProjectCard extends StatelessWidget {
  final dynamic project;
  final ProjectsState state;
  const _ProjectCard({required this.project, required this.state});

  Color get _statusColor { switch (project['status']) { case 'En cours': return AppColors.primary; case 'Terminé': return AppColors.secondary; default: return AppColors.warning; } }

  @override
  Widget build(BuildContext context) {
    final color = hexToColor(project['color'] as String? ?? '#6366F1');
    final progress = (project['progress'] as num?)?.toDouble() ?? 0.0;
    final members = (project['members'] as List?) ?? [];
    return AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Container(width: 38, height: 38, decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(9)), child: Icon(Icons.folder_rounded, color: color, size: 20)),
        Row(children: [
          StatusBadge(label: project['status'] ?? '', color: _statusColor),
          const SizedBox(width: 8),
          GestureDetector(onTap: () => _menu(context), child: const Icon(Icons.more_horiz, color: AppColors.textMuted, size: 18)),
        ]),
      ]),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(project['name'] ?? '', style: const TextStyle(color: AppColors.textPrimary, fontSize: 15, fontWeight: FontWeight.w600)),
        const SizedBox(height: 3),
        Text(project['description'] ?? '', style: const TextStyle(color: AppColors.textMuted, fontSize: 12), maxLines: 2, overflow: TextOverflow.ellipsis),
      ]),
      Column(children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('${project['tasks_done'] ?? 0}/${project['tasks_total'] ?? 0} tâches', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
          Text('${(progress * 100).toInt()}%', style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600)),
        ]),
        const SizedBox(height: 5),
        ProgressBar(value: progress, color: color),
      ]),
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Row(children: members.take(4).map<Widget>((m) {
          final initials = '${m['first_name']?[0] ?? ''}${m['last_name']?[0] ?? ''}'.toUpperCase();
          return Transform.translate(
            offset: Offset(-members.indexOf(m) * 6.0, 0),
            child: AvatarWidget(initials: initials, colorHex: m['avatar_color'] ?? '#6366F1', size: 24),
          );
        }).toList()),
        if ((project['deadline'] as String? ?? '').isNotEmpty)
          Row(children: [const Icon(Icons.calendar_today_outlined, size: 11, color: AppColors.textMuted), const SizedBox(width: 3), Text(project['deadline'], style: const TextStyle(color: AppColors.textMuted, fontSize: 11))]),
      ]),
    ]));
  }

  void _menu(BuildContext context) {
    showDialog(context: context, builder: (_) => _ProjectDialog(project: project, state: state));
  }
}

class _ProjectDialog extends StatefulWidget {
  final dynamic project;
  final ProjectsState? state;
  const _ProjectDialog({this.project, this.state});
  @override State<_ProjectDialog> createState() => _ProjectDialogState();
}

class _ProjectDialogState extends State<_ProjectDialog> {
  late final TextEditingController _name, _desc, _deadline;
  late String _status, _color;
  bool _loading = false;
  bool get _editing => widget.project != null;

  final _colors = ['#6366F1', '#10B981', '#F59E0B', '#EF4444', '#8B5CF6', '#3B82F6', '#EC4899'];
  final _statuses = ['En attente', 'En cours', 'Terminé'];

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.project?['name'] ?? '');
    _desc = TextEditingController(text: widget.project?['description'] ?? '');
    _deadline = TextEditingController(text: widget.project?['deadline'] ?? '');
    _status = widget.project?['status'] ?? 'En attente';
    _color = widget.project?['color'] ?? '#6366F1';
  }

  @override void dispose() { _name.dispose(); _desc.dispose(); _deadline.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.bgCard,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: SizedBox(width: 500, child: Padding(padding: const EdgeInsets.all(26), child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(_editing ? 'Modifier le projet' : 'Nouveau projet', style: const TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.bold)),
          IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close_rounded, color: AppColors.textMuted)),
        ]),
        const SizedBox(height: 20),
        AppTextField(label: 'Nom du projet *', controller: _name, hint: 'Ex: Application Mobile'),
        const SizedBox(height: 12),
        AppTextField(label: 'Description', controller: _desc, hint: 'Décrivez brièvement...', maxLines: 3),
        const SizedBox(height: 12),
        AppTextField(label: 'Échéance (AAAA-MM-JJ)', controller: _deadline, hint: '2025-12-31', icon: Icons.calendar_today_outlined),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: AppDropdown(label: 'Statut', value: _status, items: _statuses, onChanged: (v) => setState(() => _status = v!))),
          const SizedBox(width: 12),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Couleur', style: TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w500)),
            const SizedBox(height: 7),
            Row(children: _colors.map((c) => GestureDetector(onTap: () => setState(() => _color = c), child: Container(margin: const EdgeInsets.only(right: 7), width: 26, height: 26, decoration: BoxDecoration(color: hexToColor(c), shape: BoxShape.circle, border: Border.all(color: _color == c ? Colors.white : Colors.transparent, width: 2))))).toList()),
          ]),
        ]),
        const SizedBox(height: 24),
        Row(mainAxisAlignment: MainAxisAlignment.end, children: [
          if (_editing) TextButton(onPressed: () async { await widget.state?.delete(widget.project['id']); if (context.mounted) Navigator.pop(context); }, child: const Text('Supprimer', style: TextStyle(color: AppColors.danger))),
          const Spacer(),
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
          const SizedBox(width: 10),
          GradientButton(label: _editing ? 'Enregistrer' : 'Créer', loading: _loading, onTap: () async {
            if (_name.text.isEmpty) return;
            setState(() => _loading = true);
            final data = {'name': _name.text, 'description': _desc.text, 'status': _status, 'color': _color, 'deadline': _deadline.text};
            bool ok;
            if (_editing) ok = await widget.state!.update(widget.project['id'], data);
            else ok = await context.read<ProjectsState>().create(data);
            if (mounted) { setState(() => _loading = false); if (ok) Navigator.pop(context); }
          }),
        ]),
      ]))),
    );
  }
}
