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
    @brief Starts played tests in VP teach mode (-dbg splash.teachMode).
    @details In teach mode the VP reference files are created or overwritten
             instead of compared. Review the changed files before you accept them.
  */
  public bool teachMode = false;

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

    // teach mode: VP reference files are created or overwritten while the test runs
    if (teachMode)
      startParams += " -dbg splash.teachMode";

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
  // this is the test script (will be generated on recording and overwriting in derived class)
  // public void replayScript() {}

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
  /** Config key: command started before the recorded script is saved. */
  public static const string sCfgPreProcess = "preProcessCommand";
  /** Config key: command started after the recorded script was saved. */
  public static const string sCfgPostProcess = "postProcessCommand";
};
