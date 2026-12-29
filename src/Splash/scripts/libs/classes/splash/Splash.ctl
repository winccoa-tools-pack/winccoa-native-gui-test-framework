/**
  @copyright Copyright 2026 winccoa-tools-pack
  SPDX-License-Identifier: MIT
*/

// $License: NOLICENSE
//--------------------------------------------------------------------------------
/**
  @file $relPath
  @copyright $copyright
  @author atw121x7
*/

//--------------------------------------------------------------------------------
// Libraries used (#uses)
#uses "ascii"
#uses "CtrlPv2Admin"
#uses "classes/splash/ErrorHdl/OaLogger"
#uses "classes/splash/SplashRecordedInputFilter"
#uses "classes/splash/SplashTeachMode"


//--------------------------------------------------------------------------------
// Variables and Constants
/**
  @brief Splash runtime mode used for record/playback coordination.
*/
enum eSplash
{
  stop,
  record,
  play,
  pause
};


//--------------------------------------------------------------------------------
/**
  @brief Controls recording and playback orchestration for Splash test scripts.
  @details Optional settings are read from the config file section
           [winccoa-tools-pack-splash]:
           - verificationPointHotKey: key or key combination (e.g. F12, Ctrl+F12).
             Every place where this key was pressed during recording is replaced
             in the generated test script by a panel verification point.
           - verificationPointNamePattern: pattern of the VP identifiers, supports
             $testPath, $testName and $n (default: $testPath_vp$n).
           - preProcessCommand: program from a bin/ directory of the project or its
             subprojects, started before the script is saved. The only argument is
             the absolute path of a temporary .ctl file, which may be modified.
           - postProcessCommand: program started after the script was saved and
             formatted. The only argument is the absolute path of the test script.
  @AIgeneratedHelpContent
*/
class Splash
{
//--------------------------------------------------------------------------------
//@public members
//--------------------------------------------------------------------------------
  /** Root directory where generated Splash scripts are stored. */
  public static string sTestScriptPath; // = getPath(SCRIPTS_REL_PATH, "tests/splash"); will be set in constuctor to have option of creating folder

  /**
    @brief Enables the legacy combined VP and macro teach mode.
    @details Prefer teachVpReferences or teachInputMacros to enable only one
             capability. This property keeps the old combined behavior.
  */
  public bool teachMode = false;

  /** Enables creating or updating VP reference files during playback. */
  public bool teachVpReferences = false;

  /** Enables replacing an already loaded recorded macro. */
  public bool teachInputMacros = false;

  /**
    @brief Initializes Splash datapoints when missing.
    @return 0 on success.
  */
  public static int initInterface()
  {
    if (!dpExists("_Splash") ||
        !dpExists("_Splash.currentPanel") ||
        !dpExists("_Splash.currentTestScript"))
      asciiImport("Splash.dpl");
  }

  //------------------------------------------------------------------------------
  /** The Default Constructor.
    @param bPlayback Enables playback command handling.
    @param bRecord Enables recording command handling.
  */
  public Splash(bool bPlayback = FALSE, bool bRecord = FALSE)
  {
    getScriptPath();

    if (bPlayback || bRecord) // not used on panel command buttons to controll recording or playback
    {
      dpConnectUserData(this, this.reactOnCommands, bPlayback ? eSplash::play : eSplash::record, true, "_Splash.command", "_Splash.response");
    }
  }

  /**
    @brief Returns and creates the Splash script directory if needed.
    @return Absolute script directory path.
  */
  public synchronized string getScriptPath()
  {
    if (sTestScriptPath == "")
    {
      if (getPath(SCRIPTS_REL_PATH, "tests/splash", -1, 1) == "") //folder does not exist in our project
      {
        //create
        if (getPath(SCRIPTS_REL_PATH, "tests", -1, 1) == "")
          mkdir(getPath(SCRIPTS_REL_PATH) + "tests");

        mkdir(getPath(SCRIPTS_REL_PATH) + "tests/splash");
      }

      sTestScriptPath = getPath(SCRIPTS_REL_PATH, "tests/splash");
    }

    return sTestScriptPath;
  }

  /**
    @brief Handles incoming Splash commands for play and record workflows.
    @param splashMode Current command mode.
    @param sDP Triggering datapoint.
    @param sCommand Received command payload.
    @param sDP2 Response datapoint.
    @param sResponse Response payload.
  */
  void reactOnCommands(eSplash splashMode, string sDP, string sCommand, string sDP2, string sResponse)
  {
    if (splashMode == eSplash::play)
    {
      if (isAnswer())
      {
        delay(1); //wait after manager start
        setCommandOnDP(sCmdReadyPlay);
      }
    }
    else if (isAnswer())
    {
      logger.info(tr("Splash recording handshake response received"));
      delay(0, 300);
      setCommandOnDP(sCmdReadyRec);
    }
    else
    {
      logger.info(tr("Received Splash command: $1").subst(sCommand));

      if (patternMatch(sCmdRec + "*", sCommand) && !inputRecorderIsRecording())
        onRecordCmd();
      else if (patternMatch(sCmdPause + "*", sCommand))
        onPauseCmd();
      else if (patternMatch(sCmdResume + "*", sCommand))
        onResumeCmd();
      else if (patternMatch(sCmdStop + "*", sCommand))
        onStopCmd(sCommand);
    }
  }

