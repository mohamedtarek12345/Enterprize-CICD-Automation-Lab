#!/usr/bin/env bash
# scan-trivy.sh
# Uses Trivy to scan a container image for vulnerabilities. Exits non-zero on severity threshold.

set -euo pipefail

IMAGE="$1"
SEVERITY_THRESHOLD="CRITICAL" # fail if vulnerabilities of this severity or higher found

if [ -z "$IMAGE" ]; then
  echo "Usage: $0 <image:tag>"
  exit 2
fi

echo "Scanning image: $IMAGE"
trivy image --severity HIGH,CRITICAL --format table $IMAGE

# Run a JSON report and check for severity counts
TRIVY_OUTPUT="trivy-output.json"
trivy image --quiet --format json --output $TRIVY_OUTPUT $IMAGE

# Parse JSON for criticals using jq (jq must be installed)
CRITICAL_COUNT=$(jq '[.Results[].Vulnerabilities[]? | select(.Severity=="CRITICAL")] | length' $TRIVY_OUTPUT)
HIGH_COUNT=$(jq '[.Results[].Vulnerabilities[]? | select(.Severity=="HIGH")] | length' $TRIVY_OUTPUT)

echo "Found $CRITICAL_COUNT critical and $HIGH_COUNT high vulnerabilities."

if [ "$CRITICAL_COUNT" -gt 0 ]; then
  echo "Image has critical vulnerabilities; failing build."
  exit 3
fi

echo "Trivy scan passed threshold checks."