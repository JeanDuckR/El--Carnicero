/* ===================== v21: Espada carmesí (arma comprable: mata de un tajo a los humanos comunes) ===================== */
PW.espada={n:'Espada carmesí',ic:'\u{1F5E1}',dmg:2.4,rng:2.9,arc:.15,cd:26,kb:.9,price:200};PWK.push('espada');
SHOPI.splice(4,0,['espada','Espada carmesí','Mata de un tajo a los humanos comunes (tecla 6)',200]);
/* modelo en primera persona: hoja roja incandescente, guarda con púas, empuñadura envuelta y pomo que brilla */
const SWD21=(()=>{const g=new THREE.Group(),bm=new THREE.MeshStandardMaterial({color:0x5a0606,emissive:0xff2410,emissiveIntensity:1.5,metalness:.6,roughness:.25});
 const cm=new THREE.MeshBasicMaterial({color:0xff6a40,transparent:true,opacity:.75,blending:THREE.AdditiveBlending,depthWrite:false});
 const sh=new THREE.Shape();sh.moveTo(-.034,0);sh.lineTo(.034,0);sh.lineTo(.03,.6);sh.lineTo(0,.78);sh.lineTo(-.03,.6);sh.lineTo(-.034,0);
 const bg=new THREE.ExtrudeGeometry(sh,{depth:.008,bevelEnabled:true,bevelThickness:.004,bevelSize:.006,bevelSegments:1});bg.translate(0,0,-.004);
 const bl=new THREE.Mesh(bg,bm);bl.position.y=.06;g.add(bl);const core=new THREE.Mesh(new THREE.BoxGeometry(.012,.62,.022),cm);core.position.y=.38;g.add(core);
 const dk=new THREE.MeshStandardMaterial({color:0x1a1416,metalness:.8,roughness:.35});const gd=new THREE.Mesh(new THREE.BoxGeometry(.2,.035,.05),dk);gd.position.y=.045;g.add(gd);
 for(const s of[-1,1]){const sp=new THREE.Mesh(new THREE.ConeGeometry(.018,.08,6),dk);sp.position.set(s*.11,.07,0);sp.rotation.z=-s*.6;g.add(sp)}
 const gr=new THREE.Mesh(new THREE.CylinderGeometry(.019,.022,.2,10),new THREE.MeshStandardMaterial({color:0x2a0c0a,roughness:.9}));gr.position.y=-.07;g.add(gr);
 const pm=new THREE.Mesh(new THREE.SphereGeometry(.03,10,8),new THREE.MeshStandardMaterial({color:0x300404,emissive:0xff1a08,emissiveIntensity:.8,metalness:.5,roughness:.3}));pm.position.y=-.18;g.add(pm);
 const tip=new THREE.Object3D();tip.position.y=.82;g.add(tip);const base=new THREE.Object3D();base.position.y=.1;g.add(base);
 g.rotation.y=Math.PI/2;g.scale.setScalar(.82);g.position.set(0,-.02,-.04).sub(FP21.P);g.visible=false;FP21.wr.add(g);return{g,bm,cm,tip,base}})();
VM.espada=[SWD21.g];
/* luz roja de la hoja (solo PC; la luz vive siempre en la cámara para no recompilar materiales al cambiar de arma) */
const SWL21=TOUCH0?null:new THREE.PointLight(0xff2a10,0,3.2);if(SWL21){cam.add(SWL21);SWL21.position.set(.3,-.05,-.8)}
/* estela del tajo */
const TR21=(()=>{const N=14,pos=new Float32Array(N*2*3),al=new Float32Array(N*2),g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.BufferAttribute(pos,3));g.setAttribute('a',new THREE.BufferAttribute(al,1));
 const ix=[];for(let i=0;i<N-1;i++){const a=i*2;ix.push(a,a+1,a+2,a+1,a+3,a+2)}g.setIndex(ix);
 const m=new THREE.ShaderMaterial({vertexShader:'attribute float a;varying float va;void main(){va=a;gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.);}',fragmentShader:'varying float va;void main(){gl_FragColor=vec4(1.,.16,.05,va*.7);}',transparent:true,depthWrite:false,blending:THREE.AdditiveBlending,side:THREE.DoubleSide});
 const mesh=new THREE.Mesh(g,m);mesh.frustumCulled=false;mesh.visible=false;cam.add(mesh);return{N,pos,al,g,mesh,h:[]}})();
