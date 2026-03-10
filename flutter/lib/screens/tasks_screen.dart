import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';
import '../services/app_state.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});
  @override State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  final _searchCtrl = TextEditingController();
  @override void dispose() { _searchCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Consumer<TasksState>(builder: (_, state, __) {
      const statuses = ['Toutes', 'À faire', 'En cours', 'Terminée'];
      return Column(children: [
        Padding(padding: const EdgeInsets.fromLTRB(20, 20, 20, 12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          PageHeader(
            title: 'Tâches',
            subtitle: '${state.tasks.length} tâches trouvées',
            action: GradientButton(label: 'Nouvelle tâche', icon: Icons.add_rounded, onTap: () => _showCreate(context)),
          ),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(child: Container(
              decoration: BoxDecoration(color: AppColors.bgCard, borderRadius: BorderRadius.circular(9), border: Border.all(color: AppColors.border)),
              child: Row(children: [
                const Padding(padding: EdgeInsets.only(left: 12), child: Icon(Icons.search_rounded, color: AppColors.textMuted, size: 17)),
                Expanded(child: TextField(
                  controller: _searchCtrl,
                  onChanged: (v) => state.load(search: v),
                  style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
                  decoration: const InputDecoration(hintText: 'Rechercher une tâche...', hintStyle: TextStyle(color: AppColors.textMuted, fontSize: 13), border: InputBorder.none, contentPadding: EdgeInsets.symmetric(vertical: 11, horizontal: 10)),
                )),
              ]),
            )),
            const SizedBox(width: 10),
            ...statuses.map((s) => Padding(padding: const EdgeInsets.only(left: 6), child: GestureDetector(
              onTap: () => state.setStatusFilter(s),
              child: AnimatedContainer(duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: state.statusFilter == s ? AppColors.primary : AppColors.bgCard,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: state.statusFilter == s ? AppColors.primary : AppColors.border),
                ),
                child: Text(s, style: TextStyle(color: state.statusFilter == s ? Colors.white : AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w500)),
              ),
            ))),
          ]),
        ])),
        Expanded(child: state.loading
          ? const LoadingWidget()
          : RefreshIndicator(
              onRefresh: state.load,
              color: AppColors.primary,
              child: state.tasks.isEmpty
                ? const EmptyWidget(message: 'Aucune tâche', icon: Icons.task_alt_outlined)
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                    itemCount: state.tasks.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (_, i) => _TaskCard(task: state.tasks[i], state: state),
                  ),
            )),
      ]);
    });
  }

  void _showCreate(BuildContext context) => showDialog(context: context, builder: (_) => _TaskDialog());
}

class _TaskCard extends StatelessWidget {
  final dynamic task;
  final TasksState state;
  const _TaskCard({required this.task, required this.state});

