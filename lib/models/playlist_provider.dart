import 'package:material_ui/material_ui.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_application_1/models/song.dart';

class PlaylistProvider extends ChangeNotifier {
  // playlist of songs
  final List<Song> _playlist = [
    //song 1
    Song(
      songName: "By Your Side",
      artistName: "Sade",
      albumArtImagePath: "assets/images/sade.jpg",
      audioPath: "audio/by_your_side.mp3",
    ),

    //song 2
    Song(
      songName: "More Than Words",
      artistName: "Extreme",
      albumArtImagePath: "assets/images/extreme.jpg",
      audioPath: "audio/more_than_words.mp3",
    ),

    //song 3
    Song(
      songName: "Rain",
      artistName: "Patty Griffin",
      albumArtImagePath: "assets/images/pat_g.jpg",
      audioPath: "audio/Rain.mp3",
    ),
  ];

  //current song playing index
  int? _currentSongIndex = 0;

  // audio player and durations
  final AudioPlayer _audioPlayer = AudioPlayer();
  Duration _currentDuration = Duration.zero;
  Duration _totalDuration = Duration.zero;
  bool _isPlaying = false;

  // constructor
  PlaylistProvider() {
    listenToDuration();
  }

  /*

  Playback controls

  */

  void play() async {
    final String path = _playlist[_currentSongIndex!].audioPath;
    await _audioPlayer.stop();
    await _audioPlayer.play(AssetSource(path));
    _isPlaying = true;
    notifyListeners();
  }

  void pause() async {
    await _audioPlayer.pause();
    _isPlaying = false;
    notifyListeners();
  }

  void resume() async {
    await _audioPlayer.resume();
    _isPlaying = true;
    notifyListeners();
  }

  void pauseOrResume() {
    _isPlaying ? pause() : resume();
  }

  void seek(Duration position) async {
    await _audioPlayer.seek(position);
  }

  void playNextSong() {
    if (_currentSongIndex != null) {
      if (_currentSongIndex! < _playlist.length - 1) {
        currentSongIndex = _currentSongIndex! + 1;
      } else {
        currentSongIndex = 0; // loop
      }
    }
  }

  void playPreviousSong() {
    if (_currentDuration.inSeconds > 2) {
      seek(Duration.zero); // restart song
    } else {
      if (_currentSongIndex! > 0) {
        currentSongIndex = _currentSongIndex! - 1;
      } else {
        currentSongIndex = _playlist.length - 1;
      }
    }
  }

  void listenToDuration() {
    _audioPlayer.onDurationChanged.listen((d) {
      _totalDuration = d;
      notifyListeners();
    });
    _audioPlayer.onPositionChanged.listen((p) {
      _currentDuration = p;
      notifyListeners();
    });
    _audioPlayer.onPlayerComplete.listen((event) => playNextSong());
  }

  /*

  Getters

  */

  List<Song> get playlist => _playlist;
  int? get currentSongIndex => _currentSongIndex;
  bool get isPlaying => _isPlaying;
  Duration get currentDuration => _currentDuration;
  Duration get totalDuration => _totalDuration;

  /*

  Setters

  */

  set currentSongIndex(int? newIndex) {
    //update current song index
    _currentSongIndex = newIndex;

    // play the song at the new index
    if (newIndex != null) {
      play();
    }

    //update UI
    notifyListeners();
  }
}
