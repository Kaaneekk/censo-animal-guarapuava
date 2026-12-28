import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../data/bairros.dart';
import '../data/localizacao.dart';
import '../data/registros_repository.dart';
import '../models/registro_animal.dart';

class CadastroScreen extends StatefulWidget {
  const CadastroScreen({
    super.key,
    required this.repo,
    required this.usuarioAtual,
    this.existente,
  });

  final RegistrosRepository repo;

  /// Se informado, a tela abre para CORRIGIR este registro.
  final RegistroAnimal? existente;

  /// uid do voluntário logado (vai junto no registro).
  final String usuarioAtual;

  @override
  State<CadastroScreen> createState() => _CadastroScreenState();
}

class _CadastroScreenState extends State<CadastroScreen> {
  final _form = GlobalKey<FormState>();
  RegistroAnimal? get _e => widget.existente;
  bool get _editando => _e != null;

  late final _observacao = TextEditingController(text: _e?.observacao);
  late final _nome = TextEditingController(text: _e?.nome);
  late final _raca = TextEditingController(text: _e?.raca);

  // Chaves para rolar a tela até o campo obrigatório que faltou.
  final _chaveBairro = GlobalKey();
  final _chaveSituacao = GlobalKey();
  final _chaveCor = GlobalKey();

  late Especie _especie = _e?.especie ?? Especie.cao;
  late Porte _porte = _e?.porte ?? Porte.medio;
  late Sexo _sexo = _e?.sexo ?? Sexo.naoIdentificado;
  late Castrado _castrado = _e?.castrado ?? Castrado.naoSei;
  late Cor? _cor = _e?.cor;
  late Idade _idade = _e?.idade ?? Idade.naoSei;
  late Vacinacao _vacinacao = _e?.vacinacao ?? Vacinacao.naoSei;
  late EstadoSaude _saude = _e?.saude ?? EstadoSaude.bom;
  late bool _ferimentos = _e?.ferimentos ?? false;
  late bool _doenca = _e?.doenca ?? false;
  late bool _desnutricao = _e?.desnutricao ?? false;

  /// Obrigatória e sem valor padrão: o voluntário precisa escolher.
  late SituacaoAnimal? _situacao = _e?.situacao;
  late FonteInformacao _fonte = _e?.fonte ?? FonteInformacao.observada;
  late final List<String> _opcoesBairro = [
    ...Bairros.oficiais.nomes,
    Bairros.foraDaArea,
  ];

  /// Começa com o último bairro usado (se ele existir na lista oficial).
  /// Na edição, mantém o bairro do registro.
  late String? _bairro = _editando
      ? (_opcoesBairro.contains(_e!.bairro) ? _e!.bairro : null)
      : (_opcoesBairro.contains(widget.repo.ultimoBairro)
            ? widget.repo.ultimoBairro
            : null);

  /// true quando o bairro veio do GPS; false quando o voluntário escolheu.
  bool _bairroDoGps = false;
  late bool _bairroEscolhidoAMao = _editando;

  /// Localização GPS: null enquanto busca.
  ResultadoLocalizacao? _local;

  @override
  void initState() {
    super.initState();
    if (_editando) {
      // Na correção, mantém a localização original (o coordenador pode
      // estar em outro lugar). O botão "Atualizar" ainda funciona.
      final e = _e!;
      _local = e.temLocalizacao
          ? ResultadoLocalizacao.ok(e.latitude!, e.longitude!, e.precisao ?? 0)
          : const ResultadoLocalizacao.falha('Registro sem localização.');
    } else {
      _buscarLocalizacao(); // já começa a buscar ao abrir o cadastro
    }
  }

  Future<void> _buscarLocalizacao() async {
    setState(() => _local = null);
    final r = await obterLocalizacao();
    if (!mounted) return;
    setState(() {
      _local = r;
      // Preenche o bairro pelo GPS, a não ser que o voluntário já tenha
      // escolhido à mão nesta tela.
      if (r.sucesso && !_bairroEscolhidoAMao) {
        _bairro =
            Bairros.oficiais.encontrar(r.latitude!, r.longitude!) ??
            Bairros.foraDaArea;
        _bairroDoGps = true;
      }
    });
  }

