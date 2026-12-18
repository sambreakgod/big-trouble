"""Sample browser animation-frame intervals with a fixed software renderer."""
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from io import BytesIO
from pathlib import Path
from shutil import which
from statistics import median
from threading import Thread

from PIL import Image
from playwright.sync_api import sync_playwright

build = Path(__file__).resolve().parents[1] / "build"
handler = partial(SimpleHTTPRequestHandler, directory=str(build))


def frames(page, count):
    return page.evaluate("""async count => {
        const samples = [];
        let previous = await new Promise(requestAnimationFrame);
        while (samples.length < count) {
            const now = await new Promise(requestAnimationFrame);
            samples.push(now - previous);
            previous = now;
        }
        return samples;
    }""", count)


def benchmark(page):
    def tap(x, y):
        page.touchscreen.tap(x * .625, y * .625)

    for _ in range(15):
        page.wait_for_timeout(1200)
        menu = Image.open(BytesIO(page.screenshot()))
        if menu.getpixel((95, 285))[:3] == (255, 220, 56):
            break
    else:
        raise AssertionError("Menu did not load")

    tap(193, 535)  # Sandbox
    frames(page, 4)
    tap(750, 300)  # Busy traffic
    frames(page, 3)
    tap(750, 360)  # Crowded pavements
    frames(page, 3)
    page.screenshot(path=str(build / "benchmark-options.png"))
    tap(760, 552)
    frames(page, 18)
    city = Image.open(BytesIO(page.screenshot(path=str(build / "benchmark-city.png"))))
    assert city.getpixel((17, 17))[:3] == (20, 34, 62)
    for state in ["Busy junction", "Belly Flop"]:
        if state == "Belly Flop":
            tap(1060, 528)
        times = frames(page, 45)
        print(f"{state}  median {median(times):.1f} ms  p95 {sorted(times)[42]:.1f} ms")


with ThreadingHTTPServer(("127.0.0.1", 0), handler) as server, sync_playwright() as pw:
    Thread(target=server.serve_forever, daemon=True).start()
    browser = pw.chromium.launch(executable_path=which("chromium"), args=[
        "--enable-unsafe-swiftshader", "--use-angle=swiftshader", "--disable-dev-shm-usage"
    ])
    page = browser.new_page(viewport={"width":800, "height":450}, has_touch=True)
    page.goto(f"http://127.0.0.1:{server.server_port}/")
    benchmark(page)
    browser.close()
    server.shutdown()
