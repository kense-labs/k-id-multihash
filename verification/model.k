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
    var raw: u8[8] = [0; 8];
    for ci in 3 {
        for di in 3 {
            for ai in 3 {
                raw[0] = codes[ci];
                raw[1] = decls[di] as u8;
                let alen = actuals[ai];
                for x in alen { raw[2 + x] = (x + 1) as u8; }
                let slice = raw[0 .. 2 + alen];
                let want = (codes[ci] == 0x12 || codes[ci] == 0x1e) && decls[di] > 0 && decls[di] == alen;
                var mh = id_multihash::Multihash { .. };
                let rc = id_multihash::parse_digest(slice, mh);
                var ok = true;
                if want {
                    if rc != 0 || mh.code != codes[ci] || mh.digest_len != decls[di] || mh.digest_offset != 2 { ok = false; }
                    if !id_multihash::is_valid(slice) { ok = false; }
                    let ds = id_multihash::digest_slice(slice, mh);
                    if ds.len != alen || ds[0] != 1 { ok = false; }
                } else {
                    if rc == 0 || mh.digest_len != 0 || id_multihash::is_valid(slice) { ok = false; }
                }
                law(k, want, rc == 0, ok);
                k += 1;
            }
        }
    }
    var enc: u8[>..] = [];
    let dig: u8[4] = [0xaa, 0xbb, 0xcc, 0xdd];
    let erc = id_multihash::encode_digest(0x13, dig[..], enc);
    var emh = id_multihash::Multihash { .. };
    let prc = id_multihash::parse_digest(enc[..], emh);
    let post_enc = erc == 0 && prc == 0 && emh.code == 0x13 && emh.digest_len == 4
        && id_multihash::expected_digest_len(0x13) == 64
        && id_multihash::code_name(0x13) == "sha2-512"
        && id_multihash::multihash_eq(enc[..], enc[..]);
    law(k, true, erc == 0, post_enc);

    // Multi-byte length takes the general varint decoder. Trailing bytes must be rejected.
    let oversized: u8[5] = [0x12, 0x81, 0, 1, 2];
    var decoded = id_multihash::Multihash { .. };
    let status = id_multihash::parse_digest(oversized[..], decoded);
    law(k + 1, false, status == 0, decoded.digest_len == 0 && !id_multihash::is_valid(oversized[..]));
}
