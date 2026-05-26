import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import '../models/tombamento_model.dart';
import '../models/categoria_model.dart';
import '../models/ambiente_model.dart';
import '../services/tombamento_service.dart';
import '../services/categoria_service.dart';
import '../services/ambiente_service.dart';
import 'package:intl/intl.dart';

class TombamentosScreen extends StatefulWidget {
  const TombamentosScreen({super.key});

  @override
  State<TombamentosScreen> createState() => _TombamentosScreenState();
}

class _TombamentosScreenState extends State<TombamentosScreen> {
  final TombamentoService _tombamentoService = TombamentoService();
  final CategoriaService _categoriaService = CategoriaService();
  final AmbienteService _ambienteService = AmbienteService();

  List<CategoriaModel> _categorias = [];
  List<AmbienteModel> _ambientes = [];

  @override
  void initState() {
    super.initState();
    _loadDependencias();
  }

  void _loadDependencias() {
    _categoriaService.getCategorias().listen((data) {
      if (mounted) setState(() => _categorias = data);
    });
    _ambienteService.getAmbientes().listen((data) {
      if (mounted) setState(() => _ambientes = data);
    });
  }

  String _getNomeCategoria(String id) {
    try {
      return _categorias.firstWhere((c) => c.id == id).nome;
    } catch (e) {
      return 'Categoria Desconhecida';
    }
  }

  String _getNomeAmbiente(String id) {
    try {
      return _ambientes.firstWhere((a) => a.id == id).nome;
    } catch (e) {
      return 'Ambiente Desconhecido';
    }
  }

  void _showFormDialog([TombamentoModel? tombamento]) {
    final numTombamentoController = TextEditingController(text: tombamento?.numeroTombamento);
    String? selectedCategoriaId = tombamento?.categoriaId;
    String? selectedAmbienteId = tombamento?.ambienteId;
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(builder: (context, setDialogState) {
          return AlertDialog(
            title: Text(tombamento == null ? 'Novo Tombamento' : 'Editar Tombamento'),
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
                    DropdownButtonFormField<String>(
                      value: _categorias.any((c) => c.id == selectedCategoriaId) ? selectedCategoriaId : null,
                      decoration: const InputDecoration(labelText: 'Categoria'),
                      items: _categorias.map((c) {
                        return DropdownMenuItem(
                          value: c.id,
                          child: Text(c.nome),
                        );
                      }).toList(),
                      onChanged: (val) => setDialogState(() => selectedCategoriaId = val),
                      validator: (value) => value == null ? 'Selecione uma categoria' : null,
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: _ambientes.any((a) => a.id == selectedAmbienteId) ? selectedAmbienteId : null,
                      decoration: const InputDecoration(labelText: 'Ambiente'),
                      items: _ambientes.map((a) {
                        return DropdownMenuItem(
                          value: a.id,
                          child: Text(a.nome),
                        );
                      }).toList(),
                      onChanged: (val) => setDialogState(() => selectedAmbienteId = val),
                      validator: (value) => value == null ? 'Selecione um ambiente' : null,
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancelar'),
              ),
              ElevatedButton(
                onPressed: () async {
                  if (formKey.currentState!.validate()) {
                    if (tombamento == null) {
                      await _tombamentoService.addTombamento(TombamentoModel(
                        numeroTombamento: numTombamentoController.text,
                        categoriaId: selectedCategoriaId!,
                        ambienteId: selectedAmbienteId!,
                      ));
                    } else {
                      tombamento.numeroTombamento = numTombamentoController.text;
                      tombamento.categoriaId = selectedCategoriaId!;
                      tombamento.ambienteId = selectedAmbienteId!;
                      await _tombamentoService.updateTombamento(tombamento);
                    }
                    if (mounted) Navigator.pop(context);
                  }
                },
                child: const Text('Salvar'),
              ),
            ],
          );
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Controle de Tombamentos')),
      body: StreamBuilder<List<TombamentoModel>>(
        stream: _tombamentoService.getTombamentos(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Erro: ${snapshot.error}'));
          }
          
          final tombamentos = snapshot.data ?? [];
          
          if (tombamentos.isEmpty) {
            return const Center(child: Text('Nenhum equipamento tombado.'));
          }

          return AnimationLimiter(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: tombamentos.length,
              itemBuilder: (context, index) {
                final tombamento = tombamentos[index];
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
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ListTile(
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
                                    Text('Ambiente: ${_getNomeAmbiente(tombamento.ambienteId)}'),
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
                                      onPressed: () => _tombamentoService.deleteTombamento(tombamento.id!),
                                    ),
                                  ],
                                ),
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
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          if (_categorias.isEmpty || _ambientes.isEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Cadastre primeiro uma Categoria e um Ambiente!'))
            );
            return;
          }
          _showFormDialog();
        },
        icon: const Icon(Icons.add),
        label: const Text('Novo Tombamento'),
      ),
    );
  }
}
