# Indice de simbolos

Gerado por `tools/gen_project_map.py`. **Nao edite a mao.** Atualize com:
`python3 tools/gen_project_map.py`.

Use para ler apenas o trecho necessario (intervalo de linhas) em vez do arquivo inteiro.

## `apps/orbit_flutter/lib/app.dart` (38 linhas, 1.0 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `OrbitApp` | class | 10-38 |

## `apps/orbit_flutter/lib/main.dart` (18 linhas, 0.5 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `main` | func | 7-18 |

## `apps/orbit_flutter/lib/models/conversation.dart` (123 linhas, 3.5 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `ChatTurn` | class | 1-48 |
| `Conversation` | class | 50-115 |
| `_requiredString` | func | 117-123 |

## `apps/orbit_flutter/lib/models/google_connector.dart` (26 linhas, 0.6 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `GoogleConnector` | class | 6-26 |

## `apps/orbit_flutter/lib/models/google_service.dart` (73 linhas, 2.4 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `googleServices` | const | 8-73 |

## `apps/orbit_flutter/lib/navigation/conversation_action.dart` (3 linhas, 0.2 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `ConversationAction` | enum | 3 |

## `apps/orbit_flutter/lib/navigation/orbit_destination.dart` (29 linhas, 0.8 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `OrbitDestination` | enum | 5-16 |
| `NavigationSnapshot` | class | 17-29 |

## `apps/orbit_flutter/lib/orbit_apple_tokens.dart` (134 linhas, 3.8 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `OrbitAppleTokens` | class | 8-134 |

## `apps/orbit_flutter/lib/orbit_icons.dart` (225 linhas, 5.1 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `OrbitIcons` | class | 7-225 |

## `apps/orbit_flutter/lib/screens/archive_page.dart` (188 linhas, 5.6 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `ArchivePage` | class | 12-77 |
| `ArchiveEmptyState` | class | 79-91 |
| `ArchiveConversationRow` | class | 93-160 |
| `ArchiveConversationDetails` | class | 162-188 |

## `apps/orbit_flutter/lib/screens/connectors_page.dart` (483 linhas, 15.7 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `ConnectorFilter` | enum | 13-21 |
| `ConnectorsPage` | class | 23-43 |
| `_ConnectorsPageState` | class | 45-284 |
|   `._buildFilterChip` | method | 253 |
| `ConnectorSection` | class | 286-341 |
| `ConnectedAccountCard` | class | 343-401 |
| `ConnectorServiceRow` | class | 403-483 |

## `apps/orbit_flutter/lib/screens/conversation_view.dart` (113 linhas, 4.8 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `ConversationView` | class | 8-113 |

## `apps/orbit_flutter/lib/screens/google_sign_in_screen.dart` (160 linhas, 6.0 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `GoogleSignInScreen` | class | 11-25 |
| `_GoogleSignInScreenState` | class | 27-160 |
|   `._signIn` | method | 31 |
|   `._loginErrorMessage` | method | 49 |

## `apps/orbit_flutter/lib/screens/orbit_auth_gate.dart` (86 linhas, 2.7 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `OrbitAuthGate` | class | 14-28 |
| `_OrbitAuthGateState` | class | 30-76 |
|   `._storeForUser` | method | 40 |
|   `._workspace` | method | 44 |
| `OrbitAuthLoadingScreen` | class | 77-86 |

## `apps/orbit_flutter/lib/screens/orbit_shell.dart` (891 linhas, 30.4 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `isAnonymousConversation` | func | 30-31 |
| `OrbitShell` | class | 33-49 |
| `_OrbitShellState` | class | 51-891 |
|   `._loadConversations` | method | 86 |
|   `._saveHistory` | method | 102 |
|   `._sameConversations` | method | 122 |
|   `._sortedVisible` | method | 134 |
|   `._rememberCurrentScreen` | method | 150 |
|   `._newChat` | method | 159 |
|   `._selectConversation` | method | 171 |
|   `._selectPage` | method | 184 |
|   `._goBackOrHome` | method | 191 |
|   `._sanitizeAttachmentName` | method | 208 |
|   `._handleSystemBack` | method | 216 |
|   `._toggleAnonymousChat` | method | 237 |
|   `._showMessage` | method | 247 |
|   `._showVoiceInputComingSoon` | method | 255 |
|   `._upsertConversation` | method | 258 |
|   `._sendMessage` | method | 269 |
|   `._replaceTurnResponse` | method | 352 |
|   `._stopGeneration` | method | 365 |
|   `._connectGoogleService` | method | 375 |
|   `._disconnectGoogle` | method | 413 |
|   `._signInToOrbit` | method | 438 |
|   `._signOutOfOrbit` | method | 455 |
|   `._renameConversation` | method | 469 |
|   `._uniqueTitle` | method | 514 |
|   `._archiveConversation` | method | 528 |
|   `._restoreConversation` | method | 539 |
|   `._deleteConversation` | method | 547 |
|   `._handleConversationAction` | method | 587 |
|   `._loadingView` | method | 603 |
|   `._errorView` | method | 607 |
|   `._buildContent` | method | 837 |
|   `._attachFiles` | method | 867 |

