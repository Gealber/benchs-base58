#ifndef BENCHS_FD_COMPAT_H
#define BENCHS_FD_COMPAT_H

/* Minimal compatibility shim for Firedancer's base58 implementation.
   Provides the subset of fd_util_base.h, fd_bits.h, and fd_avx.h that
   is used by fd_base58.c / fd_base58_tmpl.c / fd_base58_avx.h.        */

#include <string.h>
#include <immintrin.h>

/* ---------- primitive types ----------------------------------------- */
typedef unsigned char  uchar;
typedef unsigned short ushort;
typedef unsigned int   uint;
typedef unsigned long  ulong;

/* ---------- prototype guards (no-ops for C) ------------------------- */
#define FD_PROTOTYPES_BEGIN
#define FD_PROTOTYPES_END

/* ---------- function attributes (no-ops for our purposes) ----------- */
#define FD_FN_CONST
#define FD_FN_PURE

/* ---------- branch prediction hints --------------------------------- */
#define FD_LIKELY(x)   __builtin_expect(!!(x), 1)
#define FD_UNLIKELY(x) __builtin_expect(!!(x), 0)

/* ---------- token concatenation ------------------------------------- */
#define FD_CONCAT3_(a,b,c)          a##b##c
#define FD_EXPAND_THEN_CONCAT3(a,b,c) FD_CONCAT3_(a,b,c)

/* ---------- memory operations: unaligned load/store ----------------- */
#define FD_LOAD(T, src) \
  (__extension__({ T _fd_load_tmp; memcpy(&_fd_load_tmp, (void const *)(src), sizeof(T)); _fd_load_tmp; }))

#define FD_STORE(T, dst, val) \
  (__extension__({ T _fd_store_tmp = (val); memcpy((void *)(dst), &_fd_store_tmp, sizeof(T)); }))

/* ---------- byte-swap ----------------------------------------------- */
static inline uint  fd_uint_bswap (uint  x) { return __builtin_bswap32(x); }
static inline ulong fd_ulong_bswap(ulong x) { return __builtin_bswap64(x); }

/* ---------- unaligned uint load ------------------------------------ */
static inline uint fd_uint_load_4(void const *p) {
    uint t; memcpy(&t, p, 4); return t;
}

/* ---------- memset ------------------------------------------------- */
#define fd_memset(d, c, sz) memset((d), (c), (sz))

/* ---------- scalar ulong helpers ----------------------------------- */
static inline ulong fd_ulong_if(int c, ulong t, ulong f) { return c ? t : f; }
static inline void  fd_ulong_store_if(int c, ulong *p, ulong v) { ulong _[1]; *(c ? p : _) = v; }
static inline ulong fd_ulong_min(ulong x, ulong y) { return (x < y) ? x : y; }

#define FD_ULONG_ALIGN_UP(x, a) (((ulong)(x) + ((a) - 1UL)) & ~((a) - 1UL))

static inline ulong fd_ulong_mask_lsb(int n) {
    /* (((ulong)(n<64)) << (n&63)) - 1UL  — safe for n in [0,64] */
    return (ulong)((((ulong)(n < 64)) << (n & 63)) - 1UL);
}

static inline int fd_ulong_find_lsb(ulong x)              { return __builtin_ctzll(x); }
static inline int fd_ulong_find_lsb_w_default(ulong x, int d) { return x ? __builtin_ctzll(x) : d; }

/* ---------- AVX capability flag ------------------------------------ */
#define FD_HAS_AVX 1

/* W_ATTR: 32-byte alignment for AVX2 vectors */
#define W_ATTR __attribute__((aligned(32)))

/* ---------- AVX vector types --------------------------------------- */
#define wl_t  __m256i   /* 4-wide signed 64-bit long */
#define wc_t  __m256i   /* vector conditional (all-0 or all-1 per lane) */
#define wuc_t __m256i   /* 32-byte uchar vector */

/* ---------- wl constructors ---------------------------------------- */
#define wl(l0,l1,l2,l3) _mm256_setr_epi64x((long long)(l0),(long long)(l1),(long long)(l2),(long long)(l3))
#define wl_bcast(l0)    _mm256_set1_epi64x((long long)(l0))

/* ---------- wl memory ops ------------------------------------------ */
static inline wl_t wl_ld(long const *p) { return _mm256_load_si256((__m256i const *)p); }

/* ---------- wl arithmetic ------------------------------------------ */
#define wl_sub(a,b)         _mm256_sub_epi64((a),(b))
#define wl_shl(a,imm)       _mm256_slli_epi64((a),(imm))
#define wl_shru(a,imm)      _mm256_srli_epi64((a),(imm))
#define wl_shru_vector(a,b) _mm256_srlv_epi64((a),(b))
#define wl_and(a,b)         _mm256_and_si256((a),(b))

/* ---------- wl comparisons (return wc_t mask) ---------------------- */
#define wl_eq(a,b) _mm256_cmpeq_epi64((a),(b))
#define wl_gt(a,b) _mm256_cmpgt_epi64((a),(b))

/* wuc_ld / wuc_ldu / wuc_stu are defined in fd_base58_avx.h */

#endif /* BENCHS_FD_COMPAT_H */
