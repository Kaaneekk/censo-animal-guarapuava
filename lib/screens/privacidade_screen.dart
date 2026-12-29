import 'package:material_ui/material_ui.dart';

/// Aviso de privacidade (LGPD), mostrado no primeiro acesso.
/// Pedido da Comissão: "proteção dos dados pessoais".
class PrivacidadeScreen extends StatelessWidget {
  const PrivacidadeScreen({
    super.key,
    required this.onAceitar,
    required this.onSair,
  });

  final VoidCallback onAceitar;
  final VoidCallback onSair;

  @override
  Widget build(BuildContext context) {
    final estilo = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Privacidade dos dados')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text('Antes de começar', style: estilo.headlineSmall),
              const SizedBox(height: 16),
              const _Item(
                Icons.pets,
                'O que o app registra',
                'Dados dos animais: foto, local (GPS), bairro, espécie, '
                    'situação, saúde e outras características.',
              ),
              const _Item(
                Icons.person_outline,
                'Seus dados',
                'Seu e-mail (para entrar no app) e a identificação de quem '
                    'fez cada registro.',
              ),
              const _Item(
                Icons.block,
                'O que NÃO registramos',
                'Nome, telefone ou endereço de tutores. Nas fotos, evite '
                    'pessoas, rostos, placas de carro e números de casas.',
              ),
              const _Item(
                Icons.groups_outlined,
                'Quem usa os dados',
                'A Comissão Especial para a Proteção Animal de Guarapuava, '
                    'para o censo e o planejamento de ações (castração, '
                    'atendimento veterinário, políticas públicas).',
              ),
              const _Item(
                Icons.lock_outline,
                'Segurança',
                'Só voluntários aprovados pela Comissão acessam o app. '
                    'Você pode pedir a exclusão da sua conta a qualquer momento.',
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: onAceitar,
                child: const Text('Entendi e concordo'),
              ),
              const SizedBox(height: 8),
              TextButton(onPressed: onSair, child: const Text('Sair')),
            ],
          ),
        ),
      ),
    );
  }
}

class _Item extends StatelessWidget {
  const _Item(this.icone, this.titulo, this.texto);

  final IconData icone;
  final String titulo;
  final String texto;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: Icon(icone),
    title: Text(titulo),
    subtitle: Text(texto),
  );
}