  /**
    @brief Starts recording mode and launches UI process.
    @param sTestCase Test case identifier.
    @param sPanelFile Panel to record.
    @param sParams Additional startup parameters.
  */
  public void record(string sTestCase, string sPanelFile, string sParams = "")
  {
    splashState = eSplash::play;

    this.sTestCase = sTestCase;
    this.sPanel = sPanelFile;


    string sScriptFile = getPath(SCRIPTS_REL_PATH, "splash/splashRecord.ctl");
    string sUi = getComponentName(UI_COMPONENT);
    sUi += _WIN32 ? ".exe" : "";
    string sCmd = getPath(BIN_REL_PATH, sUi);

    logger.info(tr("Starting Splash recorder UI for $1").subst(sPanelFile));

    dyn_string dsParams = makeDynString("-s", sScriptFile, "-p", sPanelFile, "-PROJ", PROJ);
    dynAppend(dsParams, strsplit(sParams, " "));

    mapping options = makeMapping("program", sCmd,  "arguments", dsParams, "timeout", -1);

    system(options);

    logger.info(tr("Splash recorder UI launch call completed"));

    //toDo wait for started UI
    dyn_anytype daRet;
    bool bExp;

    dpWaitForValue(makeDynString("_Splash.command:_original.._value"), makeDynAnytype(sCmdReadyRec), makeDynString(), daRet, 60, bExp);

    if (!bExp)
    {
      setCommandOnDP(sCmdRec + " " + sPanelFile + " " + sTestCase + " " + sParams);
      logger.info(tr("Splash recording command submitted for $1")
                  .subst(sTestCase));
    }
  }

  /**
    @brief Stops recording and optionally writes script to panel/testcase path.
    @param sTestCase Test case identifier.
    @param sPanel Panel file name.
    @param sParams Additional command parameters.
  */
  public void stop(string sTestCase, string sPanel, string sParams)
  {
    string sCommand = sCmdStop;

    if (sPanel != "")
    {
      strreplace(sPanel, ".pnl", "");
      sCommand += " " + sPanel + " " + sTestCase + " " + sParams;

    }
    else if (sTestCase != "") //splash_test_panel_1_tc#1111.ctl
    {
      sCommand += " " + sTestCase;
    }

    setCommandOnDP(sCommand);

//     splashState = eSplash::stop;
  }
//splash_test_panel_1_tc#1111.ctl", "splash_test_panel_1.pnl", "");

  //start UI and playTestCase
  /**
    @brief Starts playback by launching the UI manager.
    @param sTestCase Test case script.
    @param sPanelFile Panel file to open.
    @param startParams Optional playback parameters.
  */
  public void play(string sTestCase, string sPanelFile, string startParams = "")
  {
    startManager(sTestCase, sPanelFile, startParams);
    // playTestCase(sTestCase, sPanelFile);
  }

//   //wait for UI to be ready to perform the test and start test
//   public playTestCase(string sTestCase, string sPanelFile)
//   {
//     //toDo wait for started UI
//     dyn_anytype daRet;
//     bool bExp;
//     dpWaitForValue(makeDynString("_Splash.command:_original.._value"), makeDynAnytype(sCmdReadyPlay), makeDynString(), daRet, 60, bExp);

//     if (!bExp)
//     {
//       dpSet("_Splash.command", sCmdPlay + " " + sPanelFile + " " + sTestCase,
//             "_Splash.response", "");
//     }
//   }

  //start playback ui, test script will give inform us wit sCmdReadyPlay and will wait for our command sCmdPlay
  /**
    @brief Starts UI process for playback execution.
    @param sTestCase Test case script.
    @param sPanelFile Panel file to open.
    @param startParams Optional startup parameters.
  */
  public void startManager(string sTestCase, string sPanelFile, string startParams = "")
  {
    splashState = eSplash::play;

    string sScriptFile = getScriptPath();

    if (!patternMatch("*/", getScriptPath()) && !patternMatch("/*", sPanelFile))
      sScriptFile += "/";

    sScriptFile += sPanelFile;

    strreplace(sScriptFile, ".pnl", "");
    sScriptFile += "/" + sTestCase;

    if (!patternMatch("*.ctl", sTestCase))
      sScriptFile += ".ctl";

    //start parameters from first row of lib
    if (startParams == "")
      startParams = getParamsFromScript(sScriptFile);

    startParams += SplashTeachMode::debugParameters(
                     teachMode, teachVpReferences, teachInputMacros);

    dyn_string dsParams = makeDynString("-s", sScriptFile, "-p", sPanelFile, "-PROJ", PROJ);
    dynAppend(dsParams, strsplit(startParams, " "));

    //start UI process
    string sUi = getComponentName(UI_COMPONENT);
    sUi += _WIN32 ? ".exe" : "";
    string sCmd = getPath(BIN_REL_PATH, sUi);
    mapping options = makeMapping("program", sCmd,  "arguments", dsParams/*,  "timeout", -1*/);
    logger.info(tr("Starting Splash playback UI for $1 on $2")
                .subst(sTestCase, sPanelFile));
    system(options);
  }

