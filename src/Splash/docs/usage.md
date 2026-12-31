# Usage

Splash GUI tests follow the WinCC OA `OaTest` concept.

## Splash version and updates

Splash displays the loaded package version and a version status in the Splash
control panel. The Refresh button opens Resources for GitHub Releases,
activation/download guidance, published help, and release history.

Configure version thresholds in `[winccoa-tools-pack-splash]`:

```ini
[winccoa-tools-pack-splash]
latestVersion = "0.2.0"
obsoleteBefore = "0.1.0"
deprecatedBefore = "0.0.5"
allowDeprecatedVersion = 0
```

A current version is at or above `latestVersion`. Older versions below
`obsoleteBefore` are obsolete; versions at or below `deprecatedBefore` are
deprecated. Deprecated versions abort `OaGuiTest` setup unless
`allowDeprecatedVersion = 1` is set explicitly. The default remains safe and
does not silently permit legacy use.

## Recording safety

**ALL USER INPUT MAY BE RECORDED. DO NOT ENTER PASSWORDS, PERSONAL DATA, OR SECRETS.**

Before recording, Splash requires an explicit **Agree** choice. **No** or
closing the prompt cancels recording before the temporary macro file is
created. A second prompt offers **Agree forever**; otherwise consent applies
only to the current UI-manager session. Permanent consent is stored per
WinCC OA user with `GlobalStorage`.

Review the stored choice with
`SplashGuidedMacroRecorder::hasForeverConsent()` and revoke it with
`SplashGuidedMacroRecorder::revokeForeverConsent()` from a project CTRL script
that loads `classes/splash/SplashGuidedMacroRecorder`. Revocation also clears the
current manager's session grant. Consent is versioned so a future policy change
can require a new explicit decision.

## Typical workflow

1. Record macros and verification points against native panels (`.pnl` / `.xml`).
2. Replay tests locally (GEDI + HSP) or from the command line.
3. Run the same suites under WinCC OA TestFramework in CI/CD.
4. Review assertion logs and screenshots on failures.

## Execution modes

| Mode | When to use |
| --- | --- |
| GEDI + HSP | Interactive development and local debugging |
| Command line | Repeatable local runs without the IDE UI |
| TestFramework / CI | Automated gates and release validation |

## Independent teach capabilities

VP reference updates and input-macro recording can be enabled independently
when launching a UI manager:

```text
-dbg splash.teachVpReferences
-dbg splash.teachInputMacros
```

The first flag creates or updates visual-property reference files without
enabling replacement of loaded input macros. The second enables replacing
loaded macros without changing VP references. If both are required, pass both
flags. The legacy `-dbg splash.teachMode` remains supported and enables both
capabilities. `Splash.startManager()` exposes the same choices through its
`teachVpReferences` and `teachInputMacros` properties; its existing
`teachMode` property retains the combined legacy behavior.

## Recording verification points

Configure a hotkey in the project config section
`[winccoa-tools-pack-splash]` to turn its recorded key presses into panel
verification points. For example:

```ini
[winccoa-tools-pack-splash]
verificationPointHotKey = "F12"
verificationPointNamePattern = "$testPath_vp$n"
```

`verificationPointHotKey` accepts a key such as `F12` or a combination such as
`Ctrl+F12`. Only recorded key presses with the configured key and exact
modifier mask are replaced. Each generated `assertCurrentPanelVP()` checks the
current panel and creates or compares its VP reference during playback. The
default name pattern uses `$testPath`, `$testName` and `$n`; other characters
are normalized to underscores.

For dynamic shape attributes, pass shape-specific exclusions to
`assertCurrentPanelVP()`:

```ctrl
mapping ignored = makeMapping(
  "PANEL_REF1.as_lineCount", makeDynString("text"));
assertCurrentPanelVP("NewFile_vp1", "Verification point", 2.0, ignored);
```

Use `"*"` instead of a shape name to exclude an attribute from every shape.

Optional `preProcessCommand` and `postProcessCommand` entries can run project
tools around script saving. Each value must be a plain executable name resolved
from a project `bin/` directory; Splash passes the temporary script path to the
pre-process command and the saved script path to the post-process command.
Commands are started without a shell. If preprocessing fails, the recorded
script is saved unchanged and postprocessing is skipped.

## Shape addressing constraints

- Do not use `:` in panel names.
- Do not leave shape names empty.
- Prefer unique shape names (especially inside Tab shapes).
- Avoid randomly generated module, panel, or shape names.

Only WinCC OA shapes can be recorded and replayed (no file selectors,
printers, and similar OS dialogs).

## DPE monitor showcase

