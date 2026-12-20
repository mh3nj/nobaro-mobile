class MediaUtils {
  MediaUtils._();

  static String detectMediaType(String filename) {
    final dot = filename.lastIndexOf('.');
    if (dot == -1) return 'file';
    final ext = filename.substring(dot).toLowerCase();
    if (['.png', '.jpg', '.jpeg', '.bmp', '.gif', '.webp', '.ico', '.svg'].contains(ext)) {
      return 'image';
    }
    if (['.mp3', '.wav', '.ogg', '.flac', '.aac', '.wma', '.m4a'].contains(ext)) {
      return 'audio';
    }
    if (['.mp4', '.avi', '.mkv', '.mov', '.wmv', '.webm'].contains(ext)) {
      return 'video';
    }
    return 'file';
  }
}
