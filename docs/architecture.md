# Architecture: Flutter Music Player (Web)

## 1. Overview

The app is a single-page Flutter web app. One main screen, `HomePage`, holds a fixed bottom navigation bar and shows one of three tabs. Two `ChangeNotifier` classes, shared with the `provider` package, hold the data. One holds the playlist and the audio player, and the other holds the theme. Widgets listen to these providers and rebuild when they change.

## 2. Tech stack

| Part | Choice | Why |
|------|--------|-----|
| UI framework | Flutter (web) | Required by the assessment |
| UI widgets | `material_ui`, `cupertino_ui` | Scaffold, AppBar, BottomNavigationBar, Slider, and the Cupertino switch |
| State management | `provider` | A simple way to share state between tabs |
| Audio | `audioplayers` | Plays local mp3 files and works on the web |
| Data | Local assets and in-memory lists | No backend is needed |
| Testing | Python, Playwright, pytest, pytest-html, Pillow | Browser automation, test runner, HTML report, and pixel checks |

## 3. Folder structure

```
flutter_application_1/
├── lib/
│   ├── main.dart                  # starts the app, sets up providers and theme
│   ├── components/
│   │   └── neu_box.dart           # reusable neumorphic box widget
│   ├── models/
│   │   ├── song.dart              # Song data class
│   │   └── playlist_provider.dart # playlist, current song, audio player
│   ├── pages/
│   │   ├── home_page.dart         # bottom navigation, Playlist tab, and tab switching
│   │   ├── song_page.dart         # Now Playing tab
│   │   └── settings_page.dart     # Settings tab
│   └── themes/
│       ├── light_mode.dart
│       ├── dark_mode.dart
│       └── theme_provider.dart
├── assets/
│   ├── audio/                     # mp3 files
│   └── images/                    # album art
├── tests_pnp/                     # Playwright and pytest tests (Python)
│   ├── conftest.py                # server, browser options, app fixture
│   ├── helpers.py                 # tap, tab, and pixel helpers
│   ├── test_navigation.py
│   ├── test_playlist_tab.py
│   ├── test_now_playing_tab.py
│   └── test_settings_tab.py
├── docs/                          # requirements, architecture, issues, prompts, diagram
├── test-results/                  # screenshots from the test run
├── report.html                    # pytest HTML report
├── pytest.ini
├── requirements.txt
└── README.md
```

## 4. Components

The diagram below shows the main parts of the app and how they connect. The editable source is `components.drawio`. Export it as `components.png` in the same folder so the image shows here.

![Component diagram](components.png)

Blue boxes are UI widgets, orange boxes are providers, and green boxes are data, audio, and assets. A solid arrow means "creates, contains, or uses". A dashed arrow means "reads or controls".

**Main.** `main.dart` wraps the app in a `MultiProvider` that creates `ThemeProvider` and `PlaylistProvider`. It also gives `MaterialApp` the theme from `ThemeProvider`.

**HomePage.** This stateful widget keeps a `_selectedIndex`. It shows the three tabs in an `IndexedStack`, so every tab keeps its state while hidden. It has a fixed `BottomNavigationBar`, and the app bar title comes from a list of three titles. The Playlist tab is built inside this file as a `Consumer<PlaylistProvider>` with a `ListView.builder`.

**SongPage (Now Playing).** This page reads the current song from `PlaylistProvider`. It shows the album art, song name, artist, elapsed and total time, a seek slider, and the Previous, Play/Pause, and Next buttons. The buttons are wrapped in `Semantics` with labels, and the Play/Pause label changes with `isPlaying`. The page uses `NeuBox` for the album card and the buttons.

**SettingsPage.** This page has one row with the text "Dark Mode" and a `CupertinoSwitch`, labelled "Dark mode switch". The switch reads `isDarkMode` and calls `ThemeProvider.toggleTheme()`.

**NeuBox.** This widget is a container with two shadows, a dark one at the bottom right and a light one at the top left. Together they create the soft 3D look. The shadow colors depend on `ThemeProvider.isDarkMode`.

## 5. State management

**PlaylistProvider** holds:
- the list of three `Song` objects,
- `currentSongIndex`, which starts at 0,
- an `AudioPlayer`, `currentDuration`, `totalDuration`, and `isPlaying`.

