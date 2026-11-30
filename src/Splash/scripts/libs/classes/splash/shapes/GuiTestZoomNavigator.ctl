/**
  @copyright Copyright 2026 winccoa-tools-pack
  SPDX-License-Identifier: MIT
*/

#uses "classes/splash/shapes/GuiTestZoomNavigatorBase"

//-----------------------------------------------------------------------------
/** Zoom Navigator shape - customization point for projects.
  @details Add or override members of GuiTestZoomNavigatorBase here.
  A project can shadow this file with its own copy to
  change the compared attributes.
*/
class GuiTestZoomNavigator : GuiTestZoomNavigatorBase
{
//-----------------------------------------------------------------------------
//@public members
//-----------------------------------------------------------------------------
  //---------------------------------------------------------------------------
  /**
    @brief Creates a wrapper for one panel shape instance.
    @param testShape Shape object to inspect and validate.
  */
  public GuiTestZoomNavigator(const shape &testShape) : GuiTestZoomNavigatorBase(testShape)
  {
  }

//-----------------------------------------------------------------------------
//@protected members
//-----------------------------------------------------------------------------

//-----------------------------------------------------------------------------
//@private members
//-----------------------------------------------------------------------------
};
