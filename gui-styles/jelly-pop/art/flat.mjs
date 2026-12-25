// node flat.mjs <out dir>  flat icons and patterns, drawn as SVG, saved as see-through PNG
import p from 'puppeteer-core';import fs from 'fs'
const O=process.argv[2],K='#0e0a17'
const g=(id,a,b,c)=>`<linearGradient id="${id}" x1="0" y1="0" x2=".25" y2="1"><stop offset="0" stop-color="${a}"/>${c?`<stop offset=".5" stop-color="${c}"/>`:''}<stop offset="1" stop-color="${b}"/></linearGradient>`
// one shape: thick ink line, gradient fill, a light rim inside
let n=0;const sh=(d,a,b,w=22,c,rim=.55)=>{const i='g'+n++;return `<defs>${g(i,a,b,c)}<clipPath id="c${i}"><path d="${d}"/></clipPath></defs><path d="${d}" fill="none" stroke="${K}" stroke-width="${w}" stroke-linejoin="round"/><path d="${d}" fill="url(#${i})"/><g clip-path="url(#c${i})"><path d="${d}" fill="none" stroke="#fff" stroke-opacity="${rim}" stroke-width="9" transform="translate(3 4)"/></g>`}
const el=(x,y,rx,ry=rx)=>`M${x-rx} ${y}a${rx} ${ry} 0 1 0 ${2*rx} 0a${rx} ${ry} 0 1 0 ${-2*rx} 0Z`
const star=(x,y,R,r,k=5)=>'M'+[...Array(k*2)].map((_,i)=>{const a=-Math.PI/2+i*Math.PI/k,q=i%2?r:R;return (x+Math.cos(a)*q).toFixed(1)+' '+(y+Math.sin(a)*q).toFixed(1)}).join('L')+'Z'
const paw=(a,b)=>[[52,118,25,33],[100,66,26,36],[156,66,26,36],[204,118,25,33]].map(q=>sh(el(...q),a,b,24)).join('')+sh('M128 122C168 122 200 168 196 196C192 222 164 216 128 216C92 216 64 222 60 196C56 168 88 122 128 122Z',a,b,24)
const I={
Bolt:sh('M150 18L62 138L112 142L78 238L198 104L142 100L176 24Z','#ffe95a','#ff9d14',22),
Moon:sh('M150 24C92 28 34 72 34 138C34 198 82 236 136 234C174 232 202 212 216 184C170 200 122 180 112 134C104 90 122 48 150 24Z','#62c4ff','#1f5df0',22)+sh(star(176,92,34,13,4),'#fff27a','#ffb21c',18)+sh(star(214,140,22,9,4),'#fff27a','#ffb21c',16),
Paw:paw('#ffb35c','#e8641c'),PawDark:paw('#b0763f','#5e3a1e'),
ArrowRight:sh('M22 88Q24 80 34 80L118 80L108 36Q110 20 126 28L230 116Q240 128 230 140L126 228Q110 236 108 220L118 176L34 176Q24 176 22 168Z','#ff3a30','#e00012',20,null,.35),
ArrowDown:sh('M98 30Q100 22 110 22L146 22Q156 22 158 30L158 112L206 100Q226 100 220 118L142 226Q128 240 114 226L36 118Q30 100 50 100L98 112Z','#ffffff','#dfe6f2',20,null,0),
Check:sh(el(128,128,98),'#c8ff3a','#35c81e',22)+`<path d="M82 132L116 164L178 98" fill="none" stroke="${K}" stroke-width="44" stroke-linecap="round" stroke-linejoin="round"/><path d="M82 132L116 164L178 98" fill="none" stroke="#fff" stroke-width="24" stroke-linecap="round" stroke-linejoin="round"/>`,
Star:sh('M128 24L160 92L234 102L180 154L194 228L128 192L62 228L76 154L22 102L96 92Z','#ffffff','#e6ecf7',20,null,0),
Lens:`<circle cx="112" cy="112" r="62" fill="none" stroke="#fff" stroke-width="24"/><path d="M160 160L214 214" stroke="#fff" stroke-width="28" stroke-linecap="round"/>`,
Shrink:['','rotate(90 128 128)','rotate(180 128 128)','rotate(270 128 128)'].map(t=>`<path transform="${t}" d="M44 44L92 92M104 44L104 104L44 104" fill="none" stroke="#fff" stroke-width="24" stroke-linecap="round" stroke-linejoin="round"/>`).join(''),
Back:`<path d="M160 44L80 128L160 212" fill="none" stroke="${K}" stroke-width="72" stroke-linecap="round" stroke-linejoin="round"/><path d="M160 44L80 128L160 212" fill="none" stroke="#fff" stroke-width="40" stroke-linecap="round" stroke-linejoin="round"/>`,
Thumb:sh('M30 118L74 118L74 222L30 222ZM88 118L128 34Q160 30 158 66L150 104L212 104Q232 108 228 130L208 208Q202 222 186 222L88 222Z','#ffffff','#dfe6f2',18,null,0),
Bell:sh('M128 28Q142 28 143 42Q192 56 194 116Q194 160 216 182L40 182Q62 160 62 116Q64 56 113 42Q114 28 128 28ZM102 196L154 196Q150 224 128 224Q106 224 102 196Z','#ffffff','#dfe6f2',18,null,0),
Friends:sh('M128 128M24 214Q24 146 82 146Q140 146 140 214ZM116 214','#ffffff','#dfe6f2',18,null,0)+sh(el(82,96,38),'#ffffff','#dfe6f2',18,null,0)+sh('M152 214Q150 170 134 152Q146 142 172 142Q232 142 232 214Z','#ffffff','#dfe6f2',18,null,0)+sh(el(174,96,36),'#ffffff','#dfe6f2',18,null,0),
Swoop:`<path d="M34 214C40 130 96 84 166 92" fill="none" stroke="${K}" stroke-width="56"/><path d="M150 34L236 100L146 158Z" fill="${K}" stroke="${K}" stroke-width="26" stroke-linejoin="round"/><path d="M34 206C42 134 98 88 166 94" fill="none" stroke="#ff2420" stroke-width="32"/><path d="M152 40L230 100L148 152Z" fill="#ff2420"/>`,
Gear:sh('M110 22L146 22L152 54L176 64L204 46L228 72L210 100L220 124L236 128L236 150L206 156L194 180L212 206L186 230L158 212L146 234L110 234L102 206L78 194L50 212L26 186L44 158L34 134L20 128L20 108L50 102L62 78L46 52L70 28L98 46Z','#f3f7ff','#a9b6cc',20)+sh(el(128,130,34),'#5b667c','#39425a',16,null,0),
}
// patterns: [w,h,svg]
const T={}
const s=(x,y,X,Y)=>`<path d="M${x} ${y}L${X} ${Y}" stroke="#000" stroke-width="5" stroke-linecap="round"/>`
T.Diamonds=[176,176,[[12,12,1],[100,12,0],[12,100,0],[100,100,1]].map(([x,y,d])=>d?s(x,y,x+64,y+64):s(x+64,y,x,y+64)).join('')]
T.Marks=[88,88,`<path d="M22 24V62H60" fill="none" stroke="#000" stroke-width="6"/>`]
const cone=(cx,cy,R,k,w,off)=>[...Array(k)].map((_,i)=>{const a=(i*2/k+off)*Math.PI,b=a+w*Math.PI/k*(1+.25*Math.sin(i*2.4));return `M${cx} ${cy}L${cx+Math.cos(a)*R} ${cy+Math.sin(a)*R}L${cx+Math.cos(b)*R} ${cy+Math.sin(b)*R}Z`}).join('')
T.Rays=[512,512,`<defs><radialGradient id="r"><stop offset="0" stop-color="#fff" stop-opacity="1"/><stop offset=".55" stop-color="#fff" stop-opacity=".75"/><stop offset="1" stop-color="#fff" stop-opacity="0"/></radialGradient></defs><path d="${cone(256,256,256,9,1.05,.06)}" fill="url(#r)" />`]
T.Waves=[1024,128,[0,1,2,3,4,5].map(i=>{const x=-120+i*190;return `<path d="M${x} 128C${x+60} 20 ${x+260} 70 ${x+420} -10L${x+560} -10C${x+400} 90 ${x+200} 40 ${x+120} 128Z" fill="#fff" fill-opacity="${.45+.25*(i%2)}"/>`}).join('')]
T.Streaks=[512,256,[...Array(26)].map((_,i)=>{const t=i/26,y=-60+i*17,q=Math.abs(Math.sin(i*5.3));return `<path d="M-20 ${y+90}Q${250} ${y+20+q*30} 540 ${y-60}" fill="none" stroke="#fff" stroke-width="${1.2+q*5}" stroke-opacity="${(.25+.6*Math.abs(Math.sin(i*2.1)))}"/>`}).join('')]
T.Glow=[256,256,`<defs><radialGradient id="r">${[0,.2,.4,.6,.8,1].map(t=>`<stop offset="${t}" stop-color="#fff" stop-opacity="${((1-t)**1.8).toFixed(3)}"/>`).join('')}</radialGradient></defs><rect width="256" height="256" fill="url(#r)"/>`]
T.Soft=[128,128,`<defs><filter id="b" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="9"/></filter></defs><rect x="24" y="24" width="80" height="80" rx="16" fill="#fff" filter="url(#b)"/>`]
T.Shine=[512,128,`<defs><linearGradient id="r" x1="0" x2="0" y1="0" y2="1"><stop offset="0" stop-color="#fff" stop-opacity=".85"/><stop offset="1" stop-color="#fff" stop-opacity=".25"/></linearGradient></defs>`+[[120,46],[176,14],[300,70],[384,20],[430,90]].map(([x,w])=>`<path d="M${x+22} 0h${w}L${x+w} 128h${-w}Z" fill="url(#r)"/>`).join('')]
T.Spark=[256,256,`<defs><filter id="b" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="7"/></filter><radialGradient id="r"><stop offset="0" stop-color="#fff"/><stop offset=".45" stop-color="#fff" stop-opacity=".9"/><stop offset="1" stop-color="#b14dff" stop-opacity="0"/></radialGradient></defs><rect width="256" height="256" fill="#1c1430"/><path d="${cone(128,128,190,12,.8,.03)}" fill="url(#r)" filter="url(#b)"/><path d="${cone(128,128,170,17,.35,.2)}" fill="url(#r)"/>`]
const blob=(x,y,r,c)=>`<circle cx="${x}" cy="${y}" r="${r}" fill="${c}" filter="url(#b)"/>`
const blur=d=>`<defs><filter id="b" x="-100%" y="-100%" width="300%" height="300%"><feGaussianBlur stdDeviation="${d}"/></filter></defs>`
T.Sunset=[512,328,blur(46)+`<rect width="512" height="328" fill="#f0a045"/>`+blob(40,40,90,'#e2b84a')+blob(300,40,110,'#e88f86')+blob(400,170,130,'#ee55b8')+blob(506,250,70,'#f5148f')+blob(200,290,90,'#ffe21c')+blob(60,250,80,'#ffb03a')+blob(500,20,60,'#dd9152')+blob(350,300,60,'#ffa95e')]
T.Rainbow=[256,256,blur(20)+[['#ff3b30',-70],['#ff9f1c',-20],['#f7e01c',30]].map(()=>'' ).join('')+`<foreignObject width="256" height="256"><div xmlns="http://www.w3.org/1999/xhtml" style="width:256px;height:256px;background:conic-gradient(from 200deg at 50% 50%,#ffe04a,#ff9d2e,#ff4a3a,#ff6f61,#35d6b0,#3b8cff,#a43bff,#ff4fc0,#7bdc3a,#ffe04a)"></div></foreignObject>`]
const b=await p.launch({executablePath:'/usr/bin/google-chrome',args:['--no-sandbox']}),pg=await b.newPage()
fs.mkdirSync(O+'/tex',{recursive:true})
const shot=async(f,w,h,svg)=>{await pg.setViewport({width:w,height:h});await pg.setContent(`<style>*{margin:0}body{background:transparent;overflow:hidden}svg{display:block}</style><svg xmlns="http://www.w3.org/2000/svg" width="${w}" height="${h}" viewBox="0 0 ${w} ${h}">${svg}</svg>`);await pg.screenshot({path:f,omitBackground:true})}
for(const k in I)await shot(`${O}/${k}.png`,256,256,I[k])
for(const k in T)await shot(`${O}/tex/${k}.png`,...T[k])
await b.close()
