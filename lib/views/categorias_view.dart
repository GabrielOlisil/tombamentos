import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import '../models/categoria_model.dart';
import '../controllers/categoria_controller.dart';
import 'home_view.dart';

class CategoriasView extends StatelessWidget {
  const CategoriasView({super.key});

  void _showFormDialog([CategoriaModel? categoria]) {
    final nomeController = TextEditingController(text: categoria?.nome);
    final formKey = GlobalKey<FormState>();
    final controller = Get.find<CategoriaController>();

    Get.defaultDialog(
      title: categoria == null ? 'Nova Categoria' : 'Editar Categoria',
      content: Form(
        key: formKey,
        child: TextFormField(
          controller: nomeController,
          decoration: const InputDecoration(labelText: 'Nome da Categoria'),
          validator: (value) => value!.isEmpty ? 'Campo obrigatório' : null,
        ),
      ),
      textCancel: 'Cancelar',
      textConfirm: 'Salvar',
      confirmTextColor: Colors.white,
      onConfirm: () async {
        if (formKey.currentState!.validate()) {
          if (categoria == null) {
            await controller.addCategoria(nomeController.text);
          } else {
            await controller.updateCategoria(categoria, nomeController.text);
          }
          Get.back();
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<CategoriaController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Categorias'),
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
        
        final categorias = controller.categorias;
        
        if (categorias.isEmpty) {
          return const Center(child: Text('Nenhuma categoria cadastrada.'));
        }

        return AnimationLimiter(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: categorias.length,
            itemBuilder: (context, index) {
              final categoria = categorias[index];
              return AnimationConfiguration.staggeredList(
                position: index,
                duration: const Duration(milliseconds: 375),
                child: SlideAnimation(
                  verticalOffset: 50.0,
                  child: FadeInAnimation(
                    child: Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        title: Text(categoria.nome, style: const TextStyle(fontWeight: FontWeight.bold)),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue),
                              onPressed: () => _showFormDialog(categoria),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => controller.deleteCategoria(categoria.id!),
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