`scripts/examples/splash/vision/dpe_monitor/DpeMonitorShowcase.ctl` is a small
hand-authored example of `OaGuiTest`: it toggles the comment-display checkbox,
refreshes the empty table, restores the checkbox, and compares the stable
`FRAME1` shape with the stored VP at
`data/splash/VPs/dpe_monitor_showcase.json`.

Run it with the DPE monitor panel available in the test project:

```text
WCCOAui.exe -p "vision/dpe_monitor.pnl" -log "+stderr" -proj "<test-project>" -s "<Splash-subproject>/scripts/examples/splash/vision/dpe_monitor/DpeMonitorShowcase.ctl"
```

The VP baseline is committed with Splash and is resolved from the configured
subproject; the showcase does not create or modify test-project data.

## Test case names

Each script reports its test method as a testcase. With the generic `play()`
name, all scripts of a test project would report the same testcase name.

`OaGuiTest` therefore reports `ClassName::method` (for example
`DpeMonitor050::play`). This needs `OaTestBase::getReportedTestCaseId()` from
WinCC OA, which is part of the WinCC OA release 3.22. No released WinCC OA
version contains it yet; only internal builds do. Without it Splash still
works, but the reported name stays the plain method name. Until then, give each
case a unique method name such as `play_testCase010()`.

The reported ID is also the value of `getCurrentTestCaseId()`. Do not use it
unchanged in file names, because `::` is not allowed there.

## Failure captures

`OaGuiTest` stores a screenshot and a JSON description for every failed
assertion, `fail()` and `abort()`. The files live in
`data/splash/captures/<script path>/` of the test project, one directory per
test script. The directory is cleared when the script starts.

| File | Content |
| --- | --- |
| `failure-NNN.png` | The current panel at the time of the failure |
| `failure-NNN.json` | `kind`, `note`, `testCaseId`, `script`, `panel`, `time`, `language`, `winccoaVersion`, `image` plus `reason` or `current`/`expected` |
| `latest-success.png` | The panel after the last successful `makeCurrent()` |
| `latest-failed.png`, `latest-failed.json` | The last verification point mismatch with its attribute differences |

Test projects keep these files in `Projects/Stored/Failed/.../data/splash/captures`
and in the zipped project of a Jenkins run. Exceptions thrown by input helpers,
for example for a missing shape, are not captured yet.

To capture one panel image for each panel-wide VP check, start the UI test with
`-dbg splash.capturePanelAtValidation`. Each `assertPanelVP()` invocation writes
one numbered `panel-validation-NNN.png` and `panel-validation-NNN.json` before
the comparison begins. Metadata includes the test case ID, validation step,
panel, VP and note. This mode avoids generating one whole-panel screenshot for
every shape checked by the VP.

