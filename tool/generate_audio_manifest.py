#!/usr/bin/env python3
"""يولّد lib/data/audio_manifest.dart من الملفات اللي فعلًا موجودة في assets/audio.

الاستخدام:  python3 tool/generate_audio_manifest.py
بيقرا assets/audio/shop-XX.m4a (أو .mp3/.wav) ويكتب الخريطة.
"""
import os, re

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
AUDIO = os.path.join(ROOT, 'assets', 'audio')
OUT = os.path.join(ROOT, 'lib', 'data', 'audio_manifest.dart')

files = sorted(f for f in os.listdir(AUDIO) if re.match(r'^shop-\d+\.(m4a|mp3|wav|ogg)$', f))
entries = ['  %r: %r,' % (os.path.splitext(f)[0], 'assets/audio/' + f) for f in files]

body = """// خريطة التعليقات الصوتية المولّدة: كل مكان ليه ملف واحد في assets/audio.
// الملف ده بيتولّد من tool/generate_audio_manifest.py، وبيتحط فيه بس
// الملفات اللي موجودة فعلًا. متعدّلوش بإيد.
//
// ملاحظة: الأصوات دي تعليق مولّد بالـAI، مش تسجيل حقيقي للمحل.

const Map<String, String> shopAudioFiles = <String, String>{
%s
};

/// مسار ملف الصوت للمكان، أو null لو لسه مش متولّد.
String? audioFileFor(String shopId) => shopAudioFiles[shopId];

const String audioDisclaimer = 'تعليق صوتي مولّد بالـAI، مش تسجيل من المحل';

/// محتاج نت؟ لأ. الملفات جوّه التطبيق وبتتشغل أوفلاين.
const bool audioNeedsNetwork = false;

/// عدد الأماكن اللي عندها تعليق صوتي.
int get audioClipCount => shopAudioFiles.length;
""" % '\n'.join(entries)

open(OUT, 'w', encoding='utf-8').write(body)
print('wrote %s with %d clips' % (OUT, len(files)))
