import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../data/turkish_provinces.dart';
import '../models/details_model.dart';
import '../models/travel_request_model.dart';
import '../models/enums.dart';
import '../widgets/avans_dialog.dart';
import '../widgets/konaklama_dialog.dart';
import '../widgets/ucak_dialog.dart';
import '../widgets/arac_dialog.dart';
import '../widgets/transfer_dialog.dart';
import '../widgets/kargo_dialog.dart';

class RequestFormScreen extends StatefulWidget {
  final Function(TravelRequest) onSave;
  const RequestFormScreen({super.key, required this.onSave});

  @override
  _RequestFormScreenState createState() => _RequestFormScreenState();
}

class _RequestFormScreenState extends State<RequestFormScreen> {
  final _formKey = GlobalKey<FormState>();
  // DEĞİŞİKLİK: _isSharedTravel kaldırıldı
  String? seyahatAciklamasi;
  final TextEditingController _kalkisYeriController = TextEditingController();
  final TextEditingController _varisYeriController = TextEditingController();
  DateTime? baslangicTarihi;
  DateTime? bitisTarihi;
  final TextEditingController _baslangicTarihiController = TextEditingController();
  final TextEditingController _bitisTarihiController = TextEditingController();

  // Detay Modelleri
  final List<KonaklamaDetails> _konaklamaList = [];
  final List<UcakDetails> _ucakList = [];
  AvansDetails? avansDetails;
  AracDetails? havuzAraciDetails;
  AracDetails? kendiAracimlaDetails;
  TransferDetails? transferDetails;
  KargoDetails? kargoDetails;

  // Checkbox Durumları
  bool konaklamaChecked = false;
  bool ucakChecked = false;
  bool havuzAraciChecked = false;
  bool kendiAracimlaChecked = false;
  bool avansChecked = false;
  bool gorevlendirmeChecked = false;
  bool havaalaniTransferChecked = false;
  bool kargoChecked = false;

  @override
  void dispose() {
    _baslangicTarihiController.dispose();
    _bitisTarihiController.dispose();
    _kalkisYeriController.dispose();
    _varisYeriController.dispose();
    super.dispose();
  }

  void _submitForm() {
    final isValid = _formKey.currentState!.validate();
    if (!isValid) return;
    if (seyahatAciklamasi == null || baslangicTarihi == null || bitisTarihi == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lütfen tüm zorunlu alanları doldurun!'), backgroundColor: Colors.red),
      );
      return;
    }

    final newRequest = TravelRequest(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      requestType: RequestType.seyahatPlani,
      // DEĞİŞİKLİK: isSharedTravel kaldırıldı (modelde varsayılan olarak false olacak)
      seyahatAciklamasi: seyahatAciklamasi,
      kalkisYeri: _kalkisYeriController.text,
      varisYeri: _varisYeriController.text,
      baslangicTarihi: baslangicTarihi!,
      bitisTarihi: bitisTarihi!,
      konaklamaList: _konaklamaList,
      ucakList: _ucakList,
      avans: avansDetails,
      havuzAraci: havuzAraciDetails,
      kendiAracimla: kendiAracimlaDetails,
      transfer: transferDetails,
      gorevlendirme: gorevlendirmeChecked,
      kargoDetails: kargoDetails,
    );

