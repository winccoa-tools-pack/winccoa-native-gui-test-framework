/**
  @file $relPath
  @copyright MIT
  @brief Test-project shadow for the Splash GuiTestTextField wrapper.
  @AIgeneratedHelpContent
*/

#uses "classes/splash/shapes/GuiTestTextFieldBase"

/**
  @brief Project hook fixture for TextField attribute customization tests.
  @AIgeneratedHelpContent
*/
class GuiTestTextField : GuiTestTextFieldBase
{
  //@public members

  /** Selects default, customized, or throwing behavior for the hook tests. */
  public static int testHookMode = 0;

  //@protected members

  //@private members

  //@public functions

  /**
    @brief Creates a test-project TextField wrapper.
    @param testShape Live text field shape to inspect.
    @AIgeneratedHelpContent
  */
  public GuiTestTextField(const shape &testShape) :
    GuiTestTextFieldBase(testShape)
  {
  }

  /**
    @brief Adds and normalizes project-specific attributes when selected.
    @return Default or customized attributes from this project hook.
    @AIgeneratedHelpContent
  */
  public mapping getCurrentAttributes()
  {
    if (testHookMode == 2)
      throwError(makeError("", PRIO_WARNING, ERR_CONTROL, 0,
                           "Test project wrapper hook failed"));

    mapping attributes = GuiTestTextFieldBase::getCurrentAttributes();

    if (testHookMode == 1)
    {
      if (attributes.value("text", "") == "HOOK INPUT")
        attributes["text"] = "hook input";

      attributes["projectCode"] = "test-project";
    }

    return attributes;
  }
};