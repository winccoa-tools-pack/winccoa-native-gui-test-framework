/**
  @file $relPath
  @brief Path normalization for Splash file-system watcher directories.
  @copyright MIT
  @AIgeneratedHelpContent
*/

/**
  @brief Normalizes watcher directories for recursive path operations.
  @AIgeneratedHelpContent
*/
class SplashFileWatcherPath
{
//@public members

//@protected members

//@private members

//@public functions

  /**
    @brief Converts separators to Unix form and ensures a trailing slash.
    @param path Native or Unix directory path.
    @return Normalized Unix directory path, or empty for an empty input.
    @AIgeneratedHelpContent
  */
  public static string normalizeDirectory(const string &path)
  {
    if (path == "")
      return "";

    string normalized = makeUnixPath(path);

    while (normalized.endsWith("//"))
      normalized.chop(1);

    if (!normalized.endsWith("/"))
      normalized += "/";

    return normalized;
  }

//@protected functions

//@private functions

};