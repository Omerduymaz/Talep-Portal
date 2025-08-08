import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/details_model.dart';

class AvansDialog extends StatefulWidget {
  const AvansDialog({super.key});

  @override
  State<AvansDialog> createState() => _AvansDialogState();
}

class _AvansDialogState extends State<AvansDialog> {
  final _formKey = GlobalKey<FormState>();
  final _tutarController = TextEditingController();
  final _nedenController = TextEditingController();
  final _tarihController = TextEditingController();
  String _secilenParaBirimi = 'Türk Lirası';
  DateTime? _secilenTarih;

  @override
  void dispose() {
    _tutarController.dispose();
    _nedenController.dispose();
    _tarihController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _secilenTarih ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _secilenTarih) {
      setState(() {
        _secilenTarih = picked;
        _tarihController.text = DateFormat('dd/MM/yyyy').format(picked);
      });
    }
  }

  void _kaydet() {
    if (_formKey.currentState!.validate()) {
      final avansDetails = AvansDetails(
        tutar: double.parse(_tutarController.text),
        paraBirimi: _secilenParaBirimi,
        neden: _nedenController.text,
        talepTarihi: _secilenTarih!,
      );
      Navigator.of(context).pop(avansDetails);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Avans Detayları'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _tarihController,
                decoration: const InputDecoration(
                  labelText: 'Talep Tarihi',
                  suffixIcon: Icon(Icons.calendar_today),
                ),
                readOnly: true,
                onTap: () => _selectDate(context),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Tarih seçmek zorunludur';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _tutarController,
                decoration: const InputDecoration(labelText: 'Tutar'),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) { return 'Tutar boş bırakılamaz'; }
                  if (double.tryParse(value) == null) { return 'Lütfen geçerli bir sayı girin'; }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _secilenParaBirimi,
                decoration: const InputDecoration(labelText: 'Para Birimi'),
                items: ['Türk Lirası', 'Dolar', 'Euro']
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (value) { if (value != null) { setState(() { _secilenParaBirimi = value; }); } },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nedenController,
                decoration: const InputDecoration(labelText: 'Avans Nedeni'),
                validator: (value) { if (value == null || value.isEmpty) { return 'Neden boş bırakılamaz'; } return null; },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton( onPressed: () => Navigator.of(context).pop(), child: const Text('Vazgeç')),
        ElevatedButton( onPressed: _kaydet, child: const Text('Kaydet')),
      ],
    );
  }
}
