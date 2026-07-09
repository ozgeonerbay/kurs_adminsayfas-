import 'package:flutter/material.dart';

class AppTopBar extends StatelessWidget {
  final String activeTitle;
  final VoidCallback onExportJson;

  const AppTopBar({
    super.key,
    required this.activeTitle,
    required this.onExportJson,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 70,
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Kurs Yönetimi / $activeTitle',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E293B),
            ),
          ),
          ElevatedButton.icon(
            onPressed: onExportJson,
            icon: const Icon(Icons.code, size: 16),
            label: const Text('JSON Çıktısını Al'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1E293B),
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
