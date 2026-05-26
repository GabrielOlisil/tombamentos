import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/categoria_model.dart';

class CategoriaRepository {
  final CollectionReference _collection = FirebaseFirestore.instance.collection('categorias');

  Stream<List<CategoriaModel>> getCategorias() {
    return _collection.orderBy('nome').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return CategoriaModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }).toList();
    });
  }

  Future<void> addCategoria(CategoriaModel categoria) {
    return _collection.add(categoria.toMap());
  }

  Future<void> updateCategoria(CategoriaModel categoria) {
    return _collection.doc(categoria.id).update(categoria.toMap());
  }

  Future<void> deleteCategoria(String id) {
    return _collection.doc(id).delete();
  }
}