  /**
    @brief Writes a command to Splash command/response datapoints.
    @param sCommand Command payload.
  */
  private static void setCommandOnDP(string sCommand)
  {
    // wait, because for possible exit command
    dpSetWait("_Splash.command", sCommand,
              "_Splash.response", "");
  }

  /**
    @brief Checks whether a generated test path stays below scripts/tests.
    @param path Project-relative test script path.
    @return true when the path is a safe relative .ctl path.
  */
  private static bool isSafeTestScriptPath(const string &path)
  {
    if (!path.startsWith("tests/") || !path.endsWith(".ctl") ||
        path.contains("\\") || path.contains(":") || path.contains(".."))
      return false;

    dyn_string parts = strsplit(path, "/");

    for (int i = 1; i <= dynlen(parts); i++)
    {
      if (parts[i] == "" || parts[i] == ".")
        return false;
    }

    return dynlen(parts) >= 3;
  }

  /**
    @brief Reads current command payload from Splash datapoint.
    @return Current Splash command string.
  */
  private static string getCommandFromDP()
  {
    string sCommand;
    dpGet("_Splash.command", sCommand);

    return sCommand;
  }

  /**
    @brief Converts active record command to stop when panel is closing.
  */
  public static void onClose()
  {
    string sCommand = getCommandFromDP();

    if (patternMatch(sCmdRec + "*", sCommand)) //still recording
    {
      strreplace(sCommand, sCmdRec, sCmdStop);
      logger.info(tr("Stopping Splash recording because its panel is closing"));
      setCommandOnDP(sCommand);
    }
  }

  /**
    @brief Converts textual Splash command to enum state.
    @param sCommand Command payload string.
    @return Matching splash state.
  */
  public static eSplash getStateFromString(const string &sCommand)
  {
    eSplash splashState = eSplash::stop;;

//     if (patternMatch(spSplash.sCmdFinished + "*", sCommand))
//       splashState = eSplash::stop;
    if (patternMatch(spSplash.sCmdPlay + "*", sCommand))
      splashState = eSplash::play;
    else if (patternMatch(spSplash.sCmdPause + "*", sCommand))
      splashState = eSplash::pause;
    else if (patternMatch(spSplash.sCmdResume + "*", sCommand))
      splashState = eSplash::record;
    else if (patternMatch(spSplash.sCmdRec + "*", sCommand))
      splashState = eSplash::record;
//     else if (patternMatch(spSplash.sCmdStop + "*", sCommand))
//       splashState = eSplash::stop;
    else if (patternMatch(spSplash.sCmdReadyPlay + "*", sCommand))
      splashState = eSplash::play;
    else if (patternMatch(spSplash.sCmdReadyRec + "*", sCommand))
      splashState = eSplash::record;


    return splashState;
  }


  /**
    @brief Reads optional parameter line from a test script header.
    @param sScriptFile Script file path.
    @return Extracted parameter string or empty string.
  */
  public string getParamsFromScript(string sScriptFile)
  {
    string sParams;

    if (patternMatch("*.ctl", sScriptFile))
    {
      if (access(sScriptFile, R_OK) != 0) //file not found
        sScriptFile = getScriptPath() + sScriptFile;

      file f = fopen(sScriptFile, "r");
      logger.info(tr("Reading Splash startup parameters from $1")
                  .subst(sScriptFile));

      fgets(sParams, 500, f);
      fclose(f);

      strreplace(sParams, "\n", "");


      if (patternMatch(sParameterPlaceholder + "*", sParams))
      {
        sParams = substr(sParams, strlen(sParameterPlaceholder));
      }
      else
      {
        sParams = "";
      }
    }

    return sParams;
  }
  //this is the test script (will be generated on recording and overwritting in derived class)
  // public void replayScript() {}

  //------------------------------------------------------------------------------
  /**
    @brief Parses a hotkey text like "F12", "Ctrl+F12" or "Ctrl+Shift+D".
    @details The last token is the key, all tokens before are modifiers
             (Ctrl, Shift, Alt, Meta). A single modifier key (e.g. "Ctrl") is a
             valid hotkey as well. The key can be a function key (F1..F35), a
             letter, a digit, a well known key name (Return, Left, Space ...) or
             a numeric Qt key code.
    @param hotKey Hotkey text from the config file.
    @param keyCode Returns the Qt key code.
    @param modifiers Returns the modifier mask (KEY_SHIFT | KEY_CONTROL | ...).
    @return true when the text is a valid hotkey.
  */
  public static bool parseHotKey(const string &hotKey, int &keyCode, int &modifiers)
  {
    keyCode = 0;
    modifiers = 0;

    // strsplit() drops an empty last token, so "Ctrl+" has to be rejected here
    if (hotKey.startsWith("+") || hotKey.endsWith("+"))
      return false;

    dyn_string tokens = strsplit(hotKey, "+");
    const int count = dynlen(tokens);

    if (count == 0)
      return false;

    for (int i = 1; i < count; i++)
    {
      string token = tokens[i];
      token.trim();
      token = strtoupper(token);

      if (token == "CTRL" || token == "CONTROL" || token == "STRG")
        modifiers = modifiers | iModControl;
      else if (token == "SHIFT")
        modifiers = modifiers | iModShift;
      else if (token == "ALT")
        modifiers = modifiers | iModAlt;
      else if (token == "META" || token == "CMD" || token == "WIN")
        modifiers = modifiers | iModMeta;
      else
        return false;
    }

    string key = tokens[count];
    key.trim();
    keyCode = keyNameToCode(strtoupper(key));

    return keyCode > 0;
  }

