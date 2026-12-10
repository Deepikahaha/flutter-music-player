import subprocess
import sys
import time
import urllib.request
from pathlib import Path

import pytest
from playwright.sync_api import expect

ROOT = Path(__file__).resolve().parent.parent
URL = "http://localhost:8080"


@pytest.fixture(scope="session")
def web_server():
    #serve the built flutter app from build/web
    proc = subprocess.Popen(
        [sys.executable, "-m", "http.server", "8080", "--directory", str(ROOT / "build" / "web")],
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
    )
    #wait until the server answers
    for _ in range(20):
        try:
            urllib.request.urlopen(URL)
            break
        except Exception:
            time.sleep(0.5)
    yield URL
    proc.terminate()


@pytest.fixture(scope="session")
def base_url(web_server):
    return web_server


@pytest.fixture(scope="session")
def browser_type_launch_args(browser_type_launch_args):
    #allow audio to play without a real user click
    return {**browser_type_launch_args, "args": ["--autoplay-policy=no-user-gesture-required"]}


@pytest.fixture(scope="session")
def browser_context_args(browser_context_args):
    #phone sized window so the layout matches the app design
    return {**browser_context_args, "viewport": {"width": 420, "height": 900}}


@pytest.fixture
def app(page, base_url):
    #open the app
    page.goto(base_url)
    #wait for flutter to start
    page.wait_for_selector("flt-glass-pane", state="attached", timeout=60000)
    #turn on flutter accessibility if the hidden button is there
    try:
        page.wait_for_selector("flt-semantics-placeholder", state="attached", timeout=20000)
        page.evaluate("document.querySelector('flt-semantics-placeholder')?.click()")
    except Exception:
        pass
    expect(page.get_by_text("P L A Y L I S T")).to_be_visible(timeout=30000)
    return page