/// Masraf kapatma ekranında girilen her bir harcama kaleminin
/// tüm detaylarını tutan model sınıfı.
class MasrafKalemi {
  final String? belgeUrl; // Yüklenecek belgenin yolu veya URL'si için
  final String masrafCesidi;
  final DateTime tarih;
  final String fisNo;
  final String firmaAdi;
  final double tutar;
  final int kdvOrani;
  final String paraBirimi;
  final String aciklama;
  final List<String> masrafYapilanKisiler;

  MasrafKalemi({
    this.belgeUrl,
    required this.masrafCesidi,
    required this.tarih,
    required this.fisNo,
    required this.firmaAdi,
    required this.tutar,
    required this.kdvOrani,
    required this.paraBirimi,
    required this.aciklama,
    required this.masrafYapilanKisiler,
  });
}
