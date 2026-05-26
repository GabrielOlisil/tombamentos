import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/auth_controller.dart';
import '../core/theme.dart';
import 'home_view.dart';

class TermsView extends StatefulWidget {
  const TermsView({super.key});

  @override
  State<TermsView> createState() => _TermsViewState();
}

class _TermsViewState extends State<TermsView> {
  bool _accepted = false;
  bool _isLoading = false;

  Future<void> _handleAccept() async {
    setState(() => _isLoading = true);

    try {
      final authController = Get.find<AuthController>();
      await authController.acceptTerms();

      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const HomeView()),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro ao salvar aceite: $e'),
            backgroundColor: Colors.red.shade700,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('Termos de Uso'),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            tooltip: 'Sair',
            onPressed: () async {
              final navigator = Navigator.of(context);
              final authController = Get.find<AuthController>();
              await authController.logout();
              if (mounted) {
                navigator.pushReplacementNamed('/login');
              }
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Terms content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 20,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Center(
                      child: Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppTheme.primaryColor.withValues(alpha: 0.1),
                        ),
                        child: Icon(
                          Icons.description_rounded,
                          color: AppTheme.primaryColor,
                          size: 30,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Center(
                      child: Text(
                        'Termos de Uso',
                        style: GoogleFonts.inter(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Center(
                      child: Text(
                        'Última atualização: maio de 2026',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),

                    _buildSection(
                      '1. Natureza do Aplicativo',
                      'Este aplicativo ("Controle de Tombamentos") é um projeto desenvolvido com '
                      'fins exclusivamente acadêmicos, como parte do curso de Análise e Desenvolvimento '
                      'de Sistemas (ADS) do Instituto Federal de Rondônia (IFRO), Campus Ariquemes. '
                      'Não se trata de um produto comercial.',
                    ),
                    _buildSection(
                      '2. Acesso e Autorização',
                      'O acesso ao aplicativo é restrito a usuários previamente autorizados pelo '
                      'administrador do sistema. O cadastro do usuário é realizado exclusivamente '
                      'pelo administrador, que registra o e-mail do usuário na base de dados.',
                    ),
                    _buildSection(
                      '3. Coleta e Armazenamento de Dados',
                      'Os dados inseridos no aplicativo (ambientes, categorias, tombamentos) são '
                      'armazenados no serviço Cloud Firestore, do Google Firebase. Os dados pessoais '
                      'limitam-se ao endereço de e-mail utilizado para autenticação. '
                      'Não coletamos informações de localização, contatos, fotos ou quaisquer outros '
                      'dados pessoais além do e-mail.',
                    ),
                    _buildSection(
                      '4. Uso dos Dados',
                      'Os dados são utilizados exclusivamente para o funcionamento do aplicativo '
                      'e para fins acadêmicos. Não compartilhamos dados com terceiros para '
                      'fins comerciais ou publicitários.',
                    ),
                    _buildSection(
                      '5. Exclusão de Dados',
                      'O usuário pode, a qualquer momento, solicitar a exclusão completa de sua '
                      'conta e de todos os seus dados pessoais diretamente pelo aplicativo, '
                      'através da opção "Excluir minha conta" disponível no menu lateral.',
                    ),
                    _buildSection(
                      '6. Isenção de Responsabilidade',
                      'Por se tratar de um projeto acadêmico, os desenvolvedores não se responsabilizam '
                      'por eventuais perdas de dados, indisponibilidades do serviço ou qualquer '
                      'dano decorrente do uso do aplicativo. O uso é feito por conta e risco do usuário.',
                    ),
                    _buildSection(
                      '7. Contato',
                      'Em caso de dúvidas ou solicitações relacionadas aos seus dados ou ao '
                      'funcionamento do aplicativo, entre em contato com a coordenação do curso '
                      'de ADS do IFRO – Campus Ariquemes.',
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Bottom bar with checkbox and button
          Container(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 16,
              bottom: MediaQuery.of(context).padding.bottom + 16,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Checkbox
                InkWell(
                  onTap: () => setState(() => _accepted = !_accepted),
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: _accepted
                                ? AppTheme.primaryColor
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: _accepted
                                  ? AppTheme.primaryColor
                                  : Colors.grey.shade400,
                              width: 2,
                            ),
                          ),
                          child: _accepted
                              ? const Icon(Icons.check, size: 16, color: Colors.white)
                              : null,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Li e aceito os termos de uso',
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Button
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _accepted && !_isLoading ? _handleAccept : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryColor,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: Colors.grey.shade300,
                      disabledForegroundColor: Colors.grey.shade500,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      textStyle: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : const Text('Continuar'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(String title, String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.inter(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppTheme.primaryColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            content,
            style: GoogleFonts.inter(
              fontSize: 14,
              height: 1.6,
              color: Colors.grey.shade800,
            ),
          ),
        ],
      ),
    );
  }
}
