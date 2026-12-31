/**
  @copyright Copyright 2026 winccoa-tools-pack
  SPDX-License-Identifier: MIT
*/

// $License: NOLICENSE
//--------------------------------------------------------------------------------
/**
  @file $relPath
  @copyright $copyright
  @author atw12ru2
*/

//--------------------------------------------------------------------------------
// Libraries used (#uses)
#uses "classes/SplashInputEventPlayer"
#uses "classes/oaTest/OaTest"

#uses "classes/splash/OaGuiTestScreenCapture"
#uses "classes/splash/SplashGuidedMacroRecorder"
#uses "classes/splash/SplashTeachMode"
#uses "classes/splash/SplashVersion"

#uses "classes/splash/shapes/GuiTestShape"
#uses "classes/SplashVp"
#uses "classes/SplashVpPanel"
#uses "oaGuiTestShapes"



//--------------------------------------------------------------------------------
// Variables and Constants

//--------------------------------------------------------------------------------
/**
  @brief Base class for Splash GUI test cases.
  @details Provides common setup and shape attribute assertions for panel tests.
  @AIgeneratedHelpContent
*/
class OaGuiTest : OaTest
{
//--------------------------------------------------------------------------------
//@public members
//--------------------------------------------------------------------------------

  /** Opt-in capture once for each panel-wide VP validation. */
  public static bool capturePanelValidationScreenshots =
    isDbgFlag("splash.capturePanelAtValidation");

  /** Optional, higher-volume capture after each individual shape validation. */
  public static bool captureShapeValidationScreenshots =
    isDbgFlag("splash.captureShapeAtValidation");

  //------------------------------------------------------------------------------
  /** The Default Constructor.
  */
  public OaGuiTest()
  {
  }

  //------------------------------------------------------------------------------
  /**
    @brief Initializes the test runtime before each test suite.
    @return 0 on success, -1 on setup failure.
  */
  public int setUp()
  {
    if (OaTest::setUp())
      return -1;

    mapping version = SplashVersion::checkInstalledVersion();
    const eSplashVersionStatus status =
      (eSplashVersionStatus)(int)version["status"];
    const string message = SplashVersion::statusMessage(
                             status, (string)version["version"], (string)version["latest"]);

    if (status == eSplashVersionStatus::splashVersionDeprecated &&
        !(bool)version["allowed"])
    {
      this.abort(message + " Set allowDeprecatedVersion=1 explicitly in " +
                 "[winccoa-tools-pack-splash] to continue at your own risk.");
      return -1;
    }

    if (status == eSplashVersionStatus::splashVersionUnknown)
      this.warning(message);
    else if (status == eSplashVersionStatus::splashVersionObsolete)
      this.warning(message);
    else
      this.info(message);

    waitForPanelInit();

    this.player.setMoveCursor(true);
    // this.player.setTimeFactor(0.1);
    this.player.enablePrintWievInfoOnPanelSwtich = false;

    return 0;
  }

  //------------------------------------------------------------------------------
  /**
    @brief Prepares per-test-case capture output and delegates to OaTest hook.
    @param testCaseId Logical test case identifier.
    @return Return code from OaTest::beforeTc().
  */
  public int beforeTc(const string &testCaseId)
  {
    if (VERSION_NUMERIC >= 321000) // the function setMaxCountOfPrintedCharacters is available since 3.21
      this.tcData.setMaxCountOfPrintedCharacters(0);

    string tcRelDir;
    string marker = SCRIPTS_REL_PATH + "splash/";
    int idx = strpos(rootTestFileName, marker);

    if (idx < 0)
    {
      marker = "tests/splash/";
      idx = strpos(rootTestFileName, marker);
    }

    if (idx > 0)
    {
      tcRelDir = substr(rootTestFileName, idx + strlen(marker));
    }
    else
    {
      tcRelDir = testCaseId;
    }

    if (testCaseId != "play")
      tcRelDir += "/" + testCaseId;

    const bool keepArtifacts = isDbgFlag("splash.keepArtifacts") ||
                               OaGuiTestScreenCapture::keepArtifacts;

    if (keepArtifacts)
    {
      if (OaGuiTestScreenCapture::getArtifactRunId().isEmpty())
        OaGuiTestScreenCapture::setArtifactMode(TRUE, "");

      SplashVp::setArtifactMode(
        TRUE, OaGuiTestScreenCapture::getArtifactRunId());
    }

    capture = OaGuiTestScreenCapture(tcRelDir);
    capture.clearCaptures();
    failureCount = 0;
    panelValidationCaptureCount = 0;
    shapeValidationCaptureCount = 0;
    currentVpId = "";


    return OaTest::beforeTc(testCaseId);
  }

