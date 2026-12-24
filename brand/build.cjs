// ~ prepkit ~
//            z  z
//    /\_/\  z _____
//   ( -.- )__/     \   @Zielonyziomek
//    \_________)_)__)  Roblox Prepkit
//                      github.com/zielonyxiom/roblox-prepkit
// ~ ~ ~
// Step 2: text over the tray.   node brand/build.cjs <folder with the pictures from render.py>     needs: npm install playwright
const { chromium } = require("playwright")
const path = require("path")
const { pathToFileURL } = require("url")

const from = path.resolve(process.argv[2] || path.join(__dirname, "out"))
const page = pathToFileURL(path.join(__dirname, "banner.html"))

;(async () => {
	const browser = await chromium.launch()
	for (const [look, size, height, scale, name] of [
		["light", "", 640, 1.5, "banner-light"],
		["dark", "", 640, 1.5, "banner-dark"],
		["light", "social", 800, 0.8, "social"],
	]) {
		const tab = await browser.newPage({ viewport: { width: 1600, height }, deviceScaleFactor: scale })
		const url = new URL(page)
		url.search = new URLSearchParams({ look, size, tray: pathToFileURL(path.join(from, `tray-${look}.png`)).href })
		await tab.goto(url.href)
		await tab.evaluate(() => document.fonts.ready)
		await tab.screenshot({ path: path.join(from, `${name}.png`), omitBackground: true })
	}
	await browser.close()
})()
