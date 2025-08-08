import 'package:flutter/material.dart';

/// Bir kullanıcının kazanabileceği bir rozeti temsil eder.
class TravelBadge {
  final String name;
  final String description;
  final IconData icon;
  final Color color;

  const TravelBadge({
    required this.name,
    required this.description,
    required this.icon,
    required this.color,
  });
}

/// Bir kullanıcının paylaşımlı seyahat profilini temsil eder.
class SharedTravelProfile {
  final String userName;
  // DEĞİŞİKLİK: Resim URL'si kaldırıldı, avatarları programatik olarak oluşturacağız.
  // final String profileImageUrl; 
  final int points;
  final List<TravelBadge> badges;

  const SharedTravelProfile({
    required this.userName,
    required this.points,
    required this.badges,
  });
}
