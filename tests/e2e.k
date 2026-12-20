import std;
import id_multihash from "..";

fn main() {
    // 01: valid sha2-256 (0x12) 4-byte test digest
    var frame: u8[>..] = [];
    frame.push(0x12); frame.push(4); frame.push(0xaa); frame.push(0xbb); frame.push(0xcc); frame.push(0xdd);
    var mh = id_multihash::Multihash { .. };
    assert(id_multihash::parse_digest(frame[..], mh) == 0 && mh.code == 0x12 && mh.digest_len == 4 && mh.digest_offset == 2);

    // 02: trailing byte mismatch & unknown code diagnostics
    frame.push(0xee);
    let rc_len = id_multihash::parse_digest(frame[..], mh);
    assert(rc_len == 3 && id_multihash::multihash_diagnostic(rc_len) == "digest length mismatch");
    var unk: u8[>..] = [];
    unk.push(0x7f); unk.push(2); unk.push(1); unk.push(2);
    let rc_u = id_multihash::parse_digest(unk[..], mh);
    assert(rc_u == 2 && id_multihash::multihash_diagnostic(rc_u) == "unknown multihash algorithm code");

    // 03: blake3 (0x1e) valid frame
    var b3: u8[>..] = [];
    b3.push(0x1e); b3.push(2); b3.push(9); b3.push(8);
    assert(id_multihash::parse_digest(b3[..], mh) == 0 && mh.code == 0x1e && mh.digest_len == 2);

    // 04: multi-byte uvarint code & truncated uvarint rejection
    var mv: u8[>..] = [];
    mv.push(0x80); mv.push(0x01); mv.push(1); mv.push(0xff);
    assert(id_multihash::parse_digest(mv[..], mh) == 2);
    var trunc: u8[>..] = [];
    trunc.push(0x80);
    let rc_tr = id_multihash::parse_digest(trunc[..], mh);
    assert(rc_tr == 1 && id_multihash::multihash_diagnostic(rc_tr) == "truncated or invalid varint header");
    assert(id_multihash::multihash_diagnostic(0) == "ok");
    print("E2E OK");
}
