// Escolhe a versão certa conforme a plataforma:
// no navegador (PWA) baixa o arquivo; nas outras ainda não há suporte.
export 'baixar_arquivo_stub.dart'
    if (dart.library.js_interop) 'baixar_arquivo_web.dart';
