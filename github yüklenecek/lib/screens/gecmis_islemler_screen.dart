import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/travel_request_model.dart';
import '../models/enums.dart';
import 'detail_screen.dart';

class GecmisIslemlerScreen extends StatelessWidget {
  final List<TravelRequest> tumTalepler;

  const GecmisIslemlerScreen({super.key, required this.tumTalepler});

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
    final gecmisTalepler = tumTalepler
        .where((talep) =>
            talep.status == RequestStatus.onaylandi ||
            talep.status == RequestStatus.reddedildi ||
            talep.status == RequestStatus.tamamlandi ||
            talep.status == RequestStatus.iptalEdildi)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Geçmiş İşlemler'),
      ),
      body: gecmisTalepler.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history_toggle_off, size: 80, color: Colors.grey.shade400),
                  const SizedBox(height: 20),
                  const Text(
                    'Henüz tamamlanmış bir işleminiz yok.',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: gecmisTalepler.length,
              itemBuilder: (ctx, index) {
                final request = gecmisTalepler[index];
                
                IconData iconData;
                Color iconBgColor;
                Color iconColor;
                String titleText;
                String subtitleText;

                switch (request.requestType) {
                  case RequestType.avansTalebi:
                    iconData = Icons.request_quote;
                    iconBgColor = Colors.green.shade100;
                    iconColor = Colors.green.shade700;
                    titleText = 'Avans Talebi';
                    subtitleText = '${request.avans?.tutar ?? 0} ${request.avans?.paraBirimi ?? ''}';
                    break;
                  case RequestType.masrafKapatma:
                    iconData = Icons.receipt_long;
                    iconBgColor = Colors.blue.shade100;
                    iconColor = Colors.blue.shade700;
                    titleText = 'Masraf Kapatma';
                    subtitleText = '${request.kalkisYeri ?? ''} → ${request.varisYeri ?? ''}';
                    break;
                  case RequestType.disAracKiralama:
                    iconData = Icons.car_rental;
                    iconBgColor = Colors.purple.shade100;
                    iconColor = Colors.purple.shade700;
                    titleText = 'Dış Araç Kiralama';
                    subtitleText = '${request.disAracKiralamaDetayi?.alinacakIl ?? ''} - ${request.disAracKiralamaDetayi?.iadeTarihi != null ? DateFormat('dd/MM/yy').format(request.disAracKiralamaDetayi!.iadeTarihi) : ''}';
                    break;
                  case RequestType.yemekTalebi:
                     iconData = Icons.restaurant;
                    iconBgColor = Colors.orange.shade100;
                    iconColor = Colors.orange.shade700;
                    titleText = 'Yemek Talebi';
                    subtitleText = request.yemekDetayi?.lokasyon ?? '';
                    break;
                  case RequestType.seyahatPlani:
                  default:
                    iconData = Icons.flight_takeoff;
                    iconBgColor = Theme.of(context).colorScheme.primary.withOpacity(0.1);
                    iconColor = Theme.of(context).colorScheme.primary;
                    titleText = '${request.kalkisYeri ?? ''} → ${request.varisYeri ?? ''}';
                    subtitleText = request.seyahatAciklamasi ?? 'Seyahat Planı';
                    break;
                }

                return Card(
                  elevation: 2,
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
                    leading: CircleAvatar(
                      backgroundColor: iconBgColor,
                      child: Icon(iconData, color: iconColor),
                    ),
                    title: Text(titleText, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(subtitleText),
                    trailing: Chip(
                      label: Text(
                        _getReadableStatus(request.status),
                        style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)
                      ),
                      backgroundColor: request.status == RequestStatus.onaylandi || request.status == RequestStatus.tamamlandi
                          ? Colors.green
                          : Colors.red,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                    ),
                    onTap: () {
                      Navigator.of(context).push(MaterialPageRoute(builder: (_) => DetailScreen(request: request)));
                    },
                  ),
                );
              },
            ),
    );
  }
}
