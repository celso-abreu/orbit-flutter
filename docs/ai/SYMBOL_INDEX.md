# Indice de simbolos

Gerado por `tools/gen_project_map.py`. **Nao edite a mao.** Atualize com:
`python3 tools/gen_project_map.py`.

Use para ler apenas o trecho necessario (intervalo de linhas) em vez do arquivo inteiro.

## `apps/orbit_flutter/lib/main.dart` (3823 linhas, 127.6 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `_googleServices` | const | 19-78 |
| `main` | func | 80-95 |
| `loadOrbitIconFonts` | func | 96-105 |
| `OrbitApp` | class | 107-223 |
| `_Page` | enum | 225 |
| `_NavigationSnapshot` | class | 227-235 |
| `OrbitShell` | class | 237-251 |
| `_OrbitShellState` | class | 253-1225 |
|   `._loadInitialState` | method | 290 |
|   `._refreshModelReadiness` | method | 303 |
|   `._onDownloadStateChanged` | method | 319 |
|   `._loadConversations` | method | 329 |
|   `._loadModelSettings` | method | 333 |
|   `._selectModel` | method | 348 |
|   `._saveModelSettings` | method | 363 |
|   `._saveHistory` | method | 385 |
|   `._rememberCurrentScreen` | method | 403 |
|   `._newChat` | method | 415 |
|   `._selectConversation` | method | 427 |
|   `._selectPage` | method | 437 |
|   `._goBackOrHome` | method | 444 |
|   `._handleSystemBack` | method | 459 |
|   `._showVoiceInputComingSoon` | method | 479 |
|   `._upsertConversation` | method | 487 |
|   `._sendMessage` | method | 498 |
|   `._runLocalInference` | method | 600 |
|   `._finishGeneration` | method | 658 |
|   `._replaceTurnResponse` | method | 669 |
|   `._stopGeneration` | method | 681 |
|   `._connectGoogleService` | method | 691 |
|   `._disconnectGoogle` | method | 737 |
|   `._renameConversation` | method | 766 |
|   `._uniqueTitle` | method | 811 |
|   `._archiveConversation` | method | 825 |
|   `._restoreConversation` | method | 836 |
|   `._deleteConversation` | method | 844 |
|   `._handleConversationAction` | method | 883 |
|   `._loadingView` | method | 900 |
|   `._errorView` | method | 915 |
|   `._buildContent` | method | 1166 |
|   `._attachFiles` | method | 1202 |
| `OrbitSidebar` | class | 1227-1249 |
| `_OrbitSidebarState` | class | 1251-1487 |
|   `._closeDrawer` | method | 1261 |
| `_SidebarNavButton` | class | 1489-1569 |
| `_ConversationSidebarRow` | class | 1571-1674 |
| `_WorkspaceHeader` | class | 1676-1774 |
| `_WelcomePanel` | class | 1776-1862 |
| `_ConversationView` | class | 1864-1963 |
| `_ComposerAddAction` | enum | 1965 |
| `_Composer` | class | 1967-1994 |
| `_ComposerState` | class | 1996-2295 |
|   `._handleAddAction` | method | 1999 |
|   `._showUnavailable` | method | 2016 |
|   `._buildMessageField` | method | 2022 |
|   `._buildRoundButton` | method | 2062 |
|   `._buildAddMenu` | method | 2089 |
|   `._buildTrailingActions` | method | 2145 |
|   `._buildAttachmentChips` | method | 2190 |
|   `._buildCompactComposer` | method | 2210 |
|   `._buildExpandedComposer` | method | 2229 |
| `_ComposerAddMenuItem` | class | 2297-2320 |
| `_SidebarDragArea` | class | 2322-2333 |
| `_SidebarDragAreaState` | class | 2335-2377 |
|   `._openIfNeeded` | method | 2341 |
|   `._resetDrag` | method | 2347 |
| `_GoogleConnector` | class | 2379-2393 |
| `_PageIntro` | class | 2395-2416 |
| `_ConnectorFilter` | enum | 2418-2426 |
| `_ConnectorsPage` | class | 2428-2447 |
| `_ConnectorsPageState` | class | 2449-2701 |
|   `._buildFilterChip` | method | 2672 |
| `_ConnectorSection` | class | 2703-2757 |
| `_ConnectedAccountCard` | class | 2759-2822 |
| `_ConnectorServiceRow` | class | 2824-2901 |
| `_ServiceIcon` | class | 2903-2948 |
| `_ConnectorAction` | class | 2950-3016 |
| `_ModelsPage` | class | 3018-3026 |
| `_ModelsPageState` | class | 3028-3094 |
| `_ModelTierSection` | class | 3096-3143 |
| `_ModelCard` | class | 3145-3286 |
| `_ModelDownloadControls` | class | 3288-3405 |
| `_downloadProgressLabel` | func | 3407-3421 |
| `_ModelStorageCard` | class | 3422-3498 |
| `_ModelBadge` | class | 3499-3525 |
| `_Pill` | class | 3526-3567 |
| `_DemoModelBanner` | class | 3568-3611 |
| `_modelSizeBytes` | func | 3612-3618 |
| `_ArchivePage` | class | 3620-3690 |
| `_ArchiveEmptyState` | class | 3692-3723 |
| `_ArchiveConversationRow` | class | 3725-3795 |
| `_ArchiveConversationDetails` | class | 3797-3823 |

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
