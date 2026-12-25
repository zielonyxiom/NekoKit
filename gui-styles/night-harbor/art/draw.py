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
def scarf(z,r,c='2F8CF0',y=0,c2='BFE3FF'):
    tor(r,.17,(0,y,z),c);box((.34,.14,.75),(.38,y-r-.06,z-.42),c,(.1,-.15,0),bev=.05)
    for i in(0,1):box((.35,.15,.1),(.4+i*.035,y-r-.07,z-.36-i*.26),c2,(.1,-.15,0),bev=.02,line=0)
def hat(z,r,c='E8202E',y=0,t=.0):
    with at((0,y,z),(0,t,0)):
        lathe([(r,0),(r*.86,.35),(r*.5,.8),(r*.16,1.15),(0,1.2)],c,smooth=True);tor(r,.17,(0,0,.02),'FFFFFF');B(.2,(.0,0,1.25),'FFFFFF')
def stick(a,b):
    rod(a,b,.06,'C98A3E');rod(b,(b[0]+.06,b[1],b[2]-.9),.014,'E6ECF5',line=.4);a,b=V(a),V(b);p=a.lerp(b,.2);cyl(.13,.1,tuple(p),'B9C4D6',(pi/2,0,0),n=16,bev=.02)
def penguin():
    B((.86,.78,1.12),(0,0,-.2),'5A78D8');B((.62,.4,.82),(0,-.5,-.32),'F2F8FF',line=0);B((.8,.74,.72),(0,-.06,.95),'5A78D8')
    for x in(-.28,.28):B((.36,.3,.42),(x,-.5,.92),'F2F8FF',line=0)
    eyes(.28,-.82,.98,1.25);cyl(.17,.34,(0,-.9,.76),'FFA81C',(pi/2,0,0),r2=.02,n=12)
    for x in(-1,1):B((.17,.34,.62),(.9*x,-.05,-.2),'4A64C4',r=(0,.32*x,0));B((.32,.46,.13),(.38*x,-.35,-1.3),'FFA81C')
    scarf(.38,.66);hat(1.42,.56);stick((-1.1,-.4,-1.2),(-1.35,-.4,1.9))
def owl():
    B((.8,.72,.95),(0,0,-.2),'E8EEF8');B((.5,.3,.62),(0,-.52,-.35),'FFFFFF',line=0);B((.78,.7,.66),(0,-.03,.75),'F4F8FF')
    for x in(-1,1):cyl(.2,.42,(.45*x,-.05,1.32),'E8EEF8',(0,.35*x,0),r2=.01,n=10);B((.33,.12,.33),(.3*x,-.6,.8),'FFFFFF');B((.2,.08,.2),(.3*x,-.72,.8),'FFC52E',line=0);B((.11,.06,.13),(.3*x,-.8,.8),'15131F',line=0);B((.18,.5,.66),(.8*x,.06,-.2),'B9C8E8',r=(0,.16*x,0));B((.2,.3,.1),(.26*x,-.3,-1.12),'FFA81C')
    cyl(.1,.22,(0,-.76,.6),'FFA81C',(pi/2+.5,0,0),r2=.01,n=8);scarf(.26,.6,'E8202E',c2='FFD0D0')
def cookie():
    cyl(1.05,.42,(0,0,0),'E8A85A',(pi/2,0,0),n=40,bev=.14,smooth=True);cyl(.9,.06,(0,-.22,0),'F2BC74',(pi/2,0,0),n=40,line=0)
    for x,z,c in((-.55,.5,'FF3B4A'),(.1,.68,'3AC84A'),(.62,.4,'FFC52E'),(-.72,-.12,'3A9CFF'),(.72,-.22,'E04AE0'),(-.42,-.62,'FFC52E'),(.3,-.7,'FF3B4A')):B((.15,.12,.15),(x,-.24,z),c)
    eyes(.24,-.28,.1,1.2)
    slab(ell(.2,.16,12,a0=pi,a1=2*pi),.06,'5A2A14',(0,-.27,-.12),bev=0,line=0)
    for x in(-.42,.42):B((.11,.04,.08),(x,-.26,-.1),'FF8A7A',line=0)
