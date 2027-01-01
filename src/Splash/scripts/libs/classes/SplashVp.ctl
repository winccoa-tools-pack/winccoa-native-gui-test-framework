/**
  @copyright Copyright 2026-2027 winccoa-tools-pack
  SPDX-License-Identifier: MIT
*/



#uses "classes/json/JsonFile"
#uses "classes/splash/SplashTeachMode"
#uses "oaGuiTestShapes"

//--------------------------------------------------------------------------------
/**
  @brief Stores and validates visual reference points (VP) for Splash tests.
  @AIgeneratedHelpContent
*/
class SplashVp
{

  public static bool teachMode = SplashTeachMode::vpUpdatesEnabled(
                                   isDbgFlag("splash.teachMode"), isDbgFlag("splash.teachVpReferences"));
  public static bool keepArtifacts = isDbgFlag("splash.keepArtifacts");
  public static string artifactRunId = keepArtifacts ?
                                       formatTime("%Y%m%d_%H%M%S", getCurrentTime()) :
                                       "";

  //------------------------------------------------------------------------------
  /**
    @brief Configures isolated VP artifact storage.
    @param enabled TRUE to keep generated VPs outside committed references.
    @param runId Optional run directory name.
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

  //------------------------------------------------------------------------------
  /**
    @brief Creates a VP instance for one identifier and shape list.
    @param vpId Identifier of the VP JSON file.
    @param shapes Shapes used for initial VP content creation.
  */
  public SplashVp(string vpId = "", vector<shape> shapes = NULL)
  {
    ignoredAttributes = makeMapping();

    if (!vpId.isEmpty())
    {
      this.id = vpId;
      this.shapes = shapes;
    }
  }

  //------------------------------------------------------------------------------
  /**
    @brief Configures shape-specific attributes to ignore in VP capture and comparison.
    @param ignored Shape names mapped to dynamic attribute names.
  */
  public void setIgnoredAttributes(const mapping &ignored)
  {
    ignoredAttributes = ignored;
  }

  //------------------------------------------------------------------------------
  /**
    @brief Loads VP metadata or creates it from current panel state.
    @return 0 if VP data is valid and available.
  */
  public int init()
  {

    if (this.id.isEmpty())
      throw(makeError("", PRIO_WARNING, ERR_CONTROL, 54, "The VP ID can not be empty".subst()));

    if (shapes.count() <= 0)
      throw(makeError("", PRIO_WARNING, ERR_CONTROL, 54, "The are no shapes defined for VP $1".subst(this.id)));

    JsonFile metaFile = this.getMetaFile();

    if (!metaFile.exists() && !teachMode)
      throwError(makeError("", PRIO_WARNING, ERR_CONTROL, 54, "The VP $1 does not exist and teach mode is off".subst(this.id)));

    if (teachMode)
    {
      throwError(makeError("", PRIO_WARNING, ERR_CONTROL, 0, "The teach mode is active for VP $1, it will be created or updated as needed".subst(this.id)));
      const string fullVpPath = PROJ_PATH + DATA_REL_PATH + this.getMetaRelPath();
      metaFile.setPath(fullVpPath);

      if (!metaFile.exists())
      {
        throwError(makeError("", PRIO_WARNING, ERR_CONTROL, 0, "The VP $1 does not exists, this will be created under $2".subst(this.id, fullVpPath)));
        mkdir(dirName(fullVpPath));

        metaFile.create();
      }

      mapping map;

      for (int i = 0; i < shapes.count(); i++)
      {
        const shape sh = shapes.at(i);
        const string shapeName = getNamePathOfShape(sh);
        mapping attributes = guiTestGetCurrentAttributes(sh);
        filterIgnoredAttributes(shapeName, attributes);
        map[shapeName] = attributes;
      }

      content = makeMapping("id", this.id, "shapes", map);
      metaFile.write(content);
      return 0;
    }


    content.clear();
    metaFile.read(content);

    if (!content.contains("id") || !content.contains("shapes"))
    {
      throw (makeError("", PRIO_WARNING, ERR_CONTROL, 54, "The VP $1 is not valid, it does not contain the required attributes".subst(this.id)));
      return -1;
    }

    if (content.value("id") != this.id)
    {
      throw (makeError("", PRIO_WARNING, ERR_CONTROL, 54, "The VP $1 is not valid, it does not contain the correct ID".subst(this.id)));
      return -1;
    }

    return 0;
  }

  //------------------------------------------------------------------------------
  /**
    @brief Returns the absolute path to the VP metadata JSON file.
    @return VP metadata file path.
  */
  public string getMetaPath()
  {
    return getPath(DATA_REL_PATH, getMetaRelPath());
  }

  //------------------------------------------------------------------------------
  /**
    @brief Returns stored shape attributes from loaded VP content.
    @return Mapping keyed by shape path.
  */
  public mapping getShapesAndAttributes()
  {
    mapping vpShapes = content.value("shapes");

    for (uint i = 0; i < vpShapes.count(); i++)
    {
      const string shapeName = vpShapes.keyAt(i);
      mapping attributes = vpShapes.value(shapeName);
      filterIgnoredAttributes(shapeName, attributes);
      vpShapes[shapeName] = attributes;
    }

    return vpShapes;
  }

  //------------------------------------------------------------------------------
  /**
    @brief Removes configured dynamic attributes from a shape mapping.
    @param shapeName Shape name used as the exclusion key.
    @param attributes Shape attribute mapping modified in place.
  */
  public static mapping applyIgnoredAttributes(const mapping &attributes,
      const string &shapeName,
      const mapping &ignored)
  {
    mapping result = attributes;
    dyn_string excludedShapes;
    dynAppend(excludedShapes, "*");
    dynAppend(excludedShapes, shapeName);

    for (int i = 1; i <= dynlen(excludedShapes); i++)
    {
      if (!ignored.contains(excludedShapes[i]))
        continue;

      dyn_string excludedAttributes = ignored.value(excludedShapes[i]);

      for (int j = 1; j <= dynlen(excludedAttributes); j++)
        mappingRemove(result, excludedAttributes[j]);
    }

    return result;
  }

  //------------------------------------------------------------------------------
  /**
    @brief Applies shape-specific ignored attributes to an instance attribute mapping.
  */
  protected void filterIgnoredAttributes(const string &shapeName,
                                         mapping &attributes)
  {
    attributes = applyIgnoredAttributes(attributes, shapeName,
                                        ignoredAttributes);
  }

  //------------------------------------------------------------------------------
  /**
    @brief Creates a JsonFile handle for the VP metadata file.
    @return Configured JsonFile instance.
  */
  protected JsonFile getMetaFile()
  {
    JsonFile vpFile = JsonFile(this.getMetaPath());
    return vpFile;
  }


  /** In-memory VP content with id and shapes entries. */
  mapping content;
  /** VP identifier. */
  protected string id;
  /** Shapes used to build or validate VP content. */
  protected vector<shape> shapes;
  /** Shape-specific attributes excluded from VP capture and comparison. */
  protected mapping ignoredAttributes;


  //------------------------------------------------------------------------------
  /**
    @brief Returns VP metadata path relative to DATA_REL_PATH.
    @return Relative VP JSON path.
  */
  protected string getMetaRelPath()
  {
    if (keepArtifacts)
      return "splash/artifacts/" + artifactRunId + "/vps/" +
             this.id + ".json";

    return "splash/VPs/" + this.id + ".json";
  }
};