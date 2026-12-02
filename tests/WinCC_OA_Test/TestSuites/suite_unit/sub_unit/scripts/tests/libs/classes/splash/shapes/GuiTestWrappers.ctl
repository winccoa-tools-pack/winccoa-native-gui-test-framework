/**
  @file scripts/tests/libs/classes/splash/shapes/GuiTestWrappers.ctl
  @test Unit tests for the Base and end class pairs of the shape wrappers.
  @copyright MIT
  @AIgeneratedHelpContent
*/

#uses "classes/oaTest/OaTest"
#uses "classes/splash/shapes/GuiTestLabel"
#uses "classes/splash/shapes/GuiTestPushButton"
#uses "classes/splash/shapes/GuiTestShape"
#uses "classes/splash/shapes/GuiTestTextField"

/**
  @brief Tests that every shape wrapper has a Base class and an end class.
  @AIgeneratedHelpContent
*/
class TstGuiTestWrappers : OaTest
{
  //@public members

  /**
    @test Every GuiTestXxxBase.ctl has a matching end class file.
    @AIgeneratedHelpContent
  */
  public int testEveryBaseHasEndClass()
  {
    dyn_string baseFiles = getFileNames(getShapesDir(), "GuiTest*Base.ctl");
    this.assertGreater(baseFiles.count(), 0, "Base class files found");

    for (int i = 1; i <= baseFiles.count(); i++)
    {
      const string endName = substr(baseFiles[i], 0, strlen(baseFiles[i]) - 8);
      this.assertTrue(isfile(getShapesDir() + endName + ".ctl"),
                      "End class file for " + baseFiles[i]);
    }

    return 0;
  }

  /**
    @test Every end class file derives from its Base class.
    @AIgeneratedHelpContent
  */
  public int testEndClassesDeriveFromBase()
  {
    dyn_string files = getFileNames(getShapesDir(), "GuiTest*.ctl");
    int endClasses = 0;

    for (int i = 1; i <= files.count(); i++)
    {
      const string name = substr(files[i], 0, strlen(files[i]) - 4);

      if (name == "GuiTestShape" || name.endsWith("Base"))
        continue;

      endClasses++;
      const string content = readFile(getShapesDir() + files[i]);
      this.assertTrue(strpos(content, "class " + name + " : " + name + "Base")
                      >= 0, name + " derives from " + name + "Base");
      this.assertTrue(strpos(content, "#uses \"classes/splash/shapes/" + name +
                             "Base\"") >= 0, name + " uses its Base class");
      this.assertTrue(isfile(getShapesDir() + name + "Base.ctl"),
                      name + " has a Base class file");
    }

    this.assertGreater(endClasses, 0, "End class files found");
    return 0;
  }

  /**
    @test Every Base class implements getCurrentAttributes().
    @AIgeneratedHelpContent
  */
  public int testBaseClassesHoldTheAttributes()
  {
    dyn_string baseFiles = getFileNames(getShapesDir(), "GuiTest*Base.ctl");

    for (int i = 1; i <= baseFiles.count(); i++)
    {
      const string content = readFile(getShapesDir() + baseFiles[i]);
      this.assertTrue(strpos(content, "getCurrentAttributes()") >= 0,
                      baseFiles[i] + " provides the attributes");
    }

    return 0;
  }

  /**
    @test End classes can be created and share the base class API.
    @AIgeneratedHelpContent
  */
  public int testEndClassesAreCreatable()
  {
    shape noShape;
    GuiTestLabel label = GuiTestLabel(noShape);
    GuiTestPushButton button = GuiTestPushButton(noShape);
    GuiTestTextField field = GuiTestTextField(noShape);

    this.assertEqual(classInfo(label).name, "GuiTestLabel", "Label class");
    this.assertEqual(classInfo(button).name, "GuiTestPushButton",
                     "Push button class");
    this.assertEqual(classInfo(field).name, "GuiTestTextField",
                     "Text field class");
    return 0;
  }

  /**
    @test The tolerance setting is shared by all wrappers.
    @AIgeneratedHelpContent
  */
  public int testToleranceIsSharedThroughEndClasses()
  {
    const int saved = GuiTestShape::getGeometryTolerance();

    GuiTestLabel::setGeometryTolerance(7);
    this.assertEqual(GuiTestPushButton::getGeometryTolerance(), 7,
                     "Setting through one end class is visible in another");
    GuiTestShape::setGeometryTolerance(saved);
    return 0;
  }

  //@protected members

  //@private members

  private string getShapesDir()
  {
    return dirName(getPath(LIBS_REL_PATH,
                           "classes/splash/shapes/GuiTestShape.ctl"));
  }

  private string readFile(const string &path)
  {
    string content;
    fileToString(path, content);
    return content;
  }
};

void main(...)
{
  va_list list;
  int count = va_start(list);
  TstGuiTestWrappers test;
  test.cla.readArguments(list, count);
  va_end(list);

  test.startAll();
}
