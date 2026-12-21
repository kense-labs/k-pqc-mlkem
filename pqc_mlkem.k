namespace pqc_mlkem;

import std;
import .internal.pqc_mlkem_core;

struct MlKemParams {
    level:    i64  = 0,
    k:        i64  = 0,
    eta1:     i64  = 0,
    eta2:     i64  = 0,
    ek_bytes: i64  = 0,
    dk_bytes: i64  = 0,
    ct_bytes: i64  = 0,
    valid:    bool = false,
}

struct KemResult {
    ok:                bool = false,
    rc:                i64  = 0,
    implicit_rejected: bool = false,
    encap_key:         u64  = 0,
    decap_key:         u64  = 0,
    recovered_msg:     i64  = 0,
    ek_bytes:          i64  = 0,
    ct_bytes:          i64  = 0,
}

fn mlkem_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "unsupported ML-KEM parameter set (must be 512, 768, or 1024)"; }
    if rc == 2 { return "negative seed or invalid message domain"; }
    if rc == 3 { return "ciphertext integrity failed: Fujisaki-Okamoto implicit rejection"; }
    return "unknown ml-kem error";
}

inline fn params_for(level: i64) -> MlKemParams {
    if level == 512 {
        return MlKemParams { level: 512, k: 2, eta1: 3, eta2: 2, ek_bytes: 800, dk_bytes: 1632, ct_bytes: 768, valid: true };
    }
    if level == 768 {
        return MlKemParams { level: 768, k: 3, eta1: 2, eta2: 2, ek_bytes: 1184, dk_bytes: 2400, ct_bytes: 1088, valid: true };
    }
    if level == 1024 {
        return MlKemParams { level: 1024, k: 4, eta1: 2, eta2: 2, ek_bytes: 1568, dk_bytes: 3168, ct_bytes: 1568, valid: true };
    }
    return MlKemParams { .. };
}

// Execute ML-KEM KeyGen -> Encaps -> (optional tamper) -> Decaps with FO implicit rejection.
inline fn encaps_decaps(level: i64, key_seed: i64, msg_bits: i64, tamper_mask: i64) -> KemResult {
    let prm = params_for(level);
    if !prm.valid {
        return KemResult { ok: false, rc: 1, .. };
    }
    if key_seed < 0 || msg_bits < 0 || msg_bits > 65535 {
        return KemResult { ok: false, rc: 2, .. };
    }

    // KeyGen directly in NTT domain: t_hat = A_hat * s_hat + e_hat (FIPS 203 Alg. 13)
    let a_hat = pqc_mlkem_core::ntt_fwd(pqc_mlkem_core::sample_uniform(key_seed, level + 11));
    let s_hat = pqc_mlkem_core::ntt_fwd(pqc_mlkem_core::sample_small(key_seed, level + 23, prm.eta1));
    let e_hat = pqc_mlkem_core::ntt_fwd(pqc_mlkem_core::sample_small(key_seed, level + 37, prm.eta1));
    let t_hat = pqc_mlkem_core::ntt_mac_lazy(a_hat, s_hat, e_hat);
    let z_rej = key_seed * 131 + level * 17 + 7;

    // Encaps(ek, m): r, e1, e2 derived deterministically from m || H(ek)
    let enc_coin = msg_bits * 97 + key_seed * 31 + level;
    let r_hat = pqc_mlkem_core::ntt_fwd(pqc_mlkem_core::sample_small(enc_coin, 101, prm.eta1));
    let e1_vec = pqc_mlkem_core::sample_small(enc_coin, 103, prm.eta2);
    let e2_vec = pqc_mlkem_core::sample_small(enc_coin, 107, prm.eta2);
    let u_ct = pqc_mlkem_core::poly_add(pqc_mlkem_core::ntt_mul_inv(a_hat, r_hat), e1_vec);
    let v_ct = pqc_mlkem_core::poly_add_msg(pqc_mlkem_core::ntt_mul_inv(t_hat, r_hat), e2_vec, msg_bits);
    let k_enc = pqc_mlkem_core::kdf64(0x4d4c4b454d3031, msg_bits, level, u_ct, v_ct);

    // Optional channel ciphertext tampering
    var u_rx = u_ct;
    var v_rx = v_ct;
    if tamper_mask == 1 {
        u_rx[0] = pqc_mlkem_core::mod_q(u_rx[0] + 1);
    } else if tamper_mask != 0 {
        v_rx[3] = pqc_mlkem_core::mod_q(v_rx[3] + 17);
    }

    // Decaps(dk, ct): m' = Decode(v' - s * u')
    let m_prime = pqc_mlkem_core::poly_sub_decode(v_rx, pqc_mlkem_core::ntt_mul_inv(s_hat, pqc_mlkem_core::ntt_fwd(u_rx)));

    // Re-encrypt using m' for Fujisaki-Okamoto verification
    let re_coin = m_prime * 97 + key_seed * 31 + level;
    let r_re_hat = pqc_mlkem_core::ntt_fwd(pqc_mlkem_core::sample_small(re_coin, 101, prm.eta1));
    let e1_re = pqc_mlkem_core::sample_small(re_coin, 103, prm.eta2);
    let e2_re = pqc_mlkem_core::sample_small(re_coin, 107, prm.eta2);
    let u_re = pqc_mlkem_core::poly_add(pqc_mlkem_core::ntt_mul_inv(a_hat, r_re_hat), e1_re);
    let v_re = pqc_mlkem_core::poly_add_msg(pqc_mlkem_core::ntt_mul_inv(t_hat, r_re_hat), e2_re, m_prime);

    let ct_match = pqc_mlkem_core::poly_eq_ct(u_rx, u_re) && pqc_mlkem_core::poly_eq_ct(v_rx, v_re);
    let k_good = pqc_mlkem_core::kdf64(0x4d4c4b454d3031, m_prime, level, u_rx, v_rx);
    let k_rej = pqc_mlkem_core::kdf64(0x52454a45435439, z_rej, level, u_rx, v_rx);

    if !ct_match {
        return KemResult {
            ok:                false,
            rc:                3,
            implicit_rejected: true,
            encap_key:         k_enc,
            decap_key:         k_rej,
            recovered_msg:     0,
            ek_bytes:          prm.ek_bytes,
            ct_bytes:          prm.ct_bytes,
        };
    }
    return KemResult {
        ok:                true,
        rc:                0,
        implicit_rejected: false,
        encap_key:         k_enc,
        decap_key:         k_good,
        recovered_msg:     m_prime,
        ek_bytes:          prm.ek_bytes,
        ct_bytes:          prm.ct_bytes,
    };
}
