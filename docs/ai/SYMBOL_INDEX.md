# Indice de simbolos

Gerado por `tools/gen_project_map.py`. **Nao edite a mao.** Atualize com:
`python3 tools/gen_project_map.py`.

Use para ler apenas o trecho necessario (intervalo de linhas) em vez do arquivo inteiro.

## `apps/orbit_flutter/lib/main.dart` (3824 linhas, 127.6 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `_googleServices` | const | 20-79 |
| `main` | func | 81-96 |
| `loadOrbitIconFonts` | func | 97-106 |
| `OrbitApp` | class | 108-224 |
| `_Page` | enum | 226 |
| `_NavigationSnapshot` | class | 228-236 |
| `OrbitShell` | class | 238-252 |
| `_OrbitShellState` | class | 254-1226 |
|   `._loadInitialState` | method | 291 |
|   `._refreshModelReadiness` | method | 304 |
|   `._onDownloadStateChanged` | method | 320 |
|   `._loadConversations` | method | 330 |
|   `._loadModelSettings` | method | 334 |
|   `._selectModel` | method | 349 |
|   `._saveModelSettings` | method | 364 |
|   `._saveHistory` | method | 386 |
|   `._rememberCurrentScreen` | method | 404 |
|   `._newChat` | method | 416 |
|   `._selectConversation` | method | 428 |
|   `._selectPage` | method | 438 |
|   `._goBackOrHome` | method | 445 |
|   `._handleSystemBack` | method | 460 |
|   `._showVoiceInputComingSoon` | method | 480 |
|   `._upsertConversation` | method | 488 |
|   `._sendMessage` | method | 499 |
|   `._runLocalInference` | method | 601 |
|   `._finishGeneration` | method | 659 |
|   `._replaceTurnResponse` | method | 670 |
|   `._stopGeneration` | method | 682 |
|   `._connectGoogleService` | method | 692 |
|   `._disconnectGoogle` | method | 738 |
|   `._renameConversation` | method | 767 |
|   `._uniqueTitle` | method | 812 |
|   `._archiveConversation` | method | 826 |
|   `._restoreConversation` | method | 837 |
|   `._deleteConversation` | method | 845 |
|   `._handleConversationAction` | method | 884 |
|   `._loadingView` | method | 901 |
|   `._errorView` | method | 916 |
|   `._buildContent` | method | 1167 |
|   `._attachFiles` | method | 1203 |
| `OrbitSidebar` | class | 1228-1250 |
| `_OrbitSidebarState` | class | 1252-1488 |
|   `._closeDrawer` | method | 1262 |
| `_SidebarNavButton` | class | 1490-1570 |
| `_ConversationSidebarRow` | class | 1572-1675 |
| `_WorkspaceHeader` | class | 1677-1775 |
| `_WelcomePanel` | class | 1777-1863 |
| `_ConversationView` | class | 1865-1964 |
| `_ComposerAddAction` | enum | 1966 |
| `_Composer` | class | 1968-1995 |
| `_ComposerState` | class | 1997-2296 |
|   `._handleAddAction` | method | 2000 |
|   `._showUnavailable` | method | 2017 |
|   `._buildMessageField` | method | 2023 |
|   `._buildRoundButton` | method | 2063 |
|   `._buildAddMenu` | method | 2090 |
|   `._buildTrailingActions` | method | 2146 |
|   `._buildAttachmentChips` | method | 2191 |
|   `._buildCompactComposer` | method | 2211 |
|   `._buildExpandedComposer` | method | 2230 |
| `_ComposerAddMenuItem` | class | 2298-2321 |
| `_SidebarDragArea` | class | 2323-2334 |
| `_SidebarDragAreaState` | class | 2336-2378 |
|   `._openIfNeeded` | method | 2342 |
|   `._resetDrag` | method | 2348 |
| `_GoogleConnector` | class | 2380-2394 |
| `_PageIntro` | class | 2396-2417 |
| `_ConnectorFilter` | enum | 2419-2427 |
| `_ConnectorsPage` | class | 2429-2448 |
| `_ConnectorsPageState` | class | 2450-2702 |
|   `._buildFilterChip` | method | 2673 |
| `_ConnectorSection` | class | 2704-2758 |
| `_ConnectedAccountCard` | class | 2760-2823 |
| `_ConnectorServiceRow` | class | 2825-2902 |
| `_ServiceIcon` | class | 2904-2949 |
| `_ConnectorAction` | class | 2951-3017 |
| `_ModelsPage` | class | 3019-3027 |
| `_ModelsPageState` | class | 3029-3095 |
| `_ModelTierSection` | class | 3097-3144 |
| `_ModelCard` | class | 3146-3287 |
| `_ModelDownloadControls` | class | 3289-3406 |
| `_downloadProgressLabel` | func | 3408-3422 |
| `_ModelStorageCard` | class | 3423-3499 |
| `_ModelBadge` | class | 3500-3526 |
| `_Pill` | class | 3527-3568 |
| `_DemoModelBanner` | class | 3569-3612 |
| `_modelSizeBytes` | func | 3613-3619 |
| `_ArchivePage` | class | 3621-3691 |
| `_ArchiveEmptyState` | class | 3693-3724 |
| `_ArchiveConversationRow` | class | 3726-3796 |
| `_ArchiveConversationDetails` | class | 3798-3824 |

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

## `apps/orbit_flutter/lib/services/local_inference.dart` (223 linhas, 7.0 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `InferenceRole` | enum | 7-9 |
| `InferenceMessage` | class | 10-17 |
| `kOrbitSystemPrompt` | const | 18-23 |
| `kInferenceHistoryTurns` | const | 24-26 |
| `InferenceException` | class | 27-68 |
| `LocalInferenceEngine` | class | 69-83 |
| `LocalInferenceService` | class | 84-132 |
| `LlamaCppEngine` | class | 133-205 |
| `_describeLoadError` | func | 207-223 |

## `apps/orbit_flutter/lib/services/model_downloads.dart` (396 linhas, 12.5 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `ModelDownloadStatus` | enum | 10-13 |
| `ModelDownloadState` | class | 14-42 |
| `DownloadOverview` | class | 43-55 |
| `ModelDownloadManager` | class | 56-361 |
| `_DownloadHttpException` | class | 363-370 |
| `_describeDownloadError` | func | 372-383 |
| `formatDownloadSize` | func | 384-396 |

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
