// خريطة التعليقات الصوتية المولّدة: كل مكان ليه ملف واحد في assets/audio.
// الملف ده بيتولّد من tool/generate_audio_manifest.py، وبيتحط فيه بس
// الملفات اللي موجودة فعلًا. متعدّلوش بإيد.
//
// ملاحظة: الأصوات دي تعليق مولّد بالـAI، مش تسجيل حقيقي للمحل.

const Map<String, String> shopAudioFiles = <String, String>{
  'shop-01': 'assets/audio/shop-01.m4a',
  'shop-02': 'assets/audio/shop-02.m4a',
  'shop-03': 'assets/audio/shop-03.m4a',
  'shop-04': 'assets/audio/shop-04.m4a',
  'shop-05': 'assets/audio/shop-05.m4a',
  'shop-06': 'assets/audio/shop-06.m4a',
  'shop-07': 'assets/audio/shop-07.m4a',
  'shop-08': 'assets/audio/shop-08.m4a',
  'shop-09': 'assets/audio/shop-09.m4a',
  'shop-10': 'assets/audio/shop-10.m4a',
  'shop-11': 'assets/audio/shop-11.m4a',
  'shop-12': 'assets/audio/shop-12.m4a',
  'shop-13': 'assets/audio/shop-13.m4a',
  'shop-14': 'assets/audio/shop-14.m4a',
  'shop-15': 'assets/audio/shop-15.m4a',
  'shop-16': 'assets/audio/shop-16.m4a',
  'shop-17': 'assets/audio/shop-17.m4a',
  'shop-18': 'assets/audio/shop-18.m4a',
  'shop-19': 'assets/audio/shop-19.m4a',
  'shop-20': 'assets/audio/shop-20.m4a',
  'shop-21': 'assets/audio/shop-21.m4a',
  'shop-22': 'assets/audio/shop-22.m4a',
  'shop-23': 'assets/audio/shop-23.m4a',
  'shop-24': 'assets/audio/shop-24.m4a',
  'shop-25': 'assets/audio/shop-25.m4a',
  'shop-26': 'assets/audio/shop-26.m4a',
  'shop-27': 'assets/audio/shop-27.m4a',
  'shop-28': 'assets/audio/shop-28.m4a',
  'shop-29': 'assets/audio/shop-29.m4a',
  'shop-30': 'assets/audio/shop-30.m4a',
  'shop-31': 'assets/audio/shop-31.m4a',
  'shop-32': 'assets/audio/shop-32.m4a',
  'shop-33': 'assets/audio/shop-33.m4a',
  'shop-34': 'assets/audio/shop-34.m4a',
  'shop-35': 'assets/audio/shop-35.m4a',
  'shop-36': 'assets/audio/shop-36.m4a',
  'shop-37': 'assets/audio/shop-37.m4a',
  'shop-38': 'assets/audio/shop-38.m4a',
  'shop-39': 'assets/audio/shop-39.m4a',
  'shop-40': 'assets/audio/shop-40.m4a',
  'shop-41': 'assets/audio/shop-41.m4a',
  'shop-42': 'assets/audio/shop-42.m4a',
  'shop-43': 'assets/audio/shop-43.m4a',
  'shop-44': 'assets/audio/shop-44.m4a',
  'shop-45': 'assets/audio/shop-45.m4a',
  'shop-46': 'assets/audio/shop-46.m4a',
  'shop-47': 'assets/audio/shop-47.m4a',
  'shop-48': 'assets/audio/shop-48.m4a',
  'shop-49': 'assets/audio/shop-49.m4a',
  'shop-50': 'assets/audio/shop-50.m4a',
  'shop-51': 'assets/audio/shop-51.m4a',
  'shop-52': 'assets/audio/shop-52.m4a',
  'shop-53': 'assets/audio/shop-53.m4a',
  'shop-54': 'assets/audio/shop-54.m4a',
  'shop-55': 'assets/audio/shop-55.m4a',
  'shop-56': 'assets/audio/shop-56.m4a',
  'shop-57': 'assets/audio/shop-57.m4a',
  'shop-58': 'assets/audio/shop-58.m4a',
  'shop-59': 'assets/audio/shop-59.m4a',
  'shop-60': 'assets/audio/shop-60.m4a',
  'shop-61': 'assets/audio/shop-61.m4a',
  'shop-62': 'assets/audio/shop-62.m4a',
  'shop-63': 'assets/audio/shop-63.m4a',
  'shop-64': 'assets/audio/shop-64.m4a',
  'shop-65': 'assets/audio/shop-65.m4a',
  'shop-66': 'assets/audio/shop-66.m4a',
  'shop-67': 'assets/audio/shop-67.m4a',
  'shop-68': 'assets/audio/shop-68.m4a',
  'shop-69': 'assets/audio/shop-69.m4a',
  'shop-70': 'assets/audio/shop-70.m4a',
  'shop-71': 'assets/audio/shop-71.m4a',
  'shop-72': 'assets/audio/shop-72.m4a',
};

/// مسار ملف الصوت للمكان، أو null لو لسه مش متولّد.
String? audioFileFor(String shopId) => shopAudioFiles[shopId];

const String audioDisclaimer = 'تعليق صوتي مولّد بالـAI، مش تسجيل من المحل';

/// محتاج نت؟ لأ. الملفات جوّه التطبيق وبتتشغل أوفلاين.
const bool audioNeedsNetwork = false;

/// عدد الأماكن اللي عندها تعليق صوتي.
int get audioClipCount => shopAudioFiles.length;
