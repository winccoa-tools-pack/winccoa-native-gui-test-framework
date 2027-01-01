/**
  @copyright Copyright 2026-2027 winccoa-tools-pack
  SPDX-License-Identifier: MIT
*/

#uses "classes/splash/shapes/GuiTestTreeBase"

//-----------------------------------------------------------------------------
/**
  @brief Tree shape - customization point for projects.
  @details Add or override members of GuiTestTreeBase here.
  A project can shadow this file with its own copy to
  change the compared attributes.
  @AIgeneratedHelpContent
*/
class GuiTestTree : GuiTestTreeBase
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
  public GuiTestTree(const shape &testShape) :
    GuiTestTreeBase(testShape)
  {
  }

//-----------------------------------------------------------------------------
//@protected members
//-----------------------------------------------------------------------------

//-----------------------------------------------------------------------------
//@private members
//-----------------------------------------------------------------------------
};
