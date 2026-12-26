# ~ nekokit ~
#    /\_/\
#   ( o.o )    @Zielonyziomek
#    > ^ <     NekoKit
#   /|   |\    github.com/zielonyxiom/NekoKit
#  (_|   |_)
# ~ ~ ~
import math
from pix import *
G=ramp('FFC21A','FFF0A0','E07A08'); ST=ramp('C4C6EA','FFFFFF','8A84C0'); WD=ramp('A0522A','D88A4A'); RD=ramp('E8283C','FF8A80','A00E3C'); BL=ramp('2A7CF0','7AD0FF','1C3CC0'); GN=ramp('3CC05A','A0F080','1A7A58'); PU=ramp('8A3CF0','C890FF','5416B8'); SK=ramp('FFC9A0','FFE8CC','E08A70'); WH=ramp('F4F0FF','FFFFFF','B8AEDC'); PK=ramp('FF2AB0','FF9AE0','B00C90'); DK=ramp('4A3E60','7A6C98','2C2240'); OR=ramp('FF8A1E','FFD060','D0400C')
def star(x,y,R,r,n=5,t=-90): return [(x+math.cos(math.radians(t+i*180/n))*(R if i%2==0 else r),y+math.sin(math.radians(t+i*180/n))*(R if i%2==0 else r)) for i in range(2*n)]
def rot(p,x,y,a):
    a=math.radians(a);return [(x+(u-x)*math.cos(a)-(v-y)*math.sin(a),y+(u-x)*math.sin(a)+(v-y)*math.cos(a)) for u,v in p]
def rect(x,y,w,h): return [(x,y),(x+w,y),(x+w,y+h),(x,y+h)]
I={}
def icon(f): I[f.__name__]=f; return f
def blade(p,a,x=16,y=16,big=1):
    r=lambda q:rot([(16+(u-16)*big,16+(v-16)*big) for u,v in q],16,16,a)
    p.part(r(rect(14.7,22,2.6,8)),WD); p.part(r(rect(10.5,20,11,3)),G,2)
    b=[(13.3,20),(13.3,5),(16,1),(18.7,5),(18.7,20)];p.part(r(b),ST,2); p.part(r([(16,3),(18.7,5),(18.7,20),(16,20)]),ramp('9A94CC'),2,line=False)
@icon
def Swords(p): blade(p,45); blade(p,-45)
@icon
def Sword(p): blade(p,45)
@icon
def Ranks(p):
    p.part(rect(11,17,10,13),OR,3);p.part(rect(2,21,9,9),ramp('E8E4FF'),3);p.part(rect(21,24,9,6),ramp('E0905A'),3)
    p.part([(9,14),(8,4),(12.5,8),(16,2),(19.5,8),(24,4),(23,14)],G,3);p.px(15,10,'E8283C',2,2);p.px(15,20,'FFFFFF',2,7);p.px(14,21,'FFFFFF')
def box(p,c,rib,lid=None):
    p.part(rect(5,15,22,15),c,3);p.part(rect(3,10,26,6),lid or c,3);p.part(rect(13.5,10,5,20),rib,2)
    p.part(curve([(16,10),(9,9),(6,4),(10,2),(15,6)]),rib,2);p.part(curve([(16,10),(23,9),(26,4),(22,2),(17,6)]),rib,2)
@icon
def Rewards(p): box(p,PU,WH);p.part(curve([(16,25),(11,20),(12,17),(16,19),(20,17),(21,20)]),PK,2)
@icon
def Winter(p):
    box(p,RD,G);p.part(rect(5,21,22,3),G,2,line=False);p.part(rect(13.5,14,5,16),G,2)
    p.part([(2,9),(30,9),(30,13),(27,16),(24,12.5),(20,15),(16,12.5),(12,16),(8,12.5),(5,16),(2,13)],WH,3)
    p.part(curve([(20,7),(22,2),(28,1),(27,5),(23,8)]),GN,2);p.part(ring(19,7,2),RD,2)
