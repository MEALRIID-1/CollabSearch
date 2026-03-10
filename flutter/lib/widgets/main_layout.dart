import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../services/app_state.dart';
import '../screens/dashboard_screen.dart';
import '../screens/projects_screen.dart';
import '../screens/tasks_screen.dart';
import '../screens/meetings_screen.dart';
import '../screens/documents_screen.dart';
import '../screens/history_screen.dart';
import '../screens/team_screen.dart';
import '../screens/profile_screen.dart';
import 'shared_widgets.dart';

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});
  @override State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int _idx = 0;
  bool _expanded = true;

  static const _nav = [
    _NavItem('Tableau de bord', Icons.dashboard_outlined, Icons.dashboard_rounded),
    _NavItem('Projets', Icons.folder_outlined, Icons.folder_rounded),
    _NavItem('Tâches', Icons.task_alt_outlined, Icons.task_alt_rounded),
    _NavItem('Réunions', Icons.video_camera_front_outlined, Icons.video_camera_front_rounded),
    _NavItem('Documents', Icons.description_outlined, Icons.description_rounded),
    _NavItem('Historique', Icons.history_outlined, Icons.history_rounded),
    _NavItem('Équipe', Icons.group_outlined, Icons.group_rounded),
    _NavItem('Profil', Icons.person_outline_rounded, Icons.person_rounded),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadTab(0));
  }

  void _loadTab(int i) {
    switch (i) {
      case 0: context.read<DashboardState>().load(); break;
      case 1: context.read<ProjectsState>().load(); break;
      case 2: context.read<TasksState>().load(); break;
      case 3: context.read<MeetingsState>().load(); break;
      case 4: context.read<DocumentsState>().load(); break;
      case 5: context.read<HistoryState>().load(); break;
      case 6: context.read<TeamState>().load(); break;
    }
  }

  final _screens = const [
    DashboardScreen(), ProjectsScreen(), TasksScreen(), MeetingsScreen(),
    DocumentsScreen(), HistoryScreen(), TeamScreen(), ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.bgDark,
    body: Row(children: [
      _Sidebar(idx: _idx, expanded: _expanded, nav: _nav, onSelect: (i) { setState(() => _idx = i); _loadTab(i); }, onToggle: () => setState(() => _expanded = !_expanded)),
      Expanded(child: Column(children: [
        _TopBar(title: _nav[_idx].label, onMenuTap: () => setState(() => _expanded = !_expanded), expanded: _expanded),
        Expanded(child: _screens[_idx]),
      ])),
    ]),
  );
}

class _Sidebar extends StatelessWidget {
  final int idx;
  final bool expanded;
  final List<_NavItem> nav;
  final void Function(int) onSelect;
  final VoidCallback onToggle;
  const _Sidebar({required this.idx, required this.expanded, required this.nav, required this.onSelect, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthState>().currentUser;
    final initials = user != null ? '${user['first_name']?[0] ?? ''}${user['last_name']?[0] ?? ''}'.toUpperCase() : 'U';
    final color = user?['avatar_color'] as String? ?? '#6366F1';
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: expanded ? 230 : 68,
      decoration: const BoxDecoration(color: AppColors.sidebarBg, border: Border(right: BorderSide(color: AppColors.border, width: 1))),
      child: Column(children: [
        _Logo(expanded: expanded, onToggle: onToggle),
        const Divider(height: 1, color: AppColors.border),
        const SizedBox(height: 8),
        Expanded(child: ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          itemCount: nav.length,
          itemBuilder: (_, i) {
            final active = idx == i;
            return Padding(padding: const EdgeInsets.only(bottom: 2), child: GestureDetector(
              onTap: () => onSelect(i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: EdgeInsets.symmetric(horizontal: expanded ? 12 : 10, vertical: 11),
                decoration: BoxDecoration(
                  color: active ? AppColors.primary.withOpacity(0.15) : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: active ? AppColors.primary.withOpacity(0.25) : Colors.transparent),
                ),
                child: Row(children: [
                  Icon(active ? nav[i].activeIcon : nav[i].icon, color: active ? AppColors.primary : AppColors.textSecondary, size: 20),
                  if (expanded) ...[
                    const SizedBox(width: 11),
                    Text(nav[i].label, style: TextStyle(color: active ? AppColors.primary : AppColors.textSecondary, fontSize: 13, fontWeight: active ? FontWeight.w600 : FontWeight.normal)),
                  ],
                ]),
              ),
            ));
          },
        )),
        const Divider(height: 1, color: AppColors.border),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: expanded ? 12 : 10, vertical: 14),
          child: Row(children: [
            AvatarWidget(initials: initials, colorHex: color, size: 34),
            if (expanded) ...[
              const SizedBox(width: 10),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${user?['first_name'] ?? ''} ${user?['last_name'] ?? ''}', style: const TextStyle(color: AppColors.textPrimary, fontSize: 12, fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis),
                Text(user?['job_title'] ?? '', style: const TextStyle(color: AppColors.textMuted, fontSize: 10)),
              ])),
              GestureDetector(onTap: () => context.read<AuthState>().logout(), child: const Icon(Icons.logout_rounded, color: AppColors.textMuted, size: 16)),
            ],
          ]),
        ),
      ]),
    );
  }
}

