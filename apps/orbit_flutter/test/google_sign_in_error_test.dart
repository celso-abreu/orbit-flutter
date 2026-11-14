import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:orbit_flutter/services/orbit_auth_service.dart';

void main() {
  test('cancelar o login Google não gera mensagem de erro', () {
    const error = GoogleSignInException(code: GoogleSignInExceptionCode.canceled);
    expect(googleSignInErrorMessage(error), isNull);
  });

  test('erros conhecidos viram mensagens legíveis, sem toString técnico', () {
    const error = GoogleSignInException(
      code: GoogleSignInExceptionCode.interrupted,
      description: 'raw platform detail',
    );
    final message = googleSignInErrorMessage(error);
    expect(message, isNotNull);
    expect(message, isNot(contains('GoogleSignInException')));
    expect(message, isNot(contains('raw platform detail')));
  });

  test('erro desconhecido não mostra a descrição técnica do SDK', () {
    const error = GoogleSignInException(
      code: GoogleSignInExceptionCode.unknownError,
      description: 'Detalhe informado pelo SDK.',
    );
    final message = googleSignInErrorMessage(error);
    expect(message, isNotNull);
    expect(message, isNot(contains('Detalhe informado pelo SDK.')));
    expect(message, contains('Tente novamente'));
  });

  test('erros do Firebase viram frases simples, sem pedir configuração', () {
    for (final code in [
      'operation-not-allowed',
      'internal-error',
      'invalid-credential',
      'qualquer-codigo-novo',
    ]) {
      final message = firebaseAuthErrorMessage(code);
      expect(message, isNot(contains('Firebase')), reason: code);
      expect(message, isNot(contains(code)), reason: code);
    }
    expect(
      firebaseAuthErrorMessage('network-request-failed'),
      contains('internet'),
    );
  });
}