  //------------------------------------------------------------------------------
  /**
    @brief Replaces every recorded key press of the hotkey by a panel VP call.
    @details Recorded key presses are lines like
             player.keyClick("", KEY_F12, KEY_CONTROL);
             A line is replaced when its key code and its modifier mask both
             match the hotkey exactly. The indentation of the line is kept.
    @param script Recorded script text.
    @param hotKeyText Hotkey text, only used for the generated comment.
    @param keyCode Qt key code of the hotkey.
    @param modifiers Modifier mask of the hotkey.
    @param vpNamePattern Pattern of the VP identifier ($testPath, $testName, $n).
    @param testPath Test path used for $testPath (e.g. vision_dpe_monitor_tc1).
    @param testName Test name used for $testName (e.g. tc1).
    @param count Returns the count of replaced lines.
    @return Script text with the verification points.
  */
  public static string replaceHotKeyLines(const string &script, const string &hotKeyText,
                                          int keyCode, int modifiers,
                                          const string &vpNamePattern,
                                          const string &testPath, const string &testName,
                                          int &count)
  {
    count = 0;

    string comment = hotKeyText;
    strreplace(comment, "\n", "");
    strreplace(comment, "\r", "");

    string result;
    const int length = strlen(script);
    int pos = 0;

    while (pos <= length)
    {
      const int eol = strpos(script, "\n", pos);
      string line;

      if (eol < 0)
      {
        line = substr(script, pos);
        pos = length + 1;
      }
      else
      {
        line = substr(script, pos, eol - pos);
        pos = eol + 1;
      }

      if (isHotKeyLine(line, keyCode, modifiers))
      {
        count++;

        string indent;
        int i = 0;

        while (i < strlen(line) && (line[i] == ' ' || line[i] == '\t'))
        {
          indent += substr(line, i, 1);
          i++;
        }

        const string vpId = makeVpName(vpNamePattern, testPath, testName, count);

        line = indent + "// verification point " + count + " (hotkey " + comment + ")\n" +
               indent + "assertCurrentPanelVP(\"" + vpId + "\", \"Verification point " + count + "\");";
      }

      result += line;

      if (eol >= 0)
        result += "\n";
    }

    return result;
  }

  //------------------------------------------------------------------------------
  /**
    @brief Builds a VP identifier from the name pattern.
    @details Characters other than letters, digits and underscore are replaced by
             an underscore, so the identifier is a valid file name and can be
             written safely into the generated script.
    @param pattern Pattern with the placeholders $testPath, $testName and $n.
    @param testPath Value for $testPath.
    @param testName Value for $testName.
    @param n Value for $n.
    @return VP identifier.
  */
  public static string makeVpName(const string &pattern, const string &testPath,
                                  const string &testName, int n)
  {
    string name = pattern;
    strreplace(name, "$testPath", testPath);
    strreplace(name, "$testName", testName);
    strreplace(name, "$n", (string)n);

    string result;

    for (int i = 0; i < strlen(name); i++)
    {
      const int c = name[i];
      const bool valid = (c >= 48 && c <= 57) || (c >= 65 && c <= 90) ||
                         (c >= 97 && c <= 122) || c == 95;

      result += valid ? substr(name, i, 1) : "_";
    }

    return result;
  }

//--------------------------------------------------------------------------------
//@protected members
//--------------------------------------------------------------------------------

//--------------------------------------------------------------------------------
//@private members
//--------------------------------------------------------------------------------

  private OaLogger logger = OaLogger();

  //------------------------------------------------------------------------------
  /** Starts the recording of user input. */
  private void onRecordCmd()
  {
    splashState = eSplash::record;
    inputRecorderStart();
    logger.info(tr("Splash recording started"));
  }

  //------------------------------------------------------------------------------
  /** Pauses the recording of user input. */
  private void onPauseCmd()
  {
    splashState = eSplash::pause;
    inputRecorderPause();
  }

  //------------------------------------------------------------------------------
  /** Continues the recording of user input. */
  private void onResumeCmd()
  {
    splashState = eSplash::record;
    inputRecorderResume();
  }

