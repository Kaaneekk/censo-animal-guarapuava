import 'dart:js_interop';

import 'package:web/web.dart' as web;

/// No navegador: cria o arquivo na memória e dispara o download.
bool baixarArquivo(String nome, String conteudo, String tipo) {
  final blob = web.Blob(
    <JSAny>[conteudo.toJS].toJS,
    web.BlobPropertyBag(type: tipo),
  );
  final url = web.URL.createObjectURL(blob);
  final link = web.HTMLAnchorElement()
    ..href = url
    ..download = nome;
  link.click();
  web.URL.revokeObjectURL(url);
  return true;
}
