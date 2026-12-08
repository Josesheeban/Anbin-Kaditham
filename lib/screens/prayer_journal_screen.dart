import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PrayerJournalScreen extends StatefulWidget {
  final bool isTamil;
  final Color liturgicalColor;

  const PrayerJournalScreen({
    super.key,
    required this.isTamil,
    required this.liturgicalColor,
  });

  @override
  State<PrayerJournalScreen> createState() => _PrayerJournalScreenState();
}

class _PrayerJournalScreenState extends State<PrayerJournalScreen> {
  List _notes = [];

  @override
  void initState() {
    super.initState();
    _loadNotes();
  }

  Future<void> _loadNotes() async {
    final prefs = await SharedPreferences.getInstance();
    final String? saved = prefs.getString('prayer_journal_notes');
    if (saved != null) {
      setState(() => _notes = jsonDecode(saved));
    }
  }

  Future<void> _saveNotes() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('prayer_journal_notes', jsonEncode(_notes));
  }

  void _addNoteDialog() {
    final TextEditingController controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(widget.isTamil ? "புதிய ஜெப குறிப்பு" : "New Prayer Intention", style: GoogleFonts.hindMadurai(fontWeight: FontWeight.bold)),
        content: TextField(
          controller: controller,
          maxLines: 4,
          decoration: InputDecoration(
            hintText: widget.isTamil ? "உங்கள் ஜெபத்தை இங்கே எழுதுங்கள்..." : "Write your prayer or reflection...",
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(widget.isTamil ? "ரத்து" : "Cancel")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: widget.liturgicalColor, foregroundColor: Colors.white),
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                setState(() {
                  _notes.insert(0, {
                    "text": controller.text.trim(),
                    "date": DateFormat('dd MMM yyyy, hh:mm a').format(DateTime.now()),
                  });
                });
                _saveNotes();
                Navigator.pop(context);
              }
            },
            child: Text(widget.isTamil ? "சேமி" : "Save"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isTamil ? "ஜெப நாட்குறிப்பு" : "Prayer Journal", style: GoogleFonts.hindMadurai(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: widget.liturgicalColor,
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: widget.liturgicalColor,
        foregroundColor: Colors.white,
        onPressed: _addNoteDialog,
        child: const Icon(Icons.add),
      ),
      body: _notes.isEmpty
          ? Center(child: Text(widget.isTamil ? "குறிப்புகள் எதுவும் இல்லை" : "No prayer notes yet.", style: const TextStyle(color: Colors.grey)))
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _notes.length,
              itemBuilder: (context, index) {
                final item = _notes[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    title: Text(item['text'] ?? '', style: GoogleFonts.hindMadurai(fontSize: 16)),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(item['date'] ?? '', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                      onPressed: () {
                        setState(() => _notes.removeAt(index));
                        _saveNotes();
                      },
                    ),
                  ),
                );
              },
            ),
    );
  }
}