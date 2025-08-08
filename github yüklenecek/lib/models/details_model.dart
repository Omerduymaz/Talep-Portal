class KargoDetails {
  final double agirlik;
  final String turu;

  KargoDetails({required this.agirlik, required this.turu});
}

class KonaklamaDetails {
  final DateTime girisTarihi;
  final DateTime cikisTarihi;
  final String sehir;
  KonaklamaDetails({ required this.girisTarihi, required this.cikisTarihi, required this.sehir });
}

class UcakDetails {
  final String kalkisYeri;
  final String varisYeri;
  final DateTime tarih;
  UcakDetails({ required this.kalkisYeri, required this.varisYeri, required this.tarih });
}

class AvansDetails {
  final double tutar;
  final String paraBirimi;
  final String neden;
  final DateTime talepTarihi; // Bu alanın eklenmiş olması gerekiyor

  AvansDetails({
    required this.tutar,
    required this.paraBirimi,
    required this.neden,
    required this.talepTarihi, // Constructor'da da olması gerekiyor
  });
}

class AracDetails {
  final String surucuTipi;
  final String surucuAdi;
  AracDetails({ required this.surucuTipi, required this.surucuAdi });
}

class TransferDetails {
  final DateTime transferDateTime;
  TransferDetails({ required this.transferDateTime });
}
