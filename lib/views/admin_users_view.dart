import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/auth_controller.dart';
import '../core/theme.dart';
import 'home_view.dart';

class AdminUsersView extends StatefulWidget {
  const AdminUsersView({super.key});

  @override
  State<AdminUsersView> createState() => _AdminUsersViewState();
}

class _AdminUsersViewState extends State<AdminUsersView> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final AuthController _authController = Get.find<AuthController>();

  void _showAddUserDialog() {
    final emailController = TextEditingController();
    bool isAdmin = false;
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(builder: (context, setDialogState) {
          return AlertDialog(
            title: Text(
              'Autorizar Usuário',
              style: GoogleFonts.inter(fontWeight: FontWeight.bold),
            ),
            content: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'E-mail',
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Informe o e-mail';
                      }
                      if (!GetUtils.isEmail(value.trim())) {
                        return 'E-mail inválido';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  CheckboxListTile(
                    title: const Text('Tornar Administrador'),
                    value: isAdmin,
                    activeColor: AppTheme.primaryColor,
                    onChanged: (val) {
                      setDialogState(() {
                        isAdmin = val ?? false;
                      });
                    },
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding: EdgeInsets.zero,
                  ),
                ],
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
                    final navigator = Navigator.of(context);
                    final messenger = ScaffoldMessenger.of(context);
                    try {
                      await _authController.addAuthorizedUser(
                        emailController.text,
                        isAdmin: isAdmin,
                      );
                      if (mounted) {
                        navigator.pop();
                        messenger.showSnackBar(
                          SnackBar(
                            content: const Text('Usuário autorizado com sucesso!'),
                            backgroundColor: Colors.green.shade700,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      }
                    } catch (e) {
                      if (mounted) {
                        messenger.showSnackBar(
                          SnackBar(
                            content: Text(e.toString()),
                            backgroundColor: Colors.red.shade700,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      }
                    }
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Adicionar'),
              ),
            ],
          );
        });
      },
    );
  }

  Future<void> _deleteUser(String docId, String email) async {
    final messenger = ScaffoldMessenger.of(context);
    if (email.toLowerCase() == _authController.userEmail?.toLowerCase()) {
      messenger.showSnackBar(
        SnackBar(
          content: const Text('Você não pode excluir sua própria conta por aqui.'),
          backgroundColor: Colors.red.shade700,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    try {
      await _firestore.collection('usuarios_autorizados').doc(docId).delete();
      if (mounted) {
        messenger.showSnackBar(
          SnackBar(
            content: const Text('Usuário removido da lista de autorizados.'),
            backgroundColor: Colors.green.shade700,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        messenger.showSnackBar(
          SnackBar(
            content: Text('Erro ao excluir: $e'),
            backgroundColor: Colors.red.shade700,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_authController.isAdmin) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Acesso Negado'),
          leading: IconButton(
            icon: const Icon(Icons.menu_rounded),
            onPressed: () => HomeView.scaffoldKey.currentState?.openDrawer(),
          ),
        ),
        body: const Center(
          child: Text('Somente administradores podem acessar esta tela.'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gerenciar Usuários'),
        leading: IconButton(
          icon: const Icon(Icons.menu_rounded),
          onPressed: () => HomeView.scaffoldKey.currentState?.openDrawer(),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _firestore
            .collection('usuarios_autorizados')
            .orderBy('email')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Erro: ${snapshot.error}'));
          }

          final docs = snapshot.data?.docs ?? [];

          if (docs.isEmpty) {
            return const Center(child: Text('Nenhum usuário cadastrado.'));
          }

          return AnimationLimiter(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: docs.length,
              itemBuilder: (context, index) {
                final doc = docs[index];
                final data = doc.data() as Map<String, dynamic>;
                final email = data['email'] ?? '';
                final isUserAdmin = data['isAdmin'] == true;

                return AnimationConfiguration.staggeredList(
                  position: index,
                  duration: const Duration(milliseconds: 375),
                  child: SlideAnimation(
                    verticalOffset: 50.0,
                    child: FadeInAnimation(
                      child: Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: isUserAdmin
                                ? Colors.orange.shade100
                                : AppTheme.primaryColor.withValues(alpha: 0.1),
                            child: Icon(
                              isUserAdmin ? Icons.admin_panel_settings : Icons.person,
                              color: isUserAdmin
                                  ? Colors.orange.shade800
                                  : AppTheme.primaryColor,
                            ),
                          ),
                          title: Text(
                            email,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(isUserAdmin ? 'Administrador' : 'Usuário'),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _deleteUser(doc.id, email),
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
        onPressed: _showAddUserDialog,
        icon: const Icon(Icons.person_add),
        label: const Text('Autorizar Usuário'),
      ),
    );
  }
}
