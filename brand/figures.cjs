// ~ nekokit ~
//            z  z
//    /\_/\  z _____
//   ( -.- )__/     \   @Zielonyziomek
//    \_________)_)__)  NekoKit
//                      github.com/zielonyxiom/NekoKit
// ~ ~ ~
// The README's figures.   node brand/figures.cjs <folder with bf-*.png>     needs the same packages as build.cjs
const { chromium } = require("playwright")
const fs = require("fs")
const path = require("path")
const { pathToFileURL } = require("url")

const from = path.resolve(process.argv[2] || path.join(__dirname, "out"))
const source = fs.readFileSync(path.join(__dirname, "../base/src/shared/Presets/Palettes.luau"), "utf8")
const palettes = [...source.matchAll(/name = "(.+?)",\s+mood = "(.+?)",\s+hex = \{ (.+?) \}/g)].map(([, name, mood, hex]) => ({
	name,
	mood: mood.replace(/^house style: /, ""),
	hex: hex.match(/#\w{6}/g),
}))

;(async () => {
	const browser = await chromium.launch()
	for (const figure of ["looks", "blockforge"]) {
		for (const look of ["light", "dark"]) {
			const tab = await browser.newPage({ viewport: { width: 1600, height: 900 }, deviceScaleFactor: 1.25 })
			await tab.goto(pathToFileURL(path.join(__dirname, "figures.html")).href)
			for (const css of ["zen-kaku-gothic-new/700.css", "m-plus-1-code/600.css"]) await tab.addStyleTag({ url: pathToFileURL(require.resolve(`@fontsource/${css}`)).href })
			await tab.evaluate(
				([figure, look, palettes, folder]) => {
					document.body.className = `${figure} ${look}`
					const color = (c) => `<b style="background:${c}"></b>`
					// same order as the presets: lead 60%, partner 30%, then accent, dark, light
					document.querySelector("#looks").innerHTML = palettes
						.map((p) => `<article class="pal"><div>${color(p.hex[0])}${color(p.hex[1])}<span>${p.hex.slice(2).map(color).join("")}</span></div><h3>${p.name}</h3><p>${p.mood}</p></article>`)
						.join("")
					document.querySelector(".shots").innerHTML = [["three", "What the agent sees after 13 parts"], ["front", "Front"], ["left", "Left"], ["back", "Back"]]
						.map(([file, text]) => `<figure><img src="${folder}/bf-${file}.png"><figcaption>${text}</figcaption></figure>`)
						.join("")
				},
				[figure, look, palettes, pathToFileURL(from).href],
			)
			await tab.evaluate(() => Promise.all([document.fonts.ready, ...[...document.images].map((i) => i.decode())]))
			await tab.locator(`#${figure}`).screenshot({ path: path.join(from, `${figure}-${look}.png`), omitBackground: true })
			await tab.close()
		}
	}
	await browser.close()
})()
