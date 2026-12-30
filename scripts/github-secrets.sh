#!/usr/bin/env bash
# Copies the release secrets from the environment to GitHub. `mise run secrets` fills the
# environment from 1Password first.
#
#   github-secrets.sh save
#   github-secrets.sh save-pipeline-test   for every demo app, so mobile-workflows can test a release
#   github-secrets.sh remove
set -euo pipefail

signing=(ANDROID_KEYSTORE_BASE64 ANDROID_KEYSTORE_PASSWORD ANDROID_KEY_ALIAS ANDROID_KEY_PASSWORD
  MATCH_PASSWORD MATCH_GIT_PRIVATE_KEY)
beta=(ASC_KEY_ID ASC_ISSUER_ID ASC_KEY_P8)
by_hand=(PLAY_JSON_KEY HIDE_FROM_LOGS) # set with `gh secret set`. See docs/setup.md

fail() { echo "$*" >&2; exit 1; }

# save_to ENVIRONMENT NAME...: the value goes through stdin, so it's never on a command line
save_to() {
  local environment=$1 name
  shift
  for name in "$@"; do
    printf '%s' "${!name}" | gh secret set "$name" --env "$environment"
  done
}

# remove_from ENVIRONMENT NAME...: skips the ones that aren't there
remove_from() {
  local environment=$1 name existing
  shift
  existing=$(gh secret list --env "$environment" --json name --jq '.[].name')
  for name in "$@"; do
    if grep -qx "$name" <<<"$existing"; then
      gh secret delete "$name" --env "$environment"
    fi
  done
}

check_all() {
  local name
  for name in "${signing[@]}" "${beta[@]}"; do # check them all before saving any
    [ -n "${!name:-}" ] || fail "$name is empty. Run this through: mise run secrets"
    case "${!name}" in op://*) fail "$name is still a 1Password reference. Run this through: mise run secrets" ;; esac
  done
}

save() {
  check_all
  save_to signing "${signing[@]}"
  save_to beta "${beta[@]}"
}

# The keys are the same as for a real release. Only the environment is different: nobody approves it.
# Each app gets only the keys it uses.
save_pipeline_test() {
  local android=("${signing[@]:0:4}") ios=("${signing[@]:4}" "${beta[@]}" HIDE_FROM_LOGS) app
  check_all
  read -rsp "The name on your Apple certificate, to hide in the public logs: " HIDE_FROM_LOGS </dev/tty
  echo
  [ -n "$HIDE_FROM_LOGS" ] || fail "Without the name, the logs would show it. Nothing was saved"
  GH_REPO=clintmod/mobile-demo-flutter save_to pipeline-test "${android[@]}" "${ios[@]}"
  GH_REPO=clintmod/mobile-demo-ios save_to pipeline-test "${ios[@]}"
  for app in mobile-demo-android mobile-demo-react-native mobile-demo-kotlin-multiplatform; do
    GH_REPO=clintmod/$app save_to pipeline-test "${android[@]}"
  done
}

case "${1:-}" in
  save) save ;;
  save-pipeline-test) save_pipeline_test ;;
  remove) remove_from signing "${signing[@]}" "${by_hand[@]}"; remove_from beta "${beta[@]}" "${by_hand[@]}" ;;
  *) fail "Usage: $0 save | save-pipeline-test | remove" ;;
esac
