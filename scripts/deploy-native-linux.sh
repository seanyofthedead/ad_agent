#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
DEPLOY_SCRIPT="${SCRIPT_DIR}/deploy-ecosystem.sh"

STACK_PREFIX=""
REGION="us-east-1"
PROFILE=""
DEMO_EMAIL=""
UNIQUE_ID=""
RESUME_AT=""
PREFLIGHT_ONLY=false

usage() {
  cat <<'EOF'
Usage:
  ./scripts/deploy-native-linux.sh \
    --stack-prefix <prefix> \
    --region <aws-region> \
    --profile <aws-profile> \
    --demo-email <email> \
    [--unique-id <id>] \
    [--resume-at <phase>] \
    [--preflight-only]

Description:
  Native Linux wrapper for full ecosystem deployment.
  Runs deterministic preflight checks, then invokes scripts/deploy-ecosystem.sh.

Options:
  --stack-prefix      Required. CloudFormation stack prefix.
  --region            Optional. AWS region (default: us-east-1).
  --profile           Required. AWS CLI profile to use.
  --demo-email        Required. Demo user email for deployment.
  --unique-id         Optional. Reuse an existing deployment unique ID.
  --resume-at         Optional. Resume deployment from a phase number.
  --preflight-only    Optional. Run checks and print resolved command only.
  -h, --help          Show this help text.
EOF
}

require_cmd() {
  local cmd="$1"
  if ! command -v "$cmd" >/dev/null 2>&1; then
    echo "[ERROR] Missing required command: $cmd" >&2
    return 1
  fi
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --stack-prefix)
      STACK_PREFIX="${2:-}"
      shift 2
      ;;
    --region)
      REGION="${2:-}"
      shift 2
      ;;
    --profile)
      PROFILE="${2:-}"
      shift 2
      ;;
    --demo-email)
      DEMO_EMAIL="${2:-}"
      shift 2
      ;;
    --unique-id)
      UNIQUE_ID="${2:-}"
      shift 2
      ;;
    --resume-at)
      RESUME_AT="${2:-}"
      shift 2
      ;;
    --preflight-only)
      PREFLIGHT_ONLY=true
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "[ERROR] Unknown option: $1" >&2
      usage
      exit 1
      ;;
  esac
done

if [[ -z "${STACK_PREFIX}" || -z "${PROFILE}" || -z "${DEMO_EMAIL}" ]]; then
  echo "[ERROR] --stack-prefix, --profile, and --demo-email are required." >&2
  usage
  exit 1
fi

echo "[INFO] Native Linux deploy preflight"
echo "[INFO] Project root: ${PROJECT_ROOT}"
echo "[INFO] Stack prefix: ${STACK_PREFIX}"
echo "[INFO] Region: ${REGION}"
echo "[INFO] Profile: ${PROFILE}"
echo "[INFO] Demo email: ${DEMO_EMAIL}"
if [[ -n "${UNIQUE_ID}" ]]; then
  echo "[INFO] Unique ID: ${UNIQUE_ID}"
fi
if [[ -n "${RESUME_AT}" ]]; then
  echo "[INFO] Resume at: ${RESUME_AT}"
fi

require_cmd bash
require_cmd aws
require_cmd python3
require_cmd jq
require_cmd zip

if [[ "${DEPLOY_METHOD:-toolkit}" == "docker" ]]; then
  require_cmd docker
  if ! docker info >/dev/null 2>&1; then
    echo "[ERROR] Docker is required when DEPLOY_METHOD=docker, but docker daemon is not reachable." >&2
    exit 1
  fi
fi

if [[ ! -x "${DEPLOY_SCRIPT}" ]]; then
  echo "[ERROR] Deploy script is missing or not executable: ${DEPLOY_SCRIPT}" >&2
  exit 1
fi

if ! aws sts get-caller-identity --profile "${PROFILE}" --region "${REGION}" >/dev/null 2>&1; then
  echo "[ERROR] AWS auth failed for profile '${PROFILE}' in region '${REGION}'." >&2
  exit 1
fi
echo "[INFO] AWS auth check passed."

export AWS_PROFILE="${PROFILE}"
export AWS_DEFAULT_REGION="${REGION}"
export AWS_EC2_METADATA_DISABLED="${AWS_EC2_METADATA_DISABLED:-true}"
export INTERACTIVE_MODE=false
export SKIP_CONFIRMATIONS=true

DEPLOY_ARGS=(
  --stack-prefix "${STACK_PREFIX}"
  --region "${REGION}"
  --profile "${PROFILE}"
  --demo-email "${DEMO_EMAIL}"
  --skip-confirmations true
)

if [[ -n "${UNIQUE_ID}" ]]; then
  DEPLOY_ARGS+=(--unique-id "${UNIQUE_ID}")
fi
if [[ -n "${RESUME_AT}" ]]; then
  DEPLOY_ARGS+=(--resume-at "${RESUME_AT}")
fi

echo "[INFO] Resolved deploy command:"
printf '  %q' "${DEPLOY_SCRIPT}" "${DEPLOY_ARGS[@]}"
echo

if [[ "${PREFLIGHT_ONLY}" == "true" ]]; then
  echo "[SUCCESS] Preflight completed (no deployment executed)."
  exit 0
fi

cd "${PROJECT_ROOT}"
"${DEPLOY_SCRIPT}" "${DEPLOY_ARGS[@]}"
echo "[SUCCESS] Deployment script completed successfully."
