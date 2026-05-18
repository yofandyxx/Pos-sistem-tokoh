// ==========================================
// FILE: lib/presentation/widgets/chart_widget.dart
// ==========================================
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class ChartWidget extends StatelessWidget {
  final List data;

  const ChartWidget({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 200,
      child: BarChart(
        BarChartData(
          barGroups: data.asMap().entries.map((e) {
            return BarChartGroupData(
              x: e.key,
              barRods: [
                BarChartRodData(
                  toY: e.value['total'].toDouble(),
                )
              ],
            );
          }).toList(),
        ),
      ),
    );
  }
}