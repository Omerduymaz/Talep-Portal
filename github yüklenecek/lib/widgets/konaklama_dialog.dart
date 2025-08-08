import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../data/turkish_provinces.dart';
import '../models/details_model.dart';

class KonaklamaDialog extends StatefulWidget {
  final KonaklamaDetails? initialData;
  const KonaklamaDialog({super.key, this.initialData});

  @override
  State<KonaklamaDialog> createState() => _KonaklamaDialogState();
}

class _KonaklamaDialogState extends State<KonaklamaDialog> {
  DateTime? _girisTarihi;
  DateTime? _cikisTarihi;
  String? _sehir;

  @override
  void initState() {
    super.initState();
    if (widget.initialData != null) {
      _girisTarihi = widget.initialData!.girisTarihi;
      _cikisTarihi = widget.initialData!.cikisTarihi;
      _sehir = widget.initialData!.sehir;
    }
  }

  void _kaydet() {
    if (_girisTarihi != null && _cikisTarihi != null && _sehir != null) {
      final konaklamaDetails = KonaklamaDetails(
        girisTarihi: _girisTarihi!,
        cikisTarihi: _cikisTarihi!,
        sehir: _sehir!,
      );
      Navigator.of(context).pop(konaklamaDetails);
    }
  }

  // Tarih seçme fonksiyonu güncellendi
  Future<void> _selectDate(BuildContext context, {required bool isGirisTarihi}) async {
    
    DateTime firstAllowedDate;
    DateTime initialPickerDate;

    if (isGirisTarihi) {
      // Giriş tarihi için başlangıç noktası bugündür.
      firstAllowedDate = DateTime.now();
      initialPickerDate = _girisTarihi ?? DateTime.now();
    } else {
      // Çıkış tarihi için en erken seçilebilir tarih, giriş tarihidir.
      firstAllowedDate = _girisTarihi ?? DateTime.now();
      // Takvim, mevcut çıkış tarihinden veya o da yoksa giriş tarihinden başlasın.
      initialPickerDate = _cikisTarihi ?? firstAllowedDate;
      // Eğer bir şekilde initialDate, firstDate'den önce kalırsa, eşitle.
      if (initialPickerDate.isBefore(firstAllowedDate)) {
        initialPickerDate = firstAllowedDate;
      }
    }

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialPickerDate,
      firstDate: firstAllowedDate,
      lastDate: DateTime(2101),
    );

    if (picked != null) {
      setState(() {
        if (isGirisTarihi) {
          _girisTarihi = picked;
          // Eğer yeni giriş tarihi, mevcut çıkış tarihinden sonraysa, çıkış tarihini sıfırla
          if (_cikisTarihi != null && _cikisTarihi!.isBefore(_girisTarihi!)) {
            _cikisTarihi = null;
          }
        } else {
          _cikisTarihi = picked;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.initialData == null ? 'Konaklama Ekle' : 'Konaklama Düzenle'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text("Giriş Tarihi"),
              subtitle: Text(_girisTarihi == null ? 'Seçiniz' : DateFormat('dd/MM/yyyy').format(_girisTarihi!)),
              trailing: const Icon(Icons.calendar_today),
              onTap: () => _selectDate(context, isGirisTarihi: true),
            ),
            ListTile(
              title: const Text("Çıkış Tarihi"),
              subtitle: Text(_cikisTarihi == null ? 'Seçiniz' : DateFormat('dd/MM/yyyy').format(_cikisTarihi!)),
              trailing: const Icon(Icons.calendar_today),
              onTap: () => _selectDate(context, isGirisTarihi: false),
            ),
            DropdownButtonFormField<String>(
              value: _sehir,
              hint: const Text('Şehir'),
              items: turkishProvinces.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (value) => setState(() => _sehir = value),
            ),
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
