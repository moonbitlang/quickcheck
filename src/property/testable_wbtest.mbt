///|
priv suberror RaisedForTest {
  RaisedForTest
}

///|
fn raise_for_test(_ : Int32) -> Bool raise {
  raise RaisedForTest
}

///|
test "raising arrow stores the original error" {
  let property = Testable::property(ArrowError(raise_for_test))
  let result = property.run(0, Default::default()).val
  assert_true(result.error is Some(RaisedForTest))
}
