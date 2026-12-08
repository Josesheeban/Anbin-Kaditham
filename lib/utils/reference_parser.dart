import 'bible_mapping.dart';

class ParsedReference {
  final String bookId;    // e.g., "Mat"
  final int chapter;      // e.g., 2
  final List<int> verses; // e.g., [1, 2, 3, ... 12]

  ParsedReference(this.bookId, this.chapter, this.verses);
}

class ReferenceParser {
  static ParsedReference? parse(String rawRef) {
    try {
      // 1. Separate Book Name from Numbers
      // Regex finds the separation between text and digits
      final regex = RegExp(r"(.*?)(\d+):(.*)");
      final match = regex.firstMatch(rawRef);

      if (match == null) return null;

      String abbr = match.group(1)!.trim(); // "மத்"
      String chapterStr = match.group(2)!.trim(); // "2"
      String verseRange = match.group(3)!.trim(); // "1-12"

      // 2. Map Abbreviation to ID
      String bookId = BibleMapping.getBookId(abbr);
      if (bookId == "UNKNOWN") {
        print("Unknown Book Abbreviation: $abbr");
        return null;
      }

      int chapter = int.parse(chapterStr);
      List<int> verseList = _expandVerses(verseRange);

      return ParsedReference(bookId, chapter, verseList);
    } catch (e) {
      print("Parsing Error for '$rawRef': $e");
      return null;
    }
  }

  // Converts "1-3, 5" into [1, 2, 3, 5]
  static List<int> _expandVerses(String rangeStr) {
    List<int> results = [];
    // Remove extra spaces and split by comma
    var parts = rangeStr.split(','); 

    for (var part in parts) {
      if (part.contains('-')) {
        var range = part.split('-');
        int start = int.parse(range[0].trim());
        int end = int.parse(range[1].trim());
        for (int i = start; i <= end; i++) {
          results.add(i);
        }
      } else {
        // Single number
        var v = int.tryParse(part.trim());
        if (v != null) results.add(v);
      }
    }
    return results;
  }
}