class PlatformUploadFile {
  final String name;
  final List<int> bytes;
  final String? path;
  final String jenis;

  const PlatformUploadFile({
    required this.name,
    required this.bytes,
    this.path,
    this.jenis = 'poster',
  });

  double get sizeInMb => bytes.length / (1024 * 1024);

  String get formattedSize {
    if (bytes.length < 1024 * 1024) {
      return '${(bytes.length / 1024).toStringAsFixed(1)} KB';
    }
    return '${(bytes.length / (1024 * 1024)).toStringAsFixed(2)} MB';
  }

  bool get isExceeds10Mb => bytes.length > 10 * 1024 * 1024;
}

