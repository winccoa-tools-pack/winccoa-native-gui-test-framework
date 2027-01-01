/**
  @copyright Copyright 2026-2027 winccoa-tools-pack
  SPDX-License-Identifier: MIT
*/

#uses "classes/splash/shapes/GuiTestLabelBase"

//-----------------------------------------------------------------------------
/**
  @brief Label shape - customization point for projects.
  @details Add or override members of GuiTestLabelBase here.
  A project can shadow this file with its own copy to
  change the compared attributes.
  @AIgeneratedHelpContent
*/
class GuiTestLabel : GuiTestLabelBase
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
  public GuiTestLabel(const shape &testShape) :
    GuiTestLabelBase(testShape)
  {
  }

//-----------------------------------------------------------------------------
//@protected members
//-----------------------------------------------------------------------------

//-----------------------------------------------------------------------------
//@private members
//-----------------------------------------------------------------------------
};