  //------------------------------------------------------------------------------
  /**
    @brief Stops the recording and writes the generated test script.
    @details Steps: resolve and check the output path, build the script (including
             the hotkey verification points), run the pre process command, write
             and format the script, run the post process command and format again.
             The post process command is skipped when the pre process command failed.
    @param sCommand Received stop command, may contain panel, test case and params.
  */
  private void onStopCmd(const string &sCommand)
  {
    string sFilename, sOutputRelativePath, sParams;
    bool bForce;

    resolveOutputPath(sCommand, sFilename, sOutputRelativePath, sParams, bForce);

    if (!checkOutputPath(sOutputRelativePath, bForce))
      return;

    createOutputFolders(sOutputRelativePath);

    splashState = eSplash::stop;
    logger.info(tr("Finishing Splash recording for $1").subst(sFilename));

    string sContent = buildScriptFile(sOutputRelativePath, sParams);

    bool bPreProcessOk;
    sContent = runPreProcessHook(sContent, bPreProcessOk);

    const string sScriptPath = getPath(SCRIPTS_REL_PATH) + "/" + sOutputRelativePath;

    if (!writeScript(sScriptPath, sContent))
    {
      OaLogger logger = OaLogger();
      logger.warning(tr("Failed to write Splash test script: $1").subst(sScriptPath));
      setCommandOnDP("error: failed to write test script");
      return;
    }

    logger.info(tr("Saved Splash test script $1").subst(sFilename));

    formatScript(sScriptPath);

    const string sPostProcess = readConfig(sCfgPostProcess);

    if (bPreProcessOk && sPostProcess != "" &&
        runHook(sCfgPostProcess, sPostProcess, sScriptPath) == 0)
    {
      formatScript(sScriptPath); // the hook might have changed the formatting
    }

    finishRecording();
  }

  //------------------------------------------------------------------------------
  /**
    @brief Resolves the output path of the new test script.
    @details Uses the session written by the CLI when available, otherwise the
             stop command or the panel and test case of the last record() call.
    @param sCommand Received stop command.
    @param sFilename Returns the test script name.
    @param sOutputRelativePath Returns the project relative script path.
    @param sParams Returns the start parameters of the test.
    @param bForce Returns true when an existing script may be overwritten.
  */
  private void resolveOutputPath(const string &sCommand, string &sFilename,
                                 string &sOutputRelativePath, string &sParams,
                                 bool &bForce)
  {
    string sCurrentTestScript;
    mapping currentTestScript = makeMapping();
    bool hasCliSession = FALSE;
    dpGet("_Splash.currentTestScript", sCurrentTestScript);

    if (sCurrentTestScript != "")
    {
      currentTestScript = jsonDecode(sCurrentTestScript);
      hasCliSession = currentTestScript.contains("path");
    }

    if (hasCliSession)
    {
      sFilename = currentTestScript.value("path", "");
      sOutputRelativePath = sFilename;
      sParams = currentTestScript.value("params", "");
    }
    else
    {
      dyn_string dsSplit = strsplit(sCommand, " ");

      if (dynlen(dsSplit) < 2)
      {
        sFilename = this.sPanel;

        if (sFilename.startsWith("/"))
          sFilename = substr(sFilename, 1);

        strreplace(sFilename, ".pnl", "");
        sFilename += "/" + this.sTestCase;
      }
      else if (dynlen(dsSplit) >= 3)
      {
        sFilename = dsSplit[2] + "/" + dsSplit[3];

        if (sFilename.startsWith("/"))
          sFilename = substr(sFilename, 1);

        strreplace(sFilename, ".pnl", "");

        for (int i = 4; i <= dynlen(dsSplit); i++)
        {
          if (i > 4)
            sParams += " ";

          sParams += dsSplit[i];
        }
      }

      sOutputRelativePath = "tests/splash/" + sFilename;
      currentTestScript["force"] = TRUE;
    }

    if (!patternMatch("*.ctl", sFilename))
      sFilename += ".ctl";

    if (!patternMatch("*.ctl", sOutputRelativePath))
      sOutputRelativePath += ".ctl";

    bForce = currentTestScript.value("force", false);
  }

  //------------------------------------------------------------------------------
  /**
    @brief Checks that the output path is safe and does not overwrite a script.
    @param sOutputRelativePath Project relative script path.
    @param bForce True when an existing script may be overwritten.
    @return true when the script can be written, otherwise the error is
            reported on the Splash response datapoint.
  */
  private bool checkOutputPath(const string &sOutputRelativePath, bool bForce)
  {
    if (!isSafeTestScriptPath(sOutputRelativePath))
    {
      OaLogger logger = OaLogger();
      logger.warning(tr("Rejected unsafe Splash output path: $1")
                     .subst(sOutputRelativePath));
      setCommandOnDP("error: invalid test script path");
      return false;
    }

    const string sOutputPath = getPath(SCRIPTS_REL_PATH, sOutputRelativePath);

    if (isfile(sOutputPath) && !bForce)
    {
      OaLogger logger = OaLogger();
      logger.warning(tr("Refusing to overwrite Splash test script: $1")
                     .subst(sOutputPath));
      setCommandOnDP("error: test script exists; force is required");
      return false;
    }

    return true;
  }

  //------------------------------------------------------------------------------
  /**
    @brief Creates the missing folders of the output path.
    @param sOutputRelativePath Project relative script path.
  */
  private void createOutputFolders(const string &sOutputRelativePath)
  {
    dyn_string dsFolders = strsplit(sOutputRelativePath, "/");
    string sDir = getPath(SCRIPTS_REL_PATH);

    for (int i = 1; i < dynlen(dsFolders); i++)
    {
      sDir += "/";
      sDir += dsFolders[i];

      if (!isdir(sDir)) //create
        mkdir(sDir);
    }
  }

