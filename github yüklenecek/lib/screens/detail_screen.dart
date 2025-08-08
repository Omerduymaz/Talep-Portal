import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/travel_request_model.dart';
import '../models/enums.dart';
import '../models/approval_step_model.dart';

class DetailScreen extends StatelessWidget {
  final TravelRequest request;
  const DetailScreen({super.key, required this.request});

  String _getReadableStatus(RequestStatus status) {
    switch (status) {
      case RequestStatus.onayBekliyor: return 'Onay Bekliyor';
      case RequestStatus.onaylandi: return 'Onaylandı';
      case RequestStatus.reddedildi: return 'Reddedildi';
      case RequestStatus.odemeBekliyor: return 'Ödeme Bekliyor';
      case RequestStatus.tamamlandi: return 'Tamamlandı';
      case RequestStatus.iptalEdildi: return 'İptal Edildi';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Talep Detayları')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (request.approvalHistory.isNotEmpty)
            _buildApprovalHistoryCard(context, request.approvalHistory),

          if (request.requestType == RequestType.avansTalebi)
            _buildDetailCard(
              'Avans Talep Detayları',
              [
                _buildDetailRow('Talep Tarihi:', request.avans != null ? DateFormat('dd/MM/yyyy').format(request.avans!.talepTarihi) : '-'),
                _buildDetailRow('Talep Edilen Tutar:', '${request.avans?.tutar.toStringAsFixed(2) ?? 0} ${request.avans?.paraBirimi ?? ''}'),
                _buildDetailRow('Talep Nedeni:', request.avans?.neden ?? 'Belirtilmemiş'),
                _buildDetailRow('Durum:', _getReadableStatus(request.status)),
              ],
            )
          else if (request.requestType == RequestType.masrafKapatma)
             _buildDetailCard(
              'Masraf Kapatma Detayları',
              [
                _buildDetailRow('İlgili Seyahat:', '${request.kalkisYeri ?? ''} → ${request.varisYeri ?? ''}'),
                _buildDetailRow('Durum:', _getReadableStatus(request.status)),
              ],
            )
          else if (request.requestType == RequestType.disAracKiralama)
             _buildDetailCard(
              'Dış Araç Kiralama Detayları',
              [
                _buildDetailRow('Alınacak İl:', request.disAracKiralamaDetayi?.alinacakIl ?? '-'),
                _buildDetailRow('Bırakılacak İl:', request.disAracKiralamaDetayi?.birakilacakIl ?? '-'),
                _buildDetailRow('Alınma Tarihi:', request.disAracKiralamaDetayi != null ? DateFormat('dd/MM/yy HH:mm').format(request.disAracKiralamaDetayi!.alinmaTarihi) : '-'),
                _buildDetailRow('İade Tarihi:', request.disAracKiralamaDetayi != null ? DateFormat('dd/MM/yy HH:mm').format(request.disAracKiralamaDetayi!.iadeTarihi) : '-'),
                _buildDetailRow('Seyahat Amacı:', request.disAracKiralamaDetayi?.seyahatAmaci ?? '-'),
                _buildDetailRow('Katılımcılar:', request.disAracKiralamaDetayi?.katilacakKisiler ?? 'Yalnız'),
                _buildDetailRow('Durum:', _getReadableStatus(request.status)),
              ],
            )
          else 
            _buildDetailCard(
              'Genel Bilgiler',
              [
                _buildDetailRow('Paylaşım Durumu:', request.isSharedTravel ? 'Paylaşımlı Seyahat' : 'Bireysel Seyahat'),
                _buildDetailRow('Talep Nedeni:', request.seyahatAciklamasi ?? 'Belirtilmemiş'),
                _buildDetailRow('Rota:', '${request.kalkisYeri ?? ''} → ${request.varisYeri ?? ''}'),
                _buildDetailRow('Başlangıç:', request.baslangicTarihi != null ? DateFormat('dd/MM/yyyy HH:mm').format(request.baslangicTarihi!) : '-'),
                _buildDetailRow('Bitiş:', request.bitisTarihi != null ? DateFormat('dd/MM/yyyy HH:mm').format(request.bitisTarihi!) : '-'),
                _buildDetailRow('Durum:', _getReadableStatus(request.status)),
              ],
            ),
          
          // HATA GİDERİLDİ: kargoAgirlik -> kargoDetails.agirlik olarak düzeltildi
          if (request.kargoDetails != null)
            _buildDetailCard('Kargo Bilgileri', [
              _buildDetailRow('Kargo Türü:', request.kargoDetails!.turu),
              _buildDetailRow('Kargo Ağırlığı:', '${request.kargoDetails!.agirlik} kg'),
            ]),

          if (request.requestType == RequestType.seyahatPlani) ...[
            if (request.konaklamaList.isNotEmpty)
              _buildDetailTableCard(
                'Konaklama Detayları',
                ['Giriş', 'Çıkış', 'Şehir'],
                request.konaklamaList.map((item) => [
                  DateFormat('dd/MM/yy').format(item.girisTarihi),
                  DateFormat('dd/MM/yy').format(item.cikisTarihi),
                  item.sehir,
                ]).toList(),
              ),

            if (request.ucakList.isNotEmpty)
              _buildDetailTableCard(
                'Uçak Detayları',
                ['Kalkış', 'Varış', 'Tarih'],
                request.ucakList.map((item) => [
                  item.kalkisYeri,
                  item.varisYeri,
                  DateFormat('dd/MM/yy HH:mm').format(item.tarih),
                ]).toList(),
              ),

            if (request.havuzAraci != null)
              _buildDetailCard('Havuz Aracı', [_buildDetailRow('Sürücü:', request.havuzAraci!.surucuAdi)]),
            
            if (request.kendiAracimla != null)
              _buildDetailCard('Kendi Aracımla', [_buildDetailRow('Sürücü:', request.kendiAracimla!.surucuAdi)]),

            if (request.avans != null)
              _buildDetailCard('Avans', [
                _buildDetailRow('Tutar:', '${request.avans!.tutar.toStringAsFixed(2)} ${request.avans!.paraBirimi}'),
                _buildDetailRow('Neden:', request.avans!.neden),
              ]),

            if (request.transfer != null)
              _buildDetailCard('Havaalanı Transfer', [_buildDetailRow('Tarih:', DateFormat('dd/MM/yy HH:mm').format(request.transfer!.transferDateTime))]),

            if (request.gorevlendirme)
              _buildDetailCard('Ek Bilgi', [_buildDetailRow('Görevlendirme:', 'Talep Edildi')]),
          ]
        ],
      ),
    );
  }

  Widget _buildApprovalHistoryCard(BuildContext context, List<ApprovalStep> history) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Onay Akışı', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            ...history.map((step) => _buildStepTile(context, step)).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildStepTile(BuildContext context, ApprovalStep step) {
    IconData iconData = Icons.help_outline;
    Color iconColor = Colors.grey;
    String statusText = 'Bilinmiyor';

    switch (step.status) {
      case ApprovalStatus.onaylandi:
        iconData = Icons.check_circle;
        iconColor = Colors.green;
        statusText = 'Onayladı';
        break;
      case ApprovalStatus.reddedildi:
        iconData = Icons.cancel;
        iconColor = Colors.red;
        statusText = 'Reddetti';
        break;
      case ApprovalStatus.bekleniyor:
        iconData = Icons.hourglass_empty;
        iconColor = Colors.orange;
        statusText = 'Onay Bekliyor';
        break;
      case ApprovalStatus.iptalEdildi:
        iconData = Icons.do_not_disturb_on;
        iconColor = Colors.grey.shade700;
        statusText = 'İptal Etti';
        break;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(iconData, color: iconColor, size: 28),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${step.approverName} ($statusText)',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  DateFormat('dd/MM/yyyy HH:mm').format(step.timestamp),
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                ),
                if (step.comment != null && step.comment!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4.0),
                    child: Text(
                      '"${step.comment}"',
                      style: TextStyle(fontStyle: FontStyle.italic, color: Colors.grey.shade700),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailCard(String title, List<Widget> children) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const Divider(height: 20),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
     return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: Colors.grey.shade600)),
          const SizedBox(width: 8),
          Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w500), textAlign: TextAlign.right)),
        ],
      ),
    );
  }

  Widget _buildDetailTableCard(String title, List<String> headers, List<List<String>> rows) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Table(
              border: TableBorder.all(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(4)),
              children: [
                TableRow(
                  decoration: BoxDecoration(color: Colors.grey.shade100),
                  children: headers.map((header) => Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Text(header, style: const TextStyle(fontWeight: FontWeight.bold), textAlign: TextAlign.center),
                  )).toList(),
                ),
                ...rows.map((row) => TableRow(
                  children: row.map((cell) => Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Text(cell, textAlign: TextAlign.center),
                  )).toList(),
                )),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
