# Indice de simbolos

Gerado por `tools/gen_project_map.py`. **Nao edite a mao.** Atualize com:
`python3 tools/gen_project_map.py`.

Use para ler apenas o trecho necessario (intervalo de linhas) em vez do arquivo inteiro.

## `apps/orbit_flutter/lib/main.dart` (4596 linhas, 153.6 KB)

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
| `_WelcomePanel` | class | 1887-2046 |
| `_ConversationView` | class | 2048-2063 |
| `_ConversationViewState` | class | 2065-2310 |
|   `._handleScroll` | method | 2086 |
|   `._jumpToLatest` | method | 2098 |
| `_StreamingCaret` | class | 2311-2321 |
| `_BlinkingCaret` | class | 2323-2328 |
| `_BlinkingCaretState` | class | 2330-2348 |
| `_caretBar` | func | 2350-2360 |
| `_QuietActionButton` | class | 2361-2387 |
| `_PageEnterTransition` | class | 2388-2395 |
| `_PageEnterTransitionState` | class | 2397-2428 |
| `_ComposerAddAction` | enum | 2430 |
| `_Composer` | class | 2432-2457 |
| `_ComposerState` | class | 2459-2790 |
|   `._handleAddAction` | method | 2462 |
|   `._showUnavailable` | method | 2479 |
|   `._buildMessageField` | method | 2485 |
|   `._buildRoundButton` | method | 2525 |
|   `._buildAddMenu` | method | 2555 |
|   `._buildTrailingActions` | method | 2615 |
|   `._buildAttachmentChips` | method | 2685 |
|   `._buildCompactComposer` | method | 2705 |
|   `._buildExpandedComposer` | method | 2724 |
| `_ComposerAddMenuItem` | class | 2792-2829 |
| `_SidebarDragArea` | class | 2831-2842 |
| `_SidebarDragAreaState` | class | 2844-2886 |
|   `._openIfNeeded` | method | 2850 |
|   `._resetDrag` | method | 2856 |
| `_GoogleConnector` | class | 2888-2902 |
| `_PageIntro` | class | 2904-2925 |
| `_ConnectorFilter` | enum | 2927-2935 |
| `_ConnectorsPage` | class | 2937-2956 |
| `_ConnectorsPageState` | class | 2958-3210 |
|   `._buildFilterChip` | method | 3181 |
| `_ConnectorSection` | class | 3212-3266 |
| `_ConnectedAccountCard` | class | 3268-3331 |
| `_ConnectorServiceRow` | class | 3333-3410 |
| `_ServiceIcon` | class | 3412-3457 |
| `_ConnectorAction` | class | 3459-3525 |
| `_ModelsPage` | class | 3527-3535 |
| `_ModelsPageState` | class | 3537-3603 |
| `_ModelTierSection` | class | 3605-3652 |
| `_ModelCard` | class | 3654-3795 |
| `_ModelDownloadControls` | class | 3797-3914 |
| `_downloadProgressLabel` | func | 3916-3930 |
| `_ModelStorageCard` | class | 3931-4007 |
| `_ModelBadge` | class | 4008-4034 |
| `_Pill` | class | 4035-4077 |
| `_buildTopBarButton` | func | 4078-4112 |
| `_AnonymousBadge` | class | 4113-4135 |
| `_GlobalDownloadChip` | class | 4136-4187 |
| `_ModelReadyChip` | class | 4188-4244 |
| `_SuggestionCard` | class | 4245-4289 |
| `_RecentConversationRow` | class | 4290-4340 |
| `_DemoModelBanner` | class | 4341-4384 |
| `_modelSizeBytes` | func | 4385-4391 |
| `_ArchivePage` | class | 4393-4463 |
| `_ArchiveEmptyState` | class | 4465-4496 |
| `_ArchiveConversationRow` | class | 4498-4568 |
| `_ArchiveConversationDetails` | class | 4570-4596 |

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
