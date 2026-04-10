import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/appointment_provider.dart';
import '../../widgets/step_layout.dart';

class Step3Screen extends StatefulWidget {
  final VoidCallback onNext;
  final VoidCallback onBack;
  const Step3Screen({super.key, required this.onNext, required this.onBack});

  @override
  _Step3ScreenState createState() => _Step3ScreenState();
}

class _Step3ScreenState extends State<Step3Screen> {
  final _formKey = GlobalKey<FormState>();

  String? _sehir;
  String? _hastane;
  String? _bolum;
  String? _doktor;

  final Map<String, Map<String, List<String>>> _mockData = {
    'İstanbul': {
      'Medicana İstanbul': ['Kardiyoloji', 'Nöroloji'],
      'Acıbadem Kadıköy': ['Ortopedi', 'Göz'],
    },
    'Ankara': {
      'Memorial Ankara': ['Kardiyoloji', 'Dermatoloji'],
    }
  };

  final List<Map<String, dynamic>> _allDoctors = [
    {'name': 'Dr. Ali Yılmaz', 'bolum': 'Kardiyoloji', 'puan': '4.8', 'uzmanlik': 'Uzman Doktor'},
    {'name': 'Dr. Ayşe Kaya', 'bolum': 'Nöroloji', 'puan': '4.9', 'uzmanlik': 'Doçent'},
    {'name': 'Dr. Mehmet Demir', 'bolum': 'Ortopedi', 'puan': '4.5', 'uzmanlik': 'Operatör'},
    {'name': 'Dr. Fatma Çelik', 'bolum': 'Göz', 'puan': '4.7', 'uzmanlik': 'Uzman Doktor'},
    {'name': 'Dr. Can Kurt', 'bolum': 'Dermatoloji', 'puan': '4.6', 'uzmanlik': 'Uzman Doktor'},
  ];

  @override
  void initState() {
    super.initState();
    final provider = context.read<AppointmentProvider>();
    final data = provider.data;
    
    _sehir = data.sehir;
    _hastane = data.hastane;
    _bolum = data.bolum;
    _doktor = data.doktor;
    
    // validate if they still match cascading
    if (_sehir != null && !_mockData.containsKey(_sehir)) { _sehir = null; _hastane = null; _bolum = null; _doktor = null; }
    if (_hastane != null && _sehir != null && !_mockData[_sehir]!.containsKey(_hastane)) { _hastane = null; _bolum = null; _doktor = null; }
    if (_bolum != null && _hastane != null && _sehir != null && !_mockData[_sehir]![_hastane]!.contains(_bolum)) { _bolum = null; _doktor = null; }
  }

  void _saveDataAndNext() {
    if (_formKey.currentState!.validate()) {
      if (_doktor == null) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Lütfen doktor seçiniz')));
        return;
      }
      final provider = context.read<AppointmentProvider>();
      final data = provider.data;
      data.sehir = _sehir;
      data.hastane = _hastane;
      data.bolum = _bolum;
      data.doktor = _doktor;
      provider.updateData(data);
      widget.onNext();
    }
  }

  @override
  Widget build(BuildContext context) {
    List<String> hastaneler = _sehir != null ? _mockData[_sehir]!.keys.toList() : [];
    List<String> bolumler = _hastane != null ? _mockData[_sehir]![_hastane]! : [];
    List<Map<String, dynamic>> availableDoctors = _allDoctors.where((d) => d['bolum'] == _bolum).toList();

    return StepLayout(
      onNext: _saveDataAndNext,
      onBack: widget.onBack,
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            DropdownButtonFormField<String>(
              key: const ValueKey('dropdown_sehir'),
              initialValue: _sehir,
              decoration: const InputDecoration(labelText: 'Şehir'),
              items: _mockData.keys.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (v) {
                setState(() {
                  _sehir = v;
                  _hastane = null;
                  _bolum = null;
                  _doktor = null;
                });
              },
              validator: (v) => v == null ? 'Lütfen şehir seçin' : null,
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              key: const ValueKey('dropdown_hastane'),
              initialValue: _hastane,
              decoration: const InputDecoration(labelText: 'Hastane'),
              items: hastaneler.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: _sehir == null ? null : (v) {
                setState(() {
                  _hastane = v;
                  _bolum = null;
                  _doktor = null;
                });
              },
              validator: (v) => v == null ? 'Lütfen hastane seçin' : null,
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              key: const ValueKey('dropdown_bolum'),
              initialValue: _bolum,
              decoration: const InputDecoration(labelText: 'Bölüm'),
              items: bolumler.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: _hastane == null ? null : (v) {
                setState(() {
                  _bolum = v;
                  _doktor = null; // reset doktor
                });
              },
              validator: (v) => v == null ? 'Lütfen bölüm seçin' : null,
            ),
            const SizedBox(height: 10),
            // The constraint requires this dropdown to be here
            DropdownButtonFormField<String>(
              key: const ValueKey('dropdown_doktor'),
              initialValue: _doktor,
              decoration: const InputDecoration(labelText: 'Doktor Seç (Hızlı)'),
              items: availableDoctors.map((e) => DropdownMenuItem(value: e['name'] as String, child: Text(e['name'] as String))).toList(),
              onChanged: _bolum == null ? null : (v) {
                setState(() {
                  _doktor = v;
                });
              },
              validator: (v) => v == null ? 'Lütfen doktor seçin' : null,
            ),
            const SizedBox(height: 20),
            if (availableDoctors.isNotEmpty) ...[
              const Align(
                alignment: Alignment.centerLeft,
                child: Text('Doktor Listesi', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ),
              const SizedBox(height: 10),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: availableDoctors.length,
                itemBuilder: (context, index) {
                  final doc = availableDoctors[index];
                  final isSelected = _doktor == doc['name'];
                  return Card(
                    color: isSelected ? Colors.blue[50] : null,
                    child: ListTile(
                      key: ValueKey('doktor_item_$index'),
                      leading: const CircleAvatar(child: Icon(Icons.person)),
                      title: Text(doc['name']),
                      subtitle: Text('${doc['uzmanlik']} - ⭐ ${doc['puan']}'),
                      trailing: isSelected ? const Icon(Icons.check, color: Colors.blue) : null,
                      onTap: () {
                        setState(() {
                          _doktor = doc['name'];
                        });
                      },
                    ),
                  );
                },
              ),
            ]
          ],
        ),
      ),
    );
  }
}
