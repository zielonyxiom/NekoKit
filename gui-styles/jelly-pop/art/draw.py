# ~ nekokit ~
#    /\_/\
#   ( o.o )    @Zielonyziomek
#    > ^ <     NekoKit
#   /|   |\    github.com/zielonyxiom/NekoKit
#  (_|   |_)
# ~ ~ ~
# python3 draw.py <out dir> <name,name|all> [px]   inked low-poly icons, one light, thick outline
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
# ---- the things
GR,GD,CR,WD,SK,ST,RD='2FB257','0F7A3E','FFF3DC','B0682C','A9652F','C3CCDA','FF1A1A'
def paw(p,s,c,r=(0,0,0),line=0,d=.04):
    with at(p,r,s):
        slab(ell(.42,.34,14,cz=-.18),d,c,bev=0,line=line)
        for x,z in((-.5,.18),(-.19,.46),(.19,.46),(.5,.18)):slab(ell(.155,.2,10,cx=x,cz=z),d,c,bev=0,line=line)
def bundle(p=(0,0,0),r=0,h=.42):
    with at(p,(0,0,r)):
        n=max(2,round(h/.14));k=h/n
        for i in range(n):box((1.7,.86,k*.96),(0,0,(i+.5)*k),GR if i%2 else '3CC468',bev=.02,line=.6)
        box((1.72,.88,.03),(0,0,h+.005),'5AD07E',bev=.01,line=.6)
        box((1.5,.68,.02),(0,0,h+.028),GD,bev=0,line=0);box((1.42,.6,.02),(0,0,h+.034),'5AD07E',bev=0,line=0)
        for x in(-.52,.52):
            cyl(.2,.02,(x,0,h+.045),GD,line=0);paw((x,0,h+.06),.27,'D6FFD9',(-pi/2,0,0))
        box((.4,.92,h+.09),(0,0,h/2+.02),CR,bev=.02,line=.9)
def cross(p=(0,0,0),s=1,r=(0,0,0),line=1.3):
    with at(p,r,s):
        tor(.7,.1,rot=(pi/2,0,0),c=RD,line=line,k=8);tor(.7,.045,(0,-.09,0),rot=(pi/2,0,0),c='FF5A50',line=0,k=6)
        for a in range(4):
            with at((0,0,0),(0,a*pi/2,0)):box((.17,.2,.52),(0,0,.78),RD,bev=.04,line=line);box((.07,.1,.3),(0,0,.36),'D31524',bev=0,line=line*.8)
        ball(.12,c=RD,line=line,smooth=True)
def bag(p=(0,0,0),s=1,fill='cash',seed=3):
    g=random.Random(seed)
    with at(p,(0,0,0),s):
        w=lambda k,z:1+.045*math.sin(k*2.1+z*3)+.035*math.sin(k*5.3)
        lathe([(0,0),(.72,0),(1.0,.22),(1.08,.6),(.98,1.0),(.8,1.28),(.86,1.42)],SK,n=18,wob=w)
        lathe([(.78,1.30),(.98,1.36),(1.0,1.5),(.88,1.56),(.7,1.5)],'C07C40',n=18,wob=w)
        lathe([(0,1.38),(.86,1.38),(0,1.42)],'5B3416',n=18,line=0)
        if fill=='cash':
            for x,y,z,a,t in((-.42,.1,1.4,.4,.35),(.4,.2,1.42,-.5,-.35),(0,-.3,1.42,.1,.1),(.05,.25,1.66,.9,.1)):
                with at((x,y,z),(t*.6,t,a),.62):bundle()
        else:
            for x,y,z,a in((-.45,-.1,1.6,.3),(.45,-.1,1.6,-.4),(0,-.3,1.66,.1),(-.2,.25,1.92,.6),(.25,.25,1.9,-.2)):cross((x,y,z),.42,(-.5,a,a))
def foot(fill,p,s,r=0):
    if fill=='cash':
        with at(p,(0,0,0),s):bundle(r=r)
    else:cross((p[0],p[1],p[2]+.42*s),.62*s,(-.25,r,r*.4))
