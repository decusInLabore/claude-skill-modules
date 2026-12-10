#!/bin/bash
# Set the Docker Hub short + full description and make the repository public.
#   REPO=boeings/r450.python310.ubuntu.22.04 SHORT="..." FULL_MD=dockerhub_full_description.md \
#   bash dockerhub_repo_meta.sh
# Needs $DOCKERHUB_TOKEN (personal access token with Read & Write scope). Never printed.
# If the API refuses (scope, 2FA policy), print the texts and ask the user to paste them in
# hub.docker.com > Repositories > <repo> > Settings / General.
set -euo pipefail
: "${REPO:?}" "${SHORT:?}" "${FULL_MD:?}" "${DOCKERHUB_TOKEN:?}"
DH_USER=${DH_USER:-${REPO%%/*}}
[ ${#SHORT} -le 100 ] || { echo "SHORT description > 100 characters"; exit 2; }
LOGIN=$(python3 -c 'import json,os,sys;print(json.dumps({"identifier":sys.argv[1],"secret":os.environ["DOCKERHUB_TOKEN"]}))' "$DH_USER")
JWT=$(curl -s -X POST https://hub.docker.com/v2/auth/token -H 'Content-Type: application/json' -d "$LOGIN" \
      | python3 -c 'import sys,json;d=json.load(sys.stdin);print(d.get("access_token") or d.get("token") or "")')
if [ -z "$JWT" ]; then
  LOGIN=$(python3 -c 'import json,os,sys;print(json.dumps({"username":sys.argv[1],"password":os.environ["DOCKERHUB_TOKEN"]}))' "$DH_USER")
  JWT=$(curl -s -X POST https://hub.docker.com/v2/users/login -H 'Content-Type: application/json' -d "$LOGIN" \
        | python3 -c 'import sys,json;print(json.load(sys.stdin).get("token",""))')
fi
[ -n "$JWT" ] || { echo "LOGIN FAILED: paste descriptions manually"; exit 3; }
BODY=$(python3 -c 'import json,sys;print(json.dumps({"description":sys.argv[1],"full_description":open(sys.argv[2]).read()}))' "$SHORT" "$FULL_MD")
code=$(curl -s -o /tmp/dh_patch.$$ -w '%{http_code}' -X PATCH "https://hub.docker.com/v2/repositories/$REPO/" \
       -H "Authorization: Bearer $JWT" -H 'Content-Type: application/json' -d "$BODY")
echo "description PATCH -> HTTP $code"; rm -f /tmp/dh_patch.$$
priv=$(curl -s "https://hub.docker.com/v2/repositories/$REPO/" | python3 -c 'import sys,json;print(json.load(sys.stdin).get("is_private"))')
if [ "$priv" != "False" ]; then
  code=$(curl -s -o /dev/null -w '%{http_code}' -X POST "https://hub.docker.com/v2/repositories/$REPO/privacy/" \
         -H "Authorization: Bearer $JWT" -H 'Content-Type: application/json' -d '{"is_private": false}')
  echo "privacy POST -> HTTP $code"
fi
curl -s "https://hub.docker.com/v2/repositories/$REPO/" | python3 -c 'import sys,json;d=json.load(sys.stdin);print("is_private",d.get("is_private"),"| description:",d.get("description"),"| full_description chars:",len(d.get("full_description") or ""))'
