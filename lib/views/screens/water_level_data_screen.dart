import 'package:flood_monitoring/constants/app_colors.dart';
import 'package:flood_monitoring/constants/water_level_status.dart';
import 'package:flood_monitoring/controllers/water_level_data_controller.dart';
import 'package:flood_monitoring/models/water_level_data.dart';
import 'package:flood_monitoring/views/widgets/button.dart';
import 'package:flood_monitoring/views/widgets/card.dart';
import 'package:flood_monitoring/views/widgets/water_level_graph.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class WaterLevelDataScreen extends StatefulWidget {
  const WaterLevelDataScreen({super.key});

  @override
  State<WaterLevelDataScreen> createState() => _WaterLevelDataScreenState();
}

class _WaterLevelDataScreenState extends State<WaterLevelDataScreen> {
  List<WaterLevelDataPoint> data = [];
  final WaterLevelDataController _waterLevelController =
      WaterLevelDataController();
  DateTime? startDate;
  DateTime? endDate;
  bool? isFiltering = false;

  void filterData() async {
    final waterLevel = await _waterLevelController.waterLevelData(
      startDate!,
      endDate!,
    );

    setState(() {
      data = waterLevel;
      isFiltering = true;
    });
  }

  void resetFilter() {
    setState(() {
      isFiltering = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<WaterLevelDataPoint>>(
      stream: _waterLevelController.watchWaterLevels(),
      builder: (context, latestSnapshot) {
        final latest = latestSnapshot.data ?? [];

        return StreamBuilder<List<WaterLevelDataPoint>>(
          stream: _waterLevelController.watchRecentReadings(),
          builder: (context, recentSnapshot) {
            // Debug logging
            if (recentSnapshot.hasError) {
              print('Recent readings stream error: ${recentSnapshot.error}');
            }
            if (recentSnapshot.connectionState == ConnectionState.waiting) {
              print('Recent readings stream waiting...');
            }
            if (recentSnapshot.hasData) {
              print('Recent readings received: ${recentSnapshot.data?.length ?? 0} items');
            }

            final recent = recentSnapshot.data ?? [];
            return SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Detailed Water Level Data',
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textDark,
                          ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          height: 800,
                          child:
                              latestSnapshot.connectionState ==
                                  ConnectionState.waiting
                              ? const Center(child: CircularProgressIndicator())
                              : latest.isNotEmpty
                              ? WaterLevelGraph(dataPoints: latest)
                              : const Center(child: Text('No data available')),
                        ),
                        const SizedBox(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              flex: 2,
                              child: const Text(
                                'Recent Readings',
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textDark,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Filter Data',
                                        style: TextStyle(
                                          fontSize: 24,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.textDark,
                                        ),
                                      ),
                                      IconButton(
                                        onPressed: resetFilter,
                                        icon: Icon(Icons.refresh),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 12),
                                  Row(
                                    children: [
                                      Expanded(
                                        flex: 1,
                                        child: CustomButton(
                                          width: 18,
                                          onPressed: pickStartDate,
                                          text: startDate == null
                                              ? 'Start Date'
                                              : 'Start: ${DateFormat('yyyy-MM-dd').format(startDate!)}',
                                          textStyle: TextStyle(fontSize: 14),
                                        ),
                                      ),
                                      SizedBox(width: 16),
                                      Expanded(
                                        flex: 1,
                                        child: CustomButton(
                                          width: 18,
                                          onPressed: pickEndDate,
                                          text: endDate == null
                                              ? 'End Date'
                                              : 'End: ${DateFormat('yyyy-MM-dd').format(endDate!)}',
                                          textStyle: TextStyle(fontSize: 14),
                                        ),
                                      ),
                                      SizedBox(width: 16),
                                      Expanded(
                                        flex: 1,
                                        child: CustomButton(
                                          width: 18,
                                          onPressed: filterData,
                                          text: 'Apply Filters',
                                          textStyle: TextStyle(fontSize: 14),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        _buildDataTable(isFiltering == true ? data : recent),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildDataTable(List<WaterLevelDataPoint> data) {
    final recentData = data.take(500).toList();
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: DataTable(
          border: TableBorder.all(color: AppColors.textGrey),
          columnSpacing: 24,
          horizontalMargin: 16,
          dataRowMinHeight: 54,
          dataRowMaxHeight: 54,
          headingRowHeight: 54,
          headingRowColor: WidgetStateColor.resolveWith(
            (states) => Colors.grey.shade50,
          ),
          columns: const [
            DataColumn(
              label: Text(
                'Time',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                  color: AppColors.textGrey,
                ),
              ),
            ),
            DataColumn(
              label: Text(
                'Level (f)',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                  color: AppColors.textGrey,
                ),
              ),
            ),
            DataColumn(
              label: Text(
                'Status',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                  color: AppColors.textGrey,
                ),
              ),
            ),
          ],
          rows: recentData.map((point) {
            return DataRow(
              cells: [
                DataCell(
                  Text(
                    DateFormat(
                      'MMMM d, yyyy - h:mm a',
                    ).format(DateTime.parse(point.timestamp)),
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
                DataCell(
                  Text(
                    point.level.toStringAsFixed(2),
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
                DataCell(
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: point.status == WaterLevelStatus.warning
                          ? Colors.orange.shade100
                          : AppColors.statusNormalBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      point.status,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: point.status == WaterLevelStatus.warning
                            ? Colors.orange
                            : point.status == WaterLevelStatus.critical
                            ? Colors.red
                            : AppColors.statusNormalText,
                      ),
                    ),
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  Future<void> pickStartDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: startDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (date != null) setState(() => startDate = date);
  }

  Future<void> pickEndDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: endDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (date != null) setState(() => endDate = date);
  }

  String formatTimestamp(String timestamp) {
    final dt = DateTime.tryParse(timestamp);
    if (dt == null) return timestamp;
    return DateFormat('MMMM d, yyyy - h:mm a').format(dt);
  }
}
