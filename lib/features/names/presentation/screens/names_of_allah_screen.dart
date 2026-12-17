import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

class NameOfAllah {
  final int number;
  final String arabic;
  final String transliteration;
  final String translation;

  const NameOfAllah(
      this.number, this.arabic, this.transliteration, this.translation);
}

class NamesOfAllahScreen extends StatefulWidget {
  const NamesOfAllahScreen({super.key});

  @override
  State<NamesOfAllahScreen> createState() => _NamesOfAllahScreenState();
}

class _NamesOfAllahScreenState extends State<NamesOfAllahScreen> {
  List<NameOfAllah> _names = [];
  String _source = '';
  String _query = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final data = jsonDecode(
        await rootBundle.loadString('assets/json/names_of_allah.json'));
    setState(() {
      _source = data['source'] as String? ?? '';
      _names = (data['names'] as List)
          .map((n) => NameOfAllah(n['number'] as int, n['arabic'] as String,
              n['transliteration'] as String, n['translation'] as String))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final q = _query.toLowerCase();
    final filtered = q.isEmpty
        ? _names
        : _names
            .where((n) =>
                n.transliteration.toLowerCase().contains(q) ||
                n.translation.toLowerCase().contains(q) ||
                n.arabic.contains(_query))
            .toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: Colors.white, size: 20),
          onPressed: () => Get.back(),
        ),
        centerTitle: true,
        title: Column(
          children: [
            Text('Les 99 noms d\'Allah',
                style: AppTextStyles.heading3(color: AppColors.white)),
            Text('أسماء الله الحسنى',
                style: AppTextStyles.arabicSmall(color: AppColors.goldLight)),
          ],
        ),
      ),
      body: _names.isEmpty
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primary))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                TextField(
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search_rounded),
                    hintText: 'Rechercher un nom',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  onChanged: (v) => setState(() => _query = v.trim()),
                ),
                const SizedBox(height: 12),
                for (final n in filtered)
                  Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.cardDark : AppColors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: AppColors.gold.withValues(alpha: 0.2)),
                    ),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor:
                            AppColors.primary.withValues(alpha: 0.1),
                        child: Text('${n.number}',
                            style: AppTextStyles.bodySmall(
                                color: AppColors.primary)),
                      ),
                      title: Text(n.transliteration,
                          style: AppTextStyles.bodyLarge()),
                      subtitle:
                          Text(n.translation, style: AppTextStyles.bodySmall()),
                      trailing: Text(n.arabic,
                          textDirection: TextDirection.rtl,
                          style: AppTextStyles.arabicMedium(
                              color: AppColors.primary)),
                    ),
                  ),
                const SizedBox(height: 12),
                Text(_source, style: AppTextStyles.caption()),
                const SizedBox(height: 24),
              ],
            ),
    );
  }
}
