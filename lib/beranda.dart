import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'halaman_matkul.dart';
import 'halaman_tugas.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    const ProfilMahasiswa(),
    const HalamanMatkul(),
    const HalamanTugas(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.person), label: 'Profil'),
          NavigationDestination(icon: Icon(Icons.book), label: 'Mata Kuliah'),
          NavigationDestination(icon: Icon(Icons.assignment), label: 'Tugas'),
        ],
      ),
    );
  }
}

class ProfilMahasiswa extends StatefulWidget {
  const ProfilMahasiswa({super.key});

  @override
  State<ProfilMahasiswa> createState() => _ProfilMahasiswaState();
}

class _ProfilMahasiswaState extends State<ProfilMahasiswa> {
  final TextEditingController _namaController = TextEditingController();
  final TextEditingController _alamatController = TextEditingController();
  final TextEditingController _npmController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _teleponController = TextEditingController();
  final List<String> _prodiList = ['Informatika', 'Sistem Informasi', 'Teknik Elektro', 'Manajemen', 'Akuntansi'];
  final List<String> _semesterList = ['1', '2', '3', '4', '5', '6', '7', '8'];
  String? _selectedSemester;
  String? _selectedProdi;
  String _jenisKelamin = 'Laki-laki';

  List<Map<String, dynamic>> _items = [];
  static const String _prefsKey = 'mahasiswa_data';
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
        'semester': _selectedSemester ?? '-',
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
        'semester': _selectedSemester ?? '-',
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
      _selectedSemester = (item['semester'] is String) ? item['semester'] as String : null;
      _selectedProdi = (item['prodi'] is String) ? item['prodi'] as String : null;
      _jenisKelamin = (item['jk'] as String?) ?? 'Laki-laki';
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
      _selectedSemester = null;
      _selectedProdi = null;
      _jenisKelamin = 'Laki-laki';
      _editingIndex = null;
    });
  }

  void _showDetail(Map<String, dynamic> item, int index) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Detail Mahasiswa'),
        content: Text(
          'Nama: ${item['nama'] ?? '-'}\n'
          'NPM: ${item['npm'] ?? '-'}\n'
          'Program Studi: ${item['prodi'] ?? '-'}\n'
          'Semester: ${item['semester'] ?? '-'}\n'
          'Jenis Kelamin: ${item['jk'] ?? '-'}\n'
          'Email: ${item['email'] ?? '-'}\n'
          'No Telepon: ${item['telepon'] ?? '-'}\n'
          'Alamat: ${item['alamat'] ?? '-'}\n'
          'Dibuat: ${item['createdAt'] ?? '-'}\n'
          'Diperbarui: ${item['updatedAt'] ?? '-'}',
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
        title: const Text('Profil Mahasiswa'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            TextField(
              controller: _namaController,
              decoration: const InputDecoration(labelText: 'Nama Lengkap', border: OutlineInputBorder(), isDense: true, contentPadding: EdgeInsets.all(10)),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _npmController,
              decoration: const InputDecoration(labelText: 'NPM', border: OutlineInputBorder(), isDense: true, contentPadding: EdgeInsets.all(10)),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    isExpanded: true,
                    hint: const Text('Program Studi'),
                    decoration: const InputDecoration(labelText: 'Prodi', border: OutlineInputBorder(), isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8)),
                    value: _selectedProdi,
                    items: _prodiList.map((p) => DropdownMenuItem(value: p, child: Text(p))).toList(),
                    onChanged: (v) => setState(() => _selectedProdi = v),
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
            TextField(
              controller: _alamatController,
              decoration: const InputDecoration(labelText: 'Alamat', border: OutlineInputBorder(), isDense: true, contentPadding: EdgeInsets.all(10)),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Text('Jenis Kelamin:', style: TextStyle(fontSize: 13)),
                Radio<String>(value: 'Laki-laki', groupValue: _jenisKelamin, onChanged: (v) => setState(() => _jenisKelamin = v!), visualDensity: VisualDensity.compact),
                const Text('L', style: TextStyle(fontSize: 13)),
                Radio<String>(value: 'Perempuan', groupValue: _jenisKelamin, onChanged: (v) => setState(() => _jenisKelamin = v!), visualDensity: VisualDensity.compact),
                const Text('P', style: TextStyle(fontSize: 13)),
                const Spacer(),
                if (_editingIndex != null)
                  TextButton(onPressed: _clearForm, child: const Text('Batal', style: TextStyle(fontSize: 12))),
                ElevatedButton(
                  onPressed: _addOrUpdateItem,
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10)),
                  child: Text(_editingIndex == null ? 'Simpan' : 'Update', style: const TextStyle(fontSize: 13)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Divider(),
            Expanded(
              child: _items.isEmpty
                  ? const Center(child: Text('Belum ada data mahasiswa'))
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
                              leading: CircleAvatar(
                                backgroundColor: Colors.deepPurple,
                                child: Text(item['npm']?.substring(0, 2) ?? '?', style: const TextStyle(color: Colors.white, fontSize: 12)),
                              ),
                              title: Text(item['nama'] ?? '-', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                              subtitle: Text('${item['npm'] ?? '-'} • ${item['prodi'] ?? '-'} • Sem ${item['semester'] ?? '-'}', style: const TextStyle(fontSize: 12)),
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