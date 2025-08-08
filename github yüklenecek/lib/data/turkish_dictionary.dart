// lib/data/turkish_dictionary.dart

// Yazım denetimi için genişletilmiş Türkçe kelime ve isim listesi
const Set<String> turkishDictionary = {

  'yediğimiz', 'içtiğimiz', 'taksi', 'konuk', 'ağırlama', 'misafir', 'danışman', 'firma', 'konuklar', 'yenilen', 'içilen', 'ücret', 'giderleri', 'ücreti', 'gideri',

  // Uygulama ile İlgili Kelimeler
  'yakıt', 'yemek', 'konaklama', 'ulaşım', 'diğer', 'masraf', 'harcama', 'fatura', 'fiş', 
  'tutar', 'kdv', 'müşteri', 'toplantı', 'seyahat', 'görev', 'alındı', 
  'ödendi', 'benzin', 'dizel', 'otel', 'kahvaltı', 'ziyaret', 'şehirlerarası',
  'nedeni', 'açıklama', 'belge', 'yüklendi', 'gönderildi', 'onay', 'bekleniyor', 'kapatma',
  'plan', 'planı', 'detay', 'detaylar', 'tarih', 'saat', 'para', 'birimi', 'lira',
  'dolar', 'euro', 'oranı', 'toplam', 'ekle', 'sil', 'düzenle', 'kaydet',
  'gönder', 'vazgeç', 'kalkış', 'varış', 'uçak', 'havuz', 'aracı', 'kendi', 'aracımla',
  'transfer', 'havaalanı', 'sürücü',

  // Sık Kullanılan Genel Kelimeler
  'bir', 've', 'için', 'bu', 'o', 'çok', 'ama', 'da', 'de', 'ile', 'gibi', 'en', 'olarak',
  'ben', 'sen', 'biz', 'siz', 'onlar', 'ne', 'zaman', 'nasıl', 'nerede', 'kim', 'hangi',
  'şey', 'her', 'kadar', 'sonra', 'daha', 'önce', 'yok', 'var', 'evet', 'hayır', 'tüm',
  'yeni', 'eski', 'iyi', 'kötü', 'büyük', 'küçük', 'uzun', 'kısa', 'gün', 'gece',
  'sabah', 'akşam', 'öğle', 'hafta', 'ay', 'yıl', 'bugün', 'yarın', 'dün', 'şimdi',
  'erken', 'geç', 'insan', 'adam', 'kadın', 'çocuk', 'arkadaş', 'aile',
  'ev', 'iş', 'okul', 'yer', 'su', 'kitap', 'film', 'müzik', 'araba',
  'yol', 'şehir', 'ülke', 'dünya', 'hayat', 'aşk', 'sevgi', 'mutluluk', 'sorun',
  'cevap', 'soru', 'konu', 'anlam', 'isim', 'ad', 'söz', 'kelime', 'harf', 'sayı',
  'renk', 'beyaz', 'siyah', 'kırmızı', 'mavi', 'yeşil', 'sarı', 'türkiye', 'türkçe',
  'gitmek', 'gelmek', 'yapmak', 'etmek', 'olmak', 'almak', 'vermek', 'bakmak', 'kalmak', 
  'görmek', 'istemek', 'söylemek', 'konuşmak', 'yazmak', 'okumak', 'anlamak', 'bilmek', 
  'düşünmek', 'çalışmak', 'yaşamak', 'sevmek', 'demek', 'bulmak', 'geçmek', 'çıkmak', 
  'girmek', 'oturmak', 'kalkmak', 'yatmak', 'uyumak', 'uyanmak', 'yiyen', 'içen',

  // En Yaygın 100 Erkek İsmi
  'mehmet', 'mustafa', 'ahmet', 'ali', 'hüseyin', 'hasan', 'ibrahim', 'ismail', 'osman', 'yusuf', 
  'murat', 'ömer', 'ramazan', 'halil', 'süleyman', 'abdullah', 'mahmut', 'recep', 'salih', 'kemal', 
  'kadir', 'bekir', 'yasin', 'adem', 'bayram', 'isa', 'hakan', 'emre', 'yunus', 'orhan', 'celal', 
  'şaban', 'fatih', 'gökhan', 'emin', 'serkan', 'yılmaz', 'cemal', 'ercan', 'burak', 'engin', 'ilhan', 
  'yavuz', 'erkan', 'ayhan', 'cengiz', 'sadık', 'turan', 'metin', 'zeki', 'enes', 'harun', 'cihan', 
  'tuncay', 'erol', 'bilal', 'uğur', 'yüksel', 'şükrü', 'sinan', 'kenan', 'erdoğan', 'kamil', 
  'abdulkerim', 'abdurrahman', 'akif', 'akın', 'alper', 'alpaslan', 'atakan', 'aydın', 'barış', 
  'batuhan', 'berkay', 'can', 'cem', 'coşkun', 'çağatay', 'deniz', 'doğukan', 'efecan', 'ekrem', 
  'erdal', 'ferhat', 'furkan', 'hakkı', 'hamza', 'haydar', 'idris', 'ihsan', 'ilker', 'kaan', 'levent', 
  'mert', 'mesut', 'muhammed', 'muhsin', 'okan', 'onur', 'oğuzhan', 'samet', 'veysi',

  // En Yaygın 100 Kadın İsmi
  'fatma', 'ayşe', 'emine', 'hatice', 'zeynep', 'elif', 'meryem', 'şerife', 'zehra', 'sultan', 
  'hanife', 'havva', 'zeliha', 'fadime', 'esra', 'özlem', 'yasemin', 'gül', 'dilek', 'sibel', 
  'songül', 'derya', 'selma', 'filiz', 'esma', 'merve', 'ebru', 'tuğba', 
  'sevda', 'leyla', 'arzu', 'halime', 'melek', 'gönül', 'neslihan', 'pınar', 'gamze', 'yeliz', 
  'nur', 'burcu', 'eda', 'aslı', 'zuhal', 'aysel', 'canan', 'büşra', 'çiğdem', 'bahar', 
  'nilgün', 'serpil', 'kübra', 'şeyma', 'kezban', 'nesrin', 'tuğçe', 'melike', 'semra', 
  'feride', 'gizem', 'asuman', 'aynur', 'betül', 'gülcan', 'zümrüt', 'aylin', 'ayten', 
  'binnaz', 'ceylan', 'demet', 'didem', 'duygu', 'ecrin', 'eylül', 'feray', 'funda', 
  'gülçin', 'gülden', 'handan', 'hilal', 'irem', 'jale', 'kader', 'makbule', 'meltem', 
  'mine', 'mualla', 'nermin', 'nevin', 'nilüfer', 'oya', 'özge', 'pelin', 'rabia', 
  'seda', 'selin', 'sema', 'serap', 'sevil', 'sezin', 'sıla', 'nagihan', 'şule'
};
