namespace id_multihash_core;
import std;

fn read_uvarint(raw: const u8[:], pos: i64&, val_out: i64&) -> bool {
    var acc:   i64 = 0;
    var shift: i64 = 0;
    while pos < raw.len && shift < 35 {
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

fn known_hash_code(code: i64) -> bool {
    // 0x12=sha2-256, 0x13=sha2-512, 0x1b=keccak-256, 0x1e=blake3
    return code == 0x12 || code == 0x13 || code == 0x1b || code == 0x1e;
}
