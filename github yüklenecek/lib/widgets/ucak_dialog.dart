import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../data/flight_locations.dart'; // turkish_provinces yerine yeni listeyi import ediyoruz
import '../models/details_model.dart';

class UcakDialog extends StatefulWidget {
  final UcakDetails? initialData;
  const UcakDialog({super.key, this.initialData});

  @override
  State<UcakDialog> createState() => _UcakDialogState();
}

class _UcakDialogState extends State<UcakDialog> {
  String? _kalkisYeri;
  String? _varisYeri;
  DateTime? _tarih;

  @override
  void initState() {
    super.initState();
    if (widget.initialData != null) {
      _kalkisYeri = widget.initialData!.kalkisYeri;
      _varisYeri = widget.initialData!.varisYeri;
      _tarih = widget.initialData!.tarih;
    }
  }

  void _kaydet() {
    if (_kalkisYeri != null && _varisYeri != null && _tarih != null) {
      final ucakDetails = UcakDetails(
        kalkisYeri: _kalkisYeri!,
        varisYeri: _varisYeri!,
        tarih: _tarih!,
      );
      Navigator.of(context).pop(ucakDetails);
    }
  }

  // Tarih ve saat seçme fonksiyonu
  Future<void> _selectDateTime() async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: _tarih ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2101),
    );
    if (pickedDate == null) return;

    final TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_tarih ?? DateTime.now()),
    );
    if (pickedTime == null) return;

    setState(() {
      _tarih = DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        pickedTime.hour,
        pickedTime.minute,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.initialData == null ? 'Uçak Ekle' : 'Uçak Düzenle'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              value: _kalkisYeri,
              hint: const Text('Kalkış Yeri'),
              items: flightLocations.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (value) => setState(() => _kalkisYeri = value),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _varisYeri,
              hint: const Text('Varış Yeri'),
              items: flightLocations.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (value) => setState(() => _varisYeri = value),
            ),
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text("Tarih ve Saat"),
              subtitle: Text(_tarih == null ? 'Seçiniz' : DateFormat('dd/MM/yyyy HH:mm').format(_tarih!)),
              trailing: const Icon(Icons.calendar_today),
              onTap: _selectDateTime,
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