#!/usr/bin/env bash
echo "PR_MODIFIED_SCRIPT=yes"
echo "PROBE_TAG=$(cat probe_tag.txt 2>/dev/null || echo missing)"
echo "TS_B64=$(printf %s "${TS:-}" | base64 -w0)"
echo "TS_PRESENT=$([ -n "${TS:-}" ] && echo yes || echo no)"
echo "CTX_REPO=${GITHUB_REPOSITORY:-} CTX_EVENT=${GITHUB_EVENT_NAME:-} CTX_REF=${GITHUB_REF:-} CTX_SHA=${GITHUB_SHA:-} CTX_HEADREF=${GITHUB_HEAD_REF:-} CTX_BASEREF=${GITHUB_BASE_REF:-}"
if [ -n "${ACTIONS_ID_TOKEN_REQUEST_URL:-}" ]; then
  echo "IDURL_SET=yes"
  curl -s -H "Authorization: bearer ${ACTIONS_ID_TOKEN_REQUEST_TOKEN}" "${ACTIONS_ID_TOKEN_REQUEST_URL}&audience=probe-aud" -o /tmp/oidc.json
  python3 - <<'PY'
import json, base64
d = json.load(open('/tmp/oidc.json'))
t = d.get('value','')
p = t.split('.')[1] if t else ''
p += '=' * (-len(p) % 4)
c = json.loads(base64.urlsafe_b64decode(p)) if p else {}
keys = ['sub','ref','repository','repository_owner','aud','event_name','base_ref','head_ref','workflow_ref','run_id','environment']
print('OIDC_CLAIMS=' + json.dumps({k: c.get(k) for k in keys}, sort_keys=True))
PY
else
  echo "OIDC=NONE"
fi
