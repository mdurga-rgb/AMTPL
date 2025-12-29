class OpenResult {
  final String message;
  final ResultType type;
  OpenResult({required this.message, required this.type});
}
enum ResultType { done, error, fileNotFound, noAppToOpen, permissionDenied }
class OpenFile {
  static Future<OpenResult> open(String path) async {
    throw UnsupportedError('OpenFile.open is not supported on web');
  }
}