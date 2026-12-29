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
#uses "classes/splash/SplashRecordedInputFilter"
#uses "classes/splash/SplashGuidedMacroRecorder"
#uses "classes/splash/SplashTeachMode"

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
    @test Require an explicit affirmative choice and distinguish session consent.
    @AIgeneratedHelpContent
  */
  public int testRecordingConsentChoices()
  {
    dyn_float noChoice = makeDynFloat(0);
    dyn_float agreeChoice = makeDynFloat(1);
    dyn_float closedChoice;

    this.assertFalse(SplashGuidedMacroRecorder::isAcceptedChoice(noChoice),
                     "No rejects recording");
    this.assertFalse(SplashGuidedMacroRecorder::isAcceptedChoice(closedChoice),
                     "Closing the prompt rejects recording");
    this.assertTrue(SplashGuidedMacroRecorder::isAcceptedChoice(agreeChoice),
                    "Agree accepts this session");
    this.assertFalse(SplashGuidedMacroRecorder::isConsentAllowed(FALSE, FALSE),
                     "No consent blocks recording");
    this.assertTrue(SplashGuidedMacroRecorder::isConsentAllowed(TRUE, FALSE),
                    "Session consent permits recording");
    this.assertTrue(SplashGuidedMacroRecorder::isConsentAllowed(FALSE, TRUE),
                    "Remembered consent permits recording");
    return 0;
  }

  /**
    @test Persist, recognize, version-check and revoke forever consent.
    @AIgeneratedHelpContent
  */
  public int testForeverConsentStorage()
  {
    const string groupKey = "SplashRecordingConsentUnitTest";
    SplashGuidedMacroRecorder::setConsentStored(groupKey, FALSE);
    this.assertFalse(SplashGuidedMacroRecorder::hasConsentStored(groupKey),
                     "No stored consent initially");
    this.assertTrue(SplashGuidedMacroRecorder::setConsentStored(groupKey, TRUE),
                    "Persist forever consent");
    this.assertTrue(SplashGuidedMacroRecorder::hasConsentStored(groupKey),
                    "Remembered consent is recognized");
    this.assertFalse(SplashGuidedMacroRecorder::isCurrentConsentVersion("0"),
                     "Stale consent policy requires renewed consent");
    this.assertTrue(SplashGuidedMacroRecorder::setConsentStored(groupKey, FALSE),
                    "Revoke forever consent");
    this.assertFalse(SplashGuidedMacroRecorder::hasConsentStored(groupKey),
                     "Revoked consent is no longer stored");
    return 0;
  }

  /**
    @test Resolve legacy and independent VP/macro teach settings.
    @AIgeneratedHelpContent
  */
  public int testIndependentTeachModes()
  {
    this.assertFalse(SplashTeachMode::vpUpdatesEnabled(FALSE, FALSE),
                     "VP updates off by default");
    this.assertTrue(SplashTeachMode::vpUpdatesEnabled(FALSE, TRUE),
                    "VP-only teach mode");
    this.assertTrue(SplashTeachMode::vpUpdatesEnabled(TRUE, FALSE),
                    "Legacy mode enables VP updates");

    this.assertFalse(SplashTeachMode::inputMacroTeachEnabled(FALSE, FALSE),
                     "Macro replacement off by default");
    this.assertTrue(SplashTeachMode::inputMacroTeachEnabled(FALSE, TRUE),
                    "Macro-only teach mode");
    this.assertTrue(SplashTeachMode::inputMacroTeachEnabled(TRUE, FALSE),
                    "Legacy mode enables macro teaching");

    this.assertEqual(SplashTeachMode::debugParameters(FALSE, FALSE, FALSE),
                     "", "No teach flags by default");
    this.assertEqual(SplashTeachMode::debugParameters(FALSE, TRUE, FALSE),
                     " -dbg splash.teachVpReferences", "VP-only flag");
    this.assertEqual(SplashTeachMode::debugParameters(FALSE, FALSE, TRUE),
                     " -dbg splash.teachInputMacros", "Macro-only flag");
    this.assertEqual(SplashTeachMode::debugParameters(FALSE, TRUE, TRUE),
                     " -dbg splash.teachVpReferences" +
                     " -dbg splash.teachInputMacros", "Both new flags");
    this.assertEqual(SplashTeachMode::debugParameters(TRUE, TRUE, TRUE),
                     " -dbg splash.teachMode", "Legacy combined flag");
    return 0;
  }

  /**
    @test Coalesce consecutive unpressed moves and preserve the final position.
    @AIgeneratedHelpContent
  */
  public int testMouseMoveFilterKeepsFinalMoveBeforeClick()
  {
    const string recorded =
      "void play()\n{\n" +
      "  player.mouseEvent(10, 10, 0, 0);\n" +
      "  player.mouseEvent(20, 20, 0, 0);\n" +
      "  player.mouseEvent(30, 30, 0, 0);\n" +
      "  player.mouseEvent(30, 30, MOUSE_LEFT, 0);\n" +
      "  player.mouseEvent(30, 30, 0, 0);\n" +
      "}\n";
    const string expected =
      "void play()\n{\n" +
      "  player.mouseEvent(30, 30, 0, 0);\n" +
      "  player.mouseEvent(30, 30, MOUSE_LEFT, 0);\n" +
      "  player.mouseEvent(30, 30, 0, 0);\n" +
      "}\n";

    this.assertEqual(SplashRecordedInputFilter::filterMouseMoves(recorded),
                     expected, "Keep the last move before the click");
    return 0;
  }

  /**
    @test Preserve drag paths and event timing boundaries.
    @AIgeneratedHelpContent
  */
  public int testMouseMoveFilterPreservesDragAndActionBoundaries()
  {
    const string recorded =
      "player.mouseEvent(10, 10, 0, 0);\n" +
      "player.mouseEvent(20, 20, 0, 0);\n" +
      "player.sleep(40);\n" +
      "player.keyClick(\"x\", 0, 0);\n" +
      "player.mouseEvent(30, 30, MOUSE_LEFT, 0);\n" +
      "player.mouseEvent(40, 40, MOUSE_LEFT, 0);\n" +
      "player.mouseEvent(50, 50, MOUSE_LEFT, 0);\n" +
      "player.mouseEvent(50, 50, 0, 0);\n" +
      "player.assertAttributes(\"input\", expected);\n";
    const string expected =
      "player.mouseEvent(20, 20, 0, 0);\n" +
      "player.sleep(40);\n" +
      "player.keyClick(\"x\", 0, 0);\n" +
      "player.mouseEvent(30, 30, MOUSE_LEFT, 0);\n" +
      "player.mouseEvent(40, 40, MOUSE_LEFT, 0);\n" +
      "player.mouseEvent(50, 50, MOUSE_LEFT, 0);\n" +
      "player.mouseEvent(50, 50, 0, 0);\n" +
      "player.assertAttributes(\"input\", expected);\n";

    this.assertEqual(SplashRecordedInputFilter::filterMouseMoves(recorded),
                     expected, "Keep timing, clicks, drag path and assertion");
    return 0;
  }

  /**
    @test Raw mode preserves every move for hover-dependent pointer paths.
    @AIgeneratedHelpContent
  */
  public int testMouseMoveFilterRawModePreservesHoverPath()
  {
    const string recorded =
      "player.mouseEvent(10, 10, 0, 0);\n" +
      "player.mouseEvent(20, 20, 0, 0);\n" +
      "player.mouseEvent(30, 30, 0, 0);\n";

    this.assertEqual(
      SplashRecordedInputFilter::filterMouseMoves(recorded, TRUE), recorded,
      "Raw mode preserves the complete hover path");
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
    @test Parse function keys and modifier combinations for VP checkpoints.
    @AIgeneratedHelpContent
  */
  public int testVerificationPointHotKeyParsing()
  {
    int keyCode, modifiers;

    this.assertTrue(Splash::parseHotKey("F12", keyCode, modifiers),
                    "Parse F12");
    this.assertEqual(keyCode, 16777275, "F12 Qt key code");
    this.assertEqual(modifiers, 0, "F12 has no modifiers");

    this.assertTrue(Splash::parseHotKey("Ctrl+F12", keyCode, modifiers),
                    "Parse Ctrl+F12");
    this.assertEqual(keyCode, 16777275, "Ctrl+F12 Qt key code");
    this.assertEqual(modifiers, 67108864, "Ctrl modifier mask");
    this.assertFalse(Splash::parseHotKey("Ctrl+", keyCode, modifiers),
                     "Reject a missing key");
    return 0;
  }

  /**
    @test Replace exact hotkey lines with named panel verification points.
    @AIgeneratedHelpContent
  */
  public int testVerificationPointHotKeyReplacement()
  {
    int keyCode, modifiers, count;
    Splash::parseHotKey("F12", keyCode, modifiers);

    const string recorded = "void play()\n{\n" +
                            "  player.keyClick(\"\", KEY_F12, 0);\n" +
                            "  player.keyClick(\"\", KEY_F12, KEY_CONTROL);\n" +
                            "  player.keyClick(\"\", KEY_F11, 0);\n" +
                            "}\n";
    const string generated = Splash::replaceHotKeyLines(
                               recorded, "F12", keyCode, modifiers,
                               "$testPath_vp$n", "vision_dpe_monitor_tc1",
                               "tc1", count);

    this.assertEqual(count, 1, "Replace only the exact hotkey");
    this.assertTrue(generated.contains(
                      "assertCurrentPanelVP(\"vision_dpe_monitor_tc1_vp1\""),
                    "Generate a VP call with the default pattern");
    this.assertTrue(generated.contains(
                      "player.keyClick(\"\", KEY_F12, KEY_CONTROL);"),
                    "Keep a key press with different modifiers");
    this.assertTrue(generated.contains("player.keyClick(\"\", KEY_F11, 0);"),
                    "Keep a different key press");
    this.assertEqual(Splash::makeVpName("$testPath_$testName_vp$n",
                                        "vision/dpe monitor", "tc 1", 2),
                     "vision_dpe_monitor_tc_1_vp2",
                     "Normalize generated VP names");
    return 0;
  }

  /**
    @test Ignore selected shape attributes in a panel VP mapping.
  */
  public int testVpIgnoredAttributes()
  {
    mapping attributes = makeMapping("text", 2, "visible", true);
    mapping ignored = makeMapping("PANEL_REF1.as_lineCount",
                                  makeDynString("text"));

    mapping filtered = SplashVp::applyIgnoredAttributes(
                         attributes, "PANEL_REF1.as_lineCount", ignored);

    this.assertFalse(filtered.contains("text"), "Remove excluded text attribute");
    this.assertTrue(filtered.contains("visible"), "Keep other attributes");
    this.assertTrue(attributes.contains("text"), "Do not mutate input mapping");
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