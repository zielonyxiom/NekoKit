# ~ nekokit ~
#    /\_/\
#   ( o.o )    @Zielonyziomek
#    > ^ <     NekoKit
#   /|   |\    github.com/zielonyxiom/NekoKit
#  (_|   |_)
# ~ ~ ~
# ink: small helpers to model an icon in Blender (pip install bpy) and draw it with one light and a thick outline
import bpy,bmesh,math,sys,random
import numpy as np
from mathutils import Vector as V,Matrix as M,Euler
from PIL import Image,ImageFilter
pi=math.pi
OUT,WANT=sys.argv[1],sys.argv[2];PX=int(sys.argv[3]) if len(sys.argv)>3 else 512
def hx(h):return tuple(int(h[i:i+2],16)/255 for i in(0,2,4))
def lin(c):return tuple(x/12.92 if x<=.04045 else((x+.055)/1.055)**2.4 for x in c)+(1,)
def mixc(a,b,t):return tuple(x+(y-x)*t for x,y in zip(a,b))
def reset():
    global S,MT,OB,INKW
    bpy.ops.wm.read_factory_settings(use_empty=True);S=bpy.context.scene;MT={};OB=[];INKW=.03
    S.render.engine='CYCLES';S.cycles.samples=16;S.cycles.use_denoising=False;S.cycles.max_bounces=0;S.cycles.transparent_max_bounces=64
    S.render.film_transparent=True;S.view_settings.view_transform='Standard';S.render.image_settings.file_format='PNG';S.render.image_settings.color_mode='RGBA'
def mat(c):
    if c in MT:return MT[c]
    m=bpy.data.materials.new(c);m.use_nodes=True;n,l=m.node_tree.nodes,m.node_tree.links;n.clear()
    b=hx(c);lum=sum(b)/3
    g=n.new('ShaderNodeNewGeometry');t=n.new('ShaderNodeVectorTransform');t.vector_type='NORMAL';t.convert_from='WORLD';t.convert_to='CAMERA'
    d=n.new('ShaderNodeVectorMath');d.operation='DOT_PRODUCT';L=V((-.45,.75,-.5)).normalized();d.inputs[1].default_value=L
    a=n.new('ShaderNodeMath');a.operation='MULTIPLY_ADD';a.inputs[1].default_value=.5;a.inputs[2].default_value=.5
    r=n.new('ShaderNodeValToRGB');e=r.color_ramp.elements
    dk=mixc(tuple(x*.42 for x in b),(.16,.05,.30),.18);md=tuple(x*.76 for x in b);hi=mixc(b,(1,1,.93),.30)
    e[0].position=.16;e[0].color=lin(dk);e[1].position=.42;e[1].color=lin(md)
    for p,c2 in((.60,b),(.80,mixc(b,(1,1,.95),.05)),(.93,hi)):x=e.new(p);x.color=lin(c2)
    o=n.new('ShaderNodeOutputMaterial');em=n.new('ShaderNodeEmission')
    l.new(g.outputs['Normal'],t.inputs[0]);l.new(t.outputs[0],d.inputs[0]);l.new(d.outputs['Value'],a.inputs[0]);l.new(a.outputs[0],r.inputs[0]);l.new(r.outputs[0],em.inputs[0]);l.new(em.outputs[0],o.inputs[0])
    MT[c]=m;return m
def ink():
    if 'INK' in MT:return MT['INK']
    m=bpy.data.materials.new('INK');m.use_nodes=True;n,l=m.node_tree.nodes,m.node_tree.links;n.clear()
    g=n.new('ShaderNodeNewGeometry');x=n.new('ShaderNodeMixShader');tr=n.new('ShaderNodeBsdfTransparent');em=n.new('ShaderNodeEmission');em.inputs[0].default_value=lin((.055,.04,.09));o=n.new('ShaderNodeOutputMaterial')
    l.new(g.outputs['Backfacing'],x.inputs[0]);l.new(tr.outputs[0],x.inputs[1]);l.new(em.outputs[0],x.inputs[2]);l.new(x.outputs[0],o.inputs[0]);MT['INK']=m;return m
def T(p=(0,0,0),r=(0,0,0),s=1):
    s=(s,)*3 if isinstance(s,(int,float)) else s
    return M.Translation(p)@Euler(r).to_matrix().to_4x4()@M.Diagonal((*s,1))
G=[M()]
class at:
    def __init__(s,*a,**k):s.m=T(*a,**k)
    def __enter__(s):G.append(G[-1]@s.m)
    def __exit__(s,*a):G.pop()
