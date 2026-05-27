import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:intl/intl.dart';
import '../models/ambiente_model.dart';
import '../models/tombamento_model.dart';
import '../controllers/ambiente_details_controller.dart';
import '../controllers/categoria_controller.dart';

class AmbienteDetailsView extends StatefulWidget {
  final AmbienteModel ambiente;

  const AmbienteDetailsView({super.key, required this.ambiente});

  @override
  State<AmbienteDetailsView> createState() => _AmbienteDetailsViewState();
}

class _AmbienteDetailsViewState extends State<AmbienteDetailsView> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _rfidSearchController = TextEditingController();
  late final AmbienteDetailsController viewModel;

  @override
  void initState() {
    super.initState();
    // Recupera o controller instanciado via tag
    viewModel = Get.find<AmbienteDetailsController>(tag: widget.ambiente.id!);
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      if (!viewModel.isLoading.value && viewModel.hasMoreData.value) {
        viewModel.fetchTombamentos(isNextPage: true);
      }
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchController.dispose();
    _rfidSearchController.dispose();
    // Removemos o controller da memória ao sair da tela
    Get.delete<AmbienteDetailsController>(tag: widget.ambiente.id!);
    super.dispose();
  }

  String _getNomeCategoria(String id) {
    final categorias = Get.find<CategoriaController>().categorias;
    try {
      return categorias.firstWhere((c) => c.id == id).nome;
    } catch (e) {
      return 'Categoria Desconhecida';
    }
  }

  void _showFormDialog([TombamentoModel? tombamento]) {
    final numTombamentoController = TextEditingController(text: tombamento?.numeroTombamento);
    final rfidController = TextEditingController(text: tombamento?.rfid);
    // Usando uma variavel obs local apenas para o dialog
    var selectedCategoriaId = tombamento?.categoriaId.obs;
    final formKey = GlobalKey<FormState>();
    final categorias = Get.find<CategoriaController>().categorias;

    Get.defaultDialog(
      title: tombamento == null ? 'Novo Tombamento' : 'Editar Tombamento',
      content: SingleChildScrollView(
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: numTombamentoController,
                decoration: const InputDecoration(labelText: 'Número do Tombamento'),
                validator: (value) => value!.isEmpty ? 'Campo obrigatório' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: rfidController,
                decoration: const InputDecoration(
                  labelText: 'RFID (Opcional)',
                  prefixIcon: Icon(Icons.nfc),
                ),
              ),
              const SizedBox(height: 16),
              Obx(() => DropdownButtonFormField<String>(
                value: categorias.any((c) => c.id == selectedCategoriaId?.value) ? selectedCategoriaId?.value : null,
                decoration: const InputDecoration(labelText: 'Categoria'),
                items: categorias.map((c) {
                  return DropdownMenuItem(
                    value: c.id,
                    child: Text(c.nome),
                  );
                }).toList(),
                onChanged: (val) => selectedCategoriaId?.value = val!,
                validator: (value) => value == null ? 'Selecione uma categoria' : null,
              )),
              const SizedBox(height: 16),
              TextFormField(
                initialValue: widget.ambiente.nome,
                decoration: const InputDecoration(labelText: 'Ambiente', enabled: false),
              ),
            ],
          ),
        ),
      ),
      textCancel: 'Cancelar',
      textConfirm: 'Salvar',
      confirmTextColor: Colors.white,
      onConfirm: () async {
        if (formKey.currentState!.validate()) {
          final rfidValue = rfidController.text.trim().isEmpty ? null : rfidController.text.trim();
          if (tombamento == null) {
            await viewModel.addTombamento(numTombamentoController.text, selectedCategoriaId!.value!, rfid: rfidValue);
          } else {
            await viewModel.updateTombamento(tombamento, numTombamentoController.text, selectedCategoriaId!.value!, novoRfid: rfidValue);
          }
          Get.back();
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final categorias = Get.find<CategoriaController>().categorias;
    
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.ambiente.nome),
      ),
      body: Obx(() {
        return Column(
          children: [
            // Smart Filter Area
            Container(
              padding: const EdgeInsets.all(16),
              color: Theme.of(context).cardTheme.color,
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          decoration: InputDecoration(
                            labelText: 'N. Tombamento',
                            prefixIcon: const Icon(Icons.search),
                            suffixIcon: IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchController.clear();
                                viewModel.setSearchQuery('');
                              },
                            ),
                          ),
                          onChanged: (val) {
                            if (val.isNotEmpty && _rfidSearchController.text.isNotEmpty) {
                              _rfidSearchController.clear();
                            }
                            viewModel.setSearchQuery(val);
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: _rfidSearchController,
                          decoration: InputDecoration(
                            labelText: 'RFID',
                            prefixIcon: const Icon(Icons.nfc),
                            suffixIcon: IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _rfidSearchController.clear();
                                viewModel.setRfidQuery('');
                              },
                            ),
                          ),
                          onChanged: (val) {
                            if (val.isNotEmpty && _searchController.text.isNotEmpty) {
                              _searchController.clear();
                            }
                            viewModel.setRfidQuery(val);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    decoration: const InputDecoration(
                      labelText: 'Filtrar por Categoria',
                      prefixIcon: Icon(Icons.filter_list),
                    ),
                    value: viewModel.selectedCategoriaId.value,
                    items: [
                      const DropdownMenuItem(value: null, child: Text('Todas as Categorias')),
                      ...categorias.map((c) => DropdownMenuItem(value: c.id, child: Text(c.nome)))
                    ],
                    onChanged: (val) {
                      viewModel.setCategoriaFilter(val);
                    },
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            
            if (viewModel.errorMessage.value != null)
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: SelectableText('Erro: ${viewModel.errorMessage.value}', style: const TextStyle(color: Colors.red)),
              ),

            // List Area
            Expanded(
              child: viewModel.tombamentos.isEmpty && !viewModel.isLoading.value
                  ? const Center(child: Text('Nenhum tombamento encontrado neste ambiente.'))
                  : AnimationLimiter(
                      child: ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.all(16),
                        itemCount: viewModel.tombamentos.length + (viewModel.hasMoreData.value ? 1 : 0),
                        itemBuilder: (context, index) {
                          if (index == viewModel.tombamentos.length) {
                            return const Center(
                              child: Padding(
                                padding: EdgeInsets.all(16.0),
                                child: CircularProgressIndicator(),
                              ),
                            );
                          }

                          final tombamento = viewModel.tombamentos[index];
                          return AnimationConfiguration.staggeredList(
                            position: index,
                            duration: const Duration(milliseconds: 375),
                            child: SlideAnimation(
                              verticalOffset: 50.0,
                              child: FadeInAnimation(
                                child: Card(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  child: Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: ListTile(
                                      leading: CircleAvatar(
                                        backgroundColor: Theme.of(context).primaryColor,
                                        child: const Icon(Icons.qr_code, color: Colors.white),
                                      ),
                                      title: Text(
                                        'Tombamento: ${tombamento.numeroTombamento}', 
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)
                                      ),
                                      subtitle: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          const SizedBox(height: 4),
                                          Text('Categoria: ${_getNomeCategoria(tombamento.categoriaId)}'),
                                          if (tombamento.rfid != null && tombamento.rfid!.isNotEmpty) ...[
                                            const SizedBox(height: 2),
                                            Row(
                                              children: [
                                                Icon(Icons.nfc, size: 14, color: Theme.of(context).primaryColor),
                                                const SizedBox(width: 4),
                                                Text(
                                                  'RFID: ${tombamento.rfid}',
                                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                                ),
                                              ],
                                            ),
                                          ],
                                          if (tombamento.dataRegistro != null)
                                            Text('Registrado em: ${DateFormat('dd/MM/yyyy HH:mm').format(tombamento.dataRegistro!)}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                                        ],
                                      ),
                                      trailing: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          IconButton(
                                            icon: const Icon(Icons.edit, color: Colors.blue),
                                            onPressed: () => _showFormDialog(tombamento),
                                          ),
                                          IconButton(
                                            icon: const Icon(Icons.delete, color: Colors.red),
                                            onPressed: () => viewModel.deleteTombamento(tombamento.id!),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
            ),
          ],
        );
      }),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          if (categorias.isEmpty) {
            Get.snackbar('Atenção', 'Cadastre primeiro uma Categoria!', 
              snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.orange, colorText: Colors.white);
            return;
          }
          _showFormDialog();
        },
        icon: const Icon(Icons.add),
        label: const Text('Novo Item no Ambiente'),
      ),
    );
  }
}
