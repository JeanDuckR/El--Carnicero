import json,collections,sys
import os
W=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','src')+os.sep
d=json.load(open(W+'v13/data.json',encoding='utf-8'));p=json.load(open(W+'v13/patio.json',encoding='utf-8'))
AX=116  # x de inicio del ático
def ax(v):return round(v+AX,3)
# ===== GERENCIA (segundo piso) x70..100 z0..20 =====
GW=[[70,0,30,.5],[70,19.5,30,.5],[70,.5,.5,19],[99.5,.5,.5,19],
 [74.5,.5,.5,4.5],[81,.5,.5,4.5],[91,.5,.5,4.5],
 [70.5,5,1,.5],[73.5,5,3.5,.5],[79,5,6,.5],[87,5,7.5,.5],[96.5,5,3,.5],
 [70.5,8,2.5,.5],[75,8,5,.5],[82,8,2,.5],[86.5,8,13,.5],
 [78,8.5,.5,4.5],[83.5,8.5,.5,4.5],[86.5,8.5,.5,4.5],
 [70.5,13,13.5,.5],[86.5,13,4.5,.5],[93,13,6.5,.5],
 [70.5,15.5,3.5,.5],[76,15.5,7,.5],[85,15.5,9,.5],[96,15.5,3.5,.5],
 [79,16,.5,3.5],[90,16,.5,3.5]]
LABDOOR=[91,13,2,.5]
GDOORS=[[71.5,5,2,.5],[77,5,2,.5],[85,5,2,.5],[94.5,5,2,.5],[73,8,2,.5],[80,8,2,.5],[74,15.5,2,.5],[83,15.5,2,.5],[94,15.5,2,.5]]
GROOMS=[['Escalera de gerencia',70.5,.5,4,4.5],['Recepción',75,.5,6,4.5],['Oficina del gerente',81.5,.5,9.5,4.5],['Sala de juntas',91.5,.5,8,4.5],['Pasillo de gerencia',70.5,5.5,29,2.5],['Archivo',70.5,8.5,7.5,4.5],['Baño',78.5,8.5,5,4.5],['Laboratorio',87,8.5,12.5,4.5],['Pasillo norte',70.5,13.5,29,2],['Monitores',70.5,16,8.5,3.5],['Comedor',79.5,16,10.5,3.5],['Dormitorio',90.5,16,9,3.5]]
# muebles: tipo,x,z,w,d,altura de superficie (0 = sin superficie),frente
GF=[['desk',77.4,1.4,3,.8,.95,'s'],['sofa',79.0,4.1,1.6,.75,.45,'n'],['coat',75.4,.9,.4,.4,0,'s'],
 ['bdesk',84.2,1.7,2.6,1.1,.78,'s'],['shelf',82.0,.55,2.4,.45,1.9,'s'],['shelf',86.6,.55,1.8,.45,1.9,'s'],['safe',89.3,.55,1.0,.8,.9,'s'],['globe',82.2,4.0,.6,.6,0,'s'],
 ['table',92.6,1.9,5.4,1.2,.78,'s'],['cab',97.9,.55,1.4,.5,1.1,'s'],
 ['cab',70.5,8.6,.6,4.2,1.3,'e'],['cab',73.0,9.6,.6,2.6,1.3,'e'],['boxes',76.8,12.0,1.0,.8,.6,'n'],
 ['tub',78.6,11.8,1.8,.8,.6,'n'],['toilet',82.7,8.55,.55,.7,.45,'s'],['sink',78.6,8.55,1.1,.5,.85,'s'],
 ['lab',88.0,9.6,2.6,.8,.92,'s'],['lab',88.0,11.6,2.6,.8,.92,'s'],['tank',95.0,9.4,1.6,1.6,0,'s'],['vials',98.8,8.7,.6,3.6,1.6,'w'],['lab',91.6,8.6,2.4,.7,.92,'s'],
 ['mon',71.0,18.6,4.6,.8,.8,'n'],['rack',77.6,16.4,.9,.7,1.9,'w'],
 ['dine',81.6,17.0,6.4,1.3,.79,'s'],['side',88.6,16.1,1.2,.5,.9,'s'],
 ['bed',96.8,16.4,2.6,1.7,.55,'w'],['night',96.0,16.15,.5,.45,.55,'s'],['ward',90.6,16.1,1.4,.6,2.0,'s'],
 ['bench',75.2,5.55,1.6,.45,.45,'s'],['cooler',98.9,5.7,.5,.5,1.1,'w'],['plant',71.1,5.7,.5,.5,0,'s'],['plant',98.9,14.0,.5,.5,0,'w']]