def put(bm,c,line=1,smooth=False):
    bm.transform(G[-1]);
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces[:]);me=bpy.data.meshes.new('m');bm.to_mesh(me)
    if smooth:me.shade_smooth()
    me.materials.append(mat(c));o=bpy.data.objects.new('o',me);S.collection.objects.link(o);OB.append(o)
    if line:
        w=INKW*line;b2=bm;b2.normal_update()
        mv=[(v,v.normal*w*min(v.calc_shell_factor(),1.9)) for v in b2.verts]
        for v,d in mv:v.co+=d
        me=bpy.data.meshes.new('i');b2.to_mesh(me);me.materials.append(ink());o=bpy.data.objects.new('i',me);S.collection.objects.link(o)
    bm.free()
def box(sz,p=(0,0,0),c='FFFFFF',r=(0,0,0),bev=.05,line=1,seg=1,taper=1):
    bm=bmesh.new();bmesh.ops.create_cube(bm,size=1)
    for v in bm.verts:
        k=taper if v.co.z<0 else 1
        v.co=V((v.co.x*sz[0]*k,v.co.y*sz[1]*k,v.co.z*sz[2]))
    if bev:bmesh.ops.bevel(bm,geom=bm.edges[:],offset=min(bev,min(sz)*.45),segments=seg,affect='EDGES')
    bm.transform(T(p,r));put(bm,c,line)
def cyl(r1,h,p=(0,0,0),c='FFFFFF',r=(0,0,0),r2=None,n=20,bev=0,line=1,smooth=False):
    bm=bmesh.new();bmesh.ops.create_cone(bm,cap_ends=True,segments=n,radius1=r1,radius2=r1 if r2 is None else r2,depth=h)
    if bev:bmesh.ops.bevel(bm,geom=[e for e in bm.edges if e.calc_face_angle(0)>.9],offset=bev,segments=1,affect='EDGES')
    bm.transform(T(p,r));put(bm,c,line,smooth)
def ball(s,p=(0,0,0),c='FFFFFF',r=(0,0,0),sub=2,line=1,smooth=False,cut=None):
    bm=bmesh.new();bmesh.ops.create_icosphere(bm,subdivisions=sub,radius=1);s=(s,)*3 if isinstance(s,(int,float)) else s
    if cut:cut(bm)
    bm.transform(T(p,r,s));put(bm,c,line,smooth)
def tor(R,r,p=(0,0,0),c='FFFFFF',rot=(0,0,0),n=32,k=8,line=1,smooth=True):
    bm=bmesh.new();vs=[[bm.verts.new(((R+r*math.cos(b*2*pi/k))*math.cos(a*2*pi/n),(R+r*math.cos(b*2*pi/k))*math.sin(a*2*pi/n),r*math.sin(b*2*pi/k))) for b in range(k)] for a in range(n)]
    for a in range(n):
        for b in range(k):bm.faces.new((vs[a][b],vs[(a+1)%n][b],vs[(a+1)%n][(b+1)%k],vs[a][(b+1)%k]))
    bm.transform(T(p,rot));put(bm,c,line,smooth)
def rod(a,b,r,c,n=10,line=1):
    a,b=V(a),V(b);q=(b-a).to_track_quat('Z','Y').to_euler();cyl(r,(b-a).length,tuple((a+b)/2),c,tuple(q),n=n,bev=r*.3,line=line,smooth=False)
def lathe(prof,c,p=(0,0,0),r=(0,0,0),n=24,line=1,smooth=False,s=1,wob=None):
    bm=bmesh.new();R=[]
    for q,z in prof:
        if q<1e-4:R.append([bm.verts.new((0,0,z))])
        else:R.append([bm.verts.new((math.cos(k*2*pi/n)*q*(wob(k,z) if wob else 1),math.sin(k*2*pi/n)*q*(wob(k,z) if wob else 1),z)) for k in range(n)])
    for A,B in zip(R,R[1:]):
        for k in range(n):
            f=[A[k%len(A)],A[(k+1)%len(A)],B[(k+1)%len(B)],B[k%len(B)]];f=list(dict.fromkeys(f))
            if len(f)>2:bm.faces.new(f)
    if len(R[0])>1:bm.faces.new(R[0][::-1])
    if len(R[-1])>1:bm.faces.new(R[-1])
    bm.transform(T(p,r,s));put(bm,c,line,smooth)
def slab(pts,d,c,p=(0,0,0),r=(0,0,0),bev=.05,line=1,s=1):  # flat shape in x/z, thick along y
    bm=bmesh.new();a=[bm.verts.new((x,-d/2,z)) for x,z in pts];f=bm.faces.new(a);e=bmesh.ops.extrude_face_region(bm,geom=[f]);bmesh.ops.translate(bm,verts=[v for v in e['geom'] if isinstance(v,bmesh.types.BMVert)],vec=(0,d,0))
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces[:])
    if bev:bmesh.ops.bevel(bm,geom=[e for e in bm.edges if e.calc_face_angle(0)>1.2 and abs(e.verts[0].co.y-e.verts[1].co.y)<1e-5],offset=bev,segments=1,affect='EDGES')
    bm.transform(T(p,r,s));put(bm,c,line)
