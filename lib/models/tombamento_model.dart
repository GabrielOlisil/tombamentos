import 'package:cloud_firestore/cloud_firestore.dart';

class TombamentoModel {
  String? id;
  String numeroTombamento;
  String categoriaId;
  String ambienteId;
  DateTime? dataRegistro;
  String? rfid;

  TombamentoModel({
    this.id,
    required this.numeroTombamento,
    required this.categoriaId,
    required this.ambienteId,
    this.dataRegistro,
    this.rfid,
  });

  Map<String, dynamic> toMap() {
    return {
      'numeroTombamento': numeroTombamento,
      'categoriaId': categoriaId,
      'ambienteId': ambienteId,
      'dataRegistro': dataRegistro ?? FieldValue.serverTimestamp(),
      'rfid': rfid,
    };
  }

  factory TombamentoModel.fromMap(Map<String, dynamic> map, String documentId) {
    return TombamentoModel(
      id: documentId,
      numeroTombamento: map['numeroTombamento'] ?? '',
      categoriaId: map['categoriaId'] ?? '',
      ambienteId: map['ambienteId'] ?? '',
      dataRegistro: map['dataRegistro'] != null 
          ? (map['dataRegistro'] as Timestamp).toDate() 
          : null,
      rfid: map['rfid'],
    );
  }
}
