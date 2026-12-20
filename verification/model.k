import std;
import pqc_mlkem from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    let levels: i64[5] = [256, 512, 768, 1024, 2048];
    var idx: i64 = 0;
    for li in 0..5 {
        let lvl = levels[li];
        let valid_lvl = lvl == 512 || lvl == 768 || lvl == 1024;
        for seed in 0..3 {
            for tamper in 0..3 {
                let msg = (seed * 4129 + li * 733 + 19) & 0xFFFF;
                let res = pqc_mlkem::encaps_decaps(lvl, seed, msg, tamper);
                let exp = valid_lvl && tamper == 0;
                let post = if exp {
                    res.rc == 0 && !res.implicit_rejected && res.encap_key == res.decap_key && res.recovered_msg == msg
                } else if !valid_lvl {
                    res.rc == 1 && res.decap_key == 0 && res.recovered_msg == 0
                } else {
                    res.rc == 3 && res.implicit_rejected && res.decap_key != res.encap_key && res.recovered_msg == 0
                };
                law(idx, exp, res.ok, post);
                idx += 1;
            }
        }
    }
}
