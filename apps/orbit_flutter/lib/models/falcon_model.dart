enum FalconModel {
  threeB(
    id: '3b',
    size: '3B',
    downloadSize: '2,22 GB',
    description: 'A melhor opção para começar em celulares com 8 GB de RAM.',
    downloadBytes: 2221465632,
    revision: 'b66dd731d1908dcc5d1b68cfc442c7d09baa0d12',
    sha256: '2ee9723dc1abcc53f231ef1637bdd7c1ec1dbaf132c2c59873100cfb48b41455',
  ),
  sevenB(
    id: '7b',
    size: '7B',
    downloadSize: '3,28 GB',
    description: 'Pode responder melhor a pedidos complexos, mas demora mais.',
    downloadBytes: 3278680768,
    revision: '4af085b30cf549ed68c0fd1d46e897bce7a8e2dc',
    sha256: '612ab67d4c5fb77d9f810eb521eb4a477dae46df1a85ca501018490e2dac35c6',
  ),
  tenB(
    id: '10b',
    size: '10B',
    downloadSize: '3,99 GB',
    description:
        'O mais pesado. Pode ficar lento ou fechar em celulares com 8 GB.',
    downloadBytes: 3991393696,
    revision: 'f3ff637788191f48952d0eaba14ffd530578f515',
    sha256: 'e37945ee82693a6541b5fa5484f0e24787c04a9ce95e6e377f68a6b15f139c1f',
  );

  const FalconModel({
    required this.id,
    required this.size,
    required this.downloadSize,
    required this.description,
    required this.downloadBytes,
    required this.revision,
    required this.sha256,
  });

  final String id;
  final String size;
  final String downloadSize;
  final String description;
  final int downloadBytes;
  final String revision;
  final String sha256;

  String get label => 'Falcon3 $size';
  bool get recommended => this == threeB;

  Uri get downloadUri => Uri.https(
        'huggingface.co',
        '/tiiuae/Falcon3-$size-Instruct-1.58bit-GGUF/resolve/$revision/ggml-model-i2_s.gguf',
      );
}
