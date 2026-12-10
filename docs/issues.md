# Issues and How I Fixed Them

This file lists the problems I met while building the Flutter music player and while testing it with Playwright and pytest. For each one I write what happened, how I investigated, the cause, and the fix. Part A is about the app. Part B is about the tests.

## Part A: Building the Flutter app

### Issue 1: "Asset not found" for images and songs
- **What happened:** The build failed with "No file or variants found for asset: assets/audio". Later, the browser also showed a 404 for `assets/images/pat_g.jpg`.
- **How I investigated:** I ran `Get-ChildItem assets -Recurse` in PowerShell and saw that the folders and files really existed. So the problem was in the setup, not the missing files.
- **Cause:** The folder paths in `pubspec.yaml` had no `/` at the end, so Flutter looked for a file called `audio`. Some of my file names also had spaces (`By Your Side.mp3`, `pat g.jpg`), and one file was not renamed yet when I changed the path in the code.
- **Fix:** I wrote `- assets/audio/` and `- assets/images/` with a slash, renamed the files to use underscores (`by_your_side.mp3`, `pat_g.jpg`), made the names match the code exactly, and fully restarted the app. Hot reload does not pick up new assets.
- **Also learned:** `audioplayers` adds the `assets/` prefix by itself. Audio paths are written as `audio/by_your_side.mp3`, but image paths are written in full as `assets/images/sade.jpg`.
- **Result:** Images and songs load.

### Issue 2: App could not find PlaylistProvider
- **What happened:** A red error said "Could not find the correct Provider<PlaylistProvider>".
- **How I investigated:** I read the error message. It said the provider must be above the widget, so I checked `main.dart`.
- **Cause:** I had not added `PlaylistProvider` to the providers in `main.dart`.
- **Fix:** I used a `MultiProvider` with both `ThemeProvider` and `PlaylistProvider`, then did a full restart. Hot reload does not rebuild the provider tree.
- **Result:** All tabs can read the playlist and the theme.

### Issue 3: Crash because the bottom bar had more tabs than pages
- **What happened:** Tapping Settings crashed the app with "The index must be null or within the range of children".
- **How I investigated:** I compared the 3 items in the bottom bar with the pages inside the `IndexedStack`. I had only built some of the pages at that time.
- **Cause:** `_selectedIndex` pointed to a page that did not exist yet.
- **Fix:** I used temporary placeholder widgets first, then replaced them with the real pages. Now the bar items, pages, and titles all have 3 entries.
- **Result:** All three tabs open without errors.

### Issue 4: Replacing the drawer with a bottom navigation bar
- **What happened:** The tutorial uses a drawer and `Navigator.push`, but I wanted three tabs: Playlist, Now Playing, and Settings.
- **Fix:** I removed the drawer and the `Navigator` calls. `HomePage` keeps a `_selectedIndex`, shows the pages in an `IndexedStack`, and has a fixed `BottomNavigationBar`. Tapping a song sets the current song in the provider, then switches to the Now Playing tab. I also removed the extra `AppBar` and back button from the pages, because `HomePage` already has them.
- **Result:** Navigation is simple and each tab keeps its state, so the song keeps playing when I change tabs.

### Issue 5: Now Playing opened before any song was chosen
- **What happened:** The Now Playing tab is always in the bar, so a user can open it before picking a song. The tutorial starts with no song selected, which would crash that page.
- **Fix:** I set the starting `_currentSongIndex` to `0`.
- **Result:** Now Playing always has a song to show.

## Part B: Automated testing with Playwright and pytest

I wrote 19 tests in the `tests_pnp` folder. My first full run had 4 passed and 15 failed. After the fixes below, the second run had 14 passed, 4 failed, and 1 error, and the third run had 19 passed.

### Issue 6: Playwright could not see Flutter's buttons
- **What happened:** Flutter web draws the whole app on a canvas, so there are almost no normal HTML elements for Playwright to find.
- **How I investigated:** I read how Flutter web works. It has a hidden `flt-semantics-placeholder` button that turns on the accessibility tree.
- **Fix:** In the `app` fixture in `conftest.py`, I click that hidden button after opening the page. I also added `Semantics` labels in the Dart code: "Previous song", "Play" or "Pause", "Next song", "Song progress", and "Dark mode switch".
- **Result:** Playwright can see the elements.

