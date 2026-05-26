import 'dart:async';
import 'package:get/get.dart';
import '../models/categoria_model.dart';
import '../repositories/categoria_repository.dart';

class CategoriaController extends GetxController {
  final CategoriaRepository _repository = CategoriaRepository();
  StreamSubscription? _subscription;

  var categorias = <CategoriaModel>[].obs;
  var isLoading = true.obs;
  var errorMessage = RxnString();

  @override
  void onInit() {
    super.onInit();
    _subscription = _repository.getCategorias().listen(
      (data) {
        categorias.value = data;
        isLoading.value = false;
        errorMessage.value = null;
      },
      onError: (error) {
        errorMessage.value = error.toString();
        isLoading.value = false;
      },
    );
  }

  Future<void> addCategoria(String nome) async {
    try {
      await _repository.addCategoria(CategoriaModel(nome: nome));
    } catch (e) {
      errorMessage.value = e.toString();
      rethrow;
    }
  }

  Future<void> updateCategoria(CategoriaModel categoria, String novoNome) async {
    try {
      categoria.nome = novoNome;
      await _repository.updateCategoria(categoria);
    } catch (e) {
      errorMessage.value = e.toString();
      rethrow;
    }
  }

  Future<void> deleteCategoria(String id) async {
    try {
      await _repository.deleteCategoria(id);
    } catch (e) {
      errorMessage.value = e.toString();
      rethrow;
    }
  }

  @override
  void onClose() {
    _subscription?.cancel();
    super.onClose();
  }
}
