import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_app/features/flashcards/data/flashcard_repository.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import 'core/di/injection.dart';
import 'core/logging/app_logger.dart';
import 'core/network/learning_api.dart';
import 'core/widgets/glass_app_bar.dart';

class VideoPlayerScreen extends StatefulWidget {
  final String videoId;
  final String selectedLanguage;
  final String targetLanguage;
  const VideoPlayerScreen(
      {super.key,
      required this.videoId,
      required this.selectedLanguage,
      this.targetLanguage = 'en'});

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  late YoutubePlayerController _controller;
  late Timer _timer;
  List<Caption> _captions = [];
  final ValueNotifier<String> _currentCaptionNotifier = ValueNotifier('');
  final ValueNotifier<String> _translatedCaptionNotifier = ValueNotifier('');
  String _selectedWord = '';
  late final LearningApi _api = locator.get<LearningApi>();
  final _logger = AppLogger.feature('video_player');
  late final FlashcardRepository _flashcards =
      locator.get<FlashcardRepository>();

  @override
  void initState() {
    super.initState();
    _controller = YoutubePlayerController.fromVideoId(
      videoId: widget.videoId,
      autoPlay: true,
      params: const YoutubePlayerParams(
        mute: false,
        showControls: true,
        showFullscreenButton: true,
        enableCaption: false,
      ),
    );
    _fetchCaptions();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _syncCaptions());
  }

  @override
  void dispose() {
    _controller.close();
    _timer.cancel();
    _currentCaptionNotifier.dispose();
    _translatedCaptionNotifier.dispose();
    super.dispose();
  }

  Future<void> _fetchCaptions() async {
    setState(() {
      _captions = [];
    });

    try {
      final jsonData = await _api.captions(
        videoId: widget.videoId,
        language: widget.selectedLanguage,
      );
      final captionsData = jsonData is Map<String, dynamic>
          ? jsonData['snippets'] as List<dynamic>
          : jsonData as List<dynamic>;

      setState(() {
        _captions = captionsData.map<Caption>((caption) {
          final data = caption as Map<String, dynamic>;
          return Caption(
            text: data['text'] as String? ?? '',
            offset: Duration(
                milliseconds: (((data['start'] as num?) ?? 0) * 1000).toInt()),
            duration: Duration(
                milliseconds:
                    (((data['duration'] as num?) ?? 0) * 1000).toInt()),
          );
        }).toList();

        if (_captions.isNotEmpty) {
          _currentCaptionNotifier.value = _captions[0].text;
        }
      });
    } catch (error, stackTrace) {
      _logger.warning('Could not load video captions.', error, stackTrace);
      setState(() {
        _captions = [];
      });
    }
  }

  Future<void> _syncCaptions() async {
    if (_captions.isEmpty) return;

    try {
      final currentTimeMillis = (await _controller.currentTime * 1000).toInt();
      final currentTime = Duration(milliseconds: currentTimeMillis);
      final caption = _captions.firstWhere(
        (c) => c.offset <= currentTime && c.offset + c.duration > currentTime,
        orElse: () =>
            Caption(text: '', offset: Duration.zero, duration: Duration.zero),
      );

      if (caption.text != _currentCaptionNotifier.value) {
        _currentCaptionNotifier.value = caption.text;
      }
    } catch (error, stackTrace) {
      _logger.warning('Could not synchronize captions.', error, stackTrace);
    }
  }

  Future<void> _translateWord(String word) async {
    try {
      _translatedCaptionNotifier.value = await _api.translate(
          word: word,
          sourceLanguage: widget.selectedLanguage,
          targetLanguage: widget.targetLanguage);
      return;
    } catch (error, stackTrace) {
      _logger.warning(
          'Could not translate the selected word.', error, stackTrace);
    }
    _translatedCaptionNotifier.value = "Translation failed";
  }

  Future<void> _addToFlashcards(String caption, String translation) async {
    try {
      await _flashcards.add(
        caption: caption,
        translation: translation,
        sourceLanguage: widget.selectedLanguage,
        targetLanguage: widget.targetLanguage,
      );
      _logger.info('Flashcard added from video.');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Added to Flashcards!')),
        );
      }
    } catch (error, stackTrace) {
      _logger.warning('Could not add flashcard from video.', error, stackTrace);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error occurred while saving')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;

    return YoutubePlayerScaffold(
      controller: _controller,
      builder: (context, player) => Scaffold(
        appBar: const GlassAppBar(
          title: Text('YouTube Caption Sync'),
        ),
        body: Column(
          children: [
            SizedBox(
              height: screenWidth < 600 ? screenHeight / 3 : screenHeight / 2,
              width: screenWidth,
              child: player, // YouTube player widget
            ),
            const SizedBox(height: 4), // Reduced height for spacing
            SingleChildScrollView(
              child: ValueListenableBuilder<String>(
                valueListenable: _currentCaptionNotifier,
                builder: (context, caption, _) {
                  // Clean up the caption text
                  caption = caption
                      .replaceAll(RegExp(r'[^\w\sÀ-ÿ]'),
                          '') // Remove unwanted punctuation
                      .split(RegExp(r'[ \n]')) // Split by space or newline
                      .where((word) => word.isNotEmpty) // Remove empty words
                      .join(' ');

                  return Padding(
                    padding: const EdgeInsets.all(2.0),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      alignment: WrapAlignment.center,
                      children: caption
                          .split(' ')
                          .map(
                            (word) => GestureDetector(
                              onTap: () {
                                _selectedWord = word;
                                _translateWord(_selectedWord);
                              },
                              child: Chip(
                                label: Text(
                                  word,
                                  style: const TextStyle(
                                    color: Colors.white,
                                  ),
                                ),
                                backgroundColor: Colors.blue[500],
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                side: BorderSide.none,
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 50),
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

class Caption {
  final String text;
  final Duration offset;
  final Duration duration;

  Caption({required this.text, required this.offset, required this.duration});
}
