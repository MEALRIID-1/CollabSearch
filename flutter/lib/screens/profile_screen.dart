import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';
import '../services/app_state.dart';
import '../services/api_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late TextEditingController _firstName, _lastName, _jobTitle, _phone, _location, _bio;
  late TextEditingController _oldPass, _newPass;
  bool _editing = false;
  bool _saving = false;
  bool _changingPass = false;
  Map<String, dynamic>? _stats;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthState>().currentUser ?? {};
    _firstName = TextEditingController(text: user['first_name'] ?? '');
    _lastName  = TextEditingController(text: user['last_name'] ?? '');
    _jobTitle  = TextEditingController(text: user['job_title'] ?? '');
    _phone     = TextEditingController(text: user['phone'] ?? '');
    _location  = TextEditingController(text: user['location'] ?? '');
    _bio       = TextEditingController(text: user['bio'] ?? '');
    _oldPass   = TextEditingController();
    _newPass   = TextEditingController();
    _loadStats();
  }

  @override void dispose() {
    for (final c in [_firstName, _lastName, _jobTitle, _phone, _location, _bio, _oldPass, _newPass]) c.dispose();
    super.dispose();
  }

  Future<void> _loadStats() async {
    try { final s = await UsersService.getMyStats(); if (mounted) setState(() => _stats = s); } catch (_) {}
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final ok = await context.read<AuthState>().updateProfile({'first_name': _firstName.text, 'last_name': _lastName.text, 'job_title': _jobTitle.text, 'phone': _phone.text, 'location': _location.text, 'bio': _bio.text});
    if (mounted) {
      setState(() { _saving = false; if (ok) _editing = false; });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ok ? '✅ Profil mis à jour' : '❌ Erreur lors de la mise à jour'), behavior: SnackBarBehavior.floating, backgroundColor: ok ? AppColors.secondary : AppColors.danger));
    }
  }

  Future<void> _changePassword() async {
    setState(() => _changingPass = true);
    try {
      await UsersService.changePassword(_oldPass.text, _newPass.text);
      _oldPass.clear(); _newPass.clear();
      if (mounted) { setState(() => _changingPass = false); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('✅ Mot de passe modifié'), behavior: SnackBarBehavior.floating, backgroundColor: AppColors.secondary)); }
    } catch (e) {
      if (mounted) { setState(() => _changingPass = false); ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('❌ $e'), behavior: SnackBarBehavior.floating, backgroundColor: AppColors.danger)); }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthState>().currentUser ?? {};
    final initials = '${user['first_name']?[0] ?? ''}${user['last_name']?[0] ?? ''}'.toUpperCase();
    final avatarColor = user['avatar_color'] as String? ?? '#6366F1';
    final skills = (user['skills'] as List?)?.cast<String>() ?? [];
    final notifSettings = (user['notification_settings'] as Map?)?.cast<String, dynamic>() ?? {};

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const PageHeader(title: 'Mon Profil', subtitle: 'Gérez vos informations personnelles'),
          GestureDetector(onTap: () => context.read<AuthState>().logout(), child: Container(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9), decoration: BoxDecoration(color: AppColors.danger.withOpacity(0.12), borderRadius: BorderRadius.circular(9), border: Border.all(color: AppColors.danger.withOpacity(0.3))), child: const Row(children: [Icon(Icons.logout_rounded, color: AppColors.danger, size: 16), SizedBox(width: 6), Text('Déconnexion', style: TextStyle(color: AppColors.danger, fontSize: 13, fontWeight: FontWeight.w500))]))),
        ]),
        const SizedBox(height: 20),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(width: 280, child: _ProfileCard(initials: initials, avatarColor: avatarColor, user: user, skills: skills)),
          const SizedBox(width: 14),
          Expanded(child: Column(children: [
            _EditForm(firstName: _firstName, lastName: _lastName, jobTitle: _jobTitle, phone: _phone, location: _location, bio: _bio, editing: _editing, saving: _saving, onEdit: () => setState(() => _editing = true), onCancel: () => setState(() => _editing = false), onSave: _save),
            const SizedBox(height: 14),
            _PasswordChange(oldPass: _oldPass, newPass: _newPass, loading: _changingPass, onSave: _changePassword),
          ])),
        ]),
        const SizedBox(height: 14),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: _StatsCard(stats: _stats)),
          const SizedBox(width: 14),
          Expanded(child: _NotifCard(settings: notifSettings, onChanged: (key, val) async {
            final newSettings = Map<String, dynamic>.from(notifSettings)..[key] = val;
            await context.read<AuthState>().updateProfile({'notification_settings': newSettings});
          })),
        ]),
      ]),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  final String initials, avatarColor;
  final Map user;
  final List<String> skills;
  const _ProfileCard({required this.initials, required this.avatarColor, required this.user, required this.skills});
  @override
  Widget build(BuildContext context) => AppCard(child: Column(children: [
    AvatarWidget(initials: initials, colorHex: avatarColor, size: 72),
    const SizedBox(height: 14),
    Text('${user['first_name'] ?? ''} ${user['last_name'] ?? ''}', style: const TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.bold)),
    const SizedBox(height: 3),
    Text(user['job_title'] ?? '', style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
    const SizedBox(height: 6),
    StatusBadge(label: user['status'] ?? 'En ligne', color: AppColors.secondary),
    const SizedBox(height: 16),
    const Divider(color: AppColors.border),
    const SizedBox(height: 12),
    _info(Icons.email_outlined, user['email'] ?? ''),
    if ((user['phone'] as String? ?? '').isNotEmpty) _info(Icons.phone_outlined, user['phone']),
    if ((user['location'] as String? ?? '').isNotEmpty) _info(Icons.location_on_outlined, user['location']),
    if ((user['bio'] as String? ?? '').isNotEmpty) ...[const SizedBox(height: 6), Text(user['bio'], style: const TextStyle(color: AppColors.textSecondary, fontSize: 12), maxLines: 3, overflow: TextOverflow.ellipsis)],
    if (skills.isNotEmpty) ...[
      const SizedBox(height: 12), const Divider(color: AppColors.border), const SizedBox(height: 10),
      Wrap(spacing: 5, runSpacing: 5, children: skills.map((s) => Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4), decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.primary.withOpacity(0.25))), child: Text(s, style: const TextStyle(color: AppColors.primary, fontSize: 11)))).toList()),
    ],
  ]));

  Widget _info(IconData icon, String text) => Padding(padding: const EdgeInsets.symmetric(vertical: 5), child: Row(children: [Icon(icon, color: AppColors.textMuted, size: 14), const SizedBox(width: 8), Expanded(child: Text(text, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)))]));
}

