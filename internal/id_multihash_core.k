namespace id_multihash_core;
import std;

inline fn read_uvarint(raw: const u8[:], pos: i64&, val_out: i64&) -> bool {
    let n = raw.len;
    if pos < 0 || pos >= n { return false; }
    let b0 = raw[pos] as i64;
    if (b0 & 128) == 0 {
        pos += 1;
        val_out = b0;
        return true;
    }
    var acc: i64 = b0 & 127;
    pos += 1;
    var shift: i64 = 7;
    while pos < n && shift < 35 {
        let b = raw[pos] as i64;
        pos += 1;
        acc |= (b & 127) << shift;
        if (b & 128) == 0 {
            val_out = acc;
            return true;
        }
        shift += 7;
    }
    return false;
}

inline fn write_uvarint(val: i64, out: u8[>..]& ) -> bool {
    if val < 0 { return false; }
    var v = val;
    while v >= 128 {
        out.push(((v & 127) | 128) as u8);
        v = v >> 7;
    }
    out.push((v & 127) as u8);
    return true;
}

inline fn known_hash_code(code: i64) -> bool {
    // 0x12=sha2-256, 0x13=sha2-512, 0x1b=keccak-256, 0x1e=blake3
    return code == 0x12 || code == 0x13 || code == 0x1b || code == 0x1e;
}
