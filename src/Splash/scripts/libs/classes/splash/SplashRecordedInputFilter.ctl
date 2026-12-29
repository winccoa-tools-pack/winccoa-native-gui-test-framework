/**
  @file $relPath
  @copyright MIT
  @brief Filters consecutive unpressed pointer moves from recorded input.
  @AIgeneratedHelpContent
*/

/**
  @brief Applies the default conservative policy to recorded input scripts.
  @details Only immediately consecutive unpressed mouse events are coalesced.
  Button-held drag events and all non-mouse lines remain in their original
  order. Raw mode returns the source byte-for-byte unchanged.
  @AIgeneratedHelpContent
*/
class SplashRecordedInputFilter
{
  //@public members

  //@protected members

  //@private members

  //@public functions

  /**
    @brief Coalesces consecutive button-free mouse moves to their final point.
    @param script Raw InputEventRecorder output.
    @param rawMouseMoves When TRUE, preserve every recorded event.
    @return Filtered or unchanged script, including its line endings.
    @AIgeneratedHelpContent
  */
  public static string filterMouseMoves(const string &script,
                                        const bool rawMouseMoves = FALSE)
  {
    if (rawMouseMoves || script.isEmpty())
      return script;

    const bool hasTrailingNewline = script.endsWith("\n");
    dyn_string lines = strsplit(script, "\n");
    dyn_string filteredLines;
    string pendingMove;
    bool buttonHeld = FALSE;
    int removedMoves = 0;

    for (int index = 1; index <= dynlen(lines); index++)
    {
      const string line = lines[index];
      string button;

      if (getMouseButton(line, button))
      {
        const bool noButton = button == "0" || button == "0X0";

        if (noButton && !buttonHeld)
        {
          if (!pendingMove.isEmpty())
            removedMoves++;

          pendingMove = line;
          continue;
        }

        if (!pendingMove.isEmpty())
        {
          dynAppend(filteredLines, pendingMove);
          pendingMove = "";
        }

        if (noButton)
          buttonHeld = FALSE;
        else
          buttonHeld = TRUE;

        dynAppend(filteredLines, line);
        continue;
      }

      if (!pendingMove.isEmpty())
      {
        dynAppend(filteredLines, pendingMove);
        pendingMove = "";
      }

      dynAppend(filteredLines, line);

      string trimmedLine = line;
      trimmedLine.trim();

      if (trimmedLine == "}" || trimmedLine.startsWith("void ") ||
          trimmedLine.startsWith("int "))
        buttonHeld = FALSE;
    }

    if (!pendingMove.isEmpty())
      dynAppend(filteredLines, pendingMove);

    string filteredScript = strjoin(filteredLines, "\n");

    if (hasTrailingNewline && !filteredScript.endsWith("\n"))
      filteredScript += "\n";

    if (removedMoves > 0)
      throwError(makeError("", PRIO_INFO, ERR_CONTROL, 0,
                           tr("Splash coalesced $1 consecutive pointer move(s). Use " +
                              "-dbg splash.rawMouseMoves to preserve the complete pointer path.")
                           .subst(removedMoves)));

    return filteredScript;
  }

//@private functions

  private static bool getMouseButton(const string &line, string &button)
  {
    string trimmedLine = line;
    trimmedLine.trim();

    const string callPrefix = "player.mouseEvent(";

    if (!trimmedLine.startsWith(callPrefix) || !trimmedLine.endsWith(");"))
      return FALSE;

    const int argumentStart = strlen(callPrefix);
    const int argumentLength = trimmedLine.length() - argumentStart - 2;
    dyn_string arguments = strsplit(
                             substr(trimmedLine, argumentStart, argumentLength), ",");

    if (dynlen(arguments) != 4)
      return FALSE;

    button = arguments[3];
    button.trim();
    return TRUE;
  }
};