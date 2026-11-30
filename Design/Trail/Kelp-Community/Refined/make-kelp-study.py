"""Editable vector studies for PuffPuff's community kelp. No game/master writes."""
from pathlib import Path
import math
import copy
import xml.etree.ElementTree as ET

OUT=Path(__file__).resolve().parent
NS='http://www.w3.org/2000/svg'
ET.register_namespace('',NS)
AFF='https://www.affinity.studio/'
ET.register_namespace('affinity',AFF)
INK='#42776e'
PALETTE=['#548e79','#659e82','#71b798','#88c4a0','#9acda7']
leaf_outlines=[]

def el(tag,**attrs):
    return ET.Element('{'+NS+'}'+tag,{k.replace('_','-'):str(v) for k,v in attrs.items()})
def add(parent,tag,**attrs):
    node=el(tag,**attrs);parent.append(node);return node
def group(parent,key,label):
    node=add(parent,'g',id=key);node.set('{'+AFF+'}id',label);return node
def unique_ids(root,prefix):
    # Repeated thumbnails and three assets must not share SVG IDs. Keep the
    # friendly Affinity layer names independent from machine identifiers.
    for i,node in enumerate(root.iter()):
        if 'id' in node.attrib:
            if '{'+AFF+'}id' not in node.attrib:
                node.set('{'+AFF+'}id',node.get('id').replace('-', ' '))
            node.set('id',f'{prefix}-{i:04}')
def path(parent,name,d,fill,stroke=INK,width=2.1):
    return add(parent,'path',id=name,d=d,fill=fill,stroke=stroke,stroke_width=width,stroke_linecap='round',stroke_linejoin='round')
def point(p):return f'{p[0]:.5f},{p[1]:.5f}'
def curve(points,close=False):
    result='M'+point(points[0])
    # Periodic handles give the closing seam the same smooth tangent as every
    # other node. Never finish a leaf with a straight closing segment.
    count=len(points)
    for i in range(count if close else count-1):
        def p(j):return points[j%count] if close else points[max(0,min(count-1,j))]
        p0,p1,p2,p3=p(i-1),p(i),p(i+1),p(i+2)
        c1=tuple(p1[j]+(p2[j]-p0[j])/6 for j in (0,1))
        c2=tuple(p2[j]-(p3[j]-p1[j])/6 for j in (0,1))
        result+=' C'+point(c1)+' '+point(c2)+' '+point(p2)
    return result+(' Z' if close else '')
def bezier(ps,t):
    s=1-t
    return tuple(s**3*ps[0][j]+3*s*s*t*ps[1][j]+3*s*t*t*ps[2][j]+t**3*ps[3][j] for j in (0,1))

def blade(parent,name,base,tip,width,bend,color,phase=0):
    leaf=group(parent,name+'-leaf',name.replace('-', ' ').title())
    # Broad undulations along a long, tapered blade, with a continuous midrib.
    dx=tip[0]-base[0];dy=tip[1]-base[1];length=math.hypot(dx,dy)
    nx=-dy/length;ny=dx/length
    left=[];right=[];mid=[]
    for i in range(17):
        t=i/16
        bow=bend*.42*math.sin(math.pi*t)+width*.34*math.sin(3*math.pi*t)*math.sin(math.pi*t)
        c=(base[0]+dx*t+nx*bow,base[1]+dy*t+ny*bow)
        mid.append(c)
        envelope=math.sin(math.pi*t)**.8
        w=width*envelope*(.88+.20*math.sin(5*math.pi*t+phase))
        offset=width*.14*math.sin(4*math.pi*t+phase)*envelope
        left.append((c[0]+nx*(w+offset),c[1]+ny*(w+offset)))
        right.append((c[0]-nx*(w-offset),c[1]-ny*(w-offset)))
    outline=left+right[-2:0:-1]
    leaf_outlines.append((name,outline))
    path(leaf,name+'-outline',curve(outline,True),color,width=1.9)
    path(leaf,name+'-midrib',curve(mid[1:14]),'none','#c4dfc0',1.15)
    return leaf

