# Indice de simbolos

Gerado por `tools/gen_project_map.py`. **Nao edite a mao.** Atualize com:
`python3 tools/gen_project_map.py`.

Use para ler apenas o trecho necessario (intervalo de linhas) em vez do arquivo inteiro.

## `apps/orbit_flutter/lib/app.dart` (39 linhas, 1.0 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `OrbitApp` | class | 14-39 |

## `apps/orbit_flutter/lib/main.dart` (40 linhas, 1.5 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `main` | func | 10-30 |
| `loadOrbitIconFonts` | func | 31-40 |

## `apps/orbit_flutter/lib/models/conversation.dart` (138 linhas, 3.9 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `ChatTurn` | class | 1-56 |
| `Conversation` | class | 58-130 |
| `_requiredString` | func | 132-138 |

## `apps/orbit_flutter/lib/models/google_connector.dart` (26 linhas, 0.6 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `GoogleConnector` | class | 6-26 |

## `apps/orbit_flutter/lib/models/google_service.dart` (73 linhas, 2.4 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `googleServices` | const | 8-73 |

## `apps/orbit_flutter/lib/models/llm_model.dart` (224 linhas, 6.8 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `ModelTier` | enum | 11-31 |
| `LlmModel` | class | 32-73 |
| `kModelQuantizationLabel` | const | 74-76 |
| `kDefaultLlmModelId` | const | 77-80 |
| `kOrbitModelCatalog` | const | 81-217 |
| `llmModelById` | func | 218-224 |

## `apps/orbit_flutter/lib/navigation/conversation_action.dart` (3 linhas, 0.2 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `ConversationAction` | enum | 3 |

## `apps/orbit_flutter/lib/navigation/orbit_destination.dart` (30 linhas, 0.8 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `OrbitDestination` | enum | 5-17 |
| `NavigationSnapshot` | class | 18-30 |

## `apps/orbit_flutter/lib/orbit_apple_tokens.dart` (159 linhas, 5.3 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `OrbitAppleTokens` | class | 8-159 |

## `apps/orbit_flutter/lib/orbit_icons.dart` (225 linhas, 5.1 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `OrbitIcons` | class | 7-225 |

## `apps/orbit_flutter/lib/screens/archive_page.dart` (186 linhas, 5.5 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `ArchivePage` | class | 12-74 |
| `ArchiveEmptyState` | class | 76-88 |
| `ArchiveConversationRow` | class | 90-158 |
| `ArchiveConversationDetails` | class | 160-186 |

## `apps/orbit_flutter/lib/screens/connectors_page.dart` (479 linhas, 15.5 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `ConnectorFilter` | enum | 13-21 |
| `ConnectorsPage` | class | 23-43 |
| `_ConnectorsPageState` | class | 45-280 |
|   `._buildFilterChip` | method | 249 |
| `ConnectorSection` | class | 282-337 |
| `ConnectedAccountCard` | class | 339-394 |
| `ConnectorServiceRow` | class | 396-479 |

## `apps/orbit_flutter/lib/screens/conversation_view.dart` (121 linhas, 4.6 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `ConversationView` | class | 8-121 |

## `apps/orbit_flutter/lib/screens/models_page.dart` (446 linhas, 14.4 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `ModelsPage` | class | 8-20 |
| `_ModelsPageState` | class | 22-86 |
| `_ModelTierSection` | class | 88-136 |
| `_ModelCard` | class | 138-247 |
| `_ModelDownloadControls` | class | 249-366 |
| `_downloadProgressLabel` | func | 368-382 |
| `_ModelStorageCard` | class | 383-439 |
| `_modelSizeBytes` | func | 440-446 |

