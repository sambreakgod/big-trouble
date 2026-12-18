"""Exercise the exported game with a software WebGL renderer and isolated browser storage."""
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from io import BytesIO
from pathlib import Path
from shutil import which
from threading import Thread

from PIL import Image
from playwright.sync_api import sync_playwright

build = Path(__file__).resolve().parents[1] / "build"
handler = partial(SimpleHTTPRequestHandler, directory=str(build))


def frame(page):
    page.wait_for_timeout(1300)
    return Image.open(BytesIO(page.screenshot(timeout=60000))).convert("RGB")


def wait_for(page, check, name):
    for _ in range(12):
        if check(frame(page)):
            print("PASS", name, flush=True)
            return
    raise AssertionError(name)


def exercise(browser, touch):
    errors = []
    page = browser.new_page(viewport={"width": 640, "height": 360}, has_touch=touch)
    page.on("pageerror", lambda exc: errors.append(str(exc)))
    page.on("console", lambda msg: errors.append(msg.text) if msg.type == "error" else None)
    page.goto(f"http://127.0.0.1:{server.server_port}/")
    click = page.touchscreen.tap if touch else page.mouse.click
    gold = (255, 220, 56)
    wait_for(page, lambda im: im.getpixel((75, 226)) == gold, "menu")
    click(150, 230)
    # The single-threaded culling regression left a working HUD over a solid sky.
    def city(im):
        area = im.crop((145, 95, 490, 235))
        return im.getpixel((20, 15)) == (20, 34, 62) and area.getcolors(250) is None

    wait_for(page, city, "3D city and HUD")
    if touch:
        click(530, 260)
    else:
        page.keyboard.press("q")
    wait_for(page, lambda im: im.getpixel((250, 55)) == gold, "destruction combo")
    if touch:
        click(611, 22)
    else:
        page.keyboard.press("p")
    wait_for(page, lambda im: im.getpixel((222, 123)) == gold, "pause")
    if not touch:
        # End the run, buy strength and verify both the changed level and balance on reload.
        cream = (255, 248, 230)
        click(320, 174)
        wait_for(page, lambda im: im.getpixel((222, 240)) == gold, "result")
        click(320, 313)
        wait_for(page, lambda im: im.getpixel((75, 226)) == gold, "return to menu")
        click(165, 300)
        wait_for(page, lambda im: im.getpixel((360, 99)) == gold, "affordable upgrade")
        region = (295, 92, 330, 109)
        before = frame(page).crop(region).tobytes()
        click(375, 99)
        wait_for(page, lambda im: im.getpixel((360, 99)) == cream, "purchase")
        bought = frame(page).crop(region).tobytes()
        assert bought != before
        page.reload()
        wait_for(page, lambda im: im.getpixel((75, 226)) == gold, "reload")
        click(165, 300)
        wait_for(page, lambda im: im.crop(region).tobytes() == bought, "saved strength")
    assert not errors, errors
    page.close()


with ThreadingHTTPServer(("127.0.0.1", 0), handler) as server, sync_playwright() as pw:
    Thread(target=server.serve_forever, daemon=True).start()
    browser = pw.chromium.launch(executable_path=which("chromium"), args=[
        "--enable-unsafe-swiftshader", "--use-angle=swiftshader", "--disable-dev-shm-usage"
    ])
    for mobile in [False, True]:
        exercise(browser, mobile)
    browser.close()
    server.shutdown()
