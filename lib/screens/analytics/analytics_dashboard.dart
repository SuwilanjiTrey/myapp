import 'package:flutter/material.dart';
import 'package:myapp/services/mock_api.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:myapp/services/mock_property.dart';

class AnalyticsDashboardScreen extends StatelessWidget {
  final String token;
  const AnalyticsDashboardScreen({super.key, required this.token});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Analytics Dashboard'),
        backgroundColor: const Color(0xFF1A7B7E),
      ),
      body: FutureBuilder<AnalyticsData>(
        future: Properties.getAnalyticsData(token),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData) {
            return const Center(child: Text('No analytics data.'));
          } else {
            final data = snapshot.data!;
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildKeyMetrics(data),
                  const SizedBox(height: 24),
                  _buildBookingsChart(data),
                  const SizedBox(height: 24),
                  _buildPropertyTypeChart(data),
                  const SizedBox(height: 24),
                  _buildTopPropertiesChart(data),
                ],
              ),
            );
          }
        },
      ),
    );
  }

  Widget _buildKeyMetrics(AnalyticsData data) {
    return Row(
      children: [
        Expanded(child: _buildMetricCard('Total Revenue', '\$${data.totalRevenue.toStringAsFixed(2)}')),
        const SizedBox(width: 16),
        Expanded(child: _buildMetricCard('Total Bookings', data.totalBookings.toString())),
      ],
    );
  }

  Widget _buildMetricCard(String title, String value) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            Text(title, style: TextStyle(color: Colors.grey[600])),
          ],
        ),
      ),
    );
  }

  Widget _buildBookingsChart(AnalyticsData data) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Bookings Over Last 6 Months', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: LineChart(
                LineChartData(
                  gridData: const FlGridData(show: false),
                  titlesData: const FlTitlesData(show: true),
                  borderData: FlBorderData(show: false),
                  lineBarsData: [
                    LineChartBarData(
                      spots: data.monthlyBookings.asMap().entries.map((e) {
                        return FlSpot(e.key.toDouble(), e.value['bookings'].toDouble());
                      }).toList(),
                      isCurved: true,
                      color: const Color(0xFF1A7B7E),
                      barWidth: 3,
                      dotData: const FlDotData(show: true),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPropertyTypeChart(AnalyticsData data) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Properties by Type', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: PieChart(
                PieChartData(
                  sections: data.propertyTypeCounts.entries.map((e) {
                    final color = _getRandomColor();
                    return PieChartSectionData(
                      color: color,
                      value: e.value.toDouble(),
                      title: '${e.key}\n${e.value}',
                      radius: 80,
                      titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
                    );
                  }).toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopPropertiesChart(AnalyticsData data) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Top Performing Properties', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: BarChart(
                BarChartData(
                  barGroups: data.topPerformingProperties.asMap().entries.map((e) {
                    return BarChartGroupData(
                      x: e.key,
                      barRods: [
                        BarChartRodData(
                          toY: e.value['revenue'] / 1000, // Scale down for better visualization
                          color: const Color(0xFF1A7B7E),
                          width: 22,
                        ),
                      ],
                    );
                  }).toList(),
                  titlesData: FlTitlesData(
                    bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, getTitlesWidget: (value, meta) {
                      final index = value.toInt();
                      if (index < data.topPerformingProperties.length) {
                        return Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Text(
                            data.topPerformingProperties[index]['name'].split(' ')[0],
                            style: const TextStyle(fontSize: 10),
                          ),
                        );
                      }
                      return const Text('');
                    })),
                    leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  borderData: FlBorderData(show: false),
                  gridData: const FlGridData(show: false),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getRandomColor() {
    return Colors.primaries[DateTime.now().millisecond % Colors.primaries.length];
  }
}