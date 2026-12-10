from io import BytesIO

from PIL import Image


def tap(locator):
    #send the click straight to the element, flutter has an empty layer that blocks normal clicks
    locator.dispatch_event("click")


def go_to_tab(page, name):
    #click a tab in the bottom bar
    tap(page.get_by_text(name).first)


def get_pixel(page, x=5, y=400):
    #read one pixel color from the page background
    img = Image.open(BytesIO(page.screenshot())).convert("RGB")
    return img.getpixel((x, y))


def brightness(pixel):
    #bigger number means lighter color
    return sum(pixel)