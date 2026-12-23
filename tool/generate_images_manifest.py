#!/usr/bin/env python3
"""يولّد lib/data/category_images.dart و assets/images/CREDITS.md من الملفات الموجودة.

الملفات اسمها <slug>-<n>.jpg. السكربت بيجمعهم لكل قسم ويرتّبهم،
وبيكتب كمان جدول التراخيص من /tmp/credits_multi.json لو موجود.
"""
import json, os, re

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
IMG = os.path.join(ROOT, 'assets', 'images')
OUT = os.path.join(ROOT, 'lib', 'data', 'category_images.dart')
CREDITS = os.path.join(IMG, 'CREDITS.md')

SLUGS = [
    ('gym', 'جيم'), ('pharmacy', 'صيدلية'), ('restaurant', 'مطعم'), ('cafe', 'كافيه'),
    ('supermarket', 'سوبر ماركت'), ('barber', 'حلاق'), ('bakery', 'مخبز'), ('mobile', 'موبايلات'),
    ('clothing', 'ملابس'), ('mechanic', 'ميكانيكي'), ('electronics', 'إلكترونيات'),
    ('satellite', 'دش ورسيفرات'), ('houseware', 'أدوات منزلية'), ('plumbing', 'أدوات صحية'),
    ('stationery', 'مكتبات وطباعة'), ('computer', 'كمبيوتر'), ('appliance', 'أجهزة كهربائية'),
    ('tyre', 'كاوتش وبطاريات'), ('other', 'أخرى'),
]

files = os.listdir(IMG)
lines = []
for slug, ar in SLUGS:
    found = sorted(
        [f for f in files if re.match(r'^%s-\d+\.jpg$' % re.escape(slug), f)],
        key=lambda f: int(re.search(r'-(\d+)\.jpg$', f).group(1)),
    )
    if not found:
        continue
    paths = ', '.join("'assets/images/%s'" % f for f in found)
    lines.append("  %s: <String>[%s]," % ("'%s'" % ar, paths))

body = """import 'shops_data.dart';
import '../models/shop.dart';

// صور توضيحية لكل قسم (مش صور المحلات نفسها).
// الملف ده بيتولّد من tool/generate_images_manifest.py — متعدّلوش بإيد.
// كل قسم ليه أكتر من صورة، والمحلات اللي جنب بعض في نفس القسم
// بتاخد صور مختلفة (بالترتيب جوه القسم).
// التراخيص في assets/images/CREDITS.md وفي شاشة "عن الدليل".

const Map<String, List<String>> categoryImages = <String, List<String>>{
%s
};

/// صورة القسم التوضيحية للمحل، أو null لو مفيش صور حرة للقسم ده.
/// الاختيار بيدور على المحلات في نفس القسم عشان الجيران ما ياخدوش نفس الصورة.
String? imageForShop(Shop shop) {
  final List<String>? list = categoryImages[shop.category];
  if (list == null || list.isEmpty) {
    return null;
  }
  final List<Shop> same = shops.where((Shop s) => s.category == shop.category).toList();
  final int i = same.indexOf(shop);
  return list[(i < 0 ? 0 : i) %% list.length];
}

const String imageCredit = 'صور توضيحية من Wikimedia Commons بتراخيص حرة';
""" % '\n'.join(lines)

open(OUT, 'w', encoding='utf-8').write(body)
print('wrote', OUT, 'categories', len(lines))

cred_path = '/tmp/credits_multi.json'
if os.path.exists(cred_path):
    credits = json.load(open(cred_path, encoding='utf-8'))
    rows = ["# تراخيص الصور", "",
            "صور توضيحية لكل قسم (مش صور المحلات نفسها)، من Wikimedia Commons بتراخيص حرة.", "",
            "| الملف | القسم | الملف على Commons | الترخيص | المؤلف | المصدر |",
            "|---|---|---|---|---|---|"]
    for key in sorted(credits):
        c = credits[key]
        rows.append("| `%s.jpg` | %s | %s | %s | %s | %s |" % (
            key, c['category'], c['file'].replace('|', '/'), c['license'],
            (c.get('artist') or '').replace('|', '/')[:60], c['page']))
    open(CREDITS, 'w', encoding='utf-8').write('\n'.join(rows) + '\n')
    print('wrote', CREDITS, len(credits), 'credits')
