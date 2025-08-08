import 'details_model.dart';
import 'enums.dart';
import 'masraf_kalemi_model.dart';
import 'yemek_details_model.dart';
import 'dis_arac_kiralama_details_model.dart';
import 'approval_step_model.dart';

class TravelRequest {
  final String id;
  final RequestType requestType;
  RequestStatus status;
  final List<ApprovalStep> approvalHistory;
  final bool isSharedTravel;
  final KargoDetails? kargoDetails; // Bu alanın olması gerekiyor

  // --- Seyahat Planı Detayları ---
  final String? seyahatAciklamasi;
  final String? kalkisYeri;
  final String? varisYeri;
  final DateTime? baslangicTarihi;
  final DateTime? bitisTarihi;
  final List<KonaklamaDetails> konaklamaList;
  final List<UcakDetails> ucakList;
  final AracDetails? havuzAraci;
  final AracDetails? kendiAracimla;
  final TransferDetails? transfer;
  final bool gorevlendirme;

  // --- Diğer Talep Türleri İçin Özel Detaylar ---
  final AvansDetails? avans;
  final List<MasrafKalemi>? masraflar;
  final YemekDetails? yemekDetayi;
  final DisAracKiralamaDetails? disAracKiralamaDetayi;

  TravelRequest({
    required this.id,
    required this.requestType,
    this.status = RequestStatus.onayBekliyor,
    this.approvalHistory = const [],
    this.isSharedTravel = false,
    this.kargoDetails, // Bu parametrenin olması gerekiyor
    
    // Seyahat Planı Alanları
    this.seyahatAciklamasi,
    this.kalkisYeri,
    this.varisYeri,
    this.baslangicTarihi,
    this.bitisTarihi,
    this.konaklamaList = const [],
    this.ucakList = const [],
    this.havuzAraci,
    this.kendiAracimla,
    this.transfer,
    this.gorevlendirme = false,

    // Diğer Talep Alanları
    this.avans,
    this.masraflar,
    this.yemekDetayi,
    this.disAracKiralamaDetayi,
  });
}
