"""Build the museum's models into art/works/models. Run from the project root: python3 tools/sculpt/make.py [name ...]"""
import sys, os, time
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from concurrent.futures import ProcessPoolExecutor
import kit, importlib
for m in ('stands', 'relics', 'ruins', 'fossils', 'more'):
    if os.path.exists(os.path.join(os.path.dirname(os.path.abspath(__file__)), m + '.py')): importlib.import_module(m)
def one(k):
    t = time.time()
    try: s, n = kit.ALL[k](); s.save(k, n); return '%s %.0fs' % (k, time.time() - t)
    except Exception as e:
        import traceback; return k + ' FAILED ' + traceback.format_exc()[-500:]
if __name__ == '__main__':
    os.makedirs('art/works/models', exist_ok=True); names = [k for k in kit.ALL if not sys.argv[1:] or any(k.startswith(a) for a in sys.argv[1:])]
    with ProcessPoolExecutor(4) as ex: [print(r, flush=True) for r in ex.map(one, names)]
