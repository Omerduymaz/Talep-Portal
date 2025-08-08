import 'package:flutter/material.dart';
import '../models/details_model.dart';

class AracDialog extends StatefulWidget {
  final String title;
  const AracDialog({super.key, required this.title});

  @override
  State<AracDialog> createState() => _AracDialogState();
}

class _AracDialogState extends State<AracDialog> {
  String _surucuTipi = 'Kendim';
  final _surucuAdiController = TextEditingController();

  @override
  void dispose() {
    _surucuAdiController.dispose();
    super.dispose();
  }

  void _kaydet() {
    final surucuAdi = _surucuTipi == 'Kendim' ? 'Kendim' : _surucuAdiController.text;
    if (surucuAdi.isNotEmpty) {
      final aracDetails = AracDetails(
        surucuTipi: _surucuTipi,
        surucuAdi: surucuAdi,
      );
      Navigator.of(context).pop(aracDetails);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              value: _surucuTipi,
              decoration: const InputDecoration(labelText: 'Sürücü Kim'),
              items: ['Kendim', 'Başkası Kullanacak']
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (value) => setState(() => _surucuTipi = value!),
            ),
            if (_surucuTipi == 'Başkası Kullanacak') ...[
              const SizedBox(height: 16),
              TextFormField(
                controller: _surucuAdiController,
                decoration: const InputDecoration(
                  labelText: 'Sürücü',
                  suffixIcon: Icon(Icons.search),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Sürücü adı zorunludur.';
                  }
                  return null;
                },
              ),
            ]
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Vazgeç')),
        ElevatedButton(onPressed: _kaydet, child: const Text('Kaydet')),
      ],
    );
  }
}
