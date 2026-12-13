import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../models/doctor.dart';
import '../models/slot.dart';
import '../services/api_service.dart';
import '../theme.dart';
import '../widgets.dart';

String _iso(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

String _label(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}-${d.month.toString().padLeft(2, '0')}-${d.year}';

DateTime _firstWeekday() {
  var d = DateTime.now().add(const Duration(days: 1));
  while (d.weekday > 5) {
    d = d.add(const Duration(days: 1));
  }
  return d;
}

class SlotsScreen extends StatefulWidget {
  const SlotsScreen({super.key});

  @override
  State<SlotsScreen> createState() => _SlotsScreenState();
}

class _SlotsScreenState extends State<SlotsScreen> {
  static const double size = 300;

  Doctor? _doctor;
  List<AppointmentType> _types = [];
  AppointmentType? _type;
  DateTime _date = _firstWeekday();
  List<Slot> _slots = [];
  int? _selected;
  bool _loading = true;
  bool _booking = false;
  String? _error;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_doctor == null) {
      _doctor = ModalRoute.of(context)!.settings.arguments as Doctor;
      _init();
    }
  }

  Future<void> _init() async {
    try {
      _types = await ApiService.instance.appointmentTypes();
      _type = _types.isNotEmpty ? _types.first : null;
      await _loadSlots();
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    }
  }

  Future<void> _loadSlots() async {
    if (_type == null) return;
    setState(() {
      _loading = true;
      _error = null;
      _selected = null;
    });
    try {
      final r = await ApiService.instance
          .slots(_doctor!.id, _iso(_date), _type!.name);
      if (!mounted) return;
      final first = r.indexWhere((s) => s.free);
      setState(() {
        _slots = r;
        _selected = first == -1 ? null : first;
        _loading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    }
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 60)),
      selectableDayPredicate: (day) => day.weekday <= 5,
    );
    if (d != null) {
      _date = d;
      await _loadSlots();
    }
  }

  void _tap(Offset p) {
    final n = _slots.length;
    if (n == 0) return;
    final dx = p.dx - size / 2, dy = p.dy - size / 2;
    var deg = math.atan2(dx, -dy) * 180 / math.pi;
    if (deg < 0) deg += 360;
    final step = 360 / n;
    final i = ((deg + step / 2) / step).floor() % n;
    if (_slots[i].free) setState(() => _selected = i);
  }

  Future<void> _book() async {
    final s = _slots[_selected!];
    setState(() => _booking = true);
    try {
      final a = await ApiService.instance
          .book(_doctor!.id, _type!.name, _iso(_date), s.time);
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/ticket', arguments: a);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _booking = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
      await _loadSlots();
    }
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
              Text('Dr ${_doctor?.name ?? ''}',
                  style: const TextStyle(color: AppColors.mute)),
              const SizedBox(height: 10),
              Wrap(spacing: 6, children: [
                for (final t in _types)
                  ChoiceChip(
                    label: Text('${t.name} · ${t.duration} min'),
                    selected: t == _type,
                    onSelected: (_) {
                      _type = t;
                      _loadSlots();
                    },
                  ),
              ]),
              TextButton.icon(
                onPressed: _pickDate,
                icon: const Icon(Icons.calendar_today, size: 18),
                label: Text(_label(_date)),
              ),
              ErrorText(_error),
              Expanded(child: Center(child: _dial())),
              GoButton(
                _selected == null
                    ? 'Aucun créneau'
                    : 'Réserver ${_slots[_selected!].time}',
                _selected == null ? null : _book,
                loading: _booking,
              ),
            ]),
          ),
        ),
      );

  Widget _dial() {
    if (_loading) return const CircularProgressIndicator();
    if (_slots.isEmpty) {
      return const Text('Aucun créneau ce jour-là.',
          style: TextStyle(color: AppColors.mute));
    }
    return GestureDetector(
      onTapDown: (d) => _tap(d.localPosition),
      child: CustomPaint(
        size: const Size(size, size),
        painter: _PetalPainter(_slots, _selected),
      ),
    );
  }
}

class _PetalPainter extends CustomPainter {
  _PetalPainter(this.slots, this.selected);
  final List<Slot> slots;
  final int? selected;

  @override
  void paint(Canvas canvas, Size size) {
    final n = slots.length;
    if (n == 0) return;
    final c = Offset(size.width / 2, size.height / 2);
    final k = size.width / 260;
    final maxRx = math.pi * 68 / n * 0.85;
    for (var i = 0; i < n; i++) {
      final sel = i == selected, free = slots[i].free;
      final d = (sel ? 78 : free ? 68 : 60) * k;
      final rx = (sel ? math.min(15, maxRx * 1.3) : math.min(11, maxRx)) * k;
      final ry = (sel ? 26 : free ? 19 : 12) * k;
      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.rotate(i * 2 * math.pi / n);
      final rect =
          Rect.fromCenter(center: Offset(0, -d), width: rx * 2, height: ry * 2);
      canvas.drawOval(
          rect,
          Paint()
            ..color = sel
                ? AppColors.accent
                : free
                    ? AppColors.green2
                    : AppColors.mint);
      if (sel) {
        canvas.drawOval(
            rect,
            Paint()
              ..color = AppColors.ink
              ..style = PaintingStyle.stroke
              ..strokeWidth = 3);
      }
      canvas.restore();
    }
    canvas.drawCircle(c, 40 * k, Paint()..color = AppColors.ink);
    _text(canvas, c.translate(0, -8 * k),
        selected == null ? '--:--' : slots[selected!].time,
        titleStyle(19 * k, color: AppColors.accent));
    _text(canvas, c.translate(0, 14 * k), selected == null ? '' : 'libre',
        TextStyle(color: Colors.white, fontSize: 11 * k));
  }

  void _text(Canvas canvas, Offset center, String s, TextStyle st) {
    final tp = TextPainter(
        text: TextSpan(text: s, style: st), textDirection: TextDirection.ltr)
      ..layout();
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant _PetalPainter old) =>
      old.selected != selected || old.slots != slots;
}
