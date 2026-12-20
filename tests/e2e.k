import std;
import language_tokenizer from "..";
fn main() {
    let text = "K语言  café\tहिन्दी 42!🌟";
    let parts = ["K", "语", "言", "  ", "café", "\t", "हिन्दी", " ", "42", "!", "🌟"];
    let types = [1, 3, 3, 2, 1, 2, 1, 2, 4, 5, 0];
    var a = language_tokenizer::Tokens { .. }; var b = language_tokenizer::Tokens { .. };
    assert(language_tokenizer::tokenize(text, true, a) == 0 && a.count == parts.len);
    var pos = 0; for i in parts.len { let t = a.items[i]; assert(t.start == pos && text[t.start..t.end] == parts[i] && t.kind == types[i]); pos += parts[i].len; }
    var result = str(""); assert(language_tokenizer::restore(text, a, result) == 0 && result[..] == text);
    assert(language_tokenizer::tokenize(text, false, b) == 0 && b.count == 10 && b.items[1].start == 1 && b.items[1].end == 7);
    assert(language_tokenizer::tokenizer_diagnostic(language_tokenizer::tokenize("\xff", false, b)) == "invalid UTF-8" && b.count == 10);
    var many = str(""); for i in 1025 { many.append("!"); }
    assert(language_tokenizer::tokenize(many, true, a) == 2 && a.count == 11);
    b.items[1].end = 2; assert(language_tokenizer::restore(text, b, result) == 3 && result[..] == text);
    assert(language_tokenizer::tokenize("\xcd\xb8", true, a) == 0 && a.count == 1 && a.items[0].kind == 0);
    print("E2E OK");
}
