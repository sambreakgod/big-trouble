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


def purple_robe(image):
    # The sky, UI and Barry lack a large patch of saturated violet.
    colors = image.crop((252, 95, 515, 240)).getcolors(65536)
    return sum(n for n, (r, g, b) in colors if b > r + 30 and b > g + 30 and r > 50 and g < 115) > 300


def exercise(browser, touch, boss=False, toddler=False, slam=False, steer=False, rail=False, bus=False):
    errors = []
    page = browser.new_page(viewport={"width": 640, "height": 360}, has_touch=touch)
    page.on("pageerror", lambda exc: errors.append(str(exc)))
    page.on("console", lambda msg: errors.append(msg.text) if msg.type == "error" else None)
    page.goto(f"http://127.0.0.1:{server.server_port}/")
    click = page.touchscreen.tap if touch else page.mouse.click
    gold = (255, 220, 56)
    wait_for(page, lambda im: im.getpixel((75, 226)) == gold, "menu")
    if bus:
        click(165, 266)
        wait_for(page, lambda im: im.getpixel((198, 198)) == (255, 248, 230), "bus challenge button")
        click(312, 198)
        navy = (20, 34, 62)
        wait_for(page, lambda im: im.getpixel((20, 15)) == navy, "bus arena")
        click(590, 264)
        wait_for(page, lambda im: im.getpixel((18, 100)) == navy, "throw hint")
        session = page.context.new_cdp_session(page)
        def aim(event, points):
            session.send("Input.dispatchTouchEvent", {"type": event, "touchPoints": points})
        aim("touchStart", [{"x": 590, "y": 264}])
        aim("touchMove", [{"x": 470, "y": 145}])
        def aimed(im):
            label = im.crop((11, 71, 143, 90))
            return sum(n for n, (r, g, b) in label.getcolors(4096)
                       if r < 120 and g > 190 and b > 140) > 15
        wait_for(page, aimed, "mint throw target")
        aim("touchEnd", [])
        wait_for(page, lambda im: im.getpixel((222, 240)) == gold, "bus challenge complete")
        assert not errors, errors
        page.close()
        return
    if rail:
        click(165, 266)
        wait_for(page, lambda im: im.getpixel((198, 281)) == (255, 248, 230), "train challenge button")
        click(312, 282)
        def rail_markers(im):
            area = im.crop((566, 48, 593, 126))
            return im.getpixel((20, 15)) == (20, 34, 62) and sum(
                n for n, rgb in area.getcolors(4096) if rgb == gold
            ) >= 32
        wait_for(page, rail_markers, "both train markers")
        click(590, 264)
        wait_for(page, lambda im: im.getpixel((517, 201)) == (83, 243, 189), "Block track button")
        click(535, 215)
        wait_for(page, lambda im: im.getpixel((250, 55)) == gold, "train pile-up combo")
        assert not errors, errors
        page.close()
        return
    if steer:
        click(150, 230)
        wait_for(page, lambda im: im.getpixel((20, 15)) == (20, 34, 62), "touch steering arena")
        session = page.context.new_cdp_session(page)
        def finger(event, x=None):
            points = [] if x is None else [{"x": x, "y": 243, "id": 1}]
            session.send("Input.dispatchTouchEvent", {"type": event, "touchPoints": points})
        mint = (83, 243, 189)
        finger("touchStart", 420)
        wait_for(page, lambda im: im.getpixel((576, 84)) == mint, "face right on touch")
        finger("touchMove", 230)
        wait_for(page, lambda im: im.getpixel((582, 84)) == mint, "turn left on drag")
        finger("touchEnd")
        wait_for(page, lambda im: im.getpixel((582, 84)) == mint and
                 im.getpixel((75, 280)) == (255, 248, 230), "stop and hold heading")
        assert not errors, errors
        page.close()
        return
    if slam:
        click(150, 230)
        wait_for(page, lambda im: im.getpixel((20, 15)) == (20, 34, 62), "slam arena")
        if touch:
            click(590, 212)
            # The stomp button turns gold in flight. Sample before the jump ends.
            for _ in range(6):
                page.wait_for_timeout(80)
                airborne = Image.open(BytesIO(page.screenshot())).convert("RGB")
                if airborne.getpixel((517, 305)) == gold:
                    break
            else:
                raise AssertionError("touch jump")
            print("PASS touch jump", flush=True)
            click(538, 318)
        else:
            page.keyboard.press("e")
            page.wait_for_timeout(350)
            page.keyboard.press("Space")
        wait_for(page, lambda im: im.getpixel((250, 55)) == gold,
                 "touch slam combo" if touch else "keyboard slam combo")
        assert not errors, errors
        page.close()
        return
    if toddler:
        click(110, 334)
        wait_for(page, lambda im: im.getpixel((404, 160)) == gold, "audio sliders")
        click(255, 160)
        click(330, 194)
        def levels(im):
            return all(im.getpixel(pt) == gold for pt in [(255, 160), (330, 194), (360, 127)])
        wait_for(page, levels, "independent touch mix")
        page.reload()
        wait_for(page, lambda im: im.getpixel((75, 226)) == gold, "audio reload")
        click(110, 334)
        wait_for(page, levels, "saved audio mix")
        click(320, 313)
        wait_for(page, lambda im: im.getpixel((75, 226)) == gold, "exit audio settings")
        click(94, 301)
        wait_for(page, lambda im: im.getpixel((324, 309)) == gold, "more giants")
        click(386, 314)
        wait_for(page, lambda im: im.getpixel((370, 94)) == (255, 248, 230), "Toddler selectable")
        click(403, 96)
        wait_for(page, lambda im: im.getpixel((75, 226)) == gold, "Toddler preview")
        click(150, 230)
        wait_for(page, lambda im: im.getpixel((20, 15)) == (20, 34, 62), "Toddler in Rampage")
        click(530, 260)
        wait_for(page, lambda im: im.getpixel((250, 55)) == gold, "Tantrum combo")
        assert not errors, errors
        page.close()
        return
    if boss:
        click(94, 301)
        wait_for(page, lambda im: im.getpixel((370, 260)) == (255, 248, 230), "Mega Chav available")
        click(404, 264)
        wait_for(page, lambda im: im.getpixel((75, 226)) == gold, "Mega Chav preview")
        click(165, 266)
        wait_for(page, lambda im: im.getpixel((198, 254)) == (255, 248, 230), "boss challenge")
        click(310, 254)
        wait_for(page, lambda im: im.getpixel((255, 102)) == (247, 66, 81), "Big Brenda health")
        page.keyboard.press("q")
        wait_for(page, lambda im: im.getpixel((250, 55)) == gold, "Mega Kick combo")
        # Capture the cue and health values on the same frame. A full-screen
        # capture can take longer than the entire jump window on SwiftShader.
        values = page.evaluate("""() => new Promise(resolve => {
            const gl = document.querySelector("canvas").getContext("webgl2");
            function pixel(x, y) {
                const p = new Uint8Array(4);
                gl.readPixels(x, gl.drawingBufferHeight - 1 - y, 1, 1, gl.RGBA, gl.UNSIGNED_BYTE, p);
                return Array.from(p.slice(0, 3));
            }
            let frames = 0;
            function check() {
                const cue = pixel(269, 116);
                if (cue.join() === "255,220,56" || ++frames > 180) {
                    resolve([cue, pixel(43, 39), pixel(125, 39)]);
                } else requestAnimationFrame(check);
            }
            requestAnimationFrame(check);
        })""")
        assert tuple(values[0]) == gold, "quake jump cue"
        assert tuple(values[1]) == (247, 66, 81), "remaining health"
        assert tuple(values[2]) == (55, 69, 101), "lost health"
        print("PASS partial health bar", flush=True)
        print("PASS quake jump cue", flush=True)
        page.keyboard.press("e")
        for _ in range(16):
            page.wait_for_timeout(120)
            shot = Image.open(BytesIO(page.screenshot())).convert("RGB")
            if shot.getpixel((269, 116)) == (83, 243, 189):
                break
        else:
            raise AssertionError("Brenda counter window")
        print("PASS Brenda counter window", flush=True)
        assert not errors, errors
        page.close()
        return
    if touch:
        # Sandbox should offer Granzilla even on a brand new profile.
        click(97, 267)
        wait_for(page, lambda im: im.getpixel((318, 273)) == gold, "sandbox options")
        click(240, 275)
        frame(page)
        click(375, 278)
    else:
        click(150, 230)
    # The single-threaded culling regression left a working HUD over a solid sky.
    def city(im):
        area = im.crop((145, 95, 490, 235))
        return im.getpixel((20, 15)) == (20, 34, 62) and area.getcolors(250) is None

    wait_for(page, city, "3D city and HUD")
    if touch:
        assert purple_robe(frame(page)), "Granzilla model in Sandbox"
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
        click(320, 313)
        wait_for(page, lambda im: im.getpixel((75, 226)) == gold, "back to menu")
        click(94, 301)
        wait_for(page, lambda im: im.getpixel((370, 148)) == cream, "Granzilla unlocked")
        click(401, 150)
        wait_for(page, purple_robe, "Granzilla preview")
        click(94, 301)
        wait_for(page, lambda im: im.getpixel((370, 205)) == cream, "Kong selectable")
        click(403, 206)
        wait_for(page, lambda im: im.getpixel((75, 226)) == gold, "Kong preview")
        click(150, 230)
        wait_for(page, city, "Kong in Rampage")
        page.keyboard.press("q")
        wait_for(page, lambda im: im.getpixel((250, 55)) == gold, "Power Chord combo")
    assert not errors, errors
    page.close()


with ThreadingHTTPServer(("127.0.0.1", 0), handler) as server, sync_playwright() as pw:
    Thread(target=server.serve_forever, daemon=True).start()
    browser = pw.chromium.launch(executable_path=which("chromium"), args=[
        "--enable-unsafe-swiftshader", "--use-angle=swiftshader", "--disable-dev-shm-usage"
    ])
    exercise(browser, True, bus=True)
    exercise(browser, True, rail=True)
    exercise(browser, True, steer=True)
    exercise(browser, False, boss=True)
    exercise(browser, True, slam=True)
    exercise(browser, False, slam=True)
    exercise(browser, True, toddler=True)
    for mobile in [False, True]:
        exercise(browser, mobile)
    browser.close()
    server.shutdown()
