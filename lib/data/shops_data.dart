import 'package:flutter/material.dart';

import '../models/shop.dart';

// ============================================================
//  بيانات محلات حقيقية في الطالبية (بين فيصل والهرم) - الجيزة
//
//  كل محل هنا موجود فعلاً، والاسم والعنوان والتليفون
//  متأخدين من أدلة محلات منشورة على النت، ومكتوب فوق كل
//  مجموعة اسم الدليل اللي جبنا منه البيانات.
//
//  ملاحظتين مهمين بصراحة:
//  1) التقييم (rating) = 0 معناها مفيش تقييم متأكد منه،
//     مش يعني إن المحل وحش. عشان كده شاشة التفاصيل
//     مش بتعرض النجمة لو التقييم صفر.
//  2) المواعيد (hours) فاضية لنفس السبب: مفيش مصدر منشور
//     للمواعيد، فمكتبناش حاجة من عندنا.
//
//  الإحداثيات (lat/lng): تقريبية، اتجابت من عنوان المحل على
//  OpenStreetMap / Nominatim وقت البناء (طلب واحد كل ثانية).
//  أي مطابقة وقعت برّه نطاق الطالبية/فيصل/الهرم (أكتر من 5 كم من
//  مركز المنطقة) اترمت، والمحل سايب من غير إحداثيات بدل ما نخترع
//  رقم. اللي مالوش lat/lng التطبيق بيقول عليه "المسافة غير متاحة".
//
//  geoLevel: 'street' معناها إن الإحداثيات نقطة شارع مشتركة بين أكتر
//  من محل (Nominatim بيرجع الشارع مش العقار)، فالمسافة أخشن. 'address'
//  معناها إن النقطة خاصة بالمحل لوحده في نتيجة البحث.
//
//  ملاحظة قديمة عن الإحداثيات: مفيش إحداثيات متأكد منها لكل محل، عشان
//  أدلة المحلات بتنشر العنوان والتليفون بس من غير نقطة
//  على الخريطة. عشان كده سايبينها null، والمكان بيتحدد
//  من العنوان المكتوب. لو جبت إحداثيات محل من خرايطة
//  جوجل، حطها في lat و lng.
// ============================================================

// الأقسام اللي بتظهر في الشريط اللي فوق
const List<String> categories = [
  'الكل',
  'جيم',
  'صيدلية',
  'مطعم',
  'كافيه',
  'سوبر ماركت',
  'حلاق',
  'مخبز',
  'موبايلات',
  'ملابس',
  'ميكانيكي',
  'إلكترونيات',
  'دش ورسيفرات',
  'أدوات منزلية',
  'أدوات صحية',
  'مكتبات وطباعة',
  'كمبيوتر',
  'أجهزة كهربائية',
  'كاوتش وبطاريات',
  'أخرى',
];