    widget.onSave(newRequest);
    Navigator.of(context).pop();
  }
  
  void _toggleCheckbox(String key) async {
    bool isCurrentlyChecked = false;
    Widget? dialogToOpen;

    switch (key) {
      case 'konaklama': isCurrentlyChecked = konaklamaChecked; break;
      case 'ucak': isCurrentlyChecked = ucakChecked; break;
      case 'havuzAraci': isCurrentlyChecked = havuzAraciChecked; dialogToOpen = const AracDialog(title: 'Havuz Aracı Detayları'); break;
      case 'avans': isCurrentlyChecked = avansChecked; dialogToOpen = const AvansDialog(); break;
      case 'havaalaniTransfer': isCurrentlyChecked = havaalaniTransferChecked; dialogToOpen = const TransferDialog(); break;
      case 'kargo': isCurrentlyChecked = kargoChecked; dialogToOpen = const KargoDialog(); break;
      case 'gorevlendirme':
      case 'kendiAracimla':
        setState(() {
          if (key == 'gorevlendirme') gorevlendirmeChecked = !gorevlendirmeChecked;
          if (key == 'kendiAracimla') {
            kendiAracimlaChecked = !kendiAracimlaChecked;
            if (kendiAracimlaChecked) {
              havuzAraciChecked = false;
              havuzAraciDetails = null;
              kendiAracimlaDetails = AracDetails(surucuTipi: 'Kendim', surucuAdi: 'Kendim');
            } else {
              kendiAracimlaDetails = null;
            }
          }
        });
        return;
    }

    if (isCurrentlyChecked) {
      setState(() {
        switch (key) {
          case 'konaklama': konaklamaChecked = false; _konaklamaList.clear(); break;
          case 'ucak': ucakChecked = false; _ucakList.clear(); break;
          case 'havuzAraci': havuzAraciChecked = false; havuzAraciDetails = null; break;
          case 'avans': avansChecked = false; avansDetails = null; break;
          case 'havaalaniTransfer': havaalaniTransferChecked = false; transferDetails = null; break;
          case 'kargo': kargoChecked = false; kargoDetails = null; break;
        }
      });
    } else {
      if (key == 'konaklama') {
        setState(() => konaklamaChecked = true);
        if (_konaklamaList.isEmpty) _addKonaklama();
      } else if (key == 'ucak') {
        setState(() => ucakChecked = true);
        if (_ucakList.isEmpty) _addUcak();
      } else if (dialogToOpen != null) {
        final result = await _showDetailsDialog(dialogToOpen);
        if (result != null) {
          setState(() {
            switch (key) {
              case 'havuzAraci': havuzAraciDetails = result as AracDetails; havuzAraciChecked = true; kendiAracimlaChecked = false; kendiAracimlaDetails = null; break;
              case 'avans': avansDetails = result as AvansDetails; avansChecked = true; break;
              case 'havaalaniTransfer': transferDetails = result as TransferDetails; havaalaniTransferChecked = true; break;
              case 'kargo': kargoDetails = result as KargoDetails; kargoChecked = true; break;
            }
          });
        } else {
          setState(() {
            switch (key) {
              case 'havuzAraci': havuzAraciChecked = false; break;
              case 'avans': avansChecked = false; break;
              case 'havaalaniTransfer': havaalaniTransferChecked = false; break;
              case 'kargo': kargoChecked = false; break;
            }
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Seyahat Planla'),
        actions: [IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.of(context).pop())],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            // YENİ DÜZEN: Ana Bilgiler Kartı
            _buildSectionCard(
              title: 'Ana Bilgiler',
              child: Column(
                children: [
                  _buildDropdown('Seyahat Talep Nedeni', ['Müşteri Ziyareti', 'Fuar Katılımı', 'Ekip Toplantısı', 'Diğer'], (val) => seyahatAciklamasi = val),
                  _buildCityAutocomplete('Kalkış Yeri', _kalkisYeriController),
                  _buildCityAutocomplete('Varış Yeri', _varisYeriController),
                  _buildDateTimePicker(
                    label: 'Seyahat Başlangıç Tarihi',
                    controller: _baslangicTarihiController,
                    firstDate: DateTime.now(),
                    onDateSelected: (date) {
                      setState(() {
                        baslangicTarihi = date;
                        _baslangicTarihiController.text = DateFormat('dd/MM/yyyy HH:mm').format(date);
                        if (bitisTarihi != null && bitisTarihi!.isBefore(baslangicTarihi!)) {
                          bitisTarihi = null;
                          _bitisTarihiController.clear();
                        }
                      });
                    },
                  ),
                  _buildDateTimePicker(
                    label: 'Seyahat Bitiş Tarihi',
                    controller: _bitisTarihiController,
                    firstDate: baslangicTarihi ?? DateTime.now(),
                    onDateSelected: (date) {
                      setState(() {
                        bitisTarihi = date;
                        _bitisTarihiController.text = DateFormat('dd/MM/yyyy HH:mm').format(date);
                      });
                    },
                  ),
                  // DEĞİŞİKLİK: Paylaşımlı seyahat anahtarı kaldırıldı
                ],
              ),
            ),
            
            // YENİ DÜZEN: Seyahat Seçenekleri Kartı
            _buildSectionCard(
              title: 'Seyahat Seçenekleri',
              child: Column(
                children: [
                  _buildCheckbox('Konaklama', konaklamaChecked, () => _toggleCheckbox('konaklama')),
                  _buildCheckbox('Uçak', ucakChecked, () => _toggleCheckbox('ucak')),
                  _buildCheckbox('Havuz Aracı', havuzAraciChecked, () => _toggleCheckbox('havuzAraci')),
                  _buildCheckbox('Kendi Aracımla', kendiAracimlaChecked, () => _toggleCheckbox('kendiAracimla')),
                  _buildCheckbox('Avans', avansChecked, () => _toggleCheckbox('avans')),
                  _buildCheckbox('Görevlendirme', gorevlendirmeChecked, () => _toggleCheckbox('gorevlendirme')),
                  _buildCheckbox('Havaalanı Transfer', havaalaniTransferChecked, () => _toggleCheckbox('havaalaniTransfer')),
                  _buildCheckbox('Kargo', kargoChecked, () => _toggleCheckbox('kargo')),
                ],
              ),
            ),

            // YENİ DÜZEN: Seçilen Detayların Gösterildiği Alan
            if (konaklamaChecked)
              _buildDetailsTable(
                title: 'Konaklama Detayları',
                headers: ['Giriş', 'Çıkış', 'Şehir', 'İşlemler'],
                rows: _konaklamaList,
                onAdd: _addKonaklama,
                onEdit: (index) => _editKonaklama(index),
                onDelete: (index) => _deleteKonaklama(index),
                dataBuilder: (item) => [ DateFormat('dd/MM/yy').format(item.girisTarihi), DateFormat('dd/MM/yy').format(item.cikisTarihi), item.sehir, ],
              ),
            if (ucakChecked)
              _buildDetailsTable(
                title: 'Uçak Detayları',
                headers: ['Kalkış', 'Varış', 'Tarih', 'İşlemler'],
                rows: _ucakList,
                onAdd: _addUcak,
                onEdit: (index) => _editUcak(index),
                onDelete: (index) => _deleteUcak(index),
                dataBuilder: (item) => [ item.kalkisYeri, item.varisYeri, DateFormat('dd/MM/yy HH:mm').format(item.tarih), ],
              ),
            if (havuzAraciChecked && havuzAraciDetails != null) _buildSingleDetailDisplay('Havuz Aracı Detayları', {'Sürücü': havuzAraciDetails!.surucuAdi}),
            if (kendiAracimlaChecked && kendiAracimlaDetails != null) _buildSingleDetailDisplay('Kendi Aracımla Detayları', {'Sürücü': kendiAracimlaDetails!.surucuAdi}),
            if (avansChecked && avansDetails != null) _buildSingleDetailDisplay('Avans Detayları', {'Tutar': '${avansDetails!.tutar.toStringAsFixed(2)} ${avansDetails!.paraBirimi}', 'Neden': avansDetails!.neden}),
            if (havaalaniTransferChecked && transferDetails != null) _buildSingleDetailDisplay('Havaalanı Transfer', {'Tarih ve Saat': DateFormat('dd/MM/yy HH:mm').format(transferDetails!.transferDateTime)}),
            if (kargoChecked && kargoDetails != null)
              _buildSingleDetailDisplay('Kargo Detayları', {
                'Tür': kargoDetails!.turu,
                'Ağırlık': '${kargoDetails!.agirlik} kg'
              }),
            
            const SizedBox(height: 24),
            ElevatedButton.icon(
              icon: const Icon(Icons.play_arrow),
              label: const Text('Planı Başlat'),
              onPressed: _submitForm,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
            )
          ],
        ),
      ),
    );
  }
  
  // YENİ: Kart yapısını oluşturan yardımcı widget
  Widget _buildSectionCard({required String title, required Widget child}) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
            const Divider(height: 24),
            child,
          ],
        ),
      ),
    );
  }

  // DEĞİŞİKLİK: _buildSharedTravelToggle fonksiyonu kaldırıldı
  
  Future<T?> _showDetailsDialog<T>(Widget dialog) async {
    return await showDialog<T>(context: context, builder: (ctx) => dialog);
  }
  void _addKonaklama() async {
    final result = await _showDetailsDialog<KonaklamaDetails>(const KonaklamaDialog());
    if (result != null) setState(() => _konaklamaList.add(result));
  }
  void _addUcak() async {
    final result = await _showDetailsDialog<UcakDetails>(const UcakDialog());
    if (result != null) setState(() => _ucakList.add(result));
  }
  void _editKonaklama(int index) async {
    final result = await _showDetailsDialog<KonaklamaDetails>(KonaklamaDialog(initialData: _konaklamaList[index]));
    if (result != null) setState(() => _konaklamaList[index] = result);
  }
  void _editUcak(int index) async {
    final result = await _showDetailsDialog<UcakDetails>(UcakDialog(initialData: _ucakList[index]));
    if (result != null) setState(() => _ucakList[index] = result);
  }
  void _deleteKonaklama(int index) {
    setState(() {
      _konaklamaList.removeAt(index);
      if (_konaklamaList.isEmpty) konaklamaChecked = false;
    });
  }
  void _deleteUcak(int index) {
    setState(() {
      _ucakList.removeAt(index);
      if (_ucakList.isEmpty) ucakChecked = false;
    });
  }
  
  Widget _buildDetailsTable<T>({ required String title, required List<T> rows, required VoidCallback onAdd, required Function(int) onEdit, required Function(int) onDelete, required List<String> Function(T) dataBuilder, required List<String> headers }) { return _buildSectionCard(title: title, child: Column(children: [Table( border: TableBorder.all(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(4)), columnWidths: const { 3: IntrinsicColumnWidth() }, defaultVerticalAlignment: TableCellVerticalAlignment.middle, children: [ TableRow( decoration: BoxDecoration(color: Colors.grey.shade100), children: headers.map((header) => Padding(padding: const EdgeInsets.all(8.0), child: Text(header, style: const TextStyle(fontWeight: FontWeight.bold), textAlign: TextAlign.center))).toList(), ), ...rows.asMap().entries.map((entry) { int index = entry.key; T item = entry.value; List<Widget> cells = dataBuilder(item).map<Widget>((cellData) => Padding(padding: const EdgeInsets.all(8.0), child: Text(cellData, textAlign: TextAlign.center))).toList(); cells.add( Row( mainAxisAlignment: MainAxisAlignment.center, children: [ IconButton(icon: Icon(Icons.edit, size: 20, color: Colors.blue.shade700), onPressed: () => onEdit(index), visualDensity: VisualDensity.compact), IconButton(icon: Icon(Icons.delete, size: 20, color: Colors.red.shade700), onPressed: () => onDelete(index), visualDensity: VisualDensity.compact), ], ) ); return TableRow(children: cells); }), ], ), Align(alignment: Alignment.centerRight, child: TextButton.icon(icon: const Icon(Icons.add, size: 16), label: const Text('Ekle'), onPressed: onAdd))])); }
  Widget _buildSingleDetailDisplay(String title, Map<String, String> details) { return _buildSectionCard(title: title, child: Column( children: details.entries.map((entry) => Padding( padding: const EdgeInsets.symmetric(vertical: 4.0), child: Row( mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [ Text(entry.key, style: TextStyle(color: Colors.grey.shade600)), Text(entry.value, style: const TextStyle(fontWeight: FontWeight.w500)), ], ), )).toList(), ), ); }
  Widget _buildDropdown(String label, List<String> items, Function(String?) onchanged) { return Padding( padding: const EdgeInsets.only(bottom: 16.0), child: DropdownButtonFormField<String>( decoration: InputDecoration( labelText: label, ), items: items.map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(), onChanged: (val) => setState(() => onchanged(val)), validator: (value) => value == null ? 'Bu alan zorunludur' : null, ), ); }
  Widget _buildCityAutocomplete(String label, TextEditingController controller) { return Padding( padding: const EdgeInsets.only(bottom: 16.0), child: Autocomplete<String>( optionsBuilder: (TextEditingValue textEditingValue) { if (textEditingValue.text.isEmpty) { return const Iterable<String>.empty(); } return turkishProvinces.where((String option) { return option.toLowerCase().startsWith(textEditingValue.text.toLowerCase()); }); }, onSelected: (String selection) { controller.text = selection; }, fieldViewBuilder: (context, textEditingController, focusNode, onFieldSubmitted) { return TextFormField( controller: textEditingController, focusNode: focusNode, decoration: InputDecoration( labelText: label, ), validator: (value) { if (value == null || value.isEmpty) { return 'Bu alan boş bırakılamaz.'; } if (!turkishProvinces.contains(value)) { return 'Lütfen listeden geçerli bir il seçin.'; } return null; }, ); }, ), ); }
  Widget _buildDateTimePicker({ required String label, required TextEditingController controller, required Function(DateTime) onDateSelected, required DateTime firstDate, }) { return Padding( padding: const EdgeInsets.only(bottom: 16.0), child: TextFormField( controller: controller, decoration: InputDecoration( labelText: label, suffixIcon: const Icon(Icons.calendar_today), ), readOnly: true, onTap: () async { DateTime? pickedDate = await showDatePicker( context: context, initialDate: firstDate.isAfter(DateTime.now()) ? firstDate : DateTime.now(), firstDate: firstDate, lastDate: DateTime.now().add(const Duration(days: 365)), ); if (pickedDate != null) { TimeOfDay? pickedTime = await showTimePicker( context: context, initialTime: TimeOfDay.fromDateTime(DateTime.now()), ); if (pickedTime != null) { final DateTime finalDateTime = DateTime( pickedDate.year, pickedDate.month, pickedDate.day, pickedTime.hour, pickedTime.minute, ); onDateSelected(finalDateTime); } } }, validator: (value) => value == null || value.isEmpty ? 'Tarih seçmek zorunludur' : null, ), ); }
  Widget _buildCheckbox(String title, bool value, VoidCallback onTap) { return CheckboxListTile( title: Text(title), value: value, onChanged: (val) => onTap(), controlAffinity: ListTileControlAffinity.leading, contentPadding: EdgeInsets.zero, activeColor: Theme.of(context).primaryColor, ); }
}