const _tv1=new THREE.Vector3(),_tv2=new THREE.Vector3();
function sword21(){const on=S.wep=='espada'&&cleaver.visible&&S.st=='play';const t=performance.now()/1000;
 SWD21.bm.emissiveIntensity=(S.atk>0?2.3:1.25+.35*Math.sin(t*3.1))*(on?1:0);SWD21.cm.opacity=.55+.25*Math.sin(t*5.3);
 if(SWL21)SWL21.intensity=on?(S.atk>0?1.3:.55+.15*Math.sin(t*3.1)):0;
 const T=TR21;if(on&&S.atk>0){SWD21.g.updateWorldMatrix(true,false);SWD21.tip.getWorldPosition(_tv1);SWD21.base.getWorldPosition(_tv2);cam.worldToLocal(_tv1);cam.worldToLocal(_tv2);T.h.unshift([_tv2.x,_tv2.y,_tv2.z,_tv1.x,_tv1.y,_tv1.z]);if(T.h.length>T.N)T.h.pop()}
 else if(T.h.length)T.h.pop();
 T.mesh.visible=T.h.length>1;if(!T.mesh.visible)return;
 for(let i=0;i<T.N;i++){const q=T.h[Math.min(i,T.h.length-1)],f=i<T.h.length?1-i/T.h.length:0;T.pos.set(q,i*6);T.al[i*2]=f*.35;T.al[i*2+1]=f}
 T.g.attributes.position.needsUpdate=true;T.g.attributes.a.needsUpdate=true}
const _v11f21s=v11frame;v11frame=function(){_v11f21s();try{sword21()}catch(e){console.warn(e)}};
/* un tajo de la espada mata en el acto a los humanos comunes (los jefes y los cerdos de traje reciben daño normal) */
const _mf21s=meleeFrom;meleeFrom=function(px,pz,fx,fz,W,mul,by){let k=0;
 if(W===PW.espada)for(const e of S.en){if(e.hp<=0||!HUM18.has(e.t))continue;const dx=e.x-px,dz=e.z-pz,d=Math.hypot(dx,dz)||.01;if(d<W.rng&&(dx*fx+dz*fz)/d>W.arc){e.hp=Math.min(e.hp,.01);e.sw21=1;k++}}
 const r=_mf21s(px,pz,fx,fz,W,mul,by);
 if(W===PW.espada&&r){snd(2300,.16,.05);burst(3200,1.2,.18,.6,'sfx');try{FX15.spark(px+fx*1.2,1.2,pz+fz*1.2,PERF?5:12,1.1)}catch(e){}}return r};
const _die21s=die;die=function(e){_die21s(e);if(e.sw21){bleed(e.x,1.35,e.z,36,0,0);for(let i=0;i<3;i++)decal(e.x+rnd(-.8,.8),e.z+rnd(-.8,.8),rnd(.5,.9))}};
/* espada en la mano de los compañeros (cooperativo) */
const _saw21=setAvWep;setAvWep=function(g,w){if(w!=='espada')return _saw21(g,w);if(g.wk==w)return;if(g.wm)g.aRf.remove(g.wm);
 const s=new THREE.Group(),b=new THREE.Mesh(new THREE.BoxGeometry(.02,.7,.06),new THREE.MeshStandardMaterial({color:0x5a0606,emissive:0xff2410,emissiveIntensity:1.4}));b.position.y=-.95;s.add(b);
 const gd=new THREE.Mesh(new THREE.BoxGeometry(.14,.03,.04),new THREE.MeshStandardMaterial({color:0x1a1416,metalness:.8,roughness:.35}));gd.position.y=-.59;s.add(gd);
 const gr=new THREE.Mesh(new THREE.CylinderGeometry(.018,.02,.16,8),new THREE.MeshStandardMaterial({color:0x2a0c0a}));gr.position.y=-.5;s.add(gr);g.wm=s;g.aRf.add(s);g.wk=w};
/* tecla 6 */
addEventListener('keydown',e=>{if(paused||!S||S.st!='play'||e.key!='6')return;if(S.owned&&S.owned.espada)setWep('espada');else say('No tienes la Espada carmesí. Búscala en la tienda.')});
