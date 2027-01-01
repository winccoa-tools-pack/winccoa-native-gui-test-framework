/**
  @copyright Copyright 2026-2027 winccoa-tools-pack
  SPDX-License-Identifier: MIT
*/

#uses "classes/splash/shapes/GuiTestSpacerBase"

//-----------------------------------------------------------------------------
/**
  @brief Spacer wrapper - customization point for projects.
  @details Add or override members of GuiTestSpacerBase here.
  A project can shadow this file with its own copy to
  change the compared attributes.
  @AIgeneratedHelpContent
*/
class GuiTestSpacer : GuiTestSpacerBase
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
  public GuiTestSpacer(const shape &testShape) :
    GuiTestSpacerBase(testShape)
  {
  }

//-----------------------------------------------------------------------------
//@protected members
//-----------------------------------------------------------------------------

//-----------------------------------------------------------------------------
//@private members
//-----------------------------------------------------------------------------
};
