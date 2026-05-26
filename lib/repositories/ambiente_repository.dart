import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/ambiente_model.dart';

class AmbienteRepository {
  final CollectionReference _collection = FirebaseFirestore.instance.collection('ambientes');

  Stream<List<AmbienteModel>> getAmbientes() {
    return _collection.orderBy('nome').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return AmbienteModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }).toList();
    });
  }

  Future<void> addAmbiente(AmbienteModel ambiente) {
    return _collection.add(ambiente.toMap());
  }

  Future<void> updateAmbiente(AmbienteModel ambiente) {
    return _collection.doc(ambiente.id).update(ambiente.toMap());
  }

  Future<void> deleteAmbiente(String id) {
    return _collection.doc(id).delete();
  }
}