def chest(fill):
    W2,I='A7652F','6A7488'
    with at(r=(0,0,0)):
        for i in range(3):box((2.5,1.4,.31),(0,0,.17+i*.32),(W2,'B8733A','A7652F')[i],bev=.03)
        for x in(-1.2,1.2):
            for y in(-.68,.68):box((.24,.2,1.06),(x,y,.5),I,bev=.05)
        box((2.6,.1,.16),(0,-.73,.9),I,bev=.03);box((.34,.16,.4),(0,-.78,.72),'8E99AF',bev=.05);box((.1,.06,.16),(0,-.87,.7),'2A2D3A',bev=.02,line=0)
        with at((0,.72,1.0),(-.42,0,0)):
            for i in range(3):box((2.5,.2,.44),(0,-.03,.22+i*.42),('B8733A',W2,'B8733A')[i],bev=.03)
            for x in(-1.2,1.2):box((.24,.28,1.4),(x,-.03,.64),I,bev=.05)
            box((2.6,.26,.14),(0,-.03,1.33),I,bev=.04)
        if fill=='cash':
            for x,y,z,a in((-.7,-.1,.9,.2),(.1,-.2,.95,-.3),(.75,-.05,.9,.5),(-.35,.2,1.2,-.4),(.45,.15,1.22,.3),(0,.05,1.5,.1)):
                with at((x,y,z),(.1,.1*(-1)**int(a*10),a),.68):bundle()
        else:
            for x,y,z,a in((-.8,-.2,1.2,.2),(-.2,-.3,1.25,-.3),(.4,-.3,1.2,.5),(.9,-.2,1.15,.1),(-.5,.15,1.62,-.4),(.2,.1,1.7,.3),(.7,.15,1.55,.1)):cross((x,y,z),.46,(-.3,a,a*.5))
EGG=[(0,-1),(.3,-.96),(.56,-.82),(.75,-.58),(.84,-.28),(.83,.04),(.74,.38),(.58,.7),(.38,.94),(.18,1.06),(0,1.1)]
def egg(p=(0,0,0),s=1,c='FFE9CC',spot=None):
    with at(p,(0,0,0),s):
        lathe(EGG,c,smooth=True,n=32)
        if spot:
            for a,z,q in((-1.9,.25,.2),(-1.2,-.3,.25),(-1.35,.62,.15),(-2.5,-.35,.2),(-.6,.2,.2)):
                R=np.interp(z,[y for _,y in EGG],[x for x,_ in EGG]);n=V((math.cos(a),math.sin(a),z*.45)).normalized()
                ball((q,q,.05),(math.cos(a)*R*.985,math.sin(a)*R*.985,z),spot,tuple(n.to_track_quat('Z','Y').to_euler()),line=0,smooth=True)
def half(top,c,p,r):
    pr=[q for q in EGG if (q[1]>.02 if top else q[1]<.02)]
    bm=bmesh.new();n=24;zz=lambda k:(.17 if k%4<2 else -.17)*(1 if k%2 else .55)
    prof=(pr if not top else pr[::-1]);R=[]
    for q,z in prof:
        R.append([bm.verts.new((0,0,z))] if q<1e-4 else [bm.verts.new((math.cos(k*2*pi/n)*q,math.sin(k*2*pi/n)*q,z)) for k in range(n)])
    R.append([bm.verts.new((math.cos(k*2*pi/n)*.84,math.sin(k*2*pi/n)*.84,(.16 if k%2 else -.12))) for k in range(n)])
    R.append([bm.verts.new((math.cos(k*2*pi/n)*.7,math.sin(k*2*pi/n)*.7,(.14 if k%2 else -.12))) for k in range(n)])
    R.append([bm.verts.new((0,0,.5 if top else -.5))])
    for A,B in zip(R,R[1:]):
        for k in range(n):
            f=list(dict.fromkeys([A[k%len(A)],A[(k+1)%len(A)],B[(k+1)%len(B)],B[k%len(B)]]))
            if len(f)>2:bm.faces.new(f)
    bm.transform(T(p,r));put(bm,c,1,True)
