namespace language_tokenizer;
import std;
import .internal.data;
struct Token { start: i64 = 0, end: i64 = 0, kind: i64 = 0, }
struct Tokens { items: Token[1024] = [Token { .. }; 1024], count: i64 = 0, }
let ASCII_KIND: u8[128] = [
    0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 2, 2, 2, 2, 0, 0,
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
    2, 5, 5, 5, 0, 5, 5, 5, 5, 5, 5, 0, 5, 5, 5, 5,
    4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 5, 5, 0, 0, 0, 5,
    5, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1,
    1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 5, 5, 5, 0, 1,
    0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1,
    1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 5, 0, 5, 0, 0,
];
inline fn tokenizer_diagnostic(rc: i64) -> const u8[:] {
    if rc == 1 { return "invalid UTF-8"; } if rc == 2 { return "token limit"; } if rc == 3 { return "invalid offsets"; } return "ok";
}
// 0 unknown, 1 word, 2 whitespace, 3 Han, 4 decimal, 5 punctuation, 6 mark.
inline fn classify(cp: i64) -> i64 {
    if cp >= 0 && cp < 128 { return ASCII_KIND[cp] as i64; }
    if (cp >= 0x3400 && cp <= 0x4dbf) || (cp >= 0x4e00 && cp <= 0x9fff) || (cp >= 0x20000 && cp <= 0x2ee5f) || (cp >= 0x30000 && cp <= 0x323af) { return 3; }
    let cat = data::category(cp);
    if cat == 2 || cat == 26 || cat == 27 || cp == 133 { return 2; }
    if cat == 9 { return 4; }
    if cat == 10 || cat == 13 || cat == 15 || cat == 20 || cat == 21 { return 1; }
    if cat == 22 || cat == 23 || cat == 24 { return 6; }
    if cat == 3 || cat == 5 || cat == 6 || cat == 8 || cat == 12 || cat == 16 || cat == 19 { return 5; }
    return 0;
}
inline fn tokenize(text: const u8[:], split_han: bool, out: Tokens&) -> i64 {
    let n = text.len;
    if n > 1048576 { return 2; }
    var items: Token[1024] = [Token { .. }; 1024];
    var count = 0; var overflow = false; var i = 0; var last_kind = -1;
    while i < n {
        let start = i;
        let b0 = text[i] as i64;
        var kind = 0;
        if b0 < 128 {
            kind = ASCII_KIND[b0] as i64;
            i += 1;
        } else if b0 >= 194 && b0 <= 223 {
            if i + 1 >= n { return 1; }
            let b1 = text[i + 1] as i64;
            if (b1 & 192) != 128 { return 1; }
            kind = classify(((b0 & 31) << 6) | (b1 & 63));
            i += 2;
        } else if b0 >= 224 && b0 <= 239 {
            if i + 2 >= n { return 1; }
            let b1 = text[i + 1] as i64; let b2 = text[i + 2] as i64;
            if (b1 & 192) != 128 || (b2 & 192) != 128 { return 1; }
            if (b0 == 224 && b1 < 160) || (b0 == 237 && b1 > 159) { return 1; }
            kind = classify(((b0 & 15) << 12) | ((b1 & 63) << 6) | (b2 & 63));
            i += 3;
        } else if b0 >= 240 && b0 <= 244 {
            if i + 3 >= n { return 1; }
            let b1 = text[i + 1] as i64; let b2 = text[i + 2] as i64; let b3 = text[i + 3] as i64;
            if (b1 & 192) != 128 || (b2 & 192) != 128 || (b3 & 192) != 128 { return 1; }
            if (b0 == 240 && b1 < 144) || (b0 == 244 && b1 > 143) { return 1; }
            kind = classify(((b0 & 7) << 18) | ((b1 & 63) << 12) | ((b2 & 63) << 6) | (b3 & 63));
            i += 4;
        } else { return 1; }
        let join = count > 0 && ((kind == last_kind && (kind == 1 || kind == 2 || kind == 4 || (kind == 3 && !split_han))) || (kind == 6 && (last_kind == 1 || last_kind == 3)));
        if join { items[(count - 1) & 1023].end = i; }
        else if count >= 1024 { overflow = true; }
        else { items[count & 1023] = Token { start: start, end: i, kind: kind }; count += 1; last_kind = kind; }
    }
    if overflow { return 2; }
    for j in count { out.items[j & 1023] = items[j & 1023]; }
    out.count = count; return 0;
}
inline fn restore(text: const u8[:], tokens: const Tokens&, out: u8[>..]&) -> i64 {
    if tokens.count < 0 || tokens.count > 1024 { return 3; }
    var pos = 0; let n = text.len;
    for i in tokens.count {
        let t = tokens.items[i & 1023];
        if t.start != pos || t.end <= pos || t.end > n || (t.end < n && (text[t.end] & 192) == 128) { return 3; }
        pos = t.end;
    }
    if pos != n { return 3; }
    out.append(text);
    return 0;
}