SAFE=[89.8,1.0]
PAINT=[[86.0,.51,'s','G'],[94.5,.51,'s','C'],[75.6,5.51,'s','G2'],[90,7.99,'n','F']]
# ===== ÁTICO (x local 0..30, z 0..20) =====
AWl=[[0,0,30,.5],[0,19.5,30,.5],[0,.5,.5,19],[29.5,.5,.5,19],
 [.5,12,2.5,.5],[5,12,5,.5],[10,12,.5,3.5],[10,17,.5,2.5],
 [18,11,.5,3],[18,16,.5,3.5],[18.5,11,11,.5],
 [20,.5,.5,2],[20,4.5,.5,1.5],[20,6,9.5,.5]]
ALOWl=[[10,15.5,.5,1.5]]
POSTSl=[[6,4],[10,4],[14,4],[6,8.5],[10,8.5],[14,8.5],[14,13.5],[14,17.5],[23,8.5],[27,8.5]]
AROOMSl=[['Ático',.5,.5,19.5,11.5],['Desván',.5,12.5,9.5,7],['Guarida del escritor',18.5,11.5,11,8],['Palomar',20.5,.5,9,5.5]]
AFl=[['sheet',1.0,13.0,1.8,.9,.7,'s'],['sheet',7.2,13.2,1.6,1.4,.9,'s'],['boxes',.9,7.6,1.4,1.0,.8,'e'],['boxes',16.4,1.0,1.6,1.0,.9,'s'],['boxes',11.2,18.0,1.2,1.2,.9,'w'],['sheet',3.4,17.6,1.6,1.4,.8,'n'],
 ['mattress',24.2,17.6,2.0,1.6,.25,'n'],['chest',27.4,17.8,1.3,.75,.7,'n'],['desk2',20.0,17.6,1.6,.8,.78,'n'],['boxes',27.8,1.0,1.4,1.0,.9,'s'],['cage2',21.0,.8,1.2,.9,1.0,'s']]
CHESTl=[28.05,18.15]
WRITINGl=[24.0,11.5]
# ===== SÓTANO AMPLIADO x40..56 z16..35 =====
BW=[[40,16,1,19],[55,16,1,19],[40,34,16,1],[47.5,16,.5,10],[41,26,1.5,.5],[45.5,26,9.5,.5],[48,26.5,.5,2.5],[48,31,.5,3]]
BREPL={'41.0,15.0,6.5,1.0':[[41,15,2,1],[45,15,2.5,1]],'49.0,15.0,6.0,1.0':[[49,15,2,1],[53,15,2,1]]}
BDOORS=[[43,15,2,1],[51,15,2,1],[42.5,26,3,.5],[48,29,.5,2]]
FLOOD=[41,17,6.5,9]
BROOMS=[['Pasillo inundado',41,16,6.5,10],['Planta de agua',48,16,7,10],['Cámara de pruebas',41,26.5,7,7.5],['Morgue',48.5,26.5,6.5,7.5]]
BF=[['wtank',48.6,19.6,1.8,1.8,0,'s'],['wtank',52.6,19.6,1.8,1.8,0,'s'],['panel',54.3,22.6,.6,1.4,1.2,'w'],
 ['surg',43.6,27.6,1.8,.8,.9,'s'],['surg',41.4,29.8,1.6,.8,.9,'s'],['ttank',45.8,30.8,1.4,1.4,0,'s'],['chair',43.8,31.4,.8,.8,.5,'s'],
 ['drawers',54.3,27.0,.7,6.6,1.9,'w'],['autopsy',49.6,27.9,2.0,.9,.9,'s'],['bags',49.2,31.6,2.0,1.2,.3,'s'],['incin',50.8,33.2,1.6,.8,0,'n']]
