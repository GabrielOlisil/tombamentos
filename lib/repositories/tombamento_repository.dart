import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/tombamento_model.dart';

class TombamentoRepository {
  final CollectionReference _collection = FirebaseFirestore.instance.collection('tombamentos');

  Stream<List<TombamentoModel>> getTombamentos() {
    return _collection.orderBy('dataRegistro', descending: true).snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return TombamentoModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }).toList();
    });
  }

  Stream<List<TombamentoModel>> getTombamentosByCategoria(String categoriaId) {
    return _collection.where('categoriaId', isEqualTo: categoriaId).snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return TombamentoModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }).toList();
    });
  }

  Stream<List<TombamentoModel>> getTombamentosByAmbiente(String ambienteId) {
    return _collection.where('ambienteId', isEqualTo: ambienteId).snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return TombamentoModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }).toList();
    });
  }

  Future<QuerySnapshot> getTombamentosPaginados({
    required String ambienteId,
    DocumentSnapshot? lastDocument,
    int limit = 15,
    String? searchQuery,
    String? rfidQuery,
    String? categoriaId,
  }) {
    Query query = _collection.where('ambienteId', isEqualTo: ambienteId);

    if (categoriaId != null && categoriaId.isNotEmpty) {
      query = query.where('categoriaId', isEqualTo: categoriaId);
    }

    if (rfidQuery != null && rfidQuery.isNotEmpty) {
      // Filtragem por prefixo do RFID
      query = query
          .where('rfid', isGreaterThanOrEqualTo: rfidQuery)
          .where('rfid', isLessThanOrEqualTo: '$rfidQuery\uf8ff');
    } else if (searchQuery != null && searchQuery.isNotEmpty) {
      // Filtragem por prefixo do numeroTombamento
      query = query
          .where('numeroTombamento', isGreaterThanOrEqualTo: searchQuery)
          .where('numeroTombamento', isLessThanOrEqualTo: '$searchQuery\uf8ff');
    }

    // Ordenar pelo campo de filtro primeiro, se houver filtro de prefixo
    if (rfidQuery != null && rfidQuery.isNotEmpty) {
      query = query.orderBy('rfid');
    } else if (searchQuery != null && searchQuery.isNotEmpty) {
      query = query.orderBy('numeroTombamento');
    } else {
      query = query.orderBy('dataRegistro', descending: true);
    }

    query = query.limit(limit);

    if (lastDocument != null) {
      query = query.startAfterDocument(lastDocument);
    }

    return query.get();
  }

  Future<void> addTombamento(TombamentoModel tombamento) {
    return _collection.add(tombamento.toMap());
  }

  Future<void> updateTombamento(TombamentoModel tombamento) {
    return _collection.doc(tombamento.id).update(tombamento.toMap());
  }

  Future<void> deleteTombamento(String id) {
    return _collection.doc(id).delete();
  }
}
