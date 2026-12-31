/**
  @file scripts/tests/libs/classes/splash/OaGuiTest.ctl
  @test Unit tests for the failure capture of OaGuiTest without a panel.
  @copyright MIT
  @AIgeneratedHelpContent
*/

#uses "classes/oaTest/OaTest"
#uses "classes/splash/OaGuiTest"

/**
  @brief OaGuiTest that exposes the capture functions without a running panel.
  @AIgeneratedHelpContent
*/
class OaGuiTestProbe : OaGuiTest
{
  //@public members

  /**
    @brief Does nothing; the probe is never played.
    @return 0.
    @AIgeneratedHelpContent
  */
  public int play()
  {
    return 0;
  }

  /**
    @brief Selects the capture directory and resets the failure counter.
    @param captureDir Directory below data/splash/captures.
    @AIgeneratedHelpContent
  */
  public void useCaptureDir(const string &captureDir)
  {
    capture = OaGuiTestScreenCapture(captureDir);
    capture.clearCaptures();
    failureCount = 0;
  }

  /**
    @brief Calls the protected captureFailure().
    @param kind Assertion function name.
    @param note Assertion note.
    @param extra Additional metadata.
    @param name Optional file name without extension.
    @AIgeneratedHelpContent
  */
  public void doCapture(const string &kind, const string &note,
                        const mapping &extra, const string name = "")
  {
    captureFailure(kind, note, extra, name);
  }

  /**
    @brief Calls the optional shape capture hook without a UI panel.
    @param shapeName Shape under validation.
    @param note Validation note.
    @param result Validation result.
    @param extra Additional validation metadata.
    @AIgeneratedHelpContent
  */
  public void doCaptureShapeValidation(const string &shapeName,
                                       const string &note,
                                       const string &result,
                                       const mapping &extra)
  {
    captureShapeValidation(shapeName, note, result, extra);
  }

  /**
    @brief Calls the optional panel capture hook without a UI panel.
    @param vpId Panel VP identifier.
    @param note Validation note.
    @AIgeneratedHelpContent
  */
  public void doCapturePanelValidation(const string &vpId, const string &note)
  {
    capturePanelValidation(vpId, 0, note);
  }

  /**
    @brief Returns the number of captures since useCaptureDir().
    @return Failure counter.
    @AIgeneratedHelpContent
  */
  public int getFailureCount()
  {
    return failureCount;
  }

  /**
    @brief Returns the number of shape validation captures in this probe.
    @return Number of shape validation capture attempts.
    @AIgeneratedHelpContent
  */
  public int getShapeValidationCaptureCount()
  {
    return shapeValidationCaptureCount;
  }

  /**
    @brief Returns the number of panel validation captures in this probe.
    @return Number of panel validation capture attempts.
    @AIgeneratedHelpContent
  */
  public int getPanelValidationCaptureCount()
  {
    return panelValidationCaptureCount;
  }

  /**
    @brief Calls the protected valueToText().
    @param value Any value.
    @return JSON text of the value.
    @AIgeneratedHelpContent
  */
  public string doValueToText(const anytype &value)
  {
    return valueToText(value);
  }

  /**
    @brief Calls the protected getReportedTestCaseId().
    @param testCaseId Name of the test function.
    @return Reported test case ID.
    @AIgeneratedHelpContent
  */
  public string doReportedId(const string &testCaseId)
  {
    return getReportedTestCaseId(testCaseId);
  }

  //@protected members

  //@private members
};

/**
  @brief Tests the failure capture and the helper functions of OaGuiTest.
  @AIgeneratedHelpContent
*/
class TstOaGuiTest : OaTest
{
  //@public members

  /**
    @test The reported test case ID starts with the class name.
    @AIgeneratedHelpContent
  */
  public int testReportedTestCaseId()
  {
    OaGuiTestProbe probe;
    this.assertEqual(probe.doReportedId("play"), "OaGuiTestProbe::play",
                     "Class name and function name");
    return 0;
  }

