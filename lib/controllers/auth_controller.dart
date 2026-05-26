import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';

class AuthController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  var isLoading = false.obs;
  var errorMessage = RxnString();
  var currentUser = Rxn<User>();
  var userDoc = Rxn<DocumentSnapshot>();

  @override
  void onInit() {
    super.onInit();
    currentUser.value = _auth.currentUser;
    _auth.authStateChanges().listen((user) {
      currentUser.value = user;
    });
  }

  /// Retorna o email do usuário logado
  String? get userEmail => currentUser.value?.email;

  /// Verifica se o usuário atual é admin
  bool get isAdmin {
    if (userDoc.value == null) return false;
    final data = userDoc.value!.data() as Map<String, dynamic>?;
    return data?['isAdmin'] == true;
  }

  /// Login com Firebase Auth + verificação na coleção usuarios_autorizados
  Future<bool> login(String email, String senha) async {
    isLoading.value = true;
    errorMessage.value = null;

    try {
      // 1. Autenticar no Firebase Auth
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: senha,
      );

      if (credential.user == null) {
        errorMessage.value = 'Erro ao autenticar. Tente novamente.';
        isLoading.value = false;
        return false;
      }

      // 2. Verificar se o email está na coleção usuarios_autorizados
      final querySnapshot = await _firestore
          .collection('usuarios_autorizados')
          .where('email', isEqualTo: email.trim().toLowerCase())
          .limit(1)
          .get();

      if (querySnapshot.docs.isEmpty) {
        // Email não autorizado — fazer logout e retornar erro
        await _auth.signOut();
        errorMessage.value = 'Acesso não autorizado. Contate o administrador.';
        isLoading.value = false;
        return false;
      }

      userDoc.value = querySnapshot.docs.first;
      isLoading.value = false;
      return true;
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'user-not-found':
          errorMessage.value = 'Usuário não encontrado.';
          break;
        case 'wrong-password':
          errorMessage.value = 'Senha incorreta.';
          break;
        case 'invalid-email':
          errorMessage.value = 'E-mail inválido.';
          break;
        case 'user-disabled':
          errorMessage.value = 'Conta desativada.';
          break;
        case 'invalid-credential':
          errorMessage.value = 'Credenciais inválidas. Verifique e-mail e senha.';
          break;
        default:
          errorMessage.value = 'Erro de autenticação: ${e.message}';
      }
      isLoading.value = false;
      return false;
    } catch (e) {
      errorMessage.value = 'Erro inesperado: $e';
      isLoading.value = false;
      return false;
    }
  }

  /// Registra um novo usuário.
  /// O primeiro a se registrar se torna admin automaticamente.
  /// Os demais precisam que o admin adicione o email em usuarios_autorizados.
  /// Retorna: 'admin' se virou admin, 'pending' se precisa de aprovação, ou null em caso de erro.
  Future<String?> register(String email, String senha) async {
    isLoading.value = true;
    errorMessage.value = null;

    try {
      // 1. Criar conta no Firebase Auth
      await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: senha,
      );

      // 2. Verificar se é o primeiro usuário (coleção vazia = vira admin)
      final snapshot = await _firestore
          .collection('usuarios_autorizados')
          .limit(1)
          .get();

      if (snapshot.docs.isEmpty) {
        // Primeiro usuário → admin
        await _firestore.collection('usuarios_autorizados').add({
          'email': email.trim().toLowerCase(),
          'isAdmin': true,
          'aceitouTermos': false,
        });
        isLoading.value = false;
        return 'admin';
      } else {
        // Não é o primeiro → precisa de autorização do admin
        // Faz logout pois não tem acesso ainda
        await _auth.signOut();
        isLoading.value = false;
        return 'pending';
      }
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'email-already-in-use':
          errorMessage.value = 'Este e-mail já está cadastrado.';
          break;
        case 'weak-password':
          errorMessage.value = 'A senha deve ter no mínimo 6 caracteres.';
          break;
        case 'invalid-email':
          errorMessage.value = 'E-mail inválido.';
          break;
        default:
          errorMessage.value = 'Erro no cadastro: ${e.message}';
      }
      isLoading.value = false;
      return null;
    } catch (e) {
      errorMessage.value = 'Erro inesperado: $e';
      isLoading.value = false;
      return null;
    }
  }

  /// Verifica se o usuário aceitou os termos de uso
  Future<bool> checkTermsAccepted() async {
    try {
      final email = currentUser.value?.email;
      if (email == null) return false;

      final querySnapshot = await _firestore
          .collection('usuarios_autorizados')
          .where('email', isEqualTo: email.toLowerCase())
          .limit(1)
          .get();

      if (querySnapshot.docs.isEmpty) return false;

      userDoc.value = querySnapshot.docs.first;
      final data = querySnapshot.docs.first.data();
      return data['aceitouTermos'] == true;
    } catch (e) {
      debugPrint('Erro ao verificar termos: $e');
      return false;
    }
  }

  /// Adiciona um novo usuário autorizado na coleção (Acesso de Admin)
  Future<void> addAuthorizedUser(String email, {bool isAdmin = false}) async {
    try {
      // Verifica se já existe
      final querySnapshot = await _firestore
          .collection('usuarios_autorizados')
          .where('email', isEqualTo: email.trim().toLowerCase())
          .limit(1)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        throw Exception('Usuário já autorizado.');
      }

      await _firestore.collection('usuarios_autorizados').add({
        'email': email.trim().toLowerCase(),
        'isAdmin': isAdmin,
        'aceitouTermos': false,
      });
    } catch (e) {
      debugPrint('Erro ao adicionar usuário autorizado: $e');
      rethrow;
    }
  }

  /// Aceita os termos de uso — atualiza o campo no Firestore
  Future<void> acceptTerms() async {
    try {
      if (userDoc.value != null) {
        await userDoc.value!.reference.update({'aceitouTermos': true});
      } else {
        // Buscar documento novamente caso não esteja em cache
        final email = currentUser.value?.email;
        if (email == null) return;

        final querySnapshot = await _firestore
            .collection('usuarios_autorizados')
            .where('email', isEqualTo: email.toLowerCase())
            .limit(1)
            .get();

        if (querySnapshot.docs.isNotEmpty) {
          userDoc.value = querySnapshot.docs.first;
          await querySnapshot.docs.first.reference.update({'aceitouTermos': true});
        }
      }
    } catch (e) {
      debugPrint('Erro ao aceitar termos: $e');
      rethrow;
    }
  }

  /// Logout
  Future<void> logout() async {
    await _auth.signOut();
    userDoc.value = null;
  }

  /// Exclui completamente a conta do usuário
  Future<void> deleteAccount() async {
    isLoading.value = true;
    errorMessage.value = null;

    try {
      final user = _auth.currentUser;
      if (user == null) {
        errorMessage.value = 'Nenhum usuário logado.';
        isLoading.value = false;
        return;
      }

      // 1. Excluir documento do Firestore
      if (userDoc.value != null) {
        await userDoc.value!.reference.delete();
      } else {
        // Buscar e excluir pelo email
        final email = user.email;
        if (email != null) {
          final querySnapshot = await _firestore
              .collection('usuarios_autorizados')
              .where('email', isEqualTo: email.toLowerCase())
              .limit(1)
              .get();

          for (var doc in querySnapshot.docs) {
            await doc.reference.delete();
          }
        }
      }

      // 2. Excluir conta do Firebase Auth
      await user.delete();

      userDoc.value = null;
      isLoading.value = false;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'requires-recent-login') {
        errorMessage.value =
            'Por segurança, faça login novamente antes de excluir a conta.';
      } else {
        errorMessage.value = 'Erro ao excluir conta: ${e.message}';
      }
      isLoading.value = false;
      rethrow;
    } catch (e) {
      errorMessage.value = 'Erro inesperado: $e';
      isLoading.value = false;
      rethrow;
    }
  }
}