VALVES=[[49.4,16.05,'s'],[54.95,18.0,'w'],[51.6,25.95,'n']]
VPTS=[[49.4,16.9],[54.2,18.0],[51.6,25.2]]
# ===== escaleras =====
STAIRS=[{'id':'up','x':1.5,'z':4.1,'tx':73.6,'tz':4.2,'r':1.3,'yaw':3.14159},{'id':'down','x':71.6,'z':4.0,'tx':1.5,'tz':4.6,'r':1.2,'yaw':0},
        {'id':'attic','x':76.6,'z':10.9,'tx':ax(3.2),'tz':3.6,'r':1.3,'yaw':3.14159},{'id':'archivo','x':ax(2.8),'z':2.0,'tx':75.4,'tz':11.2,'r':1.2,'yaw':0}]
STAIRG=[.5,.5,2,3.0]     # escalera de subida (planta baja), sólida
STAIRGATE=[.5,3.5,2,.3]  # reja eléctrica al pie
GHOLE=[70.5,.5,2.2,3.0]  # hueco de la escalera en gerencia
AHOLE=[ax(2.2),1.4,1.2,1.2]
# ===== enemigos, prisioneros, comida, monedas =====
ENE=[[76,3.4,'pistola'],[86.2,3.4,'cuchillo'],[95.6,4.2,'club'],[80,6.8,'navaja'],[94,12.2,'escopeta'],[74.6,11.2,'basic'],[83,14.4,'mazo'],[95.4,18.6,'pistola'],[85,18.9,'club'],[74.4,17.2,'navaja'],
     [ax(2),6,'club'],[ax(8.6),10.6,'cuchillo'],[ax(24.6),3.4,'navaja'],[ax(1.6),17.0,'basic'],
     [51.6,23.4,'pistola'],[44.6,29.4,'mazo'],[52,30.6,'cuchillo'],[50.6,23.4,'club']]
CAPS=[[42.4,33.0],[46.6,28.4],[ax(25.0),3.5]]
FOODS=[['apple',77.6,4.4],['lettuce',97.8,18.8],['banana',ax(2.2),17.8],['orange',49.4,33.4],['apple',ax(9.6),2.2],['lettuce',73.2,17.0]]
COINS=[[73.2,6.8],[90.4,6.8],[78.6,14.6],[95.2,14.4],[ax(9.4),8.0],[ax(19.4),13.0],[52.2,22.6],[44.0,32.4],[85.2,10.8],[ax(4),10.5],[87.6,18.8],[82.2,11.0]]
LAMPS=[[72.5,2.6,0xffd9a0],[78,2.8,0xffe0b0],[86,2.8,0xffd090],[95.5,2.8,0xfff0d0],[76,6.8,0xfff0d0],[92,6.8,0xfff0d0],[74.2,10.8,0xffe0b0],[81,10.8,0xddffee],[92.5,10.8,0xc8ffd8],[79,14.5,0xffe0b0],[93,14.5,0xfff0d0],[74.6,17.8,0x9ab8ff],[84.6,17.8,0xffb070],[95,17.8,0xffc890],
       [ax(3.2),3.4,0xffb060],[ax(12),6.4,0xffa050],[ax(5.4),16,0xff9a40],[ax(24.2),15.4,0xff5a30],[ax(25),3.2,0x8aa8ff],
       [44.2,20.5,0x9aff9a],[51.6,21.6,0x9aff9a],[44.6,30.2,0xe8f0ff],[51.6,30.4,0xe8f0ff]]