// قائمة المحلات (كلها في الذاكرة، مفيش إنترنت ولا سيرفر)
const List<Shop> shops = [
  // ---------------- جيم ----------------
  // المصدر: gyms1.com
  Shop(
    name: 'زومبا جيم',
    category: 'جيم',
    address: '١٤٦ ش الشهيد أحمد حمدي، متفرع من ميدان الساعة، الطالبية، فيصل',
    phone: '01110590141',
    // إحداثيات تقريبية من العنوان (Nominatim)
    lat: 30.010994,
    lng: 31.180736,
    geoLevel: 'street',
    hours: '',
    rating: 0,
  ),

  // ---------------- صيدليات ----------------
  // المصدر: egmaps.com (الطالبية) + to-all.com (صيدليات فيصل)
  Shop(
    name: 'صيدلية عبد الكريم',
    category: 'صيدلية',
    address: '٩ ش المدرس، عثمان محرم، الطالبية',
    phone: '01224682608',
    // إحداثيات تقريبية من العنوان (Nominatim)
    lat: 29.991096,
    lng: 31.184315,
    geoLevel: 'address',
    hours: '',
    rating: 0,
  ),
  Shop(
    name: 'صيدليات وائل سمير',
    category: 'صيدلية',
    address: '٣٠٠ ش الهرم، عمارات منتصر، الطالبية، الهرم',
    phone: '01000048472',
    // إحداثيات تقريبية من العنوان (Nominatim)
    lat: 30.003187,
    lng: 31.185263,
    geoLevel: 'street',
    hours: '',
    rating: 0,
  ),
  Shop(
    name: 'صيدليات أسامة وأحمد',
    category: 'صيدلية',
    address: 'ش الطالبية، عند شارع الملك فيصل',
    phone: '0235850505',
    // إحداثيات تقريبية من العنوان (Nominatim)
    lat: 30.001773,
    lng: 31.18095,
    geoLevel: 'street',
    hours: '',
    rating: 0,
  ),
  Shop(
    name: 'صيدلية الأجزاخانة',
    category: 'صيدلية',
    address: '١٩٥ ش فيصل، الطوابق، أمام مطعم الشبراوي',
    phone: '0237806242',
    // إحداثيات تقريبية من العنوان (Nominatim)
    lat: 29.990195,
    lng: 31.134804,
    geoLevel: 'street',
    hours: '',
    rating: 0,
  ),
  Shop(
    name: 'صيدلية سفنكس',
    category: 'صيدلية',
    address: '١٣٣ ش الملك فيصل',
    phone: '0233839402',
    // إحداثيات تقريبية من العنوان (Nominatim)
    lat: 29.992028,
    lng: 31.141082,
    geoLevel: 'street',
    hours: '',
    rating: 0,
  ),

  // ---------------- مطاعم ----------------
  // المصدر: to-all.com (مطاعم فيصل) + egmaps.com (الهرم)
  Shop(
    name: 'مطعم حواوشي شلبي',
    category: 'مطعم',
    address: '١٤٦ ش الملك فيصل، الكوم الأخضر',
    phone: '01014813284',
    // إحداثيات تقريبية من العنوان (Nominatim)
    lat: 29.992028,
    lng: 31.141082,
    geoLevel: 'street',
    hours: '',
    rating: 0,
  ),
  Shop(
    name: 'ابن البلد',
    category: 'مطعم',
    address: '٢ ش الطالبية البحرية، أمام نادي الطالبية، فيصل',
    phone: '0235828107',
    hours: '',
    rating: 0,
  ),
  Shop(
    name: 'مطعم السلطان',
    category: 'مطعم',
    address: '٤٢ ش المنشية، الهرم',
    phone: '01114074180',
    // إحداثيات تقريبية من العنوان (Nominatim)
    lat: 30.002949,
    lng: 31.158192,
    geoLevel: 'street',
    hours: '',
    rating: 0,
  ),
  Shop(
    name: 'مطعم كافيه أفريكانو',
    category: 'مطعم',
    address: '٣٠ ش المطبعة، شارع الملك فيصل',
    phone: '01113830783',
    // إحداثيات تقريبية من العنوان (Nominatim)
    lat: 30.001257,
    lng: 31.167162,
    geoLevel: 'address',
    hours: '',
    rating: 0,
  ),
  Shop(
    name: 'بيتزا فركش',
    category: 'مطعم',
    address: '١ ش الإخلاص، محور المريوطية',
    phone: '01154111916',
    // إحداثيات تقريبية من العنوان (Nominatim)
    lat: 29.97728,
    lng: 31.158041,
    geoLevel: 'address',
    hours: '',
    rating: 0,
  ),

  // ---------------- كافيهات ----------------
  // المصدر: egmaps.com (الطالبية + الهرم)
  Shop(
    name: 'Nubian Cafe & Game',
    category: 'كافيه',
    address: 'ش العروبة الرئيسي، الطالبية، بجوار قهوة الحاج حسن',
    phone: '01156277041',
    hours: '',
    rating: 0,
  ),
  Shop(
    name: 'قهوة الحاج حسن',
    category: 'كافيه',
    address: 'ش العروبة، الطالبية',
    phone: '01124816900',
    // إحداثيات تقريبية من العنوان (Nominatim)
    lat: 29.98495,
    lng: 31.167009,
    geoLevel: 'street',
    hours: '',
    rating: 0,
  ),
  Shop(
    name: 'قهوة الفرسان',
    category: 'كافيه',
    address: 'شارع فيصل',
    phone: '',
    contactStatus: 'noPhone',
    // إحداثيات تقريبية من العنوان (Nominatim)
    lat: 29.990195,
    lng: 31.134804,
    geoLevel: 'street',
    hours: '',
    rating: 0,
  ),
  Shop(
    name: 'الخان كافيه',
    category: 'كافيه',
    address: 'ش كعابيش، الهرم',
    phone: '',
    contactStatus: 'noPhone',
    hours: '',
    rating: 0,
  ),

  // ---------------- سوبر ماركت ----------------
  // المصدر: to-all.com (سوبر ماركت فيصل)
  Shop(
    name: 'سوبر ماركت عباد الرحمن',
    category: 'سوبر ماركت',
    address: '١٨ ش عبد الهادي القوصي، المريوطية، فيصل',
    phone: '01288477708',
    hours: '',
    rating: 0,
  ),
  Shop(
    name: 'بيم ستورز فرع فيصل',
    category: 'سوبر ماركت',
    address: '٥٧/٥٨ ش الصفا والمروة، فيصل',
    phone: '01113800061',
    // إحداثيات تقريبية من العنوان (Nominatim)
    lat: 30.005554,
    lng: 31.163469,
    geoLevel: 'address',
    hours: '',
    rating: 0,
  ),
  Shop(
    name: 'أولاد رجب',
    category: 'سوبر ماركت',
    address: '٩ ش فيصل، بجوار برج الأطباء',
    phone: '19225',
    contactStatus: 'shortPhone',
    // إحداثيات تقريبية من العنوان (Nominatim)
    lat: 29.990195,
    lng: 31.134804,
    geoLevel: 'street',
    hours: '',
    rating: 0,
  ),
  Shop(
    name: 'عزب',
    category: 'سوبر ماركت',
    address: '٣٢٨ ش الملك فيصل، كفر طهرمس',
    phone: '01155867888',
    // إحداثيات تقريبية من العنوان (Nominatim)
    lat: 29.992028,
    lng: 31.141082,
    geoLevel: 'street',
    hours: '',
    rating: 0,
  ),

  // ---------------- حلاق ----------------
  // المصدر: egmaps.com
  Shop(
    name: 'صالون كويتي للرجال',
    category: 'حلاق',
    address: 'عارف السمطي، الكنيسة، الطالبية',
    phone: '01112798098',
    // إحداثيات تقريبية من العنوان (Nominatim)
    lat: 29.98734,
    lng: 31.181425,
    geoLevel: 'address',
    hours: '',
    rating: 0,
  ),

  // ---------------- مخبز ----------------
  // المصدر: egmaps.com
  Shop(
    name: 'الشبراوي',
    category: 'مخبز',
    address: 'شارع الهرم',
    phone: '',
    contactStatus: 'noPhone',
    // إحداثيات تقريبية من العنوان (Nominatim)
    lat: 30.003187,
    lng: 31.185263,
    geoLevel: 'street',
    hours: '',
    rating: 0,
  ),

  // ---------------- موبايلات ----------------
  // المصدر: yellowpages.com.eg + دليل شوية + to-all.com (محلات موبايلات فيصل)
  Shop(
    name: 'المصطفى لخدمات المحمول',
    category: 'موبايلات',
    address: '١٦ ش حي الهرم، ميدان الساعة، الطالبية، فيصل',
    phone: '01000611112',
    hours: '',
    rating: 0,
  ),
  Shop(
    name: 'المهندس لخدمات المحمول',
    category: 'موبايلات',
    address: '٧ ش المنشية، الطالبية، فيصل',
    phone: '',
    contactStatus: 'noPhone',
    // إحداثيات تقريبية من العنوان (Nominatim)
    lat: 30.002949,
    lng: 31.158192,
    geoLevel: 'street',
    hours: '',
    rating: 0,
  ),
  Shop(
    name: 'K Mobile',
    category: 'موبايلات',
    address: '٢٤٤ ش الملك فيصل',
    phone: '01151151712',
    // إحداثيات تقريبية من العنوان (Nominatim)
    lat: 29.992028,
    lng: 31.141082,
    geoLevel: 'street',
    hours: '',
    rating: 0,
  ),
  Shop(
    name: 'Dream Mobile Stores',
    category: 'موبايلات',
    address: '١ ش العشرين، فيصل',
    phone: '01033311199',
    hours: '',
    rating: 0,
  ),

  // ---------------- ملابس ----------------
  // المصدر: dalilmadina.com
  Shop(
    name: 'باذ',
    category: 'ملابس',
    address: '٤٠١ ش فيصل، الطالبية',
    phone: '01009404464',
    // إحداثيات تقريبية من العنوان (Nominatim)
    lat: 29.990195,
    lng: 31.134804,
    geoLevel: 'street',
    hours: '',
    rating: 0,
  ),
  Shop(
    name: 'أحذية أمير',
    category: 'ملابس',
    address: '١٠٤ ش المنشية',
    phone: '01281938994',
    // إحداثيات تقريبية من العنوان (Nominatim)
    lat: 30.002949,
    lng: 31.158192,
    geoLevel: 'street',
    hours: '',
    rating: 0,
  ),

  // ---------------- ميكانيكي ----------------
  // المصدر: dalilmadina.com + egmaps.com
  Shop(
    name: 'مايكل لقطع الغيار',
    category: 'ميكانيكي',
    address: '٢٢٩ ش فيصل',
    phone: '01222477138',
    // إحداثيات تقريبية من العنوان (Nominatim)
    lat: 29.990195,
    lng: 31.134804,
    geoLevel: 'street',
    hours: '',
    rating: 0,
  ),
  Shop(
    name: 'معرض أولاد الحاج عرفة السيسي للإطارات والبطاريات',
    category: 'ميكانيكي',
    address: '١٣١ ش العروبة، من عثمان محرم، الطالبية، الهرم',
    phone: '',
    contactStatus: 'noPhone',
    // إحداثيات تقريبية من العنوان (Nominatim)
    lat: 29.98495,
    lng: 31.167009,
    geoLevel: 'street',
    hours: '',
    rating: 0,
  ),
  // ---------------- إلكترونيات / خدمات / أخرى ----------------
  // المصدر: yellowpages.com.eg + دليل شوية (الاسم في الدليل: كونكشن للأقمار الصناعية)
  Shop(
    name: 'كونكشن',
    category: 'دش ورسيفرات',
    address: '٣٨٩ ش فيصل، الطالبية، بجوار قطاع الكتب',
    phone: '0235822605',
    // إحداثيات تقريبية من العنوان (Nominatim)
    lat: 29.990195,
    lng: 31.134804,
    geoLevel: 'street',
    hours: '',
    rating: 0,
    description: 'أطباق دش ورسيفرات ومستلزمات الأقمار الصناعية.',
    keywords: ['دش', 'رسيفر', 'ريسيفر', 'طبق', 'أقمار صناعية', 'تركيب دش', 'ستالايت'],
    sourceUrl: 'https://yellowpages.com.eg/ar/profile/كونكشن-للاقمار-الصناعية/173711',
  ),
  // المصدر: eg.shewaya.com
  Shop(
    name: 'بروفيشنال',
    category: 'موبايلات',
    address: '١ ش العطور، فيصل',
    phone: '01224643049',
    // إحداثيات تقريبية من العنوان (Nominatim)
    lat: 30.005983,
    lng: 31.174613,
    geoLevel: 'address',
    hours: '',
    rating: 0,
  ),
  // المصدر: yellowpages.com.eg + دليل شوية
  Shop(
    name: 'الحلبي لقطع غيار السيارات',
    category: 'ميكانيكي',
    address: '٤٠١ ش فيصل، الطالبية',
    phone: '01100901929',
    // إحداثيات تقريبية من العنوان (Nominatim)
    lat: 29.990195,
    lng: 31.134804,
    geoLevel: 'street',
    hours: '',
    rating: 0,
  ),
  // هو اللي قال عليه "العزوز" - الاسم المنشور: عزوز (أقفال).
  // المصدر: eg.shewaya.com
  Shop(
    name: 'عزوز',
    category: 'أخرى',
    address: 'ش المشربية، الطوابق، فيصل',
    phone: '01115827280',
    // إحداثيات تقريبية من العنوان (Nominatim)
    lat: 30.001074,
    lng: 31.144604,
    geoLevel: 'address',
    hours: '',
    rating: 0,
  ),


  // ---------------- دش ورسيفرات وأقمار صناعية ----------------
  // المصدر: دليل 140 - قائمة محلات الدش في فيصل
  Shop(name: 'دريم سات', category: 'دش ورسيفرات',
    address: '٣ ش د. لاشين، المريوطية، فيصل', phone: '01112763631',
    hours: '', rating: 0, description: 'أطباق دش ورسيفرات ومستلزمات استقبال القنوات.',
    keywords: ['دش', 'طبق دش', 'رسيفر', 'ريسيفر', 'أقمار صناعية', 'تركيب دش', 'ستالايت'],
    sourceUrl: 'https://dalil140.com/category/ar/satellite-receiving-equipment/giza/faisal'),
  Shop(name: 'الوكالة اليابانية للأقمار الصناعية', category: 'دش ورسيفرات',
    address: 'شارع العشرين، فيصل', phone: '0237238897',
    hours: '', rating: 0, description: 'مستلزمات الأقمار الصناعية واستقبال القنوات.',
    keywords: ['دش', 'رسيفر', 'ريسيفر', 'قنوات', 'ستالايت'],
    sourceUrl: 'https://dalil140.com/category/ar/satellite-receiving-equipment/giza/faisal'),
  Shop(name: 'المجد للأقمار الصناعية', category: 'دش ورسيفرات',
    address: 'شارع طه أبو النور، متفرع من شارع فيصل', phone: '01008973530',
    hours: '', rating: 0, description: 'أجهزة ومستلزمات استقبال القنوات الفضائية.',
    keywords: ['دش', 'رسيفر', 'طبق', 'قمر صناعي', 'ستالايت'],
    sourceUrl: 'https://dalil140.com/category/ar/satellite-receiving-equipment/giza/faisal'),
  Shop(name: 'المجد سات', category: 'دش ورسيفرات',
    address: '١١٠ شارع المنشية، فيصل', phone: '01005469598',
    // إحداثيات تقريبية من العنوان (Nominatim)
    lat: 30.002949,
    lng: 31.158192,
    geoLevel: 'street',
    hours: '', rating: 0, description: 'محل متخصص في مستلزمات الدش والرسيفرات.',
    keywords: ['دش', 'رسيفر', 'ريسيفر', 'تركيب', 'قنوات فضائية'],
    sourceUrl: 'https://dalil140.com/category/ar/satellite-receiving-equipment/giza/faisal'),
  Shop(name: 'المصرية للأقمار الصناعية', category: 'دش ورسيفرات',
    address: '٥١ شارع الجمهورية، ميدان الساعة، فيصل', phone: '01003585024',
    hours: '', rating: 0, description: 'أجهزة استقبال القنوات ومستلزمات الأقمار الصناعية.',
    keywords: ['دش', 'رسيفر', 'ستالايت', 'طبق', 'قنوات'],
    sourceUrl: 'https://dalil140.com/category/ar/satellite-receiving-equipment/giza/faisal'),
  Shop(name: 'بريفيكس للدش', category: 'دش ورسيفرات',
    address: 'شارع أبو وجيه، الطوابق، فيصل', phone: '01117097087',
    // إحداثيات تقريبية من العنوان (Nominatim)
    lat: 30.006927,
    lng: 31.156848,
    geoLevel: 'address',
    hours: '', rating: 0, description: 'أطباق دش ورسيفرات ومستلزمات استقبال.',
    keywords: ['دش', 'طبق', 'رسيفر', 'تركيب دش', 'ستالايت'],
    sourceUrl: 'https://dalil140.com/category/ar/satellite-receiving-equipment/giza/faisal'),
  Shop(name: 'العالم سات', category: 'دش ورسيفرات',
    address: 'شارع الملك فيصل، فيصل', phone: '01224980883',
    // إحداثيات تقريبية من العنوان (Nominatim)
    lat: 29.992028,
    lng: 31.141082,
    geoLevel: 'street',
    hours: '', rating: 0, description: 'مستلزمات وأجهزة استقبال القنوات الفضائية.',
    keywords: ['دش', 'رسيفر', 'ريسيفر', 'قنوات فضائية', 'ستالايت'],
    sourceUrl: 'https://dalil140.com/category/ar/satellite-receiving-equipment/giza/faisal'),
  Shop(name: 'روتانا للأقمار الصناعية', category: 'دش ورسيفرات',
    address: '١٥ شارع خلف النادي الرياضي، فيصل', phone: '0235687871',
    hours: '', rating: 0, description: 'مستلزمات استقبال القنوات والأقمار الصناعية.',
    keywords: ['دش', 'رسيفر', 'طبق', 'ستالايت', 'قنوات'],
    sourceUrl: 'https://dalil140.com/category/ar/satellite-receiving-equipment/giza/faisal'),
  Shop(name: 'ستار سات', category: 'دش ورسيفرات',
    address: '٢٢ شارع عبد الهادي، متفرع من شارع مصطفى المصري، فيصل', phone: '01223836143',
    // إحداثيات تقريبية من العنوان (Nominatim)
    lat: 29.99623,
    lng: 31.164827,
    geoLevel: 'address',
    hours: '', rating: 0, description: 'أجهزة ورسيفرات ومستلزمات الأقمار الصناعية.',
    keywords: ['دش', 'رسيفر', 'ريسيفر', 'تركيب', 'ستالايت'],
    sourceUrl: 'https://dalil140.com/category/ar/satellite-receiving-equipment/giza/faisal'),
  Shop(name: 'داتا للأقمار الصناعية', category: 'دش ورسيفرات',
    address: 'شارع جمال عبد الناصر، فيصل', phone: '01090335566',
    // إحداثيات تقريبية من العنوان (Nominatim)
    lat: 29.994617,
    lng: 31.143432,
    geoLevel: 'address',
    hours: '', rating: 0, description: 'مستلزمات الدش واستقبال القنوات الفضائية.',
    keywords: ['دش', 'رسيفر', 'قنوات', 'ستالايت', 'طبق'],
    sourceUrl: 'https://dalil140.com/category/ar/satellite-receiving-equipment/giza/faisal'),
  Shop(name: 'أبو ضيف للأقمار الصناعية', category: 'دش ورسيفرات',
    address: '٢٥٣ شارع فيصل', phone: '01289655529',
    // إحداثيات تقريبية من العنوان (Nominatim)
    lat: 29.990195,
    lng: 31.134804,
    geoLevel: 'street',
    hours: '', rating: 0, description: 'محل دش ورسيفرات ومستلزمات استقبال القنوات.',
    keywords: ['دش', 'طبق', 'رسيفر', 'ريسيفر', 'قنوات فضائية'],
    sourceUrl: 'https://dalil140.com/category/ar/satellite-receiving-equipment/giza/faisal'),
  Shop(name: 'كمبيو سات', category: 'دش ورسيفرات',
    address: 'شارع الرحمة، فيصل', phone: '01141984713',
    hours: '', rating: 0, description: 'أجهزة ومستلزمات استقبال الأقمار الصناعية.',
    keywords: ['دش', 'رسيفر', 'ستالايت', 'قنوات'],
    sourceUrl: 'https://dalil140.com/category/ar/satellite-receiving-equipment/giza/faisal'),
  Shop(name: 'عالهوا سات', category: 'دش ورسيفرات',
    address: '٢٦٨ شارع فيصل', phone: '0237429005',
    // إحداثيات تقريبية من العنوان (Nominatim)
    lat: 29.990195,
    lng: 31.134804,
    geoLevel: 'street',
    hours: '', rating: 0, description: 'محل متخصص في مستلزمات الدش والرسيفر.',
    keywords: ['دش', 'رسيفر', 'طبق دش', 'قمر صناعي', 'ستالايت'],
    sourceUrl: 'https://dalil140.com/category/ar/satellite-receiving-equipment/giza/faisal'),
  Shop(name: 'سي سات', category: 'دش ورسيفرات',
    address: 'شارع مسجد المغفرة، فيصل', phone: '01221122955',
    hours: '', rating: 0, description: 'مستلزمات استقبال القنوات الفضائية.',
    keywords: ['دش', 'رسيفر', 'ستالايت', 'قنوات'],
    sourceUrl: 'https://dalil140.com/category/ar/satellite-receiving-equipment/giza/faisal'),
  Shop(name: 'بترونيك للدش', category: 'دش ورسيفرات',
    address: '٥ شارع عبد الرحيم القناوي، المريوطية، فيصل', phone: '01116030712',
    // إحداثيات تقريبية من العنوان (Nominatim)
    lat: 30.000017,
    lng: 31.137853,
    geoLevel: 'address',
    hours: '', rating: 0, description: 'أطباق دش ورسيفرات وملحقات استقبال القنوات.',
    keywords: ['دش', 'رسيفر', 'طبق', 'تركيب دش', 'ستالايت'],
    sourceUrl: 'https://dalil140.com/category/ar/satellite-receiving-equipment/giza/faisal'),
  Shop(name: 'بودي ستار', category: 'دش ورسيفرات',
    address: '٤ شارع النصر، فيصل', phone: '01277349210',
    // إحداثيات تقريبية من العنوان (Nominatim)
    lat: 29.993292,
    lng: 31.137507,
    geoLevel: 'address',
    hours: '', rating: 0, description: 'أجهزة استقبال القنوات الفضائية ومستلزمات الدش.',
    keywords: ['دش', 'رسيفر', 'قنوات', 'ستالايت'],
    sourceUrl: 'https://dalil140.com/category/ar/satellite-receiving-equipment/giza/faisal'),
  Shop(name: 'أبو داوود سات', category: 'دش ورسيفرات',
    address: 'شارع جلال، فيصل', phone: '01287668200',
    // إحداثيات تقريبية من العنوان (Nominatim)
    lat: 30.044139,
    lng: 31.177774,
    geoLevel: 'street',
    hours: '', rating: 0, description: 'محل مستلزمات دش ورسيفرات.',
    keywords: ['دش', 'رسيفر', 'طبق دش', 'ستالايت'],
    sourceUrl: 'https://dalil140.com/category/ar/satellite-receiving-equipment/giza/faisal'),

  // ---------------- أدوات منزلية ومستلزمات البيت ----------------
  // المصدر: دليل 140 + TO-ALL + صفحات الأنشطة
  Shop(name: 'أبو عماد للأدوات المنزلية', category: 'أدوات منزلية',
    address: '١٢ شارع الاتحاد، فيصل', phone: '0237213457',
    // إحداثيات تقريبية من العنوان (Nominatim)
    lat: 29.996259,
    lng: 31.187348,
    geoLevel: 'address',
    hours: '', rating: 0, description: 'أدوات منزلية ومستلزمات للاستخدام اليومي.',
    keywords: ['أدوات مطبخ', 'أواني', 'حلل', 'أدوات بيت', 'مستلزمات منزلية'],
    sourceUrl: 'https://dalil140.com/category/ar/housewares-products/giza/faisal'),
  Shop(name: 'السعادة للأدوات المنزلية', category: 'أدوات منزلية',
    address: 'شارع الدالي، متفرع من شارع المنشية، فيصل', phone: '01068934888',
    // إحداثيات تقريبية من العنوان (Nominatim)
    lat: 29.994757,
    lng: 31.158152,
    geoLevel: 'address',
    hours: '', rating: 0, description: 'منتجات وأدوات منزلية ومستلزمات المطبخ.',
    keywords: ['أدوات مطبخ', 'أواني', 'حلل', 'مستلزمات البيت'],
    sourceUrl: 'https://dalil140.com/category/ar/housewares-products/giza/faisal'),
  Shop(name: 'مودرن كيتشن', category: 'أدوات منزلية',
    address: '٢١ شارع ناصر الثورة، فيصل', phone: '0235830288',
    // إحداثيات تقريبية من العنوان (Nominatim)
    lat: 30.007191,
    lng: 31.189029,
    geoLevel: 'address',
    hours: '', rating: 0, description: 'أدوات وتجهيزات مطبخ ومنتجات منزلية.',
    keywords: ['أدوات مطبخ', 'أواني', 'حلل', 'مستلزمات منزلية'],
    sourceUrl: 'https://dalil140.com/category/ar/housewares-products/giza/faisal'),
  Shop(name: 'البيت بيتك', category: 'أدوات منزلية',
    address: 'شارع العشرين، فيصل', phone: '01223428112',
    hours: '', rating: 0, description: 'أدوات منزلية ومستلزمات البيت.',
    keywords: ['أدوات منزلية', 'أدوات مطبخ', 'مستلزمات البيت'],
    sourceUrl: 'https://dalil140.com/category/ar/housewares-products/giza/faisal'),
  Shop(name: 'العدوي للأدوات المنزلية', category: 'أدوات منزلية',
    address: '١٩ شارع جلال، المريوطية، فيصل', phone: '01224783881',
    // إحداثيات تقريبية من العنوان (Nominatim)
    lat: 30.044139,
    lng: 31.177774,
    geoLevel: 'street',
    hours: '', rating: 0, description: 'أدوات منزلية وتجهيزات مطبخ.',
    keywords: ['أدوات منزلية', 'أدوات مطبخ', 'أواني', 'حلل'],
    sourceUrl: 'https://dalil140.com/category/ar/housewares-products/giza/faisal'),
  Shop(name: 'الدار للأدوات المنزلية', category: 'أدوات منزلية',
    address: '١ طريق كفر طهرمس، الطالبية، داخل فرست مول', phone: '01140862760',
    // إحداثيات تقريبية من العنوان (Nominatim)
    lat: 30.014636,
    lng: 31.176163,
    geoLevel: 'street',
    hours: '', rating: 0, description: 'أدوات منزلية ومستلزمات تجهيز البيت.',
    keywords: ['أدوات منزلية', 'أدوات مطبخ', 'مستلزمات البيت'],
    sourceUrl: 'https://dalil140.com/category/ar/housewares-products/giza/faisal'),
  Shop(name: 'سنتر عجايب', category: 'أدوات منزلية',
    address: '٦ شارع المنشية، الطوابق، فيصل', phone: '',
    contactStatus: 'noPhone',
    // إحداثيات تقريبية من العنوان (Nominatim)
    lat: 30.002949,
    lng: 31.158192,
    geoLevel: 'street',
    hours: '١٢ ظهرًا إلى ١١ مساءً، الجمعة إجازة حسب الصفحة المنشورة',
    rating: 0, description: 'أدوات منزلية وأجهزة مطبخ صغيرة ومنتجات تجهيز البيت.',
    keywords: ['أدوات منزلية', 'أدوات مطبخ', 'إير فراير', 'خلاط', 'غلاية', 'أجهزة كهربائية'],
    sourceUrl: 'https://www.homeimprove1.com/EG/Giza/293488180752548/سنتر-عجايب-للأدوات-المنزلية'),
  Shop(name: 'زهران ستور فيصل', category: 'أدوات منزلية',
    address: '٤٧١ شارع الملك فيصل', phone: '0233939395',
    // إحداثيات تقريبية من العنوان (Nominatim)
    lat: 29.992028,
    lng: 31.141082,
    geoLevel: 'street',
    hours: '', rating: 0, description: 'متجر أدوات منزلية ومستلزمات البيت.',
    keywords: ['أدوات منزلية', 'أدوات مطبخ', 'مستلزمات البيت'],
    sourceUrl: 'https://www.to-all.com/tupperware-fasel/'),

  // ---------------- أدوات صحية وسباكة وسيراميك ----------------
  // المصدر: دليل 140 - دليل محلات الأدوات الصحية في فيصل
  Shop(name: 'المصطفى للأدوات الصحية', category: 'أدوات صحية',
    address: 'شارع الريحاني، الطالبية، فيصل', phone: '01002044807',
    // إحداثيات تقريبية من العنوان (Nominatim)
    lat: 30.017931,
    lng: 31.16755,
    geoLevel: 'address',
    hours: '', rating: 0, description: 'أدوات صحية ومستلزمات سباكة ومعدات.',
    keywords: ['سباكة', 'حنفيات', 'خلاطات', 'مواسير', 'حمام', 'أدوات صحية'],
    sourceUrl: 'https://dalil140.com/company/ar/355579-el-mostafa-sanitary-ware'),
  Shop(name: 'وجدي 2000', category: 'أدوات صحية',
    address: '٥ شارع المنشية، فيصل', phone: '0237223766',
    // إحداثيات تقريبية من العنوان (Nominatim)
    lat: 30.002949,
    lng: 31.158192,
    geoLevel: 'street',
    hours: '', rating: 0, description: 'أدوات صحية ومستلزمات السباكة.',
    keywords: ['سباكة', 'حنفيات', 'خلاطات', 'مواسير', 'أدوات صحية'],
    sourceUrl: 'https://dalil140.com/company/ar/358073-wagdy-2000-shops'),
  Shop(name: 'محلات رحمة', category: 'أدوات صحية',
    address: '١٥ برج الإسراء، شارع نبيل طه، فيصل', phone: '01118650040',
    hours: '', rating: 0, description: 'أدوات صحية ومعدات سباكة.',
    keywords: ['سباكة', 'مواسير', 'حنفيات', 'خلاطات', 'أدوات صحية'],
    sourceUrl: 'https://dalil140.com/company/ar/357626-rahma-shops'),
  Shop(name: 'آل يوسف للأدوات الصحية', category: 'أدوات صحية',
    address: '١٥ شارع كوبري ٤، منشأة البكاري، المريوطية، فيصل', phone: '01118730276',
    hours: '', rating: 0, description: 'أدوات صحية ومستلزمات سباكة.',
    keywords: ['سباكة', 'مواسير', 'حنفيات', 'أطقم حمام', 'أدوات صحية'],
    sourceUrl: 'https://dalil140.com/company/ar/353501-al-youssef-sanitary-ware'),
  Shop(name: 'أولاد جودة', category: 'أدوات صحية',
    address: 'شارع كعبيش، الطوابق، فيصل', phone: '01063095786',
    // إحداثيات تقريبية من العنوان (Nominatim)
    lat: 30.003755,
    lng: 31.173248,
    geoLevel: 'address',
    hours: '', rating: 0, description: 'أدوات صحية ومستلزمات السباكة.',
    keywords: ['سباكة', 'مواسير', 'حنفيات', 'خلاطات', 'أدوات صحية'],
    sourceUrl: 'https://dalil140.com/company/ar/356782-gouda-sons'),
  Shop(name: 'الرحاب للأدوات الصحية', category: 'أدوات صحية',
    address: '٤٦ شارع ترعة عبد العال، فيصل', phone: '0237747516',
    // إحداثيات تقريبية من العنوان (Nominatim)
    lat: 30.017333,
    lng: 31.203958,
    geoLevel: 'street',
    hours: '', rating: 0, description: 'أدوات صحية ومستلزمات سباكة.',
    keywords: ['سباكة', 'مواسير', 'حنفيات', 'خلاطات', 'أدوات صحية'],
    sourceUrl: 'https://dalil140.com/company/ar/355992-el-rehab-sanitaryware'),
  Shop(name: 'دهب للأدوات الصحية', category: 'أدوات صحية',
    address: '٢٣٧ شارع فيصل', phone: '01006554424',
    // إحداثيات تقريبية من العنوان (Nominatim)
    lat: 29.990195,
    lng: 31.134804,
    geoLevel: 'street',
    hours: '', rating: 0, description: 'أدوات صحية ومستلزمات الحمامات والسباكة.',
    keywords: ['سباكة', 'حنفيات', 'خلاطات', 'حمام', 'أدوات صحية'],
    sourceUrl: 'https://dalil140.com/company/ar/353793-dahab-sanitaryware'),
  Shop(name: 'الجيزاوي للأدوات الصحية', category: 'أدوات صحية',
    address: '٦١ شارع صالح قناوي، فيصل', phone: '0237835673',
    // إحداثيات تقريبية من العنوان (Nominatim)
    lat: 30.011699,
    lng: 31.18768,
    geoLevel: 'address',
    hours: '', rating: 0, description: 'أدوات صحية ومستلزمات السباكة.',
    keywords: ['سباكة', 'مواسير', 'حنفيات', 'خلاطات', 'أدوات صحية'],
    sourceUrl: 'https://dalil140.com/company/ar/354820-el-gizawy-sanitary-ware'),
  Shop(name: 'المنار للأدوات الصحية', category: 'أدوات صحية',
    address: '٢ شارع محمد ربيع، فيصل', phone: '0237828207',
    // إحداثيات تقريبية من العنوان (Nominatim)
    lat: 29.986161,
    lng: 31.168939,
    geoLevel: 'address',
    hours: '', rating: 0, description: 'مستلزمات السباكة والأدوات الصحية.',
    keywords: ['سباكة', 'مواسير', 'حنفيات', 'أدوات صحية'],
    sourceUrl: 'https://dalil140.com/company/ar/355360-el-manar'),

  // ---------------- كمبيوتر ولابتوب وصيانة وطباعة ومكتبات ----------------
  Shop(name: 'التيسير لخدمات اللابتوب', category: 'كمبيوتر',
    address: '٦ شارع علي عفت، متفرع من شارع أسامة أبو عميرة، محطة حسن محمد، فيصل', phone: '01111404852',
    // إحداثيات تقريبية من العنوان (Nominatim)
    lat: 30.005146,
    lng: 31.169853,
    geoLevel: 'address',
    hours: '١ ظهرًا إلى ٩ مساءً، والجمعة إجازة حسب الموقع الرسمي',
    rating: 0, description: 'بيع وشراء واستبدال وصيانة اللابتوبات وأجهزة الكمبيوتر وقطع الغيار.',
    keywords: ['كمبيوتر', 'لابتوب', 'لاب توب', 'صيانة كمبيوتر', 'صيانة لابتوب', 'قطع غيار', 'استيراد'],
    sourceUrl: 'https://altyseer.com/'),
  Shop(name: 'الوليد لخدمات الكمبيوتر والإنترنت', category: 'كمبيوتر',
    address: '٣٣٠ شارع فيصل، محطة حسن محمد، أبراج الشروق، عمارة ٥', phone: '01220027965',
    // إحداثيات تقريبية من العنوان (Nominatim)
    lat: 29.990195,
    lng: 31.134804,
    geoLevel: 'street',
    hours: '', rating: 0, description: 'خدمات كمبيوتر وإنترنت.',
    keywords: ['كمبيوتر', 'إنترنت', 'شبكات', 'صيانة', 'لابتوب'],
    sourceUrl: 'https://www.to-all.com/computer-fasel/'),
  Shop(name: 'نور كمبيوتر سنتر', category: 'كمبيوتر',
    address: '٣ شارع هاشم الوفائي، من كعبيش، الطوابق، فيصل', phone: '01004168876',
    // إحداثيات تقريبية من العنوان (Nominatim)
    lat: 30.000706,
    lng: 31.153169,
    geoLevel: 'address',
    hours: '', rating: 0, description: 'أجهزة كمبيوتر ومستلزمات وإكسسوارات.',
    keywords: ['كمبيوتر', 'إكسسوارات كمبيوتر', 'قطع غيار', 'صيانة', 'لابتوب'],
    sourceUrl: 'https://www.to-all.com/computer-fasel/'),
  Shop(name: 'أبو كرتونة للكمبيوتر واللاب توب', category: 'كمبيوتر',
    address: '١ شارع عباس العقاد، متفرع من شارع الملكة، من شارع العشرين، فيصل', phone: '01017290006',
    hours: '', rating: 0, description: 'أجهزة كمبيوتر ولابتوب وقطع غيار.',
    keywords: ['كمبيوتر', 'لابتوب', 'لاب توب', 'قطع غيار', 'إكسسوارات'],
    sourceUrl: 'https://dalil140.com/company/ar/101030-abou-kartona-computer-lap-top'),
  Shop(name: 'النور تك', category: 'كمبيوتر',
    address: 'المريوطية، شارع أجياد، برج المروة، فيصل', phone: '01155541441',
    // إحداثيات تقريبية من العنوان (Nominatim)
    lat: 29.990114,
    lng: 31.150009,
    geoLevel: 'address',
    hours: '', rating: 0, description: 'بيع أجهزة لابتوب ومنتجات تكنولوجيا مع خدمة صيانة.',
    keywords: ['كمبيوتر', 'لابتوب', 'صيانة لابتوب', 'أجهزة تكنولوجيا', 'قطع غيار'],
    sourceUrl: 'https://www.findglocal.com/EG/Giza/125048213844969/Alnoor-tec---النور-تك'),
  Shop(name: 'العاصمة للطباعة والتصوير', category: 'مكتبات وطباعة',
    address: '١٢٩ شارع الشهيد أحمد حمدي، ميدان الساعة، الطالبية، فيصل', phone: '0237240440',
    // إحداثيات تقريبية من العنوان (Nominatim)
    lat: 30.010994,
    lng: 31.180736,
    geoLevel: 'street',
    hours: '٩ صباحًا إلى ١١:٤٥ مساءً حسب صفحة النشاط',
    rating: 0, description: 'خدمات طباعة وتصوير مستندات وخدمات تعليمية ورجال أعمال.',
    keywords: ['مكتبة', 'طباعة', 'تصوير', 'سكانر', 'مستندات', 'كمبيوتر', 'خدمات طلاب'],
    sourceUrl: 'https://www.findglocal.com/EG/Giza/1917840891788356/العاصمة-للطباعة-والتصوير-وخدمات-الكمبيوتر-والتوريدات'),
  Shop(name: 'مكتبة ألوان', category: 'مكتبات وطباعة',
    address: '٤١٠ شارع الأهرام، العمرانية الغربية، الجيزة', phone: '0235712111',
    // إحداثيات تقريبية من العنوان (Nominatim)
    lat: 29.982108,
    lng: 31.132912,
    geoLevel: 'address',
    hours: '', rating: 0, description: 'مكتبة وأدوات مكتبية وأدوات رسم وكتابة.',
    keywords: ['مكتبة', 'أدوات مكتبية', 'أقلام', 'كشاكيل', 'كتب', 'رسم', 'ألوان'],
    imageUrl: 'https://pbs.twimg.com/media/CsWp4HUWYAAXGWa.jpg',
    imageNote: 'صورة منشورة من حساب مكتبة ألوان، وتعرض منتجات من داخل المكتبة.',
    sourceUrl: 'https://x.com/alwanbook/status/776213566152212481'),
  Shop(name: 'مكتبة اللؤلؤة', category: 'مكتبات وطباعة',
    address: '١٩٠ شارع اليرموك، أمام شارع العريش، فيصل', phone: '01005141874',
    // إحداثيات تقريبية من العنوان (Nominatim)
    lat: 30.017333,
    lng: 31.203958,
    geoLevel: 'street',
    hours: '', rating: 0, description: 'كتب خارجية وبيع بالجملة وتصوير وطباعة مستندات ومطبوعات.',
    keywords: ['مكتبة', 'كتب', 'طباعة', 'تصوير', 'مذكرات', 'أدوات مكتبية'],
    sourceUrl: 'https://www.bizmideast.com/EG/مكتبة-اللؤلؤة_4x-0100-514-1874'),

  // ---------------- قطع غيار وإطارات وبطاريات ----------------
  Shop(name: 'مركز الأهرام للإطارات والبطاريات', category: 'كاوتش وبطاريات',
    address: '٣٩٥ شارع الملك فيصل الرئيسي، محطة الطالبية', phone: '01000160701',
    hours: '٨ صباحًا إلى ١٢ منتصف الليل، ما عدا الأحد حسب الموقع الرسمي',
    rating: 0, description: 'إطارات وكاوتش وبطاريات سيارات وخدمات فحص وترصيص.',
    keywords: ['كاوتش', 'إطارات', 'بطاريات', 'ترصيص', 'إطارات سيارات', 'دينامو'],
    sourceUrl: 'https://alahramcenter.net/'),
  Shop(name: 'قاعود للإطارات والبطاريات والجنوط', category: 'كاوتش وبطاريات',
    address: '١ شارع الأربعين، كعبيش، شارع الملك فيصل، الجيزة', phone: '01113403100',
    // إحداثيات تقريبية من العنوان (Nominatim)
    lat: 30.001942,
    lng: 31.151136,
    geoLevel: 'address',
    hours: '٦ صباحًا إلى ٢ بعد منتصف الليل حسب الدليل',
    rating: 0, description: 'بيع إطارات السيارات والبطاريات والجنوط.',
    keywords: ['كاوتش', 'إطارات', 'بطاريات', 'جنوط', 'سيارات'],
    sourceUrl: 'https://sala7a.com/listing/شركة-قاعود-لتجارة-إطارات-السيارات-والبطاريات-والجنوط/'),
  Shop(name: 'أوتوفاز لقطع غيار السيارات', category: 'ميكانيكي',
    address: '٨٨ شارع فيصل، محور المريوطية، بجوار غطاطي', phone: '01550150015',
    // إحداثيات تقريبية من العنوان (Nominatim)
    lat: 29.990195,
    lng: 31.134804,
    geoLevel: 'street',
    hours: '', rating: 0, description: 'قطع غيار وكماليات سيارات.',
    keywords: ['قطع غيار', 'سيارات', 'كماليات', 'صيانة سيارات'],
    sourceUrl: 'https://www.to-all.com/carparts-fasel/'),
  Shop(name: 'أبو يوسف لقطع غيار السيارات', category: 'ميكانيكي',
    address: '٢١١ شارع الملك فيصل، الطالبية', phone: '0237802637',
    // إحداثيات تقريبية من العنوان (Nominatim)
    lat: 29.992028,
    lng: 31.141082,
    geoLevel: 'street',
    hours: '', rating: 0, description: 'قطع غيار سيارات.',
    keywords: ['قطع غيار', 'سيارات', 'إكسسوارات سيارات'],
    sourceUrl: 'https://www.carsdar.com/spare-parts/ابو-يوسف-لقطع-غيار-السيارات'),

  // ---------------- ملابس وأحذية وشنط ----------------
  Shop(name: 'لامودا', category: 'ملابس',
    address: '٤٠١ شارع فيصل، محطة الطالبية، أمام كبابجي الفقير', phone: '01003905631',
    // إحداثيات تقريبية من العنوان (Nominatim)
    lat: 29.990195,
    lng: 31.134804,
    geoLevel: 'street',
    hours: '', rating: 0, description: 'أحذية وشنط ونظارات وإكسسوارات وملابس.',
    keywords: ['ملابس', 'أحذية', 'شنط', 'نظارات', 'إكسسوارات', 'موضة'],
    sourceUrl: 'https://www.fashionshops10.com/EG/El-Haram/112518968303958/Lamoda'),
  Shop(name: 'إس كيه للملابس', category: 'ملابس',
    address: '٢ شارع الطالبية، الطالبية، فيصل', phone: '01124600004',
    // إحداثيات تقريبية من العنوان (Nominatim)
    lat: 30.001773,
    lng: 31.18095,
    geoLevel: 'street',
    hours: '', rating: 0, description: 'محل ملابس في منطقة الطالبية.',
    keywords: ['ملابس', 'أزياء', 'ملابس رجالي', 'ملابس حريمي'],
    sourceUrl: 'https://dalil140.com/company/ar/97280-sk-clothes'),
  Shop(name: 'ميس فينوس', category: 'ملابس',
    address: 'طريق كفر طهرمس، الطالبية، داخل فرست مول، الدور الأول، محل ٣٤', phone: '01003422033',
    // إحداثيات تقريبية من العنوان (Nominatim)
    lat: 30.014636,
    lng: 31.176163,
    geoLevel: 'street',
    hours: '', rating: 0, description: 'محل ملابس في فرست مول.',
    keywords: ['ملابس', 'أزياء', 'ملابس حريمي'],
    sourceUrl: 'https://dalil140.com/company/ar/444948-miss-venus'),
  Shop(name: 'دريك ستور - فرع الطالبية', category: 'ملابس',
    address: '١ شارع المنشية، ميدان الساعة، كفر طهرمس، الطالبية', phone: '01200000840',
    // إحداثيات تقريبية من العنوان (Nominatim)
    lat: 30.002949,
    lng: 31.158192,
    geoLevel: 'street',
    hours: '', rating: 0, description: 'ملابس وأحذية وشنط.',
    keywords: ['ملابس', 'أحذية', 'شنط', 'أزياء'],
    sourceUrl: 'https://dalil140.com/company/ar/483617-drake-store'),

  // ---------------- أسواق وسوبر ماركت وأجهزة كهربائية ----------------
  // بيانات الفروع القريبة من العمرانية الغربية والطالبية
  Shop(name: 'أسواق علام', category: 'سوبر ماركت',
    address: '٢١ شارع خاتم المرسلين، العمرانية الغربية، الجيزة', phone: '01006684096',
    // إحداثيات تقريبية من العنوان (Nominatim)
    lat: 30.001762,
    lng: 31.193774,
    geoLevel: 'street',
    hours: '٨ صباحًا إلى ٢ بعد منتصف الليل حسب بيانات الخرائط',
    rating: 4.3, description: 'سوبر ماركت وبقالة لشراء احتياجات البيت اليومية.',
    keywords: ['سوبر ماركت', 'بقالة', 'مواد غذائية', 'منظفات', 'مستلزمات البيت']),
  Shop(name: 'أسواق أشرف', category: 'سوبر ماركت',
    address: 'العمرانية الغربية، الجيزة', phone: '01554045501',
    hours: '٧ صباحًا إلى ٢ بعد منتصف الليل حسب بيانات الخرائط',
    rating: 4.3, description: 'سوق وبقالة لاحتياجات البقالة والمواد الغذائية اليومية.',
    keywords: ['سوبر ماركت', 'بقالة', 'مواد غذائية', 'منظفات']),
  Shop(name: 'خير زمان العمرانية', category: 'سوبر ماركت',
    address: 'شارع ممتاز، العمرانية الغربية، الجيزة', phone: '01009613573',
    // إحداثيات تقريبية من العنوان (Nominatim)
    lat: 30.008147,
    lng: 31.20562,
    geoLevel: 'address',
    hours: '٧:٣٠ صباحًا إلى ١ بعد منتصف الليل حسب بيانات الخرائط',
    rating: 3.8, description: 'سوبر ماركت لاحتياجات المنزل والمواد الغذائية.',
    keywords: ['سوبر ماركت', 'بقالة', 'مواد غذائية', 'جبن', 'ألبان', 'منظفات']),
  Shop(name: 'كارفور ماركت - الهرم', category: 'سوبر ماركت',
    address: 'شارع محمود سامي، الدور الأرضي، بيراميدز مول، الهرم، الجيزة', phone: '',
    contactStatus: 'noPhone',
    hours: '', rating: 4.0, description: 'سوبر ماركت ومواد غذائية واحتياجات منزلية.',
    keywords: ['سوبر ماركت', 'هايبر ماركت', 'مواد غذائية', 'بقالة', 'منظفات']),
  Shop(name: 'بي تك - فرع الهرم', category: 'أجهزة كهربائية',
    address: '٤٦٥ شارع الهرم، العمرانية الشرقية، الجيزة', phone: '023220621',
    // إحداثيات تقريبية من العنوان (Nominatim)
    lat: 30.003187,
    lng: 31.185263,
    geoLevel: 'street',
    hours: '', rating: 3.9, description: 'معرض أجهزة كهربائية وإلكترونيات وأجهزة منزلية.',
    keywords: ['أجهزة كهربائية', 'ثلاجات', 'غسالات', 'شاشات', 'تلفزيون', 'إلكترونيات', 'تقسيط']),
  Shop(name: 'رنين - فرع الجيزة', category: 'أدوات منزلية',
    address: '٤٧ شارع ربيع، العمرانية الشرقية، الجيزة', phone: '0237417413',
    hours: '', rating: 4.1, description: 'متجر أدوات منزلية وأجهزة ومستلزمات مطبخ ومفروشات.',
    keywords: ['أدوات منزلية', 'أجهزة كهربائية', 'أدوات مطبخ', 'مفروشات', 'تجهيز عروسة']),
  Shop(name: 'زين ستور للأجهزة الكهربائية', category: 'أجهزة كهربائية',
    address: 'شارع خاتم المرسلين، العمرانية الغربية، الجيزة', phone: '01002720159',
    // إحداثيات تقريبية من العنوان (Nominatim)
    lat: 30.001762,
    lng: 31.193774,
    geoLevel: 'street',
    hours: '١٢ ظهرًا إلى ١١:٣٠ مساءً حسب بيانات الفرع',
    rating: 5.0, description: 'أجهزة كهربائية ومنزلية وموزع معتمد للعربي حسب صفحة النشاط.',
    keywords: ['أجهزة كهربائية', 'أجهزة منزلية', 'شاشات', 'ثلاجات', 'غسالات', 'تقسيط']),
  Shop(name: 'فريش إلكتريك للأجهزة المنزلية', category: 'أجهزة كهربائية',
    address: '٣٠٧ شارع الملك فيصل، محطة حسن محمد، فيصل', phone: '0235821845',
    // إحداثيات تقريبية من العنوان (Nominatim)
    lat: 29.992028,
    lng: 31.141082,
    geoLevel: 'street',
    hours: '', rating: 0, description: 'أجهزة منزلية وكهربائية.',
    keywords: ['أجهزة كهربائية', 'أجهزة منزلية', 'تكييف', 'ثلاجات', 'غسالات'],
    sourceUrl: 'https://www.140online.com/Company.aspx?CompanyId=N1293'),
  Shop(name: 'هليو تك - Hellio Tech Store', category: 'موبايلات',
    address: '٣٦٨ شارع الملك فيصل الرئيسي، محطة الطالبية', phone: '0237826863',
    hours: '', rating: 0, description: 'موبايلات وإكسسوارات وأجهزة إلكترونية وخيارات تقسيط معلنة من المتجر.',
    keywords: ['موبايل', 'هاتف', 'محمول', 'إكسسوارات', 'شاحن', 'سماعات', 'ساعة ذكية', 'سامسونج', 'أوبو', 'شاومي', 'صيانة'],
    imageUrl: 'https://img4.shops1000.com/473/594/1475788304735942.jpg',
    imageNote: 'صورة ترويجية منشورة من صفحة Hellio Tech Store، وليست صورة مؤكدة لواجهة الفرع.',
    sourceUrl: 'https://www.shops1000.com/EG/Giza/277146949368814/Hellio-Tech-Store'),
  Shop(name: 'أورنج إكسبريس - العمرانية', category: 'موبايلات',
    address: 'محل ٧، بلوك B، أبراج بنك مصر، العمرانية الغربية، الجيزة', phone: '01223202020',
    hours: '', rating: 4.5, description: 'خدمات خطوط وموبايل وشحن ودفع فواتير وإكسسوارات وخدمات أورنج.',
    keywords: ['موبايل', 'خطوط', 'شحن رصيد', 'دفع فواتير', 'إنترنت', 'محفظة إلكترونية', 'إكسسوارات']),
  Shop(name: 'وليد ستور - فرع الطالبية', category: 'موبايلات',
    address: '٤٠١ شارع الملك فيصل، محطة الطالبية، أمام كبابجي الفقير', phone: '01003278006',
    // إحداثيات تقريبية من العنوان (Nominatim)
    lat: 29.992028,
    lng: 31.141082,
    geoLevel: 'street',
    hours: '', rating: 0, description: 'متجر موبايلات وأجهزة محمولة.',
    keywords: ['موبايل', 'هاتف', 'محمول', 'إكسسوارات', 'آيفون', 'سامسونج'],
    sourceUrl: 'https://www.shops1000.com/EG/Giza/1473558232950011/Walid-store'),
  Shop(name: 'التوحيد والنور - فرع فيصل', category: 'ملابس',
    address: 'تقاطع شارع نصر الثورة مع شارع الملك فيصل، العمرانية، الجيزة', phone: '0237812728',
    // إحداثيات تقريبية من العنوان (Nominatim)
    lat: 29.993202,
    lng: 31.190547,
    geoLevel: 'address',
    hours: '١١ صباحًا إلى ١١ مساءً حسب بيانات الخرائط',
    rating: 4.0, description: 'متجر متعدد الأقسام للملابس ومستلزمات المنزل.',
    keywords: ['ملابس', 'أدوات منزلية', 'مستلزمات البيت', 'مفروشات', 'تسوق'],
    sourceUrl: 'https://www.google.com/maps/search/?api=1&query=El+Tawheed+El+Nour+Faisal+Giza'),

];