def gem(p,c,edge=None):
    if edge:p.part([(1,12),(8,4),(24,4),(31,12),(16,30)],edge,2)
    a=(lambda q:[(16+(u-16)*.84,16+(v-16)*.84) for u,v in q]) if edge else (lambda q:q)
    p.part(a([(1,12),(8,4),(24,4),(31,12),(16,30)]),c,3,line=not edge)
    p.part(a([(16,29),(21,12),(30,12)]),(c[3]),line=False,flat=True);p.part(a([(16,29),(10,12),(21,12)]),(c[1]),line=False,flat=True)
    p.part(a([(2,12),(8,5),(11,5),(10,12)]),(c[0]),line=False,flat=True);p.part(a([(11,5),(20,5),(21,12),(10,12)]),(mix(c[0],c[1],.5)),line=False,flat=True)
    p.px(8,8,'FFFFFF',4,2);p.px(7,10,'FFFFFF',2,2)
@icon
def GemBlue(p): gem(p,ramp('00A8FF','6AF4FF','0060F0'))
@icon
def GemPink(p): gem(p,ramp('FF1E9A','FF9AD8','D00890'),G)
@icon
def Gear(p):
    q=[]
    for i in range(8):
        a=i*45
        for d,r in((-13,10.5),(-9,15),(9,15),(13,10.5)):q.append((16+math.cos(math.radians(a+d))*r,16+math.sin(math.radians(a+d))*r))
    m=p.part(q,ramp('B4A6E8','FFFFFF','7A62C0'),5);h=p.mask(ring(16,16,4.2));e=nd.binary_dilation(h)&~h;p.put(e,INK);p.a[h]=0
def bust(p,x,y,skin,hair,shirt,cap=None,k=1):
    p.part([(x-6*k,y+12*k),(x-5*k,y+6*k),(x+5*k,y+6*k),(x+6*k,y+12*k)],shirt,3);p.part(ring(x,y+1,5.5*k),skin,5)
    if cap:p.part(ring(x,y-.5*k,6.5*k,5.6*k,a0=180,a1=360,n=20),cap,4)
    else:p.part(hair,ramp('3A3472') if x<16 else ramp('6A2A48'),4)
    if not cap:p.px(round(x-1),round(y+1),INK,1,3);p.px(round(x+3),round(y+1),INK,1,3)
@icon
def Heroes(p):
    bust(p,21.5,16,SK,[(14,19),(15,9),(21,6),(28,9),(30,20),(27,24),(27,14),(22,11),(17,14)],ramp('F0485A'))
    p.part(rect(17,8.5,9,1.6),PK,2,line=False)
    bust(p,10,17,SK,[(1,17),(3,13),(1,10),(5,10),(5,5),(9,8),(13,4),(14,8),(18,9),(16,12),(18,16),(14,14),(11,16),(7,13),(5,19)],ramp('3A8AF0'))
@icon
def Players(p): bust(p,21.5,17,SK,None,ramp('E8283C'),ramp('F03048'),.95);bust(p,10,15,SK,None,ramp('2A6CF0'),ramp('2A7CF0'),1.05)
@icon
def Bag(p):
    p.part(limb([(11,8),(12,3),(20,3),(21,8)],[3,3]),WD,2);p.part(curve([(6,29),(4,17),(9,7),(23,7),(28,17),(26,29)]),ramp('C03040'),6)
    p.part(curve([(7,8),(25,8),(26,15),(16,19),(6,15)]),OR,4);p.part(rect(10,21,12,8),ramp('962438'),3);p.part(rect(13.5,14,5,6),G,2);p.px(15,16,INK,2,2)
@icon
def Egg(p):
    m=p.part(curve([(16,2),(25,11),(27,20),(23,28),(16,30),(9,28),(5,20),(7,11)]),WH,9)
    z=[(3,19),(7,15),(11,19),(16,14),(21,19),(25,15),(29,19)];q=z+[(x,y+4) for x,y in z[::-1]];p.part(q,G,3,line=False,clip=m)
    for y in(11,26):
        for x in(9,14,19,24):p.part([(x,y-2),(x+2,y),(x,y+2),(x-2,y)],PU,2,line=False,clip=m)
