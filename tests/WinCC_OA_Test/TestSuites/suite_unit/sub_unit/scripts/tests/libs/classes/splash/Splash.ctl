/**
  @file scripts/tests/libs/classes/splash/Splash.ctl
  @test Unit tests for classes/splash/Splash without process launches.
  @copyright MIT
  @AIgeneratedHelpContent
*/

#uses "classes/oaTest/OaTest"
#uses "classes/SplashVp"
#uses "classes/SplashVpPanel"
#uses "classes/splash/Splash"
#uses "classes/splash/SplashFileWatcherPath"

/**
  @brief Global expected by Splash::getStateFromString; no callbacks enabled.
  @AIgeneratedHelpContent
*/
Splash spSplash;

/**
  @brief Tests Splash state decoding, script parameters and path caching.
  @AIgeneratedHelpContent
*/
class TstSplash : OaTest
{
  //@public members

  /**
    @test Decode commands and command payloads into their Splash states.
    @AIgeneratedHelpContent
  */
  public int testCommandStates()
  {
    dyn_string commands = makeDynString("play", "pause", "resume", "record",
                                        "ready for play", "ready for recording");
    dyn_int states = makeDynInt((int)eSplash::play, (int)eSplash::pause,
                                (int)eSplash::record, (int)eSplash::record, (int)eSplash::play,
                                (int)eSplash::record);

    for (int index = 1; index <= dynlen(commands); index++)
    {
      this.assertEqual((int)Splash::getStateFromString(commands[index]),
                       states[index], commands[index]);
      this.assertEqual((int)Splash::getStateFromString(
                         commands[index] + " panel testcase"),
                       states[index], commands[index] + " with payload");
    }

    return 0;
  }

  /**
    @test Stop, finished, empty and unrecognized commands map to stop.
    @AIgeneratedHelpContent
  */
  public int testStoppedAndUnknownStates()
  {
    dyn_string commands = makeDynString("stop", "stop panel testcase",
                                        "finished", "", "unknown", "PLAY", " record", "not play");

    for (int index = 1; index <= dynlen(commands); index++)
      this.assertEqual((int)Splash::getStateFromString(commands[index]),
                       (int)eSplash::stop, commands[index]);

    return 0;
  }

  /**
    @test Normalize watcher paths to forward slashes and one trailing slash.
    @AIgeneratedHelpContent
  */
  public int testFileWatcherPathNormalization()
  {
    this.assertEqual(
      SplashFileWatcherPath::normalizeDirectory("C:\\work\\splash\\scripts"),
      "C:/work/splash/scripts/", "Normalize Windows directory path");
    this.assertEqual(
      SplashFileWatcherPath::normalizeDirectory("C:/work/splash/scripts/"),
      "C:/work/splash/scripts/", "Keep an existing trailing slash");
    this.assertEqual(SplashFileWatcherPath::normalizeDirectory(""), "",
                     "Preserve an empty path");

    const string root = getPath(DATA_REL_PATH) + "SplashFileWatcherPathTest";
    rmdir(root, TRUE);
    this.assertTrue(mkdir(root), "Create watcher test root");
    this.assertTrue(mkdir(root + "/child"), "Create watcher test child");
    this.assertTrue(mkdir(root + "/child/leaf"), "Create watcher test leaf");

    dyn_string directories =
      SplashFileWatcherPath::collectDirectories(root);

    this.assertEqual(dynlen(directories), 3,
                     "Collect root and nested directories");

    const string unixRoot = makeUnixPath(root) + "/";
    this.assertTrue(dynContains(directories, unixRoot) > 0,
                    "Collect normalized root directory");
    this.assertTrue(dynContains(directories, unixRoot + "child/") > 0,
                    "Collect child directory");
    this.assertTrue(dynContains(directories, unixRoot + "child/leaf/") > 0,
                    "Collect leaf directory");

    rmdir(root, TRUE);
    return 0;
  }

  /**
    @test Constructors and repeated reads preserve the cached script path.
    @AIgeneratedHelpContent
  */
  public int testCachedScriptPath()
  {
    Splash splash;
    string savedPath = splash.sTestScriptPath;
    string cachedPath = getPath(SCRIPTS_REL_PATH);
    splash.sTestScriptPath = cachedPath;
    Splash secondSplash;
    string firstPath = splash.getScriptPath();
    string secondPath = secondSplash.getScriptPath();
    splash.sTestScriptPath = savedPath;

    this.assertEqual(firstPath, cachedPath, "Constructor keeps cached path");
    this.assertEqual(secondPath, cachedPath, "Repeated read is stable");
    return 0;
  }