def cub():
    B((.82,1.05,.78),(0,.5,-.35),'F4F8FF');B((.8,.72,.7),(0,-.55,.45),'FFFFFF');B((.4,.32,.3),(0,-1.18,.25),'E4ECF8',line=.5);B((.15,.1,.1),(0,-1.48,.36),'20222E',line=0)
    eyes(.32,-1.16,.6,1.1)
    for x in(-1,1):
        B((.25,.14,.25),(.58*x,-.42,1.02),'F4F8FF');B((.14,.08,.14),(.58*x,-.54,1.02),'FFB8C8',line=0)
        for y in(-.15,1.1):B((.27,.32,.42),(.5*x,y,-1.0),'F4F8FF')
    tor(.66,.17,(0,-.2,-.06),'E8202E',rot=(.55,0,0));box((.3,.14,.6),(.45,-.95,-.42),'E8202E',(.1,-.2,0),bev=.05)
def snowman():
    B(.86,(0,0,-.75),'F4F8FF');B(.62,(0,0,.4),'FFFFFF');scarf(-.02,.5,'E8202E',c2='FFD0D0');eyes(.22,-.58,.52,1)
    cyl(.1,.5,(0,-.78,.36),'FF8A1C',(pi/2,0,0),r2=.01,n=10)
    for z in(-.5,-.85):B(.09,(0,-.85,z),'20222E',line=0)
    cyl(.62,.1,(0,0,.92),'2A2E48',n=28,bev=.03);cyl(.42,.6,(0,0,1.22),'2A2E48',n=28,bev=.05);cyl(.44,.16,(0,0,1.04),'E8202E',n=28,line=.4)
    for x in(-1,1):rod((.7*x,0,-.45),(1.25*x,-.1,.1),.06,'7A4A24')
    stick((1.2,-.12,-.4),(1.45,-.12,1.7))
def soldier():
    box((.95,.62,.95),(0,0,-.3),'E8202E',bev=.12,seg=3);box((1,.66,.16),(0,0,-.7),'20222E',bev=.03);box((.24,.1,.2),(0,-.34,-.7),'FFC52E',bev=.03)
    for x in(-1,1):box((.4,.46,.72),(.25*x,0,-1.18),'2F5AC8',bev=.06);box((.44,.62,.24),(.25*x,-.1,-1.62),'20222E',bev=.07);box((.28,.36,.86),(.64*x,0,-.3),'E8202E',(0,.1*x,0),bev=.1,seg=2);B(.17,(.7*x,0,-.84),'FFE0C0');box((.42,.5,.1),(.6*x,0,.14),'FFC52E',bev=.04)
    for z in(-.05,-.3,-.52):B(.06,(0,-.33,z),'FFC52E',line=0)
    B((.56,.5,.5),(0,0,.62),'FFE0C0');eyes(.2,-.47,.7,.9);slab(ell(.3,.2,14,a0=pi,a1=2*pi),.14,'FFFFFF',(0,-.44,.5),bev=.02,line=.5)
    cyl(.5,.85,(0,0,1.32),'20222E',r2=.56,n=24,bev=.06);cyl(.54,.12,(0,0,.95),'FFC52E',n=24);box((.26,.1,.3),(0,-.53,1.36),'FFC52E',bev=.05);B((.17,.17,.32),(0,-.2,1.95),'E8202E')
