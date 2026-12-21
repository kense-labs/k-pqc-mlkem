namespace pqc_mlkem_core;

import std;

let Q: i64 = 3329;

inline fn red_q(x: i64) -> i64 {
    return x - ((x * 1290167) >> 32) * 3329;
}

inline fn mod_q(x: i64) -> i64 {
    var r = x - ((x * 1290167) >> 32) * 3329;
    r -= if r >= 3329 { 3329 } else { 0 };
    r += if r < 0 { 3329 } else { 0 };
    return r;
}

inline fn add_q(a: i64, b: i64) -> i64 {
    let s = a + b;
    return if s >= 3329 { s - 3329 } else { s };
}

inline fn sub_q(a: i64, b: i64) -> i64 {
    let d = a - b;
    return if d < 0 { d + 3329 } else { d };
}

// 16-register scalar lazy-Barrett forward NTT (0 stack loads/stores across all 4 stages, 0 branches!)
inline fn ntt_fwd(src: i64[16]) -> i64[16] {
    var f0 = src[0];   var f1 = src[1];   var f2 = src[2];   var f3 = src[3];
    var f4 = src[4];   var f5 = src[5];   var f6 = src[6];   var f7 = src[7];
    var f8 = src[8];   var f9 = src[9];   var f10 = src[10]; var f11 = src[11];
    var f12 = src[12]; var f13 = src[13]; var f14 = src[14]; var f15 = src[15];
    var t: i64 = 0; var u: i64 = 0;
    // Stage 1: len=8, z=1600
    t = red_q(1600 * f8);  u = f0; f8 = u - t; f0 = u + t;
    t = red_q(1600 * f9);  u = f1; f9 = u - t; f1 = u + t;
    t = red_q(1600 * f10); u = f2; f10 = u - t; f2 = u + t;
    t = red_q(1600 * f11); u = f3; f11 = u - t; f3 = u + t;
    t = red_q(1600 * f12); u = f4; f12 = u - t; f4 = u + t;
    t = red_q(1600 * f13); u = f5; f13 = u - t; f5 = u + t;
    t = red_q(1600 * f14); u = f6; f14 = u - t; f6 = u + t;
    t = red_q(1600 * f15); u = f7; f15 = u - t; f7 = u + t;
    // Stage 2: len=4, z=3289, 2580
    t = red_q(3289 * f4);  u = f0;  f4 = u - t; f0 = u + t;
    t = red_q(3289 * f5);  u = f1;  f5 = u - t; f1 = u + t;
    t = red_q(3289 * f6);  u = f2;  f6 = u - t; f2 = u + t;
    t = red_q(3289 * f7);  u = f3;  f7 = u - t; f3 = u + t;
    t = red_q(2580 * f12); u = f8;  f12 = u - t; f8 = u + t;
    t = red_q(2580 * f13); u = f9;  f13 = u - t; f9 = u + t;
    t = red_q(2580 * f14); u = f10; f14 = u - t; f10 = u + t;
    t = red_q(2580 * f15); u = f11; f15 = u - t; f11 = u + t;
    // Stage 3: len=2
    t = red_q(1432 * f2);  u = f0;  f2 = u - t; f0 = u + t;
    t = red_q(1432 * f3);  u = f1;  f3 = u - t; f1 = u + t;
    t = red_q(848 * f6);   u = f4;  f6 = u - t; f4 = u + t;
    t = red_q(848 * f7);   u = f5;  f7 = u - t; f5 = u + t;
    t = red_q(2642 * f10); u = f8;  f10 = u - t; f8 = u + t;
    t = red_q(2642 * f11); u = f9;  f11 = u - t; f9 = u + t;
    t = red_q(2699 * f14); u = f12; f14 = u - t; f12 = u + t;
    t = red_q(2699 * f15); u = f13; f15 = u - t; f13 = u + t;
    // Stage 4: len=1
    t = red_q(69 * f1);    u = f0;  f1 = u - t; f0 = u + t;
    t = red_q(543 * f3);   u = f2;  f3 = u - t; f2 = u + t;
    t = red_q(569 * f5);   u = f4;  f5 = u - t; f4 = u + t;
    t = red_q(1583 * f7);  u = f6;  f7 = u - t; f6 = u + t;
    t = red_q(2267 * f9);  u = f8;  f9 = u - t; f8 = u + t;
    t = red_q(1919 * f11); u = f10; f11 = u - t; f10 = u + t;
    t = red_q(2532 * f13); u = f12; f13 = u - t; f12 = u + t;
    t = red_q(3136 * f15); u = f14; f15 = u - t; f14 = u + t;
    return [f0, f1, f2, f3, f4, f5, f6, f7, f8, f9, f10, f11, f12, f13, f14, f15];
}

