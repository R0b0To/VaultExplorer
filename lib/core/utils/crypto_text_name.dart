/// File names for text typed into the encrypt tool.
library;

/// The file typed text is saved as before encryption adds its own extension:
/// [name] reduced to something every file system accepts, ending in ".txt".
String textFileName(String name) {
  var safe = name
      .replaceAll(RegExp(r'[\x00-\x1F\x7F<>:"/\\|?*]'), '_')
      .trim();
  if (safe.toLowerCase().endsWith('.txt')) safe = safe.substring(0, safe.length - 4);
  // A leading dot hides the file; Windows drops trailing dots and spaces.
  safe = safe.replaceAll(RegExp(r'^[. ]+|[. ]+$'), '');
  // Counted in code points, so a character is never cut in half.
  if (safe.runes.length > 80) safe = String.fromCharCodes(safe.runes.take(80)).trimRight();
  return '${safe.isEmpty ? 'note' : safe}.txt';
}
