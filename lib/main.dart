// lib/main.dart
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'utils/storage.dart';
import 'screens/home_screen.dart';
import 'screens/add_entry_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting();
  runApp(MemoryVaultApp());
}

class MemoryVaultApp extends StatefulWidget {
  @override
  _MemoryVaultAppState createState() => _MemoryVaultAppState();
}

class _MemoryVaultAppState extends State<MemoryVaultApp> {
  bool _locked = true;
  String? _pin;

  final _pinCtrl = TextEditingController();
  bool _isSettingPin = false;

  @override
  void initState() {
    super.initState();
    _initPin();
  }

  Future<void> _initPin() async {
    final p = await Storage.loadPin();
    setState(() {
      _pin = p;
      _locked = p != null; // if pin exists, locked; else show setup flow
      _isSettingPin = p == null;
    });
  }

  Future<void> _setPin(String newPin) async {
    await Storage.savePin(newPin);
    setState(() {
      _pin = newPin;
      _isSettingPin = false;
      _locked = false;
    });
  }

  Future<void> _unlock(String attempt) async {
    if (_pin == attempt) {
      setState(() => _locked = false);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Wrong PIN')));
    }
  }

  void _logout() {
    setState(() => _locked = true);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Memory Vault',
      theme: ThemeData(primarySwatch: Colors.green),
      home: _locked ? _buildLockScreen() : HomeScreen(onLogout: _logout),
    );
  }

  Widget _buildLockScreen() {
    return Scaffold(
      appBar: AppBar(title: Text('Memory Vault — Lock')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: _isSettingPin ? _buildSetPin() : _buildEnterPin(),
      ),
    );
  }

  Widget _buildSetPin() {
    return Column(
      children: [
        Text('Set a 4-digit PIN to lock your diary', style: TextStyle(fontSize: 18)),
        SizedBox(height: 12),
        TextField(
          controller: _pinCtrl,
          keyboardType: TextInputType.number,
          maxLength: 4,
          obscureText: true,
          decoration: InputDecoration(border: OutlineInputBorder(), hintText: 'Enter 4-digit pin'),
        ),
        SizedBox(height: 12),
        ElevatedButton(
          onPressed: () {
            final p = _pinCtrl.text.trim();
            if (p.length == 4) {
              _setPin(p);
            } else {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Enter 4 digits')));
            }
          },
          child: Text('Set PIN'),
        ),
        SizedBox(height: 12),
        Text('You can reset data from app storage if you forget the PIN.'),
      ],
    );
  }

  Widget _buildEnterPin() {
    return Column(
      children: [
        Text('Enter your PIN', style: TextStyle(fontSize: 18)),
        SizedBox(height: 12),
        TextField(
          controller: _pinCtrl,
          keyboardType: TextInputType.number,
          maxLength: 4,
          obscureText: true,
          decoration: InputDecoration(border: OutlineInputBorder(), hintText: 'PIN'),
        ),
        SizedBox(height: 12),
        ElevatedButton(
          onPressed: () => _unlock(_pinCtrl.text.trim()),
          child: Text('Unlock'),
        ),
        SizedBox(height: 12),
        TextButton(
          onPressed: () async {
            // Quick reset if they forgot PIN — clears app data
            final ok = await showDialog<bool>(
              context: context,
              builder: (c) => AlertDialog(
                title: Text('Reset app data?'),
                content: Text('This will delete all entries and PIN. Continue?'),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(c, false), child: Text('No')),
                  TextButton(onPressed: () => Navigator.pop(c, true), child: Text('Yes')),
                ],
              ),
            );
            if (ok == true) {
              await Storage.clearAll();
              setState(() {
                _pin = null;
                _isSettingPin = true;
              });
            }
          },
          child: Text('Forgot PIN? Reset app data'),
        ),
      ],
    );
  }
}
