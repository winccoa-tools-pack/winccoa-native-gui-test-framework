/**
  @copyright Copyright 2026-2027 winccoa-tools-pack
  SPDX-License-Identifier: MIT
*/

#uses "classes/splash/shapes/GuiTestShape"

//-----------------------------------------------------------------------------
/** Rectangle shape
*/
class GuiTestRectangleBase : GuiTestShape
{
//-----------------------------------------------------------------------------
//@public members
//-----------------------------------------------------------------------------
  //---------------------------------------------------------------------------
  /**
    @brief Creates a wrapper for one panel shape instance.
    @param testShape Shape object to inspect and validate.
  */
  public GuiTestRectangleBase(const shape/*<"???">*/ &testShape)
  {
    this.testShape = testShape;
  }

  //---------------------------------------------------------------------------
  /** Returns current values of usefull attributes.
    @return Mapping with current shape attributes.
    @note key must be string and values string|number|bools
  */
  public mapping getCurrentAttributes()
  {

    anytype visible, enabled, armed, selected;
    anytype x, y, w, h;
    anytype border, borderStyle, dashBackCol, fill;

    getValue(this.testShape,
             "visible", visible,
             "enabled", enabled,
             "position", x, y,
             "size", w, h,
             "armed", armed,
             "border", border,
             "borderStyle", borderStyle,
             "dashBackCol", dashBackCol,
             "fill", fill,
             "selected", selected);

    if (fill.startsWith("[pattern"))
    {
      fill = makeUnixPath(fill);

      strreplace(fill, makeUnixPath(WINCCOA_PATH), "WINCCOA_PATH/");
      strreplace(fill, makeUnixPath(PROJ_PATH), "PROJ_PATH/"); // sub projects ignored
    }

    return makeMapping(
             "visible", visible,
             "enabled", enabled,
             "position.x", x,
             "position.y", y,
             "size.w", w,
             "size.h", h,
             "armed", armed,
             "border", border,
             "borderStyle", borderStyle,
             "dashBackCol", dashBackCol,
             "fill", fill,
             "selected", selected
           );
  }

};
