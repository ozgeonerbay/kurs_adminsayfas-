import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kurs_yonetim_sistemi/core/models/app_data_model.dart';
import 'package:kurs_yonetim_sistemi/core/services/data_service.dart';
import 'package:kurs_yonetim_sistemi/core/theme/app_theme.dart';

class EntityListPage extends ConsumerStatefulWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final dynamic provider;

  const EntityListPage({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.provider,
  });

  @override
  ConsumerState<EntityListPage> createState() => _EntityListPageState();
}

class _EntityListPageState extends ConsumerState<EntityListPage> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
        final providerValue = ref.watch(widget.provider);

        // Handle both StateNotifierProvider and FutureProvider
        if (providerValue is AsyncValue) {
          return (providerValue as AsyncValue<List<String>>).when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stack) => Center(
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
            ),
            data: (items) => _buildContent(context, texts, items, false),
          );
        } else {
          return _buildContent(context, texts, providerValue as List<String>, true);
        }
      },
    );
  }

  Widget _buildContent(BuildContext context, EntityListPageTexts texts, List<String> items, bool isEditable) {
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Icon(widget.icon, color: AppTheme.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        widget.subtitle,
                        style: const TextStyle(color: AppTheme.textSecondary),
                      ),
                    ],
                  ),
                ),
                if (isEditable)
                  FilledButton.icon(
                    onPressed: () => _showAddDialog(context, texts),
                    icon: const Icon(Icons.add, size: 18),
                    label: Text(texts.addButton),
                  ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: items.isEmpty
                ? Center(
                    child: Text(
                      texts.emptyMessage,
                      style: const TextStyle(color: AppTheme.textSecondary),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: items.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final item = items[index];
                      return ListTile(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                          side: const BorderSide(color: AppTheme.border),
                        ),
                        leading: CircleAvatar(
                          backgroundColor:
                              AppTheme.primary.withValues(alpha: 0.1),
                          child: Icon(
                            widget.icon,
                            color: AppTheme.primary,
                            size: 18,
                          ),
                        ),
                        title: Text(
                          item,
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                        trailing: isEditable ? IconButton(
                          icon: const Icon(
                            Icons.delete_outline,
                            color: Colors.redAccent,
                            size: 20,
                          ),
                          onPressed: () {
                            // Only try to remove if provider has a notifier (StateNotifierProvider)
                            try {
                              ref.read(widget.provider.notifier).remove(item);
                            } catch (e) {
                              // FutureProvider doesn't have notifier, skip remove
                            }
                          },
                        ) : null,
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  void _showAddDialog(BuildContext context, EntityListPageTexts texts) {
    _controller.clear();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('${widget.title} ${texts.addDialogTitle}'),
        content: TextField(
          controller: _controller,
          decoration: InputDecoration(
            labelText: widget.title,
            border: const OutlineInputBorder(),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(texts.cancelButton),
          ),
          FilledButton(
            onPressed: () {
              final text = _controller.text.trim();
              if (text.isEmpty) return;
              // Only try to add if provider has a notifier (StateNotifierProvider)
              try {
                ref.read(widget.provider.notifier).add(text);
              } catch (e) {
                // FutureProvider doesn't have notifier, skip add
              }
              Navigator.pop(ctx);
            },
            child: Text(texts.saveButton),
          ),
        ],
      ),
    );
  }
}
