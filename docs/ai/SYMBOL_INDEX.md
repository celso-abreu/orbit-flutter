# Indice de simbolos

Gerado por `tools/gen_project_map.py`. **Nao edite a mao.** Atualize com:
`python3 tools/gen_project_map.py`.

Use para ler apenas o trecho necessario (intervalo de linhas) em vez do arquivo inteiro.

## `apps/orbit_flutter/lib/main.dart` (4410 linhas, 146.4 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `_googleServices` | const | 21-80 |
| `main` | func | 82-100 |
| `loadOrbitIconFonts` | func | 101-110 |
| `OrbitApp` | class | 112-228 |
| `_Page` | enum | 230 |
| `_NavigationSnapshot` | class | 232-240 |
| `OrbitShell` | class | 242-256 |
| `_OrbitShellState` | class | 258-1383 |
|   `._loadInitialState` | method | 295 |
|   `._refreshModelReadiness` | method | 308 |
|   `._onDownloadStateChanged` | method | 324 |
|   `._loadConversations` | method | 335 |
|   `._loadModelSettings` | method | 344 |
|   `._selectModel` | method | 359 |
|   `._saveModelSettings` | method | 372 |
|   `._saveHistory` | method | 394 |
|   `._rememberCurrentScreen` | method | 412 |
|   `._newChat` | method | 424 |
|   `._selectConversation` | method | 436 |
|   `._selectPage` | method | 446 |
|   `._goBackOrHome` | method | 453 |
|   `._handleSystemBack` | method | 468 |
|   `._upsertConversation` | method | 488 |
|   `._sendMessage` | method | 499 |
|   `._retryTurn` | method | 596 |
|   `._copyResponse` | method | 639 |
|   `._runLocalInference` | method | 652 |
|   `._finishGeneration` | method | 717 |
|   `._replaceTurnResponse` | method | 728 |
|   `._stopGeneration` | method | 747 |
|   `._connectGoogleService` | method | 758 |
|   `._disconnectGoogle` | method | 804 |
|   `._renameConversation` | method | 833 |
|   `._uniqueTitle` | method | 878 |
|   `._archiveConversation` | method | 892 |
|   `._restoreConversation` | method | 903 |
|   `._toggleFavoriteConversation` | method | 912 |
|   `._deleteConversation` | method | 921 |
|   `._handleConversationAction` | method | 960 |
|   `._loadingView` | method | 981 |
|   `._errorView` | method | 996 |
|   `._buildContent` | method | 1288 |
|   `._addAttachmentNames` | method | 1336 |
|   `._attachFiles` | method | 1351 |
|   `._pickImage` | method | 1366 |
| `OrbitSidebar` | class | 1385-1407 |
| `_OrbitSidebarState` | class | 1409-1663 |
|   `._closeDrawer` | method | 1419 |
| `_SidebarNavButton` | class | 1665-1748 |
| `_SidebarQuickAction` | class | 1749-1801 |
| `_ConversationSidebarRow` | class | 1803-1929 |
| `_WorkspaceHeader` | class | 1931-2034 |
| `_WelcomePanel` | class | 2036-2076 |
| `_ConversationView` | class | 2078-2093 |
| `_ConversationViewState` | class | 2095-2344 |
|   `._handleScroll` | method | 2117 |
|   `._jumpToLatest` | method | 2132 |
| `_StreamingCaret` | class | 2345-2355 |
| `_BlinkingCaret` | class | 2357-2362 |
| `_BlinkingCaretState` | class | 2364-2382 |
| `_caretBar` | func | 2384-2394 |
| `_QuietActionButton` | class | 2395-2421 |
| `_PageEnterTransition` | class | 2422-2429 |
| `_PageEnterTransitionState` | class | 2431-2462 |
| `_ComposerAddAction` | enum | 2464 |
| `_Composer` | class | 2466-2495 |
| `_ComposerState` | class | 2497-2811 |
|   `._handleAddAction` | method | 2500 |
|   `._buildMessageField` | method | 2517 |
|   `._buildRoundButton` | method | 2557 |
|   `._buildAddMenu` | method | 2587 |
|   `._buildTrailingActions` | method | 2643 |
|   `._buildAttachmentChips` | method | 2706 |
|   `._buildCompactComposer` | method | 2726 |
|   `._buildExpandedComposer` | method | 2745 |
| `_ComposerAddMenuItem` | class | 2813-2846 |
| `_SidebarDragArea` | class | 2848-2859 |
| `_SidebarDragAreaState` | class | 2861-2903 |
|   `._openIfNeeded` | method | 2867 |
|   `._resetDrag` | method | 2873 |
| `_GoogleConnector` | class | 2905-2919 |
| `_PageIntro` | class | 2921-2944 |
| `_ConnectorFilter` | enum | 2946-2954 |
| `_ConnectorsPage` | class | 2956-2975 |
| `_ConnectorsPageState` | class | 2977-3228 |
|   `._buildFilterChip` | method | 3199 |
| `_ConnectorSection` | class | 3230-3284 |
| `_ConnectedAccountCard` | class | 3286-3349 |
| `_ConnectorServiceRow` | class | 3351-3428 |
| `_ServiceIcon` | class | 3430-3475 |
| `_ConnectorAction` | class | 3477-3543 |
| `_ModelsPage` | class | 3545-3553 |
| `_ModelsPageState` | class | 3555-3620 |
| `_ModelTierSection` | class | 3622-3669 |
| `_ModelCard` | class | 3671-3780 |
| `_ModelDownloadControls` | class | 3782-3899 |
| `_downloadProgressLabel` | func | 3901-3915 |
| `_ModelStorageCard` | class | 3916-3976 |
| `_buildTopBarButton` | func | 3977-4012 |
| `_modelSizeBytes` | func | 4013-4019 |
| `_ArchivePage` | class | 4021-4089 |
| `_ArchiveEmptyState` | class | 4091-4122 |
| `_ArchiveConversationRow` | class | 4124-4194 |
| `_ArchiveConversationDetails` | class | 4196-4222 |
| `_FavoritesPage` | class | 4224-4260 |
| `_FavoritesEmptyState` | class | 4262-4293 |
| `_FavoriteConversationRow` | class | 4295-4372 |
| `_AutomationsPage` | class | 4374-4410 |

