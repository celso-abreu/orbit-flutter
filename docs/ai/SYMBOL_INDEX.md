# Indice de simbolos

Gerado por `tools/gen_project_map.py`. **Nao edite a mao.** Atualize com:
`python3 tools/gen_project_map.py`.

Use para ler apenas o trecho necessario (intervalo de linhas) em vez do arquivo inteiro.

## `apps/orbit_flutter/lib/main.dart` (2840 linhas, 94.1 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `_googleServices` | const | 22-81 |
| `main` | func | 83-94 |
| `OrbitApp` | class | 96-124 |
| `_OrbitAuthGate` | class | 126-139 |
| `_OrbitAuthGateState` | class | 141-186 |
|   `._storeForUser` | method | 151 |
|   `._workspace` | method | 155 |
| `_AuthLoadingScreen` | class | 188-201 |
| `_GoogleSignInScreen` | class | 203-216 |
| `_GoogleSignInScreenState` | class | 218-356 |
|   `._signIn` | method | 222 |
|   `._loginErrorMessage` | method | 241 |
| `_AuthMessage` | class | 358-385 |
| `_Page` | enum | 387 |
| `_NavigationSnapshot` | class | 389-397 |
| `OrbitShell` | class | 399-415 |
| `_OrbitShellState` | class | 417-1303 |
|   `._loadConversations` | method | 451 |
|   `._saveHistory` | method | 464 |
|   `._rememberCurrentScreen` | method | 487 |
|   `._newChat` | method | 499 |
|   `._selectConversation` | method | 511 |
|   `._selectPage` | method | 521 |
|   `._goBackOrHome` | method | 528 |
|   `._handleSystemBack` | method | 543 |
|   `._applyStarter` | method | 564 |
|   `._toggleAnonymous` | method | 572 |
|   `._upsertConversation` | method | 575 |
|   `._sendMessage` | method | 586 |
|   `._replaceTurnResponse` | method | 665 |
|   `._stopGeneration` | method | 677 |
|   `._connectGoogleService` | method | 687 |
|   `._disconnectGoogle` | method | 735 |
|   `._signInToOrbit` | method | 769 |
|   `._signOutOfOrbit` | method | 786 |
|   `._renameConversation` | method | 802 |
|   `._uniqueTitle` | method | 847 |
|   `._archiveConversation` | method | 861 |
|   `._restoreConversation` | method | 872 |
|   `._deleteConversation` | method | 880 |
|   `._handleConversationAction` | method | 919 |
|   `._loadingView` | method | 936 |
|   `._errorView` | method | 942 |
|   `._conversationActions` | method | 986 |
|   `._buildContent` | method | 1243 |
|   `._attachFiles` | method | 1275 |
| `OrbitSidebar` | class | 1305-1331 |
| `_OrbitSidebarState` | class | 1333-1595 |
|   `._closeDrawer` | method | 1343 |
| `_SidebarNavButton` | class | 1597-1677 |
| `_ConversationSidebarRow` | class | 1679-1782 |
| `_AccountMenuAction` | enum | 1784 |
| `_AccountMenu` | class | 1786-1851 |
| `_WorkspaceHeader` | class | 1853-1943 |
| `_SidebarDragArea` | class | 1945-1956 |
| `_SidebarDragAreaState` | class | 1958-2000 |
|   `._openIfNeeded` | method | 1964 |
|   `._resetDrag` | method | 1970 |
| `_GoogleConnector` | class | 2002-2016 |
| `_PageIntro` | class | 2018-2039 |
| `_ConnectorFilter` | enum | 2041-2049 |
| `_ConnectorsPage` | class | 2051-2070 |
| `_ConnectorsPageState` | class | 2072-2324 |
|   `._buildFilterChip` | method | 2295 |
| `_ConnectorSection` | class | 2326-2380 |
| `_ConnectedAccountCard` | class | 2382-2445 |
| `_ConnectorServiceRow` | class | 2447-2524 |
| `_ServiceIcon` | class | 2526-2567 |
| `_ConnectorAction` | class | 2569-2635 |
| `_ArchivePage` | class | 2637-2707 |
| `_ArchiveEmptyState` | class | 2709-2740 |
| `_ArchiveConversationRow` | class | 2742-2812 |
| `_ArchiveConversationDetails` | class | 2814-2840 |

## `apps/orbit_flutter/lib/models/conversation.dart` (117 linhas, 3.4 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `ChatTurn` | class | 1-46 |
| `Conversation` | class | 48-109 |
| `_requiredString` | func | 111-117 |

