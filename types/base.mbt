///| LSP Base Types

///|
fn[T : Show] write_show_value(value : T, logger : &Logger) -> Unit {
  value.output(logger)
}

///|
fn[T : Debug] write_debug_value(value : T, logger : &Logger) -> Unit {
  logger.write_string(Debug::to_repr(value).to_string())
}

///|
/// Document URI (typically file:// URL)
#derive(Eq, Debug)
pub struct DocumentUri(String)

///|
pub impl Show for DocumentUri with fn output(self, logger) {
  logger.write_string(self.0)
}

///|
pub extend DocumentUri with @json.ToJson::{to_json}

///|
pub extend DocumentUri with @json.FromJson::{from_json}

///|
pub impl @json.ToJson for DocumentUri with fn to_json(self) {
  @json.JsonValue::string(self.0)
}

///|
pub impl @json.FromJson for DocumentUri with fn from_json(json) {
  match json {
    @json.JsonValue::String(s) => DocumentUri(s)
    _ => raise @json.JsonError("expected string for DocumentUri")
  }
}

///|
/// Position in a text document (0-based line and character)
#derive(Eq, Debug)
pub struct Position {
  line : UInt32
  character : UInt32
}

///|
pub impl Show for Position with fn output(self, logger) {
  logger.write_string("{line: ")
  write_show_value(self.line, logger)
  logger.write_string(", character: ")
  write_show_value(self.character, logger)
  logger.write_string("}")
}

///|
pub fn Position::new(line : UInt32, character : UInt32) -> Position {
  Position::{ line, character, }
}

///|
pub extend Position with @json.ToJson::{to_json}

///|
pub extend Position with @json.FromJson::{from_json}

///|
pub impl @json.ToJson for Position with fn to_json(self) {
  let obj : Map[String, @json.JsonValue] = Map([])
  obj.set("line", @json.JsonValue::int(self.line.reinterpret_as_int()))
  obj.set(
    "character",
    @json.JsonValue::int(self.character.reinterpret_as_int()),
  )
  @json.JsonValue::Object(obj)
}

///|
pub impl @json.FromJson for Position with fn from_json(json) {
  let obj = match json {
    @json.JsonValue::Object(o) => o
    _ => raise @json.JsonError("expected object for Position")
  }
  let line = match obj.get("line") {
    Some(@json.JsonValue::Number(n)) => n.to_int().reinterpret_as_uint()
    _ => raise @json.JsonError("missing or invalid line")
  }
  let character = match obj.get("character") {
    Some(@json.JsonValue::Number(n)) => n.to_int().reinterpret_as_uint()
    _ => raise @json.JsonError("missing or invalid character")
  }
  Position::{ line, character, }
}

///|
/// A range in a text document
#derive(Eq, Debug)
pub struct Range {
  start : Position
  end : Position
}

///|
pub impl Show for Range with fn output(self, logger) {
  logger.write_string("{start: ")
  write_show_value(self.start, logger)
  logger.write_string(", end: ")
  write_show_value(self.end, logger)
  logger.write_string("}")
}

///|
pub fn Range::new(start : Position, end : Position) -> Range {
  Range::{ start, end, }
}

///|
pub extend Range with @json.ToJson::{to_json}

///|
pub extend Range with @json.FromJson::{from_json}

///|
pub impl @json.ToJson for Range with fn to_json(self) {
  let obj : Map[String, @json.JsonValue] = Map([])
  obj.set("start", self.start.to_json())
  obj.set("end", self.end.to_json())
  @json.JsonValue::Object(obj)
}

///|
pub impl @json.FromJson for Range with fn from_json(json) {
  let obj = match json {
    @json.JsonValue::Object(o) => o
    _ => raise @json.JsonError("expected object for Range")
  }
  let start = match obj.get("start") {
    Some(v) => Position::from_json(v)
    None => raise @json.JsonError("missing start")
  }
  let end = match obj.get("end") {
    Some(v) => Position::from_json(v)
    None => raise @json.JsonError("missing end")
  }
  Range::{ start, end, }
}