NOTEPOS={'N1':[6.4,11.3,0],'N2':[78.4,1.8,.96],'N3':[75.2,12.4,0],'N4':[44.2,13.6,0],'N5':[45.0,27.2,0],'N6':[92.0,14.6,0],'N7':[98.0,12.3,0],'N8':[84.0,17.25,.8],'N10':[ax(6.6),17.2,0],'N11':[53.6,33.3,0],'N12':[51.5,21.0,0],'N13':[98.6,18.9,0],'N14':[12.6,18.6,0],'N15':[94.0,2.4,.79],'N16':[73.4,17.9,0]}
SPOTS={'wrench':[[19.0,9.1,0],[12.8,9.0,.89],[27.0,13.3,.89],[10.5,16.0,0],[4.2,10.6,0]],'cutter':[[51.0,6.9,0],[53.6,2.6,0],[44.5,13.2,0],[46.0,4.6,0]],'azul':[[44.4,28.0,.9],[46.8,32.9,0],[42.2,30.2,.9]],'crowbar':[[50.4,28.35,.9],[53.6,32.9,0],[51.6,30.2,0]],'card':[[97.6,17.4,.55],[85.4,17.6,.79],[96.4,2.5,.78],[73.3,10.6,1.3]]}
data=dict(AX=AX,GW=GW,LABDOOR=LABDOOR,GDOORS=GDOORS,GROOMS=GROOMS,GF=GF,SAFE=SAFE,PAINT=PAINT,
 AW=[[ax(w[0]),w[1],w[2],w[3]] for w in AWl],ALOW=[[ax(w[0]),w[1],w[2],w[3]] for w in ALOWl],POSTS=[[ax(x),z] for x,z in POSTSl],
 AROOMS=[[r[0],ax(r[1]),r[2],r[3],r[4]] for r in AROOMSl],AF=[[f[0],ax(f[1])]+f[2:] for f in AFl],CHEST=[ax(CHESTl[0]),CHESTl[1]],WRITING=[ax(WRITINGl[0]),WRITINGl[1]],
 ADOORS=[[ax(3),12,2,.5],[ax(18),14,.5,2],[ax(20),2.5,.5,2]],
 BW=BW,BDOORS=BDOORS,FLOOD=FLOOD,BROOMS=BROOMS,BF=BF,VALVES=VALVES,VPTS=VPTS,STAIRS=STAIRS,STAIRG=STAIRG,STAIRGATE=STAIRGATE,GHOLE=GHOLE,AHOLE=AHOLE,
 ENE=ENE,CAPS=CAPS,FOODS=FOODS,COINS=COINS,LAMPS=LAMPS,NOTEPOS=NOTEPOS,SPOTS=SPOTS)
json.dump(data,open(W+'v18/world18.json','w',encoding='utf-8'),ensure_ascii=False)
json.dump(BREPL,open(W+'v18/brepl.json','w',encoding='utf-8'))
# ===== validación =====
base=[]
for w in d['LEVEL']['walls']:
    k=','.join(str(float(v)) for v in w);base+=BREPL.get(k,[w])
AW=data['AW'];AF=data['AF'];POSTS=data['POSTS']
solid=base+p['PW']+GW+AW+BW+[STAIRG,GHOLE,AHOLE]+[[x-.15,z-.15,.3,.3] for x,z in POSTS]
for f in GF+AF+BF: solid.append(f[1:5])
for x,z in d['BAR']: solid.append([x-.3,z-.3,.6,.6])
for c in d['CRATE']: solid.append([c[0]-.5,c[1]-.5,1,1])
for x,z in d['TABLE']: solid.append([x-.6,z-.3,1.2,.6])
for x,z,w in d['CONVS']: solid.append([x-w/2,z-.4,w,.8])
solid.append([d['GEN']['x']-.95,d['GEN']['z']-.55,1.9,1.1])
def blocked(x,z,r,ex,skip=()):
    for w in solid+ex:
        if any(w is s for s in skip):continue
        if x+r>w[0] and x-r<w[0]+w[2] and z+r>w[1] and z-r<w[1]+w[3]: return True
    return False
