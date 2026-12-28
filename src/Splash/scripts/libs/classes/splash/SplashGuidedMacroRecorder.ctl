/**
  @file $relPath
  @brief Records a guided UI interaction as a reusable macro.
  @copyright MIT
  @AIgeneratedHelpContent
*/

#uses "classes/InputEventPlayer"
#uses "classes/SplashInputEventPlayer"
#uses "classes/globalStorage/GlobalStorage"
/**
  @brief Coordinates input recording with the generic tc_quide panel.
  @details The caller starts recording before opening the UI interaction,
           then opens the guide at the appropriate point. The guide's stop
           command stops recording and appends a reusable function to the
           configured scripts/libs library.
  @AIgeneratedHelpContent
*/
class SplashGuidedMacroRecorder
{
//@public members
  /**
    @brief Allows guided recording to replace an existing macro file.
    @AIgeneratedHelpContent
  */
  public bool teachMode;

  /** Consent granted for this UI-manager session only. */
  public static bool sessionConsent = FALSE;

//@protected members
  /** Whether the guide has sent its stop command. */
  protected bool recordingStopped;
  /** Whether the temporary macro and library were written successfully. */
  protected bool recordingSaved;
  /** Absolute path to the temporary macro file. */
  protected string recordedMacroPath;
  /** Configured macro function name. */
  protected string macroName;
  /** Configured absolute CTRL library path. */
  protected string libraryPath;
  /** Error from setup or stop-command processing. */
  protected string errorMessage;

//@private members

  private static string consentStorageGroup = "winccoa-tools-pack.Splash";
  private static string consentKey = "recordingConsentVersion";
  private static string consentPolicyVersion = "1";

  private static bool isConsentGranted()
  {
    if (SplashGuidedMacroRecorder::sessionConsent)
      return TRUE;

    if (SplashGuidedMacroRecorder::hasForeverConsent())
    {
      SplashGuidedMacroRecorder::sessionConsent = TRUE;
      return TRUE;
    }

    return FALSE;
  }

//@protected functions

  /**
    @brief Handles the guide stop command and persists the recorded macro.
    @param userData Callback user data.
    @param dpe Changed Splash command datapoint.
    @param command New Splash command value.
  */
  protected void onSplashRecordingCommand(anytype userData,
                                          string dpe,
                                          string command)
  {
    if (!command.startsWith("stop|") || this.recordingStopped)
      return;

    if (inputRecorderIsRecording())
      inputRecorderStop();

    dyn_string commandParts = strsplit(command, "|");

    if (dynlen(commandParts) != 3)
    {
      this.errorMessage = "Stop command must include macro name and path.";
      this.recordingStopped = TRUE;
      return;
    }

    if (commandParts[2] != this.macroName ||
        commandParts[3] != this.libraryPath)
    {
      this.errorMessage = "Stop command does not match the configured macro.";
      this.recordingStopped = TRUE;
      return;
    }

    string recordedScript = inputRecorderGetScript();
    strreplace(recordedScript, "#uses \"classes/InputEventPlayer\"", "");
    strreplace(recordedScript, "InputEventPlayer player;", "");
    strreplace(recordedScript, "play()",
               this.macroName + "(InputEventPlayer &player)");
    recordedScript.trim();
    recordedScript = "int " + recordedScript;
    recordedScript.remove(recordedScript.length() - 1, 1);
    recordedScript += "return 0;\n}\n";

    file output = fopen(this.recordedMacroPath, "w");
    fputs(recordedScript, output);
    fclose(output);

    const string libraryFilePath = makeNativePath(this.libraryPath);
    const string libraryDirectory = PROJ_PATH + "scripts/libs";

    if (!isdir(libraryDirectory))
    {
      this.errorMessage = "The project scripts/libs directory does not exist.";
      this.recordingStopped = TRUE;
      return;
    }

    bool createLibrary = !isfile(libraryFilePath);
    file library = fopen(libraryFilePath, createLibrary ? "w" : "a");

    if (createLibrary)
      fputs("#uses \"classes/InputEventPlayer\"\n\n", library);

    fputs("\n", library);
    fputs(recordedScript, library);
    fclose(library);
    this.recordingSaved = isfile(this.recordedMacroPath) &&
                          isfile(libraryFilePath);

    if (!this.recordingSaved)
      this.errorMessage = "Failed to save the recorded macro.";

    this.recordingStopped = TRUE;
  }

//@public functions

