import 'package:flutter_app/auth_service.dart';
import 'package:flutter_app/core/network/learning_api.dart';
import 'package:flutter_app/features/music/data/music_repository.dart';
import 'package:flutter_app/features/music/domain/song.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuthService extends Mock implements AuthService {}

class _MockLearningApi extends Mock implements LearningApi {}

void main() {
  late _MockAuthService auth;
  late _MockLearningApi api;
  late BackendMusicRepository repository;

  setUp(() {
    auth = _MockAuthService();
    api = _MockLearningApi();
    repository = BackendMusicRepository(auth: auth, api: api);

    when(() => auth.getAuthenticatedUserId())
        .thenAnswer((_) async => 'spotify-user');
    when(() => auth.isAuthenticated).thenReturn(true);
    when(() => auth.isAuthenticating).thenReturn(false);
  });

  test('maps backend tracks into song domain results', () async {
    when(
      () => api.searchTracks(
        userId: any(named: 'userId'),
        query: any(named: 'query'),
        language: any(named: 'language'),
      ),
    ).thenAnswer(
      (_) async => <Object?>[
        <String, dynamic>{
          'name': 'Bésame Mucho',
          'artists': <String>['Consuelo Velázquez'],
          'album': 'Grandes Éxitos',
          'preview_url': 'https://example.com/preview.mp3',
        },
        <String, dynamic>{
          'name': 'Oye Cómo Va',
          'artists': <String>[],
          'album': 'Live',
        },
      ],
    );

    final songs = await repository.search('boleros', 'es');

    expect(songs, const <Song>[
      Song(
        name: 'Bésame Mucho',
        artists: <String>['Consuelo Velázquez'],
        album: 'Grandes Éxitos',
        previewUrl: 'https://example.com/preview.mp3',
      ),
      Song(name: 'Oye Cómo Va', artists: <String>[], album: 'Live'),
    ]);
    verify(
      () => api.searchTracks(
        userId: 'spotify-user',
        query: 'boleros',
        language: 'es',
      ),
    ).called(1);
  });

  test('skips malformed entries that are not JSON objects', () async {
    when(
      () => api.searchTracks(
        userId: any(named: 'userId'),
        query: any(named: 'query'),
        language: any(named: 'language'),
      ),
    ).thenAnswer(
      (_) async => <Object?>[
        <String, dynamic>{
          'name': 'La Bamba',
          'artists': <String>['Ritchie Valens'],
          'album': 'Singles',
        },
        42,
      ],
    );

    final songs = await repository.search('rock', 'en');

    expect(songs, hasLength(1));
    expect(songs.single.name, 'La Bamba');
  });

  test('throws a StateError without Spotify authentication', () async {
    when(() => auth.getAuthenticatedUserId()).thenAnswer((_) async => null);

    await expectLater(
      repository.search('boleros', 'es'),
      throwsA(isA<StateError>()),
    );
    verifyNever(
      () => api.searchTracks(
        userId: any(named: 'userId'),
        query: any(named: 'query'),
        language: any(named: 'language'),
      ),
    );
  });

  test('delegates authentication state to the auth service', () {
    expect(repository.isAuthenticated, isTrue);
    expect(repository.isAuthenticating, isFalse);

    when(() => auth.isAuthenticated).thenReturn(false);
    when(() => auth.isAuthenticating).thenReturn(true);

    expect(repository.isAuthenticated, isFalse);
    expect(repository.isAuthenticating, isTrue);
  });

  test('delegates login and logout to the auth service', () async {
    when(() => auth.login()).thenAnswer((_) async => true);
    when(() => auth.logout()).thenAnswer((_) async {});

    await repository.login();
    await repository.logout();

    verify(() => auth.login()).called(1);
    verify(() => auth.logout()).called(1);
  });
}
