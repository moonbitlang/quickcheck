///|
/// Wraps an `Array[T]` guaranteed to be non-empty. Shrinks without
/// producing the empty array.
#derive(Eq)
pub(all) struct NonEmptyArray[T](Array[T])

///|
pub extend NonEmptyArray with Eq::{not_equal, equal}

///|
pub impl[T : Debug] Debug for NonEmptyArray[T] with fn to_repr(self) {
  @debug.Repr::opaque_(
    "NonEmptyArray",
    @debug.Repr::array(self.0.map(x => Repr(x))),
  )
}

///|
pub extend NonEmptyArray with Debug::{to_repr}

///|
pub impl[T : @coreqc.Arbitrary] @coreqc.Arbitrary for NonEmptyArray[T] with fn arbitrary(
  size,
  rs,
) {
  let n = rs.next_positive_int() % (size + 1) + 1
  NonEmptyArray(Array::makei(n, _ => T::arbitrary(size, rs)))
}

///|
pub extend NonEmptyArray with @coreqc.Arbitrary::{arbitrary}

///|
pub impl[T : @shrink.Shrink] @shrink.Shrink for NonEmptyArray[T] with fn shrink(
  self,
) {
  @shrink.Shrink::shrink(self.0)
  .filter(a => !a.is_empty())
  .map(a => NonEmptyArray(a))
}

///|
pub extend NonEmptyArray with @shrink.Shrink::{shrink}

///|
test "NonEmptyArray[Int] generates non-empty arrays" {
  let gen : @coreqc.Generator[NonEmptyArray[Int32]] = arbitrary_generator()
  let samples = gen.samples(size=20)
  assert_true(samples.all(x => x.0.length() > 0))
}

///|
test "NonEmptyArray[Int] shrinks without producing empty" {
  let s = @shrink.Shrink::shrink(NonEmptyArray([1, 2, 3])).to_array()
  assert_true(s.all(x => x.0.length() > 0))
}

///|
test "NonEmptyArray[Int] debug output keeps wrapper name" {
  debug_inspect(NonEmptyArray([1, 2]), content="<NonEmptyArray: [1, 2]>")
}

///|
/// Wraps a `List[T]` guaranteed to be non-empty. Shrinks without
/// producing the empty list.
#derive(Eq)
pub(all) struct NonEmptyList[T](@list.List[T])

///|
pub extend NonEmptyList with Eq::{not_equal, equal}

///|
pub impl[T : Debug] Debug for NonEmptyList[T] with fn to_repr(self) {
  @debug.Repr::opaque_(
    "NonEmptyList",
    @debug.Repr::array(self.0.to_array().map(x => Repr(x))),
  )
}

///|
pub extend NonEmptyList with Debug::{to_repr}

///|
pub impl[T : @coreqc.Arbitrary] @coreqc.Arbitrary for NonEmptyList[T] with fn arbitrary(
  size,
  rs,
) {
  let n = rs.next_positive_int() % (size + 1) + 1
  NonEmptyList(List(Array::makei(n, _ => T::arbitrary(size, rs))))
}

///|
pub extend NonEmptyList with @coreqc.Arbitrary::{arbitrary}

///|
pub impl[T : @shrink.Shrink] @shrink.Shrink for NonEmptyList[T] with fn shrink(
  self,
) {
  @shrink.Shrink::shrink(self.0)
  .filter(l => !l.is_empty())
  .map(l => NonEmptyList(l))
}

///|
pub extend NonEmptyList with @shrink.Shrink::{shrink}

///|
test "NonEmptyList[Int] generates non-empty lists" {
  let gen : @coreqc.Generator[NonEmptyList[Int32]] = arbitrary_generator()
  let samples = gen.samples(size=20)
  assert_true(samples.all(x => !x.0.is_empty()))
}

///|
test "NonEmptyList[Int] shrinks without producing empty" {
  let s = @shrink.Shrink::shrink(NonEmptyList(List([1, 2, 3]))).to_array()
  assert_true(s.all(x => !x.0.is_empty()))
}

