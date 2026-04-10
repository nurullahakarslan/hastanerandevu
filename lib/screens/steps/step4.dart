import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/appointment_provider.dart';
import '../../widgets/step_layout.dart';

class Step4Screen extends StatefulWidget {
  final VoidCallback onNext;
  final VoidCallback onBack;
  const Step4Screen({super.key, required this.onNext, required this.onBack});

  @override
  _Step4ScreenState createState() => _Step4ScreenState();
}

class _Step4ScreenState extends State<Step4Screen> {
  final _formKey = GlobalKey<FormState>();

  DateTime? _randevuTarihi;
  String? _randevuSaati;
  bool _acilRandevu = false;
  final _notlarCtrl = TextEditingController();

  final List<String> _slots = [
    '09:00', '09:30', '10:00', '10:30', '11:00', '11:30',
    '13:00', '13:30', '14:00', '14:30', '15:00', '15:30', '16:00'
  ];

  final List<String> _bookedSlots = ['10:30', '14:00']; // Mock booked slots

  @override
  void initState() {
    super.initState();
    final provider = context.read<AppointmentProvider>();
    final data = provider.data;
    
    _randevuTarihi = data.randevuTarihi;
    _randevuSaati = data.randevuSaati;
    _acilRandevu = data.acilRandevu;
    _notlarCtrl.text = data.notlar ?? '';
  }

  void _saveDataAndNext() {
    if (_randevuTarihi == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Lütfen tarih seçiniz')));
      return;
    }
    if (_randevuSaati == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Lütfen saat seçiniz')));
      return;
    }
    
    if (_formKey.currentState!.validate()) {
      final provider = context.read<AppointmentProvider>();
      final data = provider.data;
      data.randevuTarihi = _randevuTarihi;
      data.randevuSaati = _randevuSaati;
      data.acilRandevu = _acilRandevu;
      data.notlar = _notlarCtrl.text;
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
            Row(
              children: [
                Expanded(
                  child: Text(
                    _randevuTarihi == null
                        ? 'Tarih Seçilmedi'
                        : 'Seçilen Tarih: ${DateFormat('dd.MM.yyyy').format(_randevuTarihi!)}',
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
                ElevatedButton(
                  key: const ValueKey('btn_tarih_sec'),
                  onPressed: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: _randevuTarihi ?? DateTime.now(),
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 30)),
                      selectableDayPredicate: (day) {
                        return day.weekday != DateTime.saturday && day.weekday != DateTime.sunday;
                      },
                    );
                    if (date != null) {
                      setState(() {
                        _randevuTarihi = date;
                        _randevuSaati = null; // Saati sıfırla
                      });
                    }
                  },
                  child: const Text('Tarih Seç'),
                ),
              ],
            ),
            const SizedBox(height: 20),
            if (_randevuTarihi != null) ...[
              const Text('Uygun Saatler:', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: _slots.map((saat) {
                  final isBooked = _bookedSlots.contains(saat);
                  final isSelected = _randevuSaati == saat;
                  
                  return InkWell(
                    key: ValueKey('slot_$saat'),
                    onTap: isBooked ? null : () {
                      setState(() {
                        _randevuSaati = saat;
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: isBooked ? Colors.grey[300] : (isSelected ? Colors.blue : Colors.white),
                        border: Border.all(color: isBooked ? Colors.grey : Colors.blue),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        saat,
                        style: TextStyle(
                          color: isBooked ? Colors.grey[600] : (isSelected ? Colors.white : Colors.black),
                          decoration: isBooked ? TextDecoration.lineThrough : null,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Acil Randevu', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red)),
                Switch(
                  key: const ValueKey('switch_acil'),
                  activeThumbColor: Colors.red,
                  value: _acilRandevu,
                  onChanged: (v) {
                    setState(() {
                      _acilRandevu = v;
                    });
                  },
                ),
              ],
            ),
            if (_acilRandevu)
              const Padding(
                padding: EdgeInsets.only(bottom: 10),
                child: Text('Acil randevular ek ücrete tabi olabilir.', style: TextStyle(color: Colors.red, fontSize: 12)),
              ),
            TextFormField(
              key: const ValueKey('input_notlar'),
              controller: _notlarCtrl,
              maxLength: 200,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Randevu Notları', border: OutlineInputBorder()),
            ),
          ],
        ),
      ),
    );
  }
}