class _Logo extends StatelessWidget {
  final bool expanded;
  final VoidCallback onToggle;
  const _Logo({required this.expanded, required this.onToggle});
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 60,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Row(children: [
        Container(width: 34, height: 34,
          decoration: BoxDecoration(gradient: const LinearGradient(colors: [AppColors.primary, AppColors.primaryDark]), borderRadius: BorderRadius.circular(9)),
          child: const Icon(Icons.search_rounded, color: Colors.white, size: 18)),
        if (expanded) ...[
          const SizedBox(width: 10),
          const Text('CollabSearch', style: TextStyle(color: AppColors.textPrimary, fontSize: 15, fontWeight: FontWeight.bold, letterSpacing: -0.3)),
          const Spacer(),
          GestureDetector(onTap: onToggle, child: const Icon(Icons.menu_rounded, color: AppColors.textMuted, size: 18)),
        ],
      ]),
    ),
  );
}

class _TopBar extends StatelessWidget {
  final String title;
  final VoidCallback onMenuTap;
  final bool expanded;
  const _TopBar({required this.title, required this.onMenuTap, required this.expanded});
  @override
  Widget build(BuildContext context) => Container(
    height: 62,
    padding: const EdgeInsets.symmetric(horizontal: 20),
    decoration: const BoxDecoration(color: AppColors.bgCard, border: Border(bottom: BorderSide(color: AppColors.border))),
    child: Row(children: [
      if (!expanded) GestureDetector(onTap: onMenuTap, child: const Padding(padding: EdgeInsets.only(right: 16), child: Icon(Icons.menu_rounded, color: AppColors.textSecondary, size: 20))),
      Text(title, style: const TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w600)),
      const Spacer(),
      Container(width: 220, height: 36,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(color: AppColors.bgDark, borderRadius: BorderRadius.circular(9), border: Border.all(color: AppColors.border)),
        child: const Row(children: [
          Icon(Icons.search, color: AppColors.textMuted, size: 16),
          SizedBox(width: 8),
          Text('Rechercher...', style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
        ])),
      const SizedBox(width: 10),
      _IBtn(Icons.notifications_outlined),
      const SizedBox(width: 6),
      _IBtn(Icons.settings_outlined),
    ]),
  );
}

class _IBtn extends StatelessWidget {
  final IconData icon;
  const _IBtn(this.icon);
  @override
  Widget build(BuildContext context) => Container(width: 36, height: 36,
    decoration: BoxDecoration(color: AppColors.bgDark, borderRadius: BorderRadius.circular(9), border: Border.all(color: AppColors.border)),
    child: Icon(icon, color: AppColors.textSecondary, size: 17));
}

class _NavItem {
  final String label;
  final IconData icon;
  final IconData activeIcon;
  const _NavItem(this.label, this.icon, this.activeIcon);
}
