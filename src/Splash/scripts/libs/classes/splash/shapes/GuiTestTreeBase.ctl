/**
  @copyright Copyright 2026-2027 winccoa-tools-pack
  SPDX-License-Identifier: MIT
*/

#uses "classes/splash/shapes/GuiTestShape"

//-----------------------------------------------------------------------------
/** Tree shape
*/
class GuiTestTreeBase : GuiTestShape
{
//-----------------------------------------------------------------------------
//@public members
//-----------------------------------------------------------------------------
  //---------------------------------------------------------------------------
  /**
    @brief Creates a wrapper for one panel shape instance.
    @param testShape Shape object to inspect and validate.
  */
  public GuiTestTreeBase(const shape/*<"???">*/ &testShape)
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

    anytype visible, enabled;
    anytype x, y, w, h;
    anytype lineWidth, midLineWidth, treeStepSize;
    anytype updatesEnabled, itemsExpandable, headerHidden, rootIsDecorated, sortingEnabled; //, uniformRowHeights;
    anytype uniformRowHeights;
    anytype layoutDirection, selectionBehavior, selectionMode;

    getValue(this.testShape,
             "visible", visible,
             "enabled", enabled,
             "position", x, y,
             "size", w, h,
             "updatesEnabled", updatesEnabled,
             "enabled", enabled,
             "layoutDirection", layoutDirection,
             "headerHidden", headerHidden,
             "itemsExpandable", itemsExpandable,
             "lineWidth", lineWidth,
             "midLineWidth", midLineWidth,
             "rootIsDecorated", rootIsDecorated,
             "selectionBehavior", selectionBehavior,
             "selectionMode", selectionMode,
             "sortingEnabled", sortingEnabled,
             "treeStepSize", treeStepSize,
             "uniformRowHeights", uniformRowHeights);

    return makeMapping(
             "visible", visible,
             "enabled", enabled,
             "position.x", x,
             "position.y", y,
             "size.w", w,
             "size.h", h,
             "updatesEnabled", updatesEnabled,
             "layoutDirection", layoutDirection,
             "headerHidden", headerHidden,
             "itemsExpandable", itemsExpandable,
             "lineWidth", lineWidth,
             "midLineWidth", midLineWidth,
             "rootIsDecorated", rootIsDecorated,
             "selectionBehavior", selectionBehavior,
             "selectionMode", selectionMode,
             "sortingEnabled", sortingEnabled,
             "treeStepSize", treeStepSize,
             "uniformRowHeights", uniformRowHeights
           );
  }

};