///|
/// Wraps an `Array[T]` guaranteed to be sorted. Generation produces a
/// random array then sorts it; shrinking preserves the sort invariant.
#derive(Eq)
pub(all) struct SortedArray[T](Array[T])

///|
pub extend SortedArray with Eq::{not_equal, equal}

///|
pub impl[T : Debug] Debug for SortedArray[T] with fn to_repr(self) {
  @debug.Repr::opaque_(
    "SortedArray",
    @debug.Repr::array(self.0.map(x => Repr(x))),
  )
}

///|
pub extend SortedArray with Debug::{to_repr}

///|
pub impl[T : @coreqc.Arbitrary + Compare] @coreqc.Arbitrary for SortedArray[T] with fn arbitrary(
  size,
  rs,
) {
  let arr : Array[T] = @coreqc.Arbitrary::arbitrary(size, rs)
  arr.sort()
  SortedArray(arr)
}

///|
pub extend SortedArray with @coreqc.Arbitrary::{arbitrary}

///|
pub impl @shrink.Shrink for SortedArray[Int32] with fn shrink(self) {
  @shrink.Shrink::shrink(self.0)
  .filter(a => a.is_sorted())
  .map(a => SortedArray(a))
}

///|
pub extend SortedArray with @shrink.Shrink::{shrink}

///|
test "SortedArray[Int] generates sorted arrays" {
  let gen : @coreqc.Generator[SortedArray[Int32]] = arbitrary_generator()
  let samples = gen.samples(size=20)
  assert_true(samples.all(x => x.0.is_sorted()))
}

///|
test "SortedArray[Int] shrinks preserving sort" {
  let s = @shrink.Shrink::shrink(SortedArray([1, 3, 5, 7])).to_array()
  assert_true(s.all(x => x.0.is_sorted()))
  assert_true(s.length() > 0)
}

///|
/// Wraps a `List[T]` guaranteed to be sorted.
#derive(Eq)
pub(all) struct SortedList[T](@list.List[T])

///|
pub extend SortedList with Eq::{not_equal, equal}

///|
pub impl[T : Debug] Debug for SortedList[T] with fn to_repr(self) {
  @debug.Repr::opaque_(
    "SortedList",
    @debug.Repr::array(self.0.to_array().map(x => Repr(x))),
  )
}

///|
pub extend SortedList with Debug::{to_repr}

///|
pub impl[T : @coreqc.Arbitrary + Compare] @coreqc.Arbitrary for SortedList[T] with fn arbitrary(
  size,
  rs,
) {
  let arr : Array[T] = @coreqc.Arbitrary::arbitrary(size, rs)
  arr.sort()
  SortedList(List(arr))
}

///|
pub extend SortedList with @coreqc.Arbitrary::{arbitrary}

///|
pub impl @shrink.Shrink for SortedList[Int32] with fn shrink(self) {
  @shrink.Shrink::shrink(self.0)
  .filter(l => l.to_array().is_sorted())
  .map(l => SortedList(l))
}

///|
pub extend SortedList with @shrink.Shrink::{shrink}

///|
test "SortedList[Int] generates sorted lists" {
  let gen : @coreqc.Generator[SortedList[Int32]] = arbitrary_generator()
  let samples = gen.samples(size=20)
  assert_true(samples.all(x => x.0.to_array().is_sorted()))
}

///|
test "SortedList[Int] shrinks preserving sort" {
  let s = @shrink.Shrink::shrink(SortedList(List([1, 3, 5, 7]))).to_array()
  assert_true(s.all(x => x.0.to_array().is_sorted()))
  assert_true(s.length() > 0)
}

///|
test "SortedList[Int] debug output keeps wrapper name" {
  debug_inspect(SortedList(List([1, 2, 3])), content="<SortedList: [1, 2, 3]>")
}
