/**
  @copyright Copyright 2026 winccoa-tools-pack
  SPDX-License-Identifier: MIT
*/

#uses "classes/splash/shapes/GuiTestTextEditBase"

//-----------------------------------------------------------------------------
/** Text Edit shape - customization point for projects.
  @details Add or override members of GuiTestTextEditBase here.
  A project can shadow this file with its own copy to
  change the compared attributes.
*/
class GuiTestTextEdit : GuiTestTextEditBase
{
//-----------------------------------------------------------------------------
//@public members
//-----------------------------------------------------------------------------
  //---------------------------------------------------------------------------
  /**
    @brief Creates a wrapper for one panel shape instance.
    @param testShape Shape object to inspect and validate.
  */
  public GuiTestTextEdit(const shape &testShape) : GuiTestTextEditBase(testShape)
  {
  }

//-----------------------------------------------------------------------------
//@protected members
//-----------------------------------------------------------------------------

//-----------------------------------------------------------------------------
//@private members
//-----------------------------------------------------------------------------
};
