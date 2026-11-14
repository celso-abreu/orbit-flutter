import 'package:flutter/material.dart';

/// Um serviço Google que pode ser conectado (sempre somente leitura).
class GoogleConnector {
  const GoogleConnector({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.scopes,
    this.iconAsset,
  });

  final String id;
  final String name;
  final String description;
  final IconData icon;
  final String? iconAsset;
  final List<String> scopes;

  /// Agrupamento usado na tela de Conectores.
  bool get isCommunication => communicationConnectorIds.contains(id);
}

/// Serviços do grupo "Comunicação e agenda".
const communicationConnectorIds = {'gmail', 'calendar', 'contacts', 'tasks'};

/// Serviços Google oferecidos em Conectores. Todos com escopo somente leitura.
const googleConnectors = <GoogleConnector>[
  GoogleConnector(
    id: 'gmail',
    name: 'Gmail',
    description: 'Mensagens e caixas de correio',
    icon: Icons.mail_outline,
    iconAsset: 'assets/google_2026/gmail.svg',
    scopes: ['https://www.googleapis.com/auth/gmail.readonly'],
  ),
  GoogleConnector(
    id: 'drive',
    name: 'Google Drive',
    description: 'Arquivos e documentos',
    icon: Icons.folder_outlined,
    iconAsset: 'assets/google_2026/drive.svg',
    scopes: ['https://www.googleapis.com/auth/drive.readonly'],
  ),
  GoogleConnector(
    id: 'calendar',
    name: 'Google Agenda',
    description: 'Eventos e calendários',
    icon: Icons.calendar_month_outlined,
    iconAsset: 'assets/google_2026/calendar.svg',
    scopes: ['https://www.googleapis.com/auth/calendar.readonly'],
  ),
  GoogleConnector(
    id: 'contacts',
    name: 'Google Contatos',
    description: 'Contatos da conta',
    icon: Icons.contacts_outlined,
    iconAsset: 'assets/google_2026/contacts.svg',
    scopes: ['https://www.googleapis.com/auth/contacts.readonly'],
  ),
  GoogleConnector(
    id: 'docs',
    name: 'Google Docs',
    description: 'Documentos',
    icon: Icons.description_outlined,
    iconAsset: 'assets/google_2026/docs.svg',
    scopes: ['https://www.googleapis.com/auth/documents.readonly'],
  ),
  GoogleConnector(
    id: 'sheets',
    name: 'Google Sheets',
    description: 'Planilhas',
    icon: Icons.table_chart_outlined,
    iconAsset: 'assets/google_2026/sheets.svg',
    scopes: ['https://www.googleapis.com/auth/spreadsheets.readonly'],
  ),
  GoogleConnector(
    id: 'tasks',
    name: 'Google Tasks',
    description: 'Tarefas e listas',
    icon: Icons.task_alt_outlined,
    iconAsset: 'assets/google_2026/tasks.svg',
    scopes: ['https://www.googleapis.com/auth/tasks.readonly'],
  ),
  GoogleConnector(
    id: 'youtube',
    name: 'YouTube',
    description: 'Dados da conta e canais',
    icon: Icons.smart_display_outlined,
    iconAsset: 'assets/google_2026/youtube.svg',
    scopes: ['https://www.googleapis.com/auth/youtube.readonly'],
  ),
];
