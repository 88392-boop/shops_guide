import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:shops_guide/data/shops_data.dart';
import 'package:shops_guide/main.dart';

void main() {
  testWidgets('التطبيق بيفتح وبيعرض عدد المحلات الفعلي',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ShopsApp());
    await tester.pumpAndSettle();

    expect(find.text('دليل محلات المنطقة'), findsOneWidget);
    expect(find.text('عدد المحلات: ${shops.length}'), findsOneWidget);
    expect(find.text('زومبا جيم'), findsOneWidget);
  });

  testWidgets('البحث بكلمة صيدلية بيعرض الصيدليات',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ShopsApp());
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'صيدلية');
    await tester.pumpAndSettle();

    expect(find.text('عدد المحلات: 5'), findsOneWidget);
    expect(find.text('صيدلية عبد الكريم'), findsOneWidget);
  });

  testWidgets('البحث بوصف دش يلاقي محلات الدش حتى لو الاسم مختلف',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ShopsApp());
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'محتاج محل دش');
    await tester.pumpAndSettle();

    expect(find.text('كونكشن'), findsOneWidget);
    expect(find.text('دريم سات'), findsOneWidget);
    expect(find.text('عدد المحلات: 0'), findsNothing);
  });

  testWidgets('البحث بوصف سباكة يلاقي محلات الأدوات الصحية',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ShopsApp());
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'سباكة وحنفيات');
    await tester.pumpAndSettle();

    expect(find.text('المصطفى للأدوات الصحية'), findsOneWidget);
    expect(find.text('عدد المحلات: 0'), findsNothing);
  });

  testWidgets('البحث بكلمة غلط بيعرض رسالة مفيش نتايج',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ShopsApp());
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'كورة');
    await tester.pumpAndSettle();

    expect(find.text('عدد المحلات: 0'), findsOneWidget);
    expect(find.text('مفيش نتايج مطابقة'), findsOneWidget);
  });

  testWidgets('الدوس على محل بيفتح شاشة التفاصيل بزرار الاتصال',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ShopsApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('زومبا جيم'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('العنوان'), 250,
        scrollable: find.byType(Scrollable).last);
    expect(find.text('العنوان'), findsOneWidget);
    expect(find.text('التليفون'), findsOneWidget);
    expect(find.textContaining('اتصل بالمحل'), findsOneWidget);
    expect(find.text('المسافة والوقت المتوقع'), findsOneWidget);
    expect(find.text('صورة توضيحية للقسم'), findsOneWidget);
  });

  testWidgets('الناف بار بيفتح تبويب الأقسام وتبويب عن الدليل',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ShopsApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('الأقسام'));
    await tester.pumpAndSettle();
    expect(find.text('اختار القسم'), findsOneWidget);

    await tester.tap(find.text('الدليل'));
    await tester.pumpAndSettle();
    expect(find.text('عن الدليل'), findsOneWidget);
  });

  testWidgets('اختيار قسم من شريط الأقسام بيفلتر القائمة',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ShopsApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('كافيه').first);
    await tester.pumpAndSettle();

    expect(find.text('زومبا جيم'), findsNothing);
    expect(find.text('عدد المحلات: 0'), findsNothing);
  });
}
