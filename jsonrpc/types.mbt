///| JSON-RPC 2.0 protocol types

///|
fn[T : Show] write_show_value(value : T, logger : &Logger) -> Unit {
  value.output(logger)
}

///|
fn[T : Debug] write_debug_value(value : T, logger : &Logger) -> Unit {
  logger.write_string(Debug::to_repr(value).to_string())
}

///|
/// Request ID - can be string or number
#derive(Eq, Debug)
pub(all) enum RequestId {
  Number(Int32)
  String(String)
}

///|
pub impl Show for RequestId with fn output(self, logger) {
  match self {
    Number(n) => {
      logger.write_string("Number(")
      write_show_value(n, logger)
      logger.write_string(")")
    }
    String(s) => {
      logger.write_string("String(")
      write_show_value(s, logger)
      logger.write_string(")")
    }
  }
}

///|
pub extend RequestId with @json.ToJson::{to_json}

///|
pub extend RequestId with @json.FromJson::{from_json}

///|
pub impl @json.ToJson for RequestId with fn to_json(self) {
  match self {
    Number(n) => @json.JsonValue::int(n)
    String(s) => @json.JsonValue::string(s)
  }
}

///|
pub impl @json.FromJson for RequestId with fn from_json(json) {
  match json {
    @json.JsonValue::Number(n) => Number(n.to_int())
    @json.JsonValue::String(s) => String(s)
    _ => raise @json.JsonError("expected number or string for RequestId")
  }
}

///|
/// JSON-RPC Request
#derive(Debug)
pub struct Request {
  id : RequestId?
  method_name : String
  params : @json.JsonValue?
}

///|
pub impl Show for Request with fn output(self, logger) {
  logger.write_string("{id: ")
  write_debug_value(self.id, logger)
  logger.write_string(", method_name: ")
  write_show_value(self.method_name, logger)
  logger.write_string(", params: ")
  write_debug_value(self.params, logger)
  logger.write_string("}")
}

///|
pub fn Request::new(
  method_name : String,
  params~ : @json.JsonValue? = None,
  id~ : RequestId? = None,
) -> Request {
  Request::{ id, method_name, params, }
}

///|
pub fn Request::is_notification(self : Request) -> Bool {
  self.id is None
}

///|
pub extend Request with @json.ToJson::{to_json}

///|
pub extend Request with @json.FromJson::{from_json}

///|
pub impl @json.ToJson for Request with fn to_json(self) {
  let obj : Map[String, @json.JsonValue] = Map([])
  obj.set("jsonrpc", @json.JsonValue::string("2.0"))
  match self.id {
    Some(id) => obj.set("id", id.to_json())
    None => ()
  }
  obj.set("method", @json.JsonValue::string(self.method_name))
  match self.params {
    Some(p) => obj.set("params", p)
    None => ()
  }
  @json.JsonValue::Object(obj)
}

///|
pub impl @json.FromJson for Request with fn from_json(json) {
  let obj = match json {
    @json.JsonValue::Object(o) => o
    _ => raise @json.JsonError("expected object for Request")
  }
  let method_name = match obj.get("method") {
    Some(@json.JsonValue::String(m)) => m
    _ => raise @json.JsonError("missing or invalid method")
  }
  let id : RequestId? = match obj.get("id") {
    Some(v) if !v.is_null() => Some(RequestId::from_json(v))
    _ => None
  }
  let params = obj.get("params")
  Request::{ id, method_name, params, }
}

///|
/// JSON-RPC Error
#derive(Debug)
pub struct ResponseError {
  code : Int32
  message : String
  data : @json.JsonValue?
}

///|
pub impl Show for ResponseError with fn output(self, logger) {
  logger.write_string("{code: ")
  write_show_value(self.code, logger)
  logger.write_string(", message: ")
  write_show_value(self.message, logger)
  logger.write_string(", data: ")
  write_debug_value(self.data, logger)
  logger.write_string("}")
}

///|
/// Standard error codes
pub fn error_parse_error() -> Int32 {
  -32700
}

///|
pub fn error_invalid_request() -> Int32 {
  -32600
}

///|
pub fn error_method_not_found() -> Int32 {
  -32601
}

///|
pub fn error_invalid_params() -> Int32 {
  -32602
}

///|
pub fn error_internal_error() -> Int32 {
  -32603
}

///|
pub fn ResponseError::new(
  code : Int32,
  message : String,
  data~ : @json.JsonValue? = None,
) -> ResponseError {
  ResponseError::{ code, message, data, }
}

