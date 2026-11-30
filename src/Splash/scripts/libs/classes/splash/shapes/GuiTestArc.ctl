/**
  @copyright Copyright 2026 winccoa-tools-pack
  SPDX-License-Identifier: MIT
*/

#uses "classes/splash/shapes/GuiTestArcBase"

//-----------------------------------------------------------------------------
/** Arc shape - customization point for projects.
  @details Add or override members of GuiTestArcBase here.
  A project can shadow this file with its own copy to
  change the compared attributes.
*/
class GuiTestArc : GuiTestArcBase
{
//-----------------------------------------------------------------------------
//@public members
//-----------------------------------------------------------------------------
  //---------------------------------------------------------------------------
  /**
    @brief Creates a wrapper for one panel shape instance.
    @param testShape Shape object to inspect and validate.
  */
  public GuiTestArc(const shape &testShape) : GuiTestArcBase(testShape)
  {
  }

//-----------------------------------------------------------------------------
//@protected members
//-----------------------------------------------------------------------------

//-----------------------------------------------------------------------------
//@private members
//-----------------------------------------------------------------------------
};
