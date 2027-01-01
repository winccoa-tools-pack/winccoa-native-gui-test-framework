/**
  @copyright Copyright 2026-2027 winccoa-tools-pack
  SPDX-License-Identifier: MIT
*/

#uses "classes/splash/shapes/GuiTestShape"

//-----------------------------------------------------------------------------
/** ComboBox shape
*/
class GuiTestComboBoxBase : GuiTestShape
{
//-----------------------------------------------------------------------------
//@public members
//-----------------------------------------------------------------------------
  //---------------------------------------------------------------------------
  /**
    @brief Creates a wrapper for one panel shape instance.
    @param testShape Shape object to inspect and validate.
  */
  public GuiTestComboBoxBase(const shape/*<"???">*/ &testShape)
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

    anytype visible, enabled, updatesEnabled, editable;
    anytype x, y, w, h, itemCount, selectedPos;
    anytype selectedText, text;

    getValue(this.testShape,
             "visible", visible,
             "enabled", enabled,
             "position", x, y,
             "size", w, h,
             "updatesEnabled", updatesEnabled,
             "itemCount", itemCount,
             "selectedPos", selectedPos,
             "editable", editable,
             "selectedText", selectedText,
             "text", text);

    return makeMapping(
             "visible", visible,
             "enabled", enabled,
             "position.x", x,
             "position.y", y,
             "size.w", w,
             "size.h", h,
             "updatesEnabled", updatesEnabled,
             "itemCount", itemCount,
             "selectedPos", selectedPos,
             "editable", editable,
             "selectedText", selectedText,
             "text", text
           );
  }

};