  //------------------------------------------------------------------------------
  /**
    @brief Stops the input recorder and builds the complete test script text.
    @param sOutputRelativePath Project relative script path, used for the VP names.
    @param sParams Start parameters written into the script header.
    @return Content of the new test script.
  */
  private string buildScriptFile(const string &sOutputRelativePath, const string &sParams)
  {
    inputRecorderStop();
    string script = inputRecorderGetScript();
    script = SplashRecordedInputFilter::filterMouseMoves(
               script, isDbgFlag("splash.rawMouseMoves"));

    strreplace(script, "InputEventPlayer player;", "");
    strreplace(script, "#uses \"classes/InputEventPlayer\"", "");

    script.trim();

    // make method play() public
    script = "public int " + script;
    script.remove(script.length() - 1, 1); // remove last }
    // and add return 0; }
    script += "return 0;\n}";

    // to make the code a little bit better readeable:
    // + add new line and comment on shape change
//     strreplace(script, " player.makeCurrent(", "Splash::showRecordReplayBorder();\n    // switch shape\n player.makeCurrent(");
    strreplace(script, " player.makeCurrent(", "\n    // switch shape\n player.makeCurrent(");
    // + add comment before each verifiaction point
    strreplace(script, " assertAttributes(", "\n    // verify attributes\n assertAttributes(");

    script = replaceHotKeys(script, sOutputRelativePath);

    // TODO, see also HspScript::makeScriptFromTemlate() how to handle with script templates
    // and replace keywords like author ...
    string sContent;
    fileToString(getPath(DATA_REL_PATH, "hsp/templates/scriptEditor/newSplash.ctl"), sContent, "UTF-8");
    strreplace(sContent, sParameterPlaceholder, sParameterPlaceholder + sParams);
    strreplace(sContent, "/** SCRIPT_PLACEHOLDER **/", script);

    // hooks may append text, so the file has to end with a line break
    if (!sContent.endsWith("\n"))
      sContent += "\n";

    return sContent;
  }

  //------------------------------------------------------------------------------
  /**
    @brief Replaces the configured hotkey in the recorded script by panel VPs.
    @param script Recorded script text.
    @param sOutputRelativePath Project relative script path, used for the VP names.
    @return Script text, unchanged when no valid hotkey is configured.
  */
  private string replaceHotKeys(const string &script, const string &sOutputRelativePath)
  {
    const string sHotKey = readConfig(sCfgHotKey);

    if (sHotKey == "")
      return script;

    OaLogger logger = OaLogger();
    int keyCode, modifiers;

    if (!parseHotKey(sHotKey, keyCode, modifiers))
    {
      logger.warning(tr("Ignoring invalid Splash config entry $1 = '$2'")
                     .subst(sCfgHotKey, sHotKey));
      return script;
    }

    // vision/dpe_monitor/tc1 from tests/splash/vision/dpe_monitor/tc1.ctl
    string sTestPath = sOutputRelativePath;

    if (sTestPath.startsWith("tests/splash/"))
      sTestPath = substr(sTestPath, strlen("tests/splash/"));
    else if (sTestPath.startsWith("tests/"))
      sTestPath = substr(sTestPath, strlen("tests/"));

    if (sTestPath.endsWith(".ctl"))
      sTestPath = substr(sTestPath, 0, strlen(sTestPath) - strlen(".ctl"));

    dyn_string dsParts = strsplit(sTestPath, "/");
    const string sTestName = dynlen(dsParts) > 0 ? dsParts[dynlen(dsParts)] : sTestPath;
    strreplace(sTestPath, "/", "_");

    int count;
    const string sResult = replaceHotKeyLines(script, sHotKey, keyCode, modifiers,
      readConfig(sCfgVpNamePattern, sDefaultVpNamePattern),
      sTestPath, sTestName, count);

    logger.info(tr("Splash replaced $1 key press(es) of the hotkey '$2' by panel verification points")
                .subst(count, sHotKey));

    return sResult;
  }

  //------------------------------------------------------------------------------
  /**
    @brief Runs the pre process command on a temporary copy of the script.
    @param sContent Script content.
    @param bOk Returns false when the command failed or its result is unusable.
    @return The content edited by the command, or the unchanged content when no
            command is configured or it failed, so a recording is never lost.
  */
  private string runPreProcessHook(const string &sContent, bool &bOk)
  {
    bOk = true;

    const string sCommand = readConfig(sCfgPreProcess);

    if (sCommand == "")
      return sContent;

    OaLogger logger = OaLogger();
    const string sTempScript = makeTempScriptPath();

    if (!writeScript(sTempScript, sContent))
    {
      logger.warning(tr("Failed to write the temporary Splash script: $1").subst(sTempScript));
      bOk = false;
      return sContent;
    }

    string sModified;

    if (runHook(sCfgPreProcess, sCommand, sTempScript) != 0 ||
        !fileToString(sTempScript, sModified, "UTF-8") || sModified == "")
    {
      logger.warning(tr("The Splash pre process command failed, the recorded script is saved unchanged"));
      bOk = false;
      sModified = sContent;
    }

    remove(sTempScript);

    return sModified;
  }

  //------------------------------------------------------------------------------
  /**
    @brief Returns the absolute path of a new temporary script file.
    @return Absolute path below data/splash/tmp.
  */
  private string makeTempScriptPath()
  {
    mkdir(PROJ_PATH + DATA_REL_PATH + "splash");
    mkdir(PROJ_PATH + DATA_REL_PATH + "splash/tmp");

    return PROJ_PATH + DATA_REL_PATH + "splash/tmp/preProcess_" +
           formatTime("%Y%m%d_%H%M%S", getCurrentTime()) + ".ctl";
  }

