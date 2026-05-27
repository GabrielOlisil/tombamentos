import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import '../models/tombamento_model.dart';
import '../repositories/tombamento_repository.dart';

class AmbienteDetailsController extends GetxController {
  final TombamentoRepository _repository = TombamentoRepository();
  final String ambienteId;

  var tombamentos = <TombamentoModel>[].obs;
  var isLoading = false.obs;
  var hasMoreData = true.obs;
  var errorMessage = RxnString();
  
  DocumentSnapshot? _lastDocument;
  final int _limit = 15;

  var searchQuery = ''.obs;
  var rfidQuery = ''.obs;
  var selectedCategoriaId = RxnString();

  AmbienteDetailsController({required this.ambienteId});

  @override
  void onInit() {
    super.onInit();
    fetchTombamentos();
  }

  void setSearchQuery(String query) {
    searchQuery.value = query;
    rfidQuery.value = '';
    _resetPagination();
    fetchTombamentos();
  }

  void setRfidQuery(String query) {
    rfidQuery.value = query;
    searchQuery.value = '';
    _resetPagination();
    fetchTombamentos();
  }

  void setCategoriaFilter(String? categoriaId) {
    selectedCategoriaId.value = categoriaId;
    _resetPagination();
    fetchTombamentos();
  }

  void _resetPagination() {
    _lastDocument = null;
    hasMoreData.value = true;
    tombamentos.clear();
  }

  Future<void> fetchTombamentos({bool isNextPage = false}) async {
    if (isLoading.value || (!hasMoreData.value && isNextPage)) return;

    isLoading.value = true;
    errorMessage.value = null;

    try {
      final snapshot = await _repository.getTombamentosPaginados(
        ambienteId: ambienteId,
        lastDocument: isNextPage ? _lastDocument : null,
        limit: _limit,
        searchQuery: searchQuery.value.trim(),
        rfidQuery: rfidQuery.value.trim(),
        categoriaId: selectedCategoriaId.value,
      );

      final newTombamentos = snapshot.docs
          .map((doc) => TombamentoModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();

      if (isNextPage) {
        tombamentos.addAll(newTombamentos);
      } else {
        tombamentos.value = newTombamentos;
      }

      hasMoreData.value = snapshot.docs.length == _limit;
      if (snapshot.docs.isNotEmpty) {
        _lastDocument = snapshot.docs.last;
      }
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> addTombamento(String numeroTombamento, String categoriaId, {String? rfid}) async {
    try {
      await _repository.addTombamento(TombamentoModel(
        numeroTombamento: numeroTombamento,
        categoriaId: categoriaId,
        ambienteId: ambienteId,
        rfid: rfid,
      ));
      _resetPagination();
      await fetchTombamentos();
    } catch (e) {
      errorMessage.value = e.toString();
      rethrow;
    }
  }

  Future<void> updateTombamento(TombamentoModel tombamento, String novoNumero, String novaCategoriaId, {String? novoRfid}) async {
    try {
      tombamento.numeroTombamento = novoNumero;
      tombamento.categoriaId = novaCategoriaId;
      tombamento.rfid = novoRfid;
      await _repository.updateTombamento(tombamento);
      _resetPagination();
      await fetchTombamentos();
    } catch (e) {
      errorMessage.value = e.toString();
      rethrow;
    }
  }

  Future<void> deleteTombamento(String id) async {
    try {
      await _repository.deleteTombamento(id);
      _resetPagination();
      await fetchTombamentos();
    } catch (e) {
      errorMessage.value = e.toString();
      rethrow;
    }
  }
}
