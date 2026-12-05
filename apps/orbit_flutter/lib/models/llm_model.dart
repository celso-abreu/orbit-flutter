/// Catálogo de modelos de IA para rodar no dispositivo.
///
/// Todos os modelos usam a quantização GGUF `Q4_K_M`, escolhida por equilibrar
/// qualidade e velocidade em aparelhos intermediários como o POCO X7
/// (Dimensity 7300-Ultra), evitando as quantizações de 1 bit que apresentam
/// problemas de compatibilidade. Os campos [repository] e [file] apontam para
/// o download oficial no Hugging Face.
library;

/// Níveis de desempenho exibidos na tela 'Modelos de IA'.
enum ModelTier {
  fast(
    'Rápidos',
    'Respostas quase instantâneas, sem engasgos e sem aquecer o aparelho.',
  ),
  balanced(
    'Equilibrados',
    'Raciocínio muito superior mantendo boa taxa de tokens por segundo no celular.',
  ),
  smart(
    'Inteligentes',
    'Máxima qualidade para lógica, matemática, código e textos detalhados.',
  );

  const ModelTier(this.label, this.description);

  final String label;
  final String description;
}

/// Um modelo GGUF recomendado para execução local no aparelho.
class LlmModel {
  const LlmModel({
    required this.id,
    required this.name,
    required this.developer,
    required this.tier,
    required this.parameters,
    required this.sizeLabel,
    required this.description,
    required this.repository,
    required this.file,
    this.isRecommended = false,
  });

  final String id;
  final String name;
  final String developer;
  final ModelTier tier;

  /// Tamanho do modelo em parâmetros, por exemplo '3B'.
  final String parameters;

  /// Tamanho aproximado do arquivo GGUF, por exemplo '2,0 GB'.
  final String sizeLabel;
  final String description;

  /// Repositório no Hugging Face, por exemplo 'bartowski/Llama-3.2-3B-Instruct-GGUF'.
  final String repository;

  /// Nome do arquivo GGUF quantizado dentro do repositório.
  final String file;

  /// Marca o modelo sugerido como padrão na tela inicial.
  final bool isRecommended;

  String get repositoryUrl => 'https://huggingface.co/$repository';

  /// Link direto para baixar o arquivo GGUF.
  String get downloadUrl => '$repositoryUrl/resolve/main/$file';
}

/// Rótulo comum a todas as entradas do catálogo.
const kModelQuantizationLabel = 'GGUF · Q4_K_M';

/// Id do modelo usado quando o usuário ainda não escolheu nenhum.
const kDefaultLlmModelId = 'llama-3.2-3b';

