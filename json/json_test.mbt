///|
/// JSON module tests
test "parse null" {
  let result = @json.parse("null")
  assert_eq(result, @json.JsonValue::Null)
}

///|
test "parse bool" {
  assert_eq(@json.parse("true"), @json.JsonValue::Bool(true))
  assert_eq(@json.parse("false"), @json.JsonValue::Bool(false))
}

///|
test "parse number" {
  assert_eq(@json.parse("42"), @json.JsonValue::Number(42.0))
  assert_eq(@json.parse("-3.14"), @json.JsonValue::Number(-3.14))
}

///|
test "parse string" {
  assert_eq(@json.parse("\"hello\""), @json.JsonValue::String("hello"))
  assert_eq(
    @json.parse("\"hello\\nworld\""),
    @json.JsonValue::String("hello\nworld"),
  )
}

///|
test "parse array" {
  let result = @json.parse("[1, 2, 3]")
  match result {
    @json.JsonValue::Array(arr) => assert_eq(arr.length(), 3)
    _ => fail("expected array")
  }
}

///|
test "parse object" {
  let result = @json.parse("{\"a\": 1, \"b\": 2}")
  match result {
    @json.JsonValue::Object(obj) => {
      assert_eq(obj.length(), 2)
      assert_eq(obj.get("a"), Some(@json.JsonValue::Number(1.0)))
    }
    _ => fail("expected object")
  }
}

///|
test "stringify null" {
  assert_eq(@json.stringify(@json.JsonValue::Null), "null")
}

///|
test "stringify bool" {
  assert_eq(@json.stringify(@json.JsonValue::Bool(true)), "true")
  assert_eq(@json.stringify(@json.JsonValue::Bool(false)), "false")
}

///|
test "stringify number" {
  assert_eq(@json.stringify(@json.JsonValue::Number(42.0)), "42")
}

///|
test "stringify string" {
  assert_eq(@json.stringify(@json.JsonValue::String("hello")), "\"hello\"")
}

///|
test "stringify array" {
  let arr = @json.JsonValue::Array([
    @json.JsonValue::Number(1.0),
    @json.JsonValue::Number(2.0),
  ])
  assert_eq(@json.stringify(arr), "[1,2]")
}

///|
test "roundtrip" {
  let original = "{\"name\":\"test\",\"value\":123}"
  let parsed = @json.parse(original)
  let stringified = @json.stringify(parsed)
  let reparsed = @json.parse(stringified)
  assert_eq(parsed, reparsed)
}

///|
test "parse nested object" {
  let result = @json.parse("{\"outer\":{\"inner\":{\"value\":42}}}")
  match result {
    @json.JsonValue::Object(obj) =>
      match obj.get("outer") {
        Some(@json.JsonValue::Object(outer)) =>
          match outer.get("inner") {
            Some(@json.JsonValue::Object(inner)) =>
              assert_eq(inner.get("value"), Some(@json.JsonValue::Number(42.0)))
            _ => fail("expected inner object")
          }
        _ => fail("expected outer object")
      }
    _ => fail("expected object")
  }
}

///|
test "parse nested array" {
  let result = @json.parse("[[1,2],[3,4]]")
  match result {
    @json.JsonValue::Array(arr) => {
      assert_eq(arr.length(), 2)
      match arr[0] {
        @json.JsonValue::Array(inner) => assert_eq(inner.length(), 2)
        _ => fail("expected inner array")
      }
    }
    _ => fail("expected array")
  }
}

///|
test "parse escape sequences" {
  assert_eq(@json.parse("\"\\t\""), @json.JsonValue::String("\t"))
  assert_eq(@json.parse("\"\\r\""), @json.JsonValue::String("\r"))
  assert_eq(@json.parse("\"\\\\\""), @json.JsonValue::String("\\"))
  assert_eq(@json.parse("\"\\\"\""), @json.JsonValue::String("\""))
}

///|
test "parse whitespace handling" {
  let result = @json.parse("  {  \"a\"  :  1  }  ")
  match result {
    @json.JsonValue::Object(obj) =>
      assert_eq(obj.get("a"), Some(@json.JsonValue::Number(1.0)))
    _ => fail("expected object")
  }
}

///|
test "stringify object" {
  let obj : Map[String, @json.JsonValue] = Map([])
  obj.set("name", @json.JsonValue::String("test"))
  obj.set("value", @json.JsonValue::Number(42.0))
  let result = @json.stringify(@json.JsonValue::Object(obj))
  assert_true(result.contains("\"name\":\"test\""))
  assert_true(result.contains("\"value\":42"))
}

///|
test "stringify nested" {
  let inner = @json.JsonValue::Array([@json.JsonValue::Number(1.0)])
  let outer = @json.JsonValue::Array([inner])
  assert_eq(@json.stringify(outer), "[[1]]")
}

///|
test "stringify escape" {
  assert_eq(@json.stringify(@json.JsonValue::String("a\nb")), "\"a\\nb\"")
  assert_eq(@json.stringify(@json.JsonValue::String("a\tb")), "\"a\\tb\"")
}

///|
test "parse empty array" {
  let result = @json.parse("[]")
  match result {
    @json.JsonValue::Array(arr) => assert_eq(arr.length(), 0)
    _ => fail("expected empty array")
  }
}

///|
test "parse empty object" {
  let result = @json.parse("{}")
  match result {
    @json.JsonValue::Object(obj) => assert_eq(obj.length(), 0)
    _ => fail("expected empty object")
  }
}