@icon
def Guild(p):
    for x in(3,22):p.part(rect(x,13,7,16),ramp('D8D0F0'),4);p.part([(x-1.5,14),(x+3.5,6),(x+8.5,14)],RD,3)
    p.part(rect(9,12,14,17),ramp('E8E0FF'),4);p.part([(7,13),(16,3),(25,13)],RD,4);p.part(ring(16,24,4,6),DK,3);p.part(rect(12,26,8,3.4),DK,3,line=False);p.part(rect(15.4,-1,1.2,5),WD,1);p.part([(17,0),(23,2),(17,4)],G,2);p.part([(13,14),(19,14),(19,18),(16,20),(13,18)],PU,2)
@icon
def Lock(p):
    p.part(limb([(9,16),(9,8),(12,4),(20,4),(23,8),(23,16)],[4,4]),ST,2);p.part(rect(5,14,22,16),G,5);p.part(ring(16,20,2.6),INK,flat=True,line=False);p.px(15,21,INK,2,5)
@icon
def Shop(p):
    p.part(rect(3,12,26,17),WD,3);p.part(rect(5,13,22,8),ramp('3A2038'),3,line=False)
    for x,c in((8,RD),(13,GN),(18,OR),(23,PU)):p.part(ring(x,18.5,3),c,3)
    p.part(rect(2,21,28,8),ramp('C8743A'),3);p.px(4,25,'8A4020',24,1)
    for i in range(6):x=1+i*5;p.part([(x+1,2),(x+5,2),(x+5,9),(x+2.5,12),(x,9)],RD if i%2==0 else WH,3)
@icon
def Orb(p):p.part(ring(16,16,14.5),ramp('7A10F0','B878FF','4C08C0'),10);p.part(star(16,16,7,1.8,4),G,3,line=False);p.px(8,7,'FFFFFF',4,2);p.px(7,9,'FFFFFF',2,3)
def chev(p,x,c):p.part([(x,3),(x+5,3),(x+15,16),(x+5,29),(x,29),(x,27),(x+7,16),(x,5)],c,flat=True)
@icon
def Fast(p):chev(p,2,rgb('8AECFF'));chev(p,15,rgb('8AECFF'))
@icon
def Bolt(p):p.part([(18,1),(27,1),(20,12),(27,12),(8,31),(13,18),(6,18)],G,3)
@icon
def Crit(p):p.part(star(16,16,15,10,8),OR,4);p.part(ring(16,16,9),ramp('FFE478'),4,line=False);p.part(rect(13,9,6,14),RD,2,line=False);p.px(15,11,'FFFFFF',2,10)
@icon
def Burst(p):p.part(star(16,16,15.5,7,8),PK,4);p.part(star(16,16,8,3.4,8),WH,3,line=False)
@icon
def Star(p):p.part(star(16,17,15,6.8),G,5)
@icon
def Spark(p):p.part(star(16,16,9,2.4,4,-45),OR,3);p.part(star(16,16,15.5,3,4),ramp('FFD84A','FFFFFF','FF9A1E'),3)
@icon
def SparkWhite(p):p.part(star(16,16,15.5,3.2,4),WH,3)
@icon
def Heart(p):p.part(curve([(16,29),(3,16),(3,7),(9,4),(16,9),(23,4),(29,7),(29,16)]),RD,6);p.px(7,8,'FFFFFF',3,2)
@icon
def Drop(p):p.part(curve([(16,2),(25,16),(23,27),(16,30),(9,27),(7,16)]),RD,7);p.px(11,18,'FFFFFF',2,4)
@icon
def Water(p):p.part(curve([(16,2),(25,16),(23,27),(16,30),(9,27),(7,16)]),ramp('28B8FF','B0F4FF','1A60E0'),7);p.line([(11,23),(16,20),(21,23)],'E0FAFF',1.6)
@icon
def Shield(p):p.part([(4,4),(16,1),(28,4),(28,17),(16,30),(4,17)],BL,5);p.part([(9,8),(16,6),(23,8),(23,16),(16,24),(9,16)],ramp('7AC8FF'),4);p.part(star(16,14,5.5,1.8,4),G,2,line=False)
@icon
def Fist(p):
    p.part(rect(9,22,13,8),RD,3);p.part(curve([(5,12),(8,7),(24,7),(27,12),(26,22),(20,25),(9,24),(5,19)]),SK,6)
    for x in(6,11,16,21):p.part(curve([(x,13),(x,5),(x+5,5),(x+5,13)]),SK,3)
    p.part(limb([(6,17),(12,19),(18,17)],[5,5]),SK,3)
