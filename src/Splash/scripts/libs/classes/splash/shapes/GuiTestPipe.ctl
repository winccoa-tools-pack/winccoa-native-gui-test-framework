/**
  @copyright Copyright 2026 winccoa-tools-pack
  SPDX-License-Identifier: MIT
*/

#uses "classes/splash/shapes/GuiTestPipeBase"

//-----------------------------------------------------------------------------
/** Pipe shape - customization point for projects.
  @details Add or override members of GuiTestPipeBase here.
  A project can shadow this file with its own copy to
  change the compared attributes.
*/
class GuiTestPipe : GuiTestPipeBase
{
//-----------------------------------------------------------------------------
//@public members
//-----------------------------------------------------------------------------
  //---------------------------------------------------------------------------
  /**
    @brief Creates a wrapper for one panel shape instance.
    @param testShape Shape object to inspect and validate.
  */
  public GuiTestPipe(const shape &testShape) : GuiTestPipeBase(testShape)
  {
  }

//-----------------------------------------------------------------------------
//@protected members
//-----------------------------------------------------------------------------

//-----------------------------------------------------------------------------
//@private members
//-----------------------------------------------------------------------------
};
