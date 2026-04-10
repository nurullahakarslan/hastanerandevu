import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/appointment_provider.dart';
import '../../widgets/step_layout.dart';

class Step2Screen extends StatefulWidget {
  final VoidCallback onNext;
  final VoidCallback onBack;
  const Step2Screen({super.key, required this.onNext, required this.onBack});

  @override
  _Step2ScreenState createState() => _Step2ScreenState();
}

class _Step2ScreenState extends State<Step2Screen> {
  final _formKey = GlobalKey<FormState>();

  String? _sigortaTuru;
  final _sigortaFirmaCtrl = TextEditingController();
  bool _alerjiVarMi = false;
  final _alerjiAciklamaCtrl = TextEditingController();
  
  // Extra fields just to meet text description
  List<String> _kronikHastaliklar = [];
  final List<String> _hastalikOptions = ['Diyabet', 'Tansiyon', 'Astım', 'Kalp'];
  
  final _ilacCtrl = TextEditingController();
  List<String> _ilaclar = [];

  @override
  void initState() {
    super.initState();
    final provider = context.read<AppointmentProvider>();
    final data = provider.data;

    _sigortaTuru = data.sigortaTuru;
    _sigortaFirmaCtrl.text = data.sigortaFirma ?? '';
    _alerjiVarMi = data.alerjiVarMi;
    _alerjiAciklamaCtrl.text = data.alerjiAciklama ?? '';
    _kronikHastaliklar = List.from(data.kronikHastaliklar);
    _ilaclar = List.from(data.ilaclar);
  }

  void _saveDataAndNext() {
    if (_formKey.currentState!.validate()) {
      final provider = context.read<AppointmentProvider>();
      final data = provider.data;
      data.sigortaTuru = _sigortaTuru;
      data.sigortaFirma = _sigortaTuru == 'Özel' ? _sigortaFirmaCtrl.text : null;
      data.alerjiVarMi = _alerjiVarMi;
      data.alerjiAciklama = _alerjiVarMi ? _alerjiAciklamaCtrl.text : null;
      data.kronikHastaliklar = _kronikHastaliklar;
      data.ilaclar = _ilaclar;
      provider.updateData(data);
      widget.onNext();
    }
  }

  @override
  Widget build(BuildContext context) {
    return StepLayout(
      onNext: _saveDataAndNext,
      onBack: widget.onBack,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DropdownButtonFormField<String>(
              key: const ValueKey('dropdown_sigorta'),
              initialValue: _sigortaTuru,
              decoration: const InputDecoration(labelText: 'Sigorta Türü'),
              items: ['SGK', 'Özel', 'Yok'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (v) {
                setState(() {
                  _sigortaTuru = v;
                  if (v != 'Özel') _sigortaFirmaCtrl.clear();
                });
              },
              validator: (v) => v == null ? 'Sigorta türü seçiniz' : null,
            ),
            const SizedBox(height: 10),
            
            if (_sigortaTuru == 'Özel')
              TextFormField(
                key: const ValueKey('input_sigorta_firma'),
                controller: _sigortaFirmaCtrl,
                decoration: const InputDecoration(labelText: 'Sigorta Firması'),
                validator: (v) => (v == null || v.isEmpty) ? 'Zorunlu alan' : null,
              ),
              
            const SizedBox(height: 20),
            const Text('Kronik Hastalıklar:', style: TextStyle(fontWeight: FontWeight.bold)),
            Wrap(
              spacing: 8,
              children: _hastalikOptions.map((hastalik) {
                return FilterChip(
                  label: Text(hastalik),
                  selected: _kronikHastaliklar.contains(hastalik),
                  onSelected: (selected) {
                    setState(() {
                      if (selected) {
                        _kronikHastaliklar.add(hastalik);
                      } else {
                        _kronikHastaliklar.remove(hastalik);
                      }
                    });
                  },
                );
              }).toList(),
            ),
            
            const SizedBox(height: 20),
            const Text('Kullanılan İlaçlar:', style: TextStyle(fontWeight: FontWeight.bold)),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _ilacCtrl,
                    decoration: const InputDecoration(labelText: 'İlaç Ekle'),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: () {
                    if (_ilacCtrl.text.isNotEmpty) {
                      setState(() {
                        _ilaclar.add(_ilacCtrl.text);
                        _ilacCtrl.clear();
                      });
                    }
                  },
                )
              ],
            ),
            if (_ilaclar.isNotEmpty)
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _ilaclar.length,
                itemBuilder: (context, index) {
                  return ListTile(
                    title: Text(_ilaclar[index]),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () {
                        setState(() {
                          _ilaclar.removeAt(index);
                        });
                      },
                    ),
                  );
                },
              ),

            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Alerjiniz var mı?', style: TextStyle(fontWeight: FontWeight.bold)),
                Switch(
                  key: const ValueKey('switch_alerji'),
                  value: _alerjiVarMi,
                  onChanged: (v) {
                    setState(() {
                      _alerjiVarMi = v;
                      if (!v) _alerjiAciklamaCtrl.clear();
                    });
                  },
                ),
              ],
            ),
            
            if (_alerjiVarMi)
              TextFormField(
                key: const ValueKey('input_alerji_aciklama'),
                controller: _alerjiAciklamaCtrl,
                decoration: const InputDecoration(labelText: 'Alerji Açıklaması'),
                validator: (v) => (v == null || v.isEmpty) ? 'Lütfen alerjinizi açıklayın' : null,
              ),
          ],
        ),
      ),
    );
  }
}
