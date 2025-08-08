import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../models/travel_request_model.dart';
import '../models/masraf_kalemi_model.dart'; // Model artık kendi dosyasından geliyor
import '../models/enums.dart'; // Enum'lar import edildi
import '../data/turkish_dictionary.dart'; // Merkezi sözlük import edildi

// TODO: Bu widget, yeniden kullanılabilir olduğu için 'lib/widgets' altına taşınabilir.
class SpellCheckController extends TextEditingController {
  final Set<String> dictionary;

  SpellCheckController({required this.dictionary});

  @override
  TextSpan buildTextSpan({required BuildContext context, TextStyle? style, required bool withComposing}) {
    final List<TextSpan> children = [];
    text.splitMapJoin(
      RegExp(r'(\s+|[.,!?":;()])'),
      onMatch: (Match match) {
        children.add(TextSpan(text: match.group(0), style: style));
        return '';
      },
      onNonMatch: (String word) {
        if (word.isNotEmpty && !dictionary.contains(word.toLowerCase().replaceAll("'", ""))) {
          children.add(TextSpan(
            text: word,
            style: style?.copyWith(
              decoration: TextDecoration.underline,
              decorationColor: Colors.red,
              decorationStyle: TextDecorationStyle.wavy,
            ),
          ));
        } else {
          children.add(TextSpan(text: word, style: style));
        }
        return '';
      },
    );

    return TextSpan(style: style, children: children);
  }
}


class MasrafKapatmaScreen extends StatefulWidget {
  final Function(TravelRequest) onSave;
  final List<TravelRequest> mevcutPlanlar;

  const MasrafKapatmaScreen({
    super.key,
    required this.onSave,
    required this.mevcutPlanlar,
  });

  @override
  State<MasrafKapatmaScreen> createState() => _MasrafKapatmaScreenState();
}

class _MasrafKapatmaScreenState extends State<MasrafKapatmaScreen> {
  final _formKey = GlobalKey<FormState>();
  final List<MasrafKalemi> _eklenenBelgeler = [];

  // Form alanları için controller'lar
  final _tarihController = TextEditingController();
  final _fisNoController = TextEditingController();
  final _firmaAdiController = TextEditingController();
  final _tutarController = TextEditingController();

  late final SpellCheckController _aciklamaController;
  
  final List<String> _masrafYapilanKisiler = [];
  
  String? _secilenMasrafCesidi;
  String? _secilenParaBirimi = 'TRY';
  int? _secilenKdvOrani;
  DateTime? _secilenTarih;
  TravelRequest? _secilenSeyahat;
  
  int? _duzenlenenIndex;

  // DİKKAT: Sözlük artık merkezi data dosyasından geliyor.
  // final Set<String> _validWords = { ... }; // BU BLOK SİLİNDİ

  @override
  void initState() {
    super.initState();
    // Controller'ı import edilen merkezi sözlükle başlat
    _aciklamaController = SpellCheckController(dictionary: turkishDictionary);
  }

  @override
  void dispose() {
    _tarihController.dispose();
    _fisNoController.dispose();
    _firmaAdiController.dispose();
    _tutarController.dispose();
    _aciklamaController.dispose();
    super.dispose();
  }

  void _formuTemizle() {
    _formKey.currentState?.reset();
    _tarihController.clear();
    _fisNoController.clear();
    _firmaAdiController.clear();
    _tutarController.clear();
    _aciklamaController.clear();
    setState(() {
      _masrafYapilanKisiler.clear();
      _secilenMasrafCesidi = null;
      _secilenParaBirimi = 'TRY';
      _secilenKdvOrani = null;
      _secilenTarih = null;
      _duzenlenenIndex = null;
    });
  }

  void _kaydetVeyaGuncelle() {
    if (_formKey.currentState!.validate()) {
      final yeniMasraf = MasrafKalemi(
        belgeUrl: _duzenlenenIndex != null 
            ? _eklenenBelgeler[_duzenlenenIndex!].belgeUrl 
            : null, // Yeni belge için URL alanı
        masrafCesidi: _secilenMasrafCesidi!,
        tarih: _secilenTarih!,
        fisNo: _fisNoController.text,
        firmaAdi: _firmaAdiController.text,
        tutar: double.tryParse(_tutarController.text) ?? 0.0,
        kdvOrani: _secilenKdvOrani!,
        paraBirimi: _secilenParaBirimi!,
        aciklama: _aciklamaController.text,
        masrafYapilanKisiler: List.from(_masrafYapilanKisiler),
      );
      setState(() {
        if (_duzenlenenIndex != null) {
          _eklenenBelgeler[_duzenlenenIndex!] = yeniMasraf;
        } else {
          _eklenenBelgeler.add(yeniMasraf);
        }
      });
      _formuTemizle();
    }
  }
  