@icon
def Aim(p):
    m=p.mask(ring(16,16,12))&~p.mask(ring(16,16,8));m|=p.mask(rect(14.5,0.5,3,31))|p.mask(rect(.5,14.5,31,3));m&=~p.mask(ring(16,16,3.4));p.part(m,ramp('F0D8A0'),2);p.part(ring(16,16,2),RD,2,line=False)
@icon
def Plus(p):p.part(ring(16,16,14.5),WH,7);p.part([(13,7),(19,7),(19,13),(25,13),(25,19),(19,19),(19,25),(13,25),(13,19),(7,19),(7,13),(13,13)],GN,3,line=False)
@icon
def Leaf(p):p.part(curve([(6,27),(5,14),(13,5),(27,2),(27,15),(20,25)]),GN,6);p.line([(5,29),(14,18),(23,7)],'0E5A40',1.5)
@icon
def Fire(p):p.part(curve([(16,30),(6,26),(4,17),(9,11),(11,15),(13,7),(18,1),(19,9),(24,8),(28,18),(26,26)]),ramp('FF6A1E','FF9A3A','E02818'),5);p.part(curve([(16,29),(10,25),(11,19),(16,13),(19,18),(22,20),(21,27)]),ramp('FFD23C','FFF8C0','FF9A1E'),4,line=False)
@icon
def Cross(p):p.part([(3,6),(6,3),(16,12),(26,3),(29,6),(20,16),(29,26),(26,29),(16,20),(6,29),(3,26),(12,16)],rgb('FF4A5C'),flat=True)
@icon
def Check(p):p.part([(2,17),(6,13),(12,19),(26,4),(30,8),(12,27)],rgb('5CE070'),flat=True)
@icon
def Clock(p):p.part(ring(16,16,14),WH,6);p.px(15,7,INK,2,10);p.px(15,16,INK,7,2)
@icon
def Dot(p):p.part(ring(16,16,14.5),ramp('F0384E','FF7078','B81C3A'),8);p.px(9,7,'FFFFFF',4,3);p.px(8,9,'FFFFFF',3,4)
@icon
def Token(p):
    p.part(star(16,16,15.6,13.4,8),G,4);p.part(ring(16,16,10),ramp('5416A0'),4,line=False);p.part([(9,10),(16,7),(23,10),(23,17),(16,24),(9,17)],PU,3);p.part(star(16,15,5,1.6,4),WH,2,line=False)
@icon
def Ore(p):p.part([(3,20),(6,9),(16,4),(26,7),(30,19),(24,28),(9,29)],ramp('8A86BC','DCD8F8','5C5494'),7);p.part([(11,13),(14,18),(11,24),(8,18)],ramp('6AF0FF'),2,line=False);p.part([(21,15),(24,20),(21,25),(18,20)],G,2,line=False)
@icon
def Swap(p):
    p.part([(3,12),(11,4),(11,9),(27,9),(27,14),(11,14),(11,20)],ramp('6AD0FF'),3);p.part([(29,21),(21,13),(21,18),(5,18),(5,23),(21,23),(21,29)],G,3)