def deer(p=(0,0,0),s=1,body=True):
    with at(p,(0,0,0),s):
        if body:
            B((.62,.62,.78),(0,.2,-.75),'B8703A');B((.38,.2,.52),(0,-.32,-.75),'F0D0A0',line=0)
            for x in(-1,1):B((.22,.34,.2),(.35*x,-.28,-1.42),'5B3A2A');B((.17,.2,.42),(.62*x,-.1,-.6),'A8602E',r=(0,.4*x,0))
            tor(.5,.14,(0,.05,-.14),'E8202E')
        B((.72,.66,.68),(0,-.05,.5),'C8803F');B((.44,.34,.32),(0,-.6,.28),'F0D0A0');B(.17,(0,-.94,.4),'FF2A22');eyes(.28,-.62,.66,1.25)
        for x in(-1,1):
            B((.34,.12,.18),(.82*x,0,.72),'B8703A',r=(0,-.35*x,0))
            for i,(a,b,r) in enumerate((((.3,.0,1.0),(.52,.05,1.75),.1),((.44,.02,1.4),(.9,.0,1.7),.08))):
                rod((a[0]*x,a[1],a[2]),(b[0]*x,b[1],b[2]),r,'FFF4E8');[B(r*1.12,((a[0]+(b[0]-a[0])*t)*x,a[1],a[2]+(b[2]-a[2])*t),'E8202E',line=0) for t in(.3,.75)]
def sleighbody(c='D01C2A',g='FFC52E'):
    prof=[(-1.5,.95),(-1.62,.3),(-1.35,-.4),(-.8,-.62),(.7,-.62),(1.15,-.3),(1.35,.25),(1.72,.5),(1.75,.8),(1.45,.82),(1.05,.5),(.7,.12),(-.2,.05),(-.55,.35),(-.75,1.0),(-1.1,1.25)]
    for y in(-.62,.62):slab(prof,.16,c,(0,y,0),bev=.05)
    box((2.2,1.2,.16),(-.1,0,-.5),c,bev=.04);box((.16,1.2,1.4),(-1.2,0,.35),c,(0,-.18,0),bev=.05)
    for y in(-.72,.72):
        rod((-1.5,y,-1.08),(1.3,y,-1.08),.07,g);rod((1.3,y,-1.08),(1.85,y,-.72),.07,g);rod((1.85,y,-.72),(1.8,y,-.3),.07,g)
        for x in(-.9,.6):rod((x,y,-1.08),(x,y*.9,-.6),.06,g)
def sleigh():
    sleighbody()
    for x,y,z,s,c in((-.6,.1,.45,.72,'3AB84A'),(.1,-.15,.3,.6,'FFC52E'),(-.3,-.3,1.0,.5,'3A8CFF'),(.45,.25,.35,.55,'FF5AA8')):
        box((s,s,s),(x,y,z),c,(0,0,.3),bev=.05);box((s*.22,s*1.03,s*1.03),(x,y,z),'FFFFFF',(0,0,.3),bev=0,line=0)
    B((.5,.5,.55),(-.85,.1,1.25),'8A4A22')
def ginger():
    sleighbody('A8622E','FFF4E8')
    for x in(-1.0,-.4,.2,.7):B(.1,(x,-.74,-.2),('FF3B4A','3AC84A','FFC52E')[int((x+2)*3)%3],line=.4)
    B((.42,.34,.5),(-.45,-.1,.55),'C07A3E');B((.44,.38,.42),(-.45,-.12,1.35),'C98848')
    with at((-.45,-.05,1.0),(0,0,0),.8):eyes(.2,-.48,.5,1);hat(.78,.42)
    deer((2.55,-.2,-.35),.62)
    rod((1.5,-.4,.3),(2.3,-.5,-.35),.035,'E8202E')
