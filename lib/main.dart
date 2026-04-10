import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'models/mahasiswa.dart';
import 'models/prodi.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Hive.initFlutter();

  // Register Adapter dari file yang digenerate build_runner
  Hive.registerAdapter(MahasiswaAdapter());
  Hive.registerAdapter(ProdiAdapter());

  // Buka Box
  await Hive.openBox<Mahasiswa>('mahasiswaBox');
  await Hive.openBox<Prodi>('prodiBox');

  // Menambahkan Data Awal Prodi
  var prodiBox = Hive.box<Prodi>('prodiBox');
  if (prodiBox.isEmpty) {
    prodiBox.addAll([
      Prodi(namaProdi: "Informatika"),
      Prodi(namaProdi: "Biologi"),
      Prodi(namaProdi: "Fisika"),
    ]);
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Relasi Hive',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final Box<Mahasiswa> box = Hive.box<Mahasiswa>('mahasiswaBox');
  final Box<Prodi> prodiBox = Hive.box<Prodi>('prodiBox');

  final TextEditingController namaController = TextEditingController();
  final TextEditingController nimController = TextEditingController();
  
  int? selectedProdiId;
  int? editIndex;

  void saveData() {
    if (selectedProdiId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih prodi terlebih dahulu!')),
      );
      return;
    }

    final mahasiswa = Mahasiswa(
      nama: namaController.text,
      nim: nimController.text,
      prodiId: selectedProdiId!,
    );

    if (editIndex == null) {
      box.add(mahasiswa);
    } else {
      box.putAt(editIndex!, mahasiswa);
      editIndex = null;
    }
    
    clearForm();
  }

  void editData(int index) {
    final data = box.getAt(index)!;
    
    namaController.text = data.nama;
    nimController.text = data.nim;
    
    setState(() {
      selectedProdiId = data.prodiId;
      editIndex = index;
    });
  }

  void clearForm() {
    namaController.clear();
    nimController.clear();
    
    setState(() {
      selectedProdiId = null;
      editIndex = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Data Mahasiswa')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                TextField(
                  controller: namaController,
                  decoration: const InputDecoration(labelText: 'Nama'),
                ),
                TextField(
                  controller: nimController,
                  decoration: const InputDecoration(labelText: 'NIM'),
                ),
                const SizedBox(height: 10),
                
                DropdownButtonFormField<int>(
                  value: selectedProdiId, 
                  hint: const Text("Pilih Prodi"),
                  items: List.generate(prodiBox.length, (index) {
                    final prodi = prodiBox.getAt(index);
                    return DropdownMenuItem(
                      value: index,
                      child: Text(prodi!.namaProdi),
                    );
                  }),
                  onChanged: (value) {
                    setState(() {
                      selectedProdiId = value;
                    });
                  },
                ),
                const SizedBox(height: 20),
                
                ElevatedButton(
                  onPressed: saveData,
                  child: Text(editIndex == null ? 'Simpan' : 'Update Data'),
                ),
              ],
            ),
          ),
          
          const Divider(thickness: 2),

          Expanded(
            child: ValueListenableBuilder(
              valueListenable: box.listenable(),
              builder: (context, Box<Mahasiswa> box, _) {
                if (box.isEmpty) {
                  return const Center(child: Text('Belum ada data'));
                }

                return ListView.builder(
                  itemCount: box.length,
                  itemBuilder: (context, index) {
                    final data = box.getAt(index)!;
                    final prodi = prodiBox.getAt(data.prodiId);

                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      child: ListTile(
                        title: Text(data.nama, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text("NIM: ${data.nim} | ${prodi?.namaProdi ?? '-'}"),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue),
                              onPressed: () => editData(index),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => box.deleteAt(index),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}