  @override
  Widget build(BuildContext context) {
    final assignee = task['assignee'] as Map?;
    final project = task['project'] as Map?;
    final status = task['status'] as String? ?? '';
    final isDone = status == 'Terminée';
    final initials = assignee != null ? '${assignee['first_name']?[0] ?? ''}${assignee['last_name']?[0] ?? ''}'.toUpperCase() : '??';

    return AppCard(child: Row(children: [
      GestureDetector(
        onTap: () => state.updateStatus(task['id'], isDone ? 'À faire' : 'Terminée'),
        child: Container(width: 24, height: 24,
          decoration: BoxDecoration(
            color: isDone ? AppColors.secondary.withOpacity(0.15) : Colors.transparent,
            shape: BoxShape.circle,
            border: Border.all(color: isDone ? AppColors.secondary : AppColors.border, width: 1.5),
          ),
          child: isDone ? const Icon(Icons.check_rounded, color: AppColors.secondary, size: 14) : null,
        ),
      ),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(task['title'] ?? '', style: TextStyle(color: isDone ? AppColors.textMuted : AppColors.textPrimary, fontSize: 14, fontWeight: FontWeight.w500, decoration: isDone ? TextDecoration.lineThrough : null), maxLines: 1, overflow: TextOverflow.ellipsis),
        const SizedBox(height: 4),
        Row(children: [
          if (project != null) ...[
            Container(width: 8, height: 8, decoration: BoxDecoration(color: hexToColor(project['color'] as String? ?? '#6366F1'), shape: BoxShape.circle)),
            const SizedBox(width: 5),
            Text(project['name'] ?? '', style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
            const SizedBox(width: 10),
          ],
          if ((task['deadline'] as String? ?? '').isNotEmpty) ...[
            const Icon(Icons.calendar_today_outlined, size: 11, color: AppColors.textMuted),
            const SizedBox(width: 3),
            Text(task['deadline'], style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
          ],
        ]),
      ])),
      const SizedBox(width: 10),
      PriorityBadge(priority: task['priority'] ?? ''),
      const SizedBox(width: 8),
      TaskStatusBadge(status: status),
      const SizedBox(width: 10),
      if (assignee != null) AvatarWidget(initials: initials, colorHex: assignee['avatar_color'] as String? ?? '#6366F1', size: 28),
      const SizedBox(width: 8),
      GestureDetector(
        onTap: () => showDialog(context: context, builder: (_) => _TaskDialog(task: task, state: state)),
        child: const Icon(Icons.edit_outlined, color: AppColors.textMuted, size: 16),
      ),
      const SizedBox(width: 6),
      GestureDetector(
        onTap: () => state.delete(task['id']),
        child: const Icon(Icons.delete_outline_rounded, color: AppColors.danger, size: 16),
      ),
    ]));
  }
}

class _TaskDialog extends StatefulWidget {
  final dynamic task;
  final TasksState? state;
  const _TaskDialog({this.task, this.state});
  @override State<_TaskDialog> createState() => _TaskDialogState();
}

class _TaskDialogState extends State<_TaskDialog> {
  late final TextEditingController _title, _desc, _deadline;
  late String _priority, _status;
  bool _loading = false;
  bool get _editing => widget.task != null;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.task?['title'] ?? '');
    _desc = TextEditingController(text: widget.task?['description'] ?? '');
    _deadline = TextEditingController(text: widget.task?['deadline'] ?? '');
    _priority = widget.task?['priority'] ?? 'Moyenne';
    _status = widget.task?['status'] ?? 'À faire';
  }

  @override void dispose() { _title.dispose(); _desc.dispose(); _deadline.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.bgCard,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: SizedBox(width: 480, child: Padding(padding: const EdgeInsets.all(26), child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(_editing ? 'Modifier la tâche' : 'Nouvelle tâche', style: const TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.bold)),
          IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close_rounded, color: AppColors.textMuted)),
        ]),
        const SizedBox(height: 20),
        AppTextField(label: 'Titre *', controller: _title, hint: 'Ex: Développer la page d\'accueil'),
        const SizedBox(height: 12),
        AppTextField(label: 'Description', controller: _desc, hint: 'Détails de la tâche...', maxLines: 3),
        const SizedBox(height: 12),
        AppTextField(label: 'Échéance', controller: _deadline, hint: '2025-12-31', icon: Icons.calendar_today_outlined),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: AppDropdown(label: 'Priorité', value: _priority, items: ['Basse', 'Moyenne', 'Haute', 'Critique'], onChanged: (v) => setState(() => _priority = v!))),
          const SizedBox(width: 12),
          Expanded(child: AppDropdown(label: 'Statut', value: _status, items: ['À faire', 'En cours', 'Terminée'], onChanged: (v) => setState(() => _status = v!))),
        ]),
        const SizedBox(height: 24),
        Row(mainAxisAlignment: MainAxisAlignment.end, children: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
          const SizedBox(width: 10),
          GradientButton(label: _editing ? 'Enregistrer' : 'Créer', loading: _loading, onTap: () async {
            if (_title.text.isEmpty) return;
            setState(() => _loading = true);
            final data = {'title': _title.text, 'description': _desc.text, 'priority': _priority, 'status': _status, 'deadline': _deadline.text};
            bool ok;
            if (_editing) ok = await widget.state!.update(widget.task['id'], data);
            else ok = await context.read<TasksState>().create(data);
            if (mounted) { setState(() => _loading = false); if (ok) Navigator.pop(context); }
          }),
        ]),
      ]))),
    );
  }
}