## `apps/orbit_flutter/lib/screens/orbit_shell.dart` (1039 linhas, 34.1 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `isAnonymousConversation` | func | 34-35 |
| `OrbitShell` | class | 37-51 |
| `_OrbitShellState` | class | 53-1039 |
|   `._loadInitialState` | method | 91 |
|   `._refreshModelReadiness` | method | 104 |
|   `._onDownloadStateChanged` | method | 120 |
|   `._loadModelSettings` | method | 130 |
|   `._selectModel` | method | 145 |
|   `._saveModelSettings` | method | 160 |
|   `._saveHistory` | method | 180 |
|   `._sameConversations` | method | 201 |
|   `._sortedVisible` | method | 213 |
|   `._rememberCurrentScreen` | method | 229 |
|   `._newChat` | method | 238 |
|   `._selectConversation` | method | 250 |
|   `._selectPage` | method | 263 |
|   `._goBackOrHome` | method | 270 |
|   `._sanitizeAttachmentName` | method | 287 |
|   `._handleSystemBack` | method | 295 |
|   `._toggleAnonymousChat` | method | 319 |
|   `._showMessage` | method | 329 |
|   `._showVoiceInputComingSoon` | method | 338 |
|   `._upsertConversation` | method | 341 |
|   `._sendMessage` | method | 352 |
|   `._runLocalInference` | method | 449 |
|   `._finishGeneration` | method | 511 |
|   `._replaceTurnResponse` | method | 522 |
|   `._stopGeneration` | method | 543 |
|   `._connectGoogleService` | method | 553 |
|   `._disconnectGoogle` | method | 594 |
|   `._renameConversation` | method | 623 |
|   `._uniqueTitle` | method | 665 |
|   `._archiveConversation` | method | 683 |
|   `._restoreConversation` | method | 694 |
|   `._deleteConversation` | method | 702 |
|   `._handleConversationAction` | method | 742 |
|   `._loadingView` | method | 758 |
|   `._errorView` | method | 761 |
|   `._buildContent` | method | 980 |
|   `._attachFiles` | method | 1015 |

## `apps/orbit_flutter/lib/screens/welcome_panel.dart` (59 linhas, 1.8 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `WelcomePanel` | class | 5-59 |

## `apps/orbit_flutter/lib/screens/widgets/composer.dart` (346 linhas, 10.3 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `ComposerAddAction` | enum | 7 |
| `OrbitComposer` | class | 9-37 |
| `_OrbitComposerState` | class | 39-321 |
|   `._handleAddAction` | method | 42 |
|   `._showUnavailable` | method | 59 |
|   `._buildMessageField` | method | 65 |
|   `._buildRoundButton` | method | 105 |
|   `._buildAddMenu` | method | 131 |
|   `._buildTrailingActions` | method | 182 |
|   `._buildAttachmentChips` | method | 216 |
|   `._buildCompactComposer` | method | 236 |
|   `._buildExpandedComposer` | method | 255 |
| `ComposerAddMenuItem` | class | 323-346 |

## `apps/orbit_flutter/lib/services/conversation_store.dart` (71 linhas, 2.3 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `ConversationStore` | class | 8-17 |
| `SharedPreferencesConversationStore` | class | 18-71 |

## `apps/orbit_flutter/lib/services/gguf_file.dart` (46 linhas, 1.6 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `kGgufMagicBytes` | const | 4-6 |
| `hasGgufMagic` | func | 7-15 |
| `hasGgufMagicFile` | func | 16-34 |
| `ggufFileLooksInvalid` | func | 35-46 |

## `apps/orbit_flutter/lib/services/llama_backend.dart` (179 linhas, 5.4 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `BackendHealResult` | class | 7-23 |
| `isBackendSo` | func | 24-31 |
| `libllamaPathFromMaps` | func | 32-41 |
| `dirnameOf` | func | 42-79 |
| `ensureExecutionBackends` | func | 80-179 |

## `apps/orbit_flutter/lib/services/local_inference.dart` (357 linhas, 12.3 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `InferenceRole` | enum | 10-12 |
| `InferenceMessage` | class | 13-20 |
| `kOrbitSystemPrompt` | const | 21-27 |
| `kInferenceHistoryTurns` | const | 28-30 |
| `InferenceException` | class | 31-79 |
| `LocalInferenceEngine` | class | 80-94 |
| `LocalInferenceService` | class | 95-151 |
| `LlamaCppEngine` | class | 152-340 |
| `_loadFailureDetail` | func | 341-357 |

