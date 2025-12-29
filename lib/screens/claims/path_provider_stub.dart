class Directory {
  final String path;
  Directory(this.path);
}
Future<Directory> getTemporaryDirectory() async {
  throw UnsupportedError('getTemporaryDirectory is not supported on web');
}