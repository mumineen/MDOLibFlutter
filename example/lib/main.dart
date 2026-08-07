import 'package:flutter/material.dart';
import 'package:mdolib_flutter/mdolib_flutter.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

void main() {
  tz.initializeTimeZones();
  runApp(const MdoLibExampleApp());
}

class MdoLibExampleApp extends StatelessWidget {
  const MdoLibExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'MDOLib Example',
      home: SalaatTimesPage(),
    );
  }
}

class SalaatTimesPage extends StatefulWidget {
  const SalaatTimesPage({super.key});

  @override
  State<SalaatTimesPage> createState() => _SalaatTimesPageState();
}

class _SalaatTimesPageState extends State<SalaatTimesPage> {
  static const double _lat = 37.5455;
  static const double _lon = -121.9733;
  static const double _alt = 14.0;

  Map<String, DateTime?>? _times;
  MapEntry<String, DateTime>? _next;
  String? _error;

  @override
  void initState() {
    super.initState();
    _compute();
  }

  void _compute() {
    try {
      final lib = MdoLib.instance;
      final now = DateTime.now();
      setState(() {
        _times = lib.roundedSalaatTimesForDate(now, lat: _lat, lon: _lon, altitude: _alt);
        _next  = lib.nextTimeForDate(now, lat: _lat, lon: _lon, altitude: _alt);
        _error = null;
      });
    } catch (e) {
      setState(() => _error = e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('MDOLib Salaat Times — Fremont, CA')),
      body: _error != null
          ? Center(child: Text('Error: $_error'))
          : _times == null
              ? const Center(child: CircularProgressIndicator())
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    ..._times!.entries.map((e) => _row(e.key, e.value)),
                    const Divider(height: 32),
                    _row(
                      'next: ${_next?.key ?? '—'}',
                      _next?.value,
                    ),
                  ],
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: _compute,
        child: const Icon(Icons.refresh),
      ),
    );
  }

  static final _ist = tz.getLocation('America/Los_Angeles');

  Widget _row(String label, DateTime? dt) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label),
            Text(
              dt == null ? '—' : _fmt(tz.TZDateTime.from(dt, _ist)),
              style: const TextStyle(fontFamily: 'monospace'),
            ),
          ],
        ),
      );

  String _fmt(DateTime dt) =>
      '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
}
