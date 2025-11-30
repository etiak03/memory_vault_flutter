// lib/screens/add_entry_screen.dart
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import '../models/entry.dart';
import '../utils/storage.dart';

class AddEntryScreen extends StatefulWidget {
  final DateTime date;
  final Entry? existing;
  final Function(Entry) onSaved;

  AddEntryScreen({required this.date, this.existing, required this.onSaved});

  @override
  State<AddEntryScreen> createState() => _AddEntryScreenState();
}

class _AddEntryScreenState extends State<AddEntryScreen> {
  final _ctrl = TextEditingController();
  String _mood = '😊';
  final _uuid = Uuid();

  final moods = ['😊', '😢', '😍', '😡', '😐'];

  @override
  void initState() {
    super.initState();
    if (widget.existing != null) {
      _ctrl.text = widget.existing!.text;
      _mood = widget.existing!.mood;
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  String _dateIso(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

  Future<void> _save() async {
    final id = widget.existing?.id ?? _uuid.v4();
    final entry = Entry(
      id: id,
      dateIso: _dateIso(widget.date),
      text: _ctrl.text.trim(),
      mood: _mood,
      createdAt: widget.existing?.createdAt,
    );

    // load existing map
    final map = await Storage.loadEntries();
    map[entry.dateIso] = entry;
    await Storage.saveEntries(map);

    widget.onSaved(entry);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.existing == null ? 'Add Entry' : 'Edit Entry';
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(
              DateFormat.yMMMMd().format(widget.date),
              style: TextStyle(fontSize: 18),
            ),
            SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: moods.map((m) {
                final selected = m == _mood;
                return ChoiceChip(
                  label: Text(m, style: TextStyle(fontSize: 22)),
                  selected: selected,
                  onSelected: (_) => setState(() => _mood = m),
                );
              }).toList(),
            ),
            SizedBox(height: 12),
            Expanded(
              child: TextField(
                controller: _ctrl,
                maxLines: null,
                expands: true,
                decoration: InputDecoration(
                  hintText: 'Write your thoughts...',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            SizedBox(height: 12),
            ElevatedButton(
              onPressed: _save,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [Icon(Icons.save), SizedBox(width: 8), Text('Save')],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
