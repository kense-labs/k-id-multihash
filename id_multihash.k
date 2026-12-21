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

inline fn parse_digest(raw: const u8[:], out: Multihash&) -> i64 {
    out = Multihash { .. };
    var pos:  i64 = 0;
    var code: i64 = 0;
    var dlen: i64 = 0;
    if !id_multihash_core::read_uvarint(raw, pos, code) { return 1; }
    if !id_multihash_core::read_uvarint(raw, pos, dlen) { return 1; }
    if !id_multihash_core::known_hash_code(code) { return 2; }
    if dlen < 1 || dlen > 64 { return 3; }
    let rem = raw.len - pos;
    if rem != dlen {
        return 3;
    }
    out = Multihash { code: code, digest_len: dlen, digest_offset: pos };
    return 0;
}