def cart():
    A,B=(-1,.95),(1.1,.8)
    wire='D5DCE8'
    P=lambda u,y,v:(-(.72+.28*v)+u*(1.62+.42*v),y*(.5+.14*v),.0+v*1.05)
    for y in(-1,1):
        for v,r in((0,.05),(.5,.04),(1,.075)):rod(P(0,y,v),P(1,y,v),r,wire)
        for i in range(7):rod(P(i/6,y,0),P(i/6,y,1),.04,wire if i in(0,6) else ST)
    for u in(0,1):
        for v,r in((0,.05),(.5,.04),(1,.075)):rod(P(u,-1,v),P(u,1,v),r,wire)
        for i in range(5):rod(P(u,-1+i*.5,0),P(u,-1+i*.5,1),.04,ST)
    for i in range(7):rod(P(i/6,-1,0),P(i/6,1,0),.035,'8E98AA')
    for y in(-.6,.6):
        rod((-1.0,y,1.05),(-1.42,y,1.42),.07,wire);rod((-.72,y*.8,0),(-.55,y*.8,-.45),.07,ST);rod((-.62,y*.8,-.45),(.95,y*.8,-.45),.07,ST);rod((.85,y*.8,-.05),(.9,y*.8,-.45),.06,ST)
        for x in(-.6,.9):cyl(.2,.16,(x,y*.9,-.68),'4A5060',(pi/2,0,0),n=14,bev=.03);cyl(.09,.2,(x,y*.9,-.68),'D5DCE8',(pi/2,0,0),n=10,line=.5)
    rod((-1.44,-.8,1.44),(-1.44,.8,1.44),.13,'FF3B30')
def book():
    with at(r=(0,0,0)):
        box((1.7,.5,2.1),(0.02,0,0),'E8F1FF',bev=.03)
        for y in(-.3,.3):box((1.9,.13,2.3),(0,y,0),'1E7BF2',bev=.05)
        cyl(.3,2.3,(-.95,0,0),'1767D8',n=14,bev=.05)
        box((1.42,.05,1.86),(.08,-.37,0),'52B4FF',bev=.03,line=.6);box((1.24,.05,1.68),(.08,-.39,0),'2C8BFA',bev=.03,line=0)
        box((.86,.06,1.1),(.08,-.42,0),'CDEBFF',bev=.06,line=.8);paw((.08,-.47,0),.55,'2C8BFA')
        for x in(-.62,.78):
            for z in(-.88,.88):box((.26,.08,.26),(x,-.4,z),'9BD8FF',bev=.04,line=.6)
        for z in(-.7,.7):cyl(.34,.16,(-.95,0,z),'9BD8FF',n=14,bev=.03,line=.6)
def saddle():
    L,D='B4602A','7C3A17'
    bm=bmesh.new();N,K=12,12;g=[]
    for i in range(N+1):
        x=-1+2*i/N;row=[]
        for k in range(K+1):
            a=-1+2*k/K;w=.62-.12*math.cos(x*pi)*.5;z=.55*x*x*(1.15 if x<0 else 1.35)-.62*abs(a)**1.8
            row.append(bm.verts.new((x*1.05,a*w,z+.35)))
        g.append(row)
    for i in range(N):
        for k in range(K):bm.faces.new((g[i][k],g[i+1][k],g[i+1][k+1],g[i][k+1]))
    r=bmesh.ops.solidify(bm,geom=bm.faces[:],thickness=.2);put(bm,L,1,True)
    slab([(-.62,.15),(.5,.15),(.62,-.55),(.3,-1.1),(-.32,-1.1),(-.7,-.5)],.12,'C9733A',(0,-.68,.02),(.14,0,0),bev=.05)
    slab([(-.48,.05),(.38,.05),(.46,-.5),(.22,-.92),(-.24,-.92),(-.52,-.45)],.06,L,(0,-.76,.02),(.14,0,0),bev=.02,line=.5)
    cyl(.15,.42,(.98,0,1.18),D,(0,.25,0),n=12,bev=.04);cyl(.27,.12,(1.03,0,1.42),'C9733A',(0,.25,0),n=14,bev=.03)
    box((.16,.1,.95),(0,-.86,-1.25),D,bev=.02);tor(.24,.055,(0,-.88,-1.85),rot=(pi/2,0,0),c='E3B04B',n=20);ball(.1,(0,-.86,-.35),'E3B04B',line=.7)