def ell(rx,rz,n=20,a0=0,a1=2*pi,cx=0,cz=0):return[(cx+math.cos(a0+(a1-a0)*k/n)*rx,cz+math.sin(a0+(a1-a0)*k/n)*rz) for k in range(n)]
# ---- the things. Front is -y, up is z.
def eyes(x,y,z,s=1,c='15131F'):
    for q in(-1,1):ball((.11*s,.07*s,.15*s),(x*q,y,z),c,line=.3,smooth=True);ball(.045*s,(x*q-.035*s,y-.07*s,z+.06*s),'FFFFFF',line=0,smooth=True)
def B(s,p,c,**k):ball(s,p,c,sub=3,smooth=True,**k)
def leafy(p,n=5,h=.7,w=.16,c='3FA82E',spread=.5,r=(0,0,0)):
    with at(p,r):
        for k in range(n):
            a=k*2*pi/n+.3;box((w,w*.7,h),(math.cos(a)*spread*h*.35,math.sin(a)*spread*h*.35,h*.42),(c,'6CCB3A')[k%2],(math.sin(a)*-spread,math.cos(a)*spread,0),bev=w*.3)
def blob(pts,c,n=8,**k):lathe(pts,c,n=n,**k)
def carrot():
    with at(r=(0,.42,0)):
        blob([(0,-1.5),(.16,-1.4),(.36,-.6),(.52,.35),(.44,.62),(0,.66)],'FF8A1E',n=7)
        for z,x in((-.7,.2),(-.1,-.2),(.3,.15)):box((.34,.08,.07),(x,-.44-.05*z,z),'E06A0A',bev=.02,line=0)
        leafy((0,0,.6),6,.95)
def corn():
    with at(r=(0,.35,0)):
        blob([(0,-1.2),(.4,-1.0),(.5,-.2),(.42,.7),(.2,1.15),(0,1.2)],'FFC41E',n=10)
        for z in range(-7,9,2):
            for a in range(-3,4):q=a*.36;w=.46-.02*abs(z);box((.15,.1,.2),(math.sin(q)*w,-math.cos(q)*w,z*.12),'FFE04A',(0,0,q),bev=.04,line=0)
        for x in(-1,1):
            with at((.36*x,-.06,-.35),(0,.22*x,.0)):blob([(0,-1.0),(.34,-.8),(.38,.1),(.16,.95),(0,1.2)],('2F8F2A','46B23A')[x>0],n=7)
def pumpkin():
    lathe([(.3,-.86),(.86,-.6),(1.12,0),(.92,.55),(.3,.78),(0,.7)],'FF9A2A',n=20,wob=lambda k,z:1 if k%4 else .88)
    box((.26,.26,.5),(.05,0,.95),'3E9A2E',(0,.25,0),bev=.05);box((.5,.4,.08),(-.3,-.1,.86),'5CC23A',(0,-.3,0),bev=.03)
def melon():
    with at(r=(.0,.5,.2)):
        lathe([(0,-1.25),(.5,-1.12),(.86,-.6),(.94,0),(.86,.6),(.5,1.12),(0,1.25)],'CDEB8A',n=16)
        for k in range(8):
            a=k*pi/4+.2
            for z0,z1,r0,r1 in((-1.1,-.6,.52,.87),(-.6,0,.87,.95),(0,.6,.95,.87),(.6,1.1,.87,.52)):rod((math.cos(a)*r0,math.sin(a)*r0,z0),(math.cos(a)*r1,math.sin(a)*r1,z1),.075,'5DAA36',line=.2)
def grapes():
    g=random.Random(2)
    for r,z,n in((.62,.55,6),(.66,.05,6),(.48,-.45,5),(.28,-.9,3),(0,-1.25,1)):
        for k in range(n):a=k*2*pi/n+z*3;ball(.36,(math.cos(a)*r,math.sin(a)*r,z),('9AD04A','B4E26A','82BC3A')[k%3],(g.random(),g.random(),0),sub=2)
    rod((0,0,.7),(.1,0,1.35),.09,'8A5A2A');box((.7,.12,.5),(-.35,-.3,1.0),'3FA82E',(0,.4,0),bev=.05)
def custard():
    def bump(bm):
        for v in bm.verts:v.co*=1+.09*(math.sin(v.co.x*15)*math.sin(v.co.z*15)*math.cos(v.co.y*15))
    ball((1.0,.95,.95),(0,0,-.15),'F0EC9A',sub=4,cut=bump);rod((0,0,.7),(-.12,0,1.15),.1,'6A4A22');box((.75,.1,.42),(-.5,-.1,1.05),'3E9A52',(0,-.3,0),bev=.05)
