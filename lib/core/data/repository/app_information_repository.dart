import 'package:calc/core/architecture/data/repository/base_repository.dart';
import 'package:calc/core/architecture/domain/entity/failure.dart';
import 'package:calc/core/architecture/domain/entity/request_operation.dart';
import 'package:calc/core/domain/entities/app_information/version_and_build_number_couple.dart';
import 'package:calc/core/domain/repository/i_app_information_repository.dart';
import 'package:calc/core/domain/service/app_information_service.dart';

/// {@template app_information_repository.dart}
/// Repository to handle app specific information.
/// {@endtemplate}
class AppInformationRepository extends BaseRepository
    implements IAppInformationRepository {
  final IAppInformationService _appInformationService;

  /// {@macro app_information_repository.dart}
  AppInformationRepository({
    required IAppInformationService appInformationService,
    required super.logWriter,
  }) : _appInformationService = appInformationService;

  @override
  RequestOperation<VersionAndBuildNumberCouple, Failure>
  getVersionAndBuildNumber() =>
      makeCall(_appInformationService.getVersionAndBuildNumber);
}
