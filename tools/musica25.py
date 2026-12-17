# Codifica las 3 músicas de terror del usuario (audio/v25/originales, no van a GitHub)
# a MP3 mono 64 kbps y genera src/v22/musdata25.js (se incrusta en el HTML como base64).
import os, subprocess, json, base64
R=os.path.abspath(os.path.join(os.path.dirname(__file__),'..')).replace('\\','/')
O=R+'/audio/v25/originales'; S=R+'/audio/v25/salida'; os.makedirs(S,exist_ok=True)
PISTAS={'menu':'calma_menu.mp3','explorar':'explorar.mp3','persecucion':'persecucion.mp3'}
out={}
for k,f in PISTAS.items():
    dst=S+'/'+k+'.mp3'
    subprocess.run(['ffmpeg','-y','-v','error','-i',O+'/'+f,'-ac','1','-ar','32000','-b:a','64k','-af','loudnorm=I=-18:TP=-2','-codec:a','libmp3lame',dst],check=True)
    out[k]='data:audio/mpeg;base64,'+base64.b64encode(open(dst,'rb').read()).decode('ascii')
    print(k,os.path.getsize(dst)//1024,'KB')
with open(R+'/src/v22/musdata25.js','w',encoding='utf-8') as fh:
    fh.write('/* generado por tools/musica25.py: músicas de terror (menú, exploración, persecución) */\nconst MD25='+json.dumps(out)+';\n')
print('ok')
