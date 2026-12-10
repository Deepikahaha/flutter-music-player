import pytest
from playwright.sync_api import expect

from helpers import tap


def button(page, name):
    return page.get_by_role("button", name=name, exact=True)


@pytest.fixture
def now_playing(app):
    #tap the first song, it starts playing
    tap(app.get_by_text("By Your Side").first)
    expect(button(app, "Pause")).to_be_visible(timeout=15000)
    return app


def test_shows_song_and_artist(now_playing):
    expect(now_playing.get_by_text("By Your Side").first).to_be_visible()
    expect(now_playing.get_by_text("Sade").first).to_be_visible()


def test_pause_and_resume(now_playing):
    tap(button(now_playing, "Pause"))
    expect(button(now_playing, "Play")).to_be_visible()
    tap(button(now_playing, "Play"))
    expect(button(now_playing, "Pause")).to_be_visible()


def test_next_song(now_playing):
    tap(button(now_playing, "Next song"))
    expect(now_playing.get_by_text("More Than Words").first).to_be_visible()


def test_previous_song(now_playing):
    #go forward first, then back right away (after 2 seconds, previous only restarts the song)
    tap(button(now_playing, "Next song"))
    expect(now_playing.get_by_text("More Than Words").first).to_be_visible()
    tap(button(now_playing, "Previous song"))
    expect(now_playing.get_by_text("By Your Side").first).to_be_visible()


def test_progress_slider_is_visible(now_playing):
    expect(now_playing.get_by_role("slider").first).to_be_visible()