class ImageDef {
  final String url;
  final int width;
  final int height;

  ImageDef({required this.url, required this.width, required this.height});

  factory ImageDef.fromJson(Map<String, Object> json) {
    if (json case {
      "url": final String url,
      "width": final int width,
      "height": final int height,
    }) {
      return ImageDef(url: url, width: width, height: height);
    } else {
      throw FormatException("Invalid JSON format for ImageDef");
    }
  }
}
