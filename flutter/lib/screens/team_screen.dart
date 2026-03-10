import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';
import '../services/app_state.dart';

class TeamScreen extends StatefulWidget {
  const TeamScreen({super.key});
  @override State<TeamScreen> createState() => _TeamScreenState();
}

class _TeamScreenState extends State<TeamScreen> {
  final _searchCtrl = TextEditingController();
  @override void dispose() { _searchCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Consumer<TeamState>(builder: (_, state, __) {
      final online = state.members.where((m) => m['status'] == 'En ligne').length;
      return SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          PageHeader(title: 'Équipe', subtitle: '$online membres en ligne', action: GradientButton(label: 'Inviter', icon: Icons.person_add_rounded, onTap: () {})),
          const SizedBox(height: 16),
          // Search + stats
          Row(children: [
            Expanded(child: Container(
              decoration: BoxDecoration(color: AppColors.bgCard, borderRadius: BorderRadius.circular(9), border: Border.all(color: AppColors.border)),
              child: Row(children: [
                const Padding(padding: EdgeInsets.only(left: 12), child: Icon(Icons.search_rounded, color: AppColors.textMuted, size: 17)),
                Expanded(child: TextField(controller: _searchCtrl, onChanged: (v) => state.load(search: v), style: const TextStyle(color: AppColors.textPrimary, fontSize: 13), decoration: const InputDecoration(hintText: 'Rechercher un membre...', hintStyle: TextStyle(color: AppColors.textMuted, fontSize: 13), border: InputBorder.none, contentPadding: EdgeInsets.symmetric(vertical: 11, horizontal: 10)))),
              ]),
            )),
            const SizedBox(width: 12),
            _statChip('${state.members.length}', 'Total', AppColors.primary),
            const SizedBox(width: 8),
            _statChip('$online', 'En ligne', AppColors.secondary),
          ]),
          const SizedBox(height: 20),
          if (state.loading) const LoadingWidget()
          else if (state.members.isEmpty) const EmptyWidget(message: 'Aucun membre', icon: Icons.group_outlined)
          else GridView.builder(
            shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, childAspectRatio: 1.25, crossAxisSpacing: 14, mainAxisSpacing: 14),
            itemCount: state.members.length,
            itemBuilder: (_, i) => _MemberCard(member: state.members[i]),
          ),
        ]),
      );
    });
  }

  Widget _statChip(String v, String l, Color c) => Container(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9), decoration: BoxDecoration(color: c.withOpacity(0.12), borderRadius: BorderRadius.circular(10), border: Border.all(color: c.withOpacity(0.25))), child: Row(children: [Text(v, style: TextStyle(color: c, fontSize: 18, fontWeight: FontWeight.bold)), const SizedBox(width: 6), Text(l, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12))]));
}

class _MemberCard extends StatelessWidget {
  final dynamic member;
  const _MemberCard({required this.member});

  Color get _statusColor { switch (member['status']) { case 'En ligne': return AppColors.secondary; case 'Occupé': return AppColors.warning; default: return AppColors.textMuted; } }

  @override
  Widget build(BuildContext context) {
    final initials = '${member['first_name']?[0] ?? ''}${member['last_name']?[0] ?? ''}'.toUpperCase();
    final avatarColor = member['avatar_color'] as String? ?? '#6366F1';
    final skills = (member['skills'] as List?)?.cast<String>() ?? [];
    final assigned = (member['tasks_assigned'] as num?)?.toInt() ?? 0;
    final completed = (member['tasks_completed'] as num?)?.toInt() ?? 0;
    final progress = assigned > 0 ? completed / assigned : 0.0;

    return AppCard(child: Column(mainAxisAlignment: MainAxisAlignment.spaceBetween, crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Stack(children: [
          AvatarWidget(initials: initials, colorHex: avatarColor, size: 46),
          Positioned(bottom: 1, right: 1, child: Container(width: 12, height: 12, decoration: BoxDecoration(color: _statusColor, shape: BoxShape.circle, border: Border.all(color: AppColors.bgCard, width: 2)))),
        ]),
        StatusBadge(label: member['status'] ?? '', color: _statusColor),
      ]),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('${member['first_name'] ?? ''} ${member['last_name'] ?? ''}', style: const TextStyle(color: AppColors.textPrimary, fontSize: 14, fontWeight: FontWeight.w600)),
        const SizedBox(height: 2),
        Text(member['job_title'] ?? '', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
        const SizedBox(height: 1),
        Text(member['email'] ?? '', style: const TextStyle(color: AppColors.textMuted, fontSize: 11), overflow: TextOverflow.ellipsis),
      ]),
      Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('$completed/$assigned tâches', style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
          const SizedBox(height: 4),
          ProgressBar(value: progress, color: hexToColor(avatarColor), height: 5),
        ])),
      ]),
      if (skills.isNotEmpty) Wrap(spacing: 4, runSpacing: 4, children: skills.take(3).map((s) => Container(padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3), decoration: BoxDecoration(color: AppColors.bgCardLight, borderRadius: BorderRadius.circular(10)), child: Text(s, style: const TextStyle(color: AppColors.textSecondary, fontSize: 10)))).toList()),
    ]));
  }
}
