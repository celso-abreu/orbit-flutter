# Indice de simbolos

Gerado por `tools/gen_project_map.py`. **Nao edite a mao.** Atualize com:
`python3 tools/gen_project_map.py`.

Use para ler apenas o trecho necessario (intervalo de linhas) em vez do arquivo inteiro.

## `apps/orbit_flutter/lib/main.dart` (1289 linhas, 41.9 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `main` | func | 33-44 |
| `OrbitApp` | class | 46-74 |
| `_OrbitAuthGate` | class | 76-89 |
| `_OrbitAuthGateState` | class | 91-136 |
|   `._storeForUser` | method | 101 |
|   `._workspace` | method | 105 |
| `_NavigationSnapshot` | class | 138-146 |
| `OrbitShell` | class | 148-164 |
| `_OrbitShellState` | class | 166-1141 |
|   `._loadConversations` | method | 200 |
|   `._saveHistory` | method | 213 |
|   `._rememberCurrentScreen` | method | 236 |
|   `._newChat` | method | 248 |
|   `._selectConversation` | method | 260 |
|   `._selectPage` | method | 270 |
|   `._goBackOrHome` | method | 277 |
|   `._handleSystemBack` | method | 292 |
|   `._applyStarter` | method | 313 |
|   `._toggleAnonymous` | method | 321 |
|   `._upsertConversation` | method | 324 |
|   `._sendMessage` | method | 335 |
|   `._replaceTurnResponse` | method | 416 |
|   `._stopGeneration` | method | 428 |
|   `._showGoogleUnavailable` | method | 438 |
|   `._connectGoogleService` | method | 449 |
|   `._disconnectGoogle` | method | 499 |
|   `._signInToOrbit` | method | 534 |
|   `._signOutOfOrbit` | method | 551 |
|   `._renameConversation` | method | 570 |
|   `._uniqueTitle` | method | 607 |
|   `._archiveConversation` | method | 621 |
|   `._restoreConversation` | method | 639 |
|   `._restoreAndOpen` | method | 653 |
|   `._setArchived` | method | 661 |
|   `._showUndoableSnackBar` | method | 670 |
|   `._deleteConversation` | method | 686 |
|   `._handleConversationAction` | method | 721 |
|   `._loadingView` | method | 738 |
|   `._errorView` | method | 744 |
|   `._conversationActions` | method | 788 |
|   `._buildContent` | method | 1078 |
|   `._attachFiles` | method | 1111 |
| `_WorkspaceHeader` | class | 1142-1232 |
| `_SidebarDragArea` | class | 1234-1245 |
| `_SidebarDragAreaState` | class | 1247-1289 |
|   `._openIfNeeded` | method | 1253 |
|   `._resetDrag` | method | 1259 |

## `apps/orbit_flutter/lib/models/conversation.dart` (117 linhas, 3.4 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `ChatTurn` | class | 1-46 |
| `Conversation` | class | 48-109 |
| `_requiredString` | func | 111-117 |

## `apps/orbit_flutter/lib/models/google_connector.dart` (94 linhas, 2.8 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `GoogleConnector` | class | 4-25 |
| `communicationConnectorIds` | const | 26-28 |
| `googleConnectors` | const | 29-94 |

## `apps/orbit_flutter/lib/orbit_apple_tokens.dart` (138 linhas, 4.1 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `OrbitAppleTokens` | class | 10-138 |

## `apps/orbit_flutter/lib/services/conversation_store.dart` (42 linhas, 1.4 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `ConversationStore` | class | 7-10 |
| `SharedPreferencesConversationStore` | class | 12-42 |

## `apps/orbit_flutter/lib/services/orbit_auth_service.dart` (254 linhas, 8.3 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `_googleServerClientId` | const | 6 |
| `OrbitAuthUser` | class | 8-24 |
| `OrbitAuthException` | class | 26-33 |
| `GoogleSignInClient` | class | 35-103 |
| `OrbitAuthService` | class | 105-112 |
| `FirebaseOrbitAuthService` | class | 114-172 |
| `UnavailableOrbitAuthService` | class | 174-200 |
| `createOrbitAuthService` | func | 202-215 |
| `firebaseAuthErrorMessage` | func | 216-235 |
| `googleSignInErrorMessage` | func | 236-254 |

## `apps/orbit_flutter/lib/ui/components/orbit_account_menu.dart` (111 linhas, 3.2 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `_AccountAction` | enum | 5-8 |
| `OrbitAccountMenu` | class | 9-111 |

## `apps/orbit_flutter/lib/ui/components/orbit_animated_size.dart` (38 linhas, 1.1 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `OrbitAnimatedSize` | class | 12-38 |

## `apps/orbit_flutter/lib/ui/components/orbit_composer.dart` (401 linhas, 12.4 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `_AddAction` | enum | 7-16 |
| `OrbitComposer` | class | 17-45 |
| `_OrbitComposerState` | class | 47-294 |
|   `._handleFocus` | method | 72 |
|   `._handleAddAction` | method | 74 |
|   `._buildField` | method | 83 |
|   `._buildAddMenu` | method | 119 |
|   `._buildSendButton` | method | 143 |
|   `._buildAttachments` | method | 153 |
|   `._buildCompact` | method | 189 |
|   `._buildExpanded` | method | 208 |
| `_AddMenuItem` | class | 296-324 |
| `OrbitSendButton` | class | 325-337 |
| `_OrbitSendButtonState` | class | 339-401 |
|   `._setPressed` | method | 342 |

