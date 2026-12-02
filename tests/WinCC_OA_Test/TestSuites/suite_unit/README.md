# Splash Unit Tests

This suite tests non-GUI CTRL behavior in `classes/splash/Splash` using
`OaTest`. It does not create panels, launch managers or invoke `system()`.

## Configuration

| Setting | Value |
| --- | --- |
| CtrlTF test-run ID | `unit` |
| Suite | `suite_unit` |
| Test project | `unit` |
| Subproject | `sub_unit` |
| Manager | CTRL |
| Manager options | one `tests/libs/classes/splash/<name>.ctl -n` per script, see Coverage |

[testProj.unit.config](testProj.unit.config) registers the test manager.
The `unit` entry in [testRuns.config](../../testRuns.config) selects this suite.
The test project must include the Splash source subproject and the installed
WinCC OA OaTest libraries in its search paths.

## Coverage

The [Splash test](sub_unit/scripts/tests/libs/classes/splash/Splash.ctl) follows
the current HSP `newUnitTest.ctl` template: public `int test*()` methods,
`cla.readArguments()` and `startAll()`.

| Test method | Checks |
| --- | --- |
| `testCommandStates` | Play, pause, resume, record and ready commands, including payloads |
| `testStoppedAndUnknownStates` | Stop, finished, empty, unknown and case-sensitive inputs |
| `testCachedScriptPath` | Constructors and repeated reads preserve the cached script path |
| `testScriptParameters` | First-line marker, whitespace, empty values, newline handling and relative paths |
| `testNonScriptPaths` | Non-CTL filenames are ignored without file access |

The harness provides the global `spSplash` referenced by
`Splash::getStateFromString()`. Its default constructor enables neither
recording nor playback callbacks. The tested class remains unchanged.

Parameter tests create `data/oaTest_Splash_params.ctl` in the test project,
refuse to overwrite an existing file and remove their fixture afterward.
Tests that alter the static script-path cache restore its previous value.
The default constructor can create `scripts/tests/splash` when it is absent.

## Failure captures, geometry tolerance and wrapper classes

These scripts run in a CTRL manager without a display. They exercise the
logic around the GUI parts, not the screenshots themselves.

| Script | Checks |
| --- | --- |
| `OaGuiTestScreenCapture.ctl` | The JSON file is written without a panel, a repeated name replaces the file, several captures coexist, clearing removes the directory and the files of its parent, test cases stay isolated, keep-artifacts uses a run directory and normal mode stays unchanged |
| `OaGuiTest.ctl` | `captureFailure()` writes `failure-NNN.json` with the standard metadata and the given extras, the counter numbers the files, a name replaces the number, `valueToText()` and `getReportedTestCaseId()` |
| `shapes/GuiTestShape.ctl` | Default, setter and getter of the geometry tolerance, `size.*` and `position.*` within and beyond the tolerance, tolerance 0, float values, exact comparison of other attributes, missing attributes |
| `shapes/GuiTestWrappers.ctl` | Every `GuiTestXxxBase.ctl` has an end class `GuiTestXxx` that derives from it, every Base class implements `getCurrentAttributes()`, end classes can be created and share the static tolerance |
| `Splash.ctl` | VP metadata stays in `splash/VPs/` in normal mode and moves to `splash/artifacts/<run-id>/vps/` in keep-artifacts mode |

The shape tests use a probe class that returns fixed attributes, because a CTRL
manager has no shapes. The `OaGuiTest` tests use a probe class that exposes the
protected capture functions. The capture tests write below
`data/splash/captures/splashUnit/` of the test project and remove it afterward.
Screenshots (`.png`) need a UI manager and are covered by the GUI suites.

## Exclusions

The following methods are intentionally not called until process execution can
be mocked:

- `record()` and `startManager()` invoke `system()` directly.
- `play()` reaches `system()` through `startManager()`.
- `reactOnCommands()` can invoke `system()`, operate the recorder and exit.

Datapoint operations (`initInterface()`, `stop()` and `onClose()`) are also
outside this database-independent unit suite.

## Execution

With `TfCustomizedSplash` registered and configured for this checkout, run:

```powershell
& '<WinCC OA installation>/bin/WCCOActrl.exe' -proj TfCustomizedSplash testRunner.ctl unit -n -log +stderr
```

CtrlTF prepares the test project, runs the configured manager and collects the
OaTest results. No UI manager or launcher panel is required.

For a direct run in a registered project whose search paths include Splash and
`sub_unit`:

```powershell
& '<WinCC OA installation>/bin/WCCOActrl.exe' -proj '<test project>' tests/libs/classes/splash/Splash.ctl -n -log +stderr
```

## Adding Tests

Start from the installed HSP `data/hsp/templates/scriptEditor/newUnitTest.ctl`.
Mirror the tested library path below `sub_unit/scripts/tests/libs`, register
the script in [testProj.unit.config](testProj.unit.config), and keep tests
deterministic. Do not call process-launching methods before mocking is available.

---

<!-- markdownlint-disable-next-line MD033 -->
<center>Made with ❤️ for and by the WinCC OA community</center>
