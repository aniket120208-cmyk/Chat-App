# Manual test cases

Run with two devices or emulators signed in as different users (User A and User B). Record Pass or Fail in the last column.

## Authentication

| # | Flow | Steps | Expected | Result |
|---|---|---|---|---|
| 1 | Sign up, valid | Fill all fields with valid values and submit | Lands on Chats; `users/{uid}` and `mobiles/{key}` exist in Firestore | |
| 2 | Sign up, empty | Submit with empty fields | Validation message under every field | |
| 3 | Sign up, bad email | Enter `abc` as email | "Enter a valid email address" | |
| 4 | Sign up, weak password | Enter `abcdefgh` | "Password must contain a number" | |
| 5 | Sign up, mismatch | Different confirm password | "Passwords do not match" | |
| 6 | Sign up, duplicate email | Reuse an existing email | Snackbar: account already exists | |
| 7 | Sign in, valid | Correct credentials | Lands on Chats | |
| 8 | Sign in, wrong password | Wrong password | Snackbar: incorrect email or password | |
| 9 | Sign out | Logout icon, confirm | Returns to login; back button does not return | |
| 10 | Session restore | Close and reopen the app while signed in | Opens on Chats | |

## Users and chat

| # | Flow | Steps | Expected | Result |
|---|---|---|---|---|
| 11 | View users | Open Chats | All other users listed, never yourself | |
| 12 | Empty users | Only one account exists | "No other users yet" | |
| 13 | Empty chat | Open a new conversation | "No messages yet" | |
| 14 | Send | A sends a message | Appears on both devices without refresh | |
| 15 | Blank input | Leave input empty | Send button disabled | |
| 16 | Edit | A edits own message | B sees new text and "edited" live | |
| 17 | Cancel edit | Start edit, tap X | Input cleared, message unchanged | |
| 18 | Delete | A deletes own message, confirms | Removed on both devices | |
| 19 | Ownership in UI | A taps B's message | Nothing happens | |
| 20 | Offline send | Airplane mode, send, reconnect | Clock icon, then syncs | |
| 21 | Load error | Break connectivity before opening a chat | Error view with Try again | |

## Security rules (Rules Playground)

| # | Request | Expected | Result |
|---|---|---|---|
| 22 | Unauthenticated read of `/users/{uid}` | Denied | |
| 23 | B updates a message sent by A | Denied | |
| 24 | B deletes a message sent by A | Denied | |
| 25 | C (not a participant) reads `/conversations/A_B/messages/{id}` | Denied | |
| 26 | A updates own message | Allowed | |
| 27 | A deletes own message | Allowed | |
| 28 | A updates B's profile | Denied | |

## Unique mobile number

| # | Flow | Steps | Expected | Result |
|---|---|---|---|---|
| 29 | Duplicate mobile | Sign up with a mobile already used by another account | Snackbar: mobile number already registered; no new Auth user | |
| 30 | Same number, different format | Existing `9876543210`, sign up with `+919876543210` | Rejected as duplicate | |
| 31 | Rules: second claim | Rules Playground, create `/mobiles/<existing key>` as another user | Denied | |

## Recent chats and unread counter

| # | Flow | Steps | Expected | Result |
|---|---|---|---|---|
| 32 | Recent first | A messages B, then C | In A's Chats tab, C is above B | |
| 33 | Reorder | A messages B again | B moves to the top | |
| 34 | Unread badge | B sends 3 messages while A is on the Chats tab | A sees a badge showing 3 on B's row | |
| 35 | Clear badge | A opens the chat with B | Badge disappears and stays gone on return | |
| 36 | Live while open | A has the chat open, B sends a message | No badge remains on A's list afterwards | |
| 37 | Own messages | A sends a message | A's own row shows no badge; preview starts with "You:" | |
| 38 | Bubble size | Send "hi" and a long paragraph | Short bubble hugs the text; long one wraps at 78% width | |