For detailed per-shape evidence, the separate `-dbg
`splash.captureShapeAtValidation` mode writes
`shape-validation-NNN.png`/`.json` captures from each `assertAttributes()`
call. This higher-volume mode is independent of panel captures. Both modes are
disabled by default. In keep-artifacts mode, captures are stored below
`data/splash/artifacts/<run-id>/captures/<test-case>/`. Capture errors are
ignored so they cannot replace or hide the original validation result.

## Keep-artifacts mode

Start a GUI test with `-dbg splash.keepArtifacts` to keep the current run outside
the committed VP and capture reference directories:

```text
data/splash/artifacts/<run-id>/captures/<test-case>/
data/splash/artifacts/<run-id>/vps/<vp-id>.json
data/splash/artifacts/<run-id>/vps/panels/<vp-id>.json
```

The run ID is created once and reused by every test case in the run. A capture
manifest is written as `manifest.json` in the test-case directory. The manifest
lists the test case, run ID, failure metadata and, when applicable, the VP files
created or inspected during the test. Normal runs keep the existing
`data/splash/captures/` and `data/splash/VPs/` behavior and do not overwrite
reference files.

## Test guide panel

`panels/vision/tc_quide.pnl` is a reusable guide panel for interactive GUI test
steps. The caller supplies guide values to `SplashGuidedMacroRecorder`, which
writes project-root `.tcQuide.json`, starts recording, and launches the panel.
The guide reads the file during initialization and sends a stop payload when
the user finishes. See the [test guide panel instructions](tc-quide-guide.md)
for the JSON contract, startup pattern, and command handshake.

## Recorded macro cleanup

Recorded macros are useful starting points, but low-level input events can be
hard to review. The repository includes a Node.js helper at
`src/Splash/bin/simplify-input-macros.mjs`. Run it from the repository root;
dry-run is the default and does not modify the macro:

```powershell
node src/Splash/bin/simplify-input-macros.mjs --dry-run path\to\macros.ctl
```

Review the candidate locations and warnings before applying safe click
simplifications:

```powershell
node src/Splash/bin/simplify-input-macros.mjs --apply path\to\macros.ctl
```

For new Splash recordings, configure the existing `postProcessCommand` with a
project `bin/` wrapper that invokes the helper with its filter mode:

```ini
[winccoa-tools-pack-splash]
postProcessCommand = "simplify-input-macros.cmd"
```

The wrapper receives the saved `.ctl` path as its only argument. It can run
`node <Splash-subproject>/bin/simplify-input-macros.mjs --filter-mouse-moves
<script-path>` to coalesce consecutive button-free moves. The filter preserves
clicks, drag paths, modifiers, and action boundaries. Leave the post-process
unset, or have the wrapper omit `--filter-mouse-moves`, when the complete raw
pointer path is needed for hover-dependent behavior.

The helper only converts matching press/wait/release clicks at the same
coordinates and modifiers when the recorded hold is at most 100 ms. Longer
holds are left unchanged. Printable `keyClick` runs and Ctrl+A/Backspace pairs
are reported as `writeText` or `clearText` suggestions when a preceding
`makeCurrent` identifies the target; other multi-key sequences need manual
review. Keyboard and pointer-movement findings are advisory and are not
rewritten by `--apply`.
Recorded `Ctrl+V` events are called out separately because the clipboard data
is not captured and may not be available during playback. Replace pasted values
with explicit recorded text or validate the macro manually; this warning is
advisory and does not block `--apply`.

The normal dry-run reports redundant pointer moves for review; the dedicated
`--filter-mouse-moves` mode applies only the conservative coalescing policy
described above. Sleeps longer than 10 seconds are also reported. Add a comment directly above each such sleep to
explain the UI state or event it waits for; `--apply` refuses to write a file
with an unexplained long sleep. Prefer a readiness/state check to a long fixed
delay when one is available.

## Input helpers

`SplashInputEventPlayer` provides address-based actions that wait for visible,
enabled, nonempty targets before sending input:

```ctrl
player.replaceText("Vision_1.MyPanel:editor", "System1:Example.value");
player.clearText("Vision_1.MyPanel:editor");
player.writeText("Vision_1.MyPanel:editor", "replacement");
player.commitText("Vision_1.MyPanel:editor");
player.setChecked("Vision_1.MyPanel:options", 0, true);
player.clickOnShape("Vision_1.MyPanel:refresh");
player.clickOnButton("Vision_1.MyPanel:save");
player.rightClickOnShape("Vision_1.MyPanel:contextTarget");
player.doubleClickOnShape("Vision_1.MyPanel:openTarget");
player.clickShape("Vision_1.MyPanel:refresh");
```

Click helpers resolve the fully qualified address through the normal shape
readiness wait and click the target's center. `clickOnButton()` is the same
left-button action with button intent made explicit. `clickShape()` remains a
backward-compatible alias for `clickOnShape()`. `doubleClickOnShape()` sends
two complete left press/release pairs; whether the widget raises a native
DoubleClicked callback remains widget-dependent.

Text actions send keyboard input rather than assigning widget text. Text is
not included in helper diagnostics. Text entry first clicks the target to
focus it, so caret placement follows that click; it does not preserve a
previous selection. `clearText` uses Select All and Backspace. `replaceText`
combines clearing with whole-string input. Only `commitText` explicitly sends
Return. Editable text fields are covered by live tests; read-only and other
editor types still need dedicated validation.

`waitForAttribute` waits for a scalar readable attribute. `waitForPanelOpen`
and `waitForPanelClosed` take module and panel instance names, not panel file
names. Timeouts are in milliseconds; zero checks the current state once.

`selectComboItemByText` selects an exact, unique label through keyboard input.
`clickTableCell` uses zero-based row and column indexes, while
`selectTableRowByValue` takes a column name and rejects ambiguous matches.
Table cells must already be visible; automatic scrolling is not implemented.
`pressShortcut` focuses its target by clicking before sending the key.

The player defines `KEY_ESCAPE` (Qt::Key_Escape) because the product has no constant for it.

## Shape wrappers

Typed `GuiTestShape` wrappers provide shape-specific attribute snapshots through
`getCurrentAttributes()` and semantic actions where raw input is not enough.
Use `getTestObject(shape)` when the shape type is only known at runtime, or
construct a typed wrapper when the type is known:

```ctrl
GuiTestSelectionList choices = GuiTestSelectionList(selectionShape);
choices.selectItem("Second item");

