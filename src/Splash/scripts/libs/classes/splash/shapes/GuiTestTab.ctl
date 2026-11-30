/**
  @copyright Copyright 2026 winccoa-tools-pack
  SPDX-License-Identifier: MIT
*/

#uses "classes/splash/shapes/GuiTestTabBase"

//-----------------------------------------------------------------------------
/** Tab shape - customization point for projects.
  @details Add or override members of GuiTestTabBase here.
  A project can shadow this file with its own copy to
  change the compared attributes.
*/
class GuiTestTab : GuiTestTabBase
{
//-----------------------------------------------------------------------------
//@public members
//-----------------------------------------------------------------------------
  //---------------------------------------------------------------------------
  /**
    @brief Creates a wrapper for one panel shape instance.
    @param testShape Shape object to inspect and validate.
  */
  public GuiTestTab(const shape &testShape) : GuiTestTabBase(testShape)
  {
  }

//-----------------------------------------------------------------------------
//@protected members
//-----------------------------------------------------------------------------

//-----------------------------------------------------------------------------
//@private members
//-----------------------------------------------------------------------------
};
