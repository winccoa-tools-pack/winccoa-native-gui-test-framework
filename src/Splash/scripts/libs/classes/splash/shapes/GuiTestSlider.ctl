/**
  @copyright Copyright 2026 winccoa-tools-pack
  SPDX-License-Identifier: MIT
*/

#uses "classes/splash/shapes/GuiTestSliderBase"

//-----------------------------------------------------------------------------
/** Slider shape - customization point for projects.
  @details Add or override members of GuiTestSliderBase here.
  A project can shadow this file with its own copy to
  change the compared attributes.
*/
class GuiTestSlider : GuiTestSliderBase
{
//-----------------------------------------------------------------------------
//@public members
//-----------------------------------------------------------------------------
  //---------------------------------------------------------------------------
  /**
    @brief Creates a wrapper for one panel shape instance.
    @param testShape Shape object to inspect and validate.
  */
  public GuiTestSlider(const shape &testShape) : GuiTestSliderBase(testShape)
  {
  }

//-----------------------------------------------------------------------------
//@protected members
//-----------------------------------------------------------------------------

//-----------------------------------------------------------------------------
//@private members
//-----------------------------------------------------------------------------
};
