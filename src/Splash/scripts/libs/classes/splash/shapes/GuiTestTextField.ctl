/**
  @copyright Copyright 2026 winccoa-tools-pack
  SPDX-License-Identifier: MIT
*/

#uses "classes/splash/shapes/GuiTestTextFieldBase"

//-----------------------------------------------------------------------------
/** Text Field shape - customization point for projects.
  @details Add or override members of GuiTestTextFieldBase here.
  A project can shadow this file with its own copy to
  change the compared attributes.
*/
class GuiTestTextField : GuiTestTextFieldBase
{
//-----------------------------------------------------------------------------
//@public members
//-----------------------------------------------------------------------------
  //---------------------------------------------------------------------------
  /**
    @brief Creates a wrapper for one panel shape instance.
    @param testShape Shape object to inspect and validate.
  */
  public GuiTestTextField(const shape &testShape) : GuiTestTextFieldBase(testShape)
  {
  }

//-----------------------------------------------------------------------------
//@protected members
//-----------------------------------------------------------------------------

//-----------------------------------------------------------------------------
//@private members
//-----------------------------------------------------------------------------
};
