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
    @brief Returns the number of captures since useCaptureDir().
    @return Failure counter.
    @AIgeneratedHelpContent
  */
  public int getFailureCount()
  {
    return failureCount;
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
