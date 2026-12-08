import 'package:flutter/material.dart';
import '../services/database_helper.dart';

class BibleReaderFinal extends StatefulWidget {
  final bool isTamil;
  final int bookIdentifier;
  final String bookName;
  final int chapter;
  final int totalChapters;

  const BibleReaderFinal({
    super.key,
    required this.isTamil,
    required this.bookIdentifier,
    required this.bookName,
    required this.chapter,
    required this.totalChapters,
  });

  @override
  State<BibleReaderFinal> createState() => _BibleReaderFinalState();
}

class _BibleReaderFinalState extends State<BibleReaderFinal> {
  late int _currentChapter;
  List<Map<String, dynamic>> _verses = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _currentChapter = widget.chapter;
    _loadVerses();
  }

  // ✅ STRICT WHITELIST CLEANER: Forces elimination of non-Tamil characters, embedded letters, and brackets
  String _cleanVerseText(String text) {
    if (!widget.isTamil) return text; 
    
    // 1. Remove all English letters completely (even if attached directly to Tamil characters)
    String cleaned = text.replaceAll(RegExp(r'[a-zA-Z]'), '');
    
    // 2. Remove all types of brackets and smart quotes
    cleaned = cleaned
        .replaceAll(RegExp(r'[()\[\]{}<>]'), '')
        .replaceAll(RegExp(r'''[\u2018\u2019\u201C\u201D"\'\\]'''), '');

    // 3. Keep ONLY valid Tamil Unicode range (\u0B80-\u0BFF), numbers, spaces, and basic punctuation
    cleaned = cleaned.replaceAll(RegExp(r'''[^\u0B80-\u0BFF0-9\s.,!?:;"'-]'''), '');

    // 4. Clean up spacing and formatting residues
    return cleaned
        .replaceAll(RegExp(r'\s+;'), ';')
        .replaceAll(RegExp(r'\s+:'), ':')
        .replaceAll(RegExp(r'\s+\.'), '.')
        .replaceAll(RegExp(r'\s+,'), ',')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  Future<void> _loadVerses() async {
    setState(() => _isLoading = true);
    final data = await DatabaseHelper.instance.getVerses(
      widget.isTamil,
      widget.bookIdentifier,
      _currentChapter,
    );
    if (mounted) {
      setState(() {
        _verses = data;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    Color themeColor = Theme.of(context).primaryColor;

    return Scaffold(
      appBar: AppBar(
        title: Text("${widget.bookName} : $_currentChapter"),
        backgroundColor: themeColor,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: themeColor))
          : _verses.isEmpty
              ? _buildEmptyState()
              : ListView.separated(
                  itemCount: _verses.length,
                  separatorBuilder: (ctx, i) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final verseData = _verses[index];
                    int verseNum = (verseData['verse_num'] ?? verseData['verse'] ?? verseData['v'] ?? (index + 1)) as int;
                    
                    String text = widget.isTamil 
                        ? (verseData['tamil_text'] ?? verseData['tamil'] ?? verseData['content'] ?? "").toString()
                        : (verseData['english_text'] ?? verseData['english'] ?? verseData['content'] ?? "").toString();

                    // ✅ Apply text cleaning on Tamil bible verses
                    String finalOutput = widget.isTamil ? _cleanVerseText(text) : text;

                    return VerseRow(
                      verseNum: verseNum,
                      text: finalOutput,
                      activeColor: themeColor,
                      ref: "${widget.bookIdentifier}_${_currentChapter}_$verseNum",
                      header: "${widget.bookName} $_currentChapter:$verseNum",
                    );
                  },
                ),
    );
  }

  Widget _buildEmptyState() {
    return Center(child: Text("No verses found for Book ${widget.bookIdentifier}, Chapter $_currentChapter"));
  }
}

// ✅ VerseRow with Bookmark Functionality
class VerseRow extends StatefulWidget {
  final int verseNum;
  final String text;
  final Color activeColor;
  final String ref;
  final String header;

  const VerseRow({
    super.key,
    required this.verseNum,
    required this.text,
    required this.activeColor,
    required this.ref,
    required this.header,
  });

  @override
  State<VerseRow> createState() => _VerseRowState();
}

class _VerseRowState extends State<VerseRow> {
  bool isBookmarked = false;

  @override
  void initState() {
    super.initState();
    _checkBookmarkStatus();
  }

  void _checkBookmarkStatus() async {
    bool saved = await DatabaseHelper.instance.isBookmarked(widget.ref);
    if (mounted) setState(() => isBookmarked = saved);
  }

  void _toggleBookmark() async {
    setState(() => isBookmarked = !isBookmarked);
    if (!isBookmarked) {
      await DatabaseHelper.instance.removeBookmark(widget.ref);
    } else {
      await DatabaseHelper.instance.addBookmark(widget.ref, widget.header, widget.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 16, right: 50, top: 12, bottom: 12),
          child: RichText(
            text: TextSpan(
              style: const TextStyle(fontSize: 17, height: 1.6, color: Colors.black87),
              children: [
                TextSpan(text: "${widget.verseNum} ", style: TextStyle(fontWeight: FontWeight.bold, color: widget.activeColor)),
                TextSpan(text: widget.text),
              ],
            ),
          ),
        ),
        Positioned(
          top: 0, right: 0, bottom: 0,
          child: IconButton(
            icon: Icon(
              isBookmarked ? Icons.bookmark : Icons.bookmark_border,
              color: isBookmarked ? widget.activeColor : Colors.grey.shade400,
            ),
            onPressed: _toggleBookmark,
          ),
        ),
      ],
    );
  }
}