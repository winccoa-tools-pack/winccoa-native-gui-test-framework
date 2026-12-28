---
name: splash-test-authoring
description: >
  Use when using Splash to create, debug, or finalize WinCC OA product or
  project GUI tests: OaGuiTest, SplashInputEventPlayer, saved macros, guided
  recording, panel visual checkpoints, DPL fixtures, restricted-user execution,
  and unattended replay. Not for changing Splash's framework implementation.
---

# Write Tests With Splash

## Scope

This skill is for test authors consuming Splash's public API. Framework changes
belong to `splash-maintenance`, available separately in the maintenance package.
Do not modify Splash merely to hide a failing product assertion or embed
product-specific selectors in the framework.

## Test Authoring

1. Identify the product panel, documented case, fixture, and expected outcome.
   Keep the test, product macros, DPL fixtures, and baselines in its owning suite.
2. Use the `winccoa-oatest` and `winccoa-control-script` skills for test structure
   and CTRL APIs. Reuse existing Splash player and assertion helpers.
3. Target stable module/panel/shape addresses. Use bounded waits for meaningful
   postconditions; avoid arbitrary long sleeps and unbounded user waits.
4. Assert behavior, not just completed input playback. Check expected rows,
   values, counts, or state. Use panel visual checkpoints for stable attributes;
   do not use them as a substitute for dynamic behavioral assertions.
5. Run UI-driven cases through WCCOAui with the intended panel and script in
   the test project. Do not use a CTRL-manager script launcher for UI replay.
   Require a fresh OaTest summary with its Failed and Aborted counts; an exit
   code of zero or a successful syntax check alone is not a runtime verdict.
  When reporting local results in a PR, include the exact WinCC OA version and
  build, test run/suite, passed/failed/aborted counts, and whether the run used
  CLI, UI, or GEDI.

## Teach Mode Capabilities

Choose the teach capability that matches the authoring task:

- Use `-dbg splash.teachVpReferences` to create or update visual-property
  references without enabling input-macro replacement.
- Use `-dbg splash.teachInputMacros` to record or replace input macros without
  changing VP references. This can overwrite an existing loaded macro; enable
  it only for an explicit recording or macro-update workflow.
- Pass both flags when the task intentionally needs both capabilities.
- The legacy `-dbg splash.teachMode` remains a compatibility alias that enables
  both VP updates and macro teaching. Do not use it when only one capability is
  intended.

`Splash.startManager()` exposes the same choices through its
`teachVpReferences` and `teachInputMacros` properties. Its existing `teachMode`
property keeps the combined legacy behavior. After teaching VPs, review the
changed reference files before accepting them; do not copy keep-artifacts output
over committed references automatically.

## Keep-Artifacts Mode

Use `-dbg splash.keepArtifacts` only when a run intentionally needs current
failure artifacts for analysis or VP review. In this mode, Splash keeps run
output isolated from committed reference files:

- Captures: `data/splash/artifacts/<run-id>/captures/<test-case>/`
- Shape VPs: `data/splash/artifacts/<run-id>/vps/<vp-id>.json`
- Panel VPs:
  `data/splash/artifacts/<run-id>/vps/panels/<vp-id>.json`
- Workflow metadata:
  `data/splash/artifacts/<run-id>/captures/<test-case>/manifest.json`

The run ID is shared by all test cases in the run. `manifest.json` identifies
its test case and run ID and may reference generated VP files. Do not copy
artifact VPs over committed `data/splash/VPs/` references automatically. Treat
teach/VP updates as an explicit authoring action after reviewing differences.

Normal runs keep using `data/splash/captures/` and `data/splash/VPs/`. A
capture must not change the reference baseline unless the user deliberately
updates the reference VP.

## OaGuiTest Case Names

