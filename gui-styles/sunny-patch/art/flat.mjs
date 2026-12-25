// node flat.mjs <out dir>  painted icons, patterns and the winter decoration as SVG, saved as see-through PNG
import p from 'puppeteer-core';import fs from 'fs'
const O=process.argv[2],K='#1c0f0a'
let n=0
const lg=(id,s,x=0,y=1)=>`<linearGradient id="${id}" x1="0" y1="0" x2="${x}" y2="${y}">${s.map((c,i)=>`<stop offset="${i/(s.length-1)}" stop-color="${c}"/>`).join('')}</linearGradient>`
const rg=(id,s,x=.38,y=.3,r=.75)=>`<radialGradient id="${id}" cx="${x}" cy="${y}" r="${r}">${s.map((c,i)=>`<stop offset="${i/(s.length-1)}" stop-color="${c}"/>`).join('')}</radialGradient>`
// one shape with a gradient: L top to bottom, R like a ball
const L=(d,c,x)=>{const i='l'+n++;return `<defs>${lg(i,c,x)}</defs><path d="${d}" fill="url(#${i})"/>`}
const R=(d,c,x,y,r)=>{const i='r'+n++;return `<defs>${rg(i,c,x,y,r)}</defs><path d="${d}" fill="url(#${i})"/>`}
const F=(d,c,o=1)=>`<path d="${d}" fill="${c}" opacity="${o}"/>`
const S=(d,c,w,o=1)=>`<path d="${d}" fill="none" stroke="${c}" stroke-width="${w}" stroke-linecap="round" stroke-linejoin="round" opacity="${o}"/>`
const el=(x,y,rx,ry=rx)=>`M${x-rx} ${y}a${rx} ${ry} 0 1 0 ${2*rx} 0a${rx} ${ry} 0 1 0 ${-2*rx} 0Z`
const clip=(d,inner)=>{const i='c'+n++;return `<defs><clipPath id="${i}"><path d="${d}"/></clipPath></defs><g clip-path="url(#${i})">${inner}</g>`}
const at=(x,y,s,r,g)=>`<g transform="translate(${x} ${y}) rotate(${r}) scale(${s})">${g}</g>`
// a round line around everything inside
const ink=(g,w=6,c=K)=>{const i='o'+n++;return `<defs><filter id="${i}" x="-20%" y="-20%" width="140%" height="140%" color-interpolation-filters="sRGB"><feGaussianBlur in="SourceAlpha" stdDeviation="${w*.62}"/><feComponentTransfer><feFuncA type="linear" slope="14" intercept="-1.1"/></feComponentTransfer><feComposite in2="SourceAlpha" operator="over" result="a"/><feFlood flood-color="${c}"/><feComposite in2="a" operator="in"/><feMerge><feMergeNode/><feMergeNode in="SourceGraphic"/></feMerge></filter></defs><g filter="url(#${i})">${g}</g>`}
const soft=(g,b)=>{const i='b'+n++;return `<defs><filter id="${i}" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="${b}"/></filter></defs><g filter="url(#${i})">${g}</g>`}
const star=(x,y,A,B,k=5,t=0)=>'M'+[...Array(k*2)].map((_,i)=>{const a=-Math.PI/2+t+i*Math.PI/k,q=i%2?B:A;return (x+Math.cos(a)*q).toFixed(1)+' '+(y+Math.sin(a)*q).toFixed(1)}).join('L')+'Z'
const shine4=(x,y,A,q=.16)=>`M${x} ${y-A}Q${x+A*q} ${y-A*q} ${x+A} ${y}Q${x+A*q} ${y+A*q} ${x} ${y+A}Q${x-A*q} ${y+A*q} ${x-A} ${y}Q${x-A*q} ${y-A*q} ${x} ${y-A}Z`
const GOLD=['#fff27a','#ffd22e','#ff9a12'],RED=['#ff6b66','#e8202e','#8f0a1c']
// ---- pieces
const coin=(x,y,r)=>F(el(x,y+r*.1,r),'#e8780c')+R(el(x,y,r),['#fffb5a','#ffd925','#ffa316'],.45,.35,.75)+L(el(x,y,r*.7),['#ffb21c','#ffe84a'])+F(el(x,y+r*.05,r*.64),'#ffd62a')+clip(el(x,y,r),F(`M${x-r*.9} ${y+r*.75}L${x+r*.55} ${y-r}h${r*.42}L${x-r*.5} ${y+r*.95}Z`,'#fffbb0',.6)+F(`M${x-r*.25} ${y+r}L${x+r} ${y-r*.42}v${r*.2}L${x} ${y+r}Z`,'#fffbb0',.6))
const coinflat=(x,y,rx,ry,h)=>L(`M${x-rx} ${y}v${h}a${rx} ${ry} 0 0 0 ${2*rx} 0v${-h}Z`,['#ff9a14','#d9620a'],1)+S(`M${x-rx} ${y+h}a${rx} ${ry} 0 0 0 ${2*rx} 0`,'#7a2f05',3.5)+R(el(x,y,rx,ry),['#fffb5a','#ffd925','#ffb01c'])+F(el(x,y,rx*.68,ry*.64),'#ffc928')
const gold5=(x,y,A)=>{const P=[...Array(10)].map((_,i)=>{const a=-Math.PI/2+i*Math.PI/5,q=i%2?A*.47:A;return [x+Math.cos(a)*q,y+Math.sin(a)*q]});return P.map((q,i)=>{const z=P[(i+1)%10];return F(`M${x} ${y}L${q}L${z}Z`,['#ffd94a','#ffa91c','#ffc52e','#ff8a10','#ffb01e','#ff7a0c','#ffa01a','#ffbe2a','#ffe886','#fff0a0'][i])}).join('')}
const rays=(cx,cy,r,k,w,c,o)=>[...Array(k)].map((_,i)=>{const a=i/k*Math.PI*2,b=a+w*Math.PI/k;return F(`M${cx} ${cy}L${cx+Math.cos(a)*r} ${cy+Math.sin(a)*r}L${cx+Math.cos(b)*r} ${cy+Math.sin(b)*r}Z`,c,o)}).join('')
// leaves made of small squares, like a picture of few pixels
const px=(rows,c,u,ox,oy)=>rows.map((r,y)=>[...r].map((k,x)=>c[k]?`<rect x="${ox+x*u}" y="${oy+y*u}" width="${u+.6}" height="${u+.6}" fill="${c[k]}"/>`:'').join('')).join('')
const LEAF=['..aab...abb..','.aabbb.abbbb.','aabbbbbbbbbbb','abbbbbbbbbbbc','abbbbcbcbbbbc','.bbbccbccbbc.','...bcwwwcb...','..bbwwwwwbb..','...bcwwwcb...','.abbccbccbbb.','abbbbcbcbbbbc','abbbbbdbbbbbc','bbbbbcdbbbbcc','.bbbcddcbbcc.','..bcc.dd.cc..','......dd.....','.......d.....','.......dd....']
const clo=(a,b,c,d,w,u,x,y)=>px(LEAF,{a,b,c,d,w},u,x,y)
const GR=['#b8ff5a','#5fe022','#2f9c16','#1f6a10','#d8ff8a'],PU=['#ffb0ff','#f03af0','#a812b8','#6a0a7a','#ffd0ff'],BL=['#c8f4ff','#5ac4ff','#1f7ae0','#1550a8','#ffffff']
const clover1=c=>ink(clo(...c,13,43.5,11),7,'#0c1408')
const arrow=(r,c)=>at(128,128,1,r,L('M-86 6A86 86 0 0 1 48 -72L62 -98L92 -34L24 -24L34 -44A54 54 0 0 0 -52 10Z',c))
const ring=c=>arrow(0,c)+arrow(180,c)
const person=(x,y,s,c)=>at(x,y,s,0,F('M-58 104C-58 50 -34 30 0 30C34 30 58 50 58 104Z',c[1])+R(el(0,-18,44,50),['#ffffff','#f4ecc8','#cdbf8a']))
const hex=(r,x=128,y=128)=>'M'+[0,60,120,180,240,300].map(a=>(x+Math.cos(a*Math.PI/180)*r).toFixed(1)+' '+(y+Math.sin(a*Math.PI/180)*r).toFixed(1)).join('L')+'Z'
const petal='M0 6C-14 -16 -62 -30 -64 -66C-66 -98 -26 -112 0 -84C26 -112 66 -98 64 -66C62 -30 14 -16 0 6Z'
const fine=(c,d)=>ink(S('M128 128C132 176 146 206 170 236',c[2],15)+[45,135,225,315].map(a=>at(128,116,1,a,R(petal,c)+S('M-40 -66C-42 -84 -24 -92 -12 -84',c[0],7,.9)+S('M0 -8V-62',c[0],5,.55))).join('')+at(128,116,1,0,F('M-10 -26H10V-10H26V10H10V26H-10V10H-26V-10H-10Z',d)),7,'#0a1a0c')
const I={
Dollar:ink(F('M112 18h34v24c34 4 54 22 58 50h-40c-4 -14 -16 -20 -34 -20c-20 0 -30 8 -30 19c0 13 14 17 40 22c40 8 68 20 68 58c0 32 -24 52 -62 57v24h-34v-24c-38 -4 -60 -25 -63 -57h41c4 17 18 25 40 25c22 0 34 -8 34 -21c0 -15 -16 -18 -46 -25c-34 -8 -62 -19 -62 -55c0 -30 22 -49 56 -53Z','#d9780a')+at(-5,-6,1,0,L('M112 18h34v24c34 4 54 22 58 50h-40c-4 -14 -16 -20 -34 -20c-20 0 -30 8 -30 19c0 13 14 17 40 22c40 8 68 20 68 58c0 32 -24 52 -62 57v24h-34v-24c-38 -4 -60 -25 -63 -57h41c4 17 18 25 40 25c22 0 34 -8 34 -21c0 -15 -16 -18 -46 -25c-34 -8 -62 -19 -62 -55c0 -30 22 -49 56 -53Z',['#fff27a','#ffc81e','#ff9a12'])),7,'#2a1404'),
Clover:clover1(GR),CloverPink:clover1(PU),CloverBlue:clover1(BL),
Clovers:ink(clo(...GR,8.6,8,72)+clo(...GR,8.6,136,72),6,'#0c1408')+ink(clo(...GR,9.4,67,40),6,'#0c1408'),
Crown:ink(L('M20 92L70 128L92 62L128 112L164 62L186 128L236 92L214 204Q128 228 42 204Z',['#fff07a','#ffc02a','#d9780c'])+R(el(20,84,13),GOLD)+R(el(92,52,13),GOLD)+R(el(164,52,13),GOLD)+R(el(236,84,13),GOLD)+S('M46 184Q128 206 210 184','#fff3a0',6,.8)+at(128,158,1,0,L('M0 -22L20 0L0 22L-20 0Z',['#ffb0c8','#e0245a']))+R(el(84,158,11),['#ffb0c8','#e0245a'])+R(el(172,158,11),['#ffb0c8','#e0245a']),7,'#2a1404'),
Rebirth:ink(ring(['#ffd06a','#ff8a1e','#d95a06']),7,'#2a1004'),
RingGreen:ink(ring(['#a8f07a','#2fae3a','#0d6a24']),7,'#06200c'),RingGold:ink(ring(['#fff07a','#ffb52a','#d9780c']),7,'#2a1404'),
Up:ink(L('M128 18L226 122Q232 136 214 136H172V222Q172 236 158 236H98Q84 236 84 222V136H42Q24 136 30 122Z',['#fff48a','#ffd02a','#ff9410'])+S('M128 40L58 116M104 134V214','#fffbd0',9,.7),8,'#2a1404'),
Book:ink(L('M14 66L128 92L242 66V198L128 226L14 198Z',['#8a5a2e','#5a3618'])+L('M28 52C64 40 108 46 128 72V206C104 184 66 180 28 188Z',['#fffdf0','#e8dcb8'],1)+L('M228 52C192 40 148 46 128 72V206C152 184 190 180 228 188Z',['#f4ead0','#fffdf0'],1)+S('M46 82Q82 74 110 92M46 108Q82 100 110 118M46 134Q82 126 110 144M210 82Q174 74 146 92M210 108Q174 100 146 118M210 134Q174 126 146 144','#b8a478',6),7,'#1a1008'),
Clans:ink(person(170,128,1.02,['','#5a5e66']),7,'#08090a')+ink(person(92,122,1.12,['','#33363c']),7,'#08090a'),
Sun:ink([...Array(12)].map((_,i)=>at(128,128,1,i*30,F('M-17 -76L0 -118L17 -76Z',i%2?'#ffb41e':'#ffd22e'))).join('')+R(el(128,128,80),['#fff48a','#ffc42a','#ff9a1a']),5,'#c8640a'),
MoonDay:ink(R('M150 26C86 30 44 78 46 134C48 190 94 232 150 230C180 228 204 216 220 196C170 200 128 166 128 116C128 78 146 44 176 32Q164 26 150 26Z',['#ffffff','#c8d4ff','#7a8ce0']),7,'#1a2050'),
Jack:ink(S('M128 70C124 44 140 34 164 34','#4a8a2a',18)+R(el(76,146,58,76),['#ffb04a','#f07a12','#b04a06'])+R(el(180,146,58,76),['#ffb04a','#f07a12','#b04a06'])+R(el(128,146,62,82),['#ffc06a','#ff8a1e','#c85a08'])+F('M54 112L112 140L66 152ZM202 112L144 140L190 152ZM46 164L80 176L92 164L112 182L128 168L144 182L164 164L176 176L210 164C196 214 60 214 46 164Z','#2a0e04')+F('M66 126L96 140L72 146ZM190 126L160 140L184 146Z','#ffd23a'),7,'#1c0a04'),
Hood:ink(L('M136 12C110 60 78 120 66 226L104 244L128 214L154 244L196 222C184 130 160 70 136 12Z',['#3a5a50','#16302a'])+R(el(130,136,40,52),['#16241f','#050908'])+F(el(116,128,9,13),'#e8fff4')+F(el(144,128,9,13),'#e8fff4')+F(el(130,158,8,12),'#e8fff4'),6,'#040807'),
Gift:S('M128 84C104 38 66 44 74 66C80 82 108 84 128 84C148 84 176 82 182 66C190 44 152 38 128 84','#fff',15)+F('M36 88h84v42h-84ZM136 88h84v42h-84ZM50 142h70v78h-60q-10 0 -10 -10ZM136 142h70v68q0 10 -10 10h-60Z','#fff'),
Clock:ink(F(el(128,128,96),'#fff')+S(el(128,128,92),'#c8ccd4',8)+S('M128 74V130L160 152','#26282e',17),8,'#101216'),
Alarm:ink(at(128,128,1,0,F(el(-58,-74,30),'#e8323a')+F(el(58,-74,30),'#e8323a'))+R(el(128,136,92),['#ff6a5c','#d01c2a'])+F(el(128,136,68),'#fff')+S('M128 94V138L152 154','#26282e',14),7,'#140406'),
Egg:ink(R('M128 18C186 18 222 104 222 154C222 210 180 240 128 240C76 240 34 210 34 154C34 104 70 18 128 18Z',['#ffffff','#ffe8c8','#e0a86a'])+clip('M128 18C186 18 222 104 222 154C222 210 180 240 128 240C76 240 34 210 34 154C34 104 70 18 128 18Z',F(el(88,92,24,30),'#ff6ad0')+F(el(174,130,28,34),'#7a8cff')+F(el(102,188,30,26),'#5ce08a')+F(el(150,56,15),'#ffc42a')),7,'#1a0e08'),
Heart:F('M128 222C40 160 22 116 30 82C42 38 104 32 128 80C152 32 214 38 226 82C234 116 216 160 128 222Z','#fff'),
Question:F('M76 92C76 50 100 28 132 28C168 28 190 50 190 82C190 124 146 122 146 164H108C108 112 150 116 150 84C150 70 142 62 131 62C118 62 112 72 112 92ZM106 184h42v42h-42Z','#fff'),
CloverBig:fine(['#c8ff8a','#4cd22a','#157a1a'],'#d8ff9a'),CloverIce:fine(['#e8fcff','#5cbcff','#1a5cd8'],'#e8ffff'),
Roll:ink(L('M128 24L214 74V174L128 232L42 174V74Z',['#e85a4a','#a81c1c'])+L('M128 24L214 74L128 124L42 74Z',['#ff8a7a','#e8443a'])+F(el(128,74,14,9),'#fff')+F(el(82,130,10,13)+el(72,170,10,13)+el(96,170,10,13)+el(174,150,10,13),'#fff'),7,'#1a0606'),
}
const T={}
T.Hex=[512,512,F(hex(250,256,256),'#fff')]
T.HexLine=[512,512,`<path d="${hex(226,256,256)}" fill="none" stroke="#fff" stroke-width="16" stroke-linejoin="round" opacity=".9"/>`+soft(`<path d="${hex(226,256,256)}" fill="none" stroke="#fff" stroke-width="22"/>`,9)]
T.Rays=[512,512,`<defs><radialGradient id="rm"><stop offset="0" stop-color="#fff"/><stop offset=".55" stop-color="#fff" stop-opacity=".75"/><stop offset="1" stop-color="#fff" stop-opacity="0"/></radialGradient><mask id="m"><rect width="512" height="512" fill="url(#rm)"/></mask></defs><g mask="url(#m)">${[...Array(26)].map((_,i)=>{const a=i/26*Math.PI*2+(i*37%11)*.012,w=.035+(i*53%7)*.012,r=190+(i*71%9)*9;return F(`M256 256L${256+Math.cos(a-w)*r} ${256+Math.sin(a-w)*r}L${256+Math.cos(a+w)*r} ${256+Math.sin(a+w)*r}Z`,'#fff')}).join('')}</g>`]
T.Glow=[256,256,`<defs>${'<radialGradient id="gl"><stop offset="0" stop-color="#fff"/><stop offset=".45" stop-color="#fff" stop-opacity=".45"/><stop offset="1" stop-color="#fff" stop-opacity="0"/></radialGradient>'}</defs><rect width="256" height="256" fill="url(#gl)"/>`]
T.Shell=[512,384,(()=>{let o='',g=7;const q=()=>(g=(g*16807)%2147483647)/2147483647;for(let y=-1;y<9;y++)for(let x=-1;x<11;x++){const X=x*52+(y%2?26:0)+q()*16,Y=y*46+q()*14,r=26+q()*12,p=[...Array(6)].map((_,i)=>{const a=i*Math.PI/3+q()*.5,z=r*(.75+q()*.4);return (X+Math.cos(a)*z).toFixed(1)+' '+(Y+Math.sin(a)*z).toFixed(1)});o+=F('M'+p.join('L')+'Z','#fff',(.1+q()*.45).toFixed(2))}return o})()]
const b=await p.launch({executablePath:process.env.CHROME||'/usr/bin/google-chrome',args:['--no-sandbox']}),pg=await b.newPage()
fs.mkdirSync(O+'/tex',{recursive:true})
const shot=async(f,w,h,svg)=>{await pg.setViewport({width:w,height:h});await pg.setContent(`<style>*{margin:0}body{background:transparent;overflow:hidden}svg{display:block}</style><svg xmlns="http://www.w3.org/2000/svg" width="${w}" height="${h}" viewBox="0 0 ${w} ${h}">${svg}</svg>`);await pg.screenshot({path:f,omitBackground:true})}
for(const k in I)await shot(`${O}/${k}.png`,256,256,I[k])
for(const k in T)await shot(`${O}/tex/${k}.png`,...T[k])
await b.close()
