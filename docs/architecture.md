# Architecture

```mermaid
flowchart LR
    subgraph App["Flutter app (MVVM)"]
        V["Views: screens and widgets"]
        VM["ViewModels: AuthBloc, UsersBloc, ChatBloc"]
        R["Repositories: Auth, User, Chat"]
        V -- "events" --> VM
        VM -- "states" --> V
        VM --> R
    end

    subgraph Firebase["Firebase"]
        A["Firebase Authentication"]
        F["Cloud Firestore"]
        S["Security Rules"]
    end

    R -- "sign up, sign in, sign out" --> A
    A -- "auth state stream" --> R
    R -- "users, mobiles, conversations, messages" --> F
    F -- "real-time snapshots" --> R
    S -. "enforces access" .-> F
```

## How the pieces connect

1. The user signs up or signs in. `AuthRepository` calls Firebase Authentication. On sign-up it first checks that the mobile number is free, then writes the profile (`users/{uid}`) and the number claim (`mobiles/{key}`) in one batch.
2. `AuthBloc` listens to the auth state stream. `AuthGate` shows the login screen or the home screen depending on that state.
3. `UsersBloc` combines two streams: all other users and the signed-in user's conversations. It sorts them by latest activity and attaches the unread count to each row.
4. `ChatBloc` streams one conversation's messages and handles send, edit and delete. When the last message is from the other user it resets the signed-in user's unread counter.
5. Every write carries the signed-in user's UID. Security Rules check that UID on the server, so a client cannot edit or delete another user's message or claim a number that is already taken.
6. Firestore pushes snapshots to every listening device, which is what updates the chat and the unread badges in real time without a refresh.

## Unread counter

The conversation document holds `unread: { uidA: count, uidB: count }`.

- Sending a message increments the receiver's count.
- Opening the chat, or receiving a message while it is open, sets the viewer's own count to 0.
- The Chats tab shows the viewer's count as a badge on the row.
