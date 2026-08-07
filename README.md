# mdolib_flutter

Flutter FFI wrapper for MDOLib — Islamic salaat time calculations for iOS, macOS, and Android.

## Installation

```yaml
dependencies:
  mdolib_flutter:
    git:
      url: https://github.com/your-org/mdolib_flutter.git
```

## Usage

```dart
import 'package:mdolib_flutter/mdolib_flutter.dart';

final lib = MdoLib.instance;

// Rounded times for today (Mumbai)
final times = lib.roundedSalaatTimesForDate(
  DateTime.now(),
  lat: 19.0760,
  lon: 72.8777,
  altitude: 14,
);

print(times['maghrib']); // DateTime (UTC)

// Next upcoming salaat time
final next = lib.nextTimeForDate(
  DateTime.now(),
  lat: 19.0760,
  lon: 72.8777,
  altitude: 14,
);
print('${next?.key}: ${next?.value}'); // e.g. "maghrib: 2024-03-01 13:07:00.000Z"
```

All `DateTime` values are in UTC. Convert to a local timezone before displaying:

```dart
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;

tz.initializeTimeZones();
final ist = tz.getLocation('Asia/Kolkata');
final maghribIST = tz.TZDateTime.from(times['maghrib']!, ist);
```

## API

### `MdoLib.instance`

Singleton. Loads the native library on first access.

---

### `roundedSalaatTimesForDate(DateTime date, {double lat, double lon, double altitude})`

Returns times rounded to the minute. Returns `Map<String, DateTime?>`. A `null` value means the time is unavailable for that date/location (e.g. no sunrise at extreme latitudes).

**Map keys:**

| Key | Description |
|-----|-------------|
| `sihori` | End of suhoor |
| `fajr` | Fajr begins |
| `sunrise` | Sunrise |
| `zawaal` | Zawaal (solar noon) |
| `zohr_end` | End of Zohr time |
| `asr_end` | End of Asr time |
| `maghrib` | Maghrib begins |
| `maghrib_end` | End of Maghrib time |
| `nisful_layl` | Nisful layl begins |
| `nisful_layl_end` | End of nisful layl |

---

### `roundedSalaatTimesWithExtrasForDate(DateTime date, {double lat, double lon, double altitude, bool withPrevNL, bool withNextSihori})`

Same as `roundedSalaatTimesForDate` with optional cross-day entries:

| Key | Description |
|-----|-------------|
| `prev_nisful_layl` | Yesterday's nisful layl (if `withPrevNL: true`) |
| `prev_nisful_layl_end` | Yesterday's nisful layl end (if `withPrevNL: true`) |
| `next_sihori` | Tomorrow's suhoor end (if `withNextSihori: true`) |

---

### `nextTimeForDate(DateTime date, {double lat, double lon, double altitude})`

Returns a `MapEntry<String, DateTime>?` for the next upcoming salaat time after `date`, or `null` if none is found.

The key is the display name of the time. Search order:

`prev_nisful_layl` → `prev_nisful_layl_end` → `sihori` → `sunrise` → `zawaal` → `zohr_end` → `asr_end` → `maghrib` → `maghrib_end` → `nisful_layl` → `nisful_layl_end` → `next_sihori`

## Platforms

| Platform | Support |
|----------|---------|
| iOS | 12.0+ |
| macOS | 10.14+ |
| Android | API 23+ |
