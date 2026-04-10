import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import 'package:intl/intl.dart';
import '../../providers/appointment_provider.dart';
import '../../widgets/step_layout.dart';

class Step1Screen extends StatefulWidget {
  final VoidCallback onNext;
  const Step1Screen({super.key, required this.onNext});

  @override
  _Step1ScreenState createState() => _Step1ScreenState();
}

class _Step1ScreenState extends State<Step1Screen> {
  final _formKey = GlobalKey<FormState>();
  
  final _phoneFormatter = MaskTextInputFormatter(
    mask: '0(###) ### ## ##',
    filter: { "#": RegExp(r'[0-9]') },
    type: MaskAutoCompletionType.lazy,
  );

  final _adCtrl = TextEditingController();
  final _soyadCtrl = TextEditingController();
  final _tcCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _telefonCtrl = TextEditingController();
  final _dogumCtrl = TextEditingController();
  final _adresCtrl = TextEditingController();
  String? _cinsiyet;
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    final provider = context.read<AppointmentProvider>();
    final data = provider.data;
    _adCtrl.text = data.ad ?? '';
    _soyadCtrl.text = data.soyad ?? '';
    _tcCtrl.text = data.tc ?? '';
    _emailCtrl.text = data.email ?? '';
    if (data.telefon != null) {
      _phoneFormatter.formatEditUpdate(TextEditingValue.empty, TextEditingValue(text: data.telefon!));
      _telefonCtrl.text = _phoneFormatter.getMaskedText();
    }
    
    _cinsiyet = data.cinsiyet;
    _adresCtrl.text = data.adres ?? '';
    if (data.dogumTarihi != null) {
      _selectedDate = data.dogumTarihi;
      _dogumCtrl.text = DateFormat('dd.MM.yyyy').format(_selectedDate!);
    }
  }

  void _saveDataAndNext() {
    if (_formKey.currentState!.validate()) {
      final provider = context.read<AppointmentProvider>();
      final data = provider.data;
      data.ad = _adCtrl.text;
      data.soyad = _soyadCtrl.text;
      data.tc = _tcCtrl.text;
      data.email = _emailCtrl.text;
      data.telefon = _telefonCtrl.text;
      data.dogumTarihi = _selectedDate;
      data.cinsiyet = _cinsiyet;
      data.adres = _adresCtrl.text;
      provider.updateData(data);
      widget.onNext();
    }
  }

  @override
  Widget build(BuildContext context) {
    return StepLayout(
      isFirst: true,
      onNext: _saveDataAndNext,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextFormField(
              key: const ValueKey('input_ad'),
              controller: _adCtrl,
              decoration: const InputDecoration(labelText: 'Ad'),
              validator: (v) {
                if (v == null || v.isEmpty) return 'Zorunlu';
                if (v.length < 2) return 'Min 2 karakter';
                if (!RegExp(r'^[a-zA-ZğüşıöçĞÜŞİÖÇ\s]+$').hasMatch(v)) return 'Sadece harf';
                return null;
              },
            ),
            const SizedBox(height: 10),
            TextFormField(
              key: const ValueKey('input_soyad'),
              controller: _soyadCtrl,
              decoration: const InputDecoration(labelText: 'Soyad'),
              validator: (v) {
                if (v == null || v.isEmpty) return 'Zorunlu';
                if (v.length < 2) return 'Min 2 karakter';
                if (!RegExp(r'^[a-zA-ZğüşıöçĞÜŞİÖÇ\s]+$').hasMatch(v)) return 'Sadece harf';
                return null;
              },
            ),
            const SizedBox(height: 10),
            TextFormField(
              key: const ValueKey('input_tc'),
              controller: _tcCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'TC Kimlik No'),
              validator: AppointmentProvider.validateTc,
            ),
            const SizedBox(height: 10),
            TextFormField(
              key: const ValueKey('input_email'),
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'E-posta'),
              validator: (v) {
                if (v == null || v.isEmpty) return 'Zorunlu';
                if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(v)) {
                  return 'Geçersiz e-posta';
                }
                return null;
              },
            ),
            const SizedBox(height: 10),
            TextFormField(
              key: const ValueKey('input_telefon'),
              controller: _telefonCtrl,
              keyboardType: TextInputType.phone,
              inputFormatters: [_phoneFormatter],
              decoration: const InputDecoration(
                labelText: 'Telefon',
                hintText: '0(5XX) XXX XX XX',
              ),
              validator: (v) {
                if (v == null || v.isEmpty) return 'Zorunlu';
                if (v.length < 16) return '0(5XX) XXX XX XX formatında olmalı';
                if (!v.startsWith('0(5')) return 'Numara 0(5 ile başlamalıdır';
                return null;
              },
            ),
            const SizedBox(height: 10),
            TextFormField(
              key: const ValueKey('input_dogum'),
              controller: _dogumCtrl,
              readOnly: true,
              decoration: const InputDecoration(labelText: 'Doğum Tarihi'),
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: _selectedDate ?? DateTime.now(),
                  firstDate: DateTime(1900),
                  lastDate: DateTime.now(),
                );
                if (date != null) {
                  setState(() {
                    _selectedDate = date;
                    _dogumCtrl.text = DateFormat('dd.MM.yyyy').format(date);
                  });
                }
              },
              validator: (v) {
                if (v == null || v.isEmpty) return 'Zorunlu';
                return null;
              },
            ),
            const SizedBox(height: 10),
            const Text('Cinsiyet', style: TextStyle(fontWeight: FontWeight.bold)),
            Row(
              children: [
                Radio<String>(
                  key: const ValueKey('radio_erkek'),
                  value: 'Erkek',
                  groupValue: _cinsiyet,
                  onChanged: (v) => setState(() => _cinsiyet = v),
                ),
                const Text('Erkek'),
                Radio<String>(
                  key: const ValueKey('radio_kadin'),
                  value: 'Kadın',
                  groupValue: _cinsiyet,
                  onChanged: (v) => setState(() => _cinsiyet = v),
                ),
                const Text('Kadın'),
              ],
            ),
            if (_cinsiyet == null) ...[
              const Text('Lütfen cinsiyet seçiniz', style: TextStyle(color: Colors.red, fontSize: 12)),
            ],
            const SizedBox(height: 10),
            TextFormField(
              key: const ValueKey('input_adres'),
              controller: _adresCtrl,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Adres'),
              validator: (v) {
                if (v == null || v.isEmpty) return 'Zorunlu';
                if (v.length < 10) return 'Min 10 karakter';
                return null;
              },
            ),
          ],
        ),
      ),
    );
  }
}
