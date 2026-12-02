import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/history/data/datasources/history_local_data_source.dart';
import '../../features/history/data/repositories/history_repository_impl.dart';
import '../../features/history/domain/repositories/history_repository.dart';
import '../../features/history/domain/usecases/history_usecases.dart';
import '../../features/history/presentation/cubit/history_cubit.dart';
import '../../features/summarize/data/repositories/summarize_repository_impl.dart';
import '../../features/summarize/domain/repositories/summarize_repository.dart';
import '../../features/summarize/domain/usecases/summarize_usecases.dart';
import '../../features/summarize/presentation/cubit/summarize_cubit.dart';
import '../accessibility/accessibility_cubit.dart';
import '../localization/cubit/locale_cubit.dart';
import '../services/file_text_service.dart';
import '../services/image_picker_service.dart';
import '../services/local_storage_service.dart';
import '../services/ocr/text_recognition_factory.dart';
import '../services/ocr/text_recognition_service.dart';
import '../services/share_service.dart';
import '../services/summary_export_service.dart';
import '../services/text_to_speech_service.dart';
import '../theme/cubit/theme_cubit.dart';

final getIt = GetIt.instance;

Future<void> setupServiceLocator() async {
  final preferences = await SharedPreferences.getInstance();
  getIt
    ..registerLazySingleton<LocalStorageService>(
      () => LocalStorageServiceImpl(preferences),
    )
    ..registerLazySingleton<FileTextService>(FileTextServiceImpl.new)
    ..registerLazySingleton<SummaryExportService>(SummaryExportServiceImpl.new)
    ..registerLazySingleton<TextToSpeechService>(TextToSpeechServiceImpl.new)
    ..registerLazySingleton<ShareService>(ShareServiceImpl.new)
    ..registerLazySingleton<ExportSummaryTextUseCase>(
      () => ExportSummaryTextUseCase(getIt<SummaryExportService>()),
    )
    ..registerLazySingleton<ImagePickerService>(ImagePickerServiceImpl.new)
    ..registerLazySingleton<TextRecognitionService>(
      createTextRecognitionService,
    )
    ..registerLazySingleton<HistoryLocalDataSource>(
      () => HistoryLocalDataSourceImpl(getIt<LocalStorageService>()),
    )
    ..registerLazySingleton<HistoryRepository>(
      () => HistoryRepositoryImpl(getIt<HistoryLocalDataSource>()),
    )
    ..registerLazySingleton<SaveSummaryUseCase>(
      () => SaveSummaryUseCase(getIt<HistoryRepository>()),
    )
    ..registerLazySingleton<GetHistoryUseCase>(
      () => GetHistoryUseCase(getIt<HistoryRepository>()),
    )
    ..registerLazySingleton<GetLatestSummaryUseCase>(
      () => GetLatestSummaryUseCase(getIt<HistoryRepository>()),
    )
    ..registerLazySingleton<DeleteSummaryUseCase>(
      () => DeleteSummaryUseCase(getIt<HistoryRepository>()),
    )
    ..registerLazySingleton<ClearHistoryUseCase>(
      () => ClearHistoryUseCase(getIt<HistoryRepository>()),
    )
    ..registerLazySingleton<SummarizeRepository>(
      () => SummarizeRepositoryImpl(
        fileTextService: getIt<FileTextService>(),
        recognitionService: getIt<TextRecognitionService>(),
      ),
    )
    ..registerLazySingleton<SummarizeTextUseCase>(
      () => SummarizeTextUseCase(getIt<SummarizeRepository>()),
    )
    ..registerLazySingleton<ExtractTextFromFileUseCase>(
      () => ExtractTextFromFileUseCase(getIt<SummarizeRepository>()),
    )
    ..registerLazySingleton<PickImageUseCase>(
      () => PickImageUseCase(getIt<ImagePickerService>()),
    )
    ..registerLazySingleton<ExtractTextFromImageUseCase>(
      () => ExtractTextFromImageUseCase(getIt<SummarizeRepository>()),
    )
    ..registerLazySingleton<ExtractOcrFromScannedPdfUseCase>(
      () => ExtractOcrFromScannedPdfUseCase(getIt<SummarizeRepository>()),
    )
    ..registerFactory<ThemeCubit>(
      () => ThemeCubit(getIt<LocalStorageService>()),
    )
    ..registerFactory<AccessibilityCubit>(
      () => AccessibilityCubit(getIt<LocalStorageService>()),
    )
    ..registerFactory<LocaleCubit>(
      () => LocaleCubit(getIt<LocalStorageService>()),
    )
    ..registerFactory<SummarizeCubit>(
      () => SummarizeCubit(
        summarizeUseCase: getIt<SummarizeTextUseCase>(),
        extractFromFileUseCase: getIt<ExtractTextFromFileUseCase>(),
        extractFromImageUseCase: getIt<ExtractTextFromImageUseCase>(),
        pickImageUseCase: getIt<PickImageUseCase>(),
        ocrScannedPdfUseCase: getIt<ExtractOcrFromScannedPdfUseCase>(),
        saveSummaryUseCase: getIt<SaveSummaryUseCase>(),
        getLatestSummaryUseCase: getIt<GetLatestSummaryUseCase>(),
        exportSummaryTextUseCase: getIt<ExportSummaryTextUseCase>(),
        speechService: getIt<TextToSpeechService>(),
        shareService: getIt<ShareService>(),
      ),
    )
    ..registerFactory<HistoryCubit>(
      () => HistoryCubit(
        getHistoryUseCase: getIt<GetHistoryUseCase>(),
        deleteSummaryUseCase: getIt<DeleteSummaryUseCase>(),
        clearHistoryUseCase: getIt<ClearHistoryUseCase>(),
        saveSummaryUseCase: getIt<SaveSummaryUseCase>(),
      ),
    );
}
