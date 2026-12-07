import sys
from pathlib import Path

calls = []
for line in filter(str.strip, sys.stdin):
    name, _, *rule = line.split()
    if rule[0] == "at":
        call = f"at(P_{name}, ({rule[1]}))"
    elif rule[0] == "between":
        call = f"between(P_{name}, (P_{rule[1]}, P_{rule[3]}))"
    else:
        call = f"from(P_{name}, ({rule[0].replace('+', '')}), P_{rule[2]})"
    calls.append(call)
template = Path(__file__).with_name("day07.template.pl").read_text()
print(template.replace("{{instructions}}", ",\n    ".join(calls)), end="")
