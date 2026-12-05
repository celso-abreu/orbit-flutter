import 'dart:io';

/// Os quatro bytes iniciais de todo arquivo GGUF ('GGUF' = 0x47 0x47 0x55 0x46).
const List<int> kGgufMagicBytes = <int>[0x47, 0x47, 0x55, 0x46];

/// Verifica se [bytes] começa com a assinatura de um arquivo GGUF.
bool hasGgufMagic(List<int> bytes) =>
    bytes.length >= kGgufMagicBytes.length &&
    bytes[0] == kGgufMagicBytes[0] &&
    bytes[1] == kGgufMagicBytes[1] &&
    bytes[2] == kGgufMagicBytes[2] &&
    bytes[3] == kGgufMagicBytes[3];

/// `true` quando o arquivo [file] existe, tem tamanho e começa com a mágia
/// 'GGUF'. Arquivos ausentes ou ilegíveis retornam `false`.
Future<bool> hasGgufMagicFile(File file) async {
  try {
    if (!await file.exists() || await file.length() == 0) return false;
    final raf = await file.open();
    try {
      return hasGgufMagic(await raf.read(kGgufMagicBytes.length));
    } finally {
      await raf.close();
    }
  } catch (_) {
    return false;
  }
}

/// Lê os primeiros bytes do arquivo em [path] e diz se ele NÃO parece um
/// GGUF (curto demais ou mágia errada — página de erro, download cortado).
///
/// Lança [FileSystemException] quando o arquivo não pode ser lido; quem
/// chama decide como reagir (o carregamento deixa o llama.cpp tentar).
Future<bool> ggufFileLooksInvalid(String path) async {
  final file = File(path);
  final length = await file.length();
  if (length < kGgufMagicBytes.length) return true;
  final raf = await file.open();
  try {
    final header = await raf.read(kGgufMagicBytes.length);
    return !hasGgufMagic(header);
  } finally {
    await raf.close();
  }
}
