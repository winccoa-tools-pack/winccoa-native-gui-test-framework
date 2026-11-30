/**
  @copyright Copyright 2026 winccoa-tools-pack
  SPDX-License-Identifier: MIT
*/

#uses "classes/splash/shapes/GuiTestClockBase"

//-----------------------------------------------------------------------------
/** Clock shape - customization point for projects.
  @details Add or override members of GuiTestClockBase here.
  A project can shadow this file with its own copy to
  change the compared attributes.
*/
class GuiTestClock : GuiTestClockBase
{
//-----------------------------------------------------------------------------
//@public members
//-----------------------------------------------------------------------------
  //---------------------------------------------------------------------------
  /**
    @brief Creates a wrapper for one panel shape instance.
    @param testShape Shape object to inspect and validate.
  */
  public GuiTestClock(const shape &testShape) : GuiTestClockBase(testShape)
  {
  }

//-----------------------------------------------------------------------------
//@protected members
//-----------------------------------------------------------------------------

//-----------------------------------------------------------------------------
//@private members
//-----------------------------------------------------------------------------
};
