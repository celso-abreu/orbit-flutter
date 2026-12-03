# Indice de simbolos

Gerado por `tools/gen_project_map.py`. **Nao edite a mao.** Atualize com:
`python3 tools/gen_project_map.py`.

Use para ler apenas o trecho necessario (intervalo de linhas) em vez do arquivo inteiro.

## `apps/orbit_flutter/lib/main.dart` (4063 linhas, 134.2 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `_googleServices` | const | 20-79 |
| `main` | func | 81-96 |
| `loadOrbitIconFonts` | func | 97-106 |
| `OrbitApp` | class | 108-224 |
| `_Page` | enum | 226 |
| `_NavigationSnapshot` | class | 228-236 |
| `OrbitShell` | class | 238-252 |
| `_OrbitShellState` | class | 254-1331 |
|   `._loadInitialState` | method | 291 |
|   `._refreshModelReadiness` | method | 304 |
|   `._onDownloadStateChanged` | method | 320 |
|   `._loadConversations` | method | 331 |
|   `._loadModelSettings` | method | 335 |
|   `._selectModel` | method | 350 |
|   `._saveModelSettings` | method | 363 |
|   `._saveHistory` | method | 385 |
|   `._rememberCurrentScreen` | method | 403 |
|   `._newChat` | method | 415 |
|   `._selectConversation` | method | 427 |
|   `._selectPage` | method | 437 |
|   `._goBackOrHome` | method | 444 |
|   `._handleSystemBack` | method | 459 |
|   `._upsertConversation` | method | 479 |
|   `._sendMessage` | method | 490 |
|   `._retryTurn` | method | 587 |
|   `._copyResponse` | method | 630 |
|   `._runLocalInference` | method | 643 |
|   `._finishGeneration` | method | 708 |
|   `._replaceTurnResponse` | method | 719 |
|   `._stopGeneration` | method | 738 |
|   `._connectGoogleService` | method | 749 |
|   `._disconnectGoogle` | method | 795 |
|   `._renameConversation` | method | 824 |
|   `._uniqueTitle` | method | 869 |
|   `._archiveConversation` | method | 883 |
|   `._restoreConversation` | method | 894 |
|   `._deleteConversation` | method | 902 |
|   `._handleConversationAction` | method | 941 |
|   `._loadingView` | method | 958 |
|   `._errorView` | method | 973 |
|   `._buildContent` | method | 1248 |
|   `._addAttachmentNames` | method | 1284 |
|   `._attachFiles` | method | 1299 |
|   `._pickImage` | method | 1314 |
| `OrbitSidebar` | class | 1333-1355 |
| `_OrbitSidebarState` | class | 1357-1593 |
|   `._closeDrawer` | method | 1367 |
| `_SidebarNavButton` | class | 1595-1675 |
| `_ConversationSidebarRow` | class | 1677-1780 |
| `_WorkspaceHeader` | class | 1782-1875 |
| `_WelcomePanel` | class | 1877-1917 |
| `_ConversationView` | class | 1919-1934 |
| `_ConversationViewState` | class | 1936-2185 |
|   `._handleScroll` | method | 1958 |
|   `._jumpToLatest` | method | 1973 |
| `_StreamingCaret` | class | 2186-2196 |
| `_BlinkingCaret` | class | 2198-2203 |
| `_BlinkingCaretState` | class | 2205-2223 |
| `_caretBar` | func | 2225-2235 |
| `_QuietActionButton` | class | 2236-2262 |
| `_PageEnterTransition` | class | 2263-2270 |
| `_PageEnterTransitionState` | class | 2272-2303 |
| `_ComposerAddAction` | enum | 2305 |
| `_Composer` | class | 2307-2336 |
| `_ComposerState` | class | 2338-2652 |
|   `._handleAddAction` | method | 2341 |
|   `._buildMessageField` | method | 2358 |
|   `._buildRoundButton` | method | 2398 |
|   `._buildAddMenu` | method | 2428 |
|   `._buildTrailingActions` | method | 2484 |
|   `._buildAttachmentChips` | method | 2547 |
|   `._buildCompactComposer` | method | 2567 |
|   `._buildExpandedComposer` | method | 2586 |
| `_ComposerAddMenuItem` | class | 2654-2687 |
| `_SidebarDragArea` | class | 2689-2700 |
| `_SidebarDragAreaState` | class | 2702-2744 |
|   `._openIfNeeded` | method | 2708 |
|   `._resetDrag` | method | 2714 |
| `_GoogleConnector` | class | 2746-2760 |
| `_PageIntro` | class | 2762-2785 |
| `_ConnectorFilter` | enum | 2787-2795 |
| `_ConnectorsPage` | class | 2797-2816 |
| `_ConnectorsPageState` | class | 2818-3069 |
|   `._buildFilterChip` | method | 3040 |
| `_ConnectorSection` | class | 3071-3125 |
| `_ConnectedAccountCard` | class | 3127-3190 |
| `_ConnectorServiceRow` | class | 3192-3269 |
| `_ServiceIcon` | class | 3271-3316 |
| `_ConnectorAction` | class | 3318-3384 |
| `_ModelsPage` | class | 3386-3394 |
| `_ModelsPageState` | class | 3396-3461 |
| `_ModelTierSection` | class | 3463-3510 |
| `_ModelCard` | class | 3512-3621 |
| `_ModelDownloadControls` | class | 3623-3740 |
| `_downloadProgressLabel` | func | 3742-3756 |
| `_ModelStorageCard` | class | 3757-3817 |
| `_buildTopBarButton` | func | 3818-3853 |
| `_modelSizeBytes` | func | 3854-3860 |
| `_ArchivePage` | class | 3862-3930 |
| `_ArchiveEmptyState` | class | 3932-3963 |
| `_ArchiveConversationRow` | class | 3965-4035 |
| `_ArchiveConversationDetails` | class | 4037-4063 |

## `apps/orbit_flutter/lib/models/conversation.dart` (125 linhas, 3.7 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `ChatTurn` | class | 1-54 |
| `Conversation` | class | 56-117 |
| `_requiredString` | func | 119-125 |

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
| `ModelDownloadManager` | class | 70-435 |
| `_ggufMagicBytes` | const | 436-453 |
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
