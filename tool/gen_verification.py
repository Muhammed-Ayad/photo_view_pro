import json, os, sys
sys.path.insert(0, os.path.dirname(__file__))
from verification_status import STATUS, EXTRA
root = os.path.dirname(os.path.dirname(__file__))
issues = json.load(open(os.path.join(root, 'tool/issues_snapshot.json')))
label = {'fixed': 'Fixed (verified)', 'feature': 'Added (verified)', 'merged': 'Merged from upstream PR',
         'mitigated': 'Related change, not proven', 'question': 'How-to, see docs', 'open': 'Not done'}
rows = []
counts = {}
for i in sorted(issues, key=lambda x: x['number']):
    n = i['number']
    rep, st, test, note = STATUS.get(n, ('not yet', 'open', '', 'Not investigated yet.'))
    counts[st] = counts.get(st, 0) + 1
    t = i['title'].replace('|', '\\|')
    rows.append(f"| [#{n}](https://github.com/bluefireteam/photo_view/issues/{n}) | {t} | {rep} | {label[st]} | {test or '-'} | {note} |")
out = ["# Verification table", "",
 "Every open issue of the original photo_view (snapshot in `tool/issues_snapshot.json`) and what we did with it.",
 "", "Rules: an item is only marked **verified** when a test failed before the change and passes after it",
 "(or, for a new feature, a test exercises it). Anything else says so. Nothing is claimed as fixed without a test.", "",
 "Summary: " + ", ".join(f"{label[k]}: {v}" for k, v in sorted(counts.items())), "",
 "| Issue | Title | Reproduced | Status | Test | Note |", "|---|---|---|---|---|---|"] + rows
out += ["", "## Extra problems found while testing", "", "| Problem | Reproduced | Status | Test | Note |", "|---|---|---|---|---|"]
for title, rep, st, test, note in EXTRA:
    out.append(f"| {title} | {rep} | {label[st]} | {test} | {note} |")
open(os.path.join(root, 'docs/VERIFICATION.md'), 'w').write("\n".join(out) + "\n")
print(counts)
