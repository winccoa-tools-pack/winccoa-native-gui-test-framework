/**
  @copyright Copyright 2026 winccoa-tools-pack
  SPDX-License-Identifier: MIT
*/

#uses "classes/splash/shapes/GuiTestLcdBase"

//-----------------------------------------------------------------------------
/** Lcd shape - customization point for projects.
  @details Add or override members of GuiTestLcdBase here.
  A project can shadow this file with its own copy to
  change the compared attributes.
*/
class GuiTestLcd : GuiTestLcdBase
{
//-----------------------------------------------------------------------------
//@public members
//-----------------------------------------------------------------------------
  //---------------------------------------------------------------------------
  /**
    @brief Creates a wrapper for one panel shape instance.
    @param testShape Shape object to inspect and validate.
  */
  public GuiTestLcd(const shape &testShape) : GuiTestLcdBase(testShape)
  {
  }

//-----------------------------------------------------------------------------
//@protected members
//-----------------------------------------------------------------------------

//-----------------------------------------------------------------------------
//@private members
//-----------------------------------------------------------------------------
};