class _EditForm extends StatelessWidget {
  final TextEditingController firstName, lastName, jobTitle, phone, location, bio;
  final bool editing, saving;
  final VoidCallback onEdit, onCancel, onSave;
  const _EditForm({required this.firstName, required this.lastName, required this.jobTitle, required this.phone, required this.location, required this.bio, required this.editing, required this.saving, required this.onEdit, required this.onCancel, required this.onSave});
  @override
  Widget build(BuildContext context) => AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      const Text('Informations personnelles', style: TextStyle(color: AppColors.textPrimary, fontSize: 15, fontWeight: FontWeight.w600)),
      if (!editing) GestureDetector(onTap: onEdit, child: Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), decoration: BoxDecoration(color: AppColors.bgCardLight, borderRadius: BorderRadius.circular(8)), child: const Row(children: [Icon(Icons.edit_rounded, size: 13, color: AppColors.primary), SizedBox(width: 5), Text('Modifier', style: TextStyle(color: AppColors.primary, fontSize: 12, fontWeight: FontWeight.w500))]))),
    ]),
    const SizedBox(height: 16),
    Row(children: [Expanded(child: AppTextField(label: 'Prénom', controller: firstName, enabled: editing)), const SizedBox(width: 12), Expanded(child: AppTextField(label: 'Nom', controller: lastName, enabled: editing))]),
    const SizedBox(height: 12),
    AppTextField(label: 'Poste', controller: jobTitle, enabled: editing),
    const SizedBox(height: 12),
    Row(children: [Expanded(child: AppTextField(label: 'Téléphone', controller: phone, enabled: editing, icon: Icons.phone_outlined)), const SizedBox(width: 12), Expanded(child: AppTextField(label: 'Localisation', controller: location, enabled: editing, icon: Icons.location_on_outlined))]),
    const SizedBox(height: 12),
    AppTextField(label: 'Bio', controller: bio, enabled: editing, maxLines: 3),
    if (editing) ...[const SizedBox(height: 16), Row(mainAxisAlignment: MainAxisAlignment.end, children: [TextButton(onPressed: onCancel, child: const Text('Annuler')), const SizedBox(width: 8), GradientButton(label: 'Sauvegarder', loading: saving, onTap: onSave)])],
  ]));
}