## `apps/orbit_flutter/lib/services/model_downloads.dart` (493 linhas, 16.0 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `ModelDownloadStatus` | enum | 11-14 |
| `ModelDownloadState` | class | 15-43 |
| `DownloadOverview` | class | 44-70 |
| `ModelDownloadManager` | class | 71-452 |
| `_DownloadHttpException` | class | 454-461 |
| `_describeDownloadError` | func | 463-480 |
| `formatDownloadSize` | func | 481-493 |

## `apps/orbit_flutter/lib/services/model_settings_store.dart` (33 linhas, 1.0 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `ModelSettingsStore` | class | 4-8 |
| `SharedPreferencesModelSettingsStore` | class | 10-33 |

## `apps/orbit_flutter/lib/services/orbit_auth_service.dart` (220 linhas, 6.7 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `_googleServerClientId` | const | 6 |
| `OrbitAuthUser` | class | 8-20 |
| `OrbitAuthException` | class | 22-29 |
| `GoogleSignInClient` | class | 31-99 |
| `OrbitAuthService` | class | 101-108 |
| `FirebaseOrbitAuthService` | class | 110-165 |
| `UnavailableOrbitAuthService` | class | 167-194 |
| `createOrbitAuthService` | func | 196-204 |
| `_firebaseAuthErrorMessage` | func | 206-220 |

## `apps/orbit_flutter/lib/theme/orbit_theme.dart` (101 linhas, 3.6 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `buildOrbitTheme` | func | 9-101 |

## `apps/orbit_flutter/lib/widgets/connector_action_button.dart` (73 linhas, 1.8 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `ConnectorActionButton` | class | 6-73 |

## `apps/orbit_flutter/lib/widgets/orbit_conversation_row.dart` (116 linhas, 4.0 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `OrbitConversationRow` | class | 8-116 |

## `apps/orbit_flutter/lib/widgets/orbit_empty_state.dart` (47 linhas, 1.2 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `OrbitEmptyState` | class | 6-47 |

## `apps/orbit_flutter/lib/widgets/orbit_loading_indicator.dart` (35 linhas, 1.0 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `OrbitLoadingIndicator` | class | 9-35 |

## `apps/orbit_flutter/lib/widgets/orbit_page_intro.dart` (31 linhas, 0.8 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `OrbitPageIntro` | class | 6-31 |

## `apps/orbit_flutter/lib/widgets/orbit_screen_scaffold.dart` (22 linhas, 0.6 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `OrbitScreenScaffold` | class | 7-22 |

## `apps/orbit_flutter/lib/widgets/orbit_service_icon.dart` (47 linhas, 1.4 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `OrbitServiceIcon` | class | 10-47 |

## `apps/orbit_flutter/lib/widgets/orbit_sidebar.dart` (330 linhas, 10.7 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `OrbitSidebar` | class | 12-34 |
| `_OrbitSidebarState` | class | 36-292 |
|   `._closeDrawer` | method | 46 |
| `_SidebarQuickAction` | class | 293-330 |

## `apps/orbit_flutter/lib/widgets/orbit_sidebar_drag_handle.dart` (59 linhas, 1.5 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `OrbitSidebarDragHandle` | class | 3-15 |
| `_OrbitSidebarDragHandleState` | class | 17-59 |
|   `._openIfNeeded` | method | 23 |
|   `._resetDrag` | method | 29 |

## `apps/orbit_flutter/lib/widgets/orbit_sidebar_nav_button.dart` (95 linhas, 2.9 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `OrbitSidebarNavButton` | class | 6-95 |

## `apps/orbit_flutter/lib/widgets/orbit_surface_card.dart` (34 linhas, 1.0 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `OrbitSurfaceCard` | class | 9-34 |

## `apps/orbit_flutter/lib/widgets/workspace_header.dart` (117 linhas, 3.8 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `WorkspaceHeader` | class | 8-117 |
