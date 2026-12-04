import '../orbit_icons.dart';
import 'google_connector.dart';

/// Catálogo fixo de serviços Google disponíveis para conexão.
///
/// Todos os escopos são somente leitura e cada serviço é autorizado
/// separadamente pelo usuário na tela de conectores.
const googleServices = <GoogleConnector>[
  GoogleConnector(
    id: 'gmail',
    name: 'Gmail',
    description: 'Mensagens e caixas de correio (somente leitura)',
    icon: OrbitIcons.mail,
    iconAsset: 'assets/google_2026/gmail.svg',
    scopes: ['https://www.googleapis.com/auth/gmail.readonly'],
  ),
  GoogleConnector(
    id: 'drive',
    name: 'Google Drive',
    description: 'Arquivos e documentos (somente leitura)',
    icon: OrbitIcons.folder,
    iconAsset: 'assets/google_2026/drive.svg',
    scopes: ['https://www.googleapis.com/auth/drive.readonly'],
  ),
  GoogleConnector(
    id: 'calendar',
    name: 'Google Agenda',
    description: 'Eventos e calendários (somente leitura)',
    icon: OrbitIcons.calendar,
    iconAsset: 'assets/google_2026/calendar.svg',
    scopes: ['https://www.googleapis.com/auth/calendar.readonly'],
  ),
  GoogleConnector(
    id: 'contacts',
    name: 'Google Contatos',
    description: 'Contatos da conta (somente leitura)',
    icon: OrbitIcons.contacts,
    iconAsset: 'assets/google_2026/contacts.png',
    scopes: ['https://www.googleapis.com/auth/contacts.readonly'],
  ),
  GoogleConnector(
    id: 'docs',
    name: 'Google Docs',
    description: 'Documentos (somente leitura)',
    icon: OrbitIcons.document,
    iconAsset: 'assets/google_2026/docs.svg',
    scopes: ['https://www.googleapis.com/auth/documents.readonly'],
  ),
  GoogleConnector(
    id: 'sheets',
    name: 'Google Sheets',
    description: 'Planilhas (somente leitura)',
    icon: OrbitIcons.spreadsheet,
    iconAsset: 'assets/google_2026/sheets.svg',
    scopes: ['https://www.googleapis.com/auth/spreadsheets.readonly'],
  ),
  GoogleConnector(
    id: 'tasks',
    name: 'Google Tasks',
    description: 'Tarefas e listas (somente leitura)',
    icon: OrbitIcons.checkCircle,
    iconAsset: 'assets/google_2026/tasks.svg',
    scopes: ['https://www.googleapis.com/auth/tasks.readonly'],
  ),
  GoogleConnector(
    id: 'youtube',
    name: 'YouTube',
    description: 'Dados da conta e canais (somente leitura)',
    icon: OrbitIcons.video,
    iconAsset: 'assets/google_2026/youtube.svg',
    scopes: ['https://www.googleapis.com/auth/youtube.readonly'],
  ),
];
