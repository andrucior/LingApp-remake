import '../../../auth_service.dart';
import '../../../core/network/learning_api.dart';
import '../domain/song.dart';
import 'song_dto.dart';

abstract interface class MusicRepository {
  Future<List<Song>> search(String query, String language);
  Future<void> login();
  Future<void> logout();
  bool get isAuthenticated;
  bool get isAuthenticating;
}

class BackendMusicRepository implements MusicRepository {
  BackendMusicRepository({required this._auth, required this._api});

  final AuthService _auth;
  final LearningApi _api;
  @override
  bool get isAuthenticated => _auth.isAuthenticated;
  @override
  bool get isAuthenticating => _auth.isAuthenticating;
  @override
  Future<void> login() async => await _auth.login();

  @override
  Future<void> logout() => _auth.logout();
  @override
  Future<List<Song>> search(String query, String language) async {
    final userId = await _auth.getAuthenticatedUserId();
    if (userId == null) throw StateError('Spotify authentication is required.');
    final result = await _api.searchTracks(
      userId: userId,
      query: query,
      language: language,
    ) as List<Object?>;
    return result
        .whereType<Map<String, dynamic>>()
        .map(SongDto.fromJson)
        .map(
          (dto) => Song(
            name: dto.name,
            artists: dto.artists,
            album: dto.album,
            previewUrl: dto.previewUrl,
          ),
        )
        .toList(growable: false);
  }
}
