/**
  @file scripts/tests/libs/classes/splash/OaGuiTestScreenCapture.ctl
  @test Unit tests for classes/splash/OaGuiTestScreenCapture without a panel.
  @copyright MIT
  @AIgeneratedHelpContent
*/

#uses "classes/oaTest/OaTest"
#uses "classes/splash/OaGuiTestScreenCapture"

/**
  @brief Tests the capture files that are written for failed assertions.
  @AIgeneratedHelpContent
*/
class TstOaGuiTestScreenCapture : OaTest
{
  //@public members

  /**
    @test Without a panel only the JSON file is written and it has no image.
    @AIgeneratedHelpContent
  */
  public int testJsonWithoutPanel()
  {
    OaGuiTestScreenCapture capture = OaGuiTestScreenCapture(captureId + "/json");
    capture.clearCaptures();

    const bool hasImage = capture.takeScreenWithMetadata(
                            "failure-001",
                            makeMapping("kind", "assertEqual", "note", "n1"));
    const string dir = getCaptureDir("json");

    this.assertFalse(capture.hasPanel(), "No panel in a CTRL manager");
    this.assertFalse(hasImage, "No screenshot without a panel");
    this.assertTrue(isfile(dir + "failure-001.json"), "JSON file exists");
    this.assertFalse(isfile(dir + "failure-001.png"), "No image file");

    mapping meta = readMeta(dir + "failure-001.json");
    this.assertEqual(meta["kind"], "assertEqual", "Metadata kind");
    this.assertEqual(meta["note"], "n1", "Metadata note");
    this.assertEqual(meta["image"], "", "Empty image entry");
    return 0;
  }

  /**
    @test A second capture with the same name replaces the first one.
    @AIgeneratedHelpContent
  */
  public int testSameNameIsReplaced()
  {
    OaGuiTestScreenCapture capture = OaGuiTestScreenCapture(
                                       captureId + "/replace");
    capture.clearCaptures();
    capture.takeScreenWithMetadata("failure-001", makeMapping("note", "first"));
    capture.takeScreenWithMetadata("failure-001", makeMapping("note", "second"));

    mapping meta = readMeta(getCaptureDir("replace") + "failure-001.json");
    this.assertEqual(meta["note"], "second", "Latest metadata wins");
    this.assertEqual(getFileNames(getCaptureDir("replace")).count(), 1,
                     "One file only");
    return 0;
  }

  /**
    @test Several captures of one test case are kept side by side.
    @AIgeneratedHelpContent
  */
  public int testSeveralCaptures()
  {
    OaGuiTestScreenCapture capture = OaGuiTestScreenCapture(
                                       captureId + "/several");
    capture.clearCaptures();

    for (int i = 1; i <= 3; i++)
    {
      string name;
      sprintf(name, "failure-%03d", i);
      capture.takeScreenWithMetadata(name, makeMapping("index", i));
    }

    dyn_string files = getFileNames(getCaptureDir("several"), "*.json");
    this.assertEqual(files.count(), 3, "Three JSON files");
    mapping third = readMeta(getCaptureDir("several") + "failure-003.json");
    this.assertEqual(third["index"], 3, "Metadata of the third capture");
    return 0;
  }

  /**
    @test Clearing removes the test case directory and the files of its parent.
    @AIgeneratedHelpContent
  */
  public int testClearCaptures()
  {
    OaGuiTestScreenCapture capture = OaGuiTestScreenCapture(
                                       captureId + "/clear/tc");
    capture.takeScreenWithMetadata("failure-001", makeMapping("note", "x"));

    const string parentDir = getCaptureDir("clear");
    writeFile(parentDir + "stale.json", "{}");
    this.assertTrue(isfile(parentDir + "stale.json"), "Stale file prepared");

    capture.clearCaptures();

    this.assertFalse(isdir(parentDir + "tc/"), "Test case directory removed");
    this.assertFalse(isfile(parentDir + "stale.json"), "Parent file removed");
    return 0;
  }

  /**
    @test Clearing a test case without captures does not fail.
    @AIgeneratedHelpContent
  */
  public int testClearWithoutCaptures()
  {
    OaGuiTestScreenCapture capture = OaGuiTestScreenCapture(
                                       captureId + "/none");
    capture.clearCaptures();
    capture.clearCaptures();
    this.assertFalse(isdir(getCaptureDir("none")), "Nothing was created");
    return 0;
  }

