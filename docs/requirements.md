# Requirements: Flutter Music Player (Web)

## 1. Purpose

This is a simple music player that runs in the browser. A user can browse a small playlist, control playback, and switch between light and dark mode. The app is built with Flutter and uses only local songs and images, so it needs no backend or database.

## 2. Scope

**In scope**
- A Flutter web app with three main tabs: Playlist, Now Playing, and Settings.
- Playback of three local songs (play, pause, resume, next, previous, and seek).
- A light and dark theme switch.
- Automated browser tests written with Python, Playwright, and pytest.

**Out of scope**
- Backend, login, database, or online streaming.
- Adding or removing songs.
- Volume control.
- Saving the theme after the page is refreshed.

## 3. Users

The app has one type of user. This person opens the web app, picks a song, and listens to it. There are no accounts or roles.

## 4. Functional requirements

### App shell

| ID | Requirement |
|----|-------------|
| FR-1 | The app has a fixed bottom navigation bar with three tabs: Playlist, Now Playing, and Settings. |
| FR-2 | The app opens on the Playlist tab. |
| FR-3 | The app bar title changes with the selected tab: "P L A Y L I S T", "N O W  P L A Y I N G", and "S E T T I N G S". |
| FR-4 | Switching tabs keeps the state of the other tabs, for example the current song. |

### Tab 1: Playlist

| ID | Requirement |
|----|-------------|
| FR-5 | The tab lists all three songs with album art, song name, and artist name. |
| FR-6 | Tapping a song selects it, starts playing it, and switches to the Now Playing tab. |

The songs are "By Your Side" by Sade, "More Than Words" by Extreme, and "Rain" by Patty Griffin.

### Tab 2: Now Playing

| ID | Requirement |
|----|-------------|
| FR-7 | The tab shows the album art, song name, and artist name of the current song. Before any song is chosen, it shows the first song in a paused state. |
| FR-8 | A Play/Pause button toggles playback. Its name is "Pause" while a song plays and "Play" while it is paused. |
| FR-9 | A Next button plays the next song. After the last song, it goes back to the first one. |
| FR-10 | A Previous button restarts the song if more than 2 seconds have played. Otherwise it plays the previous song. From the first song, it goes to the last one. |
| FR-11 | A progress slider shows the position in the song. Releasing the slider moves playback to that position. |
| FR-12 | The elapsed time and the total time are shown in m:ss format. |
| FR-13 | When a song ends, the next song starts automatically. |

### Tab 3: Settings

| ID | Requirement |
|----|-------------|
| FR-14 | The tab has a Dark Mode switch. |
| FR-15 | Turning the switch on changes the whole app to the dark theme. Turning it off restores the light theme. |
| FR-16 | The chosen theme stays the same when the user moves between tabs. |

## 5. Non-functional requirements

| ID | Requirement |
|----|-------------|
| NFR-1 | The app runs in a web browser (Chrome or Chromium). |
| NFR-2 | The interface is clean and easy to understand, with a soft "neumorphic" look. |
| NFR-3 | All data is local. It comes from the assets folder and from in-memory lists. |
| NFR-4 | Key controls have accessibility labels ("Previous song", "Play" or "Pause", "Next song", "Song progress", and "Dark mode switch"). Screen readers and Playwright use these labels to find the controls. |

## 6. Known limitations

- The heart, shuffle, and repeat icons on the Now Playing tab are visual only and do nothing.
- The theme is kept in memory only, so it goes back to light mode after a page refresh.
- Browsers control audio autoplay, so playback may need a user click in some browsers.

## 7. Requirement to test mapping

There are 19 automated tests in the `tests_pnp` folder. The table shows which tests cover each requirement and how much they check.

| Requirement | Test | Coverage |
|-------------|------|----------|
| FR-1, FR-3 | `test_navigation.py::test_each_tab_shows_its_title` (runs once per tab) | Covered |
| FR-2 | `test_navigation.py::test_app_opens_on_playlist_tab` | Covered |
| FR-4 | None | Not covered |
| FR-5 | `test_playlist_tab.py::test_song_is_listed` (runs once per song) | Partly: names and artists are checked, album art is not |
| FR-6 | `test_playlist_tab.py::test_tapping_song_opens_now_playing` (runs once per song) | Covered |
| FR-7 | `test_now_playing_tab.py::test_shows_song_and_artist` | Partly: name and artist are checked, album art is not |
| FR-8 | `test_now_playing_tab.py::test_pause_and_resume` | Covered |
| FR-9 | `test_now_playing_tab.py::test_next_song` | Partly: the loop after the last song is not checked |
| FR-10 | `test_now_playing_tab.py::test_previous_song` | Partly: the restart after 2 seconds and the wrap to the last song are not checked |
| FR-11 | `test_now_playing_tab.py::test_progress_slider_is_visible` | Partly: the slider is checked, seeking is not |
| FR-12 | None | Not covered |
| FR-13 | None | Not covered, because it needs a full song to finish |
| FR-14 | `test_settings_tab.py::test_dark_mode_switch_is_visible` | Covered |
| FR-15 | `test_settings_tab.py::test_turning_dark_mode_on_makes_page_darker` and `test_turning_dark_mode_off_makes_page_lighter` | Covered |
| FR-16 | `test_settings_tab.py::test_dark_mode_stays_on_other_tabs` | Covered |