  //------------------------------------------------------------------------------
  /**
    @brief Finalizes the test runtime after each test suite.
    @return Return code from OaTest::tearDown().
  */
  public int tearDown()
  {
    int rc = OaTest::tearDown();

    if (myModuleName() == "_QuickTest_") // started in Gedi
    {
      PanelOff();
    }
    else
      exit();

    return rc; // probably defensive
  }


  /**
    @brief Reports each test case with its class name, e.g. "MyTest::play".
    @details Every script derives its own class, so the reported ID stays
    unique when many scripts are merged into one report.
    @warning Works only with WinCC OA 3.22 or newer. Older versions never
    call this function and report the plain method name, e.g. "play".
    @param testCaseId Name of the test function.
    @return Reported test case ID.
    @AIgeneratedHelpContent
  */
  protected string getReportedTestCaseId(const string &testCaseId)
  {
    return classInfo(this).name + "::" + testCaseId;
  }

  /**
    @brief Stores a screenshot of the current panel and a JSON file.
    @details The files are written to the capture directory of the test case,
    for example failure-001.png and failure-001.json. The JSON contains the
    test case ID, the reporting function, the note, the script, the time, the
    panel, the language and the WinCC OA version, plus the entries of extra.
    Problems while capturing never change the test result.
    @param kind Name of the assertion function or "assertAttributes".
    @param note Assertion note.
    @param extra Additional entries, for example the VP ID and the mismatches.
    @param name File name without extension; empty selects failure-NNN.
    @AIgeneratedHelpContent
  */
  protected void captureFailure(const string &kind, const string &note,
                                const mapping &extra,
                                const string name = "")
  {
    try
    {
      failureCount++;
      string fileName = name;

      if (fileName.isEmpty())
        sprintf(fileName, "failure-%03d", failureCount);

      mapping meta = extra;
      meta["testCaseId"] = getCurrentTestCaseId();
      meta["kind"] = kind;
      meta["note"] = note;
      meta["script"] = rootTestFileName.startsWith("Script: ") ?
                       substr(rootTestFileName, 8) : rootTestFileName;
      meta["time"] = formatTime("%Y.%m.%d %H:%M:%S", getCurrentTime());
      meta["language"] = getLocale(getActiveLang());
      meta["winccoaVersion"] = VERSION_NUMERIC;

      capture.currentPanel = player.getCurrentPanel();

      if (capture.hasPanel())
        meta["panel"] = capture.currentPanel.moduleName() + "." +
                        capture.currentPanel.name();
      else
        meta["panel"] = "";

      capture.takeScreenWithMetadata(fileName, meta);

      mapping manifest = meta;

      if (!currentVpId.isEmpty())
      {
        manifest["vpFiles"] = makeDynString(
                                "data/splash/artifacts/" +
                                OaGuiTestScreenCapture::getArtifactRunId() +
                                "/" + currentVpId + ".json");
      }

      capture.writeManifest(manifest);
      capture.printLastLocation();
    }
    catch
    {
      // diagnostics must not change the test result
    }
  }

  /**
    @brief Captures one individual shape validation when explicitly enabled.
    @param shapeName Shape checked by the current validation.
    @param note Assertion note supplied by the test.
    @param result "passed" or "failed".
    @param extra Validation details such as VP ID and mismatches.
    @details Capture errors are swallowed so they cannot change the assertion.
    @AIgeneratedHelpContent
  */
  protected void captureShapeValidation(const string &shapeName,
                                        const string &note,
                                        const string &result,
                                        const mapping &extra)
  {
    if (!captureShapeValidationScreenshots)
      return;

    try
    {
      shapeValidationCaptureCount++;
      string fileName;
      sprintf(fileName, "shape-validation-%03d", shapeValidationCaptureCount);

      mapping metadata = extra;
      metadata["testCaseId"] = getCurrentTestCaseId();
      metadata["kind"] = "assertAttributes";
      metadata["validationStep"] = shapeValidationCaptureCount;
      metadata["result"] = result;
      metadata["note"] = note;
      metadata["shape"] = shapeName;
      metadata["script"] = rootTestFileName.startsWith("Script: ") ?
                           substr(rootTestFileName, 8) : rootTestFileName;
      metadata["time"] = formatTime("%Y.%m.%d %H:%M:%S", getCurrentTime());
      metadata["language"] = getLocale(getActiveLang());
      metadata["winccoaVersion"] = VERSION_NUMERIC;

      capture.currentPanel = player.getCurrentPanel();

      if (capture.hasPanel())
        metadata["panel"] = capture.currentPanel.moduleName() + "." +
                            capture.currentPanel.name();
      else
        metadata["panel"] = "";

      capture.takeScreenWithMetadata(fileName, metadata);
      capture.writeManifest(metadata);
    }
    catch
    {
      // optional diagnostics must not change the validation result
    }
  }