  /**
    @test Values are written as JSON text for the failure metadata.
    @AIgeneratedHelpContent
  */
  public int testValueToText()
  {
    OaGuiTestProbe probe;
    this.assertEqual(probe.doValueToText("a"), "[\"a\"]", "String");
    this.assertEqual(probe.doValueToText(5), "[5]", "Integer");
    this.assertEqual(probe.doValueToText(TRUE), "[true]", "Bool");
    this.assertEqual(probe.doValueToText(makeDynInt(1, 2)), "[1,2]",
                     "Array");
    return 0;
  }

  /**
    @test A failure writes a numbered JSON file with the standard metadata.
    @AIgeneratedHelpContent
  */
  public int testCaptureFailureWritesMetadata()
  {
    OaGuiTestProbe probe;
    probe.useCaptureDir(captureId + "/meta");
    probe.doCapture("assertEqual", "the note",
                    makeMapping("current", "1", "expected", "2"));

    const string jsonFile = getCaptureDir("meta") + "failure-001.json";
    this.assertTrue(isfile(jsonFile), "failure-001.json exists");

    if (!isfile(jsonFile))
      return -1;

    mapping meta = readMeta(jsonFile);
    this.assertEqual(meta["kind"], "assertEqual", "kind");
    this.assertEqual(meta["note"], "the note", "note");
    this.assertEqual(meta["current"], "1", "extra: current");
    this.assertEqual(meta["expected"], "2", "extra: expected");
    this.assertTrue(meta.contains("time"), "time");
    this.assertTrue(meta.contains("language"), "language");
    this.assertEqual((int)meta["winccoaVersion"], (int)VERSION_NUMERIC,
                     "version");
    this.assertEqual(meta["panel"], "", "No panel in a CTRL manager");
    this.assertTrue(meta.contains("testCaseId"), "testCaseId");
    this.assertTrue(meta.contains("script"), "script");
    return 0;
  }

  /**
    @test Every failure increments the counter and gets the next file name.
    @AIgeneratedHelpContent
  */
  public int testFailuresAreNumbered()
  {
    OaGuiTestProbe probe;
    probe.useCaptureDir(captureId + "/numbered");
    probe.doCapture("assertTrue", "one", makeMapping());
    probe.doCapture("assertTrue", "two", makeMapping());

    this.assertEqual(probe.getFailureCount(), 2, "Failure counter");
    this.assertTrue(isfile(getCaptureDir("numbered") + "failure-001.json"),
                    "failure-001.json");
    this.assertTrue(isfile(getCaptureDir("numbered") + "failure-002.json"),
                    "failure-002.json");
    return 0;
  }

  /**
    @test Panel validation mode writes one numbered capture per panel VP step.
    @AIgeneratedHelpContent
  */
  public int testPanelValidationCapturesIncludeStepMetadata()
  {
    const bool previousSetting = OaGuiTest::capturePanelValidationScreenshots;
    OaGuiTest::capturePanelValidationScreenshots = TRUE;

    OaGuiTestProbe probe;
    probe.useCaptureDir(captureId + "/panel-validation-enabled");
    probe.doCapturePanelValidation("login", "login state");
    probe.doCapturePanelValidation("submit", "submit state");

    const string firstPath = getCaptureDir("panel-validation-enabled") +
                             "panel-validation-001.json";
    const string secondPath = getCaptureDir("panel-validation-enabled") +
                              "panel-validation-002.json";
    this.assertTrue(isfile(firstPath), "First validation metadata exists");
    this.assertTrue(isfile(secondPath), "Second validation metadata exists");

    if (isfile(firstPath) && isfile(secondPath))
    {
      mapping first = readMeta(firstPath);
      mapping second = readMeta(secondPath);
      this.assertEqual(first["validationStep"], 1, "First step index");
      this.assertEqual(second["validationStep"], 2, "Second step index");
      this.assertEqual(first["kind"], "assertPanelVP", "Panel validation");
      this.assertEqual(first["vp"], "login", "VP metadata");
      this.assertEqual(second["vp"], "submit", "Second VP metadata");
      this.assertEqual(first["phase"], "beforeValidation", "Capture timing");
      this.assertTrue(first.contains("testCaseId"), "Test case identity");
    }

    this.assertEqual(probe.getPanelValidationCaptureCount(), 2,
                     "Two panel captures attempted");
    this.assertEqual(probe.getShapeValidationCaptureCount(), 0,
                     "Panel mode does not capture individual shapes");
    OaGuiTest::capturePanelValidationScreenshots = previousSetting;
    return 0;
  }

