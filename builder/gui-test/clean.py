import json
p="/dd/OrcaSlicer.conf"
s=open(p,encoding="utf8").read()
i=s.index("{"); j=s.rindex("}")
d=json.loads(s[i:j+1])
for k in ["last_selected_machine","local_machines","access_code","user_access_code"]:
    d.pop(k,None)
d.get("app",{}).pop("user_last_selected_machine",None)
d.setdefault("presets",{})["printer"]="Creality K1C 0.4 nozzle"
open(p,"w",encoding="utf8").write(s[:i]+json.dumps(d,indent=1)+s[j+1:])
print("clean", [k for k in d if "mach" in k.lower()])
