import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:flutter_application_1/components/neu_box.dart';
import 'package:flutter_application_1/models/playlist_provider.dart';

class SongPage extends StatelessWidget {
  const SongPage({super.key});

  // convert duration to m:ss
  String formatTime(Duration d) {
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return "${d.inMinutes}:$seconds";
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<PlaylistProvider>(
      builder: (context, value, child) {
        // get playlist and current song
        final playlist = value.playlist;
        final currentSong = playlist[value.currentSongIndex ?? 0];

        final double maxSeconds = value.totalDuration.inSeconds > 0
            ? value.totalDuration.inSeconds.toDouble()
            : 1;
        final double currentSeconds = value.currentDuration.inSeconds
            .toDouble()
            .clamp(0, maxSeconds);

        return SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
            child: Column(
              children: [
                // album artwork, song name, artist name, heart
                NeuBox(
                  child: Column(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.asset(currentSong.albumArtImagePath),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(15),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  currentSong.songName,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 20,
                                  ),
                                ),
                                Text(currentSong.artistName),
                              ],
                            ),
                            const Icon(Icons.favorite, color: Colors.red),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 25),

                // start time, shuffle, repeat, end time
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(formatTime(value.currentDuration)),
                    const Icon(Icons.shuffle),
                    const Icon(Icons.repeat),
                    Text(formatTime(value.totalDuration)),
                  ],
                ),

                // progress slider
                Semantics(
                  label: "Song progress",
                  child: SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      thumbShape: const RoundSliderThumbShape(
                        enabledThumbRadius: 0,
                      ),
                    ),
                    child: Slider(
                      min: 0,
                      max: maxSeconds,
                      value: currentSeconds,
                      activeColor: Colors.green,
                      onChanged: (double double) {},
                      onChangeEnd: (double double) {
                        value.seek(Duration(seconds: double.toInt()));
                      },
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                // playback controls
                Row(
                  children: [
                    // skip previous
                    Expanded(
                      child: Semantics(
                        label: "Previous song",
                        button: true,
                        child: GestureDetector(
                          onTap: value.playPreviousSong,
                          child: const NeuBox(child: Icon(Icons.skip_previous)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 20),

                    // play pause
                    Expanded(
                      flex: 2,
                      child: Semantics(
                        label: value.isPlaying ? "Pause" : "Play",
                        button: true,
                        child: GestureDetector(
                          onTap: value.pauseOrResume,
                          child: NeuBox(
                            child: Icon(
                              value.isPlaying ? Icons.pause : Icons.play_arrow,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 20),

                    // skip forward
                    Expanded(
                      child: Semantics(
                        label: "Next song",
                        button: true,
                        child: GestureDetector(
                          onTap: value.playNextSong,
                          child: const NeuBox(child: Icon(Icons.skip_next)),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
