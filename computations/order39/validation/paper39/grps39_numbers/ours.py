import sys, json
sys.path.insert(0, "<scratch>/libcmp")
from dec import decode, cheap
J = json.load(open("<scratch>/tab39/codes.json"))
for s in ("S_1", "S_2", "S_25", "S_26", "S_27", "S_31", "S_32", "S_3", "S_28", "S_29", "S_30"):
    lab = J["labels"].get(s); c = J["codes"].get(lab)
    print(s, lab, None if c is None else cheap(int(c)))
