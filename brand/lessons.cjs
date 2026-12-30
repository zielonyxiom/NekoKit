// ~ nekokit ~
//            z  z
//    /\_/\  z _____
//   ( -.- )__/     \   @Zielonyziomek
//    \_________)_)__)  NekoKit
//                      github.com/zielonyxiom/NekoKit
// ~ ~ ~
// The wrong and right pictures of the guides.   node brand/lessons.cjs <folder with Fredoka.ttf> <folder with front.jpg and back.jpg>
const { chromium } = require("playwright")
const fs = require("fs")
const path = require("path")
const { pathToFileURL } = require("url")

;(async () => {
	const page = path.join(__dirname, ".lessons.tmp.html")
	fs.writeFileSync(page, fs.readFileSync(path.join(__dirname, "lessons.html"), "utf8").replaceAll("FONTS", pathToFileURL(path.resolve(process.argv[2])).href).replaceAll("HUT", pathToFileURL(path.resolve(process.argv[3])).href))
	const browser = await chromium.launch({ args: ["--allow-file-access-from-files"] })
	const tab = await browser.newPage({ viewport: { width: 1140, height: 900 }, deviceScaleFactor: 1.6 })
	tab.on("pageerror", (e) => console.log("ERR", e.message))
	await tab.goto(pathToFileURL(page).href)
	await tab.waitForTimeout(800)
	const out = path.join(__dirname, "../docs/pictures")
	for (const id of ["window", "reward", "phone", "value", "holes"]) await tab.locator("#" + id).screenshot({ path: path.join(out, id + ".png") })
	await browser.close()
	fs.unlinkSync(page)
})()
