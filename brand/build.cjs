// ~ nekokit ~
//            z  z
//    /\_/\  z _____
//   ( -.- )__/     \   @Zielonyziomek
//    \_________)_)__)  NekoKit
//                      github.com/zielonyxiom/NekoKit
// ~ ~ ~
// Draws the pictures of the README.   node brand/build.cjs <folder>
// needs: npm install playwright @fontsource/dela-gothic-one @fontsource/zen-kaku-gothic-new @fontsource/m-plus-1-code
//        pip install pillow numpy (Pillow makes the ASCII cat and the small files)
const { chromium } = require("playwright")
const { execFileSync } = require("child_process")
const fs = require("fs")
const path = require("path")
const { pathToFileURL } = require("url")

const out = path.resolve(process.argv[2] || path.join(__dirname, "out"))
const python = process.platform === "win32" ? "python" : "python3"
const file = (name) => pathToFileURL(path.join(__dirname, name)).href
const fonts = ["dela-gothic-one/index.css", "zen-kaku-gothic-new/700.css", "m-plus-1-code/600.css", "m-plus-1-code/700.css"]

// Japanese word, and the cat that sits on the line
const STRIPS = {
	showcase: ["作品", String.raw`
 /\_/\   *
( ^.^ ) /
 > # </`],
	start: ["始め方", String.raw`
   /\_/\
  ( o.o )/
_/  >  <`],
	flow: ["流れ", String.raw`
 /\_/\ ________
( o.o )        \_/
 |_|_|----|_|_|`],
	contents: ["中身", String.raw`
   /\_/\
 _( o.o )_
|__u___u__|`],
	looks: ["色", String.raw`
 /\_/\
( =.= )  ,
(")_(")_/~~~~`],
	blocks: ["積木", String.raw`
         _n_n_
 /\_/\  |_____|_
( ^.^ )o|_n_n_|_|`],
	models: ["造形", String.raw`
 /\_/\    /|
( -.o )--<_|
 >   <    \|`],
	memory: ["記憶", String.raw`
          z Z
 /\_/\___
( -.- )__)___)~`],
	guides: ["手引き", String.raw`
  /\_/\
 ( o_o )
 /|==|==|\ `],
	skills: ["技", String.raw`
  /\_/\   __/
 ( >.< )_/
_/ /  \_\ `],
	agents: ["仲間", String.raw`
 /\_/\ /\_/\ /\_/\
( o.o | ^.^ | -.- )
 > ^ < > ^ < > ^ <`],
	tools: ["道具", String.raw`
 /\_/\    _
( o.o )==|_>
 >   <   | `],
	limits: ["注意", String.raw`
   |\_/|   !
   |o o|__
   =\_/=__)~`],
}
const TILES = { guides: "書", starter: "基", models: "造", film: "映", bugs: "虫", feel: "触", looks: "色", setup: "備" }

;(async () => {
	fs.mkdirSync(out, { recursive: true })
	const browser = await chromium.launch()
	const drawing = await browser.newPage({ viewport: { width: 1600, height: 1800 } })
	await drawing.goto(file("cat.svg"))
	await drawing.screenshot({ path: path.join(out, "cat.png") })
	const mono = require.resolve("@fontsource/m-plus-1-code/files/m-plus-1-code-latin-600-normal.woff2")
	execFileSync(python, [path.join(__dirname, "ascii.py"), path.join(out, "cat.png"), "64", mono, out], { stdio: "inherit" })
	const cat = fs.readFileSync(path.join(out, "cat.html"), "utf8")

	const jobs = [
		["banner", { kind: "banner", cat }, "#noren", 1.25],
		["social", { kind: "social", cat }, "#noren", 0.8],
	]
	for (const [name, [sign, art]] of Object.entries(STRIPS))
		for (const look of ["light", "dark"]) jobs.push([`line-${name}-${look}`, { kind: "strip", look, sign, cat: art.slice(1) }, "#strip", 2])
	for (const [name, sign] of Object.entries(TILES)) jobs.push([`tile-${name}`, { kind: "tile", sign }, "#tile", 1.5])

	for (const scale of [...new Set(jobs.map((j) => j[3]))]) {
		const page = await browser.newPage({ viewport: { width: 1600, height: 900 }, deviceScaleFactor: scale })
		await page.goto(file("neko.html"))
		for (const css of fonts) await page.addStyleTag({ url: pathToFileURL(require.resolve(`@fontsource/${css}`)).href })
		for (const [name, what, part, s] of jobs) {
			if (s !== scale) continue
			await page.evaluate((w) => draw(w), what)
			await page.waitForLoadState("networkidle")
			await page.evaluate(() => document.fonts.ready)
			await page.locator(part).screenshot({ path: path.join(out, `${name}.png`), omitBackground: true })
		}
		await page.close()
	}
	await browser.close()
})()
