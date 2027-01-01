/**
  @copyright Copyright 2026-2027 winccoa-tools-pack
  SPDX-License-Identifier: MIT
*/



//-----------------------------------------------------------------------------
/** Abstract class to test shapes in a panel.
  @AIgeneratedHelpContent
*/
class GuiTestShape
{

//-----------------------------------------------------------------------------
//@public members
//-----------------------------------------------------------------------------

  //---------------------------------------------------------------------------
  /**
    @brief Sets the accepted pixel difference of size and position.
    @param pixels Largest accepted difference; 0 requires exact geometry.
    @details The setting applies to all shapes until it is changed again.
    @AIgeneratedHelpContent
  */
  public static void setGeometryTolerance(int pixels)
  {
    geometryTolerance = pixels < 0 ? 0 : pixels;
  }

  //---------------------------------------------------------------------------
  /**
    @brief Returns the accepted pixel difference of size and position.
    @return Tolerance in pixels; 2 unless changed by setGeometryTolerance().
    @AIgeneratedHelpContent
  */
  public static int getGeometryTolerance()
  {
    return geometryTolerance;
  }

  //---------------------------------------------------------------------------
  /**
    @brief Checks whether current shape attributes match reference attributes.
    @param referenceAttributes Expected shape attributes.
    @param fails Collected mismatch messages.
    @return 0 when all attributes match, otherwise -1. Exceptions from a
      project-overridden getCurrentAttributes() are reported in fails.
  */
  public int assertAttributes(const mapping &referenceAttributes, dyn_string &fails)
  {
    if (firstTimeCheck)
    {
      throwError(makeError("", PRIO_INFO, ERR_CONTROL, 0, tr("Validate shape $1 of type $2").subst(toString(), testShape.shapeType)));
      firstTimeCheck = false;
    }



    // because some shape getters writes only warning in the log, but the gteValue() function still returns 0
    setThrowErrorAsException(true);

    mapping currentAttributes;

    try
    {
      currentAttributes = this.getCurrentAttributes();
    }
    catch
    {
      setThrowErrorAsException(false);
      fails.append(tr("The shape $1 could not provide current attributes from " +
                      "its wrapper hook.").subst(this.toString()));
      return -1;
    }

    vector <string> attributes = referenceAttributes.keys();

    for (int i = 0; i < attributes.count(); i++)
    {
      const string attribute = attributes.at(i);

      if (!currentAttributes.contains(attribute))
      {
        fails.append(tr("The shape $1 does not contains atribute $2.").subst(this.toString(), attribute));
        continue;
      }

      mixed currentValue = currentAttributes.value(attribute);
      const anytype referencetValue = referenceAttributes.value(attribute);

      if (this.isNull(currentValue) != this.isNull(referencetValue))
      {
        // when current and reference nullity differs
        if (this.isNull(currentValue))
        {
          fails.append(tr("The shape $1 has a null value for attribute $2").subst(this.toString(), attribute));
          continue;
        }

        if (this.isNull(referencetValue))
        {
          fails.append(tr("The reference value for attribute $2 is null on shape $1").subst(attribute, this.toString()));
          continue;
        }
      }

      // Handle special cases for language string types before comparison
      // WinCC OA lang string in saved in JSON as mapping <language, text>
      if (getType(currentValue) == LANGSTRING_VAR && getType(referencetValue) == MAPPING_VAR)
      {
        currentValue = jsonDecode(jsonEncode(currentValue, /*compactMode*/ false))[1];
      }
      else if (getType(currentValue) == DYN_LANGSTRING_VAR && getType(referencetValue) == DYN_ANYTYPE_VAR)
      {
        currentValue = jsonDecode(jsonEncode(currentValue, /*compactMode*/ false));
      }

      if (this.isGeometryWithinTolerance(attribute, currentValue,
                                         referencetValue))
        continue;

      if (currentValue != referencetValue)
      {
        // DebugTN(currentValue, referencetValue, currentValue != referencetValue);
        fails.append("    + " + tr("Current value on the atribute '$1' does not equals with reference value\n").subst(attribute) +
                     "        " + tr("Current: $1").subst(currentValue) + "\n" +
                     "        " + tr("Reference: $1").subst(referencetValue));
      }

    }

    setThrowErrorAsException(false);

    return fails.count() == 0 ? 0 : -1;
  }

  //---------------------------------------------------------------------------
  /**
    @brief Returns a readable shape identifier for logs and assertions.
    @return Shape name with optional name path.
  */
  public string toString()
  {
    string str = this.testShape.name;

    if (!this.testShape.namePath.isEmpty())
      str += "(" + this.testShape.namePath + ")";

    return str;
  }

  //---------------------------------------------------------------------------
  /**
    @brief Shows a temporary visual attention marker for the test shape.
    @param state Visual state indicator, e.g. OK or FAIL.
  */
  public void showAttention(const string &state)
  {

    int x, y;
    getValue(this.testShape, "position", x, y);

    getValue(this.testShape, "refPoint", x, y);
    int w, h;
    getValue(this.testShape, "size", w, h);
    x += w / 2;
    y += h / 2;

    shape panel = this.testShape.shapeType == "PANEL" ? this.testShape : this.testShape.panel;
    shape shEwo = addShape(panel, 8, "AttentionEffect_ewo", "recordInspection");

    if (state == "OK")
      shEwo.color1 = "green";

    int w, h;
    getValue(shEwo, "size", w, h);

    float f;
    getZoomFactor(f, panel.moduleName);
    shEwo.position(x, y);
    shEwo.start();

    if (state == "OK")
      delay(0, 100);
    else
      delay(5);

    removeShape(shEwo);
  }


  //---------------------------------------------------------------------------
  /**
    @brief Returns the current attributes of the wrapped shape.
    @return Mapping containing current shape attributes.
  */
  public mapping getCurrentAttributes() = 0;

//-----------------------------------------------------------------------------
//@protected members
//-----------------------------------------------------------------------------

  /// Holder to real shape.
  protected shape testShape;

  /// TRUE until the shape was logged once by assertAttributes().
  protected bool firstTimeCheck = true;

//-----------------------------------------------------------------------------
//@private members
//-----------------------------------------------------------------------------

  /// Largest accepted pixel difference of size and position attributes.
  private static int geometryTolerance = 2;

  //------------------------------------------------------------------------------
  // Font metrics change the width of auto-sized labels between platforms.
  private bool isGeometryWithinTolerance(const string &attribute,
                                         const anytype &current,
                                         const anytype &reference)
  {
    if (!attribute.startsWith("size.") && !attribute.startsWith("position."))
      return FALSE;

    const int currentType = getType(current);
    const int referenceType = getType(reference);

    if ((currentType != INT_VAR && currentType != FLOAT_VAR) ||
        (referenceType != INT_VAR && referenceType != FLOAT_VAR))
      return FALSE;

    return fabs((float)current - (float)reference) <= geometryTolerance;
  }

  //------------------------------------------------------------------------------
  private bool isNull(const anytype &value)
  {
    const int exprType = getType(value);

    switch (exprType)
    {
      case ANYTYPE_VAR:
      case MIXED_VAR:
        return TRUE;

      default:
        return FALSE;
    }
  }
};
