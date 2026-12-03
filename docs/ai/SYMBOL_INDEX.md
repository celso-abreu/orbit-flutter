# Indice de simbolos

Gerado por `tools/gen_project_map.py`. **Nao edite a mao.** Atualize com:
`python3 tools/gen_project_map.py`.

Use para ler apenas o trecho necessario (intervalo de linhas) em vez do arquivo inteiro.

## `apps/orbit_flutter/lib/main.dart` (4603 linhas, 153.9 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `_googleServices` | const | 19-78 |
| `main` | func | 80-95 |
| `loadOrbitIconFonts` | func | 96-105 |
| `OrbitApp` | class | 107-223 |
| `_Page` | enum | 225 |
| `_NavigationSnapshot` | class | 227-235 |
| `OrbitShell` | class | 237-251 |
| `_OrbitShellState` | class | 253-1332 |
|   `._loadInitialState` | method | 290 |
|   `._refreshModelReadiness` | method | 303 |
|   `._onDownloadStateChanged` | method | 319 |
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
|   `._upsertConversation` | method | 480 |
|   `._sendMessage` | method | 491 |
|   `._generateDemoResponse` | method | 575 |
|   `._retryTurn` | method | 611 |
|   `._copyResponse` | method | 651 |
|   `._applySuggestion` | method | 663 |
|   `._runLocalInference` | method | 671 |
|   `._finishGeneration` | method | 730 |
|   `._replaceTurnResponse` | method | 741 |
|   `._stopGeneration` | method | 760 |
|   `._connectGoogleService` | method | 771 |
|   `._disconnectGoogle` | method | 817 |
|   `._renameConversation` | method | 846 |
|   `._uniqueTitle` | method | 891 |
|   `._archiveConversation` | method | 905 |
|   `._restoreConversation` | method | 916 |
|   `._deleteConversation` | method | 924 |
|   `._handleConversationAction` | method | 963 |
|   `._loadingView` | method | 980 |
|   `._errorView` | method | 995 |
|   `._buildContent` | method | 1263 |
|   `._attachFiles` | method | 1309 |
| `OrbitSidebar` | class | 1334-1356 |
| `_OrbitSidebarState` | class | 1358-1594 |
|   `._closeDrawer` | method | 1368 |
| `_SidebarNavButton` | class | 1596-1676 |
| `_ConversationSidebarRow` | class | 1678-1781 |
| `_WorkspaceHeader` | class | 1783-1885 |
| `_WelcomePanel` | class | 1887-2048 |
| `_ConversationView` | class | 2050-2065 |
| `_ConversationViewState` | class | 2067-2316 |
|   `._handleScroll` | method | 2089 |
|   `._jumpToLatest` | method | 2104 |
| `_StreamingCaret` | class | 2317-2327 |
| `_BlinkingCaret` | class | 2329-2334 |
| `_BlinkingCaretState` | class | 2336-2354 |
| `_caretBar` | func | 2356-2366 |
| `_QuietActionButton` | class | 2367-2393 |
| `_PageEnterTransition` | class | 2394-2401 |
| `_PageEnterTransitionState` | class | 2403-2434 |
| `_ComposerAddAction` | enum | 2436 |
| `_Composer` | class | 2438-2463 |
| `_ComposerState` | class | 2465-2789 |
|   `._handleAddAction` | method | 2468 |
|   `._showUnavailable` | method | 2485 |
|   `._buildMessageField` | method | 2491 |
|   `._buildRoundButton` | method | 2531 |
|   `._buildAddMenu` | method | 2561 |
|   `._buildTrailingActions` | method | 2621 |
|   `._buildAttachmentChips` | method | 2684 |
|   `._buildCompactComposer` | method | 2704 |
|   `._buildExpandedComposer` | method | 2723 |
| `_ComposerAddMenuItem` | class | 2791-2836 |
| `_SidebarDragArea` | class | 2838-2849 |
| `_SidebarDragAreaState` | class | 2851-2893 |
|   `._openIfNeeded` | method | 2857 |
|   `._resetDrag` | method | 2863 |
| `_GoogleConnector` | class | 2895-2909 |
| `_PageIntro` | class | 2911-2932 |
| `_ConnectorFilter` | enum | 2934-2942 |
| `_ConnectorsPage` | class | 2944-2963 |
| `_ConnectorsPageState` | class | 2965-3217 |
|   `._buildFilterChip` | method | 3188 |
| `_ConnectorSection` | class | 3219-3273 |
| `_ConnectedAccountCard` | class | 3275-3338 |
| `_ConnectorServiceRow` | class | 3340-3417 |
| `_ServiceIcon` | class | 3419-3464 |
| `_ConnectorAction` | class | 3466-3532 |
| `_ModelsPage` | class | 3534-3542 |
| `_ModelsPageState` | class | 3544-3610 |
| `_ModelTierSection` | class | 3612-3659 |
| `_ModelCard` | class | 3661-3802 |
| `_ModelDownloadControls` | class | 3804-3921 |
| `_downloadProgressLabel` | func | 3923-3937 |
| `_ModelStorageCard` | class | 3938-4014 |
| `_ModelBadge` | class | 4015-4041 |
| `_Pill` | class | 4042-4084 |
| `_buildTopBarButton` | func | 4085-4119 |
| `_AnonymousBadge` | class | 4120-4142 |
| `_GlobalDownloadChip` | class | 4143-4194 |
| `_ModelReadyChip` | class | 4195-4251 |
| `_SuggestionCard` | class | 4252-4296 |
| `_RecentConversationRow` | class | 4297-4347 |
| `_DemoModelBanner` | class | 4348-4391 |
| `_modelSizeBytes` | func | 4392-4398 |
| `_ArchivePage` | class | 4400-4470 |
| `_ArchiveEmptyState` | class | 4472-4503 |
| `_ArchiveConversationRow` | class | 4505-4575 |
| `_ArchiveConversationDetails` | class | 4577-4603 |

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

## `apps/orbit_flutter/lib/services/model_downloads.dart` (423 linhas, 13.4 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `ModelDownloadStatus` | enum | 10-13 |
| `ModelDownloadState` | class | 14-42 |
| `DownloadOverview` | class | 43-69 |
| `ModelDownloadManager` | class | 70-388 |
| `_DownloadHttpException` | class | 390-397 |
| `_describeDownloadError` | func | 399-410 |
| `formatDownloadSize` | func | 411-423 |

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