// بترجع الأيقونة اللي تظهر جنب كل قسم
IconData iconForCategory(String category) {
  switch (category) {
    case 'جيم':
      return Icons.fitness_center;
    case 'صيدلية':
      return Icons.local_pharmacy;
    case 'مطعم':
      return Icons.restaurant;
    case 'كافيه':
      return Icons.local_cafe;
    case 'سوبر ماركت':
      return Icons.shopping_cart;
    case 'حلاق':
      return Icons.content_cut;
    case 'مخبز':
      return Icons.bakery_dining;
    case 'موبايلات':
      return Icons.phone_android;
    case 'ملابس':
      return Icons.checkroom;
    case 'ميكانيكي':
      return Icons.car_repair;
    default:
      return Icons.store;
  }
}


/// رقم ثابت لكل محل بترتيبه في القايمة، بيستخدم لربط ملف الصوت بالمنشور.
String shopAudioId(Shop shop) {
  final int i = shops.indexOf(shop);
  return 'shop-${(i + 1).toString().padLeft(2, '0')}';
}

/// الأقسام اللي الحجز المسبق بالتليفون منطقي فيها (مطعم/كافيه/جيم/حلاق).
/// دي قاعدة على نوع النشاط، مش بيانات حجز حقيقية من المحل.
bool shopAcceptsBooking(Shop shop) =>
    const <String>{'مطعم', 'كافيه', 'جيم', 'حلاق'}.contains(shop.category);
