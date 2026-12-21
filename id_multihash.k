namespace id_multihash;
import std;
import .internal.id_multihash_core;

struct Multihash {
    code:          i64 = 0,
    digest_len:    i64 = 0,
    digest_offset: i64 = 0,
}

inline fn multihash_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "truncated or invalid varint header"; }
    if rc == 2 { return "unknown multihash algorithm code"; }
    return "digest length mismatch";
}

inline fn code_name(code: i64) -> const u8[:] {
    if code == 0x12 { return "sha2-256"; }
    if code == 0x13 { return "sha2-512"; }
    if code == 0x1b { return "keccak-256"; }
    if code == 0x1e { return "blake3"; }
    return "unknown";
}

inline fn expected_digest_len(code: i64) -> i64 {
    if code == 0x12 || code == 0x1b || code == 0x1e { return 32; }
    if code == 0x13 { return 64; }
    return 0;
}

inline fn parse_digest(raw: const u8[:], out: Multihash&) -> i64 {
    out = Multihash { .. };
    let n = raw.len;
    if n >= 2 {
        let b0 = raw[0] as i64;
        let b1 = raw[1] as i64;
        if ((b0 | b1) & 128) == 0 {
            if !id_multihash_core::known_hash_code(b0) { return 2; }
            if b1 < 1 || b1 > 64 || (n - 2) != b1 { return 3; }
            out = Multihash { code: b0, digest_len: b1, digest_offset: 2 };
            return 0;
        }
    }
    var pos:  i64 = 0;
    var code: i64 = 0;
    var dlen: i64 = 0;
    if !id_multihash_core::read_uvarint(raw, pos, code) { return 1; }
    if !id_multihash_core::read_uvarint(raw, pos, dlen) { return 1; }
    if !id_multihash_core::known_hash_code(code) { return 2; }
    if dlen < 1 || dlen > 64 { return 3; }
    let rem = n - pos;
    if rem != dlen {
        return 3;
    }
    out = Multihash { code: code, digest_len: dlen, digest_offset: pos };
    return 0;
}

inline fn is_valid(raw: const u8[:]) -> bool {
    var mh = Multihash { .. };
    return parse_digest(raw, mh) == 0;
}

inline fn encode_digest(code: i64, digest: const u8[:], out: u8[>..]&) -> i64 {
    if !id_multihash_core::known_hash_code(code) { return 2; }
    let dlen = digest.len;
    if dlen < 1 || dlen > 64 { return 3; }
    id_multihash_core::write_uvarint(code, out);
    id_multihash_core::write_uvarint(dlen, out);
    for i in 0..dlen {
        out.push(digest[i]);
    }
    return 0;
}

inline fn digest_slice(raw: const u8[:], mh: Multihash) -> const u8[:] {
    if mh.digest_offset < 0 || mh.digest_len < 0 || mh.digest_offset + mh.digest_len > raw.len {
        return raw[0..0];
    }
    return raw[mh.digest_offset .. mh.digest_offset + mh.digest_len];
}

inline fn multihash_eq(a: const u8[:], b: const u8[:]) -> bool {
    var ma = Multihash { .. };
    var mb = Multihash { .. };
    if parse_digest(a, ma) != 0 || parse_digest(b, mb) != 0 { return false; }
    if ma.code != mb.code || ma.digest_len != mb.digest_len { return false; }
    let n = ma.digest_len;
    let oa = ma.digest_offset;
    let ob = mb.digest_offset;
    for i in 0..n {
        if a[oa + i] != b[ob + i] { return false; }
    }
    return true;
}