def calendar():
    box((1.9,.26,1.9),(0,0,-.06),'F4F6FB',bev=.08);box((1.9,.3,.5),(0,-.02,.66),'FF4B43',bev=.06);box((1.9,.1,.1),(0,-.02,-1.03),'C9D0DE',bev=.02,line=.5)
    for x in(-.5,.5):tor(.17,.055,(x,0,.98),rot=(0,pi/2,0),c='5C6474',n=16)
    paw((0,-.15,-.25),1.0,'30364A')
def gift():
    box((1.6,1.6,1.15),(0,0,0),'FF4FA0',bev=.05);box((1.8,1.8,.38),(0,0,.7),'FF72B6',bev=.06)
    for a in(0,pi/2):box((.36,1.66,1.18),(0,0,0),'FFE14A',(0,0,a),bev=.02,line=.6);box((.36,1.86,.42),(0,0,.7),'FFE14A',(0,0,a),bev=.02,line=.6)
    for s in(-1,1):tor(.3,.12,(.34*s,0,1.12),rot=(pi/2,0,0),c='FFE14A',n=14)
    ball(.17,(0,0,1.0),'FFC928')
def fence():
    for x in(-.75,0,.75):slab([(-.27,-1),(.27,-1),(.27,.85),(0,1.12),(-.27,.85)],.24,'A9622F',(x,0,0),bev=.05)
    for z in(-.45,.42):box((2.4,.2,.3),(0,-.2,z),'8A4A20',bev=.04)
    for x in(-.75,0,.75):
        for z in(-.45,.42):cyl(.06,.06,(x,-.32,z),'E0B27A',(pi/2,0,0),n=8,line=.4)
def yarn():
    ball(1,c='FF4C6A',sub=3,smooth=True)
    for i,(a,b) in enumerate(((.3,.2),(.9,.5),(1.5,.1),(2.1,.7),(2.6,.3),(.6,1.2),(1.2,1.4))):tor(.985,.055,rot=(a,b,0),c='FF8093' if i%2 else 'E12C4F',n=36,line=.35,k=6)
    rod((.7,-.4,-.85),(1.5,-.6,-1.0),.06,'FF8093')
def ticket():
    pts=[(-1.4,-.8),(1.4,-.8),(1.4,-.25)]+[(1.4+.25*math.cos(a),.25*math.sin(a)) for a in np.linspace(1.5*pi,.5*pi,7)[1:-1]]+[(1.4,.25),(1.4,.8),(-1.4,.8),(-1.4,.25)]+[(-1.4+.25*math.cos(a),.25*math.sin(a)) for a in np.linspace(.5*pi,-.5*pi,7)[1:-1]]+[(-1.4,-.25)]
    slab(pts,.2,'FF8A1F',(.12,.35,.28),(0,-.3,0),bev=.04);slab(pts,.2,'FFC928',bev=.04)
    box((1.9,.05,1.18),(0,-.12,0),'FFE27A',bev=.03,line=.5);paw((0,-.18,0),.95,'E2761B')
