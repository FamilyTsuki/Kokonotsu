import 'package:cryptography/cryptography.dart';

final fastPasswordAlgorithm = Argon2id(
  parallelism: 1,
  memory: 64,
  iterations: 1,
  hashLength: 32,
);
