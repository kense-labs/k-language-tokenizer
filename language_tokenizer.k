namespace language_tokenizer;
import std;
import .internal.data;
struct Token { start: i64 = 0, end: i64 = 0, kind: i64 = 0, }
struct Tokens { items: Token[1024] = [Token { .. }; 1024], count: i64 = 0, }
fn tokenizer_diagnostic(rc: i64) -> const u8[:] {
    if rc == 1 { return "invalid UTF-8"; } if rc == 2 { return "token limit"; } if rc == 3 { return "invalid offsets"; } return "ok";
}
// 0 unknown, 1 word, 2 whitespace, 3 Han, 4 decimal, 5 punctuation, 6 mark.
fn classify(cp: i64) -> i64 {
    if (cp >= 0x3400 && cp <= 0x4dbf) || (cp >= 0x4e00 && cp <= 0x9fff) || (cp >= 0x20000 && cp <= 0x2ee5f) || (cp >= 0x30000 && cp <= 0x323af) { return 3; }
    let cat = data::category(cp);
    if cat == 2 || cat == 26 || cat == 27 || (cp >= 9 && cp <= 13) || cp == 133 { return 2; }
    if cat == 9 { return 4; }
    if cat == 10 || cat == 13 || cat == 15 || cat == 20 || cat == 21 || cp == 95 { return 1; }
    if cat == 22 || cat == 23 || cat == 24 { return 6; }
    if cat == 3 || cat == 5 || cat == 6 || cat == 8 || cat == 12 || cat == 16 || cat == 19 { return 5; }
    return 0;
}
fn tokenize(text: const u8[:], split_han: bool, out: Tokens&) -> i64 {
    if text.len > 1048576 { return 2; }
    var next = Tokens { .. }; var normalized = str(""); var overflow = false;
    each_utf8(text) { cp =>
        let start = normalized.len; push_utf8(normalized, cp); let kind = classify(cp); let prev = next.count - 1;
        var join = false;
        if prev >= 0 {
            let last = next.items[prev].kind;
            join = (kind == last && (kind == 1 || kind == 2 || kind == 4 || (kind == 3 && !split_han))) || (kind == 6 && (last == 1 || last == 3));
        }
        if join { next.items[prev].end = normalized.len; }
        else if next.count >= 1024 { overflow = true; }
        else { next.items[next.count] = Token { start: start, end: normalized.len, kind: kind }; next.count += 1; }
    }
    if normalized[..] != text { return 1; } if overflow { return 2; }
    out = next; return 0;
}
fn restore(text: const u8[:], tokens: const Tokens&, out: u8[>..]&) -> i64 {
    if tokens.count < 0 || tokens.count > 1024 { return 3; }
    var pos = 0;
    for i in tokens.count { let t = tokens.items[i]; if t.start != pos || t.end <= pos || t.end > text.len || (t.end < text.len && (text[t.end] & 192) == 128) { return 3; } pos = t.end; }
    if pos != text.len { return 3; }
    for i in tokens.count { let t = tokens.items[i]; out.append(text[t.start..t.end]); }
    return 0;
}
