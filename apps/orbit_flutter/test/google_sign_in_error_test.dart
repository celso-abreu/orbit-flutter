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

  test('erro desconhecido usa a descrição quando existir', () {
    const error = GoogleSignInException(
      code: GoogleSignInExceptionCode.unknownError,
      description: 'Detalhe informado pelo SDK.',
    );
    expect(googleSignInErrorMessage(error), 'Detalhe informado pelo SDK.');
  });
}