  //------------------------------------------------------------------------------
  /**
    @brief Writes the script text to a file.
    @param sPath Absolute file path.
    @param sContent Script text.
    @return true when the file exists after writing.
  */
  private bool writeScript(const string &sPath, const string &sContent)
  {
    // TODO clarify, Why not to use File class ?
    file fScript = fopen(sPath, "w");
    fputs(sContent, fScript);
    fclose(fScript);

    return isfile(sPath);
  }

  //------------------------------------------------------------------------------
  /**
    @brief Formats a script by astyle and removes the astyle backup file.
    @param sScriptPath Absolute script path.
  */
  private void formatScript(const string &sScriptPath)
  {
    dyn_string args;
    args[1] = getPath(BIN_REL_PATH, _WIN32 ? "astyle.exe" : "astyle");
    args[2] = "--options=" + makeNativePath(getPath(CONFIG_REL_PATH, "astyle.config"));
    args[3] = sScriptPath;
    system(args);

    // remove the astyle backup file
    if (isfile(sScriptPath + ".orig"))
      remove(sScriptPath + ".orig");
  }

  //------------------------------------------------------------------------------
  /** Reports the end of the recording and closes the recorder UI. */
  private void finishRecording()
  {
    setCommandOnDP(sCmdFinished);
    dpSetWait("_Splash.currentPanel", "{}",
              "_Splash.currentTestScript", "{}");
    delay(0, 200);
    exit(0); // TODO clarify, it might looks like a crash, exit() will be better
  }

  //------------------------------------------------------------------------------
  /**
    @brief Reads an entry of the section [winccoa-tools-pack-splash] of the project config.
    @param sKey Config key.
    @param sDefault Value returned when the entry does not exist.
    @return Config value or the default value.
  */
  private static string readConfig(const string &sKey, string sDefault = "")
  {
    string sValue;

    if (paCfgReadValue(getPath(CONFIG_REL_PATH, "config"), sCfgSection, sKey, sValue) != 0 ||
        sValue == "")
      return sDefault;

    return sValue;
  }

  //------------------------------------------------------------------------------
  /**
    @brief Starts a hook command found in a bin directory of the project hierarchy.
    @details The command is started as it is, without a shell and without an
             interpreter, with the script path as only argument. The command name
             must not contain a path.
    @param sConfigKey Config key of the hook, used for messages.
    @param sCommand Command name, resolved by getPath(BIN_REL_PATH, ...).
    @param sScriptPath Absolute path of the script, passed as argument.
    @return 0 on success, otherwise -1; the reason is logged.
  */
  private static int runHook(const string &sConfigKey, const string &sCommand,
                             const string &sScriptPath)
  {
    OaLogger logger = OaLogger();

    if (sCommand.contains("/") || sCommand.contains("\\") ||
        sCommand.contains("..") || sCommand.contains(":"))
    {
      logger.warning(tr("Rejected unsafe Splash command name '$1' in $2, only plain file names from a bin directory are allowed")
                     .subst(sCommand, sConfigKey));
      return -1;
    }

    const string sProgram = getPath(BIN_REL_PATH, sCommand);

    if (sProgram == "")
    {
      logger.warning(tr("The Splash command '$1' of $2 was not found in a bin directory")
                     .subst(sCommand, sConfigKey));
      return -1;
    }

    string sStdOut, sStdErr;
    mapping options = makeMapping("program", sProgram,
                                  "arguments", makeDynString(makeNativePath(sScriptPath)),
                                  "timeout", 60000);
    const int rc = system(options, sStdOut, sStdErr);

    if (rc != 0)
    {
      logger.warning(tr("The Splash command '$1' of $2 returned $3: $4")
                     .subst(sCommand, sConfigKey, rc, sStdErr));
      return -1;
    }

    return 0;
  }

  //------------------------------------------------------------------------------
  /**
    @brief Checks a recorded line for the hotkey.
    @param line One line of the recorded script.
    @param keyCode Qt key code of the hotkey.
    @param modifiers Modifier mask of the hotkey.
    @return true for a player.keyClick(text, code, modifiers); line of the hotkey.
  */
  private static bool isHotKeyLine(const string &line, int keyCode, int modifiers)
  {
    string s = line;
    s.trim();

    const string prefix = "player.keyClick(";

    if (!s.startsWith(prefix) || !s.endsWith(");"))
      return false;

    // the text argument may contain commas, therefore the arguments are
    // taken from the end: keyClick(text, code, modifiers);
    const string args = substr(s, strlen(prefix), strlen(s) - strlen(prefix) - 2);
    const int lastComma = args.lastIndexOf(",");

    if (lastComma < 0)
      return false;

    const string rest = substr(args, 0, lastComma);
    const int prevComma = rest.lastIndexOf(",");

    if (prevComma < 0)
      return false;

    return keyExprToCode(substr(rest, prevComma + 1)) == keyCode &&
           modifierExprToMask(substr(args, lastComma + 1)) == modifiers;
  }

