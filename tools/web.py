"""Packs build/web for itch.io: the game and as many rulers' halls as fit. Run from the repository root after the Web export and tools/halls.gd."""
import os,re,zipfile,shutil
W='build/web'
src=open('src/simulation.gd').read()+open('src/rules.gd').read()
halls={f[:-4]:os.path.getsize(f'{W}/halls/{f}') for f in os.listdir(W+'/halls')}
i=src.index('const CIVS'); block=src[i:src.index('\n]',i) if '\n]' in src[i:i+60000] else i+60000]
rulers=[k for k in halls if re.search('"%s"'%re.escape(k),block)]
# itch.io takes no file over 200 MB. The game's own pack is cut into pieces, and a few lines in the page hand them to the
# engine as the one file it asks for.
PIECE=140_000_000
S='build/split'
shutil.rmtree(S,ignore_errors=True); os.makedirs(S)
pieces=[]
with open(f'{W}/index.pck','rb') as f:
    while data:=f.read(PIECE):
        pieces.append(f'index.pck.{len(pieces)+1}')
        open(f'{S}/{pieces[-1]}','wb').write(data)
JOIN="""<script>
(function () {
	const pieces = %s, plain = window.fetch.bind(window);
	window.fetch = function (what, how) {
		if (what !== 'index.pck') return plain(what, how);
		return plain(pieces[0]).then(function (first) {
			if (!first.ok) return first;
			let next = 1, reader = first.body.getReader();
			return new Response(new ReadableStream({
				async pull(out) {
					for (;;) {
						const got = await reader.read();
						if (!got.done) return out.enqueue(got.value);
						if (next >= pieces.length) return out.close();
						const more = await plain(pieces[next++]);
						if (!more.ok) throw new Error('Part of the game could not be downloaded.');
						reader = more.body.getReader();
					}
				}
			}), { status: 200, headers: { 'Content-Type': 'application/octet-stream' } });
		});
	};
})();
</script>
"""%str(pieces)
page=open(f'{W}/index.html').read(); mark='<script src="index.js"></script>'
assert page.count(mark)==1
open(f'{S}/index.html','w').write(page.replace(mark,JOIN+'\t\t'+mark))
base=[(f'{W}/{f}',f) for f in os.listdir(W) if f.startswith('index') and f not in ('index.pck','index.html')]+[(f'{S}/{f}',f) for f in ['index.html']+pieces]
docs=[('docs/PLAY.md','HOW-TO-PLAY.txt'),('art/Cinzel-OFL.txt','Cinzel-OFL.txt'),('art/Lato-OFL.txt','Lato-OFL.txt'),('docs/NOTICES.txt','NOTICES.txt'),('docs/Godot-COPYRIGHT.txt','Godot-COPYRIGHT.txt')]
files=base+docs; total=sum(os.path.getsize(a) for a,_ in files); took=[]
for k in sorted(rulers,key=lambda k:(k!='Cleopatra',halls[k])):
    if total+halls[k]<438e6: total+=halls[k]; took.append(k); files.append((f'{W}/halls/{k}.pck',f'halls/{k}.pck'))
version=re.search('config/version="(.+?)"',open('project.godot').read())[1]
out=f'build/packages/HEXODUS-v{version}-web.zip'
os.makedirs('build/packages',exist_ok=True)
with zipfile.ZipFile(out,'w') as z:
    for a,b in files: z.write(a,b,zipfile.ZIP_STORED if b.startswith('halls') else zipfile.ZIP_DEFLATED,1)
print('rulers',len(rulers),'took',len(took),'left',sorted(set(rulers)-set(took)),'files',len(files),'unpacked',total,'biggest',max(os.path.getsize(a) for a,_ in files),'zip',os.path.getsize(out), 'bad',zipfile.ZipFile(out).testzip())
