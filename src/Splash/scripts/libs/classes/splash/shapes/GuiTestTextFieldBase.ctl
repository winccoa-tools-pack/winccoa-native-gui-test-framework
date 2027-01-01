/**
  @copyright Copyright 2026-2027 winccoa-tools-pack
  SPDX-License-Identifier: MIT
*/

#uses "classes/splash/shapes/GuiTestShape"

//-----------------------------------------------------------------------------
/** Text Field shape
*/
class GuiTestTextFieldBase : GuiTestShape
{
  public GuiTestTextFieldBase(const shape/*<"TEXT_FIELD">*/ &testShape)
  {
    this.testShape = testShape;
  }

  public mapping getCurrentAttributes()
  {

    anytype visible, enabled;
    anytype x, y, w, h;

    anytype max, min, text;
    anytype borderStyle, format;
    anytype updatesEnabled, editable;

    getValue(this.testShape,
             "visible", visible,
             "enabled", enabled,
             "position", x, y,
             "size", w, h,

             "max", max,
             "min", min,
             "text", text,
             "updatesEnabled", updatesEnabled,
             "borderStyle", borderStyle,
             "editable", editable,
             "format", format);

    return makeMapping(
             "visible", visible,
             "enabled", enabled,
             "position.x", x,
             "position.y", y,
             "size.w", w,
             "size.h", h,

             "max", max,
             "min", min,
             "text", text,
             "updatesEnabled", updatesEnabled,
             "borderStyle", borderStyle,
             "editable", editable,
             "format", format
           );
  }
};
