/**
  @file $relPath
  @copyright MIT
  @brief Resolves independent Splash teach capabilities.
  @AIgeneratedHelpContent
*/

/**
  @brief Maps legacy and capability-specific settings to Splash debug flags.
  @AIgeneratedHelpContent
*/
class SplashTeachMode
{
//@public members

  /**
    @brief Enables VP updates when legacy or VP-specific teach mode is on.
    @param legacyMode Legacy combined teach-mode setting.
    @param vpMode VP-reference teach-mode setting.
    @return TRUE when VP references should be created or updated.
    @AIgeneratedHelpContent
  */
  public static bool vpUpdatesEnabled(const bool legacyMode,
                                      const bool vpMode)
  {
    return legacyMode || vpMode;
  }

  /**
    @brief Enables macro teaching in legacy or macro-specific teach mode.
    @param legacyMode Legacy combined teach-mode setting.
    @param macroMode Input-macro teach-mode setting.
    @return TRUE when an existing macro may be replaced.
    @AIgeneratedHelpContent
  */
  public static bool inputMacroTeachEnabled(const bool legacyMode,
                                            const bool macroMode)
  {
    return legacyMode || macroMode;
  }

  /**
    @brief Builds startup debug flags for the selected teach capabilities.
    @param legacyMode Enables both capabilities using the legacy flag.
    @param vpMode Enables VP-reference teach mode only.
    @param macroMode Enables input-macro teach mode only.
    @return Manager parameters to append to the UI startup command.
    @AIgeneratedHelpContent
  */
  public static string debugParameters(const bool legacyMode,
    const bool vpMode, const bool macroMode)
  {
    if (legacyMode)
      return " -dbg splash.teachMode";

    string parameters;

    if (vpMode)
      parameters += " -dbg splash.teachVpReferences";

    if (macroMode)
      parameters += " -dbg splash.teachInputMacros";

    return parameters;
  }

//@protected members

//@private members

};
