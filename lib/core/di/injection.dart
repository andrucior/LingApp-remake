import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';

import '../../auth_service.dart';
import '../../features/flashcards/data/flashcard_repository.dart';
import '../../features/flashcards/presentation/flashcard_bloc.dart';
import '../../features/lesson/data/lesson_repository.dart';
import '../../features/lesson/presentation/lesson_cubit.dart';
import '../../features/llm/data/chat_engine.dart';
import '../../features/llm/data/local_model_provider.dart';
import '../../features/llm/data/model_repository.dart';
import '../../features/llm/data/native_chat_engine.dart';
import '../../features/llm/data/provider_factory.dart';
import '../../features/llm/presentation/chat_cubit.dart';
import '../../features/music/data/music_repository.dart';
import '../../features/music/presentation/music_search_bloc.dart';
import '../../features/video/data/video_repository.dart';
import '../../features/video/presentation/video_search_bloc.dart';
import '../network/api_client.dart';
import '../network/learning_api.dart';

final locator = GetIt.instance;

Future<void> configureDependencies() async {
  locator
    ..registerLazySingleton<ApiClient>(() => ApiClient())
    ..registerLazySingleton<Dio>(() => locator.get<ApiClient>().dio)
    ..registerLazySingleton<LearningApi>(
      () => locator.get<ApiClient>().learningApi,
    )
    ..registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance)
    ..registerLazySingleton<FirebaseFirestore>(() => FirebaseFirestore.instance)
    ..registerLazySingleton<AuthService>(() => AuthService())
    ..registerLazySingleton<FlashcardRepository>(
      () => FirestoreFlashcardRepository(
        auth: locator.get<FirebaseAuth>(),
        firestore: locator.get<FirebaseFirestore>(),
      ),
    )
    ..registerLazySingleton<MusicRepository>(
      () => BackendMusicRepository(
        auth: locator.get<AuthService>(),
        api: locator.get<LearningApi>(),
      ),
    )
    ..registerLazySingleton<VideoRepository>(
      () => BackendVideoRepository(api: locator.get<LearningApi>()),
    )
    ..registerLazySingleton<LessonRepository>(
      () => const SampleLessonRepository(),
    )
    ..registerLazySingleton<ModelRepository>(
      () => DioModelRepository(locator.get<Dio>()),
    )
    ..registerLazySingleton<ChatEngine>(() => NativeChatEngine())
    ..registerLazySingleton<LocalModelProvider>(
      () => LocalModelProvider(
        engine: locator.get<ChatEngine>(),
        repository: locator.get<ModelRepository>(),
      ),
    )
    ..registerLazySingleton<ProviderFactory>(
      () => ProviderFactory(localProvider: locator.get<LocalModelProvider>()),
    )
    ..registerFactory<FlashcardBloc>(
      () => FlashcardBloc(locator.get<FlashcardRepository>()),
    )
    ..registerFactory<MusicSearchBloc>(
      () => MusicSearchBloc(locator.get<MusicRepository>()),
    )
    ..registerFactory<VideoSearchBloc>(
      () => VideoSearchBloc(locator.get<VideoRepository>()),
    )
    ..registerFactory<LessonCubit>(
      () => LessonCubit(repository: locator.get<LessonRepository>()),
    )
    ..registerLazySingleton<ChatCubit>(
      () => ChatCubit(
        providerFactory: locator.get<ProviderFactory>(),
        repository: locator.get<ModelRepository>(),
      ),
    );
}
