import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/travel_request_model.dart';
import '../models/details_model.dart';
import '../models/enums.dart';
import '../models/approval_step_model.dart';
import '../models/dis_arac_kiralama_details_model.dart';
import '../models/masraf_kalemi_model.dart';
import 'detail_screen.dart';
import 'request_form_screen.dart';
import 'masraf_kapatma_screen.dart';
import 'avans_talep_screen.dart';
import 'gecmis_islemler_screen.dart';
import 'dis_arac_kiralama_screen.dart';
import 'yemek_talep_screen.dart';
import 'reports_screen.dart';
import 'shared_trip_marketplace_screen.dart';

enum HomeView { split, active, approved }

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  HomeView _currentView = HomeView.split;
   void _openSharedTripMarketplace(BuildContext context) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => SharedTripMarketplaceScreen(
        allRequests: _travelRequests,
        onSave: _addTravelRequest,
      ),
    ));
  }

  final List<TravelRequest> _travelRequests = [
    // ... Diğer test verileri ...
    TravelRequest(
      id: '5',
      requestType: RequestType.disAracKiralama,
      status: RequestStatus.onaylandi,
      disAracKiralamaDetayi: DisAracKiralamaDetails(
        alinmaTarihi: DateTime.now().add(const Duration(days: 10)),
        iadeTarihi: DateTime.now().add(const Duration(days: 12)),
        alinacakIl: 'Ankara',
        birakilacakIl: 'Ankara',
        seyahatAmaci: 'Bayi Toplantısı',
        katilacakKisiler: 'Ahmet Yılmaz, Ayşe Kaya'
      ),
    ),
     TravelRequest(
      id: '10',
      requestType: RequestType.masrafKapatma,
      status: RequestStatus.tamamlandi,
      kalkisYeri: 'İstanbul',
      varisYeri: 'Ankara',
      baslangicTarihi: DateTime.now().subtract(const Duration(days: 20)),
      masraflar: [
        MasrafKalemi(masrafCesidi: 'Yakıt', tutar: 1550.75, tarih: DateTime.now(), fisNo: 'F1', firmaAdi: 'Petrol Ofisi', kdvOrani: 18, paraBirimi: 'TRY', aciklama: 'Gidiş yakıtı', masrafYapilanKisiler: []),
        MasrafKalemi(masrafCesidi: 'Yemek', tutar: 850.00, tarih: DateTime.now(), fisNo: 'F2', firmaAdi: 'Restoran A.Ş.', kdvOrani: 8, paraBirimi: 'TRY', aciklama: 'Müşteri yemeği', masrafYapilanKisiler: ['Ahmet Yılmaz']),
        MasrafKalemi(masrafCesidi: 'Konaklama', tutar: 3200.00, tarih: DateTime.now(), fisNo: 'F3', firmaAdi: 'Ankara Otel', kdvOrani: 8, paraBirimi: 'TRY', aciklama: '2 gece konaklama', masrafYapilanKisiler: []),
      ]
    ),
       TravelRequest(
      id: '12',
      requestType: RequestType.seyahatPlani,
      seyahatAciklamasi: 'Fuar Katılımı',
      kalkisYeri: 'İzmir',
      varisYeri: 'Antalya',
      status: RequestStatus.reddedildi, // YENİ: Reddedilmiş test verisi eklendi
    ),
    TravelRequest(
      id: '11',
      requestType: RequestType.masrafKapatma,
      status: RequestStatus.tamamlandi,
      kalkisYeri: 'İzmir',
      varisYeri: 'Antalya',
      baslangicTarihi: DateTime.now().subtract(const Duration(days: 45)),
      masraflar: [
        MasrafKalemi(masrafCesidi: 'Yakıt', tutar: 1800.50, tarih: DateTime.now(), fisNo: 'F4', firmaAdi: 'Shell', kdvOrani: 18, paraBirimi: 'TRY', aciklama: 'Dönüş yakıtı', masrafYapilanKisiler: []),
        MasrafKalemi(masrafCesidi: 'Diğer', tutar: 500.00, tarih: DateTime.now(), fisNo: 'F5', firmaAdi: 'Kırtasiye', kdvOrani: 18, paraBirimi: 'TRY', aciklama: 'Toplantı materyalleri', masrafYapilanKisiler: []),
        MasrafKalemi(masrafCesidi: 'Yemek', tutar: 450.00, tarih: DateTime.now(), fisNo: 'F6', firmaAdi: 'Cafe', kdvOrani: 8, paraBirimi: 'TRY', aciklama: 'Öğle yemeği', masrafYapilanKisiler: []),
      ]
    ),
  ];

  void _addTravelRequest(TravelRequest request) {
    setState(() {
      request.status = RequestStatus.onayBekliyor;
      _travelRequests.insert(0, request);
    });
  }

  void _openAddRequestForm(BuildContext context) { Navigator.of(context).push(MaterialPageRoute(builder: (_) => RequestFormScreen(onSave: _addTravelRequest))); }
  void _openMasrafKapatma(BuildContext context) { Navigator.of(context).push(MaterialPageRoute(builder: (_) => MasrafKapatmaScreen(onSave: _addTravelRequest, mevcutPlanlar: _travelRequests))); }
  void _openAvansTalep(BuildContext context) { Navigator.of(context).push(MaterialPageRoute(builder: (_) => AvansTalepScreen(onSave: _addTravelRequest))); }
  void _openGecmisIslemler(BuildContext context) { Navigator.of(context).push(MaterialPageRoute(builder: (_) => GecmisIslemlerScreen(tumTalepler: _travelRequests))); }
  void _openDisAracKiralama(BuildContext context) { Navigator.of(context).push(MaterialPageRoute(builder: (_) => DisAracKiralamaScreen(onSave: _addTravelRequest))); }
  void _openYemekTalep(BuildContext context) { Navigator.of(context).push(MaterialPageRoute(builder: (_) => YemekTalepScreen(onSave: _addTravelRequest))); }
  void _openRaporlar(BuildContext context) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => ReportsScreen(allRequests: _travelRequests)));
  }

  String _getReadableStatus(RequestStatus status) {
    switch (status) {
      case RequestStatus.onayBekliyor:
        return 'Onay Bekliyor';
      case RequestStatus.onaylandi:
        return 'Onaylandı';
      case RequestStatus.reddedildi:
        return 'Reddedildi';
      case RequestStatus.odemeBekliyor:
        return 'Ödeme Bekliyor';
      case RequestStatus.tamamlandi:
        return 'Tamamlandı';
      case RequestStatus.iptalEdildi:
        return 'İptal Edildi';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: _buildDrawer(),
      appBar: AppBar(
        title: Text(_getAppBarTitle()),
        leading: _currentView != HomeView.split
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => setState(() => _currentView = HomeView.split),
              )
            : null,
      ),
      body: _buildBody(),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openAddRequestForm(context),
        child: const Icon(Icons.add),
        tooltip: 'Yeni Plan Oluştur',
      ),
    );
  }

  String _getAppBarTitle() {
    switch (_currentView) {
      case HomeView.split:
        return 'Ana Sayfa';
      case HomeView.active:
        return 'Bekleyenler';
      case HomeView.approved:
        return 'Tamamlananlar';
    }
  }

  Widget _buildBody() {
    final bekleyenTalepler = _travelRequests.where((t) => t.status == RequestStatus.onayBekliyor || t.status == RequestStatus.odemeBekliyor).toList();
    final tamamlananTalepler = _travelRequests.where((t) => t.status != RequestStatus.onayBekliyor && t.status != RequestStatus.odemeBekliyor).toList();

    switch (_currentView) {
      case HomeView.active:
        return _buildRequestCategory('Bekleyenler', bekleyenTalepler, false);
      case HomeView.approved:
        return _buildRequestCategory('Tamamlananlar', tamamlananTalepler, false);
      case HomeView.split:
      default:
        // DEĞİŞİKLİK: Row, Column olarak değiştirildi ve araya Divider eklendi.
        return Column(
          children: [
            Expanded(
              child: _buildRequestCategory(
                'Bekleyenler',
                bekleyenTalepler,
                true,
                onTap: () => setState(() => _currentView = HomeView.active),
              ),
            ),
            const Divider(height: 1, thickness: 1),
            Expanded(
              child: _buildRequestCategory(
                'Tamamlananlar',
                tamamlananTalepler,
                true,
                onTap: () => setState(() => _currentView = HomeView.approved),
              ),
            ),
          ],
        );
    }
  }

  Widget _buildRequestCategory(String title, List<TravelRequest> requests, bool isSplitView, {VoidCallback? onTap}) {
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                if (isSplitView) const Icon(Icons.fullscreen, color: Colors.grey),
              ],
            ),
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: requests.isEmpty
              ? Center(child: Text('Burada gösterilecek talep yok.', style: TextStyle(color: Colors.grey.shade600)))
              : ListView.builder(
                  itemCount: requests.length,
                  itemBuilder: (ctx, index) {
                    final request = requests[index];
                    return _buildRequestListItem(request);
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildRequestListItem(TravelRequest request) {
    IconData iconData;
    String titleText;
    String subtitleText;

    switch (request.requestType) {
      case RequestType.avansTalebi:
        iconData = Icons.request_quote;
        titleText = 'Avans Talebi';
        subtitleText = '${request.avans?.tutar ?? 0} ${request.avans?.paraBirimi ?? ''} - ${request.avans != null ? DateFormat('dd/MM/yy').format(request.avans!.talepTarihi) : ''}';
        break;
      case RequestType.masrafKapatma:
        iconData = Icons.receipt_long;
        titleText = 'Masraf Kapatma';
        subtitleText = '${request.kalkisYeri ?? ''} → ${request.varisYeri ?? ''}';
        break;
      case RequestType.disAracKiralama:
        iconData = Icons.car_rental;
        titleText = 'Dış Araç Kiralama';
        subtitleText = '${request.disAracKiralamaDetayi?.alinacakIl ?? ''} → ${request.disAracKiralamaDetayi?.birakilacakIl ?? ''}';
        break;
      case RequestType.yemekTalebi:
        iconData = Icons.restaurant;
        titleText = 'Yemek Talebi';
        subtitleText = 'Lokasyon: ${request.kalkisYeri ?? ''}';
        break;
      case RequestType.seyahatPlani:
      default:
        iconData = Icons.flight_takeoff;
        titleText = '${request.kalkisYeri ?? ''} → ${request.varisYeri ?? ''}';
        subtitleText = request.seyahatAciklamasi ?? 'Seyahat Planı';
        break;
    }

    Color statusColor;
    switch(request.status) {
      case RequestStatus.onaylandi:
      case RequestStatus.tamamlandi:
        statusColor = Colors.green;
        break;
      case RequestStatus.reddedildi:
      case RequestStatus.iptalEdildi:
        statusColor = Colors.red;
        break;
      default:
        statusColor = Colors.orange;
    }

    return ListTile(
      leading: Icon(iconData, color: Theme.of(context).primaryColor),
      title: Text(titleText),
      subtitle: Text(subtitleText, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: Chip(
        label: Text(
          _getReadableStatus(request.status),
          style: const TextStyle(color: Colors.white, fontSize: 11)
        ),
        backgroundColor: statusColor,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      ),
      onTap: () {
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => DetailScreen(request: request)));
      },
    );
  }

  Drawer _buildDrawer() {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(color: Theme.of(context).primaryColor),
            child: const Text('Eksim Seyahat', style: TextStyle(color: Colors.white, fontSize: 24)),
          ),
          ListTile(leading: const Icon(Icons.add_circle_outline), title: const Text('Yeni Plan Oluştur'), onTap: () { Navigator.pop(context); _openAddRequestForm(context); }),
          ListTile(leading: const Icon(Icons.group_work_outlined), title: const Text('Paylaşımlı Seyahatler'), onTap: () { Navigator.pop(context); _openSharedTripMarketplace(context); }),
          ListTile(leading: const Icon(Icons.receipt_long_outlined), title: const Text('Masraf Kapatma'), onTap: () { Navigator.pop(context); _openMasrafKapatma(context); }),
          ListTile(leading: const Icon(Icons.request_quote_outlined), title: const Text('Avans Talebi'), onTap: () { Navigator.pop(context); _openAvansTalep(context); }),
          ListTile(leading: const Icon(Icons.car_rental_outlined), title: const Text('Dış Araç Kiralama'), onTap: () { Navigator.pop(context); _openDisAracKiralama(context); }),
          ListTile(leading: const Icon(Icons.restaurant_outlined), title: const Text('Yemek Talebi'), onTap: () { Navigator.pop(context); _openYemekTalep(context); }),
          const Divider(),
          ListTile(leading: const Icon(Icons.pie_chart_outline), title: const Text('Raporlar'), onTap: () { Navigator.pop(context); _openRaporlar(context); }),
          ListTile(leading: const Icon(Icons.history_outlined), title: const Text('Geçmiş İşlemlerim'), onTap: () { Navigator.pop(context); _openGecmisIslemler(context); }),
        ],
      ),
    );
  }
}