///|
pub extend ResponseError with @json.ToJson::{to_json}

///|
pub extend ResponseError with @json.FromJson::{from_json}

///|
pub impl @json.ToJson for ResponseError with fn to_json(self) {
  let obj : Map[String, @json.JsonValue] = Map([])
  obj.set("code", @json.JsonValue::int(self.code))
  obj.set("message", @json.JsonValue::string(self.message))
  match self.data {
    Some(d) => obj.set("data", d)
    None => ()
  }
  @json.JsonValue::Object(obj)
}

///|
pub impl @json.FromJson for ResponseError with fn from_json(json) {
  let obj = match json {
    @json.JsonValue::Object(o) => o
    _ => raise @json.JsonError("expected object for ResponseError")
  }
  let code = match obj.get("code") {
    Some(@json.JsonValue::Number(n)) => n.to_int()
    _ => raise @json.JsonError("missing or invalid code")
  }
  let message = match obj.get("message") {
    Some(@json.JsonValue::String(m)) => m
    _ => raise @json.JsonError("missing or invalid message")
  }
  let data = obj.get("data")
  ResponseError::{ code, message, data, }
}

///|
/// JSON-RPC Response
#derive(Debug)
pub struct Response {
  id : RequestId?
  result : @json.JsonValue?
  error : ResponseError?
}

///|
pub impl Show for Response with fn output(self, logger) {
  logger.write_string("{id: ")
  write_debug_value(self.id, logger)
  logger.write_string(", result: ")
  write_debug_value(self.result, logger)
  logger.write_string(", error: ")
  write_debug_value(self.error, logger)
  logger.write_string("}")
}

///|
pub fn Response::ok(id : RequestId?, result : @json.JsonValue) -> Response {
  Response::{ id, result: Some(result), error: None, }
}

///|
pub fn Response::err(id : RequestId?, error : ResponseError) -> Response {
  Response::{ id, result: None, error: Some(error), }
}

///|
pub fn Response::is_success(self : Response) -> Bool {
  self.error is None
}

///|
pub extend Response with @json.ToJson::{to_json}

///|
pub extend Response with @json.FromJson::{from_json}

///|
pub impl @json.ToJson for Response with fn to_json(self) {
  let obj : Map[String, @json.JsonValue] = Map([])
  obj.set("jsonrpc", @json.JsonValue::string("2.0"))
  match self.id {
    Some(id) => obj.set("id", id.to_json())
    None => obj.set("id", @json.JsonValue::Null)
  }
  match self.result {
    Some(r) => obj.set("result", r)
    None => ()
  }
  match self.error {
    Some(e) => obj.set("error", e.to_json())
    None => ()
  }
  @json.JsonValue::Object(obj)
}

///|
pub impl @json.FromJson for Response with fn from_json(json) {
  let obj = match json {
    @json.JsonValue::Object(o) => o
    _ => raise @json.JsonError("expected object for Response")
  }
  let id : RequestId? = match obj.get("id") {
    Some(v) if !v.is_null() => Some(RequestId::from_json(v))
    _ => None
  }
  let result = obj.get("result")
  let error : ResponseError? = match obj.get("error") {
    Some(v) if !v.is_null() => Some(ResponseError::from_json(v))
    _ => None
  }
  Response::{ id, result, error, }
}

///|
/// JSON-RPC Message - either request or response
pub(all) enum Message {
  Request(Request)
  Response(Response)
}

///|
pub impl Show for Message with fn output(self, logger) {
  match self {
    Request(r) => {
      logger.write_string("Request(")
      write_show_value(r, logger)
      logger.write_string(")")
    }
    Response(r) => {
      logger.write_string("Response(")
      write_show_value(r, logger)
      logger.write_string(")")
    }
  }
}

///|
pub extend Message with @json.ToJson::{to_json}

///|
pub extend Message with @json.FromJson::{from_json}

///|
pub impl @json.ToJson for Message with fn to_json(self) {
  match self {
    Request(r) => r.to_json()
    Response(r) => r.to_json()
  }
}

///|
pub impl @json.FromJson for Message with fn from_json(json) {
  let obj = match json {
    @json.JsonValue::Object(o) => o
    _ => raise @json.JsonError("expected object for Message")
  }
  // Check if it's a request (has method) or response (has result or error)
  if obj.contains("method") {
    Request(Request::from_json(json))
  } else {
    Response(Response::from_json(json))
  }
}