def reach(sx,sz,ex,box,lowok=False):
    st=.1;q=collections.deque([(round(sx/st),round(sz/st))]);seen={q[0]}
    exs=ex+([] if lowok else data['ALOW'])
    while q:
        a,b=q.popleft()
        for da,db in ((1,0),(-1,0),(0,1),(0,-1)):
            n=(a+da,b+db)
            if n in seen:continue
            x,z=n[0]*st,n[1]*st
            if x<box[0] or z<box[1] or x>box[2] or z>box[3]:continue
            if blocked(x,z,.3,exs):continue
            seen.add(n);q.append(n)
    return seen
def has(S,x,z,r=8):
    a,b=round(x/.1),round(z/.1)
    return any((a+i,b+j) in S for i in range(-r,r+1) for j in range(-r,r+1) if i*i+j*j<=r*r)
ok=True
def chk(name,v):
    global ok
    if not v: ok=False
    print(('  OK ' if v else '  XX ')+name)
for s in STAIRS:
    if blocked(s['tx'],s['tz'],.3,[]): print('  LLEGADA BLOQUEADA',s);ok=False
G1=reach(73.6,4.2,[LABDOOR],(69,-1,101,21));G2=reach(73.6,4.2,[],(69,-1,101,21))
chk('gerencia: bajada',has(G1,71.6,4.0,9));chk('archivo trampilla',has(G1,76.6,10.9,10));chk('caja fuerte',has(G1,SAFE[0],SAFE[1]+.9,9));chk('lab cerrado',not has(G1,95,11.2));chk('lab puerta',has(G1,92,14.2));chk('lab abierto',has(G2,95.2,11.8))
for r in GROOMS: chk('sala '+r[0],has(G2,r[1]+r[3]/2,r[2]+r[4]/2,14) or has(G2,r[1]+1,r[2]+1,14))
A1=reach(data['STAIRS'][2]['tx'],3.6,[],(AX-1,-1,AX+31,21));A2=reach(data['STAIRS'][2]['tx'],3.6,[],(AX-1,-1,AX+31,21),True)
chk('ático: bajada',has(A1,ax(2.8),2.0,10));chk('escritura',has(A1,data['WRITING'][0],data['WRITING'][1]+.6,10));chk('baúl',has(A1,data['CHEST'][0],data['CHEST'][1]-.7,10));chk('desván',has(A1,ax(3),16));chk('palomar',has(A1,ax(25),3));chk('pasadizo bajo (agachado)',has(A2,ax(11.5),16.2,4))
B0=reach(43.5,12,[FLOOD],(39,-1,57,36));B1=reach(43.5,12,[],(39,-1,57,36))
chk('planta de agua',has(B0,51.5,21));[chk('válvula %d'%i,has(B0,v[0],v[1],6)) for i,v in enumerate(VPTS)];chk('pruebas con agua: cerrado',not has(B0,44,30));chk('pruebas seco',has(B1,44,30));chk('morgue seco',has(B1,52,30));chk('celdas viejas',has(B0,52,12))
R0=reach(3,14.7,[STAIRGATE],(-1,-1,31,20))
chk('planta baja: pie de escalera',has(R0,1.5,4.1,8))
for k,v in SPOTS.items():
    for x,z,y in v:
        S_=G2 if 69<x<101 else B1 if 39<x<57 else R0
        chk('objeto %s (%.1f,%.1f)'%(k,x,z),has(S_,x,z,12))
for e in ENE:
    if blocked(e[0],e[1],.3,[]): print('  ENEMIGO DENTRO',e);ok=False
for c in CAPS:
    if blocked(c[0],c[1],.9,[]): print('  JAULA CHOCA',c);ok=False
for f in FOODS:
    if blocked(f[1],f[2],.15,[]): print('  COMIDA DENTRO',f);ok=False
for c in COINS:
    if blocked(c[0],c[1],.15,[]): print('  MONEDA DENTRO',c);ok=False
for k,(x,z,y) in NOTEPOS.items():
    if y==0 and blocked(x,z,.12,[]): print('  NOTA DENTRO',k);ok=False
    S_=G2 if 69<x<101 else B1 if 39<x<57 else A1 if x>AX-1 else R0
    chk('nota %s alcanzable'%k,has(S_,x,z,12))
print('TODO OK' if ok else 'HAY PROBLEMAS')
