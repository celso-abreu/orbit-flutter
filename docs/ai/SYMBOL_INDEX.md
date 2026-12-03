# Indice de simbolos

Gerado por `tools/gen_project_map.py`. **Nao edite a mao.** Atualize com:
`python3 tools/gen_project_map.py`.

Use para ler apenas o trecho necessario (intervalo de linhas) em vez do arquivo inteiro.

## `apps/orbit_flutter/lib/main.dart` (3742 linhas, 124.9 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `_googleServices` | const | 18-77 |
| `main` | func | 79-96 |
| `loadOrbitIconFonts` | func | 97-106 |
| `OrbitApp` | class | 108-229 |
| `_OrbitAuthGate` | class | 231-246 |
| `_OrbitAuthGateState` | class | 248-294 |
|   `._storeForUser` | method | 258 |
|   `._workspace` | method | 262 |
| `_AuthLoadingScreen` | class | 296-309 |
| `_GoogleSignInScreen` | class | 311-324 |
| `_GoogleSignInScreenState` | class | 326-465 |
|   `._signIn` | method | 330 |
|   `._loginErrorMessage` | method | 348 |
| `_AuthMessage` | class | 467-494 |
| `_Page` | enum | 496 |
| `_NavigationSnapshot` | class | 498-506 |
| `OrbitShell` | class | 508-526 |
| `_OrbitShellState` | class | 528-1409 |
|   `._loadInitialState` | method | 563 |
|   `._loadConversations` | method | 568 |
|   `._loadModelSettings` | method | 572 |
|   `._selectModel` | method | 587 |
|   `._saveModelSettings` | method | 601 |
|   `._saveHistory` | method | 623 |
|   `._rememberCurrentScreen` | method | 641 |
|   `._newChat` | method | 653 |
|   `._selectConversation` | method | 665 |
|   `._selectPage` | method | 675 |
|   `._goBackOrHome` | method | 682 |
|   `._handleSystemBack` | method | 697 |
|   `._showVoiceInputComingSoon` | method | 717 |
|   `._upsertConversation` | method | 725 |
|   `._sendMessage` | method | 736 |
|   `._replaceTurnResponse` | method | 817 |
|   `._stopGeneration` | method | 829 |
|   `._connectGoogleService` | method | 839 |
|   `._disconnectGoogle` | method | 885 |
|   `._signInToOrbit` | method | 914 |
|   `._signOutOfOrbit` | method | 931 |
|   `._renameConversation` | method | 947 |
|   `._uniqueTitle` | method | 992 |
|   `._archiveConversation` | method | 1006 |
|   `._restoreConversation` | method | 1017 |
|   `._deleteConversation` | method | 1025 |
|   `._handleConversationAction` | method | 1064 |
|   `._loadingView` | method | 1081 |
|   `._errorView` | method | 1096 |
|   `._buildContent` | method | 1350 |
|   `._attachFiles` | method | 1386 |
| `OrbitSidebar` | class | 1411-1437 |
| `_OrbitSidebarState` | class | 1439-1713 |
|   `._closeDrawer` | method | 1449 |
| `_SidebarNavButton` | class | 1715-1795 |
| `_ConversationSidebarRow` | class | 1797-1900 |
| `_AccountMenuAction` | enum | 1902 |
| `_AccountMenu` | class | 1904-1969 |
| `_WorkspaceHeader` | class | 1971-2069 |
| `_WelcomePanel` | class | 2071-2157 |
| `_ConversationView` | class | 2159-2258 |
| `_ComposerAddAction` | enum | 2260 |
| `_Composer` | class | 2262-2289 |
| `_ComposerState` | class | 2291-2590 |
|   `._handleAddAction` | method | 2294 |
|   `._showUnavailable` | method | 2311 |
|   `._buildMessageField` | method | 2317 |
|   `._buildRoundButton` | method | 2357 |
|   `._buildAddMenu` | method | 2384 |
|   `._buildTrailingActions` | method | 2440 |
|   `._buildAttachmentChips` | method | 2485 |
|   `._buildCompactComposer` | method | 2505 |
|   `._buildExpandedComposer` | method | 2524 |
| `_ComposerAddMenuItem` | class | 2592-2615 |
| `_SidebarDragArea` | class | 2617-2628 |
| `_SidebarDragAreaState` | class | 2630-2672 |
|   `._openIfNeeded` | method | 2636 |
|   `._resetDrag` | method | 2642 |
| `_GoogleConnector` | class | 2674-2688 |
| `_PageIntro` | class | 2690-2711 |
| `_ConnectorFilter` | enum | 2713-2721 |
| `_ConnectorsPage` | class | 2723-2742 |
| `_ConnectorsPageState` | class | 2744-2996 |
|   `._buildFilterChip` | method | 2967 |
| `_ConnectorSection` | class | 2998-3052 |
| `_ConnectedAccountCard` | class | 3054-3117 |
| `_ConnectorServiceRow` | class | 3119-3196 |
| `_ServiceIcon` | class | 3198-3243 |
| `_ConnectorAction` | class | 3245-3311 |
| `_ModelsPage` | class | 3313-3374 |
| `_ModelTierSection` | class | 3376-3412 |
| `_ModelCard` | class | 3414-3537 |
| `_ArchivePage` | class | 3539-3609 |
| `_ArchiveEmptyState` | class | 3611-3642 |
| `_ArchiveConversationRow` | class | 3644-3714 |
| `_ArchiveConversationDetails` | class | 3716-3742 |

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