  /**
    @brief Captures one panel before its panel-wide VP validation.
    @param vpId Panel VP identifier.
    @param panel Current panel being validated.
    @param note Assertion note supplied by the test.
    @details Capture errors are swallowed so they cannot change the assertion.
    @AIgeneratedHelpContent
  */
  protected void capturePanelValidation(const string &vpId,
                                        const shape &panel,
                                        const string &note)
  {
    if (!capturePanelValidationScreenshots)
      return;

    try
    {
      panelValidationCaptureCount++;
      string fileName;
      sprintf(fileName, "panel-validation-%03d", panelValidationCaptureCount);

      mapping metadata = makeMapping(
                           "testCaseId", getCurrentTestCaseId(),
                           "kind", "assertPanelVP",
                           "validationStep", panelValidationCaptureCount,
                           "phase", "beforeValidation",
                           "vp", vpPrefix + vpId,
                           "vpPath", currentVpId,
                           "note", note,
                           "script", rootTestFileName.startsWith("Script: ") ?
                           substr(rootTestFileName, 8) : rootTestFileName,
                           "time", formatTime("%Y.%m.%d %H:%M:%S", getCurrentTime()),
                           "language", getLocale(getActiveLang()),
                           "winccoaVersion", VERSION_NUMERIC);

      capture.currentPanel = panel;

      if (capture.hasPanel())
        metadata["panel"] = panel.moduleName() + "." + panel.name();
      else
        metadata["panel"] = "";

      capture.takeScreenWithMetadata(fileName, metadata);
      capture.writeManifest(metadata);
    }
    catch
    {
      // optional diagnostics must not change the validation result
    }
  }

  /**
    @brief Returns a value as text for the failure metadata.
    @param value Any value.
    @return JSON text of the value, or an empty string if it cannot be encoded.
    @AIgeneratedHelpContent
  */
  protected string valueToText(const anytype &value)
  {
    try
    {
      return jsonEncode(value, true);
    }
    catch
    {
      return "";
    }
  }

  /**
    @brief Checks that a value equals the reference value.
    @param value The value that is tested.
    @param refValue The expected value.
    @param note Optional assertion message for the bug analysis.
    @return Result of the OaTest assertion; 0 when it passed.
    @details Also stores a screenshot and a JSON file on failure, see
    captureFailure().
    @AIgeneratedHelpContent
  */
  protected int assertEqual(const anytype &value, const anytype &refValue,
                            const string note = "")
  {
    const int rc = OaTest::assertEqual(value, refValue, note);

    if (rc != 0)
      captureFailure("assertEqual", note,
                     makeMapping("current", valueToText(value),
                                 "expected", valueToText(refValue)));

    return rc;
  }

  /**
    @brief Checks that a value differs from the reference value.
    @param value The value that is tested.
    @param refValue The value that must not occur.
    @param note Optional assertion message for the bug analysis.
    @return Result of the OaTest assertion; 0 when it passed.
    @details Also stores a screenshot and a JSON file on failure, see
    captureFailure().
    @AIgeneratedHelpContent
  */
  protected int assertNotEqual(const anytype &value, const anytype &refValue,
                               const string note = "")
  {
    const int rc = OaTest::assertNotEqual(value, refValue, note);

    if (rc != 0)
      captureFailure("assertNotEqual", note,
                     makeMapping("current", valueToText(value),
                                 "unexpected", valueToText(refValue)));

    return rc;
  }

