FROM alpine:3.23.3

ENV SCRIPT_PATH=/usr/local/bin/push2github

RUN apk add git openssh-client-default

RUN cat > $SCRIPT_PATH <<'EOF'
set -euo pipefail

GITHUB_AUTH_KEY_DECODED="$(mktemp)"

[[ -z "$GITHUB_AUTH_KEY" ]] && {
    echo 'Missing: $GITHUB_AUTH_KEY'
    exit 1
}

cat "$GITHUB_AUTH_KEY" | base64 -d > "$GITHUB_AUTH_KEY_DECODED"

[[ ! -s "$GITHUB_AUTH_KEY_DECODED" ]] && {
    echo 'Missing due to Empty: $GITHUB_AUTH_KEY_DECODED'
    exit 2
}

git remote add github $GITHUB_URL
git fetch origin $CI_COMMIT_BRANCH
git checkout $CI_COMMIT_BRANCH
git reset --hard origin/$CI_COMMIT_BRANCH

GIT_SSH_COMMAND="ssh -o StrictHostKeyChecking=no -o IdentityFile=$GITHUB_AUTH_KEY_DECODED" \
    git push -f github $CI_COMMIT_BRANCH
EOF

RUN chmod a+x $SCRIPT_PATH
