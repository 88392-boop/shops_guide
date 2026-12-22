import 'package:flutter/material.dart';

import '../data/category_images.dart';
import '../data/shops_data.dart';
import '../theme/app_theme.dart';
import '../widgets/glass.dart';

/// محتوى شاشة "عن الدليل": مصادر البيانات، وحدودها، وتراخيص الصور.
class AboutContent extends StatelessWidget {
  const AboutContent({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 130),
      children: <Widget>[
        const SectionLabel('عن الدليل'),
        const SizedBox(height: 12),
        GlassCard(
          radius: 24,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                '${shops.length} محل وخدمة في الطالبية وفيصل والهرم، بأرقام وعناوين من أدلة محلات منشورة.',
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.text,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'البحث بيفهم الاسم والقسم والوصف والكلمات المرتبطة، زي "دش" أو "سباكة".',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.muted,
                  height: 1.6,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        GlassCard(
          radius: 24,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const SectionLabel('المسافة والوقت'),
              const SizedBox(height: 8),
              const Text(
                'إحداثيات كل محل تقريبية، اتجابت من عنوانه على الخريطة (OpenStreetMap / Nominatim) وقت بناء التطبيق. '
                'عشان كده المسافة خط مباشر، والوقت تقدير على متوسط سرعة داخل البلد. '
                'الاتنين مكتوب عليهم "تقريبي"، والمحل اللي إحداثياته مش متأكد منها بيظهر "المسافة غير متاحة".',
                style: TextStyle(fontSize: 12, color: AppColors.muted, height: 1.65),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        GlassCard(
          radius: 24,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const SectionLabel('الصور'),
              const SizedBox(height: 8),
              const Text(
                'الصور توضيحية لكل قسم، مش صور المحلات نفسها، ومكتوب عليها "صورة توضيحية" في صفحة المحل. '
                '$imageCredit.',
                style: TextStyle(fontSize: 12, color: AppColors.muted, height: 1.65),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        GlassCard(
          radius: 24,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const SectionLabel('ملاحظة مهمة'),
              const SizedBox(height: 8),
              const Text(
                'الأرقام والمواعيد والعناوين ممكن تتغير مع الوقت. اتصل بالمحل قبل ما تروح. '
                'التطبيق مش مسؤول عن أي تغيير في بيانات المحلات.',
                style: TextStyle(fontSize: 12, color: AppColors.text, height: 1.65),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.ink,
      body: Stack(
        children: <Widget>[
          const AppBackdrop(),
          SafeArea(
            child: Column(
              children: <Widget>[
                const Padding(
                  padding: EdgeInsets.fromLTRB(20, 16, 20, 4),
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      'عن الدليل',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppColors.text,
                      ),
                    ),
                  ),
                ),
                const Expanded(child: AboutContent()),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
