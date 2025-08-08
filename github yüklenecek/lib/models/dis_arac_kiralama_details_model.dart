/// Sadece dış araç kiralama taleplerine özel detayları tutan model.
class DisAracKiralamaDetails {
  final DateTime alinmaTarihi;
  final DateTime iadeTarihi;
  final String alinacakIl;
  final String birakilacakIl;
  final String seyahatAmaci;
  final String? katilacakKisiler;

  DisAracKiralamaDetails({
    required this.alinmaTarihi,
    required this.iadeTarihi,
    required this.alinacakIl,
    required this.birakilacakIl,
    required this.seyahatAmaci,
    this.katilacakKisiler,
  });
}
