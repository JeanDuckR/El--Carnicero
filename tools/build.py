import re,json
import os
W=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','src')+os.sep
OUT=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','dist')+os.sep
s=open(W+'v12_final.html',encoding='utf-8').read()
D=json.load(open(W+'v13/data.json',encoding='utf-8'));P=json.load(open(W+'v13/patio.json',encoding='utf-8'));NOTES=json.load(open(W+'v13/notes.json',encoding='utf-8'))
def rep(old,new,c=1):
    global s
    assert s.count(old)==c,(s.count(old),old[:100])
    s=s.replace(old,new)
def span(name):
    i=s.index('const '+name+'=');j=i+len('const '+name+'=');st=[];k=j
    while True:
        ch=s[k]
        if ch in '[{':st.append(ch)
        elif ch in ']}':
            st.pop()
            if not st:break
        elif ch in '"\'':
            q=ch;k+=1
            while s[k]!=q:
                if s[k]=='\\':k+=1
                k+=1
        k+=1
    return j,k+1
def setlit(name,val):
    global s
    j,k=span(name);s=s[:j]+val+s[k:]
J=lambda v:json.dumps(v,ensure_ascii=False,separators=(',',':'))
BREPL=json.load(open(W+'v18/brepl.json',encoding='utf-8'));_nw=[]
for _w in D['LEVEL']['walls']:
    _k=','.join(str(float(v)) for v in _w);_nw+=BREPL.get(_k,[_w])
