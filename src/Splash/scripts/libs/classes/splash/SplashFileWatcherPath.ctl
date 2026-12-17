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

  /**
    @brief Collects a directory and all recursively nested subdirectories.
    @param path Root directory in native or Unix format.
    @return Normalized Unix directory paths, or an empty dyn_string.
    @AIgeneratedHelpContent
  */
  public static dyn_string collectDirectories(const string &path)
  {
    const string normalized = normalizeDirectory(path);

    if (normalized == "")
      return makeDynString();

    const string nativePath = makeNativePath(normalized);

    if (!isdir(nativePath))
      return makeDynString();

    dyn_string directories = makeDynString(normalized);
    dyn_string children = getFileNames(nativePath, "*", FILTER_DIRS);

    for (int i = 1; i <= dynlen(children); i++)
    {
      if (children[i] == "." || children[i] == "..")
        continue;

      dyn_string nested = collectDirectories(normalized + children[i]);

      for (int j = 1; j <= dynlen(nested); j++)
        directories.append(nested[j]);
    }

    return directories;
  }

//@protected functions

//@private functions

};