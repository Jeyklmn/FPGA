from pathlib import Path
import hashlib, subprocess, os, zipfile, urllib.request, shutil
os.chdir(Path(__file__).resolve().parent)
out=Path('build')
out.mkdir(exist_ok=True)
tag='STABLE-2_2_1_RELEASE'
archive=out/'lwip.zip'
if not archive.exists():
    url='https://codeload.github.com/lwip-tcpip/lwip/zip/refs/tags/'+tag
    archive.write_bytes(urllib.request.urlopen(url,timeout=90).read())
if hashlib.sha256(archive.read_bytes()).hexdigest()!='2fdef2de21a907f7d590e91d46ff041e2bd0407f0ab1e82c37d7d39d60cbfd78':
    raise SystemExit('Check build/lwip.zip checksum')
with zipfile.ZipFile(archive) as z:
    z.extractall(out)
src=out/('lwip-'+tag)/'src'
data=Path('index.html').read_bytes()
assert len(data)<10800
(out/'page.h').write_text('static const unsigned char page[]={'+','.join(map(str,data))+'};')
files=['main.c','start.c',src/'netif/ethernet.c']
for name in 'init def inet_chksum ip mem memp netif pbuf stats sys tcp tcp_in tcp_out timeouts ipv4/etharp ipv4/icmp ipv4/ip4 ipv4/ip4_addr ipv4/ip4_frag'.split():
    files.append(src/'core'/(name+'.c'))
def arm(tool,*args):
    subprocess.run(['arm-none-eabi-'+tool,*map(str,args)],check=True)
elf=out/'SignalWeb.elf'
arm('gcc','-mcpu=cortex-m4','-mthumb','-mfloat-abi=soft','-std=gnu11','-Os','-Wall',
    '-ffunction-sections','-fdata-sections','-ffreestanding','-nostartfiles','-nostdlib',
    '-I.','-Ibuild','-I'+str(src/'include'),*files,'-Tflash.ld','-Wl,--gc-sections',
    '-Wl,--start-group','-lc','-lgcc','-Wl,--end-group','-o',elf)
arm('size',elf)
arm('objcopy','-O','ihex',elf,'SignalWeb.hex')
print(Path('SignalWeb.hex').resolve())