GuiTestDpTree tree = GuiTestDpTree(dpTreeShape);
tree.expandElement("System1:ExampleDP.Structure.value");
```

`GuiTestSelectionList.selectItem()` accepts exact displayed text or a one-based
item position and returns zero when the selection is applied. Text selection
uses an exact item lookup rather than keyboard type-to-select. The
`GuiTestDpTree.expandElement()` helper expands and navigates to a DPE/config
path, returning a negative status when the path is invalid or cannot be
selected. DP-tree snapshots include the current selection and tree appearance
attributes, so `OaGuiTest.assertAttributes()` can check the same state model.

The click helpers honor the inherited `shallMoveCursor()` setting. Double-click
helpers currently send two press/release sequences and do not guarantee a
native `DoubleClicked` callback. `dragShape` remains experimental because strict
live checks have exposed drag-selection failures. `GuiTestDpTree.expandElement()`
has a live invalid-path check, but navigation against a populated DPE tree still
needs a representative fixture before it is considered fully verified.

Reusable standalone checks and their current results are documented in
[the input-player test directory](https://github.com/winccoa-tools-pack/winccoa-native-gui-test-framework/tree/main/tests/WinCC_OA_Test/TestSuites/suite_shapes/sub_unit/scripts/tests/libs/classes/inputPlayer).
The existing combined test script is preserved separately.

### Customizing wrappers

Every wrapper consists of two classes. `GuiTestXxxBase` holds the framework
behavior, the empty end class `GuiTestXxx : GuiTestXxxBase` is what
`getTestObject()` creates. A project customizes an end class with a file of the
same path in its own scripts folder; it shadows the one shipped with Splash:

```ctrl
// <project>/scripts/libs/classes/splash/shapes/GuiTestPushButton.ctl
#uses "classes/splash/shapes/GuiTestPushButtonBase"

class GuiTestPushButton : GuiTestPushButtonBase
{
  public GuiTestPushButton(const shape &testShape) : GuiTestPushButtonBase(testShape)
  {
  }

  public mapping getCurrentAttributes()
  {
    mapping attributes = GuiTestPushButtonBase::getCurrentAttributes();
    mappingRemove(attributes, "fill");
    return attributes;
  }
};
```

Verification points compare only the attributes stored in the VP. Extra
attributes are ignored, attributes that a wrapper no longer returns fail the
comparison, so teach the VPs again after changing a wrapper.

The project copy takes precedence over the Splash subproject copy when both
files have the same relative path. Keep the end-class filename and class name
(`GuiTestXxx`) unchanged, derive it from its matching `GuiTestXxxBase`, and
forward the shape constructor. `getTestObject()` continues to construct that
end class. If the project has no copy, Splash uses its shipped end class with
the Base mapping unchanged.

If an override throws while returning its mapping, `assertAttributes()` turns
the exception into a shape validation failure and adds a wrapper-hook message
to the mismatch list; it does not leave CTRL error conversion enabled. A
reference to an attribute missing from the returned mapping is reported as a
normal attribute mismatch. Invalid CTRL syntax or an invalid constructor fails
when the manager loads the project hook, so fix that compile error rather than
expecting runtime fallback to the shipped class.

### Geometry tolerance

Auto-sized labels get a slightly different width per platform. `assertAttributes()`
therefore accepts differences of up to 2 pixels for `size.*` and `position.*`
attributes. Change the limit for all shapes with
`GuiTestShape::setGeometryTolerance(pixels)`; `0` requires exact geometry and
`GuiTestShape::getGeometryTolerance()` returns the current value.

## Touch input

`SplashInputEventPlayer` offers `touchFrame`, `tapShape`, `doubleTapShape`,
`longPressShape`, `swipeShape` and `twoContactGesture`. Run native UI touch
tests with `-touch -style fusion`. Injection alone does not establish gesture
recognition; assert the widget's actual callbacks and state.

The [touch input guide](https://github.com/winccoa-tools-pack/winccoa-native-gui-test-framework/blob/main/tests/WinCC_OA_Test/TestSuites/suite_uiEvents/touch.md)
covers frame lifecycle, timing, bounds, readiness, release policy, cleanup and
concurrency limits. Two self-terminating, fixture-based examples live under
the suite's `sub_uiEvents/scripts/examples`, not the Splash subproject.

## CLI tests

The `suite_CLI` test run exercises the path validation shared by `splash-cli` and
the production CLI. It runs under a CTRL manager with `-n`, does not start a UI
manager, and can run in a headless environment such as the current GitHub
Actions image.

Run it locally through CtrlTF:

```powershell
& '<WinCC OA installation>/bin/WCCOActrl.exe' -proj TfCustomizedSplash testRunner.ctl cli -n -log +stderr
```

The test suite and its coverage are documented in
[`suite_CLI`](https://github.com/winccoa-tools-pack/winccoa-native-gui-test-framework/blob/main/tests/WinCC_OA_Test/TestSuites/suite_CLI/README.md).

The suite does not start or stop WCCOAui. Recording, pause/resume, stop, and
replay integration checks require a working display and a test project with
the panel available. Run those checks locally; they are excluded from
headless CI until a display is available in the GH image.

---

<center>Made with ❤️ for and by the WinCC OA community</center>
