class Blob {
  Blob(List<dynamic> data, String type);
}
class Url {
  static String createObjectUrlFromBlob(Blob blob) {
    throw UnsupportedError('createObjectUrlFromBlob is not supported on this platform');
  }
  static void revokeObjectUrl(String url) {
    throw UnsupportedError('revokeObjectUrl is not supported on this platform');
  }
}
class AnchorElement {
  String? href;
  String? target;
  AnchorElement({this.href});
  void setAttribute(String name, String value) {
    throw UnsupportedError('setAttribute is not supported on this platform');
  }
  void click() {
    throw UnsupportedError('click is not supported on this platform');
  }
  void remove() {
    throw UnsupportedError('remove is not supported on this platform');
  }
}
class Document {
  static BodyElement? get body => null;
}
class BodyElement {
  void append(dynamic element) {
    throw UnsupportedError('append is not supported on this platform');
  }
}
class Window {
  static void open(String url, String target) {
    throw UnsupportedError('open is not supported on this platform');
  }
}