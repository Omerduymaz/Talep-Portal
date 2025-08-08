/// Uygulamadaki farklı talep türlerini tanımlar.
/// Bu, 'String' kullanımının önüne geçerek tip güvenliği sağlar.
enum RequestType {
  seyahatPlani,
  avansTalebi,
  disAracKiralama,
  yemekTalebi,
  masrafKapatma,
}

/// Taleplerin durumlarını yönetmek için kullanılır.
enum RequestStatus {
  onayBekliyor,
  onaylandi,
  reddedildi,
  odemeBekliyor,
  tamamlandi, // 'Avans Tamamlandı', 'Masraf Ödendi' gibi durumları birleştirir
  iptalEdildi,
}
