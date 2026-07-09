import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kurs_yonetim_sistemi/core/models/app_data_model.dart';
import 'package:kurs_yonetim_sistemi/core/services/data_service.dart';
import 'package:kurs_yonetim_sistemi/core/theme/app_theme.dart';
import 'package:kurs_yonetim_sistemi/features/dashboard/models/rule_settings_model.dart';
import 'package:kurs_yonetim_sistemi/features/dashboard/providers/entity_data_provider.dart';
import 'package:kurs_yonetim_sistemi/features/dashboard/widgets/content/rules_form_page.dart';

class SartlarManagementPage extends ConsumerStatefulWidget {
  const SartlarManagementPage({super.key});

  @override
  ConsumerState<SartlarManagementPage> createState() => _SartlarManagementPageState();
}

class _SartlarManagementPageState extends ConsumerState<SartlarManagementPage> {
  @override
  Widget build(BuildContext context) {
    final sartlar = ref.watch(sartlarProvider);

    return FutureBuilder<AppDataModel>(
      future: DataService.loadAppData(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 48, color: Colors.red),
                const SizedBox(height: 16),
                Text(
                  'Veri yüklenirken hata oluştu',
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ],
            ),
          );
        }

        final texts = snapshot.data!.uiTexts.entityListPage;

        return Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Şartlar Yönetimi',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Toplam ${sartlar.length} şart kaydı',
                          style: const TextStyle(color: AppTheme.textSecondary),
                        ),
                      ],
                    ),
                    FilledButton.icon(
                      onPressed: () => _showAddSartDialog(),
                      icon: const Icon(Icons.add),
                      label: const Text('Yeni Şart'),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: sartlar.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.rule_outlined, size: 64, color: Colors.grey[400]),
                            const SizedBox(height: 16),
                            Text(
                              texts.emptyMessage,
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: sartlar.length,
                        itemBuilder: (context, index) {
                          final sart = sartlar[index];
                          return _SartCard(
                            sart: sart,
                            index: index,
                            onEdit: () => _showEditSartDialog(index, sart),
                            onDelete: () => _deleteSart(index),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showAddSartDialog() {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600, maxHeight: 700),
          child: RulesFormPage(
            title: 'Yeni Şart Ekle',
            subtitle: 'Kurs katılım şartlarını tanımlayın',
            provider: StateProvider<RuleSettingsModel?>((ref) => null),
          ),
        ),
      ),
    ).then((_) {
      final newSart = ref.read(StateProvider<RuleSettingsModel?>((ref) => null));
      if (newSart != null) {
        ref.read(sartlarProvider.notifier).addSart(newSart);
      }
    });
  }

  void _showEditSartDialog(int index, RuleSettingsModel sart) {
    final tempProvider = StateProvider<RuleSettingsModel?>((ref) => sart);
    
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600, maxHeight: 700),
          child: RulesFormPage(
            title: 'Şart Düzenle',
            subtitle: 'Kurs katılım şartlarını güncelleyin',
            provider: tempProvider,
          ),
        ),
      ),
    ).then((_) {
      final updatedSart = ref.read(tempProvider);
      if (updatedSart != null) {
        ref.read(sartlarProvider.notifier).updateSart(index, updatedSart);
      }
    });
  }

  void _deleteSart(int index) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Şartı Sil'),
        content: const Text('Bu şartı silmek istediğinize emin misiniz?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('İptal'),
          ),
          FilledButton(
            onPressed: () {
              ref.read(sartlarProvider.notifier).removeSart(index);
              Navigator.pop(context);
            },
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Sil'),
          ),
        ],
      ),
    );
  }
}

class _SartCard extends StatelessWidget {
  final RuleSettingsModel sart;
  final int index;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _SartCard({
    required this.sart,
    required this.index,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Şart #${index + 1}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit_outlined),
                      onPressed: onEdit,
                      tooltip: 'Düzenle',
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: onDelete,
                      tooltip: 'Sil',
                      color: Colors.red,
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _InfoChip(label: 'Yaş: ${sart.minYas}-${sart.maxYas}'),
                _InfoChip(label: 'Kontenjan: ${sart.kontenjan}'),
                _InfoChip(label: 'Cinsiyet: ${sart.cinsiyet}'),
                _InfoChip(label: 'Seviye: ${sart.seviye}'),
                _StatusChip(aktif: sart.aktif),
              ],
            ),
            if (sart.aciklama.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                sart.aciklama,
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 14,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final String label;

  const _InfoChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(label),
      backgroundColor: AppTheme.primary.withValues(alpha: 0.08),
      labelStyle: const TextStyle(fontSize: 12),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final bool aktif;

  const _StatusChip({required this.aktif});

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(aktif ? 'Aktif' : 'Pasif'),
      backgroundColor: aktif ? Colors.green.withValues(alpha: 0.15) : Colors.grey.withValues(alpha: 0.15),
      labelStyle: TextStyle(
        fontSize: 12,
        color: aktif ? Colors.green : Colors.grey,
      ),
    );
  }
}
