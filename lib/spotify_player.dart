import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'core/di/injection.dart';
import 'core/logging/app_logger.dart';
import 'core/network/learning_api.dart';
import 'core/widgets/glass_app_bar.dart';
import 'features/flashcards/data/flashcard_repository.dart';

class SpotifyPlayerScreen extends StatefulWidget {
  final String songName;
  final String artistName;
  final String albumName;
  final String spotifyUrl;
  final String? previewUrl;
  final String selectedLanguage;
  final String targetLanguage;

  const SpotifyPlayerScreen({
    super.key,
    required this.songName,
    required this.artistName,
    required this.albumName,
    required this.spotifyUrl,
    this.selectedLanguage = 'en',
    this.targetLanguage = 'en',
    this.previewUrl,
  });

  @override
  SpotifyPlayerScreenState createState() => SpotifyPlayerScreenState();
}

class SpotifyPlayerScreenState extends State<SpotifyPlayerScreen> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  List<List<String>> lyricsLines = [];
  final ValueNotifier<String> _translatedCaptionNotifier =
      ValueNotifier<String>('');
  int _currentPage = 0;
  final int _linesPerPage = 3;
  String _selectedWord = '';
  bool _lyricsLoading = true;
  late final LearningApi _api = locator.get<LearningApi>();
  final _logger = AppLogger.feature('music_player');
  late final FlashcardRepository _flashcards =
      locator.get<FlashcardRepository>();

  @override
  void initState() {
    super.initState();
    fetchLyrics();
    if (widget.previewUrl != null) {
      _playPreviewAudio();
    }
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> fetchLyrics() async {
    try {
      final data = await _api.lyrics(
        artist: widget.artistName,
        song: widget.songName,
        language: widget.selectedLanguage,
      );
      if (data is Map<String, dynamic>) {
        if (data['lyrics'] != null) {
          setState(() {
            final processed = processLyrics(data['lyrics'] as List<dynamic>);
            lyricsLines = processed.$1; // lines
            _lyricsLoading = false;
          });
        } else {
          setState(() {
            _lyricsLoading = false;
          });
          showErrorSnackBar("Lyrics not found.");
        }
      } else {
        setState(() {
          _lyricsLoading = false;
        });
        showErrorSnackBar("Failed to load lyrics.");
      }
    } catch (error, stackTrace) {
      _logger.warning('Could not load lyrics.', error, stackTrace);
      setState(() {
        _lyricsLoading = false;
      });
      showErrorSnackBar("An error occurred while fetching lyrics.");
    }
  }

  (List<List<String>>, List<String>) processLyrics(List<dynamic> lyrics) {
    final List<List<String>> lines = [];
    final List<String> allWords = [];

    for (var line in lyrics) {
      if (line is List<dynamic>) {
        final words = line.whereType<String>().toList();
        if (words.isNotEmpty) {
          lines.add(words);
          allWords.addAll(words);
        }
      }
    }

    return (lines, allWords);
  }

  Future<void> _translateWord(String word) async {
    try {
      _translatedCaptionNotifier.value = await _api.translate(
        word: word,
        sourceLanguage: widget.selectedLanguage,
        targetLanguage: widget.targetLanguage,
      );
    } catch (error, stackTrace) {
      _logger.warning(
          'Could not translate the selected word.', error, stackTrace);
      _translatedCaptionNotifier.value = "Translation failed.";
    }
  }

  Future<void> _addToFlashcards(String caption, String translation) async {
    try {
      await _flashcards.add(
        caption: caption,
        translation: translation,
        sourceLanguage: widget.selectedLanguage,
        targetLanguage: widget.targetLanguage,
      );

      _logger.info('Flashcard added from music.');
      showSuccessSnackBar("Added to Flashcards!");
    } catch (error, stackTrace) {
      _logger.warning('Could not add flashcard from music.', error, stackTrace);
      showErrorSnackBar("Error occurred while saving.");
    }
  }

  Future<void> _playPreviewAudio() async {
    if (widget.previewUrl != null) {
      try {
        await _audioPlayer.play(UrlSource(widget.previewUrl!));
      } catch (error, stackTrace) {
        _logger.warning('Could not play the audio preview.', error, stackTrace);
        showErrorSnackBar("Failed to play audio preview.");
      }
    }
  }

  Future<void> _launchUrl(String url) async {
    if (!await launchUrl(Uri.parse(url))) {
      showErrorSnackBar("Could not launch URL.");
    }
  }

  void showErrorSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }

  void showSuccessSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }

  void _goToNextPage() {
    if ((_currentPage + 1) * _linesPerPage < lyricsLines.length) {
      setState(() {
        _currentPage++;
      });
    }
  }

  void _goToPreviousPage() {
    if (_currentPage > 0) {
      setState(() {
        _currentPage--;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final double screenHeight = MediaQuery.of(context).size.height;

    final startIndex = _currentPage * _linesPerPage;
    final endIndex = startIndex + _linesPerPage;
    final paginatedLyrics = lyricsLines.isEmpty
        ? []
        : lyricsLines.sublist(
            startIndex, endIndex.clamp(0, lyricsLines.length));

    return Scaffold(
      appBar: GlassAppBar(
        title: Text(widget.songName),
      ),
      body: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Song: ${widget.songName}",
                style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 8),
            Text("Artist: ${widget.artistName}",
                style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 8),
            Text("Album: ${widget.albumName}",
                style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () => _launchUrl(widget.spotifyUrl),
              icon: const Icon(Icons.open_in_browser),
              label: const Text("Open in Spotify"),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: screenHeight / 3,
              child: _lyricsLoading
                  ? const Center(child: CircularProgressIndicator())
                  : lyricsLines.isEmpty
                      ? const Center(child: Text("No lyrics available"))
                      : SingleChildScrollView(
                          child: Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            alignment: WrapAlignment.start,
                            children: paginatedLyrics.expand<Widget>((line) {
                              return line.map<Widget>((word) {
                                return GestureDetector(
                                  onTap: () async {
                                    _selectedWord = word;
                                    await _translateWord(word);
                                  },
                                  child: Chip(
                                    label: Text(
                                      word,
                                      style:
                                          const TextStyle(color: Colors.white),
                                    ),
                                    backgroundColor: Colors.blue[500],
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                );
                              }).toList();
                            }).toList(),
                          ),
                        ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ElevatedButton(
                  onPressed: _goToPreviousPage,
                  child: const Text("Previous"),
                ),
                ElevatedButton(
                  onPressed: _goToNextPage,
                  child: const Text("Next"),
                ),
              ],
            ),
            ValueListenableBuilder<String>(
              valueListenable: _translatedCaptionNotifier,
              builder: (context, translation, _) {
                return Container(
                  padding: const EdgeInsets.all(16),
                  color: Colors.blue[50],
                  alignment: Alignment.topCenter,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        translation.isEmpty
                            ? 'Tap a word to translate'
                            : 'Translation: $translation',
                        style: const TextStyle(fontSize: 16),
                      ),
                      if (translation.isNotEmpty)
                        ElevatedButton(
                          onPressed: () =>
                              _addToFlashcards(_selectedWord, translation),
                          child: const Text('Add to Flashcards'),
                        ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
