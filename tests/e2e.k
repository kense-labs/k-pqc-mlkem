import std;
import pqc_mlkem from "..";

fn main() {
    // 01. Valid FIPS 203 ML-KEM-512 / 768 / 1024 roundtrips
    let r512 = pqc_mlkem::encaps_decaps(512, 7, 0xA55A, 0);
    assert(r512.ok && r512.rc == 0 && !r512.implicit_rejected);
    assert(r512.encap_key == r512.decap_key && r512.recovered_msg == 0xA55A);
    assert(r512.ek_bytes == 800 && r512.ct_bytes == 768);

    let r768 = pqc_mlkem::encaps_decaps(768, 42, 0x3C91, 0);
    assert(r768.ok && r768.encap_key == r768.decap_key && r768.ek_bytes == 1184 && r768.ct_bytes == 1088);

    let r1024 = pqc_mlkem::encaps_decaps(1024, 99, 0x1234, 0);
    assert(r1024.ok && r1024.encap_key == r1024.decap_key && r1024.ek_bytes == 1568 && r1024.ct_bytes == 1568);

    // 02. Tampered ciphertext triggers FO implicit rejection and never returns encap_key
    let tam = pqc_mlkem::encaps_decaps(768, 42, 0x3C91, 1);
    assert(!tam.ok && tam.rc == 3 && tam.implicit_rejected);
    assert(tam.decap_key != tam.encap_key && tam.decap_key != 0 && tam.recovered_msg == 0);
    assert(pqc_mlkem::mlkem_diagnostic(tam.rc) == "ciphertext integrity failed: Fujisaki-Okamoto implicit rejection");

    // 03. Invalid parameter set rejected with diagnostic; isolated replay deterministic
    let bad = pqc_mlkem::encaps_decaps(256, 1, 15, 0);
    assert(!bad.ok && bad.rc == 1);
    assert(pqc_mlkem::mlkem_diagnostic(bad.rc) == "unsupported ML-KEM parameter set (must be 512, 768, or 1024)");
    let r768_b = pqc_mlkem::encaps_decaps(768, 42, 0x3C91, 0);
    assert(r768_b.ok && r768_b.encap_key == r768.encap_key);

    let bad_s = pqc_mlkem::encaps_decaps(512, -1, 0, 0);
    assert(!bad_s.ok && bad_s.rc == 2);
    let tam2 = pqc_mlkem::encaps_decaps(768, 42, 0x3C91, 2);
    assert(!tam2.ok && tam2.rc == 3 && tam2.implicit_rejected);
    assert(pqc_mlkem::mlkem_diagnostic(99) == "unknown ml-kem error");
    print("E2E OK");
}
