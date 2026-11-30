/**
  @copyright Copyright 2026 winccoa-tools-pack
  SPDX-License-Identifier: MIT
*/

#uses "classes/splash/shapes/GuiTestTrendBase"

//-----------------------------------------------------------------------------
/** Trend shape - customization point for projects.
  @details Add or override members of GuiTestTrendBase here.
  A project can shadow this file with its own copy to
  change the compared attributes.
*/
class GuiTestTrend : GuiTestTrendBase
{
//-----------------------------------------------------------------------------
//@public members
//-----------------------------------------------------------------------------
  //---------------------------------------------------------------------------
  /**
    @brief Creates a wrapper for one panel shape instance.
    @param testShape Shape object to inspect and validate.
  */
  public GuiTestTrend(const shape &testShape) : GuiTestTrendBase(testShape)
  {
  }

//-----------------------------------------------------------------------------
//@protected members
//-----------------------------------------------------------------------------

//-----------------------------------------------------------------------------
//@private members
//-----------------------------------------------------------------------------
};
