from playwright.sync_api import expect

from helpers import brightness, get_pixel, go_to_tab, tap


def dark_switch(page):
    #flutter shows the switch as an element with the switch role
    return page.locator("[role=switch], [role=checkbox]").first


def toggle_dark_mode(page):
    tap(dark_switch(page))
    #wait for the color change to finish
    page.wait_for_timeout(700)


def test_dark_mode_switch_is_visible(app):
    go_to_tab(app, "Settings")
    expect(app.get_by_text("Dark Mode").first).to_be_visible()
    expect(dark_switch(app)).to_be_attached()


def test_turning_dark_mode_on_makes_page_darker(app):
    go_to_tab(app, "Settings")
    light = get_pixel(app)
    toggle_dark_mode(app)
    assert brightness(get_pixel(app)) < brightness(light)


def test_turning_dark_mode_off_makes_page_lighter(app):
    go_to_tab(app, "Settings")
    toggle_dark_mode(app)
    dark = get_pixel(app)
    toggle_dark_mode(app)
    assert brightness(get_pixel(app)) > brightness(dark)


def test_dark_mode_stays_on_other_tabs(app):
    go_to_tab(app, "Settings")
    light = get_pixel(app)
    toggle_dark_mode(app)
    go_to_tab(app, "Playlist")
    app.wait_for_timeout(500)
    assert brightness(get_pixel(app)) < brightness(light)