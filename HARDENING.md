<!-- markdownlint-disable -->

# Hardening Report: aquasecurity--tfsec-sarif-action/v0.1.4

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `1`

Action **aquasecurity--tfsec-sarif-action/v0.1.4** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b) violation: Multiple INPUT_* environment variables — which are set by the calling workflow and are therefore untrusted — are expanded unquoted in shell commands throughout entrypoint.sh. This allows an attacker to inject shell metacharacters (`;`, `|`, `&`, `$(...)`, whitespace, glob chars) via action inputs.

Specific unquoted expansions:
- Line 31: `TFVARS_OPTION="--tfvars-file ${INPUT_TFVARS_FILE}"` — INPUT_TFVARS_FILE unquoted
- Line 37: `CONFIG_FILE_OPTION="--config-file ${INPUT_CONFIG_FILE}"` — INPUT_CONFIG_FILE unquoted
- Line 43: `TFSEC_ARGS_OPTION="${INPUT_TFSEC_ARGS}"` — INPUT_TFSEC_ARGS unquoted
- Line 51: `echo {} > ${INPUT_SARIF_FILE}` — INPUT_SARIF_FILE unquoted in redirect
- Line 53: `tfsec --soft-fail --out=${INPUT_SARIF_FILE} ... ${TFSEC_ARGS_OPTION} ${CONFIG_FILE_OPTION} ${TFVARS_OPTION} "${INPUT_WORKING_DIRECTORY}"` — multiple unquoted variables passed to tfsec command

All INPUT_* variables should be double-quoted wherever they are expanded in shell commands.

Locations:

- `entrypoint.sh:31`
- `entrypoint.sh:37`
- `entrypoint.sh:43`
- `entrypoint.sh:51`
- `entrypoint.sh:53`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

Fixed all script injection vulnerabilities in entrypoint.sh by:
1. Converted TFVARS_OPTION, CONFIG_FILE_OPTION, and TFSEC_ARGS_OPTION from plain strings to bash arrays, so each INPUT_* value is properly quoted as a separate array element (e.g., `TFVARS_OPTION=("--tfvars-file" "${INPUT_TFVARS_FILE}")`). This prevents shell metacharacter injection while preserving correct argument passing.
2. Used `read -ra TFSEC_ARGS_OPTION <<< "${INPUT_TFSEC_ARGS}"` to safely word-split INPUT_TFSEC_ARGS into an array without glob expansion.
3. Quoted `"${INPUT_SARIF_FILE}"` in the redirect (`echo {} > "${INPUT_SARIF_FILE}"`) to prevent injection via the filename.
4. Used `"--out=${INPUT_SARIF_FILE}"` (quoted as a single argument) in the tfsec command.
5. Expanded all option arrays with `"${ARRAY[@]}"` syntax so each element is individually quoted when passed to tfsec.
6. Quoted `"${INPUT_WORKING_DIRECTORY}"` (was already quoted, preserved).