## `apps/orbit_flutter/lib/screens/welcome_panel.dart` (60 linhas, 2.0 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `WelcomePanel` | class | 5-60 |

## `apps/orbit_flutter/lib/screens/widgets/composer.dart` (363 linhas, 11.3 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `ComposerAddAction` | enum | 7 |
| `OrbitComposer` | class | 9-37 |
| `_OrbitComposerState` | class | 39-337 |
|   `._handleAddAction` | method | 42 |
|   `._showUnavailable` | method | 59 |
|   `._buildMessageField` | method | 64 |
|   `._buildRoundButton` | method | 104 |
|   `._buildAddMenu` | method | 131 |
|   `._buildTrailingActions` | method | 191 |
|   `._buildAttachmentChips` | method | 231 |
|   `._buildCompactComposer` | method | 251 |
|   `._buildExpandedComposer` | method | 270 |
| `ComposerAddMenuItem` | class | 339-363 |

## `apps/orbit_flutter/lib/services/conversation_store.dart` (73 linhas, 2.3 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `ConversationStore` | class | 8-17 |
| `SharedPreferencesConversationStore` | class | 18-73 |

## `apps/orbit_flutter/lib/services/orbit_auth_service.dart` (225 linhas, 6.8 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `_googleServerClientId` | const | 6 |
| `OrbitAuthUser` | class | 8-24 |
| `OrbitAuthException` | class | 26-33 |
| `GoogleSignInClient` | class | 35-103 |
| `OrbitAuthService` | class | 105-112 |
| `FirebaseOrbitAuthService` | class | 114-170 |
| `UnavailableOrbitAuthService` | class | 172-199 |
| `createOrbitAuthService` | func | 201-209 |
| `_firebaseAuthErrorMessage` | func | 211-225 |

## `apps/orbit_flutter/lib/theme/orbit_theme.dart` (101 linhas, 3.9 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `buildOrbitTheme` | func | 9-101 |

## `apps/orbit_flutter/lib/widgets/connector_action_button.dart` (73 linhas, 1.8 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `ConnectorActionButton` | class | 6-73 |

## `apps/orbit_flutter/lib/widgets/orbit_account_menu.dart` (76 linhas, 2.0 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `AccountMenuAction` | enum | 7 |
| `OrbitAccountMenu` | class | 9-76 |

## `apps/orbit_flutter/lib/widgets/orbit_auth_message.dart` (32 linhas, 1.0 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `OrbitAuthMessage` | class | 5-32 |

## `apps/orbit_flutter/lib/widgets/orbit_conversation_row.dart` (114 linhas, 4.0 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `OrbitConversationRow` | class | 8-114 |

## `apps/orbit_flutter/lib/widgets/orbit_empty_state.dart` (45 linhas, 1.0 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `OrbitEmptyState` | class | 6-45 |

## `apps/orbit_flutter/lib/widgets/orbit_loading_indicator.dart` (35 linhas, 1.0 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `OrbitLoadingIndicator` | class | 9-35 |

## `apps/orbit_flutter/lib/widgets/orbit_page_intro.dart` (31 linhas, 0.8 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `OrbitPageIntro` | class | 6-31 |

## `apps/orbit_flutter/lib/widgets/orbit_screen_scaffold.dart` (22 linhas, 0.7 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `OrbitScreenScaffold` | class | 7-22 |

## `apps/orbit_flutter/lib/widgets/orbit_service_icon.dart` (48 linhas, 1.4 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `OrbitServiceIcon` | class | 10-48 |

## `apps/orbit_flutter/lib/widgets/orbit_sidebar.dart` (303 linhas, 10.4 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `OrbitSidebar` | class | 12-38 |
| `_OrbitSidebarState` | class | 40-303 |
|   `._closeDrawer` | method | 50 |

## `apps/orbit_flutter/lib/widgets/orbit_sidebar_drag_handle.dart` (59 linhas, 1.5 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `OrbitSidebarDragHandle` | class | 3-15 |
| `_OrbitSidebarDragHandleState` | class | 17-59 |
|   `._openIfNeeded` | method | 23 |
|   `._resetDrag` | method | 29 |

## `apps/orbit_flutter/lib/widgets/orbit_sidebar_nav_button.dart` (89 linhas, 2.8 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `OrbitSidebarNavButton` | class | 6-89 |

## `apps/orbit_flutter/lib/widgets/orbit_surface_card.dart` (33 linhas, 1.0 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `OrbitSurfaceCard` | class | 9-33 |

## `apps/orbit_flutter/lib/widgets/workspace_header.dart` (116 linhas, 4.0 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `WorkspaceHeader` | class | 8-116 |
