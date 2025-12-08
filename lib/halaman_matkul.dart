import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HalamanMatkul extends StatefulWidget {
  const HalamanMatkul({super.key});

  @override
  State<HalamanMatkul> createState() => _HalamanMatkulState();
}

class _HalamanMatkulState extends State<HalamanMatkul> {
  final TextEditingController _kodeMkController = TextEditingController();
  final TextEditingController _namaMkController = TextEditingController();
  final TextEditingController _dosenController = TextEditingController();
  final TextEditingController _sksController = TextEditingController();
  final TextEditingController _ruangController = TextEditingController();
  
  final List<String> _hariList = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu'];
  final List<String> _semesterList = ['1', '2', '3', '4', '5', '6', '7', '8'];
  String? _selectedHari;
  String? _selectedSemester;

  List<Map<String, dynamic>> _items = [];
  static const String _prefsKey = 'matkul_data';
  int? _editingIndex;

  @override
  void initState() {
    super.initState();
    _loadSaved();
  }

  @override
  void dispose() {
    _kodeMkController.dispose();
    _namaMkController.dispose();
    _dosenController.dispose();
    _sksController.dispose();
    _ruangController.dispose();
    super.dispose();
  }

  Future<void> _loadSaved() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? raw = prefs.getStringList(_prefsKey);
    if (raw != null) {
      setState(() {
        _items = raw.map((s) => jsonDecode(s) as Map<String, dynamic>).toList();
      });
    }
  }

  Future<void> _saveAll() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> raw = _items.map((m) => jsonEncode(m)).toList();
    await prefs.setStringList(_prefsKey, raw);
  }

  void _addOrUpdateItem() {
    final kodeMk = _kodeMkController.text.trim();
    final namaMk = _namaMkController.text.trim();
    final dosen = _dosenController.text.trim();
    final sks = _sksController.text.trim();
    final ruang = _ruangController.text.trim();

    if (kodeMk.isEmpty || namaMk.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kode MK dan Nama MK wajib diisi')),
      );
      return;
    }

    if (_editingIndex == null) {
      final item = {
        'kodeMk': kodeMk,
        'namaMk': namaMk,
        'dosen': dosen,
        'sks': sks,
        'ruang': ruang,
        'hari': _selectedHari ?? '-',
        'semester': _selectedSemester ?? '-',
        'createdAt': DateTime.now().toIso8601String(),
      };

      setState(() {
        _items.insert(0, item);
      });

      _saveAll();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mata kuliah berhasil ditambahkan')),
      );
    } else {
      final index = _editingIndex!;
      final oldCreatedAt = _items[index]['createdAt'] as String?;

      final updated = {
        'kodeMk': kodeMk,
        'namaMk': namaMk,
        'dosen': dosen,
        'sks': sks,
        'ruang': ruang,
        'hari': _selectedHari ?? '-',
        'semester': _selectedSemester ?? '-',
        'createdAt': oldCreatedAt ?? DateTime.now().toIso8601String(),
        'updatedAt': DateTime.now().toIso8601String(),
      };

      setState(() {
        _items[index] = updated;
        _editingIndex = null;
      });

      _saveAll();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mata kuliah berhasil diperbarui')),
      );
    }

    _clearForm();
  }

  Future<void> _removeItem(int index) async {
    setState(() {
      _items.removeAt(index);
    });
    await _saveAll();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Mata kuliah dihapus')),
    );
  }

  void _startEdit(int index) {
    final item = _items[index];
    setState(() {
      _editingIndex = index;
      _kodeMkController.text = item['kodeMk'] ?? '';
      _namaMkController.text = item['namaMk'] ?? '';
      _dosenController.text = item['dosen'] ?? '';
      _sksController.text = item['sks'] ?? '';
      _ruangController.text = item['ruang'] ?? '';
      _selectedHari = item['hari'] as String?;
      _selectedSemester = item['semester'] as String?;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Mode edit: perbarui form lalu tekan Update')),
    );
  }

  void _clearForm() {
    _kodeMkController.clear();
    _namaMkController.clear();
    _dosenController.clear();
    _sksController.clear();
    _ruangController.clear();
    setState(() {
      _selectedHari = null;
      _selectedSemester = null;
      _editingIndex = null;
    });
  }

  void _showDetail(Map<String, dynamic> item, int index) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Detail Mata Kuliah'),
        content: SingleChildScrollView(
          child: Text(
            'Kode MK: ${item['kodeMk'] ?? '-'}\n'
            'Nama MK: ${item['namaMk'] ?? '-'}\n'
            'Dosen: ${item['dosen'] ?? '-'}\n'
            'SKS: ${item['sks'] ?? '-'}\n'
            'Ruang: ${item['ruang'] ?? '-'}\n'
            'Hari: ${item['hari'] ?? '-'}\n'
            'Semester: ${item['semester'] ?? '-'}\n'
            'Ditambahkan: ${item['createdAt'] ?? '-'}\n'
            'Diperbarui: ${item['updatedAt'] ?? '-'}',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _startEdit(index);
            },
            child: const Text('Edit'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _removeItem(index);
            },
            child: const Text('Hapus'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Mata Kuliah'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            TextField(
              controller: _kodeMkController,
              decoration: const InputDecoration(labelText: 'Kode MK', border: OutlineInputBorder(), isDense: true, contentPadding: EdgeInsets.all(10)),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _namaMkController,
              decoration: const InputDecoration(labelText: 'Nama Mata Kuliah', border: OutlineInputBorder(), isDense: true, contentPadding: EdgeInsets.all(10)),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _dosenController,
              decoration: const InputDecoration(labelText: 'Dosen Pengampu', border: OutlineInputBorder(), isDense: true, contentPadding: EdgeInsets.all(10)),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _sksController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'SKS', border: OutlineInputBorder(), isDense: true, contentPadding: EdgeInsets.all(10)),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _ruangController,
                    decoration: const InputDecoration(labelText: 'Ruang', border: OutlineInputBorder(), isDense: true, contentPadding: EdgeInsets.all(10)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    isExpanded: true,
                    hint: const Text('Hari'),
                    decoration: const InputDecoration(labelText: 'Hari', border: OutlineInputBorder(), isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8)),
                    value: _selectedHari,
                    items: _hariList.map((h) => DropdownMenuItem(value: h, child: Text(h))).toList(),
                    onChanged: (v) => setState(() => _selectedHari = v),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    isExpanded: true,
                    hint: const Text('Semester'),
                    decoration: const InputDecoration(labelText: 'Semester', border: OutlineInputBorder(), isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8)),
                    value: _selectedSemester,
                    items: _semesterList.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                    onChanged: (v) => setState(() => _selectedSemester = v),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (_editingIndex != null)
                  TextButton(onPressed: _clearForm, child: const Text('Batal', style: TextStyle(fontSize: 12))),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _addOrUpdateItem,
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10)),
                  child: Text(_editingIndex == null ? 'Tambah' : 'Update', style: const TextStyle(fontSize: 13)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Divider(),
            Expanded(
              child: _items.isEmpty
                  ? const Center(child: Text('Belum ada mata kuliah'))
                  : ListView.builder(
                      itemCount: _items.length,
                      itemBuilder: (context, index) {
                        final item = _items[index];
                        return Dismissible(
                          key: Key(item['createdAt'] ?? index.toString()),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            color: Colors.red,
                            child: const Icon(Icons.delete, color: Colors.white),
                          ),
                          onDismissed: (_) => _removeItem(index),
                          child: Card(
                            child: ListTile(
                              dense: true,
                              leading: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(color: Colors.deepPurple.shade50, borderRadius: BorderRadius.circular(8)),
                                child: const Icon(Icons.book, color: Colors.deepPurple, size: 24),
                              ),
                              title: Text('${item['kodeMk'] ?? '-'} - ${item['namaMk'] ?? '-'}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                              subtitle: Text('${item['dosen'] ?? '-'} • ${item['hari'] ?? '-'} • Ruang ${item['ruang'] ?? '-'}\nSKS: ${item['sks'] ?? '-'} • Semester ${item['semester'] ?? '-'}', style: const TextStyle(fontSize: 11)),
                              onTap: () => _showDetail(item, index),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}