  void _masrafiDuzenle(int index) {
    final masraf = _eklenenBelgeler[index];
    setState(() {
      _tarihController.text = DateFormat('dd/MM/yyyy').format(masraf.tarih);
      _fisNoController.text = masraf.fisNo;
      _firmaAdiController.text = masraf.firmaAdi;
      _tutarController.text = masraf.tutar.toString();
      //_kdvOraniController.text = masraf.kdvOrani.toString();
      _aciklamaController.text = masraf.aciklama;
      _masrafYapilanKisiler.clear();
      _masrafYapilanKisiler.addAll(masraf.masrafYapilanKisiler);
      _secilenMasrafCesidi = masraf.masrafCesidi;
      _secilenParaBirimi = masraf.paraBirimi;
      _secilenKdvOrani = masraf.kdvOrani;
      _secilenTarih = masraf.tarih;
      _duzenlenenIndex = index;
    });
  }

  void _masraflariGonder() {
    if (_secilenSeyahat == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Lütfen ilgili seyahati seçin!'), backgroundColor: Colors.orange));
      return;
    }
    if (_eklenenBelgeler.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Lütfen en az bir masraf belgesi ekleyin!'), backgroundColor: Colors.orange));
      return;
    }

    // DİKKAT: TravelRequest oluşturma mantığı tamamen düzeltildi.
    // Artık girilen masraf kalemleri kaybolmuyor.
    final masrafTalebi = TravelRequest(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      requestType: RequestType.masrafKapatma, // Enum kullanılıyor
      kalkisYeri: _secilenSeyahat!.kalkisYeri, // İlgili seyahatin bilgileri referans olarak atanıyor
      varisYeri: _secilenSeyahat!.varisYeri,
      baslangicTarihi: _secilenSeyahat!.baslangicTarihi,
      bitisTarihi: _secilenSeyahat!.bitisTarihi,
      masraflar: _eklenenBelgeler, // EN ÖNEMLİ DÜZELTME: Eklenen masraflar listeye atanıyor.
    );

    widget.onSave(masrafTalebi);
    Navigator.of(context).pop();
  }

  List<Widget> _buildTotalSummaryCards() {
    if (_eklenenBelgeler.isEmpty) return [];

    final Map<String, double> totals = {};
    for (var masraf in _eklenenBelgeler) {
      totals.update(masraf.paraBirimi, (value) => value + masraf.tutar, ifAbsent: () => masraf.tutar);
    }

    final List<Widget> summaryCards = [];
    totals.forEach((birim, toplam) {
      String symbol = birim == 'TRY' ? '₺' : (birim == 'USD' ? '\$' : '€');
      summaryCards.add(
        Card(
          elevation: 2,
          child: ListTile(
            title: Text('Toplam Masraf ($birim)', style: const TextStyle(fontWeight: FontWeight.bold)),
            trailing: Text(
              '${toplam.toStringAsFixed(2)} $symbol',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.green),
            ),
          ),
        ),
      );
    });

