import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import '../models/ambiente_model.dart';
import '../controllers/ambiente_controller.dart';
import '../controllers/ambiente_details_controller.dart';
import 'ambiente_details_view.dart';
import 'home_view.dart';

class AmbientesView extends StatelessWidget {
  const AmbientesView({super.key});

  void _showFormDialog([AmbienteModel? ambiente]) {
    final nomeController = TextEditingController(text: ambiente?.nome);
    final formKey = GlobalKey<FormState>();
    final controller = Get.find<AmbienteController>();

    Get.defaultDialog(
      title: ambiente == null ? 'Novo Ambiente' : 'Editar Ambiente',
      content: Form(
        key: formKey,
        child: TextFormField(
          controller: nomeController,
          decoration: const InputDecoration(labelText: 'Nome do Ambiente'),
          validator: (value) => value!.isEmpty ? 'Campo obrigatório' : null,
        ),
      ),
      textCancel: 'Cancelar',
      textConfirm: 'Salvar',
      confirmTextColor: Colors.white,
      onConfirm: () async {
        if (formKey.currentState!.validate()) {
          if (ambiente == null) {
            await controller.addAmbiente(nomeController.text);
          } else {
            await controller.updateAmbiente(ambiente, nomeController.text);
          }
          Get.back();
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AmbienteController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ambientes'),
        leading: IconButton(
          icon: const Icon(Icons.menu_rounded),
          onPressed: () => HomeView.scaffoldKey.currentState?.openDrawer(),
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        if (controller.errorMessage.value != null) {
          return Center(child: Text('Erro: ${controller.errorMessage.value}'));
        }
        
        final ambientes = controller.ambientes;
        
        if (ambientes.isEmpty) {
          return const Center(child: Text('Nenhum ambiente cadastrado.'));
        }

        return AnimationLimiter(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: ambientes.length,
            itemBuilder: (context, index) {
              final ambiente = ambientes[index];
              return AnimationConfiguration.staggeredList(
                position: index,
                duration: const Duration(milliseconds: 375),
                child: SlideAnimation(
                  verticalOffset: 50.0,
                  child: FadeInAnimation(
                    child: Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        title: Text(ambiente.nome, style: const TextStyle(fontWeight: FontWeight.bold)),
                        onTap: () {
                          // Registra o Controller com tag (para permitir abrir vários ambientes simultaneamente se necessário, ou só escopo local)
                          Get.to(
                            () => AmbienteDetailsView(ambiente: ambiente),
                            binding: BindingsBuilder(() {
                              Get.put(AmbienteDetailsController(ambienteId: ambiente.id!), tag: ambiente.id!);
                            }),
                          );
                        },
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue),
                              onPressed: () => _showFormDialog(ambiente),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => controller.deleteAmbiente(ambiente.id!),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        );
      }),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showFormDialog(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
