// AUTO GENERATED FILE, DO NOT EDIT.
// ignore_for_file: camel_case_types, non_constant_identifier_names, unnecessary_cast

import 'dart:ffi' as ffi;

/// Bindings for MDOLib FFI shim.
/// Regenerate with: dart run ffigen --config ffigen.yaml
class MdoLibFFIBindings {
  final ffi.DynamicLibrary _dylib;

  MdoLibFFIBindings(this._dylib);

  late final _mdo_ffi_get_all_times_ptr = _dylib.lookup<
      ffi.NativeFunction<
          ffi.Void Function(
            ffi.Int32,
            ffi.Int32,
            ffi.Int32,
            ffi.Double,
            ffi.Double,
            ffi.Double,
            ffi.Pointer<MdoFfiSalaatTimesT>,
          )>>('mdo_ffi_get_all_times');

  late final _mdo_ffi_get_all_times = _mdo_ffi_get_all_times_ptr.asFunction<
      void Function(
        int,
        int,
        int,
        double,
        double,
        double,
        ffi.Pointer<MdoFfiSalaatTimesT>,
      )>();

  void mdo_ffi_get_all_times(
    int year,
    int month,
    int day,
    double latitude,
    double longitude,
    double altitude,
    ffi.Pointer<MdoFfiSalaatTimesT> out,
  ) {
    return _mdo_ffi_get_all_times(year, month, day, latitude, longitude, altitude, out);
  }

  late final _mdo_ffi_get_all_times_rounded_ptr = _dylib.lookup<
      ffi.NativeFunction<
          ffi.Void Function(
            ffi.Int32,
            ffi.Int32,
            ffi.Int32,
            ffi.Double,
            ffi.Double,
            ffi.Double,
            ffi.Pointer<MdoFfiSalaatTimesT>,
          )>>('mdo_ffi_get_all_times_rounded');

  late final _mdo_ffi_get_all_times_rounded =
      _mdo_ffi_get_all_times_rounded_ptr.asFunction<
          void Function(
            int,
            int,
            int,
            double,
            double,
            double,
            ffi.Pointer<MdoFfiSalaatTimesT>,
          )>();

  void mdo_ffi_get_all_times_rounded(
    int year,
    int month,
    int day,
    double latitude,
    double longitude,
    double altitude,
    ffi.Pointer<MdoFfiSalaatTimesT> out,
  ) {
    return _mdo_ffi_get_all_times_rounded(year, month, day, latitude, longitude, altitude, out);
  }
}

/// Mirrors mdo_ffi_salaat_times_t from ffi_export.h.
/// All fields are Unix epoch seconds; -1 means unavailable.
final class MdoFfiSalaatTimesT extends ffi.Struct {
  @ffi.Int64()
  external int sihori;

  @ffi.Int64()
  external int fajr;

  @ffi.Int64()
  external int sunrise;

  @ffi.Int64()
  external int sunrise_safe;

  @ffi.Int64()
  external int zawaal;

  @ffi.Int64()
  external int zohr_end;

  @ffi.Int64()
  external int asr_end;

  @ffi.Int64()
  external int maghrib;

  @ffi.Int64()
  external int maghrib_safe;

  @ffi.Int64()
  external int maghrib_end;

  @ffi.Int64()
  external int nisful_layl;

  @ffi.Int64()
  external int nisful_layl_end;
}
