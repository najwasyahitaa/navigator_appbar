import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HalamanTugas extends StatefulWidget {
  const HalamanTugas({super.key});

  @override
  State<HalamanTugas> createState() => _HalamanTugasState();
}

class _HalamanTugasState extends State<HalamanTugas> {
  final TextEditingController _judulController = TextEditingController();
  final TextEditingController _mataKuliahController = TextEditingController();
  final TextEditingController _deskripsiController = TextEditingController();
  final TextEditingController _dosenController = TextEditingController();
  
  final List<String> _prioritasList = ['Rendah', 'Sedang', 'Tinggi', 'Urgent'];
  String? _selectedPrioritas;
  String _statusTugas = 'Belum Dikerjakan';
  DateTime? _deadline;

  List<Map<String, dynamic>> _items = [];
  static const String _prefsKey = 'tugas_data';
  int? _editingIndex;

  @override
  void initState() {
    super.initState();
    _loadSaved();
  }

  @override
  void dispose() {
    _judulController.dispose();
    _mataKuliahController.dispose();
    _deskripsiController.dispose();
    _dosenController.dispose();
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

  Future<void> _pickDeadline() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _deadline ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        _deadline = picked;
      });
    }
  }

  void _addOrUpdateItem() {
    final judul = _judulController.text.trim();
    final mataKuliah = _mataKuliahController.text.trim();
    final deskripsi = _deskripsiController.text.trim();
    final dosen = _dosenController.text.trim();

    if (judul.isEmpty || mataKuliah.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Judul dan Mata Kuliah wajib diisi')),
      );
      return;
    }

    if (_editingIndex == null) {
      final item = {
        'judul': judul,
        'mataKuliah': mataKuliah,
        'deskripsi': deskripsi,
        'dosen': dosen,
        'prioritas': _selectedPrioritas ?? '-',
        'status': _statusTugas,
        'deadline': _deadline?.toIso8601String(),
        'createdAt': DateTime.now().toIso8601String(),
      };

      setState(() {
        _items.insert(0, item);
      });

      _saveAll();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tugas berhasil ditambahkan')),
      );
    } else {
      final index = _editingIndex!;
      final oldCreatedAt = _items[index]['createdAt'] as String?;

      final updated = {
        'judul': judul,
        'mataKuliah': mataKuliah,
        'deskripsi': deskripsi,
        'dosen': dosen,
        'prioritas': _selectedPrioritas ?? '-',
        'status': _statusTugas,
        'deadline': _deadline?.toIso8601String(),
        'createdAt': oldCreatedAt ?? DateTime.now().toIso8601String(),
        'updatedAt': DateTime.now().toIso8601String(),
      };

      setState(() {
        _items[index] = updated;
        _editingIndex = null;
      });

      _saveAll();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tugas berhasil diperbarui')),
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
      const SnackBar(content: Text('Tugas dihapus')),
    );
  }

  void _startEdit(int index) {
    final item = _items[index];
    setState(() {
      _editingIndex = index;
      _judulController.text = item['judul'] ?? '';
      _mataKuliahController.text = item['mataKuliah'] ?? '';
      _deskripsiController.text = item['deskripsi'] ?? '';
      _dosenController.text = item['dosen'] ?? '';
      _selectedPrioritas = item['prioritas'] as String?;
      _statusTugas = (item['status'] as String?) ?? 'Belum Dikerjakan';
      if (item['deadline'] != null) {
        _deadline = DateTime.parse(item['deadline']);
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Mode edit: perbarui form lalu tekan Update')),
    );
  }

  void _clearForm() {
    _judulController.clear();
    _mataKuliahController.clear();
    _deskripsiController.clear();
    _dosenController.clear();
    setState(() {
      _selectedPrioritas = null;
      _statusTugas = 'Belum Dikerjakan';
      _deadline = null;
      _editingIndex = null;
    });
  }

  void _showDetail(Map<String, dynamic> item, int index) {
    String deadlineStr = '-';
    if (item['deadline'] != null) {
      final dt = DateTime.parse(item['deadline']);
      deadlineStr = '${dt.day}/${dt.month}/${dt.year}';
    }

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Detail Tugas'),
        content: SingleChildScrollView(
          child: Text(
            'Judul: ${item['judul'] ?? '-'}\n'
            'Mata Kuliah: ${item['mataKuliah'] ?? '-'}\n'
            'Dosen: ${item['dosen'] ?? '-'}\n'
            'Deskripsi: ${item['deskripsi'] ?? '-'}\n'
            'Prioritas: ${item['prioritas'] ?? '-'}\n'
            'Status: ${item['status'] ?? '-'}\n'
            'Deadline: $deadlineStr\n'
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

  Color _getPriorityColor(String? prioritas) {
    switch (prioritas) {
      case 'Urgent':
        return Colors.red;
      case 'Tinggi':
        return Colors.orange;
      case 'Sedang':
        return Colors.blue;
      case 'Rendah':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Tugas Kuliah'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            TextField(
              controller: _judulController,
              decoration: const InputDecoration(labelText: 'Judul Tugas', border: OutlineInputBorder(), isDense: true, contentPadding: EdgeInsets.all(10)),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _mataKuliahController,
              decoration: const InputDecoration(labelText: 'Mata Kuliah', border: OutlineInputBorder(), isDense: true, contentPadding: EdgeInsets.all(10)),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _dosenController,
              decoration: const InputDecoration(labelText: 'Dosen', border: OutlineInputBorder(), isDense: true, contentPadding: EdgeInsets.all(10)),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _deskripsiController,
              maxLines: 2,
              decoration: const InputDecoration(labelText: 'Deskripsi', border: OutlineInputBorder(), isDense: true, contentPadding: EdgeInsets.all(10)),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    isExpanded: true,
                    hint: const Text('Prioritas'),
                    decoration: const InputDecoration(labelText: 'Prioritas', border: OutlineInputBorder(), isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8)),
                    value: _selectedPrioritas,
                    items: _prioritasList.map((p) => DropdownMenuItem(value: p, child: Text(p))).toList(),
                    onChanged: (v) => setState(() => _selectedPrioritas = v),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickDeadline,
                    icon: const Icon(Icons.calendar_today, size: 16),
                    label: Text(_deadline == null ? 'Deadline' : '${_deadline!.day}/${_deadline!.month}/${_deadline!.year}', style: const TextStyle(fontSize: 12)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Text('Status:', style: TextStyle(fontSize: 12)),
                Radio<String>(value: 'Belum Dikerjakan', groupValue: _statusTugas, onChanged: (v) => setState(() => _statusTugas = v!), visualDensity: VisualDensity.compact),
                const Text('Belum', style: TextStyle(fontSize: 11)),
                Radio<String>(value: 'Sedang Dikerjakan', groupValue: _statusTugas, onChanged: (v) => setState(() => _statusTugas = v!), visualDensity: VisualDensity.compact),
                const Text('Proses', style: TextStyle(fontSize: 11)),
                Radio<String>(value: 'Selesai', groupValue: _statusTugas, onChanged: (v) => setState(() => _statusTugas = v!), visualDensity: VisualDensity.compact),
                const Text('Selesai', style: TextStyle(fontSize: 11)),
              ],
            ),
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
                  ? const Center(child: Text('Belum ada tugas'))
                  : ListView.builder(
                      itemCount: _items.length,
                      itemBuilder: (context, index) {
                        final item = _items[index];
                        String deadlineStr = '-';
                        if (item['deadline'] != null) {
                          final dt = DateTime.parse(item['deadline']);
                          deadlineStr = '${dt.day}/${dt.month}/${dt.year}';
                        }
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
                                width: 4,
                                decoration: BoxDecoration(
                                  color: _getPriorityColor(item['prioritas']),
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                              title: Text(item['judul'] ?? '-', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                              subtitle: Text('${item['mataKuliah'] ?? '-'} • Deadline: $deadlineStr\nStatus: ${item['status'] ?? '-'}', style: const TextStyle(fontSize: 11)),
                              trailing: Chip(
                                label: Text(item['prioritas'] ?? '-', style: const TextStyle(fontSize: 10)),
                                backgroundColor: _getPriorityColor(item['prioritas']).withOpacity(0.2),
                                padding: EdgeInsets.zero,
                              ),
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