  //------------------------------------------------------------------------------
  /**
    @brief Converts the key code expression of a recorded line to a Qt key code.
    @param expr Number (16777249) or constant (KEY_F12).
    @return Qt key code or -1 when the expression is unknown.
  */
  private static int keyExprToCode(string expr)
  {
    expr.trim();

    if ((string)(int)expr == expr)
      return (int)expr;

    if (expr.startsWith("KEY_"))
      return keyNameToCode(substr(expr, strlen("KEY_")));

    return -1;
  }

  //------------------------------------------------------------------------------
  /**
    @brief Converts the modifier expression of a recorded line to a modifier mask.
    @param expr 0, a constant (KEY_CONTROL) or constants joined by | .
    @return Modifier mask or -1 when the expression is unknown.
  */
  private static int modifierExprToMask(const string &expr)
  {
    int mask = 0;
    dyn_string tokens = strsplit(expr, "|");

    for (int i = 1; i <= dynlen(tokens); i++)
    {
      string token = tokens[i];
      token.trim();

      if (token == "" || token == "0")
        continue;

      if (token == "KEY_SHIFT")
        mask = mask | iModShift;
      else if (token == "KEY_CONTROL")
        mask = mask | iModControl;
      else if (token == "KEY_ALT")
        mask = mask | iModAlt;
      else if (token == "KEY_META")
        mask = mask | iModMeta;
      else if ((string)(int)token == token)
        mask = mask | (int)token;
      else
        return -1;
    }

    return mask;
  }

  //------------------------------------------------------------------------------
  /**
    @brief Converts a key name to the Qt key code.
    @param name Upper case key name: F1..F35, A..Z, 0..9, a key name or a number.
    @return Qt key code or -1 when the name is unknown.
  */
  private static int keyNameToCode(const string &name)
  {
    if (name == "")
      return -1;

    if (strlen(name) == 1)
    {
      const int c = name[0];

      if ((c >= 65 && c <= 90) || (c >= 48 && c <= 57))
        return c; // Qt uses the ASCII code of the upper case letter or digit

      return -1;
    }

    if (name[0] == 'F')
    {
      const string number = substr(name, 1);
      const int n = (int)number;

      if ((string)n == number && n >= 1 && n <= 35)
        return iKeyF1 + n - 1;
    }

    switch (name)
    {
      case "CTRL":
      case "CONTROL":
        return 16777249;

      case "SHIFT":
        return 16777248;

      case "META":
        return 16777250;

      case "ALT":
        return 16777251;

      case "RETURN":
        return 16777220;

      case "ENTER":
        return 16777221;

      case "LEFT":
        return 16777234;

      case "RIGHT":
        return 16777236;

      case "UP":
        return 16777235;

      case "DOWN":
        return 16777237;

      case "TAB":
        return 16777217;

      case "SPACE":
        return 32;

      case "ESC":
      case "ESCAPE":
        return 16777216;

      case "BACKSPACE":
        return 16777219;

      case "INSERT":
        return 16777222;

      case "DELETE":
        return 16777223;

      case "HOME":
        return 16777232;

      case "END":
        return 16777233;

      case "PAGEUP":
        return 16777238;

      case "PAGEDOWN":
        return 16777239;
    }

    if ((string)(int)name == name)
      return (int)name;

    return -1;
  }

  private string sPanel;
  private string sTestCase;
  private dyn_string dsParms;
  private eSplash splashState;
  private int iUiNr;

  private static int iPlaybackNr;

  public static const string sCmdPlay = "play";
  public static const string sCmdRec = "record";
  public static const string sCmdPause = "pause";
  public static const string sCmdResume = "resume";
  public static const string sCmdStop = "stop";
  public static const string sCmdFinished = "finished";
  public static const string sCmdReadyPlay = "ready for play";
  public static const string sCmdReadyRec = "ready for recording";

  private static const string sParameterPlaceholder = "//params:";

  /** Config file section of the Splash settings. */
  public static const string sCfgSection = "winccoa-tools-pack-splash";
  /** Config key: hotkey that is replaced by a panel VP in recorded scripts. */
  public static const string sCfgHotKey = "verificationPointHotKey";
  /** Config key: pattern of the VP identifiers. */
  public static const string sCfgVpNamePattern = "verificationPointNamePattern";
  /** Config key: command started before the recorded script is saved. */
  public static const string sCfgPreProcess = "preProcessCommand";
  /** Config key: command started after the recorded script was saved. */
  public static const string sCfgPostProcess = "postProcessCommand";
  /** Default pattern of the VP identifiers. */
  public static const string sDefaultVpNamePattern = "$testPath_vp$n";

  // Qt key codes and modifier masks. The constants KEY_* of the UI manager are
  // not available in other managers, but the values are the ones of Qt.
  /** Qt key code of F1, F2..F35 follow directly. */
  private static const int iKeyF1 = 16777264;
  /** Qt modifier mask of the Shift key (KEY_SHIFT). */
  private static const int iModShift = 33554432;
  /** Qt modifier mask of the Control key (KEY_CONTROL). */
  private static const int iModControl = 67108864;
  /** Qt modifier mask of the Alt key (KEY_ALT). */
  private static const int iModAlt = 134217728;
  /** Qt modifier mask of the Meta key (KEY_META). */
  private static const int iModMeta = 268435456;
};