`OaGuiTest` overrides OaTest discovery: each public `int` method whose name
starts with `play` is reported as a testcase using that full method name. Give
each case a unique, stable name containing its case ID, such as
`play_testCase010()` or `play_testCase020()`. Do not reuse the generic `play()`
name across scripts unless your WinCC OA build reports class-qualified IDs (see
`src/Splash/docs/usage.md`, "Test case names"); otherwise duplicate method
names make aggregated testcase results ambiguous. Keep the standard
`test.startAll()` entry point unchanged. Classes
that extend plain `OaTest` instead should follow `test_` method naming in
`oaTestGuidelines.md`.

## Datapoint Fixtures And Permissions

- Prefer suite-owned ASCII DPL files under the subproject's `dplist/` directory
  for stable datapoint types and structured fixtures.
- Reuse existing fixture datapoints. Import only when `!dpExists(TEST_DP)`;
  short-circuit evaluation must skip the import when the fixture exists.
- Do not call `dpDelete()` or `dpTypeDelete()` during restricted-user setup,
  validation failure handling, or teardown. Retain fixtures between runs and
  clear only the test UI state.
- Importing a missing fixture is not a permission bypass. Provision through an
  authorized account or privileged project setup beforehand when necessary.
  Do not silently switch the test user to root.
- Validate all expected DPEs after import or reuse. Abort with the missing DPE
  name if the fixture is incomplete; leave repair or removal to explicit
  privileged setup rather than rebuilding it inside the UI test.
- Suffix test datapoint and element names with `_test`.

With `#uses "ascii"` at the top of the script, use this inside a setup helper:

```ctl
if (!dpExists(TEST_DP) &&
    asciiImport(getPath(DPLIST_REL_PATH, "fixture.dpl")) != 0)
{
  this.abort("Failed to import the test fixture DPL.");
  return -1;
}
```

Panel cleanup through `exit()` does not delete datapoints or their types.
Keep panel lifecycle separate from database-fixture lifecycle.

## Recording Is An Authoring Step

1. While developing a case, use `SplashGuidedMacroRecorder.recordGuidedMacro()`
   to capture the interaction and save it to the intended macro library. Keep
   product-specific actions and assertions in the product test; reuse the
   helper instead of duplicating recording, guide startup, and stop polling.
2. Supply the macro name, library destination, output path, guide text, and
   target selector to the helper. It writes project-root `.tcQuide.json` and
   opens the framework guide. Preserve the JSON key spelling `quide`.
3. Verify the saved macro by replaying it through WCCOAui against the intended
   panel with behavioral assertions passing. Saving it or passing syntax checks
   alone does not prove the macro works.
4. Once replay is verified, replace the macro-exists/recording branch with:

   ```ctl
   callFunction(macroName, player);
   ```

5. Remove recording-only imports, recorder objects, output paths, guide text,
   library-destination variables, and recording-specific logging or waits.
   Keep the macro-library import, fixtures, assertions, and replay waits.

A missing macro or replay failure must fail or abort the automated case.
Never launch the guide, start recording, or wait for user input as an automatic
fallback in a finished unattended test. Re-record explicitly in an authoring
workflow when needed; do not remove Splash's reusable recorder helper.

## Recording Consent And Data Safety

**ALL USER INPUT MAY BE RECORDED. DO NOT ENTER PASSWORDS, PERSONAL DATA, OR SECRETS.**

- Wait for Splash's explicit consent prompt before recording. `No` or closing
  the prompt cancels before input capture or macro-file creation.
- Never preselect **Agree forever**, persist consent on the user's behalf, or
  retry around a refusal. Only the user may make that choice.
- **Agree** applies only to the current UI-manager session. **Agree forever**
  stores consent for the current WinCC OA user through `GlobalStorage`.
- Review stored consent with `SplashGuidedMacroRecorder::hasForeverConsent()`
  and revoke it with `SplashGuidedMacroRecorder::revokeForeverConsent()`.
- Keep consent-flow storage tests isolated from the user's real global consent
  key. Never capture credentials, personal information, or secrets in a test.

---

<center>Made with ❤️ for and by the WinCC OA community</center>
