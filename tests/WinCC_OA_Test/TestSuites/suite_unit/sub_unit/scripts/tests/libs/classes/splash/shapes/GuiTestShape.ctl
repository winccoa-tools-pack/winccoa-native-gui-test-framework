/**
  @file scripts/tests/libs/classes/splash/shapes/GuiTestShape.ctl
  @test Unit tests for the geometry tolerance of GuiTestShape.
  @copyright MIT
  @AIgeneratedHelpContent
*/

#uses "classes/oaTest/OaTest"
#uses "classes/splash/shapes/GuiTestShape"

/**
  @brief Shape wrapper that returns fixed attributes instead of reading a shape.
  @AIgeneratedHelpContent
*/
class GuiTestShapeProbe : GuiTestShape
{
  //@public members

  /**
    @brief Creates a probe with fixed current attributes.
    @param currentAttributes Attributes returned by getCurrentAttributes().
    @AIgeneratedHelpContent
  */
  public GuiTestShapeProbe(const mapping &currentAttributes)
  {
    this.currentAttributes = currentAttributes;
    this.firstTimeCheck = false;
  }

  /**
    @brief Returns the fixed attributes.
    @return Attributes given to the constructor.
    @AIgeneratedHelpContent
  */
  public mapping getCurrentAttributes()
  {
    return currentAttributes;
  }

  /**
    @brief Returns a fixed name because the probe has no shape.
    @return Probe name.
    @AIgeneratedHelpContent
  */
  public string toString()
  {
    return "probe";
  }

  //@protected members

  //@private members

  private mapping currentAttributes;
};

/**
  @brief Tests the geometry tolerance of the attribute comparison.
  @AIgeneratedHelpContent
*/
class TstGuiTestShape : OaTest
{
  //@public members

  /**
    @test The default tolerance is two pixels.
    @AIgeneratedHelpContent
  */
  public int testDefaultTolerance()
  {
    this.assertEqual(GuiTestShape::getGeometryTolerance(), 2,
                     "Default tolerance");
    return 0;
  }

  /**
    @test A negative tolerance is stored as zero.
    @AIgeneratedHelpContent
  */
  public int testToleranceSetterAndGetter()
  {
    const int saved = GuiTestShape::getGeometryTolerance();

    GuiTestShape::setGeometryTolerance(5);
    this.assertEqual(GuiTestShape::getGeometryTolerance(), 5, "Set tolerance");
    GuiTestShape::setGeometryTolerance(-3);
    this.assertEqual(GuiTestShape::getGeometryTolerance(), 0,
                     "Negative becomes zero");
    GuiTestShape::setGeometryTolerance(saved);
    return 0;
  }

  /**
    @test Size and position within the tolerance match the reference.
    @AIgeneratedHelpContent
  */
  public int testGeometryWithinTolerance()
  {
    dyn_string fails;
    GuiTestShapeProbe probe = GuiTestShapeProbe(
                                makeMapping("size.w", 102, "size.h", 18,
                                            "position.x", 8, "position.y", 12));
    const int rc = probe.assertAttributes(
                     makeMapping("size.w", 100, "size.h", 20,
                                 "position.x", 10, "position.y", 10), fails);

    this.assertEqual(rc, 0, "Return code within tolerance");
    this.assertEqual(fails.count(), 0, "No mismatch within tolerance");
    return 0;
  }

  /**
    @test A difference above the tolerance is reported with the attribute.
    @AIgeneratedHelpContent
  */
  public int testGeometryBeyondTolerance()
  {
    dyn_string fails;
    GuiTestShapeProbe probe = GuiTestShapeProbe(
                                makeMapping("size.w", 103, "position.x", 10));
    const int rc = probe.assertAttributes(
                     makeMapping("size.w", 100, "position.x", 10), fails);

    this.assertEqual(rc, -1, "Return code beyond tolerance");
    this.assertEqual(fails.count(), 1, "Exactly one mismatch");
    this.assertTrue(fails.count() > 0 && strpos(fails[1], "size.w") >= 0,
                    "Mismatch names the attribute");
    return 0;
  }

  /**
    @test Tolerance zero requires exact geometry.
    @AIgeneratedHelpContent
  */
  public int testZeroToleranceIsExact()
  {
    const int saved = GuiTestShape::getGeometryTolerance();
    GuiTestShape::setGeometryTolerance(0);

    dyn_string exactFails;
    GuiTestShapeProbe exact = GuiTestShapeProbe(makeMapping("size.w", 100));
    const mapping reference = makeMapping("size.w", 100);
    const int exactRc = exact.assertAttributes(reference, exactFails);

    dyn_string offFails;
    GuiTestShapeProbe off = GuiTestShapeProbe(makeMapping("size.w", 101));
    const int offRc = off.assertAttributes(makeMapping("size.w", 100), offFails);

    GuiTestShape::setGeometryTolerance(saved);
    this.assertEqual(exactRc, 0, "Exact geometry matches");
    this.assertEqual(offRc, -1, "One pixel differs");
    return 0;
  }

  /**
    @test A wider tolerance accepts larger differences.
    @AIgeneratedHelpContent
  */
  public int testWiderTolerance()
  {
    const int saved = GuiTestShape::getGeometryTolerance();
    GuiTestShape::setGeometryTolerance(10);

    dyn_string fails;
    GuiTestShapeProbe probe = GuiTestShapeProbe(makeMapping("size.w", 110));
    const int rc = probe.assertAttributes(makeMapping("size.w", 100), fails);

    GuiTestShape::setGeometryTolerance(saved);
    this.assertEqual(rc, 0, "Ten pixels accepted");
    return 0;
  }

  /**
    @test Float coordinates are compared with the tolerance as well.
    @AIgeneratedHelpContent
  */
  public int testFloatGeometry()
  {
    dyn_string fails;
    GuiTestShapeProbe probe = GuiTestShapeProbe(
                                makeMapping("position.x", 10.5));
    const int rc = probe.assertAttributes(makeMapping("position.x", 11), fails);

    this.assertEqual(rc, 0, "Float within tolerance");
    return 0;
  }

  /**
    @test Attributes other than size and position are compared exactly.
    @AIgeneratedHelpContent
  */
  public int testOtherAttributesAreExact()
  {
    dyn_string fails;
    GuiTestShapeProbe probe = GuiTestShapeProbe(
                                makeMapping("toggleState", 1, "other.w", 101));
    const int rc = probe.assertAttributes(
                     makeMapping("toggleState", 2, "other.w", 100), fails);

    this.assertEqual(rc, -1, "Return code");
    this.assertEqual(fails.count(), 2, "Both attributes mismatch");
    return 0;
  }

  /**
    @test A reference attribute that the shape does not provide is reported.
    @AIgeneratedHelpContent
  */
  public int testMissingAttribute()
  {
    dyn_string fails;
    GuiTestShapeProbe probe = GuiTestShapeProbe(makeMapping("size.w", 100));
    const int rc = probe.assertAttributes(
                     makeMapping("size.w", 100, "size.h", 20), fails);

    this.assertEqual(rc, -1, "Return code");
    this.assertEqual(fails.count(), 1, "One missing attribute");
    this.assertTrue(fails.count() > 0 && strpos(fails[1], "size.h") >= 0,
                    "Message names the attribute");
    return 0;
  }

  //@protected members

  //@private members
};

void main(...)
{
  va_list list;
  int count = va_start(list);
  TstGuiTestShape test;
  test.cla.readArguments(list, count);
  va_end(list);

  test.startAll();
}
