# Flutter Music Player with Playwright Tests

A minimal music player built with Flutter for the web. It has three tabs (Playlist, Now Playing, and Settings), plays three local songs, and supports light and dark mode. Automated browser tests are written with Python, Playwright, and pytest.

## Features

- A bottom navigation bar with three tabs.
- Playback of three local songs: play, pause, resume, next, previous, and a seek slider.
- The next song starts automatically when a song ends.
- A light and dark mode switch in Settings.
- 19 automated browser tests, all passing.

## Tech stack

- Flutter (web), `provider` for state, and `audioplayers` for sound.
- Python, Playwright, pytest, pytest-html, and Pillow for testing.

## Documentation

- [Requirements](docs/requirements.md)
- [Architecture](docs/architecture.md), with the component diagram
- [Issues and fixes](docs/issues.md)
- [Claude prompts](docs/claude_prompts.md), which show how I used Claude during the project

## Project structure

```
lib/          Flutter source code (pages, models, themes, components)
assets/       songs (audio) and album art (images)
tests_pnp/    Playwright and pytest tests
docs/         requirements, architecture, issues, prompts, diagram
test-results/ screenshots from the test run
report.html   test report
```

## Setup

You need:
- The Flutter SDK with web support turned on (check with `flutter devices`, which should list Chrome).
- Python 3.10 or newer.

## Run the app

```bash
flutter pub get
flutter run -d chrome
```

## Run the tests

1. Create a virtual environment and install the tools:

```bash
python -m venv .venv
.venv\Scripts\activate           # Windows
source .venv/bin/activate        # macOS or Linux
pip install -r requirements.txt
playwright install chromium
```

2. Build the Flutter web app. The tests run against this build:

```bash
flutter build web
```

3. Run the tests:

```bash
pytest
```

The tests start a small web server for the `build/web` folder on `http://localhost:8080` by themselves, so keep port 8080 free. Run `flutter build web` again each time you change the Dart code.

Settings such as the browser, screenshots, and the report are in `pytest.ini`.

Useful options:
- Watch the browser while the tests run: `pytest --headed --slowmo 300`
- Run one test file: `pytest tests_pnp/test_settings_tab.py`

## Test results

The last run had **19 passed, 0 failed, and 0 errors in 36 seconds** (Chromium).

- Report: `report.html`
- Screenshots: `test-results/`

| Test file | Tests | What it checks |
|-----------|-------|----------------|
| `test_navigation.py` | 4 | The app opens on Playlist, and each tab shows its title |
| `test_playlist_tab.py` | 6 | All three songs and artists are listed, and tapping a song opens Now Playing |
| `test_now_playing_tab.py` | 5 | Song and artist, pause and resume, next, previous, and the progress slider |
| `test_settings_tab.py` | 4 | The switch is visible, dark mode on and off, and the mode stays on other tabs |

Supporting files: `tests_pnp/conftest.py` sets up the server, browser options, and the `app` fixture. `tests_pnp/helpers.py` has the tap, tab, and pixel helpers.

Flutter web draws on a canvas, so the tests use Flutter's accessibility labels to find elements. The [architecture document](docs/architecture.md) explains this in more detail.

## AI-assisted workflow

I used Claude to plan the requirements and architecture, help write the Flutter code and the tests, and investigate errors. The prompts I used are in [docs/claude_prompts.md](docs/claude_prompts.md), and the problems I met are in [docs/issues.md](docs/issues.md).

## Known limitations

- The heart, shuffle, and repeat icons do nothing.
- The theme resets to light mode after a page refresh.
- The tests check the Play and Pause button state, but they do not check that sound is heard.

## Suggested .gitignore additions

```
.venv/
__pycache__/
.pytest_cache/
```

Do not ignore `report.html` or `test-results/`, because they are part of the deliverables.