  late Uint8List? _foto = _e?.foto;

  Future<void> _escolherFoto(ImageSource origem) async {
    final arquivo = await ImagePicker().pickImage(
      source: origem,
      // Foto reduzida: economiza internet e cabe no documento do Firestore
      // (limite de 1 MB) até a sprint 2, quando vai para o Cloud Storage.
      maxWidth: 800,
      imageQuality: 60,
    );
    if (arquivo == null) return; // usuário cancelou
    final bytes = await arquivo.readAsBytes();
    setState(() => _foto = bytes);
  }

  @override
  void dispose() {
    _observacao.dispose();
    _raca.dispose();
    _nome.dispose();
    super.dispose();
  }

  void _salvar() {
    if (!_form.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Preencha os campos em vermelho')),
      );
      // Leva o voluntário até o primeiro campo que faltou.
      final chave = _bairro == null
          ? _chaveBairro
          : (_situacao == null ? _chaveSituacao : _chaveCor);
      final alvo = chave.currentContext;
      if (alvo != null) {
        Scrollable.ensureVisible(
          alvo,
          duration: const Duration(milliseconds: 300),
          alignment: 0.1,
        );
      }
      return;
    }
    widget.repo.ultimoBairro = _bairro;

    final registro = RegistroAnimal(
      id: _e?.id ?? widget.repo.novoId(),
      especie: _especie,
      porte: _porte,
      sexo: _sexo,
      castrado: _castrado,
      cor: _cor!,
      saude: _saude,
      situacao: _situacao!,
      fonte: _fonte,
      idade: _idade,
      raca: _raca.text.trim(),
      vacinacao: _vacinacao,
      ferimentos: _ferimentos,
      doenca: _doenca,
      desnutricao: _desnutricao,
      bairro: _bairro!,
      // Na correção, mantém a data e o autor originais.
      dataHora: _e?.dataHora ?? DateTime.now(),
      observacao: _observacao.text.trim(),
      nome: _nome.text.trim(),
      criadoPor: _e?.criadoPor ?? widget.usuarioAtual,
      latitude: _local?.latitude,
      longitude: _local?.longitude,
      precisao: _local?.precisao,
      foto: _foto,
    );
    if (_editando) {
      // Se o servidor recusar (ex.: sem permissão), avisa em vez de falhar calado.
      final mensageiro = ScaffoldMessenger.of(context);
      widget.repo.atualizar(registro).catchError((Object e) {
        mensageiro.showSnackBar(
          SnackBar(content: Text('A correção não foi salva: $e')),
        );
      });
    } else {
      widget.repo.adicionar(registro);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _editando
              ? 'Registro corrigido'
              : '${_especie.rotulo} registrado no bairro $_bairro',
        ),
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(_editando ? 'Corrigir registro' : 'Cadastrar animal'),
      ),
      body: Form(
        key: _form,
        // SingleChildScrollView (e não ListView) para todos os campos
        // existirem ao mesmo tempo e a tela conseguir rolar até eles.
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Foto do animal
              Container(
                height: 220,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: cores.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: _foto != null
                    ? Image.memory(_foto!, fit: BoxFit.contain)
                    : const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.photo_camera_outlined, size: 48),
                          SizedBox(height: 8),
                          Text('Tire ou escolha uma foto do animal'),
                        ],
                      ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _escolherFoto(ImageSource.camera),
                      icon: const Icon(Icons.photo_camera),
                      label: const Text('Câmera'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _escolherFoto(ImageSource.gallery),
                      icon: const Icon(Icons.photo_library),
                      label: const Text('Galeria'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _CartaoLocalizacao(
                local: _local,
                onTentarDeNovo: _buscarLocalizacao,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _nome,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Nome ou apelido (se souber)',
                  hintText: 'Ex.: Pretinho da praça',
                  prefixIcon: Icon(Icons.badge_outlined),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),

              // Bairro: preenchido pelo GPS (bairros oficiais do IBGE);
              // o voluntário confere e pode trocar.
              KeyedSubtree(
                key: _chaveBairro,
                child: DropdownButtonFormField<String>(
                  // A key muda quando o GPS preenche, para o campo se atualizar.
                  key: ValueKey('bairro-$_bairro'),
                  initialValue: _bairro,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: 'Bairro',
                    helperText: _bairroDoGps
                        ? 'Preenchido pelo GPS — confira'
                        : 'Escolha o bairro',
                    prefixIcon: const Icon(Icons.location_on_outlined),
                    border: const OutlineInputBorder(),
                  ),
                  items: [
                    for (final b in _opcoesBairro)
                      DropdownMenuItem(value: b, child: Text(b)),
                  ],
                  onChanged: (v) => setState(() {
                    _bairro = v;
                    _bairroDoGps = false;
                    _bairroEscolhidoAMao = true;
                  }),
                  validator: (v) => v == null ? 'Escolha o bairro' : null,
                ),
              ),
              const SizedBox(height: 16),

              // Situação do animal: o ponto mais importante para a Comissão.
              DropdownButtonFormField<SituacaoAnimal>(
                key: _chaveSituacao,
                initialValue: _situacao,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Situação do animal',
                  prefixIcon: Icon(Icons.home_outlined),
                  border: OutlineInputBorder(),
                ),
                items: [
                  for (final s in SituacaoAnimal.values)
                    DropdownMenuItem(value: s, child: Text(s.rotulo)),
                ],
                onChanged: (v) => setState(() => _situacao = v),
                validator: (v) => v == null ? 'Escolha a situação' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<FonteInformacao>(
                initialValue: _fonte,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Essa informação foi...',
                  helperText:
                      'Ex.: circula solto não quer dizer que foi abandonado',
                  prefixIcon: Icon(Icons.fact_check_outlined),
                  border: OutlineInputBorder(),
                ),
                items: [
                  for (final f in FonteInformacao.values)
                    DropdownMenuItem(value: f, child: Text(f.rotulo)),
                ],
                onChanged: (v) => setState(() => _fonte = v!),
              ),
              const SizedBox(height: 20),

              const _Titulo('Espécie'),
              SegmentedButton<Especie>(
                segments: [
                  for (final e in Especie.values)
                    ButtonSegment(value: e, label: Text(e.rotulo)),
                ],
                selected: {_especie},
                onSelectionChanged: (s) => setState(() => _especie = s.first),
              ),
              const SizedBox(height: 16),

              const _Titulo('Porte'),
              SegmentedButton<Porte>(
                segments: [
                  for (final p in Porte.values)
                    ButtonSegment(value: p, label: Text(p.rotulo)),
                ],
                selected: {_porte},
                onSelectionChanged: (s) => setState(() => _porte = s.first),
              ),
              const SizedBox(height: 16),

              const _Titulo('Sexo'),
              SegmentedButton<Sexo>(
                segments: [
                  for (final s in Sexo.values)
                    ButtonSegment(value: s, label: Text(s.rotulo)),
                ],
                selected: {_sexo},
                onSelectionChanged: (s) => setState(() => _sexo = s.first),
              ),
              const SizedBox(height: 16),

              DropdownButtonFormField<Idade>(
                initialValue: _idade,
                decoration: const InputDecoration(
                  labelText: 'Idade aproximada',
                  prefixIcon: Icon(Icons.cake_outlined),
                  border: OutlineInputBorder(),
                ),
                items: [
                  for (final i in Idade.values)
                    DropdownMenuItem(value: i, child: Text(i.rotulo)),
                ],
                onChanged: (v) => setState(() => _idade = v!),
              ),
              const SizedBox(height: 16),

              const _Titulo('Castrado?'),
              SegmentedButton<Castrado>(
                segments: [
                  for (final c in Castrado.values)
                    ButtonSegment(value: c, label: Text(c.rotulo)),
                ],
                selected: {_castrado},
                onSelectionChanged: (s) => setState(() => _castrado = s.first),
              ),
              const SizedBox(height: 16),

              const _Titulo('Vacinação (se souber)'),
              SegmentedButton<Vacinacao>(
                segments: [
                  for (final v in Vacinacao.values)
                    ButtonSegment(value: v, label: Text(v.rotulo)),
                ],
                selected: {_vacinacao},
                onSelectionChanged: (s) => setState(() => _vacinacao = s.first),
              ),
              const SizedBox(height: 20),

              DropdownButtonFormField<Cor>(
                key: _chaveCor,
                initialValue: _cor,
                decoration: const InputDecoration(
                  labelText: 'Cor / pelagem',
                  prefixIcon: Icon(Icons.palette_outlined),
                  border: OutlineInputBorder(),
                ),
                items: [
                  for (final c in Cor.values)
                    DropdownMenuItem(value: c, child: Text(c.rotulo)),
                ],
                onChanged: (v) => setState(() => _cor = v),
                validator: (v) => v == null ? 'Escolha a cor' : null,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _raca,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Raça (deixe vazio se for SRD)',
                  hintText: 'Ex.: Pinscher, Border Collie',
                  prefixIcon: Icon(Icons.pets),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),

              DropdownButtonFormField<EstadoSaude>(
                initialValue: _saude,
                decoration: const InputDecoration(
                  labelText: 'Condição geral de saúde (aparente)',
                  prefixIcon: Icon(Icons.healing),
                  border: OutlineInputBorder(),
                ),
                items: [
                  for (final s in EstadoSaude.values)
                    DropdownMenuItem(value: s, child: Text(s.rotulo)),
                ],
                onChanged: (v) => setState(() => _saude = v!),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  FilterChip(
                    label: const Text('Ferimentos'),
                    selected: _ferimentos,
                    onSelected: (v) => setState(() => _ferimentos = v),
                  ),
                  FilterChip(
                    label: const Text('Sinais de doença'),
                    selected: _doenca,
                    onSelected: (v) => setState(() => _doenca = v),
                  ),
                  FilterChip(
                    label: const Text('Desnutrição'),
                    selected: _desnutricao,
                    onSelected: (v) => setState(() => _desnutricao = v),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _observacao,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Observações (opcional)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 24),

              FilledButton.icon(
                onPressed: _salvar,
                icon: const Icon(Icons.check),
                label: Text(_editando ? 'Salvar correção' : 'Salvar registro'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Titulo extends StatelessWidget {
  const _Titulo(this.texto);
  final String texto;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(texto, style: Theme.of(context).textTheme.titleSmall),
  );
}

/// Mostra o estado do GPS: buscando, capturado (com precisão) ou falhou.
class _CartaoLocalizacao extends StatelessWidget {
  const _CartaoLocalizacao({required this.local, required this.onTentarDeNovo});

  final ResultadoLocalizacao? local;
  final VoidCallback onTentarDeNovo;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    final l = local;

    if (l == null) {
      return const ListTile(
        leading: SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
        title: Text('Buscando localização...'),
      );
    }
    if (l.sucesso) {
      return ListTile(
        leading: Icon(Icons.my_location, color: cores.primary),
        title: const Text('Localização capturada'),
        subtitle: Text('Precisão de ${l.precisao!.round()} m'),
        trailing: IconButton(
          tooltip: 'Atualizar',
          icon: const Icon(Icons.refresh),
          onPressed: onTentarDeNovo,
        ),
      );
    }
    return ListTile(
      leading: Icon(Icons.location_off, color: cores.error),
      title: Text(l.erro!),
      subtitle: const Text('O registro pode ser salvo mesmo assim.'),
      trailing: TextButton(
        onPressed: onTentarDeNovo,
        child: const Text('Tentar de novo'),
      ),
    );
  }
}