# pets: head, body, few pieces, one builder
def pet(k):
    B={'duck':('FFD83A','FF8A1F'),'hen':('FFF6E8','FFB02E'),'cat':('F7A34B','FFE9CC'),'bunny':('F3E7F2','FFB7D2'),'bear':('A4683A','DDAA76'),'fox':('FF7A2E','FFF1DE'),'frog':('6FD04E','DDF7B5'),'hog':('8C6A54','F0CFA8'),'deer':('C9874B','F5DDB8'),'pig':('FFA3B8','FF7F9E'),'penguin':('3C4A78','FFFFFF'),'dragon':('9B5CF0','FFD86B'),'mouse':('AEB4C2','FFC4D2')}[k];a,b=B
    bird=k in('duck','hen','penguin')
    # body
    ball((.78,1.0,.74) if not k=='penguin' else (.72,.66,.95),(0,.55,-.35 if k!='penguin' else -.1),a)
    ball((.5,.3,.46),(0,-.32,-.45),b if not k=='duck' else 'FFE98A',line=0)
    # head
    hz=.72 if k!='penguin' else .95
    ball((.86,.78,.78),(0,-.45,hz),a)
    for x in(-.38,.38):
        ball((.15,.09,.2),(x,-1.13 if abs(x)>.3 else -1.2,hz+.1),'15131F',line=.4,smooth=True);ball(.055,(x-.04,-1.23,hz+.19),'FFFFFF',line=0,smooth=True)
    if bird:
        c='FF9A1F'
        if k=='duck':ball((.34,.36,.1),(0,-1.3,hz-.14),c,smooth=True)
        else:cyl(.2,.42,(0,-1.32,hz-.1),c,(pi/2,0,0),r2=0,n=6)
        for x in(-.32,.32):
            if k!='penguin':cyl(.07,.5,(x,.35,-1.15),c,n=8)
            box((.32,.5,.1),(x,.18,-1.4 if k!='penguin' else -1.0),c,bev=.03)
        for x in(-1,1):ball((.18,.62,.42) if k!='penguin' else (.16,.34,.66),(.78*x,.6 if k!='penguin' else .5,-.25 if k!='penguin' else 0),a,(0,.2*x,0))
        if k!='penguin':cyl(.3,.6,(0,1.5,.05),a,(-.9,0,0),r2=.05,n=7)
        if k=='hen':
            for y,z in((-.7,.86),(-.45,.98),(-.2,.86)):ball((.1,.18,.22),(0,y,hz+z-.12),'FF3B3B')
            ball((.12,.1,.2),(0,-1.2,hz-.4),'FF3B3B')
        if k=='penguin':ball((.6,.2,.5),(0,-1.02,hz-.05),b,line=0);[ball((.13,.08,.17),(x,-1.2,hz+.08),'15131F',line=0,smooth=True) for x in(-.27,.27)]
    else:
        for x in(-.45,.45):
            for y in(-.1,1.1):cyl(.22,.6,(x,y,-1.1),a if k not in('fox','deer') else '5B3A2A',n=8,bev=.05)
        mz=hz-.2
        if k!='frog':ball((.38,.3,.26),(0,-1.1,mz),b);ball((.12,.09,.08),(0,-1.38,mz+.12),'FF6F91' if k in('cat','bunny','mouse') else '2A2130',line=.4,smooth=True)
        if k in('cat','fox'):
            for x in(-1,1):cyl(.34,.7,(.5*x,-.35,hz+.75),a,(0,.28*x,0),r2=0,n=4);cyl(.19,.42,(.5*x,-.52,hz+.68),'FFB7C5' if k=='cat' else '5B3A2A',(0,.28*x,0),r2=0,n=4,line=0)
        if k=='bunny':
            for x in(-1,1):ball((.2,.14,.68),(.32*x,-.3,hz+1.15),a,(.1,.16*x,0));ball((.1,.06,.48),(.32*x,-.43,hz+1.13),b,(.1,.16*x,0),line=0)
        if k in('bear','mouse'):
            q=.3 if k=='bear' else .48
            for x in(-1,1):ball((q,.16,q),(.66*x,-.3,hz+.68),a);ball((q*.6,.1,q*.6),(.66*x,-.42,hz+.68),b,line=0)
        if k in('pig','hog'):
            for x in(-1,1):cyl(.24,.36,(.5*x,-.45,hz+.68),a,(.3,.4*x,0),r2=.03,n=5)
        if k=='pig':cyl(.27,.2,(0,-1.36,mz+.02),b,(pi/2,0,0),n=12,bev=.03);[cyl(.06,.06,(x,-1.48,mz+.02),'C94F70',(pi/2,0,0),n=8,line=0) for x in(-.1,.1)]
        if k=='hog':
            g=random.Random(2)
            for i in range(46):
                u=g.uniform(0,2*pi);w=g.uniform(.05,1.25);n=V((math.sin(w)*math.cos(u),math.sin(w)*math.sin(u)+.2,math.cos(w)));cyl(.17,.55,(n.x*.85,.6+n.y*1.0,-.3+n.z*.86),'5C4033',tuple(n.to_track_quat('Z','Y').to_euler()),r2=0,n=5,line=.7)
        if k=='frog':
            for x in(-1,1):ball(.3,(.45*x,-.72,hz+.62),a);ball((.17,.1,.19),(.45*x,-.96,hz+.66),'15131F',line=0,smooth=True);ball((.17,.08,.1),(.5*x,-1.1,hz-.2),'FF8FA6',line=0)
            slab(ell(.4,.1,12,a0=pi,a1=2*pi+.2),.06,'2F6B22',(0,-1.17,hz-.1),bev=0,line=0)
        if k=='deer':
            for x in(-1,1):
                ball((.32,.12,.17),(.86*x,-.35,hz+.4),a,(0,-.4*x,0));rod((.28*x,-.3,hz+.6),(.55*x,-.2,hz+1.3),.08,'8A5A32');rod((.55*x,-.2,hz+1.3),(.4*x,-.25,hz+1.75),.07,'8A5A32');rod((.5*x,-.2,hz+1.15),(.95*x,-.2,hz+1.5),.07,'8A5A32')
        if k=='dragon':
            for x in(-1,1):cyl(.16,.6,(.45*x,-.2,hz+.85),b,(-.3,.3*x,0),r2=0,n=6);slab([(0,0),(.4,.75),(1.35,.85),(1.1,.4),(1.2,-.05),(.75,.05),(.6,-.3)],.1,b,(.45*x,.75,.15),(0,0,.35*x),bev=.02,s=(x,1,1))
            for y in(.1,.6,1.1):cyl(.18,.4,(0,y,.45-y*.12),b,r2=0,n=4)
        if k in('cat','mouse'):rod((0,1.4,-.4),(.35,1.9,.2),.12,a);rod((.35,1.9,.2),(.25,1.95,.8),.12,a)
        if k=='fox':ball((.34,.75,.36),(0,1.9,.05),a,(.5,0,0));ball((.24,.3,.25),(0,2.4,.32),b,(.5,0,0))
        if k in('bunny','bear','pig'):ball(.25,(0,1.5,-.2),b if k=='bunny' else a)
