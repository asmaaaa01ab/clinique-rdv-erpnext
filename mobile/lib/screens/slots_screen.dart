import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../theme.dart';
import '../widgets.dart';

const _taken = {0, 1, 4, 5, 8, 9, 12, 13, 17, 18};

String slotLabel(int i) {
  final m = 8 * 60 + i * 30;
  return '${(m ~/ 60).toString().padLeft(2, '0')}:${(m % 60).toString().padLeft(2, '0')}';
}

class SlotsScreen extends StatefulWidget {
  const SlotsScreen({super.key});
  @override
  State<SlotsScreen> createState() => _SlotsScreenState();
}

class _SlotsScreenState extends State<SlotsScreen> {
  int selected = 5;
  static const size = 300.0;

  void _tap(Offset p) {
    final dx = p.dx - size / 2, dy = p.dy - size / 2;
    var deg = math.atan2(dx, -dy) * 180 / math.pi;
    if (deg < 0) deg += 360;
    final i = ((deg + 9) / 18).floor() % 20;
    if (!_taken.contains(i)) setState(() => selected = i);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(backgroundColor: Colors.white, elevation: 0),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Le cadran\ndu jour', style: titleStyle(26)),
              const SizedBox(height: 6),
              const Text('Jeudi 3 décembre · Dr Benali',
                  style: TextStyle(color: AppColors.mute)),
              Expanded(
                child: Center(
                  child: GestureDetector(
                    onTapDown: (d) => _tap(d.localPosition),
                    child: CustomPaint(
                      size: const Size(size, size),
                      painter: _PetalPainter(selected),
                    ),
                  ),
                ),
              ),
              GoButton('Réserver ${slotLabel(selected)}',
                  () => Navigator.pushNamed(context, '/ticket',
                      arguments: slotLabel(selected))),
            ]),
          ),
        ),
      );
}

class _PetalPainter extends CustomPainter {
  _PetalPainter(this.selected);
  final int selected;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final k = size.width / 260;
    for (var i = 0; i < 20; i++) {
      final sel = i == selected, taken = _taken.contains(i);
      final d = (sel ? 78 : taken ? 60 : 68) * k;
      final rx = (sel ? 15 : 11) * k;
      final ry = (sel ? 26 : taken ? 12 : 19) * k;
      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.rotate(i * 18 * math.pi / 180);
      final rect = Rect.fromCenter(center: Offset(0, -d), width: rx * 2, height: ry * 2);
      canvas.drawOval(rect,
          Paint()..color = sel ? AppColors.accent : taken ? AppColors.mint : AppColors.green2);
      if (sel) {
        canvas.drawOval(rect,
            Paint()
              ..color = AppColors.ink
              ..style = PaintingStyle.stroke
              ..strokeWidth = 3);
      }
      canvas.restore();
    }
    canvas.drawCircle(c, 40 * k, Paint()..color = AppColors.ink);
    _text(canvas, c.translate(0, -8 * k), slotLabel(selected),
        titleStyle(19 * k, color: AppColors.accent));
    _text(canvas, c.translate(0, 14 * k), 'libre',
        TextStyle(color: Colors.white, fontSize: 11 * k));
  }

  void _text(Canvas canvas, Offset center, String s, TextStyle st) {
    final tp = TextPainter(
        text: TextSpan(text: s, style: st), textDirection: TextDirection.ltr)
      ..layout();
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant _PetalPainter old) => old.selected != selected;
}
