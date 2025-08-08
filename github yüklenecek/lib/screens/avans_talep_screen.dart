import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart'; // Tarih formatı için eklendi
import '../models/travel_request_model.dart';
import '../models/details_model.dart';
import '../models/enums.dart';

class AvansTalepScreen extends StatefulWidget {
  final Function(TravelRequest) onSave;
  const AvansTalepScreen({super.key, required this.onSave});

  @override
  State<AvansTalepScreen> createState() => _AvansTalepScreenState();
}

class _AvansTalepScreenState extends State<AvansTalepScreen> {
  final _formKey = GlobalKey<FormState>();
  final _tutarController = TextEditingController();
  final _nedenController = TextEditingController();
  final _tarihController = TextEditingController(); // YENİ: Tarih alanı için controller
  String _secilenParaBirimi = 'TRY';
  DateTime? _secilenTarih; // YENİ: Seçilen tarihi tutmak için state değişkeni

  void _talebiGonder() {
    if (_formKey.currentState!.validate()) {
      final avansDetayi = AvansDetails(
        tutar: double.tryParse(_tutarController.text) ?? 0.0,
        paraBirimi: _secilenParaBirimi,
        neden: _nedenController.text,
        talepTarihi: _secilenTarih!, // YENİ: Seçilen tarih modele aktarılıyor
      );

      final avansTalebi = TravelRequest(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        requestType: RequestType.avansTalebi,
        avans: avansDetayi,
      );

      widget.onSave(avansTalebi);
      Navigator.of(context).pop();
    }
  }

  @override
  void dispose() {
    _tutarController.dispose();
    _nedenController.dispose();
    _tarihController.dispose(); // YENİ: Controller dispose ediliyor
    super.dispose();
  }

  // YENİ: Tarih seçiciyi gösteren fonksiyon
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _secilenTarih ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(), // Gelecekten bir tarih seçilemesin
    );
    if (picked != null && picked != _secilenTarih) {
      setState(() {
        _secilenTarih = picked;
        _tarihController.text = DateFormat('dd/MM/yyyy').format(picked);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Avans Talebi'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            const Text(
              'Avans Detayları',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87),
            ),
            const SizedBox(height: 24),

            // YENİ: Tarih seçme alanı eklendi
            TextFormField(
              controller: _tarihController,
              decoration: const InputDecoration(
                labelText: 'Talep Tarihi',
                prefixIcon: Icon(Icons.calendar_today),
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
              decoration: const InputDecoration(
                labelText: 'Tutar',
                prefixIcon: Icon(Icons.money),
              ),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}'))],
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Tutar alanı boş bırakılamaz';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _secilenParaBirimi,
              decoration: const InputDecoration(
                labelText: 'Para Birimi',
                prefixIcon: Icon(Icons.currency_exchange),
              ),
              items: ['TRY', 'USD', 'EUR']
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _secilenParaBirimi = value;
                  });
                }
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nedenController,
              decoration: const InputDecoration(
                labelText: 'Avans Nedeni',
                alignLabelWithHint: true,
              ),
              maxLines: 4,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Avans nedeni belirtmek zorunludur';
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
