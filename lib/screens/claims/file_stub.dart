class File {
  final String path;
  File(this.path);
  Future<List<int>> readAsBytes() async {
    throw UnsupportedError('File.readAsBytes is not supported on web');
  }
  Future<int> length() async {
    throw UnsupportedError('File.length is not supported on web');
  }
  Future<File> writeAsBytes(List<int> bytes) async {
    throw UnsupportedError('File.writeAsBytes is not supported on web');
  }
}