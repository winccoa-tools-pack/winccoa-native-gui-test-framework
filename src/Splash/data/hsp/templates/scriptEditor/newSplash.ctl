/**
  @copyright Copyright 2026-2027 winccoa-tools-pack
  SPDX-License-Identifier: MIT
*/

// $License: NOLICENSE
//-----------------------------------------------------------------------------
/**
  @file $relPath
  @copyright $copyright
  @author $author
*/

//-----------------------------------------------------------------------------
// Libraries used (#uses)

//-----------------------------------------------------------------------------
// Variables and Constants

//-----------------------------------------------------------------------------
/**
*/
#uses "classes/splash/OaGuiTest"

class TestReplay : OaGuiTest
{

  //----------------------------------------------------------------------------
  /** SCRIPT_PLACEHOLDER **/
};


//------------------------------------------------------------------------------
/**
  @note Start this script with -dbg CTRL_DEBUGBREAK to allow pause the testscript
        on fails.
*/
void main()
{
  TestReplay test;
  test.setFileScript(__FILE__);
  test.startAll();
  exit(0);
}