# Indice de simbolos

Gerado por `tools/gen_project_map.py`. **Nao edite a mao.** Atualize com:
`python3 tools/gen_project_map.py`.

Use para ler apenas o trecho necessario (intervalo de linhas) em vez do arquivo inteiro.

## `apps/orbit_flutter/lib/main.dart` (3716 linhas, 123.9 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `_googleServices` | const | 18-77 |
| `main` | func | 79-91 |
| `OrbitApp` | class | 93-214 |
| `_OrbitAuthGate` | class | 216-231 |
| `_OrbitAuthGateState` | class | 233-279 |
|   `._storeForUser` | method | 243 |
|   `._workspace` | method | 247 |
| `_AuthLoadingScreen` | class | 281-294 |
| `_GoogleSignInScreen` | class | 296-309 |
| `_GoogleSignInScreenState` | class | 311-450 |
|   `._signIn` | method | 315 |
|   `._loginErrorMessage` | method | 333 |
| `_AuthMessage` | class | 452-479 |
| `_Page` | enum | 481 |
| `_NavigationSnapshot` | class | 483-491 |
| `OrbitShell` | class | 493-511 |
| `_OrbitShellState` | class | 513-1391 |
|   `._loadInitialState` | method | 548 |
|   `._loadConversations` | method | 553 |
|   `._loadModelSettings` | method | 557 |
|   `._selectModel` | method | 572 |
|   `._saveModelSettings` | method | 586 |
|   `._saveHistory` | method | 608 |
|   `._rememberCurrentScreen` | method | 626 |
|   `._newChat` | method | 638 |
|   `._selectConversation` | method | 650 |
|   `._selectPage` | method | 660 |
|   `._goBackOrHome` | method | 667 |
|   `._handleSystemBack` | method | 682 |
|   `._showVoiceInputComingSoon` | method | 702 |
|   `._upsertConversation` | method | 710 |
|   `._sendMessage` | method | 721 |
|   `._replaceTurnResponse` | method | 802 |
|   `._stopGeneration` | method | 814 |
|   `._connectGoogleService` | method | 824 |
|   `._disconnectGoogle` | method | 870 |
|   `._signInToOrbit` | method | 899 |
|   `._signOutOfOrbit` | method | 916 |
|   `._renameConversation` | method | 932 |
|   `._uniqueTitle` | method | 977 |
|   `._archiveConversation` | method | 991 |
|   `._restoreConversation` | method | 1002 |
|   `._deleteConversation` | method | 1010 |
|   `._handleConversationAction` | method | 1049 |
|   `._loadingView` | method | 1066 |
|   `._errorView` | method | 1081 |
|   `._buildContent` | method | 1332 |
|   `._attachFiles` | method | 1368 |
| `OrbitSidebar` | class | 1393-1419 |
| `_OrbitSidebarState` | class | 1421-1690 |
|   `._closeDrawer` | method | 1431 |
| `_SidebarNavButton` | class | 1692-1772 |
| `_ConversationSidebarRow` | class | 1774-1877 |
| `_AccountMenuAction` | enum | 1879 |
| `_AccountMenu` | class | 1881-1946 |
| `_WorkspaceHeader` | class | 1948-2046 |
| `_WelcomePanel` | class | 2048-2134 |
| `_ConversationView` | class | 2136-2235 |
| `_ComposerAddAction` | enum | 2237 |
| `_Composer` | class | 2239-2266 |
| `_ComposerState` | class | 2268-2565 |
|   `._handleAddAction` | method | 2271 |
|   `._showUnavailable` | method | 2288 |
|   `._buildMessageField` | method | 2292 |
|   `._buildRoundButton` | method | 2332 |
|   `._buildAddMenu` | method | 2359 |
|   `._buildTrailingActions` | method | 2415 |
|   `._buildAttachmentChips` | method | 2460 |
|   `._buildCompactComposer` | method | 2480 |
|   `._buildExpandedComposer` | method | 2499 |
| `_ComposerAddMenuItem` | class | 2567-2590 |
| `_SidebarDragArea` | class | 2592-2603 |
| `_SidebarDragAreaState` | class | 2605-2647 |
|   `._openIfNeeded` | method | 2611 |
|   `._resetDrag` | method | 2617 |
| `_GoogleConnector` | class | 2649-2663 |
| `_PageIntro` | class | 2665-2686 |
| `_ConnectorFilter` | enum | 2688-2696 |
| `_ConnectorsPage` | class | 2698-2717 |
| `_ConnectorsPageState` | class | 2719-2971 |
|   `._buildFilterChip` | method | 2942 |
| `_ConnectorSection` | class | 2973-3027 |
| `_ConnectedAccountCard` | class | 3029-3092 |
| `_ConnectorServiceRow` | class | 3094-3171 |
| `_ServiceIcon` | class | 3173-3218 |
| `_ConnectorAction` | class | 3220-3286 |
| `_ModelsPage` | class | 3288-3348 |
| `_ModelTierSection` | class | 3350-3386 |
| `_ModelCard` | class | 3388-3511 |
| `_ArchivePage` | class | 3513-3583 |
| `_ArchiveEmptyState` | class | 3585-3616 |
| `_ArchiveConversationRow` | class | 3618-3688 |
| `_ArchiveConversationDetails` | class | 3690-3716 |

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
