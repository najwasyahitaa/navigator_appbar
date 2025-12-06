import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Halaman_Utama extends StatefulWidget {
  const Halaman_Utama({super.key});

  @override
  State<Halaman_Utama> createState() => _Halaman_UtamaState();
}

class _Halaman_UtamaState extends State<Halaman_Utama> {
  final TextEditingController _namaController = TextEditingController();
  final TextEditingController _alamatController = TextEditingController();
  final TextEditingController _npmController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _teleponController = TextEditingController();
  final List<String> _prodiList = ['Informatika', 'Mesin', 'Sipil', 'Arsitek'];
  final List<String> _kelasList = ['A', 'B', 'C', 'D', 'E'];
  String? _selectedKelas;
  String? _selectedProdi;
  String _jenisKelamin = 'Pria';

  List<Map<String, dynamic>> _items = [];
  static const String _prefsKey = 'submissions';
  int? _editingIndex;

  @override
  void initState() {
    super.initState();
    _loadSaved();
  }

  @override
  void dispose() {
    _namaController.dispose();
    _alamatController.dispose();
    _npmController.dispose();
    _emailController.dispose();
    _teleponController.dispose();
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
    final nama = _namaController.text.trim();
    final alamat = _alamatController.text.trim();
    final npm = _npmController.text.trim();
    final email = _emailController.text.trim();
    final telepon = _teleponController.text.trim();

    if (nama.isEmpty || npm.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nama dan NPM wajib diisi')),
      );
      return;
    }

    if (_editingIndex == null) {
      final item = {
        'nama': nama,
        'alamat': alamat,
        'npm': npm,
        'email': email,
        'telepon': telepon,
        'kelas': _selectedKelas ?? '-',
        'prodi': _selectedProdi ?? '-',
        'jk': _jenisKelamin,
        'createdAt': DateTime.now().toIso8601String(),
      };

      setState(() {
        _items.insert(0, item);
      });

      _saveAll();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data berhasil ditambahkan')),
      );
    } else {
      final index = _editingIndex!;
      final oldCreatedAt = _items[index]['createdAt'] as String?;

      final updated = {
        'nama': nama,
        'alamat': alamat,
        'npm': npm,
        'email': email,
        'telepon': telepon,
        'kelas': _selectedKelas ?? '-',
        'prodi': _selectedProdi ?? '-',
        'jk': _jenisKelamin,
        'createdAt': oldCreatedAt ?? DateTime.now().toIso8601String(),
        'updatedAt': DateTime.now().toIso8601String(),
      };

      setState(() {
        _items[index] = updated;
        _editingIndex = null;
      });

      _saveAll();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data berhasil diperbarui')),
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
      const SnackBar(content: Text('Data dihapus')),
    );
  }

  void _startEdit(int index) {
    final item = _items[index];
    setState(() {
      _editingIndex = index;
      _namaController.text = item['nama'] ?? '';
      _alamatController.text = item['alamat'] ?? '';
      _npmController.text = item['npm'] ?? '';
      _emailController.text = item['email'] ?? '';
      _teleponController.text = item['telepon'] ?? '';
      _selectedKelas = (item['kelas'] is String) ? item['kelas'] as String : null;
      _selectedProdi = (item['prodi'] is String) ? item['prodi'] as String : null;
      _jenisKelamin = (item['jk'] as String?) ?? 'Pria';
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Mode edit: perbarui form lalu tekan Update')),
    );
  }

  void _clearForm() {
    _namaController.clear();
    _alamatController.clear();
    _npmController.clear();
    _emailController.clear();
    _teleponController.clear();
    setState(() {
      _selectedKelas = null;
      _selectedProdi = null;
      _jenisKelamin = 'Pria';
      _editingIndex = null;
    });
  }

  void _showDetail(Map<String, dynamic> item, int index) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Detail'),
        content: Text(
          'Nama: ${item['nama'] ?? '-'}\n'
          'Alamat: ${item['alamat'] ?? '-'}\n'
          'NPM: ${item['npm'] ?? '-'}\n'
          'Email: ${item['email'] ?? '-'}\n'
          'No Telepon: ${item['telepon'] ?? '-'}\n'
          'Kelas: ${item['kelas'] ?? '-'}\n'
          'Prodi: ${item['prodi'] ?? '-'}\n'
          'Jenis Kelamin: ${item['jk'] ?? '-'}\n'
          'Waktu dibuat: ${item['createdAt'] ?? '-'}\n'
          'Waktu diperbarui: ${item['updatedAt'] ?? '-'}',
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
        title: const Text('Beranda'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            TextField(
              controller: _namaController,
              decoration: const InputDecoration(labelText: 'Nama', border: OutlineInputBorder(), isDense: true, contentPadding: EdgeInsets.all(10)),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _alamatController,
              decoration: const InputDecoration(labelText: 'Alamat', border: OutlineInputBorder(), isDense: true, contentPadding: EdgeInsets.all(10)),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _npmController,
              decoration: const InputDecoration(labelText: 'NPM', border: OutlineInputBorder(), isDense: true, contentPadding: EdgeInsets.all(10)),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder(), isDense: true, contentPadding: EdgeInsets.all(10)),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _teleponController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'No Telepon', border: OutlineInputBorder(), isDense: true, contentPadding: EdgeInsets.all(10)),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              isExpanded: true,
              hint: const Text('Pilih Kelas'),
              decoration: const InputDecoration(labelText: 'Kelas', border: OutlineInputBorder(), isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8)),
              value: _selectedKelas,
              items: _kelasList.map((p) => DropdownMenuItem(value: p, child: Text(p))).toList(),
              onChanged: (v) => setState(() => _selectedKelas = v),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              isExpanded: true,
              hint: const Text('Pilih Prodi'),
              decoration: const InputDecoration(labelText: 'Prodi', border: OutlineInputBorder(), isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8)),
              value: _selectedProdi,
              items: _prodiList.map((p) => DropdownMenuItem(value: p, child: Text(p))).toList(),
              onChanged: (v) => setState(() => _selectedProdi = v),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Text('JK:', style: TextStyle(fontSize: 13)),
                Radio<String>(value: 'Pria', groupValue: _jenisKelamin, onChanged: (v) => setState(() => _jenisKelamin = v!), visualDensity: VisualDensity.compact),
                const Text('Pria', style: TextStyle(fontSize: 13)),
                Radio<String>(value: 'Perempuan', groupValue: _jenisKelamin, onChanged: (v) => setState(() => _jenisKelamin = v!), visualDensity: VisualDensity.compact),
                const Text('Perempuan', style: TextStyle(fontSize: 13)),
                const Spacer(),
                if (_editingIndex != null)
                  TextButton(onPressed: _clearForm, child: const Text('Batal', style: TextStyle(fontSize: 12))),
                ElevatedButton(
                  onPressed: _addOrUpdateItem,
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10)),
                  child: Text(_editingIndex == null ? 'Submit' : 'Update', style: const TextStyle(fontSize: 13)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Divider(),
            Expanded(
              child: _items.isEmpty
                  ? const Center(child: Text('Belum ada data'))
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
                              title: Text(item['nama'] ?? '-', style: const TextStyle(fontSize: 14)),
                              subtitle: Text('${item['npm'] ?? '-'} • ${item['prodi'] ?? '-'}\n${item['email'] ?? '-'}', style: const TextStyle(fontSize: 12)),
                              trailing: Text(item['kelas'] ?? '-', style: const TextStyle(fontSize: 12)),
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