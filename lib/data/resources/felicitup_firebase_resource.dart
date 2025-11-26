import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:either_dart/either.dart';
import 'package:felicitup_web_app/core/constants/app_constants.dart';
import 'package:felicitup_web_app/data/exceptions/api_exception.dart';
import 'package:felicitup_web_app/data/models/models.dart';
import 'package:felicitup_web_app/data/repositories/repositories.dart';

class FelicitupFirebaseResource implements FelicitupRepository {
  FelicitupFirebaseResource({required FirebaseFirestore firestore})
    : _firestore = firestore;

  final FirebaseFirestore _firestore;

  @override
  Future<Either<ApiException, FelicitupModel>> getFelicitupById(
    String felicitupId,
  ) async {
    try {
      final data = await _firestore
          .collection(AppConstants.feclitiupsCollection)
          .doc(felicitupId)
          .get();
      if (data.data() == null) {
        return Left(ApiException(1000, 'Felicitup not found'));
      }
      final felicitup = FelicitupModel.fromJson(data.data()!);
      return Right(felicitup);
    } on FirebaseException catch (e) {
      return Left(
        ApiException(int.parse(e.code), e.message ?? "Error de Firebase"),
      );
    } catch (e) {
      return Left(ApiException(1000, e.toString()));
    }
  }
}
