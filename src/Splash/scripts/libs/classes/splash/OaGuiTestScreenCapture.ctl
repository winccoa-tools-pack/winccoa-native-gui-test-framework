/**
  @copyright Copyright 2026-2027 winccoa-tools-pack
  SPDX-License-Identifier: MIT
*/

// $License: NOLICENSE
//--------------------------------------------------------------------------------
/**
  @file $relPath
  @copyright $copyright
  @author atw12ru2
*/

//--------------------------------------------------------------------------------
// Libraries used (#uses)

//--------------------------------------------------------------------------------
// Variables and Constants

//--------------------------------------------------------------------------------
/**
  @brief Captures screenshots from the current test panel.
  @AIgeneratedHelpContent
*/
class OaGuiTestScreenCapture
{
//--------------------------------------------------------------------------------
//@public members
//--------------------------------------------------------------------------------
  /** Active panel shape used for capture requests. */
  public shape/*<"PANEL">*/ currentPanel = 0;

  /** Opt-in run artifact mode; enabled by -dbg splash.keepArtifacts. */
  public static bool keepArtifacts = isDbgFlag("splash.keepArtifacts");

  /** Run-specific artifact directory name. */
  public static string artifactRunId = keepArtifacts ?
                                       formatTime("%Y%m%d_%H%M%S", getCurrentTime()) :
                                       "";

  //------------------------------------------------------------------------------
  /**
    @brief Enables or disables run artifact mode for tests and tools.
    @param enabled TRUE to keep artifacts outside normal reference directories.
    @param runId Optional run directory name; empty creates a timestamp ID.
  */
  public static void setArtifactMode(const bool enabled,
                                     const string runId = "")
  {
    keepArtifacts = enabled;

    if (!enabled)
    {
      artifactRunId = "";
      return;
    }

    artifactRunId = runId;

    if (artifactRunId.isEmpty())
      artifactRunId = formatTime("%Y%m%d_%H%M%S", getCurrentTime());
  }

  /**
    @brief Returns the currently active run artifact directory name.
    @return Run ID or an empty string in normal mode.
  */
  public static string getArtifactRunId()
  {
    return artifactRunId;
  }

  //------------------------------------------------------------------------------
  /** The Default Constructor.
    @param testCaseId Relative test case path for capture storage.
  */
  public OaGuiTestScreenCapture(const string testCaseId = "")
  {
    this.testCaseId = testCaseId;
  }

  //------------------------------------------------------------------------------
  /**
    @brief Deletes all captures for the current test case.
  */
  public void clearCaptures()
  {
    rmdir(this.getImagesDir(), true);

    if (keepArtifacts)
      return;

    string rootDir = dirName(this.getImagesDir());
    dyn_string rootCaptures = getFileNames(rootDir);

    for (int i = 1; i <= rootCaptures.count(); i++)
    {
      remove(rootDir + rootCaptures[i]);
    }
  }

  //------------------------------------------------------------------------------
  /**
    @brief Stores a screenshot of the current panel.
    @param suffix File name suffix, for example latest-success.
  */
  public void takeScreen(const string &suffix)
  {
    if (!hasPanel())
      return;

    if (!isdir(getImagesDir()))
      mkdir(getImagesDir());

    imagePath = getImagesDir() + suffix + ".png";

    if (isfile(imagePath))
      remove(imagePath);

    setValue(currentPanel, "imageToFile",  imagePath);
  }

  //------------------------------------------------------------------------------
  /**
    @brief Stores a screenshot and a JSON file that describes it.
    @details Both files share the base name: name.png and name.json. The JSON
    file is written even if no panel is available for the screenshot.
    @param name File name without extension, for example failure-001.
    @param metadata Key/value pairs written to the JSON file.
    @return TRUE if the screenshot was stored.
    @AIgeneratedHelpContent
  */
  public bool takeScreenWithMetadata(const string &name,
                                     const mapping &metadata)
  {
    const bool hasImage = hasPanel();

    if (hasImage)
      takeScreen(name);

    if (!isdir(getImagesDir()))
      mkdir(getImagesDir());

    mapping meta = metadata;
    meta["image"] = hasImage ? name + ".png" : "";

    file f = fopen(getImagesDir() + name + ".json", "w");

    if (f != 0)
    {
      fputs(jsonEncode(meta, false), f);
      fclose(f);
    }

    return hasImage;
  }

  //------------------------------------------------------------------------------
  /**
    @brief Writes a run manifest for the current test case.
    @param metadata Workflow data such as validation and VP entries.
  */
  public void writeManifest(const mapping &metadata)
  {
    if (!keepArtifacts)
      return;

    if (!isdir(getImagesDir()))
      mkdir(getImagesDir());

    mapping manifest = metadata;
    manifest["testCaseId"] = testCaseId;
    manifest["runId"] = keepArtifacts ? artifactRunId : "";

    file f = fopen(getImagesDir() + "manifest.json", "w");

    if (f != 0)
    {
      fputs(jsonEncode(manifest, false), f);
      fclose(f);
    }
  }

  //------------------------------------------------------------------------------
  /**
    @brief Logs the latest capture path as an informational message.
  */
  public void printLastLocation()
  {
    throwError(makeError("", PRIO_INFO, ERR_CONTROL, 0, tr("Current panel has been captured into $1").subst(imagePath)));
  }

  //------------------------------------------------------------------------------
  /**
    @brief Checks whether a panel is available for screenshots.
    @details shapeExists() exists only in UI managers; CTRL managers have no
    screen and therefore no panel.
    @return TRUE if currentPanel is an existing panel.
    @AIgeneratedHelpContent
  */
  public bool hasPanel()
  {
    return isFunctionDefined("shapeExists") && shapeExists(currentPanel);
  }


//--------------------------------------------------------------------------------
//@protected members
//--------------------------------------------------------------------------------
  /** Relative test case path used to organize captures. */
  protected string testCaseId;
  /** Absolute path of the latest created image. */
  protected string imagePath;

  //------------------------------------------------------------------------------
  /**
    @brief Returns the capture directory for the current test case.
    @return Absolute directory path.
  */
  protected string getImagesDir()
  {
    if (keepArtifacts)
      return PROJ_PATH + DATA_REL_PATH + "splash/artifacts/" + artifactRunId +
             "/captures/" + testCaseId + "/";

    return PROJ_PATH + DATA_REL_PATH + "splash/captures/" + testCaseId + "/";
  }

//--------------------------------------------------------------------------------
//@private members
//--------------------------------------------------------------------------------

};
