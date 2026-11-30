/**
  @copyright Copyright 2026 winccoa-tools-pack
  SPDX-License-Identifier: MIT
*/

#uses "classes/splash/shapes/GuiTestSelectionListBase"

//-----------------------------------------------------------------------------
/** Selection List shape - customization point for projects.
  @details Add or override members of GuiTestSelectionListBase here.
  A project can shadow this file with its own copy to
  change the compared attributes.
*/
class GuiTestSelectionList : GuiTestSelectionListBase
{
//-----------------------------------------------------------------------------
//@public members
//-----------------------------------------------------------------------------
  //---------------------------------------------------------------------------
  /**
    @brief Creates a wrapper for one panel shape instance.
    @param testShape Shape object to inspect and validate.
  */
  public GuiTestSelectionList(const shape &testShape) : GuiTestSelectionListBase(testShape)
  {
  }

//-----------------------------------------------------------------------------
//@protected members
//-----------------------------------------------------------------------------

//-----------------------------------------------------------------------------
//@private members
//-----------------------------------------------------------------------------
};
