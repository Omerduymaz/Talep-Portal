import 'package:flutter/material.dart';
import '../models/travel_request_model.dart';
import '../models/enums.dart';
import '../models/yemek_details_model.dart';

class YemekTalepScreen extends StatefulWidget {
  final Function(TravelRequest) onSave;
  const YemekTalepScreen({super.key, required this.onSave});

  @override
  State<YemekTalepScreen> createState() => _YemekTalepScreenState();
}

class _YemekTalepScreenState extends State<YemekTalepScreen> {
  final _formKey = GlobalKey<FormState>();
  final _aciklamaController = TextEditingController();
  String? _lokasyon;

  void _talebiGonder() {
    if (_formKey.currentState!.validate()) {
      final yemekDetayi = YemekDetails(
        lokasyon: _lokasyon!,
        aciklama: _aciklamaController.text,
      );

      final yeniTalep = TravelRequest(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        requestType: RequestType.yemekTalebi,
        yemekDetayi: yemekDetayi, // Düzeltildi
      );
      widget.onSave(yeniTalep);
      Navigator.of(context).pop();
    }
  }

  @override
  void dispose() {
    _aciklamaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Yemek Talebi'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            const Text(
              'Yemek Talebi Detayları',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87),
            ),
            const SizedBox(height: 24),
            DropdownButtonFormField<String>(
              value: _lokasyon,
              decoration: const InputDecoration(
                labelText: 'Lokasyon',
                prefixIcon: Icon(Icons.location_on_outlined),
              ),
              items: ['Ofis', 'Dışarı']
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (value) {
                setState(() {
                  _lokasyon = value;
                });
              },
              validator: (value) => value == null ? 'Lokasyon seçmek zorunludur' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _aciklamaController,
              decoration: const InputDecoration(
                labelText: 'Açıklama',
                hintText: 'Misafir, toplantı vb. bilgileri giriniz.',
                alignLabelWithHint: true,
              ),
              maxLines: 4,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Açıklama belirtmek zorunludur';
                }
                return null;
              },
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _talebiGonder,
              child: const Text('Talebi Gönder'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
