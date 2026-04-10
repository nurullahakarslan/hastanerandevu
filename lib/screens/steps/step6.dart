import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import '../../providers/appointment_provider.dart';
import '../../widgets/step_layout.dart';

class Step6Screen extends StatefulWidget {
  final VoidCallback onBack;
  final Function(int) onEdit;
  const Step6Screen({super.key, required this.onBack, required this.onEdit});

  @override
  _Step6ScreenState createState() => _Step6ScreenState();
}

class _Step6ScreenState extends State<Step6Screen> {
  bool _isLoading = false;

  void _submitData() async {
    setState(() => _isLoading = true);
    // Simulate API Call
    await Future.delayed(const Duration(seconds: 2));
    
    // ignore: use_build_context_synchronously
    final provider = context.read<AppointmentProvider>();
    await provider.clearDraft();

    setState(() => _isLoading = false);

    final uuid = const Uuid().v4();

    // ignore: use_build_context_synchronously
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: const Text('Randevu Başarılı'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Randevunuz başarıyla oluşturuldu.'),
            const SizedBox(height: 10),
            Text('Takip Numaranız:\n$uuid', style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              // Reset wizard
              widget.onEdit(0);
            },
            child: const Text('Tamam'),
          )
        ],
      ),
    );
  }

  int _calculatePrice(context) {
    final data = Provider.of<AppointmentProvider>(context, listen: false).data;
    int total = 500; // Base muayene
    if (data.sigortaTuru == 'SGK') {
      total = 100;
    } else if (data.sigortaTuru == 'Özel') {
      total = 0;
    }
    
    if (data.ekTetkikler.contains('Kan Tahlili')) total += 150;
    if (data.ekTetkikler.contains('MR')) total += 400;
    if (data.ekTetkikler.contains('Röntgen')) total += 200;
    
    if (data.acilRandevu) total += 300;

    return total;
  }

  Widget _buildSummaryItem(String label, String value, int stepIndex) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
          ),
          Expanded(
            flex: 3,
            child: Text(value),
          ),
          IconButton(
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            icon: const Icon(Icons.edit, size: 16, color: Colors.blue),
            onPressed: () => widget.onEdit(stepIndex),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppointmentProvider>();
    final data = provider.data;
    final String dateStr = data.randevuTarihi != null ? DateFormat('dd.MM.yyyy').format(data.randevuTarihi!) : '-';

    return StepLayout(
      isLast: true,
      onBack: widget.onBack,
      onSubmit: _isLoading ? null : _submitData,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Randevu Özeti', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    children: [
                      _buildSummaryItem('Ad Soyad', '${data.ad} ${data.soyad}', 0),
                      _buildSummaryItem('TC', data.tc ?? '-', 0),
                      _buildSummaryItem('Bölüm/Doktor', '${data.bolum ?? '-'} / ${data.doktor ?? '-'}', 2),
                      _buildSummaryItem('Tarih/Saat', '$dateStr / ${data.randevuSaati ?? '-'}', 3),
                      _buildSummaryItem('Sigorta', data.sigortaTuru ?? '-', 1),
                      _buildSummaryItem('Ek Tetkikler', data.ekTetkikler.isEmpty ? 'Yok' : data.ekTetkikler.join(', '), 4),
                      const Divider(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Tahmini Toplam Tutar:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          Text('${_calculatePrice(context)} TL', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green)),
                        ],
                      )
                    ],
                  ),
                ),
              ),
            ],
          ),
          if (_isLoading)
            const CircularProgressIndicator(),
        ],
      ),
    );
  }
}