  /**
    @brief Requires explicit user consent before capturing input.
    @return TRUE when consent is granted for this or future sessions.
    @AIgeneratedHelpContent
  */
  public static bool requestConsent()
  {
    if (SplashGuidedMacroRecorder::isConsentGranted())
      return TRUE;

    dyn_float agreeChoice;
    dyn_string agreeReturn;
    ChildPanelOnCentralModalReturn("vision/MessageWarning2",
                                   tr("Recording consent required"),
                                   makeDynString(
                                     tr("ALL USER INPUT MAY BE RECORDED. DO NOT ENTER PASSWORDS, " +
                                        "PERSONAL DATA, OR SECRETS."),
                                     tr("Agree"), tr("No")), agreeChoice, agreeReturn);

    if (!SplashGuidedMacroRecorder::isAcceptedChoice(agreeChoice))
      return FALSE;

    SplashGuidedMacroRecorder::sessionConsent = TRUE;

    dyn_float rememberChoice;
    dyn_string rememberReturn;
    ChildPanelOnCentralModalReturn("vision/MessageWarning2",
                                   tr("Remember recording consent?"),
                                   makeDynString(tr("Remember your agreement for future recording sessions?"),
                                       tr("Agree forever"), tr("This session only")),
                                   rememberChoice, rememberReturn);

    if (SplashGuidedMacroRecorder::isAcceptedChoice(rememberChoice) &&
        !SplashGuidedMacroRecorder::setConsentStored(
          SplashGuidedMacroRecorder::consentStorageGroup, TRUE))
      throwError(makeError("", PRIO_WARNING, ERR_CONTROL, 0,
                           tr("Could not save permanent recording consent; consent applies " +
                              "to this session only.")));

    return TRUE;
  }

  /**
    @brief Reports whether this user has permanently accepted recording.
    @return TRUE when the current consent policy version is stored.
    @AIgeneratedHelpContent
  */
  public static bool hasForeverConsent()
  {
    return SplashGuidedMacroRecorder::hasConsentStored(
             SplashGuidedMacroRecorder::consentStorageGroup);
  }

  /**
    @brief Revokes permanent consent and the current manager's session grant.
    @return TRUE when the stored consent was removed.
    @AIgeneratedHelpContent
  */
  public static bool revokeForeverConsent()
  {
    SplashGuidedMacroRecorder::sessionConsent = FALSE;
    return SplashGuidedMacroRecorder::setConsentStored(
             SplashGuidedMacroRecorder::consentStorageGroup, FALSE);
  }

  /**
    @brief Interprets an explicit affirmative modal result.
    @param choice Numeric return values from the modal panel.
    @return TRUE only for the affirmative button.
    @noExternalUse
    @AIgeneratedHelpContent
  */
  public static bool isAcceptedChoice(const dyn_float &choice)
  {
    return dynlen(choice) > 0 && choice[1] == 1;
  }

  /**
    @brief Resolves session or persistent consent to recording permission.
    @param sessionAccepted Consent for this manager session.
    @param foreverAccepted Consent stored across sessions.
    @return TRUE when either explicit consent is present.
    @noExternalUse
    @AIgeneratedHelpContent
  */
  public static bool isConsentAllowed(const bool sessionAccepted,
                                      const bool foreverAccepted)
  {
    return sessionAccepted || foreverAccepted;
  }

  /**
    @brief Checks whether a stored value grants consent under this policy.
    @param storedVersion Value read from GlobalStorage.
    @return TRUE only for the current consent policy version.
    @noExternalUse
    @AIgeneratedHelpContent
  */
  public static bool isCurrentConsentVersion(const string &storedVersion)
  {
    return storedVersion == SplashGuidedMacroRecorder::consentPolicyVersion;
  }

  /**
    @brief Checks consent in a supplied GlobalStorage group.
    @param groupKey Storage group, normally only used by tests.
    @return TRUE when this policy version is stored.
    @noExternalUse
    @AIgeneratedHelpContent
  */
  public static bool hasConsentStored(const string &groupKey)
  {
    GlobalStorage storage = GlobalStorage(groupKey);
    return SplashGuidedMacroRecorder::isCurrentConsentVersion(
             storage.getValue(SplashGuidedMacroRecorder::consentKey, ""));
  }

