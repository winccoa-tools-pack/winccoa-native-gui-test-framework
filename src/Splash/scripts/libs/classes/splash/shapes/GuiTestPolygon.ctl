/**
  @copyright Copyright 2026 winccoa-tools-pack
  SPDX-License-Identifier: MIT
*/

#uses "classes/splash/shapes/GuiTestPolygonBase"

//-----------------------------------------------------------------------------
/** Polygon shape - customization point for projects.
  @details Add or override members of GuiTestPolygonBase here.
  A project can shadow this file with its own copy to
  change the compared attributes.
*/
class GuiTestPolygon : GuiTestPolygonBase
{
//-----------------------------------------------------------------------------
//@public members
//-----------------------------------------------------------------------------
  //---------------------------------------------------------------------------
  /**
    @brief Creates a wrapper for one panel shape instance.
    @param testShape Shape object to inspect and validate.
  */
  public GuiTestPolygon(const shape &testShape) : GuiTestPolygonBase(testShape)
  {
  }

//-----------------------------------------------------------------------------
//@protected members
//-----------------------------------------------------------------------------

//-----------------------------------------------------------------------------
//@private members
//-----------------------------------------------------------------------------
};
