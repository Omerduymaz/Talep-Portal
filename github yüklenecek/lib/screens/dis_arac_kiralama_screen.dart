import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../data/turkish_provinces.dart';
import '../models/travel_request_model.dart';
import '../models/enums.dart';
import '../models/dis_arac_kiralama_details_model.dart';

class DisAracKiralamaScreen extends StatefulWidget {
  final Function(TravelRequest) onSave;
  const DisAracKiralamaScreen({super.key, required this.onSave});

  @override
  State<DisAracKiralamaScreen> createState() => _DisAracKiralamaScreenState();
}

class _DisAracKiralamaScreenState extends State<DisAracKiralamaScreen> {
  final _formKey = GlobalKey<FormState>();
  final _alinmaTarihiController = TextEditingController();
  final _iadeTarihiController = TextEditingController();
  final _seyahatAmaciController = TextEditingController();
  
  // DEĞİŞİKLİK: Controller yerine List<String> kullanılıyor
  final List<String> _katilacakKisiler = [];

  DateTime? _alinmaTarihi;
  DateTime? _iadeTarihi;
  String? _alinacakIl;
  String? _birakilacakIl;

  @override
  void dispose() {
    _alinmaTarihiController.dispose();
    _iadeTarihiController.dispose();
    _seyahatAmaciController.dispose();
    super.dispose();
  }

  Future<void> _selectDateTime(BuildContext context, TextEditingController controller, Function(DateTime) onDateSelected) async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2101),
    );
    if (pickedDate != null) {
      TimeOfDay? pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(DateTime.now()),
      );
      if (pickedTime != null) {
        final DateTime finalDateTime = DateTime(
          pickedDate.year,
          pickedDate.month,
          pickedDate.day,
          pickedTime.hour,
          pickedTime.minute,
        );
        setState(() {
          onDateSelected(finalDateTime);
          controller.text = DateFormat('dd-MM-yyyy HH:mm').format(finalDateTime);
        });
      }
    }
  }

  // YENİ: Kişi ekleme dialog'unu gösteren fonksiyon
  void _showKisiEkleDialog() async {
    final tempController = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Kişi Ekle'),
        content: TextField(
          controller: tempController,
          decoration: const InputDecoration(hintText: "İsim Soyisim"),
          autofocus: true,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Vazgeç')),
          ElevatedButton(onPressed: () => Navigator.of(ctx).pop(tempController.text), child: const Text('Ekle')),
        ],
      ),
    );

    if (result != null && result.isNotEmpty) {
      setState(() {
        _katilacakKisiler.add(result);
      });
    }
  }

  void _talebiOlustur() {
    if (_formKey.currentState!.validate()) {
      final aracKiralamaDetayi = DisAracKiralamaDetails(
        alinmaTarihi: _alinmaTarihi!,
        iadeTarihi: _iadeTarihi!,
        alinacakIl: _alinacakIl!,
        birakilacakIl: _birakilacakIl!,
        seyahatAmaci: _seyahatAmaciController.text,
        // DEĞİŞİKLİK: Liste birleştirilerek string'e çevriliyor
        katilacakKisiler: _katilacakKisiler.isNotEmpty ? _katilacakKisiler.join(', ') : null,
      );

      final yeniTalep = TravelRequest(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        requestType: RequestType.disAracKiralama,
        disAracKiralamaDetayi: aracKiralamaDetayi,
      );
      widget.onSave(yeniTalep);
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dış Araç Kiralama Talebi'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            _buildDateTimePicker(
              label: 'Araç Alınma Tarihi',
              controller: _alinmaTarihiController,
              onDateSelected: (date) => _alinmaTarihi = date,
            ),
            _buildDateTimePicker(
              label: 'Araç İade Tarihi',
              controller: _iadeTarihiController,
              onDateSelected: (date) => _iadeTarihi = date,
            ),
            _buildDropdown(
              label: 'Aracın Alınacağı İl',
              value: _alinacakIl,
              onChanged: (val) => setState(() => _alinacakIl = val),
            ),
            _buildDropdown(
              label: 'Aracın Bırakılacağı İl',
              value: _birakilacakIl,
              onChanged: (val) => setState(() => _birakilacakIl = val),
            ),
            TextFormField(
              controller: _seyahatAmaciController,
              decoration: const InputDecoration(labelText: 'Seyahat Amacı'),
              validator: (value) => value!.isEmpty ? 'Bu alan zorunludur' : null,
            ),
            const SizedBox(height: 24),

            // DEĞİŞİKLİK: TextFormField yerine yeni kişi ekleme bölümü
            const Text('Seyahate Katılacak Kişiler', style: TextStyle(color: Colors.black54, fontSize: 16)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(8.0),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(8),
                color: Colors.white,
              ),
              child: Wrap(
                spacing: 8.0,
                runSpacing: 4.0,
                children: [
                  ..._katilacakKisiler.asMap().entries.map((entry) {
                    int index = entry.key;
                    String kisi = entry.value;
                    return Chip(
                      label: Text(kisi),
                      onDeleted: () => setState(() => _katilacakKisiler.removeAt(index)),
                    );
                  }).toList(),
                   ActionChip(
                    avatar: const Icon(Icons.add, size: 16),
                    label: const Text('Kişi Ekle'),
                    onPressed: _showKisiEkleDialog,
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 32),
            ElevatedButton.icon(
              icon: const Icon(Icons.check),
              label: const Text('Talebi Oluştur'),
              onPressed: _talebiOlustur,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDateTimePicker({
    required String label,
    required TextEditingController controller,
    required Function(DateTime) onDateSelected,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          suffixIcon: const Icon(Icons.calendar_today),
        ),
        readOnly: true,
        onTap: () => _selectDateTime(context, controller, onDateSelected),
        validator: (value) => value!.isEmpty ? 'Tarih seçmek zorunludur' : null,
      ),
    );
  }

  Widget _buildDropdown({
    required String label,
    String? value,
    required Function(String?) onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: DropdownButtonFormField<String>(
        decoration: InputDecoration(labelText: label),
        value: value,
        items: turkishProvinces.map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
        onChanged: onChanged,
        validator: (value) => value == null ? 'İl seçmek zorunludur' : null,
      ),
    );
  }
}
