import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:flutter_application_1/pages/settings_page.dart';
import 'package:flutter_application_1/models/playlist_provider.dart';
import 'package:flutter_application_1/models/song.dart';
import 'package:flutter_application_1/pages/song_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<StatefulWidget> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // get playlist provider
  late final PlaylistProvider playlistProvider;

  int _selectedIndex = 0;

  final List<String> _titles = const [
    'P L A Y L I S T',
    'N O W  P L A Y I N G',
    'S E T T I N G S',
  ];

  @override
  void initState() {
    super.initState();
    playlistProvider = Provider.of<PlaylistProvider>(context, listen: false);
  }

  void _navigateBottomBar(int index) {
    setState(() => _selectedIndex = index);
  }

  // go to a song
  void goToSong(int songIndex) {
    //update current song index
    playlistProvider.currentSongIndex = songIndex;

    //switch to the Now Playing tab
    _navigateBottomBar(1);
  }

  Widget _playlistTab() {
    return Consumer<PlaylistProvider>(
      builder: (context, value, child) {
        //get the playlist
        final List<Song> playlist = value.playlist;

        //return list view UI
        return ListView.builder(
          itemCount: playlist.length,
          itemBuilder: (context, index) {
            //get individual song
            final Song song = playlist[index];

            //return list tile UI
            return ListTile(
              title: Text(song.songName),
              subtitle: Text(song.artistName),
              leading: Image.asset(song.albumArtImagePath),
              onTap: () => goToSong(index),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.secondary,
      appBar: AppBar(title: Text(_titles[_selectedIndex])),
      body: IndexedStack(
        index: _selectedIndex,
        children: [_playlistTab(), const SongPage(), const SettingsPage()],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _navigateBottomBar,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.playlist_add),
            label: 'Playlist',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.music_note),
            label: 'Now Playing',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