///|
/// Represents a location inside a resource
#derive(Eq, Debug)
pub struct Location {
  uri : DocumentUri
  range : Range
}

///|
pub impl Show for Location with fn output(self, logger) {
  logger.write_string("{uri: ")
  write_show_value(self.uri, logger)
  logger.write_string(", range: ")
  write_show_value(self.range, logger)
  logger.write_string("}")
}

///|
pub fn Location::new(uri : DocumentUri, range : Range) -> Location {
  Location::{ uri, range, }
}

///|
pub extend Location with @json.ToJson::{to_json}

///|
pub extend Location with @json.FromJson::{from_json}

///|
pub impl @json.ToJson for Location with fn to_json(self) {
  let obj : Map[String, @json.JsonValue] = Map([])
  obj.set("uri", self.uri.to_json())
  obj.set("range", self.range.to_json())
  @json.JsonValue::Object(obj)
}

///|
pub impl @json.FromJson for Location with fn from_json(json) {
  let obj = match json {
    @json.JsonValue::Object(o) => o
    _ => raise @json.JsonError("expected object for Location")
  }
  let uri = match obj.get("uri") {
    Some(v) => DocumentUri::from_json(v)
    None => raise @json.JsonError("missing uri")
  }
  let range = match obj.get("range") {
    Some(v) => Range::from_json(v)
    None => raise @json.JsonError("missing range")
  }
  Location::{ uri, range, }
}

///|
/// Text document identifier
#derive(Eq, Debug)
pub struct TextDocumentIdentifier {
  uri : DocumentUri
}

///|
pub impl Show for TextDocumentIdentifier with fn output(self, logger) {
  logger.write_string("{uri: ")
  write_show_value(self.uri, logger)
  logger.write_string("}")
}

///|
pub extend TextDocumentIdentifier with @json.ToJson::{to_json}

///|
pub extend TextDocumentIdentifier with @json.FromJson::{from_json}

///|
pub impl @json.ToJson for TextDocumentIdentifier with fn to_json(self) {
  let obj : Map[String, @json.JsonValue] = Map([])
  obj.set("uri", self.uri.to_json())
  @json.JsonValue::Object(obj)
}

///|
pub impl @json.FromJson for TextDocumentIdentifier with fn from_json(json) {
  let obj = match json {
    @json.JsonValue::Object(o) => o
    _ => raise @json.JsonError("expected object for TextDocumentIdentifier")
  }
  let uri = match obj.get("uri") {
    Some(v) => DocumentUri::from_json(v)
    None => raise @json.JsonError("missing uri")
  }
  TextDocumentIdentifier::{ uri, }
}

///|
/// Text document item (with content)
pub struct TextDocumentItem {
  uri : DocumentUri
  language_id : String
  version : Int32
  text : String
}

///|
pub impl Show for TextDocumentItem with fn output(self, logger) {
  logger.write_string("{uri: ")
  write_show_value(self.uri, logger)
  logger.write_string(", language_id: ")
  write_show_value(self.language_id, logger)
  logger.write_string(", version: ")
  write_show_value(self.version, logger)
  logger.write_string(", text: ")
  write_show_value(self.text, logger)
  logger.write_string("}")
}

///|
pub extend TextDocumentItem with @json.ToJson::{to_json}

///|
pub extend TextDocumentItem with @json.FromJson::{from_json}

///|
pub impl @json.ToJson for TextDocumentItem with fn to_json(self) {
  let obj : Map[String, @json.JsonValue] = Map([])
  obj.set("uri", self.uri.to_json())
  obj.set("languageId", @json.JsonValue::string(self.language_id))
  obj.set("version", @json.JsonValue::int(self.version))
  obj.set("text", @json.JsonValue::string(self.text))
  @json.JsonValue::Object(obj)
}

