import 'shared_travel_models.dart';

/// Paylaşımlı seyahat pazar yerinde listelenen bir seyahat ilanını temsil eder.
class SharedTripListing {
  final String id;
  final String kalkisYeri;
  final String varisYeri;
  final DateTime seyahatTarihi;
  final int mevcutKoltuk;
  final int toplamKoltuk;
  final SharedTravelProfile surucu;

  const SharedTripListing({
    required this.id,
    required this.kalkisYeri,
    required this.varisYeri,
    required this.seyahatTarihi,
    required this.mevcutKoltuk,
    required this.toplamKoltuk,
    required this.surucu,
  });
}
