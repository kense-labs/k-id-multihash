import std;
import id_multihash from "..";

fn main() {
    // 01: valid sha2-256 (0x12) 4-byte test digest
    var frame: u8[>..] = [];
    frame.push(0x12); frame.push(4); frame.push(0xaa); frame.push(0xbb); frame.push(0xcc); frame.push(0xdd);
    var mh = id_multihash::Multihash { .. };
    assert(id_multihash::parse_digest(frame[..], mh) == 0 && mh.code == 0x12 && mh.digest_len == 4 && mh.digest_offset == 2);
    assert(id_multihash::is_valid(frame[..]));
    let ds = id_multihash::digest_slice(frame[..], mh);
    assert(ds.len == 4 && ds[0] == 0xaa && ds[3] == 0xdd);

    // 02: trailing byte mismatch & unknown code diagnostics
    frame.push(0xee);
    let rc_len = id_multihash::parse_digest(frame[..], mh);
    assert(rc_len == 3 && id_multihash::multihash_diagnostic(rc_len) == "digest length mismatch");
    assert(!id_multihash::is_valid(frame[..]));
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

    // 05: code_name & expected_digest_len
    assert(id_multihash::code_name(0x12) == "sha2-256" && id_multihash::expected_digest_len(0x12) == 32);
    assert(id_multihash::code_name(0x13) == "sha2-512" && id_multihash::expected_digest_len(0x13) == 64);
    assert(id_multihash::code_name(0x1b) == "keccak-256" && id_multihash::expected_digest_len(0x1b) == 32);
    assert(id_multihash::code_name(0x1e) == "blake3" && id_multihash::expected_digest_len(0x1e) == 32);
    assert(id_multihash::code_name(0x55) == "unknown" && id_multihash::expected_digest_len(0x55) == 0);

    // 06: encode_digest & multihash_eq
    var enc: u8[>..] = [];
    let dig: u8[4] = [0x11, 0x22, 0x33, 0x44];
    assert(id_multihash::encode_digest(0x12, dig[..], enc) == 0);
    assert(id_multihash::parse_digest(enc[..], mh) == 0 && mh.code == 0x12 && mh.digest_len == 4);
    var enc2: u8[>..] = [];
    assert(id_multihash::encode_digest(0x12, dig[..], enc2) == 0);
    assert(id_multihash::multihash_eq(enc[..], enc2[..]));
    assert(!id_multihash::multihash_eq(enc[..], b3[..]));
    assert(id_multihash::encode_digest(0x55, dig[..], enc2) == 2);
    assert(id_multihash::encode_digest(0x12, dig[0..0], enc2) == 3);

    print("E2E OK");
}
