/**
  @copyright Copyright 2026 winccoa-tools-pack
  SPDX-License-Identifier: MIT
*/

#uses "classes/splash/shapes/GuiTestSpinButtonBase"

//-----------------------------------------------------------------------------
/** Spin Button shape - customization point for projects.
  @details Add or override members of GuiTestSpinButtonBase here.
  A project can shadow this file with its own copy to
  change the compared attributes.
*/
class GuiTestSpinButton : GuiTestSpinButtonBase
{
//-----------------------------------------------------------------------------
//@public members
//-----------------------------------------------------------------------------
  //---------------------------------------------------------------------------
  /**
    @brief Creates a wrapper for one panel shape instance.
    @param testShape Shape object to inspect and validate.
  */
  public GuiTestSpinButton(const shape &testShape) : GuiTestSpinButtonBase(testShape)
  {
  }

//-----------------------------------------------------------------------------
//@protected members
//-----------------------------------------------------------------------------

//-----------------------------------------------------------------------------
//@private members
//-----------------------------------------------------------------------------
};
