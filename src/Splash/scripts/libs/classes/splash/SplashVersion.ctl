/**
  @copyright Copyright 2026 winccoa-tools-pack
  SPDX-License-Identifier: MIT
*/

/**
  @file $relPath
  @copyright $copyright
*/

enum eSplashVersionStatus
{
  splashVersionUnknown,
  splashVersionCurrent,
  splashVersionOutdated,
  splashVersionObsolete,
  splashVersionDeprecated
};

class SplashVersion
{
//@public members
//------------------------------------------------------------------------------
  /**
    @brief Returns the installed Splash package version.
    @return Semantic version or an explicit missing metadata string.
  */
  public static string getInstalledVersion()
  {
    const string path = getPath(DATA_REL_PATH,
                                "splash/version.txt");

    if (path.isEmpty() || !isfile(path))
      return "unknown (version metadata missing)";

    string version;
    if (fileToString(path, version) != 0)
      return "unknown (version metadata unreadable)";

    version = strltrim(strrtrim(version, " \t\r\n"), " \t\r\n");
    if (version.isEmpty())
      return "unknown (version metadata missing)";

    return version;
  }

  /** @brief Returns TRUE when valid SemVer metadata is installed. */
  public static bool hasVersionMetadata()
  {
    const string version = getInstalledVersion();
    return parseVersion(version);
  }

  /**
    @brief Resolves a pure SemVer status without project configuration.
    @param installed Installed version.
    @param latest Latest supported version.
    @param obsoleteBefore First obsolete threshold.
    @param deprecatedBefore First deprecated threshold.
  */
  public static eSplashVersionStatus resolveStatus(
    const string &installed, const string &latest,
    const string &obsoleteBefore = "", const string &deprecatedBefore = "")
  {
    if (!parseVersion(installed) || !parseVersion(latest))
      return eSplashVersionStatus::splashVersionUnknown;

    if (compareVersions(installed, latest) >= 0)
      return eSplashVersionStatus::splashVersionCurrent;

    if (deprecatedBefore != "" && parseVersion(deprecatedBefore) &&
        compareVersions(installed, deprecatedBefore) <= 0)
      return eSplashVersionStatus::splashVersionDeprecated;

    if (obsoleteBefore != "" && parseVersion(obsoleteBefore) &&
        compareVersions(installed, obsoleteBefore) <= 0)
      return eSplashVersionStatus::splashVersionObsolete;

    return eSplashVersionStatus::splashVersionOutdated;
  }

  /** @brief Returns whether deprecated use is explicitly allowed. */
  public static bool allowsDeprecatedVersion()
  {
    bool allowed = false;
    paCfgReadValueDflt(getPath(CONFIG_REL_PATH, "config"),
                       "winccoa-tools-pack-splash",
                       "allowDeprecatedVersion", allowed);
    return allowed;
  }

  /** @brief Checks the installed version using project configuration. */
  public static mapping checkInstalledVersion()
  {
    string latest, obsoleteBefore, deprecatedBefore;
    const string configPath = getPath(CONFIG_REL_PATH, "config");

    paCfgReadValueDflt(configPath, "winccoa-tools-pack-splash",
                       "latestVersion", latest);
    paCfgReadValueDflt(configPath, "winccoa-tools-pack-splash",
                       "obsoleteBefore", obsoleteBefore);
    paCfgReadValueDflt(configPath, "winccoa-tools-pack-splash",
                       "deprecatedBefore", deprecatedBefore);

    const string installed = getInstalledVersion();
    if (latest == "")
      latest = installed;

    const eSplashVersionStatus status = resolveStatus(
                                          installed, latest, obsoleteBefore, deprecatedBefore);

    mapping result = makeMapping("status", (int)status,
                                 "allowed", true,
                                 "version", installed,
                                 "latest", latest);

    if (status == eSplashVersionStatus::splashVersionDeprecated)
      result["allowed"] = allowsDeprecatedVersion();

    return result;
  }

  /** @brief Converts a version status to a localized display message. */
  public static string statusMessage(const eSplashVersionStatus status,
                                     const string &installed,
                                     const string &latest)
  {
    switch (status)
    {
    case eSplashVersionStatus::splashVersionUnknown:
      return tr("Splash version metadata is missing or unreadable.");
    case eSplashVersionStatus::splashVersionCurrent:
      return tr("Splash $1 is current.").subst(installed);
    case eSplashVersionStatus::splashVersionOutdated:
      return tr("Splash $1 is outdated. Latest: $2")
             .subst(installed, latest);
    case eSplashVersionStatus::splashVersionObsolete:
      return tr("Splash $1 is obsolete. Please update to $2")
             .subst(installed, latest);
    case eSplashVersionStatus::splashVersionDeprecated:
      return tr("Splash $1 is deprecated and may not be used without override.")
             .subst(installed);
    default:
      return tr("Splash version status is unknown.");
    }
  }

  /** @brief Returns the GitHub releases URL. */
  public static string getReleasesUrl()
  {
    return "https://github.com/winccoa-tools-pack/"
           "winccoa-native-gui-test-framework/releases";
  }

  /** @brief Returns the release activation guidance URL. */
  public static string getDownloadUrl()
  {
    return getReleasesUrl() + "";
  }

  /** @brief Returns the repository changelog URL. */
  public static string getChangelogUrl()
  {
    return "https://github.com/winccoa-tools-pack/"
           "winccoa-native-gui-test-framework/releases";
  }

  /** @brief Returns the repository help and usage URL. */
  public static string getHelpUrl()
  {
    return "https://winccoa-tools-pack.github.io/"
           "winccoa-native-gui-test-framework/";
  }
//@protected members
//@private members
//------------------------------------------------------------------------------
  private static bool parseVersion(const string &version)
  {
    dyn_string parts = strsplit(version, ".");

    if (dynlen(parts) != 3)
      return false;

    for (int i = 1; i <= dynlen(parts); i++)
    {
      if (parts[i].isEmpty() || (string)(int)parts[i] != parts[i])
        return false;
    }

    return true;
  }

  private static int compareVersions(const string &left,
                                     const string &right)
  {
    dyn_string leftParts = strsplit(left, ".");
    dyn_string rightParts = strsplit(right, ".");

    for (int i = 1; i <= 3; i++)
    {
      const int leftPart = (int)leftParts[i];
      const int rightPart = (int)rightParts[i];

      if (leftPart > rightPart)
        return 1;

      if (leftPart < rightPart)
        return -1;
    }

    return 0;
  }
};