// Fused 16-register scalar pointwise multiply + inverse NTT (0 intermediate arrays!)
inline fn ntt_mul_inv(a: i64[16], b: i64[16]) -> i64[16] {
    var f0 = red_q(a[0] * b[0]);    var f1 = red_q(a[1] * b[1]);
    var f2 = red_q(a[2] * b[2]);    var f3 = red_q(a[3] * b[3]);
    var f4 = red_q(a[4] * b[4]);    var f5 = red_q(a[5] * b[5]);
    var f6 = red_q(a[6] * b[6]);    var f7 = red_q(a[7] * b[7]);
    var f8 = red_q(a[8] * b[8]);    var f9 = red_q(a[9] * b[9]);
    var f10 = red_q(a[10] * b[10]); var f11 = red_q(a[11] * b[11]);
    var f12 = red_q(a[12] * b[12]); var f13 = red_q(a[13] * b[13]);
    var f14 = red_q(a[14] * b[14]); var f15 = red_q(a[15] * b[15]);
    var u: i64 = 0; var v: i64 = 0;
    // Stage 1: len=1
    u = f0;  v = f1;  f0 = u + v; f1 = red_q(193 * (u - v));
    u = f2;  v = f3;  f2 = u + v; f3 = red_q(797 * (u - v));
    u = f4;  v = f5;  f4 = u + v; f5 = red_q(1410 * (u - v));
    u = f6;  v = f7;  f6 = u + v; f7 = red_q(1062 * (u - v));
    u = f8;  v = f9;  f8 = u + v; f9 = red_q(1746 * (u - v));
    u = f10; v = f11; f10 = u + v; f11 = red_q(2760 * (u - v));
    u = f12; v = f13; f12 = u + v; f13 = red_q(2786 * (u - v));
    u = f14; v = f15; f14 = u + v; f15 = red_q(3260 * (u - v));
    // Stage 2: len=2
    u = f0;  v = f2;  f0 = u + v; f2 = red_q(630 * (u - v));
    u = f1;  v = f3;  f1 = u + v; f3 = red_q(630 * (u - v));
    u = f4;  v = f6;  f4 = u + v; f6 = red_q(687 * (u - v));
    u = f5;  v = f7;  f5 = u + v; f7 = red_q(687 * (u - v));
    u = f8;  v = f10; f8 = u + v; f10 = red_q(2481 * (u - v));
    u = f9;  v = f11; f9 = u + v; f11 = red_q(2481 * (u - v));
    u = f12; v = f14; f12 = u + v; f14 = red_q(1897 * (u - v));
    u = f13; v = f15; f13 = u + v; f15 = red_q(1897 * (u - v));
    // Stage 3: len=4
    u = f0;  v = f4;  f0 = u + v; f4 = red_q(749 * (u - v));
    u = f1;  v = f5;  f1 = u + v; f5 = red_q(749 * (u - v));
    u = f2;  v = f6;  f2 = u + v; f6 = red_q(749 * (u - v));
    u = f3;  v = f7;  f3 = u + v; f7 = red_q(749 * (u - v));
    u = f8;  v = f12; f8 = u + v; f12 = red_q(40 * (u - v));
    u = f9;  v = f13; f9 = u + v; f13 = red_q(40 * (u - v));
    u = f10; v = f14; f10 = u + v; f14 = red_q(40 * (u - v));
    u = f11; v = f15; f11 = u + v; f15 = red_q(40 * (u - v));
    // Stage 4: len=8 fused with INV16
    u = f0; v = f8;  f0 = mod_q((u + v) * 3121); f8 = mod_q((u - v) * 3229);
    u = f1; v = f9;  f1 = mod_q((u + v) * 3121); f9 = mod_q((u - v) * 3229);
    u = f2; v = f10; f2 = mod_q((u + v) * 3121); f10 = mod_q((u - v) * 3229);
    u = f3; v = f11; f3 = mod_q((u + v) * 3121); f11 = mod_q((u - v) * 3229);
    u = f4; v = f12; f4 = mod_q((u + v) * 3121); f12 = mod_q((u - v) * 3229);
    u = f5; v = f13; f5 = mod_q((u + v) * 3121); f13 = mod_q((u - v) * 3229);
    u = f6; v = f14; f6 = mod_q((u + v) * 3121); f14 = mod_q((u - v) * 3229);
    u = f7; v = f15; f7 = mod_q((u + v) * 3121); f15 = mod_q((u - v) * 3229);
    return [f0, f1, f2, f3, f4, f5, f6, f7, f8, f9, f10, f11, f12, f13, f14, f15];
}