D['LEVEL']['walls']=_nw
D['COINSPOTS']=[[1.5,4.7] if c==[1.5,2] else c for c in D['COINSPOTS']]
L=D['LEVEL'];L['walls']=L['walls']+P['PW']
setlit('LEVEL','{walls:'+J(L['walls'])+',lows:'+J(L['lows'])+',gates:'+J(L['gates'])+'}')
setlit('ENEMIES',J(D['ENEMIES']+P['ENE']));setlit('CAPS',J(D['CAPS']+P['CAPS']));setlit('FOODS',J(D['FOODS']+P['FOODS']))
setlit('BAR',J(D['BAR']+P['BAR']));setlit('CRATE',J(D['CRATE']+[[17.3,33.0,1] if c[:2]==[12.9,33.4] else c for c in P['CRATE']]));setlit('TABLE',J(D['TABLE']+P['TABLE']))
setlit('LAMPS',J(D['LAMPS']+P['LAMPS']));setlit('SHOPS',J(D['SHOPS']+[P['SHOP']]));setlit('COINSPOTS',J(D['COINSPOTS']+P['COINS']))
setlit('NOTES',J(NOTES))
T=D['TERMS'];T[0]['msg']='TERMINAL: "LLAVE ROJA: Almacén de Carne (cuartito, entrada por la ventilación). LLAVE AZUL: Cuarto de Seguridad. LLAVE DORADA: calderas del sótano (escalera en Mantenimiento). Las tres llaves abren la puerta principal al patio."'
T[1]['msg']='TERMINAL: "El generador abre las rejas eléctricas. El portón del patio solo se abre con la tarjeta del capataz, desde el panel de la torre de vigilancia. Al abrirlo suena la alarma y se abre el barracón."'
setlit('TERMS',J(T))
# enemigos: jefe
rep("&&d<W.rng*1.25&&!peace){H('whack',e);hurtP(T,W.dmg,e)}","&&d<W.rng*1.25&&(!peace||e.t=='jefe')){H('whack',e);hurtP(T,W.dmg,e)}")
rep("e.m.position.set(e.x,0,e.z);continue}e.m.rotation.y=Math.atan2(dx,dz);","e.m.position.set(e.x,0,e.z);continue}e.m.rotation.y=Math.atan2(dx,dz);if(e.t=='jefe'){bossUpd(e,T,d,W,dx,dz);e.m.position.set(e.x,0,e.z);continue}")
rep("if(e.t=='club'){","if(e.t=='club'||e.t=='jefe'){")
rep("{basic:3,club:5,navaja:5,cuchillo:6,mazo:10,pistola:8,escopeta:12}[e.t]||4","{basic:3,club:5,navaja:5,cuchillo:6,mazo:10,pistola:8,escopeta:12,jefe:40}[e.t]||4")
rep("if(S.z>20.3)end('win')","if(S.z>36.6)end('win')")
rep("Math.round(20*sc+sc*.5)","Math.round(37*sc+sc*.5)")
rep("txt('SALIDA \\u25bc',14.5,19.3,","txt('PATIO \\u25bc',14.5,19.3,")
# HUD con cache (menos trabajo por cuadro)
m=re.search(r"\$\('ms'\)\.innerHTML=.*?\(sur\)';",s);assert m
s=s[:m.start()]+"{const oh=objHTML();if(oh!==hud._o){hud._o=oh;$('ms').innerHTML=oh}}"+s[m.end():]
rep("$('msg').textContent=S.mt>0?S.msg:'';","{const mt=S.mt>0?S.msg:'';if(mt!==hud._m){hud._m=mt;$('msg').textContent=mt}}")
rep("$('tip').innerHTML=(ni?'[E] '+ni.l+'<br>':'')+(ne?'[F] Comer '+ne.label:'')}","{const th=(ni?'[E] '+ni.l+'<br>':'')+(ne?'[F] Comer '+ne.label:'');if(th!==hud._t){hud._t=th;$('tip').innerHTML=th}}}")
# finales
m=re.search(r"\(c\?'Silencio\. Solo quedas.*?La fábrica sigue funcionando\.'\)\)",s);assert m
s=s[:m.start()]+"endTxt(c,r)"+s[m.end():]
rep("netSend(W)}","netSnapX(W);netSend(W)}")
rep("re\\u00fane las 3 llaves (roja, azul y dorada) y escapa por la entrada principal.","re\\u00fane las 3 llaves y sal al patio. Derrota al capataz, usa su tarjeta en la torre de vigilancia y resiste mientras se abre el port\\u00f3n.")
rep("['Javier Simpape',0],['Dante Pérez',0],['Gaspar Kerrol',0]];","['Javier Simpape',0],['Benjamín Pérez',0],['Gaspar Kerrol',0]];")  # lista vieja sin uso, por si acaso
rep('[["Javier Simpape",0],["Valentino Torres",0],["Gaspar Kerrol",0],["Mara Pinte",1],["Dante Pérez",0],["Zahir Robinson",0],["Alonso Pezuña",0],["Alonso Menz",0]]','[["Javier Simpape",0],["Zahir Robinson",0],["Gaspar Kerrol",0],["Kimey Pinto",0],["Benjamín Pérez",0],["Valentino Torres",0],["Alonso Pezuña",0],["Alonso Menz",0]]')
rep('const RUSTTX=toTex(rustCanvas()),WOODTX=toTex(woodCanvas()),BRLTX=toTex(barrelCanvas()),MEATTX=toTex(meatCanvas()),BLADETX=toTex(bladeCanvas());','const _cRu=rustCanvas(),_cWo=woodCanvas(),_cBr=barrelCanvas(),_cMe=meatCanvas(),_cBl=bladeCanvas();const RUSTTX=toTex(_cRu),WOODTX=toTex(_cWo),BRLTX=toTex(_cBr),MEATTX=toTex(_cMe),BLADETX=toTex(_cBl);const PBRX=pbrMaps({rust:_cRu,wood:_cWo,barrel:_cBr,meat:_cMe,blade:_cBl});')
rep('const WOODM=new THREE.MeshStandardMaterial({map:WOODTX,roughness:.85}),RUSTM=new THREE.MeshStandardMaterial({map:RUSTTX,roughness:.6,metalness:.45}),MEATM=new THREE.MeshStandardMaterial({map:MEATTX,roughness:.4}),BELTM=new THREE.MeshStandardMaterial({color:0x151515,roughness:.7}),BLADEM=new THREE.MeshStandardMaterial({map:BLADETX,metalness:.85,roughness:.28});','const WOODM=new THREE.MeshStandardMaterial({map:WOODTX,bumpMap:PBRX.wood.b,bumpScale:.03,roughnessMap:PBRX.wood.r,roughness:PBRX.wood.r?1:.85}),RUSTM=new THREE.MeshStandardMaterial({map:RUSTTX,bumpMap:PBRX.rust.b,bumpScale:.025,roughnessMap:PBRX.rust.r,roughness:PBRX.rust.r?1:.6,metalness:.5}),MEATM=new THREE.MeshStandardMaterial({map:MEATTX,bumpMap:PBRX.meat.b,bumpScale:.04,roughnessMap:PBRX.meat.r,roughness:PBRX.meat.r?1:.4}),BELTM=new THREE.MeshStandardMaterial({color:0x151515,roughness:.7}),BLADEM=new THREE.MeshStandardMaterial({map:BLADETX,bumpMap:PBRX.blade.b,bumpScale:.005,roughnessMap:PBRX.blade.r,metalness:.9,roughness:PBRX.blade.r?1:.28});')
rep('const WALLM=[0,1].map(i=>new THREE.MeshStandardMaterial({map:WALLTX[i],normalMap:WALLN[i],roughness:.92}));',"const WALLM=[0,1].map(i=>new THREE.MeshStandardMaterial({map:WALLTX[i],normalMap:WALLN[i],roughnessMap:PERF?null:toTex(pbrRough([_w0,_w1][i][0],'wall')),roughness:PERF?.92:1}));")
rep('for(let i=0;i<22;i++){const h=new THREE.Mesh(new THREE.CylinderGeometry(.14,.2,1.1,16),hk);h.position.set(15+Math.random()*14,2.3,1+Math.random()*3.5);scene.add(h)}','for(let i=0;i<22;i++)meatHang(15+((i/3|0)+.5)*1.75+(Math.random()-.5)*.5,[1.4,2.75,4.1][i%3]);')
rep('scene.add(b,cd);return{x:a[0],z:a[1],col:a[2],bm:bm,ph:Math.random()*9,k:1}});','scene.add(b,cd);lampShade(a[0],a[1]);return{x:a[0],z:a[1],col:a[2],bm:bm,ph:Math.random()*9,k:1}});')
rep('new THREE.MeshStandardMaterial({map:new THREE.CanvasTexture(c),roughness:.8}));m.position.set(x,y,z);m.rotation.y=ry;scene.add(m)}','signMat(c,col));m.position.set(x,y,z);m.rotation.y=ry;scene.add(m)}')
rep('if(hit(b.x,b.z,.02)||b.life<=0)b.dead=1;else if(bulHit(b))b.dead=1}','if(hit(b.x,b.z,.02)){b.dead=1;fxImpact(b.x-b.vx*.6,1.25,b.z-b.vz*.6)}else if(b.life<=0)b.dead=1;else if(bulHit(b))b.dead=1}')
rep('while(_acc>=16.6&&_n<8){if(S.hs>0)','while(_acc>=16.6&&_n<8){_ipx=S.x;_ipz=S.z;if(S.hs>0)')
rep('cam.position.set(S.x+Math.sin(bt*.5)*.012*bb','cam.position.set(camIX()+Math.sin(bt*.5)*.012*bb')
rep('(Math.random()-.5)*.06*shk,S.z);','(Math.random()-.5)*.06*shk,camIZ());')
rep('hud();mirrorPass();drawMini();v7frame();v8frame();v11frame();R.render(scene,cam)}','hud();mirrorPass();if((_vf&1)==0)drawMini();v7frame();v8frame();v11frame();if(!(paused&&uiOpen)||(++_pzc%5)==0)R.render(scene,cam)}')
rep('walkAnim(e.m,dm>.003,ch,ch)}','if(e.m.visible)walkAnim(e.m,dm>.003,ch,ch)}')
rep('walkAnim(a.m,dm>.003,false,false)}','if(a.m.visible)walkAnim(a.m,dm>.003,false,false)}')
rep("function nameTag(t,col){const[c,k]=cv(256,64);k.font='bold 30px Georgia,serif';","function nameTag(t,col){const[c,k]=cv(256,64);let _fs=30;k.font='bold 30px Georgia,serif';while(k.measureText(t).width>244&&_fs>14){_fs-=2;k.font='bold '+_fs+'px Georgia,serif'}")
rep("(!peace||e.t=='jefe')){H('whack',e)","(!peace||e.t=='jefe'||e.t=='traje'||e.t=='trajep')){H('whack',e)")
rep("e.m.rotation.y=Math.atan2(dx,dz);if(e.t=='jefe'){bossUpd(e,T,d,W,dx,dz);","if(e.t!='jefe')faceUpd(e,dx,dz);else e.m.rotation.y=Math.atan2(dx,dz);if(e.t=='jefe'){bossUpd(e,T,d,W,dx,dz);")
rep('if((S.t+e.id)%6==0)e.vis=d<(W.ranged?13:7)&&los(e.x,e.z,T.x,T.z);','if((S.t+e.id)%6==0)e.vis=perceive(e,T,d,W);')
rep("if(!peace&&see){if(!e.al2){e.al2=1;H('shout',e)}","if((!peace||e.t=='traje'||e.t=='trajep')&&see){if(!e.al2){e.al2=1;H('shout',e)}")
rep('else{e.w+=(Math.random()-.5)*.3;mv(e,Math.cos(e.w)*.012,Math.sin(e.w)*.012,.3)}}','else wanderUpd(e)}')
rep("const NETV=1,","const NETV=3,")
W18D=open(W+'v18/world18.json',encoding='utf-8').read()
V18JS='\n'.join(open(W+'v18/'+f,encoding='utf-8').read() for f in ['tex18.js','furn18.js','world18.js','items18.js','missions18.js','boss18.js','ending18.js','tweaks18.js']).replace('/*W18DATA*/null',W18D)
# v19: retratos de los cerdos y voces nuevas (voices19.js lo genera tools/voces19.py)
V18JS+='\n'+'\n'.join(open(W+'v19/'+f,encoding='utf-8').read() for f in ['portraits19.js','voices19.js'] if os.path.exists(W+'v19/'+f))
# v20: celular (menús, botones, calidad), pausa por capas (nota + menú) y cinemática sin enemigos
V18JS+='\n'+open(W+'v20/movil20.js',encoding='utf-8').read()
# v21: animaciones, luces y shaders, espada carmesí, minijuegos, sala segura, jefes del ático, cinemáticas y cuadros con susto
V18JS+='\n'+'\n'.join(open(W+'v21/'+f,encoding='utf-8').read() for f in ['anim21.js','luz21.js','espada21.js','mini21.js','segura21.js','jefes21.js','cine21.js','cuadros21.js'])
# v22: música adaptable y efectos, logros, rincón escondido, modo pajero, jefes más duros, personajes
V22=['musica22.js','cuadro22.js','logros22.js','carteles22.js','rincon22.js','pajero22.js','jefes22.js','personajes22.js','logo22.js','avatar22.js','tienda22.js','fisica22.js','cuenta22.js','endless24.js','salto24.js','armeria24.js','ropa25.js','arena25.js','musdata25.js','musica25.js','miedo25.js','sfxdata25.js','sfx25.js','hud25.js','optim22.js']
V18JS+='\n'+'\n'.join(open(W+'v22/'+f,encoding='utf-8').read() for f in V22 if os.path.exists(W+'v22/'+f))
# v22: la música MP3 vieja se reemplaza por la sintetizada (ahorra 2,8 MB)
s=re.sub(r'(<script type="text/plain" id="mus">)[^<]*(</script>)',r'\1\2',s,count=1)
# v22: si voices19.js ya trae las voces viejas (rehechas desde las grabaciones originales), se quitan las de v14.js
V14JS=open(W+'v14/v14.js',encoding='utf-8').read()
if '/*VOZ22:' in V18JS:
    V14JS=re.sub(r'const VOICE_SRC=\{[^}]*\};','const VOICE_SRC={};',V14JS,count=1)
