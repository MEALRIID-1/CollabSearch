import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';
import '../services/app_state.dart';
import '../services/api_service.dart';

class DocumentsScreen extends StatelessWidget {
  const DocumentsScreen({super.key});
  @override
  Widget build(BuildContext context) => Consumer<DocumentsState>(
      builder: (_, state, __) => SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              PageHeader(
                  title: 'Documents',
                  subtitle: 'Stockez et partagez vos fichiers',
                  action: GradientButton(
                      label: 'Téléverser',
                      icon: Icons.upload_rounded,
                      onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text(
                                  'Utilisez l\'API REST pour uploader des fichiers'),
                              behavior: SnackBarBehavior.floating)))),
              const SizedBox(height: 20),
              if (state.loading && state.documents.isEmpty)
                const LoadingWidget()
              else ...[
                if (state.stats != null) ...[
                  _StorageCard(stats: state.stats!),
                  const SizedBox(height: 14),
                  _TypeStats(stats: state.stats!)
                ],
                const SizedBox(height: 20),
                const SectionHeader(title: 'Fichiers récents'),
                const SizedBox(height: 12),
                if (state.documents.isEmpty)
                  const EmptyWidget(
                      message: 'Aucun document',
                      icon: Icons.description_outlined)
                else
                  ...state.documents.map((d) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _DocRow(doc: d, state: state))),
              ],
            ]),
          ));
}

class _StorageCard extends StatelessWidget {
  final Map<String, dynamic> stats;
  const _StorageCard({required this.stats});
  @override
  Widget build(BuildContext context) {
    final total = (stats['total_size'] as num?)?.toInt() ?? 0;
    final ratio = (total / (100.0 * 1024 * 1024 * 1024)).clamp(0.0, 1.0);
    return AppCard(
        child: Row(children: [
      Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Stockage utilisé',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
        const SizedBox(height: 8),
        Text(stats['total_size_formatted'] ?? '0 B',
            style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 26,
                fontWeight: FontWeight.bold)),
        Text('sur 100 GB · ${stats['total_count'] ?? 0} fichiers',
            style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
        const SizedBox(height: 10),
        ProgressBar(value: ratio, height: 8),
        Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text('${(ratio * 100).toStringAsFixed(1)}% utilisé',
                style:
                    const TextStyle(color: AppColors.textMuted, fontSize: 11))),
      ])),
      const SizedBox(width: 30),
      _StoragePie(stats: stats),
    ]));
  }
}

class _StoragePie extends StatelessWidget {
  final Map<String, dynamic> stats;
  const _StoragePie({required this.stats});
  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _bar('PDF', stats['pdf_count'] ?? 0, AppColors.danger),
        _bar('Word', stats['word_count'] ?? 0, AppColors.info),
        _bar('Excel', stats['excel_count'] ?? 0, AppColors.secondary),
        _bar('Figma', stats['figma_count'] ?? 0, AppColors.warning),
        _bar('Autre', stats['autre_count'] ?? 0, AppColors.textMuted),
      ]);
  Widget _bar(String t, int n, Color c) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(children: [
        Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
                color: c, borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 8),
        SizedBox(
            width: 44,
            child: Text(t,
                style: const TextStyle(
                    color: AppColors.textSecondary, fontSize: 12))),
        Text('$n',
            style:
                TextStyle(color: c, fontSize: 13, fontWeight: FontWeight.bold)),
      ]));
}

class _TypeStats extends StatelessWidget {
  final Map<String, dynamic> stats;
  const _TypeStats({required this.stats});
  @override
  Widget build(BuildContext context) {
    final types = [
      {
        'type': 'PDF',
        'count': stats['pdf_count'] ?? 0,
        'color': AppColors.danger,
        'icon': Icons.picture_as_pdf_rounded
      },
      {
        'type': 'Word',
        'count': stats['word_count'] ?? 0,
        'color': AppColors.info,
        'icon': Icons.description_rounded
      },
      {
        'type': 'Excel',
        'count': stats['excel_count'] ?? 0,
        'color': AppColors.secondary,
        'icon': Icons.table_chart_rounded
      },
      {
        'type': 'Image',
        'count': stats['image_count'] ?? 0,
        'color': AppColors.warning,
        'icon': Icons.image_rounded
      },
    ];
    return Row(
      children: types.map((t) {
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.only(right: 10),
            child: AppCard(
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: (t['color'] as Color).withOpacity(0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      t['icon'] as IconData,
                      color: t['color'] as Color,
                      size: 17,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${t['count']}',
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        t['type'] as String,
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _DocRow extends StatelessWidget {
  final dynamic doc;
  final DocumentsState state;
  const _DocRow({required this.doc, required this.state});

  Color get _color {
    switch (doc['file_type']) {
      case 'PDF':
        return AppColors.danger;
      case 'Word':
        return AppColors.info;
      case 'Excel':
        return AppColors.secondary;
      case 'Image':
        return AppColors.warning;
      default:
        return AppColors.textMuted;
    }
  }

  IconData get _icon {
    switch (doc['file_type']) {
      case 'PDF':
        return Icons.picture_as_pdf_rounded;
      case 'Word':
        return Icons.description_rounded;
      case 'Excel':
        return Icons.table_chart_rounded;
      case 'Image':
        return Icons.image_rounded;
      default:
        return Icons.insert_drive_file_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final owner = doc['owner'] as Map?;
    final project = doc['project'] as Map?;
    return AppCard(
        child: Row(children: [
      Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
              color: _color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(9)),
          child: Icon(_icon, color: _color, size: 20)),
      const SizedBox(width: 14),
      Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(doc['name'] ?? '',
            style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w500)),
        Text(
            '${project?['name'] ?? 'Sans projet'} · ${owner != null ? '${owner['first_name']} ${owner['last_name']}' : ''}',
            style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
      ])),
      const SizedBox(width: 14),
      Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
        Text(doc['file_size_formatted'] ?? '',
            style:
                const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
        Text(doc['updated_at'] ?? '',
            style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
      ]),
      const SizedBox(width: 14),
      _btn(
          Icons.download_rounded,
          () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content:
                  Text('URL: ${DocumentsService.getDownloadUrl(doc['id'])}'),
              behavior: SnackBarBehavior.floating,
              backgroundColor: AppColors.primary))),
      const SizedBox(width: 6),
      _btn(Icons.delete_outline_rounded, () => state.delete(doc['id']),
          color: AppColors.danger),
    ]));
  }

  Widget _btn(IconData icon, VoidCallback onTap,
          {Color? color}) =>
      GestureDetector(
          onTap: onTap,
          child: Container(
              padding: const EdgeInsets.all(7),
              decoration:
                  BoxDecoration(
                      color: AppColors.bgCardLight,
                      borderRadius: BorderRadius.circular(7)),
              child: Icon(icon,
                  color: color ?? AppColors.textSecondary, size: 16)));
}
