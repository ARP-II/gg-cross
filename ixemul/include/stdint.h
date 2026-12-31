/*
 * Adapted for ixemul 49.17 from jjodevbase/ixemul, include/stdint.h
 * (0d45445267cd6969c3473fe6f7feea0557e625fe, GNU Library GPL v2 or later).
 * Use the existing machine types on all three GG targets. No v80 APIs.
 */
#ifndef _STDINT_H
#define _STDINT_H

/* Signed exact-width types and their BSD unsigned counterparts. */
#include <machine/types.h>

/* Exact-width unsigned integer types. */
typedef u_int8_t  uint8_t;
typedef u_int16_t uint16_t;
typedef u_int32_t uint32_t;
typedef u_int64_t uint64_t;

/* Minimum-width integer types. */
typedef int8_t   int_least8_t;
typedef uint8_t  uint_least8_t;
typedef int16_t  int_least16_t;
typedef uint16_t uint_least16_t;
typedef int32_t  int_least32_t;
typedef uint32_t uint_least32_t;
typedef int64_t  int_least64_t;
typedef uint64_t uint_least64_t;

/* GG uses 32-bit int for the fast types up to 32 bits. */
typedef int32_t  int_fast8_t;
typedef uint32_t uint_fast8_t;
typedef int32_t  int_fast16_t;
typedef uint32_t uint_fast16_t;
typedef int32_t  int_fast32_t;
typedef uint32_t uint_fast32_t;
typedef int64_t  int_fast64_t;
typedef uint64_t uint_fast64_t;

/* Greatest-width integer types. */
typedef int64_t  intmax_t;
typedef uint64_t uintmax_t;

/* All three targets have 32-bit pointers and 32-bit long. */
typedef long          intptr_t;
typedef unsigned long uintptr_t;

/* Exact-width limits. */
#define INT8_MIN        (-128)
#define INT8_MAX        127
#define UINT8_MAX       255

#define INT16_MIN       (-32767 - 1)
#define INT16_MAX       32767
#define UINT16_MAX      65535

#define INT32_MIN       (-2147483647 - 1)
#define INT32_MAX       2147483647
#define UINT32_MAX      4294967295U

#define INT64_MIN       (-9223372036854775807LL - 1LL)
#define INT64_MAX       9223372036854775807LL
#define UINT64_MAX      18446744073709551615ULL

/* Minimum-width limits. */
#define INT_LEAST8_MIN   INT8_MIN
#define INT_LEAST8_MAX   INT8_MAX
#define UINT_LEAST8_MAX  UINT8_MAX

#define INT_LEAST16_MIN  INT16_MIN
#define INT_LEAST16_MAX  INT16_MAX
#define UINT_LEAST16_MAX UINT16_MAX

#define INT_LEAST32_MIN  INT32_MIN
#define INT_LEAST32_MAX  INT32_MAX
#define UINT_LEAST32_MAX UINT32_MAX

#define INT_LEAST64_MIN  INT64_MIN
#define INT_LEAST64_MAX  INT64_MAX
#define UINT_LEAST64_MAX UINT64_MAX

/* Fast-width limits. */
#define INT_FAST8_MIN    INT32_MIN
#define INT_FAST8_MAX    INT32_MAX
#define UINT_FAST8_MAX   UINT32_MAX

#define INT_FAST16_MIN   INT32_MIN
#define INT_FAST16_MAX   INT32_MAX
#define UINT_FAST16_MAX  UINT32_MAX

#define INT_FAST32_MIN   INT32_MIN
#define INT_FAST32_MAX   INT32_MAX
#define UINT_FAST32_MAX  UINT32_MAX

#define INT_FAST64_MIN   INT64_MIN
#define INT_FAST64_MAX   INT64_MAX
#define UINT_FAST64_MAX  UINT64_MAX

/* Greatest-width limits. */
#define INTMAX_MIN       INT64_MIN
#define INTMAX_MAX       INT64_MAX
#define UINTMAX_MAX      UINT64_MAX

/* Pointer-capable integer limits. */
#define INTPTR_MIN       (-2147483647L - 1L)
#define INTPTR_MAX       2147483647L
#define UINTPTR_MAX      4294967295UL

/* Match the target compiler's ptrdiff_t, size_t and wchar_t. */
#ifdef __mc68000__
#define PTRDIFF_MIN      INTPTR_MIN
#define PTRDIFF_MAX      INTPTR_MAX
#define SIZE_MAX         UINTPTR_MAX
#define WCHAR_MIN        0U
#define WCHAR_MAX        UINT32_MAX
#else
#define PTRDIFF_MIN      INT32_MIN
#define PTRDIFF_MAX      INT32_MAX
#define SIZE_MAX         UINT32_MAX
#define WCHAR_MIN        INTPTR_MIN
#define WCHAR_MAX        INTPTR_MAX
#endif

#ifndef SIG_ATOMIC_MIN
#define SIG_ATOMIC_MIN   INT32_MIN
#endif
#ifndef SIG_ATOMIC_MAX
#define SIG_ATOMIC_MAX   INT32_MAX
#endif

/*
 * Integer constant macros.
 *
 * For 8- and 16-bit types, integer promotion yields int on this target.
 * 32-bit unsigned constants require U; 64-bit constants use GCC's
 * long long suffixes, already used by ixemul's m68k type definitions.
 */
#define INT8_C(c)        c
#define UINT8_C(c)       c
#define INT16_C(c)       c
#define UINT16_C(c)      c
#define INT32_C(c)       c
#define UINT32_C(c)      c ## U
#define INT64_C(c)       c ## LL
#define UINT64_C(c)      c ## ULL

#define INTMAX_C(c)      c ## LL
#define UINTMAX_C(c)     c ## ULL

/* GCC 2.95's stddef.h supplies unsigned int wint_t. */
#define WINT_MIN         0U
#define WINT_MAX         UINT32_MAX

#endif /* _STDINT_H */
