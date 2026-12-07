<!-- markdownlint-disable -->

# Hardening Report: aquasecurity--tfsec-sarif-action/v0.1.4

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **aquasecurity--tfsec-sarif-action/v0.1.4** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Carried forward from this version's previous harden, which fixed it; fix it again unless the code no longer has the problem. Rule (b) violation: entrypoint.sh uses unquoted shell variable expansions of user-controlled inputs throughout the script. Specifically:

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

### prior-fix (severity: high)

Carried forward from this version's previous harden, which fixed it; fix it again unless the code no longer has the problem. The previous harden changed entrypoint.sh without recording a finding for it, and this analysis reported nothing there. Re-apply its security changes unless the code no longer needs them. The previous patch:
```diff
diff --git a/entrypoint.sh b/entrypoint.sh
index 91da5d2..8f27ad9 100755
--- a/entrypoint.sh
+++ b/entrypoint.sh
@@ -24,35 +24,41 @@ fi
 # sha256sum -c tfsec-linux-amd64.checksum
 # install tfsec-linux-amd64 /usr/local/bin/tfsec
 
+# Build the argument arrays safely
+TFVARS_OPTION=()
+CONFIG_FILE_OPTION=()
+TFSEC_ARGS_OPTION=()
+
 # if input vars file then add to arguments
 if [ -n "${INPUT_TFVARS_FILE}" ]; then
   echo "Using tfvars file ${INPUT_TFVARS_FILE}"
-  TFVARS_OPTION="--tfvars-file ${INPUT_TFVARS_FILE}"
+  TFVARS_OPTION=("--tfvars-file" "${INPUT_TFVARS_FILE}")
 fi
 
-# if config file passed, add config to the arguments 
+# if config file passed, add config to the arguments
 if [ -n "${INPUT_CONFIG_FILE}" ]; then
   echo "Using config file ${INPUT_CONFIG_FILE}"
-  CONFIG_FILE_OPTION="--config-file ${INPUT_CONFIG_FILE}"
+  CONFIG_FILE_OPTION=("--config-file" "${INPUT_CONFIG_FILE}")
 fi
 
 # if any additional args included, add them on
 if [ -n "${INPUT_TFSEC_ARGS}" ]; then
   echo "Using specified args: ${INPUT_TFSEC_ARGS}"
-  TFSEC_ARGS_OPTION="${INPUT_TFSEC_ARGS}"
+  while IFS= read -r -d '' t; do TFSEC_ARGS_OPTION+=("$t"); done \
+    < <(printf '%s' "${INPUT_TFSEC_ARGS}" | xargs printf '%s\0')
 fi
 
-# if set,  all dirs to be included,
+# if set, all dirs to be included
 if [ -n "${INPUT_FULL_REPO_SCAN}" ]; then
   echo "Forcing all directories to be scanned"
-  TFSEC_ARGS_OPTION="--force-all-dirs ${TFSEC_ARGS_OPTION}"
+  TFSEC_ARGS_OPTION=("--force-all-dirs" "${TFSEC_ARGS_OPTION[@]}")
 fi
 
 
 # prime the sarif file with empty results
-echo {} > ${INPUT_SARIF_FILE}
+echo {} > "${INPUT_SARIF_FILE}"
 
-tfsec --soft-fail --out=${INPUT_SARIF_FILE} --format=sarif ${TFSEC_ARGS_OPTION} ${CONFIG_FILE_OPTION} ${TFVARS_OPTION} "${INPUT_WORKING_DIRECTORY}" 
+tfsec --soft-fail "--out=${INPUT_SARIF_FILE}" --format=sarif "${TFSEC_ARGS_OPTION[@]}" "${CONFIG_FILE_OPTION[@]}" "${TFVARS_OPTION[@]}" "${INPUT_WORKING_DIRECTORY}"
 
 tfsec_return="${PIPESTATUS[0]}" exit_code=$?
 

```

Locations:

- `entrypoint.sh`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection, prior-fix

**Notes:**

Fixed both findings in entrypoint.sh. The script runs under bash, which the Dockerfile installs, so arrays work. The tfvars and config-file values now go into bash arrays as a separate flag and value. The sarif output path is quoted in the redirect and in --out=. tfsec is now called with each array expanded in quotes. The $GITHUB_OUTPUT write is also quoted.

tfsec_args differs from the previous harden. Upstream used this input unquoted, so the shell split it on whitespace and expanded any glob patterns. The previous harden split it with xargs instead. That reads quote characters inside the value as quoting, so it can change the arguments tfsec gets and drop everything after an apostrophe. This pass uses an unquoted array assignment, which splits and globs the same way upstream did. That is not an injection risk: semicolons, pipes and $(...) in the value are passed to tfsec as plain text, not run.

Nothing was run or tested in this pass.

