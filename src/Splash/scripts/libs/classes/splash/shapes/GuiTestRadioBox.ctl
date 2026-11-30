/**
  @copyright Copyright 2026 winccoa-tools-pack
  SPDX-License-Identifier: MIT
*/

#uses "classes/splash/shapes/GuiTestRadioBoxBase"

//-----------------------------------------------------------------------------
/** Radio Box shape - customization point for projects.
  @details Add or override members of GuiTestRadioBoxBase here.
  A project can shadow this file with its own copy to
  change the compared attributes.
*/
class GuiTestRadioBox : GuiTestRadioBoxBase
{
//-----------------------------------------------------------------------------
//@public members
//-----------------------------------------------------------------------------
  //---------------------------------------------------------------------------
  /**
    @brief Creates a wrapper for one panel shape instance.
    @param testShape Shape object to inspect and validate.
  */
  public GuiTestRadioBox(const shape &testShape) : GuiTestRadioBoxBase(testShape)
  {
  }

//-----------------------------------------------------------------------------
//@protected members
//-----------------------------------------------------------------------------

//-----------------------------------------------------------------------------
//@private members
//-----------------------------------------------------------------------------
};
