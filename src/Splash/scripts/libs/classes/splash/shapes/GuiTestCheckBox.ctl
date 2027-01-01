/**
  @copyright Copyright 2026-2027 winccoa-tools-pack
  SPDX-License-Identifier: MIT
*/

#uses "classes/splash/shapes/GuiTestCheckBoxBase"

//-----------------------------------------------------------------------------
/**
  @brief Check Box shape - customization point for projects.
  @details Add or override members of GuiTestCheckBoxBase here.
  A project can shadow this file with its own copy to
  change the compared attributes.
  @AIgeneratedHelpContent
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
    @AIgeneratedHelpContent
  */
  public GuiTestCheckBox(const shape &testShape) :
    GuiTestCheckBoxBase(testShape)
  {
  }

//-----------------------------------------------------------------------------
//@protected members
//-----------------------------------------------------------------------------

//-----------------------------------------------------------------------------
//@private members
//-----------------------------------------------------------------------------
};
