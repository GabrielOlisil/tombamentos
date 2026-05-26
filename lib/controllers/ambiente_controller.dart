import 'dart:async';
import 'package:get/get.dart';
import '../models/ambiente_model.dart';
import '../repositories/ambiente_repository.dart';

class AmbienteController extends GetxController {
  final AmbienteRepository _repository = AmbienteRepository();
  StreamSubscription? _subscription;

  var ambientes = <AmbienteModel>[].obs;
  var isLoading = true.obs;
  var errorMessage = RxnString();

  @override
  void onInit() {
    super.onInit();
    _subscription = _repository.getAmbientes().listen(
      (data) {
        ambientes.value = data;
        isLoading.value = false;
        errorMessage.value = null;
      },
      onError: (error) {
        errorMessage.value = error.toString();
        isLoading.value = false;
      },
    );
  }

  Future<void> addAmbiente(String nome) async {
    try {
      await _repository.addAmbiente(AmbienteModel(nome: nome));
    } catch (e) {
      errorMessage.value = e.toString();
      rethrow;
    }
  }

  Future<void> updateAmbiente(AmbienteModel ambiente, String novoNome) async {
    try {
      ambiente.nome = novoNome;
      await _repository.updateAmbiente(ambiente);
    } catch (e) {
      errorMessage.value = e.toString();
      rethrow;
    }
  }

  Future<void> deleteAmbiente(String id) async {
    try {
      await _repository.deleteAmbiente(id);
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
