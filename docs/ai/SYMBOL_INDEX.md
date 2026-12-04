# Indice de simbolos

Gerado por `tools/gen_project_map.py`. **Nao edite a mao.** Atualize com:
`python3 tools/gen_project_map.py`.

Use para ler apenas o trecho necessario (intervalo de linhas) em vez do arquivo inteiro.

## `apps/orbit_flutter/lib/main.dart` (4387 linhas, 145.8 KB)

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
| `_OrbitSidebarState` | class | 1409-1640 |
|   `._closeDrawer` | method | 1419 |
| `_SidebarNavButton` | class | 1642-1725 |
| `_SidebarQuickAction` | class | 1726-1778 |
| `_ConversationSidebarRow` | class | 1780-1906 |
| `_WorkspaceHeader` | class | 1908-2011 |
| `_WelcomePanel` | class | 2013-2053 |
| `_ConversationView` | class | 2055-2070 |
| `_ConversationViewState` | class | 2072-2321 |
|   `._handleScroll` | method | 2094 |
|   `._jumpToLatest` | method | 2109 |
| `_StreamingCaret` | class | 2322-2332 |
| `_BlinkingCaret` | class | 2334-2339 |
| `_BlinkingCaretState` | class | 2341-2359 |
| `_caretBar` | func | 2361-2371 |
| `_QuietActionButton` | class | 2372-2398 |
| `_PageEnterTransition` | class | 2399-2406 |
| `_PageEnterTransitionState` | class | 2408-2439 |
| `_ComposerAddAction` | enum | 2441 |
| `_Composer` | class | 2443-2472 |
| `_ComposerState` | class | 2474-2788 |
|   `._handleAddAction` | method | 2477 |
|   `._buildMessageField` | method | 2494 |
|   `._buildRoundButton` | method | 2534 |
|   `._buildAddMenu` | method | 2564 |
|   `._buildTrailingActions` | method | 2620 |
|   `._buildAttachmentChips` | method | 2683 |
|   `._buildCompactComposer` | method | 2703 |
|   `._buildExpandedComposer` | method | 2722 |
| `_ComposerAddMenuItem` | class | 2790-2823 |
| `_SidebarDragArea` | class | 2825-2836 |
| `_SidebarDragAreaState` | class | 2838-2880 |
|   `._openIfNeeded` | method | 2844 |
|   `._resetDrag` | method | 2850 |
| `_GoogleConnector` | class | 2882-2896 |
| `_PageIntro` | class | 2898-2921 |
| `_ConnectorFilter` | enum | 2923-2931 |
| `_ConnectorsPage` | class | 2933-2952 |
| `_ConnectorsPageState` | class | 2954-3205 |
|   `._buildFilterChip` | method | 3176 |
| `_ConnectorSection` | class | 3207-3261 |
| `_ConnectedAccountCard` | class | 3263-3326 |
| `_ConnectorServiceRow` | class | 3328-3405 |
| `_ServiceIcon` | class | 3407-3452 |
| `_ConnectorAction` | class | 3454-3520 |
| `_ModelsPage` | class | 3522-3530 |
| `_ModelsPageState` | class | 3532-3597 |
| `_ModelTierSection` | class | 3599-3646 |
| `_ModelCard` | class | 3648-3757 |
| `_ModelDownloadControls` | class | 3759-3876 |
| `_downloadProgressLabel` | func | 3878-3892 |
| `_ModelStorageCard` | class | 3893-3953 |
| `_buildTopBarButton` | func | 3954-3989 |
| `_modelSizeBytes` | func | 3990-3996 |
| `_ArchivePage` | class | 3998-4066 |
| `_ArchiveEmptyState` | class | 4068-4099 |
| `_ArchiveConversationRow` | class | 4101-4171 |
| `_ArchiveConversationDetails` | class | 4173-4199 |
| `_FavoritesPage` | class | 4201-4237 |
| `_FavoritesEmptyState` | class | 4239-4270 |
| `_FavoriteConversationRow` | class | 4272-4349 |
| `_AutomationsPage` | class | 4351-4387 |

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

## `apps/orbit_flutter/lib/services/gguf_file.dart` (46 linhas, 1.6 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `kGgufMagicBytes` | const | 4-6 |
| `hasGgufMagic` | func | 7-15 |
| `hasGgufMagicFile` | func | 16-34 |
| `ggufFileLooksInvalid` | func | 35-46 |

## `apps/orbit_flutter/lib/services/local_inference.dart` (308 linhas, 10.4 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `InferenceRole` | enum | 9-11 |
| `InferenceMessage` | class | 12-19 |
| `kOrbitSystemPrompt` | const | 20-25 |
| `kInferenceHistoryTurns` | const | 26-28 |
| `InferenceException` | class | 29-74 |
| `LocalInferenceEngine` | class | 75-89 |
| `LocalInferenceService` | class | 90-145 |
| `LlamaCppEngine` | class | 146-308 |

## `apps/orbit_flutter/lib/services/model_downloads.dart` (494 linhas, 16.0 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `ModelDownloadStatus` | enum | 11-14 |
| `ModelDownloadState` | class | 15-43 |
| `DownloadOverview` | class | 44-70 |
| `ModelDownloadManager` | class | 71-453 |
| `_DownloadHttpException` | class | 455-462 |
| `_describeDownloadError` | func | 464-481 |
| `formatDownloadSize` | func | 482-494 |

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
