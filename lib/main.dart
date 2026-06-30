import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Hive.initFlutter();
  
  await Hive.openBox('mahasiswaBox');
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'CRUD Hive Mahasiswa',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const MahasiswaPage(),
    );
  }
}

class MahasiswaPage extends StatefulWidget {
  const MahasiswaPage({super.key});

  @override
  State<MahasiswaPage> createState() => _MahasiswaPageState();
}

class _MahasiswaPageState extends State<MahasiswaPage> {
  final _mahasiswaBox = Hive.box('mahasiswaBox');

  List<Map<String, dynamic>> _mahasiswaList = [];

  final TextEditingController _nimController = TextEditingController();
  final TextEditingController _namaController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _refreshData();
  }

  
  void _refreshData() {
    final data = _mahasiswaBox.keys.map((key) {
      final item = _mahasiswaBox.get(key);
      return {"key": key, "nim": item["nim"], "nama": item["nama"]};
    }).toList();

    setState(() {
      _mahasiswaList = data.reversed.toList();
    });
  }

  Future<void> _createData(Map<String, dynamic> newItem) async {
    await _mahasiswaBox.add(newItem);
    _refreshData();
  }

  Future<void> _updateData(int itemKey, Map<String, dynamic> updatedItem) async {
    await _mahasiswaBox.put(itemKey, updatedItem);
    _refreshData();
  }

  Future<void> _deleteData(int itemKey) async {
    await _mahasiswaBox.delete(itemKey);
    _refreshData();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Data Mahasiswa berhasil dihapus!')),
    );
  }

 
  void _showForm(BuildContext context, int? itemKey) {
    if (itemKey != null) {
      final existingItem = _mahasiswaList.firstWhere((element) => element['key'] == itemKey);
      _nimController.text = existingItem['nim'];
      _namaController.text = existingItem['nama'];
    } else {
      _nimController.text = '';
      _namaController.text = '';
    }

    showModalBottomSheet(
      context: context,
      elevation: 5,
      isScrollControlled: true,
      builder: (_) => Container(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          top: 15, left: 15, right: 15,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            TextField(
              controller: _nimController,
              decoration: const InputDecoration(labelText: 'NIM', border: OutlineInputBorder()),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _namaController,
              decoration: const InputDecoration(labelText: 'Nama Mahasiswa', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                if (_nimController.text.isEmpty || _namaController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('NIM dan Nama tidak boleh kosong!')),
                  );
                  return;
                }

                if (itemKey == null) {
                  _createData({
                    "nim": _nimController.text,
                    "nama": _namaController.text
                  });
                } else {
                  _updateData(itemKey, {
                    "nim": _nimController.text,
                    "nama": _namaController.text
                  });
                }

                _nimController.clear();
                _namaController.clear();
                Navigator.of(context).pop();
              },
              child: Text(itemKey == null ? 'Tambah Data' : 'Update Data'),
            ),
            const SizedBox(height: 15),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Data Mahasiswa (Hive)'),
        backgroundColor: Colors.blueAccent,
      ),
      body: _mahasiswaList.isEmpty
          ? const Center(
              child: Text('Belum ada data mahasiswa.', style: TextStyle(fontSize: 18)))
          : ListView.builder(
              itemCount: _mahasiswaList.length,
              itemBuilder: (_, index) {
                final currentItem = _mahasiswaList[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  elevation: 3,
                  child: ListTile(
                    leading: const CircleAvatar(child: Icon(Icons.person)),
                    title: Text(currentItem['nama'], style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('NIM: ${currentItem['nim']}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.orange),
                          onPressed: () => _showForm(context, currentItem['key']),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _deleteData(currentItem['key']),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showForm(context, null),
        child: const Icon(Icons.add),
      ),
    );
  }
}