def boat():
    n=16;bm=bmesh.new();R=[]
    for i in range(n+1):
        u=-1+2*i/n;w=.82*(1-max(0,u)**2.6)**.6 if u>0 else .82-.1*u*u;top=.12+.5*max(0,u)**2+.08*u*u;keel=-.85+.55*max(0,u)**3;x=u*1.7+(.3*max(0,u))
        R.append([bm.verts.new((x,-w,top)),bm.verts.new((x*.96,-w*.72,(top+keel)/2-.1)),bm.verts.new((x*.9,0,keel)),bm.verts.new((x*.96,w*.72,(top+keel)/2-.1)),bm.verts.new((x,w,top))])
    for a,b in zip(R,R[1:]):
        for k in range(4):bm.faces.new((a[k],b[k],b[k+1],a[k+1]))
        bm.faces.new((a[4],b[4],b[0],a[0]))
    bm.faces.new(R[0]);bmesh.ops.remove_doubles(bm,verts=bm.verts[:],dist=.02);put(bm,'4A8CC0')
    for s in(-1,1):
        for i in range(n):
            u=-1+2*i/n;v=u+2/n;f=lambda u:((u*1.7+.3*max(0,u)),s*(.82*(1-max(0,u)**2.6)**.6 if u>0 else .82-.1*u*u),.16+.5*max(0,u)**2+.08*u*u);rod(f(u),f(v),.06,'F4F0E4',line=.7)
    box((1.15,1.0,.95),(-.35,0,.65),'F4F6FA',bev=.05);box((1.35,1.2,.14),(-.33,0,1.2),'E03A2E',bev=.05)
    for x in(-.62,-.1):box((.4,.06,.4),(x,-.5,.78),'7AD0F5',bev=.04)
    box((.06,.7,.4),(.24,0,.78),'7AD0F5',bev=.04);rod((-.5,0,1.25),(-.5,0,2.0),.045,'8E9AB0');B(.13,(.1,0,1.4),'FFF0A0')
    for x in(-1.1,.75):tor(.2,.085,(x,-.84,-.05),'2A2E3A',rot=(pi/2,0,0))
def icerod():
    g=random.Random(4)
    with at(r=(0,.72,0)):
        lathe([(0,-1.9),(.16,-1.8),(.2,-1.2),(.13,-.9),(.1,1.6),(0,2.1)],'BFF0FF',n=7)
        for i in range(34):
            z=-1.75+i*.1;a=g.uniform(0,2*pi);s=.72 if z<-.7 else .42;h=g.uniform(.5,1)*s;n=V((math.cos(a),math.sin(a)*.6,g.uniform(.3,1.2))).normalized();cyl(.14*s*1.3,h,(n.x*h*.45,n.y*h*.45,z+n.z*h*.45),g.choice(('7AD8FF','BFF0FF','E8FBFF','4AB8F5')),tuple(n.to_track_quat('Z','Y').to_euler()),r2=0,n=5,line=.6)
        tor(.3,.09,(.0,-.2,-1.0),'E8FBFF',rot=(pi/2,0,0))
def stone(c,seed):  # pack.py lays the glowing spiral on it
    g=random.Random(seed)
    def cut(bm):
        for _ in range(17):
            n=V((g.uniform(-1,1),g.uniform(-1,1),g.uniform(-1,1))).normalized();d=g.uniform(.74,.88)
            for v in bm.verts:
                k=v.co.dot(n)
                if k>d:v.co-=n*(k-d)
        n=V((0,-1,.1)).normalized()
        for v in bm.verts:
            k=v.co.dot(n)
            if k>.7:v.co-=n*(k-.7)
    ball((1.05,.95,1.15),(0,0,0),c,sub=4,cut=cut)
THINGS={'Boat':(boat,(1.25,0,.5)),'Penguin':(penguin,(1.42,0,.3)),'Owl':(owl,(1.42,0,.35)),'Cookie':(cookie,(1.45,0,.25)),'Cub':(cub,(1.32,0,.55)),'Snowman':(snowman,(1.42,0,.25)),'Soldier':(soldier,(1.4,0,.35)),
'Deer':(deer,(1.42,0,.35)),'Sleigh':(sleigh,(1.2,0,.4)),'Ginger':(ginger,(1.25,0,.35)),'IceRod':(icerod,(pi/2,0,0)),
'StoneGold':(lambda:stone('F2B02A',3),(1.5,.0,-.12)),'StoneGrey':(lambda:stone('A3A8BA',8),(1.5,.0,-.12)),'StoneRed':(lambda:stone('D0283A',5),(1.5,.0,-.12))}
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