  /**
    @brief Checks that a condition is TRUE.
    @param condition The condition that is tested.
    @param note Optional assertion message for the bug analysis.
    @return Result of the OaTest assertion; 0 when it passed.
    @details Also stores a screenshot and a JSON file on failure, see
    captureFailure().
    @AIgeneratedHelpContent
  */
  protected int assertTrue(const anytype &condition, const string note = "")
  {
    const int rc = OaTest::assertTrue(condition, note);

    if (rc != 0)
      captureFailure("assertTrue", note,
                     makeMapping("current", valueToText(condition)));

    return rc;
  }

  /**
    @brief Checks that a condition is FALSE.
    @param condition The condition that is tested.
    @param note Optional assertion message for the bug analysis.
    @return Result of the OaTest assertion; 0 when it passed.
    @details Also stores a screenshot and a JSON file on failure, see
    captureFailure().
    @AIgeneratedHelpContent
  */
  protected int assertFalse(const anytype &condition, const string note = "")
  {
    const int rc = OaTest::assertFalse(condition, note);

    if (rc != 0)
      captureFailure("assertFalse", note,
                     makeMapping("current", valueToText(condition)));

    return rc;
  }

  /**
    @brief Checks that a value is greater than the lower bound.
    @param value The value that is tested.
    @param lowerBound The lower limit.
    @param note Optional assertion message for the bug analysis.
    @return Result of the OaTest assertion; 0 when it passed.
    @details Also stores a screenshot and a JSON file on failure, see
    captureFailure().
    @AIgeneratedHelpContent
  */
  protected int assertGreater(const anytype &value, const anytype &lowerBound,
                              const string note = "")
  {
    const int rc = OaTest::assertGreater(value, lowerBound, note);

    if (rc != 0)
      captureFailure("assertGreater", note,
                     makeMapping("current", valueToText(value),
                                 "lowerBound", valueToText(lowerBound)));

    return rc;
  }

  /**
    @brief Checks that a value is less than the upper bound.
    @param value The value that is tested.
    @param upperBound The upper limit.
    @param note Optional assertion message for the bug analysis.
    @return Result of the OaTest assertion; 0 when it passed.
    @details Also stores a screenshot and a JSON file on failure, see
    captureFailure().
    @AIgeneratedHelpContent
  */
  protected int assertLess(const anytype &value, const anytype &upperBound,
                           const string note = "")
  {
    const int rc = OaTest::assertLess(value, upperBound, note);

    if (rc != 0)
      captureFailure("assertLess", note,
                     makeMapping("current", valueToText(value),
                                 "upperBound", valueToText(upperBound)));

    return rc;
  }

  /**
    @brief Marks the test case as failed.
    @param reason Reason why the test case failed.
    @param note Optional message for the bug analysis.
    @return Result of OaTest::fail().
    @details Also stores a screenshot and a JSON file, see captureFailure().
    @AIgeneratedHelpContent
  */
  protected int fail(const string &reason, const string note = "")
  {
    captureFailure("fail", note, makeMapping("reason", reason));
    return OaTest::fail(reason, note);
  }

  /**
    @brief Aborts the test case.
    @param reason Reason why the test case was aborted.
    @param note Optional message for the bug analysis.
    @return Result of OaTest::abort().
    @details Also stores a screenshot and a JSON file, see captureFailure().
    @AIgeneratedHelpContent
  */
  protected int abort(const string &reason, const string note = "")
  {
    captureFailure("abort", note, makeMapping("reason", reason));
    return OaTest::abort(reason, note);
  }

  /**
    @brief Sets a VP prefix used for reference lookup.
    @param vpPrefix Prefix prepended to VP identifiers.
  */
  protected void setVpPrefix(const string &vpPrefix)
  {
    this.vpPrefix = vpPrefix;
  }

