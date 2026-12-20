import std;
import id_multihash from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var k: i64 = 0;
    let codes:   u8[3]  = [0x12, 0x1e, 0x55];
    let decls:   i64[3] = [0, 2, 4];
    let actuals: i64[3] = [1, 2, 4];
    for ci in 3 {
        for di in 3 {
            for ai in 3 {
                var raw: u8[>..] = [];
                raw.push(codes[ci]);
                raw.push(decls[di] as u8);
                for x in actuals[ai] { raw.push((x + 1) as u8); }
                let want = (codes[ci] == 0x12 || codes[ci] == 0x1e) && decls[di] > 0 && decls[di] == actuals[ai];
                var mh = id_multihash::Multihash { .. };
                let rc = id_multihash::parse_digest(raw[..], mh);
                var ok = true;
                if want {
                    if rc != 0 || mh.code != (codes[ci] as i64) || mh.digest_len != decls[di] || mh.digest_offset != 2 { ok = false; }
                } else {
                    if rc == 0 || mh.digest_len != 0 { ok = false; }
                }
                law(k, want, rc == 0, ok);
                k += 1;
            }
        }
    }
}