def strawberry():
    blob([(0,-1.25),(.3,-1.05),(.78,-.1),(.8,.45),(.5,.75),(0,.8)],'F0242E',n=10)
    for k in range(16):
        a=k*2.4;z=-.75+k*.08;r=.36+(z+.9)*.5;r=min(r,.8);
        if math.sin(a)<.2:box((.08,.06,.13),(math.cos(a)*r,math.sin(a)*r,z),'FFE27A',bev=.02,line=0)
    for k in range(6):a=k*pi/3;box((.6,.28,.09),(math.cos(a)*.38,math.sin(a)*.38,.82),'46B23A',(0,.25,a),bev=.03)
    rod((0,0,.8),(.08,0,1.2),.08,'3E8A2A')
def tube(P,R,c,n=7,line=1):  # one skin along a bent line
    bm=bmesh.new();rs=[]
    for i,(p,r) in enumerate(zip(P,R)):
        d=(V(P[min(i+1,len(P)-1)])-V(P[max(i-1,0)])).normalized();x=V((0,1,0));z=d.cross(x);rs.append([bm.verts.new(V(p)+x*math.cos(k*2*pi/n)*r+z*math.sin(k*2*pi/n)*r) for k in range(n)])
    for A,Q in zip(rs,rs[1:]):
        for k in range(n):bm.faces.new((A[k],A[(k+1)%n],Q[(k+1)%n],Q[k]))
    bm.faces.new(rs[0]);bm.faces.new(rs[-1]);put(bm,c,line)
def banana():
    A=[pi*.98+i*.155 for i in range(8)];P=[(math.cos(a)*1.3,0,math.sin(a)*1.3) for a in A];R=(.13,.27,.36,.4,.4,.35,.24,.12)
    tube(P,R,'FFD82E');a=P[0];rod(a,(a[0]+.04,0,a[2]+.34),.13,'8A6A22',n=6);b=P[-1];rod(b,(b[0]+.12,0,b[2]+.1),.1,'5A4014',n=6)
def apple():
    lathe([(0,-.8),(.5,-.92),(.94,-.3),(1.0,.25),(.66,.72),(.2,.68),(0,.5)],'F0322E',n=9);rod((0,0,.5),(.14,0,1.15),.08,'6A4222');box((.7,.1,.36),(.5,0,1.0),'4AB83A',(0,-.35,0),bev=.05)
def eggplant():
    with at(r=(0,.45,0)):blob([(0,-1.2),(.55,-1.05),(.74,-.5),(.5,.35),(.32,.8),(0,.85)],'7A34C8',n=9);leafy((0,0,.72),5,.45,.2,spread=1.2);rod((0,0,.8),(0,0,1.25),.1,'3E8A2A')
def beet():
    blob([(0,-1.35),(.06,-1.1),(.3,-.8),(.85,-.2),(.8,.3),(.4,.62),(0,.66)],'C81E6A',n=10);leafy((0,0,.6),7,1.0,.18,spread=.8)
