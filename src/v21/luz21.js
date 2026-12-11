/* ===================== v21: iluminación mejorada y shaders opcionales ===================== */
if(cfg.shader==null)cfg.shader=0;if(cfg.vol21==null)cfg.vol21=!TOUCH;DEF.shader=0;DEF.vol21=!TOUCH;
OPT.gfx.push(['vol21','Haces de luz bajo las lámparas','c']);
/* más focos de relleno siguiendo a las lámparas cercanas (solo PC: en celular pesan mucho) */
if(!TOUCH0)for(let i=0;i<2;i++){const L=new THREE.PointLight(0xffc88a,0,10);scene.add(L);POOL.push(L)}
/* luz de relleno: cielo frío desde arriba y rebote rojizo desde el piso (da volumen a las caras) */
const HEMI21=new THREE.HemisphereLight(0x6a7a9a,0x3a1a12,.16);scene.add(HEMI21);
const _ag21=applyGfx;applyGfx=function(){_ag21();HEMI21.intensity=.16*(cfg.bright||1)};
/* haces de luz bajo cada lámpara (conos aditivos que titilan con la lámpara) */
const VOLT21=(()=>{const[c,k]=cv(8,128);const g=k.createLinearGradient(0,0,0,128);g.addColorStop(0,'rgba(255,255,255,.6)');g.addColorStop(.22,'rgba(255,255,255,.24)');g.addColorStop(1,'rgba(255,255,255,0)');k.fillStyle=g;k.fillRect(0,0,8,128);return new THREE.CanvasTexture(c)})();
const VOLG21=new THREE.CylinderGeometry(.13,1.2,2.45,PERF?10:18,1,true).translate(0,-1.225,0);
const VOL21=LAMPS.map(l=>{const m=new THREE.Mesh(VOLG21,new THREE.MeshBasicMaterial({map:VOLT21,color:l.col,transparent:true,opacity:0,blending:THREE.AdditiveBlending,depthWrite:false,side:THREE.DoubleSide}));m.position.set(l.x,2.62,l.z);m.visible=false;m.renderOrder=2;m.userData.dyn=1;scene.add(m);m.l=l;m.c=l.col;return m});
let _vol21=0;
function vol21(){if(!cfg.vol21||S.st!='play'&&!CN21.on){if(_vol21!==-1){_vol21=-1;VOL21.forEach(m=>m.visible=false)}return}
 const cx=cam.position.x,cz=cam.position.z,near=(++_vol21%8)==0;
 for(const m of VOL21){if(near)m.near=Math.abs(m.l.x-cx)<13&&Math.abs(m.l.z-cz)<13;m.visible=!!m.near;if(!m.visible)continue;
  if(m.c!==m.l.col){m.c=m.l.col;m.material.color.set(m.l.col)}m.material.opacity=.17*(m.l.k==null?1:m.l.k)*(S.gen?1.2:.85)}}
/* sombras de contacto: una mancha oscura bajo cada personaje (los asienta en el piso) */
const BLOBT21=(()=>{const[c,k]=cv(64);const g=k.createRadialGradient(32,32,0,32,32,32);g.addColorStop(0,'rgba(0,0,0,.8)');g.addColorStop(.55,'rgba(0,0,0,.38)');g.addColorStop(1,'rgba(0,0,0,0)');k.fillStyle=g;k.fillRect(0,0,64,64);return new THREE.CanvasTexture(c)})();
const BLOB21=new THREE.InstancedMesh(new THREE.PlaneGeometry(1,1).rotateX(-Math.PI/2),new THREE.MeshBasicMaterial({map:BLOBT21,transparent:true,depthWrite:false,opacity:.6,polygonOffset:true,polygonOffsetFactor:-2}),80);
BLOB21.count=0;BLOB21.frustumCulled=false;BLOB21.renderOrder=1;BLOB21.userData.dyn=1;scene.add(BLOB21);
function blob21(){let i=0;const cx=cam.position.x,cz=cam.position.z,put=(x,z,s)=>{if(i>=80||Math.abs(x-cx)>16||Math.abs(z-cz)>16)return;_v.set(x,.012,z);_q.identity();_s.set(s,1,s);_m4.compose(_v,_q,_s);BLOB21.setMatrixAt(i++,_m4)};
 for(const e of S.en)if(e.m&&e.m.visible)put(e.m.position.x,e.m.position.z,e.t=='jefe'?1.5:e.b2?1.2:1.05);
 for(const c of S.cap)if(!c.free&&c.m&&c.m.visible)put(c.x,c.z,.95);
 for(const a of S.al)if(a.m&&a.m.visible)put(a.m.position.x,a.m.position.z,1);
 if(NET.P)for(const p of NET.P.values())if(p.av&&p.av.visible&&!p.down)put(p.av.position.x,p.av.position.z,1);
 if(av.visible&&CN21.on)put(av.position.x,av.position.z,1);
 BLOB21.count=i;BLOB21.instanceMatrix.needsUpdate=true}
