import 'package:firebase_auth/firebase_auth.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';

/// Tela de entrada dos voluntários: e-mail e senha.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.auth});

  final FirebaseAuth auth;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _senha = TextEditingController();
  final _confirmacao = TextEditingController();
  bool _ocupado = false;

  /// false = entrar; true = criar conta (mostra "Confirmar senha").
  bool _modoCriar = false;

  /// Mostrar ou esconder a senha (ícone do olho).
  bool _senhaVisivel = false;
  String? _erro;

  @override
  void dispose() {
    _email.dispose();
    _senha.dispose();
    _confirmacao.dispose();
    super.dispose();
  }

  /// Executa uma ação de login mostrando carregando e erros em português.
  Future<void> _executar(Future<void> Function() acao) async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _ocupado = true;
      _erro = null;
    });
    try {
      await acao();
      // Deu certo: o "portão" percebe o login e troca de tela sozinho.
    } on FirebaseAuthException catch (e) {
      setState(() => _erro = _mensagem(e.code));
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  Future<void> _entrar() => _executar(
    () => widget.auth.signInWithEmailAndPassword(
      email: _email.text.trim(),
      password: _senha.text,
    ),
  );

  Future<void> _criarConta() => _executar(
    () => widget.auth.createUserWithEmailAndPassword(
      email: _email.text.trim(),
      password: _senha.text,
    ),
  );

  Future<void> _esqueciSenha() async {
    final email = _email.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      setState(() => _erro = 'Digite seu e-mail para receber o link.');
      return;
    }
    try {
      await widget.auth.sendPasswordResetEmail(email: email);
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Enviamos um link para $email')));
    } on FirebaseAuthException catch (e) {
      setState(() => _erro = _mensagem(e.code));
    }
  }

  static String _mensagem(String codigo) => switch (codigo) {
    'invalid-credential' ||
    'wrong-password' ||
    'user-not-found' => 'E-mail ou senha incorretos.',
    'email-already-in-use' => 'Já existe uma conta com esse e-mail.',
    'weak-password' => 'A senha precisa ter pelo menos 6 caracteres.',
    'invalid-email' => 'E-mail inválido.',
    'too-many-requests' =>
      'Muitas tentativas. Espere um pouco e tente de novo.',
    'network-request-failed' => 'Sem internet. Verifique a conexão.',
    _ => 'Não foi possível entrar ($codigo).',
  };

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;

    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  FaIcon(FontAwesomeIcons.paw, size: 56, color: cores.primary),
                  const SizedBox(height: 16),
                  Text(
                    'Censo Animal Guarapuava',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Entre com sua conta de voluntário',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 32),
                  TextFormField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [AutofillHints.email],
                    decoration: const InputDecoration(
                      labelText: 'E-mail',
                      prefixIcon: Icon(Icons.email_outlined),
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => (v == null || !v.contains('@'))
                        ? 'Digite um e-mail válido'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _senha,
                    obscureText: !_senhaVisivel,
                    autofillHints: [
                      _modoCriar
                          ? AutofillHints.newPassword
                          : AutofillHints.password,
                    ],
                    decoration: InputDecoration(
                      labelText: 'Senha',
                      prefixIcon: const Icon(Icons.lock_outline),
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        tooltip: _senhaVisivel
                            ? 'Esconder senha'
                            : 'Mostrar senha',
                        icon: Icon(
                          _senhaVisivel
                              ? Icons.visibility_off
                              : Icons.visibility,
                        ),
                        onPressed: () =>
                            setState(() => _senhaVisivel = !_senhaVisivel),
                      ),
                    ),
                    validator: (v) => (v == null || v.length < 6)
                        ? 'Mínimo de 6 caracteres'
                        : null,
                    onFieldSubmitted: (_) => _modoCriar ? null : _entrar(),
                  ),
                  if (_modoCriar) ...[
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _confirmacao,
                      obscureText: !_senhaVisivel,
                      decoration: const InputDecoration(
                        labelText: 'Confirmar senha',
                        prefixIcon: Icon(Icons.lock_outline),
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) =>
                          v != _senha.text ? 'As senhas não são iguais' : null,
                      onFieldSubmitted: (_) => _criarConta(),
                    ),
                  ],
                  if (_erro != null) ...[
                    const SizedBox(height: 12),
                    Text(_erro!, style: TextStyle(color: cores.error)),
                  ],
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: _ocupado
                        ? null
                        : (_modoCriar ? _criarConta : _entrar),
                    child: _ocupado
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(_modoCriar ? 'Criar conta' : 'Entrar'),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: _ocupado
                        ? null
                        : () => setState(() {
                            _modoCriar = !_modoCriar;
                            _erro = null;
                            _confirmacao.clear();
                          }),
                    child: Text(
                      _modoCriar
                          ? 'Já tenho conta: entrar'
                          : 'Não tem conta? Criar conta',
                    ),
                  ),
                  if (!_modoCriar)
                    TextButton(
                      onPressed: _ocupado ? null : _esqueciSenha,
                      child: const Text('Esqueci a senha'),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