def cactus():
    box((.62,.6,2.1),(0,0,0),'3FAE4A',bev=.12)
    for x,z,h in((-1,.1,.8),(1,.45,.7)):box((.5,.34,.34),(.5*x,0,z-.3),'3FAE4A',bev=.08);box((.34,.34,h),(.8*x,0,z),'4CC45A',bev=.08)
    for k in range(9):box((.05,.05,.12),(-.2+.2*(k%3),-.32,-.8+.75*(k//3)),'E8FFD0',bev=0,line=0)
    ball((.24,.24,.16),(0,0,1.1),'FF6AB0')
def dragonfruit():
    ball((.85,.8,1.05),(0,0,0),'F0388A',sub=3)
    for k in range(14):a=k*2.4;z=-.7+k*.11;r=.85*math.sqrt(max(.05,1-(z/1.05)**2));box((.12,.3,.36),(math.cos(a)*r,math.sin(a)*r,z+.1),'8ADE4A',(.4,0,a+pi/2),bev=.03)
def face(y,z,s=1,gap=.3):
    for q in(-1,1):box((.26*s,.05,.3*s),(gap*q,y,z),'15131F',bev=.05,line=.3);box((.1*s,.03,.1*s),(gap*q-.05*s,y-.04,z+.07*s),'FFFFFF',bev=0,line=0)
def dog(c='B97A56',d='8E5638'):
    box((1.15,1.0,1.0),(0,-.1,.75),c,bev=.08);box((.98,.85,.85),(0,.12,-.15),c,bev=.06)
    for x in(-1,1):box((.26,.5,.62),(.66*x,.0,.92),d,bev=.05);box((.34,.36,.4),(.3*x,-.12,-.72),c,bev=.05)
    box((.5,.2,.34),(0,-.68,.5),'E8C09A',bev=.05);box((.2,.1,.14),(0,-.8,.6),'15131F',bev=.03,line=.3);face(-.62,.9,1.05,.33)
def frog():
    box((1.3,1.1,.85),(0,0,.1),'46C23A',bev=.1);box((1.1,.9,.4),(0,-.05,-.45),'A8F07A',bev=.08)
    for x in(-1,1):box((.46,.46,.46),(.38*x,-.2,.68),'46C23A',bev=.08);box((.26,.05,.3),(.38*x,-.46,.7),'15131F',bev=.04,line=.3);box((.09,.03,.1),(.33*x,-.5,.77),'FFFFFF',bev=0,line=0);box((.44,.6,.3),(.6*x,-.1,-.75),'36A02E',bev=.06)
    box((.6,.04,.07),(0,-.57,.05),'1E6A1E',bev=0,line=0)
def bee():
    for i,c in enumerate(('FFC41E','2A2430','FFC41E','2A2430')):box((.36,.84-.04*i,.84-.04*i),(-.5+.35*i,0,0),c,bev=.06)
    with at((-.5,0,0)):face(-.45,.08,.8,.15)
    for y in(-.25,.25):box((.6,.08,.95),(.05,y,.85),'D8F2FF',(y*1.6,.25,0),bev=.06)
    cyl(.1,.4,(.95,0,0),'2A2430',(0,pi/2,0),r2=0,n=6);rod((-.6,-.2,.4),(-.85,-.25,.8),.04,'2A2430');rod((-.6,.2,.4),(-.85,.25,.8),.04,'2A2430')
def pets():
    with at((-.95,0,-.2),(0,0,.15),.95):dog()
    with at((.85,-.3,-.45),(0,0,-.15),.95):frog()
    with at((0,.1,1.5),(0,0,.3),.62):bee()
def unicorn():
    box((1.0,.95,.95),(-.35,-.2,.55),'FFFFFF',bev=.08);box((1.5,.85,.8),(.25,.2,-.35),'F4F0FA',bev=.08);box((.62,.4,.42),(-.45,-.82,.35),'FFC8DC',bev=.06)
    for x in(-.35,.8):
        for y in(-.1,.45):box((.28,.28,.55),(x,y,-.95),'F4F0FA',bev=.05)
    cyl(.17,.75,(-.35,-.35,1.35),'FFD23C',(.25,0,0),r2=0,n=8)
    for i,c in enumerate(('FF6AD0','C86AF0','7A8CFF')):box((.4,.34,.42),(-.02+.3*i,.18,1.05-.36*i),c,(0,.3,0),bev=.07)
    box((.5,.2,.2),(1.2,.2,-.1),'FF6AD0',(0,.5,0),bev=.05);face(-.7,.72,.95,.28) if 0 else None
    with at((-.4,0,0)):face(-.7,.78,.95,.3)
def squid():
    box((1.1,1.0,1.35),(0,0,.6),'D8452A',bev=.12,taper=.85);box((1.5,.4,.5),(0,.1,1.15),'E8603A',bev=.1);face(-.5,.35,1.15,.3)
    for k in range(6):
        x=-.9+k*.36;s=1 if k%2 else -1;P=[(x*.5,-.2+.1*s,-.05),(x*.9,-.3,-.6),(x*1.35,-.3,-.95),(x*1.7+.0,-.35,-.62)]
        for a,b in zip(P,P[1:]):rod(a,b,.15,('D8452A','C03A22')[k%2],n=6)
        ball(.1,(P[1][0],-.46,P[1][2]),'FFC23A',line=0)
def wing(x,c,d):
    with at((.45*x,.35,.35),(0,0,-.25*x)):slab([(0,0),(x*.5,.95),(x*1.55,1.05),(x*1.35,.5),(x*1.5,.05),(x*1.0,.15),(x*.9,-.35),(x*.45,-.1)],.1,c,bev=.02);rod((0,-.08,0),(x*.5,-.08,.95),.07,d);rod((x*.5,-.08,.95),(x*1.55,-.08,1.05),.05,d)
def dragon():
    wing(-1,'FF9A2A','C8241E');wing(1,'FF9A2A','C8241E')
    box((.95,.85,1.1),(0,0,-.35),'E0342A',bev=.12);box((.6,.12,.85),(0,-.44,-.4),'FFD27A',bev=.05);box((.95,.85,.72),(0,-.2,.72),'E0342A',bev=.1);box((.6,.42,.36),(0,-.74,.55),'F0564A',bev=.07);face(-.64,.86,.85,.3)
    for x in(-1,1):cyl(.12,.6,(.32*x,-.05,1.3),'FFE0A0',(.0,.3*x,0),r2=0,n=6);box((.36,.55,.4),(.35*x,-.15,-.98),'C8241E',bev=.06);box((.2,.3,.5),(.55*x,-.3,-.3),'C8241E',(.5,0,0),bev=.05)
    for a,b in(((.3,.35,-.8),(1.0,.4,-.95)),((1.0,.4,-.95),(1.4,.35,-.6))):rod(a,b,.14,'E0342A',n=6)
def serpent():
    box((1.5,.9,.8),(.1,.2,-.55),'5CB83A',bev=.12)
    for x in(-.4,.6):box((.4,.45,.45),(x,-.1,-1.05),'4AA02E',bev=.06)
    for x,h in((-.85,.35),(0,.85),(.85,.45)):
        rod((x*.6,0,-.4),(x,-.2,h),.23,'6CCB46',n=7);box((.62,.72,.5),(x,-.4,h+.2),'7ADB52',bev=.09);box((.4,.3,.24),(x,-.82,h+.08),'A8F07A',bev=.05)
        for q in(-1,1):box((.12,.05,.16),(x+.17*q,-.78,h+.34),'15131F',bev=.02,line=.3)
        for i in range(2):cyl(.1,.3,(x-.12+.24*i,-.1,h+.55),'FFC23A',r2=0,n=5)
def abyss():
    ball((.85,.75,.85),(0,0,.55),'2E9A5A',sub=2);
    for x,z in((-.35,.7),(0,.92),(.35,.7),(-.17,.45),(.17,.45)):box((.18,.05,.2),(x,-.76+.12*abs(x),z),'FF4AF0',bev=.05,line=.4)
    for k in range(7):
        x=-.75+k*.25;P=[(x*.7,-.3,.0),(x*1.0,-.45,-.55),(x*1.35,-.4,-1.05),(x*1.35+.2*(1 if k%2 else -1),-.45,-1.35)]
        for i,(a,b) in enumerate(zip(P,P[1:])):rod(a,b,.13-.025*i,('2E9A5A','C83AE0')[k%2],n=6)
    for x in(-1,1):slab([(0,0),(x*.55,.7),(x*1.1,.6),(x*.95,.1),(x*.5,-.2)],.1,'7A34C8',(.6*x,.3,.6),bev=.02)
def gnome(hat='FF7A1E',coat='3A7AE0',beard='FFFFFF',h=1.5,knight=False):
    blob([(.62,-1.25),(.66,-1.05),(.5,-.3),(0,-.2)],coat,n=10);box((1.0,.16,.14),(0,-.5,-.95),'5A3418',bev=.03)
    ball((.52,.48,.46),(0,-.05,.05),'F2C09A',sub=3,smooth=True)
    slab([(-.52,.1),(-.6,-.35),(-.3,-.85),(0,-1.05),(.3,-.85),(.6,-.35),(.52,.1),(.2,-.05),(-.2,-.05)],.3,beard,(0,-.42,0),bev=.07)
    ball((.17,.17,.15),(0,-.62,.08),'F09A7A',smooth=True)
    lathe([(.68,.18),(.66,.3),(.42,.85),(.2,h-.2),(0,h+.2)],hat,n=12)
    for x in(-1,1):box((.36,.5,.22),(.28*x,-.2,-1.32),'3A2A22',bev=.06)
    if knight:
        tor(.66,.12,(0,0,.24),'E8ECF4');slab(star4(.3),.1,'FFFFFF',(0,-.5,.75),(-.35,0,0),bev=.02)
        for x in(-1,1):ball((.34,.36,.3),(.72*x,-.05,-.5),'C8CEDC',sub=2);rod((.9*x,-.15,-.65),(1.05*x,-.4,-1.05),.14,'E0342A');cyl(.1,.5,(.72*x,-.05,-.1),'E8ECF4',(0,.4*x,0),r2=0,n=6)
        for x in(-1,1):cyl(.12,.7,(.72*x,0,.55),'E8ECF4',(0,.8*x,0),r2=0,n=6)
    else:
        for x in(-1,1):rod((.5*x,-.1,-.55),(.72*x,-.35,-.95),.15,coat);ball(.14,(.74*x,-.4,-1.02),'FFFFFF')
def gnomehead():
    ball((.62,.55,.5),(0,0,-.55),'F2C09A',sub=3,smooth=True)
    slab([(-.66,.1),(-.76,-.3),(-.42,-.8),(0,-1.0),(.42,-.8),(.76,-.3),(.66,.1),(.2,-.05),(-.2,-.05)],.36,'FFFFFF',(0,-.45,-.5),bev=.08)
    ball((.2,.18,.18),(0,-.68,-.46),'F09A7A',smooth=True);lathe([(.82,-.38),(.8,-.22),(.5,.55),(.22,1.35),(0,1.75)],'FF7A1E',n=12)
def star4(r):return[(math.cos(pi/2+k*pi/4)*r*(1 if k%2==0 else .32),math.sin(pi/2+k*pi/4)*r*(1 if k%2==0 else .32)) for k in range(8)]
def gnomes():
    with at((0,.5,.35),(0,0,0),1.0):gnome('FFC41E','8A4AE0')
    with at((-.95,-.2,-.25),(0,0,.12),.85):gnome('F03AC0','46B23A')
    with at((.95,-.2,-.25),(0,0,-.12),.85):gnome('6CCB3A','E0342A')
def player():
    box((.9,.5,1.0),(0,0,0),'3A9CFF',bev=.06);box((.62,.6,.6),(0,0,.86),'FFD23C',bev=.12);
    for x in(-1,1):box((.4,.46,1.0),(.68*x,0,0),'FFD23C',bev=.06);box((.42,.48,.95),(.23*x,0,-1.0),'5CC23A',bev=.06);box((.08,.04,.14),(.13*x,-.32,.92),'15131F',bev=0,line=0)
    tor(1.25,.09,(0,0,-1.4),'8AD8FF')
def basket():
    for x,z,f,s in((-.55,.6,pumpkin,.5),(.55,.62,apple,.5),(.05,.9,carrot,.55),(-.85,.75,corn,.45),(.95,.7,banana,.42),(.2,.45,strawberry,.45)):
        with at((x,.15 if z>.7 else -.35,z),(0,0,0),s):f()
    leafy((.55,.3,1.05),6,.8);leafy((-.3,.4,1.1),5,.7)
    box((2.6,1.7,1.2),(0,0,-.45),'D4121F',bev=.08,taper=.82)
    for k in range(6):box((.1,.06,.85),(-.95+.38*k,-.84+.0,-.4),'8E0A18',(-.13,0,0),bev=.02,line=0)
    box((2.85,1.95,.24),(0,0,.2),'EE2630',bev=.07)
    for a,b in(((-1.3,-.2,.25),(-.75,-.35,1.55)),((-.75,-.35,1.55),(.85,-.35,1.75)),((.85,-.35,1.75),(1.3,-.2,.25))):rod(a,b,.12,'E8ECF4',n=6)
def pile():
    for p,f,s,r in(((-.2,-.2,.0),banana,.95,(0,.35,0)),((.55,.3,.35),pumpkin,.75,(0,0,0)),((-.2,-.4,-.45),apple,.55,(0,0,0)),((.85,-.6,-.45),strawberry,.5,(0,.4,0)),((.1,.4,.9),carrot,.6,(0,.5,0))):
        with at(p,r,s):f()
def plot(ex=False):
    box((2.8,1.9,.36),(0,0,-.3),'7A4422',bev=.05);box((2.55,1.65,.12),(0,0,-.08),'5A2E16',bev=.03)
    for y in(-.5,0,.5):box((2.4,.2,.12),(0,y,.0),'8E5230',bev=.04,line=.4)
    for i in range(4):
        for y in(-.5,.05):leafy((-1.0+.42*i,y,.02),4,.42,.1,spread=.9)
    for x in(.75,1.05):rod((x,.45,0),(x,.45,.6),.05,'6A4222');ball(.27,(x,.45,.72),'F07AD8',sub=1);ball(.2,(x+.2,.38,.62),'FFA8EC',sub=1)
def sprinkler():
    blob([(.3,-1.1),(.36,-1.0),(.36,-.55),(.62,-.45),(1.15,.05),(1.2,.45),(1.05,.62),(0,.62)],'D8B4F5',n=8)
    lathe([(.66,.5),(.9,.95),(.7,1.02),(.5,.75),(0,.75)],'2E2436',n=8);lathe([(.2,.7),(.2,1.15),(0,1.2)],'4A3A56',n=8);blob([(.42,-.8),(.44,-.72),(.36,-.64),(0,-.64)],'B48AE0',n=8)
def sprinklergold():
    rod((0,0,-1.4),(0,0,1.3),.15,'FFC41E',n=6);box((.6,.6,.35),(0,0,-1.25),'E8A20E',bev=.08);box((.3,.3,.3),(0,0,-1.6),'FFDD4A',bev=.08);box((.36,.36,.24),(0,0,1.4),'2E2436',bev=.05)
    for i,z in enumerate((-.65,0,.65)):
        for x in(-1,1):rod((0,0,z),(.85*x,-.1,z+.18*x),.1,'FFDD2E',n=6);ball(.16,(.9*x,-.1,z+.19*x),'FFE96A',sub=1)
def can(c='3AAE5A',d='7AE08A'):
    cyl(.72,1.15,(0,0,-.2),c,n=14,bev=.07);cyl(.76,.14,(0,0,.38),d,n=14)
    rod((.6,0,-.45),(1.45,0,.55),.13,c,n=8);cyl(.32,.18,(1.52,0,.63),d,(0,.72,0),n=12,bev=.04)
    P=[(-.55,0,-.5),(-1.15,0,-.3),(-1.2,0,.4),(-.6,0,.95),(.2,0,.9),(.5,0,.45)]
    for a,b in zip(P,P[1:]):rod(a,b,.08,d,n=7)
def well(hat=False):
    g=random.Random(5);C=('5A3438','4A2A30','6A4044')
    def ring(z,w,h,d,n):
        for k in range(4):
            with at(r=(0,0,k*pi/2)):
                for i in range(n):box((w*2/n-.03,d,h),(-w+(i+.5)*w*2/n,-w+d/2,z),g.choice(C),bev=.04,line=.5)
    ring(-.95,1.3,.34,.4,4);ring(-.6,1.1,.34,.4,4);ring(-.26,1.1,.34,.4,4);ring(.1,1.35,.36,.5,4)
    box((1.8,1.8,.1),(0,0,-.2),'140C12',bev=0)
    if hat:
        with at((0,0,.32),(0,0,0),1.25):lathe([(1.0,0),(.97,.1),(.52,.18),(.38,.95),(.2,1.6),(.24,1.75),(0,2.2)],'1C1A22',n=9)
def robot():
    box((1.0,.8,.9),(0,0,-.1),'4A3A66',bev=.1);box((.85,.7,.55),(0,-.05,.65),'5E4A80',bev=.1)
    for x in(-1,1):box((.18,.05,.18),(.2*x,-.42,.68),'FFFFFF',bev=.04,line=.4);rod((.5*x,0,.15),(1.05*x,-.1,.55),.15,'3A2E52',n=6);rod((1.05*x,-.1,.55),(.85*x,-.2,1.35),.17,'4A3A66',n=6);box((.2,.26,.4),(.7*x,-.2,1.55),'5E4A80',(0,-.4*x,0),bev=.05);box((.2,.26,.4),(1.0*x,-.2,1.55),'5E4A80',(0,.4*x,0),bev=.05);box((.36,.5,.45),(.28*x,-.05,-.75),'3A2E52',bev=.06)
    box((.7,.1,.1),(0,-.42,-.1),'8A74B0',bev=.02,line=.3);box((.7,.1,.1),(0,-.42,.1),'8A74B0',bev=.02,line=.3)
F=(1.42,0,.35)
THINGS={n:(f,F) for n,f in dict(Carrot=carrot,Corn=corn,Pumpkin=pumpkin,Melon=melon,Grapes=grapes,Custard=custard,Strawberry=strawberry,Banana=banana,Apple=apple,Eggplant=eggplant,Beet=beet,Cactus=cactus,Dragonfruit=dragonfruit,
Dog=dog,Frog=frog,Bee=bee,Pets=pets,Unicorn=unicorn,Squid=squid,Dragon=dragon,Serpent=serpent,Abyss=abyss,Gnome=gnomehead,Knight=lambda:gnome('E0202A','2A2E3A',h=1.7,knight=True),Gnomes=gnomes,Player=player,Sprinkler=sprinkler,SprinklerGold=sprinklergold,Can=can,CanBlue=lambda:can('2E8CF0','8AD0FF'),Robot=robot,Pile=pile).items()}
for n,f in dict(Basket=basket,Plot=plot,Well=well,HatWell=lambda:well(True)).items():THINGS[n]=(f,(1.15,0,.5))
def shoot(name):
    global INKW
    reset();f,rot=THINGS[name];INKW=.016;f()
    c=bpy.data.cameras.new('c');c.type='ORTHO';o=bpy.data.objects.new('c',c);S.collection.objects.link(o);S.camera=o;o.rotation_euler=rot
    R=Euler(rot).to_matrix();P=np.array([R.inverted()@(q.matrix_world@v.co) for q in OB for v in q.data.vertices]);lo,hi=P.min(0),P.max(0);mid=(lo+hi)/2
    o.location=R@V((mid[0],mid[1],hi[2]+5));c.clip_end=100;c.ortho_scale=max(hi[0]-lo[0],hi[1]-lo[1])/.86
    S.render.resolution_x=S.render.resolution_y=PX;p=f'{OUT}/{name}.png';S.render.filepath=p;bpy.ops.render.render(write_still=True)
    im=Image.open(p).convert('RGBA');al=im.getchannel('A');w=PX/512*7  # outer line: grow the shape
    big=al.point(lambda v:255 if v>90 else 0);
    grow=big
    for _ in range(int(w)//2):grow=grow.filter(ImageFilter.MaxFilter(3)).filter(ImageFilter.GaussianBlur(.6)).point(lambda v:255 if v>110 else 0)
    grow=grow.filter(ImageFilter.MaxFilter(3)).filter(ImageFilter.GaussianBlur(1.1))
    base=Image.new('RGBA',im.size,(14,10,23,0));base.putalpha(grow);base.alpha_composite(im);base.save(p)
for n in(THINGS if WANT=='all' else WANT.split(',')):shoot(n);print('done',n,flush=True)