  /**
    @test Parse only a leading parameter marker on the first script line.
    @AIgeneratedHelpContent
  */
  public int testScriptParameters()
  {
    string fixturePath = getPath(DATA_REL_PATH) + "oaTest_Splash_params.ctl";
    this.assertFalse(isfile(fixturePath), "Do not overwrite an existing file");

    if (isfile(fixturePath))
      return -1;

    Splash splash;
    string savedPath = splash.sTestScriptPath;
    splash.sTestScriptPath = getPath(SCRIPTS_REL_PATH);
    dyn_string contents = makeDynString(
                            "//params:-user root: -lang en_US.utf8\nvoid main() {}\n",
                            "//params:  -flag value  \n",
                            "//params:\n", "//params:-last value",
                            "//ordinary header\n//params:-ignored\n",
                            " //params:-ignored\n", "//Params:-ignored\n", "",
                            "//params:-relative value\n");
    dyn_string expected = makeDynString("-user root: -lang en_US.utf8",
                                        "  -flag value  ", "", "-last value", "", "", "", "",
                                        "-relative value");

    for (int index = 1; index <= dynlen(contents); index++)
    {
      file fixture = fopen(fixturePath, "w");

      if (fixture == 0)
      {
        splash.sTestScriptPath = savedPath;
        this.assertTrue(false, "Cannot create parameter fixture");
        return -1;
      }

      fputs(contents[index], fixture);
      fclose(fixture);
      this.assertEqual(splash.getParamsFromScript(fixturePath),
                       expected[index], "Header variant " + index);
    }

    splash.sTestScriptPath = getPath(DATA_REL_PATH);
    this.assertEqual(splash.getParamsFromScript("oaTest_Splash_params.ctl"),
                     "-relative value", "Resolve relative to cached path");
    splash.sTestScriptPath = savedPath;
    this.assertEqual(remove(fixturePath), 0, "Remove owned fixture");
    return 0;
  }

  /**
    @test Normal mode keeps VP metadata under the reference VP directory.
    @AIgeneratedHelpContent
  */
  public int testVpNormalPath()
  {
    SplashVp::setArtifactMode(FALSE);

    SplashVp vp = SplashVp("unit/normal");
    const string metaPath = vp.getMetaPath();

    this.assertEqual(metaPath,
                     getPath(DATA_REL_PATH, "splash/VPs/unit/normal.json"),
                     "Reference VP path");
    this.assertFalse(strpos(metaPath, "/artifacts/") >= 0,
                     "No artifact directory in normal mode");
    return 0;
  }

  /**
    @test Keep-artifacts mode isolates VP metadata under the run directory.
    @AIgeneratedHelpContent
  */
  public int testVpArtifactPath()
  {
    SplashVp::setArtifactMode(TRUE, "unit-run-51");

    SplashVp vp = SplashVp("unit/artifact");
    const string vpPath = vp.getMetaPath();

    this.assertEqual(vpPath,
                     getPath(DATA_REL_PATH,
                             "splash/artifacts/unit-run-51/vps/unit/artifact.json"),
                     "Artifact VP path");

    SplashVp::setArtifactMode(FALSE);
    return 0;
  }

  /**
    @test Non-CTL paths are ignored without attempting to open them.
    @AIgeneratedHelpContent
  */
  public int testNonScriptPaths()
  {
    Splash splash;
    string savedPath = splash.sTestScriptPath;
    splash.sTestScriptPath = getPath(SCRIPTS_REL_PATH);
    dyn_string paths = makeDynString("", "missing.txt", "missing.CTL",
                                     "missing.ctl.backup");

    for (int index = 1; index <= dynlen(paths); index++)
      this.assertEqual(splash.getParamsFromScript(paths[index]), "",
                       "Ignore non-script path: " + paths[index]);

    splash.sTestScriptPath = savedPath;
    return 0;
  }

  //@protected members

  //@private members
};

void main(...)
{
  va_list list;
  int count = va_start(list);
  TstSplash test;
  test.cla.readArguments(list, count);
  va_end(list);

  test.startAll();
}