  /**
    @brief Stores or revokes consent in a supplied GlobalStorage group.
    @param groupKey Storage group, normally only used by tests.
    @param accepted TRUE to store; FALSE to revoke.
    @return TRUE when the requested stored state is verified.
    @noExternalUse
    @AIgeneratedHelpContent
  */
  public static bool setConsentStored(const string &groupKey,
                                      const bool accepted)
  {
    GlobalStorage storage = GlobalStorage(groupKey);

    if (accepted)
      storage.setValue(SplashGuidedMacroRecorder::consentKey,
                       SplashGuidedMacroRecorder::consentPolicyVersion);
    else
      storage.removeKey(SplashGuidedMacroRecorder::consentKey);

    return SplashGuidedMacroRecorder::hasConsentStored(groupKey) == accepted;
  }

  /**
    @brief Starts input recording and subscribes to the guide stop command.
    @param outputRelativePath Temporary file path under data/tmp.
    @param macroName Function name to write into the target library.
    @param libraryPath Full native path under the project scripts/libs.
    @return 0 when recording starts; -1 when validation or setup fails.
  */
  public int startRecording(const string &outputRelativePath,
                            const string &macroName,
                            const string &libraryPath)
  {
    this.recordingStopped = FALSE;
    this.recordingSaved = FALSE;
    this.errorMessage = "";
    this.macroName = macroName;
    this.libraryPath = libraryPath;

    if (!outputRelativePath.startsWith("data/tmp/") ||
        !outputRelativePath.endsWith(".ctl") ||
        outputRelativePath.contains("..") ||
        outputRelativePath.contains("\\"))
    {
      this.errorMessage = "Macro output must be a data/tmp/*.ctl path. " + outputRelativePath;
      return -1;
    }

    string normalizedLibraryPath = makeUnixPath(libraryPath);
    string scriptsLibsPath = makeUnixPath(PROJ_PATH + "scripts/libs");
    const string validMacroCharacters =
      "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_";
    bool validMacroName = macroName.startsWith("macro_");

    if (!validMacroName)
    {
      this.errorMessage = "Macro name must start with 'macro_'. " + macroName;
      return -1;
    }

    for (int charIndex = 0; charIndex < strlen(macroName); charIndex++)
    {
      string c = macroName[charIndex];

      if (strpos(validMacroCharacters, c) < 0)
      {
        this.errorMessage = "Invalid macro name character '" + c + "' at position " + (charIndex + 1) + " in " + macroName;
        return -1;
      }
    }

    if (!normalizedLibraryPath.startsWith(scriptsLibsPath + "/") ||
        !normalizedLibraryPath.endsWith(".ctl") ||
        normalizedLibraryPath.contains("/../") ||
        normalizedLibraryPath.endsWith("/..") ||
        normalizedLibraryPath.contains("|"))
    {
      this.errorMessage = "Invalid lib path. " + libraryPath + " or not under scripts/libs. " + scriptsLibsPath;
      return -1;
    }

    if (inputRecorderIsRecording())
    {
      this.errorMessage = "The input event recorder is already active.";
      return -1;
    }

    if (!SplashGuidedMacroRecorder::requestConsent())
    {
      this.errorMessage = tr("Recording canceled because consent was not granted.");
      return -1;
    }

    const string tempDir = PROJ_PATH + "data/tmp";

    if (!isdir(tempDir))
      mkdir(tempDir);

    this.recordedMacroPath = PROJ_PATH + outputRelativePath;

    if (isfile(this.recordedMacroPath))
    {
      if (!this.teachMode)
      {
        this.errorMessage = "Refusing to overwrite recorded macro.";
        return -1;
      }

      remove(this.recordedMacroPath);
    }

    dpSetWait("_Splash.command", "", "_Splash.response", "");
    dpConnectUserData(this, this.onSplashRecordingCommand, "", FALSE,
                      "_Splash.command");
    inputRecorderStart();
    return 0;
  }

