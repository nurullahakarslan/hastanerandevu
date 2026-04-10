import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/appointment_provider.dart';
import '../../widgets/step_layout.dart';

class Step5Screen extends StatefulWidget {
  final VoidCallback onNext;
  final VoidCallback onBack;
  const Step5Screen({super.key, required this.onNext, required this.onBack});

  @override
  _Step5ScreenState createState() => _Step5ScreenState();
}

class _Step5ScreenState extends State<Step5Screen> {
  final _formKey = GlobalKey<FormState>();

  List<String> _ekTetkikler = [];
  int _refakatciSayisi = 0;
  String? _ulasimYardimi;
  bool _kvkkOnay = false;
  bool _acikRizaOnay = false;

  @override
  void initState() {
    super.initState();
    final provider = context.read<AppointmentProvider>();
    final data = provider.data;
    
    _ekTetkikler = List.from(data.ekTetkikler);
    _refakatciSayisi = data.refakatciSayisi;
    _ulasimYardimi = data.ulasimYardimi;
    _kvkkOnay = data.kvkkOnay;
    _acikRizaOnay = data.acikRizaOnay;
  }

  void _saveDataAndNext() {
    if (!_kvkkOnay) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('KVKK onaylanmalıdır')));
      return;
    }
    if (!_acikRizaOnay) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Açık Rıza onaylanmalıdır')));
      return;
    }

    if (_formKey.currentState!.validate()) {
      final provider = context.read<AppointmentProvider>();
      final data = provider.data;
      data.ekTetkikler = _ekTetkikler;
      data.refakatciSayisi = _refakatciSayisi;
      data.ulasimYardimi = _ulasimYardimi;
      data.kvkkOnay = _kvkkOnay;
      data.acikRizaOnay = _acikRizaOnay;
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
            const Text('Ek Tetkikler', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              children: [
                FilterChip(
                  key: const ValueKey('chip_kan_tahlili'),
                  label: const Text('Kan Tahlili'),
                  selected: _ekTetkikler.contains('Kan Tahlili'),
                  onSelected: (v) {
                    setState(() {
                      if (v) {
                        _ekTetkikler.add('Kan Tahlili');
                      } else {
                        _ekTetkikler.remove('Kan Tahlili');
                      }
                    });
                  },
                ),
                FilterChip(
                  key: const ValueKey('chip_mr'),
                  label: const Text('MR (Emar)'),
                  selected: _ekTetkikler.contains('MR'),
                  onSelected: (v) {
                    setState(() {
                      if (v) {
                        _ekTetkikler.add('MR');
                      } else {
                        _ekTetkikler.remove('MR');
                      }
                    });
                  },
                ),
                FilterChip(
                  key: const ValueKey('chip_rontgen'),
                  label: const Text('Röntgen'),
                  selected: _ekTetkikler.contains('Röntgen'),
                  onSelected: (v) {
                    setState(() {
                      if (v) {
                        _ekTetkikler.add('Röntgen');
                      } else {
                        _ekTetkikler.remove('Röntgen');
                      }
                    });
                  },
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Text('Refakatçi Sayısı (Max 3)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            Row(
              children: [
                IconButton(
                  key: const ValueKey('stepper_refakatci_minus'),
                  icon: const Icon(Icons.remove_circle_outline),
                  onPressed: _refakatciSayisi > 0 ? () => setState(() => _refakatciSayisi--) : null,
                ),
                Text('$_refakatciSayisi', style: const TextStyle(fontSize: 20)),
                IconButton(
                  key: const ValueKey('stepper_refakatci_plus'),
                  icon: const Icon(Icons.add_circle_outline),
                  onPressed: _refakatciSayisi < 3 ? () => setState(() => _refakatciSayisi++) : null,
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Text('Ulaşım Yardımı İstiyor Musunuz?', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            Row(
              children: [
                Radio<String>(
                  value: 'Evet',
                  groupValue: _ulasimYardimi,
                  onChanged: (v) => setState(() => _ulasimYardimi = v),
                ),
                const Text('Evet'),
                Radio<String>(
                  value: 'Hayır',
                  groupValue: _ulasimYardimi,
                  onChanged: (v) => setState(() => _ulasimYardimi = v),
                ),
                const Text('Hayır'),
              ],
            ),
            const SizedBox(height: 20),
            const Divider(),
            const SizedBox(height: 10),
            Row(
              children: [
                Checkbox(
                  key: const ValueKey('checkbox_kvkk'),
                  value: _kvkkOnay,
                  onChanged: (v) => setState(() => _kvkkOnay = v!),
                ),
                const Expanded(child: Text('KVKK Aydınlatma Metnini okudum ve onaylıyorum (Zorunlu)')),
              ],
            ),
            Row(
              children: [
                Checkbox(
                  key: const ValueKey('checkbox_acik_riza'),
                  value: _acikRizaOnay,
                  onChanged: (v) => setState(() => _acikRizaOnay = v!),
                ),
                const Expanded(child: Text('Sağlık verilerimin işlenmesine Açık Rıza veriyorum (Zorunlu)')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
