"""يبني كتالوج ثيمات المتجر من مجلد تصميمات.

الاستخدام:
    python3 tool/themes_build.py designs/        # يقرا designs/<id>/theme.json
                                                 # ويكتب assets/store/themes.json + ينسخ الصور

كل ثيم = مجلد فيه:
    theme.json      {"name": "...", "desc": "...", "dark": true,
                     "colors": {"bg": "#0B0F1A", "surface": "...", ...}}
    bg.png          (اختياري) خلفية الشاشات
    ornament.png    (اختياري) زخرفة
    icons/          (اختياري) أيقونات الثيم
    font.ttf        (اختياري) خط الثيم

مفيش كود بيتغير لإضافة ثيم — بيانات + صور بس.
"""
import json
import os
import shutil
import sys

ROLES = ['bg', 'surface', 'surface2', 'text', 'muted', 'hair', 'line2', 'dim',
         'accent', 'accentSoft', 'gold', 'goldSoft', 'danger', 'cover']
OUT_DIR = os.path.join('assets', 'store')
ASSET_DIR = os.path.join(OUT_DIR, 'themes')


def norm_hex(v):
    s = str(v).strip().lstrip('#')
    if len(s) == 6:
        s = 'FF' + s
    if len(s) != 8:
        raise ValueError('لون مش صحيح: %r' % v)
    int(s, 16)
    return '#' + s.upper()


def main(src):
    if not os.path.isdir(src):
        sys.exit('مجلد التصميمات مش موجود: %s' % src)
    ids = sorted(d for d in os.listdir(src) if os.path.isdir(os.path.join(src, d)))
    themes = []
    for tid in ids:
        tdir = os.path.join(src, tid)
        meta_path = os.path.join(tdir, 'theme.json')
        if not os.path.exists(meta_path):
            print('تخطي %s: مفيش theme.json' % tid)
            continue
        meta = json.load(open(meta_path, encoding='utf-8'))
        colors = {r: norm_hex(meta.get('colors', {}).get(r, '#FF000000')) for r in ROLES}
        assets = {'bgImage': None, 'ornament': None}
        dst = os.path.join(ASSET_DIR, tid)
        for key, names in (('bgImage', ('bg.png', 'bg.jpg', 'bg.jpeg', 'bg.webp')), ('ornament', ('ornament.png',))):
            srcf = next((os.path.join(tdir, n) for n in names if os.path.exists(os.path.join(tdir, n))), None)
            if srcf:
                fname = os.path.basename(srcf)
                os.makedirs(dst, exist_ok=True)
                shutil.copy2(srcf, os.path.join(dst, fname))
                assets[key] = '%s/themes/%s/%s' % (OUT_DIR.replace(os.sep, '/'), tid, fname)
        for extra in ('icons', 'font.ttf'):
            p = os.path.join(tdir, extra)
            if os.path.exists(p):
                os.makedirs(dst, exist_ok=True)
                target = os.path.join(dst, extra)
                if os.path.isdir(p):
                    shutil.copytree(p, target, dirs_exist_ok=True)
                else:
                    shutil.copy2(p, target)
        themes.append({
            'id': tid,
            'name': meta.get('name', tid),
            'desc': meta.get('desc', ''),
            'dark': bool(meta.get('dark', True)),
            'colors': colors,
            'assets': assets,
        })
    os.makedirs(OUT_DIR, exist_ok=True)
    out = {'version': 1, 'themes': themes}
    with open(os.path.join(OUT_DIR, 'themes.json'), 'w', encoding='utf-8') as f:
        json.dump(out, f, ensure_ascii=False, indent=2)
    print('كتبنا %d ثيم في %s' % (len(themes), os.path.join(OUT_DIR, 'themes.json')))


if __name__ == '__main__':
    main(sys.argv[1] if len(sys.argv) > 1 else 'designs')
