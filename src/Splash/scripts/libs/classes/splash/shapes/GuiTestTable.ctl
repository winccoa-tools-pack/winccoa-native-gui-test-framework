/**
  @copyright Copyright 2026 winccoa-tools-pack
  SPDX-License-Identifier: MIT
*/

#uses "classes/splash/shapes/GuiTestTableBase"

//-----------------------------------------------------------------------------
/** Table shape - customization point for projects.
  @details Add or override members of GuiTestTableBase here.
  A project can shadow this file with its own copy to
  change the compared attributes.
*/
class GuiTestTable : GuiTestTableBase
{
//-----------------------------------------------------------------------------
//@public members
//-----------------------------------------------------------------------------
  //---------------------------------------------------------------------------
  /**
    @brief Creates a wrapper for one panel shape instance.
    @param testShape Shape object to inspect and validate.
  */
  public GuiTestTable(const shape &testShape) : GuiTestTableBase(testShape)
  {
  }

//-----------------------------------------------------------------------------
//@protected members
//-----------------------------------------------------------------------------

//-----------------------------------------------------------------------------
//@private members
//-----------------------------------------------------------------------------
};
