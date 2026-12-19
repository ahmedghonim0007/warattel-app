"""صور بديلة لمحرك الرندر (test/screens_test.dart) — بتتولد في CI بدل صور حقيقية."""
import os
import struct
import zlib


def png(path, w=540, h=960, top=(11, 48, 38), bot=(24, 84, 68)):
    raw = bytearray()
    for y in range(h):
        raw.append(0)
        t = y / (h - 1)
        px = bytes((
            int(top[0] + (bot[0] - top[0]) * t),
            int(top[1] + (bot[1] - top[1]) * t),
            int(top[2] + (bot[2] - top[2]) * t),
        ))
        raw.extend(px * w)

    def chunk(tag, data):
        return struct.pack('>I', len(data)) + tag + data + struct.pack('>I', zlib.crc32(tag + data) & 0xffffffff)

    ihdr = struct.pack('>IIBBBBB', w, h, 8, 2, 0, 0, 0)
    with open(path, 'wb') as f:
        f.write(b'\x89PNG\r\n\x1a\n' + chunk(b'IHDR', ihdr) + chunk(b'IDAT', zlib.compress(bytes(raw), 6)) + chunk(b'IEND', b''))


def main():
    out = '/tmp/wrt/img'
    os.makedirs(out, exist_ok=True)
    for n in ['hero', 'portrait', 'thumb-mushaf', 'thumb-mosque', 'thumb-mic', 'thumb-daff', 'thumb-dua']:
        png(os.path.join(out, n + '.png'))
    png('/tmp/cover_test.jpg.png')
    os.replace('/tmp/cover_test.jpg.png', '/tmp/cover_test.jpg')
    print('wrote', len(os.listdir(out)), 'images to', out, '+ /tmp/cover_test.jpg')


if __name__ == '__main__':
    main()