    return summaryCards;
  }
  
  void _showAttachmentOptions() {
    showModalBottomSheet(
      context: context,
      builder: (ctx) {
        return SafeArea(
          child: Wrap(
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Galeriden Seç'),
                onTap: () {
                  // TODO: Galeri açma fonksiyonu eklenecek
                  Navigator.of(ctx).pop();
                },
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('Fotoğraf Çek'),
                onTap: () {
                  // TODO: Kamera açma fonksiyonu eklenecek
                  Navigator.of(ctx).pop();
                },
              ),
            ],
          ),
        );
      },
    );
  }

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
        _masrafYapilanKisiler.add(result);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Masraf Kapatma'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            DropdownButtonFormField<TravelRequest>(
              value: _secilenSeyahat,
              hint: const Text('İlgili Seyahati Seçiniz'),
              decoration: const InputDecoration(prefixIcon: Icon(Icons.map_outlined)),
              // DİKKAT: Filtreleme enum ile yapılıyor
              items: widget.mevcutPlanlar
                  .where((plan) => plan.requestType == RequestType.seyahatPlani)
                  .map((seyahat) => DropdownMenuItem(
                        value: seyahat,
                        child: Text('${seyahat.kalkisYeri} → ${seyahat.varisYeri} (${seyahat.seyahatAciklamasi})'),
                      ))
                  .toList(),
              onChanged: (value) => setState(() => _secilenSeyahat = value),
              validator: (value) => value == null ? 'Lütfen bir seyahat seçin' : null,
            ),
            const SizedBox(height: 24),
            _buildSectionTitle(_duzenlenenIndex == null ? 'Yeni Masraf Ekle' : 'Masrafı Düzenle'),
            OutlinedButton.icon(
              icon: const Icon(Icons.upload_file),
              label: const Text('Belge Yükle veya Fotoğraf Çek'),
              onPressed: _showAttachmentOptions,
            ),
            _buildDropdown(hint: 'Masraf Çeşidi', value: _secilenMasrafCesidi, items: ['Akaryakıt', 'Yemek', 'Konaklama', 'Ulaşım', 'Diğer'], onChanged: (val) => setState(() => _secilenMasrafCesidi = val)),
            TextFormField(
              controller: _tarihController,
              decoration: const InputDecoration(labelText: 'Tarih', suffixIcon: Icon(Icons.calendar_today)),
              readOnly: true,
              onTap: () async {
                final pickedDate = await showDatePicker(context: context, initialDate: DateTime.now(), firstDate: DateTime(2020), lastDate: DateTime.now());
                if (pickedDate != null) {
                  setState(() {
                    _secilenTarih = pickedDate;
                    _tarihController.text = DateFormat('dd/MM/yyyy').format(pickedDate);
                  });
                }
              },
              validator: (value) => value!.isEmpty ? 'Tarih seçmek zorunludur' : null,
            ),
            TextFormField(
              controller: _fisNoController,
              decoration: const InputDecoration(labelText: 'Fiş / Fatura No'),
              validator: (value) => value!.isEmpty ? 'Bu alan zorunludur' : null,
            ),
            TextFormField(
              controller: _firmaAdiController,
              decoration: const InputDecoration(labelText: 'Firma Adı'),
              validator: (value) => value!.isEmpty ? 'Bu alan zorunludur' : null,
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 3,
                  child: TextFormField(
                    controller: _tutarController,
                    decoration: InputDecoration(labelText: 'Tutar (${_secilenParaBirimi ?? 'TRY'})'),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}'))],
                    validator: (value) => value!.isEmpty ? 'Zorunlu' : null,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: _buildDropdown(
                    hint: 'Birim',
                    value: _secilenParaBirimi,
                    items: ['TRY', 'USD', 'EUR'],
                    onChanged: (val) => setState(() => _secilenParaBirimi = val),
                  ),
                ),
              ],
            ),
            
           DropdownButtonFormField<int>(
              decoration: const InputDecoration(labelText: 'KDV Oranı (%)'),
              value: _secilenKdvOrani,
              items: [0, 1, 10, 20]
                  .map((oran) => DropdownMenuItem(
                        value: oran,
                        child: Text('%$oran'),
                      ))
                  .toList(),
              onChanged: (value) {
                setState(() {
                  _secilenKdvOrani = value;
                });
              },
              validator: (value) => value == null ? 'Zorunlu' : null,
            ),
            const SizedBox(height: 16),
            _buildSectionTitle('Masrafı Birlikte Yaptığın Kişiler'),
            Wrap(
              spacing: 8.0,
              runSpacing: 4.0,
              children: _masrafYapilanKisiler.asMap().entries.map((entry) {
                int index = entry.key;
                String kisi = entry.value;
                return Chip(
                  label: Text(kisi),
                  onDeleted: () => setState(() => _masrafYapilanKisiler.removeAt(index)),
                );
              }).toList(),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                icon: const Icon(Icons.add),
                label: const Text('Kişi Ekle'),
                onPressed: _showKisiEkleDialog,
              ),
            ),
            TextField(
              controller: _aciklamaController,
              decoration: const InputDecoration(labelText: 'Açıklama', alignLabelWithHint: true),
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              icon: Icon(_duzenlenenIndex == null ? Icons.add : Icons.check),
              label: Text(_duzenlenenIndex == null ? 'Masrafı Ekle' : 'Masrafı Güncelle'),
              onPressed: _kaydetVeyaGuncelle,
            ),
            if (_duzenlenenIndex != null)
              TextButton(onPressed: _formuTemizle, child: const Text('Yeni Ekleme Moduna Geç')),
            const SizedBox(height: 32),
            _buildSectionTitle('Eklenen Belgeler'),
            _eklenenBelgeler.isEmpty
                ? const Center(child: Padding(padding: EdgeInsets.all(16.0), child: Text('Henüz belge eklenmedi.', style: TextStyle(color: Colors.grey))))
                : Column(
                    children: _eklenenBelgeler.asMap().entries.map((entry) {
                      int index = entry.key;
                      MasrafKalemi masraf = entry.value;
                      String subtitleText = '${masraf.firmaAdi} - ${masraf.tutar.toStringAsFixed(2)} ${masraf.paraBirimi}';
                      if (masraf.masrafYapilanKisiler.isNotEmpty) {
                        subtitleText += '\nBirlikte: ${masraf.masrafYapilanKisiler.join(", ")}';
                      }
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: const Icon(Icons.description_outlined), // Belge ikonu eklendi
                          title: Text('${masraf.masrafCesidi} (${DateFormat('dd/MM/yy').format(masraf.tarih)})'),
                          subtitle: Text(subtitleText),
                          isThreeLine: masraf.masrafYapilanKisiler.isNotEmpty,
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(icon: const Icon(Icons.edit_outlined, color: Colors.blue), onPressed: () => _masrafiDuzenle(index)),
                              IconButton(icon: const Icon(Icons.delete_outline, color: Colors.red), onPressed: () => setState(() => _eklenenBelgeler.removeAt(index))),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
            const SizedBox(height: 32),
            ..._buildTotalSummaryCards(),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _masraflariGonder,
              child: const Text('Masraf Kapama Talebi Oluştur'),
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
      padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 4.0),
      child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
    );
  }

  Widget _buildDropdown({required String hint, String? value, required List<String> items, required Function(String?) onChanged}) {
    return DropdownButtonFormField<String>(
      decoration: InputDecoration(labelText: hint),
      value: value,
      items: items.map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
      onChanged: onChanged,
      validator: (value) => value == null ? 'Bu alan zorunludur' : null,
    );
  }
}