  /**
    @brief Validates all panel shapes against a stored VP reference.
    @param vpId VP identifier relative to configured prefix.
    @param shapes Shapes expected on the current panel.
    @param note Optional assertion note for reporting.
    @param timeout Maximum wait time per shape verification.
    @return 0 if all shapes match, -1 on first mismatch.
  */
  protected int assertVP(const string &vpId, const vector<shape> &shapes, const string note = "", float timeout = 2.0)
  {
    if (OaGuiTestScreenCapture::keepArtifacts)
      currentVpId = "vps/" + vpPrefix + vpId;
    else
      currentVpId = vpId;

    SplashVp vp = SplashVp(vpPrefix + vpId, shapes);

    if (vp.init())
    {
      this.abort(tr("The VP $1 can not be initialized!").subst(vpId));
    }

    mapping vpShapes = vp.getShapesAndAttributes();

    if (vpShapes.count() == 0)
    {
      this.abort(tr("The VP $1 does not contain any shapes!").subst(vpId));
    }

    if (vpShapes.count() != shapes.count())
    {
      this.abort(tr("The VP $1 does not contain the same number of shapes as the current panel!").subst(vpId));
    }

    for (uint i = 0; i < vpShapes.count(); i++)
    {
      const string shapeName = vpShapes.keyAt(i);

      if (assertAttributes(shapeName, vpShapes.value(shapeName), note, timeout))
      {
        currentVpId = "";
        return -1;
      }
    }

    currentVpId = "";
    return 0;
  }

  //------------------------------------------------------------------------------
  /**
    @brief Validates every visible shape in a panel against a panel-wide VP.
    @param vpId Identifier of the panel VP JSON file.
    @param panel Live panel shape; resolve it first to wait for initialization.
    @param note Optional assertion note describing the checkpoint.
    @param timeout Maximum wait time per shape verification.
    @param ignoredAttributes Shape names mapped to attributes to ignore.
    @return 0 if all visible shapes match, -1 on first mismatch.
    @AIgeneratedHelpContent
  */
  protected int assertPanelVP(const string &vpId, const shape &panel,
                              const string note = "", float timeout = 2.0,
                              const mapping ignoredAttributes = makeMapping())
  {
    if (OaGuiTestScreenCapture::keepArtifacts)
      currentVpId = "vps/panels/" + vpPrefix + vpId;
    else
      currentVpId = vpId;

    this.info(tr("Verifying panel VP $1").subst(vpId));
    SplashVpPanel panelVp = SplashVpPanel(vpPrefix + vpId, panel);
    panelVp.setIgnoredAttributes(ignoredAttributes);

    if (panelVp.init())
      this.abort(tr("The panel VP $1 can not be initialized!").subst(vpId));

    if (SplashVp::teachMode)
    {
      currentVpId = "";
      return 0;
    }

    capturePanelValidation(vpId, panel, note);

    mapping vpShapes = panelVp.getShapesAndAttributes();

    if (vpShapes.count() == 0)
      this.abort(tr("The panel VP $1 does not contain any shapes!").subst(vpId));

    int referenceShapeCount = vpShapes.count();
    int currentShapeCount = panelVp.getCurrentShapeCount();

    if (referenceShapeCount != currentShapeCount)
      this.abort(tr("The panel VP $1 does not contain the same number of " +
                    "visible shapes as the current panel!").subst(vpId));

    for (uint index = 0; index < vpShapes.count(); index++)
    {
      const string shapeName = vpShapes.keyAt(index);
      mapping expectedAttributes = vpShapes.value(shapeName);

      this.info(tr("Verifying shape $1 against expected attributes").subst(shapeName));

      if (assertAttributes(shapeName, expectedAttributes, note, timeout))
      {
        currentVpId = "";
        return -1;
      }
    }

    currentVpId = "";
    return 0;
  }

  //------------------------------------------------------------------------------
  /**
    @brief Verifies the current panel against a panel-wide VP.
    @param vpId Identifier of the panel VP JSON file.
    @param note Optional assertion note for reporting.
    @param timeout Maximum wait time per shape verification.
    @param ignoredAttributes Shape names mapped to attributes to ignore.
    @return 0 if all visible shapes match, -1 on mismatch.
    @AIgeneratedHelpContent
  */
  public int assertCurrentPanelVP(const string &vpId,
                                  const string note = "",
                                  float timeout = 2.0,
                                  const mapping ignoredAttributes = makeMapping())
  {
    shape panel = player.getCurrentPanel();

    if (!shapeExists(panel))
      panel = getActivePanelShape();

    if (!shapeExists(panel))
    {
      this.abort(tr("No panel is loaded for VP $1").subst(vpId), note);
      return -1;
    }

    return assertPanelVP(vpId, panel, note, timeout, ignoredAttributes);
  }

