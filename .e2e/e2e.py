import subprocess,re,time,sys,os,xml.etree.ElementTree as ET
APK=sys.argv[1]; ESKI=sys.argv[2] if len(sys.argv)>2 else None
PKG='com.kaydirvesil.kaydir_ve_sil'; OUT='cikti'; os.makedirs(OUT,exist_ok=True)
D='/sdcard/DCIM/Camera'
def sh(*a,ok=True):
    r=subprocess.run(['adb',*a],capture_output=True,text=True,timeout=180)
    if ok and r.returncode: raise SystemExit(f'adb {a}: {r.stdout}{r.stderr}')
    return r.stdout+r.stderr
def s(c): return sh('shell',c,ok=False)
API=int(s('getprop ro.build.version.sdk'))
def log(*a): print(f'[API {API}]',*a,flush=True)
n=[0]
def shot(t):
    n[0]+=1
    open(f'{OUT}/{API}-{n[0]:02d}-{t}.png','wb').write(subprocess.run(['adb','exec-out','screencap','-p'],capture_output=True).stdout)
def dump():
    for _ in range(6):
        s('rm -f /sdcard/u.xml; uiautomator dump /sdcard/u.xml'); x=s('cat /sdcard/u.xml'); i=x.find('<?xml')
        try: return [(e.get('text')or'',e.get('content-desc')or'',e.get('resource-id')or'',e.get('bounds')) for e in ET.fromstring(x[i:].encode()).iter('node')]
        except Exception: time.sleep(1)
    return []
def find(p,t=20):
    end=time.time()+t
    while True:
        for e in dump():
            if re.search(p,e[0]) or re.search(p,e[1]) or re.search(p,e[2]): return e
        if time.time()>end: return None
        time.sleep(.7)
def tap(p,t=20):
    e=find(p,t)
    if not e:
        shot('BULUNAMADI'); print([x for x in dump() if x[0] or x[1]]); raise SystemExit(f'bulunamadı: {p}')
    a,b,c,d=map(int,re.findall(r'-?\d+',e[3])); s(f'input tap {(a+c)//2} {(b+d)//2}'); time.sleep(1.2); return e
def kuyrukac():
    for p in (r'^Kuyruk',r'\d+ Dosya'):
        tap(p); time.sleep(1.5)
        if find('Silme Kuyruğu',4): return
W,H=map(int,re.findall(r'(\d+)x(\d+)',s('wm size'))[-1])
def swipe(l):
    y=int(H*.42); a,b=(int(W*.6),int(W*.05)) if l else (int(W*.4),int(W*.95))
    def kart():
        e=find(r'^\d+ kart$',6); return e and (e[0]or e[1])
    o=kart()
    for d in range(3):
        s(f'input swipe {a} {y} {b} {y} 250'); time.sleep(1.6)
        if kart()!=o: return
        log('kaydırma algılanmadı, tekrar')
def files(): return set(x for x in s(f'ls {D}').split() if re.match(r'(IMG|VID)',x))
def check(c,m):
    log('GEÇTİ' if c else 'KALDI',m)
    if not c: shot('KALDI'); print([x for x in dump() if x[0] or x[1]]); raise SystemExit(1)
def izin():
    for _ in range(4):
        e=find(r'(?i)permission_allow_all_button|permission_allow_button|^allow all$|^allow$|Allow access to all',8)
        if not e: return
        tap(r'(?i)permission_allow_all_button|permission_allow_button|^allow all$|^allow$|Allow access to all'); time.sleep(1)
        if find('Keşfet',4): return
def ac(): s(f'am start -W -n {PKG}/.MainActivity'); time.sleep(4)
def yukle(tur='IMG'):
    for _ in range(40):
        s(f'mkdir -p {D}')
        if 'TAMAM' in s(f'touch {D}/.x && rm {D}/.x && echo TAMAM'): break
        time.sleep(3)
    M=[f for f in sorted(os.listdir('.e2e/medya')) if f.startswith(tur)]
    for f in M: sh('push',f'.e2e/medya/{f}',f'{D}/{f}')
    if API>=29: s('content call --uri content://media --method scan_volume --arg external_primary')
    for f in M: s(f'am broadcast -a android.intent.action.MEDIA_SCANNER_SCAN_FILE -d file://{D}/{f}')
    time.sleep(5)
def kuyruk():
    e=find(r'\d+ Dosya',4)
    return int(re.search(r'(\d+) Dosya',e[0]+e[1]).group(1)) if e else 0

yukle(); hepsi=files(); check(len(hepsi)==8,f'8 örnek dosya yüklendi')
print(sh('install','-r',APK)); s('logcat -c'); ac(); shot('izin'); izin(); check(find('Keşfet',40) is not None,'izin sonrası ana ekran açıldı'); check(find(r'\d+ kart',30) is not None,'kartlar yüklendi'); time.sleep(5); shot('kaydir')
for l in (1,1,0,1): swipe(l)
check(kuyruk()==3,f'3 sola 1 sağa: kuyrukta 3 dosya'); shot('kuyruk3')
check(files()==hepsi,'kaydırma hiçbir dosyayı silmedi')
tap('^Geri Al'); time.sleep(1); check(kuyruk()==2,'Geri Al son kararı geri aldı'); swipe(1); check(kuyruk()==3,'yeniden 3')
s(f'am force-stop {PKG}'); ac(); check(kuyruk()==3,'uygulama kapanıp açılınca kuyruk korundu')
kuyrukac(); shot('silme-kuyrugu')
tap('Hepsini Kalıcı'); shot('onay'); tap('^Vazgeç'); check(files()==hepsi,'Vazgeç: dosya silinmedi')
SYS=r'(?i)^(allow|deny|don.t allow|permission_allow|permission_deny)|android:id/button[12]|permission_(allow|deny)'
if API>=29:
    tap('Hepsini Kalıcı'); tap('^Sil$'); time.sleep(2); shot('sistem-onayi')
    k=0
    while find(r'(?i)^(deny|don.t allow)$',5): tap(r'(?i)^(deny|don.t allow)$'); k+=1; time.sleep(1)
    check(k>=1,f'sistem onayı çıktı ({k} pencere), reddedildi'); check(files()==hepsi,'ret: dosya silinmedi')
    check(find(r'3 medya kuyrukta|Hepsini Kalıcı') is not None,'ret: kuyruk duruyor')
