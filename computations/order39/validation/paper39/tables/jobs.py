import re,os,glob
import os
REPO = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../../../.."))  # the top directory of the repository
os.chdir(os.path.join(REPO, "computations/order39"))
SP="<scratch>/tab39/"
codes={}
def fam(path,name,idx):
    for l in open(path):
        w=l.strip().split(";")
        if len(w)>=5 and w[0].isdigit() and int(w[0]) in idx: codes[f"{name}.{w[0]}"]=int(w[4])
fam("data/groups/r2c8.txt","r2c8",[3])
fam("data/groups/r3c5.txt","r3c5",[39817,61011,115488])
for p in glob.glob("data/stage1a/r3c4/*_codes.txt"): fam(p,"r3c4",[116444,124374])
fam("data/groups/known.txt","known",[3,4])
labels={}
for l in open("data/groups/r4c3r5c3_S.txt"):
    if l.startswith("S_"):
        w=l.strip().split(";"); labels[w[0]]=w[1]
for fn in ("p9","p3"):
    fam(f"data/groups/{fn}.txt",fn,[int(v.split(".")[1]) for v in labels.values() if v.startswith(fn+".")])
print(len(labels),{k:len(str(v)) for k,v in codes.items()})
miss=[f"{k}:{v}" for k,v in labels.items() if v not in codes]
print("missing",miss)
import json
json.dump({"codes":{k:str(v) for k,v in codes.items()},"labels":labels},open(SP+"codes.json","w"))
# the codes that are not in data/groups
for p in glob.glob("data/stage1a/p9/*_codes.txt"):
    fam(p,"p9",[int(v.split(".")[1]) for v in labels.values() if v.startswith("p9.") and v not in codes])
s=open("validation/r3c4_systems/presentation.g").read()
for i in ("116444","124374"):
    m=re.search(r"\b"+i+r" := (\d{40,})",s); codes["r3c4."+i]=int(m.group(1))
miss=[v for v in labels.values() if v not in codes]
print("still missing",miss)
# files under validation/logs with a line 'label ... code'
for v in miss:
    i=v.split(".")[1]
    for p in glob.glob("validation/**/*",recursive=True):
        if os.path.isfile(p) and os.path.getsize(p)<3_000_000:
            try: t=open(p).read()
            except Exception: continue
            m=re.search(r"(?m)^(?:.*?\b)?"+i+r"\b[^\n]{0,80}?\b(\d{30,})",t)
            if m: print(v,p,m.group(0)[:160]); break
json.dump({"codes":{k:str(v) for k,v in codes.items()},"labels":labels},open(SP+"codes.json","w"))
