import std;
import language_tokenizer from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    let symbols = ["a", "文", " ", "🙂", "2", "!", "\xff"]; let labels = [1, 3, 2, 0, 4, 5, 0];
    var k = 0;
    for i in 7 { for j in 7 { for mode in 2 {
        let text = str(symbols[i], symbols[j]); var t = language_tokenizer::Tokens { count: 77, .. };
        let rc = language_tokenizer::tokenize(text, mode == 1, t);
        let want = i != 6 && j != 6;
        let merge = i == j && (i == 0 || i == 2 || i == 4 || (i == 1 && mode == 0));
        var ok = t.count == 77;
        if want {
            ok = t.count == (if merge { 1 } else { 2 }) && t.items[0].start == 0 && t.items[0].kind == labels[i];
            if merge { ok = ok && t.items[0].end == text.len; }
            else { ok = ok && t.items[0].end == symbols[i].len && t.items[1].start == symbols[i].len && t.items[1].end == text.len && t.items[1].kind == labels[j]; }
        }
        law(k, want, rc == 0, ok); k += 1;
    } } }
}