Q=(1.12,0,.62)  # default look: from above and right
def stacks(n):
    L={2:((-.55,.5,0,.15,.42),(-.55,.5,.44,.05,.42),(.55,-.5,0,.1,.42)),3:((-.6,.5,0,.1,.42),(-.6,.5,.44,.1,.42),(-.6,.5,.88,.0,.42),(.6,-.5,0,.1,.42),(.6,-.5,.44,.05,.42))}.get(n)
    if n==6:L=[(x,y,z*.44,.04*((x+y+z)%2),.42) for x in(-.95,.95) for y in(-.95,0,.95) for z in(0,1,2)]
    for x,y,z,a,h in L:
        with at((x,y,z)):bundle(r=a,h=h)
def crosses(n):
    P={2:((-.62,0),(.62,0)),3:((0,.72),(-.7,-.25),(.62,-.5)),6:((0,1.05),(-1.05,.45),(1.05,.45),(0,0),(-.62,-.95),(.75,-.95))}[n]
    for i,(x,z) in enumerate(P):cross((x,-i*.25,z),.82 if n<6 else .66)
FR=(pi/2-.12,0,0)
THINGS={
 'Cart':(cart,(1.12,0,.55)),'Book':(book,(1.4,-.0,-.42)),'Saddle':(saddle,(1.2,0,.42)),'Calendar':(calendar,(1.42,.18,.4)),'Gift':(gift,Q),'Fence':(fence,(1.35,0,.3)),'Yarn':(yarn,FR),'Ticket':(ticket,(1.4,.2,.3)),
 'Cash':(lambda:bundle(h=.5),(.95,0,.62)),'Cash2':(lambda:stacks(2),(1.0,0,.55)),'Cash3':(lambda:stacks(3),(1.0,0,.55)),'Cash6':(lambda:stacks(6),(1.0,0,.55)),
 'CashBag':(lambda:(bag(),foot('cash',(1.0,-1.0,0),.6,.3)),(1.22,0,.1)),'CashChest':(lambda:(chest('cash'),foot('cash',(-1.1,-1.35,0),.62,.3),foot('cash',(.8,-1.4,0),.62,-.3)),(1.15,0,.35)),'CashBags':(lambda:(bag(),bag((1.45,-.75,-.15),.66,seed=5)),(1.22,0,.1)),
 'Power':(cross,(pi/2,0,0)),'Power2':(lambda:crosses(2),(pi/2,0,0)),'Power3':(lambda:crosses(3),(pi/2,0,0)),'Power6':(lambda:crosses(6),(pi/2,0,0)),
 'PowerBag':(lambda:(bag(fill='p'),[foot('p',(x,-1.05,0),.95,x*.3) for x in(-.85,0,.85)]),(1.25,0,.1)),'PowerChest':(lambda:(chest('p'),[foot('p',(x,-1.2,-.1),.9,x*.3) for x in(-1.0,-.3,.4,1.05)]),(1.15,0,.35)),'PowerBags':(lambda:(bag(fill='p'),bag((1.45,-.75,-.15),.66,'p',5),foot('p',(-.9,-1.05,0),.8,.2),foot('p',(.4,-1.3,0),.8,-.2)),(1.22,0,.1)),
 'Egg':(egg,FR),'EggSpot':(lambda:egg(c='FFF6E8',spot='A2643C'),FR),'EggGold':(lambda:egg(c='FFD267'),FR),'EggCrack':(lambda:(half(False,'FF9F3E',(0,0,-.32),(.1,.12,0)),half(True,'FFE0A8',(-.12,0,.42),(-.1,-.24,0))),FR)}
