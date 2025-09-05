import 'package:flutter/material.dart';
import 'theme.dart';

void main() {
  runApp(const MediTrackApp());
}

class MediTrackApp extends StatelessWidget {
  const MediTrackApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MediTrack',
      themeMode: ThemeMode.system,
      theme: lightTheme,
      darkTheme: darkTheme,
      home: const HomeScreen(),
    );
  }
}

class Medication {
  final String id;
  String name;
  String dosage;
  TimeOfDay time;
  String frequency;
  bool isTaken;
  DateTime? takenAt;

  Medication({
    required this.id,
    required this.name,
    required this.dosage,
    required this.time,
    required this.frequency,
    this.isTaken = false,
    this.takenAt,
  });

  String get formattedTime {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<Medication> _medications = [];
  final List<Medication> _takenMeds = [];

  void _addMedication(String name, String dosage, TimeOfDay time, String frequency) {
    setState(() {
      _medications.add(
        Medication(
          id: DateTime.now().toString(),
          name: name,
          dosage: dosage,
          time: time,
          frequency: frequency,
        ),
      );
    });
  }

  void _markAsTaken(Medication med) {
    setState(() {
      med.isTaken = true;
      med.takenAt = DateTime.now();
      _medications.remove(med);
      _takenMeds.add(med);
    });
  }

  void _undoTaken(Medication med) {
    setState(() {
      med.isTaken = false;
      med.takenAt = null;
      _takenMeds.remove(med);
      _medications.add(med);
    });
  }

  void _deleteMedication(Medication med) {
    setState(() {
      _medications.remove(med);
      _takenMeds.remove(med);
    });
  }

  void _editMedication(Medication med) {
    final nameController = TextEditingController(text: med.name);
    final dosageController = TextEditingController(text: med.dosage);
    String selectedFrequency = med.frequency;
    TimeOfDay selectedTime = med.time;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialog) => AlertDialog(
          title: const Text('Editar Medicamento'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Nome'),
                ),
                TextField(
                  controller: dosageController,
                  decoration: const InputDecoration(labelText: 'Dosagem'),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Horário'),
                  subtitle: Text('${selectedTime.hour.toString().padLeft(2, '0')}:${selectedTime.minute.toString().padLeft(2, '0')}'),
                  trailing: const Icon(Icons.access_time),
                  onTap: () async {
                    final picked = await showTimePicker(
                      context: context,
                      initialTime: selectedTime,
                    );
                    if (picked != null) {
                      setStateDialog(() {
                        selectedTime = picked;
                      });
                    }
                  },
                ),
                DropdownButtonFormField<String>(
                  value: selectedFrequency,
                  items: ['Diariamente', 'Semanalmente', 'Mensalmente']
                      .map((f) => DropdownMenuItem(value: f, child: Text(f)))
                      .toList(),
                  onChanged: (value) {
                    setStateDialog(() {
                      selectedFrequency = value!;
                    });
                  },
                  decoration: const InputDecoration(labelText: 'Frequência'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  med.name = nameController.text;
                  med.dosage = dosageController.text;
                  med.time = selectedTime;
                  med.frequency = selectedFrequency;
                });
                Navigator.pop(context);
              },
              child: const Text('Salvar'),
            ),
          ],
        ),
      ),
    );
  }

  void _navigateToAddScreen(BuildContext context) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddMedicationScreen(),
      ),
    );

    if (result != null) {
      _addMedication(result['name'], result['dosage'], result['time'], result['frequency']);
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('MediTrack - Seus Remédios'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'A Tomar', icon: Icon(Icons.access_time)),
              Tab(text: 'Tomados', icon: Icon(Icons.check_circle)),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _medications.isEmpty
                ? const Center(
                    child: Text(
                      'Nenhum medicamento pendente.\nClique no + para adicionar.',
                      textAlign: TextAlign.center,
                    ),
                  )
                : ListView.builder(
                    itemCount: _medications.length,
                    itemBuilder: (context, index) {
                      final med = _medications[index];
                      return Dismissible(
                        key: Key(med.id),
                        background: Container(color: Colors.green),
                        direction: DismissDirection.endToStart,
                        confirmDismiss: (direction) async {
                          return await showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text('Confirmar'),
                              content: Text('Marcar ${med.name} como tomado?'),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context, false),
                                  child: const Text('Cancelar'),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.pop(context, true),
                                  child: const Text('Confirmar'),
                                ),
                              ],
                            ),
                          );
                        },
                        onDismissed: (direction) => _markAsTaken(med),
                        child: Card(
                          child: ListTile(
                            leading: const Icon(Icons.medical_services, color: Colors.red),
                            title: Text(med.name, style: Theme.of(context).textTheme.titleLarge),
                            subtitle: Text('${med.dosage} - ${med.formattedTime}'),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit, color: Colors.orange),
                                  onPressed: () => _editMedication(med),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.red),
                                  onPressed: () => _deleteMedication(med),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.check, color: Colors.green),
                                  onPressed: () => _markAsTaken(med),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
            _takenMeds.isEmpty
                ? const Center(
                    child: Text(
                      'Nenhum medicamento tomado ainda.',
                      textAlign: TextAlign.center,
                    ),
                  )
                : ListView.builder(
                    itemCount: _takenMeds.length,
                    itemBuilder: (context, index) {
                      final med = _takenMeds[index];
                      return Card(
                        color: Colors.green[50],
                        child: ListTile(
                          leading: const Icon(Icons.check_circle, color: Colors.green),
                          title: Text(med.name, style: Theme.of(context).textTheme.titleLarge),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('${med.dosage} - ${med.formattedTime}'),
                              if (med.takenAt != null)
                                Text(
                                  'Tomado em: ${med.takenAt!.toLocal().toString().split('.')[0]}',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                            ],
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit, color: Colors.orange),
                                onPressed: () => _editMedication(med),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () => _deleteMedication(med),
                              ),
                              IconButton(
                                icon: const Icon(Icons.undo, color: Colors.blue),
                                onPressed: () => _undoTaken(med),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => _navigateToAddScreen(context),
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}

class AddMedicationScreen extends StatefulWidget {
  const AddMedicationScreen({super.key});

  @override
  State<AddMedicationScreen> createState() => _AddMedicationScreenState();
}

class _AddMedicationScreenState extends State<AddMedicationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _dosageController = TextEditingController();
  TimeOfDay _selectedTime = TimeOfDay.now();
  String _selectedFrequency = 'Diariamente';

  Future<void> _selectTime() async {
    final pickedTime = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (pickedTime != null) {
      setState(() {
        _selectedTime = pickedTime;
      });
    }
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      Navigator.pop(context, {
        'name': _nameController.text,
        'dosage': _dosageController.text,
        'time': _selectedTime,
        'frequency': _selectedFrequency,
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _dosageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Adicionar Medicamento'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Nome do remédio'),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Digite o nome do remédio' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _dosageController,
                decoration: const InputDecoration(labelText: 'Dosagem (ex: 500mg)'),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Digite a dosagem' : null,
              ),
              const SizedBox(height: 16),
              ListTile(
                title: const Text('Horário'),
                subtitle: Text(
                  '${_selectedTime.hour.toString().padLeft(2, '0')}:${_selectedTime.minute.toString().padLeft(2, '0')}',
                ),
                trailing: const Icon(Icons.access_time),
                onTap: _selectTime,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedFrequency,
                items: ['Diariamente', 'Semanalmente', 'Mensalmente']
                    .map((freq) => DropdownMenuItem(value: freq, child: Text(freq)))
                    .toList(),
                onChanged: (value) => setState(() {
                  _selectedFrequency = value!;
                }),
                decoration: const InputDecoration(labelText: 'Frequência'),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _submitForm,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                ),
                child: const Text('Salvar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
