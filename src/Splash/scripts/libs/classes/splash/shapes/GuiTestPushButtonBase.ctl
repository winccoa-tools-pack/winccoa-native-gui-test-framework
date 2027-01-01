/**
  @copyright Copyright 2026-2027 winccoa-tools-pack
  SPDX-License-Identifier: MIT
*/

#uses "classes/splash/shapes/GuiTestShape"

//-----------------------------------------------------------------------------
/** Push Button shape
*/
class GuiTestPushButtonBase : GuiTestShape
{
//-----------------------------------------------------------------------------
//@public members
//-----------------------------------------------------------------------------
  //---------------------------------------------------------------------------
  /**
    @brief Creates a wrapper for one panel shape instance.
    @param testShape Shape object to inspect and validate.
  */
  public GuiTestPushButtonBase(const shape/*<"PUSH_BUTTON">*/ &testShape)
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

    anytype visible, enabled, x, y, w, h,

            toggleState, updatesEnabled,
            buttonType,
            borderStyle, fill, textPosition,
            text;

    getValue(this.testShape,
             "visible", visible,
             "enabled", enabled,
             "position", x, y,
             "size", w, h,

             "toggleState", toggleState,
             "updatesEnabled", updatesEnabled,
             "buttonType", buttonType,
             "borderStyle", borderStyle,
             "fill", fill,
             "textPosition", textPosition,
             "text", text);

    if (fill.startsWith("[pattern"))
    {
      fill = makeUnixPath(fill);

      strreplace(fill, makeUnixPath(WINCCOA_PATH), "WINCCOA_PATH/");
      strreplace(fill, makeUnixPath(PROJ_PATH), "PROJ_PATH/");
      // TODO check if we shall ignore sub projects too
    }

    return makeMapping(
             "visible", visible,
             "enabled", enabled,
             "position.x", x,
             "position.y", y,
             "size.w", w,
             "size.h", h,

             "toggleState", toggleState,
             "updatesEnabled", updatesEnabled,
             "buttonType", buttonType,
             "borderStyle", borderStyle,
             "fill", fill,
             "textPosition", textPosition,
             "text", text
           );
  }

};
