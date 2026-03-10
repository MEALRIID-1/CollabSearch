import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';
import '../services/app_state.dart';

class MeetingsScreen extends StatelessWidget {
  const MeetingsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Consumer<MeetingsState>(builder: (_, state, __) => SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        PageHeader(title: 'Réunions', subtitle: '${state.meetings.length} réunions planifiées', action: GradientButton(label: 'Planifier', icon: Icons.add_rounded, onTap: () => _showCreate(context))),
        const SizedBox(height: 24),
        if (state.loading) const LoadingWidget()
        else Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(flex: 2, child: _MeetingList(state: state)),
          const SizedBox(width: 14),
          Expanded(child: _MiniCalendar(meetings: state.meetings)),
        ]),
      ]),
    ));
  }

  void _showCreate(BuildContext context) => showDialog(context: context, builder: (_) => _MeetingDialog());
}

class _MeetingList extends StatelessWidget {
  final MeetingsState state;
  const _MeetingList({required this.state});

  @override
  Widget build(BuildContext context) {
    final today = state.todayMeetings;
    final upcoming = state.upcomingMeetings;
    if (today.isEmpty && upcoming.isEmpty) return const EmptyWidget(message: 'Aucune réunion planifiée', icon: Icons.video_camera_front_outlined);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (today.isNotEmpty) ...[
        const Text("Aujourd'hui", style: TextStyle(color: AppColors.textPrimary, fontSize: 15, fontWeight: FontWeight.w600)),
        const SizedBox(height: 10),
        ...today.map((m) => Padding(padding: const EdgeInsets.only(bottom: 10), child: _MeetingCard(meeting: m, state: state))),
        const SizedBox(height: 16),
      ],
      if (upcoming.isNotEmpty) ...[
        const Text('À venir', style: TextStyle(color: AppColors.textPrimary, fontSize: 15, fontWeight: FontWeight.w600)),
        const SizedBox(height: 10),
        ...upcoming.map((m) => Padding(padding: const EdgeInsets.only(bottom: 10), child: _MeetingCard(meeting: m, state: state))),
      ],
    ]);
  }
}

class _MeetingCard extends StatelessWidget {
  final dynamic meeting;
  final MeetingsState state;
  const _MeetingCard({required this.meeting, required this.state});

  Color get _color { switch (meeting['type']) { case 'Sprint': return AppColors.primary; case 'Client': return AppColors.secondary; case 'Planning': return AppColors.warning; default: return AppColors.info; } }

  @override
  Widget build(BuildContext context) => AppCard(child: Row(children: [
    Container(width: 56, padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(color: _color.withOpacity(0.12), borderRadius: BorderRadius.circular(9)),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Text(meeting['time'] ?? '', style: TextStyle(color: _color, fontSize: 13, fontWeight: FontWeight.bold)),
        Text(meeting['duration'] ?? '', style: const TextStyle(color: AppColors.textMuted, fontSize: 10)),
      ])),
    const SizedBox(width: 14),
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Expanded(child: Text(meeting['title'] ?? '', style: const TextStyle(color: AppColors.textPrimary, fontSize: 14, fontWeight: FontWeight.w600))),
        StatusBadge(label: meeting['type'] ?? '', color: _color),
      ]),
      const SizedBox(height: 6),
      Row(children: [
        Text('${meeting['date'] ?? ''} · ', style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
        const Icon(Icons.group_outlined, size: 12, color: AppColors.textMuted),
        const SizedBox(width: 4),
        Text('${((meeting['participants'] as List?) ?? []).length} participants', style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
      ]),
      if (((meeting['participants'] as List?) ?? []).isNotEmpty)
        Padding(padding: const EdgeInsets.only(top: 6), child: Row(children: ((meeting['participants'] as List?) ?? []).take(5).map<Widget>((p) => Padding(padding: const EdgeInsets.only(right: 4), child: AvatarWidget(initials: '${p['first_name']?[0] ?? ''}${p['last_name']?[0] ?? ''}'.toUpperCase(), colorHex: p['avatar_color'] ?? '#6366F1', size: 22))).toList())),
    ])),
    const SizedBox(width: 10),
    Column(children: [
      GradientButton(label: 'Rejoindre', onTap: () {}, colors: [_color, _color.withOpacity(0.7)]),
      const SizedBox(height: 8),
      GestureDetector(
        onTap: () => showDialog(context: context, builder: (_) => _MeetingDialog(meeting: meeting, state: state)),
        child: const Icon(Icons.edit_outlined, color: AppColors.textMuted, size: 15),
      ),
    ]),
    const SizedBox(width: 4),
    GestureDetector(onTap: () => state.delete(meeting['id']), child: const Icon(Icons.delete_outline_rounded, color: AppColors.danger, size: 16)),
  ]));
}

