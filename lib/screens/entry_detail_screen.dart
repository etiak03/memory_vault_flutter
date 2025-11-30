// lib/screens/entry_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/entry.dart';
import '../utils/storage.dart';
import 'add_entry_screen.dart';

class EntryDetailScreen extends StatefulWidget {
  final Entry entry;
  final VoidCallback onDeleted;
  final ValueChanged<Entry> onUpdated;

  EntryDetailScreen({
    required this.entry,
    required this.onDeleted,
    required this.onUpdated,
  });

  @override
  _EntryDetailScreenState createState() => _EntryDetailScreenState();
}

class _EntryDetailScreenState extends State<EntryDetailScreen> {
  bool _deleting = false;

  Future<void> _delete() async {
    setState(() => _deleting = true);
    final map = await Storage.loadEntries();
    map.remove(widget.entry.dateIso);
    await Storage.saveEntries(map);
    widget.onDeleted();
    Navigator.of(context).pop();
  }

  Future<void> _edit() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AddEntryScreen(
          date: DateTime.parse(widget.entry.dateIso),
          existing: widget.entry,
          onSaved: (e) {
            widget.onUpdated(e);
          },
        ),
      ),
    );
    setState(() {}); // refresh
  }

  @override
  Widget build(BuildContext context) {
    final date = DateTime.parse(widget.entry.dateIso);
    return Scaffold(
      appBar: AppBar(
        title: Text(DateFormat.yMMMMd().format(date)),
        actions: [
          IconButton(onPressed: _edit, icon: Icon(Icons.edit)),
          IconButton(
            onPressed: _deleting ? null : _delete,
            icon: Icon(Icons.delete),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(widget.entry.mood, style: TextStyle(fontSize: 48)),
            SizedBox(height: 12),
            Expanded(
              child: SingleChildScrollView(
                child: Text(widget.entry.text.isEmpty ? '(No text)' : widget.entry.text,
                    style: TextStyle(fontSize: 18)),
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Saved: ${DateFormat.yMMMd().add_jm().format(widget.entry.createdAt)}',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
