import pytest
from playwright.sync_api import expect

from helpers import go_to_tab

TABS = [
    ("Playlist", "P L A Y L I S T"),
    ("Now Playing", "N O W P L A Y I N G"),
    ("Settings", "S E T T I N G S"),
]


def test_app_opens_on_playlist_tab(app):
    expect(app.get_by_text("P L A Y L I S T")).to_be_visible()


@pytest.mark.parametrize("tab,title", TABS)
def test_each_tab_shows_its_title(app, tab, title):
    go_to_tab(app, tab)
    expect(app.get_by_text(title)).to_be_visible()