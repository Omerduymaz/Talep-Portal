import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../data/turkish_provinces.dart';
import '../models/travel_request_model.dart';
import '../models/enums.dart';

class NewSharedTripScreen extends StatefulWidget {
  // YENİ: Ana ekrandaki listeye ekleme yapmak için callback fonksiyonu
  final Function(TravelRequest) onSave;
  const NewSharedTripScreen({super.key, required this.onSave});

  @override
  State<NewSharedTripScreen> createState() => _NewSharedTripScreenState();
}

class _NewSharedTripScreenState extends State<NewSharedTripScreen> {
  final _formKey = GlobalKey<FormState>();
  final _kalkisController = TextEditingController();
  final _varisController = TextEditingController();
  final _baslangicTarihiController = TextEditingController();
  final _bitisTarihiController = TextEditingController();

  DateTime? _baslangicTarihi;
  DateTime? _bitisTarihi;
  double _koltukSayisi = 2.0;

  @override
  void dispose() {
    _kalkisController.dispose();
    _varisController.dispose();
    _baslangicTarihiController.dispose();
    _bitisTarihiController.dispose();
    super.dispose();
  }

  void _yayinla() {
    if (_formKey.currentState!.validate()) {
      // YENİ: Toplanan verilerle bir TravelRequest nesnesi oluşturuluyor
      final newSharedRequest = TravelRequest(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        requestType: RequestType.seyahatPlani,
        isSharedTravel: true, // Bu bir paylaşımlı seyahat
        seyahatAciklamasi: 'Paylaşımlı Seyahat İlanı',
        kalkisYeri: _kalkisController.text,
        varisYeri: _varisController.text,
        baslangicTarihi: _baslangicTarihi,
        bitisTarihi: _bitisTarihi,
        // TODO: Koltuk sayısı bilgisi modele eklenebilir
      );

      // Ana listeye eklemek için callback çağrılıyor
      widget.onSave(newSharedRequest);

      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Yeni seyahat ilanınız başarıyla yayınlandı!'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Yeni Seyahat İlanı Oluştur'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            _buildSectionTitle('Yolculuk Detayları'),
            _buildCityAutocomplete('Kalkış Yeri', _kalkisController),
            const SizedBox(height: 16),
            _buildCityAutocomplete('Varış Yeri', _varisController),
            const SizedBox(height: 16),
            _buildDateTimePicker(
              label: 'Seyahat Başlangıç Tarihi',
              controller: _baslangicTarihiController,
              firstDate: DateTime.now(),
              onDateSelected: (date) {
                setState(() {
                  _baslangicTarihi = date;
                  _baslangicTarihiController.text = DateFormat('dd/MM/yyyy HH:mm').format(date);
                  if (_bitisTarihi != null && _bitisTarihi!.isBefore(_baslangicTarihi!)) {
                    _bitisTarihi = null;
                    _bitisTarihiController.clear();
                  }
                });
              },
            ),
            const SizedBox(height: 16),
            _buildDateTimePicker(
              label: 'Tahmini Bitiş Tarihi',
              controller: _bitisTarihiController,
              firstDate: _baslangicTarihi ?? DateTime.now(),
              onDateSelected: (date) {
                setState(() {
                  _bitisTarihi = date;
                  _bitisTarihiController.text = DateFormat('dd/MM/yyyy HH:mm').format(date);
                });
              },
            ),
            
            const SizedBox(height: 32),
            ElevatedButton.icon(
              icon: const Icon(Icons.publish),
              label: const Text('Oluştur'),
              onPressed: _yayinla,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Text(
        title,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
      ),
    );
  }

  Widget _buildCityAutocomplete(String label, TextEditingController controller) {
    return Autocomplete<String>(
      optionsBuilder: (TextEditingValue textEditingValue) {
        if (textEditingValue.text.isEmpty) return const Iterable<String>.empty();
        return turkishProvinces.where((String option) => option.toLowerCase().startsWith(textEditingValue.text.toLowerCase()));
      },
      onSelected: (String selection) {
        controller.text = selection;
        FocusScope.of(context).unfocus();
      },
      fieldViewBuilder: (context, textEditingController, focusNode, onFieldSubmitted) {
        return TextFormField(
          controller: textEditingController,
          focusNode: focusNode,
          decoration: InputDecoration(labelText: label),
          validator: (value) => (value == null || value.isEmpty || !turkishProvinces.contains(value)) ? 'Lütfen listeden geçerli bir il seçin.' : null,
        );
      },
    );
  }

  Widget _buildDateTimePicker({
    required String label,
    required TextEditingController controller,
    required Function(DateTime) onDateSelected,
    required DateTime firstDate,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(labelText: label, suffixIcon: const Icon(Icons.calendar_today)),
      readOnly: true,
      onTap: () async {
        DateTime? pickedDate = await showDatePicker(
          context: context,
          initialDate: firstDate.isAfter(DateTime.now()) ? firstDate : DateTime.now(),
          firstDate: firstDate,
          lastDate: DateTime.now().add(const Duration(days: 365)),
        );
        if (pickedDate != null) {
          TimeOfDay? pickedTime = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(DateTime.now()));
          if (pickedTime != null) {
            final DateTime finalDateTime = DateTime(pickedDate.year, pickedDate.month, pickedDate.day, pickedTime.hour, pickedTime.minute);
            onDateSelected(finalDateTime);
          }
        }
      },
      validator: (value) => (value == null || value.isEmpty) ? 'Tarih seçmek zorunludur' : null,
    );
  }
}
