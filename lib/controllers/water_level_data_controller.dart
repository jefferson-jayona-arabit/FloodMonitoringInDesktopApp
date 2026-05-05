import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flood_monitoring/models/water_level_data.dart';
import 'package:flood_monitoring/services/firestore_services/water_level_service.dart';
import 'package:flood_monitoring/services/mysql_services/water_level_service_sql.dart';
import 'package:flutter/material.dart';

class WaterLevelDataController extends ChangeNotifier {
  final WaterLevelService _service = WaterLevelService();
  final WaterLevelServiceSQL _levelServiceSQL = WaterLevelServiceSQL();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  List<WaterLevelDataPoint> liveWaterLevelData = [];

  Stream<List<WaterLevelDataPoint>> watchWaterLevels() =>
      _service.watchWaterLevels();

  Stream<List<WaterLevelDataPoint>> watchRecentReadings() =>
      _service.watchRecentReadings();

  String get riverStatus {
    if (liveWaterLevelData.isEmpty) return 'No readings.';
    return liveWaterLevelData.last.status;
  }

  double get currentWaterLevel {
    if (liveWaterLevelData.isEmpty) return 0.0;
    return liveWaterLevelData.last.level;
  }

  void loadWaterLevels() {
    watchWaterLevels().listen((data) {
      liveWaterLevelData = data;
      notifyListeners();
    });
  }

  Future<void> addWaterLevelFromFirestoreListener() async {
    _firestore.collection("WATER_LEVEL").snapshots().listen((snapshot) {
      for (var doc in snapshot.docChanges) {
        if (doc.type == DocumentChangeType.added && doc.doc.data() != null) {
          final data = doc.doc.data() ?? {};
          final subscriber = WaterLevelDataPoint.fromMap(data);
          _levelServiceSQL.syncWaterLevelFromFirebase(subscriber, doc.doc.id);
        }
      }
    });
    notifyListeners();
  }

  Future<List<WaterLevelDataPoint>> waterLevelData(
    DateTime startDate,
    DateTime endDate,
  ) async {
    return await _levelServiceSQL.getWaterLevel(startDate, endDate);
  }
}
