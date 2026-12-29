/**
  @file $relPath
  @copyright MIT
  @brief Real tests for classes/splash/shapes/GuiTestTextField.ctl.
  @test Verifies the shape wrapper library can create and validate a live TEXT_FIELD shape.
  @AIgeneratedHelpContent
*/

#uses "panel"
#uses "classes/oaTest/OaTest"
#uses "classes/splash/shapes/GuiTestTextField"

//------------------------------------------------------------------------------
/**
  @brief Real tests for GuiTestTextField.
  @AIgeneratedHelpContent
*/
class TstGuiTestTextField : OaTest
{
//-----------------------------------------------------------------------------
//@public members
//-----------------------------------------------------------------------------
  public int setUp()
  {
    if (OaTest::setUp() != 0)
      return -1;

    GuiTestTextField::testHookMode = 0;

    ModuleOnWithPanel("shapesTestModule", -1, -1, 600, 450, 2, 2, "",
                      "shapesTest.pnl", "shapesTestPanel", makeDynString());

    while (isPanelOpen("shapesTestPanel", "shapesTestModule") == false)
      delay(0.100);

    testShape = addShape("shapesTestModule", "shapesTestPanel", 1,
                         "TEXT_FIELD", "testextField");

    this.assertTrue(testShape != 0, "Expected a shape to be created");
    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test Verifies the wrapper library resolves and the live shape is available.
  */
  public int testLibraryIsAvailable()
  {
    this.assertTrue(testShape != 0, "Expected a live shape instance");
    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test Verifies the wrapper exposes the core shape attributes that must remain valid.
  */
  public int testAttributes()
  {
    GuiTestTextField::testHookMode = 0;
    this.assertEqual(testShape.name(), "testextField",
                     "Expected shape name to match the generated test name");

    setThrowErrorAsException(true);
    testShape.position(10, 20);
    setValue(testShape, "size", 100, 200);
    setThrowErrorAsException(false);

    GuiTestTextField wrapper = GuiTestTextField(testShape);
    const mapping current = wrapper.getCurrentAttributes();

    this.assertFalse(current.contains("projectCode"),
                     "The default mapping has no project-specific attribute");
    this.assertTrue(current.contains("visible"), "Expected visible attribute");
    this.assertTrue(current.contains("enabled"), "Expected enabled attribute");
    this.assertTrue(current.contains("position.x"), "Expected position.x attribute");
    this.assertTrue(current.contains("position.y"), "Expected position.y attribute");
    this.assertTrue(current.contains("size.w"), "Expected size.w attribute");
    this.assertTrue(current.contains("size.h"), "Expected size.h attribute");

    this.assertEqual(current.value("position.x"), 10,
                     "Expected wrapper to read the x-position");
    this.assertEqual(current.value("position.y"), 20,
                     "Expected wrapper to read the y-position");
    this.assertEqual(current.value("size.w"), 100,
                     "Expected wrapper to read the width");
    this.assertEqual(current.value("size.h"), 200,
                     "Expected wrapper to read the height");

    testShape.visible(FALSE);
    this.assertEqual(wrapper.getCurrentAttributes().value("visible"), false,
                     "Expected visible state to toggle off");

    testShape.visible(true);
    this.assertEqual(wrapper.getCurrentAttributes().value("visible"), true,
                     "Expected visible state to toggle on");

    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test A project shadow can add and normalize wrapper attributes.
    @AIgeneratedHelpContent
  */
  public int testProjectHookAddsAndNormalizesAttributes()
  {
    GuiTestTextField::testHookMode = 1;
    testShape.text("HOOK INPUT");

    GuiTestTextField wrapper = GuiTestTextField(testShape);
    const mapping current = wrapper.getCurrentAttributes();

    this.assertEqual(current.value("text"), "hook input",
                     "The project hook normalizes the text value");
    this.assertEqual(current.value("projectCode"), "test-project",
                     "The project hook adds its custom attribute");

    dyn_string fails;
    const int result = wrapper.assertAttributes(
                         makeMapping("text", "hook input",
                                     "projectCode", "test-project"), fails);
    this.assertEqual(result, 0,
                     "The customized mapping remains VP-comparable");
    this.assertEqual(fails.count(), 0, "The customized VP has no mismatches");

    GuiTestTextField::testHookMode = 0;
    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test A hook exception becomes an attribute validation failure.
    @AIgeneratedHelpContent
  */
  public int testProjectHookFailureIsReportedByAssertion()
  {
    GuiTestTextField::testHookMode = 2;
    GuiTestTextField wrapper = GuiTestTextField(testShape);
    dyn_string fails;

    const int result = wrapper.assertAttributes(
                         makeMapping("visible", TRUE), fails);

    this.assertEqual(result, -1, "A failing hook fails shape validation");
    this.assertEqual(fails.count(), 1, "One hook failure is reported");

    if (fails.count() > 0)
      this.assertTrue(strpos(fails[1], "wrapper hook") >= 0,
                      "Failure explains that the wrapper hook failed");

    GuiTestTextField::testHookMode = 0;
    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @brief Cleanup after tests complete.
    @return Return code from OaTest::tearDown().
  */
  public int tearDown()
  {
    return OaTest::tearDown();
  }

//-----------------------------------------------------------------------------
//@protected members
//-----------------------------------------------------------------------------

//-----------------------------------------------------------------------------
//@private members
//-----------------------------------------------------------------------------
  private shape<"TEXT_FIELD"> testShape;
};

//------------------------------------------------------------------------------
void main(...)
{
  va_list list;
  int count = va_start(list);
  TstGuiTestTextField test;
  test.cla.readArguments(list, count);
  va_end(list);

  test.startAll();

  exit(0);
}

