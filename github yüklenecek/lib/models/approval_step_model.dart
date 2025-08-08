/// Onay akışındaki bir adımın durumunu belirtir.
enum ApprovalStatus {
  onaylandi,
  reddedildi,
  bekleniyor,
  iptalEdildi, // YENİ: İptal durumu eklendi
}

/// Bir seyahat talebinin onay geçmişindeki tek bir adımı temsil eder.
class ApprovalStep {
  /// Onayı/iptali veren kişi veya departmanın adı (örn: "Ahmet Yılmaz (Yönetici)").
  final String approverName;

  /// Adımın mevcut durumu.
  final ApprovalStatus status;

  /// İşlemin yapıldığı zaman damgası.
  final DateTime timestamp;

  /// Onaycının/iptal edenin eklediği not (isteğe bağlı).
  final String? comment;

  ApprovalStep({
    required this.approverName,
    required this.status,
    required this.timestamp,
    this.comment,
  });
}
