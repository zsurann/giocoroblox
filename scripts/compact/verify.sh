#!/usr/bin/env bash
# Ripetere dopo installazione o aggiornamento. Nessuna pubblicazione.
set -euo pipefail
cd "$(dirname "$0")/../.."
for file in scripts/lean scripts/compact/{install.sh,context-cli,verify.sh}; do bash -n "$file"; done
lean=scripts/lean
result=$("$lean" graph query -l 1 Icons.draw)
grep -q 'src/client/Icons.luau' <<<"$result"
echo "Firma Icons.draw: file $("$lean" tokens <giochi/throw-it-into-the-past/src/client/Icons.luau), indice $("$lean" tokens <<<"$result")"
echo "10 commit: completo $(git log -10 | "$lean" tokens), RTK $("$lean" git log -10 | "$lean" tokens)"
python3 - <<'PY'
import json, subprocess, tempfile
from pathlib import Path
skills = list(Path('.agents/skills').glob('*/SKILL.md'))
assert len(skills) >= 7
for skill in skills:
    assert skill.read_text().startswith(f'---\nname: {skill.parent.name}\ndescription: ')
with tempfile.NamedTemporaryFile() as log:
    log.write(b'ERROR: cause\n'+b'info\n'*200+b'last line\n')
    log.flush()
    s=subprocess.check_output(['scripts/lean','summary',log.name,'7'])
    assert b'ERROR: cause' in s and b'last line' in s and b'exit=7' in s and len(s)<500
p=subprocess.Popen(['scripts/lean','context'],stdin=subprocess.PIPE,stdout=subprocess.PIPE,text=True)
def send(method,params,id=None):
    req=dict(jsonrpc='2.0',method=method,params=params)
    if id is not None: req['id']=id
    print(json.dumps(req),file=p.stdin,flush=True)
    if id is not None:
        for line in p.stdout:
            msg=json.loads(line)
            if msg.get('id')==id: return msg['result']
        raise RuntimeError('MCP interrotto')
try:
    send('initialize',dict(protocolVersion='2025-03-26',capabilities={},clientInfo=dict(name='verify',version='1')),1)
    send('notifications/initialized',{})
    names={t['name'] for t in send('tools/list',{},2)['tools']}
    assert {'ctx_index','ctx_search','ctx_stats'}<=names
finally:
    p.terminate()
    p.wait(timeout=5)
print('Skill, diagnostica e MCP OK')
PY
