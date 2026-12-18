import 'dart:ui';

/// Minimal SVG path parser (viewBox 24x24) so the app's icons use the exact
/// same geometry as the approved design. Supports M L H V C S Q T A Z and the
/// relative variants.
Path parseSvgPath(String d) {
  final p = Path();
  final t = _Tokens(d);
  double cx = 0, cy = 0; // current point
  double sx = 0, sy = 0; // subpath start
  double? pcx, pcy; // last cubic control
  double? pqx, pqy; // last quad control
  String? prevCmd;

  while (t.hasMore) {
    var cmd = t.peekCommand();
    if (cmd != null) {
      t.readCommand();
    } else {
      // implicit repeat: M -> L, m -> l, others repeat
      cmd = switch (prevCmd) {
        'M' => 'L',
        'm' => 'l',
        null => null,
        _ => prevCmd,
      };
      if (cmd == null) break;
    }
    final rel = cmd == cmd.toLowerCase();
    switch (cmd.toUpperCase()) {
      case 'M':
        var x = t.num(), y = t.num();
        if (rel) {
          x += cx;
          y += cy;
        }
        p.moveTo(x, y);
        cx = x;
        cy = y;
        sx = x;
        sy = y;
        prevCmd = cmd;
        break;
      case 'L':
        var x = t.num(), y = t.num();
        if (rel) {
          x += cx;
          y += cy;
        }
        p.lineTo(x, y);
        cx = x;
        cy = y;
        prevCmd = cmd;
        break;
      case 'H':
        var x = t.num();
        if (rel) x += cx;
        p.lineTo(x, cy);
        cx = x;
        prevCmd = cmd;
        break;
      case 'V':
        var y = t.num();
        if (rel) y += cy;
        p.lineTo(cx, y);
        cy = y;
        prevCmd = cmd;
        break;
      case 'C':
        var x1 = t.num(), y1 = t.num(), x2 = t.num(), y2 = t.num(), x = t.num(), y = t.num();
        if (rel) {
          x1 += cx;
          y1 += cy;
          x2 += cx;
          y2 += cy;
          x += cx;
          y += cy;
        }
        p.cubicTo(x1, y1, x2, y2, x, y);
        pcx = x2;
        pcy = y2;
        cx = x;
        cy = y;
        prevCmd = cmd;
        break;
      case 'S':
        var x2 = t.num(), y2 = t.num(), x = t.num(), y = t.num();
        if (rel) {
          x2 += cx;
          y2 += cy;
          x += cx;
          y += cy;
        }
        final rx = (prevCmd != null && 'CcSs'.contains(prevCmd)) ? 2 * cx - (pcx ?? cx) : cx;
        final ry = (prevCmd != null && 'CcSs'.contains(prevCmd)) ? 2 * cy - (pcy ?? cy) : cy;
        p.cubicTo(rx, ry, x2, y2, x, y);
        pcx = x2;
        pcy = y2;
        cx = x;
        cy = y;
        prevCmd = cmd;
        break;
      case 'Q':
        var x1 = t.num(), y1 = t.num(), x = t.num(), y = t.num();
        if (rel) {
          x1 += cx;
          y1 += cy;
          x += cx;
          y += cy;
        }
        p.quadraticBezierTo(x1, y1, x, y);
        pqx = x1;
        pqy = y1;
        cx = x;
        cy = y;
        prevCmd = cmd;
        break;
      case 'T':
        var x = t.num(), y = t.num();
        if (rel) {
          x += cx;
          y += cy;
        }
        final qx = (prevCmd != null && 'QqTt'.contains(prevCmd)) ? 2 * cx - (pqx ?? cx) : cx;
        final qy = (prevCmd != null && 'QqTt'.contains(prevCmd)) ? 2 * cy - (pqy ?? cy) : cy;
        p.quadraticBezierTo(qx, qy, x, y);
        pqx = qx;
        pqy = qy;
        cx = x;
        cy = y;
        prevCmd = cmd;
        break;
      case 'A':
        final rx = t.num().abs(), ry = t.num().abs();
        final rot = t.num();
        final large = t.num() != 0;
        final sweep = t.num() != 0;
        var x = t.num(), y = t.num();
        if (rel) {
          x += cx;
          y += cy;
        }
        if (rx == 0 || ry == 0) {
          p.lineTo(x, y);
        } else if (rot % 180 != 0) {
          // rotated ellipse: fall back to a quadratic-ish approximation
          p.arcToPoint(Offset(x, y), radius: Radius.elliptical(rx, ry), largeArc: large, clockwise: sweep);
        } else {
          p.arcToPoint(Offset(x, y), radius: Radius.elliptical(rx, ry), largeArc: large, clockwise: sweep);
        }
        cx = x;
        cy = y;
        prevCmd = cmd;
        break;
      case 'Z':
        p.close();
        cx = sx;
        cy = sy;
        prevCmd = cmd;
        break;
      default:
        return p;
    }
  }
  return p;
}

class _Tokens {
  final String s;
  int i = 0;
  _Tokens(this.s);

  bool get hasMore {
    _skip();
    return i < s.length;
  }

  void _skip() {
    while (i < s.length) {
      final c = s.codeUnitAt(i);
      final isSpace = c == 32 || c == 9 || c == 10 || c == 13 || c == 44;
      if (isSpace) {
        i++;
      } else {
        break;
      }
    }
  }

  String? peekCommand() {
    _skip();
    if (i >= s.length) return null;
    final c = s[i];
    if ('MmLlHhVvCcSsQqTtAaZz'.contains(c)) return c;
    return null;
  }

  String readCommand() {
    _skip();
    return s[i++];
  }

  double num() {
    _skip();
    final start = i;
    if (i < s.length && (s[i] == '-' || s[i] == '+')) i++;
    while (i < s.length && _isDigit(s.codeUnitAt(i))) {
      i++;
    }
    if (i < s.length && s[i] == '.') {
      i++;
      while (i < s.length && _isDigit(s.codeUnitAt(i))) {
        i++;
      }
    }
    if (i < s.length && (s[i] == 'e' || s[i] == 'E')) {
      i++;
      if (i < s.length && (s[i] == '-' || s[i] == '+')) i++;
      while (i < s.length && _isDigit(s.codeUnitAt(i))) {
        i++;
      }
    }
    if (i == start) return 0;
    return double.tryParse(s.substring(start, i)) ?? 0;
  }

  static bool _isDigit(int c) => c >= 48 && c <= 57;
}