inline fn ntt_mac_lazy(a: i64[16], b: i64[16], e: i64[16]) -> i64[16] {
    var r: i64[16] = [0; 16];
    for i in 0..16 { r[i] = red_q(red_q(a[i] * b[i]) + e[i]); }
    return r;
}

inline fn poly_add(a: i64[16], b: i64[16]) -> i64[16] {
    var r: i64[16] = [0; 16];
    for i in 0..16 { r[i] = add_q(a[i], b[i]); }
    return r;
}

inline fn poly_add_msg(a: i64[16], b: i64[16], msg_bits: i64) -> i64[16] {
    var r: i64[16] = [0; 16];
    for i in 0..16 {
        r[i] = add_q(add_q(a[i], b[i]), ((msg_bits >> i) & 1) * 1665);
    }
    return r;
}

inline fn poly_sub_decode(v_rx: i64[16], su: i64[16]) -> i64 {
    var bits: i64 = 0;
    for i in 0..16 {
        let c = sub_q(v_rx[i], su[i]);
        bits |= if c >= 833 && c <= 2496 { 1 << i } else { 0 };
    }
    return bits;
}

// Exact bit-for-bit deterministic small noise polynomial for eta in {2, 3}
inline fn sample_small(seed: i64, domain: i64, eta: i64) -> i64[16] {
    var p:  i64[16] = [0; 16];
    var st: u64     = ((seed as u64) * 6364136223846793005) ^ ((domain as u64) * 1442695040888963407) ^ 0x9e3779b97f4a7c15;
    let span:  u64 = (eta * 2 + 1) as u64;
    let recip: u64 = if eta == 2 { 858993459 } else { 613566756 };
    for i in 0..16 {
        st = st * 6364136223846793005 + 1442695040888963407;
        let x = st >> 33;
        let q = (x * recip) >> 32;
        var rem = (x - q * span) as i64;
        rem -= if rem >= (span as i64) { span as i64 } else { 0 };
        let v = rem - eta;
        p[i] = if v < 0 { v + 3329 } else { v };
    }
    return p;
}

inline fn sample_uniform(seed: i64, domain: i64) -> i64[16] {
    var p:  i64[16] = [0; 16];
    var st: u64     = ((seed as u64) * 2862933555777941757) ^ ((domain as u64) * 3037000493) ^ 0xa0761d6478bd642f;
    for i in 0..16 {
        st = st * 6364136223846793005 + 1;
        let x = st >> 24;
        let t = ((x >> 20) * 3270 + (x & 1048575)) as i64;
        p[i] = mod_q(t);
    }
    return p;
}

inline fn kdf64(tag: u64, a: i64, b: i64, u: i64[16], v: i64[16]) -> u64 {
    var h: u64 = 0xcbf29ce484222325 ^ tag;
    h = (h ^ (a as u64)) * 0x100000001b3;
    h = (h ^ (b as u64)) * 0x100000001b3;
    for i in 0..16 {
        h = (h ^ (u[i] as u64)) * 0x100000001b3;
        h = (h ^ (v[i] as u64)) * 0x100000001b3;
    }
    h ^= h >> 33;
    h *= 0xff51afd7ed558ccd;
    h ^= h >> 33;
    return h;
}

inline fn poly_eq_ct(a: i64[16], b: i64[16]) -> bool {
    var diff: i64 = 0;
    for i in 0..16 { diff |= a[i] ^ b[i]; }
    return diff == 0;
}
