# Indice de simbolos

Gerado por `tools/gen_project_map.py`. **Nao edite a mao.** Atualize com:
`python3 tools/gen_project_map.py`.

Use para ler apenas o trecho necessario (intervalo de linhas) em vez do arquivo inteiro.

## `apps/orbit_flutter/lib/main.dart` (4378 linhas, 145.6 KB)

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
| `_OrbitSidebarState` | class | 1409-1631 |
|   `._closeDrawer` | method | 1419 |
| `_SidebarNavButton` | class | 1633-1716 |
| `_SidebarQuickAction` | class | 1717-1769 |
| `_ConversationSidebarRow` | class | 1771-1897 |
| `_WorkspaceHeader` | class | 1899-2002 |
| `_WelcomePanel` | class | 2004-2044 |
| `_ConversationView` | class | 2046-2061 |
| `_ConversationViewState` | class | 2063-2312 |
|   `._handleScroll` | method | 2085 |
|   `._jumpToLatest` | method | 2100 |
| `_StreamingCaret` | class | 2313-2323 |
| `_BlinkingCaret` | class | 2325-2330 |
| `_BlinkingCaretState` | class | 2332-2350 |
| `_caretBar` | func | 2352-2362 |
| `_QuietActionButton` | class | 2363-2389 |
| `_PageEnterTransition` | class | 2390-2397 |
| `_PageEnterTransitionState` | class | 2399-2430 |
| `_ComposerAddAction` | enum | 2432 |
| `_Composer` | class | 2434-2463 |
| `_ComposerState` | class | 2465-2779 |
|   `._handleAddAction` | method | 2468 |
|   `._buildMessageField` | method | 2485 |
|   `._buildRoundButton` | method | 2525 |
|   `._buildAddMenu` | method | 2555 |
|   `._buildTrailingActions` | method | 2611 |
|   `._buildAttachmentChips` | method | 2674 |
|   `._buildCompactComposer` | method | 2694 |
|   `._buildExpandedComposer` | method | 2713 |
| `_ComposerAddMenuItem` | class | 2781-2814 |
| `_SidebarDragArea` | class | 2816-2827 |
| `_SidebarDragAreaState` | class | 2829-2871 |
|   `._openIfNeeded` | method | 2835 |
|   `._resetDrag` | method | 2841 |
| `_GoogleConnector` | class | 2873-2887 |
| `_PageIntro` | class | 2889-2912 |
| `_ConnectorFilter` | enum | 2914-2922 |
| `_ConnectorsPage` | class | 2924-2943 |
| `_ConnectorsPageState` | class | 2945-3196 |
|   `._buildFilterChip` | method | 3167 |
| `_ConnectorSection` | class | 3198-3252 |
| `_ConnectedAccountCard` | class | 3254-3317 |
| `_ConnectorServiceRow` | class | 3319-3396 |
| `_ServiceIcon` | class | 3398-3443 |
| `_ConnectorAction` | class | 3445-3511 |
| `_ModelsPage` | class | 3513-3521 |
| `_ModelsPageState` | class | 3523-3588 |
| `_ModelTierSection` | class | 3590-3637 |
| `_ModelCard` | class | 3639-3748 |
| `_ModelDownloadControls` | class | 3750-3867 |
| `_downloadProgressLabel` | func | 3869-3883 |
| `_ModelStorageCard` | class | 3884-3944 |
| `_buildTopBarButton` | func | 3945-3980 |
| `_modelSizeBytes` | func | 3981-3987 |
| `_ArchivePage` | class | 3989-4057 |
| `_ArchiveEmptyState` | class | 4059-4090 |
| `_ArchiveConversationRow` | class | 4092-4162 |
| `_ArchiveConversationDetails` | class | 4164-4190 |
| `_FavoritesPage` | class | 4192-4228 |
| `_FavoritesEmptyState` | class | 4230-4261 |
| `_FavoriteConversationRow` | class | 4263-4340 |
| `_AutomationsPage` | class | 4342-4378 |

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

## `apps/orbit_flutter/lib/services/llama_backend.dart` (180 linhas, 5.4 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `BackendHealResult` | class | 7-23 |
| `isBackendSo` | func | 24-31 |
| `libllamaPathFromMaps` | func | 32-41 |
| `dirnameOf` | func | 42-79 |
| `ensureExecutionBackends` | func | 80-180 |

## `apps/orbit_flutter/lib/services/local_inference.dart` (350 linhas, 12.2 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `InferenceRole` | enum | 10-12 |
| `InferenceMessage` | class | 13-20 |
| `kOrbitSystemPrompt` | const | 21-26 |
| `kInferenceHistoryTurns` | const | 27-29 |
| `InferenceException` | class | 30-75 |
| `LocalInferenceEngine` | class | 76-90 |
| `LocalInferenceService` | class | 91-146 |
| `LlamaCppEngine` | class | 147-333 |
| `_loadFailureDetail` | func | 334-350 |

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