## `apps/orbit_flutter/lib/models/conversation.dart` (133 linhas, 4.0 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `ChatTurn` | class | 1-54 |
| `Conversation` | class | 56-125 |
| `_requiredString` | func | 127-133 |

## `apps/orbit_flutter/lib/models/llm_model.dart` (221 linhas, 6.8 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `ModelTier` | enum | 11-28 |
| `LlmModel` | class | 29-70 |
| `kModelQuantizationLabel` | const | 71-73 |
| `kDefaultLlmModelId` | const | 74-77 |
| `kOrbitModelCatalog` | const | 78-214 |
| `llmModelById` | func | 215-221 |

## `apps/orbit_flutter/lib/orbit_apple_tokens.dart` (150 linhas, 4.6 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `OrbitAppleTokens` | class | 8-150 |

## `apps/orbit_flutter/lib/orbit_icons.dart` (225 linhas, 5.1 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `OrbitIcons` | class | 7-225 |

## `apps/orbit_flutter/lib/services/conversation_store.dart` (42 linhas, 1.4 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `ConversationStore` | class | 7-10 |
| `SharedPreferencesConversationStore` | class | 12-42 |

## `apps/orbit_flutter/lib/services/local_inference.dart` (257 linhas, 8.0 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `InferenceRole` | enum | 8-10 |
| `InferenceMessage` | class | 11-18 |
| `kOrbitSystemPrompt` | const | 19-24 |
| `kInferenceHistoryTurns` | const | 25-27 |
| `InferenceException` | class | 28-73 |
| `LocalInferenceEngine` | class | 74-88 |
| `LocalInferenceService` | class | 89-144 |
| `LlamaCppEngine` | class | 145-257 |

## `apps/orbit_flutter/lib/services/model_downloads.dart` (488 linhas, 15.6 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `ModelDownloadStatus` | enum | 10-13 |
| `ModelDownloadState` | class | 14-42 |
| `DownloadOverview` | class | 43-69 |
| `ModelDownloadManager` | class | 70-452 |
| `_ggufMagicBytes` | const | 453 |
| `_DownloadHttpException` | class | 455-462 |
| `_describeDownloadError` | func | 464-475 |
| `formatDownloadSize` | func | 476-488 |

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
