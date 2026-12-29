#!/usr/bin/env python3
"""Builds screenshots/catalog.gif, the brand switch in the README.

1. Build the catalog (from the example directory, with its web/ created):
       flutter build web --release --base-href /brand_design_system/
2. Record it (from the repository root):
       python3 tool/build_catalog_gif.py

Clicks through the real catalog in headless Chrome. Requires Chrome, Playwright
for Python and Pillow.
"""

import io
from pathlib import Path

from PIL import Image
from playwright.sync_api import Page, Route, sync_playwright

ROOT = Path(__file__).resolve().parent.parent
SITE = ROOT / "example" / "build" / "web"
OUT = ROOT / "screenshots" / "catalog.gif"
# Nothing listens here: serve() answers every request from the build.
URL = "http://localhost/brand_design_system/"


def serve(route: Route) -> None:
    file = SITE / (route.request.url.removeprefix(URL).split("?")[0] or "index.html")
    if file.is_file():
        route.fulfill(path=file)
    else:
        route.fulfill(status=404)


def record(page: Page) -> tuple[list[Image.Image], list[int]]:
    frames: list[Image.Image] = []
    times: list[int] = []

    def shoot(duration: int) -> None:
        page.wait_for_timeout(800)  # Let the ink and the menu settle.
        frames.append(Image.open(io.BytesIO(page.screenshot())).convert("RGB"))
        times.append(duration)

    def brightness(name: str) -> None:
        page.get_by_role("button", name=name, exact=True).click()
        shoot(1500)

    def brand(name: str) -> None:
        page.get_by_role("tabpanel").get_by_role("textbox").click()
        shoot(900)
        page.get_by_role("button", name=name).click()
        shoot(1500)

    page.route(f"{URL}**", serve)
    page.goto(URL)
    # Flutter's accessibility tree gives the clicks below something to find.
    page.locator("flt-semantics-placeholder").dispatch_event("click")
    page.get_by_role("tab", name="Addons").click()
    page.mouse.move(600, 700)
    shoot(1500)
    brightness("dark")
    brand("Quillmoor Books")
    brightness("light")
    page.mouse.click(143, 330)  # Navigation bar, which the tree leaves out.
    page.wait_for_url("**navigation-bar**", timeout=5000)  # Fails if the item moved.
    shoot(1500)
    brand("Lumen Bakery")
    return frames, times


def main() -> None:
    if not (SITE / "index.html").exists():
        raise SystemExit(f"Build the catalog first: {SITE} has no index.html")
    with sync_playwright() as playwright:
        browser = playwright.chromium.launch(channel="chrome")
        frames, times = record(browser.new_page(viewport={"width": 1280, "height": 800}))
        browser.close()

    # One palette, from every frame, so colors do not shift.
    width, height = frames[0].size
    strip = Image.new("RGB", (width, height * len(frames)))
    for i, frame in enumerate(frames):
        strip.paste(frame, (0, i * height))
    palette = strip.quantize(colors=256)
    frames = [f.quantize(palette=palette, dither=Image.Dither.NONE) for f in frames]
    frames[0].save(OUT, save_all=True, append_images=frames[1:], duration=times, loop=0)
    print(f"{OUT.name}: {len(frames)} frames, {OUT.stat().st_size / 1e3:.0f} kB")


if __name__ == "__main__":
    main()