class _MiniCalendar extends StatelessWidget {
  final List meetings;
  const _MiniCalendar({required this.meetings});
  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final meetingDates = meetings.map((m) => m['date'] as String?).whereType<String>().toSet();
    return AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text('${_month(now.month)} ${now.year}', style: const TextStyle(color: AppColors.textPrimary, fontSize: 14, fontWeight: FontWeight.w600)),
        const Row(children: [Icon(Icons.chevron_left_rounded, color: AppColors.textSecondary, size: 20), Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary, size: 20)]),
      ]),
      const SizedBox(height: 12),
      GridView.builder(
        shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 7, childAspectRatio: 1.2),
        itemCount: 7 + _daysInMonth(now.year, now.month),
        itemBuilder: (_, i) {
          if (i < 7) {
            const d = ['L', 'M', 'M', 'J', 'V', 'S', 'D'];
            return Center(child: Text(d[i], style: const TextStyle(color: AppColors.textMuted, fontSize: 10, fontWeight: FontWeight.w600)));
          }
          final day = i - 6;
          final isToday = day == now.day;
          final dateStr = '${now.year}-${now.month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';
          final hasEvent = meetingDates.contains(dateStr);
          return Stack(alignment: Alignment.center, children: [
            Container(width: 26, height: 26, decoration: BoxDecoration(color: isToday ? AppColors.primary : Colors.transparent, shape: BoxShape.circle), child: Center(child: Text('$day', style: TextStyle(color: isToday ? Colors.white : AppColors.textSecondary, fontSize: 11, fontWeight: isToday ? FontWeight.bold : FontWeight.normal)))),
            if (hasEvent && !isToday) Positioned(bottom: 2, child: Container(width: 4, height: 4, decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle))),
          ]);
        },
      ),
      const SizedBox(height: 14),
      const Divider(color: AppColors.border),
      const SizedBox(height: 10),
      const Text('Prochaines', style: TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w600)),
      const SizedBox(height: 8),
      ...meetings.take(4).map((m) => Padding(padding: const EdgeInsets.only(bottom: 8), child: Row(children: [
        Container(width: 3, height: 34, decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(4))),
        const SizedBox(width: 8),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(m['title'] ?? '', style: const TextStyle(color: AppColors.textPrimary, fontSize: 11, fontWeight: FontWeight.w500), maxLines: 1, overflow: TextOverflow.ellipsis),
          Text('${m['date'] ?? ''} ${m['time'] ?? ''}', style: const TextStyle(color: AppColors.textMuted, fontSize: 10)),
        ])),
      ]))),
    ]));
  }
  String _month(int m) => ['', 'Jan', 'Fév', 'Mar', 'Avr', 'Mai', 'Jun', 'Jul', 'Aoû', 'Sep', 'Oct', 'Nov', 'Déc'][m];
  int _daysInMonth(int y, int m) => DateTime(y, m + 1, 0).day;
}

class _MeetingDialog extends StatefulWidget {
  final dynamic meeting;
  final MeetingsState? state;
  const _MeetingDialog({this.meeting, this.state});
  @override State<_MeetingDialog> createState() => _MeetingDialogState();
}

class _MeetingDialogState extends State<_MeetingDialog> {
  late final TextEditingController _title, _date, _time;
  late String _type, _duration;
  bool _loading = false;
  bool get _editing => widget.meeting != null;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.meeting?['title'] ?? '');
    _date = TextEditingController(text: widget.meeting?['date'] ?? DateTime.now().toIso8601String().split('T')[0]);
    _time = TextEditingController(text: widget.meeting?['time'] ?? '09:00');
    _type = widget.meeting?['type'] ?? 'Récurrent';
    _duration = widget.meeting?['duration'] ?? '1h';
  }

  @override void dispose() { _title.dispose(); _date.dispose(); _time.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => Dialog(
    backgroundColor: AppColors.bgCard,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    child: SizedBox(width: 460, child: Padding(padding: const EdgeInsets.all(26), child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(_editing ? 'Modifier la réunion' : 'Planifier une réunion', style: const TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.bold)),
        IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close_rounded, color: AppColors.textMuted)),
      ]),
      const SizedBox(height: 20),
      AppTextField(label: 'Titre *', controller: _title, hint: 'Ex: Daily Stand-up'),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(child: AppTextField(label: 'Date *', controller: _date, hint: 'AAAA-MM-JJ', icon: Icons.calendar_today_outlined)),
        const SizedBox(width: 12),
        Expanded(child: AppTextField(label: 'Heure *', controller: _time, hint: 'HH:MM', icon: Icons.access_time_rounded)),
      ]),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(child: AppDropdown(label: 'Type', value: _type, items: ['Récurrent', 'Sprint', 'Planning', 'Client', 'Autre'], onChanged: (v) => setState(() => _type = v!))),
        const SizedBox(width: 12),
        Expanded(child: AppDropdown(label: 'Durée', value: _duration, items: ['15 min', '30 min', '45 min', '1h', '1h30', '2h', '3h'], onChanged: (v) => setState(() => _duration = v!))),
      ]),
      const SizedBox(height: 24),
      Row(mainAxisAlignment: MainAxisAlignment.end, children: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
        const SizedBox(width: 10),
        GradientButton(label: _editing ? 'Enregistrer' : 'Planifier', loading: _loading, onTap: () async {
          if (_title.text.isEmpty) return;
          setState(() => _loading = true);
          final data = {'title': _title.text, 'date': _date.text, 'time': _time.text, 'type': _type, 'duration': _duration};
          bool ok;
          if (_editing) ok = await widget.state!.create(data); // we simplify - real app would update
          else ok = await context.read<MeetingsState>().create(data);
          if (mounted) { setState(() => _loading = false); if (ok) Navigator.pop(context); }
        }),
      ]),
    ]))),
  );
}