  //------------------------------------------------------------------------------
  /**
    @brief Resolves the root panel when the player has no shape context.
    @return Active Vision/WinCC OA root panel, or 0 when no panel is loaded.
  */
  protected shape getActivePanelShape()
  {
    dyn_string modules = getVisionNames();

    for (int i = 1; i <= dynlen(modules); i++)
    {
      if (!patternMatch("Vision_1", modules[i]) &&
          !patternMatch("WinCC_OA_1", modules[i]))
        continue;

      const string panelName = rootPanel(modules[i]);

      if (panelName.isEmpty())
        continue;

      const string panelAddress = modules[i] + "." + panelName + ":";

      if (shapeExists(panelAddress))
        return getShape(panelAddress);
    }

    return 0;
  }

  //------------------------------------------------------------------------------
  /**
    @brief Verifies one panel shape against expected attributes.
    @param shapeName Relative name path of the shape.
    @param testAttributes Expected attribute/value map.
    @param note Optional assertion note for reporting.
    @param timeout Maximum wait time for delayed UI updates.
    @return 0 if attributes match, otherwise abort/fail handling is triggered.
  */
  public int assertAttributes(const string &shapeName, const mapping &testAttributes, const string note = "", float timeout = 2.0)
  {
    this._fillTcData(note);
    this.tcData.setMethod(__FUNCTION__);

    if (shapeName.isEmpty())
    {
      string errorMsg = tr("The shape name is empty, $1").subst(getStackTrace());
      this.tcData.setErrMsg(errorMsg);
      return oaUnitAbort(getCurrentTestCaseId(), getTestCaseData());
    }

    if (shapeName.contains(".."))
    {
      string errorMsg = tr("Probably the reference / shape name is not defined, $1").subst(shapeName);
      this.tcData.setErrMsg(errorMsg);
      return oaUnitAbort(getCurrentTestCaseId(), getTestCaseData());
    }

    shape/*<"PANEL">*/ currentPanel = player.getCurrentPanel();

    const string fullShapeAddress = currentPanel.moduleName() + "." + currentPanel.name() + ":" + shapeName;

    shape realShape = getShape(fullShapeAddress);

    if (!shapeExists(realShape))
    {
      string errorMsg = tr("The shape does not exists, $1").subst(fullShapeAddress);
      this.tcData.setErrMsg(errorMsg);
      return oaUnitAbort(getCurrentTestCaseId(), getTestCaseData());
    }

    // verify attributes
    shared_ptr<GuiTestShape> testShape = getTestObject(realShape);
    dyn_string fails;


    int rc = -1;
    time timeOut = getCurrentTime() + timeout;

    while (timeOut >= getCurrentTime())
    {
      fails.clear();
      rc = testShape.assertAttributes(testAttributes, fails);

      if (rc == 0)
        break;

      delay(0, 50);
    }

    captureShapeValidation(shapeName, note,
                           fails.count() == 0 ? "passed" : "failed",
                           makeMapping("vp", currentVpId,
                                       "mismatches", fails));

    // print result
    capture.currentPanel = player.getCurrentPanel();

    if (fails.count() == 0)
    {
      capture.takeScreen("latest-success");
      testShape.showAttention("OK");
      rc = this.pass(tr("The shape $1 looks good.").subst(testShape.toString()));
    }
    else
    {
      captureFailure("assertAttributes", note,
                     makeMapping("vp", currentVpId, "shape", shapeName,
                                 "mismatches", fails), "latest-failed");
      testShape.showAttention("FAIL");

      this.tcData.setCurrentValue(jsonEncode(testShape.getCurrentAttributes(), /*compactMode*/ false));
      this.tcData.setReferenceValue(jsonEncode(testAttributes, /*compactMode*/ false));

      string errorMsg = tr("We found some mismatches by chekcing the shape $1\n$2").subst(testShape.toString(), strjoin(fails, "\n"));

      this.tcData.setErrMsg(errorMsg);

      oaUnitFail(getCurrentTestCaseId(), getTestCaseData());

      if (isEvConnOpen() && isDbgFlag("CTRL_DEBUGBREAK"))
      {
        throwError(makeError("", PRIO_INFO, ERR_CONTROL, 0, tr("The test code will be paused, please start Ctrl-Debugger to debug the fail.")));
        DebugBreak(TRUE); // you can debug only panels with active event connection
      }

      throw (makeError("", PRIO_SEVERE, ERR_CONTROL, 54, tr("Test case aborted due previous fails")));
    }

    return rc;
  }

