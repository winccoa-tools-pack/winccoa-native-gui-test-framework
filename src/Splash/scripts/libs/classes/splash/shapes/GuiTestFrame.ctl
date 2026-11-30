/**
  @copyright Copyright 2026 winccoa-tools-pack
  SPDX-License-Identifier: MIT
*/

#uses "classes/splash/shapes/GuiTestFrameBase"

//-----------------------------------------------------------------------------
/** Frame shape - customization point for projects.
  @details Add or override members of GuiTestFrameBase here.
  A project can shadow this file with its own copy to
  change the compared attributes.
*/
class GuiTestFrame : GuiTestFrameBase
{
//-----------------------------------------------------------------------------
//@public members
//-----------------------------------------------------------------------------
  //---------------------------------------------------------------------------
  /**
    @brief Creates a wrapper for one panel shape instance.
    @param testShape Shape object to inspect and validate.
  */
  public GuiTestFrame(const shape &testShape) : GuiTestFrameBase(testShape)
  {
  }

//-----------------------------------------------------------------------------
//@protected members
//-----------------------------------------------------------------------------

//-----------------------------------------------------------------------------
//@private members
//-----------------------------------------------------------------------------
};