def stalk(parent,index,ps,seed,front=True):
    g=group(parent,f'frond-{index}-clearable-clump',f'Frond {index+1:02} — clearable clump')
    color=PALETTE[(index+seed)%len(PALETTE)]
    stalks=group(g,f'Stalks-{index}','Stalks')
    # Exact de Casteljau subdivision: one cubic, not many sampled tiny curves.
    # End under the terminal leaf so there is no exposed stalk spur.
    t=.735
    def mix(a,b):return tuple(a[j]+t*(b[j]-a[j]) for j in (0,1))
    p01,p12,p23=mix(ps[0],ps[1]),mix(ps[1],ps[2]),mix(ps[2],ps[3])
    p012,p123=mix(p01,p12),mix(p12,p23)
    stem='M'+point(ps[0])+' C'+point(p01)+' '+point(p012)+' '+point(mix(p012,p123))
    # Visible outline is 1.9 on each side, matching the leaf outline.
    path(stalks,f'Stalk-{index}-outline',stem,'none',INK,6.9)
    path(stalks,f'Stalk-{index}-fill',stem,'none',color,3.1)
    leaves=group(g,f'Leaves-{index}','Leaves')
    height=ps[0][1]-ps[3][1]
    positions=[.18,.39,.60,.77] if height>130 else [.23,.48,.72]
    for j,t in enumerate(positions):
        b=bezier(ps,t)
        side=-1 if (j+index+seed)%2 else 1
        # Leaves rise with the current; length/width remain kelp-like, never oval.
        reach=42+((j*7+index*11+seed*3)%20)
        rise=36+((index*5+j*13)%24)
        tx=max(17,min(283,b[0]+side*reach))
        ty=max(22,b[1]-rise)
        w=9.5+((index+j+seed)%3)*1.05
        leaf=blade(leaves,f'blade-{index}-{j}',b,(tx,ty),w,side*(9+((index+j)%3)*3),PALETTE[(index+j+seed)%len(PALETTE)],j*.7)
        # Small floats sit at the attachment, rather than rows of round leaves.
        add(leaf,'ellipse',id=f'float-{index}-{j}',cx=b[0]+side*2,cy=b[1]-2,rx=2.5,ry=3.5,fill=color,stroke=INK,stroke_width=1.2)
    b=bezier(ps,.71);end=ps[-1]
    blade(leaves,f'terminal-blade-{index}',b,(end[0]+((index%3)-1)*12,end[1]-15),9.5,(-1 if index%2 else 1)*9,color)

source=ET.parse('/Users/gtgchlode/code/puffpuff/Design/Trail/kelpForest.svg').getroot()[0]
ground=[copy.deepcopy(n) for n in source if n.get('id','') in ('lagoon-shadow','root-mound')]
pebbles=[copy.deepcopy(n) for n in source if n.get('id','').startswith('root-pebble')]

SPECS=[
 ('Tall-Thicket','Tall thicket','Doorways and narrow passages',[
  [(90,246),(62,195),(90,104),(80,61)],
  [(195,246),(222,191),(178,120),(208,61)],
  [(139,246),(115,177),(162,91),(139,40)],
  [(65,248),(90,196),(45,147),(65,113)],
  [(117,249),(155,170),(91,125),(113,75)],
  [(175,249),(157,174),(208,130),(184,82)],
  [(227,247),(195,212),(251,175),(239,132)]
 ]),
 ('Wide-Tangle','Wide tangle','Shopfronts and community buildings',[
  [(81,247),(59,208),(58,139),(26,117)],
  [(151,247),(115,173),(109,116),(86,80)],
  [(220,247),(244,198),(225,135),(268,119)],
  [(113,249),(94,181),(142,110),(122,65)],
  [(187,248),(223,197),(156,135),(176,86)],
  [(57,250),(88,206),(95,159),(70,130)],
  [(239,248),(202,203),(194,149),(226,121)],
  [(151,251),(190,205),(143,153),(152,123)]
 ]),
 ('Low-Overgrowth','Low overgrowth','Gardens and gathering places',[
  [(81,248),(60,225),(70,180),(31,158)],
  [(139,248),(171,202),(125,158),(112,122)],
  [(213,248),(235,207),(234,184),(268,159)],
  [(105,250),(85,215),(118,184),(89,153)],
  [(180,250),(153,203),(195,156),(180,127)],
  [(56,251),(98,224),(82,193),(51,190)],
  [(239,250),(211,225),(223,198),(248,181)],
  [(151,252),(178,226),(145,204),(143,169)]
 ])]

