import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../models/travel_request_model.dart';
import '../models/enums.dart';
import '../models/masraf_kalemi_model.dart';

class ReportsScreen extends StatefulWidget {
  final List<TravelRequest> allRequests;

  const ReportsScreen({super.key, required this.allRequests});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  int touchedIndex = -1;
  
  Map<String, double> _calculateExpenseByCategory() {
    final Map<String, double> categoryTotals = {};
    final oneYearAgo = DateTime.now().subtract(const Duration(days: 365));

    final relevantRequests = widget.allRequests.where((req) =>
        req.requestType == RequestType.masrafKapatma &&
        req.status == RequestStatus.tamamlandi &&
        req.baslangicTarihi != null &&
        req.baslangicTarihi!.isAfter(oneYearAgo));

    for (final req in relevantRequests) {
      for (final expense in req.masraflar ?? []) {
        categoryTotals.update(
          expense.masrafCesidi,
          (value) => value + expense.tutar,
          ifAbsent: () => expense.tutar,
        );
      }
    }
    return categoryTotals;
  }

  @override
  Widget build(BuildContext context) {
    final Map<String, int> statusCounts = {
      'Onaylı': widget.allRequests.where((r) => r.status == RequestStatus.onaylandi || r.status == RequestStatus.tamamlandi).length,
      'Beklemede': widget.allRequests.where((r) => r.status == RequestStatus.onayBekliyor || r.status == RequestStatus.odemeBekliyor).length,
      'İptal/Red': widget.allRequests.where((r) => r.status == RequestStatus.iptalEdildi || r.status == RequestStatus.reddedildi).length,
    };
    final bool showPieChart = statusCounts.values.any((count) => count > 0);

    final expenseData = _calculateExpenseByCategory();
    final bool showBarChart = expenseData.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Raporlar'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _buildReportCard(
            title: 'Taleplerin Genel Durumu',
            child: showPieChart
                // DEĞİŞİKLİK: Column, Row ile değiştirilerek düzen iyileştirildi.
                ? SizedBox(
                    height: 200,
                    child: Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: PieChart(
                            PieChartData(
                              pieTouchData: PieTouchData(
                                touchCallback: (FlTouchEvent event, pieTouchResponse) {
                                  setState(() {
                                    if (!event.isInterestedForInteractions ||
                                        pieTouchResponse == null ||
                                        pieTouchResponse.touchedSection == null) {
                                      touchedIndex = -1;
                                      return;
                                    }
                                    touchedIndex = pieTouchResponse.touchedSection!.touchedSectionIndex;
                                  });
                                },
                              ),
                              sections: _buildPieChartSections(statusCounts),
                              sectionsSpace: 4,
                              centerSpaceRadius: 50,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 1,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _Indicator(color: Colors.green.shade400, text: 'Onaylı'),
                              const SizedBox(height: 8),
                              _Indicator(color: Colors.blue.shade400, text: 'Beklemede'),
                              const SizedBox(height: 8),
                              _Indicator(color: Colors.red.shade400, text: 'İptal/Red'),
                            ],
                          ),
                        ),
                      ],
                    ),
                  )
                : const _EmptyChartMessage(message: 'Genel durum verisi bulunamadı.'),
          ),
          const SizedBox(height: 24),

          _buildReportCard(
            title: 'Yıllık Masraf Dağılımı (TRY)',
            child: showBarChart
                ? SizedBox(
                    height: 280,
                    child: BarChart(
                      BarChartData(
                        alignment: BarChartAlignment.spaceAround,
                        maxY: (expenseData.values.reduce((a, b) => a > b ? a : b) * 1.2),
                        barGroups: _buildBarChartGroups(expenseData),
                        titlesData: FlTitlesData(
                          leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 40)),
                          bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, getTitlesWidget: _getBarChartTitles, reservedSize: 38)),
                          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        ),
                        borderData: FlBorderData(show: false),
                        gridData: FlGridData(show: true, drawVerticalLine: false),
                      ),
                    ),
                  )
                : const _EmptyChartMessage(message: 'Masraf verisi bulunamadı.'),
          ),
        ],
      ),
    );
  }

  List<PieChartSectionData> _buildPieChartSections(Map<String, int> data) {
    final List<PieChartSectionData> sections = [];
    final total = data.values.isEmpty ? 1 : data.values.reduce((a, b) => a + b);
    
    int index = 0;
    // DEĞİŞİKLİK: Renkler güncellendi
    if (data['Onaylı']! > 0) {
      sections.add(_pieSection(data['Onaylı']!, total, Colors.green.shade400, index));
      index++;
    }
    if (data['Beklemede']! > 0) {
      sections.add(_pieSection(data['Beklemede']!, total, Colors.blue.shade400, index));
      index++;
    }
    if (data['İptal/Red']! > 0) {
      sections.add(_pieSection(data['İptal/Red']!, total, Colors.red.shade400, index));
      index++;
    }
    
    return sections;
  }

  PieChartSectionData _pieSection(int value, int total, Color color, int index) {
    final isTouched = index == touchedIndex;
    final double radius = isTouched ? 60 : 50;
    final String title = isTouched ? '${(value / total * 100).toStringAsFixed(0)}%' : '';

    return PieChartSectionData(
      color: color,
      value: value.toDouble(),
      title: title,
      radius: radius,
      titleStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white, shadows: [Shadow(color: Colors.black26, blurRadius: 2)]),
    );
  }

  List<BarChartGroupData> _buildBarChartGroups(Map<String, double> data) {
    final List<BarChartGroupData> groups = [];
    int index = 0;
    data.forEach((category, amount) {
      groups.add(
        BarChartGroupData(
          x: index,
          barRods: [
            BarChartRodData(
              toY: amount,
              color: Colors.teal,
              width: 20,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(6),
                topRight: Radius.circular(6),
              ),
            ),
          ],
        ),
      );
      index++;
    });
    return groups;
  }

  Widget _getBarChartTitles(double value, TitleMeta meta) {
    final expenseData = _calculateExpenseByCategory();
    final categories = expenseData.keys.toList();
    final String text = categories[value.toInt()];

    return SideTitleWidget(
      axisSide: meta.axisSide,
      space: 8.0,
      child: Text(text, style: const TextStyle(color: Colors.black54, fontSize: 12)),
    );
  }

  Widget _buildReportCard({required String title, required Widget child}) {
    return Card(
      elevation: 4,
      shadowColor: Colors.black.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
            ),
            const SizedBox(height: 24),
            child,
          ],
        ),
      ),
    );
  }
}

class _Indicator extends StatelessWidget {
  final Color color;
  final String text;

  const _Indicator({
    required this.color,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            shape: BoxShape.rectangle,
            borderRadius: BorderRadius.circular(4),
            color: color,
          ),
        ),
        const SizedBox(width: 8),
        Text(text, style: const TextStyle(fontSize: 14))
      ],
    );
  }
}

class _EmptyChartMessage extends StatelessWidget {
  final String message;
  const _EmptyChartMessage({required this.message});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 150,
      child: Center(
        child: Text(message, style: const TextStyle(fontSize: 16, color: Colors.grey)),
      ),
    );
  }
}
