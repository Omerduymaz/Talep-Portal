import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../models/shared_travel_models.dart';
import '../models/shared_trip_listing_model.dart';
import '../models/travel_request_model.dart';
import '../models/enums.dart';
import '../data/turkish_provinces.dart';
import 'new_shared_trip_screen.dart';
import 'shared_travel_screen.dart';

class SharedTripMarketplaceScreen extends StatefulWidget {
  final List<TravelRequest> allRequests;
  final Function(TravelRequest) onSave;

  const SharedTripMarketplaceScreen({
    super.key, 
    required this.allRequests, 
    required this.onSave,
  });

  @override
  State<SharedTripMarketplaceScreen> createState() => _SharedTripMarketplaceScreenState();
}

class _SharedTripMarketplaceScreenState extends State<SharedTripMarketplaceScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final _kalkisController = TextEditingController();
  final _varisController = TextEditingController();
  final _tarihController = TextEditingController();
  DateTime? _secilenTarih;

  List<SharedTripListing> _allTripListings = []; 
  List<SharedTripListing> _filteredTripListings = [];
  List<TravelRequest> _mySharedTrips = [];

  static const List<TravelBadge> _allBadges = [
    TravelBadge(name: 'Neşeli Yolcu', description: 'Yolculuklara pozitif enerji katar.', icon: Icons.sentiment_very_satisfied, color: Colors.amber),
    TravelBadge(name: 'Müzik Maestrosu', description: 'Harika çalma listeleriyle yolculuğu güzelleştirir.', icon: Icons.music_note, color: Colors.purple),
    TravelBadge(name: 'Dakik Yolcu', description: 'Her zaman tam zamanında buluşma noktasındadır.', icon: Icons.alarm, color: Colors.blue),
    TravelBadge(name: 'Usta Pilot', description: 'Paylaşımlı seyahatlerde güvenli sürüşüyle tanınır.', icon: Icons.local_taxi, color: Colors.green),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadAndConvertTrips();
  }
  
  void _loadAndConvertTrips() {
    final drivers = [
      SharedTravelProfile(userName: 'Ayşe Yılmaz', points: 3400, badges: [_allBadges[0], _allBadges[2]]),
      SharedTravelProfile(userName: 'Mehmet Öztürk', points: 2850, badges: [_allBadges[1], _allBadges[3]]),
      SharedTravelProfile(userName: 'Fatma Kaya', points: 2100, badges: [_allBadges[0]]),
      SharedTravelProfile(userName: 'Hasan Vural', points: 1800, badges: [_allBadges[3]]),
    ];
    int driverIndex = 0;

    final List<SharedTripListing> sampleListings = [
      SharedTripListing(id: '1', kalkisYeri: 'İstanbul', varisYeri: 'Ankara', seyahatTarihi: DateTime.now().add(const Duration(days: 3)), mevcutKoltuk: 2, toplamKoltuk: 3, surucu: drivers[0]),
      SharedTripListing(id: '2', kalkisYeri: 'İzmir', varisYeri: 'Antalya', seyahatTarihi: DateTime.now().add(const Duration(days: 5)), mevcutKoltuk: 1, toplamKoltuk: 2, surucu: drivers[1]),
      SharedTripListing(id: '3', kalkisYeri: 'Bursa', varisYeri: 'Eskişehir', seyahatTarihi: DateTime.now().add(const Duration(days: 7)), mevcutKoltuk: 3, toplamKoltuk: 3, surucu: drivers[2]),
      SharedTripListing(id: '4', kalkisYeri: 'Ankara', varisYeri: 'İzmir', seyahatTarihi: DateTime.now().add(const Duration(days: 10)), mevcutKoltuk: 1, toplamKoltuk: 3, surucu: drivers[3]),
      SharedTripListing(id: '5', kalkisYeri: 'İstanbul', varisYeri: 'Antalya', seyahatTarihi: DateTime.now().add(const Duration(days: 10)), mevcutKoltuk: 2, toplamKoltuk: 2, surucu: drivers[1]),
      SharedTripListing(id: '6', kalkisYeri: 'Diyarbakır', varisYeri: 'İstanbul', seyahatTarihi: DateTime.now().add(const Duration(days: 15)), mevcutKoltuk: 1, toplamKoltuk: 1, surucu: drivers[0]),
    ];

    final List<SharedTripListing> fromMainList = widget.allRequests
      .where((req) => req.isSharedTravel)
      .map((req) {
        final listing = SharedTripListing(
          id: req.id,
          kalkisYeri: req.kalkisYeri ?? 'Bilinmiyor',
          varisYeri: req.varisYeri ?? 'Bilinmiyor',
          seyahatTarihi: req.baslangicTarihi ?? DateTime.now(),
          mevcutKoltuk: 2,
          toplamKoltuk: 3,
          surucu: drivers[driverIndex % drivers.length],
        );
        driverIndex++;
        return listing;
      }).toList();

    _allTripListings = [...sampleListings, ...fromMainList];
    
    setState(() {
      _filteredTripListings = List.from(_allTripListings);
      _mySharedTrips = widget.allRequests.where((req) => req.isSharedTravel).toList();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _kalkisController.dispose();
    _varisController.dispose();
    _tarihController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _secilenTarih ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null && picked != _secilenTarih) {
      setState(() {
        _secilenTarih = picked;
        _tarihController.text = DateFormat('dd/MM/yyyy').format(picked);
      });
    }
  }

  void _filterTrips() {
    setState(() {
      _filteredTripListings = _allTripListings.where((trip) {
        final kalkisMatch = _kalkisController.text.isEmpty || trip.kalkisYeri.toLowerCase() == _kalkisController.text.toLowerCase();
        final varisMatch = _varisController.text.isEmpty || trip.varisYeri.toLowerCase() == _varisController.text.toLowerCase();
        final tarihMatch = _secilenTarih == null || (
          trip.seyahatTarihi.year == _secilenTarih!.year &&
          trip.seyahatTarihi.month == _secilenTarih!.month &&
          trip.seyahatTarihi.day == _secilenTarih!.day
        );
        return kalkisMatch && varisMatch && tarihMatch;
      }).toList();
    });
  }

  void _clearFilters() {
    setState(() {
      _kalkisController.clear();
      _varisController.clear();
      _tarihController.clear();
      _secilenTarih = null;
      _filteredTripListings = List.from(_allTripListings);
    });
    FocusScope.of(context).unfocus();
  }

  void _showJoinConfirmationDialog(SharedTripListing trip) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Seyahate Katıl'),
        content: Text('${trip.surucu.userName} kullanıcısının seyahatine katılma isteği göndermek istediğinize emin misiniz?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Vazgeç')),
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Katılma isteğiniz gönderildi!'), backgroundColor: Colors.green),
              );
            },
            child: const Text('İstek Gönder'),
          ),
        ],
      ),
    );
  }

  void _openSharedTravelCommunityScreen() {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SharedTravelScreen()));
  }

  void _openNewListingScreen() async {
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => NewSharedTripScreen(onSave: widget.onSave)));
    setState(() {
      _loadAndConvertTrips();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Paylaşımlı Seyahatler'),
        actions: [
          IconButton(
            icon: const Icon(Icons.emoji_events_outlined),
            onPressed: _openSharedTravelCommunityScreen,
            tooltip: 'Beraber Seyahat Topluluğu',
          ),
          const SizedBox(width: 8),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.search), text: 'Seyahat Ara'),
            Tab(icon: Icon(Icons.directions_car), text: 'Seyahatlerim'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildFindTripTab(),
          _buildMyTripsTab(),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openNewListingScreen,
        icon: const Icon(Icons.add),
        label: const Text('Yeni İlan Oluştur'),
        backgroundColor: Theme.of(context).primaryColor,
      ),
    );
  }

  Widget _buildFindTripTab() {
    return Column(
      children: [
        _buildFilterSection(),
        Expanded(
          child: _filteredTripListings.isEmpty
            ? const Center(
                child: Padding(
                  padding: EdgeInsets.all(20.0),
                  child: Text(
                    'Bu kriterlere uygun seyahat bulunamadı.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                ),
              )
            : ListView.builder(
              padding: const EdgeInsets.all(8.0),
              itemCount: _filteredTripListings.length,
              itemBuilder: (context, index) {
                return _buildTripCard(_filteredTripListings[index]);
              },
            ),
        ),
      ],
    );
  }
  
  Widget _buildFilterSection() {
    return Container(
      padding: const EdgeInsets.all(16.0),
      color: Colors.white,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: _buildCityAutocomplete('Kalkış Yeri', _kalkisController)),
              const SizedBox(width: 10),
              Expanded(child: _buildCityAutocomplete('Varış Yeri', _varisController)),
            ],
          ),
          const SizedBox(height: 10),
          _buildDatePicker('Tarih', _tarihController),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _clearFilters,
                  child: const Text('Temizle'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: ElevatedButton.icon(
                  onPressed: _filterTrips,
                  icon: const Icon(Icons.filter_list),
                  label: const Text('Seyahatleri Filtrele'),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 44),
                  ),
                ),
              ),
            ],
          )
        ],
      )
    );
  }

  Widget _buildCityAutocomplete(String label, TextEditingController controller) {
    return Autocomplete<String>(
      optionsBuilder: (TextEditingValue textEditingValue) {
        if (textEditingValue.text.isEmpty) {
          return const Iterable<String>.empty();
        }
        return turkishProvinces.where((String option) {
          return option.toLowerCase().startsWith(textEditingValue.text.toLowerCase());
        });
      },
      onSelected: (String selection) {
        controller.text = selection;
        FocusScope.of(context).unfocus();
      },
      fieldViewBuilder: (context, textEditingController, focusNode, onFieldSubmitted) {
        return TextFormField(
          controller: textEditingController,
          focusNode: focusNode,
          decoration: InputDecoration(
            labelText: label,
            prefixIcon: Icon(label == 'Kalkış Yeri' ? Icons.my_location : Icons.location_on),
          ),
        );
      },
    );
  }

  Widget _buildDatePicker(String label, TextEditingController controller) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: const Icon(Icons.calendar_today),
      ),
      readOnly: true,
      onTap: () => _selectDate(context),
    );
  }

  Widget _buildTripCard(SharedTripListing trip) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 8.0),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {},
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDriverInfo(trip.surucu, trip),
              const Divider(height: 24),
              _buildTripDetails(trip),
              const SizedBox(height: 16),
              _buildSeatInfo(trip),
            ],
          ),
        ),
      ),
    );
  }

  // DEĞİŞİKLİK: "Kargo Gönder" butonu eklendi
  Widget _buildDriverInfo(SharedTravelProfile driver, SharedTripListing trip) {
    return Row(
      children: [
        CircleAvatar(
          radius: 24,
          backgroundColor: _getColorForName(driver.userName),
          child: Text(
            _getInitials(driver.userName),
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(driver.userName, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Row(
                children: driver.badges.take(2).map((badge) => Padding(
                  padding: const EdgeInsets.only(right: 4.0),
                  child: Icon(badge.icon, color: badge.color, size: 16),
                )).toList(),
              )
            ],
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Kargo gönderme talebiniz oluşturuldu.'),
                    backgroundColor: Colors.blueAccent,
                  ),
                );
              },
              style: TextButton.styleFrom(
                foregroundColor: Colors.blueGrey.shade700,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
              child: const Icon(Icons.inventory_2_outlined, size: 20),
            ),
            ElevatedButton(
              onPressed: () => _showJoinConfirmationDialog(trip),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green.shade50,
                foregroundColor: Colors.green.shade700,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                padding: const EdgeInsets.symmetric(horizontal: 16),
              ),
              child: const Text('Katıl'),
            ),
          ],
        )
      ],
    );
  }

  String _getInitials(String name) {
    List<String> names = name.split(" ");
    String initials = "";
    int numWords = names.length > 2 ? 2 : names.length;
    for (var i = 0; i < numWords; i++) {
      if (names[i].isNotEmpty) {
        initials += names[i][0];
      }
    }
    return initials.toUpperCase();
  }

  Color _getColorForName(String name) {
    return Colors.primaries[name.hashCode % Colors.primaries.length].shade400;
  }

  Widget _buildTripDetails(SharedTripListing trip) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Rota', style: TextStyle(color: Colors.grey)),
            Text('${trip.kalkisYeri} → ${trip.varisYeri}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ],
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            const Text('Tarih', style: TextStyle(color: Colors.grey)),
            Text(DateFormat('dd MMMM, EEEE', 'tr_TR').format(trip.seyahatTarihi), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ],
        ),
      ],
    );
  }

  Widget _buildSeatInfo(SharedTripListing trip) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text('Mevcut Koltuk', style: TextStyle(color: Colors.grey.shade700)),
        Row(
          children: List.generate(trip.toplamKoltuk, (index) {
            return Icon(
              Icons.chair,
              color: index < trip.mevcutKoltuk ? Colors.green : Colors.grey.shade300,
            );
          }),
        ),
      ],
    );
  }

  Widget _buildMyTripsTab() {
    if (_mySharedTrips.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24.0),
          child: Text(
            'Henüz paylaşımlı seyahat ilanı oluşturmadınız.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: _mySharedTrips.length,
      itemBuilder: (context, index) {
        final trip = _mySharedTrips[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: const Icon(Icons.directions_car_filled, color: Colors.teal),
            title: Text('${trip.kalkisYeri} → ${trip.varisYeri}'),
            subtitle: Text(DateFormat('dd MMMM yyyy, HH:mm').format(trip.baslangicTarihi!)),
            trailing: Chip(
              label: Text(trip.status.name, style: const TextStyle(color: Colors.white)),
              backgroundColor: trip.status == RequestStatus.onayBekliyor ? Colors.orange : Colors.green,
            ),
          ),
        );
      },
    );
  }
}
