# Indice de simbolos

Gerado por `tools/gen_project_map.py`. **Nao edite a mao.** Atualize com:
`python3 tools/gen_project_map.py`.

Use para ler apenas o trecho necessario (intervalo de linhas) em vez do arquivo inteiro.

## `apps/orbit_flutter/lib/main.dart` (3305 linhas, 110.3 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `_googleServices` | const | 18-77 |
| `main` | func | 79-94 |
| `loadOrbitIconFonts` | func | 95-104 |
| `OrbitApp` | class | 106-222 |
| `_Page` | enum | 224 |
| `_NavigationSnapshot` | class | 226-234 |
| `OrbitShell` | class | 236-250 |
| `_OrbitShellState` | class | 252-1083 |
|   `._loadInitialState` | method | 286 |
|   `._loadConversations` | method | 291 |
|   `._loadModelSettings` | method | 295 |
|   `._selectModel` | method | 310 |
|   `._saveModelSettings` | method | 324 |
|   `._saveHistory` | method | 346 |
|   `._rememberCurrentScreen` | method | 364 |
|   `._newChat` | method | 376 |
|   `._selectConversation` | method | 388 |
|   `._selectPage` | method | 398 |
|   `._goBackOrHome` | method | 405 |
|   `._handleSystemBack` | method | 420 |
|   `._showVoiceInputComingSoon` | method | 440 |
|   `._upsertConversation` | method | 448 |
|   `._sendMessage` | method | 459 |
|   `._replaceTurnResponse` | method | 540 |
|   `._stopGeneration` | method | 552 |
|   `._connectGoogleService` | method | 562 |
|   `._disconnectGoogle` | method | 608 |
|   `._renameConversation` | method | 637 |
|   `._uniqueTitle` | method | 682 |
|   `._archiveConversation` | method | 696 |
|   `._restoreConversation` | method | 707 |
|   `._deleteConversation` | method | 715 |
|   `._handleConversationAction` | method | 754 |
|   `._loadingView` | method | 771 |
|   `._errorView` | method | 786 |
|   `._buildContent` | method | 1024 |
|   `._attachFiles` | method | 1060 |
| `OrbitSidebar` | class | 1085-1107 |
| `_OrbitSidebarState` | class | 1109-1345 |
|   `._closeDrawer` | method | 1119 |
| `_SidebarNavButton` | class | 1347-1427 |
| `_ConversationSidebarRow` | class | 1429-1532 |
| `_WorkspaceHeader` | class | 1534-1632 |
| `_WelcomePanel` | class | 1634-1720 |
| `_ConversationView` | class | 1722-1821 |
| `_ComposerAddAction` | enum | 1823 |
| `_Composer` | class | 1825-1852 |
| `_ComposerState` | class | 1854-2153 |
|   `._handleAddAction` | method | 1857 |
|   `._showUnavailable` | method | 1874 |
|   `._buildMessageField` | method | 1880 |
|   `._buildRoundButton` | method | 1920 |
|   `._buildAddMenu` | method | 1947 |
|   `._buildTrailingActions` | method | 2003 |
|   `._buildAttachmentChips` | method | 2048 |
|   `._buildCompactComposer` | method | 2068 |
|   `._buildExpandedComposer` | method | 2087 |
| `_ComposerAddMenuItem` | class | 2155-2178 |
| `_SidebarDragArea` | class | 2180-2191 |
| `_SidebarDragAreaState` | class | 2193-2235 |
|   `._openIfNeeded` | method | 2199 |
|   `._resetDrag` | method | 2205 |
| `_GoogleConnector` | class | 2237-2251 |
| `_PageIntro` | class | 2253-2274 |
| `_ConnectorFilter` | enum | 2276-2284 |
| `_ConnectorsPage` | class | 2286-2305 |
| `_ConnectorsPageState` | class | 2307-2559 |
|   `._buildFilterChip` | method | 2530 |
| `_ConnectorSection` | class | 2561-2615 |
| `_ConnectedAccountCard` | class | 2617-2680 |
| `_ConnectorServiceRow` | class | 2682-2759 |
| `_ServiceIcon` | class | 2761-2806 |
| `_ConnectorAction` | class | 2808-2874 |
| `_ModelsPage` | class | 2876-2937 |
| `_ModelTierSection` | class | 2939-2975 |
| `_ModelCard` | class | 2977-3100 |
| `_ArchivePage` | class | 3102-3172 |
| `_ArchiveEmptyState` | class | 3174-3205 |
| `_ArchiveConversationRow` | class | 3207-3277 |
| `_ArchiveConversationDetails` | class | 3279-3305 |

## `apps/orbit_flutter/lib/models/conversation.dart` (117 linhas, 3.4 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `ChatTurn` | class | 1-46 |
| `Conversation` | class | 48-109 |
| `_requiredString` | func | 111-117 |

## `apps/orbit_flutter/lib/models/llm_model.dart` (221 linhas, 6.8 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `ModelTier` | enum | 11-28 |
| `LlmModel` | class | 29-70 |
| `kModelQuantizationLabel` | const | 71-73 |
| `kDefaultLlmModelId` | const | 74-77 |
| `kOrbitModelCatalog` | const | 78-214 |
| `llmModelById` | func | 215-221 |

## `apps/orbit_flutter/lib/orbit_apple_tokens.dart` (134 linhas, 3.8 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `OrbitAppleTokens` | class | 8-134 |

## `apps/orbit_flutter/lib/orbit_icons.dart` (225 linhas, 5.1 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `OrbitIcons` | class | 7-225 |

## `apps/orbit_flutter/lib/services/conversation_store.dart` (42 linhas, 1.4 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `ConversationStore` | class | 7-10 |
| `SharedPreferencesConversationStore` | class | 12-42 |

## `apps/orbit_flutter/lib/services/model_settings_store.dart` (29 linhas, 1.0 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `ModelSettingsStore` | class | 4-8 |
| `SharedPreferencesModelSettingsStore` | class | 10-29 |

## `apps/orbit_flutter/lib/services/orbit_auth_service.dart` (222 linhas, 6.7 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `_googleServerClientId` | const | 6 |
| `OrbitAuthUser` | class | 8-24 |
| `OrbitAuthException` | class | 26-33 |
| `GoogleSignInClient` | class | 35-103 |
| `OrbitAuthService` | class | 105-112 |
| `FirebaseOrbitAuthService` | class | 114-169 |
| `UnavailableOrbitAuthService` | class | 171-197 |
| `createOrbitAuthService` | func | 199-207 |
| `_firebaseAuthErrorMessage` | func | 209-222 |
