import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

// ── Card ──────────────────────────────────────────────────────────────────
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final Color? color;
  const AppCard({super.key, required this.child, this.padding, this.color});
  @override
  Widget build(BuildContext context) => Container(
    padding: padding ?? const EdgeInsets.all(16),
    decoration: BoxDecoration(color: color ?? AppColors.bgCard, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
    child: child,
  );
}

// ── Avatar ────────────────────────────────────────────────────────────────
class AvatarWidget extends StatelessWidget {
  final String initials;
  final String colorHex;
  final double size;
  const AvatarWidget({super.key, required this.initials, required this.colorHex, this.size = 36});
  @override
  Widget build(BuildContext context) {
    final color = hexToColor(colorHex);
    return Container(
      width: size, height: size,
      decoration: BoxDecoration(color: color.withOpacity(0.2), shape: BoxShape.circle, border: Border.all(color: color.withOpacity(0.5), width: 1.5)),
      child: Center(child: Text(initials, style: TextStyle(color: color, fontSize: size * 0.33, fontWeight: FontWeight.w700))),
    );
  }
}

// ── Badge ─────────────────────────────────────────────────────────────────
class StatusBadge extends StatelessWidget {
  final String label;
  final Color color;
  const StatusBadge({super.key, required this.label, required this.color});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(20), border: Border.all(color: color.withOpacity(0.3))),
    child: Text(label, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600)),
  );
}

// ── Progress Bar ──────────────────────────────────────────────────────────
class ProgressBar extends StatelessWidget {
  final double value;
  final Color? color;
  final double height;
  const ProgressBar({super.key, required this.value, this.color, this.height = 6});
  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(height),
    child: LinearProgressIndicator(
      value: value.clamp(0.0, 1.0),
      backgroundColor: AppColors.bgCardLight,
      valueColor: AlwaysStoppedAnimation<Color>(color ?? AppColors.primary),
      minHeight: height,
    ),
  );
}

// ── Section Header ────────────────────────────────────────────────────────
class SectionHeader extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;
  const SectionHeader({super.key, required this.title, this.actionLabel, this.onAction});
  @override
  Widget build(BuildContext context) => Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
    Text(title, style: const TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w600)),
    if (actionLabel != null) TextButton(onPressed: onAction, child: Text(actionLabel!, style: const TextStyle(color: AppColors.primary, fontSize: 12))),
  ]);
}

// ── Priority Badge ────────────────────────────────────────────────────────
class PriorityBadge extends StatelessWidget {
  final String priority;
  const PriorityBadge({super.key, required this.priority});
  Color get _color { switch (priority.toLowerCase()) { case 'critique': return AppColors.danger; case 'haute': return AppColors.warning; case 'moyenne': return AppColors.info; default: return AppColors.textMuted; } }
  @override Widget build(BuildContext context) => StatusBadge(label: priority, color: _color);
}

// ── Task Status Badge ─────────────────────────────────────────────────────
class TaskStatusBadge extends StatelessWidget {
  final String status;
  const TaskStatusBadge({super.key, required this.status});
  Color get _color { switch (status.toLowerCase()) { case 'terminée': return AppColors.secondary; case 'en cours': return AppColors.primary; default: return AppColors.textMuted; } }
  @override Widget build(BuildContext context) => StatusBadge(label: status, color: _color);
}

// ── Gradient Button ───────────────────────────────────────────────────────
class GradientButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onTap;
  final bool loading;
  final List<Color>? colors;
  const GradientButton({super.key, required this.label, this.icon, this.onTap, this.loading = false, this.colors});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: loading ? null : onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: colors ?? [AppColors.primary, AppColors.primaryDark]),
        borderRadius: BorderRadius.circular(10),
        boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 3))],
      ),
      child: loading
        ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
        : Row(mainAxisSize: MainAxisSize.min, children: [
            if (icon != null) ...[Icon(icon, color: Colors.white, size: 16), const SizedBox(width: 7)],
            Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13)),
          ]),
    ),
  );
}

// ── Form Field ────────────────────────────────────────────────────────────
class AppTextField extends StatelessWidget {
  final String label;
  final TextEditingController? controller;
  final String? hint;
  final IconData? icon;
  final bool obscure;
  final Widget? suffix;
  final int maxLines;
  final bool enabled;
  final ValueChanged<String>? onChanged;
  const AppTextField({super.key, required this.label, this.controller, this.hint, this.icon, this.obscure = false, this.suffix, this.maxLines = 1, this.enabled = true, this.onChanged});
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w500)),
    const SizedBox(height: 7),
    Container(
      decoration: BoxDecoration(
        color: enabled ? AppColors.bgDark : AppColors.bgDark.withOpacity(0.5),
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(children: [
        if (icon != null) Padding(padding: const EdgeInsets.only(left: 12), child: Icon(icon, color: AppColors.textMuted, size: 16)),
        Expanded(child: TextField(
          controller: controller,
          obscureText: obscure,
          maxLines: maxLines,
          enabled: enabled,
          onChanged: onChanged,
          style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
          decoration: InputDecoration(hintText: hint, hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 13), border: InputBorder.none, contentPadding: EdgeInsets.symmetric(horizontal: icon != null ? 10 : 14, vertical: 12)),
        )),
        if (suffix != null) Padding(padding: const EdgeInsets.only(right: 8), child: suffix!),
      ]),
    ),
  ]);
}

// ── Dropdown Field ────────────────────────────────────────────────────────
class AppDropdown extends StatelessWidget {
  final String label;
  final String value;
  final List<String> items;
  final ValueChanged<String?> onChanged;
  const AppDropdown({super.key, required this.label, required this.value, required this.items, required this.onChanged});
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w500)),
    const SizedBox(height: 7),
    Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(color: AppColors.bgDark, borderRadius: BorderRadius.circular(9), border: Border.all(color: AppColors.border)),
      child: DropdownButtonHideUnderline(child: DropdownButton<String>(
        value: value, dropdownColor: AppColors.bgCard, isExpanded: true,
        style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
        items: items.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
        onChanged: onChanged,
      )),
    ),
  ]);
}

// ── Page Header ───────────────────────────────────────────────────────────
class PageHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget? action;
  const PageHeader({super.key, required this.title, required this.subtitle, this.action});
  @override
  Widget build(BuildContext context) => Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, crossAxisAlignment: CrossAxisAlignment.start, children: [
    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(color: AppColors.textPrimary, fontSize: 22, fontWeight: FontWeight.bold)),
      const SizedBox(height: 4),
      Text(subtitle, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
    ]),
    if (action != null) action!,
  ]);
}

// ── Loading / Error ───────────────────────────────────────────────────────
class LoadingWidget extends StatelessWidget {
  const LoadingWidget({super.key});
  @override Widget build(BuildContext context) => const Center(child: CircularProgressIndicator(color: AppColors.primary));
}

class EmptyWidget extends StatelessWidget {
  final String message;
  final IconData? icon;
  const EmptyWidget({super.key, required this.message, this.icon});
  @override
  Widget build(BuildContext context) => Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
    Icon(icon ?? Icons.inbox_outlined, color: AppColors.textMuted, size: 44),
    const SizedBox(height: 12),
    Text(message, style: const TextStyle(color: AppColors.textMuted, fontSize: 14)),
  ]));
}
