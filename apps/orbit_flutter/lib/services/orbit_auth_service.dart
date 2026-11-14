import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

const _googleServerClientId = String.fromEnvironment('GOOGLE_SERVER_CLIENT_ID');

class OrbitAuthUser {
  const OrbitAuthUser({
    required this.uid,
    this.email,
    this.displayName,
  });

  final String uid;
  final String? email;
  final String? displayName;

  factory OrbitAuthUser.fromFirebaseUser(User user) => OrbitAuthUser(
        uid: user.uid,
        email: user.email,
        displayName: user.displayName,
      );
}

class OrbitAuthException implements Exception {
  const OrbitAuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

class GoogleSignInClient {
  GoogleSignInClient({
    GoogleSignIn? googleSignIn,
    String serverClientId = _googleServerClientId,
  })  : _googleSignIn = googleSignIn ?? GoogleSignIn.instance,
        _serverClientId = serverClientId;

  final GoogleSignIn _googleSignIn;
  final String _serverClientId;
  Future<void>? _initialization;
  GoogleSignInAccount? _currentAccount;

  GoogleSignInAccount? get currentAccount => _currentAccount;

  String? get unavailableReason {
    if (kIsWeb ||
        (defaultTargetPlatform != TargetPlatform.android &&
            defaultTargetPlatform != TargetPlatform.iOS &&
            defaultTargetPlatform != TargetPlatform.macOS)) {
      return 'O login Google está disponível no Android, iOS e macOS.';
    }
    if (defaultTargetPlatform == TargetPlatform.android &&
        _serverClientId.isEmpty) {
      return 'OAuth Google não configurado. Configure o client ID Web; no GitHub '
          'Actions, use o secret GOOGLE_SERVICES_JSON_BASE64.';
    }
    return null;
  }

  Future<void> _ensureInitialized() {
    return _initialization ??= _googleSignIn.initialize(
      serverClientId: _serverClientId.isEmpty ? null : _serverClientId,
    );
  }

  Future<GoogleSignInAccount> authenticate() async {
    final unavailable = unavailableReason;
    if (unavailable != null) throw OrbitAuthException(unavailable);
    final existingAccount = _currentAccount;
    if (existingAccount != null) return existingAccount;

    await _ensureInitialized();
    final account = await _googleSignIn.authenticate();
    _currentAccount = account;
    return account;
  }

  Future<void> authorizeScopes(
    GoogleSignInAccount account,
    List<String> scopes,
  ) async {
    await account.authorizationClient.authorizeScopes(scopes);
  }

  Future<void> disconnect() async {
    final unavailable = unavailableReason;
    if (unavailable != null) throw OrbitAuthException(unavailable);
    await _ensureInitialized();
    await _googleSignIn.disconnect();
    _currentAccount = null;
  }

  Future<void> signOut() async {
    _currentAccount = null;
    if (unavailableReason != null) return;
    await _ensureInitialized();
    await _googleSignIn.signOut();
  }
}

abstract interface class OrbitAuthService {
  Stream<OrbitAuthUser?> get authStateChanges;
  GoogleSignInClient? get googleSignIn;
  String? get signInUnavailableReason;

  Future<OrbitAuthUser> signInWithGoogle();
  Future<void> signOut();
}

class FirebaseOrbitAuthService implements OrbitAuthService {
  FirebaseOrbitAuthService({
    FirebaseAuth? firebaseAuth,
    GoogleSignInClient? googleSignIn,
  })  : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
        googleSignIn = googleSignIn ?? GoogleSignInClient();

  final FirebaseAuth _firebaseAuth;

  @override
  final GoogleSignInClient googleSignIn;

  @override
  Stream<OrbitAuthUser?> get authStateChanges =>
      _firebaseAuth.authStateChanges().map(
        (user) => user == null ? null : OrbitAuthUser.fromFirebaseUser(user),
      );

  @override
  String? get signInUnavailableReason => googleSignIn.unavailableReason;

