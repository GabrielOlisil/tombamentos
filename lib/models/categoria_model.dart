class CategoriaModel {
  String? id;
  String nome;

  CategoriaModel({
    this.id,
    required this.nome,
  });

  Map<String, dynamic> toMap() {
    return {
      'nome': nome,
    };
  }

  factory CategoriaModel.fromMap(Map<String, dynamic> map, String documentId) {
    return CategoriaModel(
      id: documentId,
      nome: map['nome'] ?? '',
    );
  }
}
