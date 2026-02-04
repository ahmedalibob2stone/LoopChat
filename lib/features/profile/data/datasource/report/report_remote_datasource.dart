import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../model/report/report_usermodel.dart';


class ReportRemoteDataSource {
  final FirebaseFirestore _firestore;

  ReportRemoteDataSource(this._firestore)  ;

  Future<void>  reportUser({
    required String reportedUserId,
    required String reason,
    required String reporterUserId
  }) async {


    final reportsCollection = _firestore.collection('reports');

    final reportDoc = reportsCollection.doc();
    final reportData = ReportModel(
      id: reportDoc.id,
      reportedUserId: reportedUserId,
      reporterUserId: reporterUserId,
      reason: reason,
      timestamp: DateTime.now(),
    );

    await reportDoc.set(reportData.toMap());

  }

  Future<List<ReportModel>> getMyReports(String reporterUserId) async {

    final querySnapshot = await _firestore
        .collection('reports')
        .where('reporterUserId', isEqualTo: reporterUserId)
        .orderBy('timestamp', descending: true)
        .get();

    return querySnapshot.docs.map((doc) {
      return ReportModel.fromMap(doc.data(), doc.id);
    }).toList();
  }
}