@icon
def Note(p):p.part(rect(12,3,3,22),PU,2);p.part([(12,3),(27,1),(27,9),(12,11)],PU,3);p.part(ring(9,25,6,4.6),PU,4);p.part(rect(24.5,4,3,17),PU,2);p.part(ring(22,22,6,4.6),PU,4)
@icon
def Help(p):p.part(ring(16,16,14.5),BL,7);[p.px(12+2*i,8+2*j,'FFFFFF',2,2) for j,r in enumerate([' ##','#  #','   #','  #',' #','',' #']) for i,c in enumerate(r) if c=='#']
# treasures of the boss
@icon
def Beads(p):
    for i in range(12):a=math.radians(i*30+15);p.part(ring(16+math.cos(a)*10,13+math.sin(a)*10,3.1),G if i%3 else GN,3)
    p.part([(13,23),(19,23),(20,31),(12,31)],RD,2)
@icon
def Sandals(p):
    for x,y in((9,14),(22,18)):p.part(ring(x,y,6,11,20),G,4);p.part(ring(x,y,4,8.5,20),ramp('F4DCA8'),4,line=False);p.part(limb([(x-6,y),(x+1,y-6),(x+6,y+1)],[3,3,3]),RD,2)
@icon
def Belt(p):p.part(curve([(1,10),(16,6),(31,10),(31,18),(16,15),(1,18)]),DK,4);p.part(ring(16,12,7),G,4);p.part(ring(16,12,3.5),GN,3);p.part(limb([(12,17),(9,24),(11,30)],[4,4]),RD,2);p.part(limb([(20,17),(22,24),(20,30)],[4,4]),RD,2)
@icon
def Glove(p):
    for x,y in((8,8),(13,4),(18,4),(23,7)):p.part(limb([(16,18),(x,y)],[6,5]),G,3)
    p.part(limb([(18,20),(28,15)],[6,5]),G,3);p.part(ring(16,18,8),G,5);p.part(ring(16,18,3.4),RD,3);p.part(rect(10,25,12,5),ramp('5A3A8A'),3)
@icon
def Halo(p):
    p.part(star(16,15,15,10,10),G,3);m=p.mask(ring(16,15,6.5));p.put(nd.binary_dilation(m)&~m,INK);p.a[m]=0;p.part(curve([(2,28),(6,23),(11,25),(16,22),(21,25),(26,23),(30,28),(16,31)]),WH,4)
@icon
def Robe(p):p.part([(9,3),(23,3),(31,16),(26,19),(23,15),(25,30),(7,30),(9,15),(6,19),(1,16)],ramp('2C7A5A'),5);p.part([(13,3),(19,3),(18,30),(14,30)],G,2);p.part(rect(8,17,16,3),RD,2)
@icon
def Cape(p):p.part(curve([(8,4),(24,4),(27,16),(30,29),(20,27),(16,31),(11,27),(2,29),(5,15)]),PU,6);p.part(curve([(7,5),(16,2),(25,5),(22,9),(16,7),(10,9)]),WH,3);p.part(ring(16,8,3),G,2);p.part(star(17,18,5,2),G,2,line=False)
@icon
def Cloud(p):p.part([(7,14),(8,4),(13,9),(16,3),(19,9),(24,4),(25,14)],G,3);p.part([ring(8,21,7),ring(16,18,8),ring(24,21,7),ring(16,24,11,6)],WH,6);p.line([(6,22),(9,19),(11,22)],'B8AEDC',1.4);p.line([(18,21),(22,18),(24,22)],'B8AEDC',1.4)
@icon
def Horn(p):p.part(curve([(3,9),(12,13),(20,9),(29,3),(30,18),(24,25),(10,22),(4,17)]),G,6);p.part(ring(27.5,10.5,2.6,7.4,-8),RD,3);p.part(rect(11,11,3,12),PU,2);p.part([(16,24),(19,24),(18,31),(15,29)],RD,2)
def sheet(names=None,z=5,cols=12):
    names=names or list(I);W=Image.new('RGB',(cols*34*z,-(-len(names)//cols)*34*z),(60,48,110))
    for n,k in enumerate(names):
        p=Pix(32);I[k](p);i=p.image().resize((32*z,32*z),0);W.paste(i,(n%cols*34*z,n//cols*34*z),i)
    return W
if __name__=='__main__':sheet().save('../z/i.png')
