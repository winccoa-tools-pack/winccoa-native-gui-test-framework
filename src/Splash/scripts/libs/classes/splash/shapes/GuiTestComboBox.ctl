/**
  @copyright Copyright 2026-2027 winccoa-tools-pack
  SPDX-License-Identifier: MIT
*/

#uses "classes/splash/shapes/GuiTestComboBoxBase"

//-----------------------------------------------------------------------------
/**
  @brief ComboBox shape - customization point for projects.
  @details Add or override members of GuiTestComboBoxBase here.
  A project can shadow this file with its own copy to
  change the compared attributes.
  @AIgeneratedHelpContent
*/
class GuiTestComboBox : GuiTestComboBoxBase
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
  public GuiTestComboBox(const shape &testShape) :
    GuiTestComboBoxBase(testShape)
  {
  }

//-----------------------------------------------------------------------------
//@protected members
//-----------------------------------------------------------------------------

//-----------------------------------------------------------------------------
//@private members
//-----------------------------------------------------------------------------
};
