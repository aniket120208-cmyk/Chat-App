# Flutter Chat App

A one-to-one chat application built with Flutter and Firebase. Users sign up with a mobile number, name, email and password, see all other registered users, and exchange messages in real time. Users can edit and delete their own messages.

## Download

APK: `https://drive.google.com/file/d/19nYM_zm6IkyWimbtARApFpQj4qUAVTe4/view?usp=sharing`

## Features

- Sign up, sign in and sign out with Firebase Authentication
- One account per mobile number, enforced by Security Rules
- Form validation and friendly error messages
- Automatic routing based on authentication state
- Chats ordered by most recent activity, with unread message counters
- One-to-one chat with real-time updates
- Send, edit and delete messages, restricted to the message owner
- Loading, empty and error states
- Firestore Security Rules enforcing authentication and ownership

## Technologies

- Flutter and Dart
- BLoC (`flutter_bloc`) for state management
- MVVM architecture
- Firebase Authentication
- Cloud Firestore

## Architecture

BLoC acts as the ViewModel in MVVM.

| Layer | Folder | Responsibility |
|---|---|---|
| Model | `lib/data/models` | Plain data classes |
| View | `lib/views` | Screens and widgets; render state and dispatch events |
| ViewModel | `lib/viewmodels` | `AuthBloc`, `UsersBloc`, `ChatBloc` |
| Data | `lib/data/repositories` | All Firebase access |
| Core | `lib/core` | Constants, validators, theme, error mapping |

The diagram showing how the app, Firebase Authentication and Firestore relate is in [docs/architecture.md](docs/architecture.md).

## Firebase services used

- **Firebase Authentication** (Email/Password provider)
- **Cloud Firestore** (users, mobiles, conversations, messages)

## Database structure

```
users/{uid}
  uid, name, email, mobile, mobileKey, createdAt

mobiles/{last 10 digits of mobile}
  uid, mobile

conversations/{uidA_uidB}            (the two UIDs, sorted alphabetically)
  participants: [uidA, uidB]
  lastMessage, lastMessageAt, lastSenderId
  unread: { uidA: count, uidB: count }

conversations/{uidA_uidB}/messages/{messageId}
  senderId, text, createdAt, updatedAt, isEdited
```

- The conversation ID is built from the two sorted UIDs, so both users always resolve to the same conversation without a lookup.
- Firestore has no unique constraint, so each mobile number is claimed as a document ID under `mobiles`. The rules refuse to overwrite an existing claim.

## Security rules

Rules are in [firestore.rules](firestore.rules).

- Only signed-in users can read user profiles.
- A mobile number claim can be created once and never changed or deleted.
- A profile can be created only together with the claim for its own mobile number.
- Only the two participants can read or write a conversation's messages.
- A message can be created only with the sender's own UID.
- A message can be edited or deleted only by its sender.
- A participant can reset only their own unread counter.
- Field names, text length and server timestamps are validated.

## Setup

### Prerequisites

- Flutter SDK
- A Firebase project
- Node.js, for the Firebase CLI

### Steps

1. Clone the repository and install packages.

   ```bash
   git clone https://github.com/aniket120208-cmyk/Chat-App
   cd Chat-App
   flutter pub get
   ```

2. Create a Firebase project in the Firebase console.

3. Enable Authentication, Sign-in method, Email/Password.

4. Create a Firestore Database.

5. Publish the security rules. Paste the contents of `firestore.rules` into Firestore, Rules, and click Publish. Alternatively run `firebase deploy --only firestore:rules`.

6. Generate the Firebase configuration for your project.

   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure --platforms=android
   ```

   This creates `lib/firebase_options.dart` and `android/app/google-services.json`. Both files are listed in `.gitignore` so credentials are never committed.

7. Run the app.

   ```bash
   flutter run
   ```

### Build the APK

```bash
flutter build apk --release
```

The APK is created at `build/app/outputs/flutter-apk/app-release.apk`.

## Testing

Run the automated tests:

```bash
flutter test
```

Automated tests cover validators, mobile number normalisation, date formatting, error mapping, models, and the Auth, Users and Chat BLoCs.

Flows that need real devices, including real-time sync, unread counters and the security rules, are listed in [docs/manual_test_cases.md](docs/manual_test_cases.md).

Manual test result: `<for example: all 38 cases passed on two Android devices>`

## Screenshots

| Login | Sign up | Chats |
|---|---|---|
| ![Login](docs/screenshots/login.png) | ![Sign up](docs/screenshots/sign_up.png) | ![Chats](docs/screenshots/chats.png) |

| Unread badge | Chat | Edit |
|---|---|---|
| ![Unread](docs/screenshots/unread.png) | ![Chat](docs/screenshots/chat.png) | ![Edit](docs/screenshots/edit.png) |

| Rules Playground (denied) |
|---|
| ![Rules](docs/screenshots/rules.png) |

## Assumptions and limitations

- The mobile number is stored as a profile field. It is not verified by OTP.
- Mobile uniqueness compares the last 10 digits, so +91 9876543210 and 9876543210 are the same number.
- Anyone can check whether a single mobile number is registered, because the sign-up check runs before the account exists. The numbers cannot be listed.
- The mobile number cannot be changed after sign-up.
- Authentication uses Email/Password only.
- Any signed-in user can read all user profiles, because the app lists every user. Conversations and messages are restricted to their two participants.
- The chat list preview shows the last sent message. It is not updated when that message is edited or deleted.
- Messages are loaded in a single stream with no pagination.
- Repository-level tests against Firestore are not included. Message create, edit and delete are verified through the BLoC tests, the manual test cases and the Rules Playground.
- Android only. iOS is not configured.
- Out of scope: group chat, push notifications, media sharing, typing indicators and read receipts.
