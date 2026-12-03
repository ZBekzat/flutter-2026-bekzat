# Reading a crash trace

No planted-crash trace has been generated for this repository, so this document does not fabricate an error, column, or source line.

To produce an actual trace during the lab:

1. In a disposable branch, add a deliberate throwing expression to an application-owned function and run the app in debug mode.
2. Reproduce the route/action that calls it and copy the complete exception and stack output from the terminal.
3. Locate the first stack frame whose path begins with `package:reading_tracker/` or `lib/`; record its exact function, file, and column from that run.
4. Revert the planted change and verify the fix with a regression test.

Template for a real trace: error message `[copy from run]`; first app frame `[function]` at `[lib/path.dart:line:column]`. Replace only with observed output.
