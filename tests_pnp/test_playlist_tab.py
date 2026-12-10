import pytest
from playwright.sync_api import expect

from helpers import tap

SONGS = [
    ("By Your Side", "Sade"),
    ("More Than Words", "Extreme"),
    ("Rain", "Patty Griffin"),
]


@pytest.mark.parametrize("name,artist", SONGS)
def test_song_is_listed(app, name, artist):
    expect(app.get_by_text(name).first).to_be_visible()
    expect(app.get_by_text(artist).first).to_be_visible()


@pytest.mark.parametrize("name,artist", SONGS)
def test_tapping_song_opens_now_playing(app, name, artist):
    tap(app.get_by_text(name).first)
    expect(app.get_by_text("N O W P L A Y I N G")).to_be_visible()
    expect(app.get_by_text(name).first).to_be_visible()