  @override
  Future<OrbitAuthUser> signInWithGoogle() async {
    final unavailable = signInUnavailableReason;
    if (unavailable != null) throw OrbitAuthException(unavailable);

    try {
      final googleUser = await googleSignIn.authenticate();
      final googleAuthentication = googleUser.authentication;
      final idToken = googleAuthentication.idToken;
      if (idToken == null || idToken.isEmpty) {
        debugPrint('Login: Google não retornou idToken (confira o OAuth).');
        throw const OrbitAuthException(
          'Não foi possível confirmar sua conta Google. Tente novamente.',
        );
      }

      final credential = GoogleAuthProvider.credential(idToken: idToken);
      final result = await _firebaseAuth.signInWithCredential(credential);
      final user = result.user;
      if (user == null) {
        debugPrint('Login: Firebase não retornou o usuário.');
        throw const OrbitAuthException(
          'Não foi possível carregar os dados da sua conta. Tente novamente.',
        );
      }
      return OrbitAuthUser.fromFirebaseUser(user);
    } on FirebaseAuthException catch (error) {
      debugPrint('Login: FirebaseAuthException ${error.code}: ${error.message}');
      throw OrbitAuthException(firebaseAuthErrorMessage(error.code));
    }
  }

  @override
  Future<void> signOut() async {
    await _firebaseAuth.signOut();
    await googleSignIn.signOut();
  }
}

class UnavailableOrbitAuthService implements OrbitAuthService {
  UnavailableOrbitAuthService({required this.googleSignIn});

  @override
  final GoogleSignInClient googleSignIn;

  @override
  Stream<OrbitAuthUser?> get authStateChanges => Stream<OrbitAuthUser?>.value(null);

  @override
  String? get signInUnavailableReason =>
      googleSignIn.unavailableReason ??
      'Firebase não configurado. Cadastre o app no Firebase, ative o provedor '
          'Google e inclua a configuração nativa correspondente.';

  @override
  Future<OrbitAuthUser> signInWithGoogle() async {
    throw OrbitAuthException(
      signInUnavailableReason ?? 'O login Google não está configurado.',
    );
  }

  @override
  Future<void> signOut() async {
    await googleSignIn.signOut();
  }
}

Future<OrbitAuthService> createOrbitAuthService() async {
  final googleSignIn = GoogleSignInClient();
  try {
    if (Firebase.apps.isEmpty) await Firebase.initializeApp();
    return FirebaseOrbitAuthService(googleSignIn: googleSignIn);
  } catch (_) {
    return UnavailableOrbitAuthService(googleSignIn: googleSignIn);
  }
}

/// Mensagem legível para um código de `FirebaseAuthException`.
///
/// Recebe só o código: a mensagem do SDK (em inglês, técnica) vai para o log
/// e nunca para a tela.
String firebaseAuthErrorMessage(String code) {
  switch (code) {
    case 'account-exists-with-different-credential':
      return 'Já existe uma conta com este e-mail usando outro método de acesso.';
    case 'network-request-failed':
      return 'Sem conexão com a internet. Verifique a rede e tente novamente.';
    case 'operation-not-allowed':
      // Provedor desligado no console: problema nosso, não da pessoa.
      return 'O login com Google está indisponível no momento. Tente mais tarde.';
    case 'user-disabled':
      return 'Esta conta foi desativada. Entre em contato com o suporte.';
    default:
      return 'Não foi possível entrar com Google. Tente novamente.';
  }
}

/// Mensagem legível para falhas do Google Sign-In.
///
/// Retorna `null` quando a pessoa cancelou o fluxo: cancelar não é um erro e
/// não deve gerar aviso. Nunca expõe o `toString()` técnico da exceção.
String? googleSignInErrorMessage(GoogleSignInException error) {
  switch (error.code) {
    case GoogleSignInExceptionCode.canceled:
      return null;
    case GoogleSignInExceptionCode.interrupted:
      return 'A autenticação foi interrompida. Tente novamente.';
    case GoogleSignInExceptionCode.clientConfigurationError:
    case GoogleSignInExceptionCode.providerConfigurationError:
      return 'O login Google não está configurado corretamente neste aparelho.';
    case GoogleSignInExceptionCode.uiUnavailable:
      return 'Não foi possível abrir a tela de login do Google.';
    case GoogleSignInExceptionCode.userMismatch:
      return 'A conta escolhida é diferente da conta conectada.';
    default:
      // A descrição do SDK é técnica e às vezes em inglês: só no log.
      debugPrint('Google Sign-In ${error.code.name}: ${error.description}');
      return 'Não foi possível concluir a autenticação Google. Tente novamente.';
  }
}
