/**
  @file $relPath
  @copyright MIT
  @brief Requires and stores explicit consent before Splash records input.
  @AIgeneratedHelpContent
*/
#uses "classes/globalStorage/GlobalStorage"

/**
  @brief Tracks recording consent for the current manager and across sessions.
  @AIgeneratedHelpContent
*/
class SplashRecordingConsent
{
//@public members

  /** Consent granted for this UI-manager session only. */
  public static bool sessionConsent = FALSE;

//@public functions

  /**
    @brief Requires consent before an input recorder can start.
    @return TRUE when consent is granted for this or future sessions.
    @AIgeneratedHelpContent
  */
  public static bool requestConsent()
  {
    if (SplashRecordingConsent::isConsentGranted())
      return TRUE;

    dyn_float agreeChoice;
    dyn_string agreeReturn;
    ChildPanelOnCentralModalReturn("vision/MessageWarning2",
                                   tr("Recording consent required"),
                                   makeDynString(
                                     tr("ALL USER INPUT MAY BE RECORDED. DO NOT ENTER PASSWORDS, " +
                                        "PERSONAL DATA, OR SECRETS."),
                                     tr("Agree"), tr("No")), agreeChoice, agreeReturn);

    if (!SplashRecordingConsent::isAcceptedChoice(agreeChoice))
      return FALSE;

    SplashRecordingConsent::sessionConsent = TRUE;

    dyn_float rememberChoice;
    dyn_string rememberReturn;
    ChildPanelOnCentralModalReturn("vision/MessageWarning2",
                                   tr("Remember recording consent?"),
                                   makeDynString(tr("Remember your agreement for future recording sessions?"),
                                       tr("Agree forever"), tr("This session only")),
                                   rememberChoice, rememberReturn);

    if (SplashRecordingConsent::isAcceptedChoice(rememberChoice))
    {
      if (!SplashRecordingConsent::setConsentStored(
            SplashRecordingConsent::storageGroup, TRUE))
        throwError(makeError("", PRIO_WARNING, ERR_CONTROL, 0,
                             tr("Could not save permanent recording consent; consent applies " +
                                "to this session only.")));
    }

    return TRUE;
  }

  /**
    @brief Reports whether the user has permanently accepted recording.
    @return TRUE when the current consent policy version is stored.
    @AIgeneratedHelpContent
  */
  public static bool hasForeverConsent()
  {
    return SplashRecordingConsent::hasConsentStored(
             SplashRecordingConsent::storageGroup);
  }

  /**
    @brief Revokes permanent recording consent and the current session grant.
    @return TRUE when the stored consent was removed.
    @AIgeneratedHelpContent
  */
  public static bool revokeForeverConsent()
  {
    SplashRecordingConsent::sessionConsent = FALSE;
    return SplashRecordingConsent::setConsentStored(
             SplashRecordingConsent::storageGroup, FALSE);
  }

  /**
    @brief Determines whether a modal consent choice is an explicit Agree.
    @param choice Numeric return values from the modal panel.
    @return TRUE only for the explicit affirmative button result.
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
    return storedVersion == consentVersion;
  }

  /**
    @brief Checks stored consent in a supplied GlobalStorage group.
    @param groupKey Storage group, normally only used by tests.
    @return TRUE when this policy version is stored.
    @noExternalUse
    @AIgeneratedHelpContent
  */
  public static bool hasConsentStored(const string &groupKey)
  {
    GlobalStorage storage = GlobalStorage(groupKey);
    return SplashRecordingConsent::isCurrentConsentVersion(
             storage.getValue(consentKey, ""));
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
      storage.setValue(consentKey, consentVersion);
    else
      storage.removeKey(consentKey);

    return SplashRecordingConsent::hasConsentStored(groupKey) == accepted;
  }

//@protected members

//@private members

  private static string storageGroup = "winccoa-tools-pack.Splash";
  private static string consentKey = "recordingConsentVersion";
  private static string consentVersion = "1";

  private static bool isConsentGranted()
  {
    if (SplashRecordingConsent::sessionConsent)
      return TRUE;

    if (SplashRecordingConsent::hasForeverConsent())
    {
      SplashRecordingConsent::sessionConsent = TRUE;
      return TRUE;
    }

    return FALSE;
  }
};