rep("\ninit();applyGfx();buildMenu();tcOn();loop();","\n"+open(W+'v13/v13.js',encoding='utf-8').read()+'\n'+V14JS+'\n'+open(W+'v15/v15.js',encoding='utf-8').read()+'\n'+open(W+'v16/chars.js',encoding='utf-8').read()+'\n'+open(W+'v16/main.js',encoding='utf-8').read()+'\n'+open(W+'v16/ai.js',encoding='utf-8').read()+'\n'+open(W+'v16/boss.js',encoding='utf-8').read()+'\n'+open(W+'v17/portraits_v17.js',encoding='utf-8').read()+'\n'+V18JS+"\ninit();applyGfx();buildMenu();tcOn();loop();")

rep("const NETV=3,","const NETV=4,")
rep("const NETV=4,","const NETV=6,")  # v25: Endless cooperativo
# v25: Espacio salta (atacar queda en el clic), la cámara sube con el salto, las balas pasan sobre muebles bajos
# y la armadura del Endless cambia la velocidad (salto24.js y armeria24.js)
rep("if(S.st=='title')start();else atk()}","if(S.st=='title')start();else jump24()}")
rep("Click/Espacio atacar","Click atacar · Espacio saltar")
rep("S.cy+Math.abs(Math.sin(bt))*.045*bb","S.cy+jpCam24()+Math.abs(Math.sin(bt))*.045*bb")
rep("if(hit(b.x,b.z,.02)){b.dead=1;fxImpact(","if(hitB24(b.x,b.z)){b.dead=1;fxImpact(")
rep("sp=cfg.speed*(run?1.7:1)","sp=cfg.speed*(S.spm24||1)*(run?1.7:1)")
rep("if(e.t!='jefe')faceUpd(e,dx,dz);else e.m.rotation.y=Math.atan2(dx,dz);if(e.t=='jefe'){bossUpd(e,T,d,W,dx,dz);","if(e.b2){boss2Upd(e,T,d,W,dx,dz);e.m.position.set(e.x,0,e.z);continue}if(e.t!='jefe')faceUpd(e,dx,dz);else e.m.rotation.y=Math.atan2(dx,dz);if(e.t=='jefe'){bossUpd(e,T,d,W,dx,dz);")
rep("if(!S.yard&&S.z>20.6){S.yard=1;","if(!S.yard&&S.z>20.6&&S.x<30){S.yard=1;")
rep("for(const p of NET.P.values())if(p.tz>20.6)ya=1;","for(const p of NET.P.values())if(p.tz>20.6&&p.tx<30)ya=1;")
rep("if(butch||(pig&&!suit&&!o.boss)){const ap=","if(!o.noap&&(butch||(pig&&!suit&&!o.boss))){const ap=")
rep("if(pig&&!suit&&!o.boss){const[c2,k2]=cv(64,32);","if(pig&&!suit&&!o.boss&&!o.noap){const[c2,k2]=cv(64,32);")
# v20: suavizado de bordes también en celulares con 4 GB o más; las notas no cuentan como toques de cámara;
# Esc y el botón Atrás cierran primero el menú (que ahora puede estar encima de una nota); avisos con dibujos en el celular
rep("antialias:!TOUCH0,","antialias:!TOUCH0||(navigator.deviceMemory||4)>=4,")
rep("t.target.closest('.tb,#mb,#menu,#mapov,#ov')","t.target.closest('.tb,#mb,#menu,#mapov,#ov,#ui8')")
rep("if(e.key=='Escape'){if(uiOpen){closeUI();return}if(mapOpen){closeMap();return}paused?closeMenu():openMenu();return}","if(e.key=='Escape'){if(menuOn20()){closeMenu();return}if(uiOpen){closeUI();return}if(mapOpen){closeMap();return}openMenu();return}")
rep("CapApp.addListener('backButton',()=>{if(uiOpen){closeUI();return}if(mapOpen){closeMap();return}if(S.st=='play'){paused?closeMenu():openMenu();return}","CapApp.addListener('backButton',()=>{if(menuOn20()){closeMenu();return}if(uiOpen){closeUI();return}if(mapOpen){closeMap();return}if(S.st=='play'){openMenu();return}")
rep("(ni?'[E] '+ni.l+'<br>':'')+(ne?'[F] Comer '+ne.label:'')","(ni?K20('E')+ni.l+'<br>':'')+(ne?K20('F')+'Comer '+ne.label:'')")
open(OUT+'matadero3d.html','w',encoding='utf-8').write(s)
open(OUT+'game.js','w',encoding='utf-8').write(re.findall(r'<script>(.*?)</script>',s,re.S)[-1])
t=open(W+'lib/three.min.js',encoding='utf-8').read()
tag='<script src="https://cdnjs.cloudflare.com/ajax/libs/three.js/r128/three.min.js"></script>'
open(OUT+'game_standalone.html','w',encoding='utf-8').write(s.replace(tag,'<script>'+t+'</script>'))
print(len(s))
