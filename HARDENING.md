<!-- markdownlint-disable -->

# Hardening Report: aquasecurity--tfsec-sarif-action/v0.1.4

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **aquasecurity--tfsec-sarif-action/v0.1.4** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b) violation: entrypoint.sh uses unquoted shell variable expansions of user-controlled inputs throughout the script. Specifically:

1. Line 30: `TFVARS_OPTION="--tfvars-file ${INPUT_TFVARS_FILE}"` — INPUT_TFVARS_FILE is unquoted inside the assignment and later expanded unquoted on line 51.
2. Line 35: `CONFIG_FILE_OPTION="--config-file ${INPUT_CONFIG_FILE}"` — INPUT_CONFIG_FILE is unquoted and later expanded unquoted on line 51.
3. Line 40: `TFSEC_ARGS_OPTION="${INPUT_TFSEC_ARGS}"` — INPUT_TFSEC_ARGS is unquoted and later expanded unquoted on line 51.
4. Line 44: `TFSEC_ARGS_OPTION="--force-all-dirs ${TFSEC_ARGS_OPTION}"` — derived variable expanded unquoted on line 51.
5. Line 49: `echo {} > ${INPUT_SARIF_FILE}` — INPUT_SARIF_FILE used unquoted as a redirect target.
6. Line 51: `tfsec --soft-fail --out=${INPUT_SARIF_FILE} --format=sarif ${TFSEC_ARGS_OPTION} ${CONFIG_FILE_OPTION} ${TFVARS_OPTION} ...` — multiple unquoted expansions of user-controlled variables allow shell metacharacter injection (`;`, `|`, `&`, `$(...)`, whitespace splitting, glob expansion). An attacker controlling any of these inputs can inject arbitrary shell commands.

Locations:

- `entrypoint.sh:30`
- `entrypoint.sh:35`
- `entrypoint.sh:40`
- `entrypoint.sh:44`
- `entrypoint.sh:49`
- `entrypoint.sh:51`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

Fixed all script injection vulnerabilities in entrypoint.sh:
1. Converted TFVARS_OPTION from an unquoted string to a bash array: TFVARS_OPTION=("--tfvars-file" "${INPUT_TFVARS_FILE}") — prevents word splitting and glob expansion on the file path.
2. Converted CONFIG_FILE_OPTION from an unquoted string to a bash array: CONFIG_FILE_OPTION=("--config-file" "${INPUT_CONFIG_FILE}") — same protection.
3. Converted INPUT_TFSEC_ARGS handling to use xargs-based tokenization into a bash array (with guard for empty input), preserving quote-aware splitting of the space-separated args list while preventing shell metacharacter injection.
4. Fixed the --force-all-dirs prepend to use array syntax: TFSEC_ARGS_OPTION=("--force-all-dirs" "${TFSEC_ARGS_OPTION[@]}").
5. Quoted INPUT_SARIF_FILE in the redirect target: echo {} > "${INPUT_SARIF_FILE}".
6. Expanded all option arrays with proper quoted array syntax on the tfsec command line: "${TFSEC_ARGS_OPTION[@]}", "${CONFIG_FILE_OPTION[@]}", "${TFVARS_OPTION[@]}", and quoted "--out=${INPUT_SARIF_FILE}".