## `apps/orbit_flutter/lib/ui/components/orbit_dashed.dart` (58 linhas, 1.6 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `dashPath` | func | 9-22 |
| `OrbitDashedBorderPainter` | class | 23-58 |

## `apps/orbit_flutter/lib/ui/components/orbit_list.dart` (259 linhas, 7.2 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `OrbitSectionLabel` | class | 7-49 |
| `OrbitListGroup` | class | 50-87 |
| `OrbitEmptyState` | class | 88-138 |
| `OrbitListRow` | class | 139-259 |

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

## `apps/orbit_flutter/lib/ui/components/orbit_recency.dart` (66 linhas, 1.9 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `orbitShortDate` | func | 48-66 |

## `apps/orbit_flutter/lib/ui/components/orbit_starter_list.dart` (78 linhas, 2.5 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `OrbitStarter` | class | 6-15 |
| `OrbitStarterList` | class | 16-78 |

## `apps/orbit_flutter/lib/ui/components/orbit_status.dart` (197 linhas, 5.6 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `OrbitReadoutItem` | class | 7-20 |
| `OrbitReadout` | class | 21-77 |
| `OrbitAnonymousBanner` | class | 78-116 |
| `OrbitAnonymousToggle` | class | 117-197 |

## `apps/orbit_flutter/lib/ui/navigation/orbit_page.dart` (4 linhas, 0.2 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `OrbitPage` | enum | 4 |

## `apps/orbit_flutter/lib/ui/screens/archive/orbit_archive_page.dart` (236 linhas, 7.5 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `OrbitArchivePage` | class | 16-103 |
| `_details` | func | 105-109 |
| `_ArchiveRow` | class | 111-144 |
| `_ArchivePreview` | class | 145-236 |

## `apps/orbit_flutter/lib/ui/screens/auth/orbit_sign_in_screen.dart` (313 linhas, 10.1 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `orbitSignInErrorMessage` | func | 15-22 |
| `orbitSignInUnavailableMessage` | const | 23-32 |
| `OrbitSignInScreen` | class | 33-49 |
| `_OrbitSignInScreenState` | class | 51-198 |
|   `._signIn` | method | 55 |
| `_GoogleBrand` | class | 199-202 |
| `_GoogleButton` | class | 204-252 |
| `_Notice` | class | 253-299 |
| `OrbitAuthLoadingScreen` | class | 300-313 |

## `apps/orbit_flutter/lib/ui/screens/connectors/orbit_connectors_page.dart` (315 linhas, 10.7 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `OrbitConnectorsPage` | class | 18-38 |
| `_OrbitConnectorsPageState` | class | 40-186 |
|   `._matches` | method | 50 |
|   `._row` | method | 57 |
|   `._section` | method | 65 |
| `_ConnectorRow` | class | 188-280 |
| `_ServiceIcon` | class | 282-315 |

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

## `apps/orbit_flutter/lib/ui/screens/home/orbit_welcome.dart` (140 linhas, 4.6 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `orbitDefaultStarters` | const | 9-29 |
| `OrbitWelcome` | class | 30-140 |

## `apps/orbit_flutter/lib/ui/screens/shell/orbit_rail.dart` (175 linhas, 6.1 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `orbitRailWidth` | const | 7-14 |
| `OrbitRail` | class | 15-106 |
| `_RailDestination` | class | 108-175 |

## `apps/orbit_flutter/lib/ui/screens/shell/orbit_sidebar.dart` (331 linhas, 10.3 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `orbitConversationMenu` | const | 11-23 |
| `OrbitSidebar` | class | 24-50 |
| `_OrbitSidebarState` | class | 52-263 |
|   `._then` | method | 63 |
| `_SidebarItem` | class | 264-280 |
| `OrbitSidebarStaticFooter` | class | 281-331 |

## `apps/orbit_flutter/lib/ui/theme/orbit_colors.dart` (167 linhas, 5.7 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `OrbitColors` | class | 13-167 |

## `apps/orbit_flutter/lib/ui/theme/orbit_theme.dart` (224 linhas, 8.1 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `buildOrbitTheme` | func | 16-224 |

## `apps/orbit_flutter/lib/ui/theme/orbit_tokens.dart` (103 linhas, 3.2 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `OrbitSpace` | class | 4-15 |
| `OrbitRadius` | class | 16-32 |
| `OrbitSize` | class | 33-55 |
| `OrbitWindowClass` | enum | 56 |
| `OrbitBreakpoints` | class | 58-73 |
| `OrbitMotion` | class | 74-103 |

## `apps/orbit_flutter/lib/ui/theme/orbit_typography.dart` (115 linhas, 3.6 KB)

| Simbolo | Tipo | Linhas |
|---|---|---|
| `OrbitType` | class | 11-115 |
