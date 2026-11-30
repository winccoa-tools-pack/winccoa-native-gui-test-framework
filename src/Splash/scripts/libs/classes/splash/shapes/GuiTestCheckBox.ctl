/**
  @copyright Copyright 2026 winccoa-tools-pack
  SPDX-License-Identifier: MIT
*/

#uses "classes/splash/shapes/GuiTestCheckBoxBase"

//-----------------------------------------------------------------------------
/** Check Box shape - customization point for projects.
  @details Add or override members of GuiTestCheckBoxBase here.
  A project can shadow this file with its own copy to
  change the compared attributes.
*/
class GuiTestCheckBox : GuiTestCheckBoxBase
{
//-----------------------------------------------------------------------------
//@public members
//-----------------------------------------------------------------------------
  //---------------------------------------------------------------------------
  /**
    @brief Creates a wrapper for one panel shape instance.
    @param testShape Shape object to inspect and validate.
  */
  public GuiTestCheckBox(const shape &testShape) : GuiTestCheckBoxBase(testShape)
  {
  }

//-----------------------------------------------------------------------------
//@protected members
//-----------------------------------------------------------------------------

//-----------------------------------------------------------------------------
//@private members
//-----------------------------------------------------------------------------
};
