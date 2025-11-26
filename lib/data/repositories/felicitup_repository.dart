import 'package:either_dart/either.dart';
import 'package:felicitup_web_app/data/exceptions/api_exception.dart';
import 'package:felicitup_web_app/data/models/models.dart';

abstract class FelicitupRepository {
  Future<Either<ApiException, FelicitupModel>> getFelicitupById(
    String felicitupId,
  );
}
