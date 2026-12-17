# Turn on friends sync (free)

Sync uses Firebase's free Spark plan. No card is needed. Do this once; friends just open the link.

1. Go to https://console.firebase.google.com and create a project (skip Google Analytics).
2. Build > Authentication > Get started > Sign-in method > enable **Anonymous**.
3. Build > Realtime Database > Create database (any region, start in locked mode).
4. Realtime Database > Rules: paste the contents of `database.rules.json` and Publish.
5. Project settings (gear) > General > Your apps > add a **Web app**. Copy the `firebaseConfig` values.
6. Edit `config.js` in this repo and set `window.PUSHUP_FIREBASE` to those values (include `databaseURL`). Commit.
7. Authentication > Settings > Authorized domains: add `rabbitjunk25.github.io` if it is not listed.

Then open the app, enter your name, tap **Start a new group**, and use **Invite** to send the link to friends.

The Firebase config is not secret. The rules limit each person to writing only their own row and keep groups private behind the group code.
