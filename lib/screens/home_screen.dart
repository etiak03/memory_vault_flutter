// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import '../models/entry.dart';
import '../utils/storage.dart';
import 'add_entry_screen.dart';
import 'entry_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback onLogout;

  HomeScreen({required this.onLogout});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  DateTime _focused = DateTime.now();
  DateTime? _selected;
  Map<String, Entry> _entries = {};
  List<String> quotes = [
    "Small steps every day.",
    "Be kind to yourself.",
    "Progress, not perfection.",
    "You are enough.",
    "Breathe. One step at a time."
  ];

  @override
  void initState() {
    super.initState();
    _load();
    _selected = _focused;
  }

  String _dateIso(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

  Future<void> _load() async {
    _entries = await Storage.loadEntries();
    setState(() {});
  }

  List<Entry> _entriesForDay(DateTime day) {
    final key = _dateIso(day);
    return _entries.containsKey(key) ? [_entries[key]!] : [];
  }

  Color _colorForMood(String mood) {
    switch (mood) {
      case '😊':
        return Colors.green;
      case '😢':
        return Colors.blue;
      case '😍':
        return Colors.pink;
      case '😡':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  void _openAdd(DateTime date) {
    final existing = _entries[_dateIso(date)];
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AddEntryScreen(
          date: date,
          existing: existing,
          onSaved: (e) {
            _entries[e.dateIso] = e;
            Storage.saveEntries(_entries);
            setState(() {});
          },
        ),
      ),
    );
  }

  void _openDetail(Entry e) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => EntryDetailScreen(
          entry: e,
          onDeleted: () {
            _entries.remove(e.dateIso);
            Storage.saveEntries(_entries);
            setState(() {});
          },
          onUpdated: (u) {
            _entries[u.dateIso] = u;
            Storage.saveEntries(_entries);
            setState(() {});
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final quote = (quotes..shuffle()).first;
    return Scaffold(
      appBar: AppBar(
        title: Text('Memory Vault'),
        actions: [
          IconButton(onPressed: widget.onLogout, icon: Icon(Icons.lock)),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Text('Quote of the day — "$quote"',
                style: TextStyle(fontStyle: FontStyle.italic)),
          ),
          TableCalendar(
            firstDay: DateTime.utc(2000, 1, 1),
            lastDay: DateTime.utc(2100, 12, 31),
            focusedDay: _focused,
            selectedDayPredicate: (d) => _dateIso(d) == _dateIso(_selected ?? _focused),
            onDaySelected: (selected, focused) {
              setState(() {
                _selected = selected;
                _focused = focused;
              });
              final entries = _entriesForDay(selected);
              if (entries.isNotEmpty) {
                _openDetail(entries.first);
              } else {
                _openAdd(selected);
              }
            },
            calendarBuilders: CalendarBuilders(
              markerBuilder: (context, date, events) {
                final e = _entries[_dateIso(date)];
                if (e == null) return SizedBox.shrink();
                return Positioned(
                  bottom: 1,
                  child: Container(
                    width: 22,
                    height: 6,
                    decoration: BoxDecoration(
                      color: _colorForMood(e.mood),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                );
              },
            ),
          ),
          SizedBox(height: 8),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12.0),
              child: ListView(
                children: _entries.values
                    .toList()
                    .cast<Entry>()
                    .reversed
                    .map((e) => ListTile(
                          leading: Text(e.mood, style: TextStyle(fontSize: 24)),
                          title: Text(
                            DateFormat.yMMMd().format(DateTime.parse(e.dateIso)),
                          ),
                          subtitle: Text(
                            e.text.length > 80 ? e.text.substring(0, 80) + '...' : e.text,
                          ),
                          onTap: () => _openDetail(e),
                        ))
                    .toList(),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openAdd(DateTime.now()),
        child: Icon(Icons.add),
      ),
    );
  }
}