  /**
    @test Opt-in keep-artifacts mode uses an isolated run directory.
    @AIgeneratedHelpContent
  */
  public int testKeepArtifactsPath()
  {
    OaGuiTestScreenCapture::setArtifactMode(TRUE, "unit-run-51");

    OaGuiTestScreenCapture capture = OaGuiTestScreenCapture(
                                       "suite_unit/keepArtifacts");
    capture.clearCaptures();
    capture.takeScreenWithMetadata("failure-001", makeMapping("kind", "fail"));
    capture.writeManifest(makeMapping("vpFiles", makeDynString("dpe.json")));

    const string artifactDir = PROJ_PATH + DATA_REL_PATH +
                               "splash/artifacts/unit-run-51/captures/" +
                               "suite_unit/keepArtifacts/";
    this.assertTrue(isfile(artifactDir + "failure-001.json"),
                    "Artifact JSON exists");
    this.assertTrue(isfile(artifactDir + "manifest.json"),
                    "Artifact manifest exists");

    mapping manifest = readMeta(artifactDir + "manifest.json");
    this.assertEqual(manifest["runId"], "unit-run-51", "Manifest run ID");
    this.assertEqual(manifest["testCaseId"],
                     "suite_unit/keepArtifacts", "Manifest test case");
    this.assertTrue(manifest.contains("vpFiles"), "Manifest VP files");

    OaGuiTestScreenCapture::setArtifactMode(FALSE);
    rmdir(PROJ_PATH + DATA_REL_PATH + "splash/artifacts/unit-run-51/", true);
    return 0;
  }

  /**
    @test Normal mode keeps the existing captures directory.
    @AIgeneratedHelpContent
  */
  public int testKeepArtifactsDisabledByDefault()
  {
    OaGuiTestScreenCapture::setArtifactMode(FALSE);

    OaGuiTestScreenCapture capture = OaGuiTestScreenCapture("normalMode");
    capture.takeScreenWithMetadata("failure-001", makeMapping("kind", "fail"));

    const string normalDir = PROJ_PATH + DATA_REL_PATH +
                             "splash/captures/normalMode/";
    this.assertTrue(isfile(normalDir + "failure-001.json"),
                    "Normal capture directory stays unchanged");

    rmdir(normalDir, true);
    return 0;
  }

  /**
    @test Captures of different test cases do not overwrite each other.
    @AIgeneratedHelpContent
  */
  public int testIsolatedDirectories()
  {
    OaGuiTestScreenCapture first = OaGuiTestScreenCapture(
                                     captureId + "/iso/first");
    OaGuiTestScreenCapture second = OaGuiTestScreenCapture(
                                      captureId + "/iso/second");
    first.takeScreenWithMetadata("failure-001", makeMapping("note", "first"));
    second.takeScreenWithMetadata("failure-001", makeMapping("note", "second"));

    mapping firstMeta = readMeta(getCaptureDir("iso/first") +
                                 "failure-001.json");
    mapping secondMeta = readMeta(getCaptureDir("iso/second") +
                                  "failure-001.json");
    this.assertEqual(firstMeta["note"], "first", "First file kept");
    this.assertEqual(secondMeta["note"], "second", "Second file kept");
    return 0;
  }

  /**
    @brief Removes the capture files created by this script.
    @return Result of OaTest::tearDown().
    @AIgeneratedHelpContent
  */
  public int tearDown()
  {
    OaGuiTestScreenCapture::setArtifactMode(FALSE);
    rmdir(PROJ_PATH + DATA_REL_PATH + "splash/captures/splashUnit/", true);
    rmdir(PROJ_PATH + DATA_REL_PATH + "splash/artifacts/", true);
    return OaTest::tearDown();
  }

  //@protected members

  //@private members

  /** Capture directory below data/splash/captures used by this script. */
  private string captureId = "splashUnit/oaGuiTestScreenCapture";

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

  private void writeFile(const string &path, const string &content)
  {
    file f = fopen(path, "w");
    fputs(content, f);
    fclose(f);
  }
};

void main(...)
{
  va_list list;
  int count = va_start(list);
  TstOaGuiTestScreenCapture test;
  test.cla.readArguments(list, count);
  va_end(list);

  test.startAll();
}
