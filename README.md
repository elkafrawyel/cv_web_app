# Portfolio and dashboard

One Flutter codebase, two apps that share a Firebase backend:

- **Web**: the public portfolio. Shows projects, collects project and quote requests, and counts visits.
  The private dashboard is on the same site at **`/admin`**.
- **Android and iOS**: the same dashboard as an app.

The dashboard has four tabs: **Overview** (visitors, their countries, the projects they opened, where they came
from), **Leads**, **Projects** and **Settings** (push notifications and visit counting).

Needs Flutter 3.32 or later (`fvm use 3.32.7`).

## Run locally

Start the local Firebase emulators (auth, Firestore, and a console at http://127.0.0.1:4040):

```sh
firebase emulators:start --only auth,firestore --project demo-portfolio
```

Then run either app against them:

```sh
flutter run -d chrome --dart-define=USE_EMULATORS=true     # site
flutter run -d <device> --dart-define=USE_EMULATORS=true   # dashboard
```

Without `USE_EMULATORS` the apps use the live Firebase project.

To sign in to the dashboard, add a user with an email and password in Authentication, then create an empty document
`admins/{user id}` in Firestore. The dashboard shows the user id if the document is missing.

## Where things are

| Path | Contents |
| --- | --- |
| `lib/config/profile.dart` | Name, page text, contact links |
| `lib/models/projects_list.dart` | Built-in projects, shown until projects are added online |
| `lib/models/work_experience_list.dart` | Work experience |
| `lib/widgets/` | The site |
| `lib/dashboard/` | The dashboard |
| `lib/data/backend.dart` | All Firebase access |
| `firestore.rules` | Who can read and write what |

The waving hand in the welcome popup (`assets/images/wave.svg`) is from Google's Noto Emoji, Apache License 2.0.

The live Firebase project is `elkafrawy-portfolio`. Being signed in is not enough to open the dashboard: the user must
also be listed in `admins`.

## Publish

```sh
flutter build web --release
firebase deploy --only hosting,firestore:rules
```

The dashboard is then at https://elkafrawy-portfolio.web.app/admin.

### Push notifications

In Settings, **Turn on** asks the browser for permission and saves the device in `pushDevices`. Choose what to be
notified about under **Notify me about**.

- While the dashboard is open, even in a background tab, new leads (and visits, if chosen) show up straight away.
  This needs nothing more.
- To get notifications while the dashboard is closed, deploy the Cloud Function in `functions/`. Cloud Functions
  need the project on the **Blaze** (pay as you go) plan; a portfolio's traffic stays well inside the free amount.

```sh
cd functions && npm install && cd ..
firebase deploy --only functions
```

On iPhone, web push only works after adding the site to the home screen (Share > Add to Home Screen).

### Visits

The site records one visit per browser tab in `visits` and each project page opened in `projectViews`, with the
country and city looked up from the IP address (get.geojs.io, falling back to ipapi.co). The IP address is not
stored. Visits from a browser that signed in to the dashboard are not counted; this can be changed in Settings.
Debug runs don't count unless they use the emulators.
