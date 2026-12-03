# Indice de simbolos

Gerado por `tools/gen_project_map.py`. **Nao edite a mao.** Atualize com:
`python3 tools/gen_project_map.py`.

Use para ler apenas o trecho necessario (intervalo de linhas) em vez do arquivo inteiro.

## `apps/orbit_flutter/lib/main.dart` (3737 linhas, 124.8 KB)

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
| `_OrbitSidebarState` | class | 1439-1708 |
|   `._closeDrawer` | method | 1449 |
| `_SidebarNavButton` | class | 1710-1790 |
| `_ConversationSidebarRow` | class | 1792-1895 |
| `_AccountMenuAction` | enum | 1897 |
| `_AccountMenu` | class | 1899-1964 |
| `_WorkspaceHeader` | class | 1966-2064 |
| `_WelcomePanel` | class | 2066-2152 |
| `_ConversationView` | class | 2154-2253 |
| `_ComposerAddAction` | enum | 2255 |
| `_Composer` | class | 2257-2284 |
| `_ComposerState` | class | 2286-2585 |
|   `._handleAddAction` | method | 2289 |
|   `._showUnavailable` | method | 2306 |
|   `._buildMessageField` | method | 2312 |
|   `._buildRoundButton` | method | 2352 |
|   `._buildAddMenu` | method | 2379 |
|   `._buildTrailingActions` | method | 2435 |
|   `._buildAttachmentChips` | method | 2480 |
|   `._buildCompactComposer` | method | 2500 |
|   `._buildExpandedComposer` | method | 2519 |
| `_ComposerAddMenuItem` | class | 2587-2610 |
| `_SidebarDragArea` | class | 2612-2623 |
| `_SidebarDragAreaState` | class | 2625-2667 |
|   `._openIfNeeded` | method | 2631 |
|   `._resetDrag` | method | 2637 |
| `_GoogleConnector` | class | 2669-2683 |
| `_PageIntro` | class | 2685-2706 |
| `_ConnectorFilter` | enum | 2708-2716 |
| `_ConnectorsPage` | class | 2718-2737 |
| `_ConnectorsPageState` | class | 2739-2991 |
|   `._buildFilterChip` | method | 2962 |
| `_ConnectorSection` | class | 2993-3047 |
| `_ConnectedAccountCard` | class | 3049-3112 |
| `_ConnectorServiceRow` | class | 3114-3191 |
| `_ServiceIcon` | class | 3193-3238 |
| `_ConnectorAction` | class | 3240-3306 |
| `_ModelsPage` | class | 3308-3369 |
| `_ModelTierSection` | class | 3371-3407 |
| `_ModelCard` | class | 3409-3532 |
| `_ArchivePage` | class | 3534-3604 |
| `_ArchiveEmptyState` | class | 3606-3637 |
| `_ArchiveConversationRow` | class | 3639-3709 |
| `_ArchiveConversationDetails` | class | 3711-3737 |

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