Its main methods are `play()`, `pause()`, `resume()`, `pauseOrResume()`, `seek()`, `playNextSong()`, and `playPreviousSong()`. Setting `currentSongIndex` plays that song automatically. The provider listens to the audio player for duration changes, position changes, and song completion, and completion calls `playNextSong()`.

**ThemeProvider** holds the current `ThemeData` (light or dark). It exposes `isDarkMode` and has `toggleTheme()`.

Every change ends with `notifyListeners()`, so each widget that listens rebuilds.

## 6. Key data flows

**Tapping a song**
1. The user taps a tile in the Playlist tab.
2. `HomePage.goToSong(index)` sets `playlistProvider.currentSongIndex`.
3. The setter calls `play()`, which stops the old audio and plays the new asset.
4. `HomePage` switches `_selectedIndex` to 1, which is the Now Playing tab.
5. `SongPage` rebuilds with the new song and the "Pause" label.

**Switching the theme**
1. The user taps the switch in Settings.
2. `ThemeProvider.toggleTheme()` swaps between the light and dark `ThemeData`.
3. `notifyListeners()` makes `MaterialApp`, the pages, and `NeuBox` rebuild with the new colors.

## 7. Design decisions

| Decision | Reason |
|----------|--------|
| A bottom navigation bar with `IndexedStack` instead of a drawer and Navigator push and pop | It matches the "three main tabs" requirement, it is simpler, and the tabs are always visible for testing. |
| The Playlist tab is built inside `HomePage` | It is a short list, and it can switch tabs directly when a song is tapped. |
| `currentSongIndex` starts at 0 | The Now Playing tab can be opened before any song is chosen, so it always has a song to show. |
| Provider for state | The app is small, and Provider is easy to explain. |
| Songs hardcoded in the provider | No backend is needed. |
| Audio paths without the `assets/` prefix | `audioplayers` adds that prefix by itself. Image paths keep the full path. |
| `Semantics` labels on key controls | Flutter web draws on a canvas, so these labels are what Playwright reads. |
| Tests run against the `flutter build web` output | A built version is stable and does not change between runs. |

## 8. Test architecture

```
pytest (runs the tests, writes report.html)
   |
   +-- pytest-playwright (Chromium, screenshots in test-results/)
          |
          +--> http://localhost:8080 --> build/web (served by python http.server)
```

**conftest.py** has five fixtures:
- `web_server` starts `python -m http.server` on port 8080 for the `build/web` folder, waits until it answers, and stops it after the tests.
- `base_url` gives the server address to Playwright.
- `browser_type_launch_args` starts Chromium with `--autoplay-policy=no-user-gesture-required`, so audio is not blocked.
- `browser_context_args` sets a phone-sized window of 420 by 900 pixels.
- `app` opens the page, waits for Flutter to start, clicks the hidden accessibility button, and waits for the Playlist title.

**helpers.py** has four small functions:
- `tap` sends a click straight to an element with `dispatch_event("click")`, because Flutter puts an empty accessibility element on top that blocks normal clicks.
- `go_to_tab` taps a bottom bar tab by its text.
- `get_pixel` takes a screenshot and reads one pixel color with Pillow.
- `brightness` adds the RGB values, so a bigger number means a lighter color.

**Tests** are split by tab into `test_playlist_tab.py`, `test_now_playing_tab.py`, and `test_settings_tab.py`, plus `test_navigation.py` for the tab bar. There are 19 tests in total.

**Flutter on the web** draws on a canvas. Playwright can only see the app after the hidden "Enable accessibility" button is clicked, which builds a tree of `flt-semantics` elements from the app's labels. The tests find elements in three ways:
- by text for song names, artists, titles, and tabs,
- by role and exact name for the buttons, for example "Play" or "Next song",
- by role for the switch and the slider.

**Dark mode** is checked with a screenshot. The test reads one background pixel, taps the switch, waits 700 ms, and reads the pixel again. The dark theme must give a smaller brightness value. This is needed because the canvas colors are not in the accessibility tree.

**Settings** are in `pytest.ini`. They choose Chromium, save a screenshot for every test, and write `report.html`.

## 9. Limitations and future improvements

- The shuffle, repeat, and like icons are placeholders.
- The theme is not saved after a refresh. Local storage could fix this.
- The tests check the Play and Pause button state, not whether sound is actually heard.
- The tests do not cover seeking, the song ending by itself, or the album art.
- The tests could run automatically in a CI pipeline such as GitHub Actions.