## `apps/orbit_flutter/lib/orbit_apple_tokens.dart` (138 linhas, 4.1 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `OrbitAppleTokens` | class | 10-138 |

## `apps/orbit_flutter/lib/services/conversation_store.dart` (42 linhas, 1.4 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `ConversationStore` | class | 7-10 |
| `SharedPreferencesConversationStore` | class | 12-42 |

## `apps/orbit_flutter/lib/services/orbit_auth_service.dart` (247 linhas, 7.9 KB)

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
| `_firebaseAuthErrorMessage` | func | 209-227 |
| `googleSignInErrorMessage` | func | 228-247 |

## `apps/orbit_flutter/lib/ui/components/orbit_composer.dart` (398 linhas, 12.2 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `_AddAction` | enum | 6-15 |
| `OrbitComposer` | class | 16-44 |
| `_OrbitComposerState` | class | 46-291 |
|   `._handleFocus` | method | 71 |
|   `._handleAddAction` | method | 73 |
|   `._buildField` | method | 82 |
|   `._buildAddMenu` | method | 118 |
|   `._buildSendButton` | method | 142 |
|   `._buildAttachments` | method | 152 |
|   `._buildCompact` | method | 188 |
|   `._buildExpanded` | method | 207 |
| `_AddMenuItem` | class | 293-321 |
| `OrbitSendButton` | class | 322-334 |
| `_OrbitSendButtonState` | class | 336-398 |
|   `._setPressed` | method | 339 |

## `apps/orbit_flutter/lib/ui/components/orbit_dashed.dart` (58 linhas, 1.6 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `dashPath` | func | 9-22 |
| `OrbitDashedBorderPainter` | class | 23-58 |

## `apps/orbit_flutter/lib/ui/components/orbit_mark.dart` (185 linhas, 4.9 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `OrbitMark` | class | 14-37 |
| `_OrbitMarkPainter` | class | 39-100 |
| `OrbitActivity` | class | 101-108 |
| `_OrbitActivityState` | class | 110-153 |
| `_ArcPainter` | class | 155-185 |

## `apps/orbit_flutter/lib/ui/components/orbit_messages.dart` (188 linhas, 5.5 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `OrbitUserMessage` | class | 8-68 |
| `_AttachmentTag` | class | 70-118 |
| `OrbitAssistantMessage` | class | 119-188 |

## `apps/orbit_flutter/lib/ui/components/orbit_starter_list.dart` (78 linhas, 2.5 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `OrbitStarter` | class | 6-15 |
| `OrbitStarterList` | class | 16-78 |

## `apps/orbit_flutter/lib/ui/components/orbit_status.dart` (193 linhas, 5.6 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `OrbitReadoutItem` | class | 7-20 |
| `OrbitReadout` | class | 21-77 |
| `OrbitAnonymousBanner` | class | 78-112 |
| `OrbitAnonymousToggle` | class | 113-193 |

## `apps/orbit_flutter/lib/ui/screens/home/orbit_conversation_view.dart` (297 linhas, 9.1 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `OrbitConversationView` | class | 15-27 |
| `_OrbitConversationViewState` | class | 29-194 |
|   `._handleScroll` | method | 81 |
|   `._jumpToEnd` | method | 94 |
|   `._scrollToEnd` | method | 99 |
|   `._buildTurn` | method | 113 |
| `_EnterTransition` | class | 196-220 |
| `_JumpToEndButton` | class | 221-297 |

## `apps/orbit_flutter/lib/ui/screens/home/orbit_welcome.dart` (125 linhas, 4.0 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `orbitDefaultStarters` | const | 9-28 |
| `OrbitWelcome` | class | 29-125 |

## `apps/orbit_flutter/lib/ui/theme/orbit_colors.dart` (167 linhas, 5.7 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `OrbitColors` | class | 13-167 |

## `apps/orbit_flutter/lib/ui/theme/orbit_theme.dart` (211 linhas, 7.6 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `buildOrbitTheme` | func | 16-211 |

## `apps/orbit_flutter/lib/ui/theme/orbit_tokens.dart` (103 linhas, 3.2 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `OrbitSpace` | class | 4-15 |
| `OrbitRadius` | class | 16-32 |
| `OrbitSize` | class | 33-55 |
| `OrbitWindowClass` | enum | 56 |
| `OrbitBreakpoints` | class | 58-73 |
| `OrbitMotion` | class | 74-103 |

## `apps/orbit_flutter/lib/ui/theme/orbit_typography.dart` (110 linhas, 3.3 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `OrbitType` | class | 11-110 |
