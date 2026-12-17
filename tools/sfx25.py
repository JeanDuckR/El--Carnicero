# Recorta y codifica los efectos de monstruo del pack CC0 (Ogrebane) y de Darsycho (audio/v25/originales/sfx, no van a GitHub)
# a MP3 mono 64 kbps. Genera src/v22/sfxdata25.js (SFX25 = {nombre: dataURL}) que usa sfx25.js.
import os, subprocess, json, base64
R=os.path.abspath(os.path.join(os.path.dirname(__file__),'..')).replace('\\','/')
O=R+'/audio/v25/originales/sfx'; S=R+'/audio/v25/salida/sfx'; os.makedirs(S,exist_ok=True)
# nombre del juego: (archivo, inicio, duración, filtro extra)
CORTES={
 'gruñido1':('ogg/monster-snarl-attack.ogg',0,2.4),
 'gruñido2':('ogg/monsters-snarls-3_0.ogg',0,2.4),
 'gruñido3':('ogg/monster-snarl-5.ogg',0,2.4),
 'grito':('wav/monster-6.wav',0,1.0),
 'muerte':('wav/monster-8.wav',0,0.94),
 'dolor':('wav/monster-10.wav',0,0.65),
 'bufido':('ogg/monster-snarls-2_0.ogg',0,2.0),
}
out={}
for k,(f,ss,d) in CORTES.items():
    dst=S+'/'+k.encode('ascii','ignore').decode()+'.mp3'
    fade=max(0,d-.25)
    subprocess.run(['ffmpeg','-y','-v','error','-ss',str(ss),'-t',str(d),'-i',O+'/'+f,'-ac','1','-ar','44100','-af',f'afade=t=out:st={fade:.2f}:d=0.25,loudnorm=I=-16:TP=-1.5','-b:a','64k','-codec:a','libmp3lame',dst],check=True)
    out[k]='data:audio/mpeg;base64,'+base64.b64encode(open(dst,'rb').read()).decode('ascii')
    print(k,os.path.getsize(dst)//1024,'KB')
with open(R+'/src/v22/sfxdata25.js','w',encoding='utf-8') as fh:
    fh.write('/* generado por tools/sfx25.py: monstruos del pack CC0 de Ogrebane y de Darsycho (OpenGameArt) */\nconst SFX25='+json.dumps(out,ensure_ascii=False)+';\n')
print('ok')