def asset(spec,seed):
    key,title,subtitle,stems=spec
    root=el('svg',width=900,height=900,viewBox='0 0 300 300')
    body=group(root,key,title)
    g=group(body,'sand-and-shadow','Sand and shadow')
    for n in ground:g.append(copy.deepcopy(n))
    rear=group(body,'back-growth','Back growth')
    for i in range(4):
        x=98+i*35
        h=[115,143,129,105][i] if seed==0 else ([98,125,114,94][i] if seed==1 else [68,95,89,65][i])
        ribbon=group(rear,f'back-ribbon-{i}-clearable-clump',f'Ribbon {i+1:02} — clearable clump')
        leaves=group(ribbon,f'Ribbon-Leaves-{i}','Leaves')
        blade(leaves,f'back-ribbon-{i}',(x,245),(x+(-1 if i%2 else 1)*26,245-h),15,(-1 if i%2 else 1)*18,PALETTE[i%2],i)
    front=group(body,'front-growth','Front growth')
    for i,ps in enumerate(stems):stalk(rear if i<3 else front,i,ps,seed,i>=3)
    roots=group(body,'holdfasts','Holdfasts')
    for i,ps in enumerate(stems):
        x,y=ps[0]
        path(roots,f'root-{i}',f'M{x-7},{y+2} Q{x-3},{y-4} {x},{y-1} Q{x+4},{y-4} {x+8},{y+3}','none',INK,2)
    g=group(body,'sand-pebbles','Sand pebbles')
    for n in pebbles:g.append(copy.deepcopy(n))
    unique_ids(root,key)
    ET.ElementTree(root).write(OUT/f'Kelp-{key}.svg',encoding='unicode',xml_declaration=True)
    return body

assets=[asset(s,i) for i,s in enumerate(SPECS)]
sheet=el('svg',width=1380,height=770,viewBox='0 0 1380 770')
add(sheet,'rect',id='study-background',width=1380,height=770,fill='#eaf4e9')
def label(parent,txt,x,y,size=20,color='#214e4b',**kw):
    t=add(parent,'text',x=x,y=y,font_family='Chalkboard SE',font_size=size,fill=color,**kw);t.text=txt
label(sheet,'puffpuff · kelp for the community',42,51,30)
label(sheet,'Long, wavy blades. Overlapping clumps. Three places to uncover.',42,85,18,'#4c7c70')
for i,(spec,art) in enumerate(zip(SPECS,assets)):
    x=32+452*i
    panel=add(sheet,'g',id=spec[0]+'-study-panel')
    add(panel,'rect',x=x,y=116,width=412,height=612,rx=22,fill='#d2e9dc')
    label(panel,spec[1],x+24,156,25)
    label(panel,spec[2],x+24,184,16,'#4c7c70')
    large=group(panel,spec[0]+'-editable-art','Editable artwork')
    large.set('transform',f'translate({x+8},204) scale(1.32)')
    large.append(copy.deepcopy(art))
    label(panel,'Small-size check',x+24,636,15,'#4c7c70')
    thumb=group(panel,spec[0]+'-small-preview','Small preview')
    thumb.set('transform',f'translate({x+280},604) scale(.36)')
    thumb.append(copy.deepcopy(art))
    label(panel,'Leaves and Stalks in each frond',x+24,667,15,'#4c7c70')
    label(panel,'Separate outline, vein and float',x+24,690,15,'#4c7c70')
unique_ids(sheet,'Kelp-study')
ET.ElementTree(sheet).write(OUT/'Kelp-Community-Refined.svg',encoding='unicode',xml_declaration=True)
print(OUT/'Kelp-Community-Refined.svg')
