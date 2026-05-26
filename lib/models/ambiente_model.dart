class AmbienteModel {
  String? id;
  String nome;

  AmbienteModel({
    this.id,
    required this.nome,
  });

  Map<String, dynamic> toMap() {
    return {
      'nome': nome,
    };
  }

  factory AmbienteModel.fromMap(Map<String, dynamic> map, String documentId) {
    return AmbienteModel(
      id: documentId,
      nome: map['nome'] ?? '',
    );
  }
}
