# QUALITY: the minimum

**Work:** understand first · every fact has a source, otherwise "unknown" · the smallest complete change · reread your diff as a
hostile reviewer · evidence, not claims · stop on doubt about money, law, permissions or anything that cannot be undone.

**Code:** clear module borders, no reaching into another module's data · names that say what things are · no dead code, no TODO
without a card · errors handled and shown · logs without personal data · settings instead of hard-coded values.

**Tests:** logic with unit tests, API and data with integration tests, main flows end to end · money and rules with tables of real
cases · permissions as a role × action table · when a calculation is rewritten, a test compares old and new results · an unreliable
test is a bug to explain, not to retry.

**Security:** least privilege · input is checked · values go into queries only as parameters · sensitive changes are logged (who,
what, before, after).

**Screens:** every screen has loading, empty, error and no-permission states · works on a phone (390 px) and with the keyboard ·
every language complete, right-to-left correct · where an action is refused, the screen says why and what to do.

**Text:** plain words. The reader should not need the code to understand a message.
