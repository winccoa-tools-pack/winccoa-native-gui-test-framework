/**
  @copyright Copyright 2026 winccoa-tools-pack
  SPDX-License-Identifier: MIT
*/

#uses "classes/splash/shapes/GuiTestPrimitiveTextBase"

//-----------------------------------------------------------------------------
/** Primitive Text shape - customization point for projects.
  @details Add or override members of GuiTestPrimitiveTextBase here.
  A project can shadow this file with its own copy to
  change the compared attributes.
*/
class GuiTestPrimitiveText : GuiTestPrimitiveTextBase
{
//-----------------------------------------------------------------------------
//@public members
//-----------------------------------------------------------------------------
  //---------------------------------------------------------------------------
  /**
    @brief Creates a wrapper for one panel shape instance.
    @param testShape Shape object to inspect and validate.
  */
  public GuiTestPrimitiveText(const shape &testShape) : GuiTestPrimitiveTextBase(testShape)
  {
  }

//-----------------------------------------------------------------------------
//@protected members
//-----------------------------------------------------------------------------

//-----------------------------------------------------------------------------
//@private members
//-----------------------------------------------------------------------------
};
