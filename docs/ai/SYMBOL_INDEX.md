# Indice de simbolos

Gerado por `tools/gen_project_map.py`. **Nao edite a mao.** Atualize com:
`python3 tools/gen_project_map.py`.

Use para ler apenas o trecho necessario (intervalo de linhas) em vez do arquivo inteiro.

## `apps/orbit_flutter/lib/main.dart` (4202 linhas, 139.3 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `_googleServices` | const | 20-79 |
| `main` | func | 81-96 |
| `loadOrbitIconFonts` | func | 97-106 |
| `OrbitApp` | class | 108-224 |
| `_Page` | enum | 226 |
| `_NavigationSnapshot` | class | 228-236 |
| `OrbitShell` | class | 238-252 |
| `_OrbitShellState` | class | 254-1334 |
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
|   `._finishGeneration` | method | 702 |
|   `._replaceTurnResponse` | method | 713 |
|   `._stopGeneration` | method | 732 |
|   `._connectGoogleService` | method | 743 |
|   `._disconnectGoogle` | method | 789 |
|   `._renameConversation` | method | 818 |
|   `._uniqueTitle` | method | 863 |
|   `._archiveConversation` | method | 877 |
|   `._restoreConversation` | method | 888 |
|   `._deleteConversation` | method | 896 |
|   `._handleConversationAction` | method | 935 |
|   `._loadingView` | method | 952 |
|   `._errorView` | method | 967 |
|   `._buildContent` | method | 1241 |
|   `._addAttachmentNames` | method | 1287 |
|   `._attachFiles` | method | 1302 |
|   `._pickImage` | method | 1317 |
| `OrbitSidebar` | class | 1336-1358 |
| `_OrbitSidebarState` | class | 1360-1596 |
|   `._closeDrawer` | method | 1370 |
| `_SidebarNavButton` | class | 1598-1678 |
| `_ConversationSidebarRow` | class | 1680-1783 |
| `_WorkspaceHeader` | class | 1785-1883 |
| `_WelcomePanel` | class | 1885-2005 |
| `_ConversationView` | class | 2007-2022 |
| `_ConversationViewState` | class | 2024-2273 |
|   `._handleScroll` | method | 2046 |
|   `._jumpToLatest` | method | 2061 |
| `_StreamingCaret` | class | 2274-2284 |
| `_BlinkingCaret` | class | 2286-2291 |
| `_BlinkingCaretState` | class | 2293-2311 |
| `_caretBar` | func | 2313-2323 |
| `_QuietActionButton` | class | 2324-2350 |
| `_PageEnterTransition` | class | 2351-2358 |
| `_PageEnterTransitionState` | class | 2360-2391 |
| `_ComposerAddAction` | enum | 2393 |
| `_Composer` | class | 2395-2424 |
| `_ComposerState` | class | 2426-2740 |
|   `._handleAddAction` | method | 2429 |
|   `._buildMessageField` | method | 2446 |
|   `._buildRoundButton` | method | 2486 |
|   `._buildAddMenu` | method | 2516 |
|   `._buildTrailingActions` | method | 2572 |
|   `._buildAttachmentChips` | method | 2635 |
|   `._buildCompactComposer` | method | 2655 |
|   `._buildExpandedComposer` | method | 2674 |
| `_ComposerAddMenuItem` | class | 2742-2775 |
| `_SidebarDragArea` | class | 2777-2788 |
| `_SidebarDragAreaState` | class | 2790-2832 |
|   `._openIfNeeded` | method | 2796 |
|   `._resetDrag` | method | 2802 |
| `_GoogleConnector` | class | 2834-2848 |
| `_PageIntro` | class | 2850-2873 |
| `_ConnectorFilter` | enum | 2875-2883 |
| `_ConnectorsPage` | class | 2885-2904 |
| `_ConnectorsPageState` | class | 2906-3157 |
|   `._buildFilterChip` | method | 3128 |
| `_ConnectorSection` | class | 3159-3213 |
| `_ConnectedAccountCard` | class | 3215-3278 |
| `_ConnectorServiceRow` | class | 3280-3357 |
| `_ServiceIcon` | class | 3359-3404 |
| `_ConnectorAction` | class | 3406-3472 |
| `_ModelsPage` | class | 3474-3482 |
| `_ModelsPageState` | class | 3484-3549 |
| `_ModelTierSection` | class | 3551-3598 |
| `_ModelCard` | class | 3600-3709 |
| `_ModelDownloadControls` | class | 3711-3828 |
| `_downloadProgressLabel` | func | 3830-3844 |
| `_ModelStorageCard` | class | 3845-3905 |
| `_buildTopBarButton` | func | 3906-3941 |
| `_RecentConversationRow` | class | 3942-3992 |
| `_modelSizeBytes` | func | 3993-3999 |
| `_ArchivePage` | class | 4001-4069 |
| `_ArchiveEmptyState` | class | 4071-4102 |
| `_ArchiveConversationRow` | class | 4104-4174 |
| `_ArchiveConversationDetails` | class | 4176-4202 |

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

## `apps/orbit_flutter/lib/services/local_inference.dart` (231 linhas, 7.3 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `InferenceRole` | enum | 8-10 |
| `InferenceMessage` | class | 11-18 |
| `kOrbitSystemPrompt` | const | 19-24 |
| `kInferenceHistoryTurns` | const | 25-27 |
| `InferenceException` | class | 28-69 |
| `LocalInferenceEngine` | class | 70-84 |
| `LocalInferenceService` | class | 85-140 |
| `LlamaCppEngine` | class | 141-213 |
| `_describeLoadError` | func | 215-231 |

## `apps/orbit_flutter/lib/services/model_downloads.dart` (457 linhas, 14.5 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `ModelDownloadStatus` | enum | 10-13 |
| `ModelDownloadState` | class | 14-42 |
| `DownloadOverview` | class | 43-69 |
| `ModelDownloadManager` | class | 70-422 |
| `_DownloadHttpException` | class | 424-431 |
| `_describeDownloadError` | func | 433-444 |
| `formatDownloadSize` | func | 445-457 |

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