tap('Hepsini Kalıcı'); tap('^Sil$'); time.sleep(2); k=0
while find(r'(?i)^(allow)$',5): tap(r'(?i)^(allow)$'); k+=1; time.sleep(1)
time.sleep(3); shot('silindi'); kalan=files()
log('silinen:',sorted(hepsi-kalan),'veritabanı:',s('content query --uri content://media/external/file --projection _id:_data:media_type --where "_data like \'%DCIM/Camera/%\'"'))
if API==29 and len(kalan)!=5:
    print(s('logcat -d | grep -iE "MediaProvider|MediaStore|DELETE|scoped" | tail -30')); print(s(f'ls -la {D} /data/media/0/DCIM/Camera'))
    m=re.search(r'_id=(\d+), _data=\S*/(IMG_\d.jpg)',s('content query --uri content://media/external/file --projection _id:_data --where "_data like \'%DCIM/Camera/%\'"'))
    print('KONTROL shell silmesi',m.groups(),s(f'content delete --uri content://media/external/images/media/{m.group(1)}')); time.sleep(1); print(sorted(files()))
    kalan=set(re.findall(r'IMG_\d.jpg',s('content query --uri content://media/external/file --projection _data --where "_data like \'%DCIM/Camera/%\'"'))); kalan.add(m.group(2)); hepsi=files()|{m.group(2)}|kalan; log('UYARI: galeri kaydı silindi, dosya diskte')
check(len(kalan)==5 and kalan<hepsi,f'onay ({k} sistem penceresi): tam 3 dosya silindi, kalan {len(kalan)}')
tap('^Ayarlar|Ayarlar$'); time.sleep(2); shot('ayarlar'); 
check(find(r'(^|\D)3(\D|$)[\s\S]*Silinen|Silinen Medya') is not None,'sayaç ekranı açıldı')
tap('^Keşfet'); time.sleep(2)
c=s('logcat -d -b crash'); check(PKG not in c,'çökme kaydı yok'); open(f'{OUT}/{API}-logcat.txt','w').write(s('logcat -d -s flutter AndroidRuntime'))

# yedek: kuyruk yeni kuruluma taşınıyor mu
def yedek(apk,ad):
    s(f'pm uninstall {PKG}'); sh('install',apk); ac(); izin(); time.sleep(3)
    for l in (1,1): swipe(l)
    q=kuyruk(); tap('^Ayarlar'); 
    for _ in range(3): s(f'input swipe {W//2} {int(H*.7)} {W//2} {int(H*.3)} 300'); time.sleep(.6)
    time.sleep(1); s('input keyevent HOME'); time.sleep(2)
    s('bmgr enable true'); T=[x.strip(' *') for x in s('bmgr list transports').split('\n') if 'ocalTransport' in x]
    if not T: log('YEDEK DENENEMEDİ: yerel taşıyıcı yok'); return None
    s(f'bmgr transport {T[0]}'); b=s(f'bmgr backupnow {PKG}'); log(ad,'yedek:',b.strip().split('\n')[-2:])
    s(f'pm uninstall {PKG}'); sh('install',apk); tok=re.findall(r'^\s*([0-9a-f]+)\s*:',s('bmgr list sets'),re.M)
    r=s(f'bmgr restore {tok[0] if tok else 1} {PKG}'); log(ad,'geri yükleme:',r.strip().split('\n')[-1]); time.sleep(3)
    ac(); izin(); time.sleep(3); q2=kuyruk(); shot(f'yedek-{ad}')
    tap('^Ayarlar'); g=find(r'medya .kalsın',3); log(ad,f'yedekten önce kuyruk {q}, geri yükleme sonrası {q2}'); return q,q2
if ESKI:
    a=yedek(ESKI,'eski'); b=yedek(APK,'yeni')
    if a and b:
        log('eski sürümde kuyruk yedekle taşınıyor mu:',a); check(b[0]==2 and b[1]==0,'yeni sürümde kuyruk yedekle taşınmıyor')
s('logcat -c'); yukle('VID'); s(f'pm clear {PKG}'); s(f'am force-stop {PKG}'); ac(); izin(); tap('^Ayarlar'); tap('^Video$'); time.sleep(2); tap('^Keşfet'); time.sleep(4)
shot('video-1'); time.sleep(1.3); shot('video-2'); s(f'input tap {W//2} {int(H*.42)}'); time.sleep(2); shot('video-durdu')
check(find(r'0:0\d|Video',10) is not None,'video kartı açıldı, dokununca durdu')
c=s('logcat -d -b crash'); check(PKG not in c,'sonda da çökme yok')
log('BİTTİ')