const _v11f21l=v11frame;v11frame=function(){_v11f21l();try{vol21();blob21()}catch(e){console.warn(e)}};

/* ---- shaders opcionales (Menú > Gráficos > Shaders): la escena se dibuja en una textura y se le aplica un filtro ---- */
const PP21={rt:null,sm:null,sz:new THREE.Vector2()};
const VS21='varying vec2 vUv;void main(){vUv=uv;gl_Position=vec4(position.xy,0.,1.);}';
const BR21='uniform sampler2D t;uniform vec2 px;varying vec2 vUv;vec3 br(vec2 o){vec3 c=texture2D(t,vUv+o*px).rgb;float l=max(c.r,max(c.g,c.b));return c*smoothstep(.5,1.,l);}\n'+
 'void main(){vec3 s=br(vec2(0.))*.25;s+=(br(vec2(2.,0.))+br(vec2(-2.,0.))+br(vec2(0.,2.))+br(vec2(0.,-2.)))*.125;s+=(br(vec2(2.,2.))+br(vec2(-2.,2.))+br(vec2(2.,-2.))+br(vec2(-2.,-2.)))*.0625;gl_FragColor=vec4(s,1.);}';
const FS21='uniform sampler2D t,b;uniform vec2 res;uniform float time,mode,hp,bl;varying vec2 vUv;\n'+
 'float h(vec2 p){return fract(sin(dot(p,vec2(12.9898,78.233)))*43758.5453);}\n'+
 'vec3 bloomS(vec2 uv){vec2 p=4./res;vec3 s=texture2D(b,uv).rgb*.4;s+=(texture2D(b,uv+vec2(p.x,0.)).rgb+texture2D(b,uv-vec2(p.x,0.)).rgb+texture2D(b,uv+vec2(0.,p.y)).rgb+texture2D(b,uv-vec2(0.,p.y)).rgb)*.15;return s;}\n'+
 'void main(){vec2 uv=vUv;vec3 c;vec2 d=uv-.5;\n'+
 ' if(mode>1.5&&mode<2.5){float ln=floor(uv.y*res.y/2.);float j=(h(vec2(ln,floor(time*24.)))-.5)*.0025;float band=smoothstep(.0,.02,abs(fract(uv.y*.5-time*.12)-.5)-.46);uv.x+=j+band*.008*sin(time*40.+uv.y*90.);\n'+
 '  c.r=texture2D(t,uv+vec2(.003,0.)).r;c.g=texture2D(t,uv).g;c.b=texture2D(t,uv-vec2(.003,0.)).b;c=mix(c,vec3(dot(c,vec3(.3,.59,.11))),.28);c*=.9+.1*sin(uv.y*res.y*1.4);c+=(h(uv*res+time)-.5)*.08;c*=vec3(1.04,.98,1.1);}\n'+
 ' else if(mode>2.5&&mode<3.5){float k=1.4-hp;uv.x+=sin(uv.y*18.+time*2.)*.0025*k;uv.y+=cos(uv.x*14.+time*1.7)*.002*k;d=uv-.5;float ca=.004+.006*(1.-hp);\n'+
 '  c.r=texture2D(t,uv+d*ca).r;c.g=texture2D(t,uv).g;c.b=texture2D(t,uv-d*ca).b;float l=dot(c,vec3(.3,.59,.11));float rk=smoothstep(.0,.25,c.r-max(c.g,c.b));c=mix(vec3(l*1.25,l*.42,l*.38),c*vec3(1.2,.5,.45),rk);c=pow(c,vec3(1.1));\n'+
 '  float pulse=.5+.5*sin(time*(4.+6.*(1.-hp)));c*=1.-smoothstep(.25,.85,length(d))*(.5+.35*pulse*(1.-hp));}\n'+
 ' else if(mode>3.5){c=texture2D(t,uv).rgb;float l=dot(c,vec3(.3,.59,.11));float rk=smoothstep(.06,.25,c.r-max(c.g,c.b)*1.25);l=smoothstep(.03,.8,l);c=mix(vec3(l),vec3(l*1.5+.05,l*.15,l*.12),rk);c+=(h(uv*res+fract(time))-.5)*.07;}\n'+
 ' else{float ca=.01*dot(d,d);c.r=texture2D(t,uv+d*ca).r;c.g=texture2D(t,uv).g;c.b=texture2D(t,uv-d*ca).b;float l=dot(c,vec3(.3,.59,.11));\n'+
 '  c=mix(c,c*vec3(1.08,.98,.9),smoothstep(.2,.8,l));c=mix(c,c*vec3(.86,.98,1.08),1.-smoothstep(.0,.35,l));c=(c-.5)*1.08+.5;c+=(h(uv*res+fract(time*7.))-.5)*.03;}\n'+
 ' if(bl>.5)c+=bloomS(vUv)*(mode>2.5&&mode<3.5?1.2:.9);vec2 e=vUv-.5;c*=1.-dot(e,e)*(mode>1.5&&mode<2.5?.6:.45);gl_FragColor=vec4(clamp(c,0.,1.),1.);}';
