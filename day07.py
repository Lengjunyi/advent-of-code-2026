import sys
from pathlib import Path

def xy(name):
    return [f"X_{name}", f"Y_{name}"]

constraints = []
for line in filter(str.strip, sys.stdin):
    name, _, *rule = line.split()
    if rule[0] == "at":
        rhs = rule[1].split(",")
    elif rule[0] == "between":
        rhs = [f"({a}+{b})/2" for a, b in zip(xy(rule[1]), xy(rule[3]))]
    else:
        rhs = [f"{a}+({int(b)})" for a, b in zip(xy(rule[2]), rule[0].split(","))]
    constraints += [f"{a} = {b}" for a, b in zip(xy(name), rhs)]
template = Path(__file__).with_name("day07.template.pl").read_text()
print(template.replace("{{constraints}}", ",\n        ".join(constraints)), end="")