  /**
    @test Per-shape captures require their separate opt-in mode.
    @AIgeneratedHelpContent
  */
  public int testShapeValidationCaptureRequiresSeparateMode()
  {
    const bool previousPanelSetting =
      OaGuiTest::capturePanelValidationScreenshots;
    const bool previousShapeSetting =
      OaGuiTest::captureShapeValidationScreenshots;
    OaGuiTest::capturePanelValidationScreenshots = FALSE;
    OaGuiTest::captureShapeValidationScreenshots = TRUE;

    OaGuiTestProbe probe;
    probe.useCaptureDir(captureId + "/shape-validation-enabled");
    probe.doCaptureShapeValidation("login.user", "user entered", "passed",
                                   makeMapping("vp", "login"));

    const string shapePath = getCaptureDir("shape-validation-enabled") +
                             "shape-validation-001.json";
    this.assertTrue(isfile(shapePath), "Shape capture file exists");
    this.assertEqual(probe.getShapeValidationCaptureCount(), 1,
                     "One shape capture attempted");
    OaGuiTest::capturePanelValidationScreenshots = previousPanelSetting;
    OaGuiTest::captureShapeValidationScreenshots = previousShapeSetting;
    return 0;
  }

  /**
    @test Disabled panel and shape capture modes create no capture files.
    @AIgeneratedHelpContent
  */
  public int testValidationCapturesCanBeDisabled()
  {
    const bool previousPanelSetting =
      OaGuiTest::capturePanelValidationScreenshots;
    const bool previousShapeSetting =
      OaGuiTest::captureShapeValidationScreenshots;
    OaGuiTest::capturePanelValidationScreenshots = FALSE;
    OaGuiTest::captureShapeValidationScreenshots = FALSE;

    OaGuiTestProbe probe;
    probe.useCaptureDir(captureId + "/validation-disabled");
    probe.doCapturePanelValidation("login", "login state");
    probe.doCaptureShapeValidation("login.user", "user entered", "passed",
                                   makeMapping());

    this.assertEqual(probe.getPanelValidationCaptureCount(), 0,
                     "Disabled panel captures are not attempted");
    this.assertEqual(probe.getShapeValidationCaptureCount(), 0,
                     "Disabled shape captures are not attempted");
    this.assertFalse(isfile(getCaptureDir("validation-disabled") +
                            "panel-validation-001.json"),
                     "No panel validation capture file created");
    this.assertFalse(isfile(getCaptureDir("validation-disabled") +
                            "shape-validation-001.json"),
                     "No shape validation capture file created");
    OaGuiTest::capturePanelValidationScreenshots = previousPanelSetting;
    OaGuiTest::captureShapeValidationScreenshots = previousShapeSetting;
    return 0;
  }

  /**
    @test A given name replaces the numbered file name.
    @AIgeneratedHelpContent
  */
  public int testCaptureWithName()
  {
    OaGuiTestProbe probe;
    probe.useCaptureDir(captureId + "/named");
    probe.doCapture("assertVP", "vp", makeMapping(), "vp-main");

    this.assertTrue(isfile(getCaptureDir("named") + "vp-main.json"),
                    "Named file exists");
    this.assertFalse(isfile(getCaptureDir("named") + "failure-001.json"),
                     "No numbered file");
    return 0;
  }

  /**
    @brief Removes the capture files created by this script.
    @return Result of OaTest::tearDown().
    @AIgeneratedHelpContent
  */
  public int tearDown()
  {
    rmdir(PROJ_PATH + DATA_REL_PATH + "splash/captures/splashUnit/", true);
    return OaTest::tearDown();
  }

  //@protected members

  //@private members

  private string captureId = "splashUnit/oaGuiTest";

  private string getCaptureDir(const string &subDir)
  {
    return PROJ_PATH + DATA_REL_PATH + "splash/captures/" + captureId + "/" +
           subDir + "/";
  }

  private mapping readMeta(const string &path)
  {
    string content;
    fileToString(path, content);
    return jsonDecode(content);
  }
};

void main(...)
{
  va_list list;
  int count = va_start(list);
  TstOaGuiTest test;
  test.cla.readArguments(list, count);
  va_end(list);

  test.startAll();
}
