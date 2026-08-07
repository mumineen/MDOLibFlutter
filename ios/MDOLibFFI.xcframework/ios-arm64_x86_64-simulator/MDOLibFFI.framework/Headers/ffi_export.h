#ifndef MDO_FFI_EXPORT_H
#define MDO_FFI_EXPORT_H

#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

/*
 * All time fields are Unix epoch seconds (UTC).
 * A value of -1 means the time is unavailable for the given location/date
 * (e.g. no sunrise at extreme latitudes).
 */
typedef struct {
    int64_t sihori;
    int64_t fajr;
    int64_t sunrise;
    int64_t sunrise_safe;    /* rounded variant: sunrise - 60 s; unrounded: same as sunrise */
    int64_t zawaal;
    int64_t zohr_end;
    int64_t asr_end;
    int64_t maghrib;
    int64_t maghrib_safe;    /* rounded variant: maghrib + 60 s; unrounded: same as maghrib */
    int64_t maghrib_end;
    int64_t nisful_layl;
    int64_t nisful_layl_end;
} mdo_ffi_salaat_times_t;

/*
 * Compute raw (unrounded) salaat times.
 *
 * @param year, month, day  Gregorian calendar date in the LOCAL timezone —
 *                          pass the same y/m/d you would display to the user.
 * @param latitude          Decimal degrees, positive = North.
 * @param longitude         Decimal degrees, positive = East.
 * @param altitude          Metres above sea level.
 * @param out               Caller-allocated; all 12 fields are written on return.
 */
void mdo_ffi_get_all_times(int year, int month, int day,
                           double latitude, double longitude, double altitude,
                           mdo_ffi_salaat_times_t *out);

/*
 * Compute salaat times rounded to the minute (Islamically safe rounding).
 * sunrise_safe = sunrise - 60 s (pray Fajr before this).
 * maghrib_safe = maghrib + 60 s (begin Maghrib after this).
 */
void mdo_ffi_get_all_times_rounded(int year, int month, int day,
                                   double latitude, double longitude, double altitude,
                                   mdo_ffi_salaat_times_t *out);

#ifdef __cplusplus
}
#endif

#endif /* MDO_FFI_EXPORT_H */