///|
pub impl @json.FromJson for TextDocumentItem with fn from_json(json) {
  let obj = match json {
    @json.JsonValue::Object(o) => o
    _ => raise @json.JsonError("expected object for TextDocumentItem")
  }
  let uri = match obj.get("uri") {
    Some(v) => DocumentUri::from_json(v)
    None => raise @json.JsonError("missing uri")
  }
  let language_id = match obj.get("languageId") {
    Some(@json.JsonValue::String(s)) => s
    _ => raise @json.JsonError("missing or invalid languageId")
  }
  let version = match obj.get("version") {
    Some(@json.JsonValue::Number(n)) => n.to_int()
    _ => raise @json.JsonError("missing or invalid version")
  }
  let text = match obj.get("text") {
    Some(@json.JsonValue::String(s)) => s
    _ => raise @json.JsonError("missing or invalid text")
  }
  TextDocumentItem::{ uri, language_id, version, text, }
}

///|
/// Versioned text document identifier
#derive(Eq, Debug)
pub struct VersionedTextDocumentIdentifier {
  uri : DocumentUri
  version : Int32
}

///|
pub impl Show for VersionedTextDocumentIdentifier with fn output(self, logger) {
  logger.write_string("{uri: ")
  write_show_value(self.uri, logger)
  logger.write_string(", version: ")
  write_show_value(self.version, logger)
  logger.write_string("}")
}

///|
pub extend VersionedTextDocumentIdentifier with @json.ToJson::{to_json}

///|
pub extend VersionedTextDocumentIdentifier with @json.FromJson::{from_json}

///|
pub impl @json.ToJson for VersionedTextDocumentIdentifier with fn to_json(self) {
  let obj : Map[String, @json.JsonValue] = Map([])
  obj.set("uri", self.uri.to_json())
  obj.set("version", @json.JsonValue::int(self.version))
  @json.JsonValue::Object(obj)
}

///|
pub impl @json.FromJson for VersionedTextDocumentIdentifier with fn from_json(
  json,
) {
  let obj = match json {
    @json.JsonValue::Object(o) => o
    _ =>
      raise @json.JsonError(
        "expected object for VersionedTextDocumentIdentifier",
      )
  }
  let uri = match obj.get("uri") {
    Some(v) => DocumentUri::from_json(v)
    None => raise @json.JsonError("missing uri")
  }
  let version = match obj.get("version") {
    Some(@json.JsonValue::Number(n)) => n.to_int()
    _ => raise @json.JsonError("missing or invalid version")
  }
  VersionedTextDocumentIdentifier::{ uri, version, }
}

///|
/// Text document position params
#derive(Eq, Debug)
pub struct TextDocumentPositionParams {
  text_document : TextDocumentIdentifier
  position : Position
}

///|
pub impl Show for TextDocumentPositionParams with fn output(self, logger) {
  logger.write_string("{text_document: ")
  write_show_value(self.text_document, logger)
  logger.write_string(", position: ")
  write_show_value(self.position, logger)
  logger.write_string("}")
}

///|
pub extend TextDocumentPositionParams with @json.ToJson::{to_json}

///|
pub extend TextDocumentPositionParams with @json.FromJson::{from_json}

///|
pub impl @json.ToJson for TextDocumentPositionParams with fn to_json(self) {
  let obj : Map[String, @json.JsonValue] = Map([])
  obj.set("textDocument", self.text_document.to_json())
  obj.set("position", self.position.to_json())
  @json.JsonValue::Object(obj)
}

///|
pub impl @json.FromJson for TextDocumentPositionParams with fn from_json(json) {
  let obj = match json {
    @json.JsonValue::Object(o) => o
    _ => raise @json.JsonError("expected object for TextDocumentPositionParams")
  }
  let text_document = match obj.get("textDocument") {
    Some(v) => TextDocumentIdentifier::from_json(v)
    None => raise @json.JsonError("missing textDocument")
  }
  let position = match obj.get("position") {
    Some(v) => Position::from_json(v)
    None => raise @json.JsonError("missing position")
  }
  TextDocumentPositionParams::{ text_document, position, }
}
