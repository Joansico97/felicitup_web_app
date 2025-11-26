import 'package:envied/envied.dart';

import '../constants/constants.dart';

part 'env.g.dart';

@Envied(path: '.env')
abstract class Env {
  @EnviedField(varName: EnvConstants.firebaseEnv, obfuscate: true)
  static final String firebaseEnv = _Env.firebaseEnv;
}
