/**
  @copyright Copyright 2026 winccoa-tools-pack
  SPDX-License-Identifier: MIT
*/

#uses "classes/splash/shapes/GuiTestDpTreeBase"

//-----------------------------------------------------------------------------
/** DpTree shape - customization point for projects.
  @details Add or override members of GuiTestDpTreeBase here.
  A project can shadow this file with its own copy to
  change the compared attributes.
*/
class GuiTestDpTree : GuiTestDpTreeBase
{
//-----------------------------------------------------------------------------
//@public members
//-----------------------------------------------------------------------------
  //---------------------------------------------------------------------------
  /**
    @brief Creates a wrapper for one panel shape instance.
    @param testShape Shape object to inspect and validate.
  */
  public GuiTestDpTree(const shape &testShape) : GuiTestDpTreeBase(testShape)
  {
  }

//-----------------------------------------------------------------------------
//@protected members
//-----------------------------------------------------------------------------

//-----------------------------------------------------------------------------
//@private members
//-----------------------------------------------------------------------------
};
