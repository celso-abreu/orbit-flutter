# Indice de simbolos

Gerado por `tools/gen_project_map.py`. **Nao edite a mao.** Atualize com:
`python3 tools/gen_project_map.py`.

Use para ler apenas o trecho necessario (intervalo de linhas) em vez do arquivo inteiro.

## `apps/orbit_flutter/lib/main.dart` (3816 linhas, 127.2 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `_googleServices` | const | 20-79 |
| `main` | func | 81-96 |
| `loadOrbitIconFonts` | func | 97-106 |
| `OrbitApp` | class | 108-224 |
| `_Page` | enum | 226 |
| `_NavigationSnapshot` | class | 228-236 |
| `OrbitShell` | class | 238-252 |
| `_OrbitShellState` | class | 254-1218 |
|   `._loadInitialState` | method | 291 |
|   `._refreshModelReadiness` | method | 299 |
|   `._onDownloadStateChanged` | method | 318 |
|   `._loadConversations` | method | 328 |
|   `._loadModelSettings` | method | 332 |
|   `._selectModel` | method | 347 |
|   `._saveModelSettings` | method | 362 |
|   `._saveHistory` | method | 384 |
|   `._rememberCurrentScreen` | method | 402 |
|   `._newChat` | method | 414 |
|   `._selectConversation` | method | 426 |
|   `._selectPage` | method | 436 |
|   `._goBackOrHome` | method | 443 |
|   `._handleSystemBack` | method | 458 |
|   `._showVoiceInputComingSoon` | method | 478 |
|   `._upsertConversation` | method | 486 |
|   `._sendMessage` | method | 497 |
|   `._runLocalInference` | method | 593 |
|   `._finishGeneration` | method | 651 |
|   `._replaceTurnResponse` | method | 662 |
|   `._stopGeneration` | method | 674 |
|   `._connectGoogleService` | method | 684 |
|   `._disconnectGoogle` | method | 730 |
|   `._renameConversation` | method | 759 |
|   `._uniqueTitle` | method | 804 |
|   `._archiveConversation` | method | 818 |
|   `._restoreConversation` | method | 829 |
|   `._deleteConversation` | method | 837 |
|   `._handleConversationAction` | method | 876 |
|   `._loadingView` | method | 893 |
|   `._errorView` | method | 908 |
|   `._buildContent` | method | 1159 |
|   `._attachFiles` | method | 1195 |
| `OrbitSidebar` | class | 1220-1242 |
| `_OrbitSidebarState` | class | 1244-1480 |
|   `._closeDrawer` | method | 1254 |
| `_SidebarNavButton` | class | 1482-1562 |
| `_ConversationSidebarRow` | class | 1564-1667 |
| `_WorkspaceHeader` | class | 1669-1767 |
| `_WelcomePanel` | class | 1769-1855 |
| `_ConversationView` | class | 1857-1956 |
| `_ComposerAddAction` | enum | 1958 |
| `_Composer` | class | 1960-1987 |
| `_ComposerState` | class | 1989-2288 |
|   `._handleAddAction` | method | 1992 |
|   `._showUnavailable` | method | 2009 |
|   `._buildMessageField` | method | 2015 |
|   `._buildRoundButton` | method | 2055 |
|   `._buildAddMenu` | method | 2082 |
|   `._buildTrailingActions` | method | 2138 |
|   `._buildAttachmentChips` | method | 2183 |
|   `._buildCompactComposer` | method | 2203 |
|   `._buildExpandedComposer` | method | 2222 |
| `_ComposerAddMenuItem` | class | 2290-2313 |
| `_SidebarDragArea` | class | 2315-2326 |
| `_SidebarDragAreaState` | class | 2328-2370 |
|   `._openIfNeeded` | method | 2334 |
|   `._resetDrag` | method | 2340 |
| `_GoogleConnector` | class | 2372-2386 |
| `_PageIntro` | class | 2388-2409 |
| `_ConnectorFilter` | enum | 2411-2419 |
| `_ConnectorsPage` | class | 2421-2440 |
| `_ConnectorsPageState` | class | 2442-2694 |
|   `._buildFilterChip` | method | 2665 |
| `_ConnectorSection` | class | 2696-2750 |
| `_ConnectedAccountCard` | class | 2752-2815 |
| `_ConnectorServiceRow` | class | 2817-2894 |
| `_ServiceIcon` | class | 2896-2941 |
| `_ConnectorAction` | class | 2943-3009 |
| `_ModelsPage` | class | 3011-3019 |
| `_ModelsPageState` | class | 3021-3087 |
| `_ModelTierSection` | class | 3089-3136 |
| `_ModelCard` | class | 3138-3279 |
| `_ModelDownloadControls` | class | 3281-3398 |
| `_downloadProgressLabel` | func | 3400-3414 |
| `_ModelStorageCard` | class | 3415-3491 |
| `_ModelBadge` | class | 3492-3518 |
| `_Pill` | class | 3519-3560 |
| `_DemoModelBanner` | class | 3561-3604 |
| `_modelSizeBytes` | func | 3605-3611 |
| `_ArchivePage` | class | 3613-3683 |
| `_ArchiveEmptyState` | class | 3685-3716 |
| `_ArchiveConversationRow` | class | 3718-3788 |
| `_ArchiveConversationDetails` | class | 3790-3816 |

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
