import 'package:material_ui/material_ui.dart';

/// Mostrada para quem criou conta mas ainda não foi aprovado pela comissão.
class AguardandoScreen extends StatelessWidget {
  const AguardandoScreen({
    super.key,
    required this.email,
    required this.onSair,
  });

  final String email;
  final VoidCallback onSair;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.hourglass_top, size: 56, color: cores.primary),
                const SizedBox(height: 16),
                Text(
                  'Aguardando aprovação',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 12),
                Text(
                  'Sua conta ($email) foi criada. Assim que a comissão '
                  'aprovar, o app libera sozinho, sem precisar sair.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                OutlinedButton.icon(
                  onPressed: onSair,
                  icon: const Icon(Icons.logout),
                  label: const Text('Sair'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
