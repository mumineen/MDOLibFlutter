import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';

import 'src/bindings.dart';

/// Dart equivalent of MDOLib's prayer-time methods.
///
/// Each method mirrors its Obj-C counterpart and returns a
/// [Map<String, DateTime?>] with the same string keys as the original
/// NSDictionary. A null value means that time is unavailable for the
/// given date/location (e.g. no sunrise at extreme latitudes).
///
/// Usage:
///   final lib = MdoLib.instance;
///   final times = lib.roundedSalaatTimesForDate(DateTime.now(),
///       lat: 19.07, lon: 72.88, altitude: 14);
///   print(times['maghrib']);
class MdoLib {
  MdoLib._() : _b = MdoLibFFIBindings(_openLib());

  static MdoLib? _instance;
  static MdoLib get instance => _instance ??= MdoLib._();

  final MdoLibFFIBindings _b;

  // ── public API ─────────────────────────────────────────────────────────────

  /// Mirrors [MDOLib roundedSalaatArrayForDate:lat:lon:altitude:].
  ///
  /// Returns times rounded to the minute.
  Map<String, DateTime?> roundedSalaatTimesForDate(
    DateTime date, {
    required double lat,
    required double lon,
    required double altitude,
  }) {
    final d = date.toLocal();
    return _call(d.year, d.month, d.day, lat, lon, altitude);
  }

  /// Mirrors [MDOLib roundedSalaatArrayWithExtraTimesForDate:lat:lon:altitude:
  ///          withPreviousNL:withNextSihori:].
  ///
  /// Starts with today's rounded times and optionally adds:
  ///   'prev_nisful_layl' / 'prev_nisful_layl_end'  — from yesterday
  ///   'next_sihori'                                 — from tomorrow
  Map<String, DateTime?> roundedSalaatTimesWithExtrasForDate(
    DateTime date, {
    required double lat,
    required double lon,
    required double altitude,
    bool withPrevNL = false,
    bool withNextSihori = false,
  }) {
    final result = Map<String, DateTime?>.from(
      roundedSalaatTimesForDate(date, lat: lat, lon: lon, altitude: altitude),
    );

    if (withPrevNL) {
      final prev = date.toLocal().subtract(const Duration(days: 1));
      final prevTimes = roundedSalaatTimesForDate(prev, lat: lat, lon: lon, altitude: altitude);
      result['prev_nisful_layl']     = prevTimes['nisful_layl'];
      result['prev_nisful_layl_end'] = prevTimes['nisful_layl_end'];
    }

    if (withNextSihori) {
      final next = date.toLocal().add(const Duration(days: 1));
      final nextTimes = roundedSalaatTimesForDate(next, lat: lat, lon: lon, altitude: altitude);
      result['next_sihori'] = nextTimes['sihori'];
    }

    return result;
  }

  /// Mirrors [MDOLib getNextTimeForDate:lat:lon:altitude:].
  ///
  /// Returns a single-entry map whose key is the name of the next upcoming
  /// salaat time and whose value is that time. Returns null if no upcoming
  /// time is found (shouldn't happen in practice).
  ///
  /// Search order:
  ///   prev nisful layl → sihori → sunrise → zawaal → zohr end →
  ///   asr end → maghrib → nisful layl → nisful layl end → next sihori
  MapEntry<String, DateTime>? nextTimeForDate(
    DateTime date, {
    required double lat,
    required double lon,
    required double altitude,
  }) {
    final dict = roundedSalaatTimesWithExtrasForDate(
      date,
      lat: lat,
      lon: lon,
      altitude: altitude,
      withPrevNL: true,
      withNextSihori: true,
    );

    const lookup = [
      'prev_nisful_layl',
      'prev_nisful_layl_end',
      'sihori',
      'sunrise',
      'zawaal',
      'zohr_end',
      'asr_end',
      'maghrib',
      'nisful_layl',
      'nisful_layl_end',
      'next_sihori',
    ];

    for (final key in lookup) {
      final t = dict[key];
      if (t != null && t.isAfter(date)) {
        return MapEntry(key, t);
      }
    }
    return null;
  }

  // ── internals ──────────────────────────────────────────────────────────────

  Map<String, DateTime?> _call(int year, int month, int day, double lat, double lon, double alt) {
    final ptr = calloc<MdoFfiSalaatTimesT>();
    try {
      _b.mdo_ffi_get_all_times_rounded(year, month, day, lat, lon, alt, ptr);
      return _structToMap(ptr.ref);
    } finally {
      calloc.free(ptr);
    }
  }

  /// Mirrors the NSDictionary initialisation block in MDOLib.m.
  /// epoch == -1 → null (unavailable), otherwise → DateTime.
  static Map<String, DateTime?> _structToMap(MdoFfiSalaatTimesT s) => {
    'sihori':          _epoch(s.sihori),
    'fajr':            _epoch(s.fajr),
    'sunrise':         _epoch(s.sunrise),
    'zawaal':          _epoch(s.zawaal),
    'zohr_end':        _epoch(s.zohr_end),
    'asr_end':         _epoch(s.asr_end),
    'maghrib':         _epoch(s.maghrib),
    'maghrib_end':     _epoch(s.maghrib_end),
    'nisful_layl':     _epoch(s.nisful_layl),
    'nisful_layl_end': _epoch(s.nisful_layl_end),
  };

  /// Mirrors [NSDate dateWithTimeIntervalSince1970:].
  static DateTime? _epoch(int t) =>
      t == -1 ? null : DateTime.fromMillisecondsSinceEpoch(t * 1000);
}

DynamicLibrary _openLib() {
  if (Platform.isIOS || Platform.isMacOS) {
    // Dynamic framework embedded in the app bundle, resolved via @rpath.
    return DynamicLibrary.open('MDOLibFFI.framework/MDOLibFFI');
  }
  if (Platform.isAndroid) {
    return DynamicLibrary.open('libMDOLibFFI.so');
  }
  throw UnsupportedError('MDOLib FFI is not supported on ${Platform.operatingSystem}');
}
