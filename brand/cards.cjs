// ~ nekokit ~
//            z  z
//    /\_/\  z _____
//   ( -.- )__/     \   @Zielonyziomek
//    \_________)_)__)  NekoKit
//                      github.com/zielonyxiom/NekoKit
// ~ ~ ~
// The cards of the front page, all 16:9.   node brand/cards.cjs <folder @fontsource> <folder lucide-static/icons> [id,id]
const { chromium } = require("playwright")
const { execFileSync } = require("child_process")
const fs = require("fs")
const path = require("path")
const { pathToFileURL } = require("url")

const SYSTEMS = { Daily: "calendar-check", Quests: "scroll-text", Codes: "ticket", Offline: "moon", Playtime: "timer", Upgrades: "trending-up", Inventory: "backpack", Boosts: "zap", Loot: "dices", Trade: "arrow-left-right", Board: "trophy", Moments: "sparkles", Events: "calendar-clock", Falling: "gift", Together: "users", Wishes: "wand-sparkles", Waves: "swords", Rounds: "rotate-cw", Hits: "crosshair", Brain: "brain", Placement: "hammer", Runs: "flag", Suspension: "car" }

;(async () => {
	const [, , fonts, icons, only] = process.argv
	const page = path.join(__dirname, ".cards.tmp.html")
	const chips = Object.entries(SYSTEMS).map(([name, icon]) => `<div>${fs.readFileSync(path.join(icons, icon + ".svg"), "utf8").replace(/<!--.*?-->/gs, "")}${name}</div>`).join("")
	fs.writeFileSync(page, fs.readFileSync(path.join(__dirname, "cards.html"), "utf8").replaceAll("FONTS", pathToFileURL(path.resolve(fonts)).href).replaceAll("ROOT", pathToFileURL(path.resolve(__dirname, "..")).href).replace("SYSTEMS", chips))
	const browser = await chromium.launch({ args: ["--allow-file-access-from-files"] })
	const tab = await browser.newPage({ viewport: { width: 960, height: 900 }, deviceScaleFactor: 1.35 })
	await tab.goto(pathToFileURL(page).href)
	await tab.waitForTimeout(800)
	const out = path.join(__dirname, "../docs/pictures")
	for (const id of only ? only.split(",") : await tab.$$eval(".c", (all) => all.map((c) => c.id))) {
		const png = path.join(out, `card-${id}.png`)
		await tab.locator("#" + id).screenshot({ path: png })
		execFileSync("python3", ["-c", "import sys;from PIL import Image;f=sys.argv[1];Image.open(f).convert('RGB').save(f[:-4]+'.webp',quality=84,method=6)", png])
		fs.unlinkSync(png)
	}
	await browser.close()
	fs.unlinkSync(page)
})()
