import 'package:flutter/material.dart';
import '../models/shared_travel_models.dart';

class SharedTravelScreen extends StatefulWidget {
  const SharedTravelScreen({super.key});

  @override
  State<SharedTravelScreen> createState() => _SharedTravelScreenState();
}

class _SharedTravelScreenState extends State<SharedTravelScreen> {
  static const List<TravelBadge> _allBadges = [
    TravelBadge(name: 'Neşeli Yolcu', description: 'Yolculuklara pozitif enerji katar.', icon: Icons.sentiment_very_satisfied, color: Colors.amber),
    TravelBadge(name: 'Müzik Maestrosu', description: 'Harika çalma listeleriyle yolculuğu güzelleştirir.', icon: Icons.music_note, color: Colors.purple),
    TravelBadge(name: 'Dakik Yolcu', description: 'Her zaman tam zamanında buluşma noktasındadır.', icon: Icons.alarm, color: Colors.blue),
    TravelBadge(name: 'Usta Pilot', description: 'Paylaşımlı seyahatlerde güvenli sürüşüyle tanınır.', icon: Icons.local_taxi, color: Colors.green),
    TravelBadge(name: 'Sıcakkanlı yolcu', description: 'Keyifli sohbetleriyle yolculukları renklendirir.', icon: Icons.chat_bubble, color: Colors.pink),
  ];

  final SharedTravelProfile _currentUser = SharedTravelProfile(
    userName: 'Sizin Profiliniz',
    points: 1250,
    badges: [_allBadges[0], _allBadges[2], _allBadges[4]],
  );

  final List<SharedTravelProfile> _leaderboard = [
    SharedTravelProfile(userName: 'Ferat Kaya', points: 3400, badges: []),
    SharedTravelProfile(userName: 'Nagihan Ergin', points: 2850, badges: []),
    SharedTravelProfile(userName: 'Merve Yavuz', points: 2100, badges: []),
    // Test için 4. kişiyi eklesek bile artık hata vermeyecek
    SharedTravelProfile(userName: 'Ömer Bulakçıbaşı', points: 1800, badges: []), 
  ];
  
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Beraber Seyahat Topluluğu'),
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Theme.of(context).primaryColor, Colors.deepOrange.shade300],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _buildPointsCard(_currentUser),
          const SizedBox(height: 24),
          _buildLeaderboardCard(_leaderboard),
          const SizedBox(height: 24),
          _buildBadgesCard(_currentUser.badges),
          const SizedBox(height: 24),
          _buildHowToEarnPointsCard(),
        ],
      ),
    );
  }

  Widget _buildPointsCard(SharedTravelProfile user) {
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [Theme.of(context).primaryColor.withOpacity(0.8), Colors.deepOrange.shade300.withOpacity(0.8)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          children: [
            const Text('Toplam Puanınız', style: TextStyle(fontSize: 20, color: Colors.white, fontWeight: FontWeight.w300)),
            const SizedBox(height: 8),
            Text(
              '${user.points} Puan',
              style: const TextStyle(fontSize: 36, color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1.2),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLeaderboardCard(List<SharedTravelProfile> topUsers) {
    return _buildSectionCard(
      title: 'Liderlik Tablosu',
      icon: Icons.emoji_events,
      child: Column(
        children: topUsers.asMap().entries.map((entry) {
          int index = entry.key;
          SharedTravelProfile user = entry.value;
          return _buildLeaderboardTile(user, index + 1);
        }).toList(),
      ),
    );
  }

  Widget _buildLeaderboardTile(SharedTravelProfile user, int rank) {
    // HATA GİDERİLDİ: Renk atama mantığı daha güvenli bir if/else yapısıyla değiştirildi.
    Color rankIconColor;
    if (rank == 1) {
      rankIconColor = Colors.amber;
    } else if (rank == 2) {
      rankIconColor = Colors.grey.shade400;
    } else if (rank == 3) {
      rankIconColor = Colors.brown.shade400;
    } else {
      rankIconColor = Colors.blueGrey.shade200;
    }

    return ListTile(
      leading: CircleAvatar(
        backgroundColor: _getColorForName(user.userName),
        child: Text(
          _getInitials(user.userName),
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      title: Text(user.userName, style: const TextStyle(fontWeight: FontWeight.bold)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.emoji_events, color: rankIconColor, size: 20),
          const SizedBox(width: 4),
          Text('$rank.', style: TextStyle(color: rankIconColor, fontWeight: FontWeight.bold)),
          const SizedBox(width: 8),
          Text('${user.points} Puan', style: const TextStyle(fontWeight: FontWeight.w500, color: Colors.black54)),
        ],
      ),
    );
  }

  Widget _buildBadgesCard(List<TravelBadge> badges) {
    return _buildSectionCard(
      title: 'Kazanılan Rozetler',
      icon: Icons.star,
      child: badges.isEmpty
          ? const Text('Henüz rozet kazanmadınız.', style: TextStyle(color: Colors.grey))
          : Wrap(
              spacing: 12.0,
              runSpacing: 12.0,
              children: badges.map((badge) => Chip(
                avatar: Icon(badge.icon, color: badge.color, size: 18),
                label: Text(badge.name),
                backgroundColor: badge.color.withOpacity(0.1),
              )).toList(),
            ),
    );
  }

  Widget _buildHowToEarnPointsCard() {
    return _buildSectionCard(
      title: 'Nasıl Puan Kazanılır?',
      icon: Icons.help_outline,
      child: Column(
        children: [
          _buildPointRuleTile('Paylaşımlı Seyahat Yap', '+25 Puan', Icons.group, Colors.green),
          _buildPointRuleTile('Yolculuk Sonrası Anket Doldur', '+3 Puan', Icons.rate_review, Colors.blue),
          _buildPointRuleTile('Seyahatini Fotoğraflayıp Paylaş', '+10 Puan', Icons.camera_alt_outlined, Colors.purple),
          _buildPointRuleTile('Bu Ay 4 Farklı Kişi İle Paylaşımlı Seyahat Yap', '+3 Puan', Icons.groups_outlined, const Color.fromARGB(255, 1, 32, 58)),
          _buildPointRuleTile('Araçta Zamanda Buluşma', '+2 Puan', Icons.calendar_month, Colors.orange),
          _buildPointRuleTile('Bu Yıl 30 Paylaşımlı Seyahat Yap', '+1000 Puan', Icons.workspace_premium_outlined, const Color.fromARGB(255, 255, 0, 0)),
        ],
      ),
    );
  }

  Widget _buildPointRuleTile(String title, String points, IconData icon, Color color) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: color),
      title: Text(title),
      trailing: Text(points, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildSectionCard({required String title, required IconData icon, required Widget child}) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Theme.of(context).primaryColor),
                const SizedBox(width: 8),
                Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
            const Divider(height: 24),
            child,
          ],
        ),
      ),
    );
  }
}
