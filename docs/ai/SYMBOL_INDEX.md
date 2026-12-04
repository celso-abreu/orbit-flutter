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

## `apps/orbit_flutter/lib/models/conversation.dart` (122 linhas, 3.4 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `ChatTurn` | class | 1-48 |
| `Conversation` | class | 50-114 |
| `_requiredString` | func | 116-122 |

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

## `apps/orbit_flutter/lib/orbit_apple_tokens.dart` (134 linhas, 4.1 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `OrbitAppleTokens` | class | 8-134 |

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

## `apps/orbit_flutter/lib/screens/connectors_page.dart` (476 linhas, 15.4 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `ConnectorFilter` | enum | 13-21 |
| `ConnectorsPage` | class | 23-43 |
| `_ConnectorsPageState` | class | 45-277 |
|   `._buildFilterChip` | method | 246 |
| `ConnectorSection` | class | 279-334 |
| `ConnectedAccountCard` | class | 336-391 |
| `ConnectorServiceRow` | class | 393-476 |

## `apps/orbit_flutter/lib/screens/conversation_view.dart` (121 linhas, 4.6 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `ConversationView` | class | 8-121 |

## `apps/orbit_flutter/lib/screens/google_sign_in_screen.dart` (160 linhas, 6.0 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `GoogleSignInScreen` | class | 11-25 |
| `_GoogleSignInScreenState` | class | 27-160 |
|   `._signIn` | method | 31 |
|   `._loginErrorMessage` | method | 49 |

## `apps/orbit_flutter/lib/screens/orbit_auth_gate.dart` (85 linhas, 2.6 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `OrbitAuthGate` | class | 14-28 |
| `_OrbitAuthGateState` | class | 30-77 |
|   `._storeForUser` | method | 40 |
|   `._workspace` | method | 44 |
| `OrbitAuthLoadingScreen` | class | 78-85 |

## `apps/orbit_flutter/lib/screens/orbit_shell.dart` (907 linhas, 30.4 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `isAnonymousConversation` | func | 30-31 |
| `OrbitShell` | class | 33-49 |
| `_OrbitShellState` | class | 51-907 |
|   `._loadConversations` | method | 86 |
|   `._saveHistory` | method | 102 |
|   `._sameConversations` | method | 123 |
|   `._sortedVisible` | method | 135 |
|   `._rememberCurrentScreen` | method | 151 |
|   `._newChat` | method | 160 |
|   `._selectConversation` | method | 172 |
|   `._selectPage` | method | 185 |
|   `._goBackOrHome` | method | 192 |
|   `._sanitizeAttachmentName` | method | 209 |
|   `._handleSystemBack` | method | 217 |
|   `._toggleAnonymousChat` | method | 238 |
|   `._showMessage` | method | 248 |
|   `._showVoiceInputComingSoon` | method | 257 |
|   `._upsertConversation` | method | 260 |
|   `._sendMessage` | method | 271 |
|   `._replaceTurnResponse` | method | 355 |
|   `._stopGeneration` | method | 369 |
|   `._connectGoogleService` | method | 379 |
|   `._disconnectGoogle` | method | 420 |
|   `._signInToOrbit` | method | 449 |
|   `._signOutOfOrbit` | method | 466 |
|   `._renameConversation` | method | 480 |
|   `._uniqueTitle` | method | 522 |
|   `._archiveConversation` | method | 540 |
|   `._restoreConversation` | method | 551 |
|   `._deleteConversation` | method | 559 |
|   `._handleConversationAction` | method | 599 |
|   `._loadingView` | method | 615 |
|   `._errorView` | method | 618 |
|   `._buildContent` | method | 853 |
|   `._attachFiles` | method | 883 |

## `apps/orbit_flutter/lib/screens/welcome_panel.dart` (59 linhas, 1.8 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `WelcomePanel` | class | 5-59 |

## `apps/orbit_flutter/lib/screens/widgets/composer.dart` (346 linhas, 10.2 KB)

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

## `apps/orbit_flutter/lib/widgets/orbit_account_menu.dart` (77 linhas, 2.0 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `AccountMenuAction` | enum | 7 |
| `OrbitAccountMenu` | class | 9-77 |

## `apps/orbit_flutter/lib/widgets/orbit_auth_message.dart` (32 linhas, 0.9 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `OrbitAuthMessage` | class | 5-32 |

## `apps/orbit_flutter/lib/widgets/orbit_conversation_row.dart` (116 linhas, 4.0 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `OrbitConversationRow` | class | 8-116 |

## `apps/orbit_flutter/lib/widgets/orbit_empty_state.dart` (41 linhas, 1.0 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `OrbitEmptyState` | class | 6-41 |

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

## `apps/orbit_flutter/lib/widgets/orbit_sidebar.dart` (301 linhas, 10.3 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `OrbitSidebar` | class | 12-38 |
| `_OrbitSidebarState` | class | 40-301 |
|   `._closeDrawer` | method | 50 |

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