for k in 'duck hen cat bunny bear fox frog hog deer pig penguin dragon mouse'.split():THINGS['Pet'+k.capitalize()]=((lambda k=k:pet(k)),(1.36,0,.52))
def shoot(name):
    global INKW
    reset();f,rot=THINGS[name];INKW=.04 if name.startswith('Pet') else .03;f()
    c=bpy.data.cameras.new('c');c.type='ORTHO';o=bpy.data.objects.new('c',c);S.collection.objects.link(o);S.camera=o;o.rotation_euler=rot
    R=Euler(rot).to_matrix();P=np.array([R.inverted()@(q.matrix_world@v.co) for q in OB for v in q.data.vertices]);lo,hi=P.min(0),P.max(0);mid=(lo+hi)/2
    o.location=R@V((mid[0],mid[1],hi[2]+5));c.clip_end=100;c.ortho_scale=max(hi[0]-lo[0],hi[1]-lo[1])/.86
    S.render.resolution_x=S.render.resolution_y=PX;p=f'{OUT}/{name}.png';S.render.filepath=p;bpy.ops.render.render(write_still=True)
    im=Image.open(p).convert('RGBA');al=im.getchannel('A');w=PX/512*(9 if WANT=='PetCat' else 17)  # thick outer line: grow the shape
    big=al.point(lambda v:255 if v>90 else 0);
    d=np.asarray(big.filter(ImageFilter.GaussianBlur(w*.5)),np.float32)/255
    k=int(w)|1
    grow=big
    for _ in range(int(w)//2):grow=grow.filter(ImageFilter.MaxFilter(3)).filter(ImageFilter.GaussianBlur(.6)).point(lambda v:255 if v>110 else 0)
    grow=grow.filter(ImageFilter.MaxFilter(3)).filter(ImageFilter.GaussianBlur(1.1))
    base=Image.new('RGBA',im.size,(14,10,23,0));base.putalpha(grow);base.alpha_composite(im);base.save(p)
for n in(THINGS if WANT=='all' else WANT.split(',')):shoot(n);print('done',n,flush=True)
