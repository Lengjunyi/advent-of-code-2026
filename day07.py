import sys


def xy(name):
    return [f"X_{name}", f"Y_{name}"]


print(":- use_module(library(clpq)).\n:- style_check(-singleton).\n:- initialization(main, main).\nmain :-")
for line in sys.stdin:
    if not line.strip():
        continue
    name, _, *rule = line.split()
    if rule[0] == "at":
        rhs = rule[1].split(",")
    elif rule[0] == "between":
        rhs = [f"({a}+{b})/2" for a, b in zip(xy(rule[1]), xy(rule[3]))]
    else:
        rhs = [f"{a}+({int(b)})" for a, b in zip(xy(rule[2]), rule[0].split(","))]
    print("    {" + ", ".join(f"{a} = {b}" for a, b in zip(xy(name), rhs)) + "},")
print("    maplist(number, [X_SHOVEL, Y_SHOVEL]),")
print("    format('~w,~w~n', [X_SHOVEL, Y_SHOVEL]).")
