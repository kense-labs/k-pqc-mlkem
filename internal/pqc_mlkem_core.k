namespace pqc_mlkem_core;

import std;

let Q: i64 = 3329;

fn mod_q(x: i64) -> i64 {
    var r = x % Q;
    if r < 0 { r += Q; }
    return r;
}

fn poly_add(a: i64[16], b: i64[16]) -> i64[16] {
    var r: i64[16] = [0; 16];
    for i in 0..16 {
        r[i] = mod_q(a[i] + b[i]);
    }
    return r;
}

fn poly_sub(a: i64[16], b: i64[16]) -> i64[16] {
    var r: i64[16] = [0; 16];
    for i in 0..16 {
        r[i] = mod_q(a[i] - b[i]);
    }
    return r;
}

// Negacyclic polynomial multiplication in Z_3329[X]/(X^16 + 1)
fn poly_mul(a: i64[16], b: i64[16]) -> i64[16] {
    var r: i64[16] = [0; 16];
    for i in 0..16 {
        for j in 0..16 {
            let p = a[i] * b[j];
            if i + j < 16 {
                r[i + j] = mod_q(r[i + j] + p);
            } else {
                r[i + j - 16] = mod_q(r[i + j - 16] - p);
            }
        }
    }
    return r;
}

// Deterministic small CBD-like noise polynomial in [-eta, eta]
fn sample_small(seed: i64, domain: i64, eta: i64) -> i64[16] {
    var p:  i64[16] = [0; 16];
    var st: u64     = ((seed as u64) * 6364136223846793005) ^ ((domain as u64) * 1442695040888963407) ^ 0x9e3779b97f4a7c15;
    let span = eta * 2 + 1;
    for i in 0..16 {
        st = st * 6364136223846793005 + 1442695040888963407;
        let v = ((st >> 33) % (span as u64)) as i64 - eta;
        p[i] = mod_q(v);
    }
    return p;
}

// Deterministic uniform matrix polynomial in [0, Q)
fn sample_uniform(seed: i64, domain: i64) -> i64[16] {
    var p:  i64[16] = [0; 16];
    var st: u64     = ((seed as u64) * 2862933555777941757) ^ ((domain as u64) * 3037000493) ^ 0xa0761d6478bd642f;
    for i in 0..16 {
        st = st * 6364136223846793005 + 1;
        p[i] = ((st >> 24) % (Q as u64)) as i64;
    }
    return p;
}

// FIPS 203 Compress_1 / Decompress_1 for 16-bit message encoding
fn encode_msg(msg_bits: i64) -> i64[16] {
    var p: i64[16] = [0; 16];
    for i in 0..16 {
        let bit = (msg_bits >> i) & 1;
        p[i] = if bit != 0 { 1665 } else { 0 };
    }
    return p;
}

fn decode_msg(p: i64[16]) -> i64 {
    var bits: i64 = 0;
    for i in 0..16 {
        let c = mod_q(p[i]);
        // Closer to 1665 (q/2) than 0
        if c >= 833 && c <= 2496 {
            bits |= (1 << i);
        }
    }
    return bits;
}

// Domain-separated 64-bit KDF hash (models G / J in Fujisaki-Okamoto transform)
fn kdf64(tag: u64, a: i64, b: i64, u: i64[16], v: i64[16]) -> u64 {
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

fn poly_eq_ct(a: i64[16], b: i64[16]) -> bool {
    var diff: i64 = 0;
    for i in 0..16 {
        diff |= a[i] ^ b[i];
    }
    return diff == 0;
}