function ppInit21(){if(PP21.rt)return;const o={minFilter:THREE.LinearFilter,magFilter:THREE.LinearFilter,format:THREE.RGBAFormat};
 PP21.rt=R.capabilities.isWebGL2&&!TOUCH0?new THREE.WebGLMultisampleRenderTarget(4,4,o):new THREE.WebGLRenderTarget(4,4,o);PP21.sm=new THREE.WebGLRenderTarget(4,4,o);
 PP21.cam=new THREE.OrthographicCamera(-1,1,1,-1,0,1);PP21.q=new THREE.Mesh(new THREE.PlaneGeometry(2,2));PP21.q.frustumCulled=false;PP21.sc=new THREE.Scene();PP21.sc.add(PP21.q);
 PP21.bm=new THREE.ShaderMaterial({uniforms:{t:{value:null},px:{value:new THREE.Vector2()}},vertexShader:VS21,fragmentShader:BR21,depthTest:false,depthWrite:false,toneMapped:false});
 PP21.fm=new THREE.ShaderMaterial({uniforms:{t:{value:null},b:{value:null},res:{value:new THREE.Vector2()},time:{value:0},mode:{value:1},hp:{value:1},bl:{value:1}},vertexShader:VS21,fragmentShader:FS21,depthTest:false,depthWrite:false,toneMapped:false})}
{const _rr=R.render.bind(R);R.render=function(sc,c){
 if(!(cfg.shader>0)||sc!==scene||c!==cam||R.getRenderTarget()||BEACH.on){_rr(sc,c);return}
 if(F20.skip&&!uiOpen)return;
 try{ppInit21();R.getDrawingBufferSize(PP21.sz);const w=Math.max(4,PP21.sz.x|0),h=Math.max(4,PP21.sz.y|0);if(PP21.rt.width!==w||PP21.rt.height!==h){PP21.rt.setSize(w,h);PP21.sm.setSize(Math.max(2,w>>2),Math.max(2,h>>2))}
  R.setRenderTarget(PP21.rt);_rr(sc,c);const bloom=cfg.shader!=2&&cfg.shader!=4;
  if(bloom){PP21.bm.uniforms.t.value=PP21.rt.texture;PP21.bm.uniforms.px.value.set(1/w,1/h);PP21.q.material=PP21.bm;R.setRenderTarget(PP21.sm);_rr(PP21.sc,PP21.cam)}
  const U=PP21.fm.uniforms;U.t.value=PP21.rt.texture;U.b.value=PP21.sm.texture;U.res.value.set(w,h);U.time.value=(performance.now()/1000)%600;U.mode.value=cfg.shader;
  U.hp.value=S&&S.mhp?Math.max(0,Math.min(1,S.hp/S.mhp)):1;U.bl.value=bloom?1:0;PP21.q.material=PP21.fm;R.setRenderTarget(null);_rr(PP21.sc,PP21.cam)}
 catch(e){console.warn(e);R.setRenderTarget(null);cfg.shader=0;_rr(sc,c)}}}
/* botones del menú de gráficos */
{const st=document.createElement('style');st.textContent='#menu .pre button.on{background:#7a1a14;color:#fff;border-color:#c84a3a}';document.head.appendChild(st)}
const _bm21=buildMenu;buildMenu=function(){_bm21();if(tab!='gfx')return;const box=$('menu').querySelector('.box');if(!box)return;const pre=box.querySelector('.pre');
 const d=document.createElement('div');d.className='pre';d.innerHTML='Shaders: '+['Apagado','Cine','VHS','Pesadilla','Noir'].map((n,i)=>'<button data-sh21="'+i+'" class="'+((cfg.shader|0)==i?'on':'')+'">'+n+'</button>').join('');
 if(pre&&pre.nextSibling)box.insertBefore(d,pre.nextSibling);else box.appendChild(d)};
$('menu').addEventListener('click',e=>{const v=e.target&&e.target.dataset&&e.target.dataset.sh21;if(v==null)return;cfg.shader=+v;save();buildMenu()});