class _PasswordChange extends StatelessWidget {
  final TextEditingController oldPass, newPass;
  final bool loading;
  final VoidCallback onSave;
  const _PasswordChange({required this.oldPass, required this.newPass, required this.loading, required this.onSave});
  @override
  Widget build(BuildContext context) => AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const Text('Sécurité', style: TextStyle(color: AppColors.textPrimary, fontSize: 15, fontWeight: FontWeight.w600)),
    const SizedBox(height: 16),
    AppTextField(label: 'Mot de passe actuel', controller: oldPass, obscure: true, icon: Icons.lock_outline),
    const SizedBox(height: 12),
    AppTextField(label: 'Nouveau mot de passe', controller: newPass, obscure: true, icon: Icons.lock_rounded),
    const SizedBox(height: 14),
    Row(mainAxisAlignment: MainAxisAlignment.end, children: [GradientButton(label: 'Changer le mot de passe', loading: loading, onTap: onSave)]),
  ]));
}

class _StatsCard extends StatelessWidget {
  final Map<String, dynamic>? stats;
  const _StatsCard({this.stats});
  @override
  Widget build(BuildContext context) => AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const Text('Mes statistiques', style: TextStyle(color: AppColors.textPrimary, fontSize: 15, fontWeight: FontWeight.w600)),
    const SizedBox(height: 16),
    GridView.count(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), crossAxisCount: 2, childAspectRatio: 2.2, mainAxisSpacing: 10, crossAxisSpacing: 10, children: [
      _statItem('${stats?['projects_count'] ?? 0}', 'Projets', AppColors.primary),
      _statItem('${stats?['tasks_total'] ?? 0}', 'Tâches totales', AppColors.secondary),
      _statItem('${stats?['tasks_completed'] ?? 0}', 'Terminées', AppColors.info),
      _statItem('${stats?['success_rate'] ?? 0}%', 'Taux succès', AppColors.warning),
    ]),
  ]));

  Widget _statItem(String v, String l, Color c) => Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: c.withOpacity(0.08), borderRadius: BorderRadius.circular(9), border: Border.all(color: c.withOpacity(0.2))), child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [Text(v, style: TextStyle(color: c, fontSize: 20, fontWeight: FontWeight.bold)), Text(l, style: const TextStyle(color: AppColors.textMuted, fontSize: 11))]));
}

class _NotifCard extends StatelessWidget {
  final Map<String, dynamic> settings;
  final void Function(String, bool) onChanged;
  const _NotifCard({required this.settings, required this.onChanged});
  @override
  Widget build(BuildContext context) => AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const Text('Notifications', style: TextStyle(color: AppColors.textPrimary, fontSize: 15, fontWeight: FontWeight.w600)),
    const SizedBox(height: 14),
    ...{
      'new_tasks': 'Nouvelles tâches assignées',
      'meeting_reminders': 'Rappels de réunions',
      'project_updates': 'Mises à jour de projets',
      'task_comments': 'Commentaires sur mes tâches',
      'weekly_reports': 'Rapports hebdomadaires',
    }.entries.map((e) => Padding(padding: const EdgeInsets.only(bottom: 8), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Expanded(child: Text(e.value, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13))),
      Switch(value: settings[e.key] as bool? ?? false, onChanged: (v) => onChanged(e.key, v), activeColor: AppColors.primary),
    ]))),
  ]));
}