### Issue 7: `get_by_label` found nothing
- **What happened:** Tests timed out with `waiting for get_by_label("Settings")`.
- **How I investigated:** The Playwright error log showed the real element: `<flt-semantics role="button">By Your Side Sade</flt-semantics>`.
- **Cause:** Flutter puts the label inside the element as text. It does not use an `aria-label`, so `get_by_label` has nothing to match.
- **Fix:** I used `get_by_text(...)` for text and tabs, and `get_by_role("button", name=..., exact=True)` for the labelled controls.

### Issue 8: Clicks were blocked by an empty element
- **What happened:** Playwright kept retrying, then failed with `<flt-semantics id="flt-semantic-node-14"> intercepts pointer events`. This caused 15 failures in my first run.
- **How I investigated:** The log named the element on top. It was an empty Flutter accessibility element covering the real one, so the click never reached it.
- **Fix:** I wrote a small helper in `helpers.py`:
  ```python
  def tap(locator):
      locator.dispatch_event("click")
  ```
  It sends the click straight to the element, so the empty layer cannot block it. I used it for every click in the tests.
- **Result:** Passing tests went from 4 to 14.

### Issue 9: Could not find the Dark Mode switch
- **What happened:** One test failed with "Locator expected to be visible", and three tests timed out on the switch.
- **Cause:** The `Semantics` label on the switch is not shown as text on the page, so `get_by_text("Dark mode switch")` found nothing.
- **Fix:** I found the switch by its role instead: `page.locator("[role=switch], [role=checkbox]").first`.
- **Result:** All 4 Settings tests pass.

### Issue 10: Checking dark mode when Flutter draws the colors
- **What happened:** The background color is drawn on the canvas, so there is no CSS color to read.
- **Fix:** I take a screenshot and read one pixel of the page background with Pillow (`get_pixel` in `helpers.py`). The tests read the pixel, click the switch, wait 700 ms for the color to change, and read it again. Dark mode must give a smaller brightness value (the sum of the RGB numbers). Another test checks that turning it off makes the page lighter again, and another checks that the dark color stays on a different tab.
- **Result:** Dark mode on, off, and staying on across tabs are all tested.

### Issue 11: Possible audio autoplay block
- **What happened:** Browsers can block sound until a user clicks.
- **Fix:** In `conftest.py` I launch Chromium with `--autoplay-policy=no-user-gesture-required`. The Now Playing tests also start by tapping a song, like a real user.
- **Result:** The Play/Pause button changes correctly in the tests.

### Issue 12: One test failed in setup because the app started slowly
- **What happened:** `test_previous_song` showed as an error, not a failure, with `Page.wait_for_selector: Timeout 30000ms exceeded`. The same code worked for the other tests.
- **How I investigated:** An error at setup means the problem is in a fixture, not in the test steps. The fixture was waiting for the hidden accessibility button and that run was slow.
- **Fix:** The `app` fixture now waits for Flutter to start (`flt-glass-pane`) first, then looks for the accessibility button with a longer timeout, and finally checks that the Playlist title is visible.
- **Result:** The error did not come back in the final run.

### Issue 13: The Previous button test can be unstable
- **What happened:** In my app, Previous goes to the earlier song only if less than 2 seconds have played. After that it restarts the current song.
- **Fix:** The test taps Next, checks that the new song is shown, then taps Previous right away, so it stays inside the 2 second window.
- **Result:** The test passed in the final run. It still depends on timing a little, so I list it below as something to improve.

## Test results

- **Command:** `pytest` (it also starts a small web server for `build/web`)
- **Result:** 19 passed, 0 failed, 0 errors, in 36 seconds
- **Browser:** Chromium
- **Report:** `report.html` in the project root
- **Screenshots:** `test-results/` (saved for every test)

| Test file | Tests | What it checks |
|---|---|---|
| `test_navigation.py` | 4 | App opens on Playlist, and each tab shows its title |
| `test_playlist_tab.py` | 6 | All 3 songs and artists are listed, and tapping a song opens Now Playing |
| `test_now_playing_tab.py` | 5 | Song and artist, pause and resume, next, previous, and the progress slider |
| `test_settings_tab.py` | 4 | Switch is visible, dark mode on, dark mode off, and the mode stays on other tabs |

## What I would improve with more time

- Make the Previous test not depend on timing.
- Replace fixed waits (`wait_for_timeout`) with waits for a real change.
- Add tests for dragging the slider and for the song ending by itself.
- Save the chosen theme so it stays after a refresh.
- Run the tests automatically in GitHub Actions.