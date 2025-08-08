import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/details_model.dart';

class KargoDialog extends StatefulWidget {
  const KargoDialog({super.key});

  @override
  State<KargoDialog> createState() => _KargoDialogState();
}

class _KargoDialogState extends State<KargoDialog> {
  final _formKey = GlobalKey<FormState>();
  final _agirlikController = TextEditingController();
  String? _secilenTur;
  final List<String> _kargoTurleri = ['Belge', 'Paket', 'Ekipman', 'Diğer'];

  @override
  void dispose() {
    _agirlikController.dispose();
    super.dispose();
  }

  void _kaydet() {
    if (_formKey.currentState!.validate()) {
      final kargoDetails = KargoDetails(
        agirlik: double.tryParse(_agirlikController.text) ?? 0.0,
        turu: _secilenTur!,
      );
      Navigator.of(context).pop(kargoDetails);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Kargo Detayları'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _agirlikController,
                decoration: const InputDecoration(
                  labelText: 'Ağırlık (kg)',
                  suffixText: 'kg',
                ),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}'))],
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Ağırlık alanı boş bırakılamaz';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _secilenTur,
                hint: const Text('Kargo Türü Seçin'),
                decoration: const InputDecoration(labelText: 'Kargo Türü'),
                items: _kargoTurleri
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _secilenTur = value;
                    });
                  }
                },
                validator: (value) => value == null ? 'Kargo türü seçmek zorunludur' : null,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Vazgeç')),
        ElevatedButton(onPressed: _kaydet, child: const Text('Kaydet')),
      ],
    );
  }
}