  /**
    @brief Stores the root script path used to resolve per-test assets.
    @param rootTestFileName Absolute script file name.
  */
  public void setFileScript(string rootTestFileName)
  {
    if (rootTestFileName.startsWith("["))
    {
      // for some reson the constant __FILE__ contains []
      rootTestFileName = substr(rootTestFileName, 1, strlen(rootTestFileName) - 2);
    }

    this.rootTestFileName = rootTestFileName;
  }

  //------------------------------------------------------------------------------
  /**
    @brief Executes the concrete test logic.
    @return 0 on success.
  */
  public int play() = 0;

//--------------------------------------------------------------------------------
//@protected members
//--------------------------------------------------------------------------------
  /** Player wrapper used to drive GUI input events. */
  protected SplashInputEventPlayer player;
  /** Screen capture helper for evidence on pass/fail. */
  protected OaGuiTestScreenCapture capture;
  /** Path to the source script file for this test instance. */
  protected string rootTestFileName;
  /** Prefix used for VP identifiers. */
  protected string vpPrefix;
  /** Number of failure captures taken for the current test case. */
  protected int failureCount;
  /** Number of opt-in panel-wide validation captures in the current case. */
  protected int panelValidationCaptureCount;
  /** Number of opt-in individual shape captures in the current case. */
  protected int shapeValidationCaptureCount;
  /** Identifier of the VP that is currently verified, empty otherwise. */
  protected string currentVpId;

  //------------------------------------------------------------------------------
  /**
    @brief Checks whether a function descriptor matches a runnable test method.
    @param func Reflection metadata entry from class inspection.
    @return TRUE for public int functions starting with "play".
  */
  protected bool isTestFunction(const mapping &func)
  {
    return func.value("name", "").startsWith("play") && (func.value("access", "") == "public") && (func.value("returns", "") == "int");
  }

  //------------------------------------------------------------------------------
  /**
    @brief Waits for initial panel state to be ready before assertions run.
  */
  protected void waitForPanelInit()
  {
    delay(2);
  }

  /**
    @brief Plays a loaded macro or records it through the guided workflow.
    @param macroName Macro function name to execute or record.
    @param guide Instructions displayed during guided recording.
    @param triggerAddress Shape address clicked to start the interaction.
    @return Macro result, zero when recording succeeds, or -1 on failure.
    @AIgeneratedHelpContent
  */
  protected int playOrRecordMacro(const string &macroName, const string &guide, const string &triggerAddress)
  {


    /*

    const string libraryPath = makeNativePath(
                                 PROJ_PATH + "scripts/libs/macros.ctl");
    // const string guide = "In the DPE selector, choose the structured node " +
    //                      TEST_DP + ", confirm adding all descendant DPEs, " +
    //                      "then finish the recording.";
    //                      */
    string libraryPath = getPath(LIBS_REL_PATH, "macros.ctl");

    if (!libraryPath.isEmpty() && !isfile(PROJ_PATH + LIBS_REL_PATH + "macros.ctl"))
      copyFile(libraryPath, PROJ_PATH + LIBS_REL_PATH + "macros.ctl");

    libraryPath = PROJ_PATH + LIBS_REL_PATH + "macros.ctl";

    const bool teachMode = !isFunctionDefined(macroName) ||
                           SplashTeachMode::inputMacroTeachEnabled(isDbgFlag("splash.teachMode"),
                               isDbgFlag("splash.teachInputMacros"));

    if (teachMode)
    {
      if (!isFunctionDefined(macroName))
        throwError(makeError("", PRIO_INFO, ERR_CONTROL, 0, "No macro " + macroName + " loaded; recording user action."));
      else
        throwError(makeError("", PRIO_WARNING, ERR_CONTROL, 0, "Macro " + macroName + " already loaded; teach mode active."));

      SplashGuidedMacroRecorder recorder = SplashGuidedMacroRecorder();
      recorder.teachMode = teachMode;

      if (recorder.recordGuidedMacro(
            macroName, libraryPath,
            triggerAddress, "vision/tc_quide.pnl", guide, player))
      {
        throwError(makeError("", PRIO_SEVERE, ERR_CONTROL, 54, recorder.getErrorMessage()));
        return -1;
      }
    }
    else
    {
      throwError(makeError("", PRIO_INFO, ERR_CONTROL, 0, "Using loaded macro " + macroName + "."));
      return (int)callFunction(macroName, player);
    }
  }

//--------------------------------------------------------------------------------
//@private members
//--------------------------------------------------------------------------------

};