  /**
    @brief Writes the guide configuration and launches its UI manager.
    @param guidePanel Panel path relative to the Splash panels directory.
    @param quide Instructions shown to the user; key spelling is retained.
    @return 0 when the guide process is launched; -1 if setup fails.
  */
  public int startGuide(const string &guidePanel, const string &quide)
  {
    mapping guideConfig = makeMapping("macroName", this.macroName,
                                      "libraryPath", this.libraryPath,
                                      "quide", quide);
    const string guideConfigPath = PROJ_PATH + ".tcQuide.json";
    file configFile = fopen(guideConfigPath, "w");
    fputs(jsonEncode(guideConfig), configFile);
    fclose(configFile);

    if (!isfile(guideConfigPath))
    {
      this.errorMessage = "Failed to write test guide configuration.";
      return -1;
    }

    string uiExecutable = getComponentName(UI_COMPONENT);

    if (_WIN32)
      uiExecutable += ".exe";

    const string uiPath = getPath(BIN_REL_PATH, uiExecutable);
    dyn_string arguments = makeDynString("-PROJ", PROJ, "-p", guidePanel);
    mapping options = makeMapping("program", uiPath,
                                  "arguments", arguments);
    system(options);
    return 0;
  }

  /**
    @brief Records one guided interaction and waits for its saved macro.

    @param macroName Name of the reusable macro function.
    @param libraryPath Full native path under the project scripts/libs.
    @param triggerAddress Shape clicked to start the interaction being recorded.
    @param guidePanel Panel path relative to the Splash panels directory.
    @param guideText Instructions shown in the guide panel.
    @param player Splash input player used to activate the trigger and wait.
    @param pollIntervalMs Positive interval between stop-state checks.
    @return 0 when the macro is saved; -1 on setup or save failure.
  */
  public int recordGuidedMacro(
    const string &macroName,
    const string &libraryPath,
    const string &triggerAddress,
    const string &guidePanel,
    const string &guideText,
    SplashInputEventPlayer &player,
    int pollIntervalMs = 100)
  {
    if (pollIntervalMs <= 0)
    {
      this.errorMessage = "The recording poll interval must be positive.";
      return -1;
    }

    if (!SplashGuidedMacroRecorder::requestConsent())
    {
      this.errorMessage = tr("Recording canceled because consent was not granted.");
      return -1;
    }

    // outputTmpPath Temporary file path under data/tmp.
    const string outputTmpPath = PROJ_PATH + "data/tmp/";

    if (!isdir(PROJ_PATH + outputTmpPath))
    {
      mkdir(PROJ_PATH + outputTmpPath);

      if (getPath("data/tmp/" + macroName + ".ctl") != "")
      {
        copyFile(getPath("data/tmp/" + macroName + ".ctl"), PROJ_PATH + outputTmpPath + macroName + ".ctl");
        throwError(makeError("", PRIO_WARNING, ERR_CONTROL, 0, "The file " + outputTmpPath + macroName + ".ctl will be used for temporary macro storage."));
      }
    }

    if (this.startRecording("data/tmp/" + macroName + ".ctl", macroName, libraryPath))
      return -1;

    player.clickShape(triggerAddress);

    if (this.startGuide(guidePanel, guideText))
    {
      if (inputRecorderIsRecording())
        inputRecorderStop();

      this.recordingStopped = TRUE;
      return -1;
    }

    while (!this.isRecordingStopped())
      player.sleep(pollIntervalMs);

    if (!this.isRecordingSaved())
    {
      if (this.errorMessage.isEmpty())
        this.errorMessage = "The guided recording was not saved.";

      return -1;
    }

    return 0;
  }

  /**
    @brief Reports whether the guide stop command has been received.
    @return TRUE after stop processing and macro persistence have completed.
  */
  public bool isRecordingStopped()
  {
    return this.recordingStopped;
  }

  /**
    @brief Reports whether both recorded macro files were saved.
    @return TRUE when the temporary script and CTRL library exist.
  */
  public bool isRecordingSaved()
  {
    return this.recordingSaved;
  }

  /**
    @brief Returns the most recent setup or save error.
    @return Empty string on success, otherwise an actionable error message.
  */
  public string getErrorMessage()
  {
    return this.errorMessage;
  }
};
