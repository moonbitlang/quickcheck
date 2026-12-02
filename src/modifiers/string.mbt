///|
let unicode_scalar_count : Int32 = 0x110000 - 0x800

///|
fn string_length(size : Int32, rs : @splitmix.RandomState) -> Int32 {
  rs.next_positive_int() % (size + 1)
}

///|
fn string_with(
  size : Int32,
  rs : @splitmix.RandomState,
  next_char : (@splitmix.RandomState) -> Char,
) -> String {
  let len = string_length(size, rs)
  String::from_array(Array::makei(len, _ => next_char(rs)))
}

///|
fn arbitrary_ascii_char(rs : @splitmix.RandomState) -> Char {
  Int32::unsafe_to_char(rs.next_positive_int() % 128)
}

///|
fn arbitrary_unicode_char(rs : @splitmix.RandomState) -> Char {
  let idx = rs.next_positive_int() % unicode_scalar_count
  let codepoint = if idx < 0xD800 { idx } else { idx + 0x800 }
  Int32::unsafe_to_char(codepoint)
}

///|
/// Wraps a `String` whose characters are ASCII codepoints (`0..127`)
#derive(Eq)
pub(all) struct ASCIIString(String)

///|
pub extend ASCIIString with Eq::{not_equal, equal}

///|
pub impl Debug for ASCIIString with fn to_repr(self) {
  @debug.Repr::string(self.0)
}

///|
pub extend ASCIIString with Debug::{to_repr}

///|
pub impl @coreqc.Arbitrary for ASCIIString with fn arbitrary(size, rs) {
  ASCIIString(string_with(size, rs, arbitrary_ascii_char))
}

///|
pub extend ASCIIString with @coreqc.Arbitrary::{arbitrary}

///|
pub impl @shrink.Shrink for ASCIIString with fn shrink(self) {
  @shrink.Shrink::shrink(self.0.to_array())
  .filter(chars => chars.all(is_ascii_char))
  .map(chars => ASCIIString(String::from_array(chars)))
}

///|
pub extend ASCIIString with @shrink.Shrink::{shrink}

///|
/// Wraps a `String` whose characters are Unicode scalar values. The generated
/// string never contains UTF-16 surrogate codepoints.
#derive(Eq)
pub(all) struct UnicodeString(String)

///|
pub extend UnicodeString with Eq::{not_equal, equal}

///|
pub impl Debug for UnicodeString with fn to_repr(self) {
  @debug.Repr::string(self.0)
}

///|
pub extend UnicodeString with Debug::{to_repr}

///|
pub impl @coreqc.Arbitrary for UnicodeString with fn arbitrary(size, rs) {
  UnicodeString(string_with(size, rs, arbitrary_unicode_char))
}

///|
pub extend UnicodeString with @coreqc.Arbitrary::{arbitrary}

///|
pub impl @shrink.Shrink for UnicodeString with fn shrink(self) {
  @shrink.Shrink::shrink(self.0.to_array())
  .filter(chars => chars.all(is_unicode_scalar))
  .map(chars => UnicodeString(String::from_array(chars)))
}

///|
pub extend UnicodeString with @shrink.Shrink::{shrink}

///|
/// Wraps a printable Unicode `String`, corresponding to Haskell
/// QuickCheck's printable string modifier under the MoonBit name
/// `PrintableString`.
#derive(Eq)
pub(all) struct PrintableString(String)

///|
pub extend PrintableString with Eq::{not_equal, equal}

///|
pub impl Debug for PrintableString with fn to_repr(self) {
  @debug.Repr::string(self.0)
}

///|
pub extend PrintableString with Debug::{to_repr}

///|
pub impl @coreqc.Arbitrary for PrintableString with fn arbitrary(size, rs) {
  PrintableString(
    string_with(size, rs, rst => {
      Int32::unsafe_to_char(0x20 + rst.next_positive_int() % (0x7f - 0x20))
    }),
  )
}

///|
pub extend PrintableString with @coreqc.Arbitrary::{arbitrary}

///|
pub impl @shrink.Shrink for PrintableString with fn shrink(self) {
  @shrink.Shrink::shrink(self.0.to_array())
  .filter(chars => chars.all(c => c.is_printable()))
  .map(chars => PrintableString(String::from_array(chars)))
}

///|
pub extend PrintableString with @shrink.Shrink::{shrink}

///|
fn is_ascii_char(c : Char) -> Bool {
  c.to_int() >= 0 && c.to_int() <= 0x7F
}

///|
fn is_unicode_scalar(c : Char) -> Bool {
  let codepoint = c.to_int()
  codepoint >= 0 &&
  codepoint <= 0x10FFFF &&
  !(codepoint >= 0xD800 && codepoint <= 0xDFFF)
}

///|
fn is_ascii_string(s : String) -> Bool {
  s.to_array().all(is_ascii_char)
}

///|
fn is_unicode_string(s : String) -> Bool {
  s.to_array().all(is_unicode_scalar)
}

///|
fn is_printable_string(s : String) -> Bool {
  s.to_array().all(c => c.is_printable())
}

///|
test "ASCIIString generates ASCII" {
  let gen : @coreqc.Generator[ASCIIString] = arbitrary_generator()
  let samples = gen.samples(size=50)
  assert_true(samples.all(x => is_ascii_string(x.0)))
}

///|
test "ASCIIString shrinks within ASCII range" {
  let s = @shrink.Shrink::shrink(ASCIIString("Hello")).to_array()
  assert_true(s.all(x => is_ascii_string(x.0)))
}

///|
test "ASCIIString empty shrinks to empty" {
  let s = @shrink.Shrink::shrink(ASCIIString("")).to_array()
  assert_eq(s.length(), 0)
}

///|
test "ASCIIString debug output keeps wrapper name" {
  debug_inspect(
    ASCIIString("Hello"),
    content=(
      #|"Hello"
    ),
  )
}

///|
test "UnicodeString generates Unicode scalar strings" {
  let gen : @coreqc.Generator[UnicodeString] = arbitrary_generator()
  let samples = gen.samples(size=10)
  assert_true(samples.all(x => is_unicode_string(x.0)))
}

///|
test "UnicodeString shrinks within Unicode scalar range" {
  let s = @shrink.Shrink::shrink(UnicodeString("a\u{e000}\u{10000}")).to_array()
  assert_true(s.all(x => is_unicode_string(x.0)))
}

///|
test "UnicodeString empty shrinks to empty" {
  let s = @shrink.Shrink::shrink(UnicodeString("")).to_array()
  assert_eq(s.length(), 0)
}

///|
test "PrintableString generates printable Unicode" {
  let gen : @coreqc.Generator[PrintableString] = arbitrary_generator()
  let samples = gen.samples(size=50)
  assert_true(samples.all(x => is_printable_string(x.0)))
}

///|
test "PrintableString shrinks within printable range" {
  let s = @shrink.Shrink::shrink(PrintableString("Hello \u{4e16}\u{754c}")).to_array()
  assert_true(s.all(x => is_printable_string(x.0)))
}

///|
test "PrintableString empty shrinks to empty" {
  let s = @shrink.Shrink::shrink(PrintableString("")).to_array()
  assert_eq(s.length(), 0)
}