/// Modelos recomendados para o POCO X7 (Dimensity 7300-Ultra), todos em
/// `Q4_K_M`. A ordenação segue os níveis [ModelTier].
const kOrbitModelCatalog = <LlmModel>[
  LlmModel(
    id: 'qwen3.5-0.8b',
    name: 'Qwen3.5 0.8B',
    developer: 'Alibaba · Qwen',
    tier: ModelTier.fast,
    parameters: '0.8B',
    sizeLabel: '533 MB',
    description:
        'Respostas quase instantâneas, ótimo português e cache KV otimizado que consome pouca memória.',
    repository: 'unsloth/Qwen3.5-0.8B-GGUF',
    file: 'Qwen3.5-0.8B-Q4_K_M.gguf',
  ),
  LlmModel(
    id: 'lfm2.5-1.2b',
    name: 'LFM2.5 1.2B Instruct',
    developer: 'Liquid AI',
    tier: ModelTier.fast,
    parameters: '1.2B',
    sizeLabel: '731 MB',
    description:
        'Arquitetura híbrida feita para rodar rápido em CPUs móveis; o mais leve abaixo de 1 GB.',
    repository: 'LiquidAI/LFM2.5-1.2B-Instruct-GGUF',
    file: 'LFM2.5-1.2B-Instruct-Q4_K_M.gguf',
  ),
  LlmModel(
    id: 'llama-3.2-1b',
    name: 'Llama 3.2 1B Instruct',
    developer: 'Meta',
    tier: ModelTier.fast,
    parameters: '1B',
    sizeLabel: '770 MB',
    description:
        'Muito leve e estável para conversas rápidas e resumos curtos.',
    repository: 'bartowski/Llama-3.2-1B-Instruct-GGUF',
    file: 'Llama-3.2-1B-Instruct-Q4_K_M.gguf',
  ),
  LlmModel(
    id: 'qwen3-1.7b',
    name: 'Qwen3 1.7B',
    developer: 'Alibaba · Qwen',
    tier: ModelTier.fast,
    parameters: '1.7B',
    sizeLabel: '1,3 GB',
    description:
        'Segue instruções muito bem em português com baixo consumo de memória.',
    repository: 'ggml-org/Qwen3-1.7B-GGUF',
    file: 'Qwen3-1.7B-Q4_K_M.gguf',
  ),
  LlmModel(
    id: 'qwen2.5-3b',
    name: 'Qwen2.5 3B Instruct',
    developer: 'Alibaba · Qwen',
    tier: ModelTier.balanced,
    parameters: '3B',
    sizeLabel: '1,9 GB',
    description:
        'Referência em qualidade multilíngue, raciocínio lógico e chamadas de ferramentas.',
    repository: 'bartowski/Qwen2.5-3B-Instruct-GGUF',
    file: 'Qwen2.5-3B-Instruct-Q4_K_M.gguf',
  ),
  LlmModel(
    id: 'llama-3.2-3b',
    name: 'Llama 3.2 3B Instruct',
    developer: 'Meta',
    tier: ModelTier.balanced,
    parameters: '3B',
    sizeLabel: '2,0 GB',
    description:
        'Um dos mais otimizados para llama.cpp no Android, com ótima velocidade de primeiro token.',
    repository: 'bartowski/Llama-3.2-3B-Instruct-GGUF',
    file: 'Llama-3.2-3B-Instruct-Q4_K_M.gguf',
    isRecommended: true,
  ),
  LlmModel(
    id: 'smollm3-3b',
    name: 'SmolLM3 3B',
    developer: 'Hugging Face',
    tier: ModelTier.balanced,
    parameters: '3B',
    sizeLabel: '1,9 GB',
    description:
        'Totalmente aberto (Apache 2.0), leve e otimizado para rodar bem em dispositivos móveis.',
    repository: 'bartowski/HuggingFaceTB_SmolLM3-3B-GGUF',
    file: 'SmolLM3-3B-Q4_K_M.gguf',
  ),
  LlmModel(
    id: 'qwen3.5-4b',
    name: 'Qwen3.5 4B',
    developer: 'Alibaba · Qwen',
    tier: ModelTier.smart,
    parameters: '4B',
    sizeLabel: '2,7 GB',
    description:
        'Raciocínio superior com ótimo português e tool calling, mantendo fluidez no celular.',
    repository: 'unsloth/Qwen3.5-4B-GGUF',
    file: 'Qwen3.5-4B-Q4_K_M.gguf',
  ),
  LlmModel(
    id: 'phi-4-mini',
    name: 'Phi-4-mini Instruct',
    developer: 'Microsoft',
    tier: ModelTier.smart,
    parameters: '3.8B',
    sizeLabel: '2,5 GB',
    description:
        'O mais forte da categoria para lógica, matemática e programação.',
    repository: 'bartowski/microsoft_Phi-4-mini-instruct-GGUF',
    file: 'microsoft_Phi-4-mini-instruct-Q4_K_M.gguf',
  ),
  LlmModel(
    id: 'gemma-3-4b',
    name: 'Gemma 3 4B',
    developer: 'Google',
    tier: ModelTier.smart,
    parameters: '4B',
    sizeLabel: '2,5 GB',
    description:
        'Excelente para escrita natural em português, explicações detalhadas e análise de texto.',
    repository: 'unsloth/gemma-3-4b-it-GGUF',
    file: 'gemma-3-4b-it-Q4_K_M.gguf',
  ),
  LlmModel(
    id: 'gemma-4-e2b',
    name: 'Gemma 4 E2B',
    developer: 'Google',
    tier: ModelTier.smart,
    parameters: '2.3B ativos',
    sizeLabel: '3,5 GB',
    description:
        'Modelo eficiente com poucos parâmetros ativos: escrita natural e entrada multimodal.',
    repository: 'bartowski/google_gemma-4-E2B-it-GGUF',
    file: 'gemma-4-E2B-it-Q4_K_M.gguf',
  ),
];

/// Procura um modelo do catálogo pelo id; devolve `null` se não existir.
LlmModel? llmModelById(String? id) {
  if (id == null) return null;
  for (final model in kOrbitModelCatalog) {
    if (model.id == id) return model;
  